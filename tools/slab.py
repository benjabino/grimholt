"""One great slab of dressed stone for every panel, so nothing in the menus tiles."""
import numpy as np
from PIL import Image
W,H=960,448;R=np.random.default_rng(11)
def noise(cx,cy,seed):
    r=np.random.default_rng(seed);g=r.random((H//cy+3,W//cx+3)).astype(np.float32);y,x=np.mgrid[0:H,0:W].astype(np.float32);x/=cx;y/=cy;i=x.astype(int);j=y.astype(int);u=x-i;v=y-j;u=u*u*(3-2*u);v=v*v*(3-2*v)
    return (g[j,i]*(1-u)+g[j,i+1]*u)*(1-v)+(g[j+1,i]*(1-u)+g[j+1,i+1]*u)*v
h=noise(170,120,1)*.9+noise(74,60,2)*.55+noise(31,26,3)*.34+noise(13,11,4)*.22+noise(5,4,5)*.16+R.random((H,W))*.20
s=noise(26,7,6)*.20;h=h+s
# cracks: walked by hand from the edges inward, forking and thinning, never closing on themselves
from PIL import ImageDraw
import random,math
r=random.Random(5);im=Image.new('L',(W,H),0);d=ImageDraw.Draw(im)
def walk(x,y,a,n,w):
    for i in range(n):
        a+=r.gauss(0,.42);L=r.uniform(4,13);x2=x+math.cos(a)*L;y2=y+math.sin(a)*L;k=w*(1-i/n);d.line((x,y,x2,y2),fill=int(255*min(1,.35+k*.4)),width=2 if k>1 else 1)
        if r.random()<.13 and n-i>5:walk(x2,y2,a+r.choice((-1,1))*r.uniform(.5,1.1),(n-i)//2,k*.7)
        x,y=x2,y2
for x,y,a,n,w in((0,96,.35,26,1.7),(300,0,1.9,20,1.5),(958,300,3.5,24,1.8),(640,447,-1.2,18,1.4),(80,447,-.7,14,1.2),(860,0,2.2,13,1.2),(520,210,.5,8,.9),(210,250,2.6,7,.8)):walk(x,y,a,n,w)
cr=np.asarray(im).astype(np.float32)/255;cr2=np.roll(cr,1,0)*0
h=h-cr*.9
gy,gx=np.gradient(h);l=np.clip(.5-gx*1.7-gy*2.3,0,1.35)
# a few chipped pits
v=.62+.38*l+(h-h.mean())*.12;v=v*(1-.50*np.clip(cr+cr2,0,1))
yy,xx=np.mgrid[0:H,0:W];e=np.minimum(np.minimum(xx,W-xx)/210.,np.minimum(yy,H-yy)/130.);v*=.70+.30*np.clip(e,0,1)**.7
t=noise(200,160,14)[...,None];base=np.array([84,76,66])*(1-t)+np.array([70,68,65])*t
stain=np.clip((noise(150,110,15)-.60)*3,0,1)[...,None];base=base*(1-stain*.30)+np.array([74,50,34])*stain*.30
o=np.clip(base*v[...,None]*1.02,0,255);B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.5
q=5;o=np.floor(o/q+np.tile(B,(H//4,W//4))[...,None]*.7+.5)*q
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(__file__.rsplit('/',2)[0]+'/art/slab.png' if '/' in __file__ else '../art/slab.png')
