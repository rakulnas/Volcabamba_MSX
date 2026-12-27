; ---- stage 2 module (page 2): jump table, parameters, stage logic
        ds STG_JT-$,0
mod_jt:
        jp scroll054
        jp events586
        jp mod_ret              ; stars: stage 1 only
        jp s2_enemy
        jp mod_ret              ; switch605/606: stage 1 only
        jp mod_ret
        jp flame591
        jp mod_ret              ; stage reset
        dw STAGE2_COLS,83,169
        db BANK_MAP,BANK_SCRIPT,BANK_ATTR
        IF mod_jt - STG_JT
        .ERROR stage jump table misplaced
        ENDIF
mod_ret:
        ret
        include "stage2.asm"
        include "s2_dispatch.asm"
        include "en_handlers.asm"
        include "en_handlers2.asm"
