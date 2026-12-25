import math
"""The dark cast: one jointed body wearing different gear, posed and rendered from 8 directions."""
from px import *
from math import sin,cos,pi
import random,px
px.SAT=.70
P30=math.radians(30)
STEEL='#5a6069';RUST='#5e3d2c';LEA='#4c3727';FUR='#5f4c3a';BONE='#b8a888';BRZ='#9a7434';DARK='#24222a'
def kf(l,ph,n=4): # between the keys, not on them
    f=min(max(ph,0),.9999)*n;i=int(f)%len(l);j=min(i+1,len(l)-1);t=f-int(f);t=t*t*(3-2*t);return l[i]+(l[j]-l[i])*t
def lerp(a,b,t):return tuple(a[i]+(b[i]-a[i])*t for i in range(3))
def aim(s,pos,d):
    n=math.sqrt(sum(x*x for x in d))+1e-6;d=[x/n for x in d];return s.push(pos,rx=math.degrees(math.acos(max(-1,min(1,d[1])))),ry=math.degrees(math.atan2(d[0],d[2])))
def ik(a,b,L1,L2,pole):
    d=[b[i]-a[i] for i in range(3)];n=math.sqrt(sum(x*x for x in d))+1e-6
    if n>(L1+L2)*.995:k=(L1+L2)*.995/n;d=[x*k for x in d];n*=k;b=tuple(a[i]+d[i] for i in range(3))
    u=[x/n for x in d];c=(L1*L1-L2*L2+n*n)/(2*n);h=math.sqrt(max(L1*L1-c*c,0));p=[pole[i]-u[i]*sum(pole[j]*u[j] for j in range(3)) for i in range(3)];q=math.sqrt(sum(x*x for x in p))+1e-6
    return tuple(a[i]+u[i]*c+p[i]/q*h for i in range(3)),b
def weapon(s,w,t=1,col=None,v=0):
    if v:return weapon2(s,w,t,col)
    st=s.mat(col or ['',STEEL,'#8d99a8','#a08a6a','#7a86b8','#c8a860'][t],'none',3,1,0,.95);h=s.mat('#3a281c','logs',1.6);g=s.mat(BRZ,spec=.8)
    if w=='brand':return brand(s,PHASE[0])
    if w=='wreck':
        ru=s.mat('#6a4a34','rock',2.2,1.5,0,.45);iron=s.mat('#59656a','fur',2.2,1.2,0,.8);v_=s.mat('#3f8a6a','rock',2.4,1.4,0,.3);wr=s.mat('#2a2420','thatch',1.2,1.2)
        s.cyl(1.0,5.2,wr,(0,-1.6,0));s.ell((1.9,1.6,1.4),g,(0,-7.6,0));[s.limb((0,3.2,0),(x*6.4,4.6+.8*(x>0),0),1.35,.8,v_) for x in(-1,1)];s.ell(1.7,g,(0,3.3,.3))
        s.blade(2.7,33,1.0,6,iron,(0,4,0));s.box((.75,12,1.12),s.mat('#1c2426','fur',2,.9,0,.2),(0,17,0),rd=.3)
        for i in range(11):y=6+i*2.7;x=(1 if i%2 else -1);s.ell((1.0+.3*sin(i*2.1),1.2,1.0),ru if i%3 else v_,(x*(2.5-.02*y),y,.2*sin(i)),k=.5)
        [s.cone(.8,.45,1.0,s.mat('#b8b49c','fur',1.4,1.2),(1.5*sin(i*2.3),9+i*4.1,1.0),rx=80) for i in range(6)];[s.cloth(.7,.4,5+i,.6,s.mat('#3c5230','thatch',1.6,1.2),((i-1)*2.2,5.2,.8),ph=i*2,tear=1) for i in range(3)]
        return
    if w=='sword':s.cyl(.9,4,h,(0,-1,0));s.ell(1.4,g,(0,-5.6,0));s.box((4.6,.8,1.1),g,(0,3.4,0),rd=.4);s.blade(1.9,31,.8,7,st,(0,4,0));s.box((.4,10,.95),s.mat('#3a3e48'),(0,14,0))
    elif w=='axe':
        s.cyl(.95,15,h,(0,8,0));s.box((1.7,2.9,1.5),st,(0,20,0),rd=.5);[s.tor(1.25,.35,g,(0,y,0)) for y in(15.6,24.2)]
        def R_(a):return 9.4+max(0,-a)*.055+max(0,a)*.02
        for k in range(8): # one bearded blade, forged wide at the edge
            a=-50+k*12;R=R_(a);s.box((R*.44,R*.125,.62),st,(R*.52*math.cos(math.radians(a)),20.4+R*.52*math.sin(math.radians(a)),0),rz=a,rd=.15)
        ed=s.mat('#a9b0b6','fur',2,.5,0,.95);P_=[(R_(a)*math.cos(math.radians(a)),20.4+R_(a)*math.sin(math.radians(a)),0) for a in range(-56,44,11)]
        for p,q in zip(P_,P_[1:]):s.limb(p,q,.72,.72,ed)
        s.cone(1.5,.2,5.2,st,(-1,20.4,0),rz=90)
    elif w=='staff':
        s.cyl(.95,24,s.mat('#4a3624','thatch',2,.8),(0,4,0));[s.limb((0,27,0),(x,34,0),.9,.5,s.mat('#4a3624')) for x in(-3.4,3.4)];s.cry(2.2,4,4,s.mat(col or ['','#58b8e8','#5ad8a0','#ff7a3a','#b060e0','#ffd870'][t],emis=.8),(0,33,0),n=6)
    elif w=='wand':s.cone(1,.6,13,s.mat(BONE,'thatch',2,.7),(0,-2,0));s.cry(1.6,3,2,s.mat(col or ['','#58b8e8','#5ad8a0','#ff7a3a','#b060e0','#ffd870'][t],emis=.85),(0,13,0),n=6)
    elif w=='dagger':s.cyl(.8,2.4,h);s.box((2.4,.6,.9),g,(0,2.6,0));s.blade(1.4,12,.7,6,st,(0,3,0))
    elif w=='claw':s.box((2.2,1.4,1.6),h,(0,1,0));[s.cone(.75,.1,12,st,(x,1.5,0),rz=-x*3.4) for x in(-1.8,0,1.8)]
    elif w=='bow':
        c=s.mat('#5a3c22','logs',3,.7,0,.3)
        for q in(1,-1):s.limb((0,0,0),(0,10*q,1.6),1.1,1,c);s.limb((0,10*q,1.6),(0,17*q,-2.4),1,.6,c);s.limb((0,17*q,-2.4),(0,19*q,-1),.6,.4,g)
        s.cyl(1.3,2.6,h);s.cyl(.22,17,s.mat('#a89a7c'),(0,0,-2.8))
    elif w=='xbow':s.box((1.1,8.6,1.1),s.mat('#4a3422','planks',2),(0,4,0));c=s.mat(STEEL,spec=.6);[s.limb((0,11,0),(x,7.6,0),1.1,.6,c) for x in(-9,9)];[s.limb((x,7.6,0),(0,3,.8),.25,.25,s.mat('#a89a7c')) for x in(-9,9)];s.blade(.7,8,.5,2,st,(0,6,1.4));s.box((1.6,1.2,1.8),g,(0,11,0))
def bow_(s,dn=0,arrow=False,look=None): # a war bow that bends, with a string that goes where the hand goes
    lk=1 if look is None else look;c=s.mat(['#6e5034','#8a5c30','#cfc2a0','#2c2a34'][lk],'logs',3,.6,0,.45);g=s.mat(['#5a4632','#c09848','#d8a840','#e8c060'][lk],spec=.8);st=s.mat('#e0d6bc') if lk<3 else s.mat('#fff0d0',emis=.95);b=min(1,dn/20);T=[(0,19-3.2*b,-2.6-5.2*b),(0,-19+3.2*b,-2.6-5.2*b)]
    for q,t in((1,T[0]),(-1,T[1])):s.limb((0,0,0),(0,10*q,1.8-1.0*b),1.35,1.2,c);s.limb((0,10*q,1.8-1.0*b),t,1.2,.7,c);s.limb(t,(0,t[1]+2.0*q,t[2]+1.6),.75,.4,g)
    if lk>=2:
        for q,t in((1,T[0]),(-1,T[1])): # horn, and then something better than horn
            s.limb((0,9*q,2.2-b),(0,13*q,6.0-b),1.1,.15,g);s.limb(t,(0,t[1]+4.6*q,t[2]+4.6),.8,.12,g)
            if lk==3:s.limb((0,3*q,.9),(0,9.4*q,2.6-b),.5,.4,st);s.limb((0,10*q,1.8-b),t,.42,.3,st);s.limb((0,6*q,1.8),(0,8*q,6.4),.9,.12,c)
    s.cyl(1.6,2.8,s.mat('#3a281c','logs',1.6));k=(0,0,-2.8-max(0,dn-2.8))
    for t in T:s.limb(t,k,.34,.34,st)
    if arrow:
        a=s.mat('#d8c49a');s.limb(k,(0,0,7),.5,.5,a);s.cone(1.1,.1,3.6,s.mat('#c8d0d8',spec=.9),(0,0,7),rx=90);[s.box((.25,1.3,2.0),s.mat('#e8e2d4'),(0,0,k[2]+2.4),rz=r,rd=.1) for r in(0,90)]
def arms(s,w,t): # four ages of the same tool: found, bought, inherited, stolen from a god
    if t==1:return weapon(s,w,1,'#aebccc' if w in('dagger','claw') else None)
    if t==2:return weapon2(s,w,2 if w not in('staff','wand') else 3,None)
    if t==0:
        ru=s.mat('#6e5646','fur',2.2,1.2,0,.45);h=s.mat('#4a382a','logs',1.6);cl=s.mat('#6a5c48','thatch',1.4,1)
        if w=='sword':s.cyl(.9,4,cl,(0,-1,0));s.box((3.4,.7,1),ru,(0,3.2,0),rd=.3);s.blade(1.6,24,.7,4,ru,(0,4,0));s.ell(1.1,ru,(0,-5.2,0))
        elif w=='axe':s.cyl(.95,14,h,(0,7,0));s.box((1.5,2.2,1.4),ru,(0,18.6,0),rd=.4);[s.box((2.1,1.0,.6),ru,(3.4,18.6+q*1.5,0),rz=q*13,rd=.2) for q in(-1,0,1)];s.cyl(1.2,1.6,cl,(0,15.4,0))
        elif w=='staff':s.limb((0,-20,0),(.6,8,0),1.0,1.1,h);s.limb((.6,8,0),(-.6,28,0),1.1,1.3,h);s.limb((-.6,28,0),(3,34,0),1.2,.5,h);s.limb((-.6,28,0),(-3.4,32,1),1,.4,h);s.cyl(1.6,2,cl,(0,14,0))
        elif w=='wand':s.limb((0,-4,0),(.6,5,0),.9,.8,h);s.limb((.6,5,0),(-.4,14,0),.8,.3,h);s.cyl(1.1,1.4,cl,(.3,1,0));s.ell(.9,s.mat('#a8d0e0',emis=.6),(-.4,14.4,0))
        elif w=='dagger':s.cyl(.8,2.2,cl);s.blade(1.2,10,.6,4,ru,(0,2.4,0));s.box((1.6,.5,.8),ru,(0,2.4,0),rd=.2)
        elif w=='claw':s.box((2.2,1.4,1.6),cl,(0,1,0),rd=.4);[s.cone(.6,.1,9,s.mat(BONE,'logs',1.4),(x,1.5,0),rz=-x*3.4) for x in(-1.8,0,1.8)]
        elif w=='xbow':s.box((1.1,8.4,1.1),h,(0,4,0));[s.limb((0,11,0),(x,8.6,0),1.1,.6,h) for x in(-8,8)];[s.limb((x,8.6,0),(0,3,.8),.25,.25,cl) for x in(-8,8)];s.cyl(1.5,1.2,cl,(0,9,0))
        return
    dk=s.mat('#30303a','fur',2.4,.6,0,.95);ed=s.mat('#c8ccd8','fur',2,.4,0,1);g=s.mat('#d8a83c',spec=1);h=s.mat('#1c1418','logs',1.5);vm=s.mat('#ffeccc',emis=1);bn=s.mat(BONE,'fur',2,.8)
    if w=='sword':
        s.cyl(1.05,5,h,(0,-1.6,0));s.cry(1.7,2.2,2.2,vm,(0,-7.8,0),n=5);[(s.limb((0,3,0),(x*4.2,4.2,0),1.4,1.1,g),s.limb((x*4.2,4.2,0),(x*7.6,8.6,0),1.1,.15,g)) for x in(-1,1)];s.ell((1.7,1.9,1.5),dk,(0,3.6,0));s.ell(.9,vm,(0,3.6,1.1))
        s.blade(3.5,35,.8,9,ed,(0,4,0));s.blade(2.5,31,1.05,7,dk,(0,5,0));s.box((.42,12.5,1.35),vm,(0,19,0),rd=.2);[s.limb((0,12+i*5,1.0),(x*1.5,14+i*5,1.0),.32,.22,vm) for i in range(4) for x in(-1,1)]
    elif w=='axe':
        s.cyl(1.0,16,h,(0,8,0));[s.tor(1.35,.4,g,(0,y,0)) for y in(3,13,25)];s.box((2.0,3.8,1.8),dk,(0,20,0),rd=.6);s.ell(1.2,vm,(0,20,1.6));s.cone(1.3,.1,7,ed,(0,24,0))
        for q in(1,-1):
            R_=11 if q>0 else 8.4;[s.box((R_*.44,R_*.14,.7),dk,(q*R_*.5*cos(math.radians(a)),20.4+R_*.5*sin(math.radians(a)),0),rz=q*a,rd=.15) for a in range(-48,49,12)];P_=[(q*R_*cos(math.radians(a)),20.4+R_*sin(math.radians(a)),0) for a in range(-60,61,12)];[s.limb(p,k_,.8,.8,ed) for p,k_ in zip(P_,P_[1:])];[s.limb((q*2.6,20.4,1.0),(q*R_*.78*cos(math.radians(a)),20.4+R_*.78*sin(math.radians(a)),.7),.36,.22,vm) for a in(-32,0,32)]
    elif w=='staff':
        s.cyl(1.0,25,h,(0,4,0));[s.tor(1.4,.4,g,(0,y,0)) for y in(-8,10,26)];[(s.limb((0,27,0),(x*4.4,31,0),1.1,.9,g),s.limb((x*4.4,31,0),(x*4.8,37,0),.9,.7,g),s.limb((x*4.8,37,0),(x*1.8,43,0),.7,.12,g)) for x in(-1,1)];s.cry(2.7,6.4,5.2,vm,(0,35.4,0),n=6);[s.cry(.8,1.8,1.6,vm,(5.6*sin(a),30.6,5.6*cos(a)),n=5) for a in(0,1.57,3.14,4.71)]
    elif w=='wand':s.limb((0,-7,0),(1.2,3,0),1.1,1,h);s.limb((1.2,3,0),(-.4,11,0),1,.8,bn);s.tor(1.3,.4,g,(.9,2.4,0));s.ell((2.0,2.2,2.1),bn,(-.4,13.4,0));[s.ell((.6,.7,.5),vm,(-.4+x*.85,13.8,1.9)) for x in(-1,1)];[s.limb((-.4+x*1.6,14.8,0),(-.4+x*4.0,18.4,-.6),.6,.1,bn) for x in(-1,1)];s.cry(1.3,4.4,1.6,vm,(-.4,16,0),n=5)
    elif w=='dagger':
        s.cyl(.95,3,h,(0,-.6,0));s.ell(1.2,vm,(0,-4.6,0));[s.limb((0,2.6,0),(x*3.4,4.0,0),.9,.15,g) for x in(-1,1)];pp=(0,3,0)
        for q_,r_ in(((1.5,7,0),.95),((-1.2,11.5,0),.85),((1.0,16,0),.6),((-.3,20.5,0),.08)):s.limb(pp,q_,r_+.15,r_,dk);s.limb((pp[0]+.75,pp[1],0),(q_[0]+.6,q_[1],0),.42,.32,ed);s.limb((pp[0],pp[1],.75),(q_[0],q_[1]-.5,.55),.3,.18,vm);pp=q_
    elif w=='claw':s.box((3.2,1.8,2),dk,(0,1,0),rd=.5);s.tor(3.1,.8,g,(0,1,0),rx=90);s.ell(1.1,vm,(0,1.4,2));[(s.limb((x,2,0),(x*1.35,10,1.8),.9,.7,ed),s.limb((x*1.35,10,1.8),(x*1.2,18,-1.4),.7,.08,ed),s.limb((x*1.1,4,1.0),(x*1.3,11,2.2),.3,.2,vm)) for x in(-3,-1,1,3)]
    elif w=='xbow':s.box((1.4,10,1.5),dk,(0,4,0),rd=.3);[(s.limb((0,12,0),(x*6.4,12.4,0),1.6,1.2,dk),s.limb((x*6.4,12.4,0),(x*12,6.6,0),1.2,.5,g),s.limb((x*6.4,12.8,0),(x*8.4,17,0),.9,.1,g),s.limb((x*12,6.6,0),(0,1.4,.9),.32,.32,vm)) for x in(-1,1)];s.box((.45,8,.5),vm,(0,6,1.7),rd=.1);s.cry(1.1,2.6,1.4,vm,(0,15.4,.6),n=5);s.blade(.9,9,.5,2,ed,(0,6,2.0))
def weapon2(s,w,t=1,col=None):
    st=s.mat(col or ['',STEEL,'#8d99a8','#a08a6a','#7a86b8','#c8a860'][t],'fur',2.6,.5,0,.95);h=s.mat('#33251c','logs',1.6);g=s.mat(BRZ,spec=.7);wo=s.mat('#4a3624','thatch',2,.9);bn=s.mat(BONE,'fur',2,.8);gem=s.mat(col or ['','#58b8e8','#5ad8a0','#ff7a3a','#b060e0','#ffd870'][t],emis=.8)
    if w=='sword':s.cyl(1,4.6,h,(0,-1,0));s.box((2.6,1.3,1.4),g,(0,-6.2,0),rd=.6);s.limb((-5.4,5.4,0),(0,3,0),1,1.1,g);s.limb((0,3,0),(5.4,5.4,0),1.1,1,g);s.blade(2.9,28,.8,5,st,(0,4,0));[s.box((.3,9,.95),s.mat('#30343c'),(x,14,0)) for x in(-.9,.9)]
    elif w=='axe':
        s.cyl(.95,15,h,(0,8,0));s.box((1.8,3.4,1.6),st,(0,20,0),rd=.5);ed=s.mat('#a9b0b6','fur',2,.5,0,.95)
        for q in(1,-1):
            [s.box((3.6,1.05,.6),st,(q*4.4*math.cos(math.radians(a)),20.4+4.4*math.sin(math.radians(a)),0),rz=q*a,rd=.15) for a in range(-36,37,12)];P_=[(q*8.4*math.cos(math.radians(a)),20.4+8.4*math.sin(math.radians(a)),0) for a in range(-48,49,12)];[s.limb(p,r,.65,.65,ed) for p,r in zip(P_,P_[1:])]
        s.cone(1.1,.1,5,st,(0,23,0))
    elif w=='staff':s.cyl(.95,24,wo,(0,4,0));s.ell((3.4,3.8,3.4),bn,(0,31,0));[s.ell((1.1,1.2,.9),s.mat('#120d0c'),(x*1.5,31.4,3)) for x in(-1,1)];[s.limb((x*2.8,33,0),(x*6.5,38,-1),1.1,.3,bn) for x in(-1,1)];s.ell(1.2,gem,(0,31.6,2.2));s.tor(1.6,.6,g,(0,26,0))
    elif w=='wand':s.limb((0,-8,0),(1.4,2,0),1.1,1,wo);s.limb((1.4,2,0),(-.6,11,0),1,.7,wo);[s.limb((-.4,10,0),(x,16,0),.6,.2,wo) for x in(-3,2.4)];s.ell(1.5,gem,(-.3,13.6,.4))
    elif w=='dagger':s.cyl(.9,3,h,(0,-.6,0));s.ell(1.3,bn,(0,-4.4,0));s.box((1.5,8,.55),st,(.5,10.4,0),rd=.2);s.cone(1.5,.1,5,st,(-.3,18,0),rz=8)
    elif w=='claw':s.box((3,1.6,1.8),h,(0,1,0));s.tor(3,.8,g,(0,1,0),rx=90);[(s.limb((x,2,0),(x*1.3,9,1.6),.8,.6,st),s.limb((x*1.3,9,1.6),(x*1.2,15,-.8),.6,.1,st)) for x in(-2.6,-.9,.9,2.6)]
    elif w=='bow':
        for q in(1,-1):s.limb((0,0,0),(0,9*q,3),1.3,1.2,bn);s.limb((0,9*q,3),(0,16*q,-1.4),1.2,.8,bn);s.limb((0,16*q,-1.4),(0,20*q,-5),.8,.3,g);s.tor(1.4,.5,g,(0,9*q,3))
        s.cyl(1.5,2.8,h);s.cyl(.22,19,s.mat('#a89a7c'),(0,0,-4.2))
    elif w=='xbow':s.box((1.3,9.4,1.4),s.mat('#33261a','planks',2),(0,4,0));[(s.limb((0,11.4,0),(x*6,10.6,0),1.5,1.2,st),s.limb((x*6,10.6,0),(x*11,6,0),1.2,.6,st)) for x in(-1,1)];[s.limb((x*11,6,0),(0,1.6,.8),.3,.3,s.mat('#a89a7c')) for x in(-1,1)];s.blade(.8,9,.5,2,st,(0,6,1.6));s.tor(2.2,.6,g,(0,14.6,0),rx=90)
def lava(s,c='#2b2624',hot=(1,.62,.16),ps=8.0,pa=1.0): # cooled on the outside only
    i=s.mat(c,'ember',ps,pa,.011,.12);m=s.M[i]
    for j in range(3):m.ramp[5][j]=min(1,m.ramp[4][j]*1.15);m.ramp[6][j]=hot[j]
    return i
def hotm(s,k): # fire has its own colours, and none of them are pink
    i=s.mat(['#ff5a14','#ffc050','#ff8a2a'][k],emis=[.86,.97,.90][k]);m=s.M[i];R=[[(.30,.05,.02),(.55,.12,.03),(.80,.22,.04),(.95,.36,.06),(1,.50,.10),(1,.66,.22),(1,.82,.40)],[(.8,.3,.05),(.95,.45,.08),(1,.6,.14),(1,.74,.26),(1,.85,.42),(1,.93,.62),(1,.98,.82)],[(.5,.12,.03),(.75,.22,.04),(.92,.36,.07),(1,.5,.12),(1,.64,.22),(1,.78,.36),(1,.9,.55)]][k]
    for a in range(7):
        for j in range(3):m.ramp[a][j]=R[a][j]
    return i
def flame(s,p,h,r,ph,k,lean=(0,0)): # one tongue of fire
    f=.78+.34*sin(ph*6.283*2+k*2.4);q=(p[0]+lean[0]*h+1.4*sin(ph*6.283+k),p[1]+h*f,p[2]+lean[1]*h)
    s.limb(p,q,r,.15,hotm(s,0),k=1.0);s.limb((p[0],p[1],p[2]+r*.45),lerp((p[0],p[1],p[2]+r*.5),q,.6),r*.60,.1,hotm(s,1),k=.5)
def brand(s,ph): # his father's sword, or what is left of it
    ir=lava(s,'#35302e',(1,.62,.18),3.4,1.2);g=s.mat('#4a3420','fur',2,.9,0,.5);h=s.mat('#241a16','logs',1.6);s.cyl(1.2,6,h,(0,-2,0));s.cry(2.2,2.6,2.6,hotm(s,2),(0,-9,0),n=6);s.limb((-7,5.4,0),(0,3.4,0),1.2,1.7,g);s.limb((0,3.4,0),(7,5.4,0),1.7,1.2,g)
    s.blade(3.7,40,1.1,9,ir,(0,4,0));s.box((.7,14,1.25),hotm(s,1),(0,19,0),rd=.3)
    for i in range(9):y=9+i*3.7;x=(1 if i%2 else -1)*3.1*(1-i*.05);flame(s,(x,y,0),12.5-i*.35,1.45,ph,i,(.20 if x>0 else -.20,0))
    flame(s,(0,42,0),9,2,ph,3)
def shield(s,c):
    s.cyl(8,.8,s.mat(c,'planks',3,.7),rx=90);s.tor(8,.8,s.mat(STEEL,spec=.6),rx=90);s.ell((2.6,2.6,1.8),s.mat(STEEL,spec=.8),(0,0,1.2));[s.ell(.7,s.mat(BRZ,spec=.7),(6*sin(a*pi/3),6*cos(a*pi/3),1)) for a in range(6)]
# hand R, weapon dir R, hand L, lean, twist
SW=dict(
 idle=[((-9,25,6),(.15,.75,.65),(9,26,4),3,0)],
 slash=[((-9,40,-6),(-.3,.9,-.6),(5,38,2),-6,-24),((-8,52,-5),(.1,.5,-.9),(3,48,4),-10,-34),((-4,44,13),(.2,.75,.8),(6,36,10),8,8),((5,26,15),(.50,-.22,.88),(8,30,9),16,30),((8,24,12),(.38,-.34,.86),(9,28,4),10,22),((-4,26,8),(.4,.6,.6),(9,27,4),4,8)],
 stab=[((-9,30,-5),(0,.1,1),(8,32,10),2,-26),((-8,33,-7),(0,.1,1),(7,34,11),-2,-34),((-3,37,16),(0,.05,1),(8,30,-3),12,24),((4,34,12),(0,.1,1),(3,38,17),14,-20),((7,30,3),(0,.2,1),(0,36,18),10,-30),((-8,28,5),(0,.3,1),(8,28,6),4,0)],
 cast=[((-9,32,4),(0,.9,.3),(9,32,5),0,-10),((-12,41,-3),(-.25,1,-.35),(11,37,8),-11,-34),((-8,50,-1),(-.1,1,-.25),(12,48,3),-15,-20),((-3,38,18),(.1,.62,.9),(10,37,12),20,26),((-3,33,18),(.1,.6,.9),(12,31,8),16,20),((-9,28,6),(.1,.9,.3),(9,28,5),3,0)],
 shoot=[((-5,36,10),(0,.1,1),(4,38,12),0,34),((-9,40,-1),(0,.05,1),(2,40,16),-2,50),((-10,41,-5),(0,.05,1),(1,41,17),-4,58),((-11,41,-7),(0,.05,1),(1,41,17),-3,58),((-13,40,-9),(0,.3,1),(1,40,17),-5,54),((-7,30,6),(0,.4,1),(6,32,10),2,20)])
SW['slash2']=[((3,33,10),(.85,.25,.2),(9,31,4),2,22),((8,38,2),(.75,.45,-.5),(10,33,1),-5,36),((1,33,17),(.25,.02,.97),(8,33,5),10,8),((-9,30,14),(-.6,-.05,.8),(5,31,7),13,-26),((-13,33,6),(-.95,.15,.25),(4,30,7),8,-32),((-10,27,6),(-.2,.7,.65),(8,27,4),4,-6)]
SW['stab2']=[((-9,38,0),(0,.3,1),(8,30,8),0,-18),((-8,47,-1),(0,.6,.8),(8,34,8),-8,-26),((-2,41,15),(.1,-.35,.95),(8,30,-3),12,16),((3,27,17),(.15,-.75,.65),(5,34,9),20,24),((2,25,13),(.1,-.5,.85),(4,32,11),13,14),((-8,28,6),(0,.2,1),(8,28,5),4,0)]
SW['cast2']=[((-10,32,4),(0,.9,.3),(9,30,6),0,-10),((-13,37,-2),(-.3,.95,-.2),(8,34,8),-5,-30),((-2,43,12),(.3,.85,.4),(10,36,3),7,20),((6,38,14),(.5,.7,.6),(11,32,1),9,32),((4,35,12),(.4,.75,.6),(10,30,4),6,20),((-9,29,6),(.1,.9,.3),(9,28,5),2,0)]
PHASE=[0];LAY=[None] # None: everything. b: body, h: head, w: what is in the hands
# bow: left hand, right hand, chest turn, lean, crouch, stride, how far the string is drawn
BOWK=[((6,33,14),(-3,31,10),-26,2,1.0,3,0),((3,41,21),(1,40,12),-58,1,2.6,7,.35),((1.5,42.5,24.5),(-2.5,42,-3),-78,-4,4.0,10,1),((1.5,42.5,24.5),(-3,42.4,-6),-82,-6,4.6,11,1),
 ((2.5,43.5,24),(-7,42,-16),-86,-10,4.2,11,0),((4,39,22),(-13,36,-13),-74,-4,3.2,8,0),((6,34,17),(-11,31,-3),-48,1,2.0,5,0),((8,29,11),(-7,28,5),-18,3,.8,2,0)]
XBK=[((3,33,17),(-5,31,6),-24,4,1.0,3,.1),((2,38.5,19),(-4,38,5),-34,7,2.6,7,.0),((1.5,40.5,20),(-4,40,5.5),-38,8,3.8,10,0),((1.5,40.5,20),(-4,40,5.5),-38,8,4.0,10,0),
 ((2,44,15),(-5,41,0),-46,-12,4.6,11,.55),((3,41,16),(-5,39,2),-40,-6,3.6,9,.3),((6,31,12),(-6,30,7),-24,8,2.2,5,-.2),((5,31,13),(-5,30,8),-16,4,.8,2,.1)]
def keyed(K,ph):
    f=min(max(ph,0),.9999)*len(K);i=int(f);t=f-i;t=t*t*(3-2*t);a,b=K[i],K[min(i+1,len(K)-1)]
    return tuple(lerp(u,v,t) if isinstance(u,tuple) else u+(v-u)*t for u,v in zip(a,b))
def unturn(p,tw): # from the hero's facing into the turned chest
    c,q=cos(math.radians(tw)),sin(math.radians(tw));return (p[0]*c-p[2]*q,p[1],p[0]*q+p[2]*c)
def human(s,G,an,ph):
    """G: gear. an: idle walk atk die; btk is the other hand of the same attack"""
    if an=='btk':an='atk';G={**G,'style':G.get('style','slash')+'2'}
    g=G.get;Sk=s.mat(g('skin','#a8785a'),'fur',3,.4);cl=s.mat(g('cloth','#4a2020'),'thatch',2.6,.8);cl2=s.mat(g('cloth2','#33302e'),'thatch',2.6,.7);ar=s.mat(g('armor',STEEL),'fur',2.6,g('grime',.5),0,g('spec',.7));lea=s.mat(LEA,'fur',2.4,.6,0,.2);fur=s.mat(g('fur',FUR),'thatch',1.7,1.1);tr=s.mat(BRZ,spec=.7);eye=g('eyes');B=g('bulk',1);W=g('w')
    PHASE[0]=ph;LV=g('lava');ly=LAY[0];s.mute=ly in('h','w','t')
    if LV:Sk=lava(s,g('skin'));cl2=Sk
    st=g('style','slash');K=SW[st]
    lean=g('hunch',0)+3;tw=0;p2=ph*2*pi;fl=0
    hR,dR,hL,l0,t0=SW['idle'][0]
    if W in('bow',):hR,hL,dR=(-8,26,3),(9,27,8),(0,.6,.8)
    if W=='xbow':hR,hL,dR=(-5,28,8),(4,30,12),(.1,.3,1)
    if W=='staff':hR,dR=(-11,30,8),(-.02,1,.08)
    if an=='walk':
        q=sin(p2);q2=sin(p2-.55);hv=1 if W in('dagger','wand','claw',None) else .72 # the shoulders answer the hips, and the iron answers the shoulders, late
        if W in('bow','xbow'):hv=.45
        hR=(hR[0]-1.6*abs(q),hR[1]+1.8*abs(q2)-.6,hR[2]-q*(8.5*hv));hL=(hL[0]+1.4*abs(q),hL[1]+2.2*max(0,q2),hL[2]+q*9.5*(1 if not g('shield') else .55));dR=(dR[0]+q2*.20*hv,dR[1]-.10*abs(q),dR[2]-q2*.42*hv);lean+=g('run',9)+1.6*cos(2*p2);tw=q*(17 if W not in('bow','xbow') else 11)
    elif an=='idle':hR=(hR[0],hR[1]+.6*sin(p2),hR[2]);hL=(hL[0],hL[1]+.6*sin(p2),hL[2])
    elif an=='atk':
        f=min(ph,.9999)*len(K);i=int(f);tt=f-i;tt=tt*tt*(3-2*tt);a,b_=K[i%len(K)],K[min(i+1,len(K)-1)];hR,dR,hL=lerp(a[0],b_[0],tt),lerp(a[1],b_[1],tt),lerp(a[2],b_[2],tt);l1=a[3]+(b_[3]-a[3])*tt;tw=a[4]+(b_[4]-a[4])*tt;heft=st[:4] in('slas','stab');l1*=1.55 if heft else 1;tw*=1.85 if heft else 1;lean+=l1;lun=kf([-4,-8,12,15,11,2],ph) if heft else kf([0,-3,-4,4,3,0],ph)*(.8 if g('robe') else 1);drop=kf([.6,1.0,5.6,5.4,3.2,.3],ph) if heft else kf([0,.4,.6,1.6,1,0],ph)
        if g('deep'):lun*=1.45;drop=kf([1,3.0,6.4,6.0,3.4,.4],ph);lean+=kf([0,-6,5,3,1,0],ph);up=sin(math.radians(max(0,lean)));dR=(dR[0],dR[1]+up*1.05,dR[2]);hR=(hR[0],hR[1]+up*9,hR[2]+kf([0,-3,3,2,0,0],ph));hL=(hL[0]+kf([0,1,5,4,1,0],ph),hL[1]+up*7,hL[2])
        if W=='staff' and st[:4]=='cast':dR=(dR[0],1,dR[2]*.5)
    if an=='atk' and W in('bow','xbow'):
        hL,hR,tw,l1,drop,lun,BD=keyed(BOWK if W=='bow' else XBK,ph);lean=g('hunch',0)*.4+l1;dR=(0,BD if W=='xbow' else .1,1);dR=unturn(dR,tw);hL,hR=unturn(hL,tw),unturn(hR,tw)
    elif an=='spin':hR,dR,hL=(-27,30,4),(-1,.05,.16),(21,35,-9);lean=12;tw=-14;lun=0;drop=6.8
    hy=27;bob=.55*sin(p2)-.3 if an=='idle' else 0
    SL=g('sl') and an=='idle'
    if an=='idle':tw+=2.2*sin(p2);lean+=1.2*sin(p2+.8)
    if SL and W not in('bow','xbow','staff'):hR=(hR[0]-1.5,hR[1]-4.5,hR[2]+3);dR=(dR[0]-.2,-.15 if W in('axe','sword') and not g('shield') else dR[1]*.5,dR[2]);hL=(hL[0]+1,hL[1]-5,hL[2]+2)
    if SL:lean+=9;tw+=7+5*sin(p2);bob-=1.6 # nothing out here stands to attention
    if an=='walk':bob=-2.0+abs(cos(p2))*3.0
    if an in('atk','spin'):bob=-drop
    if an=='die':fl=kf([14,44,78,90],ph)
    s.push((0,kf([0,0,1,2.4],ph) if an=='die' else 0,0),rx=-fl)
    hip=hy+bob-g('hunch',0)*.12
    for x,k in((-1,1),(1,-1)):
        q=sin(p2)*k;fz=0;fy=2.2
        if an=='walk':fz=11.5*q+1.0;fy=2.2+max(0,cos(p2)*k)*6.2
        elif an=='atk' and W in('bow','xbow'):fz=(3+lun if x>0 else -2-lun*.95);fy=2.2
        elif an=='atk':fz=(4+max(0,lun)*1.15 if x>0 else -5-max(0,lun)*.55+min(0,lun)*.9);fy=2.2+(2.6*max(0,1-abs(ph-.27)*7) if x>0 else 0)
        elif an=='spin':fz=(9 if x>0 else -8);fy=2.2+(2.4 if x<0 else 0)
        else:fz=(2 if x>0 else -2)*(2.6 if SL else 1)
        if an=='die':fz=x*2
        h=(x*3.6*B,hip,0);kn,ft=ik(h,(x*((7.6 if an=='spin' else 5.6 if an=='atk' else 4.6)*B),fy+1,fz),12.6,12.8,(x*.25,0,1))
        if g('robe'):s.limb(kn,ft,2.4,2,cl2);s.ell((2.2,1.9,3.8),lea,(ft[0],ft[1]-.8,ft[2]+1.4));continue
        bn_=s.mat(BONE,'fur',2,.7) if g('bone') else 0;dk=s.mat('#1d1613','fur',2,.5,0,.15)
        s.limb(h,kn,(3.35*B if not bn_ else 1.9),(2.55*B if not bn_ else 1.5),cl2 if not bn_ else bn_,k=.4);s.limb(kn,ft,(2.5*B if not bn_ else 1.6),(1.85*B if not bn_ else 1.1),(Sk if LV else lea) if not bn_ else bn_)
        if bn_:s.ell((2.1,1.7,2.0),bn_,kn);s.limb((kn[0],kn[1]-2,kn[2]+1.0),(ft[0],ft[1]+3,ft[2]+.4),.6,.5,bn_)
        elif not LV:
            for t_ in(.34,.62):q_=lerp(kn,ft,t_);s.tor((2.45-.5*t_)*B,.42,dk,q_,rx=14)
            q_=lerp(kn,ft,.12);s.tor(2.75*B,.62,lea,q_,rx=10)
        bt_=lea if not LV else s.mat('#241f1d','rock',3,1.2,0,.3);s.ell((2.2*B,1.7,3.0*B),bt_,(ft[0],ft[1]-.7,ft[2]+.7));s.ell((1.9*B,1.35,2.2*B),bt_,(ft[0],ft[1]-1.0,ft[2]+3.1),k=.8);s.box((1.75*B,.32,3.3*B),dk,(ft[0],ft[1]-2.15,ft[2]+1.35),rd=.3)
        if g('plate'):
            a_,b_=lerp(h,kn,.22),lerp(h,kn,.80);s.limb((a_[0],a_[1],a_[2]+.7),(b_[0],b_[1],b_[2]+.8),3.35*B,2.85*B,ar);s.tor(2.95*B,.4,tr,(b_[0],b_[1]-.3,b_[2]+.7),rx=8)
            s.ell((2.6*B,2.3,2.5*B),ar,(kn[0],kn[1],kn[2]+1.0));s.cone(1.5,.3,2.6,ar,(kn[0],kn[1],kn[2]+2.4),rx=84);[s.box((.35,1.5,1.7),ar,(kn[0]+x*2.7*B*0+o_*2.5*B,kn[1],kn[2]+.4),rd=.2) for o_ in(-1,1)]
            a_,b_=lerp(kn,ft,.20),lerp(kn,ft,.92);s.limb((a_[0],a_[1],a_[2]+.7),(b_[0],b_[1],b_[2]+.6),2.55*B,2.05*B,ar);s.limb((a_[0],a_[1],a_[2]+3.0*B),(b_[0],b_[1],b_[2]+2.45*B),.42,.34,ar)
            for q_ in range(3):s.ell(((2.15-.22*q_)*B,1.35-.15*q_,1.5),ar,(ft[0],ft[1]-.35-.28*q_,ft[2]+.8+1.65*q_))
        if g('furboot'):s.ell((3.4*B,2.4,3.4*B),fur,(lerp(kn,ft,.35)))
    # skirts and robe
    dk0=s.mat('#1d1613','fur',2,.5,0,.15);clr=s.mat(g('drape') or g('cloth','#4a2020'),'thatch',2.6,.8)
    sway=sin(p2)*2.6 if an=='walk' else 0
    if g('robe'):
        s.cone(8.4*B,5,18,cl,(0,8+bob,-1.4-(3 if an=='walk' else 0)),rx=6 if an=='walk' else 0,k=2);s.fru(8.2*B,4.9*B,24,cl2,(0,3+bob*.5,-(2 if an=='walk' else 0)))
        for q_ in range(11):
            a_=(q_+.5)*.571-3.1416;fr_=abs(a_)<.45;s.cloth(1.9*B,3.1*B,25.5+1.5*sin(q_*2.3)-(1.5 if fr_ else 0),1.5,clr,((4.7*B)*sin(a_),27.6+bob,(4.4*B)*cos(a_)-(1 if an=='walk' else 0)),ph=q_*1.9+(p2 if an=='walk' else 0),tear=.7,ry=math.degrees(a_),rx=-10-(5 if an=='walk' and cos(a_)<0 else 0))
        s.cloth(1.9,2.2,24,.5,tr if g('trim') else lea,(sway*.2,27.6+bob,5.2*B),ph=1,tear=.3,rx=-14)
    elif g('tabard',1):
        sk_=10 if an=='walk' else 0
        s.cloth(3.7*B,3.2*B,17,.9,cl,(0,hip+1.4,4.5*B-sway*.2),ph=p2 if an=='walk' else .7,tear=1.6,rx=-(5+sk_));s.cloth(3.9*B,3.5*B,17,.9,cl,(0,hip+1.4,-4.6*B+sway*.7),ph=(p2 if an=='walk' else .3)+2,tear=1.8,rx=5+sk_)
        if not g('plate') and not g('bone'):[s.cloth(2.3*B,1.9*B,11+2*(q_%2),.8,cl2 if q_%2 else cl,(x*(5.6-.9*(q_//2))*B,hip+1.0,(1.6 if q_%2 else -1.6)*B),ph=q_+p2*.5,tear=1.8,ry=x*(62 if q_%2 else 118),rx=-9) for x in(-1,1) for q_ in(0,1)]
        if g('plate'): # tassets: three lames each, one over the other
            for x in(-1,1):
                for q_ in range(3):s.box((2.7*B-.15*q_,1.35,.55),ar,(x*(3.5+.35*q_)*B,hip-1.4-2.1*q_,(4.9+.35*q_)*B),rx=-10-5*q_,ry=x*24,rz=x*4,rd=.25);s.box((.55,1.3,2.9),ar,(x*(5.9+.45*q_)*B,hip-1.6-2.1*q_,0),rz=x*(10+5*q_),rd=.25)
        elif not g('bone'):
            s.box((1.5,1.9,1.1),lea,(4.4*B,hip-1.2,4.0*B),ry=32,rd=.5);s.box((1.6,.5,1.25),dk0,(4.4*B,hip+.3,4.05*B),ry=32,rd=.2);s.box((1.3,1.5,1.0),lea,(-5.4*B,hip-1.0,2.6*B),ry=-60,rd=.5)
    s.mute=ly in('h','w')
    with s.push((0,hip,0),rx=lean,ry=tw):
        ml_=s.mat(g('mail') or '#4a4c4e','shingle',1.25,.9,0,.55)
        if g('bone'):
            b=s.mat(BONE,'fur',2,.7);s.limb((0,0,-1),(0,18,-1),1.5,1.5,b);[s.arc(5.4,.85,2.5,.6,b,(0,7+i*2.7,0),rx=-90) for i in range(4)];s.ell((4.6,2.6,3.2),b,(0,0,0));s.cone(5,4,5,cl,(0,-2,0))
        elif g('plate'):
            s.cone(4.3*B,4.7*B,10,ml_ if g('mail') else lea,(0,2,0),k=1);[s.fru((5.7+.35*(2-q_))*B,(5.3+.35*(2-q_))*B,2.6,ar,(0,.2+q_*2.1,.1),k=.15) for q_ in range(3)]
            s.ell((7.3*B,6.3,5.0*B),ar,(0,13.2,.2),k=.5);[s.ell((3.5*B,3.3,2.3*B),ar,(x*2.9*B,14.4,3.5*B),k=1.0) for x in(-1,1)];s.box((.62,5.4,.62),ar,(0,12.2,5.55*B),ry=45,rx=-4,rd=.05) # keel
            s.tor(4.2*B,.55,tr,(0,18.6,.4),rx=10);s.ell((3.6*B,2.0,3.4*B),ar,(0,19.2,.1));[s.ell(.42,tr,(x*5.3*B,10+3.2*q_,4.0*B-.5*q_)) for x in(-1,1) for q_ in range(3)]
        elif LV:s.cone(5.2*B,6.7*B,11,Sk,(0,2,0),k=1);s.ell((8*B,6.6,5.6*B),Sk,(0,13.5,.3),k=2)
        elif g('bare'):s.cone(5.0*B,6.4*B,11,Sk,(0,2,0),k=1);s.ell((7.5*B,6.3,5.1*B),Sk,(0,13.3,.2),k=2);[s.ell((3.4*B,2.7,2.0*B),Sk,(x*3.1*B,14.4,3.7*B),k=1.1) for x in(-1,1)];[s.ell((1.7*B,1.3,1.1*B),Sk,(x*1.7*B,9.6-q_*2.7,4.7*B-q_*.2),k=.8) for x in(-1,1) for q_ in range(3)]
        else:
            s.cone(4.8*B,(6.1 if g('robe') else 5.0)*B,11,cl,(0,2,0),k=.6);s.ell((7.2*B,6.1,4.9*B),cl if g('robe') else lea,(0,13.3,.2),k=1.2)
            if not g('robe'): # a jerkin: boiled leather in bands, laced down the middle
                [s.fru((5.75+.30*q_)*B,(5.15+.42*q_)*B,3.1,lea if q_%2 else s.mat('#3e2c20','fur',2.4,.6,0,.2),(0,1.9+2.35*q_,.1),k=.1) for q_ in range(4)];[s.ell(.34,tr,(x*3.6*B,3.0+2.35*q_,4.45*B+.2*q_)) for x in(-1,1) for q_ in range(4)];[s.limb((-.9,8.6+2.0*q_,5.35*B+.1*q_),(.9,9.6+2.0*q_,5.35*B+.1*q_),.28,.28,dk0) for q_ in range(4)];s.box((.28,5.2,.4),dk0,(0,11.8,5.35*B),rd=.1)
                [s.ell((3.2*B,1.0,3.2*B),lea,(x*(6.7+.9*q_)*B,18.0-1.7*q_,0),rz=-x*(16+16*q_)) for x in(-1,1) for q_ in range(2)]
            else:[s.cloth(2.7*B,3.4*B,9.5,1.1,cl,(x*3.2*B,18.4,3.7*B),ph=x*2+1,tear=.2,ry=x*16,rx=-6) for x in(-1,1)];s.box((.5,6.6,.5),tr,(0,11.6,5.3*B),rd=.2)
        if LV:[s.ell((3.9*B,3.2,2.4*B),Sk,(x*3.3*B,14.6,3.9*B),k=1.6) for x in(-1,1)];[s.ell((1.9*B,1.5,1.4*B),Sk,(x*1.8*B,9.4-i*3.0,4.9*B-i*.3),k=1.2) for x in(-1,1) for i in range(3)];s.ell((4.0*B,2.6,3.0*B),Sk,(0,16.4,-1.8),k=2)
        if g('mail') and g('hem')==2: # what is left of a coat: rags and rings, and the legs showing through
            ml=s.mat(g('mail'),'shingle',1.25,.9,0,.55);s.push((0,2,0),rx=-lean*.9);s.fru((7.9)*B,6.0*B,5.5,ml,(0,-5.5,.6),k=.6)
            for q,Lq in((1,9),(2,13),(3,7),(4,14),(5,10),(6,6),(7,11)):s.cloth(2.7*B,(1.5+.5*(q%3))*B,Lq,1.3,ml if q%2 else cl,(7.2*B*sin(q*.785),-4.4,.6+7.0*B*cos(q*.785)),ph=q*1.7+p2,tear=3.4,ry=q*45,rx=-13+(q%3)*4)
            s.pop();s.ell((7.4*B,7.4,5.9*B),ml,(0,12,.5),k=1.5)
        elif g('mail'):ml=s.mat(g('mail'),'shingle',1.25,.9,0,.55);s.push((0,2,0),rx=-lean*.95);s.fru((10.4 if not g('hem') else 8.9)*B,6.2*B,16.5 if not g('hem') else 11,ml,(0,-16.5 if not g('hem') else -11,.8),k=.6);[s.cloth(3.1*B,2.5*B,8.5+3.2*sin(q*2.7+1),.9,ml,(8.5*B*sin(q*.785),-9.6,.8+8.5*B*cos(q*.785)),ph=q*1.3+p2,tear=2.8,ry=q*45,rx=-8) for q in range(8 if g('hem') else 0)];(s.tor(10.2*B,.8,s.mat('#5e4a28','fur',2,.7,0,.4),(0,-16.2,.8)) if not g('hem') else None);s.pop();s.ell((7.4*B,7.4,5.9*B),ml,(0,12,.5),k=1.5)
        s.tor(5.5*B,1.05,dk0,(0,1.6,0));s.tor(1.25,.42,tr,(0,1.6,6.1*B),rx=90);s.box((.3,1.3,.5),tr,(0,1.6,6.2*B),rd=.1);s.limb((1.6,1.4,5.9*B),(3.2,-3.4,6.4*B),.55,.4,dk0)
        if g('strap',1) and not g('plate'):s.limb((-5.0*B,17.6,3.6*B),(-.4,11,5.6*B),.75,.75,dk0);s.limb((-.4,11,5.6*B),(4.6*B,3.6,4.4*B),.75,.75,dk0);s.tor(1.1,.38,tr,(-.4,11,6.0*B),rx=90)
        pass
        if g('cowl'): # a hood thrown back, and the cape of it over the shoulders
            cw=s.mat(g('cowl'),'thatch',2.4,.8);s.tor(4.5*B,1.55,cw,(0,18.6,-.2),rx=8,k=.8);s.ell((4.0*B,2.6,2.8),cw,(0,18.2,-4.2),k=1)
            for q_ in range(10):a_=q_*.628+.31;s.cloth(1.7*B,2.7*B,6.4+1.3*sin(q_*2.1),.9,cw,(5.0*B*sin(a_),18.6,3.9*B*cos(a_)),ph=q_*1.7,tear=1.3,ry=math.degrees(a_),rx=-34)
        if g('quiver'): # half of what an archer is, seen from behind
            with s.push((3.4*B,16.5,-6.2),rx=-10,rz=-24):
                s.limb((0,-9,0),(0,5,0),1.7,2.1,lea);s.tor(2.1,.45,tr,(0,4.6,0));s.tor(1.9,.35,dk0,(0,-2,0))
                for q_ in range(6):s.limb((.9*cos(q_*1.05),4,.9*sin(q_*1.05)),(1.5*cos(q_*1.05),9.5+(q_%3)*.8,1.5*sin(q_*1.05)),.26,.26,s.mat('#c8b48c'));s.box((.2,1.5,.75),s.mat(['#d8d2c2','#a83a2a','#d8d2c2'][q_%3]),(1.45*cos(q_*1.05),9.2+(q_%3)*.8,1.45*sin(q_*1.05)),ry=q_*60,rd=.1)
        if g('cape'):
            c=s.mat(g('cape'),'thatch',2.6,.75);sw=1 if an=='walk' else 2.4 if an=='spin' else kf([0,.2,1.5,1.9,1.1,.2],ph) if an=='atk' else 0
            with s.push((0,17.2,-4.4),rx=(4+9*sw+(22 if an=='spin' else 0))-lean*.9,rz=(-30 if an=='spin' else 0)): # one sheet of heavy cloth, torn only at the hem
                s.cloth(6.0*B,8.8*B,27+sw*1.2*sin(p2),1.55+.35*sw,c,(0,.4,-.6),ph=p2 if sw else .6,tear=1.1);s.ell((6.9*B,2.1,2.4),c,(0,.2,0),k=1.4)
        if g('mantle'): # a pelt: matted locks, two deep, lying the way the beast wore them
            s.tor(5.4*B,2.0,fur,(0,17.4,-.3),k=.8)
            for q_ in range(26):a_=q_*2.399;o_=q_%2;r_=(6.0+1.5*o_)*B;s.cone(1.55-.25*o_,.18,4.6+1.2*sin(q_*1.7),fur,(r_*sin(a_)*.98,18.2-1.5*o_,r_*.74*cos(a_)-.4),rx=math.degrees(cos(a_))*2.05,rz=-math.degrees(sin(a_))*2.05,k=.35)
        if g('vein'): # something alight under the plate
            vm=s.mat(g('vein'),emis=.92)
            if g('robe'):s.box((.42,6.4,.5),vm,(0,11.4,5.55*B),rd=.2);[s.limb((x*1.2,15.6,5.0*B),(x*5.0,17.8,3.6*B),.34,.26,vm) for x in(-1,1)];[s.limb((x*1.0,9.4-q_*3,5.6*B),(x*3.2,10.6-q_*3,5.0*B),.32,.2,vm) for x in(-1,1) for q_ in(0,1)]
            else:s.ell((1.25,1.5,.8),vm,(0,14.4,6.0*B));[s.limb((x*1.3,14.6,5.9*B),(x*4.6*B,16.6,4.3*B),.36,.28,vm) for x in(-1,1)];[s.limb((x*1.1,13.2,5.8*B),(x*3.2*B,9.2,5.4*B),.34,.22,vm) for x in(-1,1)]
        if g('collar'): # a collar that stands up behind the head
            c_=s.mat(g('collar'),'fur',2.2,.6,0,.35)
            for q_ in range(7):a_=(q_-3)*.42+3.1416;s.box((1.7,4.6-.35*abs(q_-3),.45),c_,(5.6*B*sin(a_),21.2,4.6*B*cos(a_)),ry=math.degrees(a_),rx=-14,rd=.3);s.box((1.7,.35,.55),tr,(6.3*B*sin(a_),25.6-.7*abs(q_-3),5.7*B*cos(a_)),ry=math.degrees(a_),rx=-14,rd=.2)
        if g('feather'): # a raven's shoulders
            fm=s.mat(g('feather'),'fur',1.6,1.0,0,.55)
            for q_ in range(34):
                a_=q_*2.399;o_=q_%3;r_=(5.2+1.9*o_)*B
                with s.push((r_*sin(a_)*1.12,19.4-1.55*o_,r_*.74*cos(a_)-.5),ry=math.degrees(a_)):s.blade(1.25,6.4+.7*sin(q_*1.7),.5,3.2,fm,(0,0,0),rx=128+5*o_)
        if g('pspike'): # shoulders nobody leans on
            pm=s.mat(g('pspike'),'fur',2.4,.8,0,.85)
            for x in(-1,1):
                for i in range(4):s.ell(((4.6-i*.36)*B,1.8,(4.5-i*.34)*B),pm,(x*(7.6+i*.95)*B,20.2-i*2.0,-.1),rz=-x*(14+i*15));s.tor((4.2-i*.36)*B,.4,tr,(x*(7.8+i*1.0)*B,19.5-i*2.0,-.1),rz=-x*(14+i*15))
                for q_,(dx,dz,h_) in enumerate(((0,-2.6,6.2),(1.6,0,8.2),(0,2.6,6.2))):s.cone(1.25,.12,h_,pm,(x*(8.2+dx)*B,20.8,dz),rz=-x*(20+q_*5),rx=dz*3)
                if g('vein'):s.tor(3.4*B,.34,s.mat(g('vein'),emis=.92),(x*8.4*B,18.4,0),rz=-x*30)
        if g('pskull'):
            bn2=s.mat(BONE,'fur',2,.8)
            for x in(-1,1):
                with s.push((x*8.8*B,19.4,1.2),ry=x*38,rz=-x*12,rx=-8):s.ell((3.5,3.4,3.9),bn2,(0,1,0));s.box((1.9,1.5,2.6),bn2,(0,-1.6,3),rd=.7,k=.8);[s.ell((1.05,1.1,1),s.mat('#120d0c'),(o_*1.45,1.0,3.2)) for o_ in(-1,1)];[s.cone(.42,.08,1.8,bn2,(o_*.9,-2.4,4.9),rx=176) for o_ in(-1,1)]
        if g('crystal'): # they do not touch him
            cm=s.mat(g('crystal'),emis=.82)
            for q_ in range(3):a_=q_*2.094+3.1416+p2*(1 if an!='idle' else 0)*.0;s.cry(1.5,4.2,3.4,cm,(12.5*B*sin(a_+.5),25+1.2*sin(p2+q_*2),7*cos(a_+.5)-2),n=5,rz=14*sin(q_*2))
        # head
        s.mute=ly in('b','w','t')
        with s.push((0,g('neck',23.4),.8+g('hunch',0)*.1),rx=-lean*.55+(9 if SL else 0),ry=-tw*.7+(17*sin(p2) if SL else 0),rz=(7*sin(p2+1) if SL else 0),sc=g('head',1)):
            s.cyl(2.2,3,Sk if not g('bone') else s.mat(BONE),(0,-4.6,-.4));hr=s.mat(g('hair','#4a3222'),'thatch',1.5,1)
            if g('skull'):
                b=s.mat(g('skullc',BONE),'fur',2,.6);s.ell((3.9,4.1,4.4),b,(0,.6,-.2));s.box((2.4,1.9,2),b,(0,-3,2),rd=.7);[s.ell((1.25,1.35,1.2),s.mat('#120d0c'),(x*1.6,.4,3.6)) for x in(-1,1)];s.ell((.6,.9,.8),s.mat('#120d0c'),(0,-1.4,4));[s.box((.25,.9,.5),s.mat('#1c1410'),(x,-3,4)) for x in(-1.2,-.4,.4,1.2)]
            else:
                s.ell((3.35,3.7,3.7),Sk,(0,.7,-.2));s.ell((2.6,2.5,2.9),Sk,(0,-2.1,.9),k=1.2);[s.ell((1.15,.8,1.0),Sk,(x*2.0,-.55,2.6),k=.7) for x in(-1,1)];s.box((2.7,.55,.8),Sk,(0,1.35,3.15),rd=.35,k=.5);s.cone(.42,.72,2.0,Sk,(0,.9,3.45),rx=164,k=.35)
                [(s.ell((.95,.55,.6),s.mat('#1a1210'),(x*1.45,.55,3.2)),s.ell((.32,.30,.3),s.mat('#d8d0c0',emis=.25),(x*1.35,.55,3.65)),s.limb((x*.6,1.35,3.75),(x*2.5,1.7,3.0),.36,.24,hr)) for x in(-1,1)];s.box((1.3,.22,.5),s.mat('#5a2c24'),(0,-2.6,3.55),rd=.1);[s.ell((.5,1.1,.8),Sk,(x*3.4,.3,-.2)) for x in(-1,1)]
            if eye:[s.ell((.7,.6,.7),s.mat(eye,emis=1),(x*1.6,.4,4.2)) for x in(-1,1)]
            hd=g('hat');hd=None if hd=='band' else hd
            if hd=='hood':h=s.mat(g('hood') or g('cloth'),'thatch',2.4,.8);s.ell((5,5.2,4.9),h,(0,.8,-1.4));s.cone(3,.7,5.6,h,(0,2.6,-3.6),rx=-64);s.tor(4.1,1.1,h,(0,.2,1.8),rx=78);s.ell((3.4,3.8,1.6),s.mat('#1a120f'),(0,-.2,2.2));s.cone(5,3,5,h,(0,-6.4,-.8),k=1);s.box((2.6,.9,1),Sk,(0,.6,3.4),rd=.4);[s.ell((.5,.45,.5),s.mat('#17120f'),(x*1.4,.6,4.4)) for x in(-1,1)]
            elif hd=='helm':s.ell((4.6,4.7,4.8),ar,(0,1.3,-.2));s.tor(4.5,.75,tr,(0,.9,0));s.box((.6,2.6,.8),tr,(0,-.8,4.7));s.box((.7,3,4.4),tr,(0,4,0),rd=.4);[s.box((.7,2.6,1.9),ar,(x*3.7,-1.8,1.4),rd=.3) for x in(-1,1)]
            elif hd=='horns':s.ell((4.6,4.7,4.8),ar,(0,1.3,-.2));s.tor(4.5,.9,tr,(0,.9,0));[(s.limb((x*4,2,0),(x*8,3.6,0),1.7,1.3,s.mat(BONE,'logs',1.6)),s.limb((x*8,3.6,0),(x*9.6,8.6,1),1.3,.3,s.mat(BONE,'logs',1.6))) for x in(-1,1)]
            elif hd=='surt':
                s.ell((4.7,4.6,4.8),ar,(0,1.7,-.5));s.box((4.4,1.0,1.6),ar,(0,1.9,3.2),rd=.3,rx=16);s.box((.7,3.4,.9),ar,(0,-.2,4.6),rd=.3);bh=s.mat('#4a3a30','logs',1.7,1.1)
                for x in(-1,1):
                    pp=(x*3.8,3,-.6)
                    for q_,r_ in(((x*8.6,5.0,-1.6),2.1),((x*12.0,9.6,.2),1.6),((x*11.6,15.2,3.6),1.0),((x*8.8,18.6,6.0),.2)):s.limb(pp,q_,r_+.45,r_,bh);pp=q_
                    s.box((.9,3,2),ar,(x*4,-1.6,1.4),rd=.3)
                [s.cone(.9,.1,3.4+1.6*(i==2),ar,((i-2)*1.7,4.6,3.0-abs(i-2)*.7),rx=14) for i in range(5)]
            elif hd=='nasal':s.ell((4.55,4.5,4.75),ar,(0,1.5,-.3));s.tor(4.5,.7,tr,(0,1.0,-.1));s.box((.62,3.0,.75),ar,(0,-.7,4.6),rd=.25);[s.box((.35,.35,4.3),tr,(0,5.9,-.2),rd=.2)];[s.tor(1.5,.45,tr,(x*1.75,.35,4.0),rx=80) for x in(-1,1)];s.cone(4.6,3.9,5.4,s.mat('#4a4c4e','shingle',1.2,.9,0,.5),(0,-5.0,-1.4),k=.5)
            elif hd=='godhelm': # wings of black iron, and nothing human looking out
                s.ell((4.7,4.9,4.9),ar,(0,1.5,-.4));s.box((3.5,3.3,1.1),ar,(0,-1.6,3.7),rd=.6,rx=-6);s.box((.5,4.2,.9),tr,(0,-.2,4.7),rd=.2);s.box((4.3,.6,1.0),tr,(0,1.7,3.7),rd=.25,rx=8);vm=s.mat(g('vein') or '#ffb040',emis=1);[s.box((1.25,.42,.8),vm,(x*1.75,.55,4.45),rz=x*12,rd=.15) for x in(-1,1)];s.box((.5,1.6,5),tr,(0,5.9,-.6),rd=.4)
                for x in(-1,1):
                    for i in range(4):
                        with s.push((x*4.4,2.4+i*.9,-.8-i*.4),rz=-x*(34+i*15),rx=-14):s.blade(1.5,13.5-i*2.1,.5,5,ar if i%2 else tr,(0,0,0))
            elif hd=='bandana':b_=s.mat(g('band','#6a3a2a'),'thatch',2,.7);s.ell((3.95,2.9,4.1),b_,(0,2.8,-.6));s.tor(3.8,.55,b_,(0,1.7,-.3),rx=6);s.cloth(1.0,.7,6,.7,b_,(1.2,1.6,-4.2),ph=p2,tear=1,rx=24);s.cloth(.9,.6,5,.7,b_,(-.6,1.6,-4.3),ph=p2+1,tear=1,rx=30);s.ell((3.0,1.7,1.5),b_,(0,-2.6,2.5),k=.4)
            elif hd in('mask','ravenmask'):
                h=s.mat(g('hood') or g('cloth'),'thatch',2.4,.8);s.ell((5.1,5.3,5.0),h,(0,.9,-1.4));s.cone(3,.6,6.2,h,(0,2.8,-3.6),rx=-60);s.tor(4.2,1.15,h,(0,.3,1.9),rx=78);s.cone(5.2,3,5,h,(0,-6.4,-.8),k=1);s.ell((3.5,3.8,1.6),s.mat('#0e0a0a'),(0,-.2,2.1))
                if hd=='mask':mk_=s.mat('#8a8f98','fur',2,.5,0,.95);s.ell((2.75,3.3,1.7),mk_,(0,-.5,2.9));[s.ell((.8,.45,.8),s.mat('#0c0808'),(x*1.25,.35,4.3),rz=x*14) for x in(-1,1)];s.box((.25,1.5,.5),s.mat('#565b64',spec=.6),(0,-1.4,4.5),rd=.1);[s.box((.18,.8,.5),s.mat('#0c0808'),(x*.8,-2.5,4.1),rd=.05) for x in(-1,0,1)]
                else:
                    b_=s.mat('#cfc4a8','fur',2,.7);s.ell((2.9,3.1,2.3),b_,(0,.3,2.7));s.cone(1.9,.18,9.2,b_,(0,-.4,4.0),rx=108);vm=s.mat(g('vein') or '#c050ff',emis=1);[(s.ell((1.15,1.15,.9),s.mat('#0c0808'),(x*1.5,.9,4.1)),s.ell((.62,.62,.6),vm,(x*1.5,.9,4.75))) for x in(-1,1)]
                    fm=s.mat('#1c1a24','fur',1.6,1,0,.5)
                    for i in range(9):a_=(i-4)*.36+3.1416
                    for i in range(7):
                        with s.push(((i-3)*1.3,4.6-abs(i-3)*.35,-1.6),rz=-(i-3)*13,rx=-26):s.blade(1.0,7.2-abs(i-3)*.7,.4,3,fm,(0,0,0))
            elif hd=='wizhat':h=s.mat(g('hood') or g('cloth'),'thatch',2.6,.8);s.cyl(8.6,.45,h,(0,3.0,-.3),rx=-6);[s.cone(1.1,.5,1.6,h,(8.2*sin(a_),2.7+.35*sin(a_*3),8.2*cos(a_)-.3),rx=90,ry=math.degrees(a_)) for a_ in np.arange(0,6.2,.52)];s.cone(4.3,2.9,5.2,h,(0,3.4,-.5),rx=-10,k=.8);s.limb((0,8.6,-1.6),(1.0,13.6,-3.4),2.7,1.5,h,k=.8);s.limb((1.0,13.6,-3.4),(3.4,17.0,-6.4),1.5,.35,h,k=.6);s.tor(4.5,.62,tr,(0,4.0,-.5),rx=-8)
            elif hd=='starcrown':
                h=s.mat(g('hood') or g('cloth'),'thatch',2.4,.8);s.ell((5,5.1,4.9),h,(0,.8,-1.5));s.tor(4.1,1.0,h,(0,.2,1.8),rx=78);s.cone(5,3,5,h,(0,-6.4,-.8),k=1);s.ell((3.4,3.8,1.6),s.mat('#07060c'),(0,-.2,2.2));vm=s.mat(g('vein') or '#58d8ff',emis=1);[s.ell((.75,.5,.6),vm,(x*1.4,.5,4.1),rz=x*10) for x in(-1,1)]
                s.tor(4.9,.55,tr,(0,3.2,-.8),rx=-6)
                for i in range(7):a_=(i-3)*.46;s.cry(.85,(7.5-abs(i-3)*1.3),1.4,vm if i%2 else tr,(4.9*sin(a_),3.6,4.5*cos(a_)-.8),n=5,rx=8*cos(a_),rz=-math.degrees(a_)*.35)
            elif hd=='wolf': # he wears the last thing that hunted him
                w_=s.mat(g('pelt','#6e6a62'),'thatch',1.6,1.2);d_=s.mat('#3c3a38','thatch',1.6,1);s.ell((4.7,4.4,5.2),w_,(0,2.1,-1.4),k=.6);s.box((2.0,1.3,3.4),w_,(0,3.5,4.4),rd=1.0,rx=14,k=1);s.ell((.8,.6,.6),s.mat('#141010'),(0,3.0,7.9));[s.cone(1.5,.15,4.2,w_,(x*2.9,4.8,-1.2),rz=-x*16) for x in(-1,1)];[s.ell((.55,.4,.5),s.mat('#e8a030',emis=.6),(x*1.7,4.3,3.5)) for x in(-1,1)];[s.cone(.34,.06,1.5,s.mat(BONE),(x*1.3,2.6,6.0),rx=178) for x in(-1,1)]
                [s.limb((x*3.8,.6,.4),(x*4.6,-6.5,2.2),1.7,.5,w_,k=.5) for x in(-1,1)];s.cone(5.2,3.4,7,w_,(0,-6.6,-2.4),k=1)
            elif hd=='stag': # the forest's own crown
                h=s.mat(g('hood') or g('cloth'),'thatch',2.4,.8);s.ell((4.9,5.0,4.9),h,(0,.9,-1.4));s.tor(4.1,1.0,h,(0,.3,1.8),rx=78);s.cone(5,3,5,h,(0,-6.4,-.8),k=1);b_=s.mat('#d8ccac','logs',1.8,.8);vm=s.mat(g('vein') or '#80ff90',emis=1)
                s.ell((3.1,1.9,1.3),b_,(0,2.6,3.2),k=.4);s.box((.8,2.6,.7),b_,(0,.4,4.2),rd=.4);[s.ell((.7,.5,.6),vm,(x*1.4,.7,3.9),rz=x*8) for x in(-1,1)]
                for x in(-1,1):
                    P_=[(x*2.4,4.6,.2),(x*5.6,9.4,-.8),(x*8.4,15.0,-.6),(x*8.0,20.4,1.4)]
                    for q_ in range(3):s.limb(P_[q_],P_[q_+1],1.15-.25*q_,.9-.28*q_,b_)
                    [s.limb(a_,c_,.75,.12,b_) for a_,c_ in((P_[1],(x*3.4,14.2,2.6)),(P_[1],(x*10.6,10.2,2.4)),(P_[2],(x*13.0,17.4,1.2)),(P_[2],(x*5.4,19.0,-.4)))];s.ell(.55,vm,(x*8.0,20.6,1.4))
            elif hd=='crown':s.tor(4.6,1,tr,(0,2.6,0));[s.cry(1.1,5,1,tr,(4.6*sin(a),2.8,4.6*cos(a)),n=4) for a in(0,1.05,2.1,3.15,4.2,5.25)]
            elif hd=='antler':
                for x in(-1,1):b=s.mat('#8d7a5c','logs',2);s.limb((x*2.4,3.4,0),(x*6.6,9,-1),1,.8,b);s.limb((x*6.6,9,-1),(x*6,16,1),.8,.3,b);s.limb((x*6.6,9,-1),(x*11,13,0),.8,.25,b);s.limb((x*4.6,6.4,0),(x*7.4,6.6,3),.7,.25,b)
            elif hd=='spikes':[s.cone(1.2,.2,6,s.mat(BONE,'logs',1.6),(x*3,2.4,-.4),rz=-x*34) for x in(-1,1)]
            else:
                s.ell((3.75,3.3,3.9),hr,(0,2.1,-1.0),k=.6)
                for q_ in range(13):a_=1.05+q_*.348;s.limb((3.3*sin(a_),2.6,3.4*cos(a_)-.8),(4.3*sin(a_)+.4*sin(q_*3.1),-5.0-2.4*abs(sin(q_*1.9)),3.6*cos(a_)-2.2),1.15,.28,hr,k=.4)
                [s.limb((x*.4,4.9,1.6),(x*3.3,2.2,2.2),.9,.5,hr,k=.4) for x in(-1,1)]
                if g('band'):s.tor(3.75,.5,s.mat(g('band'),'fur',2,.5,0,.3),(0,1.9,-.3),rx=8)
            if LV:
                [flame(s,((i-3)*1.3,-2.2-(3-abs(i-3))*.7,4.4-abs(i-3)*.45),-(7.6+2.4*(3-abs(i-3))),1.7,ph,i,(.05*(3-i),-.34)) for i in range(7)];[s.ell((1.35,.6,.8),hotm(s,2),(x*1.6,-1.7,4.3),rz=-x*20) for x in(-1,1)]
            elif g('beard'):
                s.ell((2.7,1.9,1.9),hr,(0,-3.3,2.2),k=.7);[s.limb((x*.5,-1.75,3.9),(x*2.3,-3.3,3.2),.55,.4,hr,k=.3) for x in(-1,1)]
                for q_,(x,l_) in enumerate(((-2.1,5.0),(-1.2,7.4),(0,9.2),(1.2,7.6),(2.1,5.2),(-.6,8.4),(.7,8.2))):s.limb((x,-3.3,2.9-.2*abs(x)),(x*.72+.3*sin(q_*2),-3.3-l_,3.6-.25*abs(x)),1.05,.22,hr,k=.35)
                s.tor(.75,.32,tr,(0,-9.4,3.6))
        s.mute=ly in('h','w')
        # arms, given in body space around the hips
        def loc(p):return (p[0]*(.6+.4*B),p[1]-27,p[2])
        hrx=hR
        for x,h in((-1,hR),(1,hL)):
            if an=='die':h=(x*(12+ph*4),34+ph*8,-2)
            a=(x*7.4*B,15.4,0);
            if x<0:pass
            el,h2=ik(a,loc(h),9.6*g('arm',1),9.6*g('arm',1),(x*.8,-.7,-.5));bm=s.mat(BONE,'fur',2,.7)
            if x<0:hrx=h2
            s.limb(a,el,2.45*B if not g('bone') else 1.5,2.0*B if not g('bone') else 1.2,bm if g('bone') else (cl if g('robe') else (Sk if g('bare') else cl2)));s.limb(el,h2,2.0*B+(.7 if g('robe') else 0) if not g('bone') else 1.1,1.6*B+(2.0 if g('robe') else 0) if not g('bone') else .9,bm if g('bone') else (cl if g('robe') else Sk if LV else lea))
            if LV:[s.tor(2.7*B,.85,ar,lerp(el,h2,.35+.3*q),rx=90-0,ry=0) for q in range(0)];s.limb(lerp(el,h2,.25),lerp(el,h2,.85),3.0*B,2.7*B,ar);s.ell(1.9*B,bm if g('bone') else Sk,h2)
            if g('robe'):s.tor(3.3,.45,tr,lerp(el,h2,.90),rx=70);q_=lerp(el,h2,.62);s.cloth(2.0,3.0,9.5,1.0,cl,(q_[0],q_[1]+1.2,q_[2]),ph=x*1.3+p2,tear=.8,ry=x*78)
            elif not g('bone') and not LV and not g('plate'):[s.tor(2.15*B-.2*q_,.34,dk0,lerp(el,h2,.28+.24*q_),rx=70,rz=x*20) for q_ in range(3)]
            if g('plate'): # lames, each lapped over the next, a brass edge on the top one
                for q_ in range(4):s.ell(((4.0-.28*q_)*B,1.55,(3.9-.25*q_)*B),ar,(x*(7.9+.85*q_)*B,18.4-1.75*q_,0),rz=-x*(14+15*q_))
                s.box((.4,1.5,2.6*B),ar,(x*6.2*B,20.0,-.2),rz=x*14,rd=.2);s.tor(3.55*B,.36,tr,(x*8.2*B,17.0,0),rz=-x*26)
                s.ell((2.5*B,1.9,2.5*B),ar,el);s.cone(1.2,.2,2.4,ar,el,rx=-90);a_,b_=lerp(el,h2,.18),lerp(el,h2,.86);s.limb(a_,b_,2.55*B,1.95*B,ar);s.tor(2.1*B,.36,tr,b_,rx=70)
            if g('barn'):[s.cone(1.2-.2*(q%3),.5,1.5,s.mat('#a8a48c','fur',1.4,1.1),(x*(8.4+1.5*sin(q*2.1))*B,18.6-abs(1.3*cos(q*1.7)),2.6*cos(q*2.4)),rx=24*cos(q),rz=-x*24) for q in range(7)];s.limb((x*8.2*B,14,3.4),(x*8.8*B,4,4.4),.8,.3,s.mat('#3c5230','thatch',1.6,1.2))
            if g('spk') :s.cone(1.5,.2,6,s.mat(BONE,'logs',1.6),(x*9.4*B,18,0),rz=-x*26)
            if g('pauld'):
                pm=s.mat('#2c2624','rock',3.2,1.3,0,.42);pe=s.mat('#5a4a3c','fur',2,.7,0,.8);hm_=hotm(s,1)
                for i in range(4): # black plate, forged in curves, with the fire looking out between
                    s.ell(((4.5-i*.34)*B,1.75,(4.5-i*.36)*B),pm,(x*(7.7+i*1.0)*B,20.2-i*2.15,-.2),rz=-x*(16+i*15));s.tor((4.05-i*.34)*B,.42,pe,(x*(7.9+i*1.05)*B,19.5-i*2.15,-.2),rz=-x*(16+i*15));s.tor((3.5-i*.32)*B,.30,hm_,(x*(7.9+i*1.05)*B,18.75-i*2.15,-.2),rz=-x*(16+i*15))
                [s.cone(.75,.1,2.1,pe,(x*(8.6+1.2*cos(q_*1.26))*B,21.4,3.0*sin(q_*1.26)),rz=-x*18) for q_ in range(5)]
                [s.limb((x*(5.6+i*2.6)*B,20.2-i*1.2,-3.4*B),(x*(7.2+i*3.6)*B,25.4-i*1.8,-5.4*B),1.25,.15,ar) for i in range(3)]
            if g('furarm'):s.ell((4*B,3.2,4*B),fur,(x*8*B,16,0))
            s.mute=ly in('b','h','t')
            if an!='die' or ph<.5:
                if x<0 and W and W not in('bow',):
                    with aim(s,h2,dR),s.push(sc=g('wlen',1)*(1.22 if an=='spin' and W in('sword','axe') else 1)):(arms(s,W,g('look')) if g('look') is not None else weapon(s,W,g('tier',1),g('wcol')))
                if x>0:
                    if W=='bow':
                        BZ=g('wlen',1);dn=0
                        if an=='atk':dn=BD*max(0,((h2[0]-hrx[0])**2+(h2[1]-hrx[1])**2+(h2[2]-hrx[2])**2)**.5)/BZ
                        with s.push(h2,rx=0,ry=-tw if an=='atk' else 0,rz=-10 if an=='atk' else -8,sc=BZ):
                            bow_(s,dn,an=='atk' and ph<.42,g('look'))
                    if W in('dagger','claw'):
                        with aim(s,h2,(0,.3,1)),s.push(sc=g('wlen',1)):(arms(s,W,g('look')) if g('look') is not None else weapon(s,W,g('tier',1),g('wcol')))
                    if g('shield'):
                        with s.push((h2[0]+1.6,h2[1],h2[2]+2),ry=22):shield(s,g('shield'))
                    if g('orb') :s.ell(2.2,s.mat(g('orb'),emis=.95),(h2[0],h2[1]+2,h2[2]+1))
            s.mute=ly in('h','w')
    s.mute=False;s.pop()
HERO=dict(
 sword=dict(w='sword',wlen=1.12,armor=STEEL,plate=1,cloth='#6a1f1c',cape='#4a1614',mantle=1,hat='horns',beard=1,hair='#8a5228',bulk=1.03,arm=1.04),
 axe=dict(w='axe',armor='#70747c',plate=1,cloth='#6a1f1c',cape='#4a1614',mantle=1,hat='horns',beard=1,hair='#8a5228',bulk=1.03,arm=1.04),
 staff=dict(w='staff',style='cast',robe=1,trim=1,cloth='#2c3a66',drape='#3d5596',cloth2='#1f2338',mantle=1,fur='#8a8478',hair='#c8c0ac',beard=1,bulk=.94,orb='#ff9a40',strap=0),
 wand=dict(w='wand',style='cast',robe=1,trim=1,cloth='#2c3a66',drape='#3d5596',cloth2='#1f2338',mantle=1,fur='#8a8478',hair='#c8c0ac',beard=1,bulk=.94,orb='#58b8ff',strap=0),
 dagger=dict(w='dagger',style='stab',wlen=1.42,wcol='#aebccc',deep=1,cloth='#3a3440',cloth2='#26232c',hat='hood',cape='#2b2632',bulk=.92,run=14,skin='#b08468'),
 claw=dict(w='claw',style='stab',wlen=1.34,wcol='#aebccc',deep=1,cloth='#3a3440',cloth2='#26232c',hat='hood',cape='#2b2632',bulk=.92,run=14,skin='#b08468'),
 bow=dict(w='bow',style='shoot',wlen=1.12,cloth='#39482c',cloth2='#3a2e22',cape='#2f3a24',hair='#a8602c',bulk=.90,quiver=1,band='#6a4a2a',cowl='#44682f',furboot=1,furarm=1,skin='#c08e6e'),
 xbow=dict(w='xbow',style='shoot',wlen=1.42,cloth='#39482c',cloth2='#3a2e22',cape='#2f3a24',hair='#a8602c',bulk=.90,quiver=1,band='#6a4a2a',furboot=1,furarm=1,skin='#c08e6e'))
_W=dict(cloth='#6a1f1c',beard=1,hair='#8a5228',bulk=1.03,arm=1.04);_S=dict(style='cast',robe=1,hair='#c8c0ac',beard=1,bulk=.94,strap=0);_R=dict(style='stab',deep=1,bulk=.92,run=14,skin='#b08468');_A=dict(style='shoot',hair='#a8602c',bulk=.90,quiver=1,skin='#c08e6e')
SUIT=dict( # what you stand up in, from the first morning to the last night
 w=[dict(_W,cloth='#5c3c26',cloth2='#4a4038',furboot=1,furarm=1,band='#7a3a24',hat='band'),
    dict(_W,mail='#666c70',cloth='#7a2a20',cloth2='#3a2c26',hem=1,furarm=1,cape='#5a2a20',armor='#7a828a',hat='nasal',furboot=1),
    dict(_W,plate=1,armor=STEEL,cape='#4a1614',mantle=1,hat='horns'),
    dict(_W,plate=1,armor='#3a3c46',cape='#8a1414',cloth='#7a1414',pspike='#30323c',mantle=1,fur='#d0c8b8',vein='#ffa030',hat='godhelm',bulk=1.08)],
 s=[dict(_S,cloth='#5e5040',drape='#6e5e4a',cloth2='#3c342c',hat='band',band='#4a4a3a'),
    dict(_S,trim=1,cloth='#2c3a66',drape='#3d5596',cloth2='#1f2338',hood='#2f4478',hat='wizhat',mantle=1,fur='#8a8478'),
    dict(_S,trim=1,cloth='#4c2460',drape='#6a3484',cloth2='#2a1838',mantle=1,fur='#c8b89a',hat='antler',collar='#3a1a4a'),
    dict(_S,trim=1,cloth='#15151f',drape='#1e2236',cloth2='#0e0e16',vein='#48d8ff',crystal='#58d8ff',collar='#20243a',hood='#181a28',hat='starcrown',cape='#141828')],
 r=[dict(_R,cloth='#5a4c3e',cloth2='#3a332c',hat='bandana',band='#7a4030',hair='#3a2a20'),
    dict(_R,cloth='#3a3440',cloth2='#26232c',hat='hood',cape='#2b2632'),
    dict(_R,cloth='#5a1c20',cloth2='#241e22',hat='mask',cape='#3e1418',hood='#541a1e',mail='#3a3a40',hem=1,pskull=1),
    dict(_R,cloth='#241c34',cloth2='#16121e',hat='ravenmask',cape='#1a1424',hood='#1e1830',feather='#262238',vein='#c060ff',mail='#34304a',hem=1)],
 a=[dict(_A,cloth='#6a6040',cloth2='#4a3c2c',band='#6a4a2a',furboot=1),
    dict(_A,cloth='#39482c',cloth2='#3a2e22',cape='#2f3a24',band='#6a4a2a',cowl='#44682f',furboot=1,furarm=1),
    dict(_A,cloth='#5a3a24',cloth2='#3a2a1e',cape='#5e5850',mail='#6a6a62',hem=1,furarm=1,furboot=1,fur='#7a756c',hat='wolf'),
    dict(_A,cloth='#d8d2bc',cloth2='#4a4436',cape='#2e5a34',mail='#a8905a',hem=1,mantle=1,fur='#e4dec8',hood='#2e5a34',vein='#70ff90',hat='stag')])
WCLS=dict(sword='w',axe='w',staff='s',wand='s',dagger='r',claw='r',bow='a',xbow='a')
def suited(w,t,look=None):return {'look':t if look is None else look,**SUIT[WCLS[w]][t],**{k:v for k,v in HERO[w].items() if k in('w','wlen')},'style':HERO[w].get('style','slash')}
def quadr(s,an,ph,c='#6a625a',c2='#2a2628',eye='#ffb030',L=15,R=6.4,H=17,big=1):
    p2=ph*2*pi;B=s.mat(c,'thatch',1.8,1.1);D=s.mat(c2,'thatch',1.8,1);fl=kf([10,40,75,90],ph) if an=='die' else 0;lu=0;hd=0
    rear=0
    if an=='atk':lu=kf([-3,-8,11,7,0],ph);hd=kf([-8,-30,26,12,0],ph);rear=kf([3,13,-9,-3,0],ph)
    s.push((0,(0 if fl<70 else R*.5)+(max(0,rear)*.22),0),rz=fl,rx=-rear)
    b=sin(p2) if an=='walk' else .45*sin(p2) if an=='idle' else 0;hd+=4*sin(p2) if an=='idle' else 0
    for z,k0 in((L*.62,0),(-L*.62,1.4)):
        for x in(-1,1):
            q=sin(p2+k0+(.7 if x>0 else 0)) if an=='walk' else (.4 if z>0 else -.2);h=(x*R*.62,H-2,z+lu);kn,ft=ik(h,(x*R*.66,1.4+max(0,cos(p2+k0+(.7 if x>0 else 0)) if an=='walk' else 0)*4,z+q*8+lu*.3),8.4,8.4,(0,0,1 if z>0 else -1));s.limb(h,kn,3.4,2.1,B);s.limb(kn,ft,1.9,1.4,D);s.ell((1.7,1.3,2.5),D,(ft[0],ft[1]-.2,ft[2]+.8))
    y=H+b*.8;s.cone(R*.8,R*1.1,L*1.1,B,(0,y,-L*.6+lu*.6),rx=88,k=3);[s.cone(2.7,.4,5.6,D,(0,y+R*.72,L*.62-i*3.6+lu*.7),rx=-48) for i in range(6)];s.ell((R*.95,R*1.05,R),D,(0,y+.6,L*.7+lu),k=2)
    with s.push((0,y+4,L*.98+lu),rx=hd+8):
        s.ell((3.9,4,5),B,(0,1.6,2.6),k=2);s.cone(2.7,1.6,7,B,(0,.4,5.6),rx=98,k=1);s.cone(1.8,1,5.4,D,(0,-2.2-(hd<0)*1.4,5),rx=108);s.ell((1.1,.9,.9),s.mat('#0e0c0c'),(0,.6,13));[s.cone(1.5,.2,4.6,B,(x*2.6,4.2,.6),rz=-x*16) for x in(-1,1)];[s.ell((.7,.55,.8),s.mat(eye,emis=1),(x*2,2.4,6.4)) for x in(-1,1)];[s.cone(.42,.08,1.9,s.mat(BONE),(x*1.2,-.6,11),rx=180) for x in(-1,1)]
    s.limb((0,y+1,-L*.75+lu*.5),(0,y-3-b,-L*1.5),2,2.6,B);s.limb((0,y-3-b,-L*1.5),(0,y-7,-L*1.85),2.6,.6,D);s.pop()
def spider(s,an,ph,c='#4a3a38',c2='#8a3a28',eye='#ff4a30'):
    p2=ph*2*pi;B=s.mat(c,'fur',2.2,1,0,.4);D=s.mat(c2,'fur',2,.9,0,.4);dead=an=='die';up=kf([0,4,2,1],ph) if dead else 0;h=kf([2,17,-4,1,0],ph) if an=='atk' else .8*sin(p2) if an=='idle' else 0;pit=kf([-4,-20,13,5,0],ph) if an=='atk' else 0;fw=kf([-1,-5,8,4,0],ph) if an=='atk' else 0
    s.push((0,max(0,-pit)*.12,fw),rx=pit,rz=kf([20,90,150,180],ph) if dead else 0);s.push((0,-14*(ph if dead else 0),0))
    s.ell((9.4,8,11),B,(0,12,-10));[s.ell((1.8,1.2,3),D,(x*3,18.4,-10+z)) for x,z in((-1,2),(1,2),(-.7,-3),(.7,-3))];s.ell((5.8,4.6,6.4),B,(0,10+h*.4,3));s.ell((3.6,3,3),D,(0,10+h*.6,9))
    for x in(-1,1):
        s.cone(1.2,.15,6,s.mat(BONE,spec=.4),(x*1.8,8.6+h*.6,11),rx=160);[s.ell(.75,s.mat(eye,emis=1),(x*(1+i*.8),11.4+h*.6-i*.5,11.4-i*.6)) for i in range(2)]
        for k in range(4):
            a=(38+k*32)*pi/180;q=sin(p2+k*pi/2*1.0+(pi if x>0 else 0)) if an=='walk' else 0;f=h if k==0 else 0;cu=.45 if dead and ph>.4 else 1
            k1=(x*15*sin(a)*cu,19+max(0,q)*3+f,3+13*cos(a)*cu);ft=(x*25*sin(a)*cu,max(0,q)*4+f*1.7,3+(22+q*4)*cos(a)*cu);s.limb((x*4,10,3+(1.5-k)*2),k1,1.5,1.2,B);s.limb(k1,ft,1.2,.4,D)
    s.pop();s.pop()
def wight(s,an,ph,c='#5e6a68',eye='#b0ffe8'):
    # a shroud with something thin in it
    p2=ph*2*pi;C=s.mat(c,'thatch',2,1.3);D=s.mat('#39423f','thatch',2,1.3);b=s.mat('#a39c84','fur',2,.9);dk=s.mat('#090c0c');y=5+1.4*sin(p2);h=kf([2,15,1,-5,0],ph) if an=='atk' else 0;k=1-ph*.9 if an=='die' else 1;ln=kf([4,-16,36,22,10],ph) if an=='atk' else 12+2*sin(p2)
    with s.push((0,y*k,0),rx=ln,sc=max(.2,k)):
        s.cone(4.2,3.2,20,dk,(0,8,-1));sw=1.2 if an=='walk' else .5
        s.cloth(4.8,8.4,31,1.5,C,(0,33,-3.6),ph=p2*sw,tear=1.9);s.cloth(4.4,7.4,29,1.3,D,(0,31,3.0),ph=p2*sw+2,tear=2.1)
        for x in(-1,1):s.cloth(3.0,6.2,29,1.1,C if x<0 else D,(x*4.2,32,0),ph=p2*sw+x,tear=2,ry=x*84)
        s.limb((0,13,0),(0,30,-1),1.3,1.4,b);[s.arc(4.6,.75,2.3,.6,b,(0,20+i*2.7,1.2),rx=-90) for i in range(4)];s.limb((-6.4,31.6,-1),(6.4,31.6,-1),1.7,1.7,C)
        with s.push((0,37.4,3.2),rx=16):
            s.ell((3.4,3.9,3.7),b,(0,0,0));s.box((2,1.7,1.7),b,(0,-3.6,1.5),rd=.6);[s.ell((1.15,1.2,1),dk,(x*1.45,.3,3)) for x in(-1,1)];[s.ell((.62,.55,.6),s.mat(eye,emis=1),(x*1.45,.3,3.7)) for x in(-1,1)];s.ell((.5,.8,.6),dk,(0,-1.5,3.5));[s.box((.25,.8,.4),dk,(q*.8,-3.2,3.2)) for q in(-1,0,1)]
            s.ell((4.9,5.2,4.8),C,(0,1.4,-2.2),k=.8);s.cone(3,.6,6,C,(0,3,-4.6),rx=-70);s.tor(4.5,1.0,C,(0,.7,.5),rx=80)
        for x in(-1,1):
            e=(x*8.6,22+h*.5,5.5);w=(x*6.4,17+h*1.3,14.5);s.limb((x*6.2,31,-.6),e,1.5,1.2,b);s.limb(e,w,1.25,.95,b);s.cloth(1.7,2.9,11,.8,C,(x*7.8,27+h*.3,2.6),ph=x+p2*sw,tear=2.6,ry=x*50)
            [s.limb((w[0]+q*.9,w[1],w[2]),(w[0]+q*1.9,w[1]-3.6,w[2]+4.6),.55,.12,b) for q in(-1.2,-.3,.6,1.4)]
def M(G,sc=1,**k):
    def f(s,an,ph):
        with s.push(sc=sc):human(s,{**G,'sl':1,**k},an,ph)
    return f
DR=dict(w='axe',skin='#7c8a74',bone=0,skull=1,skullc='#a8a488',armor='#44525a',grime=1.5,spec=.45,plate=1,cloth='#274048',cloth2='#4a5548',hat='helm',eyes='#8ae4ff',hunch=15,arm=1.18,run=2,shield='#6a2e22',spk=1,mantle=1,fur='#3a3026',tier=1,mail='#4a4c4e',hem=2)
MOBS=[('draugr',M(DR),96),('hunter',M(dict(w='bow',style='shoot',bone=1,skull=1,cloth='#38362c',cloth2='#24231f',hat='hood',eyes='#ffb040',hunch=11,run=2)),96),('wolf',lambda s,a,p:quadr(s,a,p),96),
 ('shaman',M(dict(w='staff',style='cast',robe=1,skull=1,cloth='#6a2c20',cloth2='#2a2020',mantle=1,fur='#8a7c64',trim=1,hat='antler',eyes='#ff6a30',hunch=15,wcol='#ff6a2a',run=2,strap=0)),104),
 ('troll',M(dict(w=None,skin='#7a8464',bare=1,bulk=1.46,arm=1.62,hunch=24,neck=21,head=1.12,cloth='#5a4028',cloth2='#3a3a30',hair='#24201a',mantle=1,fur='#4a3a2a',beard=1,spk=1,eyes='#ffd040',run=2,strap=1),1.22),136),
 ('spider',lambda s,a,p:spider(s,a,p),96),('wight',lambda s,a,p:wight(s,a,p),96),('nisse',M(dict(w='dagger',style='stab',skin='#80695a',hat='hood',eyes='#ffe060',hunch=22,head=1.6,hood='#6e1c12',cloth='#4c463c',cloth2='#38322a',arm=1.1,run=6,strap=0),.68),72)]
MOBS2=[('draugr',M(dict(DR,w='sword',hat='horns',shield=None,armor='#70402c',cloth='#5a2a20',cloth2='#3a3230',mail='#544a44',skullc='#b8ae90',eyes='#ffb060',fur='#5a4a38',hunch=12)),96),
 ('hunter',M(dict(w='xbow',style='shoot',bone=1,skull=1,cloth='#4a2a20',cloth2='#2a2220',hat='helm',armor='#5a4a3a',eyes='#ff7a50',hunch=10,run=2,mantle=1,fur='#3a3028')),96),
 ('wolf',lambda s,a,p:quadr(s,a,p,c='#35302e',c2='#171415',eye='#ff5030',L=16,R=6.9,H=18),96),
 ('shaman',M(dict(w='staff',style='cast',robe=1,skull=1,cloth='#2e3a2c',cloth2='#20241e',mantle=1,fur='#6a6a58',trim=1,hat='hood',eyes='#a0ff60',hunch=17,wcol='#90e050',orb='#90e050',run=2,strap=0)),104),
 ('troll',M(dict(w='axe',skin='#666c78',bare=1,bulk=1.5,arm=1.5,hunch=20,neck=21.6,head=1.05,cloth='#3a4048',cloth2='#2e3036',hair='#c8ccd0',mantle=1,fur='#7a7c80',beard=1,spk=1,eyes='#a0d8ff',run=2,strap=1),1.22),136),
 ('spider',lambda s,a,p:spider(s,a,p,c='#26242a',c2='#5a5a2c',eye='#d0ff40'),96),('wight',lambda s,a,p:wight(s,a,p,c='#6e5c50',eye='#ffc080'),96),
 ('nisse',M(dict(w='axe',style='slash',skin='#6c7258',bare=1,hat='spikes',eyes='#ffb040',hunch=20,head=1.5,cloth='#3e3a30',cloth2='#4a3a28',arm=1.15,run=6,strap=1,mantle=1,fur='#4a4034'),.68),76)]
def imp(s,an,ph): # a coal with a grudge: all horns, elbows and tail
    with s.push(sc=.74):
        human(s,dict(w='claw',style='stab',lava=1,skin='#3a2620',bare=1,bulk=.86,arm=1.62,hunch=27,head=1.22,cloth='#4a1c10',cloth2='#2a1512',hat='surt',eyes='#ffe070',run=11,strap=0,sl=1),an,ph)
        if an!='die':
            q=sin(ph*2*pi)*(5 if an=='walk' else 2);T_=[(0,25,-5),(q*.3,19,-12),(q*.7,18,-19),(q,23,-25),(q*1.2,29,-27)];m=lava(s,'#3a2620');[s.limb(u,v,1.7-i*.32,1.38-i*.32,m) for i,(u,v) in enumerate(zip(T_,T_[1:]))];s.cone(1.6,.1,4.4,hotm(s,1),(q*1.2,29,-27),rz=q*3)
MOBS3={0:('sworn',M(dict(DR,w='brand',style='slash',lava=1,skin='#2b2522',skull=1,skullc='#3a302a',hat='horns',shield=None,armor='#38302c',grime=1.2,spec=.5,cloth='#6a1e10',cloth2='#2a1814',mail='#2c2624',eyes='#ffd060',fur='#241c1a',hunch=11,arm=1.16)),100),
 3:('kindler',M(dict(w='staff',style='cast',robe=1,skull=1,skullc='#2c2522',cloth='#241c20',cloth2='#6a2010',mantle=1,fur='#4a2a20',trim=1,hat='surt',eyes='#ffd060',hunch=15,wcol='#ff9a30',orb='#ff9a30',run=2,strap=0)),112),
 4:('slag',M(dict(w=None,skin='#332a26',lava=1,bare=1,bulk=1.62,arm=1.70,hunch=26,neck=20,head=.92,cloth='#4a1c10',cloth2='#2a1814',mantle=0,spk=1,pauld=1,armor='#2a2422',eyes='#ffe070',run=2,strap=0),1.26),146),
 7:('imp',imp,84)}
def rata(s,an,ph): # Ratatosk, who carries words up and down the tree, and other people's runes
    q=sin(ph*2*pi)*(1 if an=='walk' else .35);dead=an=='die';F=s.mat('#b4552a','thatch',1.7,1.1);F2=s.mat('#e0b890','thatch',1.6,.9);sk=s.mat('#5a4630','fur',2.4,1)
    with s.push(sc=.92):
        quadr(s,an,ph,'#a84a24','#6a2a16','#ffe070',L=9.5,R=5.6,H=12)
        if not dead or ph<.45:
            T_=[(0,14,-12),(0,20+q,-19),(0,29+q*2,-22),(0,37+q*2,-19),(0,40+q,-12),(0,36,-8)]
            for i,(a,b) in enumerate(zip(T_,T_[1:])):s.limb(a,b,(2.6,4.6,5.6,5.2,3.6)[i],(4.6,5.6,5.2,3.6,1.4)[i],F if i<3 else F2,k=2)
            for x in(-1,1):s.cone(1.3,.2,6.5,F,(x*2.4,22.5+q*.4,12.5),rz=-x*14)
            s.ell((5.6,5.2,5.8),sk,(0,21.5+abs(q)*1.2,-1));s.tor(3.0,.8,s.mat(BRZ,spec=.8),(0,26.3+abs(q)*1.2,-1))
            for i,(c,p) in enumerate((('#58a8ff',(-2.4,27.4,0)),('#ff8a34',(2.2,27.8,-1.6)),('#ffd860',(.2,28.8,1.6)))):s.box((2.0,2.9,1.1),s.mat(c,emis=.8),(p[0],p[1]+abs(q)*1.4,p[2]),rz=-18+i*20,rx=12,rd=.5)
def jarl(s,an,ph): # drowned in his mail, and still in it
    with s.push(sc=2.2):
        human(s,dict(DR,hem=1,w='wreck',wlen=1.38,style='slash',hat='crown',shield=None,armor='#3e4b49',skin='#66786e',cloth='#1d3833',cape='#16302d',mantle=1,fur='#2a3428',spk=0,bulk=1.18,eyes='#5affc8',tier=1,wcol='#7a5a44',beard=1,hair='#39483c',run=2,mail='#3a4644',skullc='#8f947c',barn=1),an,ph)
def rimeg(s,an,ph):
    with s.push(sc=2.05):
        human(s,dict(w='axe',skin='#7f97ae',bare=1,bulk=1.5,arm=1.2,hunch=10,head=1.05,cloth='#3a4658',cloth2='#4a586c',beard=1,hair='#d8e4ec',mantle=1,fur='#aeb8c0',spk=1,eyes='#a0f0ff',wcol='#9ad8f0',run=2,hat='horns',armor='#5a6a80'),an,ph)
def hel(s,an,ph):
    with s.push(sc=1.8):human(s,dict(w='staff',style='cast',robe=1,trim=1,skull=1,skullc='#c8c0b0',cloth='#38203e',cloth2='#1c1420',cape='#2a162e',mantle=1,fur='#3a3238',hat='antler',eyes='#e070ff',wcol='#d060ff',orb='#d060ff',hunch=4,run=2,strap=0),an,ph)
def surt(s,an,ph): # the fire giant's boy, grown
    with s.push(sc=2.55):human(s,dict(w='brand',style='slash',lava=1,skin='#2d2725',bare=1,bulk=1.42,arm=1.16,hunch=7,head=1.02,armor='#2a2524',grime=1.2,spec=.34,cloth='#5a1c10',cloth2='#2a1c1a',pauld=1,hat='surt',eyes='#ffe070',run=3,strap=0),an,ph)
def broodm(s,an,ph): # she was somebody's daughter, from the waist up
    p2=ph*2*pi;dead=an=='die'
    with s.push(sc=2.0):
        spider(s,an,ph,'#2c2830','#5c3a4a','#b0ff50')
        k=ph if dead else 0;up=kf([0,6,3,1,0],ph) if an=='atk' else .7*sin(p2);sw=kf([0,-16,30,16,0],ph) if an=='atk' else 5*sin(p2)
        egg=s.mat('#d8e0a0','fur',2,.5,0,.6);web=s.mat('#8f8a86','thatch',2.2,1)
        if not dead or ph<.5:
            for q in range(9):a=q*2.4;r_=6.4+1.2*sin(q*3);s.ell((2.0+.5*sin(q*2),2.3,2.0),egg if q%3 else s.mat('#b8ff70',emis=.55),(r_*sin(a)*.86,17.5+2.4*cos(q*1.7),-11+r_*cos(a)*.95))
            [s.limb((x*3,19,-6),(x*8.5,12,-16),.5,.3,web) for x in(-1,1)]
        with s.push((0,11+up*.4,4),rx=-10+sw*.55-60*k):
            sk=s.mat('#a89a94','fur',3,.4);dk=s.mat('#1d1920','thatch',1.8,1.1);ch=s.mat('#3a2c38','fur',2.4,.9,0,.6)
            s.cone(4.2,2.9,8,ch,(0,3.5,0),k=2);s.ell((4.3,4.6,3.2),sk,(0,11,.2),k=2);s.ell((4.7,2.6,3.5),ch,(0,9.0,.3),k=1);[s.box((.5,3.0,.5),ch,(x*1.6,12.6,3.0),rz=x*14,rd=.2) for x in(-1,1)]
            for x in(-1,1):
                el=(x*(9.0+up*.3),12.5+up*.8,3.5+sw*.10);hd=(x*(7.0-sw*.06),15.5+up*1.2+(6 if an=='atk' and ph<.35 else 0),11.0+sw*.22);s.limb((x*4.0,14.2,0),el,1.35,1.0,sk);s.limb(el,hd,1.0,.75,sk);[s.limb(hd,(hd[0]+q_*1.3,hd[1]-1.6,hd[2]+4.6),.5,.08,dk) for q_ in(-1,0,1)]
            with s.push((0,18.6,1.6),rx=sw*.4+6*sin(p2+.6),ry=6*sin(p2)):
                s.limb((0,-3.4,-1.2),(0,0,0),1.5,1.4,sk);s.ell((2.9,3.5,3.1),sk,(0,1.0,0));[s.ell((.62,.5,.5),s.mat('#c8ff60',emis=1),(x*1.15,1.2,2.8)) for x in(-1,1)];[s.ell(.36,s.mat('#c8ff60',emis=1),(x*1.7,2.4,2.4)) for x in(-1,1)];s.ell((.9,.6,.5),s.mat('#200c10'),(0,-1.1,2.9))
                [s.limb((3.0*sin(a_),2.6,-1.0+2.2*cos(a_)),(5.2*sin(a_)+.8*sin(p2+q_),-9-3*abs(sin(q_*1.7)),-3.6+3.4*cos(a_)),1.2,.25,dk,k=.4) for q_,a_ in enumerate([1.5+w_*.42 for w_ in range(9)])]
                [s.limb((x*2.0,3.6,-.4),(x*(4.6+w_*1.5),8.2+(2-w_)*1.8,-1.4-w_),.75,.12,s.mat(BONE,'logs',2)) for x in(-1,1) for w_ in range(3)]
BOSS=[('jarl',jarl),('brood',broodm),('rimeg',rimeg),('hel',hel),('surt',surt)]
def fr(f,yaw,an,ph,W,sc=1,ay=None,q=2):
    s=Sc()
    with s.push(ry=yaw):f(s,an,ph)
    ay=ay or int(W*.76);return s.img(W,W,W//2,ay,sc,q,P30)
if __name__=='__main__':
    H=[(lambda G:(lambda s,a,p:human(s,G,a,p)))(HERO[w]) for w in HERO]
    a=[fr(h,y,'idle',0,96) for h in H for y in(20,-120)]+[fr(H[0],35,'walk',k/8,96) for k in range(8)]+[fr(H[1],35,'atk',k/6,96) for k in range(6)]+[fr(H[0],35,'die',k/4,96) for k in(1,3)]
    a+=[fr(f,30,an,p,W) for n,f,W in MOBS for an,p in(('walk',.2),('atk',.4))]
    sheet(a,16,'/tmp/g1.png',2,(52,48,42,255));sheet([fr(f,25,an,p,210) for n,f in BOSS for an,p in(('idle',0),)],5,'/tmp/g2.png',2,(52,48,42,255))
