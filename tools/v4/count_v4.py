#!/usr/bin/env python3
"""count_v4.py LABEL[,LABEL..] [stage inv inmode]: average calls per tick of each label over the whole run."""
import sys, subprocess, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
labs = a[1].split(',')
st, inv, inm = (int(x) for x in (a[2:5] + ['1', '1', '0'][len(a[2:5]):]))
rom, syms = build(st, inv, inm)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
bps = '\n'.join(f'set ::c({l}) 0\ndebug set_bp 0x{syms[l.lower()]:04X} {{}} {{incr ::c({l})}}' for l in labs)
tcl = f'''set throttle off
set ::t 0
{bps}
debug set_bp 0x{syms['tick_done']:04X} {{}} {{incr ::t}}
proc fin {{}} {{ set f [open {out} w]; puts $f $::t; foreach k [array names ::c] {{ puts $f "$k $::c($k)" }}; close $f; exit }}
debug set_bp 0x{syms['game_end']:04X} {{}} fin
after time 3000 fin
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
L = out.read_text().split('\n'); t = int(L[0])
for l in L[1:]:
    if l: k, v = l.split(); print(f'{k:16s} {int(v)/t:8.2f}/tick')
