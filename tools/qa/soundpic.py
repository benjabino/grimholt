"""soundpic.py NAME start_second step frames: picture of a clip's sound over its frames (run loud.py NAME first)"""
import sys,os,subprocess,numpy as np,wave
OUT=os.environ.get('OUT','/tmp/grimholt')
from PIL import Image,ImageDraw
n=sys.argv[1];t0=float(sys.argv[2]);dt=float(sys.argv[3]);N=int(sys.argv[4]) if len(sys.argv)>4 else 12
from scipy.signal import spectrogram
w=wave.open(f'{OUT}/clip_{n}.wav');sr=w.getframerate();ch=w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch)/32768.
def spec(x,W,H,a=None,b=None):
    f,t,S=spectrogram(x,sr,nperseg=2048,noverlap=1536);S=10*np.log10(S+1e-12);fi=np.geomspace(40,min(16000,sr/2-1),H);idx=np.clip(np.searchsorted(f,fi),0,len(f)-1)[::-1];I=S[idx];I=np.clip((I+105)/70,0,1);im=Image.fromarray((np.stack([np.clip(I*1.8,0,1),np.clip(I*1.8-.55,0,1),np.clip(1-abs(I-.35)*3,0,1)*.6+np.clip(I*3-2.2,0,1)],2)*255).astype(np.uint8));return im.resize((W,H))
W=1900;s=Image.new('RGB',(W,150+90+150+3*294),(10,9,8));m=x.mean(1);s.paste(spec(m,W,150),(0,0));d=ImageDraw.Draw(s)
L=len(m)/sr
for k in range(int(L)+1):d.line((k/L*W,0,k/L*W,6),fill=(255,255,255))
e=np.abs(m[:len(m)//W*W].reshape(W,-1)).max(1)
for i,v in enumerate(e):d.line((i,195-v*44,i,195+v*44),fill=(200,170,90))
a,b=int(t0*sr),int((t0+dt*N)*sr);s.paste(spec(m[a:b],W,150),(0,240))
for i in range(N):
    p=f'/tmp/_f{i}.png';subprocess.call(['ffmpeg','-v','error','-y','-ss',str(t0+dt*i),'-i',f'{OUT}/clip_{n}.avi','-frames:v','1',p]);f=Image.open(p).convert('RGB');c=f.resize((475,219),Image.LANCZOS) if N>12 else f.resize((475,219),Image.LANCZOS);s.paste(c,(i%4*475,390+i//4*220));d.text((i%4*475+4,392+i//4*220),f'{t0+dt*i:.2f}s',fill=(255,255,0));d.line((i/N*W,240,i/N*W,252),fill=(255,255,0))
s.crop((0,0,W,390+((N+3)//4)*220)).save(f'{OUT}/avs_{n}.png')
