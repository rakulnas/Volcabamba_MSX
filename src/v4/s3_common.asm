; ---- stage 3 helpers shared by both code banks
        include "gen/h3_vars.inc"
HEBI_COUNT equ 1315
; hebi path tables live in their own bank (page-1 far read)
far_hebi_x:
        add hl,hl
        ld de,0x8000
        add hl,de
        ld b,BANK_HEBI
        jp far_read_word
far_hebi_y:
        add hl,hl
        ld de,0x8000+HEBI_COUNT*2
        add hl,de
        ld b,BANK_HEBI
        jp far_read_word

; stage3_poke_text with a run-time offset: HL = offset (u16), BC = tile -> poke(off/89, (off%89)/4, tile)
h_poke_text:
        push bc
        ld c,89
        call udiv16_8           ; HL = col, A = off % 89
        srl a
        srl a
        ld e,a
        ld d,0
        pop bc
        jp poke

; stage3_bullet(chr = h_t2, x = h_t0, y = h_t1, aimoff = h_t3, speed/100 = A)
h_bullet:
        ld (h_t4),a
        ld hl,0
        call es_new
        ld a,h
        or a
        ret nz
        ld a,l
        cp 20
        ret nc
        call es_ptr
        ld hl,(h_t0)
        ld de,(h_t1)
        ld bc,(h_t2)
        call es_set
        ld hl,0
        ld (aim_k),hl
        ld a,(h_t4)
        ld l,a
        ld (aim_k+2),hl
        ld hl,(v_pl_x)
        ld de,(h_t3)
        add hl,de
        push hl
        ld hl,(v_pl_y)
        add hl,de
        ex de,hl
        pop hl
        call es_aim
        ld de,64
        jp es_type

