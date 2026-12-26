# critic_pack.sh [record|join|all]   makes the folder the critic scores from: $OUT/review   (about 25 minutes on two cores)
# record = play and photograph everything, join = only put the sheets together again from what is already recorded
. "$(dirname "$0")/env.sh"; Q="$GAME/tools/qa"; S="$OUT/pack"; R="$OUT/review"; mkdir -p "$S" "$R" /tmp/shots; cd "$GAME"
T(){ local n=$1 t=$2; shift 2; timeout $t xvfb-run -a -s "-screen 0 1704x786x24" "$GODOT" --path . --resolution 1704x786 -- --test=$n --out="$S/${n}_" "$@" > "$OUT/pack_$n.log" 2>&1; echo "$n $(date +%T)"; }
P(){ timeout 280 xvfb-run -a -s "-screen 0 1704x786x24" "$GODOT" --path . --resolution 1704x786 -- --test=shots --cls=$1 --area=$2 $3 --out="$S/$1_" > "$OUT/pack_$1.log" 2>&1; echo "$1 $(date +%T)"; }
C(){ bash "$Q/clip.sh" "$@" > /dev/null 2>&1; echo "clip $1 $(date +%T)"; }
if [ "${1:-all}" != join ]; then
(C n0 --cls=archer --area=0 --lv=5; C n4 --cls=warrior --area=0 --lv=7 --dun --secs=34; C n1 --cls=warrior --area=1 --lv=14; C n6 --cls=warrior --area=3 --lv=58 --deep=11 --ml=20 --secs=20; P warrior 0; P rogue 1 --noui; T dress 100; T wild 200) &
(C n2 --cls=rogue --area=2 --lv=22; C n5 --cls=archer --area=3 --lv=34 --dun --secs=34; C n3 --cls=sorcerer --area=3 --lv=31; P sorcerer 2 --noui; P archer 3 --noui; T work 60; T rune 150; T taste 70; T hall 60; T pages 60; T ash 100 --cls=warrior --br=1 --tw=1; C n7 --cls=archer --area=3 --lv=58 --deep=12 --ml=20 --secs=20) &
wait
rm -rf /tmp/shelf; T shelf 70 --cloud=/tmp/shelf; T lord 90; bash "$Q/deal.sh"; bash "$Q/party.sh"   # deal and party save to /tmp/shots
fi
python3 "$Q/loud.py" n0 n1 n2 n3 n4 n5 n6 n7 > "$R/loudness.txt"
for a in "n0 9 6 .2" "n1 9 6 .2" "n2 9 6 .2" "n3 9 6 .2" "n4 8 20 .667" "n5 8 20 .667" "n6 3 20 .667" "n7 3 20 .667"; do set -- $a
python3 "$Q/film.py" $1 $2 20 $3; python3 "$Q/soundpic.py" $1 $2 $4 12; cp "$OUT/film_$1.png" "$OUT/avs_$1.png" "$OUT/clip_$1.avi" "$R/"; done
python3 "$Q/critic_sheets.py" "$S" "$R" "$OUT"; sed "s#THE_FOLDER#$R#" "$Q/critic_brief.txt" > "$R/BRIEF.txt"; echo "give the critic: $R/BRIEF.txt"
