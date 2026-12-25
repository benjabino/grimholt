"""The music in the game today: python3 music.py (OUT=folder writes elsewhere). Run it AFTER sound.py, which still writes older music over it."""
import numpy as np,wave,os,subprocess,ast,sys
from scipy.signal import butter,sosfilt,fftconvolve
SR=44100;DET=1.0;O=os.environ.get('OUT',os.path.dirname(os.path.abspath(__file__))+'/../snd')+'/';R=np.random.RandomState(3)
class Au(np.ndarray):
    # sounds of different lengths: adding pads, multiplying trims
    def _f(a,b,add):
        x=np.asarray(a);y=np.asarray(b)
        if x.ndim==1 and y.ndim==1 and len(x)!=len(y):
            if add:n=max(len(x),len(y));x=np.pad(x,(0,n-len(x)));y=np.pad(y,(0,n-len(y)))
            else:n=min(len(x),len(y));x=x[:n];y=y[:n]
        return x,y
    def __add__(a,b):x,y=a._f(b,1);return (x+y).view(Au)
    __radd__=__add__
    def __mul__(a,b):x,y=a._f(b,0);return (x*y).view(Au)
    __rmul__=__mul__
W_=lambda x:np.asarray(x).view(Au)
T=lambda d:(np.arange(int(d*SR))/SR).view(Au)
def N(d):return R.randn(int(d*SR)).view(Au)
def bp(x,a,b,o=2):a,b=a*DET,b*DET;return sosfilt(butter(o,[a/(SR/2),min(b/(SR/2),.98)],'band',output='sos'),np.asarray(x)).view(Au)
def lp(x,f,o=2):return sosfilt(butter(o,min(f/(SR/2),.98),output='sos'),np.asarray(x)).view(Au)
def hp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'high',output='sos'),np.asarray(x)).view(Au)
def E(d,a,k):t=T(d);return np.minimum(t/max(a,1e-4),1)*np.exp(-t*k)
def sw(d,f0,f1,k=6):t=T(d);f=(f1+(f0-f1)*np.exp(-t*k))*DET;return np.sin(2*np.pi*np.cumsum(f)/SR)
def mix(*l):
    n=max(len(x)+int(o*SR) for x,o in l);y=np.zeros(n)
    for x,o in l:i=int(o*SR);y[i:i+len(x)]+=np.asarray(x)
    return y.view(Au)
def room(x,d=.5,w=.25,b=2600):
    ir=lp(N(d),b)*np.exp(-T(d)*7/d);ir/=np.sqrt((ir**2).sum());y=np.concatenate([np.asarray(x),np.zeros(len(ir))]);c=fftconvolve(x,ir)[:len(y)];y[:len(c)]+=w*c;return y.view(Au)
def sat(x,g=2):return np.tanh(x*g)/np.tanh(g)
def loud(x,w=.1): # how loud the ear finds the loudest tenth of a second
    y=np.asarray(hp(x,70)+.6*hp(x,1800));k=int(w*SR);y=np.pad(y,(0,max(0,k-len(y))));c=np.cumsum(np.concatenate([[0],y**2]));return 10*np.log10((c[k:]-c[:-k]).max()/k+1e-12)
def save(n,ch): # one or two channels
    x=np.stack([np.asarray(c) for c in ch],1);w=wave.open(O+n+'.wav','wb');w.setnchannels(x.shape[1]);w.setsampwidth(2);w.setframerate(SR);w.writeframes((np.clip(x,-1,1)*32767).astype(np.int16).tobytes());w.close()
def out(*a,**k):return
def out_(n,x,v=.8,sr=SR): # every sound leaves here equally loud; the game decides the mix
    x=np.asarray(x).copy();x-=x.mean();x=np.asarray(hp(x,28));f=min(len(x),int(.012*SR));x[-f:]*=np.linspace(1,0,f);x*=min(10**((-14-loud(x))/20),1.7/(np.abs(x).max()+1e-9));x=np.where(np.abs(x)>.7,np.sign(x)*(.7+.27*np.tanh((np.abs(x)-.7)/.27)),x);save(n,[x])
def ogg(n):subprocess.call(['ffmpeg','-y','-loglevel','error','-i',O+n+'.wav','-c:a','libvorbis','-q:a','4',O+n+'.ogg']);os.remove(O+n+'.wav')
metal=lambda d,fs,k:sum(np.sin(2*np.pi*f*DET*T(d)+R.rand()*6)*np.exp(-T(d)*k*(1+i*.3))/(1+i*.4) for i,f in enumerate(fs))
def whoosh(d,a,b,p=.45):t=T(d);e=np.sin(np.pi*np.clip(t/d,0,1)**p)**2.2;n=N(d);return (bp(n,a,b)*(1-t/d)+bp(n,a*2,b*1.8)*(t/d))*e
def tn(d,f0,f1,k=6): # a body, not a note: a lump of low noise, never the same lump
    f=np.clip(.72*f0,78,200);x=bp(N(d),f*.55,f*2.3,1);t=T(d);o=[0]+[R.uniform(.008,.045) for _ in range(R.randint(1,3))];e=sum(np.where(t>=q,np.exp(-np.maximum(t-q,0)*R.uniform(30,70)),0)*(1 if q==0 else R.uniform(.3,.7)) for q in o)+.35;x=x*e;return x/(np.abs(np.asarray(x)).max()+1e-9)
squelch=lambda d:bp(N(d),180,1500)*E(d,.003,18)*(1+.8*np.sin(2*np.pi*38*T(d)))+lp(N(d),420)*E(d,.002,24)*1.6
out('swing',whoosh(.26,260,1900)+.25*whoosh(.26,1800,5000));out('slash',whoosh(.17,900,5200)+.12*metal(.17,(3100,4700),30));out('whirl',mix(*[(whoosh(.3,220,1700),i*.16) for i in range(4)]))
out('hit',mix((sat(tn(.16,190,60,26)*E(.16,.001,24),3),0),(squelch(.13),0),(bp(N(.03),1200,5200)*E(.03,.0005,120)*.8,0)))
out('crit',room(mix((sat(tn(.3,240,42,18)*E(.3,.001,12),4),0),(squelch(.22)*1.3,.005),(metal(.35,(1870,2790,4100,5230),14)*.28,0),(bp(N(.05),900,6000)*E(.05,.0005,70),0)),.3,.2))
out('kill',room(mix((sat(tn(.28,150,36,14)*E(.28,.001,12),4)*1.2,0),(squelch(.3)*1.1,.02)),.35,.25));out('splat',mix((squelch(.34)*1.3,0),(squelch(.2)*.7,.09),*[(sw(.05,900+R.rand()*900,300,40)*E(.05,.002,60)*.2,.1+.05*i) for i in range(5)]))
out('bones',mix(*[(bp(N(.06),700+300*i%1500,3600)*E(.06,.0005,75)+sw(.05,900-60*i,500,30)*E(.05,.001,70)*.7,o) for i,o in enumerate((0,.03,.07,.1,.16,.21,.29))]))
out('bigkill',room(mix((sat(tn(1.1,130,28,5)*E(1.1,.002,4),4),0),(lp(N(1.),900)*E(1.,.002,5)*.9,0),(squelch(.5),.03),(metal(1.2,(392,587,784,1175),3)*.18,.08)),1.4,.5))
out('hurt',mix((sat(tn(.2,170,70,14)*E(.2,.002,16),3),0),(bp(N(.12),300,1600)*E(.12,.002,26)*.8,0)));out('death',room(mix((sat(tn(1.8,120,26,2)*E(1.8,.005,2),3),0),(squelch(.6),0),(sum(np.sin(2*np.pi*f*T(2.4))*E(2.4,.3,1.6) for f in(73.4,87.3,110,146.8))*.3,.2)),1.8,.6))
out('step',lp(N(.07),700)*E(.07,.002,48));out('roll',mix((whoosh(.3,180,1200),0),(lp(N(.12),500)*E(.12,.004,26)*.8,.16)))
out('bow',mix((sw(.12,420,130,24)*E(.12,.001,26),0),(whoosh(.2,900,4200,.3)*.7,.01),(bp(N(.02),900,3000)*E(.02,.0004,160),0)));out('thud',sat(tn(.24,120,42,16)*E(.24,.001,16),3)+.4*lp(N(.24),500)*E(.24,.002,20))
out('fire',room(mix((bp(N(.5),160,1300)*E(.5,.02,7)*(1+.5*lp(N(.5),30)*8),0),(whoosh(.35,300,2400)*.8,0),(sat(tn(.3,160,60,10)*E(.3,.004,11),2)*.5,0)),.3,.15))
out('boom',room(mix((sat(tn(.9,140,26,7)*E(.9,.001,5),5)*1.2,0),(lp(N(.9),1100)*E(.9,.001,7),0),(bp(N(.2),1400,6000)*E(.2,.0005,30)*.5,0),*[(bp(N(.05),500,2600)*E(.05,.001,60)*.3,.2+R.rand()*.5) for _ in range(9)]),.8,.3))
z=lambda d,k:sat(bp(N(d),900,7000)*(R.rand(int(d*SR))>.72)*E(d,.0005,k)*2+np.sign(np.sin(2*np.pi*np.cumsum(120+90*lp(N(d),60)*6)/SR))*E(d,.001,k)*.35,2);out('zap',z(.28,16));out('thunder',room(mix((z(.35,11),0),(lp(N(1.5),320)*E(1.5,.004,3.4)*2.2,.02),(sat(tn(.7,90,28,6)*E(.7,.002,6),3),.01)),1.3,.35))
ice=lambda n,d:mix(*[(metal(.4,(2100+R.rand()*2600,4200+R.rand()*2200),15+R.rand()*12)*.5,R.rand()*d) for _ in range(n)]);out('ice',room(mix((ice(13,.25),0),(bp(N(.3),2600,9000)*E(.3,.001,14)*.6,0),(sat(tn(.2,200,70,14)*E(.2,.001,16),2)*.5,0)),.5,.3))
vow=lambda d,f0,fs,v=.01:sum(bp(((np.cumsum(f0*(1+v*np.sin(2*np.pi*5*T(d))))/SR)%1-.5),f*.85,f*1.18)*g for f,g in fs)
out('void',room(mix((sw(1.1,60,190,1.2)*E(1.1,.3,2.4),0),(vow(1.1,58,((320,1),(620,.7),(1100,.4)))*E(1.1,.25,2)*3,0),(lp(N(1.1),600)*E(1.1,.35,3)*.5,0)),1,.5));out('venom',mix(*[(sw(.09,240+R.rand()*300,620+R.rand()*500,30)*E(.09,.01,30)*.6,R.rand()*.45) for _ in range(16)],(bp(N(.6),2200,7000)*E(.6,.03,6)*.4,0)))
out('holy',room(mix((sum(np.sin(2*np.pi*f*T(1.1))*E(1.1,.01,3.2)/(1+i*.5) for i,f in enumerate((293.7,440,587.3,880,1174.7))),0),(whoosh(.4,1200,6000)*.4,0),(sat(tn(.3,150,50,12)*E(.3,.001,11),2)*.7,0)),1.2,.45))
out('raven',mix(*[(vow(.17,420-30*i,((1100,1),(1900,.9),(2900,.5)),.05)*E(.17,.012,14),i*.11) for i in range(3)],(whoosh(.4,400,2600)*.5,0)))
gr=lambda d,f,k:sat(vow(d,f,((260,1),(520,.9),(980,.5)),.12)*(1+.7*np.sign(np.sin(2*np.pi*27*T(d))))*E(d,.05,k)*5,3);out('growl',room(gr(.7,62,4),.4,.25));out('roar',room(mix((gr(1.7,46,1.7),0),(gr(1.7,69,1.9)*.6,.03),(lp(N(1.7),1400)*E(1.7,.15,2)*.4,0)),1.4,.45))
coin=lambda f:metal(.22,(f,f*1.51,f*2.37),20);out('coin',mix((coin(2300),0),(coin(2790)*.8,.045),(coin(2550)*.6,.1)));out('sell',mix(*[(coin(2100+R.rand()*1200)*.8,i*.045) for i in range(9)]));out('flip',metal(.16,(2890,4330),26)*.8+whoosh(.16,1500,5200)*.3)
out('take',mix((lp(N(.09),1500)*E(.09,.003,38),0),(metal(.12,(1700,2600),32)*.3,.02)));out('equip',mix((metal(.3,(980,1530,2470,3310),13)*.6,0),(lp(N(.12),900)*E(.12,.002,26),0),(metal(.2,(1240,2010),18)*.4,.09)))
def bell(f,d,k=2.4):return sum(np.sin(2*np.pi*f*r*T(d))*np.exp(-T(d)*k*(1+i*.55))/(1+i*.55) for i,r in enumerate((1,2.01,2.98,4.2,5.4)))
out('drop0',lp(N(.1),900)*E(.1,.002,34)+metal(.1,(1400,),34)*.3);out('drop1',room(metal(.4,(1318,1976),9),.3,.2));out('drop2',room(mix((bell(880,.9,4),0),(bell(1318,.9,4)*.7,.07)),.7,.35))
out('drop3',room(mix((bell(293.7,2.4,1.5),0),(bell(440,2.2,1.6)*.8,.09),(bell(587.3,2.2,1.6)*.8,.18),(bell(880,2,1.8)*.7,.27),(sat(tn(.7,110,36,6)*E(.7,.001,6),3)*1.2,0)),1.8,.55));out('drop4',room(mix((sat(tn(1.2,98,30,4)*E(1.2,.001,4),4)*1.3,0),*[(bell(f,2.8,1.2)*.8,i*.11) for i,f in enumerate((220,277.2,329.6,440,554.4,659.3))]),2.2,.6))
out('level',room(mix((sat(tn(.8,120,40,6)*E(.8,.001,5),3)*1.1,0),*[(sum(np.sin(2*np.pi*f*h*T(1.8))/h for h in(1,2,3,4))*E(1.8,.04,2)*.5,i*.1) for i,f in enumerate((146.8,220,293.7,440))],(whoosh(.8,600,5000)*.4,0)),1.8,.5));out('wlevel',room(mix((metal(1.2,(660,990,1650,2310),4),0),(metal(.9,(880,1320,2200),5)*.7,.12)),.9,.35))
out('quest',room(mix(*[(sum(np.sin(2*np.pi*f*h*T(1.4))/h**1.3 for h in(1,2,3,4,5))*E(1.4,.05,2.4)*.6,o) for f,o in((146.8,0),(220,.0),(293.7,.22),(349.2,.22),(440,.44))]),1.5,.45));out('learn',room(mix((metal(.8,(520,780,1170,1560),6),0),(whoosh(.5,500,4200)*.5,0),(sat(tn(.4,130,50,8)*E(.4,.002,9),2)*.7,0)),.8,.4))
out('streak',room(mix((sat(tn(.7,100,34,6)*E(.7,.001,6),4),0),(sat(tn(.7,100,34,6)*E(.7,.001,6),4),.17),(gr(.8,55,3)*.6,.1)),1,.4));out('ult',room(mix((sat(tn(2,90,24,2)*E(2,.002,2),4)*1.3,.35),(whoosh(.5,200,3000,.9),0),(vow(2.2,73.4,((420,1),(800,.7),(1300,.4)))*E(2.2,.2,1.3)*3,.2),(vow(2.2,110,((420,1),(800,.7),(1300,.4)))*E(2.2,.2,1.3)*2.4,.2)),2,.5))
out('drink',mix(*[(sw(.1,260+40*i,420+50*i,20)*E(.1,.01,22),i*.1) for i in range(3)],(bell(660,.6,6)*.3,.25)));out('chest',room(mix((bp(N(.5),160,900)*E(.5,.12,6)*(1+np.sign(np.sin(2*np.pi*23*T(.5)))),0),(lp(N(.16),600)*E(.16,.002,20)*1.6,.36),(bell(587,.8,5)*.3,.4)),.5,.25));out('smash',mix((lp(N(.14),1400)*E(.14,.001,24),0),*[(bp(N(.06),900+R.rand()*1500,5200)*E(.06,.0006,55)*.7,.02+R.rand()*.25) for _ in range(9)]))
out('page',bp(N(.16),900,5200)*np.sin(np.pi*T(.16)/.16)**2);out('close',bp(N(.12),600,3200)*np.sin(np.pi*T(.12)/.12)**2);out('tick',mix((metal(.07,(1250,2100),55),0),(lp(N(.04),1200)*E(.04,.001,70),0)));out('dice',mix(*[(bp(N(.04),900,3600)*E(.04,.0005,80)+sw(.03,900,500,30)*E(.03,.001,90)*.6,o) for o in(0,.07,.13,.2,.29,.34,.45,.55,.68)]));out('anvil',room(mix((metal(1.1,(1046,1710,2860,4020),5),0),(metal(1,(1046,1710,2860),6)*.8,.28)),.6,.25));out('ward',room(metal(.8,(440,662,1320),6)+whoosh(.8,800,3000)*.3,.6,.3))
# ---- music: slow, dark, played on strings, horn, frame drum and a plucked lyre
import subprocess
def note(m):return 440*2**((m-69)/12)
def pluck(m,d,b=.5):
    f=note(m);n=int(SR/f);buf=lp(R.uniform(-1,1,n),3800*b+900);L=int(d*SR);y=np.zeros(L);y[:n]=buf
    # Karplus-Strong in blocks one period long
    for i in range(n,L,n):
        k=min(n,L-i);p=y[i-n:i];q=np.roll(p,1);
        if i==n:q[0]=p[0]
        y[i:i+k]=(.996*(.5*p+.5*q))[:k]
    return y*np.exp(-T(d)*.6)[:L]
def bow(m,d,v=1):
    f=note(m);t=T(d);vib=1+.004*np.sin(2*np.pi*4.8*t+R.rand()*6)*np.minimum(t/1.2,1);y=0
    for det in(-.0035,0,.004):y=y+(np.cumsum(f*(1+det)*vib)/SR%1-.5)
    e=np.minimum(t/(d*.3),1)*np.minimum((d-t)/(d*.34),1);return lp(y,620+260*v,2)*e**1.2
def fid(m,d,g=1): # a tagelharpa: gut, horsehair, and a hollow box that has opinions
    f=note(m);t=T(d);vib=1+.0065*np.sin(2*np.pi*5.3*t+R.rand()*6)*np.clip((t-.28)/.5,0,1)-.018*np.exp(-t*16);y=0
    for det in(-.0022,.0026):y=y+(np.cumsum(f*(1+det)*vib)/SR%1-.5)
    e=np.minimum(t/.11,1)*np.minimum((d-t)/(d*.30),1)*(.80+.20*np.sin(np.pi*np.clip(t/d,0,1)));rs=bp(N(d),1700,5200)*(.055+.12*np.exp(-t*14))
    return (lp(y,2900,1)*.42+bp(y,380,640)*.95+bp(y,900,1500)*.85+bp(y,2000,3100)*.50+rs)*np.clip(e,0,1)**1.1*1.5*g
def flt(m,d): # breath across a willow pipe
    f=note(m);t=T(d);vib=1+.005*np.sin(2*np.pi*4.6*t)*np.clip((t-.4)/.6,0,1)+.02*np.exp(-t*22);ph=2*np.pi*np.cumsum(f*vib)/SR;e=np.minimum(t/.09,1)*np.minimum((d-t)/(d*.32),1);return (np.sin(ph)+.32*np.sin(2*ph)+.12*np.sin(3*ph)+bp(N(d),f*.9,f*3.4)*(.10+.30*np.exp(-t*18)))*np.clip(e,0,1)*.9
def choir(m,d):t=T(d);e=np.minimum(t/(d*.35),1)*np.minimum((d-t)/(d*.35),1);return vow(d,note(m),((420,1),(760,.6),(2400,.12)),.006)*e*2.2
def horn(m,d):t=T(d);f=note(m);e=np.minimum(t/.18,1)*np.minimum((d-t)/.5,1);return sat(sum(np.sin(2*np.pi*f*h*t)/h**(1.5-.4*np.minimum(t/.4,1)) for h in range(1,8))*e*.7,1.4)
def drum(d=1.2,f=62,k=6): # a stretched hide: many overtones at once, a palm, and no sliding note
    f=f*1.32*R.uniform(.965,1.04);t=T(d);p=t+.0009*(1-np.exp(-t*60));y=sum(g*np.sin(2*np.pi*f*r_*p+R.rand()*6)*np.exp(-t*k*(.9+1.15*(r_-1))) for r_,g in((1,1),(1.59,.62),(2.14,.50),(2.30,.30),(2.65,.34),(2.92,.24),(3.50,.18),(4.06,.12)))
    return sat((y*np.minimum(t/.0025,1)*.62+bp(N(d),220,1500)*E(d,.0015,30)*1.1+bp(N(d),70,260)*E(d,.003,k*2.2)*1.2)*R.uniform(.88,1.05),1.5)
def wet(x,d=3.2,w=.5):
    ir=lp(N(d),1900)*np.exp(-T(d)*5/d);ir/=np.sqrt((ir**2).sum());n=len(x);y=fftconvolve(x,ir);r=y[:n].copy();r[:len(y)-n]+=y[n:n+len(y)-n];return x+w*r
def piece(n,L,ev,w=.5,db=-19):
    if os.environ.get('ONLY') and n not in os.environ['ONLY'].split():return
    Y=np.zeros((2,int(L*SR)));N_=Y.shape[1]
    for q,e in enumerate(ev):
        x=np.asarray(e[0]);o=e[1];g=e[2];pan=e[3] if len(e)>3 else ((q*37)%11-5)/5*.42
        for c,a in enumerate((np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4))):
            i=int(o*SR+c*pan*12)%N_;k=min(len(x),N_-i);Y[c][i:i+k]+=x[:k]*g*a*1.3
            if k<len(x):r_=x[k:][:N_];Y[c][:len(r_)]+=r_*g*a*1.3
    Y=np.stack([wet(Y[0],3.4,w),wet(Y[1],3.1,w)]);Y*=10**(db/20)/(np.sqrt((Y**2).mean())+1e-9);Y=np.tanh(Y*1.05)/1.05;save(n,Y);ogg(n)
TUNE=dict(
 a0=[[(0,62,1),(1,65,.5),(1.5,67,.5),(2,69,1)],[(0,67,1.5),(1.5,64,.5),(2,60,1)],[(0,62,.5),(.5,65,.5),(1,70,1.5),(2.5,69,.5)],[(0,69,1),(1,67,.5),(1.5,64,.5),(2,69,1)],[(0,74,1.5),(1.5,72,.5),(2,69,1)],[(0,72,1),(1,69,.5),(1.5,65,.5),(2,69,1)],[(0,67,1),(1,64,.5),(1.5,62,.5),(2,60,1)],[(0,62,2.6)]],
 a1=[[(0,64,1),(1,67,.5),(1.5,69,.5),(2,71,2)],[(0,69,1),(1,67,.5),(1.5,65,.5),(2,64,2)],[(0,65,1),(1,69,1),(2,72,1.5),(3.5,71,.5)],[(0,71,3)],[(0,72,1),(1,71,.5),(1.5,67,.5),(2,64,1),(3,67,1)],[(0,69,1.5),(1.5,65,.5),(2,62,1),(3,65,1)],[(0,65,1),(1,64,.5),(1.5,65,.5),(2,69,1),(3,65,1)],[(0,64,3.4)]],
 a2=[[(0,66,1.5),(1.5,69,.5),(2,71,2)],[(0,74,2),(2,71,1),(3,67,1)],[(0,69,2),(2,66,1),(3,62,1)],[(0,64,3)],[(0,67,1.5),(1.5,71,.5),(2,76,2)],[(0,74,2),(2,71,1),(3,66,1)],[(0,67,1),(1,71,1),(2,74,1.5),(3.5,71,.5)],[(0,70,3)]],
 a3=[[(0,61,1.5),(1.5,62,.5),(2,65,2)],[(0,66,.5),(.5,65,.5),(1,62,1),(2,61,2)],[(0,62,1),(1,66,1),(2,69,1.5),(3.5,68,.5)],[(0,68,3)],[(0,65,1),(1,69,1),(2,71,2)],[(0,71,1),(1,68,1),(2,64,2)],[(0,66,1),(1,65,.5),(1.5,62,.5),(2,69,1),(3,66,1)],[(0,61,3.4)]],
 boss=[[(0,62,2),(2,65,1),(3,67,1)],[(0,69,3)],[(0,65,1),(1,69,1),(2,72,2)],[(0,67,2),(2,64,2)],[(0,62,1),(1,65,1),(2,69,2)],[(0,70,1),(1,69,3)],[(0,63,2),(2,67,2)],[(0,67,2),(2,62,2)]])
TUNE.update( # each land's second tune: it starts from another place and comes home the same way
 b0=[[(0,77,2),(2,76,1)],[(0,72,3)],[(0,70,1),(1,74,1.5),(2.5,72,.5)],[(0,69,3)],[(0,65,1),(1,70,1),(2,74,1)],[(0,72,1.5),(1.5,69,.5),(2,65,1)],[(0,67,1),(1,64,1),(2,60,1)],[(0,62,2.6)]],
 b1=[[(0,76,2),(2,72,1),(3,69,1)],[(0,74,1.5),(1.5,71,.5),(2,67,2)],[(0,72,1),(1,69,1),(2,65,2)],[(0,64,1),(1,65,1),(2,67,1),(3,71,1)],[(0,72,1.5),(1.5,74,.5),(2,76,2)],[(0,77,1),(1,74,1),(2,69,2)],[(0,72,1),(1,71,.5),(1.5,69,.5),(2,65,2)],[(0,64,3.4)]],
 b2=[[(0,79,3),(3,78,1)],[(0,76,2),(2,73,2)],[(0,74,1.5),(1.5,73,.5),(2,69,2)],[(0,71,3.2)],[(0,67,1),(1,71,1),(2,76,2)],[(0,73,2),(2,70,2)],[(0,71,1),(1,74,1),(2,78,1.5),(3.5,76,.5)],[(0,71,3.4)]],
 b3=[[(0,66,1),(1,69,1),(2,73,2)],[(0,71,1),(1,69,1),(2,66,2)],[(0,68,1.5),(1.5,71,.5),(2,76,2)],[(0,74,2),(2,69,2)],[(0,73,1),(1,74,.5),(1.5,73,.5),(2,69,2)],[(0,76,1.5),(1.5,73,.5),(2,69,1),(3,64,1)],[(0,66,1),(1,69,1),(2,74,1.5),(3.5,73,.5)],[(0,73,1),(1,68,1),(2,61,2)]],
 bossb=[[(0,74,2),(2,72,1),(3,70,1)],[(0,69,3.6)],[(0,65,1),(1,67,1),(2,69,2)],[(0,64,3.5)],[(0,74,1),(1,77,1),(2,76,2)],[(0,74,2),(2,69,2)],[(0,70,1),(1,67,1),(2,63,2)],[(0,62,3.8)]])
HR=np.random.RandomState(12)
def tune(k,i,o,b,f,g,pan,up=0,tail=.5,orn=0): # a little early, a little late, never twice the same; orn: now and then a quick note from above
    l=[]
    for q,m,d in TUNE[k][i%8]:
        t=o+q*b+HR.normal(0,.011);v=g*(1.12 if q==0 else 1)*HR.uniform(.90,1.07)
        if orn and d>=1 and HR.rand()<orn:l.append((f(m+up+(1 if m%12 in(4,11,5) else 2),.16),max(0,t),v*.55,pan));t+=.085
        l.append((f(m+up,d*b+tail),max(0,t),v,pan))
    return l
hrn=lambda m,d:horn(m,d)*np.minimum(1,T(d)/.05)
lyr=lambda m,d:np.asarray(pluck(m,d+1.6,.62))*1.5
D=50 # D3-ish home, dorian and a flat second when it turns bad
HR0=np.random.RandomState(4)
b=60/66;ev=[];ch=[(38,(50,57,62,65)),(36,(48,55,60,64)),(43,(50,55,58,62)),(38,(50,57,62,65)),(41,(48,53,57,60)),(36,(48,55,60,64)),(34,(46,53,58,62)),(33,(45,52,57,61))]
mel=[74,None,72,69,None,67,69,None,65,None,67,69,72,None,69,None]
chB=[(41,(48,53,57,60)),(36,(48,55,60,64)),(34,(46,53,58,62)),(38,(50,57,62,65)),(43,(50,55,58,62)),(41,(48,53,57,60)),(33,(45,52,57,61)),(38,(50,57,62,65))]
melB=[77,76,72,None,70,74,69,None,70,67,69,72,69,64,62,None]
for r in range(4): # the camp: the song, the song again, the other song softly, and the first one home
    if r==2:ch,chA,mel,melA=chB,ch,melB,mel
    if r==3:ch,mel=chA,melA
    for i,(bs,c) in enumerate(ch):
        o=(r*8+i)*8*b/2*1.0;ev+=[(bow(bs,4*b+1.6),o,.36),(bow(c[0],4*b+1.4),o,.14),(bow(c[1],4*b+1.4),o,.11)]
        for k in range(8):ev.append((pluck(c[(0,2,1,3,2,1,3,2)[k]]+(12 if k in(3,6) else 0),2.2),o+k*b/2,.34 if k%4 else .46))
        if 1:
            for k in(0,1):
                q=mel[(i*2+k)%16]
                if q:ev.append(((fid,fid,flt,fid)[r](q,2*b+.9),o+k*2*b+HR0.normal(0,.012),(.60,.60,.62,.56)[r]))
                if q and r==3 and k==0:ev.append((flt(q-12 if q>70 else q,3*b),o+.02,.24))
        if i%2==0:ev.append((drum(1.4,55),o,.25))
piece('m_hub',32*4*b,ev)
b=60/58;ev=[]
for i in range(24):
    o=i*4*b;bs=(26,26,27,26,24,26,31,30,26,27,24,25,29,29,28,26,31,31,29,28,26,24,27,25)[i];ev+=[(bow(bs+12,4*b+3),o,.8),(bow(bs+19,4*b+3),o+.4,.3),(choir((62,62,63,62,60,62,67,66,62,63,60,61,65,69,67,65,62,67,65,64,62,60,63,61)[i]-12,4*b+2),o+b,.35 if i%2 else .2),(lp(N(4*b),240)*np.sin(np.pi*T(4*b)/(4*b)),o,.35)]
    if i%3==1:ev.append((bell(note((74,75,69,73,77,74,72,73)[i//3%8]),4,.9),o+2*b,.12))
    if i%3==0:ev+=[((fid if i<12 else flt)((62,65,67,63,69,67,65,63)[i//3],2.4*b),o+b,.22,.2),((fid if i<12 else flt)((61,64,65,62,65,65,64,62)[i//3],2.2*b),o+3*b,.18,.2)]
    if i%2:ev+=[(drum(2,44,3),o,.6),(drum(1.4,52,5),o+b*.5,.25)]
    if i%4==3:ev.append((pluck((50,51,55,49,53,50)[i//4],4,.3),o+3*b,.4))
piece('m_dun',24*4*b,ev,.8)
for bi,(bpm_,tr,key,ins) in enumerate(((126,0,'boss','hrn'),(118,0,'a1','fid'),(108,-5,'a2','hrn'),(100,-1,'a1','flt'),(140,2,'a3','hrn'))):
    b=60/bpm_;ev=[];rt=[[38,38,41,36,38,38,39,43],[40,41,40,36,40,40,41,43],[42,42,40,38,42,42,37,41],[39,39,40,39,35,35,39,40],[39,40,39,43,39,39,40,38]][bi]
    rm=[[38,38,41,36,38,38,39,43],[40,40,41,40,36,38,41,40],[42,38,33,40,35,42,38,37],[39,39,40,39,35,37,40,39],[39,39,40,39,43,42,40,39]][bi] # under the theme the riff walks where the theme walks
    rb=[[38,38,41,36,38,38,39,43],[45,43,41,40,45,38,41,40],[35,40,33,38,35,37,42,42],[44,42,40,39,44,37,40,39],[44,44,42,40,44,47,40,39]][bi];kb={'boss':'bossb','a1':'b1','a2':'b2','a3':'b3'}[key]
    LD={'hrn':hrn,'fid':fid,'flt':flt}[ins];lo=[0,0,0,0,-12][bi];hi=[12,12,12,12,0][bi]
    for i in range(32):
        o=i*4*b;se=i//8;r=(rb if se==2 else rm if se in(1,3) else rt)[i%8] # riff, theme, the floor drops out, everyone
        if se==1:ev+=tune(key,i,o,b,LD,.72,.2,tr+lo,.3)+tune(key,i,o,b,fid,.40,-.25,tr+hi,.3)
        if se==2:
            ev+=tune(kb,i,o,b,LD,.80,.1,tr+(lo if key!='boss' else -12),.5)+[(hp(choir(r+12,4*b+.8),110),o,.42,-.4),(hp(choir(r+19,4*b+.8),160),o+.2,.30,.4),(hp(choir(r+24,4*b+.8),200),o+.4,.18,0),(bow(r,4*b+.6),o,.50,0)]
            ev+=[(drum(1.4,50,5),o,1.1),(drum(1.2,58,6),o+2.5*b,.55)]
            if i%8>5:ev+=[(drum(.4,96+k,14),o+k*b/(2 if i%8==6 else 4),.22+.05*k) for k in range(8 if i%8==6 else 16)]
            continue
        if se==3:ev+=tune(key,i,o,b,LD,.74,.2,tr+lo,.3,.35)+tune(key,i,o,b,fid,.46,-.25,tr+hi,.3,.5)+tune(kb,i,o,b,hrn if ins!='hrn' else flt,.26,.45,tr-(12 if ins!='hrn' else 0),.3)
        for k in range(8):ev.append((hp(sat(bow(r+(12 if k%8 in(3,6) else 0),b*.36,2.4)*2.2,2),150),o+k*b/2+HR.normal(0,.004),(.44 if k%4 else .70)*HR.uniform(.9,1.08)))
        ev+=[(drum(.7,58,9),o,1.05),(drum(.6,58,10),o+1.5*b,.7),(drum(.7,58,9),o+2*b,.95),(drum(.5,86,13),o+3*b,.5),(drum(.5,86,13),o+3.5*b,.55)]
        ev+=[(bp(N(.08),2200,8000)*E(.08,.001,45),o+k*b/2,.10+.06*(k%2)) for k in range(8 if se!=3 else 0)]
        if se==3:ev+=[(bp(N(.06),2600,8500)*E(.06,.001,55),o+k*b/4,.08+.06*(k%2)) for k in range(16)]
        if i%2==0:ev+=[(hp(choir(r+24,8*b+.4),260),o,.30),(hp(choir(r+31,8*b+.4),260),o,.24)]
        if i%4 in(1,3) and se!=3:ev+=[(fid(r+36+z,b*.55,1.1),o+q*b,.36,.25) for z,q in((0,0),(1,.5),(0,1),(3,1.5),(1,2),(0,2.5),(-2,3))]
        if se==1 and bi==0:ev.append((horn((62,65,63,60,62,65,67,63)[i%8],4*b),o,.34))
        if i%4==3:ev+=[(drum(.4,100,14),o+2*b+k*b/4,.4+.08*k) for k in range(8)]
    piece('m_boss%d'%bi,32*4*b,ev,.20)

# weight
out('heavy',room(mix((sat(tn(.7,118,24,8)*E(.7,.001,6),6)*1.4,0),(lp(N(.4),420)*E(.4,.001,11)*.9,0),(bp(N(.03),700,3600)*E(.03,.0004,120)*.7,0)),.6,.22),.92)
out('cut',room(mix((whoosh(.12,1600,7000,.3)*.8,0),(metal(.3,(2610,3930,5870),18)*.30,.015),(squelch(.34)*1.5,.03),(sat(tn(.22,170,46,18)*E(.22,.001,15),4)*.9,.02),(squelch(.2)*.6,.17)),.3,.2))
out('sizzle',room(mix((hp(N(.8),2400)*E(.8,.02,4.5)*(.6+.4*lp(N(.8),40)*7)*.55,0),(bp(N(.5),160,900)*E(.5,.01,8),0),*[(bp(N(.02),1500,6000)*E(.02,.0004,170)*.9,.03+R.rand()*.6) for _ in range(16)]),.3,.15))
out('shatter',room(mix((bp(N(.12),2200,9000)*E(.12,.0004,36)*1.1,0),(sat(tn(.16,220,70,20)*E(.16,.001,20),2)*.6,0),*[(metal(.3,(1900+R.rand()*3800,3300+R.rand()*3600),17+R.rand()*16)*.42,.01+R.rand()**1.6*.42) for _ in range(20)]),.5,.28))
out('melt',mix(*[(sw(.12,150+R.rand()*180,420+R.rand()*300,22)*E(.12,.012,22)*.6,R.rand()*.5) for _ in range(11)],(lp(N(.6),700)*E(.6,.03,6)*.5,0),(squelch(.3),.02)))
out('soul',room(mix((vow(.9,196,((700,1),(1150,.8),(2500,.3)),.03)*E(.9,.12,3)*2.4,0),(whoosh(.7,600,3600,.7)*.5,0),(sw(.7,120,320,3)*E(.7,.1,4)*.35,0)),1,.5))
out('clang',room(metal(.5,(612,1093,1710,2590,3870),11)+.5*bp(N(.03),1800,7000)*E(.03,.0004,110),.35,.2))

# ================================================================ second pass: everything that was missing
ln=lambda d,a,b,p=1.:a+(b-a)*(np.asarray(T(d))/d)**p
def voice(d,f0,fs,rough=0,rr=28,breath=.15,a=.03,k=3,jit=.02): # a throat: folds, breath, and the shape of the mouth
    t=np.asarray(T(d));f0=np.broadcast_to(np.asarray(f0,float),t.shape);j=np.asarray(lp(N(d),25));j=j/(np.abs(j).max()+1e-9);ph=np.cumsum(f0*DET*(1+jit*j))/SR;src=(ph%1-.5)*2
    if rough:src=src*(1+rough*np.sign(np.sin(2*np.pi*rr*t+2*j)))/(1+rough)
    src=src+breath*np.asarray(N(d))*.5;y=sum(np.asarray(bp(src,c*.85,c*1.17))*g for c,g in fs);y=y*np.minimum(t/a,1)*np.exp(-t*k)*np.minimum((d-t)/.05,1);return sat(y/(np.abs(y).max()+1e-9),1.6).view(Au) if isinstance(y,Au) else W_(sat(y/(np.abs(y).max()+1e-9),1.6))
def gran(d,n,a,b,k=150,p=1.):return mix(*[(bp(N(.03),a*(.7+R.rand()*.6),b*(.7+R.rand()*.6))*E(.03,.0004,k)*(.3+.7*R.rand()),R.rand()**p*d) for _ in range(n)])
def thump(d,f0,f1,k):return sat(tn(d,f0,f1,k)*E(d,.001,k),3)
ALL={}
def var(n,k,f):ALL[n]=(k,f)
# what a blow lands on, and what it was struck with
var('hbone',5,lambda:mix((bp(N(.05),900,4200)*E(.05,.0004,80)*1.1,0),(sw(.06,1100,700,30)*E(.06,.0008,60)*.6,0),(thump(.12,170,75,24)*.8,0),(gran(.12,5,1200,4800),.02)))
var('hchit',4,lambda:mix((bp(N(.03),1700,6200)*E(.03,.0004,110)*1.2,0),(sw(.05,540,300,30)*E(.05,.001,55)*.8,0),(squelch(.14)*.9,.008),(thump(.1,150,70,26)*.7,0)))
var('hghost',4,lambda:room(mix((bp(N(.2),500,2600)*E(.2,.006,17),0),(metal(.3,(740,1108,1661),12)*.3,0),(thump(.12,140,60,20)*.6,0)),.5,.35))
var('blade',5,lambda:mix((bp(N(.02),2200,8000)*E(.02,.0003,190)*1.1,0),(metal(.2,(2430,3710,5630),24)*.26,0),(squelch(.2)*1.1,.012),(thump(.15,165,52,22)*.9,.004)))
var('chop',5,lambda:mix((thump(.24,138,38,16)*1.35,0),(bp(N(.06),520,2500)*E(.06,.0006,46)*1.1,0),(squelch(.26)*1.0,.015),(gran(.1,4,900,3000),.03)))
var('stab',5,lambda:mix((bp(N(.04),1500,6400)*E(.04,.0004,95),0),(squelch(.11)*1.1,.006),(thump(.09,190,80,30)*.55,0)))
var('arrowhit',4,lambda:mix((thump(.11,330,105,32),0),(bp(N(.02),1200,5200)*E(.02,.0003,170)*.9,0),(sw(.24,196,186,4)*E(.24,.002,15)*(1+.8*np.sin(2*np.pi*31*T(.24)))*.35,.01)))
# seven kinds of ground
var('sgrass',6,lambda:mix((bp(N(.13),1500,6500)*np.sin(np.pi*T(.13)/.13)**1.5*.55,0),(lp(N(.09),240)*E(.09,.004,34)*1.6,.012),(gran(.09,4,2200,6000,170)*.35,.01)))
var('sdirt',6,lambda:mix((lp(N(.1),330)*E(.1,.003,30)*1.9,0),(bp(N(.08),500,1900)*E(.08,.006,38)*.5,.01),(gran(.08,5,1000,3200,150)*.35,.01)))
var('sstone',6,lambda:room(mix((bp(N(.02),1100,3600)*E(.02,.0005,150),0),(lp(N(.07),300)*E(.07,.001,42)*1.5,0),(bp(N(.018),1500,4400)*E(.018,.0005,170)*.45,.055)),.22,.14))
var('ssnow',6,lambda:mix((gran(.13,34,1700,6800,210,.8)*.7,0),(bp(N(.14),900,3600)*np.sin(np.pi*T(.14)/.14)**1.2*.45,0),(lp(N(.1),210)*E(.1,.006,28)*1.3,.01)))
var('sash',6,lambda:mix((gran(.12,18,800,3400,160)*.8,0),(lp(N(.1),280)*E(.1,.003,30)*1.6,0),(bp(N(.1),700,2400)*E(.1,.01,30)*.35,0)))
var('sleaf',6,lambda:mix((gran(.15,26,2400,8000,230)*.75,0),(bp(N(.14),2600,8500)*np.sin(np.pi*T(.14)/.14)*.35,0),(lp(N(.09),230)*E(.09,.004,32)*1.3,.01)))
var('sice',6,lambda:room(mix((bp(N(.02),1900,5200)*E(.02,.0004,160),0),(metal(.12,(2900,4300),42)*.14,0),(lp(N(.06),320)*E(.06,.001,46)*1.3,0)),.3,.2))
# the dead have throats
var('v0a',4,lambda:room(voice(.75,ln(.75,84,58),((310,1),(640,.8),(2200,.25)),.5,31,.35,.07,2.0),.6,.25))
var('v0d',4,lambda:room(mix((voice(1.0,ln(1.0,96,42),((290,1),(560,.8),(1900,.2)),.6,27,.45,.03,2.2),0),(squelch(.2)*.35,.02)),.7,.28))
var('v1a',3,lambda:mix((gran(.32,12,900,3300,90),0),(bp(N(.4),1300,3400)*E(.4,.08,6)*.35,.02)))
var('v1d',3,lambda:mix((gran(.55,20,700,3000,80,.6),0),(bp(N(.5),900,2600)*E(.5,.05,6)*.45,0),*[(sw(.06,900-90*i,420,28)*E(.06,.001,60)*.5,.08+.09*i) for i in range(4)]))
var('v2a',4,lambda:mix((voice(.55,ln(.55,118,88),((480,1),(1150,.85),(2700,.5)),.9,37,.55,.04,3),0),))
var('v2d',4,lambda:mix((voice(.26,ln(.26,640,300,.6),((900,1),(1850,.7),(3000,.35)),0,0,.12,.008,6),0),(voice(.3,ln(.3,420,260),((800,1),(1600,.5)),0,0,.25,.04,7)*.5,.24)))
var('v3a',3,lambda:room(mix((voice(.45,92,((400,1),(800,.8),(2500,.3)),.15,24,.2,.05,2),0),(voice(.55,104,((560,1),(980,.8),(2500,.3)),.15,24,.2,.04,2.6),.38)),1.0,.4))
var('v3d',3,lambda:room(voice(.9,ln(.9,142,58),((520,1),(980,.7),(2300,.25)),.3,26,.5,.02,2.8),1.0,.35))
var('v4a',3,lambda:room(mix((voice(1.15,ln(1.15,64,44),((220,1),(480,.9),(1500,.25)),.6,21,.45,.08,1.7),0),(sw(1.,58,38,2)*E(1.,.06,2.4)*.5,0)),.8,.28))
var('v4d',3,lambda:room(mix((voice(1.6,ln(1.6,70,29),((210,1),(430,.9),(1300,.25)),.7,19,.5,.04,1.5),0),(thump(.7,90,26,7),1.0),(lp(N(.4),400)*E(.4,.002,12)*.6,1.0)),.9,.3))
var('v5a',4,lambda:mix((bp(N(.42),2900,9500)*E(.42,.03,7)*(1+.8*np.sign(np.sin(2*np.pi*57*T(.42))))*.6,0),(gran(.3,10,1800,5200,160),.03)))
var('v5d',4,lambda:mix((sw(.4,1750,420,7)*(1+.7*np.sign(np.sin(2*np.pi*46*T(.4))))*E(.4,.004,8)*.6,0),(squelch(.3),.05),(gran(.35,9,1500,5000,150)*.7,.05)))
var('v6a',3,lambda:room(voice(1.1,300+34*np.sin(2*np.pi*1.1*np.asarray(T(1.1))),((620,1),(1080,.7),(2700,.3)),0,0,.85,.25,1.6,.03),1.5,.55))
var('v6d',3,lambda:room(voice(1.2,ln(1.2,440,170),((700,1),(1150,.7),(2700,.35)),0,0,.8,.05,2.0,.03),1.6,.55))
var('v7a',4,lambda:mix(*[(voice(.11,ln(.11,372-22*i,286-14*i),((830,1),(1520,.8),(2900,.4)),.2,40,.4,.008,16),i*(.1+.02*R.rand())) for i in range(4+R.randint(2))]))
var('v7d',4,lambda:voice(.24,ln(.24,720,360,.7),((950,1),(1900,.8),(3200,.4)),.15,40,.3,.006,8))
var('b0a',2,lambda:room(mix((voice(1.5,ln(1.5,66,40),((290,1),(600,.8),(1800,.2)),.6,23,.5,.1,1.5),0),*[(sw(.12,120+R.rand()*160,360+R.rand()*200,22)*E(.12,.012,22)*.35,R.rand()*1.1) for _ in range(12)]),1.6,.4))
var('b1a',2,lambda:room(mix((bp(N(1.2),2200,8500)*E(1.2,.08,2.8)*(1+.8*np.sign(np.sin(2*np.pi*44*T(1.2))))*.55,0),(voice(1.2,ln(1.2,58,46),((260,1),(700,.6)),.9,41,.3,.1,2),0),(gran(.9,24,1200,4200,120)*.8,.1)),1.2,.35))
var('b2a',2,lambda:room(mix((voice(1.9,ln(1.9,52,34),((200,1),(420,.9),(1250,.3)),.55,17,.5,.12,1.2),0),(sw(1.6,46,30,1.6)*E(1.6,.1,1.6)*.7,0)),2,.45))
var('b3a',2,lambda:room(mix((voice(1.6,110,((400,1),(820,.7),(2600,.4)),0,0,1.1,.3,1.1),0),(voice(1.6,155.6,((400,1),(820,.7),(2600,.4)),0,0,1.0,.4,1.1)*.7,.05),(voice(1.6,55,((300,1),(700,.6)),.3,19,.3,.2,1.2)*.8,0)),2.2,.6))
var('b4a',2,lambda:room(mix((voice(1.8,ln(1.8,60,38),((240,1),(520,.95),(1500,.35)),.7,24,.55,.06,1.3),0),(gran(1.4,30,700,3600,90)*.6,.05),(lp(N(1.6),260)*E(1.6,.1,1.6)*.9,0)),1.8,.4))
# you
var('heart',1,lambda:mix((thump(.2,72,36,15),0),(thump(.2,64,34,17)*.7,.23)))
var('evade',3,lambda:mix((whoosh(.24,1300,7000,.35)*.8,0),(metal(.35,(1980,2970),10)*.12,.02)))
var('denied',1,lambda:mix((lp(N(.05),700)*E(.05,.001,60),0),(lp(N(.05),500)*E(.05,.001,70)*.7,.07)))
var('ecast',3,lambda:room(mix((whoosh(.3,300,1700,.8),0),(voice(.3,120,((400,1),(900,.6)),.2,22,.6,.05,5)*.4,0)),.5,.3))
OLD=dict(swing=4,slash=4,hit=5,cut=4,kill=3,splat=4,bones=4,hurt=4,bow=4,fire=3,zap=4,ice=3,sizzle=3,shatter=3,melt=3,soul=3,coin=4,smash=4,thud=4,crit=4,venom=3,raven=3,boom=3,heavy=3,holy=2,take=3,equip=2,clang=3)
if False:
    for n,(k,f) in ALL.items():
        for q in range(k):DET=1. if q==0 else R.uniform(.92,1.09);out(n+('' if q==0 else f'__{q+1}'),f())
    for nd in ast.walk(ast.parse(open(os.path.dirname(os.path.abspath(__file__))+'/sound.py').read())): # more takes of the first pass
        if isinstance(nd,ast.Call) and getattr(nd.func,'id','')=='out' and nd.args and isinstance(nd.args[0],ast.Constant) and nd.args[0].value in OLD:
            for q in range(1,OLD[nd.args[0].value]):DET=R.uniform(.92,1.09);out(f'{nd.args[0].value}__{q+1}',eval(compile(ast.Expression(nd.args[1]),'v','eval')))
    DET=1.
# ---- the air of each place, in stereo, twenty four seconds round
def loopn(f,L=24,x=2.):
    a=np.asarray(f(L+x));k=int(x*SR);n=int(L*SR);w=np.linspace(0,1,k);y=a[:n].copy();y[:k]=y[:k]*np.sqrt(w)+a[n:n+k]*np.sqrt(1-w);return y
def lfo(L,cs,lo=0.,p=1.):t=np.arange(int(L*SR))/SR;y=sum(np.sin(2*np.pi*c*t/L+R.rand()*6.28)/(i+1)**.5 for i,c in enumerate(cs));y=(y-y.min())/(y.max()-y.min());return lo+(1-lo)*y**p
def put(y,x,o,g):
    x=np.asarray(x)*g;i=int(o*SR)%len(y);k=min(len(x),len(y)-i);y[i:i+k]+=x[:k]
    if k<len(x):y[:len(x)-k]+=x[k:]
def air(n,f,db):
    return
    Y=np.stack([f(0),f(1)]);Y*=10**(db/20)/np.sqrt((Y**2).mean());save(n,np.tanh(Y));ogg(n)
G=[lfo(24,(1,2,5),.15,1.6) for _ in range(6)]
far=lambda x,f=1500:room(lp(x,f),2.4,.9)
def moor(c):
    y=loopn(lambda d:bp(N(d),160,760))*G[0]+loopn(lambda d:bp(N(d),900,2600))*G[1]*.30;S_=np.random.RandomState(5)
    for i in range(4):put(y,far(vow(.2,400-20*i,((1100,1),(1900,.9)),.05)*E(.2,.012,12)),S_.rand()*24,.10*(.4+S_.rand())*(1.2 if (i+c)%2 else .5))
    return y
def wood(c):
    y=loopn(lambda d:bp(N(d),2600,8200))*G[2]**1.5*.42+loopn(lambda d:bp(N(d),220,900))*G[0]*.5;S_=np.random.RandomState(8)
    for i in range(3):
        for k in range(2):put(y,far(sw(.35,352,330,5)*E(.35,.06,6)),S_.rand()*.01+5.5+i*7.3+k*.5,.09*(1.2 if (i+c)%2 else .5))
    for i in range(5):put(y,far(voice(.5,ln(.5,150+20*i,120),((700,1),(1500,.5)),.8,13,.1,.1,4),2200),2+i*4.6,.05*(1.2 if (i+c)%2 else .4))
    return y
def snowy(c):return sum(loopn(lambda d,f=f:bp(N(d),f*.93,f*1.07))*G[(i+c)%6]**2*g for i,(f,g) in enumerate(((410,1.5),(590,1.2),(860,.8),(1230,.45))))+loopn(lambda d:bp(N(d),180,900))*G[3]*.7+loopn(lambda d:hp(N(d),4200))*G[4]*.07
def lava(c):
    y=loopn(lambda d:lp(N(d),110))*3.2*(.6+.4*G[1])+loopn(lambda d:bp(N(d),180,700))*G[5]*.35;S_=np.random.RandomState(4)
    for i in range(70):put(y,bp(N(.04),500+S_.rand()*2200,4500)*E(.04,.0005,90),S_.rand()*24,.28*S_.rand()*(1.2 if (i+c)%2 else .5))
    for i in range(16):put(y,sw(.2,60+S_.rand()*60,180+S_.rand()*140,14)*E(.2,.03,14),S_.rand()*24,.30*(1.2 if (i+c)%2 else .5))
    return y
def drips(y,n,s,c,g=.16):
    S_=np.random.RandomState(s)
    for i in range(n):f=900+S_.rand()*1500;put(y,far(sw(.09,f*.7,f*1.5,26)*E(.09,.002,34),5200),S_.rand()*24,g*(.3+S_.rand())*(1.25 if (i+c)%2 else .45))
def crypt(c):y=loopn(lambda d:sum(np.sin(2*np.pi*f*T(d)+c)*g for f,g in((36.7,1),(55.,.55),(73.4,.3))))*(.5+.5*G[0])*.16+loopn(lambda d:bp(N(d),130,520))*G[2]*.55;drips(y,9,3,c);return y
def cavern(c):y=loopn(lambda d:bp(N(d),110,420))*G[1]*.8;drips(y,26,6,c,.2);return y
def icy(c):
    y=sum(loopn(lambda d,f=f:bp(N(d),f*.95,f*1.05))*G[(i+c+2)%6]**2*g for i,(f,g) in enumerate(((330,1.2),(505,.8))))+loopn(lambda d:lp(N(d),140))*.9;S_=np.random.RandomState(9)
    for i in range(6):put(y,far(sw(.9,300+S_.rand()*300,140,3)*E(.9,.02,5)*(1+np.sin(2*np.pi*19*T(.9))),2600),S_.rand()*24,.10*(1.2 if (i+c)%2 else .5))
    drips(y,5,2,c,.12);return y
def hearth(c):
    y=loopn(lambda d:lp(N(d),420))*(.6+.4*G[2])*.8;S_=np.random.RandomState(1)
    for i in range(150):put(y,bp(N(.03),900+S_.rand()*2600,7000)*E(.03,.0004,140),S_.rand()*24,.5*S_.rand()**2*(1.2 if (i+c)%2 else .6))
    return y
for n,f,d_ in(('a_moor',moor,-27),('a_wood',wood,-28),('a_snow',snowy,-26),('a_lava',lava,-26),('a_crypt',crypt,-28),('a_cave',cavern,-28),('a_ice',icy,-28),('a_fire',hearth,-22)):air(n,f,d_)
# ---- a song for every country, and drums that wake when the fighting does
glass=lambda m,d:sum(np.sin(2*np.pi*note(m)*r*T(d))*np.exp(-T(d)*(1.2+i*1.6))/(1+i*1.4) for i,r in enumerate((1,2.76,5.4)))
def tom(f,k=7):return drum(.9,f,k)
def song(n,L,ev,dr,w=.5):piece(n,L*3,ev,w,-20);piece(n+'_d',L,dr,.35,-19) # the drums go round three times to one of the song
b=60/72;ev=[];dr=[];ch=[(38,(50,53,57)),(36,(48,52,55)),(43,(50,55,58)),(45,(52,57,60)),(38,(50,53,57)),(41,(48,53,57)),(36,(48,55,60)),(38,(50,57,62))];ph=[(62,65,67),(64,62,None),(70,69,67),(64,None,None),(69,67,65),(65,64,60),(67,64,62),(62,None,None)]
for r in range(6): # Skarnmoor: a lyre in slow threes over an open drone
    B=r in(2,3);full=r in(1,3,4);sing=r<5;tk='b0' if B else 'a0'
    for i,(bs,c) in enumerate([(41,(48,53,57)),(36,(48,52,55)),(43,(50,55,58)),(38,(50,53,57)),(34,(46,53,58)),(41,(48,53,57)),(45,(52,57,60)),(38,(50,57,62))] if B else ch):
        o=(r*8+i)*3*b;ev+=[(bow(bs,3*b+2.2),o,.30 if r!=2 else .20,-.2),(bow(bs+7,3*b+2),o+.2,.09,.3)]
        for k in(range(6) if r not in(2,5) else (0,2,4)):ev.append((pluck((c[0],c[1],c[2],c[1]+12,c[2],c[1])[k],2.6,.45),o+k*b/2,(.42,.26,.3,.24,.3,.22)[k],-.35+.14*k))
        if sing:ev+=tune(tk,i,o,b,(lyr,fid,flt,fid,fid)[r],(.85,.62,.55,.60,.62)[r],.12,(12,0,0,0,0)[r],.5,.3 if r>1 else 0)
        if r in(1,3):ev+=tune(tk,i,o,b,flt,.20,-.35,12 if r==1 else 0)
        if r==4:ev+=tune('b0',i,o,b,lyr,.34,-.45,0)+[(choir(c[1]+12,3*b+1.2),o,.10,.5)]
        if i in(3,7) and r in(0,2,5):ev.append((horn(ph[i][0]-12,3*b),o,.20,.5))
        if r>1:continue
        for k,(q,f,g) in enumerate(((0,54,.9),(1.5,60,.5),(2,60,.6),(2.5,82,.4))):dr.append((tom(f,8),o+q*b,g,(-.2,.2,-.1,.4)[k]))
        dr+=[(bp(N(.07),2600,8500)*E(.07,.001,50),o+k*b/2,.10,.3) for k in range(6)]
song('m_a0',16*3*b,ev,dr)
b=60/64;ev=[];dr=[];bs_=[40,40,41,40,36,38,41,40];ph=[(64,65,64,59),(67,65,64,None),(65,69,67,65),(64,None,None,None),(72,71,67,64),(69,67,65,62),(65,64,65,69),(64,None,None,None)]
for r in range(6): # Hrafnwood: a hum under the trees, and a flat second that will not leave
    B=r in(2,3);full=r in(1,3,4);sing=r<5;tk='b1' if B else 'a1'
    for i,bs in enumerate([45,43,41,40,45,38,41,40] if B else bs_):
        o=(r*8+i)*4*b;ev+=[(choir(bs+12,4*b+2.4),o,.20 if r!=2 else .13,-.35),(choir(bs+19,4*b+2.2),o+.3,.11,.4),(bow(bs-12+12,4*b+2),o,.22,0)]
        for k in range(8):
            if k in((0,3,5,6) if r!=2 else (0,5)):ev.append((pluck((bs+12,0,0,bs+(13 if bs==40 else 19),0,bs+(19 if bs==40 else 24),bs+12,0)[k],2.4,.2),o+k*b/2,.32,(k%3-1)*.5))
        if sing:ev+=tune(tk,i,o,b,(flt,fid,lyr,fid,fid)[r],(.50,.62,.66,.60,.62)[r],.15,0,.5,.3 if r>1 else 0)
        if r in(1,3):ev+=tune(tk,i,o+.02,b,flt,.20,-.45,12 if r==1 else 0)
        if r==4:ev+=tune('b1',i,o,b,flt,.24,-.5,0) if i%8 in(0,3,7) else [(choir(bs+24,4*b+1.5),o,.12,-.5)]
        if r>1:continue
        for q,f,g,pn in((0,48,.9,0),(.75,70,.45,.4),(1.5,70,.5,-.4),(2,48,.8,0),(3,90,.4,.5),(3.5,90,.5,-.5)):dr.append((tom(f,9),o+q*b,g,pn))
        dr+=[(sw(.05,1300,900,30)*E(.05,.0008,70),o+q*b,.22,p_) for q,p_ in((.5,.6),(1.25,-.6),(2.5,.6),(3.25,-.6))]
song('m_a1',16*4*b,ev,dr,.6)
b=60/54;ev=[];dr=[];ch=[(35,(59,62,66)),(43,(59,62,67)),(38,(57,62,66)),(33,(57,61,64)),(40,(59,64,67)),(35,(59,62,66)),(43,(62,67,71)),(42,(58,61,66))]
for r in range(6): # Jotunfell: glass, breath, and a great deal of nothing
    B=r in(2,3);full=r in(1,3,4);sing=r<5;tk='b2' if B else 'a2'
    for i,(bs,c) in enumerate([(40,(59,64,67)),(33,(57,61,64)),(38,(57,62,66)),(43,(59,62,67)),(40,(59,64,67)),(42,(58,61,66)),(35,(59,62,66)),(35,(59,62,66))] if B else ch):
        o=(r*8+i)*4*b;ev+=[(choir(c[0],4*b+2.8),o,.15,-.5),(choir(c[1],4*b+2.8),o+.4,.12,.5),(choir(c[2],4*b+2.4),o+.8,.09,0),(bow(bs,4*b+2.4),o,.21,0)]
        for k,q in enumerate((0,.5,1.5,2.5,3) if i%2 else (0,1,2.5)):ev.append((glass(c[(k*2+i)%3]+12*(1+(k+i)%2),3.6),o+q*b,.13,(-.6,.6,-.2,.4,0)[k]))
        if sing:ev+=tune(tk,i,o,b,(flt,fid,lambda m,d:glass(m,d+2.5),fid,fid)[r],(.44,.52,.40,.50,.52)[r],.1,(12,0,0,0,0)[r],.5,.25 if r>2 else 0)
        if r in(1,3,4):ev+=tune(tk,i,o,b,lambda m,d:glass(m,d+2),.16,-.4,12)
        if r==4:ev.append((horn(c[0]-12,4*b+.6),o,.13,.5))
        if r>1:continue
        for q,f,g in((0,42,1.),(1.5,42,.5),(2,50,.8),(3.5,58,.6)):dr.append((drum(1.6,f,4),o+q*b,g,0))
        dr+=[(metal(.4,(3300,4700,6100),14),o+q*b,.05,p_) for q,p_ in((1,.5),(3,-.5))]
song('m_a2',16*4*b,ev,dr,.85)
b=60/84;ev=[];dr=[];rt=[37,37,38,37,41,40,38,37]
for r in range(6): # Muspel: iron, embers, a horn that means it
    B=r in(2,3);full=r in(1,3,4);sing=r<5;tk='b3' if B else 'a3'
    for i,bs in enumerate([42,42,40,38,42,45,38,37] if B else rt):
        o=(r*8+i)*4*b;ev+=[(sat(bow(bs,4*b+1.2,1.8)*1.8,1.8),o,.26 if r!=2 else .14,-.15),(sat(bow(bs+7,4*b+1.2,1.6)*1.6,1.6),o,.13,.25),(choir(bs+12+(1 if i in(2,6) and not B else 0),4*b+1.4),o,.16,.4)]
        for k in range(4):ev.append((pluck((bs+12,bs+13,bs+16,bs+13)[k] if bs==37 else bs+(12,19,24,19)[k],1.6,.8),o+k*b+b*.5*(k%2),.22,(k-1.5)*.35))
        if sing:ev+=tune(tk,i,o,b,(hrn,hrn,flt,hrn,hrn)[r],(.60,.52,.52,.50,.52)[r],.15,(-12,-12,0,-12,-12)[r])
        if full:ev+=tune(tk,i,o,b,fid,.46,-.2,0,.5,.3)
        if r==4:ev+=[(sat(bow(bs+24,b*.8,2.2)*1.6,2),o+q*b,.16,.5) for q in(0,1,2,3)]
        if r>1:continue
        for q,f,g,pn in((0,52,1.1,0),(.5,52,.6,0),(1,78,.6,.4),(1.75,52,.7,0),(2,52,1.,0),(2.5,78,.5,-.4),(3,78,.7,.4),(3.5,104,.5,-.4)):dr.append((tom(f,8),o+q*b,g,pn))
        dr+=[(metal(.25,(980,1530,2470),18),o+q*b,.12,.6) for q in(1,3)]
song('m_a3',16*4*b,ev,dr,.45)
print('done')
