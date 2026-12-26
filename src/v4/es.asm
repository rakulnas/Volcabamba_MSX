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
        ld h,ES_TC/256
esf_loop:
        ld a,(hl)
        and c
        jp nz,esf_found
        inc l
        djnz esf_loop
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
        push ix
        pop hl
        ld (hb_self),hl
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
        ; x += vx
        ld l,(ix+ES_X)
        ld h,(ix+ES_X+1)
        ld e,(ix+ES_VX)
        ld d,(ix+ES_VX+1)
        add hl,de
        ld (ix+ES_X),l
        ld (ix+ES_X+1),h
        ld l,(ix+ES_X+2)
        ld h,(ix+ES_X+3)
        ld e,(ix+ES_VX+2)
        ld d,(ix+ES_VX+3)
        adc hl,de
        ld (ix+ES_X+2),l
        ld (ix+ES_X+3),h
        ; y += vy
        ld l,(ix+ES_Y)
        ld h,(ix+ES_Y+1)
        ld e,(ix+ES_VY)
        ld d,(ix+ES_VY+1)
        add hl,de
        ld (ix+ES_Y),l
        ld (ix+ES_Y+1),h
        ld l,(ix+ES_Y+2)
        ld h,(ix+ES_Y+3)
        ld e,(ix+ES_VY+2)
        ld d,(ix+ES_VY+3)
        adc hl,de
        ld (ix+ES_Y+2),l
        ld (ix+ES_Y+3),h
        ; vy += gy
        ld l,(ix+ES_VY)
        ld h,(ix+ES_VY+1)
        ld e,(ix+ES_GY)
        ld d,(ix+ES_GY+1)
        add hl,de
        ld (ix+ES_VY),l
        ld (ix+ES_VY+1),h
        ld l,(ix+ES_VY+2)
        ld h,(ix+ES_VY+3)
        ld e,(ix+ES_GY+2)
        ld d,(ix+ES_GY+3)
        adc hl,de
        ld (ix+ES_VY+2),l
        ld (ix+ES_VY+3),h
esd_still:
        ; animation (chr < 2200 with wait)
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ld de,2200
        or a
        sbc hl,de
        jp nc,esd_noanim
        call es_def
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
