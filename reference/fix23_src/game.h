#ifndef GAME_H
#define GAME_H
#include <genesis.h>

/* options chosen in the (frozen FIX07) options menu */
extern u8 shotMode;     /* 0 = Mode 1 (directional), 1 = Mode 2 (button change) */
extern u8 dirMode4;     /* Mode 2: 0 = 8 directions, 1 = 4 directions */
extern u8 debugMode;    /* title C: invincible + stage select (port debug) */
extern u8 debugStage;
extern u8 scrollMode;   /* 0 = original 8px step, 1 = smooth */

/* returns on QUIT, game over without continue, or after the six-stage ending */
void GAME_run(void);
void FRONTEND_requestAttract(void);

#endif
