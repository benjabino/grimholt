# run.sh --test=NAME [--cls=warrior --area=0 --lv=12 ...]   plays one robot test on a pretend screen; TO=seconds to wait
. "$(dirname "$0")/env.sh"; cd "$GAME"; mkdir -p /tmp/shots
timeout ${TO:-110} xvfb-run -a -s "-screen 0 1704x786x24" "$GODOT" --path . --resolution 1704x786 -- "$@" > "$OUT/run.log" 2>&1
grep -aE "SCRIPT ERROR|SHADER ERROR|res://.*:[0-9]+\)|PERF|END|Invalid| OK| BAD" "$OUT/run.log" | sort | uniq -c | sort -rn | head -20
