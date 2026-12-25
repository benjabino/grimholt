# shots.sh warrior 0 [--noui]   stills of town, fights, dungeon, boss and every menu to $OUT/shots/ (4 minutes)
. "$(dirname "$0")/env.sh"; cd "$GAME"; mkdir -p "$OUT/shots"
timeout ${TO:-280} xvfb-run -a -s "-screen 0 1704x786x24" "$GODOT" --path . --resolution 1704x786 -- --test=shots --cls=$1 --area=$2 $3 --out="$OUT/shots/$1_" > "$OUT/shots_$1.log" 2>&1; ls "$OUT/shots" | wc -l
