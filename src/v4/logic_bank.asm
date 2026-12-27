; =============================================================================
; v4 logic bank (page 1 = 0x4000) - PC game logic, entered through the RAM
; trampoline of main.asm. Never calls the main bank.
; =============================================================================
        include "ram.inc"
        include "macros.inc"
v_ticks equ 0xEC9A
        org 0x4000
        jp game_tick            ; 4000
        jp new_game             ; 4003
        jp stage_init           ; 4006
        jp player_init          ; 4009
        jp continue_game        ; 400C
        jp stage_restart        ; 400F
        jp STG_JT+0             ; 4012 ending (stage-7 module): tally init
        jp STG_JT+3             ; 4015 tally tick
        jp STG_JT+6             ; 4018 ship init
        jp STG_JT+9             ; 401B ship tick
        jp STG_JT+12            ; 401E final screen tick
        jp STG_JT+15            ; 4021 final screen init

        include "math.asm"
        include "es.asm"
        include "map.asm"
        include "game.asm"
        include "player.asm"
        include "enemies.asm"
        include "init.asm"
        include "gen/stages.inc"
        include "gen/adir.inc"
        include "stage_jt.inc"
lg_end:
        IF lg_end > 0x8000
        .ERROR logic bank overflow
        ENDIF
        ds 0x8000-$,0xFF
; ---- data bank (page 2)
        include "gen/chrdef.inc"
; ---- stage module: jump table at STG_JT, then the stage logic (page-2 switches always restore the data bank)
        include "stage_selb.inc"
lgd_end:
        IF lgd_end > 0xC000
        .ERROR data bank overflow
        ENDIF
        ds 0xC000-$,0xFF
