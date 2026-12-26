/* Minimal emulation of the HSPDX sprite engine semantics used by the original
   Volcabamba code (es_set / es_adir / es_aim / es_type / es_check / es_new /
   es_find / es_kill / es_flag / es_gravity / es_draw).
   All coordinates are original px640 units, positions are 16.16 fixed point. */
#ifndef HSPDX_H
#define HSPDX_H
#include <genesis.h>

#define ES_MAX 320

typedef struct {
    s32 x, y;       /* 16.16 */
    s32 vx, vy;     /* 16.16 per tick */
    s32 gy;         /* gravity 16.16 per tick^2 */
    u16 chr;
    u16 flag;       /* countdown flags (0x8000 blink+countdown, 0x0400 countdown) */
    u16 type;
    u8  anim;
    u8  active;
    u8  pad;
} EsSprite;

extern EsSprite es[ES_MAX];

void es_init(void);
void es_clear(void);
void es_set(s16 n, s16 x, s16 y, u16 chr);
void es_kill(s16 n);
void es_type(s16 n, u16 t);
void es_adir(s16 n, s16 dir, s16 vel);
void es_aim(s16 n, s16 tx, s16 ty, s16 vel);
void es_flag(s16 n, u16 f);
void es_gravity(s16 n, s16 gx, s16 gy);
s16  es_new(s16 start);
s16  es_find(u16 typeMask, s16 start);
s16  es_check(s16 n, u16 typeMask);
void es_draw(void);
static inline s16 es_getx(s16 n) { return (s16)(es[n].x >> 16); }
static inline s16 es_gety(s16 n) { return (s16)(es[n].y >> 16); }

#endif
