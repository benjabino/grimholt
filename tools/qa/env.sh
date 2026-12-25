# shared by every script here: where the game is, where Godot is, where pictures and logs go
export GAME="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export GODOT="${GODOT:-$( [ -x "$HOME/gd/godot" ] && echo "$HOME/gd/godot" || [ -x /home/claude/gd/godot ] && echo /home/claude/gd/godot || echo godot )}"
case "$(basename "$0")" in setup.sh) ;; *) command -v "$GODOT" >/dev/null || { echo "Godot not found. Run tools/qa/setup.sh, then: export GODOT=/path/to/godot"; exit 1; } ;; esac
export OUT="${OUT:-/tmp/grimholt}"; mkdir -p "$OUT"
