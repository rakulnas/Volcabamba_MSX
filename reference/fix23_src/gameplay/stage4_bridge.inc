/* AREA-4 native bridge. Exact original labels below are generated from HSP. */
static s16 stage4_arena_count;
static volatile u16 dbg_stage4_boss_masks[4];
static void stage4_poke_text(s32 text_offset,u16 tile)
{
    u16 off=(u16)text_offset; /* original stage4_m text format, maximum < 46800 */
    poke(off/89,(off%89)/4,tile);
}
#include "stage4_original.inc"
static void stage4_reset(void)
{
    stage4_arena_count=0;
    dbg_stage4_boss_masks[0]=dbg_stage4_boss_masks[1]=dbg_stage4_boss_masks[2]=dbg_stage4_boss_masks[3]=0;
    hsp4_v121=hsp4_v122=hsp4_v123=hsp4_v126=0;
    hsp4_v128=0;
}
static void scroll056(void){hsp4_label_56();}
static void events588(void){hsp4_label_588();}
static bool stage4_enemy(s16 i)
{
    hsp4_v28=i;hsp4_v74=i+100;hsp4_v108=es_getx(i+100);hsp4_v109=es_gety(i+100);
    if(en_state[i]>999){hsp4_label_365();return TRUE;}
    switch(en_type[i]){
    case 36:hsp4_label_182();break;case 37:hsp4_label_183();break;case 38:hsp4_label_184();break;
    case 39:case 51:hsp4_label_185();break;case 40:hsp4_label_187();break;
    case 41:hsp4_label_190();break;case 42:hsp4_label_195();break;case 43:hsp4_label_200();break;
    case 44:hsp4_label_201();break;case 45:hsp4_label_202();break;case 46:hsp4_label_203();break;
    case 47:hsp4_label_204();break;case 48:hsp4_label_205();break;case 49:hsp4_label_206();break;
    case 50:hsp4_label_207();break;case 52:hsp4_label_208();break;case 54:hsp4_label_210();break;
    case 55:hsp4_label_214();break;case 56:hsp4_label_215();break;case 57:hsp4_label_216();break;
    case 58:hsp4_label_217();break;case 59:hsp4_label_219();break;case 60:hsp4_label_220();break;
    case 61:hsp4_label_222();break;case 62:hsp4_label_223();break;case 63:hsp4_label_224();break;
    case 103:hsp4_label_270();break;case 119:hsp4_label_294();break;case 120:hsp4_label_295();break;
    case 121:hsp4_label_296();break;case 122:hsp4_label_297();break;case 123:hsp4_label_298();break;
    case 124:hsp4_label_300();break;case 205:hsp4_label_321();break;case 206:hsp4_label_322();break;
    case 207:hsp4_label_325();break;case 208:hsp4_label_326();break;
    case 508:hsp4_label_494();break;case 509:hsp4_label_512();break;case 510:hsp4_label_519();break;
    case 511:hsp4_label_527();break;default:return FALSE;
    }
    if(en_type[i]>=508 && en_type[i]<=511 && boss_mode==1)dbg_stage4_boss_masks[en_type[i]-508]|=1<<boss_pat;
    return TRUE;
}
