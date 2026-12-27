; =============================================================================
; v4 core - one logic tick (FIX23 main_loop.inc game_tick, label_051)
; Audio calls of the original are not logic and are left to the sound layer.
; =============================================================================

game_tick:
        ld hl,v_tickc
        inc (hl)
        xor a
        ld (bp_valid),a
        ld (v_npoke),a
        ld (v_ncopy),a
        ld (v_hull_req),a
        call scroll_tick
gtp_0:
        call stars082
gtp_1:
        call events_tick
gtp_2:
        call player096
gtp_3:
        ld hl,(v_boss_mode)
        ld a,h
        or l
        jp nz,gt_noscript
        ld hl,(v_script_tick4)
        ld a,h
        or l
        call z,script119
gt_noscript:
gtp_4:
        call enemies122
gtp_5:
        call bullets358
gtp_6:
        call timeover081
        call hud093
gtp_7:
        call es_draw
gtp_8:
        ; music fade (label_064) - keeps the original counter
        ld hl,(v_music_fade)
        bit 7,h
        jp z,gt_nofade
        ld hl,(v_lives)
        ld de,1
        call scmp
        jp c,gt_nofade
        ld hl,(v_music_fade)
        ld de,-40
        add hl,de
        ld (v_music_fade),hl
        ld de,-2299
        call scmp
        jp nc,gt_nofade
        ld hl,0
        ld (v_music_fade),hl
gt_nofade:
        xor a
        ld (v_se_played),a
        ld hl,(v_fx_timer)
        ld a,h
        or l
        jp z,gt_fx0
        bit 7,h
        jp nz,gt_fx0
        dec hl
        ld (v_fx_timer),hl
gt_fx0:
        ld hl,(v_anim8)
        ld (v_map_anim8),hl
        inc hl
        ld a,l
        cp 8
        jp c,gt_a8
        ld hl,0
gt_a8:
        ld (v_anim8),hl
        ld hl,(v_anim16)
        ld (v_map_anim16),hl
        inc hl
        ld a,l
        cp 16
        jp c,gt_a16
        ld hl,0
gt_a16:
        ld (v_anim16),hl
        ld hl,(v_boss_mode)
        ld a,h
        or l
        jp nz,gt_end
        ld hl,(v_script_tick4)
        inc hl
        ld a,l
        cp 4
        jp c,gt_st4
        ld hl,0
gt_st4:
        ld (v_script_tick4),hl
gt_end:
        jp apply_pokes

; ---------------------------------------------------------------- per-stage dispatch
scroll_tick:
        jp scroll053            ; stage 1 (other stages: v4 stage modules)
events_tick:
        jp events585

; ---------------------------------------------------------------- label_119/121 script
script119:
        ld hl,(v_script_end)
        ld a,h
        or l
        ret nz
s119_loop:
        call script_tok         ; HL = script[pos]
        ld de,-1
        or a
        sbc hl,de
        jp nz,s119_not_sep
        ld hl,(v_script_pos)
        inc hl
        ld (v_script_pos),hl
        ret
s119_not_sep:
        add hl,de               ; restore
        ld de,-2
        or a
        sbc hl,de
        jp nz,s119_spawn
        ld hl,1
        ld (v_script_end),hl
        ret
s119_spawn:
        ; spawn121(id, x, y, sc, hp, param) from 6 tokens
        ld hl,(v_script_pos)
        call script_tok_at
        ld (sp_id),hl
        ld hl,(v_script_pos)
        inc hl
        call script_tok_at
        ld (sp_x),hl
        ld hl,(v_script_pos)
        inc hl
        inc hl
        call script_tok_at
        ld (sp_y),hl
        ld hl,(v_script_pos)
        ld de,3
        add hl,de
        call script_tok_at
        ld (sp_sc),hl
        ld hl,(v_script_pos)
        ld de,4
        add hl,de
        call script_tok_at
        ld (sp_hp),hl
        ld hl,(v_script_pos)
        ld de,5
        add hl,de
        call script_tok_at
        ld (sp_param),hl
        call spawn121
        ld hl,(v_script_pos)
        ld de,6
        add hl,de
        ld (v_script_pos),hl
        jp s119_loop

sp_id    equ 0xEC60
sp_x     equ 0xEC62
sp_y     equ 0xEC64
sp_sc    equ 0xEC66
sp_hp    equ 0xEC68
sp_param equ 0xEC6A
v_script_bank equ 0xEC6C

script_tok:
        ld hl,(v_script_pos)
; HL = token index -> HL = s16 token (script in page-2 bank v_script_bank at 0x8000)
script_tok_at:
        add hl,hl
        ld a,h
        rlca
        rlca
        and 3
        ld b,a
        ld a,(v_script_bank)
        add a,b
        call set_bank2
        ld a,h
        and 0x3F
        or 0x80
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(v_data_bank)
        jp set_bank2

; spawn121: script spawn (sp_* already set)
spawn121:
        ld hl,100
        ld de,(sp_id)
        push hl
        ex de,hl
        ld de,100
        call scmp               ; id < 100 ?
        pop hl
        jp c,s121_low
        ld hl,120
s121_low:
        call es_new
        ld a,l
        cp 140
        ret nc
        ; id == 99 && stone_got[param] -> skip
        push hl
        ld hl,(sp_id)
        ld de,99
        or a
        sbc hl,de
        jp nz,s121_ok
        ld hl,(sp_param)
        ld de,v_stone_got
        add hl,de
        ld a,(hl)
        or a
        jp z,s121_ok
        pop hl
        ret
s121_ok:
        pop hl
        jp spawn_common

; spawn349(id, x, y, sc, hp, param) from code (sp_* set) ; preserves IX
spawn349:
        push ix
        ld hl,(sp_id)
        ld de,100
        call scmp
        ld hl,100
        jp c,s349_n
        ld hl,(sp_id)
        ld de,500
        call scmp
        ld hl,120
        jp c,s349_n
        ld hl,137
s349_n:
        call es_new
        ld a,l
        cp 140
        jp nc,s349_drop
        call spawn_common
s349_drop:
        pop ix
        ret

; HL = es index (100..139): es_set(n, x, y, 1000); en_* fields
spawn_common:
        push hl
        call es_ptr
        ld hl,(sp_x)
        ld de,(sp_y)
        ld bc,1000
        call es_set
        pop hl
        ld de,-100
        add hl,de
        add hl,hl
        ld (sc_off),hl
        ld de,en_state
        add hl,de
        ld (hl),1
        inc hl
        ld (hl),0
        ld hl,(sc_off)
        ld de,en_type
        add hl,de
        ld de,(sp_id)
        ld (hl),e
        inc hl
        ld (hl),d
        ld hl,(sc_off)
        ld de,en_score
        add hl,de
        ld de,(sp_sc)
        ld (hl),e
        inc hl
        ld (hl),d
        ld hl,(sc_off)
        ld de,en_hp
        add hl,de
        ld de,(sp_hp)
        ld (hl),e
        inc hl
        ld (hl),d
        ld hl,(sc_off)
        ld de,en_param
        add hl,de
        ld de,(sp_param)
        ld (hl),e
        inc hl
        ld (hl),d
        ret
sc_off   equ 0xEC6E

; macro-like helper: set sp_* from constants then spawn349
; usage: ld hl,id / x / y / sc / hp / param in sp_* then call spawn349

; ---------------------------------------------------------------- label_093 (logic part)
hud093:
        ; if score >= next_extend: lives++, next_extend += 50000
        ld hl,(v_score+2)
        ld de,(v_next_extend+2)
        call scmp
        jp c,h93_hi
        jp nz,h93_ext
        ld hl,(v_score)
        ld de,(v_next_extend)
        or a
        sbc hl,de
        jp c,h93_hi
h93_ext:
        ld hl,(v_lives)
        inc hl
        ld (v_lives),hl
        ld hl,(v_next_extend)
        ld de,50000 & 0xFFFF
        add hl,de
        ld (v_next_extend),hl
        ld hl,(v_next_extend+2)
        ld de,50000 >> 16
        adc hl,de
        ld (v_next_extend+2),hl
h93_hi:
        ; hiscore = max(hiscore, score)
        ld hl,(v_score+2)
        ld de,(v_hiscore+2)
        call scmp
        ret c
        jp nz,h93_set
        ld hl,(v_score)
        ld de,(v_hiscore)
        or a
        sbc hl,de
        ret c
        ret z
h93_set:
        ld hl,(v_score)
        ld (v_hiscore),hl
        ld hl,(v_score+2)
        ld (v_hiscore+2),hl
        ret

; score += HL (s16, positive)
add_score:
        ld de,(v_score)
        add hl,de
        ld (v_score),hl
        ld hl,(v_score+2)
        ld de,0
        adc hl,de
        ld (v_score+2),hl
        ret

; add_copy(gfx = BC, x = HL, y = DE)  (render list, max 16)
add_copy:
        ld a,(v_ncopy)
        cp 16
        ret nc
        push hl
        push de
        ld l,a
        inc a
        ld (v_ncopy),a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de
        add hl,hl               ; *6
        ld de,v_copyl
        add hl,de
        ld (hl),c
        inc hl
        ld (hl),b
        inc hl
        pop de
        ex (sp),hl              ; HL = x, stack = ptr
        ex de,hl                ; DE = x, HL = y
        ex (sp),hl              ; HL = ptr, stack = y
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        pop de
        ld (hl),e
        inc hl
        ld (hl),d
        ret

; label_081: timeover_vis = boss_mode >= 2 && boss_death_t < 64 && (boss_death_t % 16) < 10 && boss_timer <= 0
timeover081:
        xor a
        ld (v_timeover_vis),a
        ld hl,(v_boss_mode)
        ld de,2
        call scmp
        ret c
        ld hl,(v_boss_death_t)
        ld de,64
        call scmp
        ret nc
        ld a,l
        and 15
        cp 10
        ret nc
        ld hl,(v_boss_timer)
        ld de,1
        call scmp
        ret nc
        ld a,1
        ld (v_timeover_vis),a
        ret
