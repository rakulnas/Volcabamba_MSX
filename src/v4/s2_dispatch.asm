; =============================================================================
; v4 - stage 2 enemy dispatch (label_123)
; =============================================================================
s2_enemy:
        call enemy_load
        ENGET en_state
        ld de,1000
        call scmp
        jp nc,death365
        ld hl,(v_cur_t)
        ld de,s2_ttab
s2e_l:  ld a,(de)
        inc de
        ld c,a
        ld a,(de)
        inc de
        ld b,a
        and c
        cp 0xFF
        ret z
        ld a,c
        cp l
        jp nz,s2e_n
        ld a,b
        cp h
        jp nz,s2e_n
        ex de,hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)
s2e_n:  inc de
        inc de
        jp s2e_l
s2_ttab:
        dw 4,et_4, 15,et_15, 16,et_16, 17,et_17, 18,et_17, 21,et_21, 22,et_22, 23,et_23, 24,et_24
        dw 79,et_79, 99,et_99, 103,et_103, 111,et_111, 112,et_112, 113,et_113, 199,et_199, 202,et_202
        dw 302,et_302, 501,et_501, 502,et_502, 503,et_503, 504,et_504, 505,et_505, 506,et_506
        dw 0xFFFF
