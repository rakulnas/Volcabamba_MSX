; ---- stage 3 module (page 2): jump table, parameters, stage logic (compiled from FIX23)
        ds STG_JT-$,0
mod_jt:
        jp h3_scroll055
        jp h3_events587
        jp mod_ret              ; stars: stage 1 only
        jp s3_enemy
        jp mod_ret              ; switch605/606: stage 1 only
        jp mod_ret
        jp mod_ret              ; flame: stage 2 only
        jp h3_stage3_reset
        dw STAGE3_COLS,0,STAGE3_COLS
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        ds STG_JT+36-$,0
        include "gen/h3_taba.asm"
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret

; label_123 for stage 3: death first, then the AREA-3 routines, then the shared ones
s3_enemy:
        call enemy_load
        ENGET en_state
        ld de,1000
        call scmp
        jp nc,death365
        ld hl,(v_cur_i)
        call h3_stage3_enemy
        ld a,h
        or l
        ret nz
        ld hl,(v_cur_t)
        ld de,s3_ttab
s3e_l:  ld a,(de)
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
        jp nz,s3e_n
        ld a,b
        cp h
        jp nz,s3e_n
        ex de,hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)
s3e_n:  inc de
        inc de
        jp s3e_l
s3_ttab:
        dw 12,et_12, 99,et_99, 199,et_199, 300,et_300, 301,et_301, 302,et_302
        dw 0xFFFF

        include "s3_common.asm"
        include "gen/h3_far.inc"
        include "gen/h3.asm"
        include "en_handlers.asm"
