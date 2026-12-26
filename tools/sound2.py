"""Two sounds for the ash: a thread pulled tight (weave) and green wood growing (grow)."""
import ast,os
H=os.path.dirname(os.path.abspath(__file__));src=open(H+'/sound.py').read();t=ast.parse(src);keep=[]
for n in t.body:
    if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef,ast.ClassDef)):keep.append(n)
    elif isinstance(n,ast.Assign) and n.lineno<100 and 'sys.argv' not in ast.unparse(n) and 'out(' not in ast.unparse(n):keep.append(n)
exec(compile(ast.Module(keep,[]),'s','exec'))
R=np.random.RandomState(5)
def creak(d,f0,f1,n):
    x=np.zeros(int(d*SR));t=0.02
    for i in range(n):
        k=i/n;f=f0+(f1-f0)*k;y=bp(N(.05),f*.8,f*1.3)*E(.05,.0006,90)*(0.4+.6*R.rand());o=int(t*SR);x[o:o+len(y)]+=y[:len(x)-o];t+=(d-.12)/n*(.6+.8*R.rand())*(1.25-.5*k)
        if t>d-.06:break
    return x.view(Au)
out('weave',room(mix((pluck(62,.5,.75)*.8,0),(pluck(69,.7,.7)*.9,.055),(whoosh(.16,900,3800)*.35,0)),.5,.22))
out('grow',room(mix((creak(.7,240,900,26)*1.2,0),(sat(tn(.3,90,46,9)*E(.3,.002,10),2)*.8,.0),(pluck(50,1.1,.6)*.55,.30),(pluck(57,1.1,.6)*.55,.40),(pluck(62,1.4,.6)*.6,.50),(bp(N(.6),2600,6400)*E(.6,.12,7)*.10,.25)),.9,.3))
