/*
 * LIFE FORTRESS VOLCABAMBA - Mega Drive port - Fase 1 + Fase 2 + Fase 3 gameplay
 *
 * This file is a direct transliteration of the original HSP3 game logic
 * (start.ax decompiled with HSP-Decompiler, 17,209 lines, same numbering the
 * GDD cites).  Each routine keeps the original label number in its comment and
 * uses the original px640 coordinate space and tick timing (1 tick = 30 ms).
 * Rendering converts px640 -> native (/2) and draws the 256x176 playfield at
 * screen (32,24) in H40.
 */
#include <genesis.h>
#include "hspdx.h"
#include "game.h"
#include "audio.h"
#include "pad.h"
#include "gen/gen_assets.h"
extern void showArea1Card(void);
extern void showArea2Card(void);
extern void showArea3Card(void);
static void stage3_reset(void);
static void stage4_reset(void);
extern void showArea4Card(void);
extern void showArea5Card(void);
extern void showArea6Card(void);
extern void showAreaEarthCard(void);
static void stage56_reset(void);
extern bool runMegaQRRecord(u32 points,u32 seed);
static s32 record_offered;
static bool megaqr_pending;
static volatile u16 dbg_player_death_cause,dbg_player_death_attr;
extern s16 runPauseMenu(u8 currentStage, bool invincible);

/* Native modules share symbolic state in this translation unit.
 * Includes retain the original update order and static scope; no binary injection. */
#include "gameplay/state.inc"
#include "gameplay/stage_init.inc"
#include "gameplay/stage1_events.inc"
#include "gameplay/stage2_events.inc"
#include "gameplay/enemy_bullets.inc"
#include "gameplay/player.inc"
#include "gameplay/stage3_bridge.inc"
#include "gameplay/stage4_bridge.inc"
#include "gameplay/stage56_bridge.inc"
#include "gameplay/enemies.inc"
#include "gameplay/render.inc"
static void black_screen(u16 frames);
extern void FRONTEND_prepareEndingFont(void);
extern void FRONTEND_endingPrompt(bool visible);
#include "gameplay/ending.inc"
#include "gameplay/main_loop.inc"

void GAME_toggleInvincible(void) { cheat_invincible ^= 1; }

/* Place pause overlay cells in the frozen playfield's current scroll space. */
void GAME_pauseTile(u16 attr,u16 x,u16 y)
{
    s16 h=hscrollA[y];
    s16 world=(s16)x-(h>>3);
    VDP_setTileMapXY(BG_A,attr,world&63,y);
}
