#!/usr/bin/env python3
"""selfprof_rom.py T0 T1 [machine] [logic sym]: self-time profile of out/VOLCABAMBA_MSX_V4.rom between emulated times (fire held from 5 s)."""
import sys, subprocess, tempfile, bisect, collections, re
from pathlib import Path
t0, t1 = float(sys.argv[1]), float(sys.argv[2])
mach = sys.argv[3] if len(sys.argv) > 3 else 'C-BIOS_MSX2'
lsym = sys.argv[4] if len(sys.argv) > 4 else '/tmp/v4_logicf.sym'
ROOT = Path(__file__).resolve().parents[2]
def syms(f):
    d = {}
    for l in Path(f).read_text().splitlines():
        m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
        if m: d[m.group(1).lower()] = int(m.group(2), 16)
    return d
def tab(d):
    r = sorted((v, k) for k, v in d.items() if 0x4000 <= v < 0x8000); return [v for v, k in r], r
TM = tab(syms('/tmp/v4_main.sym')); TL = tab(syms(lsym))
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
proc samp {{}} {{ puts $::f "[reg pc] [debug read memory 0x4000]"; after time 0.00031 samp }}
after time 5 {{ keymatrixdown 8 0x01 }}
after time {t0} samp
after time {t1} {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '600', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def own(t, pc):
    i = bisect.bisect_right(t[0], pc) - 1; return t[1][i][1] if i >= 0 else '?'
c = collections.Counter(); n = 0
for l in out.read_text().split('\n'):
    if not l: continue
    pc, k = (int(x) for x in l.split()); n += 1
    if pc < 0x4000: c['BIOS'] += 1
    elif pc >= 0xC000: c['RAM'] += 1
    elif pc >= 0x8000: c['page2'] += 1
    else: c[(own(TM, pc) if k == 0x41 else own(TL, pc) + '@L')] += 1
print(n)
for k, v in c.most_common(45): print(f'{k:22s} {100 * v / n:5.1f}')
