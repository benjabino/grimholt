# after every edit: does each script still read? (10 seconds) Prints nothing but "ok" when all is well.
. "$(dirname "$0")/env.sh"; cd "$GAME"; bad=0
for f in data prog level net snd gc shard cloud store world ui main test/bot; do
  e=$(timeout 40 "$GODOT" --headless --path . --check-only -s $f.gd 2>&1 | grep -A1 "Parse Error" | grep -v "Identifier\|^--\|Could not parse global\|Could not resolve"); [ -n "$e" ] && { echo "$f.gd: $e" | head -4; bad=1; break; }
done; [ $bad = 0 ] && echo ok
