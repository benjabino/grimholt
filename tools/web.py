"""The ability web: one slab of dark stone, with every line and every socket cut into it. art/web.png is one hero's side, 2300 wide,
   and repeats without a seam. Positions come from data.gd, so what the game lights up sits exactly in the cuts."""
import json,os,re
import numpy as np,cv2
from PIL import Image
H0=os.path.dirname(os.path.abspath(__file__));src=open(H0+'/../data.gd').read()
J=lambda n:json.loads(re.search(r'const '+n+r' := (\[.*?\])(?= #|\n(?:const|##))',src,re.S).group(1))
ASH,WAT,OAT,PAR=J('ASH'),J('WAT'),J('OAT'),J('PAR');SPAN=int(re.search(r'const SPAN := (\d+)',src).group(1));H=J('ASHZ')[1];OY=J('FOOT')[1];W=SPAN;OX=W//2
M=300;WW=W+2*M;R=np.random.RandomState(7)
at=lambda p:np.array([M+OX+p[0],OY-p[1]],np.float32)
unit=lambda v:v/(np.hypot(*v)+1e-6)
def bow(a,z,c): # the arcs of a ring. the game knows the same curve
    u=unit(z-a);o=unit((a+z)/2-c);d1=unit(u+.55*o);d2=unit(u-.55*o);L=np.hypot(*(z-a));t=np.linspace(0,1,25)[:,None];c1=a+d1*L*.38;c2=z-d2*L*.38
    return a*(1-t)**3+3*c1*t*(1-t)**2+3*c2*t*t*(1-t)+z*t**3
big,small,thin=[],[],[]
ln=lambda a,z:np.array([at(a),at(z)])
for b in range(3):
    big.append(ln(ASH[23][0],ASH[b][0]))
    for i in range(1,16):(big if i<10 else small).append(ln(ASH[b][PAR[i]],ASH[b][i]))
for q in range(2):
    for b,i in((q,8),(q+1,4)):small.append(ln(ASH[b][i],ASH[3][q]))
for w in range(18):
    p=[at(v) for v in ASH[4+w]];c=(p[1]+p[2])/2;small.append(ln(ASH[WAT[w][0]][WAT[w][1]],ASH[4+w][0]))
    for x,y in((0,1),(0,2),(1,3),(2,3)):small.append(bow(p[x],p[y],c))
for q in range(6):small.append(ln(ASH[OAT[q][0]][OAT[q][1]],ASH[22][q]))
for w,s in((2,-1),(14,1)):n=ASH[4+w][3];small.append(ln(n,[s*(SPAN/2+40),n[1]]))
def mask(L,t):
    m=np.zeros((H,WW),np.uint8)
    for p in L:cv2.polylines(m,[np.round(p*16).astype(np.int32)],False,255,t,cv2.LINE_AA,4)
    return m
h=np.zeros((H,WW),np.float32)
def groove(L,t,d):
    global h
    m=mask(L,t);D=cv2.distanceTransform((m>127).astype(np.uint8),cv2.DIST_L2,5);h-=np.minimum(D,t/2)/(t/2)*d;return m>127
def rnd(sh,k):return cv2.resize(cv2.GaussianBlur(R.rand(sh[0]//k+3,sh[1]//k+3).astype(np.float32),(0,0),1),(sh[1],sh[0]),interpolation=cv2.INTER_CUBIC)
def tile(f): # made to meet itself at the edge
    c=f[:,M:M+W].copy();e=140;t=np.linspace(0,1,e)[None];t=t*t*(3-2*t);c[:,:e]=c[:,:e]*t+f[:,M+W:M+W+e]*(1-t);o=np.concatenate([c[:,-M:],c,c[:,:M]],1);return o
nz=lambda k:(lambda n:(n-n.mean())/n.std())(tile(rnd((H,WW),k)))
base=nz(190)*.5+nz(70)*.35;grit=nz(3)*.5+nz(7)*.5;streak=tile(cv2.GaussianBlur(R.rand(H,WW).astype(np.float32),(0,0),sigmaX=9,sigmaY=.9));streak=(streak-streak.mean())/streak.std()
h+=grit*.10+streak*.14+nz(24)*.35
# faint old rings, cut long before anything else
for r,t,d in((62,3,1.2),(92,3,1.2),(420,2,.7),(428,2,.7),(720,2,.7),(1010,2,.7),(1018,2,.7)):
    m=np.zeros((H,WW),np.uint8);c=at((0,58));cv2.ellipse(m,(int(c[0]*16),int(c[1]*16)),(r*16,r*16),0,0,360,255,t,cv2.LINE_AA,4);h-=m/255.*d
for w in range(18):
    c=(at(ASH[4+w][1])+at(ASH[4+w][2]))/2;m=np.zeros((H,WW),np.uint8);cv2.circle(m,(int(c[0]*16),int(c[1]*16)),78*16,255,2,cv2.LINE_AA,4);h-=m/255.*.8
# runes round the first seal
RN=[[(0,0,0,20),(0,18,8,22),(0,12,8,16)],[(0,0,0,20),(0,20,8,14),(8,14,8,0)],[(0,0,0,20),(0,16,7,11),(7,11,0,6)],[(0,0,0,20),(0,20,7,15),(0,14,7,9)],[(0,0,0,20),(0,20,7,15),(7,15,0,10),(0,10,8,0)],[(0,0,0,20),(0,8,7,18)],[(0,0,0,20),(0,14,8,6)],[(0,20,8,10),(8,10,0,0)],[(4,0,4,20),(0,12,8,8)],[(0,0,0,20),(8,0,8,20),(0,14,8,8)],[(4,0,4,20),(4,20,0,14),(4,20,8,14)],[(0,0,0,20),(0,20,8,20),(8,20,0,10)]]
m=np.zeros((H,WW),np.uint8);c=at((0,58))
for k in range(24):
    a=k/24*2*np.pi;ca,sa=np.cos(a),np.sin(a)
    for x0,y0,x1,y1 in RN[k%12]:
        q=[(((x-4)*.72)*ca-(-(y-10)*.72-77)*sa,((x-4)*.72)*sa+(-(y-10)*.72-77)*ca) for x,y in((x0,y0),(x1,y1))];cv2.line(m,*[(int((c[0]+u)*16),int((c[1]+v)*16)) for u,v in q],255,2,cv2.LINE_AA,4)
rune=m/255.;h-=rune*1.7
# cracks
def crack(x,y,a,n,w):
    P=[(x,y)]
    for _ in range(n):a+=R.uniform(-.55,.55);x+=np.cos(a)*7;y+=np.sin(a)*7;P.append((x,y))
    m=np.zeros((H,WW),np.uint8);cv2.polylines(m,[np.round(np.array(P)*16).astype(np.int32)],False,255,1,cv2.LINE_AA,4);global h;h-=m/255.*w
    if n>8 and w>.8:crack(*P[len(P)//2],a+R.choice([-1,1])*.9,n//2,w*.75)
for _ in range(26):crack(R.uniform(M+60,M+W-60),R.uniform(0,H),R.uniform(0,6.28),R.randint(9,26),1.5)
flat=h.copy();g1=groove(big,11,3.8);g2=groove(small,7,2.8)
# the sockets: iron round a hole
met=np.zeros((H,WW),np.float32);hole=met.copy();red=met.copy();yy,xx=np.mgrid[0:H,0:WW].astype(np.float32)
def sock(p,r,kind,rim=4.5,rd=0):
    c=at(p);x0,x1=int(c[0]-r-14),int(c[0]+r+14);y0,y1=max(0,int(c[1]-r-14)),min(H,int(c[1]+r+14));X=xx[y0:y1,x0:x1]-c[0];Y=yy[y0:y1,x0:x1]-c[1]
    d={'o':np.hypot(X,Y),'s':np.maximum(np.abs(X),np.abs(Y)),'d':(np.abs(X)+np.abs(Y))*.7071}[kind]-r;A=(d<rim)&(d>=0);B=d<0;hs=h[y0:y1,x0:x1];hs[B]=-6+np.clip(d[B]+3,0,3)*1.2
    e=1-np.abs(d/rim*2-1);hs[A]=1.0+2.6*np.sqrt(np.clip(e[A],0,1));C=(d>=rim)&(d<rim+3);hs[C]-=(1-(d[C]-rim)/3)*1.8;met[y0:y1,x0:x1][A]=1;hole[y0:y1,x0:x1][B]=1
    if rd:red[y0:y1,x0:x1][A]=1
    if kind!='o' or r>25:
        for k in range(4):
            a=k*np.pi/2+(np.pi/4 if kind!='d' else 0);q=(r+rim*.5)*(1.4142 if kind!='o' else 1);D=np.hypot(X-np.cos(a)*q,Y-np.sin(a)*q);E=D<3.6;hs[E]=2.4+1.9*np.sqrt(1-(D[E]/3.6)**2);met[y0:y1,x0:x1][E]=1
K=['s','o','o','s','o','d','o','s','o','d']
for b in range(3):
    for i in range(16):sock(ASH[b][i],(22 if K[i]=='s' else 21.5 if K[i]=='o' else 20) if i<10 else 14.5,K[i] if i<10 else 's',4.5 if i<10 else 3.4)
for q in range(2):sock(ASH[3][q],20,'d')
for w in range(18):
    for i in range(4):sock(ASH[4+w][i],12.5 if i<3 else 20.5,'o',3.2 if i<3 else 5)
for q in range(6):sock(ASH[22][q],20,'d',5,1)
sock(ASH[23][0],27,'o',6)
hb=cv2.GaussianBlur(h,(0,0),.6);gx=cv2.Sobel(hb,cv2.CV_32F,1,0,ksize=3)/8;gy=cv2.Sobel(hb,cv2.CV_32F,0,1,ksize=3)/8;s=1.5;nz_=1/np.sqrt(1+(gx*s)**2+(gy*s)**2);L=np.array([-.55,-.66,.51]);L/=np.linalg.norm(L)
dif=np.clip((-gx*s*L[0]-gy*s*L[1]+L[2])*nz_,0,1.3)/L[2];spec=np.clip((-gx*s*L[0]-gy*s*L[1]+L[2]*1.1)*nz_,0,1)**9
occ=np.clip((cv2.GaussianBlur(h,(0,0),5)-h)*.13,0,.55)
col=np.array([57,55,52],np.float32)*(1+.10*base[...,None])+np.array([4.5,1.6,-1.4])*np.clip(nz(120),0,2)[...,None]+np.array([-1.6,.4,2])*np.clip(nz(150),0,2)[...,None]
iron=np.array([98,90,78],np.float32);iron=iron*(1-red[...,None])+np.array([112,62,48])*red[...,None];col=col*(1-met[...,None])+iron*met[...,None]
v=(.20+.80*dif)*(1-occ);col=col*v[...,None]+(spec*met)[...,None]*np.array([150,132,100])*.55
gr=((g1|g2)&(met<.5)&(hole<.5)).astype(np.float32);col=col*(1-gr[...,None]*.42);col=col*(1-hole[...,None]*.72)+np.array([5,4,4])*hole[...,None]*.72
r=np.hypot((xx-at((0,0))[0])/1500,(yy-(OY-430))/980);col=col*np.clip(1.12-.42*r**2,.55,1.12)[...,None]
e=np.clip(np.minimum(yy,H-1-yy)/46,0,1)[...,None];e=e*e*(3-2*e);col=col*e+np.array([13,12,11])*(1-e) # and darkness above and below it
o=np.clip(col[:,M:M+W],0,255).astype(np.uint8);Image.fromarray(o).quantize(128,Image.Quantize.MEDIANCUT,dither=0).save(H0+'/../art/web.png')
i=(R.rand(8,8,3)*0+col[4:40,M:M+W].mean((0,1))).astype(np.uint8);print('web',o.shape,'edge colour top',col[4:40,M:M+W].mean((0,1)).round(),'bottom',col[-40:-4,M:M+W].mean((0,1)).round())
