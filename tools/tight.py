"""Last pass over the fight sounds: a hard front edge, less mud, tails that get out of the way. Run once after sound.py."""
import wave,glob,os,numpy as np
from scipy.signal import butter,sosfilt
R=np.random.RandomState(4)
# name: low shelf dB under 170 Hz, longest useful length, click level
T=dict(blade=(-6,.22,.30),chop=(-6,.28,.32),stab=(-4,.13,.25),hit=(-5,.16,.28),hbone=(-7,.16,.35),hchit=(-6,.16,.30),hghost=(-6,.45,0),cut=(-7,.38,.30),kill=(-7,.40,.30),crit=(-5,.48,.35),heavy=(-6,.75,.40),boom=(-6,.95,.40),thud=(-5,.24,.25),smash=(0,.32,.35),clang=(0,.45,0),fire=(-4,.50,.12),thunder=(-3,1.3,.4))
for f in sorted(glob.glob(os.path.dirname(os.path.abspath(__file__))+'/../snd/*.wav')):
    k=os.path.basename(f)[:-4].split('__')[0]
    if k not in T:continue
    lo,ln,cl=T[k];w=wave.open(f);sr,ch=w.getframerate(),w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch).astype(float)/32768;w.close();p0=np.abs(x).max()
    low=sosfilt(butter(2,170,fs=sr,output='sos'),x,axis=0);x=x+low*(10**(lo/20)-1)
    e=np.convolve(np.abs(x).max(1),np.ones(int(sr*.004))/int(sr*.004),'same');a=int(np.argmax(e>e.max()*.35));a=max(0,a-int(sr*.004));x=x[a:]
    n=min(len(x),int(sr*ln));x=x[:n].copy();fd=int(n*.45);x[-fd:]*=(np.linspace(1,0,fd)**1.6)[:,None];m=int(sr*.0015);x[:m]*=np.linspace(0,1,m)[:,None]
    if cl:
        c=int(sr*.011);z=sosfilt(butter(2,[1500,6500],'band',fs=sr,output='sos'),R.randn(c));z*=np.exp(-np.arange(c)/(sr*.0024));z/=np.abs(z).max();x[:c]+=(z[:min(c,n)]*cl*np.abs(x).max())[:,None]
    x*=p0/np.abs(x).max();o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(sr);o.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());o.close()
