; v4 game cartridge bank map (ASCII16, 16 KB banks)
BANK_MAIN       equ 0       ; page 1: boot, video, render, input, main loop
BANK_LOGIC      equ 1       ; page 1: PC logic core
BANK_DATA       equ 2       ; page 2: chrdef + adir (logic data)
BANK_SCRIPT     equ 3
BANK_ATTR       equ 4
BANK_MAP        equ 5       ; 5,6: stage map u16 column-major
BANK_NAMES      equ 7       ; row-major names + zone LUT
BANK_VID        equ 8       ; tile patterns/colours + chr2g/gtab/gent
BANK_CPAT       equ 9       ; sprite cell patterns
BANK_CCOL       equ 10      ; sprite cell colours
BANK_HULLB      equ 11      ; set B (intro) names + hull grids + priority
BANK_HULLCDE    equ 12      ; sets C,D,E (downed mothership)
BANK_TILES1     equ 13      ; tile patterns/colours sets B,C,D
BANK_TILES2     equ 14      ; set E
BANK_LOGICF     equ 15      ; MSX2 (Z80) fast logic variant
BANK_DATAF      equ 16
BANK_FRONT      equ 17      ; title + AREA card screens (SCREEN 4)
