#!/usr/bin/env python3
"""sections_rom.py [machine] [secs]: cycles per main-loop section of out/VOLCABAMBA_MSX_V4.rom with fire held."""
import sys, subprocess, tempfile, re
from pathlib import Path
mach = sys.argv[1] if len(sys.argv) > 1 else 'C-BIOS_MSX2'
secs = float(sys.argv[2]) if len(sys.argv) > 2 else 10
ROOT = Path(__file__).resolve().parents[2]
S = {}
for l in Path('/tmp/v4_main.sym').read_text().splitlines():
    m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
    if m: S[m.group(1).lower()] = int(m.group(2), 16)
ks = ['render', 'r_names', 'r_stars', 'r_hud', 'r_sprites', 'rs_p2', 'rs_sat', 'rs_term', 'rs_end', 'pace']
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
bps = '\n'.join(f'debug set_bp 0x{S[k]:04X} {{[debug read memory 0x4000] == 0x41}} {{mk {k}}}' for k in ks)
tcl = f'''set throttle off
set ::on 0
set ::n 0
foreach k {{{' '.join(ks)}}} {{ set ::acc($k) 0.0 }}
set ::last ""
set ::lt 0
proc mk {{k}} {{ if {{$::on && $::last ne ""}} {{ set ::acc($::last) [expr {{$::acc($::last) + [machine_info time] - $::lt}}] }}; set ::last $k; set ::lt [machine_info time]; if {{$k eq "render"}} {{ incr ::n }} }}
{bps}
after time 5 {{ keymatrixdown 8 0x01; set ::on 1; set ::n 0 }}
after time {5 + secs} {{ set f [open {out} w]; foreach k [array names ::acc] {{ puts $f "$k [expr {{int($::acc($k)/$::n*3579545)}}]" }}; puts $f "ticks/s [expr {{$::n/{secs}}}]"; close $f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '300', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=open("/tmp/sec.log","w"), stderr=subprocess.STDOUT)
lab = {'render': 'calc_adj', 'r_names': 'names', 'r_stars': 'stars', 'r_hud': 'hud', 'r_sprites': 'spr pass1', 'rs_p2': 'spr cache', 'rs_sat': 'SAT', 'rs_term': 'spr colours', 'rs_end': 'end->pace (logic etc)', 'pace': 'pace->render'}
for l in sorted(out.read_text().splitlines(), key=lambda x: -float(x.split()[-1])):
    k, v = l.rsplit(' ', 1); print(f'{lab.get(k, k):12s} {v}')
