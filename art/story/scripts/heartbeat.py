# Latido del inicio de la historia: crece hasta que entra la canción. Uso: heartbeat.py
import os,subprocess,tempfile,wave
import numpy as np
OUT=os.path.realpath(os.path.dirname(os.path.abspath(__file__))+"/../../..")+"/assets/music/heartbeat.ogg"
SR=48000; x=np.zeros(SR*13); B=60/70
def tum(f,k,d):
    t=np.arange(int(.38*SR))/SR; w=2*np.pi*np.cumsum(f*(1+1.1*np.exp(-t*38)))/SR
    s=np.sin(w)+.45*np.sin(2*w)+.18*np.sin(3*w); return np.tanh(s*1.4)*np.exp(-t*d)*np.minimum(t/.004,1)*k
for n in range(12,-1,-1):
    a=10.5-n*B; g=.34+.5*(12-n)/12
    if n==0: g=.45
    for o,f,k,d in((0,52,1,13),(.24,64,.62,17)):
        s=tum(f,g*k,d); i=int((a+o)*SR); x[i:i+len(s)]+=s
x=np.clip(x*.8,-1,1)
with tempfile.NamedTemporaryFile(suffix='.wav') as f:
    with wave.open(f.name,'wb') as w: w.setparams((1,2,SR,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-v','error','-y','-i',f.name,'-map_metadata','-1','-c:a','libvorbis','-q:a','5',OUT],check=True)
