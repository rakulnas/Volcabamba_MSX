#!/usr/bin/env python3
"""diff_trace.py ORACLE.txt MSX.txt [maxdiffs] : first tick-level differences, token by token."""
import sys
a=[l.split() for l in open(sys.argv[1]) if l.startswith('T ')]
b=[l.split() for l in open(sys.argv[2]) if l.startswith('T ')]
mx=int(sys.argv[3]) if len(sys.argv)>3 else 3
G='t scroll_col scroll_sub pl_x pl_y pl_state shot_dir shot_cool boss_mode boss_timer boss_death_t script_pos anim8 script_tick4 intro_t score'.split()
n=0
for i in range(min(len(a),len(b))):
    if a[i]==b[i]: continue
    print(f'--- tick {i}')
    for k in range(1,18):
        if a[i][k]!=b[i][k]: print(f'  {G[k-2] if k>=2 else "?"}: pc={a[i][k]} msx={b[i][k]}')
    sa={t.split(':')[0]:t for t in a[i][18:]}; sb={t.split(':')[0]:t for t in b[i][18:]}
    for key in sorted(set(sa)|set(sb)):
        if sa.get(key)!=sb.get(key): print(f'  {key}: pc={sa.get(key)} msx={sb.get(key)}')
    n+=1
    if n>=mx: break
else:
    print('identical over',min(len(a),len(b)),'ticks', '(pc',len(a),'msx',len(b),')')
