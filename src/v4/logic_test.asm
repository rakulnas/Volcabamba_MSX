; =============================================================================
; v4 logic test cartridge: runs the PC game logic headless (no video) so the
; emulator trace can be compared tick by tick with the oracle.
; ASCII16: bank 0 = this code (page 1); page 2 = data banks.
;   bank 1 attr (1024), bank 2 script, bank 3.. map
; =============================================================================
        include "ram.inc"
        include "macros.inc"

ENASLT  equ 0x0024
RSLREG  equ 0x0138
EXPTBL  equ 0xFCC1


BANK_DATA       equ 1
BANK_ATTR       equ 3
BANK_SCRIPT     equ 2
BANK_MAP        equ 4
v_ticks         equ 0xEC9A

        org 0x4000
        db "AB"
        dw init
        ds 12,0

init:
        di
        call enable_cart_page2
        ; clear work RAM
        ld hl,0xC000
        ld de,0xC001
        ld bc,0x1FFF
        ld (hl),0
        ldir
        ld hl,0xE100
        ld de,0xE101
        ld bc,0x0DFF
        ld (hl),0
        ldir
        ld a,BANK_DATA
        ld (v_data_bank),a
        call set_bank2
        ; new game (GAME_run label_037)
        ld hl,TEST_STAGE
        ld (v_stage),hl
        ld hl,3
        ld (v_lives),hl
        ld hl,20000
        ld (v_next_extend),hl
        ld hl,39600
        ld (v_hiscore),hl
        ld hl,INV
        ld (v_cheat_invincible),hl
        ld hl,1
        ld (v_rng),hl
        ld hl,star_init
        ld de,v_star_x
        ld bc,42
        ldir
        call es_clear
        call player_init
        call stage_init
        ld hl,0
        ld (v_ticks),hl
        ld hl,12345
        ld (in_r),hl
main_loop:
        IF INMODE EQ 2
        ; r = r*25173+13849 every 8 ticks ; stick = (r>>8)&31 ; dirbtn = ((r>>3)&63)==0
        ld a,(v_ticks)
        and 7
        jp nz,ml_r2
        ld hl,(in_r)
        ld de,25173
        call mul16_lo
        ld de,13849
        add hl,de
        ld (in_r),hl
ml_r2:
        ld hl,(in_r)
        ld a,h
        and 31
        ld l,a
        ld h,0
        ld (v_stick),hl
        ld hl,(in_r)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        and 63
        ld hl,0
        jp nz,ml_r3
        inc l
ml_r3:
        ld (v_dirbtn),hl
        ELSE
        IF INMODE
        ; stick = pat[(t>>5)&15] | ((t&4)==0 ? 16 : 0) ; dirbtn = (t&255)==100
        ld hl,(v_ticks)
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        and 15
        ld e,a
        ld d,0
        ld hl,in_pat
        add hl,de
        ld e,(hl)
        ld a,(v_ticks)
        and 4
        jp nz,ml_nf
        ld a,e
        or 16
        ld e,a
ml_nf:
        ld (v_stick),de
        ld hl,0
        ld a,(v_ticks)
        cp 100
        jp nz,ml_nd
        inc l
ml_nd:
        ld (v_dirbtn),hl
        ELSE
        ld hl,16
        ld (v_stick),hl
        ld hl,0
        ld (v_dirbtn),hl
        ENDIF
        ENDIF
        call game_tick
tick_done:
        ld hl,(v_ticks)
        inc hl
        ld (v_ticks),hl
        ld hl,(v_stage_clear)
        ld a,h
        or l
        jp nz,game_end
        ld hl,(v_pl_state)
        ld de,1070
        call scmp
        jp nc,game_end
        jp main_loop
game_end:
        jp game_end

in_r    equ 0xEC9E
; HL = low 16 bits of HL*DE
mul16_lo:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
m16l:   add hl,hl
        ex de,hl
        add hl,hl
        ex de,hl
        jp nc,m16n
        add hl,bc
m16n:   dec a
        jp nz,m16l
        ret
in_pat: db 0,4,6,2,3,1,9,8,12,4,0,5,10,8,2,0
star_init:
        dw 472,152,328,224,544,188,176,400,288,128,504,240,352,176,480,64,288,416,152,288,472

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
        ; stage 1 tables
        ld hl,STAGE1_COLS
        ld (v_map_cols),hl
        ld hl,340
        ld (v_ram_col0),hl
        ld hl,504
        ld (v_ram_col1),hl
        ld a,BANK_MAP
        ld (v_map_bank),a
        ld a,BANK_SCRIPT
        ld (v_script_bank),a
        ld a,BANK_ATTR
        call set_bank2
        ld hl,0x8000
        ld de,ATTR_TAB
        ld bc,1024
        ldir
        ld a,BANK_DATA
        jp set_bank2

; page 2 = cartridge slot (same as page 1)
enable_cart_page2:
        call RSLREG
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,EXPTBL
        add hl,bc
        ld a,(hl)
        and 0x80
        or c
        ld c,a
        inc l
        inc l
        inc l
        inc l
        ld a,(hl)
        and 0x0C
        or c
        ld h,0x80
        jp ENASLT

        include "math.asm"
        include "es.asm"
        include "map.asm"
        include "game.asm"
        include "player.asm"
        include "enemies.asm"
        include "stage1.asm"
        include "s1_enemies.asm"
        include "gen/stages.inc"
code_end:
        IF code_end > 0x8000
        .ERROR bank 0 overflow
        ENDIF
        ds 0x8000-$,0xFF
; ---- bank 1 (page 2 data bank)
        include "gen/chrdef.inc"
        include "gen/adir.inc"
data_end:
        IF data_end > 0xC000
        .ERROR data bank overflow
        ENDIF
        ds 0xC000-$,0xFF
