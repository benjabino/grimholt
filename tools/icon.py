"""The App Store icon: what is left of a jarl, looking at you. python3 icon.py"""
from gore import *
import os,random,math
from math import sin,cos
import numpy as np
from items import grade
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
def build(eyes):
    s=Sc();R=random.Random(4)
    dk=s.mat('#040303');ir=s.mat('#4a4f57','fur',7,1.25,0,.8);br=s.mat('#7c5420','fur',5,1.0,0,.7);hn=s.mat('#75634a','logs',7,1.2,0,.2);ey=s.mat('#ffffff',emis=1) if eyes else dk;bd=s.mat('#3f2513','thatch',5,1.6);bd2=s.mat('#5e391b','thatch',5,1.6);rv=s.mat('#a98444',spec=.9)
    s.ell((33,40,30),dk,(0,-2,-2))
    # the bowl: four plates and two bands, dented
    s.ell((38,40,38),ir,(0,16,-1));s.box((4.2,41,38.6),br,(0,16,1),rd=3);s.ell((9,7,5),dk,(17,42,24),k=5) if False else None
    s.tor(38.2,5.2,br,(0,11,0),rx=-7);[s.ell(2.5,rv,(42.4*sin(a),10.6+4.6*cos(a)*.9,42*cos(a))) for a in np.arange(-1.3,1.4,.325)]
    # spectacle guard, frowning
    for x in(-1,1):
        for k in range(15):
            a=k/14*2*pi;q=k+1;b=q/14*2*pi;P=lambda t:(x*(16+14.5*cos(t)),-6+11.5*sin(t)+ (4.6*cos(t)),37-abs(cos(t))*3.2)
            s.limb(P(a),P(b),3.6,3.6,ir)
        s.ell((8.6,2.7,2.4),ey,(x*15.5,-6.6,31),rz=x*19)
    s.box((3.5,15,3.6),br,(0,-10,41),rd=2,rx=4);s.cone(4.6,1.4,9,ir,(0,-24,42.4),rx=180);[s.ell(1.7,rv,(0,y,45)) for y in(-1,-10)]
    # cheek plates
    for x in(-1,1):s.box((3.4,21,14),ir,(x*33.5,-19,14),rd=3,ry=x*30,rz=x*5);s.tor(3.2,1.2,br,(x*36,-32,24),rx=90)
    # horns, heavy at the root
    for x in(-1,1):
        s.tor(12.4,3.2,br,(x*36,26,0),rz=90-x*14);p=(x*34,26,0);r=12.4
        for q,r2 in(((x*52,30,4),11.6),((x*66,42,10),10),((x*73,58,16),7.8),((x*72,75,22),5),((x*64,90,27),2.2),((x*58,97,29),.5)):s.limb(p,q,r,r2,hn);p=q;r=r2
    # a beard like rope, thick with old blood
    for i in range(11):
        x=(i-5)*5.7;p=(x,-24-abs(i-5)*.4,30-abs(i-5)*1.7)
        for k in range(8):q=(x*(1-k*.055)+R.uniform(-2.4,2.4),-24-(k+1)*(8.6-abs(i-5)*.55),31-abs(i-5)*1.7+k*.8+R.uniform(-1,1));s.limb(p,q,4.8-k*.34,4.4-k*.34,bd if i%2 else bd2);p=q
    for x in(-1,1):s.tor(4.6,1.7,br,(x*17,-56,29))
    return s
N=256;K=dict(W=N,Hh=N,ax=N/2,ay=N/2+3,scale=1.52,outline=2,pitch=math.radians(3))
im=build(0).img(**K);im2=build(1).img(**K)
mask=np.clip((im2[...,:3].astype(np.float32).mean(2)-im[...,:3].astype(np.float32).mean(2))/150.,0,1)*(np.mgrid[0:N,0:N][0]>110)*(np.mgrid[0:N,0:N][0]<175)
f=im.astype(np.float32)/255;a=(im[...,3:4]>40).astype(np.float32);c=f[...,:3]
L=c.mean(2,keepdims=True);c=np.minimum(c,.95)*(L**.95)*1.55;c=c*.92+L*L*.10
yy,xx=np.mgrid[0:N,0:N].astype(np.float32);u=(xx-N/2)/N;v=(yy-N/2)/N;rng=np.random.default_rng(2)
def nz(k,sd):g=np.random.default_rng(sd).random((N,N)).astype(np.float32);g=gf(g,k);return (g-g.min())/(g.max()-g.min())
smoke=nz(16,1)*.6+nz(7,2)*.3+nz(3,3)*.1;d=np.sqrt(u*u+(v+.02)**2)
glow=np.clip(1.05-d*1.75,0,1)**1.5*(.35+1.1*smoke);bg=np.stack([glow*.92+.035,glow*.20+.018,glow*.055+.018],2)
bg*=(1-.45*np.clip(v*1.6,0,1))[...,None]
o=bg*(1-a)+c*a
# red light licking the edges
ed=np.clip(gf(1-a[...,0],3.0)*1.6-.35,0,1)*a[...,0];o+=ed[...,None]*np.array([.62,.13,.03])*(.5+smoke[...,None])*.75
m3=mask[...,None];core=gf(mask,1.2)[...,None];o=o*(1-np.clip(m3*1.4,0,1))+m3*(np.array([1.,.20,.03])*(1-core)+np.array([1.,.86,.42])*core)
o+=gf(mask,3.0)[...,None]*np.array([1.0,.16,.03])*1.1+gf(mask,13)[...,None]*np.array([1.5,.20,.04])*1.1
for _ in range(74):
    x,y=rng.integers(4,N-5),rng.integers(6,N-6);k=rng.random()
    if a[y,x,0]>0 and rng.random()<.7:continue
    o[y:y+(2 if k>.6 else 1),x:x+(2 if k>.6 else 1)]=np.array([1.,.52,.14])*(.5+.6*k)
o*=(1-.55*np.clip((np.maximum(abs(u),abs(v))-.30)*3.2,0,1)**1.4)[...,None]
B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.5;q=9/255;o=np.floor(o/q+np.tile(B,(N//4,N//4))[...,None]*.8+.5)*q
Image.fromarray((np.clip(o,0,1)*255).astype(np.uint8)).resize((1024,1024),0).convert('RGB').save(os.path.dirname(os.path.abspath(__file__))+'/../icon.png' if 'os' in globals() else '../icon.png')
