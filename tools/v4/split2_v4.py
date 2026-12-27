#!/usr/bin/env python3
"""split2_v4.py [fire] : per tick cycles in logic (RAM trampoline call) vs everything else."""
import sys, subprocess, tempfile, re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
fire = (sys.argv[1] if len(sys.argv) > 1 else '1') == '1'
S = {}
for l in Path('/tmp/v4_main.sym').read_text().splitlines():
    m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
    if m: S[m.group(1).lower()] = int(m.group(2), 16)
tramp = 0xF040; ret_addr = tramp + (S['tr_call'] - S['tramp_src']) + 3
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::on 0
set ::lg 0.0
set ::n 0
debug set_bp 0x{tramp:04X} {{}} {{ set ::t0 [machine_info time] }}
debug set_bp 0x{ret_addr:04X} {{}} {{ if {{$::on}} {{ set ::lg [expr {{$::lg + [machine_info time] - $::t0}}]; incr ::n }} }}
{"after time 9 { keymatrixdown 8 0x01 }" if fire else ""}
after time 12 {{ set ::on 1; set ::T [machine_info time] }}
after time 27 {{ set f [open {out} w]; set tot [expr {{[machine_info time] - $::T}}]; puts $f "ticks/s=[expr {{$::n/$tot}}] logic/tick=[expr {{int($::lg/$::n*3579545)}}] other/tick=[expr {{int(($tot-$::lg)/$::n*3579545)}}]"; close $f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '280', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(out.read_text().strip())
