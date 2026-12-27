; =============================================================================
; v4 - Fase 2 (FIX23 stage2_events.inc): label_054 scroll, label_428 boss,
; label_586 events (bubbles, gates, rising water, boss death), label_591 flame
; =============================================================================

; label_428
boss428:
        ld hl,1
        ld (v_boss_mode),hl
        ld hl,0
        ld (v_boss_death_t),hl
        ld hl,506
        ld (sp_id),hl
        ld hl,576
        ld (sp_x),hl
        ld hl,192
        ld (sp_y),hl
        ld hl,10000
        ld (sp_sc),hl
        ld hl,1000
        ld (sp_hp),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
        ld hl,1314
        ld (v_boss_timer),hl
        ret

; label_054
scroll054:
        ld hl,8
        ld a,(v_scroll_col+1)
        or a
        jp nz,s054_sp
        ld a,(v_scroll_col)
        cp 185
        jp c,s054_sp
        ld hl,6
        jp z,s054_sp
        ld hl,4
        cp 186
        jp z,s054_sp
        ld hl,2
s054_sp:
        ld a,(v_scroll_col+1)
        or a
        jp z,s054_s2
        ld hl,2                 ; scroll_col >= 256 -> >= 187
s054_s2:
        ld (v_scroll_speed),hl
        ld hl,(v_scroll_sub)
        inc hl
        ld de,(v_scroll_speed)
        call scmp
        jp c,s054_w
        ld hl,(v_scroll_col)
        inc hl
        ld (v_scroll_col),hl
        ld hl,0
s054_w: ld (v_scroll_sub),hl
        ; music fade at column 162 (sound layer only)
        ld a,h
        or l
        jp nz,s054_lp
        ld hl,(v_scroll_col)
        ld de,162
        or a
        sbc hl,de
        jp nz,s054_lp
        ld hl,-1
        ld (v_music_fade),hl
s054_lp:
        ; endless sea loop: col >= 820 -> 788, loop_off += 32
        ld hl,(v_scroll_col)
        ld de,820
        call scmp
        jp c,s054_b
        ld hl,788
        ld (v_scroll_col),hl
        ld hl,(v_loop_off)
        ld de,32
        add hl,de
        ld (v_loop_off),hl
s054_b: ld hl,(v_script_end)
        ld a,h
        or l
        ret z
        ld hl,(v_boss_mode)
        ld a,h
        or l
        ret nz
        jp boss428

; label_607 bubbles
b607_x: dw 352,472,160,420,92,320,128,544
bubbles607:
        ld hl,(v_scroll_sub)
        ld de,4
        or a
        sbc hl,de
        ret nz
        ld a,(v_scroll_col)
        and 3
        ret nz                  ; col % 4 (col >= 0)
        ld a,(v_scroll_col)
        and 31
        rrca
        rrca                    ; k/4 = 0..7
        and 7
        add a,a
        ld e,a
        ld d,0
        ld hl,b607_x
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        push de
        ld hl,35
        call es_new
        call es_ptr
        pop hl
        ld de,416
        ld bc,148
        call es_set
        ld a,32
        ESADIR adir_400
        ESTYPE 256
        ret

; label_608/609 bubbles reaching the surface
bubbles608:
        ld hl,(v_water_y)
        ld de,81
        call scmp
        ret c                   ; water_y <= 80
        ld hl,35
        ld (b608_from),hl
b608_l: ld de,256
        ld hl,(b608_from)
        call es_find
        bit 7,h
        ret nz
        push hl
        call es_ptr
        call es_gety
        ex de,hl
        ld hl,(v_water_y)
        ld bc,8
        add hl,bc               ; water_y + 8
        ex de,hl                ; HL = y, DE = water_y + 8
        inc de
        call scmp               ; y < water_y + 9  <=> y <= water_y + 8
        call c,es_kill
        pop hl
        inc hl
        ld (b608_from),hl
        ld de,50
        call scmp
        jp c,b608_l
        ret
b608_from equ 0xC272

; gate pokes: HL = col0, IY = 4x5 words
gate_pokes:
        ld (gp_col),hl
        ld b,4
gpk_c:  push bc
        ld c,5
        ld de,8
gpk_r:  push bc
        push de
        ld hl,(gp_col)
        ld c,(iy+0)
        ld b,(iy+1)
        call poke
        pop de
        inc de
        inc iy
        inc iy
        pop bc
        dec c
        jp nz,gpk_r
        ld hl,(gp_col)
        inc hl
        ld (gp_col),hl
        pop bc
        djnz gpk_c
        ret
gp_col  equ 0xC274

g610_st:
        dw 138,0,0,0,0, 139,0,0,0,0, 0,0,0,0,148, 0,0,0,0,149
        dw 128,138,0,0,0, 129,139,0,0,0, 0,0,0,148,158, 0,0,0,149,159
        dw 118,128,138,0,0, 119,129,139,0,0, 0,0,148,158,168, 0,0,149,159,169
        dw 108,118,128,138,0, 109,119,129,139,0, 0,148,158,168,178, 0,149,159,169,179
        dw 98,108,118,128,138, 99,109,119,129,139, 148,158,168,178,188, 149,159,169,179,189
g613_st:
        dw 108,118,128,138,0, 109,119,129,139,0, 0,148,158,168,178, 0,149,159,169,179
        dw 118,128,138,0,0, 119,129,139,0,0, 0,0,148,158,168, 0,0,149,159,169
        dw 128,138,0,0,0, 129,139,0,0,0, 0,0,0,148,158, 0,0,0,149,159
        dw 138,0,0,0,0, 139,0,0,0,0, 0,0,0,0,148, 0,0,0,0,149
        dw 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0

; label_610 / label_613: HL = &step var, DE = table, BC = col0
gate_step:
        push hl
        push de
        push bc
        ld hl,(v_scroll_sub)
        ld de,4
        or a
        sbc hl,de
        jp nz,gs_out
        ld a,(v_scroll_col)
        and 1
        jp nz,gs_out
        pop bc
        pop de
        pop hl
        push hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; step
        ld a,h
        or a
        jp nz,gs_inc
        ld a,l
        cp 5
        jp nc,gs_inc
        ; IY = table + step*40
        push bc
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl               ; *8
        push hl
        add hl,hl
        add hl,hl               ; *32
        pop bc
        add hl,bc               ; *40
        add hl,de
        push hl
        pop iy
        pop hl                  ; col0
        call gate_pokes
gs_inc: pop hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc de
        ld (hl),d
        dec hl
        ld (hl),e
        ret
gs_out: pop bc
        pop de
        pop hl
        ret

; label_611/612 rising water surface + splash
water611:
        ; add_copy(anim8 <= 3 ? 2104 : 2105, 64, water_y)
        ld bc,2104
        ld a,(v_anim8)
        cp 4
        jp c,w611_c
        inc bc
w611_c: ld hl,64
        ld de,(v_water_y)
        call add_copy
        ; splash es 49 while pl_y in water_y-14 .. water_y+2
        ESN 49
        ld hl,(v_water_y)
        ld de,-14
        add hl,de
        ex de,hl
        ld hl,(v_pl_y)
        call scmp
        jp c,w611_k             ; pl_y < water_y - 14
        ld hl,(v_water_y)
        inc hl
        inc hl
        inc hl
        ex de,hl
        ld hl,(v_pl_y)
        call scmp
        jp nc,w611_k            ; pl_y > water_y + 2
        ld bc,168
        ld a,(v_anim8)
        and 2
        jp z,w611_s
        ld bc,169
w611_s: ld hl,(v_water_y)
        ld de,-12
        add hl,de
        ex de,hl
        ld hl,(v_pl_x)
        push de
        ld de,-12
        add hl,de
        pop de
        call es_set
        jp w611_r
w611_k: call es_kill
w611_r: ld a,(v_anim8)
        and 1
        ret nz
        ld hl,(v_water_y)
        inc hl
        inc hl
        ld de,385
        call scmp
        jp c,w611_w
        ld hl,384
w611_w: ld (v_water_y),hl
        ret

; label_470/471 boss destroyed
b470_t: dw 4,8,12,16,20,24,28,32,36,40,44
b470_x: dw 320,128,480,368,96,416,288,192,496,128,320
b470_y: dw 112,320,80,336,112,208,272,80,280,320,112
boss470:
        ld b,11
        ld c,0
b470_l: push bc
        ld a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,b470_t
        add hl,de
        push de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(v_boss_death_t)
        or a
        sbc hl,de
        pop de
        jp nz,b470_n
        ld hl,b470_x
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (sp_x),hl
        ld hl,b470_y
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (sp_y),hl
        ld hl,302
        ld (sp_id),hl
        ld hl,0
        ld (sp_sc),hl
        ld (sp_param),hl
        inc hl
        ld (sp_hp),hl
        call spawn349
b470_n: pop bc
        inc c
        djnz b470_l
        ld hl,(v_boss_death_t)
        ld de,96
        or a
        sbc hl,de
        jp nz,b470_i
        ld hl,1
        ld (v_stage_clear),hl
b470_i: ld hl,(v_boss_death_t)
        inc hl
        ld (v_boss_death_t),hl
        ret

; label_586
events586:
        ld hl,(v_scroll_col)
        ld de,72
        call scmp
        jp c,e586_1
        ld de,81
        call scmp
        jp nc,e586_1
        ld hl,v_gate_close_step
        ld de,g610_st
        ld bc,83
        call gate_step
e586_1: ld hl,(v_scroll_col)
        ld de,127
        call scmp
        call c,bubbles607
        ld hl,(v_scroll_col)
        ld de,131
        call scmp
        call c,bubbles608
        ld hl,(v_scroll_col)
        ld de,92
        call scmp
        jp c,e586_2
        ld de,131
        call scmp
        call c,water611
e586_2: ld hl,(v_scroll_col)
        ld de,131
        or a
        sbc hl,de
        jp nz,e586_3
        ESN 49
        call es_kill
e586_3: ld hl,(v_scroll_col)
        ld de,150
        call scmp
        jp c,e586_4
        ld de,159
        call scmp
        jp nc,e586_4
        ld hl,v_gate_open_step
        ld de,g613_st
        ld bc,165
        call gate_step
e586_4: ld hl,(v_boss_mode)
        ld de,2
        call scmp
        ret c
        jp boss470

; label_591 turbo flame behind the fighter (cols 185..186), killed at 187
flame591:
        ld hl,(v_scroll_col)
        ld de,185
        or a
        sbc hl,de
        jp z,f591_on
        dec hl
        ld a,h
        or l
        jp z,f591_on
        dec hl
        ld a,h
        or l
        ret nz
        ESN 51
        jp es_kill
f591_on:
        ESN 51
        ld a,(v_anim8)
        and 1
        jp nz,es_kill
        ld hl,(v_pl_x)
        ld de,-32
        add hl,de
        ld de,(v_pl_y)
        ld bc,3
        jp es_set
