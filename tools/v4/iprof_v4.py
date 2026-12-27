#!/usr/bin/env python3
"""iprof_v4.py [stage inv inmode] [top]: inclusive (call-stack) statistical profile of the v4 logic."""
import sys, subprocess, tempfile, bisect, collections, re
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
st, inv, inm = (int(x) for x in (a[1:4] + ['1', '1', '0'][len(a[1:4]):]))
top = int(a[4]) if len(a) > 4 else 40
rom, syms = build(st, inv, inm, 1)
code = rom.read_bytes()[:0x4000]
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
proc samp {{}} {{
  set sp [reg sp]
  set s "[reg pc]"
  for {{set i 0}} {{$i < 40}} {{incr i 2}} {{ append s " " [peek16 [expr {{$sp + $i}}]] }}
  puts $::f $s
  after time 0.00041 samp
}}
after time 0.3 samp
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
after time 150 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
# routine labels: those not looking like local labels (heuristic: called somewhere)
targets = set()
for i in range(len(code) - 2):
    op = code[i]
    if op == 0xCD or (op & 0xC7) == 0xC4:
        targets.add(code[i + 1] | code[i + 2] << 8)
rout = sorted((v, k) for k, v in syms.items() if 0x4000 <= v < 0x8000 and v in targets)
addrs = [v for v, k in rout]
def owner(pc):
    i = bisect.bisect_right(addrs, pc) - 1
    return rout[i][1] if i >= 0 else '?'
def is_ret(w):
    if not (0x4003 <= w < 0x8000): return False
    op = code[w - 3 - 0x4000]
    return op == 0xCD or (op & 0xC7) == 0xC4
inc = collections.Counter(); self_ = collections.Counter(); n = 0
for l in out.read_text().split('\n'):
    if not l: continue
    v = [int(x) for x in l.split()]
    pc = v[0]
    if not (0x4000 <= pc < 0x8000): continue
    n += 1
    s = {owner(pc)}; self_[owner(pc)] += 1
    for w in v[1:]:
        if is_ret(w): s.add(owner(w))
    for k in s: inc[k] += 1
print(f'{n} samples   inclusive%  self%')
for k, c in inc.most_common(top):
    print(f'{k:18s} {100*c/n:6.1f} {100*self_[k]/n:6.1f}')
