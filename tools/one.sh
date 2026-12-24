cd /home/claude/game/tools; for p in "$@"; do python3 bake.py $p & done; wait
python3 - "$@" <<'P'
import json,sys;O='../art/';J=json.load(open(O+'atlas.json'))
for n in sys.argv[1:]:J.update(json.load(open(f'/tmp/j_{n}.json')))
json.dump(J,open(O+'atlas.json','w'),separators=(',',':'))
P
python3 extra.py; python3 icons.py
