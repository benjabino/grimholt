"""Inventory pictures. Same models the heroes carry, lit like museum pieces."""
from gore import *
import relics
TC=['','#787c82','#8292a6','#9c8258','#6f78a8','#bb9240']
AC=['','#474c53','#53616f','#6e5a38','#474c70','#86662a']
GE=['','#7a8896','#4a9ad0','#d0702a','#a050d0','#e0c050']
from scipy.ndimage import gaussian_filter as _gf
_N=_gf(np.random.default_rng(3).random((128,128)),1.1);_N=(_N-_N.min())/(_N.max()-_N.min());_N2=_gf(np.random.default_rng(4).random((128,128)),4);_N2=(_N2-_N2.min())/(_N2.max()-_N2.min())
_B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.5
def _big(a,h,w):return np.tile(a,(h//a.shape[0]+1,w//a.shape[1]+1))[:h,:w]
def grade(im,sat=.78,gam=1.34,gain=1.12,line=True):
    """Museum light off, crypt light on: deep shade, dulled colour, grime in the hollows, a dark edge. Gems keep their fire."""
    h,w=im.shape[:2];a=im[...,3]>40;c=im[...,:3].astype(float)/255;L=c.mean(2)+1e-4;S=(c.max(2)-c.min(2))/(c.max(2)+1e-4);gem=np.clip((S-.50)*4,0,1)*np.clip((L-.34)*5,0,1)
    n=.70+.42*_big(_N,h,w)*.6+.42*_big(_N2,h,w)*.4;rim=np.clip(_gf(a.astype(float),2.2)*1.9-.72,0,1);yy=np.linspace(1.10,.74,h)[:,None]
    L2=np.minimum(L,.93)**gam*gain*n*(.52+.48*rim)*yy;hi=np.clip((L-.80)*5,0,1)*.30;L2=L2+hi*L2;L2=L2*(1-gem)+gem*(L**1.15)*.98
    k=sat+(1.05-sat)*gem;g=L[...,None];o=(g+(c-g)*k[...,None])*(L2/L)[...,None];o*=1+(1-gem[...,None])*(np.array([1.05,1.0,.92])-1);o=np.clip(o*255,0,255);q=7.
    o=np.clip(np.floor(o/q+np.tile(_B,(h//4+1,w//4+1))[:h,:w,None]*.8+.5)*q,0,255);r=np.zeros_like(im);r[...,:3]=o.astype(np.uint8);r[...,3]=np.where(a,255,0)
    if line:
        d=np.zeros_like(a);d[1:]|=a[:-1];d[:-1]|=a[1:];d[:,1:]|=a[:,:-1];d[:,:-1]|=a[:,1:];e=d&~a;r[e]=(9,7,6,255)
    return r
MODE='bag'
def fr_(f,W=60,sc=1.,p=14):
    if MODE=='inv':return f
    s=Sc()
    if MODE=='ground': # the same thing lying in the mud, seen from where you stand
        with s.push((0,0,0),rx=-38,ry=24,rz=30):f(s)
        return grade(s.img(34,34,17,17,sc*.50*60/60,2,math.radians(30)),gain=1.12)
    f(s)
    if W==60:W=46;sc*=.77
    return grade(s.img(W,W,W/2,W/2,sc,2,math.radians(p)))
SMITH={2:{STEEL:'#3a4047','#8d99a8':'#555d69','#a08a6a':'#6a5642','#7a86b8':'#48578c','#c8a860':'#9a7636',BRZ:'#83898f','#3a281c':'#1d1917','#33251c':'#6e1f19','#33261a':'#241d19','#4a3624':'#29231f','#4a3422':'#241f1c','#5a3c22':'#2c2521'},
 3:{STEEL:'#74583a','#8d99a8':'#8c7c5c','#a08a6a':'#b58d50','#7a86b8':'#6a8c8a','#c8a860':'#d8c890',BRZ:'#c4b58e','#3a281c':'#5c4a34','#33251c':'#2d3d2b','#33261a':'#5a4a36','#4a3624':'#6a5a42','#4a3422':'#5e4c36','#5a3c22':'#7a6244'}}
class Dye: # the same cut, out of another vat
    def __init__(d,c,k):d.c=[int(c[i:i+2],16) for i in(1,3,5)];d.k=k
    def __bool__(d):return True
    def get(d,c,_):
        r=[int(c[i:i+2],16) for i in(1,3,5)];L=sum(r)/3;hi=max(r)-min(r)
        if L>150 or L<26:return c
        m=sum(d.c)/3;return '#'+''.join('%02x'%int(min(255,max(0,a*(1-d.k)+b*L/m*d.k))) for a,b in zip(r,d.c))
TAN={2:Dye('#6e2a22',.62),3:Dye('#4a5a3a',.60)}
def wp(w,t,v=0):
    def f(s):
        nonlocal v
        v0=v;s.sub=SMITH.get(v0)
        if v0>1:
            a,sc,L=dict(sword=(-40,1.35,14),axe=(-32,1.5,12),staff=(-38,1.12,10),wand=(-40,2.5,6),dagger=(-40,2.5,6),claw=(-24,2.7,5),bow=(-30,1.28,0),xbow=(-40,1.9,5))[w]
            if MODE=='inv':a=dict(bow=-6,wand=-12,dagger=-10,claw=0).get(w,0)
            y=dict(sword=3.2,axe=14.5,staff=25,wand=9,dagger=2.4,claw=1,bow=6,xbow=9)[w];k=1/sc
            with s.push(rz=a,sc=sc),s.push((0,-L,0)): # a strip of somebody's cloak, or a charm on a cord
                if v0==2:s.tor(1.5,.55,s.mat('#7a1f1a','thatch',1.6,.8),(0,y,0));[s.cloth(.95,.55,6+2.5*q,.6,s.mat('#7a1f1a','thatch',1.6,.8),(1.2-1.6*q,y,.9),ph=q*2,tear=1.3,rz=8-16*q) for q in(0,1)]
                else:s.tor(1.4,.35,s.mat('#c8b890','fur',1.6,.8),(0,y,0));s.limb((1.2,y,.9),(2.2,y-4.2,1.1),.28,.22,s.mat('#c8b890'));s.cone(.85,.1,3.2,s.mat('#d8ccac','fur',2,.8),(2.2,y-4.2,1.1),rz=184);s.box((.65,1.9,.2),s.mat('#7a3a24'),(1.0,y-3.6,1.0),rz=-14,rd=.1)
        v=v0%2
        f0(s,v0);v=v0
    def f0(s,v0):
        if w=='axe' and v0>1:
            C,S=math.cos,math.sin;st=s.mat(STEEL,'fur',2,.6,0,.9);ed_=s.mat('#a9b0b6','fur',2,.5,0,.95);h=s.mat('#4a3624','logs',2,1);g=s.mat(BRZ,spec=.6);e=s.mat(GE[t],emis=.55,spec=1)
            sc=1.5
            with s.push(rz=-32 if MODE!='inv' else 0,sc=sc),s.push((0,-12,0)):
                s.cyl(.95,15,h,(0,8,0));s.ell(1.4,g,(0,-7.4,0));[s.tor(1.15,.35,g,(0,y,0)) for y in(-3,2,7)]
                if v0==2: # a hewing beard: short on top, long and hooked below
                    s.box((1.8,2.6,1.6),st,(0,20.6,0),rd=.5);P_=[(4.6,23.6),(7.0,22.2),(8.0,19.2),(7.8,15.6),(6.2,12.2),(4.0,10.2)]
                    for i in range(14):y=11+i*.92;x1=np.interp(y,[10.2,12.2,15.6,19.2,22.2,23.6],[4.0,6.2,7.8,8.0,7.0,4.6]);x0=np.interp(y,[10,14,17,19,24],[3.8,4.6,3.6,.4,.4]);s.box(((x1-x0)/2,.62,.6),st,((x0+x1)/2,y,0),rd=.15)
                    [s.limb((*p,0),(*q,0),.7,.7,ed_) for p,q in zip(P_,P_[1:])];s.box((1.9,1.2,1.3),st,(-2.6,20.6,0),rd=.3)
                    if t>2:s.ell(1.1,e,(2.2,20.6,1.0))
                else: # a war pick: narrow blade before, a long beak behind
                    s.box((1.8,2.6,1.7),st,(0,20.4,0),rd=.5);P_=[(7.2,24.6),(8.6,22.4),(9.0,20.2),(8.6,18.0),(7.2,16.0)]
                    for i in range(9):y=16.6+i*.92;d_=abs(y-20.4)/4.2;s.box(((8.2-1.2*d_-3.2*d_*0)/2-.4*d_,.62,.6 if d_>.35 else .9),st,(4.4+.9*d_*d_,y,0),rd=.15)
                    [s.limb((*p,0),(*q,0),.7,.7,ed_) for p,q in zip(P_,P_[1:])];[s.limb((-1.2-i*2.1,20.9-i*i*.28,0),(-3.3-i*2.1,20.9-(i+1)**2*.28,0),1.5-i*.36,1.14-i*.36,st) for i in range(4)];s.cone(1.1,.1,4.5,st,(0,22.8,0))
                    if t>2:s.ell(1.1,e,(0,20.4,1.6))
            return
        a,sc,L=dict(sword=(-40,1.35,14),axe=(-32,1.5,12),staff=(-38,1.12,10),wand=(-40,2.5,6),dagger=(-40,2.5,6),claw=(-24,2.7,5),bow=(-30,1.28,0),xbow=(-40,1.9,5))[w]
        if MODE=='inv':a=dict(bow=-6,wand=-12,dagger=-10,claw=0).get(w,0)
        with s.push(rz=a,sc=sc):
            with s.push((0,-L,0),ry=90 if w=='bow' else 0):
                weapon(s,w,t,None,v);g=s.mat(BRZ,spec=.6);e=s.mat(GE[t],emis=.55,spec=1)
                if v:return
                if w=='sword':
                    s.ell((1.3,1.3,1),e,(0,3.4,1.2));[s.ell(1.2,g,(x,3.4,0)) for x in(-4.8,4.8)]
                    if t>=3:[s.cone(1,.1,5,g,(x,4,0),rz=-x*9) for x in(-4.4,4.4)]
                    if t>=4:s.box((.45,9,1),e,(0,15,0))
                if w=='axe':
                    s.ell(1.2,e,(0,20.4,1.6));[s.tor(1.1,.5,g,(0,y,0)) for y in(0,5,10,15)]
                    if t>=4:[s.cone(1.0,.1,4,g,(0,25+k*.6,0),rz=k*26-26) for k in range(3)]
                if w=='dagger':s.ell(1.1,e,(0,-2.6,0));s.ell((.9,.9,.9),e,(0,2.6,.8));[s.cone(.7,.1,2+t*.6,g,(x,2.6,0),rz=-x*50) for x in(-2.4,2.4)]
                if w=='claw':s.ell((2.6,2,1.6),g,(0,-.4,.6));s.ell(1,e,(0,0,2.1));s.limb((0,0,0),(0,-6,-.6),1.6,1.8,s.mat(LEA,'fur',2,.7))
                if w=='bow' and t>1:[s.cone(.9,.1,3+t,g,(0,y,1.6),rx=(50 if y>0 else 130)) for y in(-9,9)];s.ell((1.7,1.7,1.7),e,(0,0,.8))
                if w=='xbow' and t>1:s.ell((1.4,1.4,1),e,(0,1,1.4));[s.cone(1,.1,3+t*.6,g,(x,7.6,0),rz=-x*8) for x in(-9,9)]
                if w=='staff' and t>2:[s.limb((0,22,0),(x,30,0),.8,.3,g) for x in(-6,6)]
                if w=='wand':[s.tor(1.1,.4,g,(0,y,0)) for y in(1,4,9)]
    return fr_(f,60,1.)

# ---- worn things, built the way a smith or a tanner would build them
def _kit(s,t,v):
    base=[['#5a4330','#4a3a34','#5c4a2c','#46382c'],['#56524c','#4c4a50','#5a5040','#454a48'],['#5e5648','#4a5258','#64503a','#52504e'],['#4c545e','#3e444c','#56504a','#445058'],['#7c7050','#5c6674','#8a7440','#4e5866']][t-1][v%4]
    lea=['#4a3424','#3a2a20','#54402a','#33281f'][(t+v)%4]
    return dict(m=s.mat(base,'fur',2.2,.55,0,[.12,.45,.55,.8,1.0][t-1]),m2=s.mat(base,'fur',1.4,.9,0,[.08,.3,.4,.5,.7][t-1]),ml=s.mat(base,'shingle',1.05,1.0,0,.45),l=s.mat(lea,'fur',2.6,.8,0,.18),l2=s.mat('#2a1f18','thatch',2.2,.8,0,.1),f=s.mat(['#6a5844','#4a4038','#7a6c58','#3c3634'][v%4],'thatch',1.15,1.5),b=s.mat(BRZ,'fur',2,.4,0,.9),dk=s.mat('#0b0908'),st=s.mat('#8a7a5c','none',2,0),e=s.mat(GE[t],emis=.5,spec=1))
def _strap(s,K,y,rx,rz,z0=0,x0=0,w=.75):
    n=16
    P=[(x0+rx*sin(a),y,z0+rz*cos(a)) for a in [i*2*pi/n for i in range(n+1)]]
    for p,q in zip(P,P[1:]):s.box((max(.6,math.dist(p,q)*.56),w,.45),K['l2'],((p[0]+q[0])/2,y,(p[2]+q[2])/2),ry=math.degrees(math.atan2((p[0]+q[0])/2-x0,(p[2]+q[2])/2-z0)),rd=.15)
    s.box((1.1,w+.45,.4),K['b'],(x0+rx*.35,y,z0+rz*.97),ry=18,rd=.2);s.box((.55,w-.1,.5),K['dk'],(x0+rx*.35,y,z0+rz*1.0),ry=18)
def boots2(s,t,v):
    K=_kit(s,t,v)
    def one(tall):
        h=15 if tall else 13
        s.cone(3.7,4.7,h,K['l'],(0,4.6,0),k=.6);s.ell((3.6,3.2,3.9),K['l'],(0,3.6,.6),k=2.2);s.cone(3.0,2.5,6.2,K['l'],(0,2.2,2.2),rx=90,k=2.2);s.ell((2.75,1.9,3.1),K['l'],(0,1.9,8.4),k=1.6)
        s.box((3.1,.55,3.1),K['l2'],(0,-.35,8),rd=.5);s.box((2.6,.55,3.6),K['l2'],(0,-.35,3),rd=.5);s.box((3,1.25,2.2),K['l2'],(0,-.9,-1.5),rd=.4)
        s.fru(4.9,4.1,.2,K['dk'],(0,h+7.4,0));top=h+7
        if v%2==0:
            for i in range(13):a=i*.483;s.ell((1.7,2.0,1.5),K['f'],(4.7*sin(a),top-.4+.5*sin(i*2.3),4.7*cos(a)),rz=18*sin(i*1.7),k=.7)
        else:s.fru(5.0,5.7,3.6,K['l2'],(0,top-3,0));s.tor(5.5,.35,K['b'] if t>2 else K['st'],(0,top+.5,0))
        if t==1:[s.limb((-1.7,8+i*2.6,4.2),(1.7,9.6+i*2.6,4.3),.28,.28,K['st']) for i in range(4)];[s.limb((1.7,8+i*2.6,4.2),(-1.7,9.6+i*2.6,4.3),.28,.28,K['st']) for i in range(4)]
        else:_strap(s,K,6.6,4.0,4.4,.3);_strap(s,K,h+1.8,4.75,4.75)
        if t>=2: # a shin of riveted iron, rounded to the leg
            for i in range(3 if t<4 else 4):
                y=9+i*(2.9 if t<4 else 2.5);r=4.5+.07*(y-8)
                for a in(-44,-22,0,22,44):s.box((1.05,1.55,.42),K['m'],(r*sin(a*pi/180),y,r*cos(a*pi/180)),ry=a,rx=-5,rd=.22,k=.25)
                for a in(-46,46):s.ell(.42,K['b'],((r+.35)*sin(a*pi/180),y,(r+.35)*cos(a*pi/180)))
        if t>=3:
            for i in range(4):s.box((2.5-.18*i,.5,1.15),K['m'],(0,4.7-i*.72,4.4+i*1.75),rx=22-i*2,rd=.35,k=.2)
            s.ell((2.7,1.75,2.2),K['m'],(0,1.9,9.6))
        if t>=4:s.ell((3.1,3.1,1.7),K['m'],(0,19.6 if tall else 18,4.4));s.cone(.8,.1,3.4,K['m'],(0,19.8 if tall else 18.2,5.8),rx=80);s.limb((0,8.6,5.0),(0,18.4,5.6),.35,.35,K['b'])
        if t==5:s.ell((1.1,1.1,.8),K['e'],(0,19.4 if tall else 17.8,6.2))
    with s.push((7.4,1.2,-7),ry=-34):one(1)
    with s.push((-5,-2,5),ry=-58):one(1)
def gloves2(s,t,v):
    K=_kit(s,t,v)
    def one(x):
        s.cone(4.1,5.9,9.5,K['l'],(0,-13,0),k=.4);s.fru(5.95,5.95,.4,K['dk'],(0,-13.6,0)) if 0 else None
        s.box((3.7,4.1,1.75),K['l'],(0,2.2,0),rd=1.5,k=1.4)
        for i,(fx,L,rz) in enumerate(((-2.75,6.2,7),(-.95,7.4,2),(.9,7.0,-3),(2.65,5.4,-9))):
            with s.push((fx,5.4,.1),rz=rz):
                s.limb((0,0,0),(0,L*.5,.5),1.12,1.05,K['l'],k=.5);s.limb((0,L*.5,.5),(0,L*.94,-.5),1.05,.86,K['l'],k=.3)
                if t>=2:s.box((.98,L*.17,.38),K['m'],(0,L*.24,1.1),rd=.3);s.box((.92,L*.17,.38),K['m'],(0,L*.62,1.15),rx=-8,rd=.3)
                if t>=4:s.cone(.8,.15,2.4,K['m'],(0,L*.9,-.4))
        s.limb((x*-3.0,.4,.6),(x*-5.7,3.2,1.5),1.45,1.2,K['l'],k=.8);s.limb((x*-5.7,3.2,1.5),(x*-6.3,6.3,1.4),1.2,.92,K['l'],k=.3)
        for i in range(3):s.limb((-2+i*2,-1.4,1.75),(-2.3+i*1.95,4.2,1.8),.16,.16,K['st'])
        _strap(s,K,-3.2,3.9,2.6);
        if t>=2:
            [s.box((.98,1.0,.7),K['m'],(-2.75+i*1.8,5.0-abs(i-1.5)*.3,1.5),rx=-16,rd=.4) for i in range(4)];s.box((3.0,2.3,.45),K['m'],(0,2.0,1.75),rd=.6);[s.ell(.36,K['b'],(q*2.4,2.0+w*1.6,2.2)) for q in(-1,1) for w in(-1,1)]
            for i in range(3 if t<4 else 4):
                r0=4.4+i*.62;[s.box((1.35,1.35,.4),K['m'],(r0*sin(a*pi/180),-5.4-i*2.2,r0*.92*cos(a*pi/180)),ry=a,rx=7,rd=.25,k=.2) for a in(-64,-32,0,32,64)]
        if t==1:[s.limb((-1.5,-5.2-i*2,4.3+i*.42),(1.5,-6.6-i*2,4.5+i*.42),.26,.26,K['st']) for i in range(4)];[s.limb((1.5,-5.2-i*2,4.3+i*.42),(-1.5,-6.6-i*2,4.5+i*.42),.26,.26,K['st']) for i in range(4)]
        if v%2==0:[s.ell((1.8,1.9,1.6),K['f'],(5.8*sin(i*.483),-13+.4*sin(i*2.1),5.8*cos(i*.483)),k=.7) for i in range(13)]
        else:s.tor(5.9,.55,K['b'] if t>2 else K['l2'],(0,-13,0))
        if t>=4:[s.cone(.65,.1,2.6,K['m'],(-2.75+i*1.8,5.0,2.0),rx=78) for i in range(4)]
        if t==5:s.ell((1.1,1.1,.7),K['e'],(0,2.0,2.3))
    with s.push((7.6,3.5,-4.5),rz=-20,ry=14):one(1)
    with s.push((-6.4,-.5,3),rz=15,ry=-12):one(-1)
def torso2(s,t,v):
    K=_kit(s,t,v);W=lambda y:10.2+1.7*math.sin(max(0,min(1,(y+12)/22))*pi*.62)-(2.1 if -8<y<-1 else 0)*math.sin((y+8)/7*pi);D=.60
    body=K['l'] if t in(1,3) else K['ml'] if t==2 else K['l2']
    s.ell((11.2,8.6,6.6),body,(0,6,0));s.ell((8.9,8.4,5.5),body,(0,-4,0),k=4);s.fru(11.2,8.6,9,body,(0,-17,0),k=2.5) if 0 else s.cone(8.4,9.6,7,body,(0,-8,0),rx=180,k=2.5)
    s.ell((4.2,2.4,3.5),K['dk'],(0,14.2,.6));s.tor(4.3,1.0,K['l2'] if t<4 else K['m'],(0,13.4,.4),rx=6)
    def ring(y,h,m,n,sp,w,rd=.35,rx=0,out=.5,th=.45):
        r=W(y)+out;[s.box((w,h,th),m,(r*sin(a),y,r*D*cos(a)),ry=math.degrees(math.atan2(sin(a)*D,cos(a))),rx=rx,rd=rd) for a in [(-(n-1)/2+i)*sp for i in range(n)]]
    if t==1: # hide, laced down the front
        [s.limb((-1.4,9-i*2.7,7.0-abs(i-2)*.16),(1.4,7.6-i*2.7,7.0-abs(i-2)*.16),.3,.3,K['st']) for i in range(6)];[s.limb((1.4,9-i*2.7,7.0-abs(i-2)*.16),(-1.4,7.6-i*2.7,7.0-abs(i-2)*.16),.3,.3,K['st']) for i in range(6)];s.box((.35,10,.4),K['dk'],(0,1,6.6))
        [s.ell((2.4,2.5,2.2),K['f'],(9.6*sin(a),12.2-abs(sin(a))*1.6,5.4*cos(a)),k=.8) for a in [i*.42 for i in range(15)]];[s.box((3.3,4.6+(i%2)*1.2,.5),K['l'],(-7.4+i*3.7,-13.6,4.4-abs(i-2)*.9),ry=(i-2)*14,rd=.4) for i in range(5)]
    elif t==2: # mail over leather, iron at the breast
        s.fru(11.8,9.6,7.5,K['ml'],(0,-17,0));[s.box((1.4,1.6+.5*(i%2),.5),K['ml'],(11.3*sin(a),-17.6,11.3*cos(a)*.9),ry=math.degrees(a),rd=.2) for i,a in enumerate([-1.2+j*.27 for j in range(10)])]
        s.cyl(4.6,.6,K['m'],(0,5.6,6.7),rx=84);s.tor(4.6,.5,K['b'],(0,5.6,7.1),rx=84);s.ell((1.5,1.5,1.1),K['b'],(0,5.6,7.6));[s.limb((q*3.4,8.6,6.2),(q*7.4,13.2,2.4),.7,.7,K['l2']) for q in(-1,1)]
    elif t==3: # lamellar: little plates, laced row on row
        for i,y in enumerate([9.6-j*2.35 for j in range(9)]):ring(y,1.45,K['m'] if i%2==0 else K['m2'],11,.205,1.02,.28,7,.45+i*.03);ring(y-1.25,.2,K['st'],11,.205,.42,.1,0,.95,.12)
        [s.box((2.1,3.3,.5),K['m'],(-8.6+i*4.3,-15.2,5.2-abs(i-2)*1.2),ry=(i-2)*17,rd=.3) for i in range(5)]
    else: # beaten plate, ridge down the middle
        s.ell((10.9,8.3,6.9),K['m'],(0,6.4,.5));s.ell((8.7,6.4,6.0),K['m'],(0,-1.4,.5),k=2.6);[s.limb((0,12.6,6.0),(0,-5.8,6.7),.5,.5,K['m'],k=.9)]
        for q in(-1,1):P=[(q*1.2,12.4,5.4),(q*5.8,10.2,5.6),(q*8.4,5.2,5.1),(q*6.4,.4,5.8),(q*1.6,-1.6,7.0)];[s.limb(a,b,.42,.42,K['b']) for a,b in zip(P,P[1:])]
        for i in range(3):ring(-6.6-i*2.2,1.3,K['m'],7,.32,1.75,.35,-8,.5+i*.35)
        [s.box((2.7,4.0,.6),K['m'],(-8.1+i*5.4,-15.6,5.0-abs(i-1.5)*1.1),ry=(i-1.5)*20,rx=-6,rd=.5) for i in range(4)];[s.box((2.8,.4,.7),K['b'],(-8.1+i*5.4,-19.2,5.6-abs(i-1.5)*1.1),ry=(i-1.5)*20,rd=.2) for i in range(4)]
        s.ell((1.7,1.7,1.1),K['e'] if t==5 else K['b'],(0,7.4,7.5))
    _strap(s,K,-7.4,9.4,6.0,0,0,1.15)
    for q in(-1,1): # shoulders and short sleeves
        s.limb((q*9.6,9.6,0),(q*14.2,3.2,.4),4.4,3.9,K['ml'] if t in(2,4,5) else K['l'],k=1);s.ell((3.5,1.3,3.3),K['dk'],(q*14.7,2.2,.4),rz=q*34)
        if t>=2:
            for i in range(2+(t>=4)+(v%2)):s.ell((5.1-i*.35,2.0,4.9-i*.3),K['m'],(q*(10.8+i*1.35),11.6-i*2.5,.2),rz=-q*(24+i*9));s.tor(4.6-i*.33,.33,K['b'] if t>=3 else K['l2'],(q*(11.3+i*1.35),10.7-i*2.5,.2),rz=-q*(24+i*9))
        if t>=4 and v%2:[s.cone(.9,.1,4.4,K['m'],(q*(9.4+i*2.6),13.0-i*1.3,1),rz=-q*(8+i*22)) for i in range(2)]
        if v%4>=2:[s.ell((2.3,2.3,2.2),K['f'],(q*(8.2+4.2*sin(a)),13.0-1.5*abs(sin(a)),4.2*cos(a)),k=.8) for a in [i*.62 for i in range(10)]]
def ar(k,t,v=0):
    def f(s):
        c=s.mat(TC[t],'fur',2,.45,0,.95);g=s.mat(BRZ,spec=.95);d=s.mat('#0f0c0c');e=s.mat(GE[t],emis=.5,spec=1);l=s.mat(LEA,'fur',2.4,.8,0,.2);F=s.mat(FUR,'thatch',1.8,1.2);bn=s.mat(BONE,'logs',2,.8)
        if k in('armor','gloves','boots'):
            if k!='armor' and v>1:s.sub=TAN[v]
            with s.push((0,0 if k!='boots' else -10,0),ry=-14 if k=='armor' else 0):{'armor':torso2,'gloves':gloves2,'boots':boots2}[k](s,t,v if k=='armor' else v%2)
            return
        if k=='helm' and v:return ar2(s,k,t,v,g,d,e,l,F,bn)
        if k=='armor':c=s.mat(AC[t],'fur',2.4,.9,0,.6)
        mdl=(t-1+v*(2 if t%2 else 3))%5+1
        if k=='helm':
            with s.push((0,-2,0),ry=-24,sc=1.12):
                s.ell((12,13,13),c,(0,2,0));s.tor(12,1.4,g,(0,1.4,0));s.box((1.6,7,1.8),g,(0,-2.4,12.4),rd=.6);s.box((1.4,12,12.6),g,(0,4,0),rd=1.4);[s.ell((3.8,2.8,3),d,(x*4.8,-1.6,10.2)) for x in(-1,1)];[s.box((2,7,5),c,(x*10.4,-8,3),rd=1) for x in(-1,1)];s.ell(1.9,e,(0,7,12))
                if t>=2:[(s.limb((x*11,4,0),(x*19,6,1),3.4,2.6,bn),s.limb((x*19,6,1),(x*(20+t*.4),14+t*1.6,3),2.6,.4,bn)) for x in(-1,1)]
        if k=='armor':
            with s.push((0,-1,0),ry=-16,sc=1.05):
                s.cone(9.4,13,15,c,(0,-11,0),k=2);s.ell((14,9,9.6),c,(0,6,0),k=2);s.ell((6.4,3,5),d,(0,14,1));[s.ell((7,5.4,7),c,(x*15,10,0)) for x in(-1,1)];[s.ell((6.4,3,6.4),c,(x*16.4,5.6,0)) for x in(-1,1)];s.tor(10,1.6,l,(0,-13,0));s.box((1,11,1),g,(0,-1,11.4));s.box((8,.9,1),g,(0,6,11));s.ell(2.4,e,(0,6,12));[s.box((3.6,6,1.4),l,(x,-20,7-abs(x)*.3),rz=x*.8,rd=.5) for x in(-9,-3,3,9)]
                if t>=2:[s.ell((5,4,5),F,(13*sin(a),14,7*cos(a))) for a in np.arange(-1.5,1.6,.5)] if t==2 else [s.cone(1.8,.2,6+t,bn if t<5 else g,(x*16,13,0),rz=-x*24) for x in(-1,1)]
        if k=='gloves':
            for x,z,m in((-9.5,-2,-1),(8.5,5,1)):
                with s.push((x,2,z),rz=m*13,ry=-m*16):
                    cu=c if t>1 else l;s.fru(5.2,8.8,13,cu,(0,3,0));s.tor(8.7,1.1,g,(0,15.4,0));s.tor(5.6,1,g if t>2 else l,(0,2.6,0));s.ell((6,4.6,4.2),l,(0,-3.4,-.6),k=1)
                    for r in range(3):s.box((6.2-r*.35,1.7,1.4),c,(0,.2-r*3,3.6+.3*r),rd=1.1,rx=-14)
                    for q in range(4):
                        X=(q-1.5)*3.1
                        for r in range(3):s.box((1.35,1.9,1.5),c if r!=1 else l,(X,-9.4-r*3+abs(q-1.5)*.5,1.6-r*1.1),rd=.8,rx=14+r*10)
                        if t>=3:s.cone(1.1,.1,3.6,g,(X,-8,3.4),rx=64)
                    s.limb((m*5.6,-1.6,1),(m*8.4,-7.6,2.4),1.9,1.5,c);s.ell(1.5,e,(0,9.5,7.4))
        if k=='boots':
            with s.push(ry=-32):
                for x in(-7,7):s.cone(5.6,6,16,c if t>1 else l,(x,-9,0));s.ell((5.6,4.4,9.6),c if t>1 else l,(x,-12,4.4),k=2);s.box((5.6,1.4,9.4),d,(x,-16,4),rd=1);s.tor(6.4,1.5,F if t<3 else g,(x,9,0));s.tor(5.8,.9,g,(x,-3,0));s.ell(1.5,e,(x,3,5.8));t>=4 and s.cone(1.6,.2,7,g,(x,-13,12),rx=70)
        gm=g if t in(3,5) else c
        if k=='ring': # five different rings, not one ring in five colours
            with s.push(rx=30,rz=-18):
                if mdl==1:s.tor(12,2.8,c,(0,-2,0),rx=78);[s.ell(1,s.mat('#2a2624'),(12*sin(a),-2+12*cos(a)*.2,12*cos(a)),) for a in(0,.5,-.5)]
                elif mdl==2:[s.ell(2.3,c if i%2 else s.mat('#a8b0ba',spec=.9),(12*sin(i*.2094),-2+12*cos(i*.2094)*.24+1.3*sin(i*.9),12*cos(i*.2094)*.97)) for i in range(30)]
                elif mdl==3:s.tor(12,2.4,gm,(0,-3,0),rx=78);s.cry(5.6,5,5,e,(0,12,2),n=6);[s.cone(1.2,.5,5,gm,(5*sin(a),8,2+5*cos(a))) for a in(0,1.57,3.14,4.71)]
                elif mdl==4: # a wyrm biting its tail
                    m=s.mat('#4a5648','shingle',2.4,1,0,.8);[s.ell(1.9+1.1*sin(i/24*pi),m,(12*sin(i*.25),-2+12*cos(i*.25),2.4*sin(i*.5)),k=1.5) for i in range(25)];s.ell((3.4,2.6,4),m,(1,11,2));[s.ell(1,e,(x+1,12.6,5)) for x in(-1.5,1.5)];s.cry(3,3,3,e,(0,-14,2),n=6)
                else:s.tor(12,2.6,gm,(0,-3,0),rx=78);s.cry(4.6,8,4,e,(0,11,2),n=5);[s.cone(1.5,.2,8,gm,(7*sin(a),9,2+3*cos(a)),rz=-34*sin(a)) for a in(-1.4,-.7,.7,1.4)];[s.ell(1.7,e,(x*10.5,4,3)) for x in(-1,1)]
        if k=='amulet':
            ch=c if t<3 else g;[s.ell(1.1,ch if i%2 else s.mat('#3a3430'),(16*sin(a),11+12*cos(a),0)) for i,a in enumerate(np.arange(-2.5,2.6,.24))]
            if mdl==1:[s.cone(2.4-abs(x)*.1,.2,11-abs(x)*.6,s.mat(BONE,'fur',2,.6,0,.4),(x,-3-abs(x)*-.35,0),rx=180,rz=x*2) for x in(-7,0,7)]
            elif mdl==2:s.arc(9,2.2,2.5,1,c,(0,-8,0),rz=180);[s.ell(2.8,gm,(x,-13+13.6,0)) for x in(-6,6)];s.ell(2.2,e,(0,-17,1))
            elif mdl==3:s.cyl(8.4,1.2,gm,(0,-10,0),rx=90);[s.cone(1.5,.2,6,gm,(8*sin(a),-10+8*cos(a),0),rz=-math.degrees(a)) for a in np.arange(0,6.2,.785)];s.ell((4,4,2.6),e,(0,-10,1.4))
            elif mdl==4:s.box((6.4,9,1.8),s.mat('#5a5e6a','crack',6,.8),(0,-10,0),rd=1.6);r=s.mat('#b070e8',emis=.9);[s.limb(p,q,.8,.8,r) for p,q in(((0,-4,2),(0,-17,2)),((0,-5,2),(3.6,-9,2)),((0,-9,2),(3.6,-13,2)))];s.tor(8.4,1,gm,(0,-10,0),rx=90)
            else:s.tor(8.6,1.4,gm,(0,-10,0),rx=90);s.ell(4.4,s.mat('#4a8a50','leaf',3,1,.1,.6),(0,-10,0));[s.limb((0,-10,1),(8*sin(a),-10+8*cos(a),1),1,.6,g) for a in np.arange(.5,6.5,1.047)];[s.cry(1.8,3,3,e,(9.4*sin(a),-10+9.4*cos(a),1),n=4) for a in(0,1.57,3.14,4.71)]
    return fr_(f)
def ar2(s,k,t,v,g,d,e,l,F,bn):
    c=s.mat(AC[t],'fur',2.4,.9,0,.7);ml=s.mat(AC[t],'shingle',1.9,1,0,.5);lm=s.mat(AC[t],'fur',2,.6,0,.9)
    if k=='helm':
        with s.push((0,-2,0),ry=-24,sc=1.12):
            if v==1: # spectacle helm over mail
                s.fru(13,10.6,15,ml,(0,-16,0));s.ell((12,12.6,13),c,(0,3,0));s.tor(12,1.5,g,(0,1,0));s.box((1.5,12.8,13),g,(0,3,0),rd=1.2);s.cone(1.6,.2,6,g,(0,15,0))
                for x in(-1,1):s.ell((3.6,2.8,3),d,(x*4.7,-2.4,10.4));[s.limb((x*4.8+4.4*cos(a),-2.4+3.6*sin(a),12.6),(x*4.8+4.4*cos(a+.7),-2.4+3.6*sin(a+.7),12.6),1.1,1.1,lm) for a in np.arange(0,6.2,.7)]
                s.box((1.3,5,1.6),lm,(0,-4,13.4),rd=.5);s.ell(1.6,e,(0,8,11.6))
            elif v==2: # fur cap, iron straps
                s.ell((12.4,12,13),l,(0,2,0));[s.ell((4.4,3.6,4.2),F,(12*sin(a),-1.4,12*cos(a))) for a in np.arange(0,6.2,.52)];[s.arc(12.9,1.5,1.9,1,c,(0,2,0),ry=q) for q in(0,90)];s.ell((2.6,1.6,2.6),g,(0,14.6,0));[s.cone(3.2,1.6,13,l,(x*10.6,-3,2),rx=180) for x in(-1,1)];s.ell(1.7,e,(0,4,12.6))
            else: # a wolf wore it first
                f2=s.mat(['','#6a6258','#565c66','#7a5a38','#4a4658','#8a7038'][t],'thatch',2.2,1.3);s.ell((12,11.6,13),f2,(0,2.4,-1));s.cone(7.4,3.4,15,f2,(0,4.6,5),rx=84,k=3);s.ell((2.4,1.8,2),d,(0,6.4,20));[s.cone(3.8,.5,9,f2,(x*6.4,11,-2),rz=-x*14) for x in(-1,1)];[s.ell((1.6,1.1,1.2),e,(x*4,8.6,10.4)) for x in(-1,1)];[s.cone(1,.1,4.4,bn,(x,.6,16-abs(x)*.6),rx=180) for x in(-4,-2,2,4)];s.ell((8,5,6),d,(0,-3,7));s.fru(12.6,11,13,f2,(0,-14,-2))
    if k=='armor':
        with s.push((0,-1,0),ry=-16,sc=1.05):
            if v==1: # hauberk
                s.fru(14,10.4,28,ml,(0,-21,0));s.ell((13.4,8,9.4),ml,(0,8,0),k=2);[s.limb((x*12,10,0),(x*21,-4,2),6,5,ml) for x in(-1,1)];s.ell((6,3,5),d,(0,14.6,1));s.tor(11.6,1.7,l,(0,-6,0));s.box((2.4,2.4,1.2),g,(0,-6,11.4),rd=.5);s.tor(13.8,1,g,(0,-21,0));s.ell(2,e,(0,5,10.8))
            elif v==2: # lamellar
                s.fru(12,10.6,24,l,(0,-17,0));s.ell((13,7.4,9),l,(0,8,0),k=2)
                for r in range(6):[s.box((1.8,2.5,.8),lm if (i+r)%5 else g,((i-3)*3.3,8-r*4.6,10.4-abs(i-3)*.9+(.3 if r%2 else 0)),rd=.5,ry=(i-3)*8) for i in range(7)]
                for x in(-1,1):[s.box((5.4,1.7,6),lm,(x*(14.4+r*1.6),12-r*4,0),rd=1,rz=-x*(16+r*8)) for r in range(3)]
                s.ell((5.8,3,5),d,(0,14,1));s.tor(11.2,1.6,l,(0,-11,0));s.ell(2.2,e,(0,-11,11.4))
            else: # brigandine and fur
                s.cone(10.4,12.6,20,l,(0,-14,0),k=2);s.ell((13,8,9.4),l,(0,7,0),k=2);[s.ell(.9,lm,(x*3.6,y-abs(x)*.2,11.2-abs(x)*.7)) for x in(-2,-1,0,1,2) for y in(-9,-4.6,-.2,4)];[s.ell((5.4,4.6,5.4),F,(14*sin(a),13,8*cos(a))) for a in np.arange(-2.9,2.9,.45)];s.ell((5.4,3,4.4),d,(0,14.6,1));s.limb((-9,9,8),(9,-8,9),1.5,1.5,s.mat('#2e2018','fur',2,.8));s.tor(11,1.6,s.mat('#2e2018','fur',2,.8),(0,-11,0));s.box((2.6,2.4,1.2),g,(0,-11,11.2),rd=.5);[s.box((2.4,5,1),l,(x,-19,8-abs(x)*.2),rd=.4) for x in(-9,-3,3,9)];s.ell(1.9,e,(0,1,11.6))
    if k=='gloves':
        for x,z,m in((-9.5,-2,-1),(8.5,5,1)):
            with s.push((x,2,z),rz=m*13,ry=-m*16):
                s.fru(5,7.6,13,l,(0,2,0));[s.ell((3,2.4,2.6),F,(7.2*sin(a),15,7.2*cos(a))) for a in np.arange(0,6.2,.62)];[s.tor(5.9+q*.5,.7,c,(0,5+q*4,0)) for q in range(2)];s.ell((6,5.2,4.4),l,(0,-3.4,0),k=1);[s.cone(1.8,1.3,7,l,((q-1.5)*3,-7.4+abs(q-1.5)*.5,.6),rx=172) for q in range(4)];[s.ell(1.0,lm,((q-1.5)*3,-5,4)) for q in range(4)];s.limb((m*5.4,-2,1),(m*8,-8,2.4),1.8,1.4,l);s.ell(1.4,e,(0,-1,4.4))
    if k=='boots':
        with s.push(ry=-32):
            for x in(-7,7):s.cone(5.2,6.2,16,l,(x,-9,0));s.ell((5.4,4.2,9.4),l,(x,-12,4.4),k=2);s.box((5.4,1.3,9.2),d,(x,-16,4),rd=1);[s.ell((3.2,2.8,3),F,(x+6*sin(a),7+(.8 if i%2 else 0),6*cos(a))) for i,a in enumerate(np.arange(0,6.2,.7))];[s.tor(5.8,.7,s.mat('#2c2018'),(x,y,0),rx=q) for y,q in((-6,14),(-1.6,-14),(2.6,14))];s.ell((4.6,2.4,4),c,(x,-12.4,10.6))
def gold(s): # three stacks and a few that rolled away
    R=random.Random(2);g=[s.mat(c,'fur',1.6,.5,0,.9) for c in('#c08a26','#d6a238','#a87420')];rim=s.mat('#6a4412')
    for x,z,n in((-10,-3,7),(3,-7,10),(12,3,5)):
        for i in range(n):dx,dz=R.uniform(-.8,.8),R.uniform(-.8,.8);s.cyl(6.6,.95,g[i%3],(x+dx,-13+i*2.5,z+dz),rd=.35);s.cyl(6.2,.3,rim,(x+dx,-11.9+i*2.5,z+dz))
        s.tor(4,.45,rim,(x+dx,-13+(n-1)*2.5+1.0,z+dz))
    for x,z,a in((-3,9,18),(-16,8,-14),(16,12,10)):s.cyl(6,.9,g[1],(x,-13,z),rx=a,rz=a*.6,rd=.3);s.tor(3.6,.4,rim,(x,-12,z),rx=a,rz=a*.6)
def goldpile(s):
    R=random.Random(4);g=[s.mat(c,'fur',1.4,.8,0,.5) for c in('#8a5c14','#a87420','#6a4210')]
    for i in range(22):a=R.uniform(0,6.28);r=R.uniform(0,9)*(1-i/40);s.cyl(2.3,.5,g[i%3],(r*sin(a),.5+i*.16,r*cos(a)*.8),rx=R.uniform(-28,28),rz=R.uniform(-28,28))
def sac(s):s.ell((14,12,11),s.mat('#5a4630','fur',2.6,1),(0,-6,0));s.cone(5,8,7,s.mat('#5a4630','fur',2.6,1),(0,6,0));s.tor(5.4,1.3,s.mat(BRZ,spec=.7),(0,6,0))
def scroll(s):p=s.mat('#a89468','fur',4,.8);s.box((11,14,1),p);[s.cyl(2.6,13,s.mat('#8a7450','fur',3,.8),(0,y,0),rz=90) for y in(-15,15)];s.cyl(4,1,s.mat('#7a1a16',spec=.6),(3,-7,1.4),rx=90);[s.box((7,.6,1.3),s.mat('#3a2c1c'),(0,y,0)) for y in(9,5,1)]
def tree(s):m=s.mat('#8a7450','thatch',2,1);s.cone(3.4,2.4,14,m,(0,-17,0));R=random.Random(3);[s.limb((0,-5,0),(16*sin(a),-3+16*cos(a),0),1.8,.8,m) for a in(-1.4,-.7,0,.7,1.4)];[s.ell(3.2,s.mat('#d08030',emis=.6,spec=1),(16*sin(a),-3+16*cos(a),1)) for a in(-1.4,-.7,0,.7,1.4)]
def helmet(s):human(s,dict(HERO['sword'],w=None),'idle',0)
def mapi(s):s.box((16,12,1),s.mat('#a08a5c','fur',5,.9),rz=-6);[s.limb(a,b,.9,.9,s.mat('#7a1a16')) for a,b in(((-11,-5,2),(-4,3,2)),((-4,3,2),(3,-2,2)),((3,-2,2),(9,5,2)))];s.cry(2.4,3,3,s.mat('#d03020',emis=.4),(10,6,3),n=4)
def flagi(s):s.push((-8,-24,0),sc=.58);import_env().flag(s);s.pop()
def import_env():import env;return env
def dice(s):b=s.mat(BONE,'fur',3,.5,0,.4);s.box((8,8,8),b,(-7,-4,0),rd=1.6,ry=30,rx=20);s.box((7,7,7),b,(9,-7,4),rd=1.6,ry=-20,rx=20);[s.ell(1.4,s.mat('#1a1010'),p) for p in((-8,5,7),(-4,2,11),(-12,-6,8),(9,-5,12),(6,2,9),(12,2,9))]
def boot(s):s.limb((-14,-10,0),(14,12,0),2,2,s.mat('#7a8088',spec=.8));s.cry(5,14,3,s.mat('#c8d0d8',spec=.9,emis=.2),(8,6,2),rz=-52,n=4)
IC=dict(gold=gold,bag=sac,quest=scroll,tree=tree,hero=lambda s:(s.push((0,-34,0),sc=1.1),helmet(s),s.pop()),map=mapi,party=flagi,dice=dice,dash=boot)
def ichor(c,sig): # a drop of a god, held in three claws, with his sign alight inside it
    def f(s):
        with s.push((0,-1,0),ry=-14,rx=-4):
            gl=s.mat(c,'none',5,.7,.16,1);cr=s.mat('#ffffff',emis=.98);g=s.mat(BRZ,'fur',2,.7,0,1)
            s.ell((9.4,9.6,7.6),gl,(0,-3,0),k=2);s.cone(8.2,.3,17,gl,(0,0,0),k=3)
            [s.limb((*a,7.4),(*b,7.4),.95,.8,cr) for a,b in sig]
            for a in(-1.05,1.05,3.14):s.limb((11*sin(a),-8+4*cos(a)*0-3,8*cos(a)),(8.4*sin(a),-13.4,6*cos(a)),1.3,1.7,g);s.limb((11*sin(a),-11,8*cos(a)),(10.6*sin(a),-1,7.4*cos(a)),1.2,.25,g)
            s.tor(6.0,1.5,g,(0,-14,0))
    return f
CUR=[ichor(c,sig) for c,sig in(
 ('#8494b8',(((0,4),(0,-8)),((0,4),(-4,-.5)),((0,4),(4,-.5)))),
 ('#e04404',(((0,5),(-3.4,-3)),((-3.4,-3),(0,-8)),((0,5),(3.4,-3)),((3.4,-3),(0,-8)),((0,-1),(0,-6)))),
 ('#2ca8e0',(((0,4),(0,-9)),((-4.6,-5.4),(4.6,.6)),((-4.6,.6),(4.6,-5.4)))),
 ('#1c48d8',(((-4.4,1.6),(4.4,1.6)),((-4.4,-.8),(4.4,-.8)),((-4.4,1.6),(-4.4,-.8)),((4.4,1.6),(4.4,-.8)),((0,-.8),(0,-9)))),
 ('#6c14cc',(((-3,0),(-1.6,-1.4)),((-1.6,0),(-3,-1.4)),((1.6,0),(3,-1.4)),((3,0),(1.6,-1.4)),((-2.4,-5.4),(2.4,-5.4)),((-1,-5.4),(-1,-8)),((1,-5.4),(1,-8)))),
 ('#449c04',(((3.6,2),(-2,3)),((-2,3),(-4,-1)),((-4,-1),(1,-3)),((1,-3),(3.8,-6)),((3.8,-6),(-1,-8.6)),((-1,-8.6),(-3.4,-7.4)))),
 ('#d08c00',(((-5,-2.6),(0,1)),((0,1),(5,-2.6)),((5,-2.6),(0,-6.2)),((0,-6.2),(-5,-2.6)),((0,-2),(0,-3.2)))),
 ('#b00808',(((-4.6,3),(-2.8,-8)),((-2.8,-8),(-.8,1.4)),((.8,1.4),(2.8,-8)),((2.8,-8),(4.6,3)))),
 ('#049884',(((-3.4,3),(3.4,3)),((3.4,3),(-3.4,-2)),((-3.4,-2),(3.4,-3)),((3.4,-3),(-3.4,-8)),((-3.4,-8),(3.4,-8)))),
 ('#dc3468',(((0,-8.4),(-4.6,-1)),((-4.6,-1),(-2.2,2.4)),((-2.2,2.4),(0,-.4)),((0,-.4),(2.2,2.4)),((2.2,2.4),(4.6,-1)),((4.6,-1),(0,-8.4)))),
 ('#0858a4',(((-5,1),(-2,3)),((-2,3),(1,1)),((1,1),(5,3)),((-5,-3),(-2,-1)),((-2,-1),(1,-3)),((1,-3),(5,-1)),((-5,-7),(-2,-5)),((-2,-5),(1,-7)),((1,-7),(5,-5)))),
 ('#dcb858',(((-1.6,-1.4),(1.6,-1.4)),((-1.6,-3.6),(1.6,-3.6)),((0,1.6),(0,4.4)),((0,-6.6),(0,-9.2)),((-3.6,-2.5),(-6,-2.5)),((3.6,-2.5),(6,-2.5)),((-2.8,.4),(-4.4,2)),((2.8,.4),(4.4,2)),((-2.8,-5.4),(-4.4,-7)),((2.8,-5.4),(4.4,-7)))))]
if __name__=='__main__':
    a=[wp(w,t) for w in('sword','axe','staff','wand','dagger','claw','bow','xbow') for t in(1,3,5)]+[ar(k,t) for k in('helm','armor','gloves','boots','ring','amulet') for t in(1,3,5)]+[fr_(f) for f in IC.values()]+[f().img(60,60,30,30,1.35,2,math.radians(18)) for f in relics.RELICS]
    sheet(a,18,'/tmp/i.png',1,(26,22,20,255))

CELL=44
def fit(f,cw,ch,p=14,gain=1.2): # stands upright in its own box of the bag, as large as the box allows
    W,H=cw*CELL-8,ch*CELL-8
    def shot(sc,w,h,ax,ay):
        s=Sc();f(s);return s.img(w,h,ax,ay,sc,2,math.radians(p))
    im=shot(1.5,300,300,150,150)[...,3]>40;ys=np.where(im.any(1))[0];xs=np.where(im.any(0))[0];x0,x1,y0,y1=xs[0],xs[-1]+1,ys[0],ys[-1]+1
    sc=1.5*min(W/(x1-x0),H/(y1-y0));k=sc/1.5;ax=cw*CELL/2-((x0+x1)/2-150)*k;ay=ch*CELL/2-((y0+y1)/2-150)*k
    return grade(shot(sc,cw*CELL,ch*CELL,ax,ay),gain=gain)
