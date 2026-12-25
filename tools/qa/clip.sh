# clip.sh NAME --cls=warrior --area=0 --lv=7 [--dun] [--secs=34]   films real play with sound to $OUT/clip_NAME.avi
. "$(dirname "$0")/env.sh"; cd "$GAME"; n=$1; shift
timeout ${TO:-300} xvfb-run -a -s "-screen 0 852x393x24" "$GODOT" --path . --resolution 852x393 --write-movie "$OUT/clip_$n.avi" --fixed-fps 30 -- --test=clip "$@" > "$OUT/clip_$n.log" 2>&1
grep -E "SCRIPT ERROR|SHADER" -A2 "$OUT/clip_$n.log" | sort | uniq -c | head -6; ffprobe -v error -show_entries format=duration,size -of csv=p=0 "$OUT/clip_$n.avi"
