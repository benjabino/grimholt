# play.sh warrior [minutes]   a robot plays the whole story, no screen; prints levels, deaths, bosses and drops
. "$(dirname "$0")/env.sh"; cd "$GAME"; "$GODOT" --headless --path . -- --test=play --min=${2:-120} --cls=$1 2>&1 | tee "$OUT/play_$1.txt" | grep -v "^Godot"
