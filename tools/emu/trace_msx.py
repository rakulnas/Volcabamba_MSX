#!/usr/bin/env python3
"""Per-tick MSX game-state trace in openMSX (C-BIOS), comparable with tools/oracle traces.

  python3 tools/emu/trace_msx.py STAGE TICKS OUT.txt [machine] [engine]

Holds C (invincible) + Z (fire) like the oracle (cheat_invincible=1, stick=16).
Line format: T tick sc col sub pl x y bm boss  E<slot>:<raw 7-byte record hex> ...
"""
import subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'out'
ROM = OUT / 'VOLCABAMBA_MSX_HYBRID_H03.rom'

def sym(eng, k):
    for l in open(OUT / f'engine_{eng}.sym'):
        a, _, b = l.split()
        if a == k: return b
    raise KeyError(k)

def main():
    stage, ticks, out = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
    machine = sys.argv[4] if len(sys.argv) > 4 else 'C-BIOS_MSX2'
    eng = sys.argv[5] if len(sys.argv) > 5 else 'z80'
    gt, sa = sym(eng, 'game_tick'), sym(eng, 'show_area_current')
    with tempfile.TemporaryDirectory() as td:
        tf = Path(td) / 'trace.txt'
        tcl = f'''set throttle off
set maxframeskip 0
keymatrixdown 3 1
keymatrixdown 5 0x80
after time 7 {{keymatrixdown 8 1}}
after time 7.3 {{keymatrixup 8 1}}
set ::done 0
debug set_bp {sa} {{[debug read memory 0x4000] == 0x56}} {{if {{!$::done && {stage} != 1}} {{debug write memory 0xC0B6 {stage}}}; set ::done 1}}
set ::n 0
set ::f [open {tf} w]
proc tr {{}} {{
  if {{$::n >= {ticks}}} {{ return }}
  set s "T $::n sc [expr {{[debug read memory 0xC000]+256*[debug read memory 0xC001]}}] [debug read memory 0xC002] pl [debug read memory 0xC003] [debug read memory 0xC004] bm [debug read memory 0xC016]"
  for {{set i 0}} {{$i < 40}} {{incr i}} {{
    set a [expr {{0xC200 + $i*7}}]
    if {{[debug read memory $a] != 0}} {{
      set h ""
      for {{set k 0}} {{$k < 7}} {{incr k}} {{ append h [format %02X [debug read memory [expr {{$a+$k}}]]] }}
      append s " E$i:$h"
    }}
  }}
  puts $::f $s
  incr ::n
}}
debug set_bp {gt} {{}} tr
after time {ticks/30 + 40} {{close $::f; exit}}
'''
        sc = Path(td) / 't.tcl'; sc.write_text(tcl)
        subprocess.run(['timeout', '1800', 'xvfb-run', '-a', 'openmsx', '-machine', machine, '-cart', str(ROM),
                        '-romtype', 'ASCII16', '-script', str(sc)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        Path(out).write_text(tf.read_text())

if __name__ == '__main__':
    main()
