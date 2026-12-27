; =============================================================================
; VOLCABAMBA MSX v4 - main bank (page 1): boot, SCREEN 4 video, renderer,
; input and the 33.3 Hz main loop. The PC logic lives in BANK_LOGIC and is
; reached through a RAM trampoline (page 1 switch).
; =============================================================================
        include "ram.inc"
        include "gen/h56_vars.inc"     ; AREA-5/6 statics (boss count for the stage-6 star phase)
        include "gen/rom_map.inc"

; ---- BIOS
CHGMOD  equ 0x005F
WRTVDP  equ 0x0047
ENASLT  equ 0x0024
RSLREG  equ 0x0138
EXPTBL  equ 0xFCC1
JIFFY   equ 0xFC9E
NEWKEY  equ 0xFBE5
RG1SAV  equ 0xF3E0
RG9SAV  equ 0xFFE8
FORCLR  equ 0xF3E9
BAKCLR  equ 0xF3EA
BDRCLR  equ 0xF3EB

; ---- VRAM (SCREEN 4)
VR_PGEN equ 0x0000
VR_NAME equ 0x1800
VR_SCOL equ 0x1C00
VR_SAT  equ 0x1E00
VR_COL  equ 0x2000
VR_SPAT equ 0x3800

; ---- ES record (must match es.asm)
ES_X    equ 0
ES_Y    equ 4
ES_CHR  equ 20
ES_ACT  equ 27
ES_AC   equ 0xD800
POKEQ   equ 0xE300
PSTORE  equ 0xE558
v_nstore equ 0xEC42
v_npoke equ 0xEC40
v_data_bank equ 0xEC9C

; ---- main-bank RAM
TRAMP   equ 0xF040              ; trampoline code (copied) F040-F05F ; F0A0-F27F logic hitbox memo
r_col   equ 0xECA0              ; scroll column drawn
r_frame equ 0xECA2
r_hand  equ 0xECA3
r_nspr  equ 0xECA4
r_jiffy equ 0xECA5
r_seq   equ 0xECA7
r_tmp   equ 0xECA8
r_x     equ 0xECAA
r_y     equ 0xECAC
r_cnt   equ 0xECAE
r_hud_sc equ 0xECB0             ; 4 bytes last drawn score
r_hud_hi equ 0xECB4
r_hud_lv equ 0xECB8
r_digits equ 0xECBA             ; 8 bytes
r_stone  equ 0xECC2             ; 30 bytes
r_pal    equ 0xECE0
r_prev   equ 0xECE1
r_ent    equ 0xECE2
r_nent   equ 0xECE4
r_pcol   equ 0xECE6             ; scratch column
r_prow   equ 0xECE8
r_skip   equ 0xECEA
r_adj    equ 0xECEB             ; smooth-scroll pixel offset 0..7 (R18 for the playfield band)
r_adjs   equ 0xECED
r_rot    equ 0xECEE             ; SAT rotation start (flicker multiplex when > 8 per line)
r_spend  equ 0xECF0
r_fast   equ 0xECF2              ; 1 on Z80 machines (MSX2/2+): lighter presentation
r_half   equ 0xECF3
r_gocnt  equ 0xECF4
r_tsy    equ 0xECF5
; per-stage video descriptor (copied at stage start)
r_bvid   equ 0xE0C0
r_bn1    equ 0xE0C1
r_bn2    equ 0xE0C2
r_bcpat  equ 0xE0C3
r_bccol  equ 0xE0C4
r_cols   equ 0xE0C5
r_pchr2g equ 0xE0C7
r_pgtab  equ 0xE0C9
r_pgent  equ 0xE0CB
HUDN     equ 0xE000             ; template 30, digits 10, stones 3, stars 3 x 24 (115 bytes)
HUD_DIG  equ HUDN+30
HUD_STO  equ HUDN+40
HUD_STAR equ HUDN+43
ZLUT     equ 0xB000             ; zone LUT in the names-2 bank
STATFL   equ 0xF3E7
r_isrph  equ 0xECEC             ; line-interrupt phase
ISR_RAM  equ 0xF060             ; H.KEYI handler copy (page 3: valid whatever bank is in page 1)
H_KEYI   equ 0xFD9A
RG0SAV   equ 0xF3DF
CELL_SLOT equ 0xED00            ; 384 bytes: cell -> slot+1
SLOT_CELL equ 0xEE80            ; 64 words
SLOT_USED equ 0xEF00            ; 64 bytes
SPL     equ 0xEF40              ; 32 x 8 (cell w, cc b, x w, y b, slot b, -) -> EF40..F03F
r_starc equ 0xC300              ; 18 star columns (0xFF none)
r_starn equ 0xC312              ; 18 star names written
r_set   equ 0xC324              ; active tile set
r_hx    equ 0xC325
r_hy    equ 0xC327
r_hv    equ 0xC329
r_hreq  equ 0xC32A
rd_desc equ 0xC32B              ; copy of the active set descriptor (16)
rd_tx0  equ 0xC33B
rd_ty0  equ 0xC33C
rd_w    equ 0xC33D
rd_h    equ 0xC33E
rd_row  equ 0xC33F
rd_src  equ 0xC340
rd_grid equ 0xC342
rd_hipz equ 0xC344
rd_hw   equ 0xC346              ; hull columns in this row
CSHADOW equ 0xC390              ; 32 x (cell w, flags b)

MAXSPR  equ 32

        org 0x4000
        db "AB"
        dw boot
        ds 12,0

; =============================================================================
boot:
        di
        ld sp,0xF380
        call enable_cart_page2
        ; clear work RAM C000-EFDF
        ld hl,0xC000
        ld de,0xC001
        ld bc,0x2FDF
        ld (hl),0
        ldir
        ; trampoline to RAM
        ld hl,tramp_src
        ld de,TRAMP
        ld bc,tramp_end-tramp_src
        ldir
        ; logic variant: turboR (R800) runs the exact PC logic, Z80 machines the fast one
        ld a,(0x002D)
        or a
        jp nz,bt_v2
        inc a
        ld (r_msx1),a           ; MSX1: TMS9918 (SCREEN 2, sprite mode 1, no scroll register)
bt_v2:  ld a,(0x002D)
        cp 3
        ld a,BANK_LOGIC
        jp nc,bt_exact
        ld a,1
        ld (r_fast),a
        ld a,BANK_LOGICF
bt_exact:
        ld (TRAMP+1),a
        ld hl,1
        ld (v_stage),hl
        call set_stage_bank
        ld a,(RG9SAV)
        and 2
        ld (r_pal),a
        ld a,(r_msx1)
        or a
        jp z,bt_pal
        ld a,(0x002B)           ; MSX1: BIOS interrupt frequency bit (1 = 50 Hz)
        and 0x80
        ld (r_pal),a
bt_pal:
        ld hl,39600
        ld (v_hiscore),hl
        call video_init
        call isr_install
        ld a,(0x002D)           ; MSXVER: 3 = turboR
        cp 3
        jp c,no_r800
        ld a,0x82
        call 0x0180             ; CHGCPU: R800 DRAM
no_r800:
        call im2_on
game_start:
        call title_screen
        ld hl,START_STAGE
        ld (v_stage),hl
        call set_stage_bank
        ld hl,0x4003            ; new_game
        call logic_call
stage_start:
        call area_card
        call stage_video
        ld hl,(JIFFY)
        ld (r_jiffy),hl
        xor a
        ld (r_seq),a
        ld (r_skip),a
main_loop:
        call read_input
        ld hl,0x4000            ; game_tick
        call logic_call
        call r_pokes            ; pokes are per tick: never skipped
        call pace               ; wait for the tick deadline (returns at once when late)
        ; frame skip: if late and the previous tick was drawn, skip drawing this one
        ld a,(r_fast)
        inc a
        ld b,a                  ; max consecutive skips: 1 (R800) / 2 (Z80)
        ld a,(r_skip)
        cp b
        jp nc,ml_draw
        call late_check
        jp nc,ml_draw
        ld a,(r_skip)
        inc a
        ld (r_skip),a
        jp ml_paced
ml_draw:
        xor a
        ld (r_skip),a
        call render
ml_paced:
        ld hl,(v_stage_clear)
        ld a,h
        or l
        jp nz,stage_cleared
        ld hl,(v_pl_state)
        ld de,1070
        or a
        sbc hl,de
        jp c,main_loop
        ; label_673..676 GAME OVER / CONTINUE
        call game_over_screen
        jp nc,game_start
        ld hl,0x400C            ; continue_game
        call logic_call
        jp stage_start
stage_cleared:
        ; label_672: black, then the next stage (label_697 -> label_039/040) or the ending
        call black_screen
        ld b,12
        call wait_frames
        ld hl,(v_stage)
        inc hl
        ld (v_stage),hl
        ld a,l
        cp MAX_STAGE+1
        jp nc,ending
        call set_stage_bank
        ld hl,0x400F            ; stage_restart (score / lives kept)
        call logic_call
        jp stage_start

; ---- ending (FIX23 ending.inc, labels 678..694): logic in the stage-7 module, screens baked into tiles
e_t     equ 0xDF86
e_done  equ 0xDF94
en_cur  equ 0xDF96              ; image shown
en_tk   equ 0xDF98
en_buf  equ 0xDF9A              ; 6 names
ending:
        call black_screen
        ld b,31
        call wait_frames
        ld hl,7
        ld (v_stage),hl
        call set_stage_bank
        call stage_video
        ld hl,0x4012            ; tally init
        call logic_call
        xor a
        call end_img
        call en_sync
en1_l:  ld hl,0x4015
        call logic_call
        call end_digs
        call r_hud
        call r_sprites
        call pace
        ld a,(e_done)
        or a
        jp z,en1_l
        ; the ship leaves the planet
        call black_screen
        ld b,16
        call wait_frames
        call stage_video
        ld hl,0x4018
        call logic_call
        ld a,1
        call end_img
        call en_sync
en2_l:  ld hl,0x401B
        call logic_call
        ld hl,(e_t)             ; frame of t = e_t - 1: (t % 24) <= 21 -> 2111 else 2112
        dec hl
        ld c,24
        call udiv16_8_main
        cp 22
        ld a,1
        jp c,en2_f
        inc a
en2_f:  ld hl,en_cur
        cp (hl)
        call nz,end_img
        call r_hud
        call r_sprites
        call pace40
        ld a,(e_done)
        or a
        jp z,en2_l
        ; Earth card, then the final screen until a button
        call black_screen
        ld b,16
        call wait_frames
        ld a,CARD_EARTH
        call fe_show_bank
        ld b,50
        call wait_frames
        call stage_video
        ld hl,0x4021
        call logic_call
        call r_sprites
        ld a,3
        call end_img
        call r_hud
en4_rel:
        halt
        call read_input
        ld a,(v_stick)
        and 16
        jp nz,en4_rel
        xor a
        ld (en_tk),a
        call en_sync
en4_l:  ld hl,0x401E
        call logic_call
        ld a,(en_tk)
        inc a
        ld (en_tk),a
        and 31
        cp 16
        ld a,3
        jp c,en4_f
        inc a
en4_f:  ld hl,en_cur
        cp (hl)
        call nz,end_img
        call r_hud
        call pace
        call read_input
        ld a,(v_stick)
        and 16
        jp z,en4_l
        call black_screen
        ld b,8
        call wait_frames
        jp game_start

en_sync:
        ld hl,(JIFFY)
        ld (r_jiffy),hl
        xor a
        ld (r_seq),a
        ret

; A = image 0..4 -> name rows 1..22
end_img:
        ld (en_cur),a
        ld l,a
        ld h,0
        ld de,704
        call mul_main
        ld de,0x8000
        add hl,de
        ex de,hl
        ld a,BANK_ENDIMG
        ld (0x7000),a
        ld hl,VR_NAME+32
        ld bc,704
        call vcopy
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

; bonus values (thousands) as 6 digits at columns 13..18 of rows 6 / 12 / 18
end_digs:
        ld ix,0xDF80            ; e_b0, e_b1, e_b2
        ld hl,VR_NAME+6*32+13
        ld de,0x8000+5*704
        call en_dig1
        ld ix,0xDF82
        ld hl,VR_NAME+12*32+13
        ld de,0x8000+5*704+10
        call en_dig1
        ld ix,0xDF84
        ld hl,VR_NAME+18*32+13
        ld de,0x8000+5*704+20
en_dig1:
        push hl
        ld a,BANK_ENDIMG
        ld (0x7000),a
        ld l,(ix+0)
        ld h,(ix+1)
        ld c,10
        call udiv16_8_main      ; HL = value / 10, A = units
        push hl
        call en_dname
        ld (en_buf+2),a
        pop hl
        call udiv16_8_main
        push hl
        call en_dname
        ld (en_buf+1),a
        pop hl
        ld a,l                  ; hundreds (< 10)
        call en_dname
        ld (en_buf),a
        xor a
        call en_dname
        ld (en_buf+3),a
        ld (en_buf+4),a
        ld (en_buf+5),a
        ld a,(v_data_bank)
        ld (0x7000),a
        pop hl
        push de
        ld de,en_buf
        ld bc,6
        call vcopy
        pop de
        ret
; A = digit -> A = name (digit table at DE, bank mapped)
en_dname:
        push hl
        ld l,a
        ld h,0
        add hl,de
        ld a,(hl)
        pop hl
        ret

; HL = HL / C, A = HL % C
udiv16_8_main:
        push bc
        xor a
        ld b,16
ud8m_l: add hl,hl
        rla
        jp c,ud8m_s
        cp c
        jp c,ud8m_n
ud8m_s: sub c
        inc l
ud8m_n: djnz ud8m_l
        pop bc
        ret

; HL = HL * DE (low 16 bits)
mul_main:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
mm_l:   add hl,hl
        ex de,hl
        add hl,hl
        ex de,hl
        jp nc,mm_n
        add hl,bc
mm_n:   dec a
        jp nz,mm_l
        ret

; 25 Hz pacing (40 ms): NTSC 2,3,2,3,2 frames ; PAL 2
pace40:
        ld a,(r_pal)
        or a
        ld c,2
        jp nz,pace_wait
        ld a,(r_seq)
        inc a
        cp 5
        jp c,p40_n
        xor a
p40_n:  ld (r_seq),a
        and 1
        add a,2
        ld c,a
        jp pace_wait

; ---- front-end screens: card banks hold [7 x (addr,len)] + data (zones, names)
fe_dst: dw 0x0000,0x0800,0x1000,0x2000,0x2800,0x3000,0x1800

; fe_show_bank: A = card bank
fe_show_bank:
        ld (r_tmp),a
        ld ix,0x8000
        jp fe_show

; fe_show: IX = table -> image on screen (display blanked while loading)
fe_show:
        call display_off
        xor a
        ld (r_adj),a
        ld b,0x03
        ld c,4
        call vreg
        ld b,0
        ld c,10
        call vreg
        ld a,0xFF
        ld (r_set),a            ; playfield must be fully redrawn later
        ld hl,VR_SAT
        call sat_end
        ld bc,1
        call vfill
        ld hl,VR_PGEN
        ld bc,0x1800
        xor a
        call vfill
        ld hl,VR_NAME
        ld bc,768
        xor a
        call vfill
        ld a,(r_tmp)
        ld (0x7000),a
        ld iy,fe_dst
        ld b,7
fes_l:  push bc
        ld l,(iy+0)
        ld h,(iy+1)
        ld e,(ix+0)
        ld d,(ix+1)
        ld c,(ix+2)
        ld b,(ix+3)
        ld a,b
        or c
        call nz,vcopy
        ld de,4
        add ix,de
        inc iy
        inc iy
        pop bc
        djnz fes_l
        ld a,(v_data_bank)
        ld (0x7000),a
        jp display_on

display_off:
        ld a,(RG1SAV)
        and 0xBF
        or 2
        ld b,a
        ld c,1
        jp vreg
display_on:
        ld a,(RG1SAV)
        or 0x42
        and 0xFE
        ld b,a
        ld c,1
        jp vreg

; wait_frames: B = video frames (JIFFY based: line interrupts also end a HALT)
wait_frames:
        ld hl,(JIFFY)
        ld e,b
        ld d,0
        add hl,de
wfr_l:  halt
        push hl
        ld de,(JIFFY)
        or a
        sbc hl,de
        pop hl
        jp z,wfr_e
        jp p,wfr_l
wfr_e:  ret

; wait until fire is released, then pressed
wait_fire:
wf_rel: halt
        call read_input
        ld a,(v_stick)
        and 16
        jp nz,wf_rel
wf_prs: halt
        call read_input
        ld a,(v_stick)
        and 16
        jp z,wf_prs
        ret

title_screen:
        ld a,CARD_TITLE
        call fe_show_bank
        jp wait_fire

area_card:
        ld a,(v_stage)
        dec a
        ld e,a
        ld d,0
        ld hl,card_tab
        add hl,de
        ld a,(hl)
        call fe_show_bank
        ld b,50
        call wait_frames
        ret

black_screen:
        ld hl,VR_SAT
        call sat_end
        ld bc,1
        call vfill
        ld hl,VR_NAME
        ld bc,768
        xor a
        jp vfill

; GAME OVER / CONTINUE (FIX23 game_over): 190 ticks of gfx 2102/2103 ; carry = continue
game_over_screen:
        call black_screen
        ld b,12
        call wait_frames
gos_rel:
        halt
        call read_input
        ld a,(v_stick)
        and 16
        jp nz,gos_rel
        ld hl,CSHADOW
        ld de,CSHADOW+1
        ld bc,95
        ld (hl),0xFF
        ldir
        ld hl,(JIFFY)
        ld (r_jiffy),hl
        ld a,190
        ld (r_gocnt),a
gos_l:
        ld a,(r_bvid)
        ld (0x7000),a
        xor a
        ld (r_nspr),a
        ld (r_adj),a
        ld hl,92
        ld (r_x),hl
        ld hl,64
        ld (r_y),hl
        ld hl,2102
        call put_gfx
        ld hl,68
        ld (r_x),hl
        ld hl,96
        ld (r_y),hl
        ld hl,2103
        call put_gfx
        call rs_p2
        call read_input
        ld a,(v_stick)
        and 16
        jp nz,gos_yes
        call pace
        ld hl,r_gocnt
        dec (hl)
        jp nz,gos_l
        call black_screen
        or a
        ret
gos_yes:
        call black_screen
        ld b,30
        call wait_frames
        scf
        ret

; ---- line-interrupt split: HUD (lines 0..7) and Volca-Stone row (184..191) unshifted,
; playfield band shifted left by r_adj pixels with R18 (V9938 set-adjust)
isr_install:
        di
        ld a,(r_msx1)
        or a
        jp z,isi_v2
        ld hl,isr1_src          ; MSX1: frame interrupt only
        ld de,ISR_RAM
        ld bc,isr1_end-isr1_src
        ldir
        xor a
        ld (r_adj),a
        ei
        ret
isi_v2: ld hl,isr_src
        ld de,ISR_RAM
        ld bc,isr_end-isr_src
        ldir
        xor a
        ld (r_isrph),a
        ld (r_adj),a
        ld b,7
        ld c,19
        call vreg               ; first split line
        ld a,(RG0SAV)
        or 0x10                 ; IE1 line interrupts
        ld (RG0SAV),a
        ld b,a
        ld c,0
        call vreg
        ei
        ret

; im2_on: own interrupt handler (IM 2, vector at 0xD8FF): no BIOS ISR cost; JIFFY / STATFL kept by us
im2_on:
        di
        ld hl,ISR_RAM
        ld (0xD8FF),hl
        ld a,0xD8
        ld i,a
        im 2
        ei
        ret

isr_src:
        push af
        push bc
        push hl
        in a,(0x99)             ; S#0 (clears the frame flag)
        ld b,a
        rlca
        jp nc,isr_notv-isr_src+ISR_RAM
        ld (STATFL),a           ; (rotated) status: bit 6 -> bit 7 ... keep raw below
        ld a,b
        ld (STATFL),a
        ld hl,(JIFFY)
        inc hl
        ld (JIFFY),hl
isr_notv:
        ld a,1                  ; S#1 (clears the line flag)
        out (0x99),a
        ld a,0x8F
        out (0x99),a
        in a,(0x99)
        ld b,a
        xor a
        out (0x99),a
        ld a,0x8F
        out (0x99),a
        bit 0,b
        jp z,isr_out-isr_src+ISR_RAM
        ld a,(r_isrph)
        xor 1
        ld (r_isrph),a
        jp z,isr_bottom-isr_src+ISR_RAM
        ld a,(r_adj)
        out (0x99),a
        ld a,0x80+18
        out (0x99),a
        ld a,183
        out (0x99),a
        ld a,0x80+19
        out (0x99),a
        jp isr_out-isr_src+ISR_RAM
isr_bottom:
        xor a
        out (0x99),a
        ld a,0x80+18
        out (0x99),a
        ld a,7
        out (0x99),a
        ld a,0x80+19
        out (0x99),a
isr_out:
        pop hl
        pop bc
        pop af
        ei
        reti
isr_end:
        IF isr_end-isr_src > 0x80
        .ERROR ISR copy too long for F060-F0DF
        ENDIF

isr1_src:
        push af
        push hl
        in a,(0x99)
        ld (STATFL),a
        ld hl,(JIFFY)
        inc hl
        ld (JIFFY),hl
        pop hl
        pop af
        ei
        reti
isr1_end:

; logic_call: HL = entry in the logic bank
logic_call:
        ld (TRAMP+tr_call-tramp_src+1),hl
        jp TRAMP

tramp_src:
        ld a,BANK_LOGIC
        ld (0x6000),a
        ld a,(v_data_bank)      ; stage logic runs in page 2: data bank must be mapped
        ld (0x7000),a
tr_call:
        call 0x4000
        ld a,BANK_MAIN
        ld (0x6000),a
        ld a,(v_data_bank)
        ld (0x7000),a
        ret
tramp_end:

; =============================================================================
; pacing: 33.3 Hz. NTSC 60 Hz: 2,2,2,2,1 interrupts (5 ticks / 9 frames).
; PAL 50 Hz: 2,1 (2 ticks / 3 frames). Late ticks are not caught up.
pace:
        ld a,(r_pal)
        or a
        jp nz,pace_pal
        ld a,(r_seq)
        inc a
        cp 5
        jp c,pace_n1
        xor a
pace_n1:
        ld (r_seq),a
        cp 4
        ld c,2
        jp nz,pace_wait
        ld c,1
        jp pace_wait
pace_pal:
        ld a,(r_seq)
        xor 1
        ld (r_seq),a
        ld c,2
        jp z,pace_wait
        ld c,1
pace_wait:
        ld hl,(r_jiffy)
        ld b,0
        add hl,bc
        ld (r_jiffy),hl
pw_loop:
        ld de,(JIFFY)
        push hl
        or a
        sbc hl,de               ; target - now
        pop hl
        ret m                   ; already late (signed)
        ret z
        halt
        jp pw_loop

; late_check: carry if the next tick's deadline has already passed
late_check:
        ld hl,(r_jiffy)
        ld de,(JIFFY)
        or a
        sbc hl,de               ; deadline(previous) - now
        ret p                   ; now <= last deadline: not late (NC)
        scf
        ret

; =============================================================================
; input -> v_stick (1 left, 2 up, 4 right, 8 down, 16 fire) / v_dirbtn
read_input:
        ld c,0
        ; keyboard row 8: bit7 right, 6 down, 5 up, 4 left, 0 space
        ld a,8
        call kb_row
        cpl
        ld b,a
        bit 4,b
        jp z,ri_1
        set 0,c
ri_1:   bit 5,b
        jp z,ri_2
        set 1,c
ri_2:   bit 7,b
        jp z,ri_3
        set 2,c
ri_3:   bit 6,b
        jp z,ri_4
        set 3,c
ri_4:   bit 0,b
        jp z,ri_5
        set 4,c
ri_5:   ; row 5 bit 7 = Z (fire), bit 5 = X (direction)
        ld a,5
        call kb_row
        cpl
        ld b,a
        bit 7,b
        jp z,ri_6
        set 4,c
ri_6:   ld e,0
        bit 5,b
        jp z,ri_7
        inc e
ri_7:   ; joystick port 1 (PSG R14, R15 bit 6 = 0)
        di
        ld a,15
        out (0xA0),a
        in a,(0xA2)
        and 0xBF
        out (0xA1),a
        ld a,14
        out (0xA0),a
        in a,(0xA2)
        ei
        cpl
        ld b,a
        bit 2,b
        jp z,rj_1
        set 0,c
rj_1:   bit 0,b
        jp z,rj_2
        set 1,c
rj_2:   bit 3,b
        jp z,rj_3
        set 2,c
rj_3:   bit 1,b
        jp z,rj_4
        set 3,c
rj_4:   bit 4,b
        jp z,rj_5
        set 4,c
rj_5:   bit 5,b
        jp z,rj_6
        ld e,1
rj_6:   ld l,c
        ld h,0
        ld (v_stick),hl
        ld l,e
        ld (v_dirbtn),hl
        ret

; kb_row: A = keyboard row -> A = bits (0 = pressed) via the PPI
kb_row:
        ld b,a
        di
        in a,(0xAA)
        and 0xF0
        or b
        out (0xAA),a
        in a,(0xA9)
        ei
        ret

; =============================================================================
; VDP helpers
; HL = VRAM address -> write mode (interrupts briefly disabled)
vwr:
        di
        ld a,l
        out (0x99),a
        ld a,h
        and 0x3F
        or 0x40
        out (0x99),a
        ei
        ret

; copy BC bytes from (DE) to VRAM HL
vcopy:
        call vwr
        ex de,hl
vc_l:   ld a,(hl)
        out (0x98),a
        inc hl
        dec bc
        ld a,b
        or c
        jp nz,vc_l
        ret

; A = SAT terminator: 216 (V99x8 sprite mode 2) / 208 (TMS9918)
sat_end:
        ld a,(r_msx1)
        or a
        ld a,216
        ret z
        ld a,208
        ret

; B bytes (HL) -> port C: otir on the V99x8; on the TMS9918 at least 29 T-states per write
vout:   ld a,(r_msx1)
        or a
        jp nz,vo_s
        otir
        ret
vo_s:   outi
        nop
        jp nz,vo_s
        ret

; fill BC bytes of VRAM HL with A
vfill:
        push af
        call vwr
        pop de
vf_l:   ld a,d
        out (0x98),a
        dec bc
        ld a,b
        or c
        jp nz,vf_l
        ret

; write VDP register C = B
vreg:
        ld a,(r_msx1)
        or a
        jp z,vreg_w
        ld a,c                  ; TMS9918 decodes 3 register bits: never write R8+
        cp 8
        ret nc
vreg_w: di
        ld a,b
        out (0x99),a
        ld a,c
        or 0x80
        out (0x99),a
        ei
        ret

; =============================================================================
video_init:
        xor a
        ld (BDRCLR),a
        ld (BAKCLR),a
        ld a,15
        ld (FORCLR),a
        ld a,(r_msx1)
        or a
        ld a,4
        jp z,vi_m
        ld a,2                  ; SCREEN 2 = same tile layout as SCREEN 4
vi_m:   call CHGMOD
        di
        ld a,(r_msx1)
        or a
        jp z,vi_v2
        ld b,0x3C               ; SAT 0x1E00
        ld c,5
        call vreg
        ld b,7                  ; sprite patterns 0x3800
        ld c,6
        call vreg
vi_v2:
        ; 16x16 sprites, no magnification
        ld a,(RG1SAV)
        or 2
        and 0xFE
        ld b,a
        ld c,1
        call WRTVDP
        ; backdrop 0
        ld b,0
        ld c,7
        call vreg
        ; palette (MSX colours of the original)
        ld a,(r_msx1)
        or a
        ret nz
        ld b,0
        ld c,16
        call vreg
        ld hl,palette
        ld b,32
pal_l:  ld a,(hl)
        out (0x9A),a
        inc hl
        djnz pal_l
        ret

; MSX1-like palette used by the PC original (3-bit RGB): 0RRR0BBB, 00000GGG
palette:
        db 0x00,0, 0x00,0, 0x00,5, 0x33,6, 0x05,0, 0x36,3, 0x40,0, 0x27,6
        db 0x60,1, 0x63,3, 0x60,6, 0x73,7, 0x11,4, 0x54,2, 0x55,5, 0x77,7

; stage video: tiles, names, HUD, sprites off
stage_video:
        di
        ; blank display while loading (R1 bit 6 = 0)
        ld a,(RG1SAV)
        and 0xBF
        or 2
        ld b,a
        ld c,1
        call vreg
        ld a,0xFF
        ld (r_animf),a
        ld (r_bgoff),a
        call stage_desc         ; banks / pointers / HUD names of the current stage
        ld a,(r_bvid)
        ld (0x7000),a
        ld ix,0x8000
        ld iy,sv_dst
        ld b,6
sv_z:   push bc
        ld l,(iy+0)
        ld h,(iy+1)
        ld e,(ix+0)
        ld d,(ix+1)
        ld c,(ix+2)
        ld b,(ix+3)
        call vcopy
        ld de,4
        add ix,de
        inc iy
        inc iy
        pop bc
        djnz sv_z
        ld a,(v_stage)
        cp 1
        call z,load_sets        ; mothership tile sets: stage 1 only
        ld a,(v_data_bank)
        ld (0x7000),a
        ; names: clear, HUD template, stones row
        ld hl,VR_NAME
        ld bc,768
        xor a
        call vfill
        ld hl,VR_NAME
        ld de,HUDN
        ld bc,30
        call vcopy
        ld hl,VR_NAME+23*32+1
        call vwr
        ld b,30
        ld a,(HUD_STO)
st_l:   out (0x98),a
        djnz st_l
        ; sprites: terminator, cache reset
        ld hl,VR_SAT
        call sat_end
        ld bc,1
        call vfill
        ld hl,CELL_SLOT
        ld de,CELL_SLOT+1
        ld bc,0x2FF
        ld (hl),0
        ldir
        ld hl,CSHADOW
        ld de,CSHADOW+1
        ld bc,95
        ld (hl),0xFF
        ldir
        ld a,1
        ld (r_frame),a
        ld a,0xFF
        ld (r_set),a
        ld hl,r_starc
        ld b,18
sv_sc:  ld (hl),0xFF
        inc hl
        djnz sv_sc
        ld hl,0xFFFF
        ld (r_col),hl
        ld (r_hud_sc),hl
        ld (r_hud_sc+2),hl
        ld (r_hud_hi),hl
        ld (r_hud_hi+2),hl
        ld (r_hud_lv),hl
        ld hl,r_stone
        ld de,r_stone+1
        ld bc,29
        ld (hl),0xFF
        ldir
        ; display on
        ld a,(RG1SAV)
        or 0x42
        and 0xFE
        ld b,a
        ld c,1
        call vreg
        ei
        ret

; load_sets: tile sets B..E into VRAM (patterns base, colours base + 0x2000), zones at +0x800
; table: bank, set base (VRAM bits 16..13 as 8 KB units: pattern unit, colour = unit+1), then 6 x (src, len)
set_load_tab:
        db BANK_TILES1,2
        dw T_B_Z0_PAT,T_B_Z0_PAT_N,T_B_Z1_PAT,T_B_Z1_PAT_N,T_B_Z2_PAT,T_B_Z2_PAT_N
        dw T_B_Z0_COL,T_B_Z0_COL_N,T_B_Z1_COL,T_B_Z1_COL_N,T_B_Z2_COL,T_B_Z2_COL_N
        db BANK_TILES1,4
        dw T_C_Z0_PAT,T_C_Z0_PAT_N,T_C_Z1_PAT,T_C_Z1_PAT_N,T_C_Z2_PAT,T_C_Z2_PAT_N
        dw T_C_Z0_COL,T_C_Z0_COL_N,T_C_Z1_COL,T_C_Z1_COL_N,T_C_Z2_COL,T_C_Z2_COL_N
        db BANK_TILES1,6
        dw T_D_Z0_PAT,T_D_Z0_PAT_N,T_D_Z1_PAT,T_D_Z1_PAT_N,T_D_Z2_PAT,T_D_Z2_PAT_N
        dw T_D_Z0_COL,T_D_Z0_COL_N,T_D_Z1_COL,T_D_Z1_COL_N,T_D_Z2_COL,T_D_Z2_COL_N
        db BANK_TILES2,8
        dw T_E_Z0_PAT,T_E_Z0_PAT_N,T_E_Z1_PAT,T_E_Z1_PAT_N,T_E_Z2_PAT,T_E_Z2_PAT_N
        dw T_E_Z0_COL,T_E_Z0_COL_N,T_E_Z1_COL,T_E_Z1_COL_N,T_E_Z2_COL,T_E_Z2_COL_N
load_sets:
        ld ix,set_load_tab
        ld b,4
ls_set: push bc
        ld a,(ix+0)
        ld (0x7000),a
        ld a,(ix+1)
        ld (r_tmp),a            ; 8 KB unit of the pattern table
        ld c,0                  ; zone / table counter 0..5
ls_z:   push bc
        ; VRAM = unit*8K (+8K for colours) + (zone%3)*2K
        ld a,c
        cp 3
        ld a,(r_tmp)
        jp c,ls_p
        inc a
        ld e,c
        dec e
        dec e
        dec e
        jp ls_a
ls_p:   ld e,c
ls_a:   ; A = 8K unit, E = zone
        ld h,a                  ; unit -> address bits: unit*0x2000 = (unit<<13)
        ld a,e
        add a,a
        add a,a
        add a,a                 ; zone*8 (x 256 = zone * 0x800)
        ld l,a                  ; temp
        ld a,h
        rrca
        rrca
        rrca                    ; unit low 3 bits -> bits 7..5
        and 0xE0
        add a,l
        ld d,a                  ; address high byte (bits 15..8)
        ld a,h
        rrca
        rrca
        rrca
        and 0x01                ; bit 16 (unit bit 3)
        ld l,0
        ld h,d
        call vwr17
        ld l,(ix+2)
        ld h,(ix+3)
        ld c,(ix+4)
        ld b,(ix+5)
ls_c:   ld a,(hl)
        out (0x98),a
        inc hl
        dec bc
        ld a,b
        or c
        jp nz,ls_c
        ld de,4
        add ix,de
        pop bc
        inc c
        ld a,c
        cp 6
        jp c,ls_z
        ld de,2
        add ix,de
        pop bc
        djnz ls_set
        ; back to the 0..16K window
        ld b,0
        ld c,14
        jp vreg

; vwr17: A = VRAM bit 16, HL = bits 15..0 -> write mode (R14 = bits 16..14)
vwr17:
        push bc
        ld c,a
        ld a,h
        rlca
        rlca
        and 3
        ld b,a
        ld a,c
        add a,a
        add a,a
        or b
        ld b,a
        ld c,14
        call vreg
        pop bc
        di
        ld a,l
        out (0x99),a
        ld a,h
        and 0x3F
        or 0x40
        out (0x99),a
        ei
        ret

sv_dst: dw VR_PGEN,VR_PGEN+0x800,VR_PGEN+0x1000,VR_COL,VR_COL+0x800,VR_COL+0x1000

; stage_desc: copy the current stage's descriptor (ROM map) and VID header data to RAM
stage_desc:
        ld a,(v_stage)
        dec a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl               ; *8
        ld de,stage_rom_tab
        add hl,de
        ld de,r_bvid
        ld bc,7                 ; vid, n1, n2, cpat, ccol, cols(w)
        ldir
        ld a,(r_bvid)
        ld (0x7000),a
        ld hl,(0x8018)
        ld (r_pchr2g),hl
        ld hl,(0x801A)
        ld (r_pgtab),hl
        ld hl,(0x801C)
        ld (r_pgent),hl
        ld hl,0x8020
        ld de,HUDN
        ld bc,115
        ldir
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

; data bank of the current stage for the running logic variant -> v_data_bank
set_stage_bank:
        ld a,(v_stage)
        dec a
        add a,a
        ld e,a
        ld d,0
        ld hl,stage_data_tab
        add hl,de
        ld a,(r_fast)
        or a
        jp z,ssb_e
        inc hl
ssb_e:  ld a,(hl)
        ld (v_data_bank),a
        ld (0x7000),a
        ret

; =============================================================================
render:
        call r_calc_adj
        call r_names
        call r_anim
        call r_stars
        call r_hud
        jp r_sprites

; ---- AREA-5/6 vertical background (FIX23 plane B, draw_vertical_background) in the empty cells
; state: 0xFF none, 0xFE stage-6 star phase (plane cleared, stars), else row offset background_offset/8
r_bgoff equ 0xE0CF
BG_BUF  equ 0xC300              ; 32 names (AREA-1 star bookkeeping is unused in stages 5/6)
bg_state:
        ld a,(v_stage)
        cp 5
        ld a,0xFF
        ret c
        ld a,(v_stage)
        cp 6
        jp nz,bs_off
        ld hl,(h56_v_stage56_boss_count)
        dec hl
        ld a,h
        or l
        jp nz,bs_off
        ld hl,(v_stage6_timer)
        ld de,18
        call scmp_main
        ld a,0xFE
        ret nc
bs_off: ld hl,(v_background_offset)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        ret
; background names of playfield row rd_row -> BG_BUF (cpat bank 0xB700: 3 zones x 22 rows x 32)
bg_row:
        push hl
        ld a,(r_bgoff)
        ld b,a
        ld a,(rd_row)
        add a,44
        sub b
bgr_m:  cp 22
        jp c,bgr_ok
        sub 22
        jp bgr_m
bgr_ok: ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; src*32
        ld a,(rd_row)
        inc a
        rrca
        rrca
        rrca
        and 3                   ; zone
        ld de,704
bgr_z:  or a
        jp z,bgr_zd
        add hl,de
        dec a
        jp bgr_z
bgr_zd: ld de,0xB700
        add hl,de
        ld a,(r_bcpat)
        ld (0x7000),a
        ld de,BG_BUF
        ld bc,32
        ldir
        ld a,(rd_row)
        cp 11
        ld a,(r_bn1)
        jp c,bgr_b
        ld a,(r_bn2)
bgr_b:  ld (0x7000),a
        pop hl
        ret
scmp_main:
        ld a,h
        xor d
        jp m,scm_d
        or a
        sbc hl,de
        add hl,de
        ret
scm_d:  ld a,h
        rla
        ret

; ---- animated map tiles (FIX23 map_attr_word): patterns of the exclusive slots are rewritten
; table in the n1 bank at 0xB000: count, frames, count x (zone, slot, frames x (8 pattern + 8 colour))
r_animf equ 0xE0CE
r_msx1  equ 0xE0D0              ; 1 = MSX1 (TMS9918)
ra3_tab: db 0,1,2,1
r_anim:
        ld a,(v_stage)
        cp 3
        jp z,ra_3
        cp 4
        ret nz
        ld a,(v_boss_mode)      ; AREA-4: +10 when map_anim8 >= 4 or boss_mode >= 2
        cp 2
        ld a,1
        jp nc,ra_go
        ld a,(v_map_anim8)
        cp 4
        ld a,0
        jp c,ra_go
        inc a
        jp ra_go
ra_3:   ld a,(v_map_anim16)     ; AREA-3: {0,3,6,3}[map_anim16 / 4]
        rrca
        rrca
        and 3
        ld e,a
        ld d,0
        ld hl,ra3_tab
        add hl,de
        ld a,(hl)
ra_go:  ld hl,r_animf
        cp (hl)
        ret z
        ld (hl),a
        ld c,a                  ; frame
        ld a,(r_bn1)
        ld (0x7000),a
        ld ix,0xB000
        ld b,(ix+0)
        ld a,b
        or a
        jp z,ra_end
        ld e,(ix+1)             ; frames
        inc ix
        inc ix
ra_l:   push bc
        push de
        ; source = entry + 2 + frame*16
        ld a,c
        add a,a
        add a,a
        add a,a
        add a,a
        add a,2
        ld e,a
        ld d,0
        push ix
        pop hl
        add hl,de
        push hl
        ; dest pattern = zone*0x800 + slot*8
        ld l,(ix+1)
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(ix+0)
        add a,a
        add a,a
        add a,a
        add a,h
        ld h,a
        pop de
        push hl
        ld bc,8
        call vcopy              ; pattern ; HL = source + 8
        ex de,hl
        pop hl
        ld a,h
        add a,0x20              ; colour table = VR_COL + same offset
        ld h,a
        ld bc,8
        call vcopy
        pop de
        pop bc
        ; next entry: 2 + frames*16
        ld a,e
        add a,a
        add a,a
        add a,a
        add a,a
        add a,2
        ld l,a
        ld h,0
        push de
        ex de,hl
        add ix,de
        pop de
        djnz ra_l
ra_end: ld a,(v_data_bank)
        ld (0x7000),a
        ret

; ---- smooth scroll offset (presentation only, like FIX23 scrollMode): s = scroll_sub*8/scroll_speed
r_calc_adj:
        xor a
        ld (r_adjs),a
        ld a,(v_hull_req)
        or a
        jp nz,rca_set           ; mothership on screen: plane-B art cannot shift, keep steps
        ld a,(v_scroll_sub)
        add a,a
        add a,a
        add a,a
        ld b,a
        ld a,(v_scroll_speed)
        or a
        jp z,rca_set
        ld c,a
        ld a,b
        ld b,0
rca_d:  sub c
        jp c,rca_e
        inc b
        jp rca_d
rca_e:  ld a,b
        and 7
        ld (r_adjs),a
rca_set:
        ld a,(r_msx1)
        or a
        jp z,rca_v2
        xor a                   ; MSX1: no set-adjust register, 8-px steps
rca_v2:
        ld a,(r_adjs)
        ld (r_adj),a
        ret

; anchored(L = physical index) -> carry if the original moves it with the terrain (FIX23 anchored_sprite)
; anc_tab[type]: bit0 anchored alive, bit1 anchored dying, bit2 alive only if state < 2, bit3 alive only if param == 653
anchored:
        ld a,l
        cp 30
        jp z,anc_y
        sub 100
        jp c,anc_n
        cp 40
        jp nc,anc_n
        add a,a
        ld e,a
        ld d,0
        ld hl,en_type
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; type
        ld a,h
        cp 2
        jp nc,anc_n             ; >= 512
        push de
        ld bc,304
        push hl
        or a
        sbc hl,bc
        pop hl
        pop bc                  ; BC = 2*slot
        jp nc,anc_n
        ld de,anc_tab
        add hl,de
        ld d,(hl)               ; flags
        ld hl,en_state
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; state
        ld a,h
        or a
        jp m,anc_alive
        jp nz,anc_dyhi
        ld a,l
        cp 0xE8                 ; 1000 = 0x3E8 -> h >= 4 or h == 3 && l >= 0xE8
anc_alive:
        jp anc_live1
anc_dyhi:
        cp 4
        jp nc,anc_dying
        cp 3
        jp c,anc_live1
        ld a,l
        cp 0xE8
        jp nc,anc_dying
anc_live1:
        ; alive (state <= 999)
        ld a,d
        rrca
        jp c,anc_y
        bit 1,a                 ; bit2 (state < 2): after rrca it is bit 1
        jp z,anc_p
        ld a,h
        or a
        jp nz,anc_n
        ld a,l
        cp 2
        jp c,anc_y
        jp anc_n
anc_p:  bit 2,a                 ; bit3 (param == 653)
        jp z,anc_n
        ld hl,en_param
        add hl,bc
        ld a,(hl)
        cp 653 AND 255
        jp nz,anc_n
        inc hl
        ld a,(hl)
        cp 653/256
        jp nz,anc_n
anc_y:  scf
        ret
anc_dying:
        bit 1,d
        jp nz,anc_y
anc_n:  or a
        ret
anc_tab:
        db 0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0
        db 0,4,4,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 3,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,3,0,3,3,3,0,0,3,3,0,0,0,0
        db 3,0,1,0,1,1,0,0,0,0,0,0,0,3,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,1,1,1,3,1,1,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,8,8,0,1

; ---- tile sets: A = whole stage, B = intro (mothership launch), C/D/E = downed mothership
; descriptor: R4, R10, names bank, names addr(w), width(w), first col(w), hull grids(w), hip(w), versions(b), pad
set_desc:
        db 0x03,0x00,0          ; set A: names come from the stage's two names banks (see r_names)
        dw 0x8000,0,0,0,0
        db 0,0,0
        db 0x0B,0x01,BANK_HULLB
        dw T_B_NAMES,48,0,T_B_HULL,T_B_HIP
        db 1,0,0
        db 0x13,0x02,BANK_HULLCDE
        dw T_C_NAMES,36,119,T_C_HULL,T_C_HIP
        db 0,0,0
        db 0x1B,0x03,BANK_HULLCDE
        dw T_D_NAMES,36,123,T_D_HULL,T_D_HIP
        db 0,0,0
        db 0x23,0x04,BANK_HULLCDE
        dw T_E_NAMES,37,127,T_E_HULL,T_E_HIP
        db 0,0,0
SD_R4   equ 0
SD_R10  equ 1
SD_BANK equ 2
SD_SRC  equ 3
SD_W    equ 5
SD_C0   equ 7
SD_HULL equ 9
SD_HIP  equ 11
SD_VER  equ 13

; A = set wanted now
pick_set:
        ld a,(r_msx1)
        or a
        jp z,ps_v2
        xor a                   ; MSX1: 16 KB VRAM, the stage set only (no mothership tile sets)
        ret
ps_v2:  ld a,(v_hull_req)
        or a
        ret z
        ld a,(v_hull_prio)
        or a
        ld a,1
        ret nz
        ld hl,(v_scroll_col)
        ld a,h
        or a
        jp nz,ps_a
        ld a,l
        cp 119
        jp c,ps_a
        cp 123
        ld a,2
        ret c
        ld a,l
        cp 127
        ld a,3
        ret c
        ld a,l
        cp 132
        ld a,4
        ret c
ps_a:   xor a
        ret

; ---- playfield redraw when scroll column, tile set or mothership state changes
r_names:
        call pick_set
        ld c,a
        ld a,(r_set)
        cp c
        jp nz,rn_go
        ld hl,(v_scroll_col)
        ld de,(r_col)
        or a
        sbc hl,de
        jp nz,rn_go
        call bg_state
        ld hl,r_bgoff
        cp (hl)
        jp nz,rn_go
        ld a,(v_hull_req)
        ld b,a
        ld a,(r_hreq)
        cp b
        jp nz,rn_go
        ld a,b
        or a
        ret z                   ; no mothership and nothing moved
        ld hl,(v_hull_x0)
        ld de,(r_hx)
        or a
        sbc hl,de
        jp nz,rn_go
        ld hl,(v_hull_y0)
        ld de,(r_hy)
        or a
        sbc hl,de
        jp nz,rn_go
        ld a,(v_hull_v)
        ld b,a
        ld a,(r_hv)
        cp b
        ret z
rn_go:
        push bc
        call bg_state
        ld (r_bgoff),a
        pop bc
        ld a,(v_hull_req)
        ld (r_hreq),a
        ld hl,(v_hull_x0)
        ld (r_hx),hl
        ld hl,(v_hull_y0)
        ld (r_hy),hl
        ld a,(v_hull_v)
        ld (r_hv),a
        ld hl,(v_scroll_col)
        ld (r_col),hl
        ld a,c
        ld (r_set),a
        ; descriptor -> rd_desc
        add a,a
        add a,a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,set_desc
        add hl,de
        ld de,rd_desc
        ld bc,16
        ldir
        ld a,(rd_desc+SD_BANK)
        ld (0x7000),a
        ; hull rectangle (only for sets with hull data)
        xor a
        ld (rd_h),a
        ld hl,(rd_desc+SD_HULL)
        ld a,h
        or l
        jp z,rn_nohull
        ld a,(v_hull_req)
        or a
        jp z,rn_nohull
        call hull_rect
rn_nohull:
        ; set A: stage names (rows 0..10 bank n1, 11..21 bank n2), width = stage columns
        ld a,(r_set)
        or a
        jp nz,rn_src
        ld hl,(r_cols)
        ld (rd_desc+SD_W),hl
        ld a,(r_bn1)
        ld (0x7000),a
rn_src:
        ; source = names + (scroll_col - c0)
        ld hl,(v_scroll_col)
        ld de,(rd_desc+SD_C0)
        or a
        sbc hl,de
        ld de,(rd_desc+SD_SRC)
        add hl,de
        ld (rd_src),hl
        xor a
        ld (rd_row),a
rn_row:
        ; VRAM row address
        ld a,(rd_row)
        inc a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,VR_NAME
        add hl,de
        call vwr
        ld a,(rd_h)
        ld b,a
        ld a,(rd_row)
        cp b
        jp c,rn_hullrow
        ld a,(r_bgoff)
        cp 0xFE
        jp c,rn_bgrow
        ld hl,(rd_src)
        ld bc,0x2098
        call vout
        jp rn_next
rn_bgrow:
        call bg_row
        ld hl,(rd_src)
        ld de,BG_BUF
        ld b,32
rn_bgl: ld a,(hl)
        or a
        jp nz,rn_bgo
        ld a,(de)
rn_bgo: out (0x98),a
        inc hl
        inc de
        djnz rn_bgl
        jp rn_next
rn_hullrow:
        call hull_row
rn_next:
        ld hl,(rd_src)
        ld de,(rd_desc+SD_W)
        add hl,de
        ld (rd_src),hl
        ld a,(rd_row)
        inc a
        ld (rd_row),a
        cp 11
        call z,rn_half2         ; set A: rows 11..21 live in the second names bank
        ld a,(rd_row)
        cp 22
        jp c,rn_row
        ; tile-set registers
        ld a,(rd_desc+SD_R4)
        ld b,a
        ld c,4
        call vreg
        ld a,(rd_desc+SD_R10)
        ld b,a
        ld c,10
        call vreg
        ; stars were overwritten
        ld hl,r_starc
        ld b,18
rn_sc:  ld (hl),0xFF
        inc hl
        djnz rn_sc
        ; applied pokes (only meaningful in set A)
        ld a,(r_set)
        or a
        jp nz,rn_done
        ld bc,(v_nstore)
        ld a,b
        or c
        jp z,rn_done
        ld hl,PSTORE
rn_ps:
        push bc
        ld e,(hl)
        inc hl
        ld a,(hl)
        and 3
        ld d,a
        ld a,(hl)
        rrca
        rrca
        and 31
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push hl
        call put_cell
        pop hl
        pop bc
        dec bc
        ld a,b
        or c
        jp nz,rn_ps
rn_done:
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

rn_half2:
        ld a,(r_set)
        or a
        ret nz
        ld a,(r_bn2)
        ld (0x7000),a
        ld hl,(v_scroll_col)
        ld de,0x8000
        add hl,de
        ld (rd_src),hl
        ret

; hull_rect: tx0 = x0/16, ty0 = (y0-8)/16 (C truncation), w/h clamped like FIX23 draw_hull
hull_rect:
        ld hl,(v_hull_x0)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        ld (rd_tx0),a
        ld hl,(v_hull_y0)
        ld de,-8
        add hl,de
        bit 7,h
        jp z,hr_y
        ld hl,0
hr_y:   srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        ld (rd_ty0),a
        ; w = (hull_w+15)/16 ; <= 32 ; <= 34 - tx0
        ld hl,(v_hull_w)
        ld de,15
        add hl,de
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        cp 33
        jp c,hr_w1
        ld a,32
hr_w1:  ld b,a
        ld a,(rd_tx0)
        ld c,a
        ld a,34
        sub c
        cp b
        jp nc,hr_w2
        ld b,a
hr_w2:  ld a,b
        ld (rd_w),a
        ; h = (hull_h+15)/16 ; <= 17 - ty0 ; <= 22
        ld hl,(v_hull_h)
        ld de,15
        add hl,de
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        cp 23
        jp c,hr_h1
        ld a,22
hr_h1:  ld b,a
        ld a,(rd_ty0)
        ld c,a
        ld a,17
        sub c
        cp b
        jp nc,hr_h2
        ld b,a
hr_h2:  ld a,b
        ld (rd_h),a
        ret

; hull_row: compose map names (rd_src) with the mothership row for rd_row, VRAM pointer already set
hull_row:
        ; zone = (row + 1) >> 3
        ld a,(rd_row)
        inc a
        rrca
        rrca
        rrca
        and 3
        ld c,a                  ; zone
        ; hip table = hip + zone*256
        ld hl,(rd_desc+SD_HIP)
        add a,h
        ld h,a
        ld (rd_hipz),hl
        ; grid = hull + (ver ? v*3 : 0) + zone) * 578 + (ty0 + row)*34 + tx0
        ld a,(rd_desc+SD_VER)
        or a
        ld a,c
        jp z,hw_nv
        ld a,(v_hull_v)
        ld b,a
        add a,a
        add a,b
        add a,c
hw_nv:  ld l,a
        ld h,0
        ld de,578
        call mul_hl_de
        push hl
        ld a,(rd_ty0)
        ld b,a
        ld a,(rd_row)
        add a,b
        ld l,a
        ld h,0
        ld de,34
        call mul_hl_de
        pop de
        add hl,de
        ld a,(rd_tx0)
        ld e,a
        ld d,0
        add hl,de
        ld de,(rd_desc+SD_HULL)
        add hl,de
        ex de,hl                ; DE = hull row
        ld hl,(rd_src)
        ld a,(rd_w)
        ld b,a                  ; hull columns
        ld c,32
hw_l:   ld a,b
        or a
        jp z,hw_plain
        dec b
        ld a,(de)               ; hull name
        inc de
        or a
        jp z,hw_plain
        push af
        ld a,(hl)               ; map name
        or a
        jp z,hw_hull
        ld a,(v_hull_prio)
        or a
        jp z,hw_map
        push hl
        ld l,(hl)
        ld a,(rd_hipz+1)
        ld h,a
        ld a,(hl)               ; 1 = high-priority map tile
        pop hl
        or a
        jp nz,hw_map
hw_hull:
        pop af
        out (0x98),a
        inc hl
        dec c
        jp nz,hw_l
        ret
hw_map: pop af
hw_plain:
        ld a,(hl)
        out (0x98),a
        inc hl
        dec c
        jp nz,hw_l
        ret

; HL = HL * DE (16-bit)
mul_hl_de:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
mhd_l:  add hl,hl
        ex de,hl
        add hl,hl
        ex de,hl
        jp nc,mhd_n
        add hl,bc
mhd_n:  dec a
        jp nz,mhd_l
        ret

; ---- stars (label_082 drawn like FIX23 draw_stars): only on empty cells
star_col_tab: db 2,2,1,0,2,0,1,2,0,0,1,2,2,0,2,2,1,0   ; 7 -> 0, 8 -> 1, else 2
r_stars:
        ld a,(v_stage)
        cp 1
        jp z,rst_go
        cp 6
        ret nz
        ld a,(r_bgoff)
        cp 0xFE
        ret nz
        ld hl,(v_stage6_timer)  ; stars only once stage6_timer > 64
        ld de,65
        call scmp_main
        ret c
rst_go:
        ld c,0                  ; star index = playfield row
        ld a,(r_fast)
        or a
        jp z,rst_l
        ld a,(r_half)
        xor 1
        ld (r_half),a
        ld c,a                  ; Z80: even rows one frame, odd rows the next
rst_l:
        ; row base VRAM = name + (c+1)*32 -> DE
        ld a,c
        inc a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,VR_NAME
        add hl,de
        ex de,hl
        ; restore previous cell (bookkeeping is reset whenever the cell can be overwritten)
        ld hl,r_starc
        ld b,0
        add hl,bc
        ld a,(hl)
        cp 0xFF
        jp z,rst_new
        ld (hl),0xFF
        ld l,a
        ld h,0
        add hl,de
        call vwr
        xor a
        out (0x98),a
rst_new:
        ; x = star_x[i] ; if (anim8 & 1) == 0 : x += 256 ; if x >= 576 : x -= 512 ; px = (x-64)/2 + adj
        push de
        ld l,c
        ld h,0
        add hl,hl
        ld de,v_star_x
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld a,(v_anim8)
        and 1
        jp nz,rst_x
        inc h                   ; += 256
        ld de,-576
        add hl,de
        jp c,rst_x2             ; x >= 576 -> x - 576 + 64 (= x - 512)
        ld de,576
        add hl,de
        jp rst_x
rst_x2: ld de,64
        add hl,de
rst_x:  ld de,-64
        add hl,de
        sra h
        rr l
        ld a,(r_adj)
        add a,l
        ld l,a
        jp nc,rst_x3
        inc h
rst_x3: pop de
        ld a,h
        or a
        jp nz,rst_next
        ld a,l
        ld (r_tmp),a
        rrca
        rrca
        rrca
        and 31
        ld b,a                  ; cx
        ld l,a
        ld h,0
        add hl,de               ; VRAM cell
        push hl
        call vrd
        pop hl
        or a
        jp nz,rst_next          ; occupied (terrain / mothership)
        push hl
        ; name = star_names_z[zone][colidx*8 + (px & 7)]
        push bc
        ld b,0
        ld hl,star_col_tab
        add hl,bc
        pop bc
        ld a,(hl)
        add a,a
        add a,a
        add a,a
        ld e,a
        ld a,(r_tmp)
        and 7
        add a,e
        ld e,a
        ld d,0
        ld a,c
        inc a
        and 0x18
        ld hl,HUD_STAR
        jp z,rst_z
        ld hl,HUD_STAR+24
        cp 8
        jp z,rst_z
        ld hl,HUD_STAR+48
rst_z:  add hl,de
        ld e,(hl)
        pop hl
        call vwr
        ld a,e
        out (0x98),a
        ld hl,r_starc
        ld e,c
        ld d,0
        add hl,de
        ld (hl),b
rst_next:
        inc c
        ld a,(r_fast)
        or a
        jp z,rst_n1
        inc c
rst_n1: ld a,c
        cp 18
        jp c,rst_l
        ret

; read one VRAM byte at HL -> A
vrd:
        di
        ld a,l
        out (0x99),a
        ld a,h
        and 0x3F
        out (0x99),a
        ei
        nop
        in a,(0x98)
        ret

; put_cell: DE = col, A = row, BC = id ; draws if the column is visible (names bank mapped)
put_cell:
        ld (r_prow),a
        ld hl,(r_col)
        ex de,hl                ; HL = col, DE = scroll col
        or a
        sbc hl,de               ; c = col - scroll
        ret c
        ld a,h
        or a
        ret nz
        ld a,l
        cp 32
        ret nc
        ld (r_pcol),a
        ; zone = (row + 1) >> 3 ; name = zlut[zone*1024 + id]
        ld a,(r_prow)
        inc a
        rrca
        rrca
        rrca
        and 3
        add a,a
        add a,a
        add a,ZLUT/256
        ld h,a
        ld l,0
        add hl,bc
        ld a,(hl)
        push af
        ; VRAM = name + (row+1)*32 + c
        ld a,(r_prow)
        inc a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(r_pcol)
        or l
        ld l,a
        ld de,VR_NAME
        add hl,de
        call vwr
        pop af
        out (0x98),a
        ; a star drawn on this cell is gone
        ld a,(r_prow)
        cp 18
        ret nc
        ld e,a
        ld d,0
        ld hl,r_starc
        add hl,de
        ld a,(r_pcol)
        cp (hl)
        ret nz
        ld (hl),0xFF
        ret

; ---- this tick's pokes (queue)
r_pokes:
        ld a,(v_npoke)
        or a
        ret z
        ld b,a
        ld a,(r_bn2)
        ld (0x7000),a
        ld hl,POKEQ
rp_l:
        push bc
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        call put_cell
        pop hl
        ld de,5
        add hl,de
        pop bc
        djnz rp_l
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

; ---- HUD: hiscore (col 3, 7 digits), score (col 19, 7), lives-1 (col 30, 2), stones row 23
r_hud:
        ld hl,v_score
        ld de,r_hud_sc
        ld bc,VR_NAME+19
        call hud_num7
        ld hl,v_hiscore
        ld de,r_hud_hi
        ld bc,VR_NAME+3
        call hud_num7
        ; lives - 1 clamped 0..99
        ld hl,(v_lives)
        dec hl
        bit 7,h
        jp z,rh_l1
        ld hl,0
rh_l1:  ld de,99
        push hl
        or a
        sbc hl,de
        pop hl
        jp c,rh_l2
        ld hl,99
rh_l2:  ld de,(r_hud_lv)
        push hl
        or a
        sbc hl,de
        pop hl
        jp z,rh_st
        ld (r_hud_lv),hl
        ld a,l
        ld b,0
rh_div: sub 10
        jp c,rh_dd
        inc b
        jp rh_div
rh_dd:  add a,10
        push af
        ld a,b
        push af
        ld hl,VR_NAME+30
        call vwr
        pop af
        call digit_out
        pop af
        call digit_out
rh_st:  ; stones
        ld b,30
        ld hl,v_stone_got
        ld de,r_stone
        ld c,1
rh_sl:  ld a,(de)
        cp (hl)
        jp z,rh_sn
        ld a,(hl)
        ld (de),a
        push bc
        push de
        push hl
        or a
        ld a,(HUD_STO)
        jp z,rh_s0
        ld a,(HUD_STO+1)
rh_s0:  push af
        ld a,c
        ld l,a
        ld h,0
        ld de,VR_NAME+23*32
        add hl,de
        call vwr
        pop af
        out (0x98),a
        pop hl
        pop de
        pop bc
rh_sn:  inc hl
        inc de
        inc c
        djnz rh_sl
        ret

digit_out:
        push hl
        ld e,a
        ld d,0
        ld hl,HUD_DIG
        add hl,de
        ld a,(hl)
        out (0x98),a
        pop hl
        ret

; HL = s32 value, DE = shadow (4 bytes), BC = VRAM ; 7 digits clamped to 9999999
hud_num7:
        push bc
        push de
        push hl
        ld b,4
hn_cmp: ld a,(de)
        cp (hl)
        jp nz,hn_draw
        inc hl
        inc de
        djnz hn_cmp
        pop hl
        pop de
        pop bc
        ret
hn_draw:
        pop hl
        pop de
        push hl
        ld bc,4
        ldir
        pop hl
        ; value -> m32 scratch r_digits via repeated subtraction
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)               ; BCDE = value
        bit 7,b
        jp z,hn_pos
        ld bc,0
        ld de,0
hn_pos:
        ld hl,pow10
        ld ix,r_digits
        ld a,7
hn_dig:
        push af
        xor a                   ; digit
hn_sub:
        ; BCDE -= (HL) if >= ; 32-bit
        push af
        ld a,e
        sub (hl)
        inc hl
        ld (r_tmp),a
        ld a,d
        sbc a,(hl)
        inc hl
        ld (r_tmp+1),a
        ld a,c
        sbc a,(hl)
        inc hl
        ld (r_x),a
        ld a,b
        sbc a,(hl)
        dec hl
        dec hl
        dec hl
        jp c,hn_lt
        ld b,a
        ld a,(r_x)
        ld c,a
        ld a,(r_tmp+1)
        ld d,a
        ld a,(r_tmp)
        ld e,a
        pop af
        inc a
        cp 9
        jp c,hn_sub
        ; digit 9 reached: clamp (value >= 10^7 shows 9999999)
        ld (ix+0),a
        inc ix
        inc hl
        inc hl
        inc hl
        inc hl
        pop af
        dec a
        jp nz,hn_dig
        jp hn_out
hn_lt:
        pop af
        ld (ix+0),a
        inc ix
        inc hl
        inc hl
        inc hl
        inc hl
        pop af
        dec a
        jp nz,hn_dig
hn_out:
        pop hl                  ; VRAM
        call vwr
        ld hl,r_digits
        ld b,7
hn_o:   ld a,(hl)
        call digit_out
        inc hl
        djnz hn_o
        ret
pow10:  dw 16960,15,34464,1,10000,0,1000,0,100,0,10,0,1,0

; =============================================================================
; sprites
; pass 1 (vid bank): es records 149..0 (shots 140..145 invisible) then copies -> SPL
r_sprites:
        ld a,(r_bvid)
        ld (0x7000),a
        xor a
        ld (r_nspr),a
        ld hl,ES_AC+ES_PHYS-1
rs_scan:
        ld a,(hl)
        or a
        jp nz,rs_hit
rs_cont:
        ld a,l
        or a
        jp z,rs_copies
        dec l
        jp rs_scan
rs_hit:
        ld a,l
        cp 140
        jp c,rs_ok
        cp 146
        jp c,rs_cont            ; player shots 300..305 are invisible
rs_ok:
        push hl
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,ES_BASE
        add hl,de
        push hl
        pop ix
        ld l,(ix+ES_CHR)
        ld h,(ix+ES_CHR+1)
        ; x = (xi >> 1) - 32 ; y = (yi >> 1) - 8
        ld e,(ix+ES_X+2)
        ld d,(ix+ES_X+3)
        sra d
        rr e
        push hl
        ld hl,-32
        add hl,de
        ld (r_x),hl
        ld e,(ix+ES_Y+2)
        ld d,(ix+ES_Y+3)
        sra d
        rr e
        ld hl,-24
        add hl,de
        ld (r_y),hl
        ; smooth scroll: objects not tied to the terrain stay put (cancel the R18 shift)
        ld a,(r_adj)
        or a
        jp z,rs_noadj
        pop hl                  ; chr
        pop de                  ; index
        push de
        push hl
        ex de,hl
        call anchored
        jp c,rs_noadj
        ld hl,(r_x)
        ld a,(r_adj)
        ld e,a
        ld d,0
        add hl,de
        ld (r_x),hl
rs_noadj:
        pop hl
        call put_gfx
        pop hl
        jp rs_cont
rs_copies:
        ; copies
        ld a,(v_ncopy)
        or a
        jp z,rs_p2
        ld b,a
        ld iy,v_copyl
rs_cp:
        push bc
        ld e,(iy+2)
        ld d,(iy+3)
        sra d
        rr e
        ld hl,-32
        add hl,de
        ld (r_x),hl
        ld e,(iy+4)
        ld d,(iy+5)
        sra d
        rr e
        ld hl,-24
        add hl,de
        ld (r_y),hl
        ld hl,(r_x)
        ld a,(r_adj)
        ld e,a
        ld d,0
        add hl,de
        ld (r_x),hl
        ld l,(iy+0)
        ld h,(iy+1)
        call put_gfx
        ld de,6
        add iy,de
        pop bc
        dec b
        jp nz,rs_cp
rs_p2:
        ; pass 2 (BANK_CPAT): pattern cache -> entry+6 = slot
        ld a,(r_bcpat)
        ld (0x7000),a
        ld a,(r_frame)
        inc a
        jp nz,rs_f
        inc a
rs_f:   ld (r_frame),a
        ld a,(r_nspr)
        or a
        jp z,rs_sat
        ld b,a
        ld iy,SPL
rs_pc:
        push bc
        ld l,(iy+0)
        ld h,(iy+1)
        call cell_slot
        ld (iy+6),a
        ld de,8
        add iy,de
        pop bc
        djnz rs_pc
rs_sat:
        ; rotation: when the VDP reported a 9th sprite on a line, rotate the SAT order every frame
        ld a,(r_nspr)
        ld b,a
        or a
        jp z,rs_r0              ; nothing to rotate (MSX1: the 5th-sprite flag can be stale)
        ld a,(STATFL)
        and 0x40
        ld a,0
        jp z,rs_r0
        ld a,(r_fast)
        or a
        jp z,rs_rgo
        ld a,(r_half)
        or a
        ld a,(r_rot)
        jp z,rs_r1              ; Z80: rotate every other frame (fewer colour uploads)
rs_rgo: ld a,(r_rot)
        add a,5
rs_rm:  cp b
        jp c,rs_r1
        sub b
        jp rs_rm
rs_r1:  ; never start on a CC (second-layer) entry
        or a
        jp z,rs_r0
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,SPL+2
        add hl,de
        ld e,a
        ld a,(hl)
        or a
        ld a,e
        jp z,rs_r0
        dec a
rs_r0:  ld (r_rot),a
        ; end pointer
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,SPL
        add hl,de
        ld (r_spend),hl
        ; pass 3: SAT
        ld a,(r_msx1)
        or a
        jp nz,rs_sat1
        ld hl,VR_SAT
        call vwr
        ld a,(r_nspr)
        or a
        jp z,rs_term
        ld b,a
        call spl_first
rs_st:
        ld a,(iy+5)
        dec a
        out (0x98),a
        ld a,(iy+3)
        bit 7,(iy+4)
        jp z,rs_x
        add a,32
rs_x:   out (0x98),a
        ld a,(iy+6)
        add a,a
        add a,a
        out (0x98),a
        xor a
        out (0x98),a
        call spl_next
        djnz rs_st
rs_term:
        ld a,216
        out (0x98),a
        ; pass 4 (BANK_CCOL): SAT-slot line colours, only when (cell, flags) changed
        ld a,(r_bccol)
        ld (0x7000),a
        ld a,(r_nspr)
        or a
        jp z,rs_end
        ld (r_cnt),a
        xor a
        ld (r_cnt+1),a          ; SAT index
        call spl_first
        ld ix,CSHADOW
rs_co:
        ld e,0
        ld a,(iy+2)
        or a
        jp z,rs_c0
        ld e,0x40
rs_c0:  bit 7,(iy+4)
        jp z,rs_c1
        set 7,e
rs_c1:  ld l,(iy+0)
        ld h,(iy+1)
        ld a,(ix+0)
        cp l
        jp nz,rs_cw
        ld a,(ix+1)
        cp h
        jp nz,rs_cw
        ld a,(ix+2)
        cp e
        jp z,rs_cn
rs_cw:  ld (ix+0),l
        ld (ix+1),h
        ld (ix+2),e
        push hl
        ld a,(r_cnt+1)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld bc,VR_SCOL
        add hl,bc
        call vwr
        pop hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld bc,0x8000
        add hl,bc
        ld b,16
rs_cl:  ld a,(hl)
        or e
        out (0x98),a
        inc hl
        djnz rs_cl
rs_cn:  ld de,3
        add ix,de
        call spl_next
        ld hl,r_cnt+1
        inc (hl)
        ld hl,r_cnt
        dec (hl)
        jp nz,rs_co
rs_end:
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

; MSX1 (sprite mode 1): one colour per sprite (dominant line colour of the cell, ccol bank 0xBE00),
; second-layer (CC) cells are dropped
rs_sat1:
        ld a,(r_bccol)
        ld (0x7000),a
        ld hl,VR_SAT
        call vwr
        ld a,(r_nspr)
        or a
        jp z,rs1_t
        ld b,a
        call spl_first
rs1_l:  ld a,(iy+2)
        or a
        jp nz,rs1_n
        ld a,(iy+5)
        dec a
        out (0x98),a
        ld c,0
        ld a,(iy+3)
        bit 7,(iy+4)
        jp z,rs1_x
        add a,32
        ld c,0x80
rs1_x:  out (0x98),a
        ld a,(iy+6)
        add a,a
        add a,a
        out (0x98),a
        ld l,(iy+0)
        ld h,(iy+1)
        ld de,0xBE00
        add hl,de
        ld a,(hl)
        or c
        out (0x98),a
rs1_n:  call spl_next
        djnz rs1_l
rs1_t:  ld a,208                ; TMS9918 SAT terminator
        out (0x98),a
        jp rs_end

; IY = first entry in SAT order ; spl_next: advance with wrap (preserves BC)
spl_first:
        ld a,(r_rot)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,SPL
        add hl,de
        push hl
        pop iy
        ret
spl_next:
        ld de,8
        add iy,de
        push iy
        pop hl
        ld de,(r_spend)
        or a
        sbc hl,de
        ret c
        ld iy,SPL
        ret

; put_gfx: HL = chr / gfx id, (r_x, r_y) = origin ; appends cells to SPL (BANK_VID mapped)
put_gfx:
        ld de,1000
        or a
        sbc hl,de
        ret z                   ; 1000
        dec hl
        ld a,h
        or l
        ret z                   ; 1001
        ld de,1001
        add hl,de
        ld de,2200
        push hl
        or a
        sbc hl,de
        pop hl
        ret nc
        ld de,(r_pchr2g)
        add hl,de
        ld a,(hl)
        or a
        ret z
        dec a
        ld l,a
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; *3
        ld de,(r_pgtab)
        add hl,de
        ld a,(hl)               ; count
        or a
        ret z
        ld b,a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)               ; entry index
        ld l,e
        ld h,d
        add hl,hl
        add hl,de
        add hl,hl               ; *6
        ld de,(r_pgent)
        add hl,de
pg_l:
        ld a,(r_nspr)
        cp MAXSPR
        ret nc
        push bc
        ; sx = x + dx
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld hl,(r_x)
        add hl,de
        ex de,hl                ; DE = sx
        pop hl
        ; cull: -16 < sx < 256
        ld a,d
        or a
        jp z,pg_xok
        inc a
        jp nz,pg_skip3
        ld a,e
        cp 0xF1
        jp c,pg_skip3
pg_xok:
        ld (r_tmp),de
        ; sy = y + dy (s8)
        ld a,(hl)
        inc hl
        push hl
        ld e,a
        rla
        sbc a,a
        ld d,a
        ld hl,(r_y)
        add hl,de               ; sy
        ; cull: -16 < sy < 192
        ld a,h
        or a
        jp z,pg_y0
        inc a
        jp nz,pg_skip2
        ld a,l
        cp 0xF1
        jp c,pg_skip2
        jp pg_yok
pg_y0:  ld a,l
        cp 192
        jp nc,pg_skip2
pg_yok:
        ld a,l
        ld (r_tsy),a
        pop hl
        ; append: cell w, cc b, x w, y b
        push hl
        ld a,(r_nspr)
        ld l,a
        inc a
        ld (r_nspr),a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl               ; *8
        ld de,SPL
        add hl,de
        ex de,hl
        pop hl
        ld a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(hl)
        ld (de),a               ; cc
        inc hl
        inc de
        ld a,(r_tmp)
        ld (de),a
        inc de
        ld a,(r_tmp+1)
        ld (de),a
        inc de
        ld a,(r_tsy)
        ld (de),a
        pop bc
        dec b
        jp nz,pg_l
        ret
pg_skip2:
        pop hl
        inc hl
        inc hl
        inc hl
        pop bc
        dec b
        jp nz,pg_l
        ret
pg_skip3:
        inc hl
        inc hl
        inc hl
        inc hl
        pop bc
        dec b
        jp nz,pg_l
        ret

; cell_slot: HL = cell id -> A = slot (uploads pattern if needed; BANK_CPAT mapped)
cell_slot:
        push hl
        ld de,CELL_SLOT
        add hl,de
        ld a,(hl)
        or a
        jp z,cs_miss
        dec a
        pop hl
        jp cs_mark
cs_miss:
        ; find a slot not used this frame (clock hand)
        ld a,(r_frame)
        ld c,a
        ld a,(r_hand)
        ld b,64
cs_find:
        inc a
        and 63
        ld e,a
        ld d,0
        push hl
        ld hl,SLOT_USED
        add hl,de
        ld a,(hl)
        pop hl
        cp c
        ld a,e
        jp nz,cs_got
        djnz cs_find
cs_got:
        ld (r_hand),a
        ; evict previous owner
        push hl
        ld l,a
        ld h,0
        add hl,hl
        ld de,SLOT_CELL
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)               ; old cell + 1 stored? (0 = none)
        ld a,d
        or e
        jp z,cs_noold
        dec de
        push hl
        ld hl,CELL_SLOT
        add hl,de
        ld (hl),0
        pop hl
cs_noold:
        pop de                  ; DE = &CELL_SLOT[cell]
        pop bc                  ; BC = cell id
        push bc
        inc bc
        ld (hl),b
        dec hl
        ld (hl),c               ; SLOT_CELL[slot] = cell+1
        ld a,(r_hand)
        inc a
        ld (de),a               ; CELL_SLOT[cell] = slot+1
        ; upload 32 bytes: src 0x8000 + cell*32 -> VR_SPAT + slot*32
        ld a,(r_hand)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,VR_SPAT
        add hl,de
        call vwr
        pop hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,0x8000
        add hl,de
        ld bc,0x2098
        call vout
        ; the V9938 address counter carries into R14 when slot 63 ends at 0x4000: reset it
        ld a,(r_msx1)
        or a
        jp nz,cs_nor14
        di
        xor a
        out (0x99),a
        ld a,0x8E
        out (0x99),a
        ei
cs_nor14:
        ld a,(r_hand)
cs_mark:
        push af
        ld e,a
        ld d,0
        ld hl,SLOT_USED
        add hl,de
        ld a,(r_frame)
        ld (hl),a
        pop af
        ret

; ---- cartridge slot in page 2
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

        include "gen/stages.inc"
        include "gen/rom_tabs.inc"
        include "gen/s1_sets.inc"
main_end:
        IF main_end > 0x8000
        .ERROR main bank overflow
        ENDIF
        ds 0x8000-$,0xFF

