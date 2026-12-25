"""What lies on the floor in the middle of each lord's hall: painted ground, not a thing that stands. Writes art/floors.png, five pieces of 416 x 208, one under the other."""
import numpy as np,os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf,distance_transform_edt as edt
R=np.random.RandomState(7);W,H,S=416,208,3
yy,xx=np.mgrid[0:H*S,0:W*S].astype(float);px=(xx+.5)/S-W/2;py=(yy+.5)/S-H/2
U=(px/32+py/16)/2;V=(py/16-px/32)/2 # tiles, the way the floor runs
rr=np.hypot(U,V);th=np.arctan2(V,U)
def noise(s,seed):
    r=np.random.RandomState(seed);n=sum(gf(r.randn(H*S//2,W*S//2),(s*S/2/k*.5,s*S/2/k))*0+gf(r.randn(H*S//2,W*S//2),(s*S/4/k,s*S/2/k))*(s/k) for k in(1,2,4));n=np.kron(n,np.ones((2,2)));return (n-n.min())/(n.max()-n.min())
def line(P,w): # distance to a drawn line, in tiles, less its half width
    d=np.full(U.shape,9.)
    for (a,b),(c,e) in zip(P[:-1],P[1:]):
        q=((U-a)*(c-a)+(V-b)*(e-b))/max((c-a)**2+(e-b)**2,1e-9);q=np.clip(q,0,1);d=np.minimum(d,np.hypot(U-a-(c-a)*q,V-b-(e-b)*q))
    return d-w
def rot(P,a):c,s=np.cos(a),np.sin(a);return [(x*c-y*s,x*s+y*c) for x,y in P]
def carve(d,seed,worn=.36,dark=(18,16,14),lit=(196,190,172),depth=.055,a0=.80,a1=.34): # cut into the slab: dark in the cut, a lit lip on the side away from the light
    m=np.clip(.5-d/.030,0,1);n=noise(16,seed);m*=np.clip((n-worn)*7,0,1)*.65+.35*np.clip((n-worn+.18)*9,0,1)
    h=gf(m,S*.9);gx=h-np.roll(h,(S,S),(0,1));lip=np.clip(-gx*2.6,0,1)*(1-m);sh=np.clip(gx*2.2,0,1)
    A=np.maximum(m*a0,np.maximum(lip*a1,sh*.35*(1-m)));C=np.where((lip*a1>np.maximum(m*a0,sh*.35*(1-m)))[...,None],np.array(lit,float),np.array(dark,float));return C,A
def over(b,t):
    (C0,A0),(C1,A1)=b,t;A=A1+A0*(1-A1);C=(C1*A1[...,None]+C0*(A0*(1-A1))[...,None])/np.maximum(A,1e-6)[...,None];return C,A
def flat(col,A):return np.broadcast_to(np.array(col,float),U.shape+(3,)).copy(),A
out=[]
# 0 the Jarl: his ship, seen from above, cut into the floor by the men who buried him in it
def ship():
    x=(U-V)/1.4142*1.12;y=(U+V)/1.4142*1.06;L=4.3;w=1.45*(1-np.abs(x/L)**2.3);w=np.where(np.abs(x)<L,w,0);hull=np.where(np.abs(x)<L,np.abs(np.abs(y)-w),9)
    d=hull-.075;d=np.minimum(d,np.where(np.abs(x)<L*.80,np.abs(np.abs(y)-w*.62),9)-.030);d=np.minimum(d,np.where(np.abs(x)<L*1.10,np.abs(y),9)-.050)
    for k in np.linspace(-3.0,3.0,11):d=np.minimum(d,np.where((np.abs(y)<np.interp(abs(k),[0,L],[1.40,.2])),np.abs(x-k),9)-.035) # ribs
    for k in np.linspace(-2.7,2.7,9): # oars, shipped for good
        for s in(-1,1):
            y0=s*np.interp(abs(k),[0,3.4],[1.42,.75]);u=(y-y0)*s;d=np.minimum(d,np.where((u>.10)&(u<1.55),np.abs(x-k-u*.30),9)-.034);d=np.minimum(d,np.hypot((x-k-1.60*.30)*1.0,(u-1.62)*.46)-.095)
    d=np.minimum(d,np.abs(np.hypot(x,y)-.34)-.06);return d
b=flat((38,52,44),np.clip((noise(40,3)-.42)*2.2,0,.42)*np.clip((4.6-rr)/1.4,0,1));d=ship();n=noise(10,61);wt=np.clip(.5-(d+.012)/.030,0,1)*np.clip((noise(16,11)-.22)*8,0,1);out.append(over(over(b,carve(d-.02,11,.20)),(np.stack([44+70*np.clip((n-.55)*5,0,1),112+80*np.clip((n-.55)*5,0,1),112+70*np.clip((n-.55)*5,0,1)],-1),wt*.88))) # the tide is still standing in it
# 1 the brood mother: a web, walked on
A_=np.sort(np.linspace(0,2*np.pi,17)[:-1]+R.uniform(-.13,.13,16));d=np.full(U.shape,9.)
for a in A_:d=np.minimum(d,line([(np.cos(a)*q,np.sin(a)*q) for q in(.2,4.35)],.020))
for k,q in enumerate(np.linspace(.55,4.1,13)):
    for i in range(16):
        if R.rand()<.10+.012*k:continue # torn where he put his feet
        a,b_=A_[i],A_[(i+1)%16];b_=b_ if b_>a else b_+2*np.pi;r0,r1=q*(1+R.uniform(-.03,.03)),q*(1+R.uniform(-.03,.03));P=[]
        for t in np.linspace(0,1,6):aa=a+(b_-a)*t;rq=(r0+(r1-r0)*t)*(1-.16*np.sin(np.pi*t));P.append((np.cos(aa)*rq,np.sin(aa)*rq))
        d=np.minimum(d,line(P,.013))
silk=np.clip(.5-d/.040,0,1)*(.55+.45*noise(20,5));b=flat((26,20,10),np.clip((noise(34,8)-.40)*2.4,0,.55)*np.clip((4.3-rr)/1.8,0,1));sh=flat((8,7,4),np.roll(silk,(S*2,S),(0,1))*.45);w=flat((222,218,200),silk*.80)
blob=np.full(U.shape,9.)
for i in range(9):a=R.uniform(0,6.28);q=R.uniform(1.2,3.8);blob=np.minimum(blob,np.hypot((U-np.cos(a)*q),(V-np.sin(a)*q))-R.uniform(.05,.12))
out.append(over(over(over(b,sh),w),flat((226,220,198),np.clip(.5-blob/.05,0,1)*.75)))
# 2 the giant: where the hammer came down, and the ice that ran out of it
d=np.full(U.shape,9.);w_=np.full(U.shape,9.)
def crack(x,y,a,l,w,dep):
    global d
    P=[(x,y)];n=int(l/.22)
    for i in range(n):
        a+=R.uniform(-.42,.42);x+=np.cos(a)*.22;y+=np.sin(a)*.22;P.append((x,y))
        if dep and R.rand()<.20:crack(x,y,a+R.choice([-1,1])*R.uniform(.5,1.0),l*(1-i/n)*.62,w*.6,dep-1)
    for i in range(0,len(P)-1):d=np.minimum(d,line(P[i:i+2],w*(1-.75*i/len(P))))
for i in range(11):crack(np.cos(i*.571)*.45,np.sin(i*.571)*.45,i*.571+R.uniform(-.1,.1),R.uniform(2.6,4.1),.050,2)
fr=flat((222,236,248),np.clip((np.exp(-np.maximum(d,0)*3.4)*.62+np.exp(-((rr-1.0)/.55)**2)*.35)*(.35+.95*noise(9,21)),0,.70)*np.clip((4.6-rr)/.9,0,1));pit=np.clip((.62+.12*noise(8,4)-rr)/.16,0,1)
ck=carve(d,31,.12,(20,34,52),(236,246,255),a0=.88,a1=.55);out.append(over(over(fr,ck),flat((22,34,50),pit*.74)))
# 3 the Regent: a stone maze of the kind they walked before a voyage, so that whatever followed them would lose the way
def arc(cx,cy,r,a0,a1):return [(cx+r*np.cos(t),cy+r*np.sin(t)) for t in np.linspace(a0,a1,max(4,int(abs(a1-a0)*r*3)))]
pi=np.pi;L=[[(0,-2),(0,2)],[(-2,0),(2,0)]]
for sx in(-1,1):
    for sy in(-1,1):L.append([(sx,sy*2),(sx,sy),(sx*2,sy)])
def left(j):return arc(-2,2,j,-pi/2,-pi) if j else []
def right(j):return arc(2,2,j,0,-pi/2) if j else []
for k,(l,r) in enumerate([(None,0),(0,0),(0,1),(1,2),(2,3),(3,4)]):
    if k==0:L.append(arc(.5,2,.5,pi,0));continue
    L.append(([(-1,2)] if k==1 else left(l))+arc(.5,2,k+.5,pi,0)+(right(r) if k>1 else []))
L.append(left(4)+arc(.5,2,6.5,pi,0)+right(5)+arc(2,-2,1,-pi/2,-pi));L.append(arc(-2,-2,1,0,-pi/2)+left(5)+arc(.5,2,7.5,pi,0)+right(6)+arc(2,-2,2,-pi/2,-pi))
C=np.zeros(U.shape+(3,));A=np.zeros(U.shape);k=.555
for P in L:
    P=[((x-.5)*k,(-(y-2.6))*k) for x,y in P];P=rot(P,pi/4);acc=0;st=[]
    for (a,b_),(c,e) in zip(P[:-1],P[1:]):
        l=np.hypot(c-a,e-b_);t=acc
        while t<l:st.append((a+(c-a)*t/l,b_+(e-b_)*t/l));t+=R.uniform(.150,.205)
        acc=t-l
    for x,y in st:
        if R.rand()<.05:continue
        x+=R.uniform(-.022,.022);y+=R.uniform(-.022,.022);q=R.uniform(.060,.090);cx=(x-y)*32;cy=(x+y)*16;ax=q*46;ay=q*34;i0=int((cy+H/2-6)*S);i1=int((cy+H/2+6)*S);j0=int((cx+W/2-8)*S);j1=int((cx+W/2+8)*S)
        if i0<0 or j0<0 or i1>H*S or j1>W*S:continue
        X=px[i0:i1,j0:j1]-cx;Y=py[i0:i1,j0:j1]-cy;e_=(X/ax)**2+(Y/ay)**2;s_=((X-1.6)/ax/1.1)**2+((Y-1.5)/ay)**2;g=R.uniform(.78,1.12);lt=np.clip(.62-.30*X/ax-.52*Y/ay,.16,1.25)*g
        sm=np.clip(1.4-s_,0,1)*.62*(e_>1);A[i0:i1,j0:j1]=np.maximum(A[i0:i1,j0:j1]*(e_>1),sm)*(e_>1)+(e_<=1);C[i0:i1,j0:j1]=np.where((e_<=1)[...,None],np.array([150,142,158])*lt[...,None],C[i0:i1,j0:j1]*(A[i0:i1,j0:j1]>sm)[...,None])
b=flat((30,18,40),np.clip((noise(36,13)-.40)*2.0,0,.45)*np.clip((4.7-rr)/1.5,0,1));out.append(over(b,(C,A)))
# 4 the fire: the mould his sword was poured in. it never cooled
wb=(noise(7,91)-.5)*.22;x=U*1.04+wb;y=V*1.04-wb;tip=np.clip((x+4.2)/1.3,0,1);bl=np.where((x>-4.2)&(x<1.7),np.abs(y)-.44*tip,9);bl=np.minimum(bl,np.maximum(np.abs(x-1.95)-.20,np.abs(y)-1.35));bl=np.minimum(bl,np.where((x>2.1)&(x<3.55),np.abs(y)-.17,9));bl=np.minimum(bl,np.hypot(x-3.75,y)-.36);bl/=1.
ch=np.full(U.shape,9.)
for a,b_,c in((-2.6,.40,1),(-.6,.44,1),(1.2,.44,-1),(-1.6,.42,-1),(.3,.44,-1),(1.95,1.3,1)): # the runnels that fed it
    Q=[(a,c*b_)]
    for i in range(7):Q.append((Q[-1][0]+R.uniform(-.24,.30),Q[-1][1]+c*R.uniform(.22,.48)))
    ch=np.minimum(ch,line([(p/1.04,q/1.04) for p,q in Q],.060)+wb*.35)
m=np.minimum(bl,ch);n=noise(12,17);hot=np.clip(.5-(m+.05)/.05,0,1);crust=np.clip((n-.60)*7,0,1)*hot;rim=np.clip(.5-(np.abs(m)-.07)/.05,0,1)
lava=np.stack([np.full(U.shape,255.),70+150*np.clip((n-.18)*1.7,0,1),10+60*np.clip((n-.40)*2.2,0,1)],-1)*(1-.80*crust[...,None]);gl=flat((255,96,18),np.exp(-np.maximum(m,0)*3.0)*.34*np.clip((4.9-rr),0,1));so=flat((12,8,7),np.exp(-np.maximum(m,0)*2.2)*.62*np.clip((4.8-rr)/.8,0,1))
out.append(over(over(over(so,gl),flat((26,18,16),rim*.85)),(lava,hot)))
I=[]
for C,A in out: # down to the game's own pixels, and its own few colours
    A=np.clip(A,0,1);a=A.reshape(H,S,W,S).mean((1,3));c=(C*A[...,None]).reshape(H,S,W,S,3).sum((1,3))/np.maximum(A.reshape(H,S,W,S).sum((1,3)),1e-6)[...,None];a=np.round(np.clip(a,0,1)*14)/14;c=np.round(c/10)*10;I.append(np.dstack([np.clip(c,0,255),a*255]).astype(np.uint8))
Image.fromarray(np.vstack(I),'RGBA').save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art','floors.png'))
