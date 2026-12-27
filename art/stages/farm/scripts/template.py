# usage: template.py out.ase W H layer1 layer2 ...
import struct,sys,zlib
out,W,H,*names=sys.argv[1:]; W,H=int(W),int(H)
def chunk(t,d): return struct.pack('<IH',len(d)+6,t)+d
c=[]
for n in names:
    b=n.encode(); c.append(chunk(0x2004,struct.pack('<HHHHHHB3xH',3,0,0,0,0,0,255,len(b))+b))
z=zlib.compress(bytes(W*H*4))
for i in range(len(names)): c.append(chunk(0x2005,struct.pack('<HhhBH7xHH',i,0,0,255,2,W,H)+z))
body=b''.join(c); fr=struct.pack('<IHHH2xI',len(body)+16,0xF1FA,len(c),100,0)+body
hd=struct.pack('<IHHHHHIH8xB3xHBB',128+len(fr),0xA5E0,1,W,H,32,1,100,0,0,1,1).ljust(128,b'\0')
open(out,'wb').write(hd+fr)
