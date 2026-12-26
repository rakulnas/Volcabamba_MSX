/* AREA-5/6: original source translated to native routines, symbolic RAM. */
static s16 stage56_boss_count;
static volatile u16 dbg_stage56_boss_masks[4];
static void stage56_poke_text(s32 off,u16 tile){poke(off/89,(off%89)/4,tile);}
#include "stage56_original.inc"
static void stage56_reset(void){
 stage56_boss_count=0;reverse_scroll=0;stage6_timer=0;background_offset=0;stones_glow=0;
 dbg_stage56_boss_masks[0]=dbg_stage56_boss_masks[1]=dbg_stage56_boss_masks[2]=dbg_stage56_boss_masks[3]=0;
 hsp56_v106=hsp56_v130=hsp56_v131=hsp56_v132=0;
}
static void scroll057(void){hsp56_label_57();}
static void scroll058(void){hsp56_label_58();}
static void events589(void){hsp56_label_589();}
static void events590(void){hsp56_label_590();}
static bool stage56_enemy(s16 i){
 hsp56_v28=i;hsp56_v74=i+100;hsp56_v108=es_getx(i+100);hsp56_v109=es_gety(i+100);
 if(en_state[i]>999){hsp56_label_365();return TRUE;}
 switch(en_type[i]){
 case 3:hsp56_label_134();break;
 case 5:hsp56_label_136();break;
 case 6:hsp56_label_137();break;
 case 7:hsp56_label_136();break;
 case 8:hsp56_label_137();break;
 case 12:hsp56_label_141();break;
 case 65:hsp56_label_226();break;
 case 66:hsp56_label_227();break;
 case 67:hsp56_label_228();break;
 case 68:hsp56_label_230();break;
 case 69:hsp56_label_231();break;
 case 70:hsp56_label_232();break;
 case 71:hsp56_label_233();break;
 case 72:hsp56_label_234();break;
 case 73:hsp56_label_235();break;
 case 74:hsp56_label_237();break;
 case 75:hsp56_label_238();break;
 case 76:hsp56_label_239();break;
 case 77:hsp56_label_240();break;
 case 78:hsp56_label_241();break;
 case 80:hsp56_label_243();break;
 case 81:hsp56_label_244();break;
 case 82:hsp56_label_245();break;
 case 83:hsp56_label_246();break;
 case 84:hsp56_label_247();break;
 case 85:hsp56_label_250();break;
 case 86:hsp56_label_256();break;
 case 87:hsp56_label_258();break;
 case 88:hsp56_label_259();break;
 case 126:hsp56_label_303();break;
 case 127:hsp56_label_304();break;
 case 128:hsp56_label_305();break;
 case 209:hsp56_label_327();break;
 case 210:hsp56_label_328();break;
 case 211:hsp56_label_330();break;
 case 212:hsp56_label_331();break;
 case 213:hsp56_label_333();break;
 case 214:hsp56_label_335();break;
 case 253:hsp56_label_403();break;
 case 254:hsp56_label_414();break;
 case 255:hsp56_label_423();break;
 case 300:hsp56_label_339();break;
 case 301:hsp56_label_340();break;
 case 512:hsp56_label_539();break;
 case 513:hsp56_label_548();break;
 case 514:hsp56_label_556();break;
 case 515:hsp56_label_557();break;
 case 516:hsp56_label_569();break;
 case 517:hsp56_label_570();break;
 case 518:hsp56_label_583();break;
 default:return FALSE;
 }
 if(en_type[i]==512 || en_type[i]==513 || en_type[i]==515 || en_type[i]==517){
  u16 j=en_type[i]==512?0:en_type[i]==513?1:en_type[i]==515?2:3;
  if(boss_mode==1)dbg_stage56_boss_masks[j]|=1<<boss_pat;
 }
 return TRUE;
}
/* label_085/087: downward background, no change to logical timings. */
static void background_tick(void){
 if(stage==5){if(anim8&1)background_offset++;}
 else if(stage==6){
  if(stage56_boss_count==1 && stage6_timer>=18){
   s16 i;
   if(stage6_timer>64)for(i=0;i<21;i++){
    if(star_fast[i] || !(anim8&1))star_x[i]-=2;
    if(star_x[i]<64)star_x[i]=574;
   }
   if(stage6_timer>=1000){if((stage6_timer%20)<10)add_copy(2107,192,176);stage6_timer++;if(stage6_timer>9999)stage6_timer=1000;}
  }else background_offset+=4;
 }
 if(background_offset>=176)background_offset-=176;
}
