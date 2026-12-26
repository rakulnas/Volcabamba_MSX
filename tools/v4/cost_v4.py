#!/usr/bin/env python3
"""cost_v4.py LABEL[,LABEL] [stage inv inmode] [maxsamples]: average emulated cycles per call (entry -> return)."""
import sys, subprocess, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
labs = a[1].split(',')
st, inv, inm = (int(x) for x in (a[2:5] + ['1', '1', '0'][len(a[2:5]):]))
mx = int(a[5]) if len(a) > 5 else 3000
rom, syms = build(st, inv, inm)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
parts = []
for l in labs:
    parts.append(f'''set ::n({l}) 0
set ::s({l}) 0.0
debug set_bp 0x{syms[l.lower()]:04X} {{$::n({l}) < {mx}}} {{
  set ra [peek16 [reg sp]]; set t0 [machine_info time]; set sp0 [reg sp]
  set ::tmp({l}) [debug set_bp $ra "\\[reg sp\\] == [expr {{$sp0 + 2}}]" "set ::s({l}) \\[expr \\$::s({l}) + \\[machine_info time\\] - $t0\\]; incr ::n({l}); debug remove_bp \\$::tmp({l})"]
}}''')
tcl = 'set throttle off\n' + '\n'.join(parts) + f'''
proc fin {{}} {{ set f [open {out} w]; foreach k [array names ::n] {{ puts $f "$k $::n($k) $::s($k)" }}; close $f; exit }}
debug set_bp 0x{syms['game_end']:04X} {{}} fin
after time 400 fin
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
for l in out.read_text().split('\n'):
    if l:
        k, n, s = l.split(); n = int(n)
        print(f'{k:16s} calls {n:6d}  avg {float(s)*3579545/max(n,1):9.0f} cycles')
