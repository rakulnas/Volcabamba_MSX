; ---- stage 4 module (page 2): jump table, parameters, stage logic (compiled from FIX23)
        ds STG_JT-$,0
mod_jt:
        jp h4_scroll056
        jp h4_events588
        jp mod_ret              ; stars: stage 1 only
        jp s4_enemy
        jp mod_ret              ; switch605/606: stage 1 only
        jp mod_ret
        jp mod_ret              ; flame: stage 2 only
        jp h4_stage4_reset
        dw STAGE4_COLS,0,STAGE4_COLS
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        ds STG_JT+36-$,0
        include "gen/h4_taba.asm"
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret

; label_123 for stage 4: death first, then the AREA-3 routines, then the shared ones
s4_enemy:
        call enemy_load
        ld hl,(v_cur_i)
        call h4_stage4_enemy
        ld a,h
        or l
        ret nz
        ld hl,(v_cur_t)
        ld de,s4_ttab
s4e_l:  ld a,(de)
        inc de
        ld c,a
        ld a,(de)
        inc de
        ld b,a
        and c
        cp 0xFF
        ret z
        ld a,c
        cp l
        jp nz,s4e_n
        ld a,b
        cp h
        jp nz,s4e_n
        ex de,hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)
s4e_n:  inc de
        inc de
        jp s4e_l
s4_ttab:
        dw 12,et_12, 99,et_99, 199,et_199, 300,et_300, 301,et_301, 302,et_302
        dw 0xFFFF

        include "s4_common.asm"
        include "gen/h4_far.inc"
        include "gen/h4.asm"
        include "en_handlers.asm"
