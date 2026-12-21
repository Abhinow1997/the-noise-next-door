#!/usr/bin/env bash
# scripts/run-all.sh [pattern]: every run in scripts/test-list.txt, one at a time, through scripts/run-test.sh
# (Assignment 10, 20 Dec 2026). With a pattern, only the lines that match it (grep -E).
# Writes logs/whole-list.txt: for each run its exit status, how long it took, its result line, and how many other
# lines say ERROR: (each run's whole log is logs/<name>_<fps>fps.log, as run-test.sh names it). Exit 0 only if every
# run exited 0. The documented exceptions (cost_effects.gd's smoke check, the teach/ starter's checks, which fail on
# purpose) are reported like any other failure: read them against HANDOFF.md.
cd "$(dirname "$0")/.." || exit 1
list="scripts/test-list.txt"
out="logs/whole-list.txt"
mkdir -p logs
{
	echo "# Whole list, $(date '+%Y-%m-%d %H:%M %Z'), at $(git rev-parse --short HEAD 2>/dev/null)$(git diff --quiet 2>/dev/null || echo ' with uncommitted changes')"
	echo "# exit | seconds | run | result line | other ERROR: lines"
} > "$out"
runs=0; bad=0
while IFS= read -r line; do
	line="${line%$'\r'}"
	[[ -z "$line" || "$line" == \#* ]] && continue
	if [ -n "$1" ] && ! echo "$line" | grep -qE "$1"; then continue; fi
	read -r -a words <<< "$line"
	env_args=()
	while [[ "${words[0]}" == *=* ]]; do env_args+=("${words[0]}"); words=("${words[@]:1}"); done
	start=$(date +%s)
	echo ">>> $line"
	env "${env_args[@]}" bash scripts/run-test.sh "${words[@]}" < /dev/null > /dev/null 2>&1
	status=$?
	seconds=$(( $(date +%s) - start ))
	project=""
	for e in "${env_args[@]}"; do [[ "$e" == GODOT_PROJECT=* ]] && project="${e#GODOT_PROJECT=}"; done
	prefix=""
	case "$project" in ""|.|./|..*|/*) ;; *) prefix="$(echo "${project%/}" | tr '/' '-')_" ;; esac
	name="${words[0]}"
	if [[ "$name" == --* ]]; then name="${name#--}"; else name="$(basename "$name" .gd)"; fi
	if [ "${words[1]}" = "realtime" ]; then tag="realtime"; else tag="${words[1]}fps"; fi
	log="logs/${prefix}${name}_${tag}.log"
	result=$(grep -E "RESULT:|checks?, [0-9]+ failed|check\(s\) failed|checks passed|^Done:|^FAIL" "$log" 2>/dev/null | tail -1 | tr '|' '/' | cut -c1-140)
	errors=$(grep -E "ERROR:" "$log" 2>/dev/null | grep -vcE "SCRIPT ERROR|SHADER ERROR|resources still in use")
	echo "$status | $seconds | $line | $result | $errors" | tee -a "$out"
	runs=$((runs + 1)); [ "$status" -ne 0 ] && bad=$((bad + 1))
done < "$list"
echo "# $runs runs, $bad not exiting 0" | tee -a "$out"
[ "$bad" -eq 0 ]
