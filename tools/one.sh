# one.sh PART...   redraw some picture sheets, put them in the atlas, import. Parts: h0 h1 mob0-3 boss0 boss1 gboss env ui doll inv
# (a sheet with a brand new name must also be added to the list in world.gd, func _ready, or it stays invisible)
. "$(dirname "$0")/qa/env.sh"; cd "$GAME/tools"
for p in "$@"; do python3 bake.py $p & done; wait
python3 merge.py "$@" && "$GODOT" --headless --path "$GAME" --import >/dev/null 2>&1; echo done
