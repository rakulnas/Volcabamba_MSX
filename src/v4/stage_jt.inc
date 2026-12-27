; fixed entry points of the stage module (page 2, after chrdef)
STG_JT      equ 0x8E80
STG_SCROLL  equ STG_JT+0
STG_EVENTS  equ STG_JT+3
STG_STARS   equ STG_JT+6
STG_ENEMY   equ STG_JT+9
STG_SW605   equ STG_JT+12
STG_SW606   equ STG_JT+15
STG_FLAME   equ STG_JT+18
STG_RESET   equ STG_JT+21      ; stage statics reset (FIX23 stageN_reset)
STG_PARAMS  equ STG_JT+24      ; cols(w) ram_col0(w) ram_col1(w) bank_map(b) bank_script(b) bank_attr(b)
