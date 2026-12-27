#!/usr/bin/env python3
"""snap_v4.py TIMES OUTPREFIX [machine] [fire_from]: run the v4 ROM, at each emulated time dump VRAM+regs and render
SCREEN 4 (G3, full 17-bit table bases, sprite mode 2) to OUTPREFIX_<t>.png at 320x240-ish (256x192 native)."""
import sys, subprocess, tempfile
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[2]
PAL = [(0,0,0),(0,0,0),(0,5,0),(3,6,3),(0,0,5),(3,3,6),(4,0,0),(2,6,7),(6,1,0),(6,3,3),(6,6,0),(7,7,3),(1,4,1),(5,2,4),(5,5,5),(7,7,7)]
PAL = [tuple(c * 255 // 7 for c in p) for p in PAL]

def render(v, r):
    name = (r[2] & 0x7F) << 10
    col = ((r[10] & 7) << 14) | ((r[3] & 0x80) << 6); cmask = ((r[3] & 0x7F) << 6) | 0x3F
    pat = ((r[4] & 0x3C) << 11); pmask = ((r[4] & 3) << 11) | 0x7FF
    im = Image.new('RGB', (256, 192), PAL[r[7] & 15]); px = im.load()
    if not r[1] & 0x40: return im
    for y in range(192):
        for cx in range(32):
            ch = v[name + (y // 8) * 32 + cx]; idx = ((y // 64) << 11) | (ch << 3) | (y & 7)
            pb = v[pat | (idx & pmask)]; c = v[col | (idx & cmask)]
            for b in range(8):
                cc = (c >> 4) if pb & (0x80 >> b) else (c & 15)
                if cc: px[cx * 8 + b, y] = PAL[cc]
    sat = ((r[5] & 0xFC) << 7) | ((r[11] & 3) << 15); scol = sat - 0x200; spat = (r[6] & 0x3F) << 11
    lines = [0] * 256
    for s in range(32):
        y = v[sat + s * 4]
        if y == 216: break
        x = v[sat + s * 4 + 1]; p = v[sat + s * 4 + 2] & 0xFC
        for row in range(16):
            yy = (y + 1 + row) & 255
            if yy >= 192: continue
            lines[yy] += 1
            if lines[yy] > 8: continue
            cb = v[scol + s * 16 + row]; cc = cb & 15; ec = cb & 0x80
            if not cc: continue
            for half in (0, 1):
                bits = v[spat + p * 8 + half * 16 + row]
                for b in range(8):
                    if bits & (0x80 >> b):
                        xx = x + half * 8 + b - (32 if ec else 0)
                        if 0 <= xx < 256 and px[xx, yy] == PAL[r[7] & 15] or True:
                            if 0 <= xx < 256: px[xx, yy] = PAL[cc]
    return im

if __name__ == '__main__':
    times = [float(t) for t in sys.argv[1].split(',')]; pre = sys.argv[2]
    mach = sys.argv[3] if len(sys.argv) > 3 else 'C-BIOS_MSX2'
    fire = float(sys.argv[4]) if len(sys.argv) > 4 else 9.0
    td = Path(tempfile.mkdtemp())
    import os
    cmds = [f'after time {fire} {{ keymatrixdown 8 0x01 }}'] + [c for c in os.environ.get('V4_TCL', '').split(';;') if c]
    for t in times:
        f = td / f'v{t}.bin'
        cmds.append(f'after time {t} {{ set f [open {f} wb]; puts -nonewline $f [debug read_block VRAM 0 0x20000]; '
                    f'for {{set i 0}} {{$i < 24}} {{incr i}} {{ puts -nonewline $f [binary format c [vdpreg $i]] }}; close $f; '
                    f'set g [open {td}/state.txt a]; puts $g "{t} pc=[format %04X [reg pc]] col=[peek16 0xC000] set=[peek 0xC324] lives=[peek16 0xC04E] st=[peek16 0xC008] score=[peek16 0xC082]"; close $g }}')
    cmds.append(f'after time {max(times) + 0.2} exit')
    (td / 't.tcl').write_text('set throttle off\n' + '\n'.join(cmds) + '\n')
    subprocess.run(['timeout', '300', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                    '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print((td / 'state.txt').read_text())
    for t in times:
        d = (td / f'v{t}.bin').read_bytes()
        import hashlib; print(t, hashlib.md5(d).hexdigest()[:8], len(d))
        render(d[:0x20000], d[0x20000:]).save(f'{pre}_{t:g}.png')
        print(f'{pre}_{t:g}.png')
