/* Native bridge for the exact original AREA-3 routines. No binary addresses. */
#include "gen/stage3_hebi.h"
static bool off346(s16 n,s16 slot,s16 x,s16 y);
static bool off347(s16 n,s16 slot,s16 x,s16 y);
static bool off348(s16 n,s16 slot,s16 x,s16 y);
static void stage3_poke_text(s32 text_offset,u16 tile)
{
 /* stageN_m.dat format: 89 bytes/column, four bytes per row. */
 u16 off=(u16)text_offset; /* AREA-3 text offsets < 45800: hardware DIVU, no 32-bit division helper. */
 poke(off/89,(off%89)/4,tile);
}
static void stage3_bullet(u16 chr,s16 x,s16 y,s16 aimoff,s16 speed,s16 sound)
{
 s16 n=es_new(0);if(n>=20)return;
 es_set(n,x,y,chr);es_aim(n,pl_x+aimoff,pl_y+aimoff,speed);es_type(n,64);se(sound);
}
#include "stage3_original.inc"
static void stage3_reset(void){hsp3_v106=0;hsp3_v107=0;hsp3_v174=0;}
static void scroll055(void)
{
 if(boss_mode>0)return;
 scroll_sub++;if(scroll_sub>=scroll_speed){scroll_sub=0;scroll_col++;}
 if(scroll_sub==0 && scroll_col==464)music_fade=-1;
 if(scroll_col>=481){boss_mode=1;boss_death_t=0;spawn349(507,576,240,10000,400,0);boss_timer=1308;}
}
static void events587(void)
{
 if(scroll_col==0 && scroll_sub==1)hsp3_label_616();
 if(boss_mode==1)hsp3_label_617();
 if(boss_mode>=2)hsp3_label_490();
}
static bool stage3_enemy(s16 i)
{
 hsp3_v28=i;hsp3_v74=i+100;hsp3_v108=es_getx(i+100);hsp3_v109=es_gety(i+100);
 switch(en_type[i]){
 case 25:hsp3_label_164();break;case 26:hsp3_label_166();break;case 27:hsp3_label_167();break;
 case 28:hsp3_label_168();break;case 29:hsp3_label_170();break;case 30:hsp3_label_172();break;
 case 31:hsp3_label_173();break;case 32:hsp3_label_174();break;case 33:hsp3_label_175();break;
 case 34:hsp3_label_176();break;case 35:hsp3_label_178();break;
 case 114:hsp3_label_285();break;case 115:hsp3_label_286();break;
 case 116:hsp3_label_291();break;case 117:hsp3_label_292();break;case 118:hsp3_label_293();break;
 case 203:hsp3_label_313();break;case 204:hsp3_label_317();break;
 case 252:hsp3_label_389();break;case 507:hsp3_label_472();if(boss_pat>=1 && boss_pat<=6)dbg_boss_patterns|=1<<boss_pat;break;
 default:return FALSE;
 }return TRUE;
}
