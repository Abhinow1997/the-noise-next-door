#!/usr/bin/env bash
# scripts/run-test.sh <test-file.gd | folder/test.gd | --flag-test> <fps|realtime> [timeout-seconds]
# The course's wrapper for the animation work, merged with this repository's by Claude Code (21 Nov 2026).
# As the course's:
# - <fps> runs with --fixed-fps <fps>; `realtime` runs without it, for tests that wait on audio;
# - the third argument is the timeout in seconds, 120 by default;
# - the log is logs/<name>_<fps>fps.log, or logs/<name>_realtime.log;
# - the exit status is 1 if the log has SHADER ERROR, SCRIPT ERROR or Failed loading resource
#   (a scene, clip or sheet that won't load), and 124 if the test hung.
# - GODOT_PROJECT, as the course's Assignment 9 wrapper takes it (Assignment 10, 20 Dec 2026): the project to run,
#   relative to the repository root, the root itself by default. A test given with a folder is that project's file
#   (`checks/exercise_1.gd` is res://checks/exercise_1.gd); a bare name is in its tests/. A project inside the
#   repository names its logs after its path: teach/solution's are logs/teach-solution_<name>_<fps>fps.log.
#     GODOT_PROJECT=teach/solution bash scripts/run-test.sh checks/exercise_1.gd 60
# - A scratch user folder for every run (Assignment 10, 20 Dec 2026): APPDATA, where Godot keeps user:// on Windows,
#   is set to ../scratch-home (TEST_APPDATA to choose another), so no test reaches the player's real save, settings
#   or logs. Checked on Windows 11 with Godot 4.7.2 on 20 Dec 2026: OS.get_user_data_dir() was then
#   <scratch>/Godot/app_userdata/The Noise Next Door, and Godot's own log went there too. HOME is set to it as well,
#   which is where user:// lives on macOS and Linux (not checked on either).
# Where this repository's differs:
# - the Godot project is the repository root, so --path . (the course's has --path godot);
# - Godot is found from GODOT, then `godot` on the PATH, then the two places the .bat launchers look;
# - an argument that starts with -- runs main.tscn with that flag (`-- --camp-test`) instead of a
#   tests/ script.
set -o pipefail
cd "$(dirname "$0")/.." || exit 1
godot="${GODOT:-$(command -v godot || true)}"
for g in ../Godot/Godot_v4.7.2-stable_win64_console.exe "$LOCALAPPDATA/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe"; do
	if [ -z "$godot" ] && [ -f "$g" ]; then godot="$g"; fi
done
if [ -z "$godot" ]; then echo "Godot not found: set GODOT to its executable"; exit 1; fi
project="${GODOT_PROJECT:-.}"
if [ ! -f "$project/project.godot" ]; then echo "No Godot project at $project"; exit 1; fi
scratch="${TEST_APPDATA:-../scratch-home}"
mkdir -p "$scratch" || exit 1
scratch="$(cd "$scratch" && pwd)"
if command -v cygpath >/dev/null; then export APPDATA="$(cygpath -w "$scratch")"; else export APPDATA="$scratch"; fi
export HOME="$scratch"
prefix=""
case "$project" in
	.|./) ;;
	..*|/*) ;;
	*) prefix="$(echo "${project%/}" | tr '/' '-')_" ;;
esac
mkdir -p logs
if [ "$2" = "realtime" ]; then
	fps_args=(); tag="realtime"
else
	fps_args=(--fixed-fps "$2"); tag="${2}fps"
fi
if [[ "$1" == --* ]]; then
	log="logs/${prefix}${1#--}_${tag}.log"
	timeout "${3:-120}" "$godot" --headless --path "$project" "${fps_args[@]}" -- "$1" 2>&1 | tee "$log"
else
	if [[ "$1" == */* ]]; then script="res://$1"; else script="res://tests/$1"; fi
	log="logs/${prefix}$(basename "$1" .gd)_${tag}.log"
	timeout "${3:-120}" "$godot" --headless --path "$project" --script "$script" "${fps_args[@]}" 2>&1 | tee "$log"
fi
status=$?
if grep -qE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" "$log"; then status=1; fi
exit $status
