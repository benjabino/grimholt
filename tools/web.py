"""The ability web: one round slab of the same stone as every other menu, with each line and each socket cut into it. art/web.png.
   Positions come from data.gd, so what the game lights up sits exactly in the cuts."""
import json,os,re,math
import numpy as np,cv2
from PIL import Image
H0=os.path.dirname(os.path.abspath(__file__));src=open(H0+'/../data.gd').read()
J=lambda n:json.loads(re.search(r'const '+n+r' := (\[.*?\])(?= #|\n(?:const|##))',src,re.S).group(1))
ASH,MID,WAT,OAT,PAR=J('ASH'),J('MID'),J('WAT'),J('OAT'),J('PAR');N=J('ASHZ')[0];C=J('FOOT')[0];OUT=.85;RIM=1668
R=np.random.RandomState(7)
def at(p,k=0):
    x,y=p;x,y=((x,y),(y,-x),(-x,-y),(-y,x))[k%4];return np.array([C+x,C-y],np.float32)
unit=lambda v:v/(np.hypot(*v)+1e-6)
def bow(a,z,c): # the arcs of a ring. the game knows the same curve
    u=unit(z-a);o=unit((a+z)/2-c);d1=unit(u+.55*o);d2=unit(u-.55*o);L=np.hypot(*(z-a));t=np.linspace(0,1,25)[:,None];c1=a+d1*L*.38;c2=z-d2*L*.38
    return a*(1-t)**3+3*c1*t*(1-t)**2+3*c2*t*t*(1-t)+z*t**3
def arc(a,z): # along a circle round the middle
    r=np.hypot(*(a-C));p=math.atan2(*(a-C)[::-1]);q=math.atan2(*(z-C)[::-1]);d=(q-p+math.pi)%(2*math.pi)-math.pi;t=p+d*np.linspace(0,1,25);return np.stack([C+r*np.cos(t),C+r*np.sin(t)],1).astype(np.float32)
big,small=[],[]
ln=lambda a,z:np.array([a,z])
for k in range(4):
    for b in range(3):
        big.append(ln(at(ASH[23][0],k),at(ASH[b][0],k)))
        for i in range(1,16):(big if i<10 else small).append(ln(at(ASH[b][PAR[i]],k),at(ASH[b][i],k)))
    for q in range(2):
        for b,i in((q,8),(q+1,4)):small.append(ln(at(ASH[b][i],k),at(ASH[3][q],k)))
    for w in range(18):
        p=[at(v,k) for v in ASH[4+w]];c=(p[1]+p[2])/2;small.append(ln(at(ASH[WAT[w][0]][WAT[w][1]],k),p[0]))
        for x,y in((0,1),(0,2),(1,3),(2,3)):small.append(bow(p[x],p[y],c))
    for q in range(6):small.append(ln(at(ASH[OAT[q][0]][OAT[q][1]],k),at(ASH[22][q],k)))
    small.append(ln(at(ASH[18][3],k),at(ASH[6][3],k+1)))
    m=lambda i:at(MID[i]);g=12+4*k
    big+=[ln(at(ASH[23][0],k),m(k)),ln(m(k),m(4+k)),arc(m(4+k),m(8+k)),arc(m(8+k),m(4+(k+1)%4)),ln(m(8+k),m(28))]
    small+=[ln(m(8+k),m(g)),ln(m(g),m(g+1)),ln(m(g),m(g+2)),ln(m(g+1),m(g+3)),ln(m(g+2),m(g+3)),ln(m(g+1),m(29+2*k)),ln(m(29+2*k),at(ASH[2][6],k)),ln(m(g+2),m(30+2*k)),ln(m(30+2*k),at(ASH[0][2],k+1))]
def lines(L,t):
    m=np.zeros((N,N),np.uint8)
    for p in L:cv2.polylines(m,[np.round(p*16).astype(np.int32)],False,255,t,cv2.LINE_AA,4)
    return m
def groove(L,t,d):
    global h
    m=lines(L,t);D=cv2.distanceTransform((m>127).astype(np.uint8),cv2.DIST_L2,5);h-=np.minimum(D,t/2)/(t/2)*d;return m>127
def rnd(kx,ky=None):
    ky=ky or kx;g=R.rand(N//ky+4,N//kx+4).astype(np.float32);b=cv2.resize(g,((N//kx+4)*kx,(N//ky+4)*ky),interpolation=cv2.INTER_CUBIC)[ky:ky+N,kx:kx+N].copy();return b
nz=lambda k:(lambda n:(n-n.mean())/n.std())(rnd(k))
yy,xx=np.mgrid[0:N,0:N].astype(np.float32);rr=np.hypot(xx-C,yy-C)
# dressed stone: broad swells, a mason's pecking, no grain. it must never read as wood
swell=nz(210)*.55+nz(84)*.35;h=nz(34)*.34+nz(14)*.20+nz(6)*.17+R.randn(N,N).astype(np.float32)*.10
def dig(m,d):
    global h
    h-=m.astype(np.float32)/255.*d
def ring(c,r,t,d):m=np.zeros((N,N),np.uint8);cv2.circle(m,(int(c[0]*16),int(c[1]*16)),int(r*16),255,t,cv2.LINE_AA,4);dig(m,d)
# old circles, cut long before anything else
mc=(C,C)
for r,t,d in((RIM-22,5,1.9),(RIM-40,2,1.2),(1330,2,.55),(1322,2,.55),(960,2,.6),(690,3,.9),(680,2,.6),(168,3,1.2),(116,3,1.2)):ring(mc,r,t,d)
for k in range(4):
    c=at(ASH[23][0],k)
    for r in(58,84):ring(c,r,2,1.0)
    for w in range(18):ring((at(ASH[4+w][1],k)+at(ASH[4+w][2],k))/2,66,2,.6)
# runes: round the middle, and all along the rim
RN=[[(0,0,0,20),(0,18,8,22),(0,12,8,16)],[(0,0,0,20),(0,20,8,14),(8,14,8,0)],[(0,0,0,20),(0,16,7,11),(7,11,0,6)],[(0,0,0,20),(0,20,7,15),(0,14,7,9)],[(0,0,0,20),(0,20,7,15),(7,15,0,10),(0,10,8,0)],[(0,0,0,20),(0,8,7,18)],[(0,0,0,20),(0,14,8,6)],[(0,20,8,10),(8,10,0,0)],[(4,0,4,20),(0,12,8,8)],[(0,0,0,20),(8,0,8,20),(0,14,8,8)],[(4,0,4,20),(4,20,0,14),(4,20,8,14)],[(0,0,0,20),(0,20,8,20),(8,20,0,10)]]
m=np.zeros((N,N),np.uint8)
def runes(c,r,n,sz,off,t):
    for q in range(n):
        a=(q+off)/n*2*np.pi;ca,sa=np.cos(a),np.sin(a)
        for x0,y0,x1,y1 in RN[(q*5+n)%12]:
            v=[(((x-4)*sz)*ca-(-(y-10)*sz-r)*sa,((x-4)*sz)*sa+(-(y-10)*sz-r)*ca) for x,y in((x0,y0),(x1,y1))];cv2.line(m,*[(int((c[0]+u)*16),int((c[1]+w)*16)) for u,w in v],255,t,cv2.LINE_AA,4)
runes(mc,142,24,1.25,.5,3);runes(mc,RIM-78,132,1.7,.5,4)
for k in range(4):runes(at(ASH[23][0],k),71,18,.72,.5,2)
dig(m,1.7)
def crack(x,y,a,n,w):
    P=[(x,y)]
    for _ in range(n):a+=R.uniform(-.55,.55);x+=np.cos(a)*7;y+=np.sin(a)*7;P.append((x,y))
    q=np.zeros((N,N),np.uint8);cv2.polylines(q,[np.round(np.array(P)*16).astype(np.int32)],False,255,2 if w>1.3 else 1,cv2.LINE_AA,4);dig(q,w)
    if n>8 and w>.8:crack(*P[len(P)//2],a+R.choice([-1,1])*.9,n//2,w*.75)
for _ in range(30):
    a=R.uniform(0,6.28);r=R.uniform(200,1560);crack(C+r*np.cos(a),C+r*np.sin(a),R.uniform(0,6.28),R.randint(9,26),1.5)
for _ in range(16):a=R.uniform(0,6.28);crack(C+RIM*np.cos(a),C+RIM*np.sin(a),a+np.pi+R.uniform(-.4,.4),R.randint(16,40),1.7) # in from the edge
g1=groove(big,11,3.8);g2=groove(small,7,2.8)
# the sockets: iron round a hole
met=np.zeros((N,N),np.float32);hole=met.copy();red=met.copy()
def sock(p,k,r,kind,rim=4.5,rd=0):
    c=at(p,k);x0,x1=int(c[0]-r-14),int(c[0]+r+14);y0,y1=int(c[1]-r-14),int(c[1]+r+14)
    if kind=='d':x0-=10;x1+=10;y0-=10;y1+=10
    X=xx[y0:y1,x0:x1]-c[0];Y=yy[y0:y1,x0:x1]-c[1]
    d={'o':np.hypot(X,Y),'s':np.maximum(np.abs(X),np.abs(Y)),'d':(np.abs(X)+np.abs(Y))*.7071}[kind]-r;A=(d<rim)&(d>=0);B=d<0;hs=h[y0:y1,x0:x1];hs[B]=-6+np.clip(d[B]+3,0,3)*1.2
    e=1-np.abs(d/rim*2-1);hs[A]=1.0+2.6*np.sqrt(np.clip(e[A],0,1));Z=(d>=rim)&(d<rim+3);hs[Z]-=(1-(d[Z]-rim)/3)*1.8;met[y0:y1,x0:x1][A]=1;hole[y0:y1,x0:x1][B]=1
    if rd:red[y0:y1,x0:x1][A]=1
    if kind!='o' or r>25:
        for j in range(4):
            a=j*np.pi/2+(np.pi/4 if kind!='d' else 0);q=(r+rim*.5)*(1.4142 if kind!='o' else 1);D=np.hypot(X-np.cos(a)*q,Y-np.sin(a)*q);E=D<3.6;hs[E]=2.4+1.9*np.sqrt(1-(D[E]/3.6)**2);met[y0:y1,x0:x1][E]=1
K=['s','o','o','s','o','d','o','s','o','d']
for k in range(4):
    for b in range(3):
        for i in range(16):sock(ASH[b][i],k,(22 if K[i]=='s' else 21.5 if K[i]=='o' else 20) if i<10 else 14.5,K[i] if i<10 else 's',4.5 if i<10 else 3.4)
    for q in range(2):sock(ASH[3][q],k,20,'d')
    for w in range(18):
        for i in range(4):sock(ASH[4+w][i],k,12.5 if i<3 else 20.5,'o',3.2 if i<3 else 5)
    for q in range(6):sock(ASH[22][q],k,20,'d',5,1)
    sock(ASH[23][0],k,27,'o',6)
for i,p in enumerate(MID):
    B=i in(8,9,10,11) or 12<=i<28 and i%4==3;sock(p,0,27 if i==28 else 20.5 if B else 12.5,'o',6 if i==28 else 5 if B else 3.2)
# the edge of the stone, chipped by hand
a=np.arctan2(yy-C,xx-C);t=(a+np.pi)/(2*np.pi)*400;ch=np.interp(t.ravel(),np.arange(401),np.convolve(np.tile(R.rand(400)**3,3),np.ones(3)/3,'same')[400:801]).reshape(N,N).astype(np.float32)*26
edge=RIM-ch-rr;inside=edge>0;h-=np.clip(1-edge/16.,0,1)**2*7*inside
hb=cv2.GaussianBlur(h,(0,0),.6);gx=cv2.Sobel(hb,cv2.CV_32F,1,0,ksize=3)/8;gy=cv2.Sobel(hb,cv2.CV_32F,0,1,ksize=3)/8;s=1.5;q=1/np.sqrt(1+(gx*s)**2+(gy*s)**2);L=np.array([-.55,-.66,.51]);L/=np.linalg.norm(L)
dif=np.clip((-gx*s*L[0]-gy*s*L[1]+L[2])*q,0,1.3)/L[2];spec=np.clip((-gx*s*L[0]-gy*s*L[1]+L[2]*1.1)*q,0,1)**9
occ=np.clip((cv2.GaussianBlur(h,(0,0),5)-h)*.13,0,.55)
f=np.clip(nz(230)*.3+.5,0,1)[...,None];col=(np.array([72,65,56],np.float32)*(1-f)+np.array([60,58.5,56],np.float32)*f)*(1+.09*swell[...,None]);st=np.clip(nz(170)-1.0,0,1)[...,None]*.34;col=col*(1-st)+np.array([66,45,31],np.float32)*st # the same colours as the menus
iron=np.array([98,90,78],np.float32);iron=iron*(1-red[...,None])+np.array([112,62,48])*red[...,None];col=col*(1-met[...,None])+iron*met[...,None]
v=(.22+.78*dif)*(1-occ);col=col*v[...,None]+(spec*met)[...,None]*np.array([150,132,100])*.55
gr=((g1|g2)&(met<.5)&(hole<.5)).astype(np.float32);col=col*(1-gr[...,None]*.42);col=col*(1-hole[...,None]*.72)+np.array([5,4,4])*hole[...,None]*.72
col*=np.clip(1.10-.30*(rr/RIM)**2.4,.5,1.1)[...,None]
sh=np.clip(1-np.abs(rr-RIM)/70,0,1)[...,None]*0;col=np.where(inside[...,None],col,np.array([13,12,11],np.float32)*np.clip(1-(rr-RIM)/90.,.25,1)[...,None]*.9)
o=np.clip(col,0,255).astype(np.uint8);z=int(N*OUT);o=cv2.resize(o,(z,z),interpolation=cv2.INTER_AREA);Image.fromarray(o).quantize(160,Image.Quantize.MEDIANCUT,dither=0).save(H0+'/../art/web.png');print('web',o.shape,os.path.getsize(H0+'/../art/web.png'))
