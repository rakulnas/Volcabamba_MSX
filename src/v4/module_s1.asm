; ---- stage 1 module (page 2): jump table, parameters, stage logic
        ds STG_JT-$,0
mod_jt:
        jp scroll053
        jp events585
        jp stars082
        jp s1_enemy
        jp switch605
        jp switch606
        jp mod_ret
        jp mod_ret              ; stage reset
        dw STAGE1_COLS,340,504
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret
        include "stage1.asm"
        include "s1_dispatch.asm"
        include "en_handlers.asm"
