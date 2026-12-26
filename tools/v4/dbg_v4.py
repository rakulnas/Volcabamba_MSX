#!/usr/bin/env python3
"""dbg_v4.py LABEL [count] [extra tcl expr printed]: print regs at each hit of LABEL (first count hits)."""
import sys, subprocess, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
rom, syms = build()
lab = sys.argv[1]; cnt = int(sys.argv[2]) if len(sys.argv) > 2 else 5
extra = sys.argv[3] if len(sys.argv) > 3 else ''
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
addr = syms[lab.lower()] if not lab.startswith('0x') else int(lab, 16)
tcl = f'''set throttle off
set ::n 0
set ::f [open {out} w]
proc h {{}} {{
  puts $::f "hit $::n tick=[peek16 0x{syms['v_ticks'] if 'v_ticks' in syms else 0xEC9A:04X}] AF=[format %04X [reg af]] BC=[format %04X [reg bc]] DE=[format %04X [reg de]] HL=[format %04X [reg hl]] IX=[format %04X [reg ix]] IY=[format %04X [reg iy]] SP=[format %04X [reg sp]] {extra}"
  incr ::n
  if {{$::n >= {cnt}}} {{ close $::f; exit }}
}}
debug set_bp 0x{addr:04X} {{}} h
after time 200 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '600', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom),
                '-romtype', 'ASCII16', '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(out.read_text() if out.exists() else 'no output')
