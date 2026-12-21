# Frictional log: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 10, Final Project: From Brief to Export

A dated log of this assignment as it happened: what I asked for, what came back, what I checked, and what I decided, including what's still open.

## The earlier logs

| Section | Dates | Where it is |
|---|---|---|
| The asset slice | 4 to 6 Oct 2026 | `FRICTIONAL.md` at `2da6991` (7 Oct 2026) |
| The three Blender assets | 13 and 14 Oct 2026, with the Blender MCP's setup from 3 to 5 Oct | `FRICTIONAL.md` at `c729e53` (15 Oct 2026) |
| After the three Blender assets: the title screen, the night and level 1's camp | 21 to 25 Oct 2026 | `FRICTIONAL-EARLIER.md` at `1578035` (8 Nov 2026) |
| The shaders and materials | 25 Oct 2026 on | `FRICTIONAL.md` at `62ee5fb` (1 Nov 2026), and at `1578035` (8 Nov 2026) |
| The particle effects, and the bigger camp | 6 Nov 2026 on | `FRICTIONAL.md` at `1578035` (8 Nov 2026) |
| The animation | 21 to 22 Nov 2026 | `FRICTIONAL.md` at `e21bb3a` (22 Nov 2026) |
| The pitch film, and the game since the animation | 23 Nov 2026 on | `FRICTIONAL.md` at `f7f52f3` (a8, 24 Nov 2026) |
| Assignment 9 and Level 2, the city | 9 to 20 Dec 2026 | No log of their own: their dated revisions, each with my words, are in `CHANGE-BRIEF.md` at `e1f8713` |

---

**How these entries were written:** drafted by Claude Code on 20 Dec 2026 from the session, the commits and `CHANGE-BRIEF.md`'s revisions. Every quotation is mine, as I said it. Entries marked *mine to write* wait for me. Nothing here claims I played or checked something I haven't written down myself.

## 20 Dec 2026: from brief to export

- **The gap audit** came first (`design/a10/AUDIT.md`): every requirement against what the repo had. I moved it in ("Yes, move it").
- **The freeze:** I said "Not yet", then "The game overall has been completed ... still working on the side to fix small and minor bugs". I kept every built revision: "Keep it all". The baseline is `e1f8713`.
- **My choices for the brief:** "Windows Desktop"; "Save and settings"; "(a) Past the grid's edge" for my audit; "MIT license is fine"; the export templates, after asking what suits the assignment: "Okay, let's do that then". I kept the brief: "Keep it" (`0debb23`).
- **What came back from the whole list** (190 runs, the baseline, a separate checkout): 176 passed. The pause test failed against my new How to play page; the ending's test, the chair-drag test and the cake test at 30 fps failed too, not yet explained. `cost_effects.gd` failed as since 22 Nov.
- **A fix I asked for alongside:** "fix the eight sound files' headers too". Eight made-in-code WAVs claimed 4 bytes more than they held; one byte each changed, the sound identical.
- **The deadline:** "We have a deadline soon in 4 hours". The films went to a session of their own; the save rules, the menus and the export came next here.
- **My own edits in the game-source commit** (`d54d16a`): Happy Birthday's crossfade, V's zoom and the bear bag's TO DO note. "I have updated them as well u can use them also and commit".
- **My audit's answer:** no man at his routine is within earshot of anywhere past the map's edge (13.5 to 18.9 m). What I make of it: "The laugh-past-edge audit answers a narrow question: a free camper at his routine is too far away to hear a laugh one metre beyond the map edge. The nearest is 13.5 m away, against an 8 m hearing range. That suggests the edge is out of reach during normal patrols. It doesn't answer whether a camper already lured near the edge could hear it, or whether the behavior feels right in play." So no fix, and no revision of the brief.
- **My playtest:** "Played the full session the transition and the story element still feel really clunky and the transitions could have been better the working and the tasks work decently and for most of the cases decently". Not revised before the deadline: it stays a limitation.
- **The exported build in play, and quit-relaunch-Continue:** I double-clicked the exported `.exe` and checked its sound, font and keys, and quit after Level 1's card, relaunched and chose Continue: "did both and yes both are working as expected".

## The pitch ledger: what changed, and why (CHANGE-BRIEF.md section 10)

Each with its date and my words from the revision that changed it (`CHANGE-BRIEF.md` at `e1f8713`).

- **1. The run to the city → a downhill gully, a roll to the road, and the city crossed in Level 2** (14 and 16 Dec): "the final runs of from the forest i dont like it at all of how it looks and how it has been designed".
- **5. Steal a slice → pinch the pie** (the city's design canvas, kept 16 Dec, "Keep it"): the camp already has the pizza.
- **6 and 7. Shake off the three dogs → give two dogs a time-out** (19 Dec): "remove the big dog and we work with 2 dogs and trap the dog in one lot each".
- **10. The animal-control officer → the camper as the catcher** (19 Dec): "the same fat guy with a unifrom we can make and with pole to catch like a pole with a web at the end".
- **11. The marshmallow trap → netted at the open gate** (20 Dec): "i want a element of supirse where the user thinks he is safe and completes in ivading the catcher".
- **12. The ride home → the van parked at his tree** (20 Dec): "Fade in, the van parked".
- **19. A play-through test → each part's test from its start point, and the whole list on a clean clone.** "The separate F1 start-point tests and clean-clone run give useful coverage, but they don't check the full journey from New Game to the ending." So it's counted as changed, not delivered; my own play-through, from launch to the end, covers that journey by hand (TEST-REPORT.md).
- **Dropped:** 4, the raccoon-proof bin (20 Dec: "no remove this task"); 9, the barbecue heist, with Level 3 never built ("With the limited time avaialable, I focused on finishing and checking the existing game and its export instead of starting another level. Level 3's barbecue heist was never built, and the game ends in Level 2."); 18, the macOS build ("Windows Desktop"; no Mac to run it).

## The five Supervisory Capacities

One moment each, in my words (20 Dec 2026), with where it's recorded.

Film 2's Verdict cites the picks I made earlier that evening, in the films' session (`design/a10/films/CAPACITIES.md`): PA `437e482`, `3f827c8`, `9e214ec` (the jump's first frame strip, 21 Nov; the camp's test leaning on the camping pack a clean clone lacks, 12 Dec; what the jump really does at its edges, 21 Nov); PF `38ea701`, `0debb23` (A9's brief turned toward distraction, and A10's brief); TO `cf1daf7` (Level 2 split across side sessions); IJ `16ed4ab`, `cf1daf7` (no tryout, so teach/'s claims stay predicted; the marshmallow trap turned down for surprise); EI `e1f8713` ("Keep it all"). The moments below are the ones I wrote out in full afterwards.
- **PA, Plausibility Auditing:** "While playing the downhill run, I said the rope felt “really cluncky” (15 Dec). I questioned whether the trip read clearly and asked to rework it, instead of treating the built interaction as good enough." *Recorded in:* `CHANGE-BRIEF.md` at `e1f8713`, "Revised 15 Dec 2026: the bear bag on her head is the finale, and a cutscene into the run"; the rope's task went back among the eight, the bag's became the finale's.
- **PF, Problem Formulation:** "Before teach/ was built, I set three learning objectives: understand where a noise puts suspicion, trigger a search, and use sight and probability to evade, distract, and sneak. I designed an exercise for each: hear(), send_guard()/`search_over()`, and clear()/`normalise()`/`spread()`. The checks test code behavior; I also recorded that only a learner tryout could show whether the teaching worked." *Recorded in:* `git show a9:CHANGE-BRIEF.md`, "Learning objectives (mine)" and the three exercises; `teach/REPORT.md`.
- **TO, Tool Orchestration:** "I organized Assignment 10 as dependent runs with a handoff in HANDOFF.md, and kept the films in a separate session. The test run used a separate checkout; later work handled save rules, the menu, export, the audit, records, and a clean-clone check. The handoffs preserved results and open issues between runs." *Recorded in:* `0debb23` (the brief), `d54d16a` (runs 2, 4 and 5), `c674b85` (run 6), `aadc5f9` (runs 3 and 7), `HANDOFF.md`.
- **IJ, Interpretive Judgment:** "For the catcher fight, I made each warning call for a distinct response: run from the slam, jump the sweep, and duck the lunge. I kept the order fixed, so the player has to read what he's doing rather than rely on random timing or any movement counting as a dodge." *Recorded in:* `CHANGE-BRIEF.md` at `e1f8713`, "Revised 20 Dec 2026: the catcher's fight, read his swings", and its four pieces; `tests/test_fight.gd`.
- **EI, Executive Integration:** "I kept the earlier assignment work together in one game and traced those pieces to their current use and checks in the assignment record. That is integration evidence, but it doesn't prove the whole game's pacing or continuity." My full play-through came after (TEST-REPORT.md, "The whole game, and my playtest"). *Recorded in:* `CHANGE-BRIEF.md` section 9 (`0debb23`); the baseline `e1f8713`.
