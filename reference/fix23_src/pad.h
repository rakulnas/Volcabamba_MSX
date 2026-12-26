#ifndef PAD_H
#define PAD_H
#include <genesis.h>
/* Canonical SGDK cached controller state, updated once per VBlank.
   One reader owns the hardware protocol for 3/6-button pads. */
void PAD_init(void);
u16 PAD_read(void);
#endif
