; ---- stage 6 module (page 2): jump table, parameters, stage logic (compiled from FIX23)
        ds STG_JT-$,0
mod_jt:
        jp h56_scroll058
        jp s6_events
        jp mod_ret              ; stars: stage 1 only
        jp s6_enemy
        jp mod_ret              ; switch605/606: stage 1 only
        jp mod_ret
        jp mod_ret              ; flame: stage 2 only
        jp h56_stage56_reset
        dw STAGE6_COLS,0,STAGE6_COLS
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        ds STG_JT+36-$,0
        include "gen/h56_taba.asm"
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret
; label_584 then background_tick (label_085/087)
s6_events:
        call h56_events590
        jp h56_background_tick

; label_123 for stage 6: death first, then the AREA-3 routines, then the shared ones
s6_enemy:
        call enemy_load
        ld hl,(v_cur_i)
        call h56_stage56_enemy
        ld a,h
        or l
        ret nz
        ld hl,(v_cur_t)
        ld de,s6_ttab
s6e_l:  ld a,(de)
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
        jp nz,s6e_n
        ld a,b
        cp h
        jp nz,s6e_n
        ex de,hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)
s6e_n:  inc de
        inc de
        jp s6e_l
s6_ttab:
        dw 12,et_12, 99,et_99, 100,et_100, 199,et_199, 300,et_300, 301,et_301, 302,et_302
        dw 0xFFFF

        include "s56_common.asm"
        include "gen/h56_far.inc"
        include "gen/h56.asm"
        include "en_handlers.asm"
