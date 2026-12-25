"""loud.py NAME...: loudness and low, middle, high balance of a clip"""
import sys,os,wave,subprocess,numpy as np
OUT=os.environ.get('OUT','/tmp/grimholt')
for n in sys.argv[1:]:
    subprocess.call(['ffmpeg','-v','error','-y','-i',f'{OUT}/clip_{n}.avi','-vn',f'{OUT}/clip_{n}.wav'])
    w=wave.open(f'{OUT}/clip_{n}.wav');sr=w.getframerate();x=np.frombuffer(w.readframes(w.getnframes()),np.int16).reshape(-1,w.getnchannels()).mean(1)/32768.
    x=x[int(sr*1):];k=int(sr*.03);r=20*np.log10(np.sqrt((x[:len(x)//k*k].reshape(-1,k)**2).mean(1))+1e-6);print(n,'30ms level p10 %.1f p50 %.1f p90 %.1f p97 %.1f  peak %.1f'%(*np.percentile(r,[10,50,90,97]),20*np.log10(np.abs(x).max())))
    F=np.abs(np.fft.rfft(x))**2;f=np.fft.rfftfreq(len(x),1/sr);T=F.sum();print('  bands',' '.join('%d-%d:%.0f%%'%(a,b,100*F[(f>=a)&(f<b)].sum()/T) for a,b in((20,120),(120,300),(300,800),(800,2500),(2500,8000),(8000,20000))))
    print(' ',subprocess.run(f"ffmpeg -hide_banner -nostats -i {OUT}/clip_{n}.wav -af ebur128 -f null - 2>&1 | grep -E '^ +I:' | tail -1",shell=True,capture_output=True,text=True).stdout.strip())
