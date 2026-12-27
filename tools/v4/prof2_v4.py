#!/usr/bin/env python3
"""prof2_v4.py [stage inv inmode] [top]: self-time profile of the v4 logic harness (FAST), page-2 code banks resolved
by the mapped bank (v_cur_bank2), compiled stage routines grouped by function."""
import sys, subprocess, tempfile, bisect, collections, re
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from trace_v4 import build
a = sys.argv
st, inv, inm = (int(x) for x in (a[1:4] + ['1', '1', '0'][len(a[1:4]):]))
top = int(a[4]) if len(a) > 4 else 40
maxt = int(a[5]) if len(a) > 5 else 100000
rom, syms = build(st, inv, inm, 1)
def loadsym(f):
    d = {}
    for l in Path(f).read_text().splitlines():
        m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', l)
        if m: d[m.group(1).lower()] = int(m.group(2), 16)
    return d
symb = loadsym(Path(tempfile.gettempdir()) / 'v4lt' / 'b.sym') if st == 3 else {}
def table(d, lo, hi):
    r = sorted((v, k) for k, v in d.items() if lo <= v < hi and not re.match(r'h\d_(l|c|t)\d+$', k) and not k.startswith(('esp_', 'm16s', 'ud16')))
    return [v for v, k in r], r
T1 = table(syms, 0x4000, 0x8000); TA = table(syms, 0x8000, 0xC000); TB = table(symb, 0x8000, 0xC000)
td = Path(tempfile.mkdtemp()); out = td / 'o.txt'
tcl = f'''set throttle off
set ::f [open {out} w]
proc samp {{}} {{ puts $::f "[reg pc] [peek 0xEC4C]"; after time 0.00037 samp }}
after time 0.3 samp
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
set ::nt 0
debug set_bp 0x{syms['tick_done']:04X} {{}} {{ incr ::nt; if {{$::nt >= {maxt}}} {{ close $::f; exit }} }}
after time 150 {{ close $::f; exit }}
'''
(td / 't.tcl').write_text(tcl)
subprocess.run(['timeout', '900', 'xvfb-run', '-a', 'openmsx', '-machine', 'C-BIOS_MSX2', '-cart', str(rom), '-romtype', 'ASCII16',
                '-script', str(td / 't.tcl')], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
def own(t, pc):
    i = bisect.bisect_right(t[0], pc) - 1
    return t[1][i][1] if i >= 0 else '?'
c = collections.Counter(); n = 0
for l in out.read_text().split('\n'):
    if not l: continue
    pc, b = (int(x) for x in l.split()); n += 1
    if pc < 0x8000: c[own(T1, pc)] += 1
    elif pc < 0xC000: c[('B:' + own(TB, pc)) if b != 1 else own(TA, pc)] += 1
    else: c['RAM'] += 1
print(n, 'samples')
for k, v in c.most_common(top): print(f'{k:24s} {100 * v / n:5.1f}')
