"""film.py NAME start_second frames step [width height columns]: a strip of frames round the hero. step 1 = every frame at 30 a second"""
import sys,subprocess,glob,os
OUT=os.environ.get('OUT','/tmp/grimholt')
from PIL import Image,ImageDraw
n,t0,N,st=sys.argv[1],float(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]);cw,ch=(int(sys.argv[5]),int(sys.argv[6])) if len(sys.argv)>6 else (420,320);cols=int(sys.argv[7]) if len(sys.argv)>7 else 5
for f in glob.glob('/tmp/_g*.png'):os.remove(f)
subprocess.call(['ffmpeg','-v','error','-y','-ss',str(t0),'-i',f'{OUT}/clip_{n}.avi','-vf',f"select=not(mod(n\\,{st})),crop={cw}:{ch}:(iw-{cw})/2:(ih-{ch})/2-10",'-vsync','0','-frames:v',str(N),'/tmp/_g%03d.png'])
F=sorted(glob.glob('/tmp/_g*.png'));s=Image.new('RGB',(cols*cw,(len(F)+cols-1)//cols*ch))
for i,f in enumerate(F):
    im=Image.open(f).convert('RGB');ImageDraw.Draw(im).text((3,3),f'{t0+i*st/30:.2f}',fill=(255,255,0));s.paste(im,(i%cols*cw,i//cols*ch))
s.save(f'{OUT}/film_{n}.png')
