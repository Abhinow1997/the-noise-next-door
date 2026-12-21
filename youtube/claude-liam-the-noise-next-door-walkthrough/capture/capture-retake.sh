#!/usr/bin/env bash
# One take again, into the same set as the others, under its own name, in its own user folder (emptied first).
#   capture-retake.sh <set-name> <route> <frames> <name>      e.g. final-d54d16a camp 760 camp2
set -uo pipefail
SET="$1"; ROUTE="$2"; FRAMES="$3"; NAME="$4"
GAMEDEV="/c/Users/Dotbix/Work/Gamedev"
REEL="$GAMEDEV/the-noise-next-door/youtube/claude-liam-the-noise-next-door-walkthrough"
OUT="$GAMEDEV/film-takes/$SET"
WT="${FILM_WT:-$GAMEDEV/tnnd-film}"; export FILM_WT="$WT"
HOMEDIR="$GAMEDEV/film-home-c"; rm -rf "$HOMEDIR"; mkdir -p "$HOMEDIR" "$OUT"
cp "$REEL/capture/override.cfg" "$WT/override.cfg"
echo "== $NAME: $ROUTE ($FRAMES frames) in film-home-c $(date +%H:%M:%S), $(git -C "$WT" rev-parse --short HEAD)" | tee -a "$OUT/capture.log"
FILM_HOME="C:/Users/Dotbix/Work/Gamedev/film-home-c" \
  bash "$REEL/capture/film-lane-run.sh" "$ROUTE" movie "$FRAMES" "$OUT/$NAME.avi" > "$OUT/$NAME-run.log" 2>&1
newest=$(ls -t "$REEL"/capture/logs/${ROUTE}-movie-*.jsonl | head -1)
cp "$newest" "$OUT/$NAME-inputs.jsonl"
echo "-- $NAME ended $(date +%H:%M:%S): $(tail -1 "$OUT/$NAME-inputs.jsonl")" | tee -a "$OUT/capture.log"
ffmpeg -v error -y -i "$OUT/$NAME.avi" -c:v h264_nvenc -preset p5 -rc vbr -cq 16 -b:v 0 -pix_fmt yuv420p \
  -c:a aac -b:a 192k "$OUT/$NAME.mp4" >> "$OUT/$NAME-run.log" 2>&1
{ echo "-- user folder after $NAME:"; ls -la "$HOMEDIR/Godot/app_userdata/The Noise Next Door/" 2>&1; } >> "$OUT/capture.log"
echo "== $NAME done $(date +%H:%M:%S)"
