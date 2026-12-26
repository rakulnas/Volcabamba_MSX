#!/usr/bin/env python3
"""Emulator captures (VRAM+regs+palette) for the graphics package. MSX2 = C-BIOS_MSX2 (Z80 engine),
MSX1 = C-BIOS_MSX1 (TMS9918 engine)."""
import subprocess
from pathlib import Path
ROM = str(Path(__file__).resolve().parents[2] / 'out' / 'VOLCABAMBA_MSX_HYBRID_H03.rom')
OUT = Path(__file__).resolve().parents[2] / 'out'
import sys
CAPS = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('capturas')
CAPS.mkdir(exist_ok=True)

def sym(eng, k):
    for l in open(OUT / f'engine_{eng}.sym'):
        a, _, b = l.split()
        if a == k:
            return b

LIB = '''proc dumpv {name} {
 set f [open @CAPS@/$name.bin w]; fconfigure $f -translation binary
 set b ""
 for {set i 0} {$i < 0x4000} {incr i} { append b [binary format c [debug read VRAM $i]] }
 for {set r 0} {$r < 12} {incr r} { if {[catch {set v [vdpreg $r]}]} {set v 0}; append b [binary format c $v] }
 for {set c 0} {$c < 16} {incr c} { if {[catch {set g [getcolor $c]}]} {set g "000"}; foreach d [split $g ""] {append b [binary format c $d]} }
 puts -nonewline $f $b; close $f }
proc flags {name} { set f [open @CAPS@/$name.txt w]
 puts $f "stage=[debug read memory 0xC0B6] mid=[debug read memory 0xC0B0] boss=[debug read memory 0xC016] scroll=[expr {[debug read memory 0xC000]+256*[debug read memory 0xC001]}] clear=[debug read memory 0xC01F] lives=[debug read memory 0xC0EA] pc=[format %04X [reg pc]] kind=[debug read memory 0x4002]"; close $f }
proc cap {name} { dumpv $name; flags $name }
'''.replace('@CAPS@', str(CAPS))

def run(machine, tag, body, secs):
    t = 'set throttle off\nset maxframeskip 0\n' + LIB + body + f'after time {secs} exit\n'
    p = Path(f'/tmp/cap_{tag}.tcl')
    p.write_text(t)
    subprocess.run(['timeout', '1200', 'xvfb-run', '-a', 'openmsx', '-machine', machine, '-cart', ROM,
                    '-romtype', 'ASCII16', '-script', str(p)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

START = 'after time 7 {keymatrixdown 8 1}\nafter time 7.3 {keymatrixup 8 1}\n'
INV = 'keymatrixdown 3 1\nkeymatrixdown 5 0x80\n'

def jobs(m, machine, eng):
    sa = sym(eng, 'show_area_current')
    body = INV + START + ''.join(f'after time {t/2} "cap {m}_A_{t:04d}"\n' for t in range(6, 370))
    yield (machine, f'{m}A', body, 186)
    body = ('keymatrixdown 5 0x80\n' + START +
            'after time 40 {keymatrixdown 8 1}\nafter time 40.2 {keymatrixup 8 1}\n'
            f'after time 41 "cap {m}_B_pause"\n'
            'after time 42 {keymatrixdown 8 1}\nafter time 42.2 {keymatrixup 8 1}\n' +
            ''.join(f'after time {t} "cap {m}_B_{t:04d}"\n' for t in range(44, 240, 2)))
    yield (machine, f'{m}B', body, 241)
    for n in range(2, 7):
        body = (INV + START + 'set ::done 0\n' +
                f'debug set_bp {sa} {{[debug read memory 0x4000] == 0x56}} '
                f'{{if {{!$::done}} {{debug write memory 0xC0B6 {n}; set ::done 1}}}}\n')
        body += ''.join(f'after time {t/2} "cap {m}_C{n}_{t:04d}"\n' for t in range(14, 120))
        secs = 61
        if n == 6:
            body += ''.join(f'after time {t} {{keymatrixdown 8 1}}\nafter time {t}.2 {{keymatrixup 8 1}}\n'
                            for t in range(70, 400, 4))
            body += ''.join(f'after time {t} "cap {m}_C6_{t*2:04d}"\n' for t in range(60, 400, 2))
            secs = 400
        yield (machine, f'{m}C{n}', body, secs)

if __name__ == '__main__':
    import concurrent.futures as cf
    J = list(jobs('msx2', 'C-BIOS_MSX2', 'z80')) + list(jobs('msx1', 'C-BIOS_MSX1', 'msx1'))
    with cf.ThreadPoolExecutor(4) as ex:
        list(ex.map(lambda j: run(*j), J))
    print('captures:', len(list(CAPS.glob('*.bin'))))
