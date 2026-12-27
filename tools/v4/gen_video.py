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
COLS = {1: 504, 2: 856, 3: 514, 4: 525, 5: 424, 6: 34, 7: 34}[ST]
MS = 1 if ST == 7 else ST          # 7 = ending: black playfield, ending sprite set (spr7)
f = f'gen_stage{MS}.c'
lut = A.arr(f, f'stage{MS}_tile_lut')
mp = A.arr(f, f'stage{MS}_map_rom') if ST != 7 else [0] * (COLS * 22)
stiles = A.tiles(f, f'stage{MS}_tile_data')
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


def dec8(pat, col):
    out = []
    for y in range(8):
        fg, bg = col[y] >> 4, col[y] & 15
        for x in range(8):
            out.append(fg if pat[y] & (0x80 >> x) else bg)
    return out


attr = A.arr(f, f'stage{MS}_attr')
mother_t = A.tiles('gen_mother.c', 'mother_tile_data')
mother_m = [A.arr('gen_mother.c', f'mother_map{v}') for v in range(5)]
EMPTY = [[0] * 8 for _ in range(8)]


def zone_of_row(r):
    return (r + 1) >> 3


def tile_of_id(i):
    if i == 0 or i >= len(lut) or lut[i] == 65535:
        return EMPTY
    return stiles[lut[i]]


class TileSet:
    def __init__(self):
        self.zones = [dict() for _ in range(3)]
        self.pat = [[] for _ in range(3)]; self.col = [[] for _ in range(3)]
        self.hip = [bytearray(256) for _ in range(3)]
        for z in range(3):
            self.name(z, EMPTY)
        self.hud_template = [self.name(0, hud[HUD_TEMPLATE + x]) for x in range(30)]
        self.hud_digits = [self.name(0, hud[HUD_DIGIT0 + d]) for d in range(10)]
        self.stones = [self.name(2, hud[STONE0 + k]) for k in range(3)]
        if ST in (1, 6):          # AREA-1 starfield; AREA-6 boss phase stars (draw_vertical_background)
            self.stars = [[self.name(z, hud[STAR_TILES + k]) for k in range(24)] for z in range(3)]
        else:                                # starfield is AREA-1 only
            self.stars = [[0] * 24 for z in range(3)]
        self.remap = [dict() for _ in range(3)]
        self.lossy = 0

    def reduce(self, z, counts, cap_total=256):
        """counts: Counter(tile key -> weight) wanted in zone z. When more than fit, keep the heaviest exactly and
        map the rest to the closest kept tile (pixel colour mismatches)."""
        want = [k for k, _ in counts.most_common() if k not in self.zones[z]]
        cap = min(256, cap_total) - len(self.zones[z])
        if len(want) <= cap: return
        keep = want[:cap]; drop = want[cap:]
        pool = keep + [enc8(EMPTY)]
        dk = {k: dec8(*k) for k in pool}
        for k in drop:
            d = dec8(*k)
            self.remap[z][k] = min(pool, key=lambda q: sum(a != b for a, b in zip(dk[q], d)))
        self.lossy += len(drop)

    def name(self, z, tile, hard=None):
        key = enc8(tile)
        key = self.remap[z].get(key, key) if hasattr(self, 'remap') else key
        if key not in self.zones[z]:
            if len(self.zones[z]) >= 256:
                if hard != 'hull':
                    raise SystemExit(f'zone {z} overflow ({hard})')
                # full: reuse the closest existing tile (pixel-colour mismatches)
                self.approx = getattr(self, 'approx', 0) + 1
                want = dec8(*key)
                best = min([kv for kv in self.zones[z].items() if kv[0][0] != 'anim'], key=lambda kv: sum(a != b for a, b in zip(dec8(*kv[0]), want)))
                return best[1]
            self.zones[z][key] = len(self.zones[z]); self.pat[z].append(key[0]); self.col[z].append(key[1])
        return self.zones[z][key]

    def anim_slot(self, z, i):
        key = ('anim', i)
        if key not in self.zones[z]:
            p_, c_ = enc8(tile_of_id(i))
            self.zones[z][key] = len(self.zones[z]); self.pat[z].append(p_); self.col[z].append(c_)
        return self.zones[z][key]

    def names_for(self, c0, c1):
        out = bytearray(22 * (c1 - c0))
        for r in range(22):
            z = zone_of_row(r)
            for c in range(c0, c1):
                i = mp[c * 22 + r]
                n = self.anim_slot(z, i) if i in ANIM else self.name(z, tile_of_id(i), 'map')
                out[r * (c1 - c0) + (c - c0)] = n
                if i < len(attr) and attr[i] >= 3:
                    self.hip[z][n] = 1
        return out

    def hull_grid(self, v, z, rows):
        g = bytearray(34 * 17)
        for r in rows:
            for c in range(34):
                g[r * 34 + c] = self.name(z, mother_t[mother_m[v][r * 34 + c]], 'hull')
        return g

    def write(self, tag):
        for z in range(3):
            (OUT / f's{ST}{tag}_z{z}_pat.bin').write_bytes(b''.join(self.pat[z]))
            (OUT / f's{ST}{tag}_z{z}_col.bin').write_bytes(b''.join(self.col[z]))
        (OUT / f's{ST}{tag}_hip.bin').write_bytes(b''.join(bytes(h) for h in self.hip))


# animated map tiles (FIX23 map_attr_word): AREA-3 ids >= 830 + {0,3,6,3}[anim16/4]; AREA-4 ids >= 850 + 10
ANIM_TH = {3: 830, 4: 850}.get(ST)
ANIM_FR = {3: (0, 3, 6), 4: (0, 10)}.get(ST)
ANIM = {i for i in mp if i >= ANIM_TH} if ANIM_TH else set()
# set A: the whole stage (pokes recorded from the PC oracle: gen/sN_pokes.txt = row id)
SA = TileSet()
pk = OUT / f's{ST}_pokes.txt'
poked = sorted({tuple(map(int, l.split())) for l in pk.read_text().split('\n') if l.strip()}) if pk.exists() else []
# AREA-5/6 vertical background (plane B in FIX23): 23 tiles drawn into empty cells, table per zone
BG = ST in (5, 6)
if BG:
    bgt = A.tiles('gen_background.c', 'background_tile_data')
    bgm = A.arr('gen_background.c', 'background_map')
    bgz = bytearray()
    for z in range(3):
        nm = [SA.name(z, bgt[k & 0x7FF]) if (k & 0x7FF) else 0 for k in range(len(bgt))]
        bgz += bytes(nm[bgm[i] & 0x7FF] if (bgm[i] & 0x7FF) < len(bgt) else 0 for i in range(704))
anim_pairs = sorted({(zone_of_row(r), mp[c * 22 + r]) for c in range(COLS) for r in range(22) if mp[c * 22 + r] in ANIM})
for z, i in anim_pairs: SA.anim_slot(z, i)
cnts = []
for z in range(3):
    cnt = Counter()
    for r in range(22):
        if zone_of_row(r) != z: continue
        for c in range(COLS):
            if mp[c * 22 + r] not in ANIM: cnt[enc8(tile_of_id(mp[c * 22 + r]))] += 1
    for (r, i) in poked:        # poked tiles in the zones where the PC put them
        if zone_of_row(r) == z: cnt[enc8(tile_of_id(i))] += 40
    cnts.append(cnt)
# the video bank holds the 3 pattern+colour sets plus the sprite tables; budget refined by re-running on overflow
import os
TILE_BUDGET = int(os.environ.get('V4_TILE_BUDGET', '768'))
wants = [len(SA.zones[z]) + len([k for k in cnts[z] if k not in SA.zones[z]]) for z in range(3)]
if sum(wants) > TILE_BUDGET:
    caps = [max(len(SA.zones[z]), min(256, TILE_BUDGET * wants[z] // sum(wants))) for z in range(3)]
else:
    caps = [256] * 3
for z in range(3):
    SA.reduce(z, cnts[z], caps[z])
names = SA.names_for(0, COLS)
poke_rows = set()
if ST == 1:
    poke_rows |= {(0, 189), (0, 1), (1, 1), (10, 600), (11, 610), (10, 601), (11, 611)}
    tabs = [(3, [763, 1, 1]), (16, [1, 1, 853]), (4, [764] + [1] * 12 + [854]), (6, [1] * 10),
            (6, [766, 776, 786, 1, 1, 1, 1, 836, 846, 856]), (6, [767, 777, 787, 797, 807, 817, 827, 837, 847, 857]),
            (6, [768, 778, 788, 798, 808, 818, 828, 838, 848, 858]), (6, [769, 779, 789, 799, 809, 819, 829, 839, 849, 859])]
    for r0, ids in tabs:
        for k, i in enumerate(ids):
            poke_rows.add((r0 + k, i))
if ST == 2:
    # label_610/613 gates (rows 8..12)
    for ids in ([138, 139, 148, 149], [128, 129, 158, 159], [118, 119, 168, 169], [108, 109, 178, 179], [98, 99, 188, 189], [0]):
        for i in ids:
            for r in range(8, 13):
                poke_rows.add((r, i))
for (r, i) in poked:
    poke_rows.add((r, i))
zlut = bytearray(3 * 1024)
for (r, i) in sorted(poke_rows):
    z = zone_of_row(r)
    zlut[z * 1024 + i] = SA.name(z, tile_of_id(i), 'poke')
for r in range(22):
    z = zone_of_row(r)
    for c in range(COLS):
        zlut[z * 1024 + mp[c * 22 + r]] = names[r * COLS + c]
for (r, i) in poked:            # other zones: exact while there is room, else the closest tile
    for z in range(3):
        key = enc8(tile_of_id(i)); key = SA.remap[z].get(key, key)
        if key in SA.zones[z]: zlut[z * 1024 + i] = SA.zones[z][key]
        elif len(SA.zones[z]) < caps[z]: zlut[z * 1024 + i] = SA.name(z, tile_of_id(i), 'poke')
        else:
            d = dec8(*key)
            best = min([kv for kv in SA.zones[z].items() if kv[0][0] != 'anim'], key=lambda kv: sum(a != b for a, b in zip(dec8(*kv[0]), d)))
            zlut[z * 1024 + i] = best[1]
if ST == 7:   # ending screens baked into tiles: 5 x 22 rows x 32 names -> s7_endimg.bin
    from PIL import Image
    t7, p7, g7, i7 = A.sprites(7)
    MSXRGB = [(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),
              (252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
    def canvas(): return {}
    def put(cv, g, x, y):
        sx, sy = (x >> 1) - 32, (y >> 1) - 24 - 8
        for (px_, py_), c in A.render_chr(t7, p7, g7[i7[g]]).items():
            cv[(sx + px_, sy + py_)] = c
    def box(cv, x0, y0, x1, y1, c):
        for yy in range((y0 >> 1) - 32, (y1 >> 1) - 32):
            for xx in range((x0 >> 1) - 32, (x1 >> 1) - 32):
                cv[(xx, yy)] = c
    def prompt(cv):
        im = Image.open(ROOT / 'reference' / 'original_full' / 'g_msx.bmp').convert('RGB').crop((0, 288, 224, 304))
        for yy in range(8):
            for xx in range(112):
                rgb = im.getpixel((xx * 2, yy * 2))
                if rgb == (0, 0, 0): continue
                c = min(range(2, 16), key=lambda k: sum((a - b) ** 2 for a, b in zip(MSXRGB[k], rgb)))
                cv[(72 + xx, 152 + yy)] = c
    imgs = []
    cv = canvas(); put(cv, 2108, 200, 112); put(cv, 2109, 216, 208); put(cv, 2110, 120, 304); imgs.append(cv)
    cv = canvas(); put(cv, 2111, 304, 144); imgs.append(cv)
    cv = canvas(); put(cv, 2112, 304, 144); imgs.append(cv)
    cv = canvas(); box(cv, 160, 120, 480, 328, 14); put(cv, 2114, 176, 256); put(cv, 2113, 192, 184); base4 = dict(cv)
    prompt(cv); imgs.append(cv); imgs.append(base4)
    blob = bytearray()
    for cv in imgs:
        for r in range(22):
            z = zone_of_row(r)
            for c in range(32):
                tile = [[cv.get((c * 8 + x, r * 8 + y), 0) for x in range(8)] for y in range(8)]
                blob.append(SA.name(z, tile, 'ending'))
    for z in range(3):     # bonus digits on rows 6 / 12 / 18 (zones 0 / 1 / 2)
        blob += bytes(SA.name(z, hud[HUD_DIGIT0 + d]) for d in range(10))
    (OUT / 's7_endimg.bin').write_bytes(bytes(blob))
SA.write('a')
(OUT / f's{ST}_names.bin').write_bytes(bytes(names))
(OUT / f's{ST}_zlut.bin').write_bytes(bytes(zlut))
for z in range(3):   # compatibility names used by main.asm
    (OUT / f's{ST}_z{z}_pat.bin').write_bytes(b''.join(SA.pat[z]))
    (OUT / f's{ST}_z{z}_col.bin').write_bytes(b''.join(SA.col[z]))
hud_template, hud_digits, stones, stars = SA.hud_template, SA.hud_digits, SA.stones, SA.stars
zpat = SA.pat


def hull_rows_by_zone(seq):
    """seq: list of (y0, h) -> per screen zone, the hull map rows that can appear there"""
    rz = [set(), set(), set()]
    for (y0, h) in seq:
        ty0 = (y0 - 8) // 16
        for r in range(h):
            if 0 <= ty0 + r < 17 and r < 22:
                rz[zone_of_row(r)].add(ty0 + r)
    return rz


hull_info = {}
if ST == 1:
    # intro (label_593): intro_my 168 -> 264, versions 0..4 ; scroll 0..16 -> columns 0..47
    seq = [(my, min(17, (272 - my + 15) // 16)) for my in range(168, 265, 16)]
    SB = TileSet(); nb = SB.names_for(0, 48)
    rz = hull_rows_by_zone(seq)
    gb = [[SB.hull_grid(v, z, rz[z]) for z in range(3)] for v in range(5)]
    SB.write('b')
    (OUT / f's{ST}b_names.bin').write_bytes(bytes(nb))
    (OUT / f's{ST}b_hull.bin').write_bytes(b''.join(bytes(g) for vv in gb for g in vv))
    # downed mothership (label_597): fall_x 32.., fall_y 264 -> ; scroll 119..131 -> columns 119..162
    fx, fy, seq = 32, 264, []
    for t in range(200):
        m = t % 6
        if m in (0, 3): fx += 16
        if m == 2: fy = max(0, fy - 16)
        if 544 - fx <= 16: break
        seq.append((fy, min(17, (272 - fy + 15) // 16)))
    # fall sets split by scroll column (fall_t advances 8 per column from column 119); rows with +-8 tick margin
    FALL_PHASES = [(119, 122), (123, 126), (127, 131)]
    fall_sets = []
    for k, (s0, s1) in enumerate(FALL_PHASES):
        S = TileSet(); nn = S.names_for(s0, s1 + 32)
        t0 = max(0, (s0 - 119) * 8 - 8); t1 = min(len(seq), (s1 - 119 + 1) * 8 + 8)
        rz = hull_rows_by_zone(seq[t0:t1])
        gg = [S.hull_grid(0, z, rz[z]) for z in range(3)]
        tag = 'cde'[k]
        S.write(tag)
        (OUT / f's{ST}{tag}_names.bin').write_bytes(bytes(nn))
        (OUT / f's{ST}{tag}_hull.bin').write_bytes(b''.join(bytes(g) for g in gg))
        fall_sets.append(S)
    SC, SD, SE = fall_sets
    hull_info = {k: [len(x) for x in S.pat] for k, S in zip('BCDE', (SB, SC, SD, SE))}
    hull_info['approx'] = [getattr(x, 'approx', 0) for x in (SB, SC, SD, SE)]

# ------------------------------------------------------------------ sprites
td, pcs, gfx, index = A.sprites(ST)
items = [(td, pcs, g) for g in gfx]
if ST == 5:     # AREA-5 sentinel forms (chr 180 / 429) come from their own sets (FIX23 put_gfx: spr8 / spr9)
    for c, n in ((180, 8), (429, 9)):
        t8, p8, g8, _ = A.sprites(n)
        index[c] = len(items); items.append((t8, p8, g8[0]))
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
for gi, (tdx, pcx, g) in enumerate(items):
    px = A.render_chr(tdx, pcx, g)
    # black (colour 1) only shows on the black playfield as nothing: drop it so sprites need fewer layers
    px = {k: v for k, v in px.items() if v != 1}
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
if BG:
    assert len(cpat) <= 0x3700, len(cpat)
    cpat = cpat + b'\0' * (0x3700 - len(cpat)) + bytes(bgz)
(OUT / f's{ST}_cpat.bin').write_bytes(cpat)
# MSX1 (sprite mode 1): one colour per cell = most frequent line colour, table at ccol bank offset 0x3E00
cdom = bytearray()
for p_, c_ in cell_list:
    cnt = Counter(x & 15 for x in c_ if x & 15)
    cdom.append(cnt.most_common(1)[0][0] if cnt else 15)
assert len(ccol) <= 0x3E00 and len(cdom) <= 0x200
ccol = ccol + b'\0' * (0x3E00 - len(ccol)) + bytes(cdom)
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
print(json.dumps({'lossy': SA.lossy, 'hull_sets': hull_info, 'zones': [len(x) for x in zpat], 'cells': len(cell_list), 'cell_bytes': len(cpat) + len(ccol),
                  'gent': len(ent), 'gfx': len(gfx), 'layer2_pixels': layer2_pixels}))

# ------------------------------------------------------------------ stage bank blobs
import struct
def vid_blob():
    hdr = bytearray(0xA0)
    body = bytearray()
    parts = [b''.join(SA.pat[0]), b''.join(SA.pat[1]), b''.join(SA.pat[2]),
             b''.join(SA.col[0]), b''.join(SA.col[1]), b''.join(SA.col[2]), bytes(chr2g), bytes(gtab), bytes(ent)]
    addrs = []
    for part in parts:
        addrs.append(0x80A0 + len(body)); body += part
    for k in range(6):
        struct.pack_into('<HH', hdr, k * 4, addrs[k], len(parts[k]))
    struct.pack_into('<HHH', hdr, 0x18, addrs[6], addrs[7], addrs[8])
    hudblk = bytes(SA.hud_template) + bytes(SA.hud_digits) + bytes(SA.stones) + b''.join(bytes(x) for x in SA.stars)
    assert len(hudblk) == 115
    hdr[0x20:0x20 + 115] = hudblk
    blob = bytes(hdr) + bytes(body)
    if len(blob) > 0x4000:
        nb = TILE_BUDGET - (len(blob) - 0x4000 + 15) // 16 - 1
        print('video bank overflow, retrying with tile budget', nb, file=sys.stderr)
        os.execvpe(sys.executable, [sys.executable] + sys.argv, dict(os.environ, V4_TILE_BUDGET=str(nb)))
    return blob
(OUT / f's{ST}_vidbank.bin').write_bytes(vid_blob())
n1 = b''.join(names[r * COLS:(r + 1) * COLS] for r in range(11))
n2 = b''.join(names[r * COLS:(r + 1) * COLS] for r in range(11, 22))
assert len(n2) <= 0x3000
at = bytearray()
if anim_pairs:
    at += bytes([len(anim_pairs), len(ANIM_FR)])
    for z, i in anim_pairs:
        at += bytes([z, SA.zones[z][('anim', i)]])
        for f in ANIM_FR:
            p_, c_ = enc8(tile_of_id(i + f)); at += p_ + c_
else:
    at += bytes([0, 0])
assert len(n1) <= 0x3000 and len(at) <= 0x1000
(OUT / f's{ST}_n1bank.bin').write_bytes(n1 + b'\0' * (0x3000 - len(n1)) + bytes(at))
(OUT / f's{ST}_n2bank.bin').write_bytes(n2 + b'\0' * (0x3000 - len(n2)) + bytes(zlut))
