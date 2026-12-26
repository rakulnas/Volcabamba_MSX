#ifndef AUDIO_H
#define AUDIO_H
#include <genesis.h>
/* Original audio = PCM WAV (DirectSound via hspogg). Played here with the
   SGDK 4-channel PCM driver (16 kHz, 16 volume levels): channel 1 = music,
   channels 2-4 = sound effects. Volumes use the original dmmvol scale
   (centibels, 0 = full, -10000 = silent). */
enum { MUS_STAGE1 = 0, MUS_BOSS = 1, MUS_OVER = 2, MUS_STAGE2 = 3 };
void AUD_init(void);
void AUD_playSE(s16 id, s16 vol_cb);
void AUD_playMusic(u16 m);
void AUD_stopMusic(void);
void AUD_setMusicVolume(s16 vol_cb);
void AUD_stopAll(void);
void AUD_pause(bool p);
#endif
