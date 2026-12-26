; =============================================================================
; v4 - Stage 1 (FIX23 stage1_events.inc + enemies.inc stage-1 types + Kraken)
; =============================================================================

; label_427
boss427:
        ld hl,1
        ld (v_boss_mode),hl
        ld hl,0
        ld (v_boss_death_t),hl
        ld hl,500
        ld (sp_id),hl
        ld hl,528
        ld (sp_x),hl
        ld hl,232
        ld (sp_y),hl
        ld hl,10000
        ld (sp_sc),hl
        ld hl,700
        ld (sp_hp),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
        ld hl,1394
        ld (v_boss_timer),hl
        ret

; label_053
scroll053:
        ld hl,(v_boss_mode)
        ld a,h
        or l
        ret nz
        ld hl,(v_scroll_sub)
        inc hl
        ld de,(v_scroll_speed)
        call scmp
        jp c,s53_sub
        ld hl,(v_scroll_col)
        inc hl
        ld (v_scroll_col),hl
        ld hl,0
s53_sub:
        ld (v_scroll_sub),hl
        ld a,h
        or l
        jp nz,s53_boss
        ld hl,(v_scroll_col)
        ld de,454
        or a
        sbc hl,de
        jp nz,s53_boss
        ld hl,-1
        ld (v_music_fade),hl
s53_boss:
        ld hl,(v_scroll_col)
        ld de,471
        call scmp
        ret c
        jp boss427

; label_082 stars (18 of 21)
star_fast:
        db 0,1,0,0,1,1,0,1,0,0,1,0,1,1,0,0,1,0,1,0,1
stars082:
        ld a,(v_stage)
        cp 1
        ret nz
        ld hl,v_star_x
        ld de,star_fast
        ld b,18
st82_loop:
        ld a,(de)
        or a
        jp nz,st82_move
        ld a,(v_anim8)
        and 1
        jp nz,st82_next
st82_move:
        push de
        ld e,(hl)
        inc hl
        ld d,(hl)
        dec de
        dec de
        ; if < 64 -> 574
        ld a,d
        bit 7,a
        jp nz,st82_wrap
        or a
        jp nz,st82_ok
        ld a,e
        cp 64
        jp nc,st82_ok
st82_wrap:
        ld de,574
st82_ok:
        ld (hl),d
        dec hl
        ld (hl),e
        pop de
st82_next:
        inc hl
        inc hl
        inc de
        djnz st82_loop
        ret

; ---------------------------------------------------------------- label_593 prologue (logic)
prologue593:
        ld hl,12
        ld (v_pl_state),hl
        call pr_hull
        ld hl,(v_intro_t)
        ; m = intro_t % 6 (intro_t >= 0)
        ld c,6
        call udiv16_8           ; A = remainder
        ld (pr_m),a
        ld hl,(v_intro_t)
        ld de,84
        call scmp
        jp c,pr_no_move
        ld a,(pr_m)
        cp 5
        jp nz,pr_clamp
        ld hl,(v_intro_mx)
        ld de,-16
        add hl,de
        ld (v_intro_mx),hl
        ld hl,(v_intro_my)
        ld de,16
        add hl,de
        ld (v_intro_my),hl
pr_clamp:
        ld hl,(v_intro_mx)
        ld de,16
        call scmp
        jp nc,pr_c1
        ld hl,16
        ld (v_intro_mx),hl
pr_c1:
        ld hl,(v_intro_my)
        ld de,265
        call scmp
        jp c,pr_no_move
        ld hl,264
        ld (v_intro_my),hl
pr_no_move:
        ; 30 <= t < 86: pl_y += 2 ; es 51 flame / kill ; es 50
        ld hl,(v_intro_t)
        ld de,30
        call scmp
        jp c,pr_l89
        ld de,86
        call scmp
        jp nc,pr_l89
        ld hl,(v_pl_y)
        inc hl
        inc hl
        ld (v_pl_y),hl
        ld hl,(v_intro_t)
        ld de,63
        call scmp
        jp nc,pr_kill51
        ESN 51
        ld bc,4
        ld a,(v_anim8)
        and 1
        jp z,pr_f4
        ld bc,1000
pr_f4:
        ld hl,(v_pl_y)
        ld de,14
        add hl,de
        ex de,hl
        ld hl,(v_pl_x)
        call es_set
        jp pr_set50
pr_kill51:
        ESN 51
        call es_kill
        ESN 35
        call es_kill
pr_set50:
        ESN 50
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ld bc,0
        call es_set
pr_l89:
        call pr_copies
        ld hl,(v_intro_t)
        ld de,89
        call scmp
        jp c,pr_end
        ld de,94
        call scmp
        jp nc,pr_end
        ld de,91
        call scmp
        ld bc,16
        jp c,pr_dx
        ld bc,8
pr_dx:
        ld hl,(v_pl_x)
        add hl,bc
        ld (v_pl_x),hl
        ld hl,(v_intro_t)
        ld de,91
        call scmp
        jp nc,pr_k51b
        ESN 51
        ld hl,(v_pl_x)
        ld de,-32
        add hl,de
        ld de,(v_pl_y)
        ld bc,3
        call es_set
        jp pr_s50b
pr_k51b:
        ESN 51
        call es_kill
pr_s50b:
        ESN 50
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ld bc,0
        call es_set
pr_end:
        ld hl,(v_intro_t)
        inc hl
        ld (v_intro_t),hl
        ret
pr_m    equ 0xEC94

; render: hull request (label_594/595 visual state)
pr_hull:
        ld hl,(v_intro_t)
        ld de,131
        call scmp
        ret nc
        ld a,1
        ld (v_hull_req),a
        ld (v_hull_prio),a
        ld hl,(v_intro_mx)
        ld (v_hull_x0),hl
        ex de,hl
        ld hl,544
        or a
        sbc hl,de
        ld (v_hull_w),hl
        ld hl,(v_intro_my)
        ld (v_hull_y0),hl
        ex de,hl
        ld hl,272
        or a
        sbc hl,de
        ld (v_hull_h),hl
        ; v: closed 18..22 / 67..71 -> 1 or 3 ; open 23..66 -> 2 or 4
        ld hl,(v_intro_t)
        ld a,h
        or a
        ld b,0
        jp nz,prh_set
        ld a,l
        cp 18
        jp c,prh_set
        cp 23
        jp c,prh_closed
        cp 67
        jp c,prh_open
        cp 72
        jp c,prh_closed
        jp prh_set
prh_closed:
        ld b,1
        jp prh_late
prh_open:
        ld b,2
prh_late:
        cp 63
        jp c,prh_set
        inc b
        inc b
prh_set:
        ld a,b
        ld (v_hull_v),a
        ret

; render: label_596 copies (t 89..112, anim8 odd)
pr_offs: dw 384,352,320,160,128,96
pr_copies:
        ld hl,(v_intro_t)
        ld de,89
        call scmp
        ret c
        ld de,113
        call scmp
        ret nc
        ld a,(v_anim8)
        and 1
        ret z
        ld b,6
        ld iy,pr_offs
prc_l:
        push bc
        ; x = 64 + (w - off) ; w = 544 - intro_mx ; y = 64 + h = 64 + 272 - intro_my
        ld hl,(v_hull_w)
        ld de,64
        add hl,de
        ld e,(iy+0)
        ld d,(iy+1)
        or a
        sbc hl,de
        push hl
        ld hl,(v_hull_h)
        ld de,64
        add hl,de
        ex de,hl
        pop hl
        ld bc,2100
        call add_copy
        inc iy
        inc iy
        pop bc
        djnz prc_l
        ret

; ---------------------------------------------------------------- label_597 downed mothership
fall_tt: dw 2,8,16,18,24,32,36,42,50,58
fall_tx: dw 384,240,120,80,300,200,232,180,128,64
fall_ty: dw 64,80,64,112,120,180,80,64,192,128
fall597:
        ld hl,(v_fall_t)
        ld c,6
        call udiv16_8
        ld (pr_m),a
        or a
        jp z,f597_x
        cp 3
        jp nz,f597_y
f597_x:
        ld hl,(v_fall_x)
        ld de,16
        add hl,de
        ld (v_fall_x),hl
f597_y:
        ld a,(pr_m)
        cp 2
        jp nz,f597_w
        ld hl,(v_fall_y)
        ld de,-16
        add hl,de
        bit 7,h
        jp z,f597_y0
        ld hl,0
f597_y0:
        ld (v_fall_y),hl
f597_w:
        ; w = 544 - fall_x ; if w > 16 ...
        ld hl,544
        ld de,(v_fall_x)
        or a
        sbc hl,de
        ld de,17
        call scmp
        ret c
        ld (v_hull_w),hl
        ld a,1
        ld (v_hull_req),a
        xor a
        ld (v_hull_v),a
        ld (v_hull_prio),a
        ld hl,(v_fall_x)
        ld (v_hull_x0),hl
        ld hl,(v_fall_y)
        ld (v_hull_y0),hl
        ex de,hl
        ld hl,272
        or a
        sbc hl,de
        ld (v_hull_h),hl
        ld b,10
        ld hl,fall_tt
        ld c,0
f597_scan:
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(v_fall_t)
        or a
        sbc hl,de
        pop hl
        jp nz,f597_next
        push hl
        push bc
        ld hl,35
        call es_new
        call es_ptr
        pop bc
        push bc
        ld a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,fall_ty
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push hl
        ld hl,fall_tx
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        pop de
        ld bc,600
        call es_set
        ld de,32768+32
        call es_flag
        pop bc
        pop hl
f597_next:
        inc hl
        inc hl
        inc c
        djnz f597_scan
        ld hl,(v_fall_t)
        inc hl
        ld (v_fall_t),hl
        ret

; label_601 escort
escort601:      ; HL = y
        push hl
        ld hl,60
        call es_new
        call es_ptr
        pop de
        ld hl,32
        ld bc,23
        call es_set
        ld a,16
        ESADIR adir_1600
        ret

; label_604 / 602 / 603 waterfalls
fall604:        ; HL = x
        ld (sp_x),hl
        ld hl,201
        ld (sp_id),hl
        ld hl,-32
        ld (sp_y),hl
        ld hl,0
        ld (sp_sc),hl
        ld (sp_param),hl
        ld hl,1
        ld (sp_hp),hl
        jp spawn349

cascade602:
        ld hl,(v_waterfall1_off)
        ld a,h
        or l
        ret nz
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        ret nz
        ld hl,(v_scroll_col)
        ld de,343
        ld bc,371
        jp cascade_common
cascade603:
        ld hl,(v_waterfall2_off)
        ld a,h
        or l
        ret nz
        ld hl,(v_scroll_sub)
        ld de,4
        or a
        sbc hl,de
        ret nz
        ld hl,(v_scroll_col)
        ld de,351
        ld bc,379
cascade_common:
        ; caller range-checked col (HL) in [DE, BC]; even offset -> fall604(544 - 32*((col-DE)>>1))
        or a
        sbc hl,de
        bit 0,l
        ret nz
        srl h
        rr l
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        ld hl,544
        or a
        sbc hl,de
        jp fall604

switch605:
        ld hl,1
        ld (v_waterfall1_off),hl
        ld hl,372
        jp switch_common
switch606:
        ld hl,1
        ld (v_waterfall2_off),hl
        ld hl,381
switch_common:
        ld b,5
sw_loop:
        push bc
        push hl
        ld de,0
        ld bc,189
        call poke
        pop hl
        inc hl
        pop bc
        djnz sw_loop
        ret

; ---------------------------------------------------------------- boss death 444/445/446
; pokes_str(col, row, list) : list = count, ids...
pokes_list:     ; HL = col, DE = row, IY = list (count byte, words)
        ld b,(iy+0)
        inc iy
pl_loop:
        push bc
        push hl
        push de
        ld c,(iy+0)
        ld b,(iy+1)
        inc iy
        inc iy
        call poke
        pop de
        pop hl
        inc de
        pop bc
        djnz pl_loop
        ret
b445_a: db 2
        dw 600,610
b445_b: db 2
        dw 601,611
b446_25a: db 3
        dw 763,1,1
b446_25b: db 3
        dw 1,1,853
b446_26: db 14
        dw 764,1,1,1,1,1,1,1,1,1,1,1,1,854
b446_27: db 10
        dw 1,1,1,1,1,1,1,1,1,1
b446_28: db 10
        dw 766,776,786,1,1,1,1,836,846,856
b446_29: db 10
        dw 767,777,787,797,807,817,827,837,847,857
b446_30: db 10
        dw 768,778,788,798,808,818,828,838,848,858
b446_31: db 10
        dw 769,779,789,799,809,819,829,839,849,859
boss445:
        ESN 35
        call es_kill
        ld hl,471+29
        ld de,10
        ld iy,b445_a
        call pokes_list
        ld hl,471+30
        ld de,10
        ld iy,b445_b
        jp pokes_list
boss446:
        ld hl,471+25
        ld de,3
        ld iy,b446_25a
        call pokes_list
        ld hl,471+25
        ld de,16
        ld iy,b446_25b
        call pokes_list
        ld hl,471+26
        ld de,4
        ld iy,b446_26
        call pokes_list
        ld hl,471+27
        ld de,6
        ld iy,b446_27
        call pokes_list
        ld hl,471+28
        ld de,6
        ld iy,b446_28
        call pokes_list
        ld hl,471+29
        ld de,6
        ld iy,b446_29
        call pokes_list
        ld hl,471+30
        ld de,6
        ld iy,b446_30
        call pokes_list
        ld hl,471+31
        ld de,6
        ld iy,b446_31
        jp pokes_list
b444_bt: dw 16,20,24,28,32,36,40,44,48,52,56,60
b444_bx: dw 512,464,448,512,464,496,448,464,512,448,464,496
b444_by: dw 128,288,160,320,96,272,176,304,96,320,112,208
boss444:
        ld hl,(v_boss_death_t)
        ld a,h
        or l
        call z,boss445
        ld b,12
        ld c,0
b444_loop:
        push bc
        ld a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,b444_bt
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push de
        ld de,(v_boss_death_t)
        or a
        sbc hl,de
        pop de
        jp nz,b444_next
        ld hl,b444_bx
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (sp_x),hl
        ld hl,b444_by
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
        ld hl,1
        ld (sp_hp),hl
        call spawn349
b444_next:
        pop bc
        inc c
        djnz b444_loop
        ld hl,(v_boss_death_t)
        ld de,40
        or a
        sbc hl,de
        call z,boss446
        ld hl,(v_boss_death_t)
        ld de,120
        or a
        sbc hl,de
        jp nz,b444_inc
        ld hl,1
        ld (v_stage_clear),hl
b444_inc:
        ld hl,(v_boss_death_t)
        inc hl
        ld (v_boss_death_t),hl
        ret

; ---------------------------------------------------------------- label_585
; helper: Z if scroll_col == HL and scroll_sub == A
at_col_sub:
        ld de,(v_scroll_col)
        or a
        sbc hl,de
        ret nz
        ld hl,(v_scroll_sub)
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ret
events585:
        ld hl,(v_intro_t)
        ld de,125
        call scmp
        call c,prologue593
        ld hl,0
        ld a,2
        call at_col_sub
        ld hl,192
        call z,escort601
        ld hl,1
        xor a
        call at_col_sub
        ld hl,280
        call z,escort601
        ld hl,1
        ld a,4
        call at_col_sub
        ld hl,232
        call z,escort601
        ld hl,3
        ld a,2
        call at_col_sub
        ld hl,200
        call z,escort601
        ld hl,3
        ld a,6
        call at_col_sub
        ld hl,280
        call z,escort601
        ld hl,(v_scroll_col)
        ld de,119
        call scmp
        jp c,e585_c
        ld de,131
        call scmp
        call c,fall597
e585_c:
        ld hl,(v_scroll_col)
        ld de,343
        call scmp
        jp c,e585_d
        ld de,372
        call scmp
        call c,cascade602
e585_d:
        ld hl,(v_scroll_col)
        ld de,351
        call scmp
        jp c,e585_e
        ld de,380
        call scmp
        call c,cascade603
e585_e:
        ld hl,(v_boss_mode)
        ld de,2
        call scmp
        ret c
        jp boss444
