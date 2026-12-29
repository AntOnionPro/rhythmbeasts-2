# Crea un .ase vacío. Uso: plantilla.py salida.ase W H cuadros capa1 capa2 ...
import struct,sys,zlib
out,W,H,F,*names=sys.argv[1:]; W,H,F=int(W),int(H),int(F)
def chunk(t,d): return struct.pack('<IH',len(d)+6,t)+d
z=zlib.compress(bytes(W*H*4)); frames=b''
for f in range(F):
    c=[]
    if f==0:
        for n in names:
            b=n.encode(); c.append(chunk(0x2004,struct.pack('<HHHHHHB3xH',3,0,0,0,0,0,255,len(b))+b))
    for i in range(len(names)): c.append(chunk(0x2005,struct.pack('<HhhBH7xHH',i,0,0,255,2,W,H)+z))
    body=b''.join(c); frames+=struct.pack('<IHHH2xI',len(body)+16,0xF1FA,len(c),1500,0)+body
hd=struct.pack('<IHHHHHIH8xB3xHBB',128+len(frames),0xA5E0,F,W,H,32,1,1500,0,0,1,1).ljust(128,b'\0')
open(out,'wb').write(hd+frames)
