; ---- ending module (page 2), FIX23 ending.inc / original labels 678..694 (logic part)
; entered through page-1 entries 0x4012.. (data bank = this module); results in RAM (e_done)
        ds STG_JT-$,0
mod_jt:
        jp end1_init            ; 4012: bonus tally
        jp end1_tick            ; 4015
        jp end2_init            ; 4018: the ship leaves, Earth
        jp end2_tick            ; 401B
        jp end4_tick            ; 401E: final screen (extends / hiscore only)
        jp end4_init            ; 4021
        jp mod_ret
        jp mod_ret
        dw 34,0,34
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret

e_b0    equ 0xDF80              ; bonuses in thousands (100000 / 150000 / 200000)
e_b1    equ 0xDF82
e_b2    equ 0xDF84
e_t     equ 0xDF86
e_after equ 0xDF88
e_part  equ 0xDF8A
e_phase equ 0xDF8C
e_pt    equ 0xDF8E
e_x     equ 0xDF90
e_y     equ 0xDF92
e_done  equ 0xDF94              ; byte: phase finished

end1_init:
        call es_clear
        xor a
        ld (v_ncopy),a
        ld (e_done),a
        ld hl,100
        ld (e_b0),hl
        ld hl,(v_deaths)
        ld a,h
        or l
        ld hl,0
        jp nz,e1i_d
        ld hl,150
e1i_d:  ld (e_b1),hl
        ld hl,v_stone_got       ; all 30 Volca-Stones?
        ld b,30
        ld de,200
e1i_s:  ld a,(hl)
        or a
        jp nz,e1i_n
        ld de,0
e1i_n:  inc hl
        djnz e1i_s
        ld (e_b2),de
        ld hl,0
        ld (e_t),hl
        ld (e_after),hl
        ld (e_part),hl
        ret

; one tick of the tally loop: while (after < 96) { ... }
end1_tick:
        xor a
        ld (v_ncopy),a
        ld hl,(e_t)
        inc hl
        ld (e_t),hl
        ld de,49
        or a
        sbc hl,de
        jp c,e1t_part           ; t <= 48
        ld hl,e_b0
        call e_drain
        jp nc,e1t_part
        ld hl,e_b1
        call e_drain
        jp nc,e1t_part
        ld hl,e_b2
        call e_drain
        jp nc,e1t_part
        ld hl,(e_after)
        inc hl
        ld (e_after),hl
e1t_part:
        ld a,(e_part)
        or a
        jp nz,e1t_np
        ld hl,10                ; n = es_new(10); es_set(n,320,240,464); es_adir(n, random()%64, 400)
        call es_new
        call es_ptr
        ld hl,320
        ld de,240
        ld bc,464
        call es_set
        call hsp_rand
        ld a,l
        and 63
        ld hl,adir_400
        call es_adir
e1t_np: ld a,(e_part)
        inc a
        and 3
        ld (e_part),a
        call hud093
        call es_draw
        ld hl,(e_after)
        ld de,96
        or a
        sbc hl,de
        ret c
        ld a,1
        ld (e_done),a
        ret

; HL = bonus (thousands): > 0 -> bonus -= 1, score += 1000, NC ; else C
e_drain:
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,d
        or e
        scf
        ret z
        bit 7,d
        scf
        ret nz
        dec de
        ld (hl),d
        dec hl
        ld (hl),e
        ld hl,1000
        call add_score
        or a
        ret

end2_init:
        call es_clear
        xor a
        ld (v_ncopy),a
        ld (e_done),a
        ld hl,0
        ld (e_phase),hl
        ld (e_pt),hl
        ld (e_t),hl
        ld hl,160
        ld (e_x),hl
        ld hl,264
        ld (e_y),hl
        ret

; one tick of: for (t = 0; t < 200; t++)
end2_tick:
        xor a
        ld (v_ncopy),a
        ld a,(e_phase)
        or a
        jp z,e2_p0
        dec a
        jp z,e2_p1
        dec a
        jp z,e2_p2
        ; phase 3: explosions at fixed times
        ld hl,e2_times
        ld b,0
e2_p3l: ld a,(e_pt)
        cp (hl)
        jp nz,e2_p3n
        push hl
        push bc
        ld a,b
        add a,2
        ld l,a
        ld h,0
        call es_ptr
        ld a,b
        add a,a
        ld e,a
        ld d,0
        ld hl,e2_xs
        add hl,de
        ld c,(hl)
        inc hl
        ld b,(hl)
        push bc
        ld hl,e2_ys
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        pop hl
        ld bc,620
        call es_set
        pop bc
        pop hl
e2_p3n: inc hl
        inc b
        ld a,b
        cp 6
        jp c,e2_p3l
        ld hl,(e_pt)
        inc hl
        ld (e_pt),hl
        jp e2_stars
e2_p0:  ; es_set(1,x,y,0); x+=2; if (x>=264) { phase++; pt=0; }
        ld bc,0
        call e2_ship
        ld hl,(e_x)
        inc hl
        inc hl
        ld (e_x),hl
        ld de,264
        or a
        sbc hl,de
        jp c,e2_stars
        jp e2_next
e2_p1:  ; es_set(1,x,y, pt<4?466:pt<8?467:468); if (++pt>=16) { phase++; pt=0; }
        ld a,(e_pt)
        ld bc,466
        cp 4
        jp c,e2_p1s
        inc bc
        cp 8
        jp c,e2_p1s
        inc bc
e2_p1s: call e2_ship
        ld a,(e_pt)
        inc a
        ld (e_pt),a
        cp 16
        jp c,e2_stars
        jp e2_next
e2_p2:  ; x += pt<4?8:pt<8?6:pt<12?4:2; y-=2; es_set(1,x,y, pt<4?469:pt<8?470:pt<12?471:472)
        ld a,(e_pt)
        srl a
        srl a                   ; 0..5 (pt < 24)
        cp 3
        jp c,e2_p2a
        ld a,3
e2_p2a: ld e,a
        ld a,8
        sub e
        sub e                   ; 8,6,4,2
        ld l,a
        ld h,0
        ld bc,(e_x)
        add hl,bc
        ld (e_x),hl
        ld hl,(e_y)
        dec hl
        dec hl
        ld (e_y),hl
        ld a,e
        add a,469 & 255
        ld c,a
        ld b,469 >> 8
        call e2_ship
        ld a,(e_pt)
        inc a
        ld (e_pt),a
        cp 24
        jp c,e2_stars
        ld hl,1
        call es_ptr
        call es_kill
e2_next:
        ld hl,(e_phase)
        inc hl
        ld (e_phase),hl
        ld hl,0
        ld (e_pt),hl
e2_stars:
        ld hl,(e_t)
        ld a,h
        or a
        jp nz,e2_draw
        ld a,l
        cp 2
        jp nc,e2_draw
        ; t == 0: 9 stars at 10+2i ; t == 1: 8 stars at 11+2i
        or a
        ld b,9
        ld c,10
        ld iy,e2_s0
        jp z,e2_sl
        ld b,8
        ld c,11
        ld iy,e2_s1
e2_sl:  push bc
        ld l,c
        ld h,0
        call es_ptr
        ld l,(iy+0)
        ld h,(iy+1)
        ld e,(iy+2)
        ld d,(iy+3)
        ld bc,464
        push iy
        call es_set
        pop iy
        pop bc
        inc iy
        inc iy
        inc iy
        inc iy
        inc c
        inc c
        djnz e2_sl
e2_draw:
        call es_draw
        ld hl,(e_t)
        inc hl
        ld (e_t),hl
        ld de,200
        or a
        sbc hl,de
        ret c
        ld a,1
        ld (e_done),a
        ret

; es_set(1, x, y, BC)
e2_ship:
        ld hl,1
        call es_ptr
        ld hl,(e_x)
        ld de,(e_y)
        jp es_set

e2_times: db 12,20,24,40,50,64
e2_xs:  dw 366,380,394,356,386,368
e2_ys:  dw 216,204,220,232,186,180
e2_s0:  dw 160,136, 280,154, 180,220, 478,200, 264,234, 168,310, 280,322, 400,310, 460,338
e2_s1:  dw 200,170, 450,138, 240,200, 210,270, 310,260, 219,342, 340,290, 440,278

end4_init:
        call es_clear
        xor a
        ld (v_ncopy),a
        ret

; final screen tick: hud093 (extends / hiscore) + es_draw
end4_tick:
        xor a
        ld (v_ncopy),a
        call hud093
        jp es_draw
