#!/usr/bin/env bash
# The five takes in two lanes side by side (a Movie Maker run at 4K uses under half a core and 60 % of the GPU, so two
# at once finish sooner), from the capture checkout's current commit, into ../film-takes/<set>/.
#   capture-lanes.sh <set-name>
# Each lane has its own user folder, emptied first: lane A (launch, camp, home) in ../film-home-a, so the launch take
# starts with no save; lane B (run, then continue) in ../film-home-b: the run take writes the save as Level 1's card
# shows, and the continue take is a fresh process that reads it. Each AVI is encoded to an H.264 MP4 beside it (NVENC,
# constant quality 16, the game's audio as AAC); all are hashed at the end.
set -uo pipefail
SET="$1"
GAMEDEV="/c/Users/Dotbix/Work/Gamedev"
REEL="$GAMEDEV/the-noise-next-door/youtube/claude-liam-the-noise-next-door-walkthrough"
OUT="$GAMEDEV/film-takes/$SET"
WT="${FILM_WT:-$GAMEDEV/tnnd-film}"; export FILM_WT="$WT"
mkdir -p "$OUT"
cp "$REEL/capture/override.cfg" "$WT/override.cfg"
git -C "$WT" rev-parse HEAD > "$OUT/commit.txt"
git -C "$WT" status --porcelain >> "$OUT/commit.txt"

take() {  # take <home> <route> <frames>
  local HOMEDIR="$1" ROUTE="$2" FRAMES="$3"
  echo "== $ROUTE ($FRAMES frames) in $(basename "$HOMEDIR") $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
  FILM_HOME="C:/Users/Dotbix/Work/Gamedev/$(basename "$HOMEDIR")" \
    bash "$REEL/capture/film-lane-run.sh" "$ROUTE" movie "$FRAMES" "$OUT/$ROUTE.avi" > "$OUT/$ROUTE-run.log" 2>&1
  local newest
  newest=$(ls -t "$REEL"/capture/logs/${ROUTE}-movie-*.jsonl | head -1)
  cp "$newest" "$OUT/$ROUTE-inputs.jsonl"
  echo "-- $ROUTE ended $(date +%H:%M:%S): $(tail -1 "$OUT/$ROUTE-inputs.jsonl")" | tee -a "$OUT/capture.log"
  ffmpeg -v error -y -i "$OUT/$ROUTE.avi" -c:v h264_nvenc -preset p5 -rc vbr -cq 16 -b:v 0 -pix_fmt yuv420p \
    -c:a aac -b:a 192k "$OUT/$ROUTE.mp4" >> "$OUT/$ROUTE-run.log" 2>&1
  { echo "-- user folder after $ROUTE:"; ls -la "$HOMEDIR/Godot/app_userdata/The Noise Next Door/" 2>&1; } >> "$OUT/capture.log"
}

lane_a() { rm -rf "$GAMEDEV/film-home-a"; mkdir -p "$GAMEDEV/film-home-a"
  take "$GAMEDEV/film-home-a" launch 1180; take "$GAMEDEV/film-home-a" camp 720; take "$GAMEDEV/film-home-a" home 1150; }
lane_b() { rm -rf "$GAMEDEV/film-home-b"; mkdir -p "$GAMEDEV/film-home-b"
  take "$GAMEDEV/film-home-b" run 2700
  { echo "-- the save the run take wrote:"; cat "$GAMEDEV/film-home-b/Godot/app_userdata/The Noise Next Door/save.cfg" 2>&1; } >> "$OUT/capture.log"
  take "$GAMEDEV/film-home-b" continue 1050; }

lane_a & A=$!
sleep 20
lane_b & B=$!
wait $A $B
( cd "$OUT" && sha256sum *.avi *.mp4 *-inputs.jsonl > SHA256SUMS.txt )
echo "== done $(date +%H:%M:%S)" | tee -a "$OUT/capture.log"
