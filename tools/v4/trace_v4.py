#!/usr/bin/env python3
"""Build the v4 logic test ROM, run it in openMSX and dump per-tick state in the oracle format.
usage: trace_v4.py TICKS OUT.txt [machine] [stage] [inv] [inmode]
"""
import re, struct, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
V4 = ROOT / 'src' / 'v4'
GEN = V4 / 'gen'


def build(stage=1, inv=1, inmode=0, fast=0):
    out = Path(tempfile.gettempdir()) / 'v4lt'
    out.mkdir(exist_ok=True)
    code = out / 'code.bin'
    mapn = (len((GEN / f'stage{stage}_map.bin').read_bytes()) + 0x3FFF) // 0x4000
    hebi = 4 + mapn
    ck = 56 if stage >= 5 else stage
    mf = GEN / f'h{ck}_banks.txt'
    letters = mf.read_text().strip() if mf.exists() and stage >= 3 else 'A'
    first = hebi + (1 if stage == 3 else 0)
    codeq = ['--equ', 'BANK_CODEA=1'] + [x for i, k in enumerate(letters[1:]) for x in ('--equ', f'BANK_CODE{k}={first + i}')]
    def asm(unit, dst, sym):
        (V4 / 'stage_sel.inc').write_text(f'        include "{unit}.asm"\n')
        r = subprocess.run(['pasmo', '--equ', f'BANK_HEBI={hebi}'] + codeq + [
                            '--equ', f'INV={inv}', '--equ', f'INMODE={inmode}', '--equ', f'TEST_STAGE={stage}', '--equ', f'FAST={fast}',
                            '--bin', 'logic_test.asm', str(dst), str(sym)], cwd=V4, capture_output=True, text=True)
        (V4 / 'stage_sel.inc').write_text('        include "module_s1.asm"\n')
        if r.returncode:
            sys.exit(r.stdout + r.stderr)
    extra = []
    for k in letters[1:]:
        asm(f'gen/h{ck}_bank{k.lower()}', out / f'code{k}.bin', out / f'{k.lower()}.sym')
        extra.append((out / f'code{k}.bin').read_bytes()[0x4000:])
    asm(f'module_s{stage}', code, out / 'lt.sym')
    cb = code.read_bytes()
    assert len(cb) == 0x8000, len(cb)
    banks = [cb[:0x4000], cb[0x4000:]]

    def pad(b):
        return b + b'\xff' * ((-len(b)) % 0x4000)
    banks.append(pad((GEN / f'stage{stage}_script.bin').read_bytes()))
    banks.append(pad((GEN / f'stage{stage}_attr.bin').read_bytes()))
    banks.append(pad((GEN / f'stage{stage}_map.bin').read_bytes()))
    if stage == 3:
        banks.append(pad((GEN / 's3_hebi.bin').read_bytes()))
    banks += extra
    rom = b''.join(banks)
    rom += b'\xff' * (0x20000 - len(rom))
    p = out / 'lt.rom'
    p.write_bytes(rom)
    syms = {}
    for line in (out / 'lt.sym').read_text().splitlines():
        m = re.match(r'(\w+)\s+EQU\s+0?([0-9A-F]+)H', line)
        if m:
            syms[m.group(1).lower()] = int(m.group(2), 16)
    return p, syms


def ram_syms():
    d = {}
    for line in (V4 / 'ram.inc').read_text().splitlines():
        m = re.match(r'(\w+)\s+equ\s+0x([0-9A-Fa-f]+)', line)
        if m:
            d[m.group(1)] = int(m.group(2), 16)
    return d


def run(ticks, out_txt, machine='C-BIOS_MSX2', stage=1, inv=1, inmode=0):
    rom, syms = build(stage, inv, inmode)
    R = ram_syms()
    td = Path(tempfile.mkdtemp())
    dump = td / 'dump.bin'
    lo, hi = 0xC000, 0xD6C0
    tcl = f'''set throttle off
set ::n 0
set ::f [open {dump} wb]
proc tr {{}} {{
  puts -nonewline $::f [debug read_block memory {lo} {hi - lo}]
  incr ::n
  if {{$::n >= {ticks}}} {{ close $::f; exit }}
}}
debug set_bp 0x{syms['tick_done']:04X} {{}} tr
debug set_bp 0x{syms['game_end']:04X} {{}} {{ close $::f; exit }}
after time 3000 {{ close $::f; exit }}
'''
    sc = td / 't.tcl'
    sc.write_text(tcl)
    subprocess.run(['timeout', '3000', 'xvfb-run', '-a', 'openmsx', '-machine', machine, '-cart', str(rom),
                    '-romtype', 'ASCII16', '-script', str(sc)], stdout=subprocess.DEVNULL,
                   stderr=subprocess.DEVNULL)
    data = dump.read_bytes()
    n = len(data) // (hi - lo)
    lines = []

    def w(blk, name, signed=True):
        a = R[name] - lo
        return struct.unpack_from('<h' if signed else '<H', blk, a)[0]

    def l32(blk, name):
        return struct.unpack_from('<i', blk, R[name] - lo)[0]
    for t in range(n):
        b = data[t * (hi - lo):(t + 1) * (hi - lo)]
        f = [w(b, 'v_' + k) for k in ('scroll_col scroll_sub pl_x pl_y pl_state shot_dir shot_cool boss_mode '
                                      'boss_timer boss_death_t script_pos anim8 script_tick4 intro_t').split()]
        s = f'T {t} g ' + ' '.join(map(str, f)) + f' {l32(b, "v_score")}'
        for i in range(40):
            st = struct.unpack_from('<h', b, R['en_state'] - lo + 2 * i)[0]
            if st:
                vals = [struct.unpack_from('<h', b, R[a] - lo + 2 * i)[0]
                        for a in ('en_state', 'en_type', 'en_hp', 'en_param', 'en_score')]
                s += f' E{i}:' + ':'.join(map(str, vals))
        for k in range(150):
            o = 0xC400 - lo + 32 * k
            if b[o + 27]:
                x, y, vx, vy = struct.unpack_from('<iiii', b, o)
                chr_, flag, typ = struct.unpack_from('<hHh', b, o + 20)
                idx = k if k < 140 else 300 + k - 140
                s += f' S{idx}:{x & 0xffffffff:08x}:{y & 0xffffffff:08x}:{vx & 0xffffffff:08x}:{vy & 0xffffffff:08x}:{chr_}:{typ}:{flag}:{b[o + 26]}'
        lines.append(s)
    Path(out_txt).write_text('\n'.join(lines) + '\n')
    return n


if __name__ == '__main__':
    a = sys.argv
    print(run(int(a[1]), a[2], a[3] if len(a) > 3 else 'C-BIOS_MSX2', *(int(x) for x in a[4:7])))
