# Compone las fotos con el arte del juego y pasa a JS lo que necesitan las estampas.
# Uso: photos.py assets salida.js
import sys,json,math
from PIL import Image
A,out=sys.argv[1:]; I={}
op=lambda p:Image.open(f'{A}/{p}').convert('RGBA')
def cell(p,x,y,w,h): return op(p).crop((x*w,y*h,x*w+w,y*h+h))
def trim(im): return im.crop(im.getchannel('A').point(lambda v:255 if v>40 else 0).getbbox())
def keep(n,im): I[n]={'w':im.width,'h':im.height,'d':im.tobytes().hex()}
STAGE={n:op(f'stages/{n}/stage.png') for n in ('lava','cherry','farm','sky','beach')}
who=lambda n,x,y:trim(cell(f'characters/{n}/{n}.png',x,y,112,96))
def photo(n,stage,x,y,things=(),thumb=None):
    im=STAGE[stage].copy()
    for t,tx,floor in things: im.alpha_composite(t,(tx,floor-t.height))
    im=im.crop((x,y,x+190,y+108)); im.save(f'{A}/album/photos/{n}.png')
    if thumb: keep(n,im.crop((thumb[0],thumb[1],thumb[0]+52,thumb[1]+52)))
wolf=cell('characters/wolf/wolf.png',6,0,112,96); wolf.alpha_composite(cell('characters/wolf/wolf_fists.png',6,0,112,96)); wolf=trim(wolf)
hay=op('stages/farm/hay.png').crop((0,0,30,22)); F=333
photo('wolf','lava',225,236,[(wolf,292,F)])
photo('pig','farm',24,236,[(hay,64,F),(who('pig',6,7),112,F)])
photo('panda','cherry',300,236,[(who('panda',4,8),352,F)])
photo('eagle','sky',150,112,[(who('eagle',0,9),204,193)])
photo('turtle','beach',30,215,[(who('turtle',1,4),66,289)])
photo('lava','lava',30,165); photo('cherry','cherry',225,12); photo('farm','farm',0,8); photo('sky','sky',150,10); photo('beach','beach',100,118)
burst=cell('stages/lava/burst.png',5,0,128,104)
photo('eruption','lava',205,230,[(burst,260,F),(who('wolf',0,0),218,F)],(93,2))
fire=cell('characters/pig/flames.png',0,3,96,64)
photo('oink','farm',250,236,[(who('pig',6,7),270,F),(fire,336,F),(fire,404,F)],(28,28))
gust=cell('characters/panda/gust.png',0,0,96,56)
photo('petals','cherry',300,236,[(gust,384,325),(who('panda',7,8),310,F)],(14,42))
hunt=who('eagle',2,9)
photo('hunt','sky',240,80,[(hunt,300,182)],(66,28))
cloud=cell('characters/turtle/cloud.png',0,0,140,56); drop=op('characters/turtle/acid_drop.png')
photo('acid_storm','beach',30,180,[(who('turtle',5,7),52,284),(cloud,84,238)]+[(drop,x,y) for x,y in ((100,262),(124,250),(146,272),(168,256),(190,266))],(94,4))
# Discos
def disc(r,c):
    s=2*r+1; im=Image.new('RGBA',(s,s)); lab=round(r*.4)
    for y in range(s):
        for x in range(s):
            dx,dy=x-r,y-r; d=math.hypot(dx,dy)
            if d>r+.3: continue
            a=math.atan2(dy,dx); shine=abs(math.cos(a-.8))>.955
            col=(18,12,24) if d>r-1 else (52,42,66) if shine else (34,26,44) if int(d)%3 else (24,18,32)
            if shine and int(d)%3==1: col=(92,80,110)
            if d<lab+1: col=(18,12,24)
            if d<lab: col=c[0] if dy<0 else c[1]
            if d<max(1.2,r*.06): col=(245,232,205)
            im.putpixel((x,y),col+(255,))
    return im
for n,stage,box,c in (('steel_resolve','lava',(410,80),((240,110,60),(190,50,50))),('cerezos_y_bambu','cherry',(270,120),((250,150,190),(210,90,140))),('rapid_response','sky',(205,20),((130,200,240),(70,130,200)))):
    im=Image.new('RGBA',(190,108),(38,26,46,255))
    for y in range(108):
        for x in range(190):
            if (x+y*2)//9%2: im.putpixel((x,y),(44,31,54,255))
    im.alpha_composite(disc(42,c),(88,12)); im.paste((14,9,18,255),(24,10,115,102)); im.paste((250,240,220,255),(23,8,113,100))
    im.paste(STAGE[stage].crop((box[0],box[1],box[0]+86,box[1]+88)),(25,10)); im.save(f'{A}/album/photos/{n}.png'); keep(n,disc(21,c))
for i,n in enumerate(['wolf','panda',None,'pig','eagle','turtle']):
    if n: keep('face-'+n,op('select/portraits.png').crop((i*52,0,i*52+52,52))); keep('shape-'+n,trim(op(f'characters/{n}/portrait.png')))
for i,n in ((0,'lava'),(1,'cherry'),(3,'farm'),(4,'sky'),(5,'beach')): keep('view-'+n,op('select/stages.png').crop((i*112+22,13,i*112+90,50)))
keep('letras',op('fonts/menu/menu_font.png'))
M={}
import re
for l in open(A+'/fonts/menu/menu_font.fnt'):
    if l.startswith('char id'):
        v={k:int(x) for k,x in re.findall(r'(\w+)=(-?\d+)',l)}; M[chr(v['id'])]=[v['x'],v['y'],v['width'],v['height'],v['xadvance']]
C=[['face-'+n,'face','rojo'] for n in ('wolf','pig','panda','eagle','turtle')]+[['view-'+n,'wide','azul'] for n in ('lava','cherry','farm','sky','beach')]+[[n,'face','rojo'] for n in ('eruption','oink','petals','hunt','acid_storm')]+[['steel_resolve','disc','naranja'],['cerezos_y_bambu','disc','rosa'],['rapid_response','disc','azul']]
open(out,'w').write(f'var IMG={json.dumps(I)};var MF={json.dumps(M)};var CARDS={json.dumps(C)};var SHAPES={json.dumps(["shape-"+n for n in ("wolf","pig","panda","eagle","turtle")])};\n')
