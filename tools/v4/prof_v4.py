#!/usr/bin/env python3
"""prof_v4.py [stage] [inv] [inmode]: statistical PC profile of the v4 logic test (per routine label)."""
import sys, subprocess, tempfile, bisect, collections
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
st, inv, inm = (int(x) for x in (a[1:4] + ['1', '1', '0'][len(a[1:4]):]))
rom, syms = build(st, inv, inm)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
proc samp {{}} {{ puts $::f [reg pc]; after time 0.00037 samp }}
after time 0.3 samp
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
after time 120 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
# routine labels only (skip local-looking labels containing digits after underscore? keep all, choose nearest below)
code = sorted((v, k) for k, v in syms.items() if 0x4000 <= v < 0x8000)
addrs = [v for v, k in code]
c = collections.Counter()
pcs = [int(x) for x in out.read_text().split()]
for pc in pcs:
    i = bisect.bisect_right(addrs, pc) - 1
    c[code[i][1] if i >= 0 else hex(pc)] += 1
n = len(pcs)
for k, v in c.most_common(30):
    print(f'{100*v/n:5.1f}% {k}')
