#!/usr/bin/env python3
"""tps_v4.py [machine] [t0] [t1] [fire]: logic ticks per emulated second of out/VOLCABAMBA_MSX_V4.rom."""
import sys, subprocess, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
mach = sys.argv[1] if len(sys.argv) > 1 else 'C-BIOS_MSX2'
t0 = float(sys.argv[2]) if len(sys.argv) > 2 else 12; t1 = float(sys.argv[3]) if len(sys.argv) > 3 else 32
fire = (sys.argv[4] if len(sys.argv) > 4 else '1') == '1'
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::n 0
debug set_bp 0x4000 {{[debug read memory 0x4000] == 0xC3}} {{ incr ::n }}
{"after time 9 { keymatrixdown 8 0x01 }" if fire else ""}
after time {t0} {{ set ::n 0 }}
after time {t1} {{ set f [open {out} w]; puts $f "[expr {{$::n / ({t1} - {t0})}}] col=[peek16 0xC000]"; close $f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '280', 'xvfb-run', '-a', 'openmsx', '-machine', mach, '-cart', str(ROOT / 'out' / 'VOLCABAMBA_MSX_V4.rom'),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print('ticks/s', out.read_text().strip())
