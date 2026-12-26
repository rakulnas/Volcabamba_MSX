#!/usr/bin/env python3
"""prof_rom.py [seconds] [machine]: inclusive profile of out/VOLCABAMBA_MSX_V4.rom (fire held). Banks told apart by byte 0x4000."""
import sys, subprocess, tempfile, bisect, collections, re
from pathlib import Path
secs = float(sys.argv[1]) if len(sys.argv) > 1 else 15
mach = sys.argv[2] if len(sys.argv) > 2 else 'C-BIOS_MSX2'
ROOT = Path(__file__).resolve().parents[2]
rom = ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'
def syms(f):
    d = {}
    for l in Path(f).read_text().splitlines():
        m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
        if m: d[m.group(1).lower()] = int(m.group(2), 16)
    return d
S = {0x41: syms('/tmp/v4_main.sym'), 0xC3: syms('/tmp/v4_logic.sym')}
R = rom.read_bytes()
CODE = {0x41: R[:0x4000], 0xC3: R[0x4000:0x8000]}
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
proc samp {{}} {{
  set sp [reg sp]
  set s "[reg pc] [debug read memory 0x4000]"
  for {{set i 0}} {{$i < 40}} {{incr i 2}} {{ append s " " [peek16 [expr {{$sp + $i}}]] }}
  puts $::f $s
  after time 0.00041 samp
}}
after time 5 {{ keymatrixdown 8 0x01; samp }}
after time {5 + secs} {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '600', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
tabs = {}
for k, sy in S.items():
    code = CODE[k]; targets = set()
    for i in range(len(code) - 2):
        op = code[i]
        if op == 0xCD or (op & 0xC7) == 0xC4: targets.add(code[i + 1] | code[i + 2] << 8)
    rout = sorted((v, n) for n, v in sy.items() if 0x4000 <= v < 0x8000 and (v in targets or n in ('boot','main_loop')))
    tabs[k] = rout
def owner(k, pc):
    if k not in tabs: return f'bank?{k:02x}'
    r = tabs[k]; a = [v for v, n in r]; i = bisect.bisect_right(a, pc) - 1
    return (r[i][1] if i >= 0 else '?') + ('' if k == 0x41 else '@L')
inc = collections.Counter(); n = 0
for l in out.read_text().split('\n'):
    if not l: continue
    v = [int(x) for x in l.split()]
    pc, k = v[0], v[1]
    n += 1
    if pc < 0x4000: s = {'BIOS'}
    elif pc >= 0x8000 and pc < 0xC000: s = {'page2?'}
    elif pc >= 0xC000: s = {'RAM'}
    else: s = {owner(k, pc)}
    for w in v[2:]:
        if 0x4003 <= w < 0x8000:
            code = CODE.get(k)
            if code:
                op = code[w - 3 - 0x4000]
                if op == 0xCD or (op & 0xC7) == 0xC4: s.add(owner(k, w))
    for x in s: inc[x] += 1
for k, c in inc.most_common(35): print(f'{k:20s} {100*c/n:6.1f}')
