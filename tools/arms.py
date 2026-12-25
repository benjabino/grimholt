"""What each weapon sounds like in the hand (go_X) and when it lands (hit_X), five takes of each. python3 arms.py (OUT=folder writes elsewhere).
s sword  a axe  d dagger  c claws  t staff  n wand  b bow  x crossbow"""
import numpy as np,wave,os
from scipy.signal import butter,sosfilt
SR=44100;R=np.random.RandomState(21);O=os.environ.get('OUT',os.path.dirname(os.path.abspath(__file__))+'/../snd')+'/'
T=lambda d:np.arange(int(SR*d))/SR
def bp(x,a,b,o=2):return sosfilt(butter(o,[a,min(b,SR*.47)],'band',fs=SR,output='sos'),x)
def lp(x,a,o=2):return sosfilt(butter(o,a,fs=SR,output='sos'),x)
N=lambda d:R.standard_normal(int(SR*d))
U=R.uniform
def E(d,a,k):t=T(d);return np.minimum(t/a,1)*np.exp(-t*k)
def mix(*l):
    n=max(int(o*SR)+len(x) for x,o,_ in l);y=np.zeros(n)
    for x,o,g in l:i=int(o*SR);y[i:i+len(x)]+=x*g
    return y
def modes(d,f,rs,k,spread=.01):t=T(d);return sum(U(.6,1)*np.sin(6.283*f*r*(1+U(-spread,spread))*t+U(0,6))*np.exp(-t*k*(1+.35*i)) for i,r in enumerate(rs))
def body(d,lo,hi,k):t=T(d);return sum(U(.5,1)*np.sin(6.283*U(lo,hi)*t+U(0,1.2)) for _ in range(6))*np.exp(-t*k)*np.minimum(t/.0015,1)/3
def air(d,a,b,pk=.45,o=2):t=T(d)/d;e=np.sin(np.pi*t**pk)**2.4;n=N(d);return (bp(n,a,b,o)*(1-t)+bp(n,a*1.7,b*1.6,o)*t)*e
def flesh(d=.14):n=N(d);return bp(n,240,1500)*E(d,.003,34)*(.55+.45*np.sign(lp(N(d),70)))+bp(n,1500,4200)*E(d,.004,60)*.35
def grit(n,d,a,b):return mix(*[(bp(N(.012),a,b)*E(.012,.0004,260),U(0,d),U(.3,1)) for _ in range(n)])
def crack(a,b,k=170):return bp(N(.035),a,b)*E(.035,.0003,k)
S=dict(
 go_s=lambda:mix((air(.22,650,2600),0,1),(modes(.20,U(1500,1750),(1,1.51,2.6),16)*E(.20,.05,9),.03,.05)),
 hit_s=lambda:mix((crack(1800,8200),0,1.3),(modes(.30,U(1250,1420),(1,1.52,2.74,3.91,5.4,7.1),13),0,.34),(flesh(.15),.006,1.2),(body(.13,110,190,34),.003,.36),(air(.10,2200,7000,.3),.02,.35)),
 go_a=lambda:mix((air(.34,190,900,.6),0,1.25),(body(.25,60,90,9)*E(.25,.09,3),.04,.30)),
 hit_a=lambda:mix((body(.34,52,92,15),0,.70),(body(.12,190,330,34),0,.85),(crack(560,3000,62),0,3.4),(modes(.10,U(330,420),(1,1.9,2.8),40),0,.60),(flesh(.24),.010,2.4),(grit(12,.14,800,3000),.018,2.6)),
 go_d=lambda:air(.085,2600,7600,.40),
 hit_d=lambda:mix((crack(3600,12000,260),0,1.5),(bp(N(.05),900,3000)*E(.05,.002,75),.010,1.0),(crack(2600,7000,300),U(.030,.038),.55),(body(.05,180,260,70),.004,.16)),
 go_c=lambda:mix(*[(air(.075,1500*q,5200*q,.4),.028*i,.9) for i,q in enumerate((1,1.18,.9))]),
 hit_c=lambda:mix(*[(bp(N(.060),1100*q,5200*q)*E(.060,.004,38)*(.35+.65*(np.sin(6.283*U(240,320)*T(.060))>0)),.025*i,1.0) for i,q in enumerate((1,1.25,.85))],(flesh(.12),.03,.7),(body(.07,140,220,45),.004,.22)),
 go_t=lambda:mix((bp(N(.42),90,720)*np.sin(np.pi*(T(.42)/.42)**.42)**1.8*(1+.5*np.sin(6.283*U(17,23)*T(.42))),0,1.7),(modes(.12,U(190,230),(1,2.7,4.9),34),0,.60),(bp(N(.30),1800,5600)*E(.30,.02,11)*(.4+.6*(lp(N(.30),45)>0)),.03,.42),(body(.30,60,95,12),.01,.34),(bp(N(.36),420,1900)*np.sin(np.pi*(T(.36)/.36)**.38)**2.2*(1+.6*np.sin(6.283*U(19,26)*T(.36))),0,1.5)),
 go_n=lambda:mix((modes(.30,U(1480,1700),(1,2.02,2.98,4.21),15,.004),0,.42),(modes(.18,U(2900,3300),(1,1.5),26),.022,.24),(crack(4200,12000,200),0,.7),(bp(N(.16),5200,13000)*E(.16,.012,26)*(.3+.7*(lp(N(.16),160)>0)),.01,.45)),
 go_x=lambda:mix((crack(1900,5200,240),0,1.1),(modes(.09,U(1050,1250),(1,1.7,3.1),60),0,.40),(body(.17,150,250,30),.007,.50),(modes(.12,U(260,320),(1,2.3),40),.007,.60),(crack(700,2600,90),.009,2.2),(air(.16,3200,9500,.25),.012,.30),(crack(2400,4800,260),U(.075,.09),.30)),
)
LV=dict(go_s=-15.,hit_s=-9.8,go_a=-14.,hit_a=-9.6,go_d=-16.5,hit_d=-11.,go_c=-15.5,hit_c=-10.6,go_t=-12.,go_n=-14.,go_x=-12.4) # loudest thirtieth of a second, dB
for n,f in S.items():
    for q in range(5):
        y=np.asarray(f(),float);y=sosfilt(butter(2,38,'high',fs=SR,output='sos'),y);k=int(SR*.033);r=np.sqrt(np.convolve(y**2,np.ones(k)/k,'same')).max();y*=10**(LV[n]/20)/r;p=np.abs(y).max()
        if p>.93:y=np.tanh(y/p*1.6)/np.tanh(1.6)*.93
        m=int(SR*.012);y[-m:]*=np.linspace(1,0,m);w=wave.open(O+n+('' if q==0 else f'__{q+1}')+'.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((np.clip(y,-1,1)*32767).astype(np.int16).tobytes());w.close()
print('done')
