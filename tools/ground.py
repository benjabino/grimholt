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
def soft(h,amb=.40,k=.8,ao=.030): # light from height and hollow, so bumps are round and nothing smears along the sun
    from scipy.ndimage import gaussian_filter as gf
    b=gf(h,(2.2,4.4),mode='wrap');c=gf(h,(7,14),mode='wrap');return np.clip(shade(h,amb,k)*.62+.40+(h-b)*ao*1.6+(b-c)*ao*1.3,.18,1.35)
def blob(h,n,seed,r,d,rim=0.): # soft uneven hollows and humps
    R=random.Random(seed);yy,xx=np.mgrid[0:256,0:512]
    for _ in range(n):
        u,v=R.uniform(0,512),R.uniform(0,256);a=R.uniform(*r);dx=(xx-u+256)%512-256;dy=((yy-v+128)%256-128)*2;an=np.arctan2(dy,dx);w=1+.26*np.sin(2*an+R.uniform(0,6))+.17*np.sin(3*an+R.uniform(0,6))+.10*np.sin(5*an+R.uniform(0,6));q=np.sqrt(dx*dx+dy*dy)/(a*w);h=h+d*np.exp(-q*q*1.7)
    return h
def prints(h,n,seed,d): # someone walked here: left, right, left
    R=random.Random(seed);yy,xx=np.mgrid[0:256,0:512]
    for _ in range(n):
        u,v=R.uniform(0,512),R.uniform(0,256);a=R.uniform(0,6.28)
        for k in range(R.randint(7,15)):
            a+=R.gauss(0,.10);u+=np.cos(a)*9;v+=np.sin(a)*4.5;sd=(-1)**k*2.6;x0=u-np.sin(a)*sd;y0=v+np.cos(a)*sd*.5;dx=(xx-x0+256)%512-256;dy=((yy-y0+128)%256-128)*2;m=(abs(dx)<9)&(abs(dy)<9);p=dx*np.cos(a)+dy*np.sin(a);q=-dx*np.sin(a)+dy*np.cos(a);h=h+np.where(m,d*np.clip(1-(p/3.8)**2-(q/2.0)**2,0,1),0)
    return h
def clumps(im,n,cs,seed,ln=(3,8),per=(5,10)):
    R=random.Random(seed)
    for v0,u0 in sorted((R.randrange(256),R.randrange(512)) for _ in range(n)):
        for _ in range(R.randint(*per)):
            v=int(v0+R.gauss(0,2.2));u=u0+R.gauss(0,4);c=np.array(R.choice(cs));l=R.randint(*ln);sl=(u-u0)*.10+R.uniform(-.25,.25)
            for k in range(l):t=k/l;im[(v-k)%256,int(u+sl*k*(.4+t))%512]=c*(.38+.80*t)
    return im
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
    im=stones(im,0,46,[col('5a564c'),col('484640')],4);im=blades(im,14000,[col('565628'),col('464c26'),col('64602f'),col('3a4220')],2,(3,7),m)
    k=np.clip(fbm(4,9,3)*3.4-1.25,0,1);im=tufts(im,330,[col('74763a'),col('636c32'),col('858046'),col('50602c')],12,k);im=tufts(im,60,[col('8a7a44'),col('9a8a50')],13,np.clip(1-k*1.2,0,1)*.7,(5,10),(5,9))
    R=random.Random(17)
    for _ in range(46): # heather, in drifts
        u0,v0=R.randrange(512),R.randrange(256)
        if k[v0,u0]<.35:continue
        for _ in range(R.randint(6,13)):v,u=int(v0+R.gauss(0,3))%256,int(u0+R.gauss(0,6))%512;c=np.array(R.choice((col('7a5a78'),col('8c6a86'),col('64486a'))));im[v,u]=c;im[(v-1)%256,u]=c*1.18
    return im
def T_dirt():
    h=fbm(7,11,4)*20+fbm(34,12,3)*5;h=blob(h,30,5,(7,20),-3.6);h=blob(h,24,8,(8,20),3.2);h=prints(h,11,6,-3.2) # hollows, humps, and where people walk
    im=fin(mix(col('33261a'),col('57442f'),np.clip(fbm(6,13)*2.2-.6,0,1)),soft(h))
    wet=np.clip((-(h-fbm(7,11,4)*20-3)-1.6)*.5,0,1);im=mix(im,im*np.array([.50,.52,.58])+np.array([.012,.014,.018]),wet)
    im=stones(im,h,210,[col('6a5c4a'),col('565048'),col('7a6a52')],5,(1,3.2));return clumps(im,26,[col('4e4a2a'),col('5c5430')],15,(2,5),(3,7))
def T_leaf(): # leaves lie where the wind left them
    im=fin(mix(col('2a2016'),col('43301d'),fbm(8,21)),shade(fbm(20,22)*10));R=random.Random(3);k=np.clip(fbm(5,23,3)*3.6-1.15,.10,1);im=blades(im,2600,[col('4a4426'),col('5c4a28')],5,(3,7))
    cs=[col(c) for c in('8a4a1c','a5641f','6e2a18','7a5a24','53301a','9a7a30','8c3418')];P=sorted((R.randrange(256),R.randrange(512)) for _ in range(9500))
    sp=[[(0,0),(1,0),(2,0),(1,-1)],[(0,0),(1,0),(1,1),(2,1)],[(0,0),(1,-1),(1,0),(2,-1)],[(0,0),(1,0)],[(0,0),(1,0),(0,1),(1,1),(2,0)]]
    for v,u in P:
        if R.random()>k[v,u]:continue
        c=np.array(R.choice(cs))*R.uniform(.50,1.12);L_=R.choice(sp)
        for a,b in L_:im[(v+b+1)%256,(u+a+1)%512]*=.60
        for q,(a,b) in enumerate(L_):im[(v+b)%256,(u+a)%512]=c*(1.22-.16*q)
    return im
def tufts(im,n,cs,seed,mask,ln=(6,12),per=(9,18)): # grass that grew together, with the dark at its roots
    R=random.Random(seed);yy,xx=np.mgrid[-5:6,-9:10];sh=np.clip(1-(xx/8.)**2-(yy/3.4)**2,0,1)**.8
    for v0,u0 in sorted((R.randrange(256),R.randrange(512)) for _ in range(n)):
        if R.random()>mask[v0,u0]:continue
        Y=(v0+yy)%256;X=(u0+xx)%512;im[Y,X]*=(1-.42*sh)[...,None];c0=np.array(R.choice(cs))*R.uniform(.85,1.15)
        for _ in range(R.randint(*per)):
            u=u0+R.gauss(0,3.4);v=int(v0+R.gauss(0,1.2));l=R.randint(*ln);sl=(u-u0)*.075+R.uniform(-.12,.16)
            for k in range(l):t=k/l;im[(v-k)%256,int(u+sl*k*(.35+t))%512]=c0*(.34+.92*t)
    return im
def T_snow(): # wind has been at it: hard little ridges, sharp on the lee side, soft on the other
    w1=fbm(4,31,3);w2=fbm(9,35,3);ph=(5*A+11*B)/512.+w1*3.6+w2*1.1;f=ph-np.floor(ph);rg=np.where(f<.80,(f/.80)**1.5,1-(f-.80)/.20);mk=np.clip(fbm(4,36,3)*3.4-1.45,0,1)
    ph2=(9*A+23*B)/512.+w1*5.2+w2*2.4;f2=ph2-np.floor(ph2);rg2=np.where(f2<.82,(f2/.82)**1.4,1-(f2-.82)/.18);h=w1*34+rg*mk*mk*3.6+rg2*np.clip(fbm(7,38,3)*3-1.2,0,1)*1.5+fbm(24,32,3)*3.0+fbm(70,39,2)*1.2
    h=blob(h,9,33,(16,34),5);h=prints(h,5,34,-3.6);b=soft(h,.44,1.05,.026)
    im=fin(mix(col('6f7f9c'),col('d2dae2'),np.clip((b-.60)*1.9,0,1)),np.clip(b*.56+.46,0,1.13));R=np.random.RandomState(5)
    for _ in range(260):v,u=R.randint(256),R.randint(512);im[v,u]=np.clip(im[v,u]*1.0+.22,0,1) # frost catching the sun
    im=stones(im,h,13,[col('565b66'),col('666b74')],6,(2,4.5));return clumps(im,30,[col('6a5c40'),col('54503c'),col('7a6e50')],7,(3,8),(6,11))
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
def T_ice(): # a floor of ice slabs, cracked under old weight
    d1,d2,i=vor(7,91,.8);e=d2-d1;a1,a2,_=vor(19,92,.95);e2=a2-a1;h=np.clip(e*5,0,1)*7+fbm(18,93,3)*4;im=fin(mix(col('2c4558'),col('587a90'),np.clip(i*.7+fbm(5,94)*.6-.1,0,1)),soft(h,.42,.8,.03));vein=np.clip(1-e2/.045,0,1)*np.clip(fbm(6,95)*3-1.1,0,1);im=mix(im,col('a8c8d8'),vein*.55);im=mix(im,col('0e1a24'),np.clip(1-e/.05,0,1)*.9);sn=np.clip(fbm(5,96,4)*5-2.7,0,1);im=mix(im,col('98a8ba')*np.ones_like(im)*soft(fbm(24,97,3)*7)[...,None],sn)
    return stones(im,h,40,[col('4e525c'),col('7f9fb0')],16,(1.5,3.5))
L=[T_heath,T_dirt,T_leaf,T_snow,T_ash,T_pave,T_flag,T_cave,T_bog,T_ice]
if __name__=='__main__':
    ims=[(f()*255).astype(np.uint8) for f in L];o=np.concatenate(ims,0);Image.fromarray(o).save('../art/ground.png');Image.fromarray(np.concatenate([np.concatenate(ims[k:k+3],1) for k in(0,3,6)],0)).save('/tmp/gr.png')
