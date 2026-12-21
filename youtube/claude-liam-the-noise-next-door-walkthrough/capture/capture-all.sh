#!/usr/bin/env bash
# All five takes of the walkthrough, one at a time, from the capture checkout's current commit, into ../film-takes/<set>/.
#   capture-all.sh <set-name>
# The user folder (../film-home) is emptied first, so the launch take starts with no save; the run take writes the save
# as Level 1's card shows; the continue take is a fresh process that reads it. Each AVI is then encoded to an H.264 MP4
# beside it (NVENC, constant quality 16, the game's audio as AAC) and both are hashed.
set -uo pipefail
SET="$1"
GAMEDEV="/c/Users/Dotbix/Work/Gamedev"
REEL="$GAMEDEV/the-noise-next-door/youtube/claude-liam-the-noise-next-door-walkthrough"
OUT="$GAMEDEV/film-takes/$SET"
mkdir -p "$OUT"
cp "$REEL/capture/override.cfg" "$GAMEDEV/tnnd-film/override.cfg"
rm -rf "$GAMEDEV/film-home/Godot"
git -C "$GAMEDEV/tnnd-film" rev-parse HEAD > "$OUT/commit.txt"
for spec in "launch 1150" "camp 720" "run 2700" "continue 1050" "home 1150"; do
  set -- $spec
  ROUTE="$1"; FRAMES="$2"
  echo "== $ROUTE ($FRAMES frames) $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
  bash "$REEL/capture/film-run.sh" "$ROUTE" movie "$FRAMES" "$OUT/$ROUTE.avi" >> "$OUT/capture.log" 2>&1
  newest=$(ls -t "$REEL"/capture/logs/${ROUTE}-movie-*.jsonl | head -1)
  cp "$newest" "$OUT/$ROUTE-inputs.jsonl"
  tail -1 "$OUT/$ROUTE-inputs.jsonl" | tee -a "$OUT/capture.log"
  ffmpeg -v error -y -i "$OUT/$ROUTE.avi" -c:v h264_nvenc -preset p5 -rc vbr -cq 16 -b:v 0 -pix_fmt yuv420p \
    -c:a aac -b:a 192k "$OUT/$ROUTE.mp4" >> "$OUT/capture.log" 2>&1
  ls -la "$GAMEDEV/film-home/Godot/app_userdata/The Noise Next Door/" >> "$OUT/capture.log" 2>&1
done
( cd "$OUT" && sha256sum *.avi *.mp4 *-inputs.jsonl > SHA256SUMS.txt )
echo "== done $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
