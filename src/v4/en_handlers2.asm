; =============================================================================
; v4 - stage-2 enemy handlers (FIX23 enemies.inc / bosses.inc), literal translation
; =============================================================================

; case 15 (label_148)
et_15:
        call off346
        ret c
        ENGET en_state
        dec hl
        ld a,h
        or l
        jp nz,e15_b
        ld a,-4
        call addx
        ld a,10
        call addy
        ld bc,165
        jp e15_s
e15_b:  ld a,-4
        call addx
        ld a,-10
        call addy
        ld bc,166
e15_s:  call set_cur
        ESTYPE 32
        ENGET en_state
        ld de,2
        or a
        sbc hl,de
        ret z
        ld bc,16
        ld de,32
        call tile351
        cp 1
        jp z,e15_k
        cp 4
        ret nz
e15_k:  ENSETK en_state,2
        ret

; case 16 (label_149)
et_16:
        ENGET en_state
        ld de,45
        call scmp
        ret nc                  ; st > 44
        call off346
        ret c
        ENGET en_state
        ld (v_cur_k),hl
        ld a,h
        or a
        jp nz,e16_c
        ld a,l
        ld c,12
        cp 1
        jp z,e16_y
        ld c,8
        cp 2
        jp z,e16_y
        ld c,4
        cp 3
        jp z,e16_y
        ld c,2
        cp 4
        jp nz,e16_c
e16_y:  PARAM
        ld a,h
        or l
        ld a,c
        jp z,e16_ya
        neg
e16_ya: call addy
e16_c:  ; c = 173 ; st >= 24 -> 144 ; 5..23 and anim8 in {2,3,6,7} -> 144
        ld bc,173
        ld hl,(v_cur_k)
        ld de,24
        call scmp
        jp nc,e16_144
        ld de,5
        call scmp
        jp c,e16_set
        call anim8_23
        jp z,e16_set
e16_144:
        ld bc,144
e16_set:
        call set_cur
        ld hl,(v_cur_k)
        ld de,6
        call scmp
        jp c,e16_aim
        ESTYPE 128
e16_aim:
        ld hl,(v_cur_k)
        ld de,24
        call scmp
        jp c,e16_inc
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ESAIM 700
e16_inc:
        ENGET en_state
        inc hl
        ENSET en_state
        ret

; case 17 / 18 (label_150/151, 153/154)
et_17:
        call off346
        ret c
        ENGET en_state
        ld de,2
        call scmp
        jp nc,e17_fly
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e17_a
        ld a,-16
        call addx
e17_a:  ld hl,(v_cur_t)
        ld bc,207
        ld a,l
        cp 17
        jp z,e17_b
        ld bc,211
e17_b:  ld hl,(v_cur_x)
        ld de,121
        call scmp
        jp nc,e17_c
        ld a,(v_anim8)
        and 1
        jp z,e17_c
        inc bc
e17_c:  call set_cur
        ld hl,(v_cur_x)
        ld de,81
        call scmp
        ret nc
        ENSETK en_state,2
        ret
e17_fly:
        ; k = en_param / 10 ; t == 17 -> y -= k else y += k
        PARAM
        ld de,10
        call sdiv_s16
        ld (v_cur_k),hl
        ld hl,(v_cur_t)
        ld a,l
        cp 17
        ld hl,(v_cur_k)
        jp nz,e17_dn
        call neg_hl
e17_dn: ld de,(v_cur_y)
        add hl,de
        ld (v_cur_y),hl
        ; en_param -= 6 ; <= -160 -> -160
        PARAM
        ld de,-6
        add hl,de
        ld de,-159
        call scmp
        jp nc,e17_p
        ld hl,-160
e17_p:  ENSET en_param
        ; x += 8 / 6 / 4 by state
        ENGET en_state
        ld de,9
        call scmp
        ld a,8
        jp c,e17_x
        ld de,13
        call scmp
        ld a,6
        jp c,e17_x
        ld a,4
e17_x:  call addx
        ld hl,(v_cur_t)
        ld bc,209
        ld a,l
        cp 17
        jp z,e17_d
        ld bc,213
e17_d:  PARAM
        ld de,1
        call scmp
        jp nc,e17_e
        inc bc
e17_e:  call set_cur
        ESTYPE 32
        ENGET en_state
        inc hl
        ENSET en_state
        ret

; case 23 (label_162)
et_23:
        call off346
        ret c
        ld a,-10
        call addx
        PARAM
        ld a,h
        or l
        jp nz,e23_b
        ld a,-4
        call addy
        ld bc,215
        jp e23_c
e23_b:  ld a,4
        call addy
        ld bc,217
e23_c:  call anim8_23
        jp z,e23_s
        inc bc
e23_s:  call set_cur
        ESTYPE 128
        ret

; case 24 (label_163)
et_24:
        call off346
        ret c
        ld a,-6
        call addx
        PARAM
        ld a,h
        or l
        ld a,-6
        jp z,e24_y
        ld a,6
e24_y:  call addy
        ld bc,144
        call anim8_23
        jp z,e24_s
        ld bc,145
e24_s:  call set_cur
        ESTYPE 128
        ENGET en_state
        ld de,2
        call scmp
        jp c,e24_t
        dec hl
        ENSET en_state
e24_t:  ENGET en_state
        ld de,2
        call scmp
        ret nc
        ld bc,16
        ld de,16
        call tile351
        cp 1
        jp z,e24_k
        cp 4
        ret nz
e24_k:  PARAM
        ld a,h
        or l
        ld hl,1
        jp z,e24_p
        ld hl,0
e24_p:  ENSET en_param
        ENSETK en_state,8
        ret

; case 79 (label_242)
et_79:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e79_a
        ld a,-16
        call addx
e79_a:  call off346
        ret c
        ld a,(v_anim8)
        and 1
        jp nz,e79_s
        PARAM
        ld a,l                  ; 0..63
        cp 1
        jp c,e79_n1
        cp 9
        jp nc,e79_n1
        dec hl
        jp e79_w
e79_n1: cp 24
        jp c,e79_n2
        cp 32
        jp nc,e79_n2
        inc hl
        jp e79_w
e79_n2: cp 33
        jp c,e79_n3
        cp 41
        jp nc,e79_n3
        dec hl
        jp e79_w
e79_n3: cp 56
        jp c,e79_w
        cp 64
        jp nc,e79_w
        inc hl
e79_w:  ld a,l
        cp 64
        jp c,e79_w2
        ld hl,0
e79_w2: ENSET en_param
e79_s:  ld bc,446
        ld a,(v_anim8)
        cp 4
        jp c,e79_c
        ld bc,447
e79_c:  call set_cur
        ESTYPE 32
        PARAM
        ld a,l
        ESADIR adir_500
        ret

; case 111 (label_280/281/282)
et_111:
        call off346
        ret c
        PARAM
        ld de,8
        call scmp
        jp nc,e111_b
        ld a,-16
        call addx
        jp e111_s
e111_b: ld de,120
        call scmp
        jp nc,e111_c
        ld a,(v_anim8)
        cp 4
        jp nz,e111_s
        ; b = es_new(0) ; b < 20 -> bullet 500 dir 40 + rnd%17 vel 600 type 64
        push ix
        ld hl,0
        call es_new
        ld a,h
        or a
        jp nz,e111_nb
        ld a,l
        cp 20
        jp nc,e111_nb
        call es_ptr
        ld hl,(v_cur_y)
        ld de,20
        add hl,de
        ex de,hl
        ld hl,(v_cur_x)
        ld bc,500
        call es_set
        call hsp_rand
        ld c,17
        call udiv16_8
        add a,40
        ESADIR adir_600
        ESTYPE 64
e111_nb:
        pop ix
        jp e111_s
e111_c: ld de,144
        call scmp
        jp c,e111_s
        ld a,-16
        call addx
e111_s: ld bc,167
        call set_cur
        ESTYPE 32
        PARAM
        inc hl
        ENSET en_param
        ret

; case 112 (label_283)
e112_dy: db 0,8,4,2,0,0,0,-2,-4,-8,-8,-4,-2,0,0,0,2,4,8
et_112:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e112_a
        ld a,-16
        call addx
e112_a: call off346
        ret c
        ENGET en_state
        ld a,h
        or a
        jp nz,e112_s
        ld a,l
        cp 19
        jp nc,e112_s
        ld e,a
        ld d,0
        ld hl,e112_dy
        add hl,de
        ld a,(hl)
        call addy
e112_s: ENGET en_state
        inc hl
        ld de,19
        call scmp
        jp c,e112_w
        ld hl,1
e112_w: ENSET en_state
        ld bc,112
        call set_cur
        ESTYPE 32
        ret

; case 113 (label_284)
et_113:
        call off346
        ret c
        ld a,-16
        call addx
        ld bc,178
        call set_cur
        ESTYPE 128
        ENGET en_state
        dec hl
        ld a,h
        or l
        ret nz
        ENSETK en_state,2
        ret

; case 202 (label_312)
et_202:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e202_a
        ld a,-16
        call addx
e202_a: call off346
        ret c
        PARAM
        ld b,h
        ld c,l
        call set_cur
        ESTYPE 32
        ENGET en_state
        inc hl
        ld de,161
        call scmp
        jp c,e202_w
        ld hl,160
e202_w: ENSET en_state
        ld hl,(v_cur_x)
        ld de,97
        call scmp
        ret c                   ; x <= 96
        ENGET en_state
        ld de,42
        or a
        sbc hl,de
        ret nz
        PARAM
        ld de,170
        or a
        sbc hl,de
        jp nz,e202_lo
        SPAWN 79,2,0,50,1,39
        SPAWN 79,46,0,50,1,25
        ret
e202_lo:
        SPAWN 79,2,14,50,1,57
        SPAWN 79,46,14,50,1,7
        ret

; ---------------------------------------------------------------- bosses
; case 501 (label_447)
et_501:
        call off346
        ret c
        ENGET en_state
        ld a,l
        cp 1
        jp z,b501_1
        cp 2
        jp z,b501_28
        cp 8
        jp z,b501_28
        cp 3
        jp z,b501_up
        cp 5
        jp z,b501_up
        cp 4
        jp z,b501_dn
        cp 6
        jp z,b501_dn
        cp 7
        jp z,b501_7
        cp 9
        jp z,b501_9
        jp b501_set
b501_1: ld a,(v_anim8)
        and 3
        jp nz,b501_1b
        ld a,-16
        call addx
b501_1b:
        ld hl,(v_cur_x)
        ld de,449
        call scmp
        jp nc,b501_set
b501_inc:
        ENGET en_state
        inc hl
        ENSET en_state
        jp b501_set
b501_28:
        PARAM
        inc hl
        ENSET en_param
        ld de,8
        call scmp
        jp c,b501_set
        ENGET en_state
        inc hl
        ENSET en_state
        ENSETK en_param,0
        jp b501_set
b501_up:
        ld c,1
        jp b501_m
b501_dn:
        ld c,0
b501_m: ld a,(v_anim8)
        and 1
        jp nz,b501_m2
        ld a,c
        or a
        ld a,16
        jp z,b501_m1
        ld a,-16
b501_m1:
        call addy
b501_m2:
        push bc
        PARAM
        ld a,h
        or l
        jp nz,b501_m3
        SPAWN 21,-24,-16,0,1,0
        SPAWN 21,-24,88,0,1,0
b501_m3:
        PARAM
        inc hl
        ld de,8
        call scmp
        jp c,b501_m4
        ld hl,0
b501_m4:
        ENSET en_param
        pop bc
        ld a,c
        or a
        jp z,b501_m5
        ld hl,(v_cur_y)
        ld de,113
        call scmp
        jp c,b501_inc           ; up && y <= 112
        jp b501_set
b501_m5:
        ld hl,(v_cur_y)
        ld de,272
        call scmp
        jp nc,b501_inc          ; down && y >= 272
        jp b501_set
b501_7: ld a,(v_anim8)
        and 1
        jp nz,b501_7b
        ld a,-16
        call addy
b501_7b:
        ld hl,(v_cur_y)
        ld de,193
        call scmp
        jp nc,b501_set
        ENGET en_state
        inc hl
        ENSET en_state
        ENSETK en_param,0
        jp b501_set
b501_9: ld a,(v_anim8)
        and 1
        jp nz,b501_set
        ld a,16
        call addx
b501_set:
        ld bc,703
        call set_cur
        ESTYPE 32
        ret

; case 502 (label_455/456)
et_502:
        call off346
        ret c
        ld a,(v_anim8)
        and 1
        jp nz,b502_a
        ld a,-16
        call addx
b502_a: call b50x_inrange_512
        jp c,b502_b
        PARAM
        ld de,4
        or a
        sbc hl,de
        jp nz,b502_b
        SPAWN 16,24,72,100,1,0
b502_b: call b50x_p12
        ld bc,703
        call set_cur
        ESTYPE 32
        ret

; case 503 (label_457/458)
et_503:
        call off348
        ret c
        ld a,(v_anim8)
        and 1
        jp nz,b503_a
        ld a,16
        call addx
b503_a: call b50x_inrange_512
        jp c,b503_b
        PARAM
        ld de,8
        or a
        sbc hl,de
        jp nz,b503_b
        SPAWN 16,24,-8,100,1,1
b503_b: call b50x_p12
        ld bc,703
        call set_cur
        ESTYPE 32
        ret

; carry if x >= 512 || x <= 64
b50x_inrange_512:
        ld hl,(v_cur_x)
        ld de,512
        call scmp
        ccf
        ret c
        ld de,65
        call scmp
        ret
; en_param++ ; >= 12 -> 0
b50x_p12:
        PARAM
        inc hl
        ld de,12
        call scmp
        jp c,b50x_p
        ld hl,0
b50x_p: ENSET en_param
        ret

; case 504 (label_459)
b504_tab:                       ; k ranges: lo, hi, dx, dy
        dw 62,65,0,-16, 98,104,0,16, 134,140,0,-16, 170,173,0,16
        dw 242,245,0,16, 278,281,0,-16, 344,346,16,0, 0x7FFF
et_504:
        call off346
        ret c
        PARAM
        ld (v_cur_k),hl
        ; k <= 16 && even -> x -= 16
        ld de,17
        call scmp
        jp nc,b504_r
        ld a,(v_anim8)
        and 1
        jp nz,b504_r
        ld a,-16
        call addx
b504_r: ld iy,b504_tab
b504_l: ld l,(iy+0)
        ld h,(iy+1)
        ld a,h
        cp 0x7F
        jp z,b504_e
        ex de,hl
        ld hl,(v_cur_k)
        call scmp
        jp c,b504_n             ; k < lo
        ld e,(iy+2)
        ld d,(iy+3)
        inc de
        call scmp
        jp nc,b504_n            ; k > hi
        ld l,(iy+4)
        ld h,(iy+5)
        ld de,(v_cur_x)
        add hl,de
        ld (v_cur_x),hl
        ld l,(iy+6)
        ld h,(iy+7)
        ld de,(v_cur_y)
        add hl,de
        ld (v_cur_y),hl
b504_n: ld de,8
        add iy,de
        jp b504_l
b504_e: ld hl,(v_cur_k)
        ld de,352
        call scmp
        jp c,b504_s
        ld a,-16
        call addx
b504_s: ld bc,703
        call set_cur
        ESTYPE 32
        PARAM
        inc hl
        ENSET en_param
        ld de,33
        call scmp
        ret c                   ; <= 32
        ld de,316
        call scmp
        ret nc                  ; >= 316
        ENGET en_state
        inc hl
        ld de,33
        call scmp
        jp c,b504_w
        ld hl,1
b504_w: ENSET en_state
        ld a,l
        cp 2
        jp z,b504_f
        cp 18
        ret nz
b504_f: SPAWN 23,0,4,0,1,0
        SPAWN 23,0,60,0,1,1
        ret

; case 505 (label_460/461)
et_505:
        call off348
        ret c
        ld a,(v_anim8)
        and 3
        jp nz,b505_a
        ld a,16
        call addx
b505_a: ld hl,(v_cur_x)
        ld de,464
        call scmp
        jp nc,b505_p
        ld de,73
        call scmp
        jp c,b505_p
        PARAM
        ld de,8
        or a
        sbc hl,de
        jp nz,b505_p
        ENGET en_state
        dec hl
        ld a,h
        or l
        jp nz,b505_2
        SPAWN 24,0,4,100,1,0
        ENSETK en_state,2
        jp b505_p
b505_2: ENGET en_state
        ld de,2
        or a
        sbc hl,de
        jp nz,b505_x
        SPAWN 24,0,60,100,1,1
b505_x: ENSETK en_state,1
b505_p: call b50x_p12
        ld bc,703
        call set_cur
        ESTYPE 32
        ret

; case 506 (label_462..469) stage-2 boss
b506_t3: dw 1,37,73,109
b506_t3b: dw 19,55,91,127
et_506:
        ld hl,(v_boss_timer)
        dec hl
        ld (v_boss_timer),hl
        ld de,1
        call scmp
        jp nc,b506_live
        ENSETK en_state,1000
        ret
b506_live:
        ld hl,(v_boss_pat)
        ld a,l
        or a
        jp z,b506_p0
        cp 1
        jp z,b506_p1
        cp 2
        jp z,b506_p2
        cp 3
        jp z,b506_p3
        jp b506_mv
b506_p0:
        ld a,-16
        call addx
        ld hl,(v_cur_x)
        ld de,449
        call scmp
        jp nc,b506_mv
        ld hl,1
        ld (v_boss_pat),hl
        jp b506_mv
b506_p1:
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,14
        call scmp
        jp c,b506_mv
b506_next:
        ld hl,(v_boss_pat)
        inc hl
        ld (v_boss_pat),hl
        ld hl,0
        ld (v_boss_pat_t),hl
        jp b506_mv
b506_p2:
        ld hl,(v_boss_pat_t)
        ld a,h
        or a
        jp nz,b506_p2b
        ld a,l
        cp 0
        jp z,b506_p2s
        cp 8
        jp z,b506_p2s
        cp 16
        jp z,b506_p2s
        cp 24
        jp nz,b506_p2b
b506_p2s:
        SPAWN 113,-32,32,100,1,0
b506_p2b:
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,40
        call scmp
        jp c,b506_mv
        jp b506_next
b506_p3:
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,162
        call scmp
        jp c,b506_p3k
        ld hl,1
        ld (v_boss_pat),hl
        ld hl,0
        ld (v_boss_pat_t),hl
        jp b506_mv
b506_p3k:
        ld iy,b506_t3
        call b506_in4
        jp nz,b506_p3c
        SPAWN 24,0,4,100,1,0
        jp b506_mv
b506_p3c:
        ld iy,b506_t3b
        call b506_in4
        jp nz,b506_mv
        SPAWN 24,0,60,100,1,1
b506_mv:
        ; boss_pat > 2 && even anim8: bob between y 160 and 224
        ld hl,(v_boss_pat)
        ld de,3
        call scmp
        jp c,b506_set
        ld a,(v_anim8)
        and 1
        jp nz,b506_set
        ENGET en_state
        ld a,l
        cp 1
        jp nz,b506_m2
        ld a,16
        call addy
        ld hl,(v_cur_y)
        ld de,224
        call scmp
        jp c,b506_set
        ENSETK en_state,2
        jp b506_set
b506_m2:
        cp 2
        jp nz,b506_set
        ld a,-16
        call addy
        ld hl,(v_cur_y)
        ld de,161
        call scmp
        jp nc,b506_set
        ENSETK en_state,1
b506_set:
        ld bc,704
        call set_cur
        ESTYPE 32
        ret
; Z if boss_pat_t is one of the 4 words at IY
b506_in4:
        ld de,(v_boss_pat_t)
        ld b,4
b506_il:
        ld l,(iy+0)
        ld h,(iy+1)
        or a
        sbc hl,de
        ret z
        inc iy
        inc iy
        djnz b506_il
        or 1
        ret

; HL = HL / 10 signed, C truncation (DE ignored: divisor fixed 10)
sdiv_s16:
        bit 7,h
        jp z,sds_p
        call neg_hl
        ld c,10
        call udiv16_8
        jp neg_hl
sds_p:  ld c,10
        jp udiv16_8
