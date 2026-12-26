/* ================================================================== Fase 2: label_054 scroll, label_428 boss */
static void boss428(void)
{
    boss_mode = 1; boss_death_t = 0;
    spawn349(506, 576, 192, 10000, 1000, 0);
    boss_timer = 1314;
}

static void scroll054(void)
{
    scroll_speed = 8;                                   /* turbo: cols 185/186/187+ */
    if (scroll_col == 185) scroll_speed = 6;
    if (scroll_col == 186) scroll_speed = 4;
    if (scroll_col >= 187) scroll_speed = 2;
    scroll_sub++;
    if (scroll_sub >= scroll_speed) { scroll_sub = 0; scroll_col++; }
    if (scroll_sub == 0 && scroll_col == 162) music_fade = -1;
    if (scroll_col >= 820) { scroll_col = 788; loop_off += 32; }   /* endless sea loop */
    if (script_end > 0 && boss_mode == 0) boss428();
}

/* ================================================================== Fase 2 events label_586 */
static void bubbles607(void)            /* label_607 */
{
    s16 c, k, x = 0, n;
    if (scroll_sub != 4) return;
    c = scroll_col;
    if ((c % 4) != 0) return;
    k = c % 32;
    if (k == 0) x = 352;
    if (k == 4) x = 472;
    if (k == 8) x = 160;
    if (k == 12) x = 420;
    if (k == 16) x = 92;
    if (k == 20) x = 320;
    if (k == 24) x = 128;
    if (k == 28) x = 544;
    n = es_new(35);
    es_set(n, x, 416, 148);
    es_adir(n, 32, 400);
    es_type(n, 256);
}

static void bubbles608(void)            /* label_608/609: bubbles reaching the water surface */
{
    s16 from = 35;
    if (water_y <= 80) return;
    while (1)
    {
        s16 n = es_find(256, from);
        if (n < 0) return;
        if (es_gety(n) <= water_y + 8) es_kill(n);
        from = n + 1;
        if (from >= 50) return;
    }
}

static void gate_pokes(s16 col0, const u16 (*c)[5])
{
    s16 k, r;
    for (k = 0; k < 4; k++) for (r = 0; r < 5; r++) poke(col0 + k, 8 + r, c[k][r]);
}

static void gate610(void)               /* label_610: rear gate closes (cols 83..86 rows 8..12) */
{
    static const u16 st[5][4][5] = {
        {{138,0,0,0,0},{139,0,0,0,0},{0,0,0,0,148},{0,0,0,0,149}},
        {{128,138,0,0,0},{129,139,0,0,0},{0,0,0,148,158},{0,0,0,149,159}},
        {{118,128,138,0,0},{119,129,139,0,0},{0,0,148,158,168},{0,0,149,159,169}},
        {{108,118,128,138,0},{109,119,129,139,0},{0,148,158,168,178},{0,149,159,169,179}},
        {{98,108,118,128,138},{99,109,119,129,139},{148,158,168,178,188},{149,159,169,179,189}}};
    if (scroll_sub != 4) return;
    if ((scroll_col % 2) != 0) return;
    se(15);
    if (gate_close_step >= 0 && gate_close_step <= 4) gate_pokes(83, st[gate_close_step]);
    gate_close_step++;
}

static void gate613(void)               /* label_613: front gate opens (cols 165..168 rows 8..12) */
{
    static const u16 st[5][4][5] = {
        {{108,118,128,138,0},{109,119,129,139,0},{0,148,158,168,178},{0,149,159,169,179}},
        {{118,128,138,0,0},{119,129,139,0,0},{0,0,148,158,168},{0,0,149,159,169}},
        {{128,138,0,0,0},{129,139,0,0,0},{0,0,0,148,158},{0,0,0,149,159}},
        {{138,0,0,0,0},{139,0,0,0,0},{0,0,0,0,148},{0,0,0,0,149}},
        {{0,0,0,0,0},{0,0,0,0,0},{0,0,0,0,0},{0,0,0,0,0}}};
    if (scroll_sub != 4) return;
    if ((scroll_col % 2) != 0) return;
    se(15);
    if (gate_open_step >= 0 && gate_open_step <= 4) gate_pokes(165, st[gate_open_step]);
    gate_open_step++;
}

static void water611(void)              /* label_611/612: rising water surface + splash */
{
    if (anim8 == 0) se_vol(17, -400);
    add_copy(anim8 <= 3 ? 2104 : 2105, 64, water_y);
    if (pl_y >= water_y - 14 && pl_y <= water_y + 2)
        es_set(49, pl_x - 12, water_y - 12, (anim8 == 2 || anim8 == 3 || anim8 == 6 || anim8 == 7) ? 169 : 168);
    else es_kill(49);
    if (anim8 & 1) return;
    water_y += 2;
    if (water_y > 384) water_y = 384;
}

static void boss470(void)               /* label_470/471: Fase 2 boss destroyed */
{
    static const s16 bt[11] = {4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44};
    static const s16 bx[11] = {320, 128, 480, 368, 96, 416, 288, 192, 496, 128, 320};
    static const s16 by[11] = {112, 320, 80, 336, 112, 208, 272, 80, 280, 320, 112};
    s16 i;
    if (boss_death_t == 0) AUD_stopMusic();             /* label_471: dmmstop 110 */
    for (i = 0; i < 11; i++) if (boss_death_t == bt[i]) spawn349(302, bx[i], by[i], 0, 1, 0);
    if (boss_death_t == 96) stage_clear = 1;
    boss_death_t++;
}

static void events586(void)
{
    if (scroll_col >= 72 && scroll_col <= 80) gate610();
    if (scroll_col <= 126) bubbles607();
    if (scroll_col <= 130) bubbles608();
    if (scroll_col >= 92 && scroll_col <= 130) water611();
    if (scroll_col == 131) es_kill(49);
    if (scroll_col >= 150 && scroll_col <= 158) gate613();
    if (boss_mode >= 2) boss470();
}

/* label_591/592/614/615: turbo flame behind the fighter (end of label_101) */
static void flame591(void)
{
    if (stage != 2) return;
    if (scroll_col == 185 || scroll_col == 186)
    {
        if ((anim8 & 1) == 0) es_set(51, pl_x - 32, pl_y, 3);
        else es_kill(51);
    }
    if (scroll_col == 187) es_kill(51);
}

