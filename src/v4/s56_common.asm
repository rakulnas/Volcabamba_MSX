; ---- stage 5/6 helpers shared by all code banks
        include "gen/h56_vars.inc"

; stage56_poke_text with a run-time offset: HL = offset (u16), BC = tile -> poke(off/89, (off%89)/4, tile)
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

; switch605/606 (label_605/606 of stage 1, reused by AREA-4 plugs)
switch605:
        ld hl,1
        ld (v_waterfall1_off),hl
        ld hl,372
        jp sw60x
switch606:
        ld hl,1
        ld (v_waterfall2_off),hl
        ld hl,381
sw60x:  ld b,5
sw60x_l:
        push bc
        push hl
        ld de,0
        ld bc,189
        call poke
        pop hl
        inc hl
        pop bc
        djnz sw60x_l
        ret
