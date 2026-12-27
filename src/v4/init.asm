; =============================================================================
; v4 - new game / stage init (logic part of label_037 / label_040 / label_049)
; =============================================================================
star_init:
        dw 472,152,328,224,544,188,176,400,288,128,504,240,352,176,480,64,288,416,152,288,472

; stage_restart (label_697 -> label_039/040): next stage, score / lives kept
stage_restart:
        call es_clear
        call player_init
        jp stage_init

; continue_game (label_038 after CONTINUE): score/lives/extend/stones reset, same stage restarts
continue_game:
        ld hl,3
        ld (v_lives),hl
        ld hl,0
        ld (v_score),hl
        ld (v_score+2),hl
        ld (v_next_extend+2),hl
        ld hl,20000
        ld (v_next_extend),hl
        ld hl,v_stone_got
        ld de,v_stone_got+1
        ld bc,29
        ld (hl),0
        ldir
        call es_clear
        call player_init
        jp stage_init

; new_game: stage = 1, lives = 3, score = 0 (keeps hiscore)
new_game:
        ld hl,3
        ld (v_lives),hl
        ld hl,0
        ld (v_score),hl
        ld (v_score+2),hl
        ld (v_deaths),hl
        ld (v_next_extend+2),hl
        ld hl,20000
        ld (v_next_extend),hl
        ld hl,v_stone_got
        ld de,v_stone_got+1
        ld bc,29
        ld (hl),0
        ldir
        ld hl,star_init
        ld de,v_star_x
        ld bc,42
        ldir
        call es_clear
        call player_init
        jp stage_init

; label_040 / 049 (logic part)
stage_init:
        ld hl,0
        ld (v_map_anim16),hl
        ld (v_map_anim8),hl
        ld (v_fx_timer),hl
        ld (v_scroll_col),hl
        ld (v_scroll_sub),hl
        ld (v_anim8),hl
        ld (v_anim16),hl
        ld (v_script_tick4),hl
        ld (v_script_end),hl
        ld (v_stone_popup),hl
        ld (v_music_fade),hl
        ld (v_stage_clear),hl
        ld (v_boss_mode),hl
        ld (v_boss_death_t),hl
        ld (v_boss_pat),hl
        ld (v_boss_pat_t),hl
        ld (v_boss_timer),hl
        ld (v_script_pos),hl
        ld (v_intro_t),hl
        ld (v_fall_t),hl
        ld (v_waterfall1_off),hl
        ld (v_waterfall2_off),hl
        ld (v_loop_off),hl
        ld (v_gate_close_step),hl
        ld (v_gate_open_step),hl
        ld (v_npoke),hl
        ld (v_nstore),hl
        call va_clear
        ld hl,PCOLBIT
        ld de,PCOLBIT+1
        ld bc,127
        ld (hl),0
        ldir
        ld a,0
        ld (v_se_played),a
        ld hl,8
        ld (v_scroll_speed),hl
        ld hl,176
        ld (v_intro_mx),hl
        ld hl,168
        ld (v_intro_my),hl
        ld hl,32
        ld (v_fall_x),hl
        ld hl,264
        ld (v_fall_y),hl
        ld hl,-2000
        ld (v_fall_vol),hl
        ld hl,80
        ld (v_water_y),hl
        ld hl,en_state
        ld de,en_state+1
        ld bc,400-1
        ld (hl),0
        ldir
        ; stage tables from the module (page 2 = this stage's data bank)
        ld hl,(STG_PARAMS)
        ld (v_map_cols),hl
        ld hl,(STG_PARAMS+2)
        ld (v_ram_col0),hl
        ld hl,(STG_PARAMS+4)
        ld (v_ram_col1),hl
        ld a,(STG_PARAMS+6)
        ld (v_map_bank),a
        ld a,(STG_PARAMS+7)
        ld (v_script_bank),a
        ld a,(STG_PARAMS+8)
        call set_bank2
        ld hl,0x8000            ; pack the 1024 attrs into nibbles
        ld de,ATTR_TAB
        ld bc,512
ia_pack:
        ld a,(hl)
        inc hl
        push bc
        ld c,a
        ld a,(hl)
        inc hl
        rlca
        rlca
        rlca
        rlca
        or c
        pop bc
        ld (de),a
        inc de
        dec bc
        ld a,b
        or c
        jp nz,ia_pack
        ld a,(v_data_bank)
        call set_bank2
        jp STG_RESET

