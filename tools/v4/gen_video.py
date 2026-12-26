#!/usr/bin/env python3
"""v4 video data for one stage, from FIX23's native-resolution assets (MD 4bpp, palette = MSX colours).
SCREEN 4 layout: name row 0 HUD, rows 1..22 playfield (map rows 0..21), row 23 Volca-Stones.
Outputs src/v4/gen/sN_*.bin + sN_video.inc
"""
import sys, json
from pathlib import Path
from collections import Counter
import fix23_assets as A

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'src' / 'v4' / 'gen'
ST = int(sys.argv[1]) if len(sys.argv) > 1 else 1
COLS = {1: 504, 2: 856, 3: 514, 4: 525, 5: 424, 6: 34}[ST]
f = f'gen_stage{ST}.c'
lut = A.arr(f, f'stage{ST}_tile_lut')
mp = A.arr(f, f'stage{ST}_map_rom')
stiles = A.tiles(f, f'stage{ST}_tile_data')
hud = A.tiles('gen_hud.c', 'hud_tile_data')
HUD_TEMPLATE, HUD_DIGIT0, STONE0, HUD_BLACK, STAR_TILES = 0, 30, 40, 76, 77


def enc8(t):
    """8x8 colour-index tile -> (pattern 8B, colour 8B) SCREEN4 (2 colours per line, 0 = transparent)"""
    pat = bytearray(); col = bytearray()
    for row in t:
        cnt = Counter(row)
        u = [c for c, _ in cnt.most_common()]
        if len(u) > 2:                       # keep the two most frequent colours on this line
            a, b = u[0], u[1]
            row = [c if c in (a, b) else a for c in row]
            u = [a, b]
        if len(u) == 1:
            pat.append(0); col.append(u[0] & 15)
            continue
        bg = 0 if 0 in u else u[1]
        fg = u[0] if u[0] != bg else u[1]
        bits = 0
        for x, c in enumerate(row):
            if c == fg:
                bits |= 0x80 >> x
        pat.append(bits); col.append((fg << 4) | bg)
    return bytes(pat), bytes(col)


zones = [dict() for _ in range(3)]       # (pat,col) -> name
zpat = [[] for _ in range(3)]; zcol = [[] for _ in range(3)]


def name_for(z, tile):
    key = enc8(tile)
    if key not in zones[z]:
        if len(zones[z]) >= 256:
            raise SystemExit(f'zone {z} overflow')
        zones[z][key] = len(zones[z]); zpat[z].append(key[0]); zcol[z].append(key[1])
    return zones[z][key]


EMPTY = [[0] * 8 for _ in range(8)]
for z in range(3):
    name_for(z, EMPTY)                    # name 0 = empty (backdrop) in every zone
# HUD (zone 0) and stones (zone 2), stars (every zone)
hud_template = [name_for(0, hud[HUD_TEMPLATE + x]) for x in range(30)]
hud_digits = [name_for(0, hud[HUD_DIGIT0 + d]) for d in range(10)]
stones = [name_for(2, hud[STONE0 + k]) for k in range(3)]
stars = [[name_for(z, hud[STAR_TILES + k]) for k in range(24)] for z in range(3)]


def zone_of_row(r):
    return (r + 1) >> 3


def tile_of_id(i):
    if i == 0 or i >= len(lut) or lut[i] == 65535:
        return EMPTY
    return stiles[lut[i]]


# pokes that can change the map (stage 1): (row, id)
poke_rows = set()
if ST == 1:
    poke_rows |= {(0, 189), (0, 1), (1, 1), (10, 600), (11, 610), (10, 601), (11, 611)}
    tabs = [(3, [763, 1, 1]), (16, [1, 1, 853]), (4, [764] + [1] * 12 + [854]), (6, [1] * 10),
            (6, [766, 776, 786, 1, 1, 1, 1, 836, 846, 856]), (6, [767, 777, 787, 797, 807, 817, 827, 837, 847, 857]),
            (6, [768, 778, 788, 798, 808, 818, 828, 838, 848, 858]), (6, [769, 779, 789, 799, 809, 819, 829, 839, 849, 859])]
    for r0, ids in tabs:
        for k, i in enumerate(ids):
            poke_rows.add((r0 + k, i))

names = bytearray(22 * COLS)              # row-major
for r in range(22):
    z = zone_of_row(r)
    for c in range(COLS):
        names[r * COLS + c] = name_for(z, tile_of_id(mp[c * 22 + r]))
zlut = bytearray(3 * 1024)
for (r, i) in sorted(poke_rows):
    z = zone_of_row(r)
    zlut[z * 1024 + i] = name_for(z, tile_of_id(i))
# every id already present in a zone is valid there too
for r in range(22):
    z = zone_of_row(r)
    for c in range(COLS):
        i = mp[c * 22 + r]
        zlut[z * 1024 + i] = names[r * COLS + c]

for z in range(3):
    (OUT / f's{ST}_z{z}_pat.bin').write_bytes(b''.join(zpat[z]))
    (OUT / f's{ST}_z{z}_col.bin').write_bytes(b''.join(zcol[z]))
(OUT / f's{ST}_names.bin').write_bytes(bytes(names))
(OUT / f's{ST}_zlut.bin').write_bytes(bytes(zlut))

# ------------------------------------------------------------------ sprites
td, pcs, gfx, index = A.sprites(ST if ST <= 6 else 1)
cells = {}       # (pattern32, colors16) -> id
cell_list = []
chr_cells = []   # per gfx: list of (dx, dy, cellid, cc)


def add_cell(pat, colr):
    key = (pat, colr)
    if key not in cells:
        cells[key] = len(cell_list); cell_list.append(key)
    return cells[key]


def mk16(px, ox, oy, sel):
    """16x16 block at (ox,oy): pattern of pixels where sel(colour) ; per-line colour = most common selected"""
    pat = bytearray(32); colr = bytearray(16); n = 0
    for y in range(16):
        cnt = Counter()
        for x in range(16):
            c = px.get((ox + x, oy + y), 0)
            if c and sel(y, c):
                cnt[c] += 1
        if not cnt:
            continue
        lc = cnt.most_common(1)[0][0]
        colr[y] = lc
        for x in range(16):
            c = px.get((ox + x, oy + y), 0)
            if c and sel(y, c):
                n += 1
                if x < 8:
                    pat[y] |= 0x80 >> x
                else:
                    pat[16 + y] |= 0x80 >> (x - 8)
    return bytes(pat), bytes(colr), n


layer2_pixels = 0
for gi, g in enumerate(gfx):
    px = A.render_chr(td, pcs, g)
    out = []
    if px:
        xs = [p[0] for p in px]; ys = [p[1] for p in px]
        x0, y0, x1, y1 = min(xs), min(ys), max(xs), max(ys)
        for oy in range(y0, y1 + 1, 16):
            for ox in range(x0, x1 + 1, 16):
                # layer A: per line, the most frequent colour
                linec = {}
                for y in range(16):
                    cnt = Counter(px[(ox + x, oy + y)] for x in range(16) if (ox + x, oy + y) in px)
                    if cnt:
                        linec[y] = cnt.most_common(1)[0][0]
                pa, ca, na = mk16(px, ox, oy, lambda y, c: c == linec.get(y))
                if na == 0:
                    continue
                out.append((ox, oy, add_cell(pa, ca), 0))
                pb, cb, nb = mk16(px, ox, oy, lambda y, c: c != linec.get(y))
                if nb >= 6:
                    out.append((ox, oy, add_cell(pb, cb), 1))
                    layer2_pixels += nb
    chr_cells.append(out)

# chr -> gfx+1 (byte), gfx -> (count, offset into cell-entry list)
chr2g = bytearray(2200)
for c in range(2200):
    if index[c] != 65535:
        chr2g[c] = index[c] + 1
ent = bytearray(); gtab = bytearray()
for lst in chr_cells:
    gtab += bytes([len(lst)]) + (len(ent) // 6).to_bytes(2, 'little')
    for (dx, dy, cid, cc) in lst:
        ent += (dx & 0xFFFF).to_bytes(2, 'little') + bytes([dy & 0xFF]) + cid.to_bytes(2, 'little') + bytes([cc])
cpat = b''.join(p for p, c in cell_list)
ccol = b''.join(c for p, c in cell_list)
(OUT / f's{ST}_chr2g.bin').write_bytes(bytes(chr2g))
(OUT / f's{ST}_gtab.bin').write_bytes(bytes(gtab))
(OUT / f's{ST}_gent.bin').write_bytes(bytes(ent))
(OUT / f's{ST}_cpat.bin').write_bytes(cpat)
(OUT / f's{ST}_ccol.bin').write_bytes(ccol)

inc = [f'; generated by tools/v4/gen_video.py stage {ST}']
for z in range(3):
    inc.append(f'S{ST}_Z{z}_N equ {len(zpat[z])}')
inc.append(f'S{ST}_CELLS equ {len(cell_list)}')
inc.append(f'S{ST}_GENT_BYTES equ {len(ent)}')
inc.append('hud_template_names: db ' + ','.join(map(str, hud_template)))
inc.append('hud_digit_names: db ' + ','.join(map(str, hud_digits)))
inc.append('stone_names: db ' + ','.join(map(str, stones)))
for z in range(3):
    inc.append(f'star_names_z{z}: db ' + ','.join(map(str, stars[z])))
(OUT / f's{ST}_video.inc').write_text('\n'.join(inc) + '\n')
print(json.dumps({'zones': [len(x) for x in zpat], 'cells': len(cell_list), 'cell_bytes': len(cpat) + len(ccol),
                  'gent': len(ent), 'gfx': len(gfx), 'layer2_pixels': layer2_pixels}))
