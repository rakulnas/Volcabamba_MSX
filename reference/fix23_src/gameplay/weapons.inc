static void fire109(void)
{
    s16 i, sx, sy;
    bool any = FALSE, done;
    sx = (pl_x + 4) / 16 * 16;
    sy = (pl_y + 4) / 16 * 16;
    done = FALSE;
    for (i = 0; i < 3 && !done; i++) if (!shot_on[0][i])        /* label_110 */
    {
        s16 n = 300 + i;
        shot_on[0][i] = 1;
        if (shot_dir == 0) { es_set(n, sx, sy - 40, 10); es_adir(n, 32, 3200); }
        if (shot_dir == 1) { es_set(n, sx + 24, sy - 24, 11); es_adir(n, 24, 3200); }
        if (shot_dir == 2) { es_set(n, sx + 40, sy, 12); es_adir(n, 16, 3200); }
        if (shot_dir == 3) { es_set(n, sx + 24, sy + 24, 13); es_adir(n, 8, 3200); }
        done = TRUE; any = TRUE;
    }
    done = FALSE;
    for (i = 0; i < 3 && !done; i++) if (!shot_on[1][i])        /* label_111 */
    {
        s16 n = 303 + i;
        shot_on[1][i] = 1;
        if (shot_dir == 0) { es_set(n, sx, sy + 40, 10); es_adir(n, 0, 3200); }
        if (shot_dir == 1) { es_set(n, sx - 24, sy + 24, 11); es_adir(n, 56, 3200); }
        if (shot_dir == 2) { es_set(n, sx - 40, sy, 12); es_adir(n, 48, 3200); }
        if (shot_dir == 3) { es_set(n, sx - 24, sy - 24, 13); es_adir(n, 40, 3200); }
        done = TRUE; any = TRUE;
    }
    if (any) { shot_cool = 3; se_once(1); }
}

static bool shot_tile115(s16 px, s16 py)
{
    s16 c = px / 16, r = py / 16;
    u8 a;
    if (c > 31) c = 31; else if (c < 0) c = 0;
    if (r > 21) r = 21; else if (r < 0) r = 0;
    a = attr_tab[map_id(scroll_col + c, r)];
    return (a == 1 || a == 4 || (stage==5 && a==3));
}

static void shot113(s16 side, s16 i)
{
    s16 n = (side ? 303 : 300) + i;
    s16 x = es_getx(n), y = es_gety(n), c = es[n].chr, o = c - 10, fr;
    bool blocked = FALSE;
    s16 e, slot;
    if (x < 33 || x > 575 || y < 33 || y > 415) { es_kill(n); shot_on[side][i] = 0; return; }
    fr = (anim8 & 1) ? 1 : 0;
    if (side == 0)
    {
        if (o == 0) y += 8;
        if (o == 1) { x -= 8; y += 8; }
        if (o == 2) x -= 8;
        if (o == 3) { x -= 8; y -= 8; }
    }
    else
    {
        if (o == 0) y -= 8;
        if (o == 1) { x += 8; y -= 8; }
        if (o == 2) x += 8;
        if (o == 3) { x += 8; y += 8; }
    }
    add_copy(2000 + o * 4 + fr * 2 + side, x, y);
    x -= 64; y -= 64;
    if (o == 0)
    {
        blocked |= shot_tile115(x + 16, y - 16); blocked |= shot_tile115(x + 16, y + 8); blocked |= shot_tile115(x + 16, y + 32);
    }
    else if (o == 1)
    {
        blocked |= shot_tile115(x + 32, y - 16); blocked |= shot_tile115(x + 8, y + 8); blocked |= shot_tile115(x - 16, y + 32);
    }
    else if (o == 2)
    {
        blocked |= shot_tile115(x - 16, y + 8); blocked |= shot_tile115(x + 8, y + 8); blocked |= shot_tile115(x + 32, y + 8);
        blocked |= shot_tile115(x - 16, y + 24); blocked |= shot_tile115(x + 8, y + 24); blocked |= shot_tile115(x + 32, y + 24);
    }
    else
    {
        blocked |= shot_tile115(x + 32, y + 32); blocked |= shot_tile115(x + 8, y + 8); blocked |= shot_tile115(x - 16, y - 16);
    }
    e = es_check(n, 32 + 8);
    if (e < 0) goto l114;
    {
        s16 ex = es_getx(e);
        if (ex >= 576 || ex < 64) goto l114;
    }
    slot = e - 100;
    if((en_type[slot]==203 || en_type[slot]==204) && o!=0){es_kill(n);shot_on[side][i]=0;return;}
    if (en_hp[slot] == 9999)      /* label_117 */
    {
        es_kill(n); shot_on[side][i] = 0;
        if (en_type[slot] == 117) return;
        score += 5;
        se(5);
        return;
    }
    if (en_state[slot] > 999) goto l114;
    en_hp[slot] -= 10;
    if (en_hp[slot] < 1) { enemy_kill364(slot); en_state[slot] = 1000; score += en_score[slot]; }   /* label_116 */
    if (en_hp[slot] > 0) se(9);
    es_kill(n); shot_on[side][i] = 0;
    return;
l114:
    if (blocked) { es_kill(n); shot_on[side][i] = 0; }
}

