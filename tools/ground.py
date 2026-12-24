import numpy as np,random,sys
from PIL import Image
U,V=np.meshgrid(np.arange(512),np.arange(256));A=(U+2*V)%512;B=(2*V-U)%512
def hsh(i,j,s):
    h=(i*374761393+j*668265263+s*1274126177)&0xffffffff;h=((h^(h>>13))*1274126177)&0xffffffff;return ((h^(h>>16))&0xffff)/65535.
def pn(n,s):
    x=A*n/512.;y=B*n/512.;i=np.floor(x).astype(np.int64);j=np.floor(y).astype(np.int64);fx=x-i;fy=y-j;fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy);g=lambda a,b:hsh(a%n,b%n,s)
    return (g(i,j)*(1-fx)+g(i+1,j)*fx)*(1-fy)+(g(i,j+1)*(1-fx)+g(i+1,j+1)*fx)*fy
def fbm(n,s,o=5):return sum(pn(n*2**k,s+k)*.5**k for k in range(o))/sum(.5**k for k in range(o))
def vor(n,s,jit=.9):
    x=A*n/512.;y=B*n/512.;i=np.floor(x).astype(np.int64);j=np.floor(y).astype(np.int64);d1=np.full(x.shape,9.);d2=d1.copy();id_=np.zeros(x.shape)
    for a in(-1,0,1):
        for b in(-1,0,1):
            p=(i+a)%n;q=(j+b)%n;dx=i+a+.5+(hsh(p,q,s)-.5)*jit-x;dy=j+b+.5+(hsh(p,q,s+9)-.5)*jit-y;d=np.sqrt(dx*dx+dy*dy);r=hsh(p,q,s+5);m=d<d1;d2=np.where(m,d1,np.minimum(d2,d));id_=np.where(m,r,id_);d1=np.where(m,d,d1)
    return d1,d2,id_
def shade(h,amb=.34,k=1.):
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2;gz=(np.roll(h,-1,0)-np.roll(h,1,0))/4;L=np.array([-.52,.70,.49]);L=L/np.linalg.norm(L);n=1/np.sqrt(gx*gx*k*k+gz*gz*k*k+1);d=np.clip((-gx*k*L[0]+L[1]-gz*k*L[2])*n,0,1);return amb+(1.18-amb)*d/.72*.72
def col(c):return np.array([int(c[i:i+2],16)/255 for i in(0,2,4)])
def mix(a,b,t):return a*(1-t[...,None])+b*t[...,None]
def fin(rgb,sh):return np.clip(rgb*sh[...,None],0,1)
def blades(im,n,cs,seed,ln=(3,8),mask=None):
    R=random.Random(seed);P=sorted(((R.randrange(256),R.randrange(512)) for _ in range(n)));o=im
    for v,u in P:
        if mask is not None and R.random()>mask[v,u]:continue
        c=np.array(R.choice(cs));l=R.randint(*ln);sl=R.uniform(-.6,.6)
        for k in range(l):
            t=k/l;o[(v-k)%256,int(u+sl*k*t*1.6)%512]=c*(.42+.75*t)
    return im
def stones(im,h,n,cs,seed,rs=(1.5,4)):
    R=random.Random(seed);yy,xx=np.mgrid[-8:9,-8:9]
    for _ in range(n):
        u,v=R.randrange(512),R.randrange(256);r=R.uniform(*rs);a=R.uniform(.7,1.2);d=(xx/(r*a))**2+(yy/(r*.62))**2;m=d<1;c=np.array(R.choice(cs));z=np.sqrt(np.clip(1-d,0,1));l=.3+.8*np.clip(.55*z-.45*xx/(r*a)-.4*yy/r,0,1.2)
        sm=((xx-1.6)/(r*a+.6))**2+((yy-.8)/(r*.62+.5))**2<1
        for f,mm in((0,sm&~m),(1,m)):
            ys,xs=np.where(mm);Y=(v+ys-8)%256;X=(u+xs-8)%512
            if f:im[Y,X]=c*l[ys,xs][:,None]
            else:im[Y,X]*=.55
    return im
def T_heath():
    n=fbm(6,1);im=fin(mix(col('2e2a1c'),col('3f4024'),np.clip(n*2-.5,0,1)),shade(fbm(24,3)*9));m=np.clip(fbm(5,7,3)*3-.7,.12,1)
    im=stones(im,0,70,[col('5a564c'),col('484640')],4);return blades(im,17000,[col('5c5a2c'),col('4a5028'),col('6e6536'),col('3c4422'),col('7a6a40')],2,(3,8),m)
def T_dirt():
    h=fbm(10,11)*14+fbm(60,12,2)*3;im=fin(mix(col('3a2c1e'),col('5a4630'),np.clip(fbm(7,13)*2.4-.7,0,1)),shade(h,k=1.3));return stones(im,h,260,[col('6a5c4a'),col('565048'),col('7a6a52')],5,(1,3.4))
def T_leaf():
    im=fin(mix(col('2a2016'),col('43301d'),fbm(8,21)),shade(fbm(20,22)*10));R=random.Random(3)
    cs=[col(c) for c in('8a4a1c','a5641f','6e2a18','7a5a24','53301a','9a7a30')]
    for _ in range(9000):
        u,v,c,s=R.randrange(512),R.randrange(256),R.choice(cs),R.uniform(.45,1.05);w=R.choice((1,2,3))
        for k in range(w):im[(v+(k if R.random()<.3 else 0))%256,(u+k)%512]=c*s*(1.1-.14*k)
        im[(v+1)%256,(u+1)%512]*=.7
    return blades(im,2200,[col('4a4426'),col('5c4a28')],5,(3,7))
def T_snow():
    h=fbm(5,31)*30+fbm(26,32,3)*6;im=fin(mix(col('8f9db2'),col('c9d2dc'),np.clip(fbm(4,33)*2-.5,0,1)),shade(h,.30,1.1)*.92);im=stones(im,h,46,[col('4e525c'),col('5c6068')],6,(2,5));return blades(im,900,[col('6a5c40'),col('54503c')],7,(3,7))
def T_ash():
    d1,d2,i=vor(12,41);e=d2-d1;h=np.clip(e*3,0,1)*9+fbm(30,42,3)*7+i*6;im=fin(mix(col('26211f'),col('453c38'),np.clip(i*.7+fbm(9,43)*.5-.1,0,1)),shade(h,.3,1.2));hot=np.clip(fbm(4,45,2)*4-2.2,0,1)*np.clip(1-e/.10,0,1);warm=np.clip(fbm(4,45,2)*4-2.1,0,1)*np.clip(1-e/.32,0,1)
    im=im+warm[...,None]*np.array([.30,.07,.01]);return np.clip(mix(im,np.array([1.,.52,.12]),hot),0,1)
def T_pave():
    d1,d2,i=vor(20,51,.75);e=d2-d1;h=np.clip(e*4,0,1)*8+fbm(40,52,2)*4;im=fin(mix(col('48443c'),col('6e685c'),np.clip(i*.8+fbm(8,53)*.3,0,1)),shade(h,.3,1.1));g=np.clip(1-e/.16,0,1);im=mix(im,col('1c1912'),g*.9);return blades(im,3600,[col('454824'),col('3a3e20')],8,(2,4),g*1.6*(fbm(6,54)>.5))
def T_flag():
    # big crypt slabs lying exactly on the walking grid
    a=A/64.;b=B/64.;i=np.floor(a).astype(int);b2=b+(i%2)*.5;j=np.floor(b2).astype(int)%8;fa=np.minimum(a-i,1-(a-i));fb=(b2-np.floor(b2));fb=np.minimum(fb,1-fb);e=np.minimum(fa,fb)*64;r=hsh(i,j,61);ck=np.abs(fbm(7,62,4)-.5);h=np.clip(e/4,0,1)*7+fbm(34,63,3)*8-np.clip(1-ck/.012,0,1)*6+r*2
    im=fin(mix(col('37342f'),col('57524a'),np.clip(r*.75+fbm(10,64)*.4-.05,0,1)),shade(h,.3,1.1));im=mix(im,col('0f0e0c'),np.clip(1-e/1.6,0,1));im=mix(im,col('151311'),np.clip(1-ck/.007,0,1)*.8);st=np.clip(fbm(4,66)*4-2.3,0,1);return mix(im,im*np.array([.72,.8,.58]),st)
def T_cave():
    d1,d2,i=vor(9,71);h=fbm(9,72,6)*36+np.clip((d2-d1)*3,0,1)*8;im=fin(mix(col('2c2620'),col('4c4236'),np.clip(fbm(11,73)*1.8-.4,0,1)),shade(h,.26,1.1));return stones(im,h,150,[col('5a5044'),col('463e36')],9,(1,4.5))
def T_bog():
    h=fbm(7,81)*14;im=fin(mix(col('10181a'),col('20302c'),np.clip(fbm(6,82)*2-.5,0,1)),shade(h,.5,.8));return blades(im,700,[col('3c4a28'),col('56603a')],10,(4,9))
L=[T_heath,T_dirt,T_leaf,T_snow,T_ash,T_pave,T_flag,T_cave,T_bog]
if __name__=='__main__':
    ims=[(f()*255).astype(np.uint8) for f in L];o=np.concatenate(ims,0);Image.fromarray(o).save('../art/ground.png');Image.fromarray(np.concatenate([np.concatenate(ims[k:k+3],1) for k in(0,3,6)],0)).save('/tmp/gr.png')
