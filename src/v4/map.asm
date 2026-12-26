; =============================================================================
; v4 core - map ids, attributes and pokes (FIX23 state.inc / render.inc)
; =============================================================================
ATTR_TAB    equ 0xE100            ; 1024 bytes: attr per tile id (copied per stage)
POKEQ       equ 0xE500            ; queued pokes this tick: col(w), row(b), id(w)
POKEQ_MAX   equ 150
PSTORE      equ 0xE800            ; applied pokes inside the RAM column range
PSTORE_MAX  equ 200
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

; map_id(col = HL, row = DE) -> HL ; preserves BC, IX
map_id:
        ld (mp_col),hl
        ld (mp_row),de
        bit 7,h
        jp nz,mid_zero
        ld a,d
        or a
        jp nz,mid_zero
        ld a,e
        cp 22
        jp nc,mid_zero
        push de
        ld de,(v_map_cols)
        call scmp
        pop de
        jp nc,mid_zero
        ; RAM column range: applied pokes (newest first)
        push de
        ld de,(v_ram_col0)
        call scmp
        pop de
        jp c,mid_rom
        push de
        ld de,(v_ram_col1)
        call scmp
        pop de
        jp nc,mid_rom
        call pstore_find
        ret nc                  ; found -> HL
mid_rom:
        push bc
        ; offset = (col*22 + row) * 2
        ld hl,(mp_col)
        add hl,hl               ; *2
        ld b,h
        ld c,l
        add hl,hl               ; *4
        add hl,hl               ; *8
        add hl,hl               ; *16
        add hl,bc               ; *18
        add hl,bc               ; *20
        add hl,bc               ; *22
        ld de,(mp_row)
        add hl,de
        add hl,hl               ; *2 bytes  (max 856*44 < 64K)
        ld a,h
        rlca
        rlca
        and 3                   ; bank offset = hl >> 14
        ld b,a
        ld a,(v_map_bank)
        add a,b
        call set_bank2
        ld a,h
        and 0x3F
        or 0x80
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(v_data_bank)
        call set_bank2
        pop bc
        ret
mid_zero:
        ld hl,0
        ret

; search PSTORE for (mp_col, mp_row) newest first -> carry clear + HL = id if found
pstore_find:
        ld hl,(v_nstore)
        ld a,h
        or l
        jp z,psf_none
        push bc
        push de
        ld b,l                  ; count (< 256)
        ; pointer to last entry: PSTORE + (n-1)*5
        dec hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,PSTORE
        add hl,de
psf_loop:
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(mp_col)
        cp e
        jp nz,psf_next
        ld a,(mp_col+1)
        cp d
        jp nz,psf_next
        ld a,(mp_row)
        cp (hl)
        jp nz,psf_next
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        pop hl
        ex de,hl
        pop de
        pop bc
        or a
        ret
psf_next:
        pop hl
        ld de,-5
        add hl,de
        djnz psf_loop
        pop de
        pop bc
psf_none:
        scf
        ret

; A = attr of tile at (col = HL, row = DE)
attr_at:
        call map_id
        ld de,ATTR_TAB
        add hl,de
        ld a,(hl)
        ret

; view_attr(vc = HL, vr = DE) -> A ; clamps like the original (c 0..31, r 0..21)
; Per-tick cache: the map cannot change inside a tick (pokes apply at its end), so
; (c, r) -> attr is memoised with a tag that changes every tick / scroll column.
VA_TAG  equ 0xD900              ; 22*32 tags
VA_VAL  equ 0xDC00              ; 22*32 attrs
v_va_tag equ 0xEC98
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
        ; index = r*32 + c
        push hl
        ld a,e
        rrca
        rrca
        rrca
        ld b,a
        and 0xE0
        or l
        ld c,a
        ld a,b
        and 0x1F
        ld b,a                  ; BC = r*32 + c
        ld hl,VA_TAG
        add hl,bc
        ld a,(v_va_tag)
        cp (hl)
        jp nz,va_miss
        ld hl,VA_VAL
        add hl,bc
        ld a,(hl)
        pop hl
        ret
va_miss:
        ld (hl),a
        pop hl
        push bc
        push de
        ld de,(v_scroll_col)
        add hl,de
        pop de
        call attr_at
        pop bc
        ld hl,VA_VAL
        add hl,bc
        ld (hl),a
        ret

; new cache generation: call at tick start (after scroll) -- tag 1..255, wrap clears
va_newtick:
        ld a,(v_va_tag)
        inc a
        jp nz,va_nt
        ld hl,VA_TAG
        ld de,VA_TAG+1
        ld bc,22*32-1
        ld (hl),0
        ldir
        ld a,1
va_nt:
        ld (v_va_tag),a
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
        ret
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
ap_next:
        pop hl
        ld de,5
        add hl,de
        pop bc
        djnz ap_loop
        xor a
        ld (v_npoke),a
        ret

; store (mp_col, mp_row) = mp_id, replacing an existing entry
pstore_put:
        ld hl,(v_nstore)
        ld a,l
        or a
        jp z,pp_append
        ld b,a
        ld hl,PSTORE
pp_search:
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(mp_col)
        cp e
        jp nz,pp_snext
        ld a,(mp_col+1)
        cp d
        jp nz,pp_snext
        ld a,(mp_row)
        cp (hl)
        jp nz,pp_snext
        inc hl
        ld de,(mp_id)
        ld (hl),e
        inc hl
        ld (hl),d
        ret
pp_snext:
        inc hl
        inc hl
        inc hl
        djnz pp_search
pp_append:
        ld hl,(v_nstore)
        ld a,l
        cp PSTORE_MAX
        ret nc
        inc a
        ld (v_nstore),a
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,PSTORE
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
