; =============================================================================
; v4 - enemy_update (label_123) for the stage-1 enemy set + Kraken (label_438)
; Literal translation of FIX23 enemies.inc / bosses.inc case by case.
; =============================================================================

enemy_update:
        call enemy_load
        ENGET en_state
        ld de,1000
        call scmp
        jp nc,death365
        ld hl,(v_cur_t)
        ld a,h
        or a
        jp nz,eu_high
        ld e,l
        ld d,0
        ld hl,etype_idx
        add hl,de
        ld a,(hl)
        or a
        ret z                   ; default: nothing
        add a,a
        ld e,a
        ld hl,etype_jmp-2
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)
eu_high:
        ld de,(v_cur_t)
        ld hl,300
        or a
        sbc hl,de
        jp z,et_300
        ld hl,301
        or a
        sbc hl,de
        jp z,et_301
        ld hl,302
        or a
        sbc hl,de
        jp z,et_302
        ld hl,303
        or a
        sbc hl,de
        jp z,et_303
        ld hl,500
        or a
        sbc hl,de
        jp z,et_500
        ret

etype_idx:
        db 0,0,1,2,3,4,5,4,5,6,7,7,8,9,10,0
        db 0,0,0,0,0,11,12,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 13,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,14,15,16,16,17,0,18,19,19,20,21,21,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,22,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,23,24,25,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,26,27,0,0,0,0
etype_jmp:
        dw et_2
        dw et_3
        dw et_4
        dw et_5
        dw et_6
        dw et_9
        dw et_10
        dw et_12
        dw et_13
        dw et_14
        dw et_21
        dw et_22
        dw et_64
        dw et_99
        dw et_100
        dw et_101
        dw et_103
        dw et_105
        dw et_106
        dw et_108
        dw et_109
        dw et_125
        dw et_199
        dw et_200
        dw et_201
        dw et_250
        dw et_251

; ---- helpers for this file
; HL = en_param[i]
PARAM   MACRO
        ENGET en_param
        ENDM

; case 2 / 21 (label_133 / label_160): accelerating slide left
et_2:
        call off346
        ret c
        PARAM
        ld a,l
        ld b,-8
        cp 5
        jp z,e2_x
        ld b,-4
        ld c,5
        cp 4
        jp z,e2_p
        ld b,-4
        ld c,4
        cp 3
        jp z,e2_p
        ld b,-2
        ld c,3
        cp 2
        jp z,e2_p
        ld c,2
        cp 1
        jp z,e2_p
        ld c,1
        or a
        jp z,e2_p
        jp e2_set
e2_p:
        ld l,c
        ld h,0
        push bc
        ENSET en_param
        pop bc
e2_x:
        ld a,b
        call addx
e2_set:
        ld bc,504
        ld a,(v_anim8)
        cp 4
        jp c,e2_c
        ld bc,505
e2_c:
        call set_cur
        ESTYPE 128
        ret
et_21:
        call off346
        ret c
        PARAM
        ld a,l
        ld b,-10
        cp 5
        jp z,e2_x
        ld b,-8
        ld c,5
        cp 4
        jp z,e2_p
        ld b,-4
        ld c,4
        cp 3
        jp z,e2_p
        ld b,-4
        ld c,3
        cp 2
        jp z,e2_p
        ld b,-2
        ld c,2
        cp 1
        jp z,e2_p
        ld c,1
        or a
        jp z,e2_p
        jp e2_set

; case 3 (label_134) popcorn
et_3:
        call off346
        ret c
        ld bc,102
        ld a,(v_anim8)
        cp 4
        jp c,e3_c
        ld bc,103
e3_c:
        call set_cur
        ESTYPE 32
        ENGET en_state
        dec hl
        ld a,h
        or l
        jp nz,e3_s
        PARAM
        ld a,l
        ESADIR adir_800
e3_s:
        ENSETK en_state,1
        ret

; case 4 (label_135)
et_4:
        call off346
        ret c
        ld a,(v_anim8)
        and 1
        jp nz,e4_s
        ld a,-16
        call addx
e4_s:
        PARAM
        ld b,h
        ld c,l
        call set_cur
        ESTYPE 32
        ret

; case 5 / 7 (label_136) turning flyers
et_5:
        call off346
        ret c
        ld hl,(v_cur_t)
        ld a,l
        ld c,20
        cp 7
        jp nz,e5_k
        ld c,22
e5_k:
        ld a,c
        ld (v_cur_k),a
        ENGET en_state
        inc hl
        ENSET en_state
        ld a,(v_cur_k)
        ld e,a
        ld d,0
        call scmp
        jp c,e5_set
        PARAM
        inc hl
        ld a,l
        cp 64
        jp c,e5_p1
        ld hl,0
e5_p1:
        ld a,l
        cp 29
        jp nz,e5_p2
        ld hl,28
e5_p2:
        ENSET en_param
        ld a,(v_cur_k)
        dec a
        ld l,a
        ld h,0
        ENSET en_state
e5_set:
        ld bc,105
        call set_cur
        PARAM
        ld a,l
        ESADIR adir_1200
        ESTYPE 32
        jp e56_fire
; case 6 / 8 (label_137)
et_6:
        call off346
        ret c
        ld hl,(v_cur_t)
        ld a,l
        ld c,26
        cp 8
        jp nz,e6_k
        ld c,22
e6_k:
        ld a,c
        ld (v_cur_k),a
        ENGET en_state
        inc hl
        ENSET en_state
        ld a,(v_cur_k)
        ld e,a
        ld d,0
        call scmp
        jp c,e5_set
        PARAM
        dec hl
        bit 7,h
        jp z,e6_p1
        ld hl,63
e6_p1:
        ld a,l
        cp 3
        jp nz,e6_p2
        ld hl,4
e6_p2:
        ENSET en_param
        ld a,(v_cur_k)
        dec a
        ld l,a
        ld h,0
        ENSET en_state
        jp e5_set
e56_fire:
        ld a,(v_stage)
        cp 5
        ret c
        ENGET en_state
        ld de,5
        or a
        sbc hl,de
        ret nz
        ld bc,12
        ld de,12
        jp bullet352

; case 9 (label_138)
et_9:
        call scroll_drift
        call off346
        ret c
        ENGET en_state
        inc hl
        ENSET en_state
        ld bc,110
        ld de,8
        call scmp
        jp c,e9_c
        ld bc,111
        ld de,16
        call scmp
        jp c,e9_c
        ld bc,112
e9_c:
        push bc
        PARAM
        ld a,h
        or l
        ld a,-8
        jp z,e9_y
        ld a,8
e9_y:
        call addy
        pop bc
        call set_cur
        ESTYPE 128
        ld bc,16
        ld de,16
        call tile351
        cp 1
        jp z,e9_k
        cp 4
        ret nz
e9_k:
        jp enemy_kill_cur

; case 10 / 11 (label_139/140)
et_10:
        call off346
        ret c
        ld hl,(v_cur_t)
        ld bc,121
        ld a,l
        cp 10
        jp z,e10_c
        ld bc,123
e10_c:
        push bc
        call sub_gt_half
        pop bc
        jp nc,e10_s
        inc bc
e10_s:
        call set_cur
        PARAM
        ld a,l
        ESADIR adir_800
        ESTYPE 32
        ld bc,16
        ld de,16
        call tile351
        cp 1
        jp z,e9_k
        cp 4
        ret nz
        jp enemy_kill_cur

; case 12 (label_141) wave
e12_wave: db 0,16,12,8,6,4,2,0,0,-2,-4,-6,-8,-12,-16,-16,-12,-8,-6,-4,-2,0,0,2,4,6,8,12,16
et_12:
        call off346
        ret c
        ENGET en_state
        ld a,h
        or a
        jp nz,e12_nw
        ld a,l
        or a
        jp z,e12_nw
        cp 29
        jp nc,e12_nw
        ld e,a
        ld d,0
        ld hl,e12_wave
        add hl,de
        ld a,(hl)
        call addy
e12_nw:
        PARAM
        ld a,h
        or l
        jp nz,e12_p1
        ld a,-6
        call addx
        ld bc,133
        call set_cur
        jp e12_t
e12_p1:
        dec hl
        ld a,h
        or l
        jp nz,e12_t
        ld a,6
        call addx
        ld bc,179
        call set_cur
e12_t:
        ESTYPE 32
        ENGET en_state
        inc hl
        ld de,29
        call scmp
        jp c,e12_st
        ld hl,1
e12_st:
        ENSET en_state
        ret

; case 13 (label_142)
et_13:
        call off346
        ret c
        ENGET en_state
        ld de,23
        call scmp
        ret nc
        ld de,22
        or a
        sbc hl,de
        jp nz,e13_b
        ld bc,144
        call set_cur
        ESTYPE 128
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ESAIM 800
        jp e13_inc
e13_b:
        ENGET en_state
        ld de,6
        call scmp
        jp c,e13_c
        ld bc,144
        call anim8_23
        jp z,e13_bc
        ld bc,145
e13_bc:
        call set_cur
        ESTYPE 128
        jp e13_inc
e13_c:
        ld a,8
        call addx
        ld bc,143
        call set_cur
e13_inc:
        ENGET en_state
        inc hl
        ENSET en_state
        ret

; case 14 (label_146)
et_14:
        call off346
        ret c
        ld bc,163
        call anim8_23
        jp z,e14_a
        ld bc,164
e14_a:
        PARAM
        ld a,l
        cp 4
        jp nc,e14_1
        ld bc,160
        jp e14_set
e14_1:  cp 8
        jp nc,e14_2
        ld bc,161
        jp e14_set
e14_2:  cp 12
        jp nc,e14_3
        ld bc,162
        jp e14_set
e14_3:  cp 18
        jp c,e14_set
        cp 19
        jp nc,e14_4
        ld a,-2
        call addx
        jp e14_set
e14_4:  cp 20
        jp nc,e14_5
        ld a,-8
        call addx
        jp e14_set
e14_5:
        ld a,-12
        call addx
e14_set:
        call set_cur
        PARAM
        ld de,18
        call scmp
        jp c,e14_inc
        ESTYPE 128
e14_inc:
        PARAM
        inc hl
        ENSET en_param
        ret

; case 22 (label_161)
et_22:
        call off346
        ret c
        ld a,12
        call addx
        ld bc,175
        ld a,(v_anim8)
        cp 4
        jp c,e22_c
        ld bc,176
e22_c:
        call set_cur
        ESTYPE 128
        ENGET en_state
        dec hl
        ld a,h
        or l
        ret nz
        ENSETK en_state,2
        ret

; case 64 (label_225)
et_64:
        call scroll_drift
        call off346
        ret c
        PARAM
        ld a,h
        or l
        ld a,-6
        jp z,e64_y
        ld a,6
e64_y:  call addy
        PARAM
        ld a,h
        or l
        jp nz,e64_p1
        ld hl,(v_cur_y)
        ld de,161
        call scmp
        jp c,enemy_kill_cur
        jp e64_s
e64_p1:
        ld hl,(v_cur_y)
        ld de,296
        call scmp
        jp nc,enemy_kill_cur
e64_s:
        ld bc,423
        call anim8_23
        jp z,e64_c
        ld bc,424
e64_c:  call set_cur
        ESTYPE 32
        ret

; case 99 (label_344) hidden stone carrier
et_99:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e99_o
        ld hl,(v_reverse_scroll)
        ld a,h
        or l
        ld a,-16
        jp z,e99_d
        ld a,16
e99_d:  call addx
e99_o:
        call off346
        ret c
        ld bc,1001
        call set_cur
        ESTYPE 8
        ret

; case 100 (label_261) Sentinel laser
et_100:
        ENGET en_state
        inc hl
        ENSET en_state
        ld de,22
        call scmp
        jp nc,e100_b
        ld bc,1000
        ld a,(v_anim8)
        and 1
        jp z,e100_s
        ld bc,151
e100_s: jp set_cur
e100_b:
        ld de,24
        call scmp
        jp nc,e100_c
        ld de,22
        or a
        sbc hl,de
        jp nz,e100_b2
        ld hl,8
        ld (v_fx_timer),hl
e100_b2:
        ld bc,152
        call set_cur
        ESTYPE 128
        ret
e100_c:
        ENGET en_state
        ld de,26
        call scmp
        ld bc,153
        jp c,e100_s
        ld de,28
        call scmp
        ld bc,154
        jp c,e100_s
        jp enemy_kill_cur

; case 101 / 102 (label_266/268) cannons
et_101:
        call scroll_drift
        call off346
        ret c
        ld hl,(v_cur_t)
        ld bc,106
        ld a,l
        cp 101
        jp z,e101_c
        ld bc,108
e101_c:
        ld (v_cur_c),bc
        PARAM
        inc hl
        ld a,l
        cp 80
        jp c,e101_p
        ld hl,0
e101_p:
        ENSET en_param
        ld hl,(v_cur_x)
        ld de,81
        call scmp
        jp c,e101_set
        PARAM
        ld a,l
        cp 24
        jp c,e101_f
        cp 34
        jp nc,e101_f
        ld hl,(v_cur_c)
        inc hl
        ld (v_cur_c),hl
e101_f:
        PARAM
        ld a,l
        cp 34
        jp z,e101_fire
        cp 42
        jp z,e101_fire
        cp 50
        jp nz,e101_set
e101_fire:
        ld hl,9
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld de,8
        add hl,de
        ld (sp_x),hl
        ld hl,0
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        ld hl,(v_cur_t)
        ld a,l
        cp 101
        jp nz,e101_lo
        ld hl,(v_cur_y)
        ld de,-12
        add hl,de
        ld (sp_y),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
        jp e101_set
e101_lo:
        ld hl,(v_cur_y)
        ld de,30
        add hl,de
        ld (sp_y),hl
        ld hl,1
        ld (sp_param),hl
        call spawn349
e101_set:
        ld bc,(v_cur_c)
        call set_cur
        ESTYPE 32
        ret

; case 103 (label_270) wall turret (stage 1: never fires)
et_103:
        call scroll_drift
        call off346
        ret c
        PARAM
        push hl
        call sub_gt_half
        pop bc
        jp nc,e103_c
        inc bc
e103_c:
        call set_cur
        ESTYPE 32
        ENGET en_state
        inc hl
        ENSET en_state
        ld a,(v_stage)
        cp 1
        jp nz,e103_s2
        ENGET en_state
        ld de,501
        call scmp
        ret c
        ENSETK en_state,1
        ret
e103_s2:
        ENGET en_state
        ld de,145
        call scmp
        jp c,e103_f
        ENSETK en_state,1
e103_f:
        ld hl,(v_cur_x)
        ld de,113
        call scmp
        ret c
        ENGET en_state
        ld de,20
        or a
        sbc hl,de
        ret nz
        ld bc,12
        ld (b_ox),bc
        ld (b_oy),bc
        PARAM
        ld de,113
        or a
        sbc hl,de
        jp nz,e103_115
        ld hl,(v_pl_y)
        ld de,(v_cur_y)
        call scmp
        ret nc
        ld bc,12
        ld de,8
        jp bullet352
e103_115:
        PARAM
        ld de,115
        or a
        sbc hl,de
        jp nz,e103_117
        ld hl,(v_cur_y)
        ld de,(v_pl_y)
        call scmp
        ret nc
        ld bc,12
        ld de,16
        jp bullet352
e103_117:
        PARAM
        ld de,117
        or a
        sbc hl,de
        jp nz,e103_119
        ld hl,(v_cur_x)
        ld de,(v_pl_x)
        call scmp
        ret nc
        ld bc,16
        ld de,12
        jp bullet352
e103_119:
        PARAM
        ld de,119
        or a
        sbc hl,de
        ret nz
        ld hl,(v_pl_x)
        ld de,(v_cur_x)
        call scmp
        ret nc
        ld bc,8
        ld de,12
        jp bullet352

; case 105 (label_272) wall caterpillar
et_105:
        call off346
        ret c
        ld a,(v_anim8)
        and 1
        jp nz,e105_s
        ENGET en_state
        dec hl
        ld a,h
        or l
        jp nz,e105_a
        ld a,-16
        call addx
e105_a:
        ENGET en_state
        ld de,20
        call scmp
        jp c,e105_b
        ld a,16
        call addx
e105_b:
        ENGET en_state
        dec hl
        ld a,h
        or l
        jp nz,e105_c
        ld hl,(v_cur_x)
        push hl
        PARAM
        ex de,hl
        pop hl
        call scmp
        jp z,e105_b2
        jp nc,e105_c
e105_b2:
        ENSETK en_state,2
e105_c:
        ENGET en_state
        ld de,2
        call scmp
        jp c,e105_d
        inc hl
        ENSET en_state
e105_d:
        ENGET en_state
        ld de,6
        or a
        sbc hl,de
        call z,bullet354
        ENGET en_state
        ld de,9
        or a
        sbc hl,de
        call z,bullet354
e105_s:
        ld bc,130
        call set_cur
        ESTYPE 32
        ret

; case 106 / 107 (label_273/274) switch plugs
et_106:
        call scroll_drift
        call off346
        ret c
        ld hl,(v_cur_t)
        ld bc,135
        ld a,l
        cp 106
        jp z,e106_c
        ld bc,137
e106_c:
        push bc
        call sub_gt_half
        pop bc
        jp nc,e106_s
        inc bc
e106_s:
        call set_cur
        ESTYPE 32
        ret

; case 108 (label_275)
et_108:
        call off346
        ret c
        ld a,-16
        call addx
        ld bc,159
        call set_cur
        ESTYPE 128
        ret

; case 109 / 110 (label_276/278) Kraken tentacles
et_109:
        PARAM
        ld a,l
        cp 42
        jp z,enemy_kill_cur
        ld (v_cur_k),a
        ld hl,(v_cur_t)
        ld a,l
        cp 109
        ld a,(v_cur_k)
        jp nz,e110
        cp 3
        ld bc,185
        jp c,e109_set
        jp nz,e109_a
        ld bc,186
        push bc
        ld a,-16
        call addy
        pop bc
        jp e109_set
e109_a: cp 16
        ld bc,186
        jp c,e109_set
        cp 25
        jp nc,e109_b
        sub 16
        ld c,a
        ld b,0
        ld hl,187
        add hl,bc
        ld b,h
        ld c,l
        push bc
        ld a,-16
        call addy
        pop bc
        jp e109_set
e109_b: cp 32
        ld bc,195
        jp c,e109_set
        sub 32
        ld c,a
        ld b,0
        ld hl,194
        or a
        sbc hl,bc
        ld b,h
        ld c,l
        push bc
        ld a,16
        call addy
        pop bc
        jp e109_set
e110:
        cp 3
        ld bc,196
        jp c,e109_set
        cp 16
        ld bc,197
        jp c,e109_set
        cp 25
        jp nc,e110_b
        sub 16
        ld c,a
        ld b,0
        ld hl,198
        add hl,bc
        ld b,h
        ld c,l
        jp e109_set
e110_b: cp 32
        ld bc,206
        jp c,e109_set
        sub 32
        ld c,a
        ld b,0
        ld hl,205
        or a
        sbc hl,bc
        ld b,h
        ld c,l
e109_set:
        call set_cur
        ld a,(v_cur_k)
        cp 16
        jp c,e109_inc
        ESTYPE 128
e109_inc:
        PARAM
        inc hl
        ENSET en_param
        ret

; case 125 (label_301) launchers
et_125:
        call scroll_drift
        call off346
        ret c
        ENGET en_state
        inc hl
        ld de,57
        call scmp
        jp c,e125_s
        ld hl,1
e125_s: ENSET en_state
        PARAM
        ld (v_cur_c),hl
        ld hl,(v_cur_x)
        ld de,201
        call scmp
        jp c,e125_set
        ENGET en_state
        ld de,24
        call scmp
        jp c,e125_set
        ld de,36
        call scmp
        jp nc,e125_set
        ld hl,(v_cur_c)
        inc hl
        inc hl
        ld (v_cur_c),hl
e125_set:
        ld bc,(v_cur_c)
        call set_cur
        ESTYPE 32
        ENGET en_state
        ld de,36
        or a
        sbc hl,de
        ret nz
        ld hl,(v_cur_x)
        ld de,201
        call scmp
        ret c
        ld hl,64
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld de,6
        add hl,de
        ld (sp_x),hl
        ld hl,50
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        PARAM
        ld de,378
        or a
        sbc hl,de
        jp nz,e125_lo
        ld hl,(v_cur_y)
        ld de,-4
        add hl,de
        ld (sp_y),hl
        ld hl,0
        ld (sp_param),hl
        jp spawn349
e125_lo:
        ld hl,(v_cur_y)
        ld de,16
        add hl,de
        ld (sp_y),hl
        ld hl,1
        ld (sp_param),hl
        jp spawn349

; case 199 (label_345) Volca-Stone item
et_199:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,e199_o
        ENGET en_state
        ld de,2
        call scmp
        jp c,e199_o
        ld hl,(v_reverse_scroll)
        ld a,h
        or l
        ld a,-16
        jp z,e199_d
        ld a,16
e199_d: call addx
e199_o:
        call off346
        ret c
        ENGET en_state
        ld bc,90
        ld de,32
        call scmp
        jp c,e199_c
        ld bc,91
e199_c: call set_cur
        ESTYPE 16
        ENGET en_state
        inc hl
        ld de,34
        call scmp
        jp c,e199_s
        ld hl,2
e199_s: ENSET en_state
        ret

; case 200 (label_310) jumping crab
et_200:
        call scroll_drift
        call off346
        ret c
        ld a,(v_anim8)
        cp 2
        jp z,e200_a
        cp 6
        jp nz,e200_set
e200_a:
        PARAM
        inc hl
        ld a,l
        cp 18
        jp c,e200_p
        ld hl,2
e200_p: ENSET en_param
        ld a,l
        cp 2
        jp c,e200_set
        cp 5
        jp c,e200_dn
        cp 7
        jp c,e200_set
        cp 13
        jp c,e200_up
        cp 15
        jp c,e200_set
e200_dn:
        ld a,16
        call addy
        jp e200_set
e200_up:
        ld a,-16
        call addy
e200_set:
        ld bc,150
        call set_cur
        ESTYPE 32
        ld a,(v_anim8)
        cp 2
        jp z,e200_f
        cp 6
        ret nz
e200_f:
        PARAM
        ld a,l
        cp 5
        jp z,e200_f2
        cp 13
        ret nz
e200_f2:
        ld hl,(v_pl_x)
        ld de,(v_cur_x)
        call scmp
        ret nc                  ; need x > pl_x
        ld hl,2
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld de,-24
        add hl,de
        ld (sp_x),hl
        ld hl,(v_cur_y)
        ld de,44
        add hl,de
        ld (sp_y),hl
        ld hl,0
        ld (sp_sc),hl
        ld (sp_param),hl
        ld hl,1
        ld (sp_hp),hl
        jp spawn349

; case 201 (label_311) waterfall drop
et_201:
        call scroll_drift
        call off347
        ret c
        ld a,12
        call addy
        ld bc,134
        call set_cur
        ESTYPE 128
        ret

; case 250 (label_374..380) Ocular Sentinel #1
et_250:
        ENGET en_state
        ld a,l
        cp 1
        jp z,s250_1
        cp 2
        jp z,s250_2
        cp 3
        jp z,s250_3
        cp 4
        jp z,s250_4
        cp 6
        jp z,s250_4
        cp 8
        jp z,s250_4
        cp 10
        jp z,s250_4
        cp 5
        jp z,s250_5
        cp 7
        jp z,s250_5
        cp 9
        jp z,s250_5
        cp 11
        jp z,s250_11
        ret
s250_1:
        PARAM
        ld a,h
        or l
        jp nz,s250_1a
        ENSETK en_param,1
s250_1a:
        ld a,-16
        call addx
        ld hl,(v_cur_x)
        ld de,273
        call scmp
        jp nc,s250_set180
        ENGET en_state
        inc hl
        ENSET en_state
        ENSETK en_param,0
s250_set180:
        ld bc,180
        call set_cur
        ESTYPE 32
        ret
s250_2:
        PARAM
        inc hl
        ENSET en_param
        ld de,6
        call scmp
        jp c,s250_set180
s250_next:
        ENGET en_state
        inc hl
        ENSET en_state
        ENSETK en_param,0
        jp s250_set180
s250_3:
        ld a,(v_anim8)
        and 1
        jp nz,s250_set180
        ld a,16
        call addx
        ld hl,(v_cur_x)
        ld de,449
        call scmp
        jp c,s250_3a
        ld hl,448
        ld (v_cur_x),hl
s250_3a:
        PARAM
        inc hl
        ENSET en_param
        ld de,11
        call scmp
        jp c,s250_set180
        ENSETK en_param,0
        ENGET en_state
        inc hl
        ENSET en_state
        jp s250_set180
s250_4:
        PARAM
        ld a,h
        or l
        jp nz,s250_4a
        ld hl,100
        ld (sp_id),hl
        ld hl,64
        ld (sp_x),hl
        ld hl,0
        ld (sp_sc),hl
        ld (sp_param),hl
        ld hl,1
        ld (sp_hp),hl
        ld hl,(v_cur_y)
        ld de,24
        add hl,de
        ld (sp_y),hl
        call spawn349
        ld hl,(v_cur_y)
        ld de,90
        add hl,de
        ld (sp_y),hl
        call spawn349
s250_4a:
        ld bc,180
        ENGET en_state
        ld de,10
        call scmp
        jp c,s250_4b
        PARAM
        ld de,16
        call scmp
        jp c,s250_4b
        ld bc,235
s250_4b:
        call set_cur
        ESTYPE 32
        PARAM
        inc hl
        ENSET en_param
        ld de,32
        call scmp
        ret c
        ENSETK en_param,0
        ENGET en_state
        inc hl
        ENSET en_state
        ret
s250_5:
        PARAM
        ld (v_cur_k),hl
        ld a,(v_anim8)
        and 1
        jp nz,s250_5b
        ld a,l
        ld b,-16
        cp 4
        jp c,s250_5y
        ld b,16
        cp 12
        jp c,s250_5y
        ld b,-16
        cp 20
        jp c,s250_5y
        ld b,16
        cp 28
        jp c,s250_5y
        ld b,-16
        cp 32
        jp nc,s250_5p
s250_5y:
        ld a,b
        call addy
s250_5p:
        PARAM
        inc hl
        ENSET en_param
s250_5b:
        PARAM
        ld de,32
        call scmp
        jp c,s250_5c
        ENGET en_state
        inc hl
        ENSET en_state
        ENSETK en_param,0
s250_5c:
        ld bc,180
        call set_cur
        ESTYPE 32
        ld hl,(v_cur_k)
        ld de,21
        call scmp
        ret nc
        ld a,(v_anim8)
        cp 2
        jp z,s250_pop
        cp 6
        ret nz
s250_pop:
        call hsp_rand
        ld c,7
        call udiv16_8
        add a,45
        ld l,a
        ld h,0
        ld (sp_param),hl
        ld hl,3
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld de,32
        add hl,de
        ld (sp_x),hl
        ld hl,(v_cur_y)
        ld de,56
        add hl,de
        ld (sp_y),hl
        ld hl,10
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        jp spawn349
s250_11:
        PARAM
        ld a,l
        cp 4
        jp c,s250_11a
        cp 7
        jp nc,s250_11a
        ld a,16
        call addy
s250_11a:
        PARAM
        ld de,18
        call scmp
        jp c,s250_11b
        ld a,-16
        call addy
s250_11b:
        PARAM
        inc hl
        ENSET en_param
        ld hl,(v_cur_y)
        ld de,-31
        call scmp
        jp c,enemy_kill_cur
        ld bc,235
        call set_cur
        ESTYPE 32
        ret

; case 251 (label_381..387) Ocular Sentinel #2
et_251:
        ENGET en_state
        ld de,32
        call scmp
        jp nc,s251_32
        ld de,13
        call scmp
        jp nc,s251_inc
        ld a,l
        cp 12
        jp z,s251_12
        cp 3
        jp nc,s251_inc
        cp 2
        jp z,s251_2
        cp 1
        jp z,s251_1
        ret
s251_inc:
        ENGET en_state
        inc hl
        ENSET en_state
s251_set:
        ld bc,180
        call set_cur
        ESTYPE 32
        ret
s251_12:
        ld a,-16
        call addy
        ld hl,(v_cur_y)
        ld de,177
        call scmp
        jp nc,s251_set
        jp s251_inc
s251_2:
        ld a,16
        call addy
        ld hl,(v_cur_y)
        ld de,208
        call scmp
        jp c,s251_set
        jp s251_inc
s251_32:
        ld hl,(v_scroll_sub)
        ld a,h
        or a
        jp nz,s251_32a
        ld a,l
        or a
        jp z,s251_32m
        cp 4
        jp nz,s251_32a
s251_32m:
        ld a,-16
        call addx
s251_32a:
        ld hl,(v_cur_x)
        ld de,1
        call scmp
        jp c,enemy_kill_cur
        ld bc,180
        call set_cur
        ESTYPE 32
        ld hl,(v_cur_x)
        ld de,129
        call scmp
        jp c,s251_32n
        ENGET en_state
        ld de,40
        or a
        sbc hl,de
        jp nz,s251_60
        ld hl,48
        ld de,24
        ld bc,0
        call s251_mine
        jp s251_32n
s251_60:
        ENGET en_state
        ld de,60
        or a
        sbc hl,de
        jp nz,s251_32n
        ld hl,48
        ld de,72
        ld bc,1
        call s251_mine
s251_32n:
        ENGET en_state
        inc hl
        ld de,72
        call scmp
        jp c,s251_st
        ld hl,32
s251_st:
        ENSET en_state
        ret
; spawn349(13, x + HL, y + DE, 0, 1, BC)
s251_mine:
        ld (sp_param),bc
        push de
        ld de,(v_cur_x)
        add hl,de
        ld (sp_x),hl
        pop hl
        ld de,(v_cur_y)
        add hl,de
        ld (sp_y),hl
        ld hl,13
        ld (sp_id),hl
        ld hl,0
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        jp spawn349
s251_1:
        ENGET en_state
        inc hl
        ENSET en_state
        ld a,16
        call addy
        ld bc,180
        call set_cur
        ESTYPE 32
        ; ceiling debris es 35..38
        push ix
        ESN 35
        ld hl,(v_cur_x)
        ld de,-24
        add hl,de
        ld de,64
        ld bc,139
        call es_set
        ld de,1024+12
        call es_flag
        ld a,49
        ESADIR adir_200
        ld de,120
        call es_gravity
        ESN 36
        ld hl,(v_cur_x)
        ld de,8
        add hl,de
        ld de,62
        ld bc,139
        call es_set
        ld de,1024+12
        call es_flag
        ld a,59
        ESADIR adir_440
        ld de,120
        call es_gravity
        ESN 37
        ld hl,(v_cur_x)
        ld de,48
        add hl,de
        ld de,78
        ld bc,139
        call es_set
        ld de,1024+12
        call es_flag
        ld a,3
        ESADIR adir_460
        ld de,120
        call es_gravity
        ESN 38
        ld hl,(v_cur_x)
        ld de,64
        add hl,de
        ld de,64
        ld bc,139
        call es_set
        ld de,1024+12
        call es_flag
        ld a,8
        ESADIR adir_320
        ld de,120
        call es_gravity
        pop ix
        ld hl,343
        ld b,7
s251_pk:
        push bc
        push hl
        ld de,0
        ld bc,1
        call poke
        pop hl
        push hl
        ld de,1
        ld bc,1
        call poke
        pop hl
        inc hl
        pop bc
        djnz s251_pk
        ret

; case 300 / 301 (label_339/340) CAUTION
et_300:
        PARAM
        ld de,653
        or a
        sbc hl,de
        call z,scroll_drift
        ENGET en_state
        ld (v_cur_k),hl
        ld bc,650
        call c300_blink
        jp c300_tail
et_301:
        PARAM
        ld de,653
        or a
        sbc hl,de
        call z,scroll_drift
        ENGET en_state
        ld (v_cur_k),hl
        PARAM
        ld b,h
        ld c,l
        call c300_blink
c300_tail:
        ld hl,(v_cur_k)
        ld de,29
        call scmp
        jp nc,enemy_kill_cur
        call set_cur
        ENGET en_state
        inc hl
        ENSET en_state
        ret
; BC = 1000 when k in 5..8, 13..16, 21..24
c300_blink:
        ld a,(v_cur_k)
        cp 5
        ret c
        cp 9
        jp c,cb_hide
        cp 13
        ret c
        cp 17
        jp c,cb_hide
        cp 21
        ret c
        cp 25
        ret nc
cb_hide:
        ld bc,1000
        ret

; case 302 (label_341) boss explosion
et_302:
        ENGET en_state
        ld a,l
        ld bc,530
        cp 3
        jp c,e302_s
        ld bc,531
        cp 5
        jp c,e302_s
        ld bc,532
        cp 7
        jp c,e302_s
        ld bc,533
        cp 9
        jp nc,enemy_kill_cur
e302_s: call set_cur
        ENGET en_state
        inc hl
        ENSET en_state
        ret

; case 303 (label_343) waterfall flow
et_303:
        call scroll_drift
        call off346
        ret c
        ld bc,234
        ld a,(v_anim8)
        cp 4
        jp c,e303_c
        ld bc,1000
e303_c: call set_cur
        ld hl,(v_waterfall1_off)
        ld a,h
        or l
        ret z
        jp enemy_kill_cur

; case 500 (label_438..443) Kraken
k_pt:   dw 0,8,16,24,40,48,56,64,80,88,96,104,120,128,136,144
k_px:   dw 448,440,464,440,440,448,456,448,464,440,448,440,456,464,440,432
k_py:   dw 152,304,216,112,320,128,248,176,216,304,112,248,184,260,120,320
k_tt:   dw 4,16,28,40,52,64,76,88
k_tid:  dw 109,110,109,110,109,110,109,110
k_tx:   dw 352,160,80,320,384,96,224,352
k_ty:   dw 368,96,368,96,368,96,368,96
et_500:
        ld hl,(v_boss_timer)
        dec hl
        ld (v_boss_timer),hl
        ld de,1
        call scmp
        jp nc,k_alive
        ENSETK en_state,1000
        ret
k_alive:
        ld hl,(v_boss_pat)
        ld a,l
        or a
        jp z,k_p03
        cp 3
        jp z,k_p03
        cp 1
        jp z,k_p14
        cp 4
        jp z,k_p14
        cp 2
        jp z,k_p2
        cp 5
        jp z,k_p5
        jp k_draw
k_p03:
        push ix
        ESN 35
        ld hl,(v_boss_pat_t)
        ld b,1
        call sdiv_pow2
        ld a,l
        and 3
        ld c,a
        ld b,0
        ld hl,155
        add hl,bc
        ld b,h
        ld c,l
        ld hl,512
        ld de,224
        call es_set
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,25
        call scmp
        jp c,k_p03e
        ld hl,(v_boss_pat)
        inc hl
        ld (v_boss_pat),hl
        ld hl,0
        ld (v_boss_pat_t),hl
        call es_kill
k_p03e:
        pop ix
        jp k_draw
k_p14:
        ld a,(v_boss_pat_t)
        ld hl,(v_boss_pat_t)
        ld b,a
        ld a,h
        or a
        jp nz,k_p14i
        ld a,b
        or a
        jp z,k_p14s
        cp 4
        jp z,k_p14s
        cp 8
        jp z,k_p14s
        cp 12
        jp nz,k_p14i
k_p14s:
        ld hl,108
        ld (sp_id),hl
        ld hl,496
        ld (sp_x),hl
        ld hl,224
        ld (sp_y),hl
        ld hl,10
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
k_p14i:
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,16
        call scmp
        jp c,k_draw
        ld hl,(v_boss_pat)
        inc hl
        ld (v_boss_pat),hl
        ld hl,0
        ld (v_boss_pat_t),hl
        jp k_draw
k_p2:
        ld b,16
        ld c,0
        ld hl,k_pt
k_p2l:
        push bc
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(v_boss_pat_t)
        or a
        sbc hl,de
        jp nz,k_p2n
        ld a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,k_px
        call k_tabword
        ld (sp_x),hl
        ld hl,k_py
        call k_tabword
        ld (sp_y),hl
        ld hl,14
        ld (sp_id),hl
        ld hl,10
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
k_p2n:
        pop hl
        inc hl
        inc hl
        pop bc
        inc c
        djnz k_p2l
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,160
        call scmp
        jp c,k_draw
        ld hl,3
        ld (v_boss_pat),hl
        ld hl,0
        ld (v_boss_pat_t),hl
        jp k_draw
k_p5:
        ld b,8
        ld c,0
        ld hl,k_tt
k_p5l:
        push bc
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(v_boss_pat_t)
        or a
        sbc hl,de
        jp nz,k_p5n
        ld a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,k_tid
        call k_tabword
        ld (sp_id),hl
        ld hl,k_tx
        call k_tabword
        ld (sp_x),hl
        ld hl,k_ty
        call k_tabword
        ld (sp_y),hl
        ld hl,10
        ld (sp_sc),hl
        ld hl,1
        ld (sp_hp),hl
        ld hl,0
        ld (sp_param),hl
        call spawn349
k_p5n:
        pop hl
        inc hl
        inc hl
        pop bc
        inc c
        djnz k_p5l
        ld hl,(v_boss_pat_t)
        inc hl
        ld (v_boss_pat_t),hl
        ld de,96
        call scmp
        jp c,k_draw
        ld hl,0
        ld (v_boss_pat),hl
        ld (v_boss_pat_t),hl
k_draw:
        ld bc,700
        ld a,(v_anim8)
        cp 4
        jp c,k_d1
        ld bc,701
k_d1:
        ld a,(v_boss_pat)
        cp 1
        jp z,k_d2
        cp 4
        jp nz,k_d3
k_d2:   ld bc,702
k_d3:   call set_cur
        ESTYPE 32
        ret
; HL = table + DE -> HL = word
k_tabword:
        push de
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        pop de
        ret
