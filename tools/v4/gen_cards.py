#!/usr/bin/env python3
"""AREA cards (and the Earth ending card) as SCREEN 4 images: per card one blob
[6 x (addr,len) header][z0p z1p z2p z0c z1c z2c][names 768]  (page-2 addresses)."""
import struct
from pathlib import Path
from PIL import Image
from collections import Counter
import fix23_assets as A
PAL_RGB = [tuple(c * 255 // 7 for c in rgb) for rgb in A.palette()]

def enc8(t):
    pat = bytearray(); col = bytearray()
    for row in t:
        cnt = Counter(row); u = [c for c, _ in cnt.most_common()]
        if len(u) > 2:
            a, b = u[0], u[1]; row = [c if c in (a, b) else a for c in row]; u = [a, b]
        if len(u) == 1:
            pat.append(0); col.append(u[0] & 15); continue
        bg = 0 if 0 in u else u[1]; fg = u[0] if u[0] != bg else u[1]
        bits = 0
        for x, c in enumerate(row):
            if c == fg: bits |= 0x80 >> x
        pat.append(bits); col.append((fg << 4) | bg)
    return bytes(pat), bytes(col)
ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'reference' / 'original_full' / 'gfx_md'
OUT = ROOT / 'src' / 'v4' / 'gen'

def nearest(rgb):
    r, g, b = rgb[:3]
    best = min(range(1, 16), key=lambda i: (PAL_RGB[i][0] - r) ** 2 + (PAL_RGB[i][1] - g) ** 2 + (PAL_RGB[i][2] - b) ** 2)
    return best

def card(path):
    im = Image.open(path).convert('RGB')
    assert im.size == (256, 192)
    px = im.load()
    zones = [dict() for _ in range(3)]; pats = [[] for _ in range(3)]; cols = [[] for _ in range(3)]
    names = bytearray(768)
    for z in range(3):
        key = enc8([[0] * 8 for _ in range(8)]); zones[z][key] = 0; pats[z].append(key[0]); cols[z].append(key[1])
    for ty in range(24):
        z = ty // 8
        for tx in range(32):
            t = []
            for y in range(8):
                row = []
                for x in range(8):
                    c = px[tx * 8 + x, ty * 8 + y]
                    row.append(0 if c == (0, 0, 0) else nearest(c))
                t.append(row)
            key = enc8(t)
            if key not in zones[z]:
                zones[z][key] = len(zones[z]); pats[z].append(key[0]); cols[z].append(key[1])
                assert len(zones[z]) <= 256
            names[ty * 32 + tx] = zones[z][key]
    parts = [b''.join(pats[0]), b''.join(pats[1]), b''.join(pats[2]), b''.join(cols[0]), b''.join(cols[1]), b''.join(cols[2]), bytes(names)]
    hdr = bytearray(28); body = b''; base = 0x8000 + 28
    for k, part in enumerate(parts):
        struct.pack_into('<HH', hdr, k * 4, base + len(body), len(part)); body += part
    return bytes(hdr) + body

if __name__ == '__main__':
    for n in ['area1', 'area2', 'area3', 'area4', 'area5', 'area6', 'area_earth']:
        b = card(SRC / f'{n}_original.png')
        (OUT / f'card_{n}.bin').write_bytes(b)
        print(n, len(b))
