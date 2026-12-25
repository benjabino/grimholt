"""merge.py PART...: put freshly baked sheets into art/atlas.json"""
import json,sys,os
O=os.path.dirname(os.path.abspath(__file__))+'/../art/atlas.json';J=json.load(open(O))
J={k:v for k,v in J.items() if v[0] not in('h0','h1')}
for n in sys.argv[1:]:
    p=f'/tmp/j_{n}.json'
    if not os.path.exists(p):print('missing',n);continue
    K=json.load(open(p));fs={v[0] for v in K.values()};J={k:v for k,v in J.items() if v[0] not in fs};J.update(K)
json.dump(J,open(O,'w'),separators=(',',':'));print(len(J))
