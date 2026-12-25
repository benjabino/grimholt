# one time, on a fresh Linux machine: Godot 4.7, a pretend screen, ffmpeg and the Python bits, then the first import
. "$(dirname "$0")/env.sh"; set -e
command -v xvfb-run >/dev/null && command -v ffmpeg >/dev/null && command -v gcc >/dev/null || { apt-get update -qq; apt-get install -y -qq xvfb ffmpeg gcc unzip libgl1 libxcursor1 libxinerama1 libxrandr2 libxi6 >/dev/null; }
python3 -c "import numpy,scipy,PIL,fontTools" 2>/dev/null || pip install -q --break-system-packages numpy scipy pillow fonttools brotli
if ! command -v "$GODOT" >/dev/null; then
  mkdir -p "$HOME/gd"; cd "$HOME/gd"; curl -sSLo g.zip https://github.com/godotengine/godot/releases/download/4.7-stable/Godot_v4.7-stable_linux.x86_64.zip; unzip -qo g.zip; mv Godot_v4.7-stable_linux.x86_64 godot
  echo "Now run: export GODOT=$HOME/gd/godot"; GODOT="$HOME/gd/godot"
fi
"$GODOT" --headless --path "$GAME" --import >"$OUT/import.log" 2>&1 || true; "$GODOT" --version; echo ready
