"""Two sounds for the web: a thread pulled tight (weave) and a socket in the stone taking its piece (grow)."""
import ast,os
H=os.path.dirname(os.path.abspath(__file__));src=open(H+'/sound.py').read();t=ast.parse(src);keep=[]
for n in t.body:
    if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef,ast.ClassDef)):keep.append(n)
    elif isinstance(n,ast.Assign) and n.lineno<100 and 'sys.argv' not in ast.unparse(n) and 'out(' not in ast.unparse(n):keep.append(n)
exec(compile(ast.Module(keep,[]),'s','exec'))
R=np.random.RandomState(5)
out('weave',room(mix((pluck(62,.5,.75)*.8,0),(pluck(69,.7,.7)*.9,.055),(whoosh(.16,900,3800)*.35,0)),.5,.22))
def chip(d,f,k):return bp(N(d),f*.7,f*1.5)*E(d,.0004,k)
out('grow',room(mix((sat(tn(.35,120,58,9)*E(.35,.001,11),2)*1.0,0),(chip(.09,2100,60)*1.1,0),(chip(.07,3400,80)*.6,.035),(chip(.06,1500,70)*.5,.075),(metal(1.1,(392,588,881,1176),5)*.55,.05),(bp(N(.35),1800,5200)*E(.35,.09,9)*.10,.05)),.9,.3))
