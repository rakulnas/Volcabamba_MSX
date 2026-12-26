#include <genesis.h>
#include "hspdx.h"
#include "gen/gen_assets.h"

EsSprite es[ES_MAX];

/* sin(2*pi*d/64) * 65536, HSPDX direction: 0 = down, 16 = right, 32 = up, 48 = left */
static const s32 sin64[64] = {
    0, 6424, 12785, 19024, 25080, 30893, 36410, 41576, 46341, 50660, 54491, 57798, 60547, 62714, 64277, 65220,
    65536, 65220, 64277, 62714, 60547, 57798, 54491, 50660, 46341, 41576, 36410, 30893, 25080, 19024, 12785, 6424,
    0, -6424, -12785, -19024, -25080, -30893, -36410, -41576, -46341, -50660, -54491, -57798, -60547, -62714, -64277, -65220,
    -65536, -65220, -64277, -62714, -60547, -57798, -54491, -50660, -46341, -41576, -36410, -30893, -25080, -19024, -12785, -6424
};

void es_init(void) { es_clear(); }

void es_clear(void)
{
    memset(es, 0, sizeof(es));
}

void es_set(s16 n, s16 x, s16 y, u16 chr)
{
    EsSprite* s = &es[n];
    if (!s->active) { s->vx = 0; s->vy = 0; s->gy = 0; s->flag = 0; }
    if (!s->active || s->chr != chr) s->anim = 0;
    s->x = ((s32)x) << 16;
    s->y = ((s32)y) << 16;
    s->chr = chr;
    s->type = 0;            /* es_set resets the collision type (routines re-apply es_type) */
    s->active = 1;
}

void es_kill(s16 n)
{
    EsSprite* s = &es[n];
    s->active = 0; s->type = 0; s->vx = 0; s->vy = 0; s->gy = 0; s->flag = 0;
}

void es_type(s16 n, u16 t) { es[n].type = t; }

void es_adir(s16 n, s16 dir, s16 vel)
{
    dir &= 63;
    es[n].vx = (sin64[dir] * vel) / 100;
    es[n].vy = (sin64[(dir + 16) & 63] * vel) / 100;
}

static u32 isqrt32(u32 v)
{
    u32 r = 0, b = 1UL << 30;
    while (b > v) b >>= 2;
    while (b) {
        if (v >= r + b) { v -= r + b; r = (r >> 1) + b; }
        else r >>= 1;
        b >>= 2;
    }
    return r;
}

void es_aim(s16 n, s16 tx, s16 ty, s16 vel)
{
    s32 dx = (s32)tx - (es[n].x >> 16);
    s32 dy = (s32)ty - (es[n].y >> 16);
    u32 d = isqrt32((u32)(dx * dx + dy * dy));
    s32 k;
    if (d == 0) { es[n].vx = 0; es[n].vy = 0; return; }
    k = ((s32)vel * 65536) / 100;           /* speed in 16.16 */
    es[n].vx = (dx * k) / (s32)d;
    es[n].vy = (dy * k) / (s32)d;
}

void es_flag(s16 n, u16 f) { es[n].flag = f; }
void es_gravity(s16 n, s16 gx, s16 gy) { (void)gx; es[n].gy = ((s32)gy) << 8; }

s16 es_new(s16 start)
{
    s16 i;
    for (i = start; i < ES_MAX; i++) if (!es[i].active) return i;
    return ES_MAX;
}

s16 es_find(u16 typeMask, s16 start)
{
    s16 i;
    for (i = start; i < ES_MAX; i++) if (es[i].active && (es[i].type & typeMask)) return i;
    return -1;
}

static void hitbox(const EsSprite* s, s16* l, s16* t, s16* r, s16* b)
{
    const ChrDef* d = &chr_def[s->chr < 2200 ? s->chr : 1000];
    *l = (s16)(s->x >> 16) + d->ox;
    *t = (s16)(s->y >> 16) + d->oy;
    *r = *l + d->hw;
    *b = *t + d->hh;
}

s16 es_check(s16 n, u16 typeMask)
{
    s16 l, t, r, b, i;
    if (!es[n].active) return -1;
    hitbox(&es[n], &l, &t, &r, &b);
    /* only bullets (0-19) and enemy slots (100-139) ever receive a collision type */
    for (i = 0; i < 140; i++)
    {
        s16 l2, t2, r2, b2;
        if (i == 20) i = 100;
        const EsSprite* o = &es[i];
        if (i == n || !o->active || !(o->type & typeMask)) continue;
        hitbox(o, &l2, &t2, &r2, &b2);
        if (l < r2 && l2 < r && t < b2 && t2 < b) return i;
    }
    return -1;
}

void es_draw(void)
{
    s16 i;
    for (i = 0; i < ES_MAX; i++)
    {
        EsSprite* s = &es[i];
        const ChrDef* d;
        s16 x, y;
        if (!s->active) continue;
        s->x += s->vx;
        s->y += s->vy;
        s->vy += s->gy;
        if (s->chr < 2200)
        {
            d = &chr_def[s->chr];
            if (d->wait)
            {
                s->anim++;
                if (s->anim >= d->wait) { s->anim = 0; s->chr = d->link; }
            }
        }
        if (s->flag & 0x8400)
        {
            u16 c = s->flag & 0x03FF;
            if (c <= 1) { es_kill(i); continue; }
            s->flag = (s->flag & 0xFC00) | (c - 1);
        }
        x = (s16)(s->x >> 16); y = (s16)(s->y >> 16);
        if (x < -96 || x > 640 || y < -96 || y > 480) es_kill(i);   /* es_area -96,-96,640,480 */
    }
}
