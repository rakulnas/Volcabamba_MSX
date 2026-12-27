; =============================================================================
; v4 core - map ids, attributes and pokes (FIX23 state.inc / render.inc)
; =============================================================================
ATTR_TAB    equ 0xE100            ; 512 bytes: attr per tile id, two 4-bit attrs per byte (even id = low nibble)
POKEQ       equ 0xE300            ; queued pokes this tick: col(w), row(b), id(w)
POKEQ_MAX   equ 120
PSTORE      equ 0xE558            ; applied pokes inside the RAM column range: key(w) = col | row<<10, id(w)
PSTORE_MAX  equ 420
v_npoke     equ 0xEC40
v_nstore    equ 0xEC42
v_map_cols  equ 0xEC44
v_ram_col0  equ 0xEC46
v_ram_col1  equ 0xEC48
v_map_bank  equ 0xEC4A            ; first page-2 bank of the map (column-major u16)
v_cur_bank2 equ 0xEC4C
v_data_bank equ 0xEC9C
mp_col      equ 0xEC4E
mp_row      equ 0xEC50
mp_id       equ 0xEC52

; A = bank -> page 2
set_bank2:
        ld (v_cur_bank2),a
        ld (0x7000),a
        ret

; far call into another page-2 code bank: call farcall / db bank / dw addr  (HL passed, HL returned)
farcall:
        ex (sp),hl
        ld b,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ex (sp),hl
        ld a,(v_data_bank)
        push af
        ld a,b
        ld (v_data_bank),a
        call set_bank2
        ld bc,fc_ret
        push bc
        push de
        ret
fc_ret:
        pop af
        ld (v_data_bank),a
        jp set_bank2

; map_id(col = HL, row = DE) -> HL ; preserves BC, IX
PCOLBIT equ 0xDF00              ; 1 bit per absolute column: PSTORE has entries there
map_id:
        ld a,d
        or a
        jp nz,mid_zero
        ld a,e
        cp 22
        jp nc,mid_zero
        ld (mp_row),de
        ld (mp_col),hl
        ex de,hl                ; DE = col
        ld hl,(v_map_cols)
        scf
        sbc hl,de               ; cols-1-col : borrow if col >= cols (unsigned; negatives too)
        jp c,mid_zero
        ; column has applied pokes?
        ld a,e
        and 7
        push de
        ld e,a
        ld d,0
        ld hl,mid_bits
        add hl,de
        pop de
        ld a,(hl)               ; bit mask
        push af
        ld l,e
        ld h,d
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        push de
        ld de,PCOLBIT
        add hl,de
        pop de
        pop af
        and (hl)
        jp z,mid_rom
        call pstore_find
        ret nc                  ; found -> HL
        ld de,(mp_col)
mid_rom:
        push bc
        ; offset = (col*22 + row) * 2 = col*44 + row*2
        ex de,hl                ; HL = col
        add hl,hl
        add hl,hl               ; *4
        ld b,h
        ld c,l
        add hl,hl               ; *8
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl               ; *32
        add hl,de               ; *40
        add hl,bc               ; *44
        ld a,(mp_row)
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld a,h
        rlca
        rlca
        and 3                   ; bank offset = hl >> 14
        ld b,a
        ld a,(v_map_bank)
        add a,b
        ld (0x7000),a
        ld a,h
        and 0x3F
        or 0x80
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(v_data_bank)
        ld (0x7000),a
        pop bc
        ret
mid_zero:
        ld hl,0
        ret
mid_bits: db 1,2,4,8,16,32,64,128

; key of (mp_col, mp_row) -> DE
ps_key:
        ld a,(mp_row)
        add a,a
        add a,a
        ld d,a
        ld a,(mp_col+1)
        or d
        ld d,a
        ld a,(mp_col)
        ld e,a
        ret

; search PSTORE for (mp_col, mp_row) (entries are unique) -> carry clear + HL = id if found
pstore_find:
        ld hl,(v_nstore)
        ld a,h
        or l
        jp z,psf_none
        push bc
        push de
        ld b,h
        ld c,l
        call ps_key
        ld hl,PSTORE
psf_loop:
        ld a,(hl)
        cp e
        jp nz,psf_n1
        inc hl
        ld a,(hl)
        cp d
        jp nz,psf_n2
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        pop de
        pop bc
        or a
        ret
psf_n1: inc hl
psf_n2: inc hl
        inc hl
        inc hl
        dec bc
        ld a,b
        or c
        jp nz,psf_loop
        pop de
        pop bc
psf_none:
        scf
        ret

; A = attr of tile at (col = HL, row = DE)
attr_at:
        call map_id
        ld a,l
        srl h
        rr l
        ld de,ATTR_TAB
        add hl,de
        rra                     ; carry = odd id -> high nibble
        ld a,(hl)
        jp nc,aa_lo
        rrca
        rrca
        rrca
        rrca
aa_lo:  and 15
        ret

; view_attr(vc = HL, vr = DE) -> A ; clamps like the original (c 0..31, r 0..21)
; Per-tick cache: the map cannot change inside a tick (pokes apply at its end), so
; (c, r) -> attr is memoised with a tag that changes every tick / scroll column.
VA_TAG  equ 0xD901              ; 22*32 tags (0xD8FF-0xD900: IM 2 vector of the game ROM)
VA_VAL  equ 0xDC00              ; 22*32 attrs
va_col  equ 0xEC98
view_attr:
        push bc
        push de
        call va_core
        pop de
        pop bc
        ret
va_core:
        ld a,h
        or a
        jp z,va_chi0
        rla
        ld hl,0
        jp c,va_cok
        ld l,31
        jp va_cok
va_chi0:
        ld a,l
        cp 32
        jp c,va_cok
        ld l,31
va_cok:
        ld a,d
        or a
        jp z,va_rhi0
        rla
        ld de,0
        jp c,va_rok
        ld e,21
        jp va_rok
va_rhi0:
        ld a,e
        cp 22
        jp c,va_rok
        ld e,21
va_rok:
        ; absolute column; cache index = r*32 + (col & 31), tag = (col >> 5) + 1
        ld bc,(v_scroll_col)
        add hl,bc
        ld (va_col),hl
        ld a,l
        and 31
        ld c,a
        ld a,e
        rrca
        rrca
        rrca
        ld b,a
        and 0xE0
        or c
        ld c,a
        ld a,b
        and 0x1F
        ld b,a                  ; BC = index
        ; tag
        ld a,l
        srl h
        rra
        srl h
        rra
        srl h
        rra
        srl h
        rra
        srl h
        rra
        inc a
        ld hl,VA_TAG
        add hl,bc
        cp (hl)
        jp nz,va_miss
        ld hl,VA_VAL
        add hl,bc
        ld a,(hl)
        ret
va_miss:
        ld (hl),a
        push bc
        ld hl,(va_col)
        call attr_at
        pop bc
        ld hl,VA_VAL
        add hl,bc
        ld (hl),a
        ret

; invalidate cache cell of (mp_col, mp_row)
va_inval:
        ld a,(mp_col)
        and 31
        ld c,a
        ld a,(mp_row)
        rrca
        rrca
        rrca
        ld b,a
        and 0xE0
        or c
        ld c,a
        ld a,b
        and 0x1F
        ld b,a
        ld hl,VA_TAG
        add hl,bc
        ld (hl),0
        ret

; clear the whole cache (stage start)
va_clear:
        ld hl,VA_TAG
        ld de,VA_TAG+1
        ld bc,22*32-1
        ld (hl),0
        ldir
        ret

; far_read_word: B = bank, HL = page-2 address -> HL = word (restores the data bank; callable from page 2)
far_read_word:
        ld a,b
        ld (0x7000),a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(v_data_bank)
        ld (0x7000),a
        ret

; poke(col = HL, row = DE, id = BC)   (FIX23: last write wins inside the tick)
poke:
        ld (mp_col),hl
        ld (mp_row),de
        ld (mp_id),bc
        ; search the queue newest first
        ld hl,(v_npoke)
        ld a,l
        or a
        jp z,pk_new
        ld b,a
        dec hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,POKEQ
        add hl,de
pk_search:
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(mp_col)
        cp e
        jp nz,pk_snext
        ld a,(mp_col+1)
        cp d
        jp nz,pk_snext
        ld a,(mp_row)
        cp (hl)
        jp nz,pk_snext
        inc hl
        ld a,(mp_id)
        ld (hl),a
        inc hl
        ld a,(mp_id+1)
        ld (hl),a
        pop hl
        jp pk_imm
pk_snext:
        pop hl
        ld de,-5
        add hl,de
        djnz pk_search
pk_new:
        ld hl,(mp_col)
        ld de,(mp_row)
        call map_id
        ld de,(mp_id)
        or a
        sbc hl,de
        ret z                   ; already that tile
        call pk_imm
        ld hl,(v_npoke)
        ld a,l
        cp POKEQ_MAX
        ret nc
        inc a
        ld (v_npoke),a
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,POKEQ
        add hl,de
        ld de,(mp_col)
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld a,(mp_row)
        ld (hl),a
        inc hl
        ld de,(mp_id)
        ld (hl),e
        inc hl
        ld (hl),d
        ret

; AREA-5/6: the RAM map copy changes at poke time (FIX23 poke(): stage >= 5)
pk_imm:
        ld a,(v_stage)
        cp 5
        ret c
        ld hl,(mp_col)
        ld de,(v_ram_col0)
        call scmp
        ret c
        ld de,(v_ram_col1)
        call scmp
        ret nc
        ld a,(mp_row)
        cp 22
        ret nc
        call pstore_put
        jp va_inval

; end of tick: queued pokes inside [ram_col0, ram_col1) become persistent
apply_pokes:
        ld a,(v_npoke)
        or a
        ret z
        ld b,a
        ld hl,POKEQ
ap_loop:
        push bc
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (mp_col),de
        ld a,(hl)
        ld (mp_row),a
        xor a
        ld (mp_row+1),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (mp_id),de
        ld hl,(mp_col)
        ld de,(v_ram_col0)
        call scmp
        jp c,ap_next
        ld de,(v_ram_col1)
        call scmp
        jp nc,ap_next
        call pstore_put
        call va_inval
ap_next:
        pop hl
        ld de,5
        add hl,de
        pop bc
        djnz ap_loop
        ret                     ; queue kept for the renderer; cleared at the next game_tick

; store (mp_col, mp_row) = mp_id, replacing an existing entry
pstore_put:
        call ps_key
        ld hl,(v_nstore)
        ld a,h
        or l
        jp z,pp_append
        ld b,h
        ld c,l
        ld hl,PSTORE
pp_loop:
        ld a,(hl)
        cp e
        jp nz,pp_n1
        inc hl
        ld a,(hl)
        cp d
        jp nz,pp_n2
        inc hl
        ld de,(mp_id)
        ld (hl),e
        inc hl
        ld (hl),d
        ret
pp_n1:  inc hl
pp_n2:  inc hl
        inc hl
        inc hl
        dec bc
        ld a,b
        or c
        jp nz,pp_loop
pp_append:
        push de
        ld hl,(mp_col)
        ld a,l
        and 7
        ld e,a
        ld d,0
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld bc,PCOLBIT
        add hl,bc
        push hl
        ld hl,mid_bits
        add hl,de
        ld a,(hl)
        pop hl
        or (hl)
        ld (hl),a
        pop de                  ; key
        ld hl,(v_nstore)
        ld bc,PSTORE_MAX
        or a
        sbc hl,bc
        ret nc
        add hl,bc
        inc hl
        ld (v_nstore),hl
        dec hl
        add hl,hl
        add hl,hl
        ld bc,PSTORE
        add hl,bc
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld de,(mp_id)
        ld (hl),e
        inc hl
        ld (hl),d
        ret
