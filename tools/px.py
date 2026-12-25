import ctypes,os,math,colorsys,subprocess
import numpy as np
from PIL import Image
H=os.path.dirname(os.path.abspath(__file__));so='/tmp/sdf.so'
if not os.path.exists(so) or os.path.getmtime(so)<os.path.getmtime(H+'/sdf.c'):subprocess.check_call(['gcc','-O3','-march=native','-ffast-math','-shared','-fPIC','-o',so,H+'/sdf.c','-lm'])
lib=ctypes.CDLL(so);F=ctypes.c_float
class Prim(ctypes.Structure):_fields_=[('type',ctypes.c_int),('mat',ctypes.c_int),('blend',F),('inv',F*12),('p',F*6),('bc',F*3),('br',F)]
class Mat(ctypes.Structure):_fields_=[('ramp',(F*3)*7),('pat',ctypes.c_int),('ps',F),('pa',F),('emis',F),('spec',F)]
PITCH=math.radians(42)
def hexc(h):h=h.lstrip('#');return [int(h[i:i+2],16)/255 for i in (0,2,4)]
SAT=1.0
def ramp(h):
    r,g,b=hexc(h);hh,l,s=colorsys.rgb_to_hls(r,g,b);out=[]
    for i in range(7):
        k=(i-3)/3.
        # shadows lean violet, lights lean yellow
        tgt=.70 if k<0 else .13;d=((tgt-hh+.5)%1)-.5;h2=(hh+d*min(abs(d)*3,1)*abs(k)*(.24 if k<0 else .22))%1
        l2=l*(1+k*.74) if k<0 else l+(min(.95,l+.34)-l)*k*.95
        s2=min(1,s*(1+(.15 if k<0 else .10)*abs(k)))
        s2*=SAT
        out.append(colorsys.hls_to_rgb(h2,max(.02,l2),s2))
    return out
PAT=dict(none=0,planks=1,brick=2,shingle=3,cobble=4,leaf=5,thatch=6,fur=7,facet=8,logs=9,crack=10,rock=11,ice=12,ember=13)
class Sc:
    sub=None # another smith, other metals
    def __init__(s):s.P=[];s.M=[];s.mk={};s.st=[np.eye(4)]
    def mat(s,c,pat='none',ps=3,pa=1,emis=0,spec=0):
        c=s.sub.get(c,c) if s.sub else c;k=(c,pat,ps,pa,emis,spec)
        if k not in s.mk:
            m=Mat();r=ramp(c)
            for i in range(7):
                for j in range(3):m.ramp[i][j]=r[i][j]
            m.pat=PAT[pat];m.ps=ps;m.pa=pa;m.emis=emis;m.spec=spec;s.mk[k]=len(s.M);s.M.append(m)
        return s.mk[k]
    def push(s,pos=(0,0,0),rx=0,ry=0,rz=0,sc=1):
        s.st.append(s.st[-1]@xf(pos,rx,ry,rz,sc));return s
    def pop(s):s.st.pop()
    def __enter__(s):return s
    def __exit__(s,*a):s.pop()
    mute=False # this pass does not want it
    def add(s,t,p,m,pos=(0,0,0),rx=0,ry=0,rz=0,k=0,r=None):
        if s.mute:return
        q=Prim();q.type=t;q.mat=m;q.blend=k;M=s.st[-1]@xf(pos,rx,ry,rz);sc=np.linalg.norm(M[:3,0]);R=M[:3,:3]/sc;I=np.eye(4);I[:3,:3]=R.T;I[:3,3]=-R.T@M[:3,3]
        for i in range(12):q.inv[i]=I[i//4,i%4]
        dim={3:2,4:3}.get(t,6)
        for i,v in enumerate(p):q.p[i]=v*sc if not((t==4 and i==3)or(t==7 and i==3)or(t==8 and i==3)or(t==11 and i>=2)or(t==12 and i>=4)) else v
        b=[abs(x)*sc for x in p[:3]];q.br=(math.sqrt(sum(x*x for x in b))+1)*1.05+(abs(p[0])+abs(p[1]))*sc*(1 if t==6 else 0);
        if t in(2,4,5,7,9,10):q.br=(sum(abs(v) for v in p[:3]))*sc+1
        if t==11:q.br=(p[0]+p[1])*sc+1
        if t==12:q.br=(p[2]+max(p[0],p[1])+p[3]*3)*sc+1
        q.bc[:]=M[:3,3];s.P.append(q)
    def cloth(s,w0,w1,L,amp,m,pos=(0,0,0),ph=0,tear=1,**k):s.add(12,(w0,w1,L,amp,ph,tear),m,pos,**k)
    def ell(s,r,m,pos=(0,0,0),**k):s.add(0,r if isinstance(r,(tuple,list)) else (r,r,r),m,pos,**k)
    def box(s,h,m,pos=(0,0,0),rd=0.,**k):s.add(1,(*h,rd),m,pos,**k)
    def cone(s,r1,r2,h,m,pos=(0,0,0),**k):s.add(2,(r1,r2,h),m,pos,**k)
    def cyl(s,r,h,m,pos=(0,0,0),rd=0.,**k):s.add(3,(r,h,rd),m,pos,**k)
    def fru(s,r1,r2,h,m,pos=(0,0,0),n=0,**k):s.add(4,(r1,r2,h,n),m,pos,**k)
    def gab(s,w,h,d,m,pos=(0,0,0),**k):s.add(5,(w,h,d),m,pos,**k)
    def tor(s,R,r,m,pos=(0,0,0),**k):s.add(6,(R,r),m,pos,**k)
    def hip(s,w,h,d,m,pos=(0,0,0),top=1,**k):s.add(7,(w,h,d,top),m,pos,**k)
    def cry(s,r,u,d,m,pos=(0,0,0),n=5,**k):s.add(8,(r,u,d,n),m,pos,**k)
    def slab(s,w,h,d,t,m,pos=(0,0,0),**k):s.add(9,(w,h,d,t),m,pos,**k)
    def blade(s,w,l,t,tip,m,pos=(0,0,0),**k):s.add(10,(w,l,t,tip),m,pos,**k)
    def arc(s,R,r,a,e,m,pos=(0,0,0),**k):s.add(11,(R,r,a,e),m,pos,**k)
    def limb(s,a,b,r1,r2,m,k=0):
        a=np.array(a,float);b=np.array(b,float);d=b-a;h=np.linalg.norm(d)+1e-6;d/=h
        rx=math.degrees(math.acos(max(-1,min(1,d[1]))));ry=math.degrees(math.atan2(d[0],d[2]))
        s.add(2,(r1,r2 if abs(r1-r2)<h*.95 else r1,h),m,tuple(a),rx=rx,ry=ry,k=k)
    def img(s,W,Hh,ax,ay,scale=1,outline=1,pitch=PITCH,grad=0):
        out=np.zeros((Hh,W,4),np.uint8);P=(Prim*len(s.P))(*s.P);M=(Mat*len(s.M))(*s.M)
        lib.render(P,len(s.P),M,W,Hh,F(ax),F(ay),F(pitch),F(scale),outline,out.ctypes.data_as(ctypes.c_void_p),grad);return out
def zbuf(W,H): # the depth of the last picture lands here
    z=np.zeros((H,W),np.float32);ctypes.c_void_p.in_dll(lib,'ZB').value=z.ctypes.data;return z
def zoff():ctypes.c_void_p.in_dll(lib,'ZB').value=None
def xf(pos,rx=0,ry=0,rz=0,sc=1):
    a,b,c=map(math.radians,(rx,ry,rz));X=np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]]);Y=np.array([[math.cos(b),0,math.sin(b)],[0,1,0],[-math.sin(b),0,math.cos(b)]]);Z=np.array([[math.cos(c),-math.sin(c),0],[math.sin(c),math.cos(c),0],[0,0,1]])
    M=np.eye(4);M[:3,:3]=(Y@X@Z)*sc;M[:3,3]=pos;return M
def sheet(ims,cols,path,scale=1,bg=None):
    h=max(i.shape[0] for i in ims);w=max(i.shape[1] for i in ims);R=(len(ims)+cols-1)//cols;o=np.zeros((R*h,cols*w,4),np.uint8)
    for k,i in enumerate(ims):
        y=(k//cols)*h+h-i.shape[0];x=(k%cols)*w+(w-i.shape[1])//2;o[y:y+i.shape[0],x:x+i.shape[1]]=i
    im=Image.fromarray(o)
    if bg:b=Image.new('RGBA',im.size,bg);b.alpha_composite(im);im=b
    if scale>1:im=im.resize((im.width*scale,im.height*scale),0)
    im.save(path)
