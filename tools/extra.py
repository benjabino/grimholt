"""Spell debris, gore and the carved interface: python3 extra.py"""
import sys;sys.argv=[sys.argv[0],'x']
from gore import *
from bake0 import crop
import bake,json,os
from math import radians as rr
A=bake.At(1024,'fx');J=bake.J
def spk(c,em,seed,n=6,H=34):
    def f(s):
        R=random.Random(seed);m=s.mat(c,'crack' if em<.1 else 'facet',5,.8,em,1 if em else .2)
        for i in range(n):a=i*6.28/n+R.random();r=R.uniform(0,9) if i else 0;h=H*(1 if i==0 else R.uniform(.4,.8));s.cry(3.6 if i==0 else R.uniform(2,3),h,3,m,(r*sin(a),0,r*cos(a)),rx=18*cos(a) if i else 0,rz=-18*sin(a) if i else 0,n=5)
    return f
def root(s):
    # black thorn: each stem climbs, leans out and hooks back down
    R=random.Random(9);m=s.mat('#4a3a2a','thatch',2,1.3);d=s.mat('#2c2118','thatch',2,1.2);th=s.mat('#8a7a5c','fur',2,.6)
    for i in range(6):
        a=i*1.05+R.uniform(-.3,.3);r0=R.uniform(3,7);H=R.uniform(13,29);L=R.uniform(5,11);p=(r0*sin(a),0,r0*cos(a));w=R.uniform(1.7,2.5);n=6
        for k in range(1,n+1):
            t=k/n;q=((r0+L*t*t)*sin(a+t*.7),H*sin(t*2.3)/.95,(r0+L*t*t)*cos(a+t*.7));w2=w*(1-t*.82);s.limb(p,q,w*(1-(t-1/n)*.82),w2,m if i%2 else d)
            if k in(2,3,4):s.cone(.8,.1,4.2,th,q,rx=R.uniform(-80,80),rz=R.uniform(-80,80))
            p=q
def shd(s,k):
    with s.push((0,9,0),ry=[0,40,90,140][k]):
        for i,c in enumerate(('#7a2a1e','#8a7a56')):
            for q in range(4):
                if q%2==i:s.arc(0,0,.1,0,s.mat(c),(0,0,0)) if False else None
        s.cyl(11.5,1.1,s.mat('#6a4a2c','planks',3.4,1.1),rx=90);s.box((10.6,1.6,1.4),s.mat('#7a2218','planks',3,.9),(0,0,.5));s.box((1.6,10.6,1.4),s.mat('#7a2218','planks',3,.9),(0,0,.5));s.tor(11.3,1.1,s.mat('#6c737c','fur',2,.6,0,.9),rx=90);s.ell((3.3,3.3,2.6),s.mat('#8a929c','fur',2,.4,0,1),(0,0,1.6));[s.ell(.9,s.mat('#a8843c',spec=.9),(11.2*sin(a*.785),11.2*cos(a*.785),1)) for a in range(8)]
def meteor(s):s.ell((11,10,11),s.mat('#ff6a1c','crack',7,1,.35),(0,0,0),k=2);[s.box((6,5,6),s.mat('#3a2a26','crack',6,1),(6*sin(i*2.1),5*cos(i*1.7),6*cos(i*2.6)),rd=2,ry=i*40,rz=i*33,k=1) for i in range(6)]
def raven(s,f):
    b=s.mat('#1c1a26','fur',2,1);u=[16,-4,-20,2][f];s.cone(2.4,1.2,9,b,(0,0,-4),rx=90);s.ell((2.2,2.2,2.6),b,(0,.8,6));s.cone(.8,.1,3.4,s.mat('#4a4238'),(0,.6,8),rx=95);[s.ell(.5,s.mat('#d060ff',emis=1),(x*1.3,1.5,7.4)) for x in(-1,1)]
    for x in(-1,1):s.limb((x*1.6,1,1),(x*9,1+u*.3,0),1.4,.9,b);[s.blade(1.8,11-i*1.4,.5,6,b,(x*(3+i*2.4),1+u*.11*i,0),rx=-94,rz=0,ry=-x*(6+i*8)) for i in range(4)]
    s.blade(2,8,.5,5,b,(0,0,-4),rx=-92)
GI=[lambda s:(s.ell((4,4,4.4),s.mat(BONE,'fur',2,.7)),s.ell((1.1,1.2,1),s.mat('#120d0c'),(-1.5,0,4)),s.ell((1.1,1.2,1),s.mat('#120d0c'),(1.5,0,4)),s.box((2.4,1.4,1.8),s.mat(BONE),(0,-3.6,1.6),rd=.6)),
 lambda s:(s.limb((-6,0,0),(6,0,0),1.2,1.2,s.mat(BONE,'fur',2,.7)),[s.ell(1.8,s.mat(BONE),(x,y,0)) for x in(-6,6) for y in(-1,1)]),
 lambda s:(s.box((4.8,1.6,3),s.mat('#4a100e','fur',1.6,1.4,0,.12),(0,0,0),rd=1.2,rz=14),s.box((2.6,1.3,2.2),s.mat('#6a1a14','fur',1.4,1.3,0,.15),(3.4,1.2,1.6),rd=.9,rz=-32,ry=30),s.limb((-4,.4,0),(-7,1.6,2),1.1,.4,s.mat('#5a1512')),s.limb((-1,1,1),(2,2.6,3),.7,.6,s.mat(BONE,'fur',2,.7))),
 lambda s:(s.limb((-5,0,0),(3,1,0),2.4,1.8,s.mat('#8a5a44','fur',2,.8)),s.ell((2.2,2.1,2.1),s.mat('#4a0e0c','fur',1.4,1.4,0,.12),(-5.4,0,0)),s.ell((2.4,1.6,1.8),s.mat('#8a5a44'),(5,1.4,0))),
 lambda s:[s.arc(6-i,.8,1.2,.4,s.mat(BONE,'fur',2,.7),(0,-3,i*2.4)) for i in range(3)],
 lambda s:(s.box((3.2,1.1,2),s.mat('#5a1210','fur',1.4,1.4,0,.12),(0,0,0),rd=.9,rz=18,ry=20),s.limb((2,.4,0),(5,1.2,-1),.9,.3,s.mat('#4a0e0c')))]
GI.append(lambda s:(s.cry(3,4.4,3.2,s.mat('#7cc4ec','facet',3,.8,.18,1),(0,0,0),n=5,rz=20),s.cry(1.6,2.4,2,s.mat('#c4ecff',emis=.4,spec=1),(3,-1,1),n=4)))
im=lambda f,W=64,p=30,sc=1:(lambda s:(f(s),s.img(W,W,W//2,int(W*.72) if p==30 else W//2,sc,2,math.radians(p)))[1])(Sc())
for i in range(3):A.add(f'ice{i}',im(spk('#66b8f0',.28,i),80),40,57);A.add(f'spk{i}',im(spk('#5a4e42',0,i+5,7,36),80),40,57);A.add(f'fspk{i}',im(spk('#463028',0,i+9,7,34),80),40,57)
A.add('root',im(root,80),40,57);[A.add(f'shd{k}',im(lambda s,k=k:shd(s,k),36),18,26) for k in range(4)];A.add('meteor',im(meteor,60),30,43)
for d in range(8):
    for k in range(4):
        s=Sc()
        with s.push(ry=d*45,sc=.95):raven(s,k)
        A.add(f'rav{d}_{k}',s.img(56,56,28,28,1,2,P30),28,28)
def door(s): # a stone arch with the light of home in it
    st=s.mat('#8a8074','rock',3,.8);w=s.mat('#3f78ff',emis=.75);h=s.mat('#b8d8ff',emis=1)
    for i in range(9):a=3.1416*i/8;s.box((3.1,2.6,3.4),st,(11.5*cos(a),2+13*sin(a),0),rz=math.degrees(a),rd=.6)
    for x in(-1,1):[s.box((3.2,2.9,3.4),st,(x*11.5,-2.8-5.4*k,0),rd=.6) for k in range(3)]
    s.ell((9,14,1.2),w,(0,-1,-1));[s.ell((1.5*(1-i/12)+.5,)*3,h,((1+i*.62)*sin(i*.62),-1+(1+i*.95)*cos(i*.62),1.2)) for i in range(11)]
_d=Sc();door(_d);A.add('i_portal',_d.img(60,60,30,30,1.0,2,math.radians(8)),30,30)
def soul(s,k): # a drowned face, and the water it drags behind it
    w=s.mat('#8ff0c0',emis=.55);d_=s.mat('#062018');h=s.mat('#4fc890',emis=.45);s.ell((5.6,6.0,5.8),w,(0,1.5,3),k=1);s.box((3.4,1.6+k*.5,2.2),w,(0,-5.0-k*1.2,5),rd=.9);[s.ell((1.7,2.0,1.6),d_,(x*2.3,2,8.2)) for x in(-1,1)];s.ell((.8,1.2,1),d_,(0,-1.2,8.8));s.ell((2.3,1.5+k*.7,1.4),d_,(0,-3.6-k*.4,7.6))
    for i,(x,y) in enumerate(((0,3),(-3.4,0),(3.4,0),(0,-3))):s.limb((x,y,0),(x*1.5+2*sin(i*2+k*3),y+2+1.5*cos(i+k*3),-15-3*(i%2)),3.2,.25,h,k=1.2)
for d in range(8):
    for k in range(2):
        s=Sc()
        with s.push(ry=d*45,sc=.92):soul(s,k)
        A.add(f'soul{d}_{k}',s.img(56,56,28,28,1,2,P30),28,28)
for i,g in enumerate(GI):
    for k in range(4):
        s=Sc()
        with s.push(rx=k*47,rz=k*63,ry=k*30):g(s)
        A.add(f'gib{i}_{k}',s.img(30,30,15,15,1,2,P30),15,15)
# blood on the floor: thrown drops, pools and drags, squashed flat on the iso plane
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.
from scipy.ndimage import gaussian_filter as gf
for i in range(10): # 0-2 pools, 3-5 thrown, 6-9 drips
    R=random.Random(i+31);Q=np.random.RandomState(i+77);W=(96,88,78,100,92,84,30,26,24,20)[i];H=W//2 if i<6 else int(W*.62);o=np.zeros((H,W,4),np.uint8);yy,xx=np.mgrid[0:H,0:W].astype(float);f=np.zeros((H,W));sp=3<=i<=5
    nn=lambda k:(lambda a:(a-a.mean())/(a.std()+1e-9))(gf(Q.randn(H+40,W+40),(k*.6,k))[20:-20,20:-20])
    wx,wy=nn(5)*W*.030+nn(2)*W*.012,nn(5)*H*.045+nn(2)*H*.02;X,Y=xx+wx,yy+wy
    for k in range((30,26,22,22,20,18,5,4,4,3)[i]):
        if sp:t=(k/24.)**1.25;cx=W*(.15+.74*t+R.gauss(0,.02));cy=H/2+R.gauss(0,.05+.22*t)*H;q=W*(.082*(1-t)**1.1+.013)*R.uniform(.7,1.3)
        else:a=R.random()*6.283;r=abs(R.gauss(0,.19 if i<6 else .12))*W;cx=W/2+r*cos(a);cy=H/2+r*sin(a)*.5;q=W*(R.uniform(.035,.10) if i<6 else R.uniform(.10,.21))
        f+=.92*np.exp(-(((X-cx)**2+((Y-cy)*2.0)**2)/(q*q)))
    for k in range(16 if i<6 else 3): # what flew off
        a=R.uniform(-.4,.4) if sp else R.random()*6.283;r=R.uniform(.28,.48)*W;cx,cy=W/2+r*cos(a),H/2+r*sin(a)*.5;q=R.uniform(.7,2.0);f=np.maximum(f,1.1*np.exp(-(((xx-cx)/1.5)**2+((yy-cy)*1.7)**2)/(q*q*2)))
    BB=np.tile(B4,(H//4+1,W//4+1))[:H,:W];th=.50;soak=(f>.26)&(f<=th)&(BB<(f-.24)*1.7)&(i<6);m=(f>th)|soak
    fs_=gf(np.minimum(f,1.3),.7);g=np.roll(fs_,1,0)-np.roll(fs_,-1,0)+.4*(np.roll(fs_,1,1)-np.roll(fs_,-1,1));dp=np.clip((f-.5)/.9,0,1);rim=np.exp(-((f-.55)/.09)**2);cl=np.clip(nn(3)*.55+nn(1.4)*.25,-1,1)
    hl=((g>.10)&(g<.34)&(f>.62)&(f<1.15)&(nn(2.4)>.15)).astype(float);c=np.stack([124-24*dp-46*rim+22*cl+hl*70,13-3*dp-5*rim+4*cl+hl*48,12-3*dp-4*rim+3*cl+hl*44],-1);c=np.where(soak[...,None],np.array([84,26,20]),c)
    o[...,:3]=np.clip(c,0,255);o[...,3]=np.where(m,255,0);A.L.append((f'bl{i}',o,W//2,W//4))
# ------------------------------------------------ interface, carved
def rope(s,m,m2,a,b,n,z=0,amp=2.1):
    for k in range(n):
        t0,t1=k/n,(k+1)/n;L=lambda t,ph:tuple(a[i]+(b[i]-a[i])*t+((amp*sin(t*n*pi/4+ph)*(1 if abs(b[0]-a[0])<abs(b[1]-a[1]) else 0)) if i==0 else (amp*sin(t*n*pi/4+ph)*(1 if abs(b[0]-a[0])>=abs(b[1]-a[1]) else 0)) if i==1 else z+1.4*cos(t*n*pi/4+ph)) for i in range(3))
        s.limb(L(t0,0),L(t1,0),1.35,1.35,m);s.limb(L(t0,pi),L(t1,pi),1.35,1.35,m2)
def panel(s):
    st=s.mat('#2e2a26','fur',7,1);s.box((80,80,2),st,(0,0,-3));e=s.mat('#4c463e','fur',3,1);m=s.mat('#8a6a34',spec=.7);m2=s.mat('#6a6058','fur',2,.5,0,.4)
    for q in(-1,1):
        s.box((80,1.1,3.4),e,(0,q*78,0),rd=.6);s.box((80,1,3),e,(0,q*68.4,0),rd=.6);s.box((1.1,80,3.4),e,(q*78,0,0),rd=.6);s.box((1,80,3),e,(q*68.4,0,0),rd=.6);rope(s,m,m2,(-72,q*73.2,0),(72,q*73.2,0),72);rope(s,m,m2,(q*73.2,-72,0),(q*73.2,72,0),72)
    for x in(-1,1):
        for y in(-1,1):s.box((9,9,4),s.mat('#4c463e','fur',3,1),(x*71,y*71,.6),rd=2);s.tor(5.4,1.3,m,(x*71,y*71,4.6),rx=90);s.cry(2.4,3,3,s.mat('#7a1a14',emis=.25,spec=1),(x*71,y*71,5),n=6)
def btn(s,c='#3c362f',hi='#8a6a34'):
    s.box((31,15,3),s.mat(c,'fur',4,1),(0,0,0),rd=2);m=s.mat(hi,spec=.7);[s.box((30,.9,1),m,(0,q*13,3),rd=.5) for q in(-1,1)];[s.box((.9,13,1),m,(q*29,0,3),rd=.5) for q in(-1,1)];[s.cry(2.2,2,2,m,(x*29,y*13,3.6),n=4) for x in(-1,1) for y in(-1,1)]
def slot(s,c='#6a6058'):
    s.box((24,24,1.4),s.mat('#141110','fur',3,1),(0,0,-3));m=s.mat(c,'fur',2.6,.8,0,.5)
    for q in(-1,1):s.box((25,2.2,3),m,(0,q*23,0),rd=1);s.box((2.2,25,3),m,(q*23,0,0),rd=1)
    [s.cry(2.8,2.6,2.6,s.mat('#8a6a34',spec=.8),(x*23,y*23,3),n=4) for x in(-1,1) for y in(-1,1)]
def orb(s,side):
    st=s.mat('#57504a','crack',8,.7,0,.2);g=s.mat('#8a6a34',spec=.8);s.tor(50,6.2,st,rx=90);s.tor(44.6,1.5,g,(0,0,4),rx=90);s.tor(55.6,1.2,g,(0,0,2),rx=90)
    for k in range(12):a=k*pi/6+.26;s.ell(1.9,g,(50*sin(a),50*cos(a),6))
    # a wyrm holds the glass
    w=s.mat('#4a5648','shingle',3,1,0,.5);n=26
    for k in range(n):t=k/n;a=side*(3.5+t*2.75);r=50+3.4*sin(t*15);q=2.4+4.2*sin(min(1,t*1.25)*pi*.62);s.ell((q,q,q),w,(r*sin(a),r*cos(a),6.5+1.6*cos(t*15)),k=2)
    a=side*6.3;x,y=50*sin(a),50*cos(a)
    with s.push((x,y+1,11),rz=-side*70):
        s.cone(6,3.4,11,w,(0,0,0),k=2);s.cone(3,1.6,8,w,(0,8,-3),rx=8);[s.cone(1.7,.2,10,s.mat(BONE,'logs',1.6),(q*3.6,-2,1),rx=-24,rz=-q*158) for q in(-1,1)];[s.ell(1.3,s.mat('#ffb040',emis=1),(q*3.4,5,4)) for q in(-1,1)];[s.cone(.7,.1,3,s.mat(BONE),(q*1.8,14,0),rx=150) for q in(-1,1)]
    for k in(2.6,3.68):s.cone(4,.6,15,st,(56*sin(k),56*cos(k),0),rz=-math.degrees(k))
flat=lambda f,W,Hh,sc=1:(lambda s:(f(s),s.img(W,Hh,W/2,Hh/2,sc,2,0.0001))[1])(Sc())
A.L.append(('panel',flat(panel,160,160),0,0));A.L.append(('btn',flat(btn,64,32),0,0));A.L.append(('btnr',flat(lambda s:btn(s,'#5a1a14','#b88a40'),64,32),0,0));A.L.append(('btng',flat(lambda s:btn(s,'#4a3418','#c89a48'),64,32),0,0))
A.L.append(('slot',flat(slot,52,52),0,0));A.L.append(('slotg',flat(lambda s:slot(s,'#a8843c'),52,52),0,0));A.add('orbl',flat(lambda s:orb(s,-1),140,140),70,70);A.add('orbr',flat(lambda s:orb(s,1),140,140),70,70)
def ringk(R):
    def f(s):
        st=s.mat('#57504a','crack',8,.7,0,.2);g=s.mat('#8a6a34',spec=.8);s.cyl(R,1,s.mat('#0e0c0b','fur',4,1),(0,0,-4),rx=90);s.tor(R,4.6,st,rx=90);s.tor(R-4.4,1.2,g,(0,0,3),rx=90);s.tor(R+4.2,1,g,(0,0,1.4),rx=90);[s.ell(1.6,g,(R*sin(a),R*cos(a),4.6)) for a in np.arange(.39,6.4,.785)]
    return f
A.add('ringb',flat(ringk(31),84,84),42,42);A.add('rings',flat(ringk(21),62,62),31,31)
def mframe(s):
    e=s.mat('#4c463e','fur',3,1);m=s.mat('#8a6a34',spec=.7)
    for q in(-1,1):s.box((40,3,3),e,(0,q*37,0),rd=1);s.box((3,40,3),e,(q*37,0,0),rd=1);s.box((40,.8,3.6),m,(0,q*34,0),rd=.4);s.box((.8,40,3.6),m,(q*34,0,0),rd=.4)
    [s.cry(3.6,3.6,3.6,m,(x*37,y*37,3),n=4) for x in(-1,1) for y in(-1,1)]
A.L.append(('mframe',flat(mframe,80,80),0,0))
# the name of the game, cut in bronze
from scipy.ndimage import distance_transform_edt,gaussian_filter
from PIL import ImageFont,ImageDraw
from fontTools.ttLib import TTFont
t=TTFont(__import__('os').path.dirname(__import__('os').path.abspath(__file__))+'/../fonts/title.woff2');t.flavor=None;t.save('/tmp/title.ttf');K=4;F=ImageFont.truetype('/tmp/title.ttf',92*K);bb=F.getbbox('Grimholt');W0,H0=(bb[2]-bb[0])//K+24,(bb[3]-bb[1])//K+22;L=Image.new('L',(W0*K,H0*K));ImageDraw.Draw(L).text((12*K-bb[0],10*K-bb[1]),'Grimholt',255,font=F);mk=np.array(L)>127
d=distance_transform_edt(mk)/K;h=np.minimum(d,3.6)*1.5+gaussian_filter(np.random.RandomState(4).rand(*mk.shape),2.2)*2.6;gy,gx=np.gradient(h*K);n=1/np.sqrt(gx**2*.35+gy**2*.35+1);l=np.clip((-gx*-.45*.6-gy*-.75*.6+.62)*n,0,1.3);sp=np.clip(l-.92,0,1)*2.2
yy=np.linspace(0,1,mk.shape[0])[:,None];base=np.stack([.62-.20*yy,.42-.17*yy,.20-.09*yy],-1);cr=gaussian_filter(np.random.RandomState(9).rand(*mk.shape),6);cr=(cr-cr.min())/(cr.max()-cr.min());cut=np.abs(cr-.5)<.012;c=base*(.28+1.05*l[...,None])*(1-.6*cut[...,None])+sp[...,None]*np.array([1,.86,.6])
out=np.zeros((*mk.shape,4));sh=np.roll(np.roll(mk,3*K,0),2*K,1);ed=distance_transform_edt(~mk)/K<1.6;out[sh]=(0,0,0,.75);out[ed]=(.05,.035,.03,1);out[mk]=np.concatenate([np.clip(c,0,1),np.ones((*mk.shape,1))],-1)[mk];q=out.reshape(H0,K,W0,K,4);al=q[...,3:].mean((1,3));rgb=(q[...,:3]*q[...,3:]).mean((1,3))/np.maximum(al,1e-3);A.L.append(('logo',(np.concatenate([rgb,np.where(al>.5,1,0)],-1)*255).astype(np.uint8),W0//2,H0//2))
A.save();o=bake.O+'atlas.json'
json.dump(J,open('/tmp/j_fx.json','w'))
if os.path.exists(o):K=json.load(open(o));K.update(J);json.dump(K,open(o,'w'),separators=(',',':'))
