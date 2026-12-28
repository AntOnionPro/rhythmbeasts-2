# usage: template_frames.py out.ase W H frames "tag:first:count ..." layer1 layer2 ...
import struct,sys,zlib
out,W,H,N,tags,*names=sys.argv[1:]; W,H,N=int(W),int(H),int(N)
def chunk(t,d): return struct.pack('<IH',len(d)+6,t)+d
z=zlib.compress(bytes(W*H*4)); frames=b''
for f in range(N):
    c=[]
    if f==0:
        for n in names:
            b=n.encode(); c.append(chunk(0x2004,struct.pack('<HHHHHHB3xH',3,0,0,0,0,0,255,len(b))+b))
    for i in range(len(names)): c.append(chunk(0x2005,struct.pack('<HhhBH7xHH',i,0,0,255,2,W,H)+z))
    if f==0 and tags:
        T=[t.split(':') for t in tags.split()]; d=struct.pack('<H8x',len(T))
        for k,(n,a,m) in enumerate(T): b=n.encode(); d+=struct.pack('<HHB8x3BxH',int(a),int(a)+int(m)-1,0,(90+k*37)%256,(k*83)%256,200,len(b))+b
        c.append(chunk(0x2018,d))
    body=b''.join(c); frames+=struct.pack('<IHHH2xI',len(body)+16,0xF1FA,len(c),100,0)+body
hd=struct.pack('<IHHHHHIH8xB3xHBB',128+len(frames),0xA5E0,N,W,H,32,1,100,0,0,1,1).ljust(128,b'\0')
open(out,'wb').write(hd+frames)
