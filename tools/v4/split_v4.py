#!/usr/bin/env python3
"""split_v4.py [stage inv inmode]: average Z80 cycles per game_tick section (gtp_* markers)."""
import sys, subprocess, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
st, inv, inm = (int(x) for x in (a[1:4] + ['1', '1', '0'][len(a[1:4]):]))
rom, syms = build(st, inv, inm, int(a[4]) if len(a) > 4 else 0)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
names = ['game_tick'] + [f'gtp_{i}' for i in range(9)] + ['tick_done']
bps = '\n'.join(f'debug set_bp 0x{syms[n]:04X} {{}} {{puts $::f "{n} [machine_info time]"}}' for n in names)
tcl = f'''set throttle off
set ::f [open {out} w]
{bps}
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
after time 3000 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
import collections
acc = collections.Counter(); prev = None; nt = 0
lab = {'gtp_0': 'scroll', 'gtp_1': 'stars', 'gtp_2': 'events', 'gtp_3': 'player', 'gtp_4': 'script', 'gtp_5': 'enemies',
       'gtp_6': 'bullets', 'gtp_7': 'hud', 'gtp_8': 'es_draw', 'tick_done': 'tail', 'game_tick': 'harness'}
for l in out.read_text().split('\n'):
    if not l: continue
    n, t = l.split(); t = float(t)
    if n == 'game_tick': nt += 1
    if prev: acc[lab[n]] += (t - prev) * 3579545
    prev = t
for k, v in acc.most_common(): print(f'{k:10s} {v/nt:9.0f}')
print('total', sum(acc.values()) / nt)
