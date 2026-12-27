; =============================================================================
; v4 core - integer helpers (C semantics of the FIX23 transliteration)
; =============================================================================

; Signed 16-bit compare: CARRY if HL < DE, ZERO if HL == DE. Preserves HL, DE.
scmp:
        ld a,h
        xor d
        jp m,scmp_diff
        or a                    ; same sign: unsigned compare
        sbc hl,de               ; C = borrow, Z = equal
        add hl,de               ; restores HL; C out == borrow, Z untouched
        ret
scmp_diff:
        ld a,h                  ; signs differ: HL < DE iff HL < 0 ; NZ from xor
        rla
        ret

; HL = -HL
neg_hl:
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret

; HL = HL / 2^B, truncating toward zero (C division by a power of two). B = shift.
sdiv_pow2:
        bit 7,h
        jp z,sdp_pos
        call neg_hl
        call sdp_pos
        jp neg_hl
sdp_pos:
        ld a,b
        or a
        ret z
sdp_loop:
        srl h
        rr l
        djnz sdp_loop
        ret

; HL = HL / 16 (C truncation)
sdiv16:
        bit 7,h
        jp nz,sd16_neg
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ret
sd16_neg:
        call neg_hl
        call sdiv16
        jp neg_hl

; HL = HL % C (unsigned HL, unsigned C) -> A remainder; HL = quotient
udiv16_8:
        xor a
        ld b,16
ud8_loop:
        add hl,hl
        rla
        jp c,ud8_sub
        cp c
        jp c,ud8_next
ud8_sub:
        sub c
        inc l
ud8_next:
        djnz ud8_loop
        ret

; ---------------------------------------------------------------- 32-bit
; m32_a, m32_b: 4-byte little-endian scratch
m32_a   equ 0xEC00
m32_b   equ 0xEC04
m32_r   equ 0xEC08
m32_t   equ 0xEC0C

; (m32_r) = HL (u16) * (m32_b) (u32), result u32 (low 32 bits)
mul_u16_u32:
        push bc
        push de
        ld de,0
        ld (m32_r),de
        ld (m32_r+2),de
        ld b,16
mu_loop:
        ; r <<= 1
        push hl
        ld hl,(m32_r)
        add hl,hl
        ld (m32_r),hl
        ld hl,(m32_r+2)
        adc hl,hl
        ld (m32_r+2),hl
        pop hl
        add hl,hl
        jp nc,mu_skip
        push hl
        ld hl,(m32_r)
        ld de,(m32_b)
        add hl,de
        ld (m32_r),hl
        ld hl,(m32_r+2)
        ld de,(m32_b+2)
        adc hl,de
        ld (m32_r+2),hl
        pop hl
mu_skip:
        djnz mu_loop
        pop de
        pop bc
        ret

; (m32_r) = (m32_a) u32 / DE (u16), remainder discarded
div_u32_u16:
        push bc
        push ix
        ld hl,0                 ; remainder
        ld b,32
        ld ix,m32_a
dv_loop:
        sla (ix+0)
        rl (ix+1)
        rl (ix+2)
        rl (ix+3)
        adc hl,hl
        jp c,dv_sub             ; remainder overflowed 16 bits -> certainly >= DE
        or a
        sbc hl,de
        jp nc,dv_set
        add hl,de
        jp dv_next
dv_sub:
        or a
        sbc hl,de
dv_set:
        inc (ix+0)
dv_next:
        djnz dv_loop
        ld hl,(m32_a)
        ld (m32_r),hl
        ld hl,(m32_a+2)
        ld (m32_r+2),hl
        pop ix
        pop bc
        ret

; negate the u32 at (HL)
neg32_hl:
        push de
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld hl,0
        or a
        sbc hl,de
        ex de,hl                ; DE = -low
        pop hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        ld hl,0
        sbc hl,bc               ; uses borrow from low part
        ld b,h
        ld c,l
        pop hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld (hl),c
        inc hl
        ld (hl),b
        dec hl
        dec hl
        dec hl
        pop de
        ret

; HL = isqrt((m32_a)) for values < 2^24 (enough for 640^2+480^2 range)
isqrt32:
        ; bit-by-bit: res=0, bit=1<<22 ; while bit>v bit>>=2 ...
        ld hl,0
        ld (m32_r),hl
        ld (m32_r+2),hl         ; r (u32)
        ld hl,0
        ld (m32_t),hl
        ld hl,0x0040
        ld (m32_t+2),hl         ; b = 1<<22
isq_shrink:
        call isq_cmp_v_rb_b     ; skip while b > v
        jp nc,isq_loop
        call isq_b_shr2
        ld hl,(m32_t)
        ld a,h
        or l
        ld hl,(m32_t+2)
        or h
        or l
        jp nz,isq_shrink
        jp isq_done
isq_loop:
        ; if (v >= r + b) { v -= r + b; r = (r >> 1) + b; } else r >>= 1;
        ld hl,(m32_r)
        ld de,(m32_t)
        add hl,de
        ld (m32_b),hl
        ld hl,(m32_r+2)
        ld de,(m32_t+2)
        adc hl,de
        ld (m32_b+2),hl         ; m32_b = r + b
        ; compare v (m32_a) with m32_b
        ld hl,(m32_a+2)
        ld de,(m32_b+2)
        or a
        sbc hl,de
        jp c,isq_less
        jp nz,isq_ge
        ld hl,(m32_a)
        ld de,(m32_b)
        or a
        sbc hl,de
        jp c,isq_less
isq_ge:
        ld hl,(m32_a)
        ld de,(m32_b)
        or a
        sbc hl,de
        ld (m32_a),hl
        ld hl,(m32_a+2)
        ld de,(m32_b+2)
        sbc hl,de
        ld (m32_a+2),hl
        call isq_r_shr1
        ld hl,(m32_r)
        ld de,(m32_t)
        add hl,de
        ld (m32_r),hl
        ld hl,(m32_r+2)
        ld de,(m32_t+2)
        adc hl,de
        ld (m32_r+2),hl
        jp isq_next
isq_less:
        call isq_r_shr1
isq_next:
        call isq_b_shr2
        ld hl,(m32_t)
        ld a,h
        or l
        ld hl,(m32_t+2)
        or h
        or l
        jp nz,isq_loop
isq_done:
        ld hl,(m32_r)
        ret
isq_r_shr1:
        ld hl,m32_r+3
        srl (hl)
        dec hl
        rr (hl)
        dec hl
        rr (hl)
        dec hl
        rr (hl)
        ret
isq_b_shr2:
        call isq_b_shr1
isq_b_shr1:
        ld hl,m32_t+3
        srl (hl)
        dec hl
        rr (hl)
        dec hl
        rr (hl)
        dec hl
        rr (hl)
        ret
; carry clear if b <= v ; carry set if b > v
isq_cmp_v_rb_b:
        ld hl,(m32_a+2)
        ld de,(m32_t+2)
        or a
        sbc hl,de
        jp z,icv_low
        ret                     ; carry set if v_hi < b_hi (b > v)
icv_low:
        ld hl,(m32_a)
        ld de,(m32_t)
        or a
        sbc hl,de
        ret

; HSP rnd (MSVC rand): seed = seed*214013 + 2531011; HL = (seed>>16) & 0x7FFF
hsp_rand:
        push bc
        push de
        ld hl,(v_rng)
        ld (m32_a),hl
        ld hl,(v_rng+2)
        ld (m32_a+2),hl
        ; r = seed * 214013 (0x000343FD) mod 2^32 via 16x32 products
        ld hl,0x43FD
        ld (m32_b),hl
        ld hl,0x0003
        ld (m32_b+2),hl
        ld hl,(m32_a)           ; low half of seed
        call mul_u16_u32
        ld hl,(m32_r)
        ld (m32_t),hl
        ld hl,(m32_r+2)
        ld (m32_t+2),hl         ; t = seed_lo * K
        ld hl,(m32_a+2)         ; seed_hi * K, only its low 16 bits matter (<<16)
        call mul_u16_u32
        ld hl,(m32_t+2)
        ld de,(m32_r)
        add hl,de
        ld (m32_t+2),hl
        ; + 2531011 (0x00269EC3)
        ld hl,(m32_t)
        ld de,0x9EC3
        add hl,de
        ld (v_rng),hl
        ld hl,(m32_t+2)
        ld de,0x0026
        adc hl,de
        ld (v_rng+2),hl
        res 7,h
        pop de
        pop bc
        ret

; A = HL mod C (HL >= 0)
umod16_8:
        call udiv16_8
        ret

; ---- C-semantics 16-bit helpers for compiled stage code
; mul16s: HL = HL * DE (low 16 bits)
mul16s:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
m16s_l: add hl,hl
        ex de,hl
        add hl,hl
        ex de,hl
        jp nc,m16s_n
        add hl,bc
m16s_n: dec a
        jp nz,m16s_l
        ret
; udiv16: HL = HL / DE unsigned, DE = remainder
udiv16:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
ud16_l: sla c
        rl b
        adc hl,hl
        sbc hl,de
        jp nc,ud16_k
        add hl,de
        jp ud16_n
ud16_k: inc c
ud16_n: dec a
        jp nz,ud16_l
        ex de,hl                ; DE = remainder
        ld h,b
        ld l,c
        ret
; div16s: HL = HL / DE (C truncation) ; mod16s: HL = HL % DE (sign of dividend)
div16s:
        ld a,h
        xor d
        push af                 ; sign of result
        bit 7,h
        call nz,neg_hl
        ex de,hl
        bit 7,h
        call nz,neg_hl
        ex de,hl
        call udiv16
        pop af
        ret p
        jp neg_hl
mod16s:
        ld a,h
        or a
        push af                 ; sign of dividend
        bit 7,h
        call nz,neg_hl
        ex de,hl
        bit 7,h
        call nz,neg_hl
        ex de,hl
        call udiv16
        ex de,hl
        pop af
        ret p
        jp neg_hl

; compiled switch: HL = value, DE = table (db n, n x (dw value, dw label), dw default) -> jumps
sw_jump:
        ld a,(de)
        inc de
        ld b,a
swj_l:  ld a,(de)
        inc de
        cp l
        jp nz,swj_s3
        ld a,(de)
        inc de
        cp h
        jp nz,swj_s2
swj_go: ex de,hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        jp (hl)
swj_s3: inc de
swj_s2: inc de
        inc de
        djnz swj_l
        jp swj_go
