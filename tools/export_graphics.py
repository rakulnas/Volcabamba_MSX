#!/usr/bin/env python3
"""Export every Volcabamba graphic, ordered, from SOURCE + build outputs.

  python3 tools/export_graphics.py OUTDIR [--screens CAPTURE_DIR]

Run after ./build.sh.  Produces:
  01_spritesheets_originales   original PC sheets (g_chara*, g_demo, g_msx)
  02_sprites_originales        every original sprite cut from chr_table.json (+ CSV index)
  03_sprites_MSX               the 64 SCREEN 4/2 sprite patterns in the ROM + per-object PNGs
  04_tilesets                  original stage sheets + the 3 VDP pattern zones per stage (MSX2, MSX1)
  05_mapas                     per stage: original map, MSX2 map, MSX1 map, foreground, background, collision
  06_pantallas                 (with --screens) emulator VRAM captures rendered for MSX2 and MSX1
  07_pantallas_originales      original reference screens (title, AREA cards, menus)
"""
from pathlib import Path
import csv, json, re, runpy, shutil, sys
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / 'generated'; REF = ROOT / 'reference'; CAN = ROOT / 'res' / 'canonical'
ORIG = REF / 'original_full'
OUT = Path(sys.argv[1]); OUT.mkdir(parents=True, exist_ok=True)

def msx2_palette():
    b = (GEN / 'palette.bin').read_bytes()
    return [((b[2*i] >> 4 & 7) * 255 // 7, (b[2*i+1] & 7) * 255 // 7, (b[2*i] & 7) * 255 // 7) for i in range(16)]
PAL2 = msx2_palette()
TMS = [(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),
       (252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
inc = (GEN / 'msx1_tables.inc').read_text()
LUT = [int(x) for x in re.findall(r'\d+', inc.split('msx1_color_lut:')[1])][:256]

def bmp_png(src, dst):
    Image.open(src).convert('RGB').save(dst)

# ---------------------------------------------------------------- 01 / 02
d1 = OUT / '01_spritesheets_originales'; d1.mkdir(exist_ok=True)
sheets = {}
for f in sorted(ORIG.glob('g_*.bmp')):
    bmp_png(f, d1 / (f.stem + '.png')); sheets[f.stem] = Image.open(f).convert('RGB')
d2 = OUT / '02_sprites_originales'; d2.mkdir(exist_ok=True)
chr_ = json.load(open(REF / 'chr_table.json'))
with open(d2 / 'indice_chr.csv', 'w', newline='') as fh:
    w = csv.writer(fh); w.writerow(['chr', 'hoja', 'x', 'y', 'w', 'h', 'hit', 'opaco', 'archivo'])
    for k in sorted(chr_['pats'], key=int):
        p = chr_['pats'][k]
        sh = sheets.get(p['sheet'])
        if sh is None or p['w'] <= 0 or p['h'] <= 0: continue
        im = sh.crop((p['x'], p['y'], p['x'] + p['w'], p['y'] + p['h'])).convert('RGBA')
        if not p.get('opq'):
            im.putdata([(r, g, b, 0) if (r, g, b) == (0, 0, 0) else (r, g, b, 255) for r, g, b, a in im.getdata()])
        sub = d2 / p['sheet']; sub.mkdir(exist_ok=True)
        name = f'chr{int(k):03d}_{p["w"]}x{p["h"]}.png'
        im.save(sub / name)
        w.writerow([k, p['sheet'], p['x'], p['y'], p['w'], p['h'], p.get('hit'), p.get('opq'), f'{p["sheet"]}/{name}'])

# ---------------------------------------------------------------- 03 sprites MSX
d3 = OUT / '03_sprites_MSX'; (d3 / 'por_objeto').mkdir(parents=True, exist_ok=True)
sp = (GEN / 'sprite_patterns.bin').read_bytes()
cell = 16 * 4 + 12
sheet = Image.new('RGB', (8 * cell, 8 * cell), (24, 24, 40)); dr = ImageDraw.Draw(sheet)
for n in range(len(sp) // 32):
    pat = sp[n*32:(n+1)*32]
    x0, y0 = (n % 8) * cell + 6, (n // 8) * cell + 10
    dr.text((x0, y0 - 10), f'{n:02d}', fill=(255, 255, 0))
    for y in range(16):
        for x in range(16):
            byte = pat[(x // 8) * 16 + y]
            on = byte & (0x80 >> (x & 7))
            dr.rectangle((x0 + x*4, y0 + y*4, x0 + x*4 + 3, y0 + y*4 + 3), fill=(255, 255, 255) if on else (48, 48, 64))
sheet.save(d3 / 'sprites_ROM_64_patrones_16x16.png')
cats = [('jugador', ('player',)), ('disparos', ('shot',)), ('enemigos', ('enemy', 'popcorn', 'wasp', 'escort', 'volca_stone')),
        ('jefes', ('sentinel', 'laser')), ('nodriza_prologo', ('mother', 'hangar', 'flame')),
        ('hud_textos', ('hud', 'font', 'caution', 'arrow', 'menu', 'options')), ('fondos', ('stars', 'stage', 'title', 'area'))]
for src in sorted(set(CAN.glob('*.png')) | set((ORIG / 'gfx_md').glob('*.png'))):
    cat = next((c for c, keys in cats if any(src.stem.startswith(k) for k in keys)), 'otros')
    (d3 / 'por_objeto' / cat).mkdir(exist_ok=True)
    shutil.copy(src, d3 / 'por_objeto' / cat / src.name)

# ---------------------------------------------------------------- 04 / 05 stage data
ns = runpy.run_path(str(ROOT / 'tools' / 'pack_full_game.py'))
build_stage, stage_tile_image = ns['build_stage'], ns['stage_tile_image']
FORIG = ns['FORIG']
d4 = OUT / '04_tilesets'; d4.mkdir(exist_ok=True)
d5 = OUT / '05_mapas'; d5.mkdir(exist_ok=True)
for f in sorted(FORIG.glob('g_stg*.bmp')):
    bmp_png(f, d4 / (f.stem + '_original.png'))

def tile_rgb(patt, cols, t, pal, msx1):
    out = []
    for y in range(8):
        p, c = patt[t*8 + y], cols[t*8 + y]
        if msx1: c = LUT[c]
        fg, bg = pal[c >> 4], pal[c & 15]
        out.append([fg if p & (0x80 >> x) else bg for x in range(8)])
    return out

for n in range(1, 7):
    st = build_stage(n); cols, rows = st['cols'], st['rows']
    d = d5 / f'fase{n}'; d.mkdir(exist_ok=True)
    # tilesets: 3 VDP pattern zones (rows 0-7, 8-15, 16-23 of the screen)
    for label, pal, m1 in (('MSX2', PAL2, False), ('MSX1', TMS, True)):
        ts = Image.new('RGB', (32 * 9, 3 * (8 * 9 + 12)), (40, 40, 40)); dt = ImageDraw.Draw(ts)
        for z in range(3):
            dt.text((2, z * (8 * 9 + 12)), f'zona {z} ({st["counts"][z]} tiles)', fill=(255, 255, 0))
            for t in range(len(st['patt'][z]) // 8):
                tl = tile_rgb(st['patt'][z], st['colors'][z], t, pal, m1)
                x0, y0 = (t % 32) * 9, z * (8 * 9 + 12) + 12 + (t // 32) * 9
                for y in range(8):
                    for x in range(8): ts.putpixel((x0 + x, y0 + y), tl[y][x])
        ts.save(d4 / f'fase{n}_tiles_{label}.png')
    # collision attributes
    off = st['collision_offsets']; rle = st['collision_rle']
    attr = [[0] * cols for _ in range(rows)]
    for r in range(rows):
        o = off[2*r] | off[2*r+1] << 8; c = 0
        while rle[o]:
            for i in range(rle[o]): attr[r][c + i] = rle[o+1]
            c += rle[o]; o += 2
    full = {k: Image.new('RGB', (cols * 8, rows * 8)) for k in ('MSX2', 'MSX1')}
    fg = Image.new('RGBA', (cols * 8, rows * 8), (0, 0, 0, 0)); bg = fg.copy()
    for r in range(rows):
        z = (1 + r) // 8
        for c in range(cols):
            t = st['names'][r * cols + c]
            for label, pal, m1 in (('MSX2', PAL2, False), ('MSX1', TMS, True)):
                tl = tile_rgb(st['patt'][z], st['colors'][z], t, pal, m1)
                for y in range(8):
                    for x in range(8): full[label].putpixel((c*8 + x, r*8 + y), tl[y][x])
            tgt = fg if attr[r][c] in (1, 2, 4, 5) else bg
            tgt.paste(full['MSX2'].crop((c*8, r*8, c*8 + 8, r*8 + 8)), (c*8, r*8))
    full['MSX2'].save(d / f'fase{n}_mapa_MSX2.png'); full['MSX1'].save(d / f'fase{n}_mapa_MSX1.png')
    fg.save(d / f'fase{n}_foreground_colision.png'); bg.save(d / f'fase{n}_background_decorado.png')
    COLS = {0: (0, 0, 0), 1: (220, 60, 60), 2: (240, 160, 0), 3: (60, 120, 220), 4: (180, 0, 180), 5: (255, 255, 0)}
    cm = Image.new('RGB', (cols, rows))
    for r in range(rows):
        for c in range(cols): cm.putpixel((c, r), COLS.get(attr[r][c], (255, 255, 255)))
    cm.resize((cols * 8, rows * 8), Image.NEAREST).save(d / f'fase{n}_mapa_colision.png')
    # original map at source resolution (16 px tiles)
    cfile = REF / 'fullgame' / 'gen' / f'gen_stage{n}.c'
    mp = ns['parse_c_array'](cfile, f'stage{n}_map_rom')
    sh = Image.open(FORIG / f'g_stg{5 if n == 6 else n}.bmp').convert('RGB')
    om = Image.new('RGB', (cols * 16, rows * 16))
    for c in range(cols):
        for r in range(rows):
            tid = mp[c * rows + r]
            if tid <= 0: continue
            row_, col_ = tid // 10, tid % 10
            if tid > 299:
                row_ -= 30; col_ += 11
                if tid > 599: row_ -= 30; col_ += 11
            om.paste(sh.crop((col_*16, row_*16, col_*16 + 16, row_*16 + 16)), (c*16, r*16))
    om.save(d / f'fase{n}_mapa_original_PC.png')
    print(f'fase {n}: {cols} columnas, tiles {st["counts"]}')

# ---------------------------------------------------------------- 06 screens from captures
if '--screens' in sys.argv:
    sys.path.insert(0, str(ROOT / 'tools' / 'emu'))
    from render_vram import render
    caps = Path(sys.argv[sys.argv.index('--screens') + 1])
    sel = json.loads((caps / 'seleccion.json').read_text())
    d6 = OUT / '06_pantallas'
    for label in ('MSX2_MSX2plus_turboR', 'MSX1', 'comparativa_MSX2_vs_MSX1'):
        (d6 / label).mkdir(parents=True, exist_ok=True)
    for i, (name, c2, c1) in enumerate(sel):
        a = render(str(caps / (c2 + '.bin')), scale=2); b = render(str(caps / (c1 + '.bin')), scale=2)
        a.save(d6 / 'MSX2_MSX2plus_turboR' / f'{i+1:02d}_{name}.png'); b.save(d6 / 'MSX1' / f'{i+1:02d}_{name}.png')
        cmp_ = Image.new('RGB', (1024 + 8, 384), (60, 60, 60)); cmp_.paste(a, (0, 0)); cmp_.paste(b, (520, 0))
        cmp_.save(d6 / 'comparativa_MSX2_vs_MSX1' / f'{i+1:02d}_{name}.png')

# ---------------------------------------------------------------- 07 original screens
d7 = OUT / '07_pantallas_originales'; d7.mkdir(exist_ok=True)
for f in sorted((REF / 'fullgame' / 'gfx').glob('*.png')) + [CAN / 'title_original_clean.png']:
    shutil.copy(f, d7 / f.name)
for f in sorted((ORIG / 'gfx_md').glob('*')):
    if f.stem.startswith(('menu_', 'options_', 'area', 'title')): shutil.copy(f, d7 / f.name)
print('OK', OUT)
