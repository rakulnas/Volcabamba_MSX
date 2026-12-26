#ifndef GEN_STUB_H
#define GEN_STUB_H
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
typedef uint8_t u8; typedef int8_t s8; typedef uint16_t u16; typedef int16_t s16;
typedef uint32_t u32; typedef int32_t s32; typedef int32_t fix32; typedef int16_t fix16;
typedef u8 bool;
#define TRUE 1
#define FALSE 0
#define NULL_ ((void*)0)
#define BUTTON_LEFT 0x0004
#define BUTTON_UP 0x0001
#define BUTTON_RIGHT 0x0008
#define BUTTON_DOWN 0x0002
#define BUTTON_A 0x0040
#define BUTTON_B 0x0010
#define BUTTON_C 0x0020
#define BUTTON_START 0x0080
#define BG_A 0
#define BG_B 1
#define HSCROLL_PLANE 0
#define HSCROLL_TILE 1
#define HSCROLL_LINE 2
#define VSCROLL_PLANE 0
#define VSCROLL_COLUMN 1
#define DMA 0
#define DMA_QUEUE 1
#define CPU 2
#define PAL0 0
#define PAL1 1
#define PAL2 2
#define PAL3 3
#define TILE_ATTR_FULL(p,pr,v,h,i) ((u16)(i))
#define TILE_ATTR(p,pr,v,h) 0
#define SPRITE_SIZE(w,h) 0
#define TILE_USER_INDEX 256
#define FONT_LEN 96
#define WINDOW 2
#define min(a,b) ((a)<(b)?(a):(b))
#define max(a,b) ((a)>(b)?(a):(b))
#define abs(x) ((x)<0?-(x):(x))
extern volatile u32 vtimer;
static inline u16 SYS_isPAL(void){return 0;}
#define STUBV(...) do{}while(0)
#define VDP_setTileMapXY(...) STUBV()
#define VDP_setScreenWidth320(...) STUBV()
#define VDP_setTileMapDataColumn(...) STUBV()
#define VDP_setTileMapDataRowEx(...) STUBV()
#define VDP_setTileMapEx(...) STUBV()
#define VDP_setTileMapDataRect(...) STUBV()
#define VDP_setTileMapDataRectEx(...) STUBV()
#define VDP_fillTileMapRect(...) STUBV()
#define VDP_clearPlane(...) STUBV()
#define VDP_clearTileMapRect(...) STUBV()
#define VDP_setSpriteFull(...) STUBV()
#define VDP_setSprite(...) STUBV()
#define VDP_updateSprites(...) STUBV()
#define VDP_setScrollingMode(...) STUBV()
#define VDP_setHorizontalScroll(...) STUBV()
#define VDP_setHorizontalScrollLine(...) STUBV()
#define VDP_setHorizontalScrollTile(...) STUBV()
#define VDP_setVerticalScroll(...) STUBV()
#define VDP_loadTileData(...) STUBV()
#define VDP_loadTileSet(...) STUBV()
#define VDP_setPalette(...) STUBV()
#define VDP_setPaletteColor(...) STUBV()
#define VDP_setPaletteColors(...) STUBV()
#define PAL_setPalette(...) STUBV()
#define PAL_setColors(...) STUBV()
#define PAL_setColor(...) STUBV()
#define VDP_drawText(...) STUBV()
#define VDP_setBackgroundColor(...) STUBV()
#define VDP_setTextPalette(...) STUBV()
#define VDP_waitVSync(...) STUBV()
#define SYS_doVBlankProcess(...) STUBV()
#define DMA_doDma(...) STUBV()
#define DMA_queueDma(...) STUBV()
#define VDP_setWindowHPos(...) STUBV()
#define VDP_setWindowVPos(...) STUBV()
#define VDP_setSpriteLink(...) STUBV()
#define VDP_setSpritePosition(...) STUBV()
#define VDP_resetSprites(...) STUBV()
#define VDP_setEnable(...) STUBV()
#define VDP_setPlaneSize(...) STUBV()
#define VDP_setReg(...) STUBV()
#define VDP_setHilightShadow(...) STUBV()
#define JOY_readJoypad(x) 0
extern u32 hsp_seed;
static inline int hsp_rand(void){hsp_seed=hsp_seed*214013u+2531011u;return (hsp_seed>>16)&0x7FFF;}
#define random() hsp_rand()
#endif
