# two copies of the game play together on this machine
. "$(dirname "$0")/env.sh"; cd "$GAME"; G="$GODOT --headless --path . --"
timeout 70 $G --test=net --role=host --n=2 > "$OUT/n_h.log" 2>&1 & timeout 70 $G --test=net --role=guest --n=2 > "$OUT/n_g.log" 2>&1 & wait
echo "party: $(cat "$OUT"/n_?.log | grep -c NET) checks, $(cat "$OUT"/n_?.log | grep -c 'SCRIPT ERROR') errors"
timeout 75 $G --test=pq --role=host > "$OUT/pq_h.log" 2>&1 & timeout 75 $G --test=pq --role=guest --late=9 > "$OUT/pq_g.log" 2>&1 & wait
echo "party quests: $(cat "$OUT"/pq_?.log | grep -c 'SCRIPT ERROR') errors, logs in $OUT/pq_h.log and pq_g.log"
