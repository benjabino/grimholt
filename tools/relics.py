from px import *
from math import sin,cos,radians as rd_
G='#b07a24';S='#868d9c';IR='#5b6076'
def A(f):
    def g():
        s=Sc();f(s,s.mat(G,spec=.9),s.mat(S,spec=.9),s.mat(IR,spec=.6));return s
    g.__name__=f.__name__;return g
@A
def emberheart(s,g,v,i):
    H=s.mat('#ff4a24','crack',5,1,.45);s.ell((6.5,7,5.5),H,(-4,3,0),k=3);s.ell((6.5,7,5.5),H,(4,3,0),k=3);s.cone(2,8.4,8,H,(0,-10,0),k=4)
    for a in(0,60,120):s.arc(12.6,.9,3.2,1,i,(0,-1,0),ry=a)
    s.cyl(4,1.2,g,(0,12.4,0));s.tor(3,1,g,(0,16.5,0),rx=90);s.cry(2.4,2,5,g,(0,-13.6,0));[s.cone(1.6,.2,6,s.mat('#ffc23a',emis=.95),(x,9,1),rz=-x*4) for x in(-4,0,4)]
@A
def frostbell(s,g,v,i):
    I=s.mat('#69c8f2','facet',4,.8,.12,.9);s.fru(11,6,13,I,(0,-9,0));s.ell((6,4.4,6),I,(0,4,0));s.tor(11,1.7,g,(0,-9,0));s.tor(8,1,g,(0,-1,0));s.tor(3.4,1.2,g,(0,10.6,0),rx=90);s.ell(3,g,(0,-12,0))
    for k in range(7):a=rd_(k*51);s.cry(1.7,1,6+k%3*2,s.mat('#d3f4ff',emis=.5,spec=.7),(10.6*cos(a),-10.5,10.6*sin(a)))
    s.cry(2,3,3,s.mat('#d3f4ff',emis=.7),(0,1,7))
@A
def compass(s,g,v,i):
    with s.push(rx=62):
        s.cyl(14,2.4,g,rd=1);s.cyl(11.4,2.8,s.mat('#123f56'));s.tor(11.6,.9,s.mat('#f8d878',spec=.9),(0,2.8,0))
        for k in range(8):a=rd_(k*45);s.box((.6,.4,1.8 if k%2 else 2.8),s.mat('#e9dcb0'),(9*sin(a),2.9,9*cos(a)),ry=k*45)
        s.cry(2.3,9,9,s.mat('#ff4a4a',emis=.45,spec=.6),(0,4,0),rx=90,rz=0,n=4,ry=32);s.ell(2.2,g,(0,4.6,0))
        s.cry(1.8,8,1,s.mat('#5ff0d8',emis=.6),(4,4.2,7),rx=90,ry=32,n=4)
    s.tor(3.4,1.1,g,(0,15,-3),rx=90);[s.ell(1.7,s.mat('#ff8a9a',spec=.5),(x,-11+abs(x)*.5,8)) for x in(-6,6)]
@A
def stormeye(s,g,v,i):
    s.ell(10,s.mat('#3a49c9','facet',6,1,.3,1),(0,3,0));s.ell((5,6.4,3),s.mat('#9fe8ff',emis=.75),(0,3,8.6));s.ell((1.6,5.4,1.6),s.mat('#14123a'),(0,3,11.2))
    for a in(45,135,225,315):
        x,z=sin(rd_(a)),cos(rd_(a));s.limb((x*4,-13,z*4),(x*11,-5,z*11),1.8,1.6,g);s.limb((x*11,-5,z*11),(x*9.5,5,z*9.5),1.6,.5,g)
    s.fru(7,4,4,g,(0,-16,0),n=8);s.cyl(4,1,i,(0,-12,0));[s.limb(a,b,.7,.5,s.mat('#fff27a',emis=1)) for a,b in(((-10,9,6),(-7,13,6)),((-7,13,6),(-8,15,5)),((9,10,6),(12,12,5)),((12,12,5),(11,16,4)))]
@A
def briarcrown(s,g,v,i):
    s.tor(11,1.7,g,(0,-7,0),rx=6);B=s.mat('#4d7a34','fur',2)
    for k in range(9):
        a=rd_(k*40);b=rd_(k*40+20);x,z=11*sin(a),11*cos(a);h=13 if k%3==0 else 8
        s.cry(2.2,h,1,g,(x,-6,z),n=4,ry=k*40);s.limb((x*1.08,-5+k%2*3,z*1.08),(11.9*sin(b),-2-k%2*4,11.9*cos(b)),1.1,1.1,B);s.cone(.9,.1,3.5,B,(11.9*sin(b),-2,11.9*cos(b)),rx=50*cos(b),rz=-50*sin(b))
        if k%3==0:s.ell(2.1,s.mat('#ff3d6e',emis=.4,spec=.9),(x*1.1,-2,z*1.1))
    s.ell((3.4,3,2),s.mat('#ff5a86','fur',2),(0,-3.5,12.6));s.ell(1.2,s.mat('#ffe07a'),(0,-3.5,14.8))
@A
def hourglass(s,g,v,i):
    s.cyl(9.5,1.8,g,(0,14,0),rd=.8);s.cyl(9.5,1.8,g,(0,-14,0),rd=.8);s.cyl(7,.8,i,(0,16,0));s.cyl(7,.8,i,(0,-16,0))
    for a in(30,150,270):x,z=8*sin(rd_(a)),8*cos(rd_(a));s.cyl(1,13,g,(x,0,z));s.ell(1.7,g,(x,0,z))
    Q=s.mat('#8a5cf0',emis=.35,spec=1);s.cone(6.2,1.4,9,s.mat('#cdb6ff','none',3,1,.15,1),(0,-7.6,0));s.cone(1.4,6.2,9,s.mat('#cdb6ff','none',3,1,.15,1),(0,-1,0));s.ell((5.6,3,5.6),s.mat('#ff9ae0',emis=.8),(0,-9.6,2.2));s.ell((5,2,5),s.mat('#ff9ae0',emis=.8),(0,7.6,2.4));s.cyl(.8,6,s.mat('#ffe0f6',emis=1),(0,-1,3))
@A
def fang(s,g,v,i):
    with s.push(rz=-38):
        s.blade(4.2,24,1.8,13,s.mat('#f4e8cc','none',3,1,0,.8),(0,-4,0));s.blade(1.5,18,2.4,9,s.mat('#ff5a2a',emis=.7),(0,-3,0));s.box((7.4,1.6,2.4),g,(0,-5,0),rd=.8);s.cone(1.6,.3,5,g,(-7,-5,0),rz=38);s.cone(1.6,.3,5,g,(7,-5,0),rz=-38);s.cyl(1.7,4.6,s.mat('#7a2a34','logs',1.6),(0,-11,0));s.cry(3,3,3,s.mat('#ff3b30',emis=.4,spec=1),(0,-17,0));s.ell(1.8,s.mat('#ff3b30',emis=.4,spec=1),(0,-5,2.4))
@A
def lantern(s,g,v,i):
    s.cyl(7.6,1.6,i,(0,-13,0),rd=.6);s.cyl(6,1,g,(0,-15,0));s.ell((6.6,8.4,6.6),s.mat('#6f7dff',emis=.32,spec=1),(0,-3.4,0));s.ell((3.6,4.6,3.6),s.mat('#fff6c4',emis=1),(0,-3.4,4.6))
    for a in(0,60,120,180,240,300):x,z=7.2*sin(rd_(a)),7.2*cos(rd_(a));s.cyl(.7,8.6,i,(x,-3.6,z))
    s.fru(9,3,5,i,(0,5,0),n=6);s.fru(3,1,2.6,g,(0,10,0));s.arc(5,.9,1.7,1,g,(0,12,0));s.cyl(8.4,.8,g,(0,5,0));s.arc(4.4,1.4,2,.2,s.mat('#fff0a8',emis=.7),(0,8,8.2),rz=70)
@A
def chalice(s,g,v,i):
    s.fru(5.4,9.6,10,g,(0,2,0));s.ell((5.4,4,5.4),g,(0,2,0));s.tor(9.6,1.2,s.mat('#ffdf7a',spec=1),(0,12,0));s.cyl(8.6,.6,s.mat('#57f08c',emis=.8),(0,11.8,0));s.cyl(1.7,5,g,(0,-6,0));s.ell(3,s.mat('#57f08c',emis=.4,spec=1),(0,-5,0));s.fru(8,3,3.4,g,(0,-14,0));s.cyl(8.2,.9,i,(0,-14,0))
    s.ell((3.6,3.8,2.6),s.mat('#efe6d2'),(0,5.6,7.6));[s.ell((1.1,1.3,1),s.mat('#1b3a2a'),(x,6,10)) for x in(-1.5,1.5)];s.box((1.5,1,1),s.mat('#efe6d2'),(0,2.2,8.6))
    [s.ell(r,s.mat('#a9ffc4',emis=.9),p) for r,p in((1.6,(-3,14.6,0)),(1.1,(2,16.6,0)),(1.3,(4.4,13.8,1)))];[s.arc(4,1,1.6,.7,g,(x*11,6,0),rz=-90*x) for x in(-1,1)]
@A
def ravenmask(s,g,v,i):
    B=s.mat('#3a3a5c','fur',3,.5,0,.4);s.ell((10,11,6.4),B,(0,2,0));s.cone(5,.6,17,B,(0,0,4),rx=112);s.cone(3.4,.5,14,s.mat('#c9a24a',spec=.8),(0,-1.2,6.5),rx=112)
    for x in(-1,1):
        s.tor(3.4,1,g,(x*5,4.4,5.6),rx=80,rz=x*14);s.ell(2.7,s.mat('#ff4a5a',emis=.85),(x*5,4.4,5.2))
        for k in range(4):s.blade(2.3,13-k*1.4,.7,7,s.mat(['#4d4d84','#5b3f8c','#3a3a5c','#6a5bb8'][k],spec=.3),(x*(4+k*2.3),8-k*2.4,-1-k*.5),rz=-x*(16+k*22))
    s.cry(1.9,3.2,3.2,s.mat('#7af0ff',emis=.6,spec=1),(0,10.4,5.6),n=4)
@A
def astrolabe(s,g,v,i):
    s.ell(4.6,s.mat('#ffb52e',emis=.75,spec=.5),(0,2,0));s.tor(13,1,g,(0,2,0),rx=78,rz=12);s.tor(11,.9,v,(0,2,0),rx=28,rz=38);s.tor(9,.9,g,(0,2,0),rx=-24,rz=-32)
    [s.ell(r,s.mat(c,spec=.8,emis=.2),p) for r,c,p in((2.3,'#58b8ff',(-9.4,9,5)),(1.8,'#ff6a5a',(9,-4,7)),(1.5,'#8cf0a0',(7,11,2)))];s.cyl(1.3,3,g,(0,-13,0));s.fru(6.4,2,3,g,(0,-17,0),n=8);s.cry(1.5,4,1,g,(0,15.5,0))
@A
def golemcore(s,g,v,i):
    R=s.mat('#7c7f95','cobble',5,.7)
    for k in range(6):a=rd_(k*60+30);s.box((4.4,4.6,4.6),R,(10*sin(a),10*cos(a),0),rz=-k*60-30,rd=1.2)
    s.cry(6.6,7,7,s.mat('#38e8d0',emis=.55,spec=1),(0,0,2),n=6);s.tor(7.4,1,g,(0,0,3.6),rx=90)
    for k in range(6):a=rd_(k*60+30);s.box((.8,2.4,.6),s.mat('#38e8d0',emis=.9),(10*sin(a),10*cos(a),4.7),rz=-k*60-30);b=rd_(k*60);s.cyl(1.4,1,g,(11.4*sin(b),11.4*cos(b),3),rx=90)
@A
def phoenix(s,g,v,i):
    with s.push(rz=-24):
        s.limb((0,-19,0),(0,13,0),.9,.5,s.mat('#fff0b0',emis=.6))
        for k in range(9):
            y=-9+k*2.9;L=11-abs(k-3)*1.0;c=['#d8262e','#e8402a','#f25a24','#f8761f','#ff921e','#ffac2a','#ffc43e','#ffda5e','#fff0a0'][k]
            for x in(-1,1):s.blade(2.3,L,.8,L*.6,s.mat(c,emis=.25,spec=.4),(0,y,x*.3),rz=-x*(52-k*4))
        s.ell((3.2,4.2,1.4),s.mat('#5ad8ff',emis=.6),(0,9,1));s.ell((1.6,2.2,1.4),s.mat('#1c2a7a'),(0,9,2));s.cyl(1.8,1.6,g,(0,-13,0))
@A
def tidehorn(s,g,v,i):
    c=['#f7d9c0','#f2b8a8','#e895a0','#c876a8','#9a62b4','#6a58b8','#4a58b0']
    for k in range(7):
        a=rd_(k*34-70);s.ell((8.4-k*.95,)*3,s.mat(c[k],'logs',2.2,.7,0,.6),(7-k*.4-(9-k)*cos(a)*.95,2+(9-k*.9)*sin(a),-k*.4))
    s.ell((7.6,8.2,3),s.mat('#ffeadc',spec=.6),(5,-5,6));s.ell((5,5.8,3),s.mat('#2a8fc0',emis=.5),(5.4,-5,7.4));s.tor(7.6,1.2,g,(5,-5,6.4),rx=84)
    [s.ell(r,s.mat('#9ff0ff',emis=.8),p) for r,p in((1.5,(13,4,6)),(1,(15,8,5)),(1.8,(14,-13,6)))]
@A
def witchkey(s,g,v,i):
    with s.push(rz=-34):
        s.tor(6.4,1.7,g,(0,10,0),rx=90);s.ell((4.4,4.4,1.6),s.mat('#b04aff',emis=.6,spec=1),(0,10,0));s.ell((1.2,3.4,2.2),s.mat('#1c0a30'),(0,10,.4));s.cyl(1.7,10,g,(0,-6,0));s.tor(2.2,.9,g,(0,2.4,0));s.tor(2.2,.9,g,(0,-1,0))
        s.box((3.4,1.3,1.2),g,(4,-14.6,0));s.box((2.6,1.3,1.2),g,(3.4,-10.6,0));s.box((1,1,1.2),g,(7,-13,0));[s.cry(1.8,4.4,1,g,(6.6*sin(rd_(a)),10+6.6*cos(rd_(a)),0),rz=-a,n=4) for a in(0,58,-58,116,-116)]
@A
def runetablet(s,g,v,i):
    R=s.mat('#6d7690','cobble',7,.35);s.box((10,13,2.6),R,(0,-1,0),rd=1.4,rz=5,ry=-14);
    with s.push((0,-1,0),ry=-14,rz=5):
        E=s.mat('#4affc8',emis=.95)
        for a,b in(((0,8,3),(0,-8,3)),((0,7,3),(5,2,3)),((0,2,3),(5,-3,3)),((0,7,3),(-5,2,3)),((-5,-4,3),(0,-8,3)),((5,-6,3),(0,-1,3))):s.limb(a,b,.9,.9,E)
        [s.box((2.4,2.4,3.2),g,(x*9,y*12,0),rd=.6) for x in(-1,1) for y in(-1,1)];s.ell((3,1.6,1.4),s.mat('#5fa03c','leaf',3),(-8,-10,2.6));s.ell((2.4,1.4,1.2),s.mat('#5fa03c','leaf',3),(8,9,2.8))
@A
def serpentring(s,g,v,i):
    C=s.mat('#2fb27a','shingle',2,.7,0,.6)
    for k in range(22):
        a=rd_(k*15.5-70);r=11;s.ell(1.6+min(k,21-k)*.13+k*.05,C,(r*sin(a),r*cos(a)-3,(k-11)*.25),k=1.5)
    a=rd_(21*15.5-70);x,y=11*sin(a),11*cos(a)-3;s.ell((4.2,3.4,4),C,(x+2,y+2.4,4),k=1);[s.ell(1.1,s.mat('#ffe03a',emis=.9),(x+2+q*2.2,y+4,7)) for q in(-1,1)]
    s.cry(5.4,6,5,s.mat('#ff3f7a',emis=.4,spec=1),(0,11.5,3),n=6);s.tor(4.6,1.1,g,(0,10.6,3));[s.limb((q*4,8.6,4),(q*3.4,13.6,5),1,.6,g) for q in(-1,1)]
@A
def voidcube(s,g,v,i):
    with s.push(rx=30,ry=42):
        s.box((7.6,)*3,s.mat('#2a1450','none',3,1,0,.5),rd=.4);E=s.mat('#c04aff',emis=.85)
        for ax in range(3):
            for a in(-1,1):
                for b in(-1,1):
                    h=[.9,.9,.9];h[ax]=9;p=[a*8,a*8,a*8];o=[k for k in range(3) if k!=ax];p[ax]=0;p[o[0]]=a*8;p[o[1]]=b*8;s.box(h,g,p)
        for p,h in(((0,0,8),(3.6,3.6,.6)),((8,0,0),(.6,3.6,3.6)),((0,8,0),(3.6,.6,3.6)),((-8,0,0),(.6,3.6,3.6))):s.box(h,E,p)
    [s.cry(1.8,2.6,2.6,s.mat('#e39aff',emis=.7),p,n=4) for p in((-14,8,2),(13,11,0),(14,-9,3),(-12,-11,4))]
@A
def wingboots(s,g,v,i):
    L=s.mat('#8a4a2a','fur',4,.5,0,.3)
    with s.push(ry=-28):
        s.cone(5.2,4.6,13,L,(-1,-9,0),k=2);s.cone(4.6,3.6,9,L,(-1,-10.5,0),rx=0,rz=-88,k=3);s.box((9,1.2,4.6),i,(3,-15,0),rd=.6);s.box((2.6,1.6,4),i,(-3.6,-16.4,0));s.tor(5,1.3,g,(-1,4.6,0));s.tor(4.9,.9,g,(-1,-6,0),rz=14);s.ell(2,s.mat('#5ad8ff',emis=.6,spec=1),(1,-5,5))
        for k in range(5):s.blade(2.1,15-k*2,.7,8,s.mat(['#ffffff','#eaf4ff','#d3e6ff','#b8d4ff','#9ec2ff'][k],spec=.3),(-3,-1-k*1.6,5+k*.4),rz=24+k*17)
@A
def worldseed(s,g,v,i):
    s.ell((8,9.4,8),s.mat('#5be06a','facet',5,.7,.4,.9),(0,-4,0));s.cone(3.4,.4,6,s.mat('#5be06a',emis=.4),(0,-11,0),rx=180);s.ell((9.4,5,9.4),s.mat('#9a6330','shingle',2.4),(0,3.6,0));s.tor(9,1,g,(0,1.4,0));s.limb((0,7,0),(1,13,0),1.3,.9,s.mat('#7a4e2c'))
    for x,r in((-1,48),(1,-52)):s.ell((2.4,6,1),s.mat('#8cf04a',emis=.25,spec=.4),(x*4.6+1,14.6,0),rz=r)
    for a in(0,120,240):s.arc(8.4,.8,1.1,.3,s.mat('#d6ff8a',emis=.95),(0,-4,0),ry=a,rz=130)
RELICS=[emberheart,frostbell,compass,stormeye,briarcrown,hourglass,fang,lantern,chalice,ravenmask,astrolabe,golemcore,phoenix,tidehorn,witchkey,runetablet,serpentring,voidcube,wingboots,worldseed]
def bake(f,W=64,sc=1.45):return f().img(W,W,W/2,W/2,sc,1,math.radians(18))
if __name__=='__main__':sheet([bake(f) for f in RELICS],7,'/tmp/r.png',3,(38,32,58,255))
