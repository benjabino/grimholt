"""Ability icons: small dark reliefs, each its own scene, lit in the colour of its element."""
import sys;sys.argv=[sys.argv[0],'x']
from gore import *
import px,bake,json,os,extra_lib as X
EC=['#aeb8c4','#c8281c','#ff7a24','#7cc8ff','#9aa8ff','#b860e8','#8cd038','#f0b840']
def flame(s,x,y,h,c='#ff7a20',z=0):s.cone(h*.24,.3,h,s.mat(c,emis=.8),(x,y,z));s.cone(h*.13,.2,h*.6,s.mat('#ffe080',emis=1),(x,y,z+h*.2))
def boltz(s,pts,c,r=1.3):
    for a,b in zip(pts,pts[1:]):s.limb((*a,2),(*b,2),r,r*.8,s.mat(c,emis=.95))
def skull(s,x=0,y=0,k=1,c=BONE):
    with s.push((x,y,0),sc=k):b=s.mat(c,'fur',2,.6);s.ell((8,8.4,8),b,(0,2,0));s.box((5,3.6,4),b,(0,-6,3),rd=1.4);d=s.mat('#120d0c');[s.ell((2.6,2.8,2),d,(q*3.2,1,6.6)) for q in(-1,1)];s.ell((1.2,1.8,1.4),d,(0,-2.6,7.4));[s.box((.4,1.8,.8),d,(q,-7,7)) for q in(-3,-1,1,3)]
def wp(s,w,x=0,y=0,rz=0,k=1,t=1,c=None):
    L=dict(sword=14,axe=12,dagger=5,claw=5,bow=0,xbow=5,staff=12,wand=6)[w]
    with s.push((x,y,0),rz=rz,sc=k):
        with s.push((0,-L,0),ry=90 if w=='bow' else 0):weapon(s,w,t,c)
def shieldi(s,x=0,y=0,k=1,c='#6a2420'):
    with s.push((x,y,0),sc=k):s.cyl(10,1,s.mat(c,'planks',3,.7),rx=90);s.tor(10,1.1,s.mat(BRZ,spec=.8),rx=90);s.ell((3.2,3.2,2.4),s.mat(STEEL,spec=.9),(0,0,1.6));[s.ell(1,s.mat(BRZ,spec=.8),(7*sin(a),7*cos(a),1.4)) for a in np.arange(0,6.2,.785)]
import numpy as np
def arrow(s,x,y,rz,k=1,c=STEEL):
    with s.push((x,y,0),rz=rz,sc=k):s.cyl(.6,11,s.mat('#7a5a38'),(0,-2,0));s.cry(2,5,1.4,s.mat(c,spec=.9),(0,9,0),n=4);[s.blade(1.4,5,.3,3,s.mat('#8a2a20'),(q*.8,-13,0),rz=-q*14) for q in(-1,1)]
def wolf(s,c='#7a8696',eye='#9ae0ff'):
    f=s.mat(c,'thatch',2,1);s.ell((9,9,9),f,(0,1,-2),k=2);s.cone(5.4,3,11,f,(0,-1,3),rx=98,k=2);s.ell((2,1.5,1.4),s.mat('#0e0c0c'),(0,0,15));[s.cone(3,.4,9,f,(q*6,7,-2),rz=-q*14) for q in(-1,1)];[s.ell((1.4,1,1.4),s.mat(eye,emis=1),(q*3.6,3.6,6)) for q in(-1,1)];[s.cone(.9,.1,4,s.mat(BONE),(q*2,-2.4,12),rx=176) for q in(-1,1)]
def ring(s,c,R=13,r=1.2,rx=60,y=0,e=.8):s.tor(R,r,s.mat(c,emis=e),(0,y,0),rx=rx)
def spikes(s,c,e,n=5,h=20):m=s.mat(c,'none' if e>.1 else 'crack',4,1,e,1);[s.cry(3,h*(1-abs(i-n//2)*.2),2,m,((i-n//2)*6.4,-13,0),rz=-(i-n//2)*9,n=5) for i in range(n)]
def drop(s,x,y,k,c):s.ell((3*k,3.2*k,3*k),s.mat(c,spec=1,emis=.2),(x,y,2));s.cone(2.6*k,.2,6*k,s.mat(c,spec=1,emis=.2),(x,y+1.4*k,2))
def fig(s,G,an='atk',ph=.5,k=.56,y=-19,ry=20):
    with s.push((0,y,0),sc=k,ry=ry):human(s,G,an,ph)
def snake(s,c,k=1):
    m=s.mat(c,'shingle',2.4,1,.15,.7)
    for i in range(26):t=i/25;a=t*8.2;r=13-t*8;s.ell((2+1.6*sin(t*pi),)*3,m,(r*sin(a)*k,(-9+t*20)*k,r*cos(a)*.6),k=1.4)
    s.ell((4,3,5),m,(1,12,5),k=1);[s.ell(.9,s.mat('#ffe060',emis=1),(q*1.8+1,13.6,9)) for q in(-1,1)]
def swirl(s,c,n=3):
    for j in range(n):
        for i in range(14):t=i/13;a=j*6.283/n+t*3.4;r=2+t*13;s.ell(2.6*(1-t)+.7,s.mat(c,emis=.9),(r*sin(a),r*cos(a)*.62,2),k=1)
    s.ell(4,s.mat('#0a060e'),(0,0,3))
def meteorz(s,x,y,k):
    with s.push((x,y,0),sc=k):s.ell(6,s.mat('#4a342c','crack',4,1,.02),(0,0,2));[s.cone(4-i,.3,17-i*2,s.mat(['#ff5a14','#ff9a30','#ffe080'][i],emis=.9),(1,1,-i),rz=-40) for i in range(3)]
def cloud(s,c,e=.25):
    for i,(x,y,r) in enumerate(((-8,-4,7),(0,-2,9),(8,-5,7),(-4,4,6),(5,4,6.5),(0,9,4.6))):s.ell(r,s.mat(c,'fur',4,1,e),(x,y,0),k=2)
W,SO,RO,AR=HERO['axe'],HERO['staff'],HERO['dagger'],HERO['bow']
GH=dict(HERO['sword'],armor='#d8a840',cloth='#c89030',cape='#8a5a18',fur='#e0c070')
D=dict(harvest=(1,lambda s:(s.arc(15,2.6,2.0,.05,s.mat('#c01c14',emis=.6),(0,-1,-3),rz=30),s.arc(11,1.6,1.7,.05,s.mat('#ff6a50',emis=.8),(0,-1,-2),rz=40),wp(s,'axe',1,0,-34,1.15),[drop(s,x,y,k,'#c02018') for x,y,k in((13,-8,.6),(9,-14,.45),(-14,8,.45))])),skull=(1,lambda s:(skull(s,0,-3,1.3),wp(s,'axe',4,10,-160,.9))),ragna=(2,lambda s:(fig(s,W,'atk',.2,.5,-10),spikes(s,'#ff6a1c',.6,5,12))),
 sunder=(7,lambda s:(wp(s,'sword',-3,-2,-40,.8),[s.arc(13+i*3.4,1.5,.9,.1,s.mat('#ffd060',emis=.9),(-4,-4,2-i),rz=-45) for i in range(3)])),shieldw=(7,lambda s:[shieldi(s,10*sin(a),9*cos(a)-1,.78,'#8a6a20') for a in(0,2.09,4.19)]),einher=(7,lambda s:(fig(s,GH,'atk',.18,.62,-20),ring(s,'#ffd060',13,1,80,-15))),
 verdict=(4,lambda s:(boltz(s,((3,18),(-4,6),(3,3),(-3,-10)),'#d8e0ff',2),spikes(s,'#5a5648',0,5,9),wp(s,'sword',9,-2,8,.62))),fissure=(4,lambda s:(spikes(s,'#5a5648',0,5,16),boltz(s,((-15,-12),(-6,-7),(0,-13),(7,-6),(16,-12)),'#c0ccff',1.6))),stride=(4,lambda s:(fig(s,W,'walk',.1,.56,-18,60),boltz(s,((-16,12),(-8,6),(-14,2),(-6,-6)),'#c0ccff'),boltz(s,((-17,-2),(-10,-6),(-14,-10),(-8,-15)),'#8090ff'))),
 lances=(2,lambda s:[(s.cry(2.4,15,4,s.mat('#ffb040',emis=.8),(x,y,2),rz=-42,n=4),flame(s,x-3,y-6,9,z=-2)) for x,y in((-8,-1),(0,-5),(-2,5))]),cinder=(2,lambda s:[flame(s,x,-15,h) for x,h in((-13,20),(-6,28),(1,24),(8,30),(14,19))]),muspel=(2,lambda s:(meteorz(s,-6,-7,1.2),meteorz(s,9,4,.7),meteorz(s,-10,11,.5))),
 shards=(3,lambda s:[s.cry(2.6,16,5,s.mat('#a8e0ff',emis=.4,spec=1),(8*sin(a)*.6,-8,2),rz=-math.degrees(a),n=5) for a in(-.9,-.45,0,.45,.9)]),nova=(3,lambda s:([s.cry(2.4,14,3,s.mat('#a8e0ff',emis=.45,spec=1),(4*sin(a),4*cos(a),0),rz=-math.degrees(a),n=5) for a in np.arange(0,6.2,.785)],s.ell(5,s.mat('#e0f6ff',emis=.8),(0,0,2)))),fimbul=(3,lambda s:(fir_(s),[s.cry(1,2,2,s.mat('#ffffff',emis=1),p,n=4) for p in((-13,10,4),(12,12,4),(-14,-4,4),(14,-1,4),(-6,15,4))])),
 hex=(5,lambda s:(skull(s,0,0,1,'#b8a0c8'),boltz(s,((-17,12),(-10,6),(-13,1),(-8,-6)),'#d890ff'),boltz(s,((17,10),(10,5),(14,-2),(8,-8)),'#d890ff'))),maelst=(5,lambda s:swirl(s,'#b050f0')),serpent=(5,lambda s:snake(s,'#8a48c0')),
 shadow=(5,lambda s:([fig(s,dict(RO,cloth=c,cape=c),'atk',.45,.52,-18+i*0,60) if i==2 else s.ell((4,11,2),s.mat(c),(-12+i*6,0,-6)) for i,c in enumerate(('#2a1838','#4a2868','#3a3440'))])),twin=(5,lambda s:(s.push((-7,0,-4)),fig(s,dict(RO,cloth='#7a40b0',cape='#5a2890',eyes='#e0a0ff'),'atk',.2,.54,-18),s.pop(),s.push((6,0,3)),fig(s,RO,'atk',.2,.54,-18),s.pop())),mark=(5,lambda s:(skull(s,0,0,.8,'#c8b0d8'),ring(s,'#c860ff',14,1.3,90),[s.cry(1.4,6,3,s.mat('#d880ff',emis=.9),(14*sin(a),14*cos(a),0),rz=-math.degrees(a),n=4) for a in(0,1.57,3.14,4.71)])),
 viper=(6,lambda s:(wp(s,'claw',0,-3,-24,1.7,c='#a8d060'),drop(s,-9,-6,.9,'#8ad030'),drop(s,9,-11,.7,'#8ad030'))),miasma=(6,lambda s:(cloud(s,'#5a8a28'),skull(s,0,0,.6,'#c0d890'))),plague=(6,lambda s:([drop(s,12*sin(a),12*cos(a)-2,.8,'#8ad030') for a in np.arange(0,6.2,1.05)],s.ell(7,s.mat('#6aa828','fur',3,1,.3),(0,-1,0)),s.ell(3,s.mat('#e0ff80',emis=.9),(0,-1,6)))),
 knives=(0,lambda s:[wp(s,'dagger',8*sin(a),8*cos(a)-5,-math.degrees(a),.95) for a in(-1.3,-.65,0,.65,1.3)]),vortex=(0,lambda s:([wp(s,'dagger',9*sin(a),9*cos(a),-math.degrees(a)-80,.85) for a in np.arange(0,6.2,1.05)])),cuts=(0,lambda s:[s.arc(20,1.5,.7,.05,s.mat(c,emis=.8),(x,y-14,z),rz=r) for x,y,z,r,c in((0,0,2,20,'#e8eef8'),(4,-4,1,-34,'#c83020'),(-4,4,0,60,'#aeb8c4'),(2,6,3,-70,'#e8eef8'))]),
 split=(0,lambda s:[arrow(s,6*sin(a),6*cos(a)-5,-math.degrees(a),1) for a in(-.7,-.35,0,.35,.7)]),arain=(0,lambda s:[arrow(s,x,y,180-14,.85) for x,y in((-11,4),(-4,-3),(3,6),(10,-1),(0,13))]),valk=(7,lambda s:(s.cyl(1,17,s.mat('#c89030',spec=.8),(-2,-2,0),rz=-45),s.cry(4,11,4,s.mat('#ffd868',emis=.6,spec=1),(9,9,1),rz=-45,n=4),[s.blade(3,13-i*2,.6,8,s.mat('#fff0c0',emis=.4),(-3-i*2,-3-i*2,-2),rz=30+i*22) for i in range(3)],[s.blade(3,13-i*2,.6,8,s.mat('#fff0c0',emis=.4),(-3-i*2,-3-i*2,-2),rz=-120-i*22) for i in range(3)])),
 bomb=(2,lambda s:(s.ell(9,s.mat('#34302e','fur',3,.6,0,.7),(0,-3,0)),s.cyl(3,2,s.mat(BRZ,spec=.8),(0,6,0)),s.limb((0,8,0),(6,13,0),.8,.8,s.mat('#a08a60')),flame(s,7,12,8))),impale=(0,lambda s:spikes(s,'#7a828c',0,5,26)),mines=(2,lambda s:[(s.ell(5,s.mat('#34302e',spec=.7),(x,y,0)),[s.cone(1,.1,4,s.mat(STEEL,spec=.8),(x+4.4*sin(a),y+4.4*cos(a),0),rz=-math.degrees(a)) for a in np.arange(0,6.2,1.05)],s.ell(1.6,s.mat('#ff7a24',emis=1),(x,y,5))) for x,y in((-8,-7),(8,-6),(0,7))]),
 fenrir=(3,lambda s:wolf(s)),raven=(5,lambda s:(s.push((0,0,0),rx=60,sc=1.5),X.raven(s,0),s.pop())),snare=(6,lambda s:(s.push((0,-14,0),sc=1.15),X.root(s),s.pop(),[s.ell(1.6,s.mat('#c0f050',emis=.9),p) for p in((-8,-2,8),(7,3,8),(0,10,6))])),
 # keystones
 frenzy=(1,lambda s:(skull(s,0,0,1.1),[drop(s,x,y,k,'#d02a1e') for x,y,k in((-12,-6,1),(12,-4,1.1),(-9,11,.7),(9,12,.7))])),unbroken=(7,lambda s:(shieldi(s,0,0,1.3,'#8a6a20'),wp(s,'sword',0,2,180,.7))),static=(4,lambda s:(X_heart(s,'#4a58c0'),boltz(s,((-3,16),(2,5),(-4,1),(3,-11)),'#f0f4ff',1.4))),kindle=(2,lambda s:(skull(s,0,-6,.85),[flame(s,x,0,h,z=-4) for x,h in((-7,18),(0,24),(7,17))])),shatter=(3,lambda s:[s.box((r,r,r),s.mat('#8fd0f8',spec=1,emis=.2),p,rx=i*37,ry=i*51,rz=i*23) for i,(r,p) in enumerate(((5,(0,0,0)),(3.4,(-10,7,0)),(3.4,(10,6,0)),(3,(-9,-9,0)),(3.2,(9,-9,0)),(2.4,(0,13,0)),(2.4,(1,-14,0))))]),echo=(5,lambda s:[s.arc(6+i*5,1.3,1.1,.3,s.mat('#c070f0',emis=.9-.2*i),(q*(-1),0,0),rz=-90*q) for i in range(3) for q in(-1,1)]),
 firstb=(5,lambda s:(wp(s,'dagger',0,0,180,1.7,c='#c8a0e0'),drop(s,0,-13,1,'#d02a1e'))),contag=(6,lambda s:[skull(s,x,y,k,'#b8d078') for x,y,k in((0,5,.75),(-9,-7,.55),(9,-7,.55))]),dance=(0,lambda s:(fig(s,RO,'atk',.5,.5,-16,30),[wp(s,'dagger',14*sin(a),13*cos(a)-1,-math.degrees(a),.5) for a in(.6,1.6,2.6,3.7,4.7,5.7)])),skyfall=(0,lambda s:(wp(s,'bow',-4,-5,-10,.62),[arrow(s,x,y,165,.7) for x,y in((4,8),(10,1),(12,13))])),demol=(2,lambda s:(s.push(sc=1.2),s.ell((6,9,6),s.mat('#5a3a20','planks',3,1),(0,-2,0)),[s.tor(5.6,.8,s.mat('#5c5a58',spec=.7),(0,y,0)) for y in(-7,3)],s.pop(),flame(s,0,8,11))),pack=(3,lambda s:(s.push((0,3,-2),sc=.9),wolf(s),s.pop(),s.push((-9,-7,3),sc=.55),wolf(s,'#5a6474'),s.pop(),s.push((9,-7,3),sc=.55),wolf(s,'#5a6474'),s.pop())))
def fir_(s):
    m=s.mat('#c8dcec','leaf',3,.6)
    s.cyl(1.6,4,s.mat('#4a3628'),(0,-14,0));[s.fru(12-i*3,1,11,m,(0,-12+i*7,0)) for i in range(4)]
def X_heart(s,c):h=s.mat(c,'crack',4,1,.1,.6);s.ell((8,8.6,7),h,(-5,3,0),k=3);s.ell((8,8.6,7),h,(5,3,0),k=3);s.cone(2,9.6,10,h,(0,-13,0),k=4)
def eyei(s):s.ell((14,8,5),s.mat('#c8bca0','fur',3,.4));s.ell((6,6,4),s.mat('#c87a24',emis=.35,spec=1),(0,0,3.6));s.ell((1.6,5,2),s.mat('#0c0808'),(0,0,6.6));[s.arc(16,1.6,.9,.2,s.mat('#6a4a38'),(0,-9*q,1),rz=0 if q>0 else 180) for q in(-1,1)]
PS=dict(dmg=(1,lambda s:wp(s,'sword',0,0,-40,1)),**{'as':(7,lambda s:(wp(s,'dagger',-4,0,-40,1.3),wp(s,'dagger',5,-4,-40,1.3)))},critd=(1,lambda s:(wp(s,'dagger',1,6,196,1.75),drop(s,-4,-15,.95,'#c02018'),drop(s,6,-11,.6,'#c02018'),drop(s,-9,-4,.5,'#c02018'))),crit=(7,eyei),arm=(0,lambda s:shieldi(s,0,0,1.4)),life=(1,lambda s:X_heart(s,'#c02820')),ls=(1,lambda s:(drop(s,0,-5,2.6,'#c02018'))),cdr=(7,lambda s:(s.fru(9,1,11,s.mat('#b8a070',spec=.5,emis=.1),(0,2,0)),s.fru(1,9,11,s.mat('#b8a070',spec=.5,emis=.1),(0,-11,0)),[s.cyl(11,1.6,s.mat(BRZ,spec=.8),(0,y,0)) for y in(-13,14)],s.cone(6,.5,7,s.mat('#ffd060',emis=.7),(0,-11,3)))),area=(7,lambda s:[ring(s,'#e0a840',4+i*5,1.2,70,0,.9-.2*i) for i in range(3)]),ms=(7,lambda s:(s.push((-2,2,0),ry=-30,sc=1.1),s.cone(5,5.6,13,s.mat(LEA,'fur',3,1),(0,-9,0)),s.ell((5,4,9),s.mat(LEA,'fur',3,1),(0,-11,4)),s.tor(5.8,1.4,s.mat(FUR,'thatch',2,1),(0,6,0)),s.pop(),[s.limb((-16,y,0),(-9,y,0),.8,.3,s.mat('#d8c8a0',emis=.7)) for y in(-9,-3,3)])),
 e2=(2,lambda s:(flame(s,0,-14,30),flame(s,-7,-14,19),flame(s,7,-14,20))),e3=(3,lambda s:[s.box((1.4,15,1.4),s.mat('#b8e8ff',emis=.5,spec=1),rz=a) for a in(0,60,120)]+[s.box((.9,4,.9),s.mat('#e0f6ff',emis=.8),(10*sin(a),10*cos(a),1),rz=-math.degrees(a)+45*q) for a in np.arange(0,6.2,1.047) for q in(-1,1)]),e4=(4,lambda s:boltz(s,((6,17),(-5,3),(4,1),(-6,-16)),'#d8e0ff',2.6)),e5=(5,lambda s:swirl(s,'#b050f0',2)),e6=(6,lambda s:(drop(s,-5,-7,1.7,'#8ad030'),drop(s,7,1,1.3,'#8ad030'),drop(s,-3,10,.9,'#8ad030'))))
def ico(e,f):
    s=Sc();f(s);im=s.img(44,44,22,22,1.06,2,math.radians(10));c=np.array([int(EC[e][i:i+2],16) for i in(1,3,5)],float);y,x=np.mgrid[0:44,0:44];r=np.hypot(x-21.5,y-21.5)/31;g=np.clip(1-r,0,1)**1.3;n=np.random.RandomState(e).rand(44,44)*.16+.92
    bg=(c*.42)[None,None]*(g*n)[...,None]+np.array([9,7,8]);o=np.zeros((44,44,4),np.uint8);a=im[...,3:]/255.;fg=im[...,:3].astype(float);fg=fg*.80+fg.mean(2,keepdims=True)*c/255.*.36;
    if e==1:red=np.clip((fg[...,0]-fg[...,1]*1.18)/40.,0,1)[...,None];fg=fg*(1-red*np.array([.12,.55,.50]))
    sh=np.roll(np.roll(im[...,3],2,0),2,1)[...,None]/255.;bg=bg*(1-.6*sh);o[...,:3]=np.clip(bg*(1-a)+fg*a,0,255);o[...,3]=255;return o
A=bake.At(1024,'ico')
for k,(e,f) in D.items():A.L.append(('k_'+k,ico(e,f),22,22))
for k,(e,f) in PS.items():A.L.append(('k_p_'+k,ico(e,f),22,22))
def flask(s):g=s.mat('#c02018',spec=1,emis=.3);s.ell((10,10,8),g,(0,-5,0));s.ell((10.6,10.6,8.6),s.mat('#8a7a68',spec=1),(0,-5,-1.4));s.cone(4,3,9,s.mat('#a89a88',spec=1),(0,3,0),k=2);s.tor(3.8,1.1,s.mat(BRZ,spec=.9),(0,11,0));s.cyl(2.8,2.4,s.mat('#6a4a30'),(0,14,0));s.tor(9.8,1,s.mat(BRZ,spec=.9),(0,-5,1),rx=90)
def dodge(s):fig(s,dict(HERO['dagger'],cape='#4a4458'),'walk',.12,.62,-19,70);[s.limb((-19,y,0),(-10,y,0),1,.3,s.mat('#d8c8a0',emis=.7)) for y in(-10,-2,6)]
import items
A.add('i_flask',items.fr_(flask,50,1.1),25,25);A.add('i_dash',items.fr_(dodge,54,1.1),27,27)
A.save();o=bake.O+'atlas.json';K=json.load(open(o));K.update(bake.J);json.dump(K,open(o,'w'),separators=(',',':'))
