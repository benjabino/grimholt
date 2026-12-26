"""The icons for the web: the powers at the ends, the ones between two paths, and the small signs that say how an ability splits."""
import os,sys
H=os.path.dirname(os.path.abspath(__file__))
exec(open(H+'/icons.py').read().split("A=bake.At(1024,'ico')")[0])
def spear(s,x,y,rz,c='#ffd060',k=1):
    with s.push((x,y,0),rz=rz,sc=k):s.cyl(.8,12,s.mat('#6a4a30'),(0,-3,0));s.cry(2.4,7,1.6,s.mat(c,emis=.35,spec=1),(0,12,0),n=4)
def hand(s,c='#c8b8a0'):
    m=s.mat(c,'fur',2,.4);s.box((5,5,2.4),m,(0,-6,0),rd=1.6);[s.limb((x,-1,0),(x*1.25,h,0),1.5,1.1,m) for x,h in((-4.4,9),(-1.5,12),(1.5,12),(4.4,9))];s.limb((5,-7,0),(11,0,0),1.7,1.2,m)
def grave(s):s.box((7,10,2),s.mat('#5c5a56','crack',4,1),(0,-3,0),rd=2.4);s.box((5.4,1,.6),s.mat('#2a2826'),(0,1,2.2));s.box((1,5,.6),s.mat('#2a2826'),(0,-2,2.2));s.ell((15,3,6),s.mat('#3a3028','fur',3,1),(0,-14,2))
def eye1(s,c):s.ell((13,7,5),s.mat('#c8bca0','fur',3,.4));s.ell((5.6,5.6,4),s.mat(c,emis=.6,spec=1),(0,0,3.6));s.ell((1.4,4.6,2),s.mat('#0c0808'),(0,0,6.6))
def tree_(s,c='#5a4a3a'):
    m=s.mat(c,'crack',3,1);s.limb((0,-17,0),(0,0,0),3.2,2.2,m);[s.limb(a,b,1.8,.7,m) for a,b in(((0,-4,0),(-10,8,0)),((0,-2,0),(9,10,0)),((0,0,0),(-2,15,0)),((-5,2,0),(-13,1,0)),((5,4,0),(13,3,0)))]
def dots(s,ps,c,r=2.6):[s.ell(r,s.mat(c,emis=.55,spec=1),(x,y,1)) for x,y in ps]
def way(s,a,r0,r1,c,k=1.5):
    x,y=sin(a),cos(a);p=(x*r0,y*r0,0);q=(x*r1,y*r1,0);m=s.mat(c,emis=.5);s.limb(p,q,k,k,m);d=1 if r1>r0 else -1
    for t in(-.75,.75):s.limb(q,(q[0]-d*5.4*sin(a+t),q[1]-d*5.4*cos(a+t),0),k,k*.7,m)
GC='#e8cf9a'
K2=dict(
 reaper=(1,lambda s:(s.arc(16,2.8,2.6,.05,s.mat('#c01c14',emis=.55),(0,0,-3),rz=60),s.arc(16,1.4,2.2,.05,s.mat('#ff7a50',emis=.85),(0,0,-2),rz=70),wp(s,'axe',-2,-2,10,1),wp(s,'axe',3,-1,190,.8))),
 holdfast=(7,lambda s:(shieldi(s,-7,-3,.95,'#7a5a20'),shieldi(s,7,-3,.95,'#7a5a20'),shieldi(s,0,3,1.12,'#8a6a20'))),
 thunderhead=(4,lambda s:(s.push((0,8,0),sc=.9),cloud(s,'#4a5078',.12),s.pop(),boltz(s,((-8,2),(-12,-6),(-7,-7),(-11,-17)),'#d8e0ff',1.3),boltz(s,((1,1),(-3,-7),(2,-8),(-1,-19)),'#d8e0ff',1.6),boltz(s,((10,2),(6,-6),(11,-7),(8,-16)),'#d8e0ff',1.3))),
 redoath=(1,lambda s:(s.push((0,-1,0),sc=.95),hand(s,'#b89a84'),s.pop(),s.limb((-6,-3,3),(6,-9,3),1,1,s.mat('#d01c14',emis=.6)),drop(s,-6,-13,.9,'#d02018'),drop(s,1,-16,.7,'#d02018'))),
 answer=(4,lambda s:(shieldi(s,0,-2,1.2,'#3a4470'),boltz(s,((9,19),(1,8),(7,6),(-1,-3)),'#e0e6ff',1.9))),
 phoenix=(2,lambda s:(s.push((0,-2,0),rx=50,sc=1.35),X.raven(s,0),s.pop(),flame(s,-10,-16,20),flame(s,0,-17,15),flame(s,10,-16,20))),
 thinice=(3,lambda s:(s.box((15,13,1.4),s.mat('#7cb4d8','crack',5,1,.18,1),(0,0,-3),rd=3),[s.limb((0,0,0),(15*sin(a),14*cos(a),0),.9,.3,s.mat('#eefaff',emis=.95)) for a in(.3,1.5,2.4,3.7,4.9,5.6)],s.ell((3.4,3.4,2),s.mat('#0c1a28'),(0,0,.4)))),
 opengrave=(5,lambda s:(grave(s),s.push((0,3,5),sc=.62),skull(s,0,0,1,'#c0a0e8'),s.pop(),[s.ell(1.4,s.mat('#c070ff',emis=1),p) for p in((-12,-6,4),(12,-4,4),(-9,9,4),(10,11,4))])),
 meltwater=(3,lambda s:(flame(s,-7,-14,27),[s.cry(2.4,17-abs(i)*4,3,s.mat('#a8e0ff',emis=.4,spec=1),(9+i*4.6,-13,1),rz=-i*10,n=5) for i in(-1,0,1)],[s.ell(1.8+i*.5,s.mat('#e8eef2','none',emis=.35),(1+(-1)**i*3,2+i*5,3)) for i in range(4)])),
 blackcurse=(5,lambda s:(s.box((10,10,8),s.mat('#5a88b0','crack',4,1,.12,1),(0,-2,-3),rx=18,ry=30,rd=2),skull(s,0,-1,.8,'#d0b0f0'),boltz(s,((-17,14),(-11,8),(-14,3),(-9,-3)),'#d890ff',1),boltz(s,((17,14),(11,8),(14,3),(9,-3)),'#d890ff',1))),
 gone=(5,lambda s:([s.ell((7-i*.9,2.6,3),s.mat('#5a3a78','fur',3,1,.12),(-4+i*3,-12+i*4.6,-3),k=1.5) for i in range(6)],wp(s,'dagger',2,0,-32,1.7,c='#d0b0f0'))),
 rot=(6,lambda s:(skull(s,0,1,1.05,'#a8b468'),s.ell((3,3.4,3),s.mat('#6cb020',emis=.6),(-3.6,2,7)),drop(s,-3.4,-8,.9,'#8ad030'),drop(s,6,-12,.7,'#8ad030'),drop(s,11,3,.5,'#8ad030'))),
 neverstill=(0,lambda s:(s.push((3,0,0),ry=-30,sc=1.05),s.cone(5,5.6,13,s.mat(LEA,'fur',3,1),(0,-9,0)),s.ell((5,4,9),s.mat(LEA,'fur',3,1),(0,-11,4)),s.tor(5.8,1.4,s.mat(FUR,'thatch',2,1),(0,6,0)),s.pop(),[s.arc(17-i*4,1.2,1.0,.1,s.mat('#dfe8f0',emis=.75),(2,-2,-3),rz=-100) for i in range(3)])),
 helkiss=(6,lambda s:(wp(s,'dagger',0,3,180,1.7,c='#b8e060'),drop(s,0,-15,1,'#8ad030'),s.arc(9,1.3,1.4,.1,s.mat('#c070ff',emis=.8),(-8,6,-2),rz=60),s.arc(9,1.3,1.4,.1,s.mat('#c070ff',emis=.8),(8,6,-2),rz=-60))),
 greensteel=(6,lambda s:([wp(s,'dagger',10*sin(a),10*cos(a)-1,-math.degrees(a),.72,c='#a8d060') for a in np.arange(0,6.2,1.047)],s.push((0,-1,3),sc=.55),skull(s,0,0,1,'#c8d890'),s.pop())),
 longshot=(0,lambda s:([s.tor(3.4+i*4.4,1.1,s.mat('#b8a878',emis=.18),(4,4,-4-i),rx=90) for i in range(3)],arrow(s,-3,-3,-45,1.15))),
 minefield=(2,lambda s:(s.push((-7,3,0),ry=-30,sc=.72),s.cone(5,5.6,13,s.mat(LEA,'fur',3,1),(0,-9,0)),s.ell((5,4,9),s.mat(LEA,'fur',3,1),(0,-11,4)),s.tor(5.8,1.4,s.mat(FUR,'thatch',2,1),(0,6,0)),s.pop(),s.ell(6.4,s.mat('#34302e','fur',3,.6),(9,-9,2)),flame(s,10,-3,10,z=2))),
 kinship=(3,lambda s:(s.push((-7,2,0),ry=20,sc=.8),wolf(s),s.pop(),s.push((9,-3,3),sc=.6),X_heart(s,'#c02820'),s.pop())),
 firearrow=(2,lambda s:(arrow(s,-2,-2,-45,1.2,'#ffb040'),flame(s,8,5,15),flame(s,3,3,9))),
 hounds=(2,lambda s:(s.push((0,-3,0),sc=.95),wolf(s,'#6a5a52','#ffb040'),s.pop(),flame(s,-10,2,16,z=-5),flame(s,0,8,14,z=-6),flame(s,10,2,16,z=-5))),
 # the small things
 p_atk=(1,lambda s:(wp(s,'sword',-5,0,-24,.85),wp(s,'axe',6,-1,22,.8))),
 p_abl=(5,lambda s:(s.ell((7,7,6),s.mat('#b050f0',emis=.6,spec=1),(0,0,1)),[s.arc(13,1.3,1.1,.1,s.mat('#e0b0ff',emis=.8),(0,0,-1),rz=i*120) for i in range(3)])),
 p_low=(1,lambda s:(X_heart(s,'#8a1c18'),s.limb((-3,10,8),(2,2,8),1,1,s.mat('#0c0606')),s.limb((2,2,8),(-2,-4,8),1,1,s.mat('#0c0606')),s.limb((-2,-4,8),(2,-13,8),1,1,s.mat('#0c0606')))),
 p_bossd=(7,lambda s:(skull(s,0,-3,.95),[s.cone(2.2,.4,8,s.mat('#e0a830',spec=.9,emis=.12),(x,8,3),rz=-x*2) for x in(-7,0,7)],s.box((9,1.6,2),s.mat('#c08a20',spec=.9),(0,6,4)))),
 p_mf=(7,lambda s:(s.box((10,6,6),s.mat('#6a4424','planks',3,1),(0,-6,0),rx=14,rd=1),s.box((10.4,1.2,6.4),s.mat(BRZ,spec=.8),(0,-1,0),rx=14),[s.ell(1.8,s.mat('#ffe080',emis=1),p) for p in((-6,5,4),(0,9,3),(6,5,4),(-2,3,6),(4,12,2))])),
 p_gf=(7,lambda s:[s.cyl(5.4,1.1,s.mat('#e0a830',spec=1,emis=.12),(x,y,z),rx=66,rz=r) for x,y,z,r in((-6,-10,0,8),(5,-9,1,-6),(0,-4,3,4),(-5,2,1,-10),(5,3,2,12),(0,9,4,0))]),
 p_res=(5,lambda s:(shieldi(s,0,0,1.25,'#3a3a4a'),[s.ell(2.3,s.mat(c,emis=.85),(6.5*sin(a),6.5*cos(a),4)) for a,c in((0,'#ff7a24'),(1.57,'#7cc8ff'),(3.14,'#8cd038'),(4.71,'#b860e8'))])),
 p_reg=(6,lambda s:(X_heart(s,'#b02a22'),[s.ell((1.6,4.4,1),s.mat('#7cc040',emis=.3),(x,y,7),rz=r) for x,y,r in((9,9,-40),(12,3,-80),(-9,10,40))],s.limb((4,-4,8),(10,8,8),.8,.6,s.mat('#5a8a30')))),
 p_ail=(6,lambda s:(flame(s,-8,-13,20),drop(s,8,-8,1.5,'#8ad030'),[s.box((.9,7,.9),s.mat('#b8e8ff',emis=.6),(4,9,1),rz=a) for a in(0,60,120)])),
 p_pet=(3,lambda s:(s.push((0,-2,0),sc=1.05),wolf(s,'#6a7484'),s.pop())),
 p_e1=(1,lambda s:(s.arc(15,2.4,1.7,.05,s.mat('#d02018',emis=.6),(0,0,0),rz=40),drop(s,1,-6,1.7,'#d02018'))),
 p_e7=(7,lambda s:(s.ell(5.6,s.mat('#ffe080',emis=1)),[s.cone(1.6,.2,8,s.mat('#ffd050',emis=.85),(8.4*sin(a),8.4*cos(a),0),rz=-math.degrees(a)) for a in np.arange(0,6.2,.785)])),
 # the large ones
 n_e0=(0,lambda s:(s.box((13,3.4,5),s.mat('#7a7872','crack',3,1),(0,-10,0),rz=8,rd=1),wp(s,'sword',0,4,-62,1.05),[s.ell(1,s.mat('#ffe8a0',emis=1),p) for p in((-2,-4,6),(3,-1,6),(7,-5,6),(-6,-1,5))])),
 n_e1=(1,lambda s:(s.push((0,2,0),rz=90,sc=.95),hand(s,'#b89a84'),s.pop(),wp(s,'dagger',2,9,250,1),drop(s,4,-9,1.2,'#d02018'),drop(s,-3,-14,.7,'#d02018'))),
 n_e2=(2,lambda s:(s.push((0,-6,0),sc=.8),skull(s,0,0,1,'#3a3230'),s.pop(),flame(s,-6,0,14),flame(s,0,2,20),flame(s,6,0,14))),
 n_e3=(3,lambda s:([s.cry(3.4,22-abs(i)*4,3,s.mat('#8ac8f0',emis=.3,spec=1),(i*6,-14,abs(i)),rz=-i*9,n=5) for i in(-2,-1,0,1,2)],s.push((0,-3,7),sc=.5),skull(s,0,0,1,'#d8ecf8'),s.pop())),
 n_e4=(4,lambda s:(wp(s,'axe',0,-6,0,.95),boltz(s,((-12,18),(-6,9),(-9,6),(0,2)),'#e0e6ff',1.6),boltz(s,((12,17),(7,9),(9,6),(1,2)),'#e0e6ff',1.6))),
 n_e5=(5,lambda s:(skull(s,0,0,1.15,'#4a3060'),[s.ell((3,3.2,3),s.mat('#e090ff',emis=1),(q*3.7,1.2,6.2)) for q in(-1,1)],s.arc(17,1.3,2.4,.05,s.mat('#b050f0',emis=.8),(0,0,-3),rz=200))),
 n_e6=(6,lambda s:(snake(s,'#5a8a28',.95),drop(s,11,-9,1,'#a0f040'))),
 n_e7=(7,lambda s:(shieldi(s,0,-3,1.05,'#b88a30'),[s.limb((9*sin(a),9*cos(a)-1,-2),(18*sin(a),18*cos(a)-1,-2),1.3,.3,s.mat('#ffe080',emis=1)) for a in(-1.2,-.6,0,.6,1.2)])),
 n_stone=(0,lambda s:(s.box((9,5,6),s.mat('#74726c','crack',4,1),(0,-11,0),rd=2),s.box((7,4.4,5),s.mat('#86847c','crack',4,1),(1,-2,0),rz=6,rd=2),s.box((5.2,3.8,4.4),s.mat('#74726c','crack',4,1),(-1,6,0),rz=-7,rd=2),s.box((3,2.8,3),s.mat('#908e84','crack',4,1),(0,12.4,0),rd=1.6))),
 n_wind=(4,lambda s:[s.arc(r,1.5,a,.15,s.mat('#d8e4f0',emis=.6),(x,y,0),rz=rz) for r,a,x,y,rz in((7,2.3,3,9,-10),(9,2.2,-2,-1,170),(6,2.4,6,-9,-20))]+[s.limb((-17,y,0),(x,y,0),1.3,1.3,s.mat('#d8e4f0',emis=.6)) for y,x in((2,2),(-10,-1),(8,-6))]),
 n_eye=(7,lambda s:(s.push((0,-1,0),sc=1.1),eye1(s,'#ffb020'),s.pop(),[s.limb((11*sin(a),7*cos(a)+3,0),(17*sin(a),14*cos(a)+3,0),1,.3,s.mat('#ffd060',emis=.8)) for a in(-.9,-.45,0,.45,.9)])),
 n_butcher=(1,lambda s:(s.box((11,4,7),s.mat('#5a3a22','planks',3,1),(0,-12,0),rx=16,rd=1),wp(s,'axe',1,2,162,1.15),drop(s,-8,-9,.7,'#d02018'))),
 n_verse=(5,lambda s:(s.box((9,12,1.6),s.mat('#c8b48a','fur',3,.4),(0,0,0),rz=-6,rd=1),[s.limb((-5+q,8-i*4.4,3),(3+q,7.4-i*4.4,3),.8,.8,s.mat('#7a30b0',emis=.6)) for i in range(5) for q in(0,1.5)],s.cyl(2,10.5,s.mat('#7a5530'),(1.2,12.6,0),rz=84),s.cyl(2,10.5,s.mat('#7a5530'),(-1.2,-12.6,0),rz=84))),
 n_burst=(2,lambda s:(skull(s,0,0,.8,'#e0c8a0'),[s.cone(2.6,.2,11,s.mat('#ff6a20',emis=.9),(12*sin(a),12*cos(a),-3),rz=-math.degrees(a)) for a in np.arange(.2,6.4,.62)])),
 n_kennel=(3,lambda s:(s.push((-8,-3,2),ry=24,sc=.7),wolf(s),s.pop(),s.push((8,-3,2),ry=-24,sc=.7),wolf(s,'#5a6474'),s.pop(),s.arc(8,1.8,1.3,.4,s.mat(BRZ,spec=.8),(0,9,0),rz=0))),
 n_over=(1,lambda s:(s.cone(8,4,10,s.mat('#c89a40',spec=.9),(0,0,0),rx=180),s.cyl(1.6,4,s.mat('#c89a40',spec=.9),(0,-10,0)),s.cyl(5.4,1,s.mat('#c89a40',spec=.9),(0,-15,0)),s.ell((8.4,2.4,7),s.mat('#c01c14',emis=.4,spec=1),(0,7,0)),drop(s,-9,-1,.9,'#d02018'),drop(s,9,-4,1.1,'#d02018'))),
 n_wall=(1,lambda s:([s.box((3,11,2),s.mat('#5a3a22','planks',3,1),(x,-2,-4),rd=.6) for x in(-14,-7,0,7,14)],s.push((0,-3,2),sc=.95),shieldi(s,0,0,1.1,'#7a2018'),s.pop(),wp(s,'sword',10,2,-18,.75))),
 n_trophy=(7,lambda s:(s.box((10,12,1.6),s.mat('#5a3a22','planks',3,1),(0,-2,-3),rd=4),skull(s,0,-1,.9),[s.arc(9,1.5,1.2,.4,s.mat('#d8c8a0'),(q*9,5,0),rz=q*-60) for q in(-1,1)])),
 n_passing=(4,lambda s:(fig(s,dict(HERO['dagger'],cape='#4a4458'),'walk',.12,.56,-18,70),wp(s,'dagger',12,3,-90,.8),[s.limb((-19,y,0),(-9,y,0),1,.3,s.mat('#d8e4f0',emis=.8)) for y in(-9,-2,5)])),
 n_hoard=(7,lambda s:([s.cyl(4.6,1,s.mat('#e0a830',spec=1,emis=.12),(x,y,z),rx=70,rz=r) for x,y,z,r in((-9,-12,0,6),(0,-12,2,-8),(9,-12,0,4),(-5,-8,3,-6),(5,-8,3,9),(0,-4,5,0))],s.push((0,6,3),sc=.62),eye1(s,'#40d060'),s.pop())),
 n_cup=(2,lambda s:(s.arc(12,4.2,1.25,.02,s.mat('#c8b48a','fur',3,.6),(6,8,0),rz=128),s.tor(4.2,1.1,s.mat(BRZ,spec=.9),(9,8,2),rx=70),[s.ell(r,s.mat('#fff0c8',emis=.3),p) for p,r in(((9,11,3),3),((5,12,2),2.2),((13,11,2),2))])),
 n_twice=(5,lambda s:(s.cyl(11,6,s.mat('#6a3a20','planks',3,1),(0,-6,0),rx=20),s.cyl(11.4,1,s.mat('#d8c8a0'),(0,.6,1),rx=20),[s.limb((q*5,4,6),(q*13,16,2),1.4,1.4,s.mat('#a08050')) for q in(-1,1)],[s.ell(2.6,s.mat('#e0d0b0'),(q*5,4,6)) for q in(-1,1)])),
 n_tight=(7,lambda s:([s.limb((x,-15,0),(x,15,0),.8,.8,s.mat('#e8cf9a',emis=.25)) for x in(-10,-5,0,5,10)],[s.limb((-13,y,2),(13,y,2),1.5,1.5,s.mat(c,emis=.4)) for y,c in((-9,'#c02820'),(-4,'#5c8cff'),(1,'#e0a830'),(6,'#b050f0'))],s.cyl(1.6,16,s.mat('#6a4a30'),(0,16,1),rz=90))),
 # the middle of the web
 n_m0=(5,lambda s:([s.ell((7,5.4,4),s.mat(c,'fur',2,.4),(x,y,z)) or s.cone(2.2,.3,6,s.mat(c),(x+q*3,y-6,z),rz=180-q*20) for x,y,z,c,q in((-6,6,0,'#c8b48a',-1),(6,-1,3,'#8a60c0',1))],[s.limb((-9.5+i*3.4,6,4.4),(-8+i*3.4,6,4.4),1,1,s.mat('#3a2a1a')) for i in range(3)],[s.limb((2.5+i*3.4,-1,7.4),(4+i*3.4,-1,7.4),1,1,s.mat('#e8c8ff',emis=.8)) for i in range(3)])),
 n_m1=(7,lambda s:(s.arc(12,4.2,1.25,.02,s.mat('#c8b48a','fur',3,.6),(6,8,0),rz=128),s.tor(4.2,1.1,s.mat(BRZ,spec=.9),(9,8,2),rx=70),[drop(s,x,y,k,c) for x,y,k,c in((-9,-9,.9,'#ffd23c'),(-3,-13,.7,'#5c8cff'),(4,-10,.8,'#ea2a2a'),(10,-13,.6,'#8ae028'))])),
 n_m2=(0,lambda s:(wp(s,'sword',-1,1,-38,1.0),wp(s,'axe',1,1,38,.95),s.push((0,-9,5),sc=.5),hand(s,'#c0a088'),s.pop())),
 n_m3=(1,lambda s:([s.arc(9,1.7,1.5,.1,s.mat(c,emis=.5),(x,y,z),rz=r) for c,x,y,z,r in(('#d02018',-4,4,0,20),('#ffe0a0',4,-4,2,200),('#d02018',-4,-6,1,140),('#ffe0a0',5,6,3,320))],s.push((0,0,6),sc=.55),X_heart(s,'#d02820'),s.pop())),
 n_m4=(7,lambda s:([s.box((3.4,2.6,5),s.mat('#7c7a72','crack',4,1),(12*sin(a),12*cos(a),0),rz=-math.degrees(a),rd=.8) for a in np.arange(0,6.2,.628)],s.ell((8.6,8.6,1.5),s.mat('#2a4a8a',emis=.25,spec=1),(0,0,-3)),[s.ell(1.3,s.mat('#fff4c0',emis=1),p) for p in((-3,2,0),(3,4,0),(0,-3,0),(5,-2,0),(-5,-3,0))])),
 n_g0=(6,lambda s:([s.limb((x,-16,z),(x*1.12,14-abs(x)*.5,z),1.3,.5,s.mat('#5a7a34' if n%2 else '#466428')) for n,(x,z) in enumerate(((-14,3),(-9,5),(-4,2),(1,6),(6,3),(11,5),(15,2)))],[s.ell((2.2,1.7,2),s.mat('#ffd040',emis=1),(q*4,2,1)) for q in(-1,1)],wp(s,'dagger',9,-3,-60,.85))),
 n_g1=(1,lambda s:([s.push((x,y,z),sc=.44) or skull(s,0,0,1,c) or s.pop() for x,y,z,c in((-11,5,-2,'#8a8074'),(11,5,-2,'#8a8074'),(-8,-10,0,'#a09484'),(8,-10,0,'#a09484'),(0,12,-3,'#8a8074'))],wp(s,'axe',0,0,0,.95))),
 n_g2=(4,lambda s:(wp(s,'sword',-7,1,-16,.95),s.ell((6,6,5),s.mat('#7a90ff',emis=.7,spec=1),(8,3,2)),[s.arc(9.5,1.2,1.2,.1,s.mat('#d8e0ff',emis=.8),(8,3,1),rz=i*180+30) for i in range(2)])),
 n_g3=(2,lambda s:(s.push((0,3,-2),sc=1.05),skull(s,0,0,1.15,'#9ab0c4'),s.pop(),[s.arc(8,2,1.2,.5,s.mat('#c8b890'),(q*9,8,-1),rz=q*-50) for q in(-1,1)],wp(s,'sword',2,-9,180,.7))),
 # the bargains
 o_hands=(1,lambda s:(s.push((0,-1,0),sc=1.05),s.box((7,5.4,5),s.mat('#c0a088','fur',2,.4),(0,1,0),rd=2.4),[s.box((1.6,3,2.4),s.mat('#c0a088','fur',2,.4),(-5+i*3.4,4,4.6),rd=1.2) for i in range(4)],s.cyl(5,6,s.mat('#6a4a30','fur',2,.6),(0,-10,0)),s.tor(5.4,1.2,s.mat(BRZ,spec=.9),(0,-6,0)),s.pop())),
 o_glass=(3,lambda s:(s.cry(5,34,1.6,s.mat('#c8ecff',emis=.35,spec=1),(0,-9,0),rz=0,n=4),s.box((8,1.4,2),s.mat('#c89a40',spec=.9),(0,-9,1)),s.limb((-3,8,3),(3,2,3),.7,.7,s.mat('#ffffff',emis=1)),s.limb((3,2,3),(-2,-4,3),.7,.7,s.mat('#ffffff',emis=1)))),
 o_blunt=(0,lambda s:(s.push((0,0,0),rz=-32),s.box((10,6,6),s.mat('#7a7a7e','crack',4,1),(0,8,0),rd=1.4),s.cyl(1.9,13,s.mat('#6a4a30'),(0,-7,0)),s.pop())),
 o_paid=(1,lambda s:(s.push((0,-2,0),sc=1),hand(s,'#b89a84'),s.pop(),s.cyl(4.6,1,s.mat('#e0a830',spec=1,emis=.15),(0,-6,4),rx=88),drop(s,-7,-15,.9,'#d02018'),drop(s,7,-13,.8,'#d02018'))),
 o_words=(5,lambda s:(s.ell((10,5,5),s.mat('#a83a30','fur',2,.4),(0,-2,0)),s.ell((7.4,2,3),s.mat('#180808'),(0,-2,4)),[s.arc(6+i*4.4,1.3,.8,.1,s.mat('#d890ff',emis=.8),(0,3,0)) for i in range(3)])),
 o_dry=(6,lambda s:(s.arc(12,4,1.25,.02,s.mat('#8a8074','crack',3,1),(6,8,0),rz=128),s.tor(4,1,s.mat('#6a5a48'),(9,8,2),rx=70),X_heart(s,'#b02a22') if 0 else s.ell((2.6,2.8,2.4),s.mat('#c02820',emis=.4,spec=1),(-7,-9,5)),s.limb((-14,-14,6),(14,14,6),1.1,1.1,s.mat('#c0b090',emis=.3)))),
 heart=(7,lambda s:(s.box((13,11,6),s.mat('#77736a','crack',4,1),(0,0,-3),rd=2),s.box((14.4,2.2,7),s.mat('#5e5a54','crack',4,1),(0,-12,-3),rd=1),[s.limb(a,b,1.5,1.5,s.mat('#ffc850',emis=.95)) for a,b in(((0,-8,4),(0,8,4)),((0,8,4),(-6,2,4)),((0,8,4),(6,2,4)),((-6,-8,4),(6,-8,4)))])),
 # how it splits: a few plain signs
 t_many=(0,lambda s:dots(s,((-10,-8),(0,-10),(10,-8),(-6,2),(6,2),(0,12),(-13,9),(13,9)),GC,2.7)),
 t_one=(0,lambda s:(s.ell((8,8,6),s.mat(GC,'none',emis=.4,spec=1)),s.tor(14,1.3,s.mat(GC,emis=.35),rx=90))),
 t_wide=(0,lambda s:[way(s,a,5,15,GC) for a in np.arange(.785,6.9,1.571)]),
 t_tight=(0,lambda s:[way(s,a,16,6,GC) for a in np.arange(.785,6.9,1.571)]),
 t_quick=(0,lambda s:[(s.limb((x,11,0),(x+8,0,0),1.7,1.7,s.mat(GC,emis=.5)),s.limb((x+8,0,0),(x,-11,0),1.7,1.7,s.mat(GC,emis=.5))) for x in(-12,-4,4)]),
 t_long=(0,lambda s:(s.fru(8,1,9,s.mat(GC,emis=.2),(0,3,0)),s.fru(1,8,9,s.mat(GC,emis=.2),(0,-9,0)),[s.cyl(10,1.4,s.mat('#c89a50',spec=.8),(0,y,0)) for y in(-12,13)])),
 t_walk=(0,lambda s:[(s.push((x,y,0),rz=-12),s.ell((3,5,2),s.mat(GC,emis=.4),(0,2,0)),s.ell((2.4,2.4,2),s.mat(GC,emis=.4),(0,-6,0)),s.pop()) for x,y in((-6,-6),(6,5))]),
 t_heavy=(0,lambda s:(s.push((0,2,0),rz=0),s.box((9,5.4,5),s.mat('#c8b890','crack',4,1,.1),(0,6,0),rd=1.4),s.cyl(1.7,11,s.mat('#8a6a40'),(0,-6,0)),s.pop())),
 t_after=(0,lambda s:(flame(s,-8,-13,17,GC),flame(s,8,-13,17,GC),flame(s,0,-13,27,GC),s.box((15,1.2,2),s.mat(GC,emis=.35),(0,-15,0)))),
 t_guard=(0,lambda s:shieldi(s,0,0,1.35,'#8a7a50')),
 t_pierce=(0,lambda s:(s.limb((0,-16,0),(0,12,0),1.5,1.5,s.mat(GC,emis=.45)),s.cry(4,8,2,s.mat(GC,emis=.5),(0,14,0),n=4),[s.limb((-10,y,0),(-3.4,y,0),1.3,1.3,s.mat(GC,emis=.35)) for y in(-6,3)],[s.limb((3.4,y,0),(10,y,0),1.3,1.3,s.mat(GC,emis=.35)) for y in(-6,3)])),
 t_cold=(0,lambda s:[s.limb((-14*sin(a),-14*cos(a),0),(14*sin(a),14*cos(a),0),1.4,1.4,s.mat(GC,emis=.5)) for a in(0,1.047,2.094)]+[s.limb((9*sin(a),9*cos(a),0),(9*sin(a)+5*sin(a+q),9*cos(a)+5*cos(a+q),0),1.1,.9,s.mat(GC,emis=.5)) for a in np.arange(0,6.2,1.047) for q in(-.9,.9)]),
)
EL2=dict(t_=0)
A=bake.At(1024,'ico2')
for k,(e,f) in K2.items():A.L.append(('k_'+k,ico(e,f),22,22));print(k,flush=True)
A.save();o=bake.O+'atlas.json';K=json.load(open(o));K.update(bake.J);json.dump(K,open(o,'w'),separators=(',',':'))
