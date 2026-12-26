#!/usr/bin/env python3
"""Render a VRAM capture (16 KiB + R0..R11 + 16x RGB(0-7)) of SCREEN 2 (TMS9918,
sprite mode 1) or SCREEN 4 (V9938/V9958 G3, sprite mode 2) as the VDP shows it."""
import sys
from PIL import Image
TMS=[(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),
     (252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
def render(path, msx1=None, scale=1):
    d=open(path,'rb').read(); v=d[:0x4000]; r=d[0x4000:0x400c]; p=d[0x400c:0x400c+48]
    g3 = bool(r[0] & 0x04)
    if msx1 is None: msx1 = not g3
    pal = TMS if msx1 else [tuple(p[i*3+k]*255//7 for k in range(3)) for i in range(16)]
    name=(r[2]&15)*0x400; col=0x2000 if r[3]&0x80 else 0; pat=0x2000 if r[4]&4 else 0
    cmask=((r[3]&0x7F)<<6)|0x3F; pmask=((r[4]&3)<<11)|0x7FF
    back=r[7]&15
    im=Image.new('RGB',(256,192),pal[back]); px=im.load()
    if not r[1]&0x40:                       # display disabled: backdrop only
        return im.resize((256*scale,192*scale),Image.NEAREST) if scale!=1 else im
    for y in range(192):
        for cx in range(32):
            ch=v[name+(y//8)*32+cx]; idx=((y//64)<<11)|(ch<<3)|(y&7)
            pb=v[pat+(idx&pmask)]; c=v[col+(idx&cmask)]
            fg,bg=c>>4,c&15
            for b in range(8):
                cc=fg if pb&(0x80>>b) else bg
                if cc: px[cx*8+b,y]=pal[cc]
    size=16 if r[1]&2 else 8; mag=2 if r[1]&1 else 1
    if g3:
        sat=((r[5]&0xFC)<<7)&0x3FFF; scol=(sat-0x200)&0x3FFF; term=216; perline=8
    else:
        sat=(r[5]&0x7F)<<7; term=208; perline=4
    spat=(r[6]&7)<<11
    spr=[]
    for i in range(32):
        y=v[sat+i*4]
        if y==term: break
        spr.append((i,y,v[sat+i*4+1],v[sat+i*4+2],v[sat+i*4+3]))
    cnt=[0]*192; owner={}
    layer={}   # (x,y) -> (base colour, cc-or)
    for i,y,x,pn,attr in spr:
        yy=(y+1)&255
        if yy>=224: yy-=256
        if size==16: pn&=0xFC
        for row in range(size*mag):
            sy=yy+row
            if not 0<=sy<192: continue
            if cnt[sy]>=perline: continue
            cnt[sy]+=1
            rr=row//mag
            if g3:
                cb=v[scol+i*16+rr]; color=cb&15; cc=bool(cb&0x40); ec=bool(cb&0x80)
            else:
                color=attr&15; cc=False; ec=bool(attr&0x80)
            sx0=x-32 if ec else x
            for colx in range(size*mag):
                sx=sx0+colx
                if not 0<=sx<256: continue
                c_=colx//mag
                q=(c_//8)*16+rr if size==16 else rr
                if not v[spat+pn*8+q]&(0x80>>(c_&7)): continue
                key=(sx,sy)
                if key not in layer:
                    if not cc: layer[key]=[color,i]
                else:
                    if cc and layer[key][1] < i: layer[key][0]|=color
    for (sx,sy),(c_,_) in layer.items():
        if c_: px[sx,sy]=pal[c_]
    if scale!=1: im=im.resize((256*scale,192*scale),Image.NEAREST)
    return im
if __name__=='__main__':
    render(sys.argv[1], scale=int(sys.argv[3]) if len(sys.argv)>3 else 1).save(sys.argv[2])
