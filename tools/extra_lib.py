from gore import *
def spk(c,em,seed,n=6,H=34):
    def f(s):
        R=random.Random(seed);m=s.mat(c,'crack' if em<.1 else 'facet',5,.8,em,1 if em else .2)
        for i in range(n):a=i*6.28/n+R.random();r=R.uniform(0,9) if i else 0;h=H*(1 if i==0 else R.uniform(.4,.8));s.cry(3.6 if i==0 else R.uniform(2,3),h,3,m,(r*sin(a),0,r*cos(a)),rx=18*cos(a) if i else 0,rz=-18*sin(a) if i else 0,n=5)
    return f
def root(s):
    m=s.mat('#4a3a24','thatch',2,1.2);R=random.Random(4)
    for i in range(6):
        a=i*1.05;p=(9*sin(a),0,9*cos(a));q=(7*sin(a+.5),13,7*cos(a+.5));t=(1*sin(a),24+i%3*4,1*cos(a));s.limb(p,q,2.6,1.9,m);s.limb(q,t,1.9,.4,m);s.cone(.8,.1,4,m,q,rx=60*cos(a),rz=-60*sin(a))
def meteor(s):s.ell((11,10,11),s.mat('#ff6a1c','crack',7,1,.35),(0,0,0),k=2);[s.box((6,5,6),s.mat('#3a2a26','crack',6,1),(6*sin(i*2.1),5*cos(i*1.7),6*cos(i*2.6)),rd=2,ry=i*40,rz=i*33,k=1) for i in range(6)]
def raven(s,f):
    b=s.mat('#1c1a26','fur',2,1);u=[16,-4,-20,2][f];s.cone(2.4,1.2,9,b,(0,0,-4),rx=90);s.ell((2.2,2.2,2.6),b,(0,.8,6));s.cone(.8,.1,3.4,s.mat('#4a4238'),(0,.6,8),rx=95);[s.ell(.5,s.mat('#d060ff',emis=1),(x*1.3,1.5,7.4)) for x in(-1,1)]
    for x in(-1,1):s.limb((x*1.6,1,1),(x*9,1+u*.3,0),1.4,.9,b);[s.blade(1.8,11-i*1.4,.5,6,b,(x*(3+i*2.4),1+u*.11*i,0),rx=-94,rz=0,ry=-x*(6+i*8)) for i in range(4)]
    s.blade(2,8,.5,5,b,(0,0,-4),rx=-92)
