#!/usr/bin/env python3
"""Compare an oracle (PC logic, px640) trace with an MSX trace tick by tick.
Enemies are matched by slot. Coordinates: native x=(x-64)/2, y=8+(y-64)/2."""
import sys, collections
KIND = {4:1,12:2,7:3,8:4,5:5,6:6,105:7,103:8,101:9,250:10,251:11,102:12,99:13,10:14,11:15,106:16,107:17,125:18,200:19,300:20,301:21,303:22}
def load_oracle(p):
    out = []
    for l in open(p):
        if not l.startswith('T '): continue
        f = l.split(); en = {}
        for tok in f[11:]:
            if tok[0] == 'E':
                s, rest = tok[1:].split(':', 1); typ, st, hp, xy = rest.split(':'); x, y = map(int, xy.split(','))
                en[int(s)] = (int(typ), int(st), int(hp), (x-64)//2, 8+(y-64)//2)
        out.append(dict(sc=int(f[3]), sub=int(f[4]), pl=((int(f[6])-64)//2, 8+(int(f[7])-64)//2), bm=int(f[10]), en=en))
    return out
def load_msx(p):
    out = []
    for l in open(p):
        f = l.split(); en = {}
        for tok in f[10:]:
            s, h = tok[1:].split(':'); b = bytes.fromhex(h)
            en[int(s)] = (b[3], b[0], b[1], b[2], b)
        out.append(dict(sc=int(f[3]), sub=int(f[4]), pl=(int(f[6]), int(f[7])), bm=int(f[9]), en=en))
    return out
if __name__ == '__main__':
    o, m = load_oracle(sys.argv[1]), load_msx(sys.argv[2]); off = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    first = collections.OrderedDict()
    for t in range(min(len(o), len(m) - off)):
        a, b = o[t], m[t + off]
        if (a['sc'], a['sub'] % 8) != (b['sc'], b['sub']): first.setdefault('scroll', t)
        for s in set(a['en']) | set(b['en']):
            ea, eb = a['en'].get(s), b['en'].get(s)
            if ea is None or eb is None:
                first.setdefault(f'slot{s} presence', (t, ea and ea[:1], eb and eb[:1])); continue
            if KIND.get(ea[0], -1) != eb[0]: first.setdefault(f'slot{s} type', (t, ea[0], eb[0]))
            elif ea[1] < 1000 and (abs(ea[3]-eb[2]) > 1 or abs(ea[4]-eb[3]) > 1):
                first.setdefault(f'pos type{ea[0]}', (t, s, ea[3:], eb[2:4]))
    for k, v in list(first.items())[:40]: print(k, v)
