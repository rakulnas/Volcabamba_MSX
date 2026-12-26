#ifndef GEN_ASSETS_H
#define GEN_ASSETS_H
#include <genesis.h>
typedef struct { s16 dx, dy; u16 size; u16 tile; } SprPiece;
typedef struct { u16 first, count; } ChrGfx;
typedef struct { s16 w, h; u16 wait, link; s16 ox, oy, hw, hh; } ChrDef;
extern const u16 msx_palette[16];
#define BACKGROUND_TILE_COUNT 23
extern const u32 background_tile_data[];
extern const u16 background_map[32*22];
#define STAGE1_TILE_COUNT 412
#define STAGE1_COLS 504
extern const u32 stage1_tile_data[];
extern const u16 stage1_tile_lut[900];
extern const u8 stage1_attr[900];
extern const u16 stage1_map_rom[504*22];
#define STAGE2_TILE_COUNT 268
#define STAGE2_COLS 856
extern const u32 stage2_tile_data[];
extern const u16 stage2_tile_lut[900];
extern const u8 stage2_attr[900];
extern const u16 stage2_map_rom[856*22];
#define STAGE3_TILE_COUNT 555
#define STAGE3_COLS 514
extern const u32 stage3_tile_data[];
extern const u16 stage3_tile_lut[900];
extern const u8 stage3_attr[900];
extern const u16 stage3_map_rom[514*22];
#define STAGE4_TILE_COUNT 522
#define STAGE4_COLS 525
extern const u32 stage4_tile_data[];
extern const u16 stage4_tile_lut[900];
extern const u8 stage4_attr[900];
extern const u16 stage4_map_rom[525*22];
#define STAGE5_TILE_COUNT 484
#define STAGE5_COLS 424
extern const u32 stage5_tile_data[];
extern const u16 stage5_tile_lut[900];
extern const u8 stage5_attr[900];
extern const u16 stage5_map_rom[424*22];
#define STAGE6_TILE_COUNT 1
#define STAGE6_COLS 34
extern const u32 stage6_tile_data[];
extern const u16 stage6_tile_lut[900];
extern const u8 stage6_attr[900];
extern const u16 stage6_map_rom[34*22];
extern const ChrDef chr_def[2200];
#define SPR8_TILE_COUNT 40
extern const u32 spr8_tile_data[];
extern const SprPiece spr8_pieces[];
extern const u16 spr8_index[2200];
extern const ChrGfx spr8_gfx[];
#define SPR9_TILE_COUNT 40
extern const u32 spr9_tile_data[];
extern const SprPiece spr9_pieces[];
extern const u16 spr9_index[2200];
extern const ChrGfx spr9_gfx[];
#define SPR7_TILE_COUNT 334
extern const u32 spr7_tile_data[];
extern const SprPiece spr7_pieces[];
extern const u16 spr7_index[2200];
extern const ChrGfx spr7_gfx[];
#define SPR6_TILE_COUNT 633
extern const u32 spr6_tile_data[];
extern const SprPiece spr6_pieces[];
extern const u16 spr6_index[2200];
extern const ChrGfx spr6_gfx[];
#define SPR5_TILE_COUNT 870
extern const u32 spr5_tile_data[];
extern const SprPiece spr5_pieces[];
extern const u16 spr5_index[2200];
extern const ChrGfx spr5_gfx[];
#define SPR4_TILE_COUNT 864
extern const u32 spr4_tile_data[];
extern const SprPiece spr4_pieces[];
extern const u16 spr4_index[2200];
extern const ChrGfx spr4_gfx[];
#define SPR3_TILE_COUNT 660
extern const u32 spr3_tile_data[];
extern const SprPiece spr3_pieces[];
extern const u16 spr3_index[2200];
extern const ChrGfx spr3_gfx[];
#define SPR1_TILE_COUNT 696
extern const u32 spr1_tile_data[];
extern const SprPiece spr1_pieces[];
extern const u16 spr1_index[2200];
extern const ChrGfx spr1_gfx[];
#define SPR2_TILE_COUNT 483
extern const u32 spr2_tile_data[];
extern const SprPiece spr2_pieces[];
extern const u16 spr2_index[2200];
extern const ChrGfx spr2_gfx[];
#define HUD_TILE_COUNT 101
#define HUD_TEMPLATE 0
#define HUD_TEMPLATE_W 30
#define HUD_TEMPLATE_H 1
#define HUD_DIGIT0 30
#define HUD_DIGIT0_W 1
#define HUD_DIGIT0_H 1
#define HUD_DIGIT1 31
#define HUD_DIGIT1_W 1
#define HUD_DIGIT1_H 1
#define HUD_DIGIT2 32
#define HUD_DIGIT2_W 1
#define HUD_DIGIT2_H 1
#define HUD_DIGIT3 33
#define HUD_DIGIT3_W 1
#define HUD_DIGIT3_H 1
#define HUD_DIGIT4 34
#define HUD_DIGIT4_W 1
#define HUD_DIGIT4_H 1
#define HUD_DIGIT5 35
#define HUD_DIGIT5_W 1
#define HUD_DIGIT5_H 1
#define HUD_DIGIT6 36
#define HUD_DIGIT6_W 1
#define HUD_DIGIT6_H 1
#define HUD_DIGIT7 37
#define HUD_DIGIT7_W 1
#define HUD_DIGIT7_H 1
#define HUD_DIGIT8 38
#define HUD_DIGIT8_W 1
#define HUD_DIGIT8_H 1
#define HUD_DIGIT9 39
#define HUD_DIGIT9_W 1
#define HUD_DIGIT9_H 1
#define HUD_STONE_EMPTY 40
#define HUD_STONE_EMPTY_W 1
#define HUD_STONE_EMPTY_H 1
#define HUD_STONE_GOT 41
#define HUD_STONE_GOT_W 1
#define HUD_STONE_GOT_H 1
#define HUD_STONE_GLOW 42
#define HUD_STONE_GLOW_W 1
#define HUD_STONE_GLOW_H 1
#define HUD_TIMEOVER 43
#define HUD_TIMEOVER_W 9
#define HUD_TIMEOVER_H 1
#define HUD_GAMEOVER 52
#define HUD_GAMEOVER_W 9
#define HUD_GAMEOVER_H 1
#define HUD_CONTINUE 61
#define HUD_CONTINUE_W 15
#define HUD_CONTINUE_H 1
#define HUD_BLACK 76
#define HUD_BLACK_W 1
#define HUD_BLACK_H 1
#define STAR_TILES 77
#define STAR_TILES_W 8
#define STAR_TILES_H 3
extern const u32 hud_tile_data[];
#define MOTHER_TILE_COUNT 265
extern const u32 mother_tile_data[];
extern const u16 mother_map0[34*17];
extern const u16 mother_map1[34*17];
extern const u16 mother_map2[34*17];
extern const u16 mother_map3[34*17];
extern const u16 mother_map4[34*17];
#endif
