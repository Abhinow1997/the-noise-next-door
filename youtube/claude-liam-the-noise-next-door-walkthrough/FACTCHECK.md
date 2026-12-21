# FACTCHECK: The Noise Next Door, The Walkthrough (Film 1)

Game source: d54d16a (main, 20 Dec 2026). Every gameplay beat is a capture from that build: five scripted-input takes
(capture/drive.gd, keys through Input.parse_input_event, each labelled on screen "SCRIPTED INPUT · not a playtest")
and one human-input take (the author playing, labelled "HUMAN INPUT"). Nothing here is a playtest; whether it's fun
is the author's call, and the film says so.

## Observed (in the takes' frames and input logs)
| Beat | Claim | Evidence |
|---|---|---|
| B02 | The title over his tree; Continue faint with no save; New Game picked; the glide to the hollow | launch.mp4 0–9.4 s; launch-inputs.jsonl title_seen 3.5, new_game_chosen 3.6 |
| B03 | "Move to wake up", the leap out, F's jump on the trail, the moth ahead of him | launch.mp4 9.4–33.9 s; wake_prompt 9.4, jump_pressed 10.5, ground_jump 16.0; frame at 18 s |
| B04 | The camp at F1's fire point; F3's label reads "asleep" | camp2.mp4 0–11 s; f3_on 4.1 |
| B05 | Laugh; map wakes with one lead; one man (lowpoly_man) walks to it; the girl and the keeper look where they stand | camp2.mp4 11–17.5 s; camp2-inputs.jsonl watch lines: lowpoly_man state 8, from (40.35, 0.75) to (37.37, 4.49); the others' positions unchanged |
| B06 | Cells clear blue; 0 leads; map asleep | camp2.mp4 17.5–23.3 s; awake false at 19.3 s |
| B07 | RUN!, the gully, "Sneak under" at the slab, the roll out of the keys | run.mp4 0–15 s; blocked_sneak 8.8, hands_off rolling true 14.0 |
| B08 | Near miss, the card, save.cfg written ([meta] version=1, [game] level=2), the title with Continue lit | run.mp4 15–24.6 s; save_seen saved true 20.3; the file printed in film-takes/final-d54d16a/capture.log |
| B09 | A fresh process, the same user folder: Continue chosen, Level 2 opens | continue2.mp4; continue2-inputs.jsonl |
| B10 | A car hits him (~12.0 s), he's thrown back curled onto the verge (~12.75 s), then crosses and the road task ticks | city-human.mp4 (human input), checked at 4 fps; capture/city-human-inputs.md |
| B11 | The van at his tree, the carrier, the van away, him asleep, "The End?", the title | home.mp4; scene_changed 28.1 s |

## Source-code facts (read in the code, not seen on screen)
- The forest's music in the camp is the piano loop played from the camp's speaker (A2; SOURCES.md, CLAUDE.md).
- The cones are A5's shader, the smoke A6's particles, the cooler A3's Blender model (CHANGE-BRIEF.md §9).
- The save is written as Level 1's card shows, under the save rules (CHANGE-BRIEF.md §3, game_save.gd).
- The moth's sheet is four cells (CLAUDE.md, animations/moth_flutter.tres).

- B12, the professor's A8 questions (from the code and GDD 2.0, not on screen): the goal is each level's TO DO
  list, the last task ending the level; no game-over screen; caught by a camper he's shooed and drops what he holds
  (camp_person.gd `_after_him()`; in town, town_person.gd and test_take_back.gd); a car knocks him back a lane
  (shown, B10).

## Untested, or not shown
- Fun, feel and difficulty: not judged; a script and one short human take.
- The city's six tasks, the dogs, the catcher's fight: in the build, not filmed.
- Known failing tests at d54d16a (from HANDOFF.md, not this film's): test_pause_menu 9/26, test_home 8/18,
  test_chair_drag 1/33, test_cake_finale 1/33 at 30 fps, cost_effects' smoke check.
