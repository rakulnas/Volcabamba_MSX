static void draw_hud_static(void)
{
    s16 x, y;
    for (y = 0; y < 28; y++)
    {
        if (y >= PF_ROW && y < PF_ROW + 22) continue;
        for (x = 0; x < 64; x++) VDP_setTileMapXY(BG_A, BLACK_HI, x, y);
    }
    for (x = 0; x < HUD_TEMPLATE_W; x++)
        VDP_setTileMapXY(BG_A, TILE_ATTR_FULL(PAL0, TRUE, FALSE, FALSE, VR_HUD + HUD_TEMPLATE + x), PF_COL + x, 2);
}

static void hud_digits(s32 v, s16 n, s16 col)
{
    s16 i;
    for (i = n - 1; i >= 0; i--)
    {
        u16 d = (u16)(v % 10); v /= 10;
        VDP_setTileMapXY(BG_A, TILE_ATTR_FULL(PAL0, TRUE, FALSE, FALSE, VR_HUD + HUD_DIGIT0 + d), col + i, 2);
    }
}

static void hud093(void)   /* label_093 (logic part: extends) */
{
    if (score >= next_extend) { lives++; next_extend += 50000; se(22); }
    if (score > hiscore) hiscore = score;
}

static s32 hud_hi_c = -1, hud_sc_c = -1, hud_lv_c = -1; static u8 hud_st_c[30]; static bool hud_force;
static void hud_draw(void)
{
    s16 i;
    s32 v;
    v = hiscore > 9999999 ? 9999999 : hiscore;
    if (hud_force || v != hud_hi_c) { hud_digits(v, 7, PF_COL + 3); hud_hi_c = v; }
    v = score > 9999999 ? 9999999 : score;
    if (hud_force || v != hud_sc_c) { hud_digits(v, 7, PF_COL + 19); hud_sc_c = v; }
    v = lives - 1; if (v > 99) v = 99; else if (v < 0) v = 0;
    if (hud_force || v != hud_lv_c) { hud_digits(v, 2, PF_COL + 30); hud_lv_c = v; }
    for (i = 0; i < 30; i++) if (hud_force || hud_st_c[i] != (stone_got[i]+(stones_glow?2:0)))
    {
        VDP_setTileMapXY(BG_A, TILE_ATTR_FULL(PAL0, TRUE, FALSE, FALSE, VR_HUD + (stone_got[i] ? (stones_glow?HUD_STONE_GLOW:HUD_STONE_GOT) : HUD_STONE_EMPTY)), PF_COL + 1 + i, 25);
        hud_st_c[i] = stone_got[i]+(stones_glow?2:0);
    }
    hud_force = FALSE;
}

