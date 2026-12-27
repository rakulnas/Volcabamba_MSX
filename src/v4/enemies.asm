; =============================================================================
; v4 core - enemy helpers shared by every stage (FIX23 enemies.inc)
; During enemy_update: IX = es record (i+100), v_cur_i = slot, v_cur_x/y = pos
; =============================================================================

; enemies122: update every active slot
enemies122:
        ld hl,0
        ld (v_cur_i),hl
e122_loop:
        ; fast scan of en_state[] for the next slot with state >= 1
        ld hl,(v_cur_i)
        add hl,hl
        ld de,en_state
        add hl,de
        ld a,(v_cur_i)
        ld b,a
e122_scan:
        ld a,b
        cp 40
        ret nc
        ld e,(hl)
        inc hl
        ld a,(hl)
        inc hl
        bit 7,a
        jp nz,e122_skip         ; negative
        or e
        jp nz,e122_found        ; >= 1
e122_skip:
        inc b
        jp e122_scan
e122_found:
        ld l,b
        ld h,0
        ld (v_cur_i),hl
        call enemy_update
        ld hl,(v_cur_i)
        inc hl
        ld (v_cur_i),hl
        jp e122_loop

; IX = record of slot v_cur_i ; v_cur_x / v_cur_y / v_cur_t loaded
enemy_load:
        ld hl,(v_cur_i)
        ld de,100
        add hl,de
        ld (v_cur_n),hl
        call es_ptr
        call es_getx
        ld (v_cur_x),hl
        call es_gety
        ld (v_cur_y),hl
        ENGET en_type
        ld (v_cur_t),hl
        ret

; kill current enemy (es + slot)
enemy_kill_cur:
        call es_kill
        ld hl,0
        ENSET en_state
        ret

; off346: outside x 32..592, y 32..432 -> kill, CARRY set
off346:
        ld hl,(v_cur_x)
        ld de,32
        call scmp
        jp c,off_kill
        ld de,593
        call scmp
        jp nc,off_kill
        ld hl,(v_cur_y)
        ld de,32
        call scmp
        jp c,off_kill
        ld de,433
        call scmp
        jp nc,off_kill
        or a
        ret
off_kill:
        call enemy_kill_cur
        scf
        ret

; off347: x 32..608, y <= 432
off347:
        ld hl,(v_cur_x)
        ld de,32
        call scmp
        jp c,off_kill
        ld de,609
        call scmp
        jp nc,off_kill
        ld hl,(v_cur_y)
        ld de,433
        call scmp
        jp nc,off_kill
        or a
        ret

; off348: x -64..592, y -64..432
off348:
        ld hl,(v_cur_x)
        ld de,-64
        call scmp
        jp c,off_kill
        ld de,593
        call scmp
        jp nc,off_kill
        ld hl,(v_cur_y)
        ld de,-64
        call scmp
        jp c,off_kill
        ld de,433
        call scmp
        jp nc,off_kill
        or a
        ret

; tile351(x, y, ox = BC, oy = DE) on v_cur_x/y -> A attr
tile351:
        ld hl,(v_cur_y)
        add hl,de
        ld de,-64
        add hl,de
        call sdiv16
        push hl
        ld hl,(v_cur_x)
        add hl,bc
        ld de,-64
        add hl,de
        call sdiv16
        pop de
        jp view_attr

; es_set current (IX) at v_cur_x, v_cur_y with chr BC
set_cur:
        ld hl,(v_cur_x)
        ld de,(v_cur_y)
        jp es_set

; v_cur_x += sign-extended A
addx:
        push de
        ld e,a
        rla
        sbc a,a
        ld d,a
        ld hl,(v_cur_x)
        add hl,de
        ld (v_cur_x),hl
        pop de
        ret
; v_cur_y += sign-extended A
addy:
        push de
        ld e,a
        rla
        sbc a,a
        ld d,a
        ld hl,(v_cur_y)
        add hl,de
        ld (v_cur_y),hl
        pop de
        ret

; "if (scroll_sub == 0) x -= 16"
scroll_drift:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        ret nz
        ld a,-16
        jp addx

; A = 1 if anim8 in {2,3,6,7}
anim8_23:
        ld a,(v_anim8)
        and 2
        ret

; CARRY if scroll_sub > scroll_speed / 2
sub_gt_half:
        ld hl,(v_scroll_speed)
        ld b,1
        call sdiv_pow2
        ex de,hl
        ld hl,(v_scroll_sub)
        ex de,hl                ; HL = half, DE = sub
        jp scmp                 ; carry if half < sub

; label_352 aimed bullet: bullet352(x = v_cur_x, y = v_cur_y, ox = BC, oy = DE) ; preserves IX
bullet352:
        push ix
        ld (b_ox),bc
        ld (b_oy),de
        ld hl,0
        call es_new
        ld a,l
        cp 20
        jp nc,b352_end
        ld (b_n),hl
        ; cx = (x + 4 + ox - 64) / 16 ; cy likewise ; skip if out of 0..31 / 0..21
        ld hl,(v_cur_x)
        ld de,(b_ox)
        add hl,de
        ld de,4-64
        add hl,de
        call sdiv16
        ld (b_cx),hl
        ld hl,(v_cur_y)
        ld de,(b_oy)
        add hl,de
        ld de,4-64
        add hl,de
        call sdiv16
        ld (b_cy),hl
        ld hl,(b_cx)
        bit 7,h
        jp nz,b352_end
        ld de,32
        call scmp
        jp nc,b352_end
        ld hl,(b_cy)
        bit 7,h
        jp nz,b352_end
        ld de,22
        call scmp
        jp nc,b352_end
        ld hl,(b_cx)
        ld de,(v_scroll_col)
        add hl,de
        ld de,(b_cy)
        call attr_at
        cp 1
        jp z,b352_end
        cp 4
        jp z,b352_end
        ld hl,(b_n)
        call es_ptr
        ld hl,(v_cur_x)
        ld de,(b_ox)
        add hl,de
        push hl
        ld hl,(v_cur_y)
        ld de,(b_oy)
        add hl,de
        ex de,hl
        pop hl
        ld bc,500
        call es_set
        ld hl,(v_pl_y)
        ld de,12
        add hl,de
        ex de,hl
        ld hl,(v_pl_x)
        ld bc,12
        add hl,bc
        ld a,(v_stage)
        cp 5
        jp nc,b352_fast
        ESAIM 400
        jp b352_t
b352_fast:
        ESAIM 600
b352_t:
        ESTYPE 64
b352_end:
        pop ix
        ret
b_ox    equ 0xEC86
b_oy    equ 0xEC88
b_n     equ 0xEC8A
b_cx    equ 0xEC8C
b_cy    equ 0xEC8E

; label_354: pair of straight bullets from (v_cur_x, v_cur_y) ; preserves IX
bullet354:
        push ix
        ld hl,0
        call es_new
        ld a,l
        cp 20
        jp nc,b354_end
        call es_ptr
        ld hl,(v_cur_y)
        ld de,8
        add hl,de
        ex de,hl
        ld hl,(v_cur_x)
        ld bc,-8
        add hl,bc
        ld bc,131
        call es_set
        ld a,48
        ESADIR adir_1000
        ESTYPE 64
        ld hl,0
        call es_new
        ld a,l
        cp 20
        jp nc,b354_end
        call es_ptr
        ld hl,(v_cur_y)
        ld de,32
        add hl,de
        ex de,hl
        ld hl,(v_cur_x)
        ld bc,-8
        add hl,bc
        ld bc,131
        call es_set
        ld a,48
        ESADIR adir_1000
        ESTYPE 64
b354_end:
        pop ix
        ret

; label_358 enemy bullets vs map
bullets358:
        ld hl,0
        ld (b_from),hl
b358_loop:
        ld de,64
        ld hl,(b_from)
        call es_find
        bit 7,h
        ret nz
        ld (b_n),hl
        call es_ptr
        call es_getx
        ld (b_cx),hl
        call es_gety
        ld (b_cy),hl
        ; x < 56 || x > 576 || y < 40 || y > 416 -> kill
        ld hl,(b_cx)
        ld de,56
        call scmp
        jp c,b358_kill
        ld de,577
        call scmp
        jp nc,b358_kill
        ld hl,(b_cy)
        ld de,40
        call scmp
        jp c,b358_kill
        ld de,417
        call scmp
        jp nc,b358_kill
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ld bc,4
        ld de,146
        or a
        sbc hl,de
        jp z,b358_o10
        dec hl
        ld a,h
        or l
        jp z,b358_o10
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ld de,225
        or a
        sbc hl,de
        jp z,b358_o12
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        call b358_skipchr
        jp z,b358_next
        jp b358_tile
b358_o10:
        ld bc,10
        jp b358_tile
b358_o12:
        ld bc,12
b358_tile:
        ; cx = (x + off - 64)/16 clamp 0..31 ; cy likewise ; attr 1/4 kills
        ld hl,(b_cy)
        add hl,bc
        ld de,-64
        add hl,de
        call sdiv16
        push hl
        ld hl,(b_cx)
        add hl,bc
        ld de,-64
        add hl,de
        call sdiv16
        pop de
        call view_attr
        cp 1
        jp z,b358_kill
        cp 4
        jp nz,b358_next
b358_kill:
        call es_kill
b358_next:
        ld hl,(b_n)
        inc hl
        ld (b_from),hl
        ld a,l
        cp 20
        jp c,b358_loop
        ret
b_from  equ 0xEC90
; Z if chr (HL) is one of 245,246,252,253,302,303 (never tile-checked)
b358_skipchr:
        ld de,245
        call b358_eq
        ret z
        ld de,246
        call b358_eq
        ret z
        ld de,252
        call b358_eq
        ret z
        ld de,253
        call b358_eq
        ret z
        ld de,302
        call b358_eq
        ret z
        ld de,303
b358_eq:
        push hl
        or a
        sbc hl,de
        pop hl
        ret

; ---------------------------------------------------------------- label_365 explosion
d_typ   equ 0xEC92
death365:
        ld l,(ix+ES_TYPE)
        ld h,(ix+ES_TYPE+1)
        ld (d_typ),hl
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,d365_s0done
        ld hl,(v_cur_t)
        call d365_leftlist
        jp nz,d365_n214
        ld a,-16
        call addx
        jp d365_s0done
d365_n214:
        ld hl,(v_cur_t)
        ld de,214
        or a
        sbc hl,de
        jp nz,d365_s0done
        ld a,16
        call addx
d365_s0done:
        ENGET en_state
        ld de,1000
        or a
        sbc hl,de
        jp nz,d365_frame
        ; label_366 first frame adjustments
        ld hl,(v_cur_t)
        ld a,h
        or a
        jp nz,d366_big
        ld a,l
        cp 3
        jp nz,d366_a
        ld a,-8
        call addx
        ld a,-8
        call addy
        jp d365_frame
d366_a: cp 200
        jp nz,d366_b
        ld a,8
        call addy
        jp d365_frame
d366_b: cp 101
        jp z,d366_bb
        cp 102
        jp nz,d366_c
d366_bb:
        ld a,8
        call addx
        ld a,8
        call addy
        jp d365_frame
d366_c: cp 105
        jp nz,d366_d
        ld a,8
        call addy
        jp d365_frame
d366_d: cp 12
        jp nz,d366_e
        ld a,-4
        call addx
        ld a,8
        call addy
        jp d365_frame
d366_e: cp 106
        jp nz,d366_f
        ld a,-4
        call addx
        ld a,8
        call addy
        call switch605
        jp d365_frame
d366_f: cp 107
        jp nz,d366_g
        ld a,-4
        call addx
        ld a,8
        call addy
        call switch606
        jp d365_frame
d366_g: cp 64
        jp nz,d366_h
        ld a,-6
        call addx
        ld a,-6
        call addy
        jp d365_frame
d366_h: cp 111
        jp nz,d366_i
        ld a,8
        call addy
        jp d365_frame
d366_i: cp 202
        jp nz,d366_j
        ld a,-16
        call addy
        jp d365_frame
d366_j: cp 79
        jp nz,d366_k
        ld a,-8
        call addx
        ld a,-8
        call addy
        jp d365_frame
d366_k: cp 25
        jp z,d366_kk
        cp 203
        jp nz,d366_l
d366_kk:
        ld a,-8
        call addx
        ld a,-8
        call addy
        jp d365_frame
d366_l: cp 116
        jp nz,d366_typ
        ld a,8
        call addx
        ld a,8
        call addy
        jp d365_frame
d366_big:
        ; 500 / 506 / 507 bosses
        ld de,500
        or a
        sbc hl,de
        jp nz,d366_506
        ld hl,2
        ld (v_boss_mode),hl
        ld a,-24
        call addx
        ld a,-24
        call addy
        jp d365_frame
d366_506:
        ld hl,(v_cur_t)
        ld de,506
        or a
        sbc hl,de
        jp nz,d366_507
        ld hl,2
        ld (v_boss_mode),hl
        ld a,16
        call addx
        ld a,16
        call addy
        jp d365_frame
d366_507:
        ld hl,(v_cur_t)
        ld de,507
        or a
        sbc hl,de
        jp nz,d366_typ
        ld hl,2
        ld (v_boss_mode),hl
        ld a,-16
        call addx
        ld a,-24
        call addy
        jp d365_frame
d366_typ:
        ; es type 8 (stone carrier) drops the stone item 199
        ld hl,(d_typ)
        ld de,8
        or a
        sbc hl,de
        jp nz,d365_frame
        ENGET en_param
        ld (sp_param),hl
        ld hl,199
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld (sp_x),hl
        ld hl,(v_cur_y)
        ld (sp_y),hl
        ld hl,0
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        call spawn349
d365_frame:
        ; c = (en_state - 1000) / 2 + 510 ; t >= 200 -> +20
        ENGET en_state
        ld de,-1000
        add hl,de
        ld b,1
        call sdiv_pow2
        ld de,510
        add hl,de
        ld (v_cur_c),hl
        ld hl,(v_cur_t)
        ld de,200
        call scmp
        jp c,d365_small
        ld hl,(v_cur_c)
        ld de,20
        add hl,de
        ld (v_cur_c),hl
        ld de,534
        call scmp
        jp nc,d365_end
        jp d365_set
d365_small:
        ld hl,(v_cur_c)
        ld de,514
        call scmp
        jp nc,d365_end
d365_set:
        ld bc,(v_cur_c)
        call set_cur
        ENGET en_state
        inc hl
        ENSET en_state
        ret
d365_end:
        jp enemy_kill_cur

; NZ unless t is in the "x -= 16 when scroll_sub == 0" list of label_365
d365_leftlist:
        ld a,h
        or a
        jp z,dll_small
        ; >= 256: 202..204, 206..210 handled below, rest none
        jp dll_ranges
dll_small:
        ld a,l
        cp 1
        ret z
        cp 36
        ret z
        cp 37
        ret z
        cp 48
        ret z
        cp 49
        ret z
        cp 99
        ret z
        cp 106
        ret z
        cp 107
        ret z
        cp 112
        ret z
        cp 114
        ret z
        cp 116
        ret z
        cp 119
        ret z
        cp 121
        ret z
        cp 122
        ret z
        cp 125
        ret z
        cp 64
        jp c,dll_r2
        cp 69
        jp c,dll_yes             ; 64..68
dll_r2:
        cp 101
        jp c,dll_ranges
        cp 104
        jp c,dll_yes             ; 101..103
dll_ranges:
        ld de,202
        call scmp
        jp c,dll_no
        ld de,205
        call scmp
        jp c,dll_yes             ; 202..204
        ld de,206
        call scmp
        jp c,dll_no
        ld de,211
        call scmp
        jp c,dll_yes             ; 206..210
dll_no:
        or 1                     ; NZ
        ret
dll_yes:
        cp a
        ret
