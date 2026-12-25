"""python3 bake.py [part]  -> atlases + atlas json. Parts: h0 h1 mob boss env ui"""
import sys,json,os,subprocess
P=sys.argv[1] if len(sys.argv)>1 else None
O=os.path.dirname(os.path.abspath(__file__))+'/../art/'
PARTS=['boss0','boss1','h0','h1','mob0','mob1','mob2','mob3','env','ui','doll']
if P is None:
    run=[];todo=PARTS[:]
    while todo or run:
        while todo and len(run)<2:n=todo.pop(0);run.append((n,subprocess.Popen([sys.executable,__file__,n])))
        run[0][1].wait() if len(run)==2 and run[0][1].poll() is None and not todo else __import__('time').sleep(.3)
        run=[r for r in run if r[1].poll() is None]
    J={}
    for n in PARTS:J.update(json.load(open(f'/tmp/j_{n}.json')))
    json.dump(J,open(O+'atlas.json','w'),separators=(',',':'));print('done',len(J));sys.exit()
from gore import *
from bake0 import crop
import px as px_
def knob(n,v):px_.F.in_dll(px_.lib,n).value=v
if P[:3]=='mob' or P[:4]=='boss':knob('RIMK',1.6)
if P[0]=='h' or P[:3]=='mob' or P[:4]=='boss' or P=='doll':knob('CAV',.8);knob('CTR',.5)
if P in('env','ui','inv'):knob('CAV',.55);knob('CTR',.22)
import numpy as np
J={}
NP=[('elder',dict(w='staff',style='idle',robe=1,trim=1,cloth='#4a4238',cloth2='#2c2822',mantle=1,hair='#b8b0a0',beard=1,strap=0,wcol='#ffb050')),('smith',dict(w='axe',bare=1,bulk=1.25,cloth='#3a2c20',cloth2='#33291f',beard=1,hair='#5a2c18',tabard=1)),('gamb',dict(w=None,robe=1,trim=1,cloth='#46244c',cloth2='#241828',hat='hood',strap=0,orb='#c070ff')),('elder2',dict(w='sword',plate=1,armor='#5c5a58',cloth='#5a2a1a',cape='#3a2418',mantle=1,hair='#8a5a2c',beard=1,bulk=1.1)),('elder3',dict(w='staff',robe=1,cloth='#50606c',cloth2='#30383f',mantle=1,fur='#b0b4b8',hat='antler',hair='#d0d0cc',beard=1,strap=0,wcol='#90e0ff')),('elder4',dict(w='axe',plate=1,armor='#3a3436',cloth='#6a2a14',mantle=1,hat='horns',beard=1,hair='#a03c14',bulk=1.15,spk=1))]
class At:
    def __init__(s,W,f):s.W=W;s.L=[];s.f=f
    def add(s,n,im,ax,ay):s.L.append((n,)+crop(im,ax,ay))
    def save(s):
        x=y=1;rh=0;pos={}
        for n,i,ax,ay in sorted(s.L,key=lambda q:-q[1].shape[0]):
            h,w=i.shape[:2]
            if x+w+1>s.W:x=1;y+=rh+1;rh=0
            pos[n]=(x,y);x+=w+1;rh=max(rh,h)
        o=np.zeros((y+rh+1,s.W,4),np.uint8)
        for n,i,ax,ay in s.L:X,Y=pos[n];h,w=i.shape[:2];o[Y:Y+h,X:X+w]=i;J[n]=[s.f,X,Y,w,h,ax,ay]
        # one shared 256-colour palette per sheet, like the old hardware
        a=o[...,3]>0;px=o[a][:,:3];q=Image.fromarray(px.reshape(1,-1,3)).quantize(255,Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE);pal=np.array(q.getpalette()[:765]+[0]*(765-len(q.getpalette()[:765]))).reshape(-1,3).astype(np.uint8)
        ix=np.full(a.shape,255,np.uint8);ix[a]=np.array(q).reshape(-1);im=Image.fromarray(ix,'P');im.putpalette(np.concatenate([pal,[[0,0,0]]]).astype(np.uint8).tobytes());im.save(O+s.f+'.png',transparency=255);print(s.f,s.W,o.shape[0],len(s.L),flush=True)
AN8=[k*45 for k in range(8)]
CODE=dict(sword='s',axe='a',staff='t',wand='n',dagger='d',claw='c',bow='b',xbow='x')
if P[0]=='h':
    A=At(2048,P)
    for w in(('sword','axe','staff','wand') if P=='h0' else ('dagger','claw','bow','xbow')):
        f=lambda s,a,p,G=HERO[w]:human(s,G,a,p)
        for d in range(8):
            for an,n in(('idle',6),('walk',12),('atk',10))+((('btk',10),) if w not in('bow','xbow') else ()):
                for k in range(n):A.add(f'H{CODE[w]}_{an[0]}{d}_{k}',fr(f,AN8[d],an,k/n,112),56,85)
            for k in(0,1):A.add(f'H{CODE[w]}_s{d}_{k}',fr(f,AN8[d]+22.5*k,'spin',0,176),88,134)
            if w in('sword','staff','dagger','bow'):
                for k in range(8):A.add(f'H{CODE[w]}_d{d}_{k}',fr(f,AN8[d],'die',k/8,140),70,106)
elif P=='mob4': # what lives in the fire was born there
    from gore import MOBS3
    knob('CRK',.30);A=At(2048,P)
    for i,(n,f,W) in MOBS3.items():
        W=int(W*1.34)
        for d in range(8):
            for an,c in(('idle',6),('walk',10),('atk',10),('die',8)):
                for k in range(c):A.add(f'F{i}_{an[0]}{d}_{k}',fr(f,AN8[d],an,k/c,W),W//2,int(W*.76))
elif P=='mob5':
    from gore import rata
    A=At(2048,P)
    W=112
    for d in range(8):
        for an,c in(('idle',6),('walk',10),('atk',10),('die',8)):
            for k in range(c):A.add(f'M8_{an[0]}{d}_{k}',fr(rata,AN8[d],an,k/c,W),W//2,int(W*.76))
elif P[:3]=='mob':
    A=At(2048,P)
    Vv=int(P[3])>1
    for i,(n,f,W) in enumerate(MOBS2 if Vv else MOBS):
        if i//4!=int(P[3])%2:continue
        W=int(W*1.34)
        for d in range(8):
            for an,c in(('idle',6),('walk',10),('atk',10),('die',8)):
                for k in range(c):A.add(f'{"V" if Vv else "M"}{i}_{an[0]}{d}_{k}',fr(f,AN8[d],an,k/c,W),W//2,int(W*.76))
elif P[:4]=='boss':
    A=At(4096,P)
    for i,(n,f) in enumerate(BOSS):
        if (i>1)!=(P=='boss1'):continue
        knob('CRK',.30 if i==4 else .17)
        for d in range(8):
            for an,c in(('idle',6),('walk',10),('atk',12)):
                for k in range(c):A.add(f'B{i}_{an[0]}{d}_{k}',fr(f,AN8[d],an,k/c,384 if i==4 else 320 if i==0 else 250,1.0),192 if i==4 else 160 if i==0 else 125,292 if i==4 else 243 if i==0 else 190)
            if d in(1,7):
                for k in range(8):A.add(f'B{i}_d{d}_{k}',fr(f,AN8[d],'die',k/8,400 if i in(0,4) else 320,1.0),200 if i in(0,4) else 160,304 if i in(0,4) else 243)
elif P=='env':
    import env
    A=At(2048,P)
    for n,f in env.PROPS.items():
        big=n in('barrow','cavern','longhouse');sc={'gallows':1.12,'roost':1.25,'prow':1.2,'idol':1.1,'dead1':1.35,'dead2':1.35,'dead3':1.35,'dead4':1.42,'dead5':1.3,'trunk1':1.15,'trunk2':1.05,'strunk':1.15,'ctrunk':1.1,'stump1':1.15,'bram1':1.45,'bram2':1.4,'bram3':1.35,'bram4':1.4,'fern1':1.4,'fern2':1.35,'fern3':1.3,'char1':1.3,'char2':1.3}.get(n,1.15 if n[:3] in('aut','moo') else 1)
        W=300;A.add(n,env.bk(f,env.YA.get(n,0),W,300,230,sc),W//2,230)
    for n,y in(('palx',-45),('paly',45)):A.add(n,env.bk(env.PROPS['pal1'],y,300,300,230),150,230)
    for st in(0,1,2):
        for v in range(9 if st==0 else 5 if st==1 else 3):A.add(f'W{st}_{v}',env.bk(env.wall(st,v),grad=20),100,180)
        for v in range(3):A.add(f'L{st}_{v}',env.bk(env.wall(st,v,1),grad=8),100,180)
    for n,G in NP:
        G=dict(G);G.pop('style',None)
        for k in range(4):A.add(f'N{n}_{k}',fr(lambda s,a,p:human(s,G,a,p),24 if n!='gamb' else -24,'idle',k/4,112),56,85)
    import items
    A.add('goldpile',items.fr_(items.goldpile,30,.8,30),15,15)
elif P=='inv':
    import items
    A=At(2048,P);items.MODE='inv';DW=dict(sword=(1,3),axe=(2,3),staff=(1,4),wand=(1,2),dagger=(1,2),claw=(2,2),bow=(2,3),xbow=(2,3));DA=dict(helm=(2,2),armor=(2,3),gloves=(2,2),boots=(2,2),ring=(1,1),amulet=(1,1))
    for w,c in CODE.items():
        for t in range(1,6):
            for v in range(4):A.add(f"V{c}{t}{['','b','c','d'][v]}",items.fit(items.wp(w,t,v),*DW[w]),0,0)
    for k in DA:
        for t in range(1,6):
            for v in range(4):A.add(f"V{k}{t}{['','b','c','d'][v]}",items.fit(items.ar(k,t,v),*DA[k]),0,0)
    for i,f in enumerate(items.relics.RELICS):
        class Q: # relics hand back a finished scene
            pass
        def g(s,f=f):
            o=f();s.P=o.P;s.M=o.M
        A.add(f'VR{i}',items.fit(g,2,2,18),0,0)
elif P=='x':pass
elif P=='doll':
    A=At(2048,P)
    for w,c in CODE.items():
        for k in range(4):A.add(f'D{c}_{k}',fr(lambda s,a,p,G=HERO[w]:human(s,G,a,p),18,'idle',k/4,240,2.55,200),120,200)
    for n,G in NP:G=dict(G);G.pop('style',None);A.add(f'Q{n}',fr(lambda s,a,p:human(s,G,a,p),18,'idle',.1,240,2.3,200),120,200)
elif P=='ui':
    import items
    A=At(2048,P)
    for md,pre,o in(('bag','I',23),('ground','g',17)):
        items.MODE=md
        for w,c in CODE.items():
            for t in range(1,6):
                for v in range(4):A.add(f"{pre}{c}{t}{['','b','c','d'][v]}",items.wp(w,t,v),o,o)
        for i,k in enumerate(('helm','armor','gloves','boots','ring','amulet')):
            for t in range(1,6):
                for v in range(4):A.add(f"{pre}{k}{t}{['','b','c','d'][v]}",items.ar(k,t,v),o,o)
        items.MODE='bag'
    for n,f in items.IC.items():A.add('i_'+n,items.fr_(f,61),30,30)
    for i,f in enumerate(items.relics.RELICS):
        A.add(f'R{i}',items.grade(f().img(46,46,23,23,.96,2,math.radians(18)),sat=.62,gam=1.35,gain=1.10),23,23);A.add(f'gR{i}',items.grade(f().img(34,34,17,17,.72,2,math.radians(30)),sat=.62,gam=1.3,gain=1.15),17,17)
    for i,f in enumerate(items.CUR):(A.add(f'C{i}',items.fr_(f,44,1.15),22,22),A.add(f'gC{i}',items.fr_(f,26,.70),13,13))
if P!='x':A.save();json.dump(J,open(f'/tmp/j_{P}.json','w'))
