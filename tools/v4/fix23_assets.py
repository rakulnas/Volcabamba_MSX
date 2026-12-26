"""Load FIX23 generated assets (MD native resolution = MSX native resolution)."""
import re
from pathlib import Path
GEN = Path(__file__).resolve().parents[2] / 'reference' / 'fix23_src' / 'gen'
_cache = {}

def _text(f):
    if f not in _cache:
        _cache[f] = (GEN / f).read_text()
    return _cache[f]

def arr(f, name):
    m = re.search(rf'{re.escape(name)}\s*\[[^\]]*\]\s*=\s*\{{(.*?)\}};', _text(f), re.S)
    if not m:
        raise KeyError(name)
    body = re.sub(r'/\*.*?\*/', '', m.group(1), flags=re.S)
    return [int(x, 0) for x in re.findall(r'-?0x[0-9A-Fa-f]+|-?\d+', body)]

def palette():
    p = arr('gen_palette.c', 'msx_palette')
    out = []
    for w in p:
        r = (w >> 1) & 7; g = (w >> 5) & 7; b = (w >> 9) & 7
        out.append((r, g, b))
    return out

def tiles(f, name):
    """u32 tile data -> list of 8x8 index grids"""
    d = arr(f, name)
    t = []
    for i in range(0, len(d), 8):
        rows = []
        for y in range(8):
            w = d[i + y]
            rows.append([(w >> (28 - 4 * x)) & 15 for x in range(8)])
        t.append(rows)
    return t

def sprites(n):
    f = f'gen_spr{n}.c'
    td = tiles(f, f'spr{n}_tile_data')
    pcs = arr(f, f'spr{n}_pieces')
    pieces = [tuple(pcs[i:i + 4]) for i in range(0, len(pcs), 4)]
    gfx = arr(f, f'spr{n}_gfx')
    gfx = [tuple(gfx[i:i + 2]) for i in range(0, len(gfx), 2)]
    index = arr(f, f'spr{n}_index')
    return td, pieces, gfx, index

def render_chr(td, pieces, g):
    """-> dict (x,y)->color for one ChrGfx (first,count); MD sprite tiles are column-major."""
    first, count = g
    px = {}
    for p in range(count):
        dx, dy, size, tile = pieces[first + p]
        w = (size >> 2) + 1; h = (size & 3) + 1
        for tx in range(w):
            for ty in range(h):
                t = td[tile + tx * h + ty]
                for y in range(8):
                    for x in range(8):
                        c = t[y][x]
                        if c:
                            px[(dx + tx * 8 + x, dy + ty * 8 + y)] = c
    return px
