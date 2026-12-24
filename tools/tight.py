"""Last pass over the fight sounds: a hard front edge, less mud, tails that get out of the way. Run once after sound.py."""
import wave,glob,os,numpy as np
from scipy.signal import butter,sosfilt
R=np.random.RandomState(4)
# name: low shelf dB under 170 Hz, longest useful length, click level
# what the body is made of: grains of (count, spread s, low Hz, high Hz, level)
G=dict(blade=(9,.07,3200,9000,.42),chop=(5,.05,900,4200,.40),stab=(4,.03,2600,8000,.34),hit=(8,.06,350,1900,.55),hbone=(6,.08,1100,3600,.62),hchit=(9,.07,1800,6500,.55),cut=(12,.12,500,2600,.50),kill=(9,.11,300,1700,.50),crit=(10,.10,2400,8500,.45))
T=dict(blade=(-14,.22,.30),chop=(-8,.28,.32),stab=(-12,.13,.25),hit=(-13,.16,.28),hbone=(-15,.16,.35),hchit=(-14,.16,.30),hghost=(-12,.45,0),cut=(-14,.38,.30),kill=(-11,.40,.30),crit=(-12,.48,.35),heavy=(-6,.75,.40),boom=(-6,.95,.40),thud=(-5,.24,.25),smash=(0,.32,.35),clang=(0,.45,0),fire=(-4,.50,.12),thunder=(-3,1.3,.4))
for f in sorted(glob.glob(os.path.dirname(os.path.abspath(__file__))+'/../snd/*.wav')):
    k=os.path.basename(f)[:-4].split('__')[0]
    if k not in T:continue
    lo,ln,cl=T[k];w=wave.open(f);sr,ch=w.getframerate(),w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch).astype(float)/32768;w.close();p0=np.abs(x).max()
    if k in('blade','stab','hit','hbone','hchit','cut'):x=sosfilt(butter(4,230,'high',fs=sr,output='sos'),x,axis=0)
    low=sosfilt(butter(2,170,fs=sr,output='sos'),x,axis=0);x=x+low*(10**(lo/20)-1)
    e=np.convolve(np.abs(x).max(1),np.ones(int(sr*.004))/int(sr*.004),'same');a=int(np.argmax(e>e.max()*.35));a=max(0,a-int(sr*.004));x=x[a:]
    n=min(len(x),int(sr*ln));x=x[:n].copy();fd=int(n*.45);x[-fd:]*=(np.linspace(1,0,fd)**1.6)[:,None];m=int(sr*.0015);x[:m]*=np.linspace(0,1,m)[:,None]
    if cl:
        c=int(sr*.011);z=sosfilt(butter(2,[1500,6500],'band',fs=sr,output='sos'),R.randn(c));z*=np.exp(-np.arange(c)/(sr*.0024));z/=np.abs(z).max();x[:c]+=(z[:min(c,n)]*cl*np.abs(x).max())[:,None]
    if k in G:
        c,sp,a,b,lv=G[k];y=np.zeros(len(x));top=np.abs(x).max()
        for j in range(c):
            f0=np.exp(R.uniform(np.log(a),np.log(b)));d=int(sr*R.uniform(.006,.022));t=np.arange(d)/sr;q=(np.sin(6.283*f0*t+R.rand()*6)*.6+sosfilt(butter(1,[f0*.7,min(f0*1.4,sr*.45)],'band',fs=sr,output='sos'),R.randn(d))*.9)*np.exp(-t*R.uniform(180,420));o=int(sr*sp*R.rand()**1.6);e=min(len(y),o+d)
            if e>o:y[o:e]+=q[:e-o]*R.uniform(.4,1)
        x+=(y/ (np.abs(y).max()+1e-9)*lv*top)[:,None]
    x*=p0/np.abs(x).max();o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(sr);o.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());o.close()
