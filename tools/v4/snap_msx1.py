import sys, subprocess
sys.path.insert(0,'tools/v4')
from snap_v4 import render, PAL
from PIL import Image
times=[float(x) for x in sys.argv[1].split(',')]; rom=sys.argv[2] if len(sys.argv)>2 else 'out/VOLCABAMBA_MSX_V4.rom'
cmds=['set throttle off','after time 5 { keymatrixdown 8 0x01 }']
for t in times:
    cmds.append(f'after time {t} {{ set f [open /tmp/m1_{t}.bin wb]; puts -nonewline $f [debug read_block VRAM 0 0x4000]; for {{set i 0}} {{$i < 8}} {{incr i}} {{ puts -nonewline $f [binary format c [vdpreg $i]] }}; close $f }}')
cmds.append(f'after time {max(times)+0.1} exit')
open('/tmp/m1s.tcl','w').write('\n'.join(cmds)+'\n')
subprocess.run(['timeout','400','xvfb-run','-a','openmsx','-machine','C-BIOS_MSX1','-cart',rom,'-romtype','ASCII16','-script','/tmp/m1s.tcl'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
ims=[]
for t in times:
    d=open(f'/tmp/m1_{t}.bin','rb').read(); v=d[:0x4000]; r=list(d[0x4000:])
    im=render(v+bytes(0x1C000),[r[0],r[1],r[2],r[3],r[4],0x3F,r[6],r[7]]+[0]*16); px=im.load()
    sat=r[5]*128; spat=(r[6]&7)*0x800
    for s in range(32):
        y=v[sat+s*4]
        if y==208: break
        x=v[sat+s*4+1]; p=v[sat+s*4+2]&0xFC; c=v[sat+s*4+3]
        if c&0x80: x-=32
        for row in range(16):
            yy=(y+1+row)&255
            if yy>=192: continue
            for half in (0,1):
                bits=v[spat+p*8+half*16+row]
                for b in range(8):
                    if bits&(0x80>>b):
                        xx=x+half*8+b
                        if 0<=xx<256 and c&15: px[xx,yy]=PAL[c&15]
    ims.append(im)
W=Image.new('RGB',(256*len(ims),192))
for i,im in enumerate(ims): W.paste(im,(i*256,0))
W.resize((512*len(ims),384),Image.NEAREST).save('/tmp/m1grid.png')
