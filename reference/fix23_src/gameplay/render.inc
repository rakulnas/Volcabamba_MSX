/* ================================================================== rendering */
static u16 sat_count;

static void put_gfx(u16 gfx, s16 sx, s16 sy, bool prio)
{
    const ChrGfx* g;
    u16 p,base=VR_SPR;
    const SprPiece* pieces=spr_pc;
    u16 gi = spr_index[gfx];
    if(stage==5 && (gfx==180 || gfx==429)){
        if(stage5_sentinel_loaded!=gfx){
            VDP_loadTileData(gfx==180?spr8_tile_data:spr9_tile_data,VR_SENTINEL,SPR8_TILE_COUNT,CPU);
            stage5_sentinel_loaded=gfx;
        }
        base=VR_SENTINEL;pieces=gfx==180?spr8_pieces:spr9_pieces;
        g=gfx==180?spr8_gfx:spr9_gfx;
    }else
    if (gi == 0xFFFF)
    {
        dbg_missing_chr = gfx;
        return;
    }
    else g = &spr_gfx[gi];
    for (p = 0; p < g->count; p++)
    {
        const SprPiece* pc = &pieces[g->first + p];
        s16 x = sx + pc->dx, y = sy + pc->dy;
        u16 w = ((pc->size >> 2) + 1) * 8, h = ((pc->size & 3) + 1) * 8;
        if (sat_count >= 80) return;
        if (x <= -(s16)w || x >= 320 || y <= -(s16)h || y >= 224) continue;
        VDP_setSpriteFull(sat_count, x, y, pc->size,
                          TILE_ATTR_FULL(PAL0, prio, FALSE, FALSE, base + pc->tile), sat_count + 1);
        sat_count++;
    }
}

/* sub-column offset of the terrain in native px (scroll_speed 8 in F1; 8/6/4/2 in F2) */
static s16 smooth_px(void) { return (reverse_scroll?-1:1)*(scroll_sub * 8) / scroll_speed; }

/* optional smooth-scroll presentation: objects the original anchors to the
   terrain (x -= 16 when scroll_sub == 0) are drawn with the same sub-column
   offset as the terrain.  Logic is untouched. */
static bool anchored_sprite(s16 n)
{
    s16 t;
    if (n == 30) return TRUE;
    if (n < 100 || n >= 140) return FALSE;
    t = en_type[n - 100];
    if (en_state[n - 100] > 999)
        return (t == 99 || (t >= 101 && t <= 103) || t == 106 || t == 107 || t == 125 || t == 64 || t == 112 || t == 202);
    if(stage>=5 && (t==66 || t==68 || t==126 || t==209 || t==210 || t==212 || t==214))return TRUE;
    switch (t)
    {
    case 9: case 64: case 79: case 99: case 101: case 102: case 103: case 106: case 107: case 112: case 125:
    case 199: case 200: case 201: case 202: case 303: return TRUE;
    case 114:case 116:case 117:case 203:case 204:return TRUE;
    case 17: case 18: return en_state[n - 100] < 2;
    case 300: case 301: return en_param[n - 100] == 653;
    default: return FALSE;
    }
}

static void render_sprites(void)
{
    s16 i;
    sat_count = 0;
    if(stage==5){
        u16 forms=0;
        for(i=0;i<ES_MAX;i++)if(es[i].active){if(es[i].chr==180)forms|=1;else if(es[i].chr==429)forms|=2;}
        if(forms==3)dbg_sentinel_bank_conflict++;
    }
    /* HSPDX draws sprites 0..511 in ascending order: higher numbers on top.
       VDP: first entry in the link list is on top -> walk descending. */
    for (i = ES_MAX - 1; i >= 0; i--)
    {
        const EsSprite* s = &es[i];
        s16 x, y;
        if (!s->active) continue;
        if (s->chr == 1000 || s->chr == 1001) continue;
        if (i >= 300 && i <= 305) continue;           /* player shots are invisible chr 10-13 */
        x = (s16)(s->x >> 16); y = (s16)(s->y >> 16);
        x >>= 1;
        if (scrollMode && scroll_sub && anchored_sprite(i)) x -= smooth_px();
        /* Original label_118 keeps death frames 20..22 on player sprite 50;
           es_draw follows map copies (labels_072/075). Preserve the visible
           death effect over terrain without changing normal sprite layering. */
        put_gfx(s->chr, x, (y >> 1) - 8,
                i == 50 && pl_state >= 1000 && s->chr >= 20 && s->chr <= 22);
    }
    /* es_copy graphics drawn before es_draw -> under all sprites */
    for (i = 0; i < ncopy; i++)
        put_gfx(copyl[i].gfx, copyl[i].x >> 1, (copyl[i].y >> 1) - 8, FALSE);
    (void)copy_hint_tick;
    if (timeover_vis) put_gfx(2101, 32 + 92, 24 + 56, TRUE);
    if (sat_count == 0) { VDP_setSpriteFull(0, -32, -32, SPRITE_SIZE(1, 1), 0, 0); sat_count = 1; }
    else VDP_setSpriteLink(sat_count - 1, 0);
    VDP_updateSprites(sat_count, DMA_QUEUE);
}

/* ---- plane A: map / frame / HUD (high priority frame) */
#define BLACK_HI TILE_ATTR_FULL(PAL0, TRUE, FALSE, FALSE, VR_HUD + HUD_BLACK)

static u16 map_attr_word(s16 col, s16 row)
{
    u16 id = map_id(col, row);
    if (id == 0) return 0;
    u16 drawn=id;
    if(stage==3 && id>=830){static const u8 shift[4]={0,3,6,3};drawn+=shift[map_anim16/4];}
    if(stage==4 && id>=850 && (map_anim8>=4 || boss_mode>=2))drawn+=10;
    return TILE_ATTR_FULL(PAL0, attr_tab[id]>=3, FALSE, FALSE, VR_STAGE + tile_lut[drawn]);
}

static u16 colbuf[22];
/* vcol = virtual plane column (map column + loop_off) */
static void draw_map_column(s16 vcol, bool real)
{
    s16 r;
    for (r = 0; r < 22; r++) colbuf[r] = real ? map_attr_word(vcol - loop_off, r) : BLACK_HI;
    VDP_setTileMapDataColumn(BG_A, colbuf, vcol & 63, PF_ROW, 22, 1, CPU);
}

static void draw_all_columns(void)
{
    s16 c;
    for (c = 0; c < 64; c++)
    {
        s16 r;
        for (r = 0; r < 22; r++) colbuf[r] = BLACK_HI;
        VDP_setTileMapDataColumn(BG_A, colbuf, c, PF_ROW, 22, 1, CPU);
    }
    for (c = scroll_col; c < scroll_col + 32 + (scrollMode ? 1 : 0); c++) draw_map_column(c + loop_off, TRUE);
    cam_col_drawn = scroll_col + loop_off;
}

static s16 loop_off_drawn;
static void update_map_columns(void)
{
    s16 v = scroll_col + loop_off;
    if (loop_off != loop_off_drawn)
    {
        /* F2 loop jump 820 -> 788: the plane keeps moving on the virtual column; the visible
           columns are rewritten with the real map content (cols 789..819 equal 821..851) */
        s16 c;
        loop_off_drawn = loop_off;
        while (cam_col_drawn < v)
        {
            draw_map_column(cam_col_drawn, FALSE);
            cam_col_drawn++;
        }
        for (c = v; c < v + 32 + (scrollMode ? 1 : 0); c++) draw_map_column(c, TRUE);
        return;
    }
    while(cam_col_drawn>v){
        cam_col_drawn--;
        draw_map_column(cam_col_drawn,TRUE);
        draw_map_column(cam_col_drawn+32+(scrollMode?1:0),FALSE);
    }
    while (cam_col_drawn < v)
    {
        draw_map_column(cam_col_drawn, FALSE);                         /* leaves playfield on the left */
        draw_map_column(cam_col_drawn + 32 + (scrollMode ? 1 : 0), TRUE);   /* enters on the right */
        cam_col_drawn++;
    }
}

static void apply_pokes(void)
{
    u8 i;
    for (i = 0; i < npoke; i++)
    {
        Poke* p = &pokeq[i];
        if (p->col >= ram_col0 && p->col < ram_col1) mapram[p->col - ram_col0][p->row] = p->id;
        if (p->col >= scroll_col && p->col < scroll_col + 32 + (scrollMode ? 1 : 0))
            VDP_setTileMapXY(BG_A, map_attr_word(p->col, p->row), (p->col + loop_off) & 63, PF_ROW + p->row);
    }
    npoke = 0;
}

#include "hud.inc"

/* ---- plane B: stars + nodriza */
static bool in_hull_cell(s16 cx, s16 cy)
{
    if (hull_shown_x < 0) return FALSE;
    return cx >= 0 && cx < hull_shown_w && cy >= 0 && cy < hull_shown_h;
}

static void draw_hull(void)
{
    s16 tx0, ty0, w, h, r;
    const u16* mp;
    if (!hull_req)
    {
        if (hull_shown_x >= 0)
        {
            VDP_clearTileMapRect(BG_B, PF_COL, PF_ROW, hull_shown_w, hull_shown_h);
            hull_shown_x = -1;
        }
        return;
    }
    /* px640 origin -> tile (image starts 8 px640 down, see generator) */
    tx0 = hull_x0 / 16;
    ty0 = (hull_y0 - 8) / 16;
    w = (hull_w + 15) / 16; if (w > 32) w = 32; if (w > 34 - tx0) w = 34 - tx0;
    h = (hull_h + 15) / 16; if (h > 17 - ty0) h = 17 - ty0; if (h > 22) h = 22;
    if (hull_shown_x == hull_x0 && hull_shown_y == hull_y0 && hull_shown_v == hull_v) return;
    if (hull_shown_x >= 0) VDP_clearTileMapRect(BG_B, PF_COL, PF_ROW, hull_shown_w, hull_shown_h);
    mp = (hull_v == 0) ? mother_map0 : (hull_v == 1) ? mother_map1 : (hull_v == 2) ? mother_map2 : (hull_v == 3) ? mother_map3 : mother_map4;
    for (r = 0; r < h; r++)
        VDP_setTileMapDataRowEx(BG_B, mp + (ty0 + r) * 34 + tx0, TILE_ATTR_FULL(PAL0, hull_prio, FALSE, FALSE, VR_MOTHER), PF_ROW + r, PF_COL, w, CPU);
    hull_shown_x = hull_x0; hull_shown_y = hull_y0; hull_shown_w = w; hull_shown_h = h; hull_shown_v = hull_v;
}

static void draw_stars(void)
{
    s16 i;
    for (i = 0; i < 18; i++)
    {
        s16 x = star_x[i], cx, cy = i, px;
        if ((anim8 & 1) == 0) { x += 256; if (x >= 576) x -= 512; }
        px = (x - 64) >> 1;
        cx = px >> 3;
        if (star_cell_x[i] >= 0 && !in_hull_cell(star_cell_x[i], cy))
            VDP_setTileMapXY(BG_B, 0, PF_COL + star_cell_x[i], PF_ROW + cy);
        star_cell_x[i] = -1;
        if (px < 0 || px > 255) continue;
        if (in_hull_cell(cx, cy)) continue;
        {
            s16 col = (star_col[i] == 7) ? 0 : (star_col[i] == 8) ? 1 : 2;
            VDP_setTileMapXY(BG_B, TILE_ATTR_FULL(PAL0, FALSE, FALSE, FALSE, VR_HUD + STAR_TILES + col * 8 + (px & 7)), PF_COL + cx, PF_ROW + cy);
            star_cell_x[i] = cx;
        }
    }
}

static s16 hscrollA[28];
static void update_scroll(void)
{
    s16 r, cam = scroll_col * 8, h;
    cam += loop_off * 8;                 /* plane A columns are drawn on a monotonic "virtual" column */
    if (scrollMode) cam += smooth_px();  /* optional smooth mode: terrain follows sub-column */
    h = 32 - cam;
    for (r = 0; r < 28; r++) hscrollA[r] = (r >= PF_ROW && r < PF_ROW + 22) ? h : 0;
    VDP_setHorizontalScrollTile(BG_A, 0, hscrollA, 28, DMA_QUEUE);
}

static s16 background_row_drawn=-1000;
static void draw_vertical_background(void){
 s16 r,c,off=background_offset/8;
 if(stage==6 && stage56_boss_count==1 && stage6_timer>=18){
  VDP_setVerticalScroll(BG_B,0);
  if(background_row_drawn!=-999){VDP_clearPlane(BG_B,TRUE);background_row_drawn=-999;}
  if(stage6_timer>64)for(r=0;r<21;r++){
   s16 x=star_x[r];if(!(map_anim8&1)){x+=256;if(x>=576)x-=512;}
   if(star_cell_x[r]>=0)VDP_setTileMapXY(BG_B,0,PF_COL+star_cell_x[r],PF_ROW+r);
   x=(x-64)/2;c=x/8;star_cell_x[r]=c;
   VDP_setTileMapXY(BG_B,TILE_ATTR_FULL(PAL0,FALSE,FALSE,FALSE,VR_HUD+STAR_TILES+(star_col[r]==7?0:star_col[r]==8?8:16)+(x&7)),PF_COL+c,PF_ROW+r);
  }
  return;
 }
 if(background_row_drawn!=off){
  for(r=PF_ROW-1;r<PF_ROW+23;r++){
   s16 src=(r-PF_ROW-off+44)%22;
   VDP_setTileMapDataRowEx(BG_B,background_map+src*32,TILE_ATTR_FULL(PAL0,FALSE,FALSE,FALSE,VR_BACKGROUND),r,PF_COL,32,CPU);
  }
  background_row_drawn=off;
 }
 VDP_setVerticalScroll(BG_B,-(background_offset%8));
}
static void render_all(void)
{
    apply_pokes();
    update_map_columns();
    update_scroll();
    if (stage == 1) { draw_hull(); draw_stars(); }
    if(stage==3 && (map_anim16%4)==0){
        s16 c,r;
        for(c=scroll_col;c<scroll_col+33;c++)for(r=0;r<22;r++)
            if(map_id(c,r)>=830)VDP_setTileMapXY(BG_A,map_attr_word(c,r),(c+loop_off)&63,PF_ROW+r);
    }
    if(stage==4 && ((map_anim8%4)==0 || boss_mode>=2)){
        s16 c,r;
        for(c=scroll_col;c<scroll_col+33;c++)for(r=0;r<22;r++)
            if(map_id(c,r)>=850)VDP_setTileMapXY(BG_A,map_attr_word(c,r),(c+loop_off)&63,PF_ROW+r);
    }
    if(stage>=5)draw_vertical_background();
    hud_draw();
    render_sprites();
}

static void gfx_init(void)
{
    s16 i;
    VDP_setScreenWidth320();
    VDP_setPlaneSize(64, 32, TRUE);
    VDP_setScrollingMode(HSCROLL_TILE, VSCROLL_PLANE);
    VDP_setWindowHPos(FALSE, 0); VDP_setWindowVPos(FALSE, 0);
    VDP_setBackgroundColor(0);
    PAL_setPalette(PAL0, msx_palette, CPU);
    VDP_setVerticalScroll(BG_A, 0); VDP_setVerticalScroll(BG_B, 0);
    VDP_setHorizontalScroll(BG_B, 0);
    VDP_clearPlane(BG_A, TRUE);
    VDP_clearPlane(BG_B, TRUE);
    if (stage == 1) VDP_loadTileData(stage1_tile_data, VR_STAGE, STAGE1_TILE_COUNT, DMA);
    else if(stage==2) VDP_loadTileData(stage2_tile_data, VR_STAGE, STAGE2_TILE_COUNT, DMA);
    else if(stage==3) VDP_loadTileData(stage3_tile_data, VR_STAGE, STAGE3_TILE_COUNT, DMA);
    else if(stage==4)VDP_loadTileData(stage4_tile_data,VR_STAGE,STAGE4_TILE_COUNT,DMA);
    else if(stage==5)VDP_loadTileData(stage5_tile_data,VR_STAGE,STAGE5_TILE_COUNT,DMA);
    else VDP_loadTileData(stage6_tile_data,VR_STAGE,STAGE6_TILE_COUNT,DMA);
    VDP_loadTileData(hud_tile_data, VR_HUD, HUD_TILE_COUNT, DMA);
    if(stage==1) VDP_loadTileData(mother_tile_data, VR_MOTHER, MOTHER_TILE_COUNT, DMA);
    if (stage == 1) VDP_loadTileData(spr1_tile_data, VR_SPR, SPR1_TILE_COUNT, DMA);
    else if(stage==2) VDP_loadTileData(spr2_tile_data, VR_SPR, SPR2_TILE_COUNT, DMA);
    else if(stage==3) VDP_loadTileData(spr3_tile_data, VR_SPR, SPR3_TILE_COUNT, DMA);
    else if(stage==4)VDP_loadTileData(spr4_tile_data,VR_SPR,SPR4_TILE_COUNT,DMA);
    else if(stage==5)VDP_loadTileData(spr5_tile_data,VR_SPR,SPR5_TILE_COUNT,DMA);
    else VDP_loadTileData(spr6_tile_data,VR_SPR,SPR6_TILE_COUNT,DMA);
    if(stage==5){VDP_loadTileData(spr8_tile_data,VR_SENTINEL,SPR8_TILE_COUNT,DMA);stage5_sentinel_loaded=180;}
    if(stage>=5)VDP_loadTileData(background_tile_data,VR_BACKGROUND,BACKGROUND_TILE_COUNT,DMA);
    for (i = 0; i < 21; i++) star_cell_x[i] = -1;
    hull_shown_x = -1;
    loop_off_drawn = loop_off;
    background_row_drawn=-1000;
    hud_force = TRUE;
    draw_hud_static();
}

