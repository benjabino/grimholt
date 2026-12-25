# the full set before anything ships (about 8 minutes). Every line should say OK and no line SCRIPT ERROR.
. "$(dirname "$0")/env.sh"; cd "$GAME"; : > "$OUT/check.txt"
for t in "ci" "hands --safe=59" "portal" "loot" "reach" "happ" "rune"; do
  TO=150 bash tools/qa/run.sh --test=$t >/dev/null 2>&1
  grep -E "SCRIPT ERROR|CI OK|HANDS (OK|BAD)|PORTAL (OK|BAD|FAIL)|LOOT (OK|BAD)|REACH total|HAPP (OK|BAD|END)|RUNE (OK|BAD)|GODS|BAD" "$OUT/run.log" | sort | uniq -c | tee -a "$OUT/check.txt"
done
bash tools/qa/party.sh | tee -a "$OUT/check.txt"; echo finished | tee -a "$OUT/check.txt"
