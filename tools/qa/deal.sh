# two friends trade, call one off, and one blocks the other
. "$(dirname "$0")/env.sh"; cd "$GAME"; mkdir -p /tmp/shots
timeout 75 xvfb-run -a -s "-screen 0 1704x786x24" "$GODOT" --path . --resolution 1704x786 -- --test=deal --role=host > "$OUT/deal_h.log" 2>&1 &
timeout 75 "$GODOT" --headless --path . -- --test=deal --role=guest --late=${LATE:-6} > "$OUT/deal_g.log" 2>&1 & wait
grep -hE "DEAL|SCRIPT ERROR|res://" "$OUT"/deal_?.log | cut -c1-220
