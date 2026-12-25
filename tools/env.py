import math
from gore import *
from builds import roof,timber,win,door,chim,plinth,barrel,crate,banner
import builds
from math import radians as rr
E2=22.63
def bark(s,c='#4a3c30'):return s.mat(c,'thatch',2.2,1.2)
def branch(s,m,a,d,L,r,n,R,leaf=None):
    b=tuple(a[i]+d[i]*L for i in range(3));s.limb(a,b,r,r*.66,m)
    if n==0:
        if leaf:leaf(b)
        return
    for k in range(2 if n<3 else 3):
        e=[d[i]+R.uniform(-.62,.62) for i in range(3)];e[1]=max(e[1],-.05)+.12;q=math.sqrt(sum(x*x for x in e));branch(s,m,b,[x/q for x in e],L*R.uniform(.62,.82),r*.64,n-1,R,leaf)
def dead(seed,c='#4a3c30'):
    def f(s):
        R=random.Random(seed);m=bark(s,c);s.cone(5.2,3.6,10,m);[s.limb((0,3,0),(12*sin(a),.4,12*cos(a)),2.6,.8,m) for a in(.4,2.3,4.4)];branch(s,m,(0,8,0),(R.uniform(-.2,.2),1,R.uniform(-.2,.2)),19,3.6,4,R)
    return f
def leafy(seed,cs,c='#4a3a2a',dens=9,H=20):
    def f(s):
        R=random.Random(seed);m=bark(s,c);s.cone(5.8,4,12,m);[s.limb((0,3,0),(13*sin(a),.4,13*cos(a)),2.8,.8,m) for a in(1,3.2,5.1)];M=[s.mat(q,'leaf',1.4,1.2) for q in cs]
        def tip(b):
            if R.random()<.20:return
            for i in range(dens):
                p=(b[0]+R.gauss(0,5.4),b[1]+R.gauss(1,3.6),b[2]+R.gauss(0,5.4));s.ell((R.uniform(1.7,3.4),R.uniform(.5,1.1),R.uniform(1.3,2.6)),R.choice(M),p,rx=R.uniform(-50,50),rz=R.uniform(-50,50),ry=R.uniform(0,180))
        branch(s,m,(0,9,0),(R.uniform(-.14,.14),1,R.uniform(-.1,.1)),H,3.8,3,R,tip)
        for i in range(26):a=R.random()*6.28;r=R.uniform(6,24);s.ell((1.8,.35,1.3),R.choice(M),(r*sin(a),.3,r*cos(a)),ry=R.uniform(0,180))
    return f
def trunk(seed,c='#33291f',moss='#38441f',sn=0): # it fell a long time ago
    def f(s):
        R=random.Random(seed);m=bark(s,c);w=s.mat('#6a5238','logs',1.4,.8);L=R.uniform(27,33);s.limb((-L,5,0),(L*.8,3.6,R.uniform(-3,3)),5.6,3.4,m);s.cyl(4.6,.8,w,(-L-.6,5,0),rz=90);M=s.mat('#c4d0dc' if sn else moss,'leaf',2.2,.8)
        for i in range(5):x=R.uniform(-L*.5,L*.8);a=R.uniform(-1.1,1.1);s.limb((x,6,0),(x+R.uniform(2,9),R.uniform(12,21),14*sin(a)),1.7,.4,m)
        for i in range(4):a=-1.4+i*.9;s.limb((-L+1,5,0),(-L-R.uniform(5,10),5+9*sin(a),9*cos(a)),1.9,.5,m)
        for i in range(9):x=R.uniform(-L*.9,L*.7);s.ell((R.uniform(3,6),1.3,R.uniform(2.4,3.8)),M,(x,9.4-abs(x)*.03,R.uniform(-1.6,1.6)),k=1)
    return f
def stump(seed,c='#33291f'):
    def f(s):
        R=random.Random(seed);m=bark(s,c);w=s.mat('#7a5e40','logs',1.2,.9);s.cone(7.4,5.4,11,m);s.cyl(5,.7,w,(0,11,0),rx=8);[s.limb((0,3,0),(14*sin(a),.3,14*cos(a)),3,.7,m) for a in(.2,1.5,2.9,4.2,5.4)];[s.cry(1.2,R.uniform(4,8),.9,w,(4.4*sin(a),11,4.4*cos(a)),n=4) for a in(.9,1.3,1.7)];M=s.mat('#3c4a22','leaf',2,.9);[s.ell((3.4,1.2,2.6),M,(6*sin(a),R.uniform(2,6),6*cos(a)),k=1) for a in(2.4,3.6,5.1)]
    return f
def bramble(seed,c='#2c221c',leaf=('#2e3a1c','#3a4420','#22301a'),n=26,berry=None):
    def f(s):
        R=random.Random(seed);m=s.mat(c,'logs',1.4);M=[s.mat(q,'leaf',1.3,1.1) for q in leaf]
        for i in range(n):
            a=R.random()*6.283;r=R.uniform(8,19);h=R.uniform(7,17);p=(r*.45*sin(a),h,r*.45*cos(a));q=(r*sin(a+.3),R.uniform(1,7),r*cos(a+.3));s.limb((R.uniform(-3,3),0,R.uniform(-3,3)),p,.9,.6,m);s.limb(p,q,.6,.25,m)
            for j in range(4 if leaf else 0):t=R.random();z=lerp(p,q,t);s.ell((R.uniform(1.6,2.8),.6,R.uniform(1.2,2)),R.choice(M),z,rx=R.uniform(-60,60),ry=R.uniform(0,180))
            if berry and R.random()<.5:s.ell(1.1,s.mat(berry,spec=.8),lerp(p,q,.6))
    return f
def fern(seed,cs=('#34481e','#46582a','#5a5a28'),n=13,L=20):
    def f(s):
        R=random.Random(seed);M=[s.mat(q,'leaf',1.2,1) for q in cs]
        for i in range(n):
            a=i*6.283/n+R.uniform(-.2,.2);l=L*R.uniform(.7,1.1);h=R.uniform(7,12);P=[(l*t*sin(a),h*sin(min(1,t*1.25)*2.6)+1,l*t*cos(a)) for t in(0,.25,.5,.75,1)];m=R.choice(M)
            for p,q in zip(P,P[1:]):s.limb(p,q,.6,.45,m)
            for t in(1,2,3,4):p=P[t];w=3.8*(1-t*.17);[s.limb(p,(p[0]+w*sin(a+k*1.2),p[1]-.6,p[2]+w*cos(a+k*1.2)),.75,.25,m) for k in(-1,1)]
    return f
def fir(seed,c='#2c3e2c',sn=0,H=96):
    def f(s):
        R=random.Random(seed);m=bark(s);s.cone(3.4,1,H,m);G=s.mat(c,'thatch',1.5,1.5);N=s.mat('#b8c4d0','leaf',2.4,.5);n=12
        for i in range(n):
            t=i/n;y=14+t*(H-14);r=(1-t)**.85*25+3;k=int(9-t*4)
            for j in range(k):
                a=j*6.283/k+i*.8+R.uniform(-.2,.2);q=r*R.uniform(.8,1.1);e=(q*sin(a),y-q*.34,q*cos(a));s.limb((0,y+2,0),e,2.9*(1-t*.6),1,G)
                if sn:s.limb((e[0]*.25,y+3-q*.05,e[2]*.25),(e[0]*.92,e[1]+2,e[2]*.92),1.9*(1-t*.5),.8,N)
    return f
def boulder(seed,c='#5c574e',moss=None,n=6,sc=1):
    def f(s): # split stone: slabs of one bed, leaning together
        R=random.Random(seed);m=s.mat(c,'rock',5.5,1.05);m2=s.mat(c,'rock',3.6,1.2);tilt=R.uniform(-17,17)
        for i in range(n):w=R.uniform(6,13)*sc;s.box((w,w*R.uniform(.34,.72),w*R.uniform(.6,.95)),m2 if i%2 else m,(R.uniform(-9,9)*sc,w*.32+i*.7*sc,R.uniform(-7,7)*sc),rd=R.uniform(.9,1.9)*sc,ry=R.uniform(-34,34)+(90 if i%3==0 else 0),rz=tilt+R.uniform(-15,15),rx=R.uniform(-19,19))
        for i in range(5):w=R.uniform(1.6,3.4)*sc;a=R.uniform(0,6.28);s.box((w,w*.6,w*.8),m2,(17*sc*sin(a),w*.4,14*sc*cos(a)),rd=w*.45,ry=R.uniform(0,90),rz=R.uniform(-30,30))
        if moss:s.ell((12*sc,3,9*sc),s.mat(moss,'leaf',2.4,1),(-1,11*sc,0))
    return f
def rune(s,c='#5a564e',g='#58c8ff',v=0): # four stones, four carvers
    m=s.mat(c,'rock',5,.9);e=s.mat(g,emis=.95);T=4.7
    if v==0:s.box((9,27,4.4),m,(0,24,0),rd=2.6,rz=3);s.box((7,6,3.8),m,(1,50,0),rd=2.4,rz=16);L=(((0,42),(0,26)),((0,41),(4,36)),((0,35),(4,30)),((-3,20),(3,14)),((3,20),(-3,14)),((0,10),(0,4)))
    elif v==1:s.box((11,20,4.8),m,(0,18,0),rd=3.4,rz=-5);s.ell((9.4,9,4.4),m,(-1.6,38,0),k=2);L=(((-4,34),(-4,20)),((-4,34),(3,28)),((-4,27),(3,21)),((3,36),(3,20)),((-3,14),(0,9)),((0,9),(3,14)))
    elif v==2:s.box((7,31,4),m,(0,28,0),rd=2,rz=7);s.box((6,3,4.6),m,(9,3,6),rd=1.6,ry=24,rz=12);L=(((-2,52),(-2,38)),((-2,50),(2,46)),((2,46),(-2,42)),((-1,33),(3,33)),((1,36),(1,24)),((0,18),(0,6)),((0,17),(4,13)),((0,17),(-4,13)))
    else:s.box((10,15,4.6),m,(0,13,0),rd=2.4,rz=2);s.box((8,8,4.2),m,(15,7,3),rd=2.6,rz=74,ry=14);L=(((-3,24),(-3,10)),((3,24),(3,10)),((-3,19),(3,15)),((13,9),(18,6)))
    R=random.Random(v);[s.ell((R.uniform(2,4),1.6,R.uniform(2,3.4)),m,(R.uniform(-12,12),.8,R.uniform(3,9))) for _ in range(4)]
    for a,b in L:s.limb((a[0],a[1],T),(b[0],b[1],T),.55,.55,e)
def grave(seed):
    def f(s):
        R=random.Random(seed);m=s.mat('#59564e','fur',3,1);s.ell((8,3,14),s.mat('#3a2e20','fur',2.4,1.2),(0,0,10))
        if seed%2:s.box((6,10,1.8),m,(0,9,0),rz=R.uniform(-9,9),rx=-6,rd=.6);s.cyl(6,1.8,m,(0,18.6,-1.6),rx=84,rz=0)
        else:s.box((1.5,14,1.5),m,(0,12,0),rz=6);s.box((7,1.5,1.4),m,(-1,19,0),rz=6)
    return f
def skulls(seed=1):
    def f(s):
        R=random.Random(seed);b=s.mat(BONE,'fur',2,.9);b2=s.mat('#8a7c62','fur',2,1);n=[3,6,4][seed%3]
        for i in range(n):
            a=R.random()*6.28;r=R.uniform(0,9);x,z=r*sin(a),r*cos(a);y=3+(3.6 if i>n-2 and n>3 else 0)
            with s.push((x,y,z),ry=R.uniform(-60,60),rx=R.uniform(-30,20),rz=R.uniform(-30,30)):s.ell((3.4,3.5,4),b if i%2 else b2);s.box((2.2,1.5,1.8),b,(0,-3,2),rd=.6);[s.ell((1,1.1,.9),s.mat('#120d0c'),(q,.2,3.5)) for q in(-1.4,1.4)]
        for i in range(7):a=R.random()*6.28;x,z=R.uniform(-13,13),R.uniform(-9,9);s.limb((x,1,z),(x+8*sin(a),1.2,z+8*cos(a)),1,.8,b if i%2 else b2);s.ell(1.4,b,(x,1.2,z))
        for i in range(3):s.arc(5,.7,1.2,.3,b2,(R.uniform(-9,9),0,R.uniform(-6,6)),ry=R.uniform(0,180))
    return f
def palis(seed): # one grid square of wall, post against post, so a run of them has no gaps
    def f(s):
        R=random.Random(seed);n=9;st=2*22.63/n
        for i in range(n):h=R.uniform(45,57);x=-22.63+st*(i+.5);w=s.mat(['#54402c','#46341f','#5e4830','#3e2f20'][R.randrange(4)],'thatch',2.2,1.3);s.cyl(2.85,h/2,w,(x,h/2,R.uniform(-.9,.9)),rz=R.uniform(-1.4,1.4));s.cone(2.8,.25,8.5,w,(x,h-1,0))
        rp=s.mat('#7a6a48','logs',1,1);[s.box((22.8,1.7,1.1),s.mat('#3e2e1e','planks',3,1),(0,y,3.5),rd=.5) for y in(15,37)];[s.tor(3.1,.7,rp,(-22.63+st*(i+.5),y,.2)) for i in range(0,n,2) for y in(15,37)]
    return f
def rack(s):
    w=bark(s,'#54402c');[s.limb((x,0,z),(x*.9,30,0),1.3,1.1,w) for x in(-15,15) for z in(-7,7)];s.limb((-16,30,0),(16,30,0),1.2,1.2,w);s.limb((-15,14,3),(15,14,3),1,1,w)
    for i,q in enumerate(('sword','axe','sword','axe')):
        with s.push((-11+i*7.4,4 if i%2 else 2,5),rx=-13):s.push(sc=.82);weapon(s,q);s.pop()
def hides(s):
    w=bark(s,'#54402c')
    for k,x in enumerate((-15,15)):
        [s.limb((x+q,0,0),(x+q,36,0),1.3,1,w) for q in(-12,12)];s.limb((x-13,34,0),(x+13,34,0),1.1,1.1,w);h=s.mat(['#6a4a30','#7c6248'][k],'fur',3,1.3);s.box((8.4,11,.7),h,(x,20,.4),rd=.5);[s.box((2.4,3.4,.6),h,(x+a,20+b,.4),rz=c) for a,b,c in((-9,12,40),(9,12,-40),(-8,-12,-30),(8,-12,30))]
def logs(s):
    R=random.Random(2)
    for i in range(10):r=0 if i<4 else 1 if i<7 else 2 if i<9 else 3;x=[-12,-4,4,12,-8,0,8,-4,4,0][i];s.cyl(4,16+R.uniform(-2,2),s.mat('#5a4430','thatch',2.2,1.2),(x,4+r*7,0),rx=90);s.cyl(3.2,16.6,s.mat('#a8855a','thatch',1.2,.9),(x,4+r*7,0),rx=90)
    s.push((17,10,14),rz=-24,rx=10);weapon(s,'axe');s.pop()
def cauldron(s):
    m=s.mat('#2c2a2c','fur',2.4,.8,0,.6);w=bark(s);[s.limb((17*sin(a),0,17*cos(a)),(0,40,0),1.3,1,w) for a in(.5,2.6,4.7)];s.cyl(.4,8,m,(0,31,0));s.ell((10,9,10),m,(0,14,0));s.tor(9,1.4,m,(0,20,0));s.cyl(8,1,s.mat('#6a7a30',emis=.25),(0,20,0));[s.cone(2.2,.2,h,s.mat('#ff8a28',emis=.95),(x,0,z)) for x,z,h in((-4,2,9),(3,3,11),(0,-3,8))];[s.ell((3,2,3),s.mat('#4a4640'),(11*sin(a),1,11*cos(a))) for a in np.arange(0,6.2,.9)]
def table(s):
    w=s.mat('#5e4630','planks',4,1);s.box((20,1.4,8),w,(0,13,0));[s.box((1.3,6.4,6.4),w,(x,6.4,0)) for x in(-15,15)];[s.box((18,1,2.6),w,(0,6.6,z)) for z in(-15,15)];[s.box((1.2,3,2.2),w,(x,3,z)) for x in(-13,13) for z in(-15,15)];c=s.mat('#8a7050','logs',2,.8);[(s.cyl(1.9,2.6,c,(x,16.8,z)),s.cyl(1.4,2.7,s.mat('#c89040'),(x,17,z))) for x,z in((-13,2),(3,-4),(13,3))];s.ell((5,3,3.4),s.mat('#7a4a28','fur',2,1,0,.5),(-4,16.6,0));s.limb((0,16.6,0),(5,17,1),1,.8,s.mat(BONE))
def hay(s):[s.box((11,6.4,7),s.mat('#8a7038','thatch',1.6,1.6),p,rd=1.4,ry=r) for p,r in(((-8,6.4,0),6),((13,6.4,3),-14),((2,18.6,1),24))];[s.limb((x,.6,z),(x+7,1.2,z+3),.5,.3,s.mat('#a08848')) for x,z in((-20,8),(-6,13),(8,14),(20,9))]
def totem(s):
    w=s.mat('#4e3826','thatch',2.4,1.2);s.cyl(4.6,34,w,(0,34,0));e=s.mat('#ffb040',emis=.8);g=s.mat('#8a2a1c','fur',2,1)
    for y,r in((22,1),(44,1.05)):s.ell((8*r,8,7),w,(0,y,2),k=2);[s.ell((1.7,1.4,1.2),e,(x,y+2,8.4)) for x in(-3.4,3.4)];s.box((5,1.2,1.6),s.mat('#120c0a'),(0,y-3.6,8));[s.cone(.8,.1,3,s.mat(BONE),(x,y-2.6,9),rx=180) for x in(-3.4,-1.1,1.1,3.4)];s.box((9,1.2,1),g,(0,y+8,5))
    s.cone(5,3,14,w,(0,64,0),rx=52,k=2);s.cone(3,1.4,9,w,(0,70,12),rx=100);[s.ell(1.1,e,(x,73,12)) for x in(-3,3)];[s.cone(1.8,.2,12,w,(x*3,72,4),rx=-50,rz=-x*30) for x in(-1,1)];[s.limb((x*5,58,0),(x*15,62,-2),2,1,w) for x in(-1,1)]
def boxes(s):
    w=s.mat('#6a4e32','planks',3.4,1.1);d=s.mat('#3e2c1c','planks',3)
    for x,y,z,r,ry in((-9,0,0,8,8),(9,0,2,7,-14),(-3,16,0,6.4,24)):
        with s.push((x,y+r,z),ry=ry):s.box((r,r,r),w);[s.box((r+.4,1,r+.4),d,(0,q*(r-1),0)) for q in(-1,1)];[s.box((1,r,1),d,(a*(r-.4),0,b*(r-.4))) for a in(-1,1) for b in(-1,1)]
    s.ell((6,7,5.4),s.mat('#7a6848','fur',3,1),(20,6,8));s.cone(2,3,4,s.mat('#7a6848','fur',3,1),(20,12,8))
def spike(s):
    w=bark(s,'#54402c');s.cone(1.6,.5,46,w,rz=4);b=s.mat(BONE,'fur',2,.7);s.ell((3.6,4,4),b,(-2,42,0));[s.ell((1,1.1,.8),s.mat('#120d0c'),(x-2,42,3.6)) for x in(-1.4,1.4)];s.cone(1.2,.4,30,w,(7,0,2),rz=-12);s.ell((3.6,4,4),b,(13,30,2));s.box((5,.7,.7),w,(-1,32,0));s.box((4,7,.3),s.mat('#5a1c18','thatch',2,1),(-1,25,.4))
def fence(s):
    w=bark(s,'#54402c');[s.cone(1.8,.4,26+i*5%7,w,(x,0,0),rz=(i*7%9)-4) for i,x in enumerate((-20,-12,-4,4,12,20))];[s.limb((-22,y,1.6),(22,y+2,1.6),1.1,1,w) for y in(8,17)]
def brazier(s):
    m=s.mat('#2e2a2a',spec=.6);[s.limb((9*sin(a),0,9*cos(a)),(3*sin(a),18,3*cos(a)),1.2,1,m) for a in(0,2.09,4.19)];s.fru(4,8,6,m,(0,18,0),n=10);s.tor(8,1,m,(0,24,0));s.cyl(6.6,1,s.mat('#ff7a20',emis=.9),(0,24,0));[s.cone(2.4,.3,h,s.mat(c,emis=.95),(x,23,z)) for x,z,h,c in((0,0,15,'#ffb040'),(-3,1,10,'#ff7a20'),(3,1,11,'#ff8a28'),(0,3,9,'#ffe080'))]
def campfire(s):
    m=s.mat('#4a4640','fur',3,1);[s.ell((4,3,3.4),m,(13*sin(a),2,13*cos(a))) for a in np.arange(0,6.2,.7)];w=bark(s,'#3a2a1e');[s.limb((10*sin(a),1,10*cos(a)),(-3*sin(a),12,-3*cos(a)),2.2,1.8,w) for a in(0,1.2,2.5,3.8,5)];[s.cone(3.6,.3,h,s.mat(c,emis=.95),(x,4,z)) for x,z,h,c in((0,0,30,'#ffa030'),(-4,1,19,'#ff6a18'),(4,1,22,'#ff7a20'),(0,4,18,'#ffe080'))]
def stash(s):
    w=s.mat('#4e3420','planks',3.4,.9);m=s.mat('#5c5a58','fur',2,.7,0,.7);s.box((17,8,10.5),w,(0,8,0));s.cyl(10.5,17,w,(0,15.6,0),rz=90);[(s.box((1.5,8.4,11),m,(x,8,0)),s.cyl(11,1.5,m,(x,15.6,0),rz=90)) for x in(-13,0,13)];s.box((17.4,1,11),m,(0,15.6,0));s.box((3,4,1.4),s.mat(BRZ,spec=.8),(0,15,11),rd=.6);s.ell(1.1,s.mat('#0e0c0c'),(0,15,12.4))
def chest(s,o=0):
    w=s.mat('#5a3c24','planks',2.8,.9);m=s.mat('#6a5a3a','fur',2,.5,0,.8);s.box((10,5,6.6),w,(0,5,0));[s.box((1,5.3,7),m,(x,5,0)) for x in(-8,8)]
    if o:
        s.box((8.6,.8,5.2),s.mat('#0e0a08'),(0,10,0))
        with s.push((0,10,-6.6),rx=-76):s.cyl(6.6,10,w,(0,0,6),rz=90);[s.cyl(7,1,m,(x,0,6),rz=90) for x in(-8,8)]
    else:s.cyl(6.6,10,w,(0,10,0),rz=90);[s.cyl(7,1,m,(x,10,0),rz=90) for x in(-8,8)];s.box((2,2.6,1),m,(0,10,6.8))
def flag(s):
    w=bark(s,'#54402c');s.cyl(1.7,42,w,(0,42,0));[s.ell((5,3.4,4.4),s.mat('#5a564e','fur',3,1),(6*sin(a),1.6,6*cos(a))) for a in(0,1.3,2.6,3.9,5.2)];s.limb((-2,80,0),(26,80,3),1.2,1,w);c=s.mat('#7a1f1a','thatch',3,1)
    [s.box((3.3,17-(i%2)*2,.8),c,(3+i*5.6,62-(i%2)*2,1.2+sin(i*1.3)*1.6),ry=16*cos(i*1.3)) for i in range(4)];e=s.mat('#d8b060',spec=.4);R=[((9,70,3.4),(12,56,3.4)),((12,56,3.4),(15,70,3.4)),((7,64,3.4),(17,64,3.4))];[s.limb(a,b,.8,.8,e) for a,b in R];s.cone(2,.2,7,s.mat(BRZ,spec=.8),(0,84,0))
def ltent(s):
    h=s.mat('#6a5640','fur',4,1.2);w=bark(s,'#54402c');s.gab(24,33,24,h);s.gab(9,20,24.6,s.mat('#0e0b0a'));[s.box((1.2,24,1.2),w,(x*11,18,z),rz=x*36) for x in(-1,1) for z in(-25.4,25.4)];[s.limb((x*24,3,z),(x*30,0,z*1.1),.9,.9,w) for x in(-1,1) for z in(-14,0,14)];s.ell((5,1,4),s.mat(FUR,'thatch',2,1),(0,1,30))
def longhouse(s):
    W,D=30,44;plinth(s,W,D,5,'#54504a');w=s.mat('#4a3826','logs',4.4,1);s.box((W,12,D),w,(0,16,0));T=s.mat('#33261a','planks',3,.8);[s.box((1.9,13,1.9),T,(x,17,z)) for x in(-W,W) for z in(-D,-15,15,D)]
    roof(s,W,34,D,28,'#4c4230',wall=w,o=6,od=6,t=3.4,pat='thatch',ps=4,trim='#33261a')
    for z in(-1,1):
        for x in(-1,1):s.limb((0,62,z*51),(x*-9,76,z*51),2,1.1,T);s.ell((2.8,2.2,2.2),T,(x*-10,77,z*51))
    s.box((8,13,1.2),s.mat('#2c1f14','planks',2.8,.9),(0,17,D+.6));s.box((9.6,1.6,2),T,(0,31,D+.8));[s.box((1.4,14,2),T,(x,17,D+.8)) for x in(-9,9)];s.ell((1,1,1),s.mat(BRZ,spec=.8),(5,17,D+2));[s.cyl(6.4,1,s.mat(c,'planks',3,.7),(x,20,D+1.6),rx=90) for x,c in((-20,'#6a2420'),(20,'#2c4450'))];[s.ell((2,2,1.2),s.mat(STEEL,spec=.7),(x,20,D+3)) for x in(-20,20)]
    for z in(-24,0,24):
        for x in(-1,1):s.box((.8,3.4,3),s.mat('#ffa040',emis=.75),(x*(W+.4),20,z));s.box((1.2,.6,3.4),T,(x*(W+.6),20,z))
def forge(s):
    st=s.mat('#4e4a46','brick',5,1);s.box((13,9,12),st,(-15,9,-8));s.box((9,2,8),s.mat('#ff7a20',emis=.9),(-15,17.6,-8));s.fru(14,5,22,st,(-15,28,-8),n=4,ry=45);[s.box((1.6,8,1.6),st,(-15+x,22,-8+z)) for x in(-10,10) for z in(-9,9)];s.box((4.4,18,4.4),st,(-15,60,-8))
    s.cyl(6,5.4,s.mat('#54402c','thatch',2.4,1),(12,5.4,8));a=s.mat('#3e4048','fur',2,.5,0,.9);s.box((4,2.4,3),a,(12,12.6,8));s.box((9.4,2.4,3.6),a,(12,17,8),rd=.6);s.cone(2.6,.4,8,a,(21,17.6,8),rz=-92);w=bark(s);[s.box((1,14,1),w,(x,14,-20)) for x in(8,30)];s.box((12,1,1),w,(19,26,-20))
    for i,q in enumerate(('sword','axe','sword')):
        with s.push((11+i*7,3 if i!=1 else 5,-18),rx=-6):s.push(sc=.8);weapon(s,q);s.pop()
def wagon(s):
    w=s.mat('#4e3826','planks',3.6,.9);s.box((24,2,13),w,(0,15,0));[s.box((24,4,1),w,(0,20,z)) for z in(-13,13)];c=s.mat('#4a2450','planks',7,.7);[s.arc(14,1.6,1.62,1,c,(x,22,0),ry=90) for x in np.arange(-22,23,2.4)];d=s.mat('#33261a')
    for x in(-15,15):
        for z in(-15,15):s.tor(9,1.4,d,(x,9,z),rx=90);[s.box((.8,8.6,.8),d,(x,9,z),rz=a) for a in(0,45,90,135)];s.cyl(1.8,1.4,s.mat(BRZ,spec=.7),(x,9,z),rx=90)
    s.box((1.4,8,10),s.mat('#1a1018'),(23.4,26,0));e=s.mat('#d8b060',emis=.3);[s.cry(1.6,3,3,e,(x,30,14.4-abs(x)*.02),n=4) for x in(-12,0,12)];s.box((9,1,6),w,(36,13,0));[s.box((.9,6.4,.9),w,(36+x,6.4,z)) for x in(-7,7) for z in(-4,4)];[s.box((1.5,1.5,1.5),s.mat(BONE),(33+i*4,15.6,i*2-1),ry=i*30) for i in range(3)];s.ell((2.6,2.6,2.6),s.mat('#c070ff',emis=.6),(40,17,-2))
def barrow(s):
    g=s.mat('#3a3a24','leaf',2.6,1.2);st=s.mat('#58544c','crack',8,.9);s.ell((60,40,46),g,(0,-2,-22),k=4)
    for x in(-1,1):s.box((6,17,6),st,(x*17,16,24),rd=2,rz=x*3);s.box((7,9,6),st,(x*30,8,20),rd=3,rz=x*10);s.box((6,6,6),st,(x*42,5,12),rd=3,rz=x*20)
    s.box((25,5,7),st,(0,37,24),rd=2.4,rz=2);s.box((12,16,3),s.mat('#060506'),(0,15,24));e=s.mat('#ff7a30',emis=.95);[s.limb((x,35,31.4),(x+1.6,39,31.4),.6,.6,e) for x in(-14,-7,0,7,14)];[s.box((11+i*2,1.4,3),st,(0,.8-i*.1,29+i*5)) for i in range(3)]
    for x in(-26,26):s.push((x,0,36),sc=.8);brazier(s);s.pop()
def cavern(s):
    m=s.mat('#4c443a','crack',9,1);R=random.Random(5)
    for i in range(16):a=i/15*pi;w=R.uniform(12,18);s.box((w,w*1.1,w),m,(44*cos(a),6+34*sin(a),-10+R.uniform(-4,4)),rd=4,rz=R.uniform(-30,30),ry=R.uniform(0,90),k=3)
    s.ell((52,44,26),m,(0,2,-30),k=4);s.ell((27,30,10),s.mat('#060506'),(0,2,-6));[s.cone(3,.3,R.uniform(8,15),m,(x,33-abs(x)*.5,2),rx=180) for x in(-15,-8,-1,7,14)];
    for x in(-34,34):s.push((x,0,16),sc=.8);brazier(s);s.pop()
def gate(s):
    m=s.mat('#54525a','crack',8,.8);e=s.mat('#50b8ff',emis=.95);s.cyl(30,1.6,m,(0,1.6,0),rd=.8);s.tor(24,.7,e,(0,3.2,0));s.tor(12,.6,e,(0,3.2,0));[s.limb((13*sin(a),3.2,13*cos(a)),(23*sin(a+.4),3.2,23*cos(a+.4)),.5,.5,e) for a in np.arange(0,6.2,.785)]
    for a in(.785,2.356,3.927,5.498):s.box((3.4,14,3.4),m,(29*sin(a),13,29*cos(a)),ry=math.degrees(a),rd=1.4);s.cry(1.8,4,3,e,(29*sin(a),31,29*cos(a)),n=4)
def urn(s):s.ell((5,6,5),s.mat('#6a4a34','logs',3,.6),(0,6,0));s.cyl(3,2,s.mat('#6a4a34'),(0,12.4,0));s.tor(3.4,.8,s.mat('#7a5a40'),(0,14,0));s.tor(5,.4,s.mat('#c0a060'),(0,7,0))
def brl(s):builds.DK;s.push(sc=1.5);s.ell((3.5,5.8,3.5),s.mat('#54402c','planks',1.6,1),(0,4.4,0));[s.tor(3.3,.45,s.mat('#4c4a4a',spec=.5),(0,v,0)) for v in(2,7)];s.cyl(2.5,.5,s.mat('#6a5238','planks',1.4),(0,9.2,0));s.pop()
def sarc(s):
    m=s.mat('#5a564e','crack',9,.7);s.box((11,7,22),m,(0,7,0),rd=.6);s.box((12.4,2,23.4),m,(1.6,15,1),ry=5,rd=.6);d=s.mat('#4a463e','fur',2,.6);s.ell((4,2,4),d,(1.6,17.6,-14));s.cone(4.6,4,16,d,(1.6,16.6,-8),rx=90);s.blade(1.2,18,1,4,s.mat(STEEL,spec=.6),(1.6,18.6,-4),rx=90)
def pill(s):
    m=s.mat('#524e47','brick',6,1);s.box((9,3,9),m,(0,3,0),rd=.6);[s.fru(6.9-i*.2,6.5-i*.2,11.4,s.mat(['#524e47','#5e584e','#4a463f','#58534a','#504b43'][i],'fur',2.6,1.3),(0,6+i*12,0),n=8,ry=i*9) for i in range(5)];s.box((9,3,9),m,(0,69,0),rd=1);s.box((7,2,7),m,(0,73,0),rd=1);e=s.mat('#ff8a3a',emis=.5);[s.limb(a,b,.5,.5,e) for a,b in(((0,26,6.6),(0,38,6.4)),((0,37,6.4),(2.6,33,6)),((0,33,6.4),(2.6,29,6)),((0,44,6.3),(0,54,6.2)),((-2.4,51,5.8),(2.4,47,5.8)))]
def wall(style,v,low=0):
    def f(s):
        H=8 if low else 42;R=random.Random(v*7+style)
        with s.push(ry=45):
            if style==0:
                core=s.mat('#1c1916','fur',4,1);(s.box((E2-2.6,H-1,E2-2.6),core,(0,H,0)) if v!=4 else (s.box((E2-2.6,H*.5,E2-2.6),core,(0,H*.5,0)),s.box((E2-11,H-1,E2-11),s.mat('#3a342c','fur',3,1.6),(-2,H,-2))));cols=['#6a6256','#5a5348','#746a5a','#4e483f','#625a4e'];mm=[s.mat(q,'fur',2.6,1.3) for q in cols];top=s.mat('#39342d','fur',3,1.2)
                courses=1 if low else 6;ch=(16 if low else 80)/courses
                for f in(0,1):
                    with s.push(ry=-f*90):
                        for r in range(courses):
                            x=-E2+(R.uniform(-9,0) if r%2 else -2)
                            while x<E2:
                                w=R.uniform(6.5,12.5);cx=x+w;x+=2*w
                                if v==4 and r>=3 and abs(cx+4)<13+r*3:
                                    s.box((w-1,ch/2-1,4.5),mm[R.randrange(1,4)],(max(-E2+4,min(E2-9,cx+R.uniform(-2,2))),r*ch+ch/2-1,E2-10+R.uniform(-3,2.4)),rd=2.4,rz=R.uniform(-7,7),ry=R.uniform(-9,9));continue
                                s.box((w-.45,ch/2-.4,4+R.uniform(-.7,1.1)),mm[R.randrange(5)],(max(-E2+2,min(E2-2,cx)),r*ch+ch/2,E2-4.2+R.uniform(-.5,.9)),rd=1.5,rz=R.uniform(-1.6,1.6),ry=R.uniform(-1.6,1.6))
                for i in range(3):
                    for j in range(3):
                        if (v==4 and i+j>1) or R.random()<.10:
                            if v==4 and i<2 and j<2:s.box((6,3,6.4),mm[i+j],((i-1)*15,H*2-5,(j-1)*15),rd=2,ry=R.uniform(-20,20),rz=R.uniform(-8,8))
                            continue
                        s.box((7.6+R.uniform(-.5,.8),2.4,7.6+R.uniform(-.5,.8)),top,((i-1)*15.3,H*2+(.6 if low else -.6)+R.uniform(-1,1),(j-1)*15.3),rd=1.2,ry=R.uniform(-5,5),rz=R.uniform(-2,2))
                if v==4:[s.box((w,w*.7,w*.8),mm[i%5],(R.uniform(2,E2+7),w*.5,E2+R.uniform(2,8)),rd=1.6,ry=R.uniform(0,90),rz=R.uniform(-20,20)) for i,w in enumerate((6,5,7,4,5))]
                if v==5:
                    rt=s.mat('#4a3826','thatch',2,1.2)
                    for i in range(5):x=R.uniform(-15,15);y=78;p=(x,y,E2+1)
                    for i in range(5):
                        x=R.uniform(-15,15);p=(x,80,E2+1.4);r=2.4
                        for k in range(5):q=(p[0]+R.uniform(-7,7),p[1]-R.uniform(9,16),E2+1.6);s.limb(p,q,r,r*.75,rt);p=q;r*=.75
                if v==6:
                    tb=s.mat('#4a3420','planks',3,1.1)
                    for f in(0,1):
                        with s.push(ry=-f*90):s.box((3.4,41,2.6),tb,(-E2+4,41,E2+1.2),rd=.6);s.box((E2,2.8,2.4),tb,(0,70,E2+1),rd=.6);s.limb((-E2+5,50,E2+1.4),(-3,69,E2+1.4),2,2,tb)
                if not low:
                    if v==1:
                        for a in(0,1):
                            with s.push(ry=-a*90):s.box((10,2.4,3),s.mat('#7a705e','fur',3,1),(0,8,E2+1),rd=.8);s.box((8.4,18,2.6),s.mat('#080606'),(0,28,E2+.6));s.cyl(8.4,2.6,s.mat('#080606'),(0,46,E2+.6),rx=90);[s.box((2.2,19,2.4),s.mat('#7a705e','fur',3,1),(x,28,E2+1.4),rd=.8) for x in(-10,10)];s.arc(10.4,2.4,1.5,1,s.mat('#7a705e','fur',3,1),(0,46,E2+1.4));bn=s.mat(BONE,'fur',2,.7);[(s.ell((3.2,3.3,3),bn,(x,y,E2+1.6)),s.ell((.9,1,.8),s.mat('#120d0c'),(x-1.2,y,E2+4.2)),s.ell((.9,1,.8),s.mat('#120d0c'),(x+1.2,y,E2+4.2))) for x,y in((-3.6,14),(3.4,14),(0,19))]
                    if v==2:
                        for a in(0,1):
                            with s.push(ry=-a*90):ir=s.mat('#3a3634','fur',2,.6,0,.7);s.box((3,5,1),ir,(0,40,E2+1.4),rd=.4);s.limb((0,38,E2+2),(0,43,E2+7),1.1,.9,ir);s.tor(3.4,.8,ir,(0,46,E2+7));s.tor(2.6,.7,ir,(0,43,E2+7));s.cone(1.6,2,12,s.mat('#4a3420','planks',2,1),(0,38,E2+7));s.cone(3,.3,13,s.mat('#ff8a28',emis=.95),(0,49,E2+7));s.cone(1.8,.3,8,s.mat('#ffe080',emis=1),(0,49,E2+8))
                    if v==3:
                        for a in(0,1):
                            with s.push(ry=-a*90):s.box((9,20,.6),s.mat('#5a1a16','thatch',3,1),(0,42,E2+1.6));s.box((10.4,1.2,1.4),s.mat(BRZ,spec=.7),(0,63,E2+1.8));e=s.mat('#c8a050');[s.limb(p,q,.8,.8,e) for p,q in(((0,54,E2+2.6),(0,30,E2+2.6)),((0,54,E2+2.6),(5,46,E2+2.6)),((0,54,E2+2.6),(-5,46,E2+2.6)))]
                else:s.box((E2+.6,1.4,E2+.6),s.mat('#6a6458','fur',3,.8),(0,16.4,0))
            elif style==1: # the living rock: beds of stone, tilted, broken, no two alike
                a_=s.mat('#544a3e','rock',6,1.1);b_=s.mat('#453c33','rock',4.2,1.25);c_=s.mat('#5f5548','rock',5,1.1);dk=s.mat('#1a1613','fur',4,1);top=H*2;s.box((E2-3,H*.94,E2-3),dk,(0,H*.94,0),rd=2);y=0;n=0;tl=R.uniform(-5,5)
                while y<top:
                    th=R.uniform(5,9.5) if not low else 6;ins=R.uniform(-2.4,2.2)+(1.6 if n==0 else 0)-max(0,y-top*.75)*.12
                    for f in range(2):
                        with s.push(ry=-f*90):
                            x=-E2-2
                            while x<E2:w=R.uniform(7,14);s.box((w,th*R.uniform(.86,1.12),8),(a_,b_,c_)[R.randrange(3)],(min(E2-w*.4,max(-E2+w*.4,x+w)),y+th*.9,E2-6.4+ins+R.uniform(-1.6,1.6)),rd=R.uniform(2.6,4.4),rz=tl+R.uniform(-5,5),ry=R.uniform(-9,9),rx=R.uniform(-7,5),k=.8);x+=w*1.75
                    y+=th*1.72;n+=1
                [s.box((R.uniform(7,11),R.uniform(3,5.5),R.uniform(7,11)),(a_,c_,b_)[i%3],(R.uniform(-12,12),top+R.uniform(-3,2.6),R.uniform(-12,12)),rd=2.8,ry=R.uniform(0,90),rz=R.uniform(-13,13)) for i in range(6)];[s.box((w,w*.7,w),b_,(R.uniform(-4,E2+4),w*.5,E2+R.uniform(1,5)),rd=w*.5,ry=R.uniform(0,90)) for w in(4,3,2.4)]
                wb=s.mat('#b8b4a4','thatch',2,.6)
                if v==1 and not low: # she has been here
                    wb=s.mat('#8f8b7c','none',2,0)
                    for f,cx,cy,Rr in((0,9,top-20,30),(1,-6,top-26,26)): # a real web: spokes, and threads that sag between them
                        with s.push((0,0,0),ry=-f*90):
                            an=[k*.698+.2 for k in range(9)];Z=E2+3.4;pt=lambda k,q:(max(-E2-1,min(E2+1,cx+Rr*q*math.cos(an[k%9]))),max(6,min(top+1,cy+Rr*q*math.sin(an[k%9])*1.05)),Z)
                            [s.limb((cx,cy,Z),pt(k,1.04),.42,.34,wb) for k in range(9)]
                            for q in(.24,.44,.64,.84):
                                for k in range(9):
                                    a_1,b_1=pt(k,q),pt(k+1,q);m_=((a_1[0]+b_1[0])/2*.93+cx*.07,(a_1[1]+b_1[1])/2*.90+cy*.10,Z);s.limb(a_1,m_,.34,.34,wb);s.limb(m_,b_1,.34,.34,wb)
                    eg=s.mat('#c9c2a4','fur',2,.8,0,.4);[s.ell((r,r*1.25,r),eg,(x,y2,E2+3)) for x,y2,r in((8,14,5.4),(15,9,4.2),(3,8,3.8),(12,22,3.4),(19,17,2.8))]
                if v==2 and not low:
                    rt=s.mat('#4a3626','thatch',2.4,1.3)
                    for i in range(6):
                        f=i%2;x=R.uniform(-15,15);p=(x,top+2,E2+1);r=R.uniform(2.2,3.4)
                        with s.push(ry=-f*90):
                            for k in range(6):q=(p[0]+R.uniform(-8,8),p[1]-R.uniform(9,16),E2+2+R.uniform(-1,2.4));s.limb(p,q,r,r*.74,rt);p=q;r*=.74
            else: # sawn blocks of old ice, wept over and frozen again
                a_=s.mat('#3f6076','ice',8,.8,.03,.7);b_=s.mat('#2f4c62','ice',7,.8,.02,.7);c_=s.mat('#567c92','ice',6,.7,.04,.8);dk=s.mat('#1b2a38','fur',6,1);sn=s.mat('#8494a6','fur',4,1.0);s.box((E2-3,H-1,E2-3),dk,(0,H,0));cs=1 if low else 3;ch=(16 if low else 82)/cs
                for f in(0,1):
                    with s.push(ry=-f*90):
                        for r in range(cs):
                            x=-E2+(-9 if r%2 else 0)
                            while x<E2-1:w=R.uniform(10,14.5);cx=max(-E2+3,min(E2-3,x+w));s.box((w-.5,ch/2-.5,5.4+R.uniform(-1,1.4)),(a_,b_,c_,a_)[R.randrange(4)],(cx,r*ch+ch/2,E2-5+R.uniform(-.8,1.2)),rd=2.6,rz=R.uniform(-1.8,1.8),ry=R.uniform(-3,3));x+=2*w
                        if not low:
                            for i in range(9):x=-20+i*5+R.uniform(-1.6,1.6);L=R.uniform(7,26);s.cone(R.uniform(1.3,2.4),.15,L,c_,(x,81,E2+1.6),rx=180)
                s.box((E2+.6,2.2,E2+.6),sn,(0,(17 if low else 83),0),rd=1.8);[s.box((R.uniform(6,11),R.uniform(1.6,3),R.uniform(6,11)),sn,(R.uniform(-12,12),(18.4 if low else 84.6),R.uniform(-12,12)),rd=1.5,ry=R.uniform(0,90),k=2.4) for _ in range(6)]
                if v==1 and not low:
                    with s.push(ry=0): # someone is in there
                        m2=s.mat('#2a2f36','fur',2,.8);s.ell((3.6,4.2,2),m2,(0,56,E2+1));s.box((6,11,1.6),m2,(0,40,E2+.8),rd=2);[s.limb((x*5,48,E2+1),(x*11,62,E2+1.4),1.8,1.4,m2) for x in(-1,1)];[s.ell(.7,s.mat('#8fe0ff',emis=.8),(x*1.4,56.6,E2+2.8)) for x in(-1,1)]
    return f
# one landmark for each camp, so you always know where you are
def gallows(s):
    w=s.mat('#4a3826','planks',4,1.2);w2=s.mat('#33271b','planks',4,1.2);rp=s.mat('#8a7650','thatch',1.6,1);bn=s.mat(BONE,'fur',2,.8);cl=s.mat('#4a3a34','thatch',2,1.4)
    s.box((4,54,4),w,(-26,54,0),rd=.8,rz=-1.5);s.box((4,54,4),w,(26,54,0),rd=.8,rz=1);s.box((38,3.6,4),w,(0,106,0),rd=.8,rz=1);[s.limb((x*26,84,0),(x*10,104,0),2.4,2.4,w2) for x in(-1,1)];s.box((34,2.4,17),w2,(0,16,0),rd=.6);[s.box((2.4,8,2.4),w,(x*28,8,z*12)) for x in(-1,1) for z in(-1,1)];[s.box((12,1.6,3),w,(0,4+k*4.4,20-k*3)) for k in range(3)]
    for x,h,t in((-10,62,6),(11,70,-9)): # two who tried the door
        s.limb((x,103,0),(x+t*.2,h+24,0),.8,.8,rp);s.tor(3,.8,rp,(x+t*.2,h+20,0));s.ell((4.2,4.8,4.2),bn,(x+t*.4,h+21,2),rz=18);[s.ell((1.1,1.3,.9),s.mat('#100c0a'),(x+t*.4+q*1.6,h+21.4,5.6)) for q in(-1,1)];s.fru(5.6,8.4,17,cl,(x+t*.4,h-1,0));[s.limb((x+t*.4+q*6,h+12,0),(x+t*.4+q*8,h-3,1),1.3,1,bn) for q in(-1,1)];[s.limb((x+t*.4+q*3,h-1,0),(x+t*.4+q*3,h-20,1),1.4,1.1,bn) for q in(-1,1)]
def roost(s):
    b=s.mat('#3a2e24','thatch',3.4,1.5);R=random.Random(8);s.cone(11,6,36,b,(0,0,0),k=3);s.limb((0,34,0),(5,72,-3),6.4,4.6,b,k=2);s.limb((5,72,-3),(-4,108,2),4.6,2,b)
    [s.limb((0,2,0),(20*sin(a),-1,20*cos(a)),5,1.4,b,k=3) for a in(.4,1.7,3,4.2,5.4)];tips=[]
    for y,a,l in((48,.9,40),(56,3.9,44),(68,2.0,36),(76,5.0,40),(88,.2,28),(92,3.2,26)):
        p=(2,y,0);q=(l*.6*sin(a),y+13,l*.6*cos(a));t=(l*sin(a),y+17,l*cos(a));s.limb(p,q,3.2,2,b);s.limb(q,t,2,.8,b);tips.append(t);[s.limb(q,(q[0]+R.uniform(-12,12),q[1]+R.uniform(6,16),q[2]+R.uniform(-9,9)),1.2,.4,b) for _ in range(2)]
    rv=s.mat('#15141c','fur',2,1.1)
    for x,y,z in tips[:5]+[(12,64,8),(-9,84,6),(-4,111,2)]:s.ell((2.8,2.8,5),rv,(x,y+3.6,z),rx=-24);s.ell(2.1,rv,(x,y+7,z+4));s.cone(.8,.1,3.2,s.mat('#5a5242'),(x,y+6.8,z+6),rx=95);s.blade(2,8,.6,4,rv,(x,y+3,z-4),rx=-106)
    ir=s.mat('#4a4c52','fur',2,.9,0,.6);x,y,z=tips[1];s.limb((x*.8,y,z*.8),(x*.8,y-15,z*.8),.5,.5,ir) # a cage, not empty
    with s.push((x*.8,y-44,z*.8)):[s.tor(9,.9,ir,(0,h,0)) for h in(0,14,28)];[s.limb((9*sin(a),0,9*cos(a)),(9*sin(a),28,9*cos(a)),.6,.6,ir) for a in np.arange(0,6.2,.785)];s.ell((3.4,3.8,3.4),s.mat(BONE,'fur',2,.8),(2,5,3));[s.limb((-3+i*2,1,-2),(-2+i*2,2,5),.8,.8,s.mat(BONE)) for i in range(3)]
def prow(s): # a longship that came up through the ice and stayed
    w=s.mat('#4e3a28','planks',4,1.3);d=s.mat('#36281c','planks',4,1.3);g=s.mat(BRZ,'fur',2,.7,0,.7);sn=s.mat('#544f47','rock',4.5,1.1)
    with s.push((0,-6,-8),rx=-13):
        for i in range(8):
            y=i*6.4
            for x in(-1,1):s.limb((x*(1.5+i*.9),y,42-i*.6),(x*(10+i*3.4),y+2.5,-30),3.5,3.5,w if i%2 else d)
        p=(0,0,42)
        for q,r in(((0,26,46),4.6),((0,52,50),4.4),((0,74,50),4),((0,92,42),3.8),((0,102,46),4.6)):s.limb(p,q,r+.4,r,d);p=q
        s.cone(5.4,3,15,w,(0,101,46),rx=78);s.cone(3.4,2,12,w,(0,95,46),rx=88);[s.cone(1.6,.2,12,g,(x*3.4,106,44),rx=-46,rz=-x*16) for x in(-1,1)];[s.ell(1.4,s.mat('#ff9a30',emis=1),(x*3.6,104,51)) for x in(-1,1)];[s.cone(1,.1,3.4,s.mat(BONE),(x*2.2,99,54+i*2.4),rx=180) for x in(-1,1) for i in range(2)]
        for x in(-1,1):
            for k in range(3):
                with s.push((x*(27-k*6),46,-18+k*17),ry=x*76,rx=-10):s.cyl(8.6,1,s.mat(['#6a2418','#8a7648','#2c4250'][k],'planks',3,1),rx=90);s.tor(8.6,.9,s.mat(STEEL,'fur',2,.6,0,.7),rx=90);s.ell((2.5,2.5,2),s.mat(STEEL,spec=.8),(0,0,1.4))
        s.limb((0,20,-8),(3,84,-14),3,2.2,d);s.limb((-17,74,-13),(22,80,-14),1.7,1.4,d);[s.box((8.5,7-i*1.4,.8),s.mat('#5c4038','thatch',2.6,1.5),(-8+i*11,68-i*2,-13),rz=7+i*6) for i in range(3)]
    [s.ell((R_,3.4,R2),sn,(x,-1.2,z),k=5) for x,z,R_,R2 in((-22,12,17,13),(20,8,15,12),(2,38,13,9),(-2,-20,30,14),(10,30,9,7))]
def idol(s): # iron, and hungry
    ir=s.mat('#3c3632','crack',9,1.2,0,.35);hot=s.mat('#ff6a1c','crack',5,1,.7);bk=s.mat('#0c0705');g=s.mat('#6a4a26','fur',2,.9,0,.6)
    s.box((24,6,20),ir,(0,6,0),rd=2);s.box((19,4,16),ir,(0,16,0),rd=2);s.ell((21,25,17),ir,(0,42,0),k=2);s.ell((13,11,10),hot,(0,38,11));[s.box((1.3,11,1.6),ir,(x*4.4,38,18.6-abs(x)*1.2),rd=.6) for x in range(-2,3)];s.tor(12.6,2.4,g,(0,38,13),rx=90)
    for x in(-1,1):
        s.limb((x*19,54,2),(x*31,42,10),6.4,5.4,ir);s.limb((x*31,42,10),(x*17,31,27),5.4,4.4,ir);s.ell((5.4,3,5.4),ir,(x*15,30,29))
        p=(x*9,84,0)
        for q,r in(((x*21,90,2),4.8),((x*30,102,5),3.4),((x*29,118,7),.8)):s.limb(p,q,r+1,r,g);p=q
    s.ell((13,15,13),ir,(0,77,2),k=2);[s.ell((3.4,2,2),hot,(x*5.4,79,13),rz=x*18) for x in(-1,1)];s.box((6.4,2.4,3),s.mat('#ff7a24',emis=.9),(0,69.6,12.6),rd=1);[s.cone(1.1,.2,4,ir,(x*2.6,72,15),rx=180) for x in(-2,-1,0,1,2)]
    [s.ell((2.6,2.6,2.6),s.mat(BONE,'fur',2,.8),(18*sin(a),23,15*cos(a))) for a in np.arange(-1.3,1.4,.4)]
def weeper(s): # a king's head, tall as a hall. nobody remembers which king. it has not stopped
    st=s.mat('#625e56','rock',11,.7);dk=s.mat('#14120f');ms=s.mat('#46502a','leaf',3,1.2);wt=s.mat('#4c7284','ice',5,.6,0,.9);tr=s.mat('#8ab4c4','ice',3,.6,0,1);sh=s.mat('#524e47','crack',9,1.1)
    with s.push((0,-4,0),rz=-12,rx=-9):
        s.ell((33,44,32),st,(0,66,0),k=4);s.ell((25,24,24),st,(0,34,10),k=9);s.box((24,5,5),st,(0,76,28),rd=3.4,k=5,rx=14)
        s.limb((0,76,31),(0,52,40),4.4,7,st,k=4);s.ell((9,4.6,6),st,(0,51,38),k=3);[s.ell((2,1.6,2),dk,(x*4,48.4,42)) for x in(-1,1)]
        for x in(-1,1):
            s.ell((9.4,6.6,8),dk,(x*14.6,67,28));s.ell((9.6,3,5),st,(x*14.6,61,31),k=2);s.ell((11,9,8),st,(x*19,50,24),k=6);s.limb((x*5,74,33),(x*26,77,24),3.4,2.4,st,k=3)
            s.limb((x*15,64,34),(x*17,44,35),2.4,2.2,tr,k=1);s.limb((x*17,44,35),(x*16,14,35),2.2,3,tr,k=1);s.limb((x*20,62,31),(x*23,38,30),1.2,1,tr)
            s.ell((5,14,9),st,(x*34,62,-2),k=2)
        s.ell((12,3.4,5),dk,(0,37.6,32));s.box((13,2.4,5),st,(0,42,33),rd=2.2,k=2,rx=8);s.box((11,2.6,5),st,(0,33,33.4),rd=2.2,k=2)
        for i in range(9):x=(i-4)*6.6;s.limb((x*.8,30,29-abs(i-4)*2.2),(x*1.1,-4,33-abs(i-4)*3),4.6,3.4,sh,k=2) # the beard goes into the ground
        s.tor(32,5,sh,(0,92,0));[s.cone(5.4,1.2,20 if i%2 else 13,sh,(31*sin(a),93,31*cos(a)),n=0) if 0 else s.cone(5.4,1.4,19 if i%2 else 12,sh,(31*sin(a),93,31*cos(a))) for i,a in enumerate((-1.9,-1.35,-.8,-.2,.95,1.5,2.1))]
        [s.ell((r,3.6,r*.8),ms,(x,y,z),k=2) for x,y,z,r in((-10,107,8,13),(12,106,-2,14),(-22,79,24,7),(18,81,27,7),(-31,66,8,6))]
    s.ell((42,2,20),wt,(-4,.4,36));[s.ell((r,r*.7,r),st,(x,r*.2,z)) for x,z,r in((42,26,10),(-46,20,9),(30,46,6),(-36,42,5))]
def larder(s): # two trees that grew together to get away from it
    b=s.mat('#3a2c24','thatch',4.4,1.5);wb=s.mat('#b8b4b0','thatch',2.2,.8);w2=s.mat('#8c8890','thatch',2.6,1);cl=s.mat('#c4beb4','thatch',2.4,1.1);bn=s.mat(BONE,'fur',2,.8);R=random.Random(5);LF=[s.mat(q,'leaf',1.4,1.2) for q in('#7a2c14','#94481a','#8a5a1c','#5c2414')]
    for x in(-1,1):
        s.cone(15,9,44,b,(x*44,0,0),rz=x*5,k=4);s.limb((x*40,42,0),(x*30,84,-2),9.4,7,b,k=4);s.limb((x*30,84,-2),(x*4,112,0),7.4,5,b,k=4);s.limb((x*33,78,0),(x*52,116,6),5,1.4,b,k=2);s.limb((x*18,100,0),(x*30,132,-8),4,1,b,k=2);s.limb((x*47,100,4),(x*62,112,14),2.4,.5,b)
        [s.limb((x*44,3,0),(x*44+26*sin(a),-1,26*cos(a)),6.4,1.4,b,k=4) for a in(.3,1.4,2.7,3.9,5.2)]
        for tx,ty,tz in((52,116,6),(30,132,-8),(62,112,14),(40,122,0),(20,120,-4),(46,130,-4)):
            for _ in range(15):s.ell((R.uniform(2,4),R.uniform(.6,1.3),R.uniform(1.6,3)),R.choice(LF),(x*tx+R.gauss(0,8),ty+R.gauss(1,5),tz+R.gauss(0,7)),rx=R.uniform(-50,50),rz=R.uniform(-50,50),ry=R.uniform(0,180))
    c=(0,62,4);sp=[(39*sin(a),62+46*cos(a),2) for a in np.arange(0,6.28,.698)]
    for q in sp:s.limb(c,q,.7,.7,wb)
    for f in(.26,.46,.66,.86):
        for i in range(len(sp)):a=sp[i];d=sp[(i+1)%len(sp)];s.limb([c[j]+(a[j]-c[j])*f for j in range(3)],[c[j]+(d[j]-c[j])*f-(1.6 if j==1 else 0) for j in range(3)],.5,.5,wb)
    for x,y,z,l,h in((-24,52,12,34,1),(21,40,14,44,0),(3,70,9,20,1),(-52,82,14,24,0),(54,78,16,26,1)): # it keeps what it does not finish
        s.limb((x,y+13,z),(x*.9,y+13+l,z-6),.6,.6,wb);s.ell((6,14,6),cl,(x,y,z),k=1);s.ell((4.6,5.4,4.8),w2,(x,y+12,z+.6),k=1);[s.tor(5.8-abs(q)*.12,.6,wb,(x,y+q,z),rz=10*(1 if q%2 else -1)) for q in(-7,-1,5)]
        if h:s.ell((3.2,3.6,3),bn,(x,y+12,z+3.4));[s.ell((.9,1.1,.8),s.mat('#120c0a'),(x+e*1.2,y+12.4,z+6)) for e in(-1,1)];s.limb((x+4,y+2,z+3),(x+9,y-9,z+7),1.2,.8,bn)
    [s.ell((5,4,5),s.mat('#c8b48a','none',2,1),(x,3,z)) for x,z in((-20,18),(-13,23),(-8,16),(17,20))];[s.ell((R.uniform(1.6,3),.4,R.uniform(1.2,2.2)),R.choice(LF),(R.uniform(-66,66),.4,R.uniform(-14,40)),ry=R.uniform(0,180)) for i in range(70)]
def fallen(s): # he sat down to rest
    ic=s.mat('#7eb0cc','ice',6,1,0,.9);bn=s.mat('#a89e8a','fur',4,1.1);b2=s.mat('#7e7666','fur',4,1.1);sn=s.mat('#c4ced8','rock',6,.7);dk=s.mat('#12100f');ir=s.mat('#4a4e58','crack',8,1,0,.6);w=s.mat('#3c2e22','planks',5,1.2)
    for i in range(6): # ribs you could stable a horse in
        y=30+i*9;r=27-abs(i-2)*2.6
        for x in(-1,1):s.limb((x*4,y+3,-16),(x*r,y+1,-6),3,3,bn,k=1);s.limb((x*r,y+1,-6),(x*(r-3),y-5,13),3,2.6,bn,k=1);s.limb((x*(r-3),y-5,13),(x*7,y-9,23),2.6,1.6,bn,k=1)
        s.ell((5.6,4.6,6),b2,(0,y+3,-17))
    s.ell((25,13,15),b2,(0,18,-8),k=3)
    with s.push((4,94,2),rz=-14,rx=16):
        s.ell((17,16,18),bn,(0,6,0),k=2);s.box((11,7,9),bn,(0,-6,9),rd=4,k=3);[s.ell((4.8,4.6,4),dk,(x*6.6,4,14.6)) for x in(-1,1)];s.ell((2.4,3.6,3),dk,(0,-3,17.4));[s.box((1.5,3,1.4),b2,(x*2.8,-11.4,17-abs(x)*.8),rd=.7) for x in range(-3,4)];s.box((15,2.6,5),bn,(0,10.4,13),rd=2,k=2)
        s.ell((14,4.4,12),sn,(0,21,-2),k=2)
        for x in(-1,1):p=(x*15,12,0);[s.limb(a,d,r+.8,r,b2) for a,d,r in((p,(x*30,12,4),4.6),((x*30,12,4),(x*39,25,8),3.2),((x*39,25,8),(x*36,40,10),.8))]
    for x in(-1,1): # arms on his knees
        s.limb((x*24,78,-8),(x*42,50,2),5.4,4.6,bn);s.limb((x*42,50,2),(x*34,26,28),4.8,3.8,bn);[s.limb((x*34+f*2.6,25,29),(x*33+f*3.4,14,38),1.9,1.3,bn) for f in(-1.6,-.5,.6,1.7)];s.ell((7,6,7),b2,(x*24,78,-8));s.limb((x*16,14,-2),(x*40,28,22),6,5,b2);s.limb((x*40,28,22),(x*43,-2,36),5.4,4.6,bn);s.ell((9,4,8),sn,(x*25,83,-9),k=1)
    s.limb((-62,-4,30),(-48,100,-8),2.8,2.4,w) # and his axe
    with s.push((-49,92,-6),rz=-8,ry=24):s.box((17,13,2.6),ir,(-12,0,0),rd=1.6);s.box((4,20,2),ir,(-28,0,0),rd=1.4);s.ell((12,3,4),sn,(-14,13.6,0))
    for x,z,r,h in((-26,34,8,24),(24,38,9,30),(48,18,8,36),(-46,8,9,42),(4,44,7,15),(-10,30,6,26),(36,-6,8,46)):s.cry(r,h,4,ic,(x,0,z),n=5,rz=(x%7-3)*4)
    [s.ell((r,5,r*.7),sn,(x,-.6,z),k=5) for x,z,r in((-30,30,24),(30,30,26),(0,42,24),(56,14,16),(-56,16,18),(0,-16,34))]
def kiln(s): # the bones go in at the bottom
    ir=s.mat('#38302c','crack',8,1.3,0,.4);bk=s.mat('#4a342c','brick',5,1.4);hot=s.mat('#d84a10','ember',4,1,.7);h2=s.mat('#f0781c','ember',3,1,.75);bn=s.mat('#8a7c68','fur',3,1);b2=s.mat('#5e5246','fur',3,1);dk=s.mat('#0e0807')
    s.fru(40,31,40,bk,(0,0,0),n=0);s.fru(31,20,40,bk,(0,40,0));s.fru(19,15,34,ir,(0,80,0));s.tor(16,3.4,ir,(0,114,0));s.cyl(13,3,h2,(0,114,0));[s.tor(r,2.4,ir,(0,y,0)) for y,r in((4,40),(40,31.6),(80,20.4))]
    s.ell((21,25,14),b2,(0,28,29),k=3);s.ell((15,19,12),dk,(0,22,36));s.ell((12.6,15,10),hot,(0,18,37));s.ell((8,8,6),h2,(0,12,42)) # a mouth
    [s.cone(3,.4,13,bn,(x*4.6,40-abs(x)*2.2,42),rx=176,rz=x*3) for x in(-2,-1,0,1,2)];[s.cone(2.8,.4,10,bn,(x*4.4,3,46)) for x in(-2,-1,1,2)];[s.ell((6,4.4,4),hot,(x*13,57,27),rz=x*22) for x in(-1,1)];[s.box((9,2.6,4),ir,(x*13,62.6,28.6),rd=1,rz=x*-22) for x in(-1,1)]
    R=random.Random(4)
    for i in range(26): # and wait their turn
        a=R.uniform(-2,2);r=43+R.uniform(0,16);x,z=r*sin(a),r*cos(a)
        if abs(x)<15 and z>0:x+=22*(1 if x>0 else -1)
        if i%3==0:s.ell((4.4,4.8,4.6),bn,(x,3.6,z),ry=R.uniform(-60,60));[s.ell((1.1,1.4,.9),dk,(x+e*1.7,4.4,z+4)) for e in(-1,1)]
        else:t=R.uniform(0,3);s.limb((x,2,z),(x+13*sin(t),R.uniform(2,9),z+13*cos(t)),1.7,1.3,bn if i%2 else b2)
    for x in(-1,1):
        s.limb((x*24,70,4),(x*46,92,8),3.4,2.6,ir);s.limb((x*46,92,8),(x*46,66,8),.8,.8,ir);[s.tor(7,.9,ir,(x*46,h,8)) for h in(46,54,62)];[s.limb((x*46+7*sin(a),46,8+7*cos(a)),(x*46+4*sin(a),66,8+4*cos(a)),.7,.7,ir) for a in np.arange(0,6.2,1.05)];s.ell((4,4.4,4),bn,(x*46,50,9));s.ell((5,2,5),hot,(x*46,46,8))
PROPS=dict(weeper=weeper,larder=larder,fallen=fallen,kiln=kiln,dead1=dead(3,'#3b3027'),dead2=dead(8,'#352b25'),dead3=dead(14,'#40332a'),dead4=dead(23,'#2e2621'),dead5=dead(31,'#443529'),trunk1=trunk(2),trunk2=trunk(7,'#2a211b'),strunk=trunk(5,'#3a322c',sn=1),ctrunk=trunk(9,'#1c1817','#2a2220'),stump1=stump(3),stump2=stump(8,'#2a211b'),bram1=bramble(1),bram2=bramble(4,leaf=('#5a3016','#6e4a1c','#3c3018'),berry='#8a1c14'),bram3=bramble(6,'#1a1615',()),bram4=bramble(8,'#2a2624',('#8a98a4','#a8b4c0')),fern1=fern(2),fern2=fern(5,('#6a4a20','#7a5a28','#5a3818')),fern3=fern(7,('#6e6a4a','#8a8462','#a09a78'),11,17),aut1=leafy(4,('#7a3c18','#94581e','#5c2816','#3e2414'),H=24),aut2=leafy(9,('#8a6420','#7a4a1c','#54301a'),dens=6,H=22),aut3=leafy(12,('#6a2016','#7a3018','#4a1c14','#8a4a1c'),H=26),moor1=leafy(6,('#35401f','#434c26','#2a3418'),dens=7,H=21),fir1=fir(1),fir2=fir(2,'#26382c',0,112),sfir1=fir(3,'#2a3c36',1),sfir2=fir(4,'#2c3a34',1,112),char1=dead(5,'#262020'),char2=dead(11,'#2a2222'),
 rock1=boulder(1,'#4a463f','#3c4422'),rock2=boulder(2,'#4a463f'),rock3=boulder(3,'#46423b',None,9,1.5),srock1=boulder(4,'#4a525e','#b8c4d0'),srock2=boulder(5,'#4a525e','#b8c4d0',9,1.5),arock1=boulder(6,'#38302e'),arock2=boulder(7,'#38302e',None,9,1.6),
 gallows=gallows,roost=roost,prow=prow,idol=idol,**{n+'_%d'%v:(lambda s,c=c,g=g,v=v:rune(s,c,g,v)) for n,c,g in(('rune','#5a564e','#58c8ff'),('runef','#5a6270','#a0e8ff'),('runea','#38302e','#ff7a20')) for v in range(4)},grave1=grave(1),grave2=grave(2),grave3=grave(3),skulls=skulls(0),skulls1=skulls(1),skulls2=skulls(2),pal1=palis(1),pal2=palis(2),rack=rack,hides=hides,logs=logs,cauldron=cauldron,table=table,hay=hay,totem=totem,boxes=boxes,spike=spike,fence=fence,brazier=brazier,campfire=campfire,stash=stash,chest=lambda s:chest(s),chesto=lambda s:chest(s,1),flag=flag,tent=ltent,longhouse=longhouse,forge=forge,wagon=wagon,barrow=barrow,cavern=cavern,gate=gate,urn=urn,barrel=brl,sarc=sarc,pillar=pill)
YA=dict({n+'_%d'%v:(20 if n!='runef' else -20)+v*9 for n in('rune','runef','runea') for v in range(4)},weeper=24,larder=-16,fallen=22,kiln=16,gallows=-38,roost=15,prow=42,idol=20,stash=45,chest=45,chesto=45,tent=-45,longhouse=45,forge=20,wagon=-45,barrow=0,cavern=0,rune=20,runef=-20,runea=20,grave1=30,grave2=30,grave3=40,fence=45,sarc=45,spike=20,flag=10,pal1=0,pal2=0,rack=45,hides=-45,logs=45,table=-45,hay=30,totem=0,boxes=20)
def bk(f,yaw=0,W=200,Hh=230,ay=180,sc=1,grad=0):
    s=Sc()
    with s.push(ry=yaw):f(s)
    return s.img(W,Hh,W//2,ay,sc,2,P30,grad)
if __name__=='__main__':
    a=[bk(f,YA.get(n,0)) for n,f in PROPS.items()]+[bk(wall(st,v,l)) for st,v,l in((0,0,0),(0,1,0),(0,2,0),(0,3,0),(0,4,0),(0,5,0),(0,6,0),(0,7,0),(0,0,1),(1,0,0),(1,1,0),(1,2,0),(1,0,1))]
    from bake0 import crop
    a=[crop(i,0,0)[0] for i in a]
    o=np.zeros((1300,1500,4),np.uint8);o[...]=(52,48,42,255);im=Image.fromarray(o);x=y=4;rh=0
    for i in a:
        if x+i.shape[1]>1490:x=4;y+=rh+4;rh=0
        im.alpha_composite(Image.fromarray(i),(x,y));x+=i.shape[1]+4;rh=max(rh,i.shape[0])
    im.crop((0,0,1500,y+rh+4)).save('/tmp/e.png')
