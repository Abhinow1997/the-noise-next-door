#!/usr/bin/env bash
# Lane B alone (run, then continue), into an existing take folder: the retake of 20 Dec 2026, 21:25, after the first
# run take lost its roll (he was caught in the lane; the route now starts at once).   capture-lane-b.sh <set-name>
set -uo pipefail
SET="$1"
GAMEDEV="/c/Users/Dotbix/Work/Gamedev"
REEL="$GAMEDEV/the-noise-next-door/youtube/claude-liam-the-noise-next-door-walkthrough"
OUT="$GAMEDEV/film-takes/$SET"
export FILM_WT="${FILM_WT:-$GAMEDEV/tnnd-film}"
take() {
  local HOMEDIR="$1" ROUTE="$2" FRAMES="$3"
  echo "== $ROUTE ($FRAMES frames) in $(basename "$HOMEDIR") $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
  FILM_HOME="C:/Users/Dotbix/Work/Gamedev/$(basename "$HOMEDIR")" \
    bash "$REEL/capture/film-lane-run.sh" "$ROUTE" movie "$FRAMES" "$OUT/$ROUTE.avi" > "$OUT/$ROUTE-run.log" 2>&1
  local newest; newest=$(ls -t "$REEL"/capture/logs/${ROUTE}-movie-*.jsonl | head -1)
  cp "$newest" "$OUT/$ROUTE-inputs.jsonl"
  echo "-- $ROUTE ended $(date +%H:%M:%S): $(tail -1 "$OUT/$ROUTE-inputs.jsonl")" | tee -a "$OUT/capture.log"
  ffmpeg -v error -y -i "$OUT/$ROUTE.avi" -c:v h264_nvenc -preset p5 -rc vbr -cq 16 -b:v 0 -pix_fmt yuv420p \
    -c:a aac -b:a 192k "$OUT/$ROUTE.mp4" >> "$OUT/$ROUTE-run.log" 2>&1
  { echo "-- user folder after $ROUTE:"; ls -la "$HOMEDIR/Godot/app_userdata/The Noise Next Door/" 2>&1; } >> "$OUT/capture.log"
}
rm -rf "$GAMEDEV/film-home-b"; mkdir -p "$GAMEDEV/film-home-b"
rm -f "$OUT/run.avi" "$OUT/run.mp4"
take "$GAMEDEV/film-home-b" run 1500
{ echo "-- the save the run take wrote:"; cat "$GAMEDEV/film-home-b/Godot/app_userdata/The Noise Next Door/save.cfg" 2>&1; } >> "$OUT/capture.log"
take "$GAMEDEV/film-home-b" continue 1050
echo "== lane B done $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
