/* ------------------------------------------------------------------ VRAM */
#define VR_STAGE   16
#define VR_HUD     (VR_STAGE + (stage==1?STAGE1_TILE_COUNT:stage==2?STAGE2_TILE_COUNT:stage==3?STAGE3_TILE_COUNT:stage==4?STAGE4_TILE_COUNT:stage==5?STAGE5_TILE_COUNT:STAGE6_TILE_COUNT))
#define VR_MOTHER  (VR_HUD + HUD_TILE_COUNT)
#define VR_SPR     (VR_MOTHER + (stage==1?MOTHER_TILE_COUNT:0))

#define VR_SENTINEL (VR_SPR + SPR5_TILE_COUNT)
#define VR_BACKGROUND (stage==5 ? VR_SENTINEL+SPR8_TILE_COUNT : VR_SPR+SPR6_TILE_COUNT)
static u16 stage5_sentinel_loaded;

#define PF_COL 4        /* playfield first screen tile column */
#define PF_ROW 3        /* playfield first screen tile row (y = 24) */

/* ------------------------------------------------------------------ original variables */
static s16 reverse_scroll,stage6_timer,background_offset,stones_glow;
static s16 stage;               /* var_77 */
static s32 score;               /* var_78 */
static s16 lives;               /* var_79 */
static s32 next_extend;         /* var_80 */
static s16 deaths;              /* var_81 */
static s32 hiscore = 39600;     /* var_63 */
static u8  stone_got[30];       /* var_59 */
static s16 start_lives = 3;     /* var_68 */
#ifdef VOLCA_TEST
static s16 cheat_invincible = 1; /* var_66 (title cheat 'M'); TEST builds only */
#else
static s16 cheat_invincible = 0; /* var_66 */
#endif

static s16 pl_x, pl_y;          /* var_83 / var_84 */
static s16 pl_state;            /* var_85 */
static s16 pl_invuln_len;       /* var_86 */
static s16 dirbtn_latch;        /* var_87 */
static s16 shot_dir;            /* var_88 */
static s16 shot_cool;           /* var_93 */
static u8  shot_on[2][3];       /* var_48 */
static s16 pl_chr;              /* var_143 */

static s16 fx_timer;            /* var_94 */
static u8  se_played;           /* var_95 */
static s16 scroll_col;          /* var_96 / 89 */
static s16 scroll_sub;          /* var_97 */
static s16 map_anim16,map_anim8;
static s16 anim8, anim16;       /* var_98 / var_99 */
static s16 script_tick4;        /* var_100 */
static s16 scroll_speed;        /* var_101 */
static s16 script_end;          /* var_102 */
static s16 stone_popup;         /* var_103 */
static s16 music_fade;          /* var_104 */
static s16 stage_clear;         /* var_105 */
static s16 intro_mx, intro_my, intro_t;   /* var_112..114 */
static s16 fall_x, fall_y, fall_t, fall_vol; /* var_115..118 */
static s16 waterfall1_off, waterfall2_off;  /* var_119 / var_120 */
static s16 boss_mode;           /* var_135 */
static s16 boss_timer;          /* var_138 */
static s16 boss_death_t;        /* var_141 */
static s16 boss_pat, boss_pat_t;/* var_164 / var_173 */

static s16 en_state[40], en_type[40], en_score[40], en_hp[40], en_param[40]; /* var_49..53 */
static u16 script_pos;          /* var_111 (index into spawn list) */

/* joypad mapped onto the original "stick" bits: 1 L, 2 U, 4 R, 8 D, 16 shot */
static u16 stick;
static u8  dirbtn;              /* mode 2 direction button (C) */

/* ------------------------------------------------------------------ stage 1 data */
#include "gen/stage1_script.h"   /* exact token stream of stage1_e.dat */
#include "gen/stage2_script.h"
#include "gen/stage4_script.h"
#include "gen/stage5_script.h"
#include "gen/stage6_script.h"
#include "gen/stage3_script.h"   /* exact token stream of stage3_e.dat */

/* current stage data (label_049 bload var_44/var_45/var_46) */
static const u16* map_rom; static const u8* attr_tab; static const u16* tile_lut; static const s16* script;
static s16 map_cols;
static const SprPiece* spr_pc; static const u16* spr_index; static const ChrGfx* spr_gfx;
/* the original pokes the map text (var_44).  Only the poked column range is kept in RAM:
   F1 cols 340..503 (switch plugs, ceiling, boss nest), F2 cols 83..168 (gates) */
#define RAM_COLS 525
static s16 ram_col0, ram_col1;
static u16 mapram[RAM_COLS][22];
static s16 loop_off;             /* plane-A column offset after the F2 loop jump 820->788 */
static s16 gate_close_step, gate_open_step;  /* var_121 / var_122 */
static s16 water_y;              /* var_124 */
u16 dbg_script_total,dbg_script_dropped,dbg_generated_dropped,dbg_boss_patterns;
u8 dbg_seen_types[600];
volatile u16 dbg_sentinel_bank_conflict;
volatile u16 dbg_poke_overflow;
volatile u16 dbg_missing_chr;             /* Last unavailable graphic, diagnostic only. */
typedef struct { u16 col; u8 row; u16 id; } Poke;
static Poke pokeq[160]; static u8 npoke;

static u16 map_id(s16 col, s16 row)
{
    if (col < 0 || col >= map_cols || row < 0 || row >= 22) return 0;
    if (col >= ram_col0 && col < ram_col1) return mapram[col - ram_col0][row];
    return map_rom[col * 22 + row];
}
/* scr_tiles(vc,vr): view-relative cell, clamped like the original */
static u8 view_attr(s16 vc, s16 vr)
{
    if (vc > 31) vc = 31; else if (vc < 0) vc = 0;
    if (vr > 21) vr = 21; else if (vr < 0) vr = 0;
    return attr_tab[map_id(scroll_col + vc, vr)];
}
static void poke(s16 col, s16 row, u16 id)
{
    s16 i;
    /* Avoid redundant VDP writes while preserving last-write-wins within a tick. */
    for(i=npoke-1;i>=0;i--)if(pokeq[i].col==col && pokeq[i].row==row){pokeq[i].id=id;if(stage>=5 && col>=ram_col0 && col<ram_col1 && row>=0 && row<22)mapram[col-ram_col0][row]=id;return;}
    if(map_id(col,row)==id)return;
    if(stage>=5 && col>=ram_col0 && col<ram_col1 && row>=0 && row<22)mapram[col-ram_col0][row]=id;
    if (npoke < 160) { pokeq[npoke].col = col; pokeq[npoke].row = row; pokeq[npoke].id = id; npoke++; }else dbg_poke_overflow++;
}

/* ------------------------------------------------------------------ render state */
static s16 cam_col_drawn;        /* columns drawn in plane A */
static s16 star_x[21];
static const u8 star_col[21] = {10,10,8,7,10,7,8,10,7,7,8,10,10,7,10,10,8,7,7,8,10};
static const u8 star_fast[21] = {0,1,0,0,1,1,0,1,0,0,1,0,1,1,0,0,1,0,1,0,1};
static s16 star_cell_x[21];      /* plane B cell currently used (-1 none) */
static s16 hull_shown_x = -1, hull_shown_y, hull_shown_w, hull_shown_h, hull_shown_v;
static s16 hull_x0, hull_y0, hull_w, hull_h, hull_v; static bool hull_prio; /* requested this tick (tiles) */
static bool hull_req;
typedef struct { u16 gfx; s16 x, y; } CopySpr;   /* es_copy'd graphics (drawn under sprites) */
static CopySpr copyl[16]; static u8 ncopy;
static s16 copy_hint_tick;
static bool timeover_vis;

/* ------------------------------------------------------------------ helpers */
static void se(s16 id) { AUD_playSE(id, 0); se_played = 1; }              /* label_066 */
static void se_once(s16 id) { if (se_played) return; AUD_playSE(id, 0); se_played = 1; } /* label_065 */
static void se_vol(s16 id, s16 vol) { AUD_playSE(id, vol); se_played = 1; }

static void add_copy(u16 gfx, s16 x, s16 y)
{
    if (ncopy < 16) { copyl[ncopy].gfx = gfx; copyl[ncopy].x = x; copyl[ncopy].y = y; ncopy++; }
}

/* label_349: spawn from code */
static void spawn349(s16 id, s16 x, s16 y, s16 sc, s16 hp, s16 param)
{
    s16 n;
    if (id <= 99) n = es_new(100); else if (id <= 499) n = es_new(120); else n = es_new(137);
    if (n >= 140) {dbg_generated_dropped++;return;}
    es_set(n, x, y, 1000);
    n -= 100;
    en_state[n] = 1; en_type[n] = id; en_score[n] = sc; en_hp[n] = hp; en_param[n] = param;
}

/* ------------------------------------------------------------------ forward */
static void enemy_update(s16 i);

