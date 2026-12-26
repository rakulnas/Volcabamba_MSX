#!/usr/bin/env python3
"""Build the v4 cartridge (stage 1): out/VOLCABAMBA_MSX_V4.rom (ASCII16, 256 KB)."""
import subprocess, sys, hashlib
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
V4 = ROOT / 'src' / 'v4'; GEN = V4 / 'gen'; OUT = ROOT / 'out'; OUT.mkdir(exist_ok=True)

def run(*a, **k):
    r = subprocess.run(a, capture_output=True, text=True, **k)
    if r.returncode:
        sys.exit(f'{a}: {r.stdout}{r.stderr}')
    return r.stdout

run('python3', str(ROOT / 'tools' / 'v4' / 'gen_video.py'), '1', cwd=ROOT / 'tools' / 'v4')
run('pasmo', '--bin', 'logic_bank.asm', '/tmp/v4_logic.bin', '/tmp/v4_logic.sym', cwd=V4)
run('pasmo', '--bin', 'main.asm', '/tmp/v4_main.bin', '/tmp/v4_main.sym', cwd=V4)
lg = Path('/tmp/v4_logic.bin').read_bytes(); mn = Path('/tmp/v4_main.bin').read_bytes()
assert len(lg) == 0x8000 and len(mn) == 0x8000, (len(lg), len(mn))

def bank(b):
    assert len(b) <= 0x4000, len(b)
    return b + b'\xff' * (0x4000 - len(b))

names = (GEN / 's1_names.bin').read_bytes(); zl = (GEN / 's1_zlut.bin').read_bytes()
pad = (-len(names)) % 256
mapb = (GEN / 'stage1_map.bin').read_bytes()
banks = [mn[:0x4000], lg[:0x4000], lg[0x4000:],
         bank((GEN / 'stage1_script.bin').read_bytes()), bank((GEN / 'stage1_attr.bin').read_bytes()),
         bank(mapb[:0x4000]), bank(mapb[0x4000:]),
         bank(names + b'\0' * pad + zl), mn[0x4000:],
         bank((GEN / 's1_cpat.bin').read_bytes()), bank((GEN / 's1_ccol.bin').read_bytes())]
rom = b''.join(banks)
rom += b'\xff' * (0x40000 - len(rom))
p = OUT / 'VOLCABAMBA_MSX_V4.rom'
p.write_bytes(rom)
print(p, hashlib.sha256(rom).hexdigest())
