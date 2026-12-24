from px import *
import sys
PL='#d9c9a6';WD='#7a4e2c';DK='#5a3820';ST='#8b8fa0';GOLD='#f0b93a';WIN='#ffc85a'
def roof(s,W,Hh,D,y,col,o=3,od=3,t=2.4,pat='shingle',ps=3.2,wall=None,trim=DK,ridge=None):
    """walls stop at y; the gable end and both roof planes are built from the same slope, so they always meet"""
    k=Hh/W
    s.gab(W,Hh,D,wall,(0,y,0))
    R=s.mat(col,pat,ps,1)
    s.slab(W+o,(W+o)*k+.0,D+od,t,R,(0,y-o*k+t*.9,0))
    T=s.mat(trim)
    L=math.hypot(W+o,(W+o)*k);a=math.degrees(math.atan2(k,1));top=y-o*k+t*.9+(W+o)*k
    for z in(1,-1):
        for sx in(1,-1):
            s.box((L/2+.3,1.5,.9),T,(sx*(W+o)/2,y-o*k+t*.55+(W+o)*k/2,z*(D+od)),rz=-sx*a)
    s.box((1.3,1.1,D+od+.8),s.mat(ridge or col,'planks',3),(0,top-.2,0),rd=.5)
    return top
def door(s,x,z,w=3.6,h=11,col=WD,arch=1,y=0):
    s.box((w+1.3,h/2+.8,.8),s.mat(DK),(x,y+h/2,z));s.box((w,h/2,1.1),s.mat(col,'planks',2.2),(x,y+h/2,z))
    if arch:s.cyl(w+1.3,.8,s.mat(DK),(x,y+h,z),rx=90);s.cyl(w,1.1,s.mat(col,'planks',2.2),(x,y+h,z),rx=90)
    s.ell(.8,s.mat(GOLD,spec=.6),(x+w*.55,y+h*.55,z+1.3))
def win(s,x,y,z,w=2.6,h=3.2,ry=0,sill=1):
    with s.push((x,y,z),ry=ry):
        s.box((w+1.1,h+1.1,.7),s.mat(DK));s.box((w,h,1.),s.mat(WIN,emis=.8));s.box((.5,h,1.3),s.mat(DK));s.box((w,.5,1.3),s.mat(DK))
        if sill:s.box((w+1.6,.7,1.7),s.mat(WD),(0,-h-1.2,.6))
def timber(s,W,h,D,y=0,col=DK,mid=1):
    T=s.mat(col)
    for x in(-W,W):
        for z in(-D,D):s.box((1.2,h/2,1.2),T,(x,y+h/2,z))
    for z in(-D,D):s.box((W+1,1,1),T,(0,y+h-.6,z))
    for x in(-W,W):s.box((1,1,D+1),T,(x,y+h-.6,0))
    if mid:
        for z in(D,):
            s.box((.9,h/2,.6),T,(W*.45,y+h/2,z+.3));
def chim(s,x,y,z,h,col=ST):
    s.box((2.8,h/2,2.8),s.mat(col,'brick',2.6),(x,y+h/2,z));s.box((3.5,.9,3.5),s.mat(col),(x,y+h,z));s.box((1.7,1,1.7),s.mat('#2a2430'),(x,y+h+.5,z))
def banner(s,x,y,z,c,h=9,ry=0):
    with s.push((x,y,z),ry=ry):s.box((2.8,h/2,.4),s.mat(c),(0,-h/2,0));s.cry(2.8,.1,3.4,s.mat(c),(0,-h,0),n=4);s.box((3.6,.6,.7),s.mat(GOLD,spec=.5));s.ell((1.3,1.3,.6),s.mat(GOLD,spec=.5),(0,-h*.5,.4))
def lantern(s,x,y,z):
    s.box((.5,.5,2),s.mat(DK),(x,y+2.6,z-1));s.box((1.4,1.8,1.4),s.mat('#ffd878',emis=.95),(x,y,z));s.fru(2,.4,1.4,s.mat('#3a3444'),(x,y+1.8,z))
def crate(s,x,z,r=3,y=0,ry=12):
    with s.push((x,y+r,z),ry=ry):s.box((r,r,r),s.mat('#a4743e','planks',2));T=s.mat(DK);[s.box((r+.3,.6,r+.3),T,(0,v,0)) for v in(-r+.5,r-.5)]
def barrel(s,x,z,y=0,r=2.8,c='#8d5a30'):
    s.ell((r*1.12,5.4,r*1.12),s.mat(c,'planks',1.8),(x,y+4,z));[s.tor(r*1.02,.5,s.mat('#6c7080',spec=.4),(x,y+v,z)) for v in(2,6)];s.cyl(r*.8,.5,s.mat('#b98a50'),(x,y+8.4,z))
def plinth(s,W,D,h=3,c=ST):s.box((W+1.6,h/2,D+1.6),s.mat(c,'cobble',3.4),(0,h/2,0),rd=.4)
def cottage(roofc='#b8483a',W=13,D=15,h=14,Hh=13,wall=PL,ch=1,flowers=1,pat='shingle'):
    s=Sc();plinth(s,W,D);w=s.mat(wall,'fur',5,.35);s.box((W,h/2,D),w,(0,3+h/2,0));timber(s,W,h,D,3)
    top=roof(s,W,Hh,D,3+h,roofc,wall=w,pat=pat)
    door(s,-3,D+.4,y=2.5,h=9);win(s,6.8,11,D+.5,2,2.6);win(s,0,3+h+5,D+.5,1.8,2.2);s.box((4.6,1.2,2.6),s.mat(ST,'cobble',3),(-3,1.2,D+3))
    for z in(-7,6):win(s,W+.5,10.5,z,2.6,3,ry=90);win(s,-W-.5,10.5,z,2.6,3,ry=-90)
    if ch:chim(s,W*.5,3+h+3,-D*.45,15)
    if flowers:
        for z in(-7,6):
            for sx in(1,-1):
                s.box((1.4,1.2,3.4),s.mat(WD),(sx*(W+2),6,z))
                for i in range(4):s.ell(1.3,s.mat(['#f2627a','#ffd35a','#ffffff','#f2627a'][i]),(sx*(W+2.2),7.8,z-2.6+i*1.8))
    lantern(s,3.2,12,D+2.4);return s
def inn():
    s=Sc();W,D=17,20;plinth(s,W,D,4);st=s.mat('#a49c94','cobble',4);s.box((W,8,D),st,(0,12,0));w=s.mat('#e6d5ac','fur',5,.35);s.box((W+1.6,7,D+1.6),w,(0,27,0));timber(s,W+1.6,14,D+1.6,20)
    roof(s,W+1.6,17,D+1.6,34,'#3f74b8',wall=w,o=3.4,od=3.4)
    door(s,0,D+.4,4.6,11,y=4);s.box((7,1.6,4),s.mat(ST,'cobble',3),(0,1.6,D+4));[win(s,x,27,D+2.1,2.8,3.6) for x in(-10,10)];win(s,0,40,D+2.1,2.6,3.2);[win(s,x,12,D+.5,2.6,3) for x in(-11,11)]
    for z in(-12,0,12):
        for sx in(1,-1):win(s,sx*(W+2.1),27,z,2.8,3.6,ry=90*sx);win(s,sx*(W+.5),12,z,2.6,3,ry=90*sx)
    chim(s,-9,42,-12,18);lantern(s,-7,15,D+2.6);lantern(s,7,15,D+2.6)
    s.box((.8,.8,5),s.mat(DK),(W-1,24,D+6));s.box((.5,3.4,3.8),s.mat('#c78b3e','planks',2),(W-1,19,D+7));s.cyl(2,1,s.mat(GOLD,spec=.6),(W-.2,19,D+7),rz=90)
    barrel(s,-13,D+5);barrel(s,-8.6,D+7);crate(s,14,D+5);return s
def smithy():
    s=Sc();W,D=15,16;plinth(s,W,D,3,'#77747f');st=s.mat('#8d8791','brick',4);s.box((W,8,D),st,(0,11,0));roof(s,W,12,D,19,'#55586e',wall=st)
    s.box((6,6,1),s.mat('#ff8a2a',emis=.95),(-5,9,D+.2));s.box((7.4,1.2,2),s.mat('#5b5560'),(-5,15.6,D+.6));s.box((7.4,1,2.4),s.mat('#5b5560'),(-5,3,D+1));door(s,8,D+.4,3.2,8.5,y=2.5)
    chim(s,-8,20,-6,22,'#77747f');s.fru(3,2.4,3,s.mat('#ff9a3a',emis=.9),(-8,42,-6))
    for z in(-7,6):win(s,W+.5,12,z,ry=90);win(s,-W-.5,12,z,ry=-90)
    # awning on two posts, anvil under it
    s.box((9.5,.8,7),s.mat('#b8483a','planks',3),(-4,19.5,D+8),rx=14)
    for x in(-13,5):s.box((.9,9,.9),s.mat(DK),(x,9,D+14))
    s.cyl(3,2.4,s.mat(WD,'planks',2),(-4,2.4,D+9));s.box((3.8,1.2,1.6),s.mat('#5d6478',spec=.7),(-4,7.2,D+9));s.box((1.6,1.4,1.2),s.mat('#5d6478'),(-4,5.4,D+9));return s
def chapel():
    s=Sc();W,D=12,19;plinth(s,W,D,4);st=s.mat('#cfd0da','brick',4.4);s.box((W,9,D),st,(0,13,0));roof(s,W,17,D,22,'#7a55b0',wall=st,trim='#e8d9a8',ridge=GOLD)
    with s.push((0,0,D+4)):
        s.box((7.4,21,7.4),st,(0,21,0));s.box((8.4,1.2,8.4),s.mat('#e8d9a8'),(0,42,0));s.box((6.2,5,6.2),st,(0,47,0))
        for a in(0,90,-90):
            with s.push(ry=a):s.box((2.8,3.4,1),s.mat('#2c2440'),(0,46.6,6));s.cyl(2.8,1,s.mat('#2c2440'),(0,50,6),rx=90);s.ell((1.9,2.3,1.6),s.mat(GOLD,spec=.8),(0,47.6,6))
        s.box((8.4,1,8.4),s.mat('#e8d9a8'),(0,52.4,0));s.fru(9.4,.3,20,s.mat('#7a55b0','shingle',3),(0,53,0),n=4,ry=0);s.ell(1.6,s.mat(GOLD,spec=.8),(0,73,0));s.box((.6,3.4,.6),s.mat(GOLD,spec=.8),(0,77,0));s.box((2.2,.6,.6),s.mat(GOLD,spec=.8),(0,78,0))
        door(s,0,7.8,4,10,'#8a5a34',y=4)
        s.cyl(4.6,1,s.mat('#e8d9a8'),(0,29,7.3),rx=90);s.cyl(3.6,1.3,s.mat('#6fd3ff',emis=.8),(0,29,7.3),rx=90);[s.box((.45,3.6,1.6),s.mat('#e8d9a8'),(0,29,7.3),rz=a) for a in(0,60,120)]
    for z in(-13,-4,5):
        for sx in(1,-1):
            win(s,sx*(W+.5),14,z,1.8,4.4,ry=90*sx,sill=0);s.box((1.4,9,1.8),s.mat('#b4b5c4','brick',4),(sx*(W+1),11,z+4.5))
    return s
def stall(c='#e8574a'):
    s=Sc();W,D=13,7
    for x in(-W,W):
        for z in(-D,D):s.box((1,10+(z<0)*2,1),s.mat(WD),(x,10,z))
    for i in range(7):s.box((W/6.2,.7,D+4),s.mat(c if i%2==0 else '#f6ead0'),(-W+i*W/3,22,1),rx=16)
    s.box((W-1,4,3),s.mat('#a4743e','planks',3),(0,4,D-1));s.box((W,.8,3.8),s.mat('#c99a5c'),(0,8.4,D-1))
    cs=['#e8453c','#f7b32b','#6fbf44','#9a5bd0']
    for i in range(4):
        s.box((2.6,1,2.6),s.mat(WD),(-9+i*6,9.6,D-1));[s.ell(1.4,s.mat(cs[i],spec=.4),(-10.2+i*6+(j%2)*2.2,11.4+(j>3)*1.6,D-2.2+(j//2%2)*2.2)) for j in range(5)]
    crate(s,-10,-3);barrel(s,9,-3);return s
# ---- homestead: every tier is a visibly bigger building
def hearth(t):
    s=Sc()
    if t==1:
        for i in range(9):a=i*40;s.ell((2.4,1.8,2.2),s.mat(ST,'fur',3,.6),(8*math.cos(math.radians(a)),1.4,8*math.sin(math.radians(a))))
        for a in(0,60,120):s.limb((6*math.cos(math.radians(a)),1,6*math.sin(math.radians(a))),(-6*math.cos(math.radians(a)),3,-6*math.sin(math.radians(a))),1.4,1.4,s.mat(WD,'planks',2))
        F=s.mat('#ff9a2a',emis=.9);s.cone(4,.6,13,F,(0,3,0));s.cone(2.6,.4,8,F,(3,3,1));s.cone(2.2,.3,7,F,(-3,3,1));s.cone(2,.3,8,s.mat('#ffe27a',emis=1),(0,3,3.4));return s
    W=12+t*2;D=14+t*2
    s=cottage(['','','#c9833a','#d1a02e'][t],W,D,14+t*3,14+t*2,'#dcc79a' if t==2 else '#efe6d0')
    if t==3:
        s.cyl(6,16,s.mat('#cfd0da','brick',4),(-W-1,16,-D+5));s.fru(8.2,.3,17,s.mat('#d1a02e','shingle',3),(-W-1,32,-D+5));s.ell(1.4,s.mat('#ff7a4a',emis=.9),(-W-1,50,-D+5));banner(s,9,23,D+1.6,'#d8433e')
    return s
def forge(t):
    s=Sc();W=9+t*2.4;D=9+t*2.4;h=9+t*2.5
    c=['','#8d8791','#7d7f92','#5f6079'][t];st=s.mat(c,'brick',4);plinth(s,W,D,3,'#77747f');s.box((W,h/2,D),st,(0,3+h/2,0));roof(s,W,8+t*1.6,D,3+h,['','#8a5a34','#4d5a78','#a8322e'][t],wall=st,pat='planks' if t==1 else 'shingle')
    s.box((4.4,4+t*.4,1),s.mat('#ff7a1e',emis=.95),(-2,6.4,D+.3));s.box((5.6,1,2),s.mat('#4a4654'),(-2,11.6+t*.4,D+.6))
    chim(s,-W*.45,3+h,-D*.3,12+t*4,'#77747f')
    if t>1:chim(s,W*.45,3+h,-D*.4,8+t*4,'#77747f')
    s.cyl(2.6,2,s.mat(WD,'planks',2),(W*.6,2,D+6));s.box((3.6,1.1,1.5),s.mat('#5d6478',spec=.7),(W*.6,6.2,D+6));s.box((1.4,1.3,1.1),s.mat('#5d6478'),(W*.6,4.6,D+6))
    if t==3:
        for sx in(1,-1):s.cone(1.6,.3,8,s.mat('#d9d2c4'),(sx*(W-1),h+3,D+2),rz=-sx*38,rx=20)
        s.cyl(3.6,.8,s.mat('#ffb03a',emis=.8),(0,h+7,D+1.5),rx=90)
    return s
def mill(t):
    s=Sc();r=8+t*1.5;h=16+t*7;W=s.mat(['','#a4743e','#d9c9a6','#e9e2d4'][t],'planks' if t==1 else 'brick',3.4,.8 if t==1 else .5);s.fru(r+2,r+1.6,3,s.mat(ST,'cobble',3.4),(0,0,0),n=8);s.fru(r,r*.74,h,W,(0,3,0),n=8)
    s.cyl(r*.8,1,s.mat(DK),(0,h+3,0));s.fru(r*.95,.4,9+t*2,s.mat(['','#7a4e2c','#b8483a','#3f74b8'][t],'shingle',3),(0,h+4,0),n=8)
    door(s,0,r*.96,2.8,7.5,y=2.5);win(s,0,h*.62,r*.86,1.8,2.2)
    with s.push((0,h*.92,r*.86+3)):
        s.cyl(1.7,3,s.mat(DK),rx=90);L=11+t*3
        for a in(20,110,200,290):
            with s.push(rz=a):s.box((.6,L/2,.5),s.mat(DK),(0,L/2,1));s.box((2.6,L/2-2,.3),s.mat('#f4ead2','logs',2.6,.7),(2.4,L/2+1.5,.8))
    [s.cyl(1.8,5,s.mat('#a4743e','planks',2),(r+3+(i%2)*3.4,2+(i//2)*3,4),rx=90) for i in range(1+t)];return s
def quarry(t):
    s=Sc();c=s.mat('#8f8c9a','cobble',5);s.ell((15,9+t*2,10),c,(0,2,-6),k=3);s.ell((9,7+t*2,8),c,(-9,2,-2),k=3);s.ell((8,6+t*3,8),c,(9,2,-3),k=3)
    s.box((5,5.5,3),s.mat('#1c1826'),(0,5,4.4));T=s.mat(WD,'planks',2);[s.box((1.3,6.4,1.3),T,(x,6,7)) for x in(-6,6)];s.box((8,1.4,1.5),T,(0,12.6,7))
    lantern(s,-6,9,9)
    [s.box((.5,.4,7),s.mat('#6c7080'),(x,.4,14)) for x in(-2.4,2.4)];s.box((3.6,2.4,4),s.mat('#5d6478'),(0,4,14));oc=['','#c9b7a0','#6fd3ff','#d678ff'][t]
    [s.cry(2,3,1,s.mat(oc,spec=.6,emis=0 if t==1 else .35),((i%3-1)*2,6.6,12+i%2*3),rz=i*23) for i in range(5)]
    for i in range(t*2+1):
        a=-60+i*120/(t*2+1);s.cry(1.8+t*.4,6+t*2,1,s.mat(oc,spec=.6,emis=0 if t==1 else .4),(14*math.sin(math.radians(a)),7+t,-3+i%2*3),rz=-a*.4)
    if t==3:s.limb((11,0,8),(11,26,8),1.4,1.1,T);s.limb((11,25,8),(1,29,12),1.1,.8,T);s.limb((1,29,12),(1,16,12),.4,.4,s.mat('#d8c08a'));s.box((2.4,2,2.4),s.mat('#5d6478'),(1,14,12))
    return s
def shrine(t):
    s=Sc();st=s.mat('#b9bccd','cobble',4,.5)
    for i in range(t+1):s.cyl(16-i*3.2,1.4,st,(0,1.4+i*2.6,0),rd=.5)
    y=2.8*(t+1);c=['','#5fe0c8','#6aa8ff','#c77bff'][t];n=3+t
    for i in range(n):
        a=math.radians(i*360/n+30);x,z=11.5*math.cos(a),11.5*math.sin(a);hh=11+t*4
        s.cyl(1.7,hh/2,s.mat('#d8dae6'),(x,2.6+hh/2,z));s.box((2.4,.8,2.4),s.mat('#e8d9a8'),(x,2.8+hh,z));s.cry(1.5,3,1.5,s.mat(c,emis=.7),(x,6+hh,z))
    s.cry(3.6+t*.5,9+t*2,6,s.mat(c,emis=.5,spec=.8),(0,y+9,0),n=6)
    if t>1:s.tor(7,.6,s.mat(GOLD,spec=.8),(0,y+10,0),rx=18,rz=14)
    if t>2:s.tor(9,.6,s.mat(GOLD,spec=.8),(0,y+10,0),rx=-22,rz=-18)
    return s
def tower(t):
    s=Sc();r=7+t;h=20+t*9;st=s.mat(['','#a4743e','#a8a9b8','#7e86a8'][t],'logs' if t==1 else 'brick',3.6,.8);s.fru(r+2.4,r+1.4,4,s.mat(ST,'cobble',3.4));s.fru(r,r*.86,h,st,(0,3,0),n=0);s.fru(r*.86,r*1.25,4,st,(0,h+2,0));s.cyl(r*1.25,1.6,s.mat(DK if t==1 else '#c4c6d4'),(0,h+7,0))
    for i in range(8):a=math.radians(i*45);s.box((1.7,2,1.7),st,(r*1.1*math.cos(a),h+10,r*1.1*math.sin(a)),ry=-i*45)
    door(s,0,r*1.02,2.8,8,y=2.5);[win(s,0,3+h*f,r*.96,1.3,2.4,sill=0) for f in((.62,) if t==1 else (.52,.82))]
    if t<3:s.cry(2.6+t*.5,8,4,s.mat('#ffcf4a',emis=.7),(0,h+15,0))
    else:
        [s.box((.8,6,.8),s.mat(DK),(x*6,h+14,z*6)) for x in(-1,1) for z in(-1,1)];s.fru(r*1.3,.3,16,s.mat('#a8322e','shingle',3),(0,h+19,0),n=8);s.cry(3,6,4,s.mat('#ffcf4a',emis=.8),(0,h+13,0))
    if t>1:banner(s,0,h*.98,r+.6,'#3f74b8' if t==2 else '#d8433e',8)
    return s
LIST={'cot1':(lambda:cottage(),38),'cot2':(lambda:cottage('#4f8a5a',14,13,13,14,'#e3d8bb'),-40),'cot3':(lambda:cottage('#c9903a',12,14,13,14,'#cdb793',pat='thatch'),-36),'inn':(inn,38),'smithy':(smithy,-38),'chapel':(chapel,40),'stall1':(lambda:stall(),24),'stall2':(lambda:stall('#3f8fd0'),-24)}
for nm,f in dict(hearth=hearth,forge=forge,mill=mill,quarry=quarry,shrine=shrine,tower=tower).items():
    for t in(1,2,3):LIST[f'{nm}{t}']=((lambda f=f,t=t:f(t)),dict(hearth=36,forge=-36,mill=24,quarry=0,shrine=0,tower=20)[nm])
def crop(im,ax,ay):
    a=im[...,3]>0;ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];y0,y1,x0,x1=ys[0],ys[-1]+1,xs[0],xs[-1]+1;return im[y0:y1,x0:x1],ax-x0,ay-y0
def bake(f,yaw,W=210,Hh=230,ax=105,ay=170,sc=1.4):
    s=f()
    # turn the finished model on the spot
    R=np.linalg.inv(xf((0,0,0),ry=yaw))
    for q in s.P:
        I=np.eye(4);I[:3]=np.array(q.inv[:]).reshape(3,4);I=I@R
        for i in range(12):q.inv[i]=I[i//4,i%4]
        q.bc[:]=(np.linalg.inv(R)@np.array([*q.bc[:],1]))[:3]
    return crop(s.img(W,Hh,ax,ay,sc),ax,ay)
if __name__=='__main__':
    ims=[bake(f,y)[0] for f,y in LIST.values()];sheet(ims[:8],4,'/tmp/b1.png',3,(98,148,72,255));sheet(ims[8:],6,'/tmp/b2.png',2,(98,148,72,255))
