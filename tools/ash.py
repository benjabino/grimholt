"""The ash your abilities grow on. Every limb runs through the places data.gd gives it, so what the game lights up is the wood itself.
   art/ash.png: the tree. art/ashbg.png: the sky behind it. art/ashleaf.png: leaves, grey, coloured by the limb."""
import ctypes,json,os,re,sys,subprocess
import numpy as np
from PIL import Image
H0=os.path.dirname(os.path.abspath(__file__));so='/tmp/ash.so'
if not os.path.exists(so) or os.path.getmtime(so)<os.path.getmtime(H0+'/ash.c'):subprocess.check_call(['gcc','-O3','-march=native','-ffast-math','-shared','-fPIC','-o',so,H0+'/ash.c','-lm'])
C=ctypes.CDLL(so);fp=ctypes.POINTER(ctypes.c_float);P=lambda a:a.ctypes.data_as(fp)
src=open(H0+'/../data.gd').read();J=lambda n:json.loads(re.search(r'const '+n+r' := (\[.*?\])(?= #|\n(?:const|##))',src,re.S).group(1));ASH=J('ASH');WAT=J('WAT');OAT=J('OAT');PAR=J('PAR')
W,H=J('ASHZ');OX,OY=J('FOOT') # the foot of the trunk, in the picture
R=np.random.RandomState(11)
h=np.zeros((H,W),np.float32);S=h.copy();A=h.copy();I=h.copy();G=h.copy()
def at(p):return np.array([OX+p[0],OY-p[1]],float)
def unit(v):return v/(np.hypot(*v)+1e-6)
def way(b,i): # which way the wood runs where it passes this place (the game knows the same rule)
    p=np.array(ASH[b][i],float)
    if b==3:return np.array([0,1.])
    q=np.array(ASH[b][PAR[i]],float) if PAR[i]>=0 else np.array([0,135.]);return unit(p-q)
def curve(a,b,da,db,n=40):
    L=np.hypot(*(b-a));t=np.linspace(0,1,n)[:,None];c1=a+da*L*.38;c2=b-db*L*.38;return a*(1-t)**3+3*c1*t*(1-t)**2+3*c2*t*t*(1-t)+b*t**3
def limb(pts,r0,r1,idn,lift=0,wob=0,pw=1.):
    d=np.r_[0,np.cumsum(np.hypot(*np.diff(pts,axis=0).T))];n=max(4,int(d[-1]*1.3));u=np.linspace(0,d[-1],n);x=np.interp(u,d,pts[:,0]);y=np.interp(u,d,pts[:,1]);t=u/d[-1];r=r1+(r0-r1)*(1-t)**pw
    r=r*(1+.07*np.sin(u*.045+idn*2.1)+.04*np.sin(u*.13+idn))
    if wob:x=x+wob*np.sin(u*.05+idn);y=y+wob*np.sin(u*.043+idn*1.7)
    a=np.stack([x,y,r,u],1).astype(np.float32);C.sweep(P(h),P(S),P(A),P(I),W,H,P(a),len(a),ctypes.c_float(idn),ctypes.c_float(lift),ctypes.c_float(idn*37))
flip=np.array([1,-1.])
def edge(pa,pb,da,db,r0,r1,idn,lift=0):limb(curve(at(pa),at(pb),da*flip,db*flip),r0,r1,idn,lift)
def twig(p,d,L,r,dep,idn): # what winter left
    q=p+d*L;m=(p+q)/2+np.array([-d[1],d[0]])*L*R.uniform(-.14,.14);limb(curve(p,q,unit(m-p),unit(q-m),14),r,max(.8,r*.55),idn,0)
    if dep<=0:return
    for k in range(R.randint(2,4)):
        a=R.uniform(-.85,.85);c,s=np.cos(a),np.sin(a);nd=unit(np.array([d[0]*c-d[1]*s,d[0]*s+d[1]*c])+np.array([0,-.16]));twig(p+(q-p)*R.uniform(.45,1),nd,L*R.uniform(.52,.8),max(.8,r*.58),dep-1,idn+.01*k+1)
n=1.
# roots
for x,y,r in((-460,-52,28),(-300,-62,34),(-150,-68,37),(26,-72,32),(178,-68,37),(325,-60,33),(480,-48,26),(-620,-36,16),(640,-34,16)):
    a=np.array([np.sign(x)*24.,46]);limb(curve(at(a),at((x,y)),np.array([np.sign(x)*.5,.85]),np.array([np.sign(x)*.96,.25]),40),r,4,n,0,3,.8);n+=1
limb(np.array([at((0,2)),at((3,52)),at((-3,116)),at((0,190))]),66,46,n,3,3,1.4);n+=1
W0=[30,24,17,15,11,6,17,15,11,6]
up=np.array([0,1.])
ends=[]
for b in range(3):
    s=[-1,0,1][b];st=(s*20.,100. if s else 150.);edge(st,ASH[b][0],unit(np.array([s*.75,1.])),way(b,0),46 if s else 47,34,n);n+=1
    for i in range(1,16):
        p=PAR[i];
        if i<10:edge(ASH[b][p],ASH[b][i],way(b,p),way(b,i),{1:33,2:24,3:21,4:18,5:14,6:24,7:21,8:18,9:14}[i],{1:27,2:20,3:17,4:14,5:9,6:20,7:17,8:14,9:9}[i],n)
        else:edge(ASH[b][p],ASH[b][i],unit(np.array(ASH[b][i],float)-np.array(ASH[b][p],float)),way(b,i),8.5,5,n)
        n+=1
for q in range(2):
    m=np.array(ASH[3][q],float)
    for b,i in((q,8),(q+1,4)):edge(ASH[b][i],m,unit(way(b,i)*.8+unit(m-np.array(ASH[b][i],float))*.8),unit(np.array([.75 if b==q else -.75,.55])),8,5,n);n+=1
# the wheels, and the bargains out at the edge
def bow(a,z,c):u=unit(z-a);o=unit((a+z)/2-c);return unit(u+.55*o),unit(u-.55*o)
for w in range(18):
    b,i=WAT[w];p=[np.array(q,float) for q in ASH[4+w]];a=np.array(ASH[b][i],float);u=unit(p[0]-a);edge(a,p[0],unit(way(b,i)*.5+u),u,8.5,5.5,n);n+=1;c=(p[1]+p[2])/2
    for x,y in((0,1),(0,2),(1,3),(2,3)):d1,d2=bow(p[x],p[y],c);edge(p[x],p[y],d1,d2,5,4.4,n);n+=1
for q in range(6):
    b,i=OAT[q];a=np.array(ASH[b][i],float);z=np.array(ASH[22][q],float);edge(a,z,way(b,i),unit(z-a),10,8,n);n+=1
SPAN=int(re.search(r'const SPAN := (\d+)',src).group(1))
for w,sg in((2,-1),(14,1)): # and the long arm that reaches the next hero's side
    a=np.array(ASH[4+w][3],float);z=np.array([sg*(SPAN/2+7),a[1]+13.]);edge(a,z,unit(np.array([sg*.8,-.35])),unit(np.array([sg*1.,.25])),10,8.5,n);n+=1
# the fine wood beyond the last places
for q in range(6):
    p=at(ASH[22][q]);d=unit(np.array(ASH[22][q],float)-np.array(ASH[OAT[q][0]][OAT[q][1]],float))*flip
    for k in range(6):a=(k-2.5)*.40+R.uniform(-.1,.1);c,s_=np.cos(a),np.sin(a);twig(p,np.array([d[0]*c-d[1]*s_,d[0]*s_+d[1]*c]),R.uniform(56,96),5,3,n);n+=3
for w in range(18):
    p=np.array(ASH[4+w],float);d=unit(p[3]-p[0])*flip
    for k in range(3):a=(k-1)*.62+R.uniform(-.15,.15);c,s_=np.cos(a),np.sin(a);twig(at(p[3]),np.array([d[0]*c-d[1]*s_,d[0]*s_+d[1]*c]),R.uniform(30,52),2.8,2,n);n+=3
for b in range(3):
    for i in(2,3,4,6,7,8,12,13,14,15):
        p=at(ASH[b][i]);d=way(b,i)*flip
        for sg in(-1,1):
            if R.rand()<.6:a=sg*R.uniform(.8,1.35);c,s_=np.cos(a),np.sin(a);twig(p,np.array([d[0]*c-d[1]*s_,d[0]*s_+d[1]*c]),R.uniform(34,56),3.2,2,n);n+=3
for q in range(2):
    p=at(ASH[3][q])
    for a in(-.6,0,.55):twig(p,np.array([np.sin(a),-np.cos(a)]),R.uniform(48,74),3.6,3,n);n+=3
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
C.bark(P(h),P(S),P(A),P(I),W,H,P(G))
# a burl where each thing will sit: the wood swells, and there is a hollow in it
hol=np.zeros((H,W),np.float32);rim=hol.copy()
def burl(p,r):
    c=at(p);d=np.hypot(xx-c[0],yy-c[1]);an=np.arctan2(yy-c[1],xx-c[0]);w=1+.05*np.sin(an*3+p[0])+.035*np.sin(an*7+p[1]);d=d/w;e=r+7
    k=d<e;z=np.sqrt(np.maximum(0,1-((d-r*1.05)/(e-r*1.05+3.2))**2))*8+13+1.6*np.abs(np.sin(an*11+np.sin(an*3)*2));h[k]=np.maximum(h[k],np.where(d[k]<r-1.5,3.5+6*(d[k]/r)**4,z[k]));I[k&(I==0)]=.1
    hol[:]=np.maximum(hol,np.clip((r+.5-d)/3,0,1));rim[:]=np.maximum(rim,np.clip(1-np.abs(d-r-2)/4,0,1))
for b in range(3):
    for i in range(16):burl(ASH[b][i],24.5 if i<10 else 17.5)
for q in range(2):burl(ASH[3][q],27)
for w in range(18):
    for i in range(4):burl(ASH[4+w][i],14.5 if i<3 else 22.5)
for q in range(6):burl(ASH[22][q],26)
burl(ASH[23][0],28)
al=(h>0.4)
gx=np.gradient(h,axis=1);gy=np.gradient(h,axis=0);nz=1/np.sqrt(1+(gx*.62)**2+(gy*.62)**2);nx=-gx*.62*nz;ny=-gy*.62*nz
L=np.array([-.52,-.66,.54]);L/=np.linalg.norm(L);dif=np.clip(nx*L[0]+ny*L[1]+nz*L[2],0,1);B=np.array([.80,.30,.35]);B/=np.linalg.norm(B);bk=np.clip(nx*B[0]+ny*B[1]+nz*B[2],0,1)**2
def blur(a,k):
    c=np.cumsum(np.pad(a,((k+1,k),(0,0)),'edge'),0);a=(c[2*k+1:]-c[:-2*k-1])/(2*k+1);c=np.cumsum(np.pad(a,((0,0),(k+1,k)),'edge'),1);return (c[:,2*k+1:]-c[:,:-2*k-1])/(2*k+1)
occ=np.clip((blur(blur(h,7),7)-h)/16,0,.75)
cav=np.clip((blur(h,2)-h)*.42,-.35,.8)
moss=np.clip((-ny-.38)*2.2,0,1)*np.clip((np.vectorize(lambda v:v)(blur(np.asarray(R.rand(H,W),np.float32),3))-.47)*16,0,1)*np.clip((yy-OY+640)/450,0,1)*(1-hol)
v=(.13+.86*dif)*(1-occ)*(1-np.clip(cav,0,1)*.75)+np.clip(-cav,0,1)*.22
hgt=np.clip((OY-yy)/1000,0,1);wood=np.array([[15,12,14],[34,28,27],[58,48,43],[86,72,61],[118,102,86],[150,135,116]],float);k=np.clip(v*1.12,0,.999)*5;i0=k.astype(int);f=(k-i0)[...,None];col=wood[i0]*(1-f)+wood[np.minimum(i0+1,5)]*f
col=col*(1-.34*hgt[...,None])+np.array([46,56,74])*(bk*.55*(.4+.8*hgt))[...,None] # cold sky on the far side
col=col*(1-moss[...,None]*.7)+np.array([74,88,40])*(.35+.9*dif)[...,None]*(moss*.7)[...,None]
col=col*(1-hol[...,None]*.80)+np.array([9,7,9])*(hol*.80)[...,None]
low=np.clip((OY-yy+64)/90,0,1)[...,None];col=col*(.18+.82*low)
# old cuts in the trunk: someone counted here before you
RN=dict(f=((0,0,0,20),(0,18,8,22),(0,12,8,16)),u=((0,0,0,20),(0,20,8,14),(8,14,8,0)),th=((0,0,0,20),(0,16,7,11),(7,11,0,6)),a=((0,0,0,20),(0,20,7,15),(0,14,7,9)),r=((0,0,0,20),(0,20,7,15),(7,15,0,10),(0,10,8,0)),k=((0,0,0,20),(0,8,7,18)))
cut=np.zeros((H,W),np.float32)
for j,c in enumerate('futhark'.replace('th','T').replace('T','ð')):
    for x0,y0,x1,y1 in RN.get({'ð':'th'}.get(c,c),()):
        a=at((-34+j*11.5,112+3*np.sin(j)));p0=a+np.array([x0*.8,-y0*.8]);p1=a+np.array([x1*.8,-y1*.8])
        for t in np.linspace(0,1,40):q=p0*(1-t)+p1*t;cut[int(q[1]):int(q[1])+2,int(q[0]):int(q[0])+2]=1
cut*=al;hi=np.roll(np.roll(cut,1,0),1,1)*(1-cut);col=col*(1-cut[...,None]*.72)+hi[...,None]*26
rgb=np.clip(col,0,255).astype(np.uint8);pal=Image.fromarray(rgb[al].reshape(1,-1,3)).quantize(48,Image.Quantize.MEDIANCUT,dither=0);out=np.zeros((H,W,4),np.uint8);out[...,:3][al]=np.array(pal.convert('RGB'))[0];out[...,3]=al*255
# the ground it stands in
gd=OY+22+((xx-OX)/1100)**2*66+5*np.sin(xx*.021)+3*np.sin(xx*.057+2);tu=np.asarray(R.rand(W),np.float32);tuft=gd-np.where(tu>.55,tu*7-2,0)[None]*1.;m=(yy>tuft)&~(al&(yy<gd+10));dp=np.clip((yy-gd)/54,0,1)[...,None];sp=np.asarray(R.rand(H,W),np.float32)[...,None]
gc=(np.array([44,48,40])*(1-dp)**2+np.array([13,14,17]))*(.86+.28*sp)*(1-.5*np.clip(np.abs(xx-OX)/1160,0,1))[...,None];out[...,:3][m]=np.clip(gc[m]/6,0,255).round().astype(np.uint8)*6;out[...,3][m]=255
O=H0+'/../art/';Image.fromarray(out).quantize(64,Image.Quantize.FASTOCTREE,dither=0).save(O+'ash.png')
# leaves: an ash leaf is a spray of small blades on one stem. four of them, eight ways round
LS=22;sh=np.zeros((LS*4,LS*8,4),np.uint8)
def leaf(kind,ang):
    k=6;im=np.zeros((LS*k,LS*k),np.float32);lum=im.copy();y,x=np.mgrid[0:LS*k,0:LS*k]/k;c=LS/2
    bl=[(0,-6.5,0,4.2)]+[(s*3.4,-3.4+j*3.6,s*.95,3.4) for j in range(2+kind%2) for s in(-1,1)] if kind<3 else [(0,-3.4,0,5.4),(-3,1,-.8,3.6),(3,1,.8,3.6)]
    ca,sa=np.cos(ang),np.sin(ang);X=(x-c)*ca+(y-c)*sa;Y=-(x-c)*sa+(y-c)*ca
    st=(np.abs(X)<.55)&(Y>-5)&(Y<8);im[st]=1;lum[st]=.55
    for bx,by,ba,bl_ in bl:
        cb,sb=np.cos(ba),np.sin(ba);u=(X-bx)*cb+(Y-by)*sb;w=-(X-bx)*sb+(Y-by)*cb;e=1-(w/bl_)**2;m=(np.abs(u)<1.9*np.clip(e,0,1)**.8)&(np.abs(w)<bl_);im[m]=1;lum[m]=np.where(u[m]<-.2,1.,.72)-.25*(np.abs(u[m])<.25)
    im=im.reshape(LS,k,LS,k).mean((1,3));lum=lum.reshape(LS,k,LS,k).mean((1,3))/np.maximum(im,.01);o=np.zeros((LS,LS,4),np.uint8);o[...,:3]=np.clip(np.round(lum*5)/5*255,0,255)[...,None];o[...,3]=(im>.42)*255;return o
for kd in range(4):
    for a in range(8):sh[kd*LS:(kd+1)*LS,a*LS:(a+1)*LS]=leaf(kd,a*np.pi/4)
Image.fromarray(sh).save(O+'ashleaf.png')
# the sky: cold light low behind the trunk, hills, a few stars
BW,BH=600,276;y,x=np.mgrid[0:BH,0:BW].astype(np.float32);rs=np.random.RandomState(4);ns=sum(blur(blur(rs.rand(BH,BW).astype(np.float32),k),k)*g for k,g in((22,60),(9,14)));ns=(ns-ns.mean())/ns.std()
gl=np.exp(-(((x-300)/235)**2+((y-205)/118)**2));t=np.clip(1-y/BH,0,1)
sky=np.array([10,12,20])[None,None]*(1.1-.5*t[...,None])+np.array([64,80,96])*(gl*.62)[...,None]+np.array([98,84,62])*(np.exp(-(((x-300)/150)**2+((y-240)/46)**2))*.55)[...,None];sky=sky*(1+.13*ns[...,None])
for d,(a,f,c) in enumerate(((36,.012,(27,33,43)),(22,.02,(16,20,27)))):
    ln=BH-34+d*16-a*np.abs(np.sin(np.arange(BW)*f+d*2.2))-7*np.sin(np.arange(BW)*.07+d)-4*np.sin(np.arange(BW)*.19+d*3);m=y>ln[None];sky[m]=np.array(c)*(1+.25*np.clip((y[m]-ln[x[m].astype(int)])/40,0,1))[:,None]+np.array([30,34,38])*(gl[m]*.55)[:,None]
for _ in range(150):
    X,Y=rs.randint(0,BW),int(rs.rand()**1.5*150);b=rs.uniform(30,120)*(1-gl[Y,X]);sky[Y,X]+=b
Image.fromarray(np.clip(sky,0,255).astype(np.uint8)).quantize(120,Image.Quantize.MEDIANCUT,dither=0).save(O+'ashbg.png')
print('ash',W,H)
