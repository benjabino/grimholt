"""Every bow shot: limbs, string and a hiss, nothing sliding. Run after sound.py and tight.py"""
import numpy as np,wave,glob,os
from scipy.signal import butter,sosfilt
R=np.random.RandomState(11);SR=44100
bp=lambda x,a,b,o=2:sosfilt(butter(o,[a,b],'band',fs=SR,output='sos'),x)
def bow(q,heavy=0):
    d=.30;n=int(SR*d);t=np.arange(n)/SR;y=np.zeros(n)
    # the limbs clap, the string slaps the bracer, the arrow leaves with a hiss. nothing slides
    for f,g in((R.uniform(88,124),1),(R.uniform(150,190),.55),(R.uniform(262,330),.30)):y+=g*np.sin(6.283*f*t+R.rand()*6)*np.exp(-t*R.uniform(30,44))
    y=y*.55*np.minimum(t/.002,1)
    p=int(SR/R.uniform(176,236));b=R.uniform(-1,1,p);s=np.zeros(n);s[:p]=b
    for i in range(p,n):s[i]=.978*.5*(s[i-p]+s[i-p-1])
    y+=bp(s,180,3600)*np.exp(-t*26)*.8
    w=R.standard_normal(n);y+=bp(w,1800,7200)*np.exp(-t*240)*1.1
    e=np.sin(np.pi*np.clip(t/d,0,1)**.42)**2;y+=bp(w,2600+300*R.rand(),9500,1)*e*np.exp(-t*9)*.34
    k=int(SR*R.uniform(.012,.020));y[k:]+=bp(R.standard_normal(n),900,5200)[:n-k]*np.exp(-t[:n-k]*170)*.6
    if heavy:y[:]+=.7*bp(w,240,900)*np.exp(-t*60)
    return y/np.abs(y).max()
for f in sorted(glob.glob(os.environ.get('OUT',os.path.dirname(os.path.abspath(__file__))+'/../snd')+'/bow*.wav')):
    w=wave.open(f);ch=w.getnchannels();x=np.frombuffer(w.readframes(-1),np.int16)/32768.;pk=np.abs(x).max();w.close()
    y=np.repeat((bow(0)*pk)[:,None],ch,1);o=wave.open(f,'wb');o.setnchannels(ch);o.setsampwidth(2);o.setframerate(SR);o.writeframes((np.clip(y,-1,1)*32767).astype(np.int16).tobytes());o.close();print(f,ch,round(pk,2))
