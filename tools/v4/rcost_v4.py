#!/usr/bin/env python3
"""rcost_v4.py LABEL[,LABEL]: average cycles per call of main-bank routines in the game ROM (fire held)."""
import sys, subprocess, tempfile, re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
S = {}
for l in Path('/tmp/v4_main.sym').read_text().splitlines():
    m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
    if m: S[m.group(1).lower()] = int(m.group(2), 16)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
parts = []
for l in sys.argv[1].split(','):
    parts.append(f'''set ::n({l}) 0
set ::s({l}) 0.0
debug set_bp 0x{S[l]:04X} {{$::on && [debug read memory 0x4000] == 0x41}} {{
  set ra [peek16 [reg sp]]; set t0 [machine_info time]; set sp0 [reg sp]
  set ::tmp({l}) [debug set_bp $ra "\\[reg sp\\] == [expr {{$sp0 + 2}}]" "set ::s({l}) \\[expr \\$::s({l}) + \\[machine_info time\\] - $t0\\]; incr ::n({l}); debug remove_bp \\$::tmp({l})"]
}}''')
tcl = 'set throttle off\nset ::on 0\n' + '\n'.join(parts) + f'''
after time 9 {{ keymatrixdown 8 0x01 }}
after time 12 {{ set ::on 1 }}
after time 15 {{ set f [open {out} w]; foreach k [array names ::n] {{ puts $f "$k $::n($k) [expr {{int($::s($k)/($::n($k)+0.000001)*3579545)}}]" }}; close $f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '280', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=open("/tmp/rc.log","w"), stderr=subprocess.STDOUT)
for l in out.read_text().splitlines():
    k, n, c = l.split(); print(f'{k:14s} calls {n:5s} avg {c:>7s} cycles')
