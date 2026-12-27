#include <stdlib.h>
/* Host oracle: runs the FIX23 gameplay (HSP transliteration) headless and dumps per-tick state. */
#include <stdio.h>
#include <genesis.h>
volatile u32 vtimer;
u32 hsp_seed=1;
u8 shotMode=0, dirMode4=0, debugMode=0, debugStage=1, scrollMode=0;
void AUD_init(void){} void AUD_playSE(s16 a,s16 b){} void AUD_playMusic(u16 m){} void AUD_stopMusic(void){}
void AUD_setMusicVolume(s16 v){} void AUD_stopAll(void){} void AUD_pause(bool p){}
u16 PAD_read(void){return 0;} void PAD_init(void){}
void showArea1Card(void){} void showArea2Card(void){} void showArea3Card(void){} void showArea4Card(void){}
void showArea5Card(void){} void showArea6Card(void){} void showAreaEarthCard(void){}
bool runMegaQRRecord(u32 p,u32 s){return 0;} s16 runPauseMenu(u8 s,bool i){return 0;}
void FRONTEND_prepareEndingFont(void){} void FRONTEND_endingPrompt(bool v){} void FRONTEND_requestAttract(void){}
#include "game.c"
int main(int argc,char**argv){
    int st=argc>1?atoi(argv[1]):1, ticks=argc>2?atoi(argv[2]):6000, inv=argc>3?atoi(argv[3]):1, inmode=argc>4?atoi(argv[4]):0;
    s16 i; static const s16 sx[21] = {472,152,328,224,544,188,176,400,288,128,504,240,352,176,480,64,288,416,152,288,472};
    stage=st; score=0; lives=start_lives; next_extend=20000; deaths=0; cheat_invincible=inv;
    memset(stone_got,0,sizeof(stone_got)); for(i=0;i<21;i++) star_x[i]=sx[i];
    es_clear(); player_init(); stage_init();
    for(int t=0;t<ticks;t++){
        if(inmode==0){ stick=16; dirbtn=0; }
        else if(inmode==2){ static u16 r=12345; if((t&7)==0) r=r*25173+13849; stick=(r>>8)&31; dirbtn=((r>>3)&63)==0; }
        else { /* deterministic test input, mirrored by src/v4/logic_test.asm */
            static const u8 pat[16]={0,4,6,2,3,1,9,8,12,4,0,5,10,8,2,0};
            stick = pat[(t>>5)&15] | (((t&4)==0)?16:0);
            dirbtn = ((t&255)==100)?1:0;
        }
        game_tick();
        if(getenv("POKEDUMP")){ static FILE*pf=0; if(!pf)pf=fopen(getenv("POKEDUMP"),"a"); for(int k=0;k<npoke;k++) fprintf(pf,"%d %d\n",pokeq[k].row,pokeq[k].id); fflush(pf); }
        if(getenv("POKES")){ static unsigned char seen[600][22]; static int nu=0; for(int k=0;k<npoke;k++){ if(!seen[pokeq[k].col][pokeq[k].row]){seen[pokeq[k].col][pokeq[k].row]=1;nu++;} } if(npoke) fprintf(stderr,"P %d %d %d\n",t,nu,npoke); }
        apply_pokes();
        printf("T %d g %d %d %d %d %d %d %d %d %d %d %d %d %d %d %ld",t,scroll_col,scroll_sub,pl_x,pl_y,pl_state,shot_dir,shot_cool,boss_mode,boss_timer,boss_death_t,script_pos,anim8,script_tick4,intro_t,(long)score);
        for(i=0;i<40;i++) if(en_state[i]) printf(" E%d:%d:%d:%d:%d:%d",i,en_state[i],en_type[i],en_hp[i],en_param[i],en_score[i]);
        for(i=0;i<ES_MAX;i++) if(es[i].active) printf(" S%d:%08x:%08x:%08x:%08x:%d:%d:%d:%d",i,(unsigned)es[i].x,(unsigned)es[i].y,(unsigned)es[i].vx,(unsigned)es[i].vy,es[i].chr,es[i].type,es[i].flag,es[i].anim);
        printf("\n");
        if(getenv("MAPT") && atoi(getenv("MAPT"))==t){ int c,r; for(r=0;r<22;r++){printf("M%02d",r);for(c=0;c<34;c++)printf(" %d",map_id(scroll_col+c,r));printf("\n");} }
        if(stage_clear>0){printf("CLEAR %d\n",t);break;}
        if(pl_state>=1070){printf("GAMEOVER %d\n",t);break;}
    }
    if(getenv("SEEN")){ for(int k=0;k<600;k++) if(dbg_seen_types[k]) fprintf(stderr,"%d ",k); fprintf(stderr,"\n"); }
    return 0;
}
