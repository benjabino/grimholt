"""All sound, made from scratch: python3 sound.py"""
import numpy as np,wave,os
from scipy.signal import butter,sosfilt,fftconvolve
SR=32000;O=os.path.dirname(os.path.abspath(__file__))+'/../snd/';R=np.random.RandomState(3)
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
def bp(x,a,b,o=2):return sosfilt(butter(o,[a/(SR/2),min(b/(SR/2),.98)],'band',output='sos'),np.asarray(x)).view(Au)
def lp(x,f,o=2):return sosfilt(butter(o,min(f/(SR/2),.98),output='sos'),np.asarray(x)).view(Au)
def hp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'high',output='sos'),np.asarray(x)).view(Au)
def E(d,a,k):t=T(d);return np.minimum(t/max(a,1e-4),1)*np.exp(-t*k)
def sw(d,f0,f1,k=6):t=T(d);f=f1+(f0-f1)*np.exp(-t*k);return np.sin(2*np.pi*np.cumsum(f)/SR)
def mix(*l):
    n=max(len(x)+int(o*SR) for x,o in l);y=np.zeros(n)
    for x,o in l:i=int(o*SR);y[i:i+len(x)]+=np.asarray(x)
    return y.view(Au)
def room(x,d=.5,w=.25,b=2600):
    ir=lp(N(d),b)*np.exp(-T(d)*7/d);ir/=np.sqrt((ir**2).sum());y=np.concatenate([np.asarray(x),np.zeros(len(ir))]);c=fftconvolve(x,ir)[:len(y)];y[:len(c)]+=w*c;return y.view(Au)
def sat(x,g=2):return np.tanh(x*g)/np.tanh(g)
def out(n,x,v=.8,sr=SR):
    x=np.asarray(x).copy()
    x=x/(np.abs(x).max()+1e-9)*v;f=min(len(x),int(.01*sr));x[-f:]*=np.linspace(1,0,f);w=wave.open(O+n+'.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(sr);w.writeframes((x*32767).astype(np.int16).tobytes());w.close()
metal=lambda d,fs,k:sum(np.sin(2*np.pi*f*T(d)+R.rand()*6)*np.exp(-T(d)*k*(1+i*.3))/(1+i*.4) for i,f in enumerate(fs))
def whoosh(d,a,b,p=.45):t=T(d);e=np.sin(np.pi*np.clip(t/d,0,1)**p)**2.2;n=N(d);return (bp(n,a,b)*(1-t/d)+bp(n,a*2,b*1.8)*(t/d))*e
squelch=lambda d:bp(N(d),180,1500)*E(d,.003,18)*(1+.8*np.sin(2*np.pi*38*T(d)))+lp(N(d),420)*E(d,.002,24)*1.6
out('swing',whoosh(.26,260,1900)+.25*whoosh(.26,1800,5000));out('slash',whoosh(.17,900,5200)+.12*metal(.17,(3100,4700),30));out('whirl',mix(*[(whoosh(.3,220,1700),i*.16) for i in range(4)]))
out('hit',mix((sat(sw(.16,190,60,26)*E(.16,.001,24),3),0),(squelch(.13),0),(bp(N(.03),1200,5200)*E(.03,.0005,120)*.8,0)))
out('crit',room(mix((sat(sw(.3,240,42,18)*E(.3,.001,12),4),0),(squelch(.22)*1.3,.005),(metal(.35,(1870,2790,4100,5230),14)*.28,0),(bp(N(.05),900,6000)*E(.05,.0005,70),0)),.3,.2))
out('kill',room(mix((sat(sw(.28,150,36,14)*E(.28,.001,12),4)*1.2,0),(squelch(.3)*1.1,.02)),.35,.25));out('splat',mix((squelch(.34)*1.3,0),(squelch(.2)*.7,.09),*[(sw(.05,900+R.rand()*900,300,40)*E(.05,.002,60)*.2,.1+.05*i) for i in range(5)]))
out('bones',mix(*[(bp(N(.06),700+300*i%1500,3600)*E(.06,.0005,75)+sw(.05,900-60*i,500,30)*E(.05,.001,70)*.7,o) for i,o in enumerate((0,.03,.07,.1,.16,.21,.29))]))
out('bigkill',room(mix((sat(sw(1.1,130,28,5)*E(1.1,.002,4),4),0),(lp(N(1.),900)*E(1.,.002,5)*.9,0),(squelch(.5),.03),(metal(1.2,(392,587,784,1175),3)*.18,.08)),1.4,.5))
out('hurt',mix((sat(sw(.2,170,70,14)*E(.2,.002,16),3),0),(bp(N(.12),300,1600)*E(.12,.002,26)*.8,0)));out('death',room(mix((sat(sw(1.8,120,26,2)*E(1.8,.005,2),3),0),(squelch(.6),0),(sum(np.sin(2*np.pi*f*T(2.4))*E(2.4,.3,1.6) for f in(73.4,87.3,110,146.8))*.3,.2)),1.8,.6))
out('step',lp(N(.07),700)*E(.07,.002,48));out('roll',mix((whoosh(.3,180,1200),0),(lp(N(.12),500)*E(.12,.004,26)*.8,.16)))
out('bow',mix((sw(.12,420,130,24)*E(.12,.001,26),0),(whoosh(.2,900,4200,.3)*.7,.01),(bp(N(.02),900,3000)*E(.02,.0004,160),0)));out('thud',sat(sw(.24,120,42,16)*E(.24,.001,16),3)+.4*lp(N(.24),500)*E(.24,.002,20))
out('fire',room(mix((bp(N(.5),160,1300)*E(.5,.02,7)*(1+.5*lp(N(.5),30)*8),0),(whoosh(.35,300,2400)*.8,0),(sat(sw(.3,160,60,10)*E(.3,.004,11),2)*.5,0)),.3,.15))
out('boom',room(mix((sat(sw(.9,140,26,7)*E(.9,.001,5),5)*1.2,0),(lp(N(.9),1100)*E(.9,.001,7),0),(bp(N(.2),1400,6000)*E(.2,.0005,30)*.5,0),*[(bp(N(.05),500,2600)*E(.05,.001,60)*.3,.2+R.rand()*.5) for _ in range(9)]),.8,.3))
z=lambda d,k:sat(bp(N(d),900,7000)*(R.rand(int(d*SR))>.72)*E(d,.0005,k)*2+np.sign(np.sin(2*np.pi*np.cumsum(120+90*lp(N(d),60)*6)/SR))*E(d,.001,k)*.35,2);out('zap',z(.28,16));out('thunder',room(mix((z(.35,11),0),(lp(N(1.5),320)*E(1.5,.004,3.4)*2.2,.02),(sat(sw(.7,90,28,6)*E(.7,.002,6),3),.01)),1.3,.35))
ice=lambda n,d:mix(*[(metal(.4,(2100+R.rand()*2600,4200+R.rand()*2200),15+R.rand()*12)*.5,R.rand()*d) for _ in range(n)]);out('ice',room(mix((ice(13,.25),0),(bp(N(.3),2600,9000)*E(.3,.001,14)*.6,0),(sat(sw(.2,200,70,14)*E(.2,.001,16),2)*.5,0)),.5,.3))
vow=lambda d,f0,fs,v=.01:sum(bp(((np.cumsum(f0*(1+v*np.sin(2*np.pi*5*T(d))))/SR)%1-.5),f*.85,f*1.18)*g for f,g in fs)
out('void',room(mix((sw(1.1,60,190,1.2)*E(1.1,.3,2.4),0),(vow(1.1,58,((320,1),(620,.7),(1100,.4)))*E(1.1,.25,2)*3,0),(lp(N(1.1),600)*E(1.1,.35,3)*.5,0)),1,.5));out('venom',mix(*[(sw(.09,240+R.rand()*300,620+R.rand()*500,30)*E(.09,.01,30)*.6,R.rand()*.45) for _ in range(16)],(bp(N(.6),2200,7000)*E(.6,.03,6)*.4,0)))
out('holy',room(mix((sum(np.sin(2*np.pi*f*T(1.1))*E(1.1,.01,3.2)/(1+i*.5) for i,f in enumerate((293.7,440,587.3,880,1174.7))),0),(whoosh(.4,1200,6000)*.4,0),(sat(sw(.3,150,50,12)*E(.3,.001,11),2)*.7,0)),1.2,.45))
out('raven',mix(*[(vow(.17,420-30*i,((1100,1),(1900,.9),(2900,.5)),.05)*E(.17,.012,14),i*.11) for i in range(3)],(whoosh(.4,400,2600)*.5,0)))
gr=lambda d,f,k:sat(vow(d,f,((260,1),(520,.9),(980,.5)),.12)*(1+.7*np.sign(np.sin(2*np.pi*27*T(d))))*E(d,.05,k)*5,3);out('growl',room(gr(.7,62,4),.4,.25));out('roar',room(mix((gr(1.7,46,1.7),0),(gr(1.7,69,1.9)*.6,.03),(lp(N(1.7),1400)*E(1.7,.15,2)*.4,0)),1.4,.45))
coin=lambda f:metal(.22,(f,f*1.51,f*2.37),20);out('coin',mix((coin(2300),0),(coin(2790)*.8,.045),(coin(2550)*.6,.1)));out('sell',mix(*[(coin(2100+R.rand()*1200)*.8,i*.045) for i in range(9)]));out('flip',metal(.16,(2890,4330),26)*.8+whoosh(.16,1500,5200)*.3)
out('take',mix((lp(N(.09),1500)*E(.09,.003,38),0),(metal(.12,(1700,2600),32)*.3,.02)));out('equip',mix((metal(.3,(980,1530,2470,3310),13)*.6,0),(lp(N(.12),900)*E(.12,.002,26),0),(metal(.2,(1240,2010),18)*.4,.09)))
def bell(f,d,k=2.4):return sum(np.sin(2*np.pi*f*r*T(d))*np.exp(-T(d)*k*(1+i*.55))/(1+i*.55) for i,r in enumerate((1,2.01,2.98,4.2,5.4)))
out('drop0',lp(N(.1),900)*E(.1,.002,34)+metal(.1,(1400,),34)*.3);out('drop1',room(metal(.4,(1318,1976),9),.3,.2));out('drop2',room(mix((bell(880,.9,4),0),(bell(1318,.9,4)*.7,.07)),.7,.35))
out('drop3',room(mix((bell(293.7,2.4,1.5),0),(bell(440,2.2,1.6)*.8,.09),(bell(587.3,2.2,1.6)*.8,.18),(bell(880,2,1.8)*.7,.27),(sat(sw(.7,110,36,6)*E(.7,.001,6),3)*1.2,0)),1.8,.55));out('drop4',room(mix((sat(sw(1.2,98,30,4)*E(1.2,.001,4),4)*1.3,0),*[(bell(f,2.8,1.2)*.8,i*.11) for i,f in enumerate((220,277.2,329.6,440,554.4,659.3))]),2.2,.6))
out('level',room(mix((sat(sw(.8,120,40,6)*E(.8,.001,5),3)*1.1,0),*[(sum(np.sin(2*np.pi*f*h*T(1.8))/h for h in(1,2,3,4))*E(1.8,.04,2)*.5,i*.1) for i,f in enumerate((146.8,220,293.7,440))],(whoosh(.8,600,5000)*.4,0)),1.8,.5));out('wlevel',room(mix((metal(1.2,(660,990,1650,2310),4),0),(metal(.9,(880,1320,2200),5)*.7,.12)),.9,.35))
out('quest',room(mix(*[(sum(np.sin(2*np.pi*f*h*T(1.4))/h**1.3 for h in(1,2,3,4,5))*E(1.4,.05,2.4)*.6,o) for f,o in((146.8,0),(220,.0),(293.7,.22),(349.2,.22),(440,.44))]),1.5,.45));out('learn',room(mix((metal(.8,(520,780,1170,1560),6),0),(whoosh(.5,500,4200)*.5,0),(sat(sw(.4,130,50,8)*E(.4,.002,9),2)*.7,0)),.8,.4))
out('streak',room(mix((sat(sw(.7,100,34,6)*E(.7,.001,6),4),0),(sat(sw(.7,100,34,6)*E(.7,.001,6),4),.17),(gr(.8,55,3)*.6,.1)),1,.4));out('ult',room(mix((sat(sw(2,90,24,2)*E(2,.002,2),4)*1.3,.35),(whoosh(.5,200,3000,.9),0),(vow(2.2,73.4,((420,1),(800,.7),(1300,.4)))*E(2.2,.2,1.3)*3,.2),(vow(2.2,110,((420,1),(800,.7),(1300,.4)))*E(2.2,.2,1.3)*2.4,.2)),2,.5))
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
def choir(m,d):t=T(d);e=np.minimum(t/(d*.35),1)*np.minimum((d-t)/(d*.35),1);return vow(d,note(m),((420,1),(760,.6),(2400,.12)),.006)*e*2.2
def horn(m,d):t=T(d);f=note(m);e=np.minimum(t/.18,1)*np.minimum((d-t)/.5,1);return sat(sum(np.sin(2*np.pi*f*h*t)/h**(1.5-.4*np.minimum(t/.4,1)) for h in range(1,8))*e*.7,1.4)
def drum(d=1.2,f=62,k=6):return sat(sw(d,f*2.1,f,20)*E(d,.002,k),2)+lp(N(d),420)*E(d,.002,16)*.6
def wet(x,d=3.2,w=.5):
    ir=lp(N(d),1900)*np.exp(-T(d)*5/d);ir/=np.sqrt((ir**2).sum());n=len(x);y=fftconvolve(x,ir);r=y[:n].copy();r[:len(y)-n]+=y[n:n+len(y)-n];return x+w*r
def piece(n,L,ev,w=.5):
    y=np.zeros(int(L*SR))
    for x,o,g in ev:
        x=np.asarray(x)
        i=int(o*SR)%len(y);k=min(len(x),len(y)-i);y[i:i+k]+=x[:k]*g
        if k<len(x):y[:len(x)-k]+=x[k:]*g
    y=wet(y,3.4,w);out(n,y,.7);subprocess.call(['ffmpeg','-y','-loglevel','error','-i',O+n+'.wav','-c:a','libvorbis','-q:a','4',O+n+'.ogg']);os.remove(O+n+'.wav')
D=50 # D3-ish home, dorian and a flat second when it turns bad
b=60/66;ev=[];ch=[(38,(50,57,62,65)),(36,(48,55,60,64)),(43,(50,55,58,62)),(38,(50,57,62,65)),(41,(48,53,57,60)),(36,(48,55,60,64)),(34,(46,53,58,62)),(33,(45,52,57,61))]
mel=[74,None,72,69,None,67,69,None,65,None,67,69,72,None,69,None]
for r in range(2):
    for i,(bs,c) in enumerate(ch):
        o=(r*8+i)*8*b/2*1.0;ev+=[(bow(bs,4*b+1.6),o,.55),(bow(c[0],4*b+1.4),o,.22),(bow(c[1],4*b+1.4),o,.18)]
        for k in range(8):ev.append((pluck(c[(0,2,1,3,2,1,3,2)[k]]+(12 if k in(3,6) else 0),2.2),o+k*b/2,.34 if k%4 else .46))
        if r:
            for k in(0,1):
                q=mel[(i*2+k)%16]
                if q:ev.append((bow(q,2*b+.9,1.6),o+k*2*b,.24))
        if i%2==0:ev.append((drum(1.4,55),o,.25))
piece('m_hub',16*4*b,ev)
b=60/58;ev=[]
for i in range(12):
    o=i*4*b;bs=(26,26,27,26,24,26,31,30,26,27,24,25)[i];ev+=[(bow(bs+12,4*b+3),o,.8),(bow(bs+19,4*b+3),o+.4,.3),(choir((62,62,63,62,60,62,67,66,62,63,60,61)[i]-12,4*b+2),o+b,.35 if i%2 else .2),(lp(N(4*b),240)*np.sin(np.pi*T(4*b)/(4*b)),o,.35)]
    if i%3==1:ev.append((bell(note((74,75,69,73)[i//3%4]),4,.9),o+2*b,.12))
    if i%2:ev+=[(drum(2,44,3),o,.6),(drum(1.4,52,5),o+b*.5,.25)]
    if i%4==3:ev.append((pluck((50,51,55,49)[i//4],4,.3),o+3*b,.4))
piece('m_dun',12*4*b,ev,.8)
b=60/132;ev=[];rt=[38,38,41,36,38,38,39,43]
for i in range(16):
    o=i*4*b;r=rt[i%8]
    for k in range(8):ev.append((sat(bow(r+(12 if k%8 in(3,6) else 0),b*.62,2.4)*2.4,2),o+k*b/2,.62 if k%4 else .8))
    ev+=[(drum(.7,58,9),o,1.05),(drum(.6,58,10),o+1.5*b,.7),(drum(.7,58,9),o+2*b,.95),(drum(.5,86,13),o+3*b,.5),(drum(.5,86,13),o+3.5*b,.55)]
    ev+=[(bp(N(.08),2200,8000)*E(.08,.001,45),o+k*b/2+b/4*0,.10+.06*(k%2)) for k in range(8)]
    if i%2==0:ev+=[(choir(r+24,8*b+.4),o,.5),(choir(r+31,8*b+.4),o,.35)]
    if i>=8:ev.append((horn((62,65,63,60,62,65,67,63)[i-8],4*b),o,.34))
    if i%4==3:ev+=[(drum(.4,100,14),o+2*b+k*b/4,.4+.08*k) for k in range(8)]
piece('m_boss',16*4*b,ev,.35)

# weight
out('heavy',room(mix((sat(sw(.7,118,24,8)*E(.7,.001,6),6)*1.4,0),(lp(N(.4),420)*E(.4,.001,11)*.9,0),(bp(N(.03),700,3600)*E(.03,.0004,120)*.7,0)),.6,.22),.92)
out('cut',room(mix((whoosh(.12,1600,7000,.3)*.8,0),(metal(.3,(2610,3930,5870),18)*.30,.015),(squelch(.34)*1.5,.03),(sat(sw(.22,170,46,18)*E(.22,.001,15),4)*.9,.02),(squelch(.2)*.6,.17)),.3,.2))
out('sizzle',room(mix((hp(N(.8),2400)*E(.8,.02,4.5)*(.6+.4*lp(N(.8),40)*7)*.55,0),(bp(N(.5),160,900)*E(.5,.01,8),0),*[(bp(N(.02),1500,6000)*E(.02,.0004,170)*.9,.03+R.rand()*.6) for _ in range(16)]),.3,.15))
out('shatter',room(mix((bp(N(.12),2200,9000)*E(.12,.0004,36)*1.1,0),(sat(sw(.16,220,70,20)*E(.16,.001,20),2)*.6,0),*[(metal(.3,(1900+R.rand()*3800,3300+R.rand()*3600),17+R.rand()*16)*.42,.01+R.rand()**1.6*.42) for _ in range(20)]),.5,.28))
out('melt',mix(*[(sw(.12,150+R.rand()*180,420+R.rand()*300,22)*E(.12,.012,22)*.6,R.rand()*.5) for _ in range(11)],(lp(N(.6),700)*E(.6,.03,6)*.5,0),(squelch(.3),.02)))
out('soul',room(mix((vow(.9,196,((700,1),(1150,.8),(2500,.3)),.03)*E(.9,.12,3)*2.4,0),(whoosh(.7,600,3600,.7)*.5,0),(sw(.7,120,320,3)*E(.7,.1,4)*.35,0)),1,.5))
out('clang',room(metal(.5,(612,1093,1710,2590,3870),11)+.5*bp(N(.03),1800,7000)*E(.03,.0004,110),.35,.2))
