# Colina del parque Central en la tormenta: fénix, suelo y espada, cada uno a oscuras y alumbrado.
# Uso: hill.py (solo necesita numpy y Pillow)
import math,os
import numpy as np
from PIL import Image,ImageDraw
OUT=os.path.realpath(os.path.dirname(os.path.abspath(__file__))+'/../../..')+'/assets/story/intro/'; W,H=640,360
BAY=np.tile(np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32,(110,160))
rng=np.random.default_rng(4); GX=np.arange(W+80)-40.
def ground(x): return 256+42*(np.abs(x-320)/320)**1.7+2.5*np.sin(x/23)+1.5*np.sin(x/9)
def layer(draw):
    # la misma figura a oscuras y alumbrada
    o=[]
    for k in(0,1): im=Image.new('RGBA',(W,H+60)); draw(ImageDraw.Draw(im),(lambda dark,lit:tuple(lit if k else dark)+(255,))); o.append(np.asarray(im).astype(np.float32))
    return o
def phoenix(d,c):
    ED=c((15,22,38),(62,74,98))
    for s in(-1,1):
        # plumas anchas y redondas que se curvan hacia arriba, tres filas
        for row,(n,l0,l1,wd) in enumerate(((7,120,92,25),(6,96,66,21),(5,58,42,17))):
            for i in range(n-1,-1,-1):
                q=i/(n-1); an=math.radians(66-q*84); l=l0+(l1-l0)*q; x0,y0=320+s*(20+q*4),128+q*30; L_=[];R_=[]
                for a in np.linspace(0,1,9):
                    an2=an+.42*a*a; x=x0+math.cos(an+.21*a)*l*a*s; y=y0-math.sin(an+.21*a)*l*a; w=wd*.5*(.45+.55*math.sin(min(1,a/.7)*math.pi/2))*(math.sqrt(max(0,1-((a-.72)/.28)**2)) if a>.72 else 1)
                    nx,ny=math.sin(an2)*s,math.cos(an2); L_.append((x-nx*w,y-ny*w)); R_.append((x+nx*w,y+ny*w))
                v=(i%2)*8+row*15; d.polygon(L_+R_[::-1],fill=c((23+row*4,32+row*4,51+row*5),(98+v,112+v,134+v)),outline=ED)
                m=[((a[0]+b[0])/2,(a[1]+b[1])/2) for a,b in zip(L_,R_)]; d.line(m[:8],fill=c((18,26,43),(78,91,114)))
    B,Bl=c((30,40,60),(140,154,174)),c((36,48,70),(170,182,200))
    d.polygon([(304,140),(309,104),(311,84),(316,74),(326,72),(333,79),(332,96),(332,108),(337,140),(345,186),(336,222),(304,222),(295,186)],fill=B,outline=ED); d.polygon([(306,142),(311,106),(314,84),(318,78),(319,106),(317,150),(312,200),(304,200),(298,184)],fill=Bl)
    for y in range(120,200,13): d.arc((306,y,320,y+12),20,160,fill=ED); d.arc((320,y+5,334,y+17),20,160,fill=ED)
    for x1,y1,x2,y2 in((314,76,296,54),(318,73,308,44),(322,72,322,42)): d.polygon([(x1-2,y1+3),((x1+x2)/2-3,(y1+y2)/2),(x2,y2),((x1+x2)/2+3,(y1+y2)/2+1),(x1+4,y1+2)],fill=Bl,outline=ED)
    d.polygon([(332,79),(349,87),(345,91),(332,91)],fill=c((38,46,62),(186,176,150)),outline=ED); d.rectangle((325,81,328,83),fill=c((110,72,34),(255,190,90)))
    d.polygon([(284,218),(356,218),(364,266),(276,266)],fill=c((24,33,51),(108,120,140)),outline=ED); d.rectangle((277,216,363,224),fill=c((29,39,59),(132,145,164)),outline=ED)
def hill(d,c):
    y=ground(GX); d.polygon([(GX[0],H+60)]+list(zip(GX,y))+[(GX[-1],H+60)],fill=c((10,17,28),(38,72,58)))
    for i in range(5):
        o=9+i*17; d.polygon([(GX[0],H+60)]+list(zip(GX,y+o+5*np.sin(GX/31+i*2)))+[(GX[-1],H+60)],fill=c((9-i,16-i*2,26-i*3),(34-i*5,64-i*9,53-i*7)))
    for x in rng.uniform(-10,W+10,520):
        g=ground(x)+abs(rng.normal(0,1))*12; h=rng.uniform(3,9)*(1+(g-256)/90); l=rng.uniform(-3,1); d.line([(x,g+2),(x+l,g-h)],fill=c((12,20,32),(60,108,78)) if rng.random()<.5 else c((8,14,24),(40,80,62)))
def sword(d0,c):
    # mas baja que el fenix
    class D:
        def __getattr__(self,n):
            q=lambda x,y:(320+(x-320)*.8,262+(y-262)*.74)
            def g(p,*a,**k):
                if isinstance(p[0],tuple): p=[q(*e) for e in p]
                else: p=[v for e in(q(*p[:2]),q(*p[2:])) for v in e]
                return getattr(d0,n)(p,*a,**k)
            return g
    d=D()
    o=c((8,12,22),(30,34,54)); m=320
    d.polygon([(m-9,112),(m+9,112),(m+9,262),(m-9,262)],fill=o); d.polygon([(m-7,112),(m,112),(m,262),(m-7,262)],fill=c((44,58,84),(214,226,240))); d.polygon([(m+1,112),(m+7,112),(m+7,262),(m+1,262)],fill=c((28,38,60),(136,154,186))); d.line([(m,120),(m,250)],fill=c((22,30,50),(108,126,160)),width=2)
    d.rounded_rectangle((m-37,99,m+37,113),4,fill=o); d.rectangle((m-34,102,m+34,110),fill=c((50,44,40),(230,176,72))); d.rectangle((m-34,102,m+34,104),fill=c((64,58,52),(255,222,130))); d.rectangle((m-6,101,m+6,111),fill=c((56,30,40),(214,64,72)))
    d.rectangle((m-6,66,m+6,99),fill=o)
    for i in range(5): d.rectangle((m-4,68+i*6,m+4,71+i*6),fill=c((44,24,34),(150,48,66))); 
    d.ellipse((m-9,50,m+9,68),fill=o); d.ellipse((m-6,53,m+6,65),fill=c((56,48,42),(250,200,92)))
    d.polygon([(278,272),(284,254),(300,246),(311,250),(322,244),(338,247),(354,254),(364,272)],fill=c((20,28,44),(98,108,126)),outline=o); d.polygon([(284,254),(300,246),(311,250),(304,262),(290,266)],fill=c((26,35,53),(136,148,164))); d.polygon([(322,244),(338,247),(344,258),(326,262)],fill=c((24,32,50),(122,134,152)))
for name,draw in(('phoenix',phoenix),('hill',hill),('sword',sword)):
    for k,a in zip(('dark','lit'),layer(draw)): Image.fromarray(a.astype(np.uint8)).save(f'{OUT}{name}_{k}.png',optimize=True)
yy,xx=np.mgrid[0:H+60,0:W]; a=np.clip(1-np.hypot(xx-320,(yy-185)*.7)/150,0,1)**1.8*.55; a=np.floor(a*14+BAY[:H+60,:W])/14
Image.fromarray(np.dstack([np.full_like(a,255),np.full_like(a,206),np.full_like(a,120),a*255]).astype(np.uint8)).save(OUT+'sword_glow.png',optimize=True)
BOLT=[(352,-20)]; _r=np.random.default_rng(11)
for i in range(1,12): q=i/12; BOLT.append((352-32*q+_r.uniform(-15,15)*(1-q*.6),-20+126*q))
BOLT.append((320,107))
def bolt():
    im=Image.new('L',(W,180)); d=ImageDraw.Draw(im); P=[(x,y+40) for x,y in BOLT]; d.line(P,fill=110,width=7); d.line(P,fill=255,width=3)
    for j,s in((4,-1),(7,1)): x,y=P[j]; d.line([(x,y),(x+s*18,y+9),(x+s*26,y+24),(x+s*44,y+34)],fill=170)
    return np.asarray(im)
# empieza 40 pixeles arriba de la pantalla
a=bolt(); Image.fromarray(np.dstack([np.full_like(a,250),np.full_like(a,252),np.full_like(a,255),a]).astype(np.uint8)).save(OUT+'strike.png',optimize=True)
