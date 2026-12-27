; =============================================================================
; v4 core macros (pasmo)
; =============================================================================

; IX = es record of constant logical index N
ESN     MACRO n
        IF n < 140
        ld ix,ES_BASE+(n)*32
        ELSE
        ld ix,ES_BASE+(140+(n)-300)*32
        ENDIF
        ENDM

; HL = en array[cur_i]
ENGET   MACRO arr
        ld hl,(v_cur_i)
        add hl,hl
        ld de,arr
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ENDM

; en array[cur_i] = HL (HL preserved, DE clobbered)
ENSET   MACRO arr
        push hl
        ld hl,(v_cur_i)
        add hl,hl
        ld de,arr
        add hl,de
        pop de
        ld (hl),e
        inc hl
        ld (hl),d
        ex de,hl
        ENDM

; en array[cur_i] = constant
ENSETK  MACRO arr, val
        ld hl,val
        ENSET arr
        ENDM

; ES_SET with HL = x, DE = y, constant chr (IX record)
ESSETK  MACRO chr
        ld bc,chr
        call es_set
        ENDM

; es_type(IX, constant)
ESTYPE  MACRO t
        ld de,t
        call es_type
        ENDM

; es_adir(IX, A = dir, table label adir_V)
ESADIR  MACRO tab
        ld hl,tab
        call es_adir
        ENDM

; es_aim(IX, HL = tx, DE = ty, constant velocity)
ESAIM   MACRO vel
        ; k = vel*65536/100 ; aim velocities are multiples of 100 -> k = (vel/100) << 16
        IF (vel) MOD 100
        .ERROR ESAIM velocity must be a multiple of 100
        ENDIF
        push hl
        ld hl,0
        ld (aim_k),hl
        ld hl,0+(vel)/100
        ld (aim_k+2),hl
        pop hl
        call es_aim
        ENDM

; signed compare variable with constant: CARRY if (var) < k, Z if equal
CMPVK   MACRO var, k
        ld hl,(var)
        ld de,k
        call scmp
        ENDM

; HL = en_param[cur_i]
PARAM   MACRO
        ENGET en_param
        ENDM

; spawn349(id, cur_x+dx, cur_y+dy, sc, hp, param)  (all constants)
SPAWN   MACRO id, dx, dy, sc, hp, prm
        ld hl,id
        ld (sp_id),hl
        ld hl,(v_cur_x)
        ld de,dx
        add hl,de
        ld (sp_x),hl
        ld hl,(v_cur_y)
        ld de,dy
        add hl,de
        ld (sp_y),hl
        ld hl,sc
        ld (sp_sc),hl
        ld hl,hp
        ld (sp_hp),hl
        ld hl,prm
        ld (sp_param),hl
        call spawn349
        ENDM

; A = signed constant compare helpers: jump if HL (signed) < k
JLT     MACRO k, lab
        ld de,k
        call scmp
        jp c,lab
        ENDM
JGE     MACRO k, lab
        ld de,k
        call scmp
        jp nc,lab
        ENDM
