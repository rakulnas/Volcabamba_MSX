; =============================================================================
; v4 core - player, weapons (FIX23 player.inc / weapons.inc, labels 096-118)
; Player = es 50, shots = es 300..305
; =============================================================================

; label_106 shot direction (port: mode 1 = directional; B (dirbtn) cycles)
dir106:
        ld hl,(v_dirbtn)
        ld a,h
        or l
        jp z,d106_nobtn
        ld hl,(v_dirbtn_latch)
        ld a,h
        or l
        ret nz
        ld hl,(v_shot_dir)
        inc hl
        ld a,l
        cp 4
        jp c,d106_s
        ld hl,0
d106_s:
        ld (v_shot_dir),hl
        ld hl,1
        ld (v_dirbtn_latch),hl
        ret
d106_nobtn:
        ld hl,0
        ld (v_dirbtn_latch),hl
        ld a,(v_stick)
        bit 4,a
        ret nz
        ld c,a
        and 5
        jp z,d106_a
        ld hl,2
        ld (v_shot_dir),hl
d106_a:
        ld a,c
        and 10
        jp z,d106_b
        ld hl,0
        ld (v_shot_dir),hl
d106_b:
        ld a,c
        and 3
        cp 3
        jp nz,d106_c
        ld hl,3
        ld (v_shot_dir),hl
d106_c:
        ld a,c
        and 12
        cp 12
        jp nz,d106_d
        ld hl,3
        ld (v_shot_dir),hl
d106_d:
        ld a,c
        and 6
        cp 6
        jp nz,d106_e
        ld hl,1
        ld (v_shot_dir),hl
d106_e:
        ld a,c
        and 9
        cp 9
        ret nz
        ld hl,1
        ld (v_shot_dir),hl
        ret

; label_364 (score/sound side effects only: fx_timer)
enemy_kill364:
        ld hl,10
        ld (v_fx_timer),hl
        ret

; label_102 pickup stone: es_check(50, 16)
pickup102:
        ESN 50
        ld de,16
        call es_check
        bit 7,h
        ret nz
        push hl
        call es_ptr             ; IX = picked enemy record
        call es_getx
        ld (pk_x),hl
        call es_gety
        ld (pk_y),hl
        pop hl
        push hl
        ld de,-100
        add hl,de
        ld (v_cur_i),hl
        ld hl,0
        ENSET en_state
        call es_kill
        ld hl,1000
        call add_score
        ENGET en_param
        ld de,v_stone_got
        add hl,de
        ld (hl),1
        pop hl
        ESN 30
        ld hl,(pk_y)
        ld de,8
        add hl,de
        ex de,hl
        ld hl,(pk_x)
        ESSETK 93
        ld hl,20
        ld (v_stone_popup),hl
        ret
pk_x    equ 0xEC70
pk_y    equ 0xEC72

; label_103 touch: needs shot button, es_check(50, 8)
touch103:
        ld a,(v_stick)
        bit 4,a
        ret z
        ESN 50
        ld de,8
        call es_check
        bit 7,h
        ret nz
        ld de,-100
        add hl,de
        ld (v_cur_i),hl
        call enemy_kill364
        ENSETK en_state,1000
        ENGET en_score
        jp add_score

; label_105 stone popup
popup105:
        ld hl,(v_stone_popup)
        ld de,1
        call scmp
        ret c                   ; <= 0
        ESN 30
        call es_getx
        ld (pk_x),hl
        call es_gety
        ld (pk_y),hl
        ld hl,(v_stone_popup)
        dec hl
        ld (v_stone_popup),hl
        ld de,1
        call scmp
        jp nc,p105_live
p105_kill:
        call es_kill
        ld hl,0
        ld (v_stone_popup),hl
        ret
p105_live:
        ld hl,(v_scroll_sub)
        ld a,h
        or l
        jp nz,p105_nx
        ld hl,(pk_x)
        ld de,-16
        add hl,de
        ld (pk_x),hl
p105_nx:
        ld hl,(pk_x)
        ld de,33
        call scmp
        jp c,p105_kill          ; x <= 32
        ld bc,93
        ld a,(v_anim8)
        and 1
        jp nz,p105_c
        ld bc,1000
p105_c:
        ld hl,(pk_x)
        ld de,(pk_y)
        jp es_set

; ---------------------------------------------------------------- label_109 fire
fire109:
        xor a
        ld (f_any),a
        ; sx = (pl_x + 4) / 16 * 16 ; sy likewise (C truncation)
        ld hl,(v_pl_x)
        ld de,4
        add hl,de
        call sdiv16
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld (f_sx),hl
        ld hl,(v_pl_y)
        ld de,4
        add hl,de
        call sdiv16
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld (f_sy),hl
        ; front side (shot_on[0][i], es 300+i)
        ld b,0
f109_front:
        ld a,b
        cp 3
        jp nc,f109_rear0
        ld hl,v_shot_on
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        or a
        jp z,f109_ff
        inc b
        jp f109_front
f109_ff:
        ld (hl),1
        ld hl,300
        add hl,de
        call es_ptr
        ld a,(v_shot_dir)
        call fire_front
        ld a,1
        ld (f_any),a
f109_rear0:
        ld b,0
f109_rear:
        ld a,b
        cp 3
        jp nc,f109_done
        ld hl,v_shot_on+3
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        or a
        jp z,f109_rf
        inc b
        jp f109_rear
f109_rf:
        ld (hl),1
        ld hl,303
        add hl,de
        call es_ptr
        ld a,(v_shot_dir)
        call fire_rear
        ld a,1
        ld (f_any),a
f109_done:
        ld a,(f_any)
        or a
        ret z
        ld hl,3
        ld (v_shot_cool),hl
        ret
f_any   equ 0xEC74
f_sx    equ 0xEC76
f_sy    equ 0xEC78

; A = shot_dir ; IX = shot record
fire_front:
        or a
        jp nz,ff1
        ld hl,(f_sy)
        ld de,-40
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ESSETK 10
        ld a,32
        jp ff_v
ff1:    cp 1
        jp nz,ff2
        ld hl,(f_sy)
        ld de,-24
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ld bc,24
        add hl,bc
        ESSETK 11
        ld a,24
        jp ff_v
ff2:    cp 2
        jp nz,ff3
        ld de,(f_sy)
        ld hl,(f_sx)
        ld bc,40
        add hl,bc
        ESSETK 12
        ld a,16
        jp ff_v
ff3:
        ld hl,(f_sy)
        ld de,24
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ld bc,24
        add hl,bc
        ESSETK 13
        ld a,8
ff_v:
        ESADIR adir_3200
        ret

fire_rear:
        or a
        jp nz,fr1
        ld hl,(f_sy)
        ld de,40
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ESSETK 10
        ld a,0
        jp ff_v
fr1:    cp 1
        jp nz,fr2
        ld hl,(f_sy)
        ld de,24
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ld bc,-24
        add hl,bc
        ESSETK 11
        ld a,56
        jp ff_v
fr2:    cp 2
        jp nz,fr3
        ld de,(f_sy)
        ld hl,(f_sx)
        ld bc,-40
        add hl,bc
        ESSETK 12
        ld a,48
        jp ff_v
fr3:
        ld hl,(f_sy)
        ld de,-24
        add hl,de
        ex de,hl
        ld hl,(f_sx)
        ld bc,-24
        add hl,bc
        ESSETK 13
        ld a,40
        jp ff_v

; ---------------------------------------------------------------- label_115
; shot_tile115(px = HL, py = DE) -> NZ if blocked (attr 1 or 4, or stage 5 attr 3)
shot_tile115:
        ; c = px/16 clamped 0..31 (negative -> 0), r = py/16 clamped 0..21: same as C truncation + clamp
        bit 7,h
        jp nz,st_c0
        ld a,h
        cp 2
        jp nc,st_c31
        ld a,l
        rrca
        rrca
        rrca
        rrca
        and 0x0F
        bit 0,h
        jp z,st_cl
        or 0x10
st_cl:  ld l,a
        jp st_r
st_c0:  ld l,0
        jp st_r
st_c31: ld l,31
st_r:   ld h,0
        bit 7,d
        jp nz,st_r0
        ; py >= 352 -> 21
        ld a,d
        cp 1
        jp c,st_rlo
        jp nz,st_r21
        ld a,e
        cp 352-256
        jp nc,st_r21
        ; 256..351 : r = 16 + (e >> 4)
        rrca
        rrca
        rrca
        rrca
        and 0x0F
        add a,16
        ld e,a
        jp st_go
st_rlo: ld a,e
        rrca
        rrca
        rrca
        rrca
        and 0x0F
        ld e,a
        jp st_go
st_r0:  ld e,0
        jp st_go
st_r21: ld e,21
st_go:  ld d,0
        call va_rok
        cp 1
        jp z,st115_y
        cp 4
        jp z,st115_y
        ld c,a
        ld a,(v_stage)
        cp 5
        jp nz,st115_n
        ld a,c
        cp 3
        jp z,st115_y
st115_n:
        xor a
        ret
st115_y:
        or a
        ret

; ---------------------------------------------------------------- label_113
; shot113(side = s_side 0/1, i = s_i)
s_side  equ 0xEC7A
s_i     equ 0xEC7B
s_x     equ 0xEC7C
s_y     equ 0xEC7E
s_o     equ 0xEC80
s_blk   equ 0xEC82
s_e     equ 0xEC84

shot113:
        ld a,(s_side)
        or a
        ld hl,300
        jp z,s113_n
        ld hl,303
s113_n:
        ld a,(s_i)
        ld e,a
        ld d,0
        add hl,de
        call es_ptr
        call es_getx
        ld (s_x),hl
        call es_gety
        ld (s_y),hl
        ld a,(ix+ES_CHR)
        sub 10
        ld (s_o),a
        ; out of area -> kill
        ld hl,(s_x)
        ld de,33
        call scmp
        jp c,s113_kill
        ld de,576
        call scmp
        jp nc,s113_kill
        ld hl,(s_y)
        ld de,33
        call scmp
        jp c,s113_kill
        ld de,416
        call scmp
        jp c,s113_in
s113_kill:
        call es_kill
s113_off:
        ld a,(s_side)
        ld hl,v_shot_on
        or a
        jp z,s113_k2
        ld hl,v_shot_on+3
s113_k2:
        ld a,(s_i)
        ld e,a
        ld d,0
        add hl,de
        ld (hl),0
        ret
s113_in:
        ; position adjust for the drawn copy, then x -= 64, y -= 64
        ld a,(s_o)
        ld b,a
        ld a,(s_side)
        or a
        ld hl,(s_x)
        ld de,(s_y)
        jp nz,s113_rear
        ld a,b
        or a
        jp nz,s113_f1
        ld a,8
        call add_de_a
        jp s113_adj
s113_f1:
        cp 1
        jp nz,s113_f2
        ld bc,-8
        add hl,bc
        ld a,8
        call add_de_a
        jp s113_adj
s113_f2:
        cp 2
        jp nz,s113_f3
        ld bc,-8
        add hl,bc
        jp s113_adj
s113_f3:
        ld bc,-8
        add hl,bc
        ld a,-8
        call add_de_a
        jp s113_adj
s113_rear:
        ld a,b
        or a
        jp nz,s113_r1
        ld a,-8
        call add_de_a
        jp s113_adj
s113_r1:
        cp 1
        jp nz,s113_r2
        ld bc,8
        add hl,bc
        ld a,-8
        call add_de_a
        jp s113_adj
s113_r2:
        cp 2
        jp nz,s113_r3
        ld bc,8
        add hl,bc
        jp s113_adj
s113_r3:
        ld bc,8
        add hl,bc
        ld a,8
        call add_de_a
s113_adj:
        ; add_copy(2000 + o*4 + fr*2 + side, x, y)
        push hl
        push de
        ld a,(s_o)
        add a,a
        add a,a
        ld c,a
        ld a,(v_anim8)
        and 1
        add a,a
        add a,c
        ld c,a
        ld a,(s_side)
        add a,c
        ld c,a
        ld b,0
        push hl
        ld hl,2000
        add hl,bc
        ld b,h
        ld c,l
        pop hl
        call add_copy
        pop de
        pop hl
        ld bc,-64
        add hl,bc
        ld (s_x),hl
        ex de,hl
        add hl,bc
        ld (s_y),hl
        xor a
        ld (s_blk),a
        jp s113_hit
; tile probes (evaluated lazily: only their OR is used, at label_114)
s113_probes:
        IF FAST
        ; MSX2 fast variant: centre probes only (exact variant: 3 or 6 probes like the original)
        ld a,(s_o)
        cp 1
        jp z,s113_q1
        cp 3
        jp z,s113_q1
        cp 2
        jp z,s113_q2
        ld bc,16
        ld de,8
        jp s113_probe
s113_q1:
        ld bc,8
        ld de,8
        jp s113_probe
s113_q2:
        ld bc,8
        ld de,8
        call s113_probe
        ld bc,8
        ld de,24
        jp s113_probe
        ELSE
        ld a,(s_o)
        or a
        jp nz,s113_t1
        ld bc,16
        ld de,-16
        call s113_probe
        ld bc,16
        ld de,8
        call s113_probe
        ld bc,16
        ld de,32
        call s113_probe
        ret
s113_t1:
        cp 1
        jp nz,s113_t2
        ld bc,32
        ld de,-16
        call s113_probe
        ld bc,8
        ld de,8
        call s113_probe
        ld bc,-16
        ld de,32
        call s113_probe
        ret
s113_t2:
        cp 2
        jp nz,s113_t3
        ld bc,-16
        ld de,8
        call s113_probe
        ld bc,8
        ld de,8
        call s113_probe
        ld bc,32
        ld de,8
        call s113_probe
        ld bc,-16
        ld de,24
        call s113_probe
        ld bc,8
        ld de,24
        call s113_probe
        ld bc,32
        ld de,24
        call s113_probe
        ret
s113_t3:
        ld bc,32
        ld de,32
        call s113_probe
        ld bc,8
        ld de,8
        call s113_probe
        ld bc,-16
        ld de,-16
        call s113_probe
        ret
        ENDIF
s113_hit:
        IF FAST
        ; MSX2 fast variant: each shot tests enemies every other tick with a box swept over both ticks
        ld a,(s_side)
        ld b,a
        add a,a
        add a,b
        ld b,a
        ld a,(s_i)
        add a,b
        ld b,a
        ld a,(v_tickc)
        add a,b
        and 1
        jp nz,s113_l114
        ld a,1
        ld (v_sweep),a
        ENDIF
        ; e = es_check(n, 32 + 8)
        ld de,40
        call es_check
        bit 7,h
        jp nz,s113_l114
        ld (s_e),hl
        push ix
        call es_ptr
        call es_getx
        pop ix
        ld de,576
        call scmp
        jp nc,s113_l114
        ld de,64
        call scmp
        jp c,s113_l114
        ld hl,(s_e)
        ld de,-100
        add hl,de
        ld (v_cur_i),hl
        ; types 203/204 only hit by o == 0
        ENGET en_type
        ld de,203
        or a
        sbc hl,de
        jp z,s113_ot
        dec hl
        ld a,h
        or l
        jp nz,s113_hp
s113_ot:
        ld a,(s_o)
        or a
        jp nz,s113_kill
s113_hp:
        ENGET en_hp
        ld de,9999
        or a
        sbc hl,de
        jp nz,s113_dmg
        ; label_117 indestructible
        call es_kill
        call s113_off
        ENGET en_type
        ld de,117
        or a
        sbc hl,de
        ret z
        ld hl,5
        jp add_score
s113_dmg:
        ENGET en_state
        ld de,1000
        call scmp
        jp nc,s113_l114         ; > 999
        ENGET en_hp
        ld de,-10
        add hl,de
        ENSET en_hp
        ld de,1
        call scmp
        jp nc,s113_alive
        call enemy_kill364
        ENSETK en_state,1000
        ENGET en_score
        call add_score
s113_alive:
        jp s113_kill
s113_l114:
        call s113_probes
        ld a,(s_blk)
        or a
        ret z
        jp s113_kill

; probe tile at (s_x + BC, s_y + DE) ; s_blk |= blocked
s113_probe:
        ld a,(s_blk)
        or a
        ret nz
        ld hl,(s_y)
        add hl,de
        ex de,hl
        ld hl,(s_x)
        add hl,bc
        call shot_tile115
        ret z
        ld a,1
        ld (s_blk),a
        ret

; DE += sign-extended A
add_de_a:
        push hl
        ld l,a
        rla
        sbc a,a
        ld h,a
        add hl,de
        ex de,hl
        pop hl
        ret

; ---------------------------------------------------------------- label_096 player
player096:
        ld a,(v_stage)
        cp 1
        jp nz,p96_nointro
        ld hl,(v_intro_t)
        ld de,95
        call scmp
        jp c,dir106             ; label_097
p96_nointro:
        ld hl,(v_pl_state)
        ld de,1000
        call scmp
        jp nc,p96_death
        ld hl,0
        ld (v_pl_chr),hl
        ld hl,(v_pl_state)
        ld de,12
        call scmp
        jp c,p96_entry
        ; label_098 movement
        ld a,(v_stick)
        ld c,0
        bit 0,a
        jp z,p96_m1
        inc c
p96_m1: bit 1,a
        jp z,p96_m2
        inc c
        inc c
        ld hl,1
        ld (v_pl_chr),hl
p96_m2: bit 2,a
        jp z,p96_m3
        ld b,a
        ld a,c
        add a,4
        ld c,a
        ld a,b
p96_m3: bit 3,a
        jp z,p96_m4
        ld a,c
        add a,8
        ld c,a
        ld hl,2
        ld (v_pl_chr),hl
p96_m4:
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ld a,c
        cp 1
        jp nz,p96_k2
        ld bc,-8
        add hl,bc
        jp p96_kd
p96_k2: cp 2
        jp nz,p96_k4
        ld a,-8
        call add_de_a
        jp p96_kd
p96_k4: cp 4
        jp nz,p96_k8
        ld bc,8
        add hl,bc
        jp p96_kd
p96_k8: cp 8
        jp nz,p96_k3
        ld a,8
        call add_de_a
        jp p96_kd
p96_k3: cp 3
        jp nz,p96_k9
        ld bc,-6
        add hl,bc
        ld a,-6
        call add_de_a
        jp p96_kd
p96_k9: cp 9
        jp nz,p96_k6
        ld bc,-6
        add hl,bc
        ld a,6
        call add_de_a
        jp p96_kd
p96_k6: cp 6
        jp nz,p96_k12
        ld bc,6
        add hl,bc
        ld a,-6
        call add_de_a
        jp p96_kd
p96_k12:
        cp 12
        jp nz,p96_kd
        ld bc,6
        add hl,bc
        ld a,6
        call add_de_a
p96_kd:
        ld (v_pl_y),de
        ; clamp x 64..512, y 64..392
        ld de,64
        call scmp
        jp nc,p96_cx1
        ld hl,64
p96_cx1:
        ld de,513
        call scmp
        jp c,p96_cx2
        ld hl,512
p96_cx2:
        ld (v_pl_x),hl
        ld hl,(v_pl_y)
        ld de,64
        call scmp
        jp nc,p96_cy1
        ld hl,64
        jp p96_cy2
p96_cy1:
        ld de,393
        call scmp
        jp c,p96_cy2
        ld hl,392
p96_cy2:
        ld (v_pl_y),hl
        call dir106
        ; collision unless invincible / invulnerable / boss dying
        ld hl,(v_cheat_invincible)
        ld a,h
        or l
        jp nz,p96_l100
        ld hl,(v_pl_state)
        ld de,(v_pl_invuln_len)
        call scmp
        jp c,p96_l100
        ld hl,(v_boss_mode)
        ld de,2
        call scmp
        jp nc,p96_l100
        ; c = (pl_x - 64 + 16) / 16 ; r = (pl_y - 64 + 16) / 16 ; via view_attr clamp
        ld hl,(v_pl_y)
        ld de,-48
        add hl,de
        call sdiv16
        push hl
        ld hl,(v_pl_x)
        ld de,-48
        add hl,de
        call sdiv16
        pop de
        call view_attr
        cp 1
        jp z,p96_die
        cp 2
        jp z,p96_die
        cp 4
        jp z,p96_die
        cp 5
        jp z,p96_die
        jp p96_es
p96_die:
        ld hl,1000
        ld (v_pl_state),hl
p96_es:
        ESN 50
        ld de,32+64+128
        call es_check
        bit 7,h
        jp nz,p96_l100
        ld hl,1000
        ld (v_pl_state),hl
p96_l100:
        call pickup102
        call touch103
        call popup105
        ld a,(v_stick)
        bit 4,a
        jp z,p96_noshoot
        ld hl,(v_shot_cool)
        ld a,h
        or l
        call z,fire109
p96_noshoot:
        ; label_112: update active shots
        xor a
        ld (s_side),a
        call p96_shots
        ld a,1
        ld (s_side),a
        call p96_shots
        ld hl,(v_shot_cool)
        ld de,1
        call scmp
        jp c,p96_l101
        dec hl
        ld (v_shot_cool),hl
        jp p96_l101
p96_entry:
        ld hl,(v_pl_x)
        ld de,16
        add hl,de
        ld (v_pl_x),hl
        call dir106
p96_l101:
        ; invulnerability blink
        ld hl,(v_pl_state)
        ld de,(v_pl_invuln_len)
        call scmp
        jp nc,p96_vis
        ld a,(v_anim8)
        and 1
        jp z,p96_inc
        ld hl,1000
        ld (v_pl_chr),hl
p96_inc:
        ld hl,(v_pl_state)
        inc hl
        ld (v_pl_state),hl
p96_vis:
        ld hl,(v_boss_mode)
        ld de,2
        call scmp
        jp c,p96_set
        ld a,(v_anim8)
        and 1
        jp z,p96_set
        ld hl,1000
        ld (v_pl_chr),hl
p96_set:
        ESN 50
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        ld bc,(v_pl_chr)
        call es_set
        jp flame591

p96_shots:
        ld b,0
p96_sl:
        push bc
        ld a,b
        ld (s_i),a
        ld a,(s_side)
        ld hl,v_shot_on
        or a
        jp z,p96_s0
        ld hl,v_shot_on+3
p96_s0:
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        or a
        call nz,shot113
        pop bc
        inc b
        ld a,b
        cp 3
        jp c,p96_sl
        ret

; label_118 death sequence
p96_death:
        ld hl,(v_pl_state)
        ld de,1000
        or a
        sbc hl,de
        jp nz,p96_d1
        ld hl,(v_lives)
        dec hl
        ld (v_lives),hl
        ld hl,(v_deaths)
        inc hl
        ld de,10000
        call scmp
        jp c,p96_d0
        ld hl,9999
p96_d0: ld (v_deaths),hl
p96_d1:
        ld hl,(v_pl_state)
        ld bc,20
        ld de,1010
        call scmp
        jp c,p96_d2
        ld bc,21
p96_d2: ld de,1020
        call scmp
        jp c,p96_d3
        ld bc,22
p96_d3: ld de,1030
        call scmp
        jp c,p96_d4
        ld bc,1000
p96_d4: ld (v_pl_chr),bc
        ESN 50
        ld hl,(v_pl_x)
        ld de,(v_pl_y)
        call es_set
        ld hl,(v_pl_state)
        inc hl
        ld (v_pl_state),hl
        call popup105
        ld hl,(v_pl_state)
        ld de,1041
        call scmp
        ret c                   ; <= 1040
        ld hl,(v_lives)
        ld de,1
        call scmp
        ret c                   ; lives <= 0
        call player_init
        ld hl,-32
        ld (v_pl_x),hl
        ld hl,224
        ld (v_pl_y),hl
        ret

; label_039
player_init:
        ld hl,-32
        ld (v_pl_x),hl
        ld hl,224
        ld (v_pl_y),hl
        ld a,(v_stage)
        cp 1
        jp nz,pi_n1
        ld hl,192
        ld (v_pl_x),hl
        ld hl,96
        ld (v_pl_y),hl
pi_n1:
        ld hl,0
        ld (v_pl_state),hl
        ld (v_shot_cool),hl
        ld hl,64
        ld (v_pl_invuln_len),hl
        ld hl,1
        ld (v_dirbtn_latch),hl
        ld hl,2
        ld (v_shot_dir),hl
        ld hl,v_shot_on
        ld b,6
pi_cl:  ld (hl),0
        inc hl
        djnz pi_cl
        ret

; label_591 (stage 2 only)
flame591:
        ld a,(v_stage)
        cp 2
        ret nz
        ret                     ; implemented with the stage-2 module
