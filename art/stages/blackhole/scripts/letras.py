# Saca la forma de cada letra del título del menú y la pasa a los tamaños de las plataformas.
import json,numpy as np
from collections import deque
from PIL import Image
import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
P='../../../../assets/menu/'
n=np.array(Image.open(P+'title_neon.png').convert('RGBA')).astype(int); t=np.array(Image.open(P+'title.png').convert('RGBA')).astype(int)
H,W=n.shape[:2]; line=(n[...,3]>200)&(n[...,:3].max(2)>215)
lab=np.zeros((H,W),int); regs=[]
for y in range(H):
    for x in range(W):
        if line[y,x] or lab[y,x]: continue
        k=len(regs)+1; q=deque([(y,x)]); lab[y,x]=k; c=[]
        while q:
            a,b=q.popleft(); c.append((a,b))
            for d,e in((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
                if 0<=d<H and 0<=e<W and not line[d,e] and not lab[d,e]: lab[d,e]=k; q.append((d,e))
        regs.append(c)
print([(len(c),min(p[1] for p in c),max(p[1] for p in c),min(p[0] for p in c)) for c in regs if len(c)>25])
faces=sorted([c for c in regs if len(c)>330 and (0,0) not in c],key=lambda c:min(p[1] for p in c))
print(len(faces)); L=[]
for c in faces:
    m=np.zeros((H,W),bool)
    for p in c: m[p]=1
    g=m.copy(); g[1:]|=m[:-1]; g[:-1]|=m[1:]; g[:,1:]|=m[:,:-1]; g[:,:-1]|=m[:,1:]; L.append(m|(g&line))
def make(ids,w):
    al=np.any([L[i] for i in ids],0); ys,xs=np.where(al); x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1; s=w/(x1-x0); h=round((y1-y0)*s)
    out=[['.']*w for _ in range(h)]
    for k,i in enumerate(ids):
        a=np.array(Image.fromarray((L[i][y0:y1,x0:x1]*255).astype('uint8')).resize((w,h),Image.LANCZOS))>127
        for y,x in zip(*np.where(a)): out[y][x]=chr(65+i)
    return [''.join(r) for r in out]
R={'todo':make(range(12),368),'beasts':make(range(6,12),368),'rh':make([0,1],108),'yt':make([2,3],108),'hm':make([4,5],108),'rh2':make([0,1],80),'be':make([6,7],100),'ts':make([10,11],100)}
print({k:(len(v[0]),len(v)) for k,v in R.items()})
# Para el juego: cada letra de BEASTS por separado, y los pares de RHYTHM que giran.
B=R['beasts']; M={}; tl=[]
for k in range(6):
    c=chr(71+k); xs=[x for r in B for x,v in enumerate(r) if v==c]; a,b=min(xs),max(xs)+1
    M['b%d'%k]=[''.join(v if v==c else '.' for v in r[a:b]) for r in B]; tl.append((a,min(x for x,v in enumerate(B[1]) if v==c)))
rail=[0]+[t for _,t in tl[1:]]+[368]
for n,i in(('rh',[0,1]),('yt',[2,3]),('hm',[4,5])): M[n]=make(i,88)
info={'b%d'%k:[tl[k][0],rail[k]-tl[k][0],rail[k+1]-tl[k][0]] for k in range(6)}
print(info,{k:(len(v[0]),len(v)) for k,v in M.items()})
open('letras-juego.js','w').write('var LET='+json.dumps(M)+',INFO='+json.dumps(info)+';')
