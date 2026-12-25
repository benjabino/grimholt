# allsound.sh   makes every sound and the music again, in the only order that works (about 3 minutes), then imports.
# Each run gives fresh takes of the same recipes. To look before replacing: OUT=/tmp/try bash allsound.sh
export WHERE="${OUT:-}"; . "$(dirname "$0")/qa/env.sh"; [ -n "$WHERE" ] && export OUT="$WHERE" || export OUT="$GAME/snd"; mkdir -p "$OUT"; cd "$GAME/tools"; set -e
python3 sound.py; python3 tight.py; python3 bow.py; python3 arms.py; python3 music.py; rm -f "$OUT"/m_boss.ogg
[ "$OUT" = "$GAME/snd" ] && "$GODOT" --headless --path "$GAME" --import >/dev/null 2>&1; echo done
