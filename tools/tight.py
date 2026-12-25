"""Last pass over the fight sounds: a hard front edge, less mud, tails that get out of the way. Run once after sound.py."""
import wave,glob,os,numpy as np
from scipy.signal import butter,sosfilt
R=np.random.RandomState(4)
# name: low shelf dB under 170 Hz, longest useful length, click level
# what the body is made of: grains of (count, spread s, low Hz, high Hz, level)
G=dict(blade=(9,.07,3200,9000,.42),chop=(5,.05,900,4200,.40),stab=(4,.03,2600,8000,.34),hit=(8,.06,350,1900,.55),hbone=(6,.08,1100,3600,.62),hchit=(9,.07,1800,6500,.55),cut=(12,.12,500,2600,.50),kill=(9,.11,300,1700,.50),crit=(10,.10,2400,8500,.45))
W=dict(chop=(.40,26),kill=(.45,22),crit=(.55,20),heavy=(.70,20),boom=(.62,20),thud=(.55,24),hit=(.18,34))
S=dict(blade=(1350,.34,26),chop=(760,.22,34),stab=(2100,.28,40),clang=(980,.45,11),crit=(1700,.30,14))
T=dict(blade=(-14,.17,.30),chop=(-3,.21,.32),stab=(-12,.13,.25),hit=(-13,.12,.28),hbone=(-15,.13,.35),hchit=(-14,.13,.30),hghost=(-12,.26,0),cut=(-14,.24,.30),kill=(-5,.30,.30),crit=(-5,.36,.35),heavy=(2,.36,.40),boom=(1,.36,.40),thud=(0,.18,.25),smash=(0,.27,.35),clang=(0,.20,0),fire=(-4,.50,.12),thunder=(-5,.60,.4))
for f in sorted(glob.glob(os.environ.get('OUT',os.path.dirname(os.path.abspath(__file__))+'/../snd')+'/*.wav')):
    k=os.path.basename(f)[:-4].split('__')[0]
    if k in('swing','slash','whirl'): # air, not static: each pass sits in its own place, and leans as it goes by
        w=wave.open(f);sr,ch=w.getframerate(),w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch).astype(float)/32768;w.close();p0=np.abs(x).max();n=len(x);t=np.linspace(0,1,n);c0=R.uniform(700,1500);parts=[sosfilt(butter(2,[c0*a,c0*b],'band',fs=sr,output='sos'),x,axis=0) for a,b in((.5,1.1),(1.0,2.0),(1.9,3.4))]
        g=[np.exp(-((t-m)/.24)**2) for m in(.18,.42,.62)];x=sum(p*q[:,None]*a for p,q,a in zip(parts,g,(1,.9,.55)));x*=p0*.8/np.abs(x).max();o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(sr);o.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());o.close();continue
    if len(k)==3 and k[0]=='b' and k[2]=='a' or k in('roar','growl'): # a giant should not fill the whole room
        w=wave.open(f);sr,ch=w.getframerate(),w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch).astype(float)/32768;w.close();p0=np.abs(x).max();x-=.62*sosfilt(butter(1,[210,400],'band',fs=sr,output='sos'),x,axis=0);n=int(min(len(x),sr*1.45));x=x[:n];fd=int(n*.6);x[-fd:]*=(np.linspace(1,0,fd)**1.5)[:,None];x*=p0/np.abs(x).max();o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(sr);o.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());o.close();continue
    if k not in T:continue
    lo,ln,cl=T[k];w=wave.open(f);sr,ch=w.getframerate(),w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,ch).astype(float)/32768;w.close();p0=np.abs(x).max()
    if k in('blade','stab','hit','hbone','hchit','cut'):x=sosfilt(butter(4,230,'high',fs=sr,output='sos'),x,axis=0)
    if k in('blade','hit','hbone','hchit','cut','stab','clang','chop'):x=x-.42*sosfilt(butter(1,[420,1700],'band',fs=sr,output='sos'),x,axis=0) # room in the middle for the blows that matter
    if sr>30000 and k in T: # the top octave: the part that says it happened here and not in the next room
        hi=sosfilt(butter(2,7500,'high',fs=sr,output='sos'),R.randn(len(x)));ev_=np.convolve(np.abs(x).max(1),np.ones(int(sr*.003))/int(sr*.003),'same');ev_=(ev_/(ev_.max()+1e-9))**1.8;x=x+(hi*ev_)[:,None]*dict(blade=.34,stab=.32,crit=.26,cut=.24,hbone=.22,hchit=.22,clang=.26,chop=.18,kill=.12,hit=.14,fire=.10,thunder=.20).get(k,.06)*np.abs(x).max()+.55*sosfilt(butter(1,6500,'high',fs=sr,output='sos'),x,axis=0)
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
    if k in W: # weight you feel more than hear: a loose handful of low modes, no note and no slide
        lv,dk=W[k];d=min(len(x),int(sr*.30));t=np.arange(d)/sr;y=sum(R.uniform(.5,1)*np.sin(6.283*R.uniform(50,118)*t+R.rand()*1.2) for _ in range(5))*np.exp(-t*dk*R.uniform(.85,1.2))*np.minimum(t/.004,1);x[:d]+=(y/np.abs(y).max()*lv*np.abs(x).max())[:,None]
    if k in S: # steel rings by its own crooked harmonics, and is held in a hand, so not for long
        f0,lv,dk=S[k];f0*=R.uniform(.90,1.12);d=min(len(x),int(sr*.16));t=np.arange(d)/sr;y=np.zeros(d)
        for r_,g in((1,1),(1.52,.5),(2.76,.8),(3.9,.35),(5.40,.55),(7.1,.25),(8.93,.3)):
            if f0*r_<sr*.42:y+=g*np.sin(6.283*f0*r_*(1+R.uniform(-.004,.004))*t+R.rand()*6)*np.exp(-t*dk*(1+r_*.35))
        y*=np.minimum(t/.0008,1);x[:d]+=(y/np.abs(y).max()*lv*np.abs(x).max())[:,None]
    er=np.zeros(int(sr*.040));er[0]=1 # the ground and whatever stands near throw it back
    for dt_,g in((.0043,.30),(.0079,-.22),(.0121,.18),(.0174,.13),(.0236,-.10),(.0311,.07)):er[int(sr*dt_*R.uniform(.9,1.1))]+=g
    wet=np.stack([np.convolve(x[:,c_],er)[:len(x)+int(sr*.03)] for c_ in range(x.shape[1])],1);dry=np.zeros_like(wet);dry[:len(x)]=x;x=dry+sosfilt(butter(1,5200,fs=sr,output='sos'),wet-dry,axis=0)*.8;x=np.tanh(x/np.abs(x).max()*1.25)
    x*=p0/np.abs(x).max();o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(sr);o.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());o.close()
