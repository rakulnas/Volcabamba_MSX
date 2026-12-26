#!/usr/bin/env python3
"""perf_v4.py [stage] [inv] [inmode] [machine]: Z80 cycles per logic tick (emulated time between tick_done hits)."""
import sys, subprocess, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
st, inv, inm = (int(x) for x in (a[1:4] + ['1', '1', '0'][len(a[1:4]):]))
mach = a[4] if len(a) > 4 else 'C-BIOS_MSX2'
rom, syms = build(st, inv, inm)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
debug set_bp 0x{syms['tick_done']:04X} {{}} {{ puts $::f [machine_info time] }}
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
after time 3000 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
t = [float(x) for x in out.read_text().split()]
d = sorted((t[i + 1] - t[i]) * 3579545 for i in range(len(t) - 1))
worst = max(range(len(t) - 1), key=lambda i: t[i + 1] - t[i])
print(f'ticks {len(t)}  avg {sum(d)/len(d):.0f}  p50 {d[len(d)//2]:.0f}  p99 {d[int(len(d)*.99)]:.0f}  max {d[-1]:.0f} cycles (tick {worst+1}); budget/tick @33.3Hz = 107386')
