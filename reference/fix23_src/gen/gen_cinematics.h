#ifndef GEN_CINEMATICS_H
#define GEN_CINEMATICS_H
typedef struct {const u32 *tiles;u16 count;} CinematicBank;
typedef struct {const u16 *map;u16 bank,backdrop;} CinematicFrame;
extern const CinematicBank cinematic_banks[];
extern const CinematicFrame cinematic_frames[];
#define CINE_LOGO 0
#define CINE_DATE 90
#define CINE_SCENE 162
#define CINE_BARS 466
#define CINE_AREA1 538
#define CINE_AREA2 551
#define CINE_AREA3 564
#define CINE_AREA4 577
#define CINE_AREA5 590
#define CINE_AREA6 603
#define CINE_AREA7 616
#define CINE_END 629
#endif
