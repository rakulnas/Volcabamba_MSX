; =============================================================================
; v4 core - HSPDX sprite engine (es_*), same semantics as FIX23 hspdx.c
; Logical index n: 0..139 -> record n, 300..309 -> record 140..149.
; Record (32 bytes): x 16.16, y 16.16, vx, vy, gy, chr, flag, type, anim, active
; =============================================================================
ES_X    equ 0
ES_Y    equ 4
ES_VX   equ 8
ES_VY   equ 12
ES_GY   equ 16
ES_CHR  equ 20
ES_FLAG equ 22
ES_TYPE equ 24
ES_ANIM equ 26
ES_ACT  equ 27
ES_DEF  equ 28                  ; cached chr-def pointer
ES_MOV  equ 30                  ; 1 once a velocity/gravity was set

; hitbox scratch
hb_l    equ 0xEC10
hb_t    equ 0xEC12
hb_r    equ 0xEC14
hb_b    equ 0xEC16
hb_self equ 0xEC18
es_mask equ 0xEC1A
es_scan equ 0xEC1C

; type-code shadow: ES_TC[phys] = (type & 0xF8) | (type>>8 & 1); 0 when inactive (page aligned, L = index)
ES_TC   equ 0xD700
ES_AC   equ 0xD800                ; active shadow (L = index)
ES_GRP  equ 0xD8C0                ; OR of the 8 type codes of each group (superset)

; HL = &ES_TC[idx] -> recompute its group OR (preserves all but AF)
grp_recalc:
        push hl
        push bc
        ld a,l
        and 0xF8
        ld l,a
        xor a
        ld b,8
grc_l:  or (hl)
        inc l
        djnz grc_l
        ld c,a
        ld a,l
        dec a
        rrca
        rrca
        rrca
        and 0x1F
        add a,ES_GRP AND 0xFF
        ld l,a
        ld h,ES_GRP/256
        ld (hl),c
        pop bc
        pop hl
        ret

; HL = &ES_TC[record IX] (DE clobbered)
tc_addr:
        push ix
        pop hl
        ld de,-ES_BASE
        add hl,de
        add hl,hl
        add hl,hl
        add hl,hl
        ld l,h
        ld h,ES_TC/256
        ret

; DE = type/mask -> A = code
tcode:
        ld a,d
        and 1
        ld d,a
        ld a,e
        and 0xF8
        or d
        ret

; HL = logical index -> IX = record. Preserves HL, DE, BC.
es_ptr:
        push hl
        push de
        ld de,300
        push hl
        or a
        sbc hl,de
        pop hl
        jp c,esp_low
        ld de,300-140
        or a
        sbc hl,de               ; 300.. -> 140..
esp_low:
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,ES_BASE
        add hl,de
        push hl
        pop ix
        pop de
        pop hl
        ret

; IX = record -> HL = logical index
es_index:
        push de
        push ix
        pop hl
        ld de,ES_BASE
        or a
        sbc hl,de
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld de,140
        push hl
        or a
        sbc hl,de
        pop hl
        jp c,esi_ok
        ld de,300-140
        add hl,de
esi_ok:
        pop de
        ret

; es_set(IX, x=HL, y=DE, chr=BC)
v_ess_same equ 0xEC9D
es_set:
        xor a
        ld (v_ess_same),a
        ld a,(ix+ES_ACT)
        or a
        jp nz,ess_active
        xor a
        ld (ix+ES_VX),a
        ld (ix+ES_VX+1),a
        ld (ix+ES_VX+2),a
        ld (ix+ES_VX+3),a
        ld (ix+ES_VY),a
        ld (ix+ES_VY+1),a
        ld (ix+ES_VY+2),a
        ld (ix+ES_VY+3),a
        ld (ix+ES_GY),a
        ld (ix+ES_GY+1),a
        ld (ix+ES_GY+2),a
        ld (ix+ES_GY+3),a
        ld (ix+ES_FLAG),a
        ld (ix+ES_FLAG+1),a
        ld (ix+ES_ANIM),a
        ld (ix+ES_MOV),a
        jp ess_common
ess_active:
        ld a,(ix+ES_CHR)
        cp c
        jp nz,ess_reset
        ld a,(ix+ES_CHR+1)
        cp b
        jp nz,ess_reset
        ld a,1
        ld (v_ess_same),a
        jp ess_common
ess_reset:
        ld (ix+ES_ANIM),0
ess_common:
        xor a
        ld (ix+ES_X),a
        ld (ix+ES_X+1),a
        ld (ix+ES_X+2),l
        ld (ix+ES_X+3),h
        ld (ix+ES_Y),a
        ld (ix+ES_Y+1),a
        ld (ix+ES_Y+2),e
        ld (ix+ES_Y+3),d
        ld (ix+ES_CHR),c
        ld (ix+ES_CHR+1),b
        ld (ix+ES_TYPE),a
        ld (ix+ES_TYPE+1),a
        ld (ix+ES_ACT),1
        push hl
        push de
        call tc_addr
        call bp_inval
        ld (hl),0
        inc h                   ; ES_AC
        ld (hl),1
        pop de
        pop hl
        ld a,(v_ess_same)
        or a
        ret nz
        jp es_def_calc

; es_kill(IX)
es_kill:
        xor a
        ld (ix+ES_ACT),a
        ld (ix+ES_TYPE),a
        ld (ix+ES_TYPE+1),a
        ld (ix+ES_VX),a
        ld (ix+ES_VX+1),a
        ld (ix+ES_VX+2),a
        ld (ix+ES_VX+3),a
        ld (ix+ES_VY),a
        ld (ix+ES_VY+1),a
        ld (ix+ES_VY+2),a
        ld (ix+ES_VY+3),a
        ld (ix+ES_GY),a
        ld (ix+ES_GY+1),a
        ld (ix+ES_GY+2),a
        ld (ix+ES_GY+3),a
        ld (ix+ES_FLAG),a
        ld (ix+ES_FLAG+1),a
        ld (ix+ES_MOV),a
        push hl
        push de
        call tc_addr
        call bp_inval
        ld (hl),0
        call grp_recalc
        inc h
        ld (hl),0
        pop de
        pop hl
        ret

; es_type(IX, DE)
es_type:
        ld (ix+ES_TYPE),e
        ld (ix+ES_TYPE+1),d
        push hl
        push de
        call tcode
        push af
        call tc_addr
        call bp_inval
        pop af
        ld (hl),a
        ld e,a
        ld a,l
        rrca
        rrca
        rrca
        and 0x1F
        add a,ES_GRP AND 0xFF
        ld l,a
        ld h,ES_GRP/256
        ld a,(hl)
        or e
        ld (hl),a
        pop de
        pop hl
        ret

; es_flag(IX, DE)
es_flag:
        ld (ix+ES_FLAG),e
        ld (ix+ES_FLAG+1),d
        ret

; es_gravity(IX, DE=gy) -> gy = gy << 8 (s32)
es_gravity:
        ld (ix+ES_MOV),1
        ld (ix+ES_GY),0
        ld (ix+ES_GY+1),e
        ld (ix+ES_GY+2),d
        ld a,d
        rla
        sbc a,a
        ld (ix+ES_GY+3),a
        ret

; es_adir(IX, A=dir, HL=adir_V table)
es_adir:
        ld (ix+ES_MOV),1
        push hl
        and 63
        add a,a
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ld (ix+ES_VX),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VX+1),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VX+2),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VX+3),a
        pop hl
        ld a,e
        add a,64                ; +16 directions * 4 bytes
        and 0xFC
        ld e,a
        add hl,de
        ld a,(hl)
        ld (ix+ES_VY),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VY+1),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VY+2),a
        inc hl
        ld a,(hl)
        ld (ix+ES_VY+3),a
        ret

; es_adirv(IX, A = dir, HL = velocity): exact sin64[d]*V/100 (16.16, C truncation) for a run-time velocity
adv_v   equ 0xEC24                ; shares aim_dx (es_aim only)
es_adirv:
        ld (ix+ES_MOV),1
        ld (adv_v),hl
        push af
        call adv_one
        ld hl,(m32_r)
        ld (ix+ES_VX),l
        ld (ix+ES_VX+1),h
        ld hl,(m32_r+2)
        ld (ix+ES_VX+2),l
        ld (ix+ES_VX+3),h
        pop af
        add a,16
        call adv_one
        ld hl,(m32_r)
        ld (ix+ES_VY),l
        ld (ix+ES_VY+1),h
        ld hl,(m32_r+2)
        ld (ix+ES_VY+2),l
        ld (ix+ES_VY+3),h
        ret
adv_one:
        and 63
        push af                 ; sign = dir >= 32
        and 31
        cp 16
        jp nz,adv_tab
        ld hl,0                 ; sin = 65536: product = V << 16
        ld (m32_a),hl
        ld hl,(adv_v)
        ld (m32_a+2),hl
        jp adv_div
adv_tab:
        add a,a
        ld e,a
        ld d,0
        ld hl,adv_sin
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push hl
        ld hl,(adv_v)
        ld (m32_b),hl
        ld hl,0
        ld (m32_b+2),hl
        pop hl
        call mul_u16_u32
        ld hl,(m32_r)
        ld (m32_a),hl
        ld hl,(m32_r+2)
        ld (m32_a+2),hl
adv_div:
        ld de,100
        call div_u32_u16
        pop af
        cp 32
        ret c
        ld hl,(m32_r)           ; negate the 32-bit result
        ld a,l
        cpl
        ld l,a
        ld a,h
        cpl
        ld h,a
        ld de,1
        add hl,de
        ld (m32_r),hl
        ld hl,(m32_r+2)
        ld a,l
        cpl
        ld l,a
        ld a,h
        cpl
        ld h,a
        ld de,0
        adc hl,de
        ld (m32_r+2),hl
        ret
adv_sin: dw 0,6424,12785,19024,25080,30893,36410,41576,46341,50660,54491,57798,60547,62714,64277,65220
         dw 0,65220,64277,62714,60547,57798,54491,50660,46341,41576,36410,30893,25080,19024,12785,6424

; aim_k = HL * 65536 / 100 (run-time velocity, C truncation, HL >= 0)
aimk_set:
        ld (m32_a+2),hl
        ld hl,0
        ld (m32_a),hl
        ld de,100
        call div_u32_u16
        ld hl,(m32_r)
        ld (aim_k),hl
        ld hl,(m32_r+2)
        ld (aim_k+2),hl
        ret

; es_aim(IX, tx=HL, ty=DE, k=(aim_k) u32 = vel*65536/100)
aim_k   equ 0xEC20
aim_dx  equ 0xEC24
aim_dy  equ 0xEC26
aim_d   equ 0xEC28
es_aim:
        ld (ix+ES_MOV),1
        push de
        ld e,(ix+ES_X+2)
        ld d,(ix+ES_X+3)
        or a
        sbc hl,de
        ld (aim_dx),hl
        pop hl
        ld e,(ix+ES_Y+2)
        ld d,(ix+ES_Y+3)
        or a
        sbc hl,de
        ld (aim_dy),hl
        ; d = isqrt(dx*dx + dy*dy)
        ld hl,(aim_dx)
        call abs_hl
        ld (m32_b),hl
        ld hl,0
        ld (m32_b+2),hl
        ld hl,(aim_dx)
        call abs_hl
        call mul_u16_u32
        ld hl,(m32_r)
        ld (aim_sq),hl
        ld hl,(m32_r+2)
        ld (aim_sq+2),hl
        ld hl,(aim_dy)
        call abs_hl
        ld (m32_b),hl
        ld hl,0
        ld (m32_b+2),hl
        ld hl,(aim_dy)
        call abs_hl
        call mul_u16_u32
        ld hl,(m32_r)
        ld de,(aim_sq)
        add hl,de
        ld (m32_a),hl
        ld hl,(m32_r+2)
        ld de,(aim_sq+2)
        adc hl,de
        ld (m32_a+2),hl
        call isqrt32
        ld (aim_d),hl
        ld a,h
        or l
        jp nz,aim_go
        xor a
        ld (ix+ES_VX),a
        ld (ix+ES_VX+1),a
        ld (ix+ES_VX+2),a
        ld (ix+ES_VX+3),a
        ld (ix+ES_VY),a
        ld (ix+ES_VY+1),a
        ld (ix+ES_VY+2),a
        ld (ix+ES_VY+3),a
        ret
aim_go:
        ld hl,(aim_dx)
        call aim_comp
        ld a,(m32_r)
        ld (ix+ES_VX),a
        ld a,(m32_r+1)
        ld (ix+ES_VX+1),a
        ld a,(m32_r+2)
        ld (ix+ES_VX+2),a
        ld a,(m32_r+3)
        ld (ix+ES_VX+3),a
        ld hl,(aim_dy)
        call aim_comp
        ld a,(m32_r)
        ld (ix+ES_VY),a
        ld a,(m32_r+1)
        ld (ix+ES_VY+1),a
        ld a,(m32_r+2)
        ld (ix+ES_VY+2),a
        ld a,(m32_r+3)
        ld (ix+ES_VY+3),a
        ret
aim_sq  equ 0xEC2A
aim_sgn equ 0xEC2E
; (m32_r) = (HL * k) / d with C truncation (HL signed)
aim_comp:
        ld a,h
        ld (aim_sgn),a
        call abs_hl
        push hl
        ld hl,(aim_k)
        ld (m32_b),hl
        ld hl,(aim_k+2)
        ld (m32_b+2),hl
        pop hl
        call mul_u16_u32
        ld hl,(m32_r)
        ld (m32_a),hl
        ld hl,(m32_r+2)
        ld (m32_a+2),hl
        ld de,(aim_d)
        call div_u32_u16
        ld a,(aim_sgn)
        rla
        ret nc
        ld hl,m32_r
        jp neg32_hl

; HL = |HL|
abs_hl:
        bit 7,h
        ret z
        jp neg_hl

; es_new(HL = start) -> HL = first inactive logical index in [start,139], else 140
es_new:
        push de
        push ix
        call es_ptr
        ld de,32
esn_loop:
        ld a,l
        cp 140
        jp nc,esn_none
        ld a,(ix+ES_ACT)
        or a
        jp z,esn_found
        add ix,de
        inc hl
        jp esn_loop
esn_none:
        ld hl,140
esn_found:
        pop ix
        pop de
        ret

; es_find(DE = mask, HL = start) -> HL = index or -1 (scans start..139)
es_find:
        push bc
        ld a,h
        or a
        jp nz,esf_none
        ld a,l
        cp 140
        jp nc,esf_none
        call tcode
        ld c,a
        ld a,140
        sub l
        ld b,a                  ; count
esf_grp:
        ; group OR (superset) for index L
        ld e,l
        ld a,l
        rrca
        rrca
        rrca
        and 0x1F
        add a,ES_GRP AND 0xFF
        ld l,a
        ld h,ES_GRP/256
        ld a,(hl)
        ld l,e
        ld h,ES_TC/256
        and c
        jp nz,esf_slots
        ld a,l
        and 7
        neg
        add a,8
        cp b
        jp nc,esf_none
        ld d,a
        ld a,b
        sub d
        ld b,a
        ld a,l
        add a,d
        ld l,a
        jp esf_grp
esf_slots:
        ld a,(hl)
        and c
        jp nz,esf_found
        inc l
        dec b
        jp z,esf_none
        ld a,l
        and 7
        jp z,esf_grp
        jp esf_slots
esf_none:
        ld hl,0xFFFF
        pop bc
        ret
esf_found:
        ld h,0
        pop bc
        ret

; IY = chr def for IX's chr (chr >= 2200 -> chr 1000)
es_def:
        push hl
        ld l,(ix+ES_DEF)
        ld h,(ix+ES_DEF+1)
        ex (sp),hl
        pop iy
        ret
; recompute cached def pointer of IX from its chr (preserves HL, DE)
es_def_calc:
        push hl
        push de
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ld de,2200
        push hl
        or a
        sbc hl,de
        pop hl
        jp c,esd_ok
        ld hl,1000
esd_ok:
        ld de,chr_idx
        add hl,de
        ld a,(hl)                ; def index (0 = undefined)
        ld l,a
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,de                ; *9
        ld de,chr_defs
        add hl,de
        ld (ix+ES_DEF),l
        ld (ix+ES_DEF+1),h
        pop de
        pop hl
        ret

; hitbox of IX -> (hb_l,hb_t,hb_r,hb_b) ; uses IY
es_hitbox:
        call es_def
        ld l,(ix+ES_X+2)
        ld h,(ix+ES_X+3)
        ld a,(iy+3)              ; ox s8
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de
        ld (hb_l),hl
        ld e,(iy+5)
        ld d,(iy+6)              ; hw
        add hl,de
        ld (hb_r),hl
        ld l,(ix+ES_Y+2)
        ld h,(ix+ES_Y+3)
        ld a,(iy+4)              ; oy s8
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de
        ld (hb_t),hl
        ld e,(iy+7)
        ld d,(iy+8)              ; hh
        add hl,de
        ld (hb_b),hl
        ret

; es_check(IX = n, DE = mask) -> HL = colliding index (0..19, 100..139) or -1
; Overlap: l < r2 && l2 < r && t < b2 && t2 < b (signed)
hb2_l   equ 0xEC30
hb2_t   equ 0xEC32
hb2_r   equ 0xEC34
hb2_b   equ 0xEC36
es_check:
        ld hl,0xFFFF
        ld a,(ix+ES_ACT)
        or a
        ret z
        ld (es_mask),de
        push ix
        call es_hitbox
        ld hl,(hb_l)
        ld (hb2_l),hl
        ld hl,(hb_t)
        ld (hb2_t),hl
        ld hl,(hb_r)
        ld (hb2_r),hl
        ld hl,(hb_b)
        ld (hb2_b),hl
        IF FAST
        ld a,(v_sweep)
        or a
        jp z,esc_nosw
        xor a
        ld (v_sweep),a
        ; extend the box back over the previous tick: l/r by -vx, t/b by -vy
        ld e,(ix+ES_VX+2)
        ld d,(ix+ES_VX+3)
        bit 7,d
        ld hl,(hb2_l)
        jp nz,esc_sxn
        or a
        sbc hl,de
        ld (hb2_l),hl
        jp esc_sy
esc_sxn:
        ld hl,(hb2_r)
        or a
        sbc hl,de
        ld (hb2_r),hl
esc_sy: ld e,(ix+ES_VY+2)
        ld d,(ix+ES_VY+3)
        bit 7,d
        ld hl,(hb2_t)
        jp nz,esc_syn
        or a
        sbc hl,de
        ld (hb2_t),hl
        jp esc_nosw
esc_syn:
        ld hl,(hb2_b)
        or a
        sbc hl,de
        ld (hb2_b),hl
esc_nosw:
        ENDIF
        push ix
        pop hl
        ld (hb_self),hl
        call tc_addr
        ld a,l
        ld (bp_self),a
        ; broadphase list (exact: same records, same order, hitboxes valid until something in range moves)
        ld a,(bp_valid)
        or a
        call z,bp_build
        ld a,(bp_n)
        cp 0xFF
        jp z,esc_slow
        or a
        jp z,esc_none
        ld b,a
        ld de,(es_mask)
        call tcode
        ld c,a
        ; biased self box (+0x8000 -> unsigned compares)
        ld hl,(hb2_l)
        ld a,h
        xor 0x80
        ld h,a
        ld (bp_sl),hl
        ld hl,(hb2_r)
        ld a,h
        xor 0x80
        ld h,a
        ld (bp_sr),hl
        ld hl,(hb2_t)
        ld a,h
        xor 0x80
        ld h,a
        ld (bp_st),hl
        ld hl,(hb2_b)
        ld a,h
        xor 0x80
        ld h,a
        ld (bp_sb),hl
        ; player (es 50): one pass answers its three checks (masks 224 / 16 / 8 are disjoint and
        ; nothing between those calls moves es 50 or the records they match) -> memo per tick
        ld hl,(hb_self)
        ld de,ES_BASE+50*32
        or a
        sbc hl,de
        jp z,bpc_p50
        ld ix,BP_LIST
bpc_l:
        ld a,(ix+9)
        and c
        jp z,bpc_n
        ld a,(bp_self)
        cp (ix+8)
        jp z,bpc_n
        ; l < r2 : entry.l < self.r
        ld l,(ix+0)
        ld h,(ix+1)
        ld de,(bp_sr)
        or a
        sbc hl,de
        jp nc,bpc_n
        ; self.l < entry.r
        ld hl,(bp_sl)
        ld e,(ix+2)
        ld d,(ix+3)
        or a
        sbc hl,de
        jp nc,bpc_n
        ; entry.t < self.b
        ld l,(ix+4)
        ld h,(ix+5)
        ld de,(bp_sb)
        or a
        sbc hl,de
        jp nc,bpc_n
        ; self.t < entry.b
        ld hl,(bp_st)
        ld e,(ix+6)
        ld d,(ix+7)
        or a
        sbc hl,de
        jp nc,bpc_n
        ld l,(ix+8)
        ld h,0
        pop ix
        ret
bpc_n:  ld de,10
        add ix,de
        djnz bpc_l
esc_none:
        ld hl,0xFFFF
        pop ix
        ret
bpc_p50:
        ld a,(v_tickc)
        ld hl,m50_tag
        cp (hl)
        jp z,bpm_ans
        ld (hl),a
        ld a,0xFF
        ld (m50_224),a
        ld (m50_16),a
        ld (m50_8),a
        ld ix,BP_LIST
bpm_l:  ld a,(ix+9)
        and 0xF8
        jp z,bpm_n
        ld a,(bp_self)
        cp (ix+8)
        jp z,bpm_n
        ld l,(ix+0)
        ld h,(ix+1)
        ld de,(bp_sr)
        or a
        sbc hl,de
        jp nc,bpm_n
        ld hl,(bp_sl)
        ld e,(ix+2)
        ld d,(ix+3)
        or a
        sbc hl,de
        jp nc,bpm_n
        ld l,(ix+4)
        ld h,(ix+5)
        ld de,(bp_sb)
        or a
        sbc hl,de
        jp nc,bpm_n
        ld hl,(bp_st)
        ld e,(ix+6)
        ld d,(ix+7)
        or a
        sbc hl,de
        jp nc,bpm_n
        ; overlapping: first match per class
        ld a,(ix+9)
        and 0xE0
        jp z,bpm_c16
        ld a,(m50_224)
        cp 0xFF
        jp nz,bpm_c16
        ld a,(ix+8)
        ld (m50_224),a
bpm_c16:
        ld a,(ix+9)
        and 16
        jp z,bpm_c8
        ld a,(m50_16)
        cp 0xFF
        jp nz,bpm_c8
        ld a,(ix+8)
        ld (m50_16),a
bpm_c8: ld a,(ix+9)
        and 8
        jp z,bpm_n
        ld a,(m50_8)
        cp 0xFF
        jp nz,bpm_n
        ld a,(ix+8)
        ld (m50_8),a
bpm_n:  ld de,10
        add ix,de
        dec b
        jp nz,bpm_l
bpm_ans:
        ; C = mask code
        ld a,c
        and 0xE0
        ld a,(m50_224)
        jp nz,bpm_r
        ld a,c
        and 16
        ld a,(m50_16)
        jp nz,bpm_r
        ld a,(m50_8)
bpm_r:  cp 0xFF
        jp z,esc_none
        ld l,a
        ld h,0
        pop ix
        ret
esc_slow:
        ld de,(es_mask)
        call tcode
        ld (es_mask),a
        ld hl,ES_TC
        ld b,20
        call esc_scan
        jp z,esc_found
        ld hl,ES_TC+100
        ld b,40
        call esc_scan
        jp z,esc_found
        ld hl,0xFFFF
        pop ix
        ret

; bp_inval: L = physical index ; drop the broadphase list if the record is in a checked range (keeps HL, DE)
bp_inval:
        IF FAST
        ret                     ; MSX2 fast variant: the list lives for the whole tick
        ENDIF
        ld a,l
        cp 20
        jp c,bpi_y
        cp 100
        ret c
        cp 140
        ret nc
bpi_y:  xor a
        ld (bp_valid),a
        ret

; bp_build: list of typed records 0..19 / 100..139 with biased hitboxes (preserves hb2_*, hb_self)
BP_LIST equ 0xF0E0              ; F0E0-F26F (ISR copy F060-F0DF, stack F270-F37F)
BP_MAX  equ 40
bp_n    equ 0xC2EE
bp_valid equ 0xC2EF
bp_self equ 0xC2F0
bp_sl   equ 0xC2F1
bp_sr   equ 0xC2F3
bp_st   equ 0xC2F5
bp_sb   equ 0xC2F7
bp_build:
        push bc
        ld a,1
        ld (bp_valid),a
        xor a
        ld (bp_n),a
        ld iy,BP_LIST           ; write pointer (IY is clobbered by es_def: kept in RAM)
        ld (bp_wp),iy
        ld c,0
        ld b,20
        call bpb_range
        ld c,100
        ld b,40
        call bpb_range
        pop bc
        ret
bp_wp   equ 0xC2F9
v_tickc equ 0xC2FB              ; incremented every game tick
m50_tag equ 0xC2FC
m50_224 equ 0xC2FD
m50_16  equ 0xC2FE
m50_8   equ 0xC2FF
v_sweep equ 0xC27E
bpb_range:
bpb_l:  ld l,c
        ld h,ES_TC/256
        ld a,(hl)
        or a
        jp z,bpb_n
        ld e,a                  ; code
        ld a,(bp_n)
        cp BP_MAX
        jp nc,bpb_over
        inc a
        ld (bp_n),a
        push bc
        push de
        ld l,c
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,ES_BASE
        add hl,de
        push hl
        pop ix
        ; inline hitbox (cached def) written biased (+0x8000) straight into the list
        ld l,(ix+ES_DEF)
        ld h,(ix+ES_DEF+1)
        push hl
        pop iy
        ld hl,(bp_wp)
        ; l = x + ox ; r = l + hw
        ld e,(ix+ES_X+2)
        ld d,(ix+ES_X+3)
        ld a,(iy+3)
        ld c,a
        rla
        sbc a,a
        ld b,a
        ex de,hl
        add hl,bc               ; l
        ex de,hl
        ld (hl),e
        inc hl
        ld a,d
        xor 0x80
        ld (hl),a
        inc hl
        ld c,(iy+5)
        ld b,(iy+6)
        ex de,hl
        add hl,bc               ; r
        ex de,hl
        ld (hl),e
        inc hl
        ld a,d
        xor 0x80
        ld (hl),a
        inc hl
        ld e,(ix+ES_Y+2)
        ld d,(ix+ES_Y+3)
        ld a,(iy+4)
        ld c,a
        rla
        sbc a,a
        ld b,a
        ex de,hl
        add hl,bc               ; t
        ex de,hl
        ld (hl),e
        inc hl
        ld a,d
        xor 0x80
        ld (hl),a
        inc hl
        ld c,(iy+7)
        ld b,(iy+8)
        ex de,hl
        add hl,bc               ; b
        ex de,hl
        ld (hl),e
        inc hl
        ld a,d
        xor 0x80
        ld (hl),a
        inc hl
        pop de
        pop bc
        ld (hl),c               ; idx
        inc hl
        ld (hl),e               ; code
        inc hl
        ld (bp_wp),hl
bpb_n:  inc c
        dec b
        jp nz,bpb_l
        ret
bpb_over:
        ld a,0xFF
        ld (bp_n),a
        pop hl                  ; drop return into bp_build's second range call? (keep simple: finish)
        push hl
        ret

esc_found:
        ld h,0
        pop ix
        ret
; scan B codes from HL; Z set + L = index on hit
esc_scan:
        ld a,(es_mask)
        ld c,a
escs_grp:
        ld e,l
        ld a,l
        rrca
        rrca
        rrca
        and 0x1F
        add a,ES_GRP AND 0xFF
        ld l,a
        ld h,ES_GRP/256
        ld a,(hl)
        ld l,e
        ld h,ES_TC/256
        and c
        jp nz,escs_slots
        ; nothing of this mask in the group: skip to its end
        ld a,l
        and 7
        neg
        add a,8
        cp b
        jp nc,escs_none
        ld d,a
        ld a,b
        sub d
        ld b,a
        ld a,l
        add a,d
        ld l,a
        jp escs_grp
escs_slots:
        ld a,(hl)
        and c
        jp nz,escs_cand
escs_next:
        inc l
        dec b
        jp z,escs_none
        ld a,l
        and 7
        jp z,escs_grp
        jp escs_slots
escs_none:
        or 1                    ; NZ: none
        ret
escs_cand:
        ; record = ES_BASE + L*32
        push hl
        push bc
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,ES_BASE
        add hl,de
        ld de,(hb_self)
        or a
        sbc hl,de
        jp z,escs_miss
        add hl,de
        push hl
        pop ix
        call es_def
        ; x: l = x+ox ; r = l+hw ; need hb2_l < r && l < hb2_r
        ld l,(ix+ES_X+2)
        ld h,(ix+ES_X+3)
        ld a,(iy+3)
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de               ; l
        push hl
        ld e,(iy+5)
        ld d,(iy+6)
        add hl,de               ; r
        ex de,hl
        ld hl,(hb2_l)
        call scmp
        pop hl
        jp nc,escs_miss
        ld de,(hb2_r)
        call scmp
        jp nc,escs_miss
        ; y
        ld l,(ix+ES_Y+2)
        ld h,(ix+ES_Y+3)
        ld a,(iy+4)
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de               ; t
        push hl
        ld e,(iy+7)
        ld d,(iy+8)
        add hl,de               ; b
        ex de,hl
        ld hl,(hb2_t)
        call scmp
        pop hl
        jp nc,escs_miss
        ld de,(hb2_b)
        call scmp
        jp nc,escs_miss
        pop bc
        pop hl
        xor a                   ; Z: hit
        ret
escs_miss:
        pop bc
        pop hl
        jp escs_next

; es_draw: move, animate, countdown flags, area kill
es_draw:
        xor a
        ld (bp_valid),a
        ld hl,ES_AC
esd_scan:
        ld a,(hl)
        or a
        jp nz,esd_rec
esd_cont:
        inc l
        ld a,l
        cp ES_PHYS
        jp c,esd_scan
        ret
esd_rec:
        push hl
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,ES_BASE
        add hl,de
        push hl
        pop ix
        ld a,(ix+ES_MOV)
        or a
        jp z,esd_still
        ; x += vx ; y += vy ; vy += gy  (32-bit, byte pointers: record is X,Y,VX,VY,GY)
        push ix
        pop hl                  ; HL = &x
        ld d,h
        ld e,l
        ld a,e
        add a,ES_VX
        ld e,a
        jp nc,esd_m0
        inc d                   ; DE = &vx
esd_m0: ld a,(de)
        add a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de                  ; HL = &y, DE = &vy
        ld a,(de)
        add a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc de                  ; DE = &gy ; vy (DE-4)
        ex de,hl                ; HL = &gy, DE = &y+3
        ld a,e
        add a,ES_VY-ES_Y-3
        ld e,a
        jp nc,esd_m1
        inc d                   ; DE = &vy
esd_m1: ld a,(de)
        add a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(de)
        adc a,(hl)
        ld (de),a
esd_still:
        ; animation (chr < 2200 with wait)
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ld de,2200
        or a
        sbc hl,de
        jp nc,esd_noanim
        ld l,(ix+ES_DEF)
        ld h,(ix+ES_DEF+1)
        push hl
        pop iy
        ld a,(iy+0)              ; wait
        or a
        jp z,esd_noanim
        ld c,a
        ld a,(ix+ES_ANIM)
        inc a
        ld (ix+ES_ANIM),a
        cp c
        jp c,esd_noanim
        ld (ix+ES_ANIM),0
        ld a,(iy+1)
        ld (ix+ES_CHR),a
        ld a,(iy+2)
        ld (ix+ES_CHR+1),a
        call es_def_calc
esd_noanim:
        ; flag countdown (0x8400)
        ld a,(ix+ES_FLAG+1)
        and 0x84
        jp z,esd_area
        ld l,(ix+ES_FLAG)
        ld a,(ix+ES_FLAG+1)
        and 3
        ld h,a
        ld de,2
        push hl
        or a
        sbc hl,de
        pop hl
        jp nc,esd_count
        call es_kill
        jp esd_next
esd_count:
        dec hl
        ld (ix+ES_FLAG),l
        ld a,(ix+ES_FLAG+1)
        and 0xFC
        or h
        ld (ix+ES_FLAG+1),a
esd_area:
        ; kill if x < -96 || x > 640 || y < -96 || y > 480  <=>  (x+96) >u 736 || (y+96) >u 576
        ld l,(ix+ES_X+2)
        ld h,(ix+ES_X+3)
        ld de,96
        add hl,de
        ld de,737
        or a
        sbc hl,de
        jp nc,esd_kill
        ld l,(ix+ES_Y+2)
        ld h,(ix+ES_Y+3)
        ld de,96
        add hl,de
        ld de,577
        or a
        sbc hl,de
        jp c,esd_next
esd_kill:
        call es_kill
esd_next:
        pop hl
        jp esd_cont

; es_clear: all records inactive
es_clear:
        ld hl,ES_BASE
        ld de,ES_BASE+1
        ld bc,ES_PHYS*32-1
        ld (hl),0
        ldir
        ld hl,ES_TC
        ld de,ES_TC+1
        ld bc,ES_PHYS-1
        ld (hl),0
        ldir
        ld hl,ES_AC
        ld de,ES_AC+1
        ld bc,ES_PHYS-1
        ld (hl),0
        ldir
        ld hl,ES_GRP
        ld de,ES_GRP+1
        ld bc,31
        ld (hl),0
        ldir
        ret

; getters: IX -> HL = x int / y int
es_getx:
        ld l,(ix+ES_X+2)
        ld h,(ix+ES_X+3)
        ret
es_gety:
        ld l,(ix+ES_Y+2)
        ld h,(ix+ES_Y+3)
        ret
