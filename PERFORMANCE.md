# PERFORMANCE.md: the frame budget, Assignment 10

The Assignment 6 particle cost script and the Assignment 9 AI cost on the final build, against their `a6` and `a9` numbers. Measured by Claude Code on 20 Dec 2026, headless, Godot 4.7.2, Forward Plus, Windows 11, a laptop with an NVIDIA RTX 4050. Headless means no GPU particle process: a GPU effect's CPU price is near zero there (CLAUDE.md, "Headless facts").

## The effects: `tests/cost_effects.gd` (Assignment 6)

Per frame, wall time, each step's change in the rounds' means (`bash scripts/run-test.sh cost_effects.gd 60 300`):

| Step | `a6` (8 Nov 2026, `logs/a6-cost/session_run_60fps.log` at the tag) | Final, a quiet machine (20 Dec, 20:10, the whole list) | Final, the machine busy (20 Dec, 21:35, a 4K film rendering) |
|---|---|---|---|
| empty scene → the game | +0.985 ms | +1.513 ms | +2.126 ms |
| the game → effect A (the leaf bursts) | −0.016 ms, the same within the spread | +0.153 ms, the same within the spread | −0.025 ms, the same within the spread |
| the game → effect B (the campfire smoke) | +0.007 ms, the same within the spread | −0.025 ms, the same within the spread | +0.079 ms, the same within the spread |

- **The effects** still cost nothing measurable on the CPU, as A6's brief predicted: their changes stay inside the rounds' spread.
- **The game itself** costs about half a millisecond more a frame than at `a6`, on a quiet machine. Level 1 has grown since 8 Nov: the downhill run, the finale, more props and the occupancy map's camp.
- **The busy run** is slower all round: another program was rendering a 4K film. It's kept to show how much the machine's load moves wall time.
- **The smoke check (effect_b) fails,** as it has since the A7 baseline of 22 Nov: the fire is out at the point the script measures. It's reported as it is, not changed.

## The occupancy map: `tests/test_camp_leads.gd` (Assignment 9)

The map's own timing round its work (`bash scripts/run-test.sh test_camp_leads.gd 60 300`). Its budget: each camper's part at most 0.2 ms a tick and 0.8 ms in all with three leads open; no tick over 2 ms, or 4 ms where an alarmed camper clears, a tick over it redone and counted at three times (CHANGE-BRIEF.md at `a9`).

| | `a9` (12 Dec 2026, CLAUDE.md) | Final, quiet (20 Dec, 20:10) | Final, busy (20 Dec, 21:35) |
|---|---|---|---|
| awake, a tick on average | 0.22 to 0.25 ms | 0.224 ms | 0.301 ms |
| three leads open, in all, a tick on average | 0.22 to 0.27 ms | 0.233 ms | 0.277 ms (a camper's part at most 0.031 ms) |
| the most in one tick | 0.83 to 0.88 ms; 2.1 to 2.6 ms where an alarmed camper cleared | 2.084 ms | 4.350 ms |
| its checks | 106 of 106 (105 without the camping pack) | 105 of 105 (no pack) | 105 of 105 (no pack) |

- **On a quiet machine** the map costs what it did at `a9`: 0.224 ms a tick awake, and 0.233 ms in all with three leads open, against 0.8 ms.
- **The most in one tick** (2.084 ms, quiet) is in the range `a9` measured where an alarmed camper clears. Its budget checks passed on both runs: a tick over budget is timed again on the same tick, and only one whose redone work is still over fails.
- **Both runs** are without the camping pack, as a clean clone has it, so the decisions check (the 106th) is skipped.

## What this doesn't measure

- The GPU: a headless run draws nothing. Frame rate in the windowed or exported game isn't measured here.
- The city (Level 2): no cost script was written for it.
