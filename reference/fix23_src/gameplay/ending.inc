/* Original ending labels 678..694. Independent source resources; no binary edits. */
static volatile s16 dbg_ending_phase;
static volatile s32 dbg_ending_bonus[3];
static void ending_wait(u32 base,u32 tick,u16 ms){
 u32 deadline=(tick*ms*(SYS_isPAL()?50:60)+999)/1000;
 while(vtimer-base<deadline)SYS_doVBlankProcess();
}
static void ending_digits(s32 v,s16 row){
 s16 i; if(v>999999)v=999999;
 for(i=5;i>=0;i--){u16 d=v%10;v/=10;VDP_setTileMapXY(BG_A,TILE_ATTR_FULL(PAL0,TRUE,FALSE,FALSE,VR_HUD+HUD_DIGIT0+d),17+i,row);}
}
static void ending_gfx(void){
 es_clear();ncopy=0;timeover_vis=FALSE;
 VDP_setScrollingMode(HSCROLL_PLANE,VSCROLL_PLANE);
 VDP_setHorizontalScroll(BG_A,0);VDP_setHorizontalScroll(BG_B,0);
 VDP_setVerticalScroll(BG_A,0);VDP_setVerticalScroll(BG_B,0);
 VDP_clearPlane(BG_A,TRUE);VDP_clearPlane(BG_B,TRUE);
 PAL_setPalette(PAL0,msx_palette,CPU);
 VDP_loadTileData(hud_tile_data,VR_HUD,HUD_TILE_COUNT,DMA);
 VDP_loadTileData(spr7_tile_data,VR_SPR,SPR7_TILE_COUNT,DMA);
 spr_pc=spr7_pieces;spr_index=spr7_index;spr_gfx=spr7_gfx;
 draw_hud_static();hud_force=TRUE;hud_draw();SYS_doVBlankProcess();
}
static void ending_run(void){
 s16 t,i,phase=0,pt=0,x=160,y=264;u32 base,ending_tick;bool all=TRUE;
 AUD_stopAll();black_screen(SYS_isPAL()?26:31);ending_gfx();
 dbg_ending_phase=1;
 dbg_ending_bonus[0]=100000;dbg_ending_bonus[1]=deaths==0?150000:0;
 for(i=0;i<30;i++)if(!stone_got[i])all=FALSE;
 dbg_ending_bonus[2]=all?200000:0;
 base=vtimer;t=0;
 {
  s16 after=0,part=0;
  while(after<96){
   ncopy=0;add_copy(2108,200,112);add_copy(2109,216,208);add_copy(2110,120,304);
   for(i=0;i<3;i++)ending_digits(dbg_ending_bonus[i],8+6*i);
   t++;
   if(t>48){
    if(dbg_ending_bonus[0]>0){dbg_ending_bonus[0]-=1000;score+=1000;}
    else if(dbg_ending_bonus[1]>0){dbg_ending_bonus[1]-=1000;score+=1000;}
    else if(dbg_ending_bonus[2]>0){dbg_ending_bonus[2]-=1000;score+=1000;}
    else after++;
    if(!after && !(part&1))se(5);
   }
   if(!part){s16 n=es_new(10);es_set(n,320,240,464);es_adir(n,random()%64,400);}
   part=(part+1)%4;hud093();hud_draw();es_draw();render_sprites();ending_wait(base,t,30);
  }
 }
 black_screen(SYS_isPAL()?13:16);ending_gfx();dbg_ending_phase=2;base=vtimer;
 for(t=0;t<200;t++){
  ncopy=0;add_copy((t%24)<=21?2111:2112,304,144);
  if(phase==0){es_set(1,x,y,0);x+=2;if(x>=264){phase++;pt=0;}}
  else if(phase==1){es_set(1,x,y,pt<4?466:pt<8?467:468);if(++pt>=16){phase++;pt=0;}}
  else if(phase==2){
   if(!pt)se(18);x+=pt<4?8:pt<8?6:pt<12?4:2;y-=2;
   es_set(1,x,y,pt<4?469:pt<8?470:pt<12?471:472);
   if(++pt>=24){phase++;pt=0;es_kill(1);}
  }else{
   static const s16 times[6]={12,20,24,40,50,64},xs[6]={366,380,394,356,386,368},ys[6]={216,204,220,232,186,180};
   for(i=0;i<6;i++)if(pt==times[i])es_set(i+2,xs[i],ys[i],620);pt++;
  }
  if(t==0){
   static const s16 xs[9]={160,280,180,478,264,168,280,400,460},ys[9]={136,154,220,200,234,310,322,310,338};
   for(i=0;i<9;i++)es_set(10+i*2,xs[i],ys[i],464);se(17);
  }else if(t==1){
   static const s16 xs[8]={200,450,240,210,310,219,340,440},ys[8]={170,138,200,270,260,342,290,278};
   for(i=0;i<8;i++)es_set(11+i*2,xs[i],ys[i],464);
  }
  es_draw();render_sprites();ending_wait(base,t+1,40);
 }
 black_screen(SYS_isPAL()?13:16);dbg_ending_phase=3;showAreaEarthCard();
 ending_gfx();dbg_ending_phase=4;base=vtimer;
 /* Original grey frame and indexed Earth/lettering, original font for START. */
 PAL_setColor(63,RGB24_TO_VDPCOLOR(0xAAAAAA));
 {
  u32 grey[8]={0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF,0xFFFFFFFF};
  VDP_loadTileData(grey,16,1,CPU);VDP_fillTileMapRect(BG_A,TILE_ATTR_FULL(PAL3,FALSE,FALSE,FALSE,16),10,7,20,14);
  FRONTEND_prepareEndingFont();
 }
 while(PAD_read()&(BUTTON_A|BUTTON_B|BUTTON_C|BUTTON_START))SYS_doVBlankProcess();
 for(ending_tick=0;;ending_tick++){
  ncopy=0;add_copy(2114,176,256);add_copy(2113,192,184);hud093();hud_draw();render_sprites();FRONTEND_endingPrompt((ending_tick%32)<16);
  ending_wait(base,ending_tick+1,30);
  if(PAD_read()&(BUTTON_A|BUTTON_B|BUTTON_C|BUTTON_START))break;
 }
 AUD_stopAll();black_screen(SYS_isPAL()?7:8);dbg_ending_phase=5;FRONTEND_requestAttract();
 while(PAD_read()&(BUTTON_A|BUTTON_B|BUTTON_C|BUTTON_START))SYS_doVBlankProcess();
}
