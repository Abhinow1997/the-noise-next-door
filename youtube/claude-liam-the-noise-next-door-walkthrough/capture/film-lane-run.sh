#!/usr/bin/env bash
# One capture run of the film's driver in the capture checkout (../tnnd-film), never this repo.
#   film-run.sh <route> headless [quit_after_frames]          dry run: no window, nothing drawn, the log only
#   film-run.sh <route> movie <quit_after_frames> <out.avi>   windowed Movie Maker run at --fixed-fps 30
# User data goes to $FILM_HOME (default ../film-home; APPDATA and HOME), so the player's real save and settings are never touched.
set -euo pipefail
ROUTE="$1"; MODE="$2"; QUIT="${3:-5400}"; OUT="${4:-}"
GAMEDEV="/c/Users/Dotbix/Work/Gamedev"
GODOT="$GAMEDEV/Godot/Godot_v4.7.2-stable_win64_console.exe"
WT="${FILM_WT:-$GAMEDEV/tnnd-film}"
REEL="$GAMEDEV/the-noise-next-door/youtube/claude-liam-the-noise-next-door-walkthrough"
mkdir -p "$WT/capture" "$REEL/capture/logs"
cp "$REEL/capture/drive.gd" "$WT/capture/drive.gd"
STAMP="$(date +%H%M%S)-$$"
LOG="$REEL/capture/logs/${ROUTE}-${MODE}-${STAMP}.jsonl"
FILM_HOME="${FILM_HOME:-C:/Users/Dotbix/Work/Gamedev/film-home}"
export APPDATA="$FILM_HOME" HOME="$FILM_HOME"
export FILM_ROUTE="$ROUTE" FILM_LOG="$(cygpath -m "$LOG")" FILM_FPS=30
cd "$WT"
if [ "$MODE" = "headless" ]; then
  "$GODOT" --headless --fixed-fps 30 --quit-after "$QUIT" --path . --script res://capture/drive.gd \
    > "$REEL/capture/logs/${ROUTE}-${MODE}-${STAMP}.out" 2>&1 || echo "exit $?"
else
  "$GODOT" --fixed-fps 30 --quit-after "$QUIT" --path . --write-movie "$(cygpath -m "$OUT")" \
    --script res://capture/drive.gd > "$REEL/capture/logs/${ROUTE}-${MODE}-${STAMP}.out" 2>&1 || echo "exit $?"
fi
echo "log: $LOG"
grep -c '"event":"key"' "$LOG" | sed 's/^/keys logged: /' || true
tail -2 "$LOG"
