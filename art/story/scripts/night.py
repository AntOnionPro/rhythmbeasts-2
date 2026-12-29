# Cielo pintado del inicio de la historia: guarda hacia dónde van las pinceladas, su color y las
# estrellas de las constelaciones. Uso: night.py (solo necesita numpy y Pillow)
import math,os
import numpy as np
from PIL import Image,ImageDraw
ROOT=os.path.realpath(os.path.dirname(os.path.abspath(__file__))+'/../../..'); OUT=ROOT+'/assets/story/intro/'
W,H,EDGE=640,360,20
BAY=np.tile(np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32,(100,170))
rng=np.random.default_rng(7)
C=lambda s:np.array([[int(h[i:i+2],16) for i in(0,2,4)] for h in s.split()],np.float32)
RAMP=C('03040e 070c24 0e1a48 18347a 2856a2 3f7cbc 68a4c8 a0c8c0 dcdca0 f8e080 fcc84c')
# galaxias: x y radio achatado angulo giro brazos apertura brillo tinte
# huecos casi negros: x y ancho alto fuerza; de la primera sale la Tierra
VOID=[(350,214,62,48,.97),(150,176,70,40,.7),(300,300,80,34,.75),(500,176,60,34,.7),(300,70,34,26,.5)]
GAL=[(256,142,122,.56,-.50,1,2,.34,1.0,(0,0,0)),(444,286,66,.46,.75,-1,3,.42,.86,(-14,10,-4)),(196,34,46,.52,.35,-1,2,.30,.80,(16,4,-22)),
 (408,66,84,.30,-.62,1,2,.36,.84,(0,8,6)),(-8,196,66,.66,1.1,1,2,.3,.62,(10,0,-10)),(650,176,68,.50,-1.0,-1,3,.4,.66,(-8,8,0)),
 (196,322,56,.36,-.25,1,2,.38,.70,(-10,10,0)),(338,20,20,.7,.4,1,2,.4,.7,(20,8,-20)),(622,352,44,.5,.5,1,2,.33,.6,(0,0,0)),(18,356,38,.4,-.7,-1,2,.4,.55,(14,4,-14)),(352,330,17,.6,1.2,-1,2,.4,.62,(0,8,0))]
_w=np.random.default_rng(23); _K=[(_w.uniform(0,2*np.pi),_w.uniform(.006,.022)*(1+i*.45),_w.uniform(0,6.28),1/(1+i*.4)) for i in range(9)]
def noise(x,y,o=0):
    # manchas suaves sin repeticion, de -1 a 1
    v=0*x
    for a,k,p,m in _K: a=a+o*1.7; v=v+m*np.sin((x*np.cos(a)+y*np.sin(a))*k+p+o*2.3+1.3*np.sin((y*np.cos(a)-x*np.sin(a))*k*.7+p*2))
    return v/2.6
def gal(x,y,g):
    # deformadas, para que ninguna sea un ovalo perfecto
    cx,cy,R,ti,ro,s,arms,op,br,hu=g; x=x+noise(x,y,cx*.01)*R*.13; y=y+noise(x,y,cy*.013+3)*R*.13
    dx=x-cx;dy=y-cy;c,q=math.cos(ro),math.sin(ro); u=dx*c+dy*q; v=(-dx*q+dy*c)/ti; return u,v,np.hypot(u,v)+.1
KA=.355
def animal(n,c,flip,col,out,inner):
    # solo estrellas: grandes en las esquinas y chicas repartidas sin orden entre ellas
    st=[]
    def add(l,closed,big):
        l=[np.array(q,float) for q in l]
        for q in l: st.append((q,big))
        for a,b in zip(l,l[1:]+(l[:1] if closed else [])):
            m=int(np.hypot(*(b-a))*KA/5.2)
            for i in range(1,m): st.append((a+(b-a)*(i+rng.uniform(-.2,.2))/m+rng.normal(0,.9,2)/KA*.55,1 if rng.random()<.16 else 0))
    add(out,True,2)
    for l in inner: add(l[:-1] if l[0]==l[-1] and len(l)>2 else l,l[0]==l[-1] and len(l)>2,3 if len(l)==1 else 1)
    p=(np.array([q for q,_ in st])-[195,172])*KA
    if flip: p=p*[-1,1]
    return dict(c=c,p=p,z=[b for _,b in st],col=np.array(col,np.float32),ph=rng.random(len(p)))
AN=[
 animal('wolf',(98,96),0,(205,222,255),[(155,12),(135,100),(90,125),(55,182),(35,235),(130,278),(180,312),(325,318),(352,285),(328,250),(330,150),(357,35),(290,98),(222,102)],
  [[(198,212),(262,240)],[(303,216),(328,236)],[(205,184),(275,162)],[(130,278),(225,302),(310,292)],[(160,60),(168,120)]]),
 animal('pig',(98,240),0,(255,206,214),[(12,75),(50,16),(105,25),(128,58),(262,52),(305,18),(362,60),(345,118),(335,165),(342,250),(270,328),(80,328),(15,290),(14,130)],
  [[(128,58),(110,125),(60,137),(14,130)],[(185,178),(325,175),(342,220),(325,265),(215,268),(178,225),(185,178)],[(172,95),(172,135)],[(282,95),(282,135)],[(145,52),(200,80)],[(308,60),(255,80)],[(238,212)],[(285,212)]]),
 animal('eagle',(542,96),1,(255,232,176),[(152,18),(245,18),(280,68),(350,75),(388,130),(380,202),(340,170),(262,182),(278,240),(235,335),(120,320),(62,245),(35,130),(45,70),(112,50)],
  [[(280,68),(250,130),(262,182)],[(205,98)],[(165,60),(238,86)],[(255,140),(340,145)],[(62,245),(130,215),(180,270),(278,240)]]),
 animal('panda',(542,240),1,(226,250,232),[(18,105),(20,48),(60,14),(112,24),(142,48),(272,46),(302,18),(368,14),(388,60),(384,105),(358,115),(366,190),(360,270),(310,328),(90,328),(25,270),(24,180),(46,115)],
  [[(150,170),(185,150),(224,165),(226,215),(185,245),(145,215),(150,170)],[(275,165),(310,150),(346,165),(346,215),(310,238),(275,210),(275,165)],[(195,195)],[(312,195)],[(240,228),(282,228)],[(232,268),(260,254),(290,268)],[(46,115),(142,48)],[(272,46),(358,115)]])]
def flow(x,y):
    e=3.; vx=1.1+(noise(x,y+e)-noise(x,y-e))*26; vy=.25-(noise(x+e,y)-noise(x-e,y))*26
    for g in GAL:
        u,v,d=gal(x,y,g); R,ti,ro,s=g[2:6]; k=np.minimum(3*np.exp(-(d/(R*.95))**4),1); o=.16*s
        a,b=s*(-v/d-u/d*o*s),s*(u/d-v/d*o*s)*ti; c,q=math.cos(ro),math.sin(ro); vx=vx*(1-k)+4*k*(a*c-b*q); vy=vy*(1-k)+4*k*(a*q+b*c)
    n=np.hypot(vx,vy)+1e-6; return vx/n,vy/n
def value(x,y,hue=False):
    v=.055+.10*np.clip(noise(x*1.3,y*1.6,5)+.15,0,1)+.05*noise(x*3,y*4,9); h=np.zeros(np.shape(x)+(3,))
    dark=np.zeros_like(x)
    for a in AN: dark=np.maximum(dark,np.exp(-(((x-a['c'][0])/84)**4+((y-a['c'][1])/72)**4)))
    v=v*(1-.6*dark)
    for g in GAL:
        u,w,d=gal(x,y,g); R,s,arms,op,br,hu=g[2],*g[5:]; q=d/R; a=np.arctan2(w,u)*s
        arm=(.5+.5*np.cos(arms*(a+np.log(q+.03)/op)))**1.5*(.75+.5*noise(x*4,y*4,g[0]*.1)); f=np.exp(-(q/.88)**3.2)
        t=br*(arm*(.94-.46*q)+.74*np.exp(-(q/.17)**1.7)+.06); k=np.clip(f*1.25,0,1)*np.clip(1-.45*dark,0,1); v=v*(1-k)+np.clip(t,0,1.02)*k; h+=k[...,None]*np.array(hu)
    for cx,cy,a,b,k in VOID: v=v*(1-k*np.exp(-(((x-cx)/a)**2+((y-cy)/b)**2)**1.6))
    return (v,h) if hue else v
def save(a,name): Image.fromarray(np.clip(np.round(a),0,255).astype(np.uint8)).save(OUT+name+'.png',optimize=True)
yy,xx=np.mgrid[-EDGE:H+EDGE,-EDGE:W+EDGE].astype(np.float32); vx,vy=flow(xx,yy); v,h=value(xx,yy,True)
save(np.dstack([vx*127+128,vy*127+128,np.clip(v,0,1)*255]),'night_flow'); save(h*2+128,'night_tint')
save(RAMP[np.clip((np.clip(v-.05,0,1)*10+(BAY[:H+2*EDGE,:W+2*EDGE]-.5)).astype(int),0,10)]*.85,'night_ground')
# lo lejos que esta cada punto de la primera estrella; irregular, para que la pintura no avance en circulo
save(np.hypot(xx-320,(yy-180)*1.1)*(1+.22*noise(xx*2,yy*2,2))/700*255,'night_reach')
S=np.zeros((19,19*9,4)); S[...,:3]=255
for s in range(9):
    for dx in range(-s,s+1):
        for dy in range(-s,s+1):
            e=abs(dx)+abs(dy)
            if e<=s and (dx==0 or dy==0 or e<2): S[9+dy,s*19+9+dx,3]=255*(1-e/(s+1.5))
save(S,'stars')
DOTS=[(_w.uniform(0,W),_w.uniform(0,H),_w.random(),_w.random()) for _ in range(1900)]
DOTS=[q for q in DOTS if noise(q[0]*1.8,q[1]*1.8,6)*.55+.36>((q[2]*7919)%1) and math.hypot((q[0]-350)/40,(q[1]-214)/32)>1]
def pack(l): return 'PackedVector4Array('+', '.join(f'{float(v):.4g}' for q in l for v in q)+')'
loose=[(round(x),round(y),2 if a>.98 else 1 if a>.86 else 0,.38+.55*b) for x,y,a,b in DOTS]
t='[gd_resource type="Resource" script_class="StoryStars" format=3]\n\n[ext_resource type="Script" path="res://src/ui/story/story_stars.gd" id="1_stars"]\n\n[resource]\nscript = ExtResource("1_stars")\n'
t+='loose = '+pack(loose)+'\n'
for name,a in zip(('wolf','pig','eagle','panda'),AN): t+=name+' = '+pack([(x+a['c'][0],y+a['c'][1],z,ph) for (x,y),z,ph in zip(a['p'],a['z'],a['ph'])])+'\n'
open(ROOT+'/data/story/night_stars.tres','w').write(t)
