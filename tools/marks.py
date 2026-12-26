"""What lies about on the floors of ordinary rooms. Writes art/marks.png: eight pieces of 208 x 104, one under the other. Painted ground only."""
import numpy as np,os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
R=np.random.RandomState(23);W,H,S=208,104,4
yy,xx=np.mgrid[0:H*S,0:W*S].astype(float);px=(xx+.5)/S-W/2;py=(yy+.5)/S-H/2
U=(px/32+py/16)/2;V=(py/16-px/32)/2;rr=np.hypot(U,V);th=np.arctan2(V,U)
def noise(s,seed):
    r=np.random.RandomState(seed);n=sum(gf(r.randn(H*S//2,W*S//2),(s*S/4/k,s*S/2/k))*(s/k) for k in(1,2,4));n=np.kron(n,np.ones((2,2)));return (n-n.min())/(n.max()-n.min())
def seg(a,b,c,e):
    q=((U-a)*(c-a)+(V-b)*(e-b))/max((c-a)**2+(e-b)**2,1e-9);q=np.clip(q,0,1);return np.hypot(U-a-(c-a)*q,V-b-(e-b)*q)
def over(b,t):
    (C0,A0),(C1,A1)=b,t;A=A1+A0*(1-A1);return (C1*A1[...,None]+C0*(A0*(1-A1))[...,None])/np.maximum(A,1e-6)[...,None],A
def flat(col,A):return np.broadcast_to(np.array(col,float),U.shape+(3,)).copy(),np.clip(A,0,1)
def carve(d,seed,worn=.34,a0=.80,a1=.36,dark=(16,14,12),lit=(200,194,176)):
    m=np.clip(.5-d/.030,0,1);n=noise(16,seed);m*=np.clip((n-worn+.12)*8,0,1);h=gf(m,S*.8);gx=h-np.roll(h,(S,S),(0,1));lip=np.clip(-gx*2.6,0,1)*(1-m);sh=np.clip(gx*2.2,0,1)*(1-m)*.4
    A=np.maximum(m*a0,np.maximum(lip*a1,sh));return np.where((lip*a1>=np.maximum(m*a0,sh))[...,None],np.array(lit,float),np.array(dark,float)),A
out=[];edge=np.clip((2.25-rr)/.5,0,1)
# 0 slabs that gave way
d=np.full(U.shape,9.)
def crack(x,y,a,l,w,dep):
    global d
    n=int(l/.14)
    for i in range(n):
        a+=R.uniform(-.5,.5);x2=x+np.cos(a)*.14;y2=y+np.sin(a)*.14;d=np.minimum(d,seg(x,y,x2,y2)-w*(1-.8*i/n));x,y=x2,y2
        if dep and R.rand()<.22:crack(x,y,a+R.choice([-1,1])*R.uniform(.6,1.1),l*(1-i/n)*.6,w*.6,dep-1)
for i in range(6):crack(0,0,i*1.05+R.uniform(-.2,.2),R.uniform(1.3,2.0),.040,2)
out.append(over(flat((14,12,11),np.clip((.42+.35*noise(7,3)-rr)/.2,0,1)*.7),carve(d,5,.05,.92,.45)))
# 1 a ring somebody cut, to keep a thing in or a thing out
d=np.minimum(np.abs(rr-1.80)-.030,np.abs(rr-1.38)-.022)
for i in range(16):
    a=i*np.pi/8+.1;c,s=np.cos(a),np.sin(a);d=np.minimum(d,seg(c*1.46,s*1.46,c*1.72,s*1.72)-.020);k=i%4;b=a+(.085 if k%2 else -.085);q=1.52+.05*k;d=np.minimum(d,seg(c*q,s*q,np.cos(b)*(q+.11),np.sin(b)*(q+.11))-.018)
for i in range(3):a=i*2*np.pi/3+.4;b=a+2*np.pi/3;d=np.minimum(d,seg(np.cos(a)*1.2,np.sin(a)*1.2,np.cos(b)*1.2,np.sin(b)*1.2)-.022)
out.append(carve(d,9,.30))
# 2 water that came up through the floor
n=noise(22,31);b=.60+.55*(n-.5)*2-rr/2.1;w=np.clip(b/.05,0,1);g=noise(9,8);lite=np.clip((g-.62)*9,0,1)*np.clip((b-.06)/.08,0,1)*np.clip((-U-V+1.2)/2,0,1)
out.append(over(over(flat((10,9,9),np.clip((b+.10)/.10,0,1)*.45),flat((20,34,38),w*.86)),flat((150,176,178),lite*.55)))
# 3 where somebody was dragged
P=[(-1.9,.5)]
for i in range(9):P.append((P[-1][0]+.42,P[-1][1]+R.uniform(-.24,.16)))
d=np.full(U.shape,9.)
for i in range(9):d=np.minimum(d,seg(*P[i],*P[i+1])-(.30-.022*i))
st=np.clip((-d+.10*(noise(5,12)-.5)*3)/.10,0,1)*np.clip((noise(6,14)-.30)*3.2,0,1);out.append(over(flat((58,8,6),st*.80),flat((104,16,10),np.clip((noise(4,19)-.66)*7,0,1)*st*.7)))
# 4 a rug from a richer time
x,y=U*1.0,V*1.0;hw,hh=1.75,1.05;ins=np.minimum(hw-np.abs(x),hh-np.abs(y));tear=ins-.16*np.clip(noise(6,41)-.35,0,1)*2.2;m=np.clip(tear/.03,0,1)*np.clip((noise(9,44)-.20)*7,0,1)
dm=np.abs(((x/.50+y/.50)%2)-1)+np.abs(((x/.50-y/.50)%2)-1);C=np.where((ins<.12)[...,None],np.array([150,104,46.]),np.where((ins<.24)[...,None],np.array([44,36,48.]),np.where((dm<.62)[...,None],np.array([156,112,52.]),np.where((dm<.95)[...,None],np.array([52,42,56.]),np.array([116,34,28.])))))
wv=.84+.16*np.sin(px*np.pi*1.0)*np.sin(py*np.pi*2.0);C=C*(wv*(.62+.55*noise(12,47)))[...,None];out.append(over(flat((8,7,6),np.roll(m,(S*2,S),(0,1))*.5),(C,m*.94)))
# 5 moss, and the small things in it
n=noise(9,51);m=np.clip((n-.40-rr*.10)*6,0,1)*edge;f=noise(2,55);C=np.array([46,62,26.])*(.62+.95*f)[...,None];out.append(over((C,m*.85),flat((132,150,70),np.clip((f-.70)*8,0,1)*m*.8)))
# 6 something burned here
ray=.5+.5*np.sin(th*11+noise(14,61)*9);k=np.clip((1.55+.5*ray*noise(8,63)-rr)/1.3,0,1);out.append(over(flat((10,8,8),k**.8*.86),flat((112,104,98),np.clip((noise(2.5,66)-.70)*7,0,1)*np.clip((1.0-rr)/.5,0,1)*.7)))
# 7 four loops without an end, in small stones, half of them gone
d=np.full(U.shape,9.);T=np.linspace(0,2*np.pi,150);qx=1.62*np.cos(T)*np.abs(np.cos(2*T))**.35*np.sign(1);qy=1.62*np.sin(T)*np.abs(np.cos(2*T))**.35
for i in range(149):d=np.minimum(d,seg(qx[i],qy[i],qx[i+1],qy[i+1]))
gx,gy=np.floor(U/.105),np.floor(V/.105);h=np.modf(np.sin(gx*12.98+gy*78.23)*43758.5)[0]%1;gap=np.minimum(np.minimum((U/.105)%1,1-(U/.105)%1),np.minimum((V/.105)%1,1-(V/.105)%1));keep=(noise(12,71)>.36)&(h>.10)
inn=(rr<1.95)&keep;C=np.where((d<.13)[...,None],np.array([176,142,78.]),np.where((d<.24)[...,None],np.array([40,38,44.]),np.array([96,98,102.])))*(.66+.55*h)[...,None];out.append((np.where((gap<.12)[...,None],np.array([20,18,17.]),C),np.where(inn,np.where(gap<.12,.55,.86),0)*np.clip((1.98-rr)/.12,0,1)))
I=[]
for C,A in out:
    A=np.clip(A,0,1);a=A.reshape(H,S,W,S).mean((1,3));c=(C*A[...,None]).reshape(H,S,W,S,3).sum((1,3))/np.maximum(A.reshape(H,S,W,S).sum((1,3)),1e-6)[...,None];I.append(np.dstack([np.clip(np.round(c/10)*10,0,255),np.round(np.clip(a,0,1)*14)/14*255]).astype(np.uint8))
Image.fromarray(np.vstack(I),'RGBA').save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art','marks.png'))
