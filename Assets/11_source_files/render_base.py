from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math,json,re,hashlib,wave,struct
ROOT=Path(__file__).resolve().parents[1]
INK='#10232d';PAPER='#e9f4e9';MINT='#72e3bf';GOLD='#ffca70';TEAL='#28515c';GHOST='#dca1ef'
DIRS=['front','back','left','right']
def save(im,path):
    p=ROOT/path;p.parent.mkdir(parents=True,exist_ok=True);im.save(p,optimize=True)
def canvas(size=256):
    im=Image.new('RGBA',(size,size));return im,ImageDraw.Draw(im)
def grad(w,h,first,last):
    a=bytes.fromhex(first[1:]);b=bytes.fromhex(last[1:]);im=Image.new('RGB',(w,h));d=ImageDraw.Draw(im)
    for y in range(h):
        f=y/max(1,h-1);d.line((0,y,w,y),fill=tuple(round(x*(1-f)+z*f) for x,z in zip(a,b)))
    return im
def font(px,bold=False):return ImageFont.truetype('C:/Windows/Fonts/segoeui'+('b' if bold else '')+'.ttf',px)
def shadow(im,box,opacity=85,blur=7):
    m=Image.new('RGBA',im.size);ImageDraw.Draw(m).ellipse(box,fill=(5,21,29,opacity));im.alpha_composite(m.filter(ImageFilter.GaussianBlur(blur)))
def rr(d,box,r,fill,outline=None,w=1):d.rounded_rectangle(box,r,fill,outline,w)
def render_base():
    for name in ['basic','variant','start','checkpoint','exit']:
        im=grad(128,128,'#a1bab1','#7e9f9f').convert('RGBA');d=ImageDraw.Draw(im);d.line((0,127,127,127,127,0),fill='#638787',width=2)
        if name=='variant':d.line((18,92,42,93),fill='#87aaa7',width=2)
        if name not in ['basic','variant']:
            c={'start':MINT,'checkpoint':GOLD,'exit':'#eab16d'}[name];rr(d,(13,13,114,114),10,None,c,3)
        save(im,'03_environment/floors/floor_'+name+'.png')
    for i in range(16):save(wall(i),f'03_environment/walls/wall_mask_{i:02}.png')
    for name,cold in [('dry',False),('chilled',True)]:
        w=wall(15,cold);save(w,f'03_environment/decorations/stock_{name}_h.png');save(w.transpose(Image.Transpose.ROTATE_90),f'03_environment/decorations/stock_{name}_v.png')
def wall(mask,cold=False):
    im=grad(128,128,'#577d80','#2b4c55').convert('RGBA');d=ImageDraw.Draw(im)
    d.rectangle((3,17,124,111),fill='#203e49')
    tones=['#d1ac62','#b98469','#79b3a6','#97b5be','#d7c9a3','#6685a1']
    for y in [28,68]:
        for j in range(6):
            x=10+j*19;col=tones[(j+(3 if y>40 else 0)+(3 if cold else 0))%6]
            rr(d,(x,y,x+14,y+23),2,col,'#243b44',1);d.rectangle((x+2,y+3,x+10,y+5),fill='#e9d4a9');d.line((x+3,y+12,x+9,y+12),fill='#416a6d',width=2)
        d.line((0,y+27,127,y+27),fill='#718f8e',width=3)
    for i,box in enumerate([(0,0,127,5),(121,0,127,127),(0,112,127,127),(0,0,5,127)]):
        if not mask&(1<<i):d.rectangle(box,fill=('#8ca7a5','#1c3641','#18323e','#627f86')[i])
    return im
