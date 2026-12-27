; =============================================================================
; v4 - stage 1 enemy dispatch (label_123)
; Literal translation of FIX23 enemies.inc / bosses.inc case by case.
; =============================================================================

s1_enemy:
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
        ld hl,s1_tidx
        add hl,de
        ld a,(hl)
        or a
        ret z                   ; default: nothing
        add a,a
        ld e,a
        ld hl,s1_tjmp-2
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

s1_tidx:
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
s1_tjmp:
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

; case 2 / 21 (label_133 / label_160): accelerating slide left
