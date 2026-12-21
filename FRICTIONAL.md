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
- **My audit's answer:** no man at his routine is within earshot of anywhere past the map's edge (13.5 to 18.9 m). *What I make of it: mine to write.*
- *My playtest, the exported build in play, and quit-relaunch-Continue: mine to write.*

## The pitch ledger: what changed, and why (CHANGE-BRIEF.md section 10)

Each with its date and my words from the revision that changed it (`CHANGE-BRIEF.md` at `e1f8713`).

- **1. The run to the city → a downhill gully, a roll to the road, and the city crossed in Level 2** (14 and 16 Dec): "the final runs of from the forest i dont like it at all of how it looks and how it has been designed".
- **5. Steal a slice → pinch the pie** (the city's design canvas, kept 16 Dec, "Keep it"): the camp already has the pizza.
- **6 and 7. Shake off the three dogs → give two dogs a time-out** (19 Dec): "remove the big dog and we work with 2 dogs and trap the dog in one lot each".
- **10. The animal-control officer → the camper as the catcher** (19 Dec): "the same fat guy with a unifrom we can make and with pole to catch like a pole with a web at the end".
- **11. The marshmallow trap → netted at the open gate** (20 Dec): "i want a element of supirse where the user thinks he is safe and completes in ivading the catcher".
- **12. The ride home → the van parked at his tree** (20 Dec): "Fade in, the van parked".
- **19. A play-through test → each part's test from its start point, and the whole list on a clean clone.** *Mine to confirm.*
- **Dropped:** 4, the raccoon-proof bin (20 Dec: "no remove this task"); 9, the barbecue heist, with Level 3 never built (*the reason: mine to write*); 18, the macOS build ("Windows Desktop"; no Mac to run it).

## The five Supervisory Capacities

*Mine to write: one moment each, cited by tag or commit.* Candidates from the record, for me to choose from or replace:
- **PA, Plausibility Auditing:** the rope across his way "feels really cluncky" after playing the downhill run's phase 1 (15 Dec); "why is the cook running when we try and go near her ?" (18 Dec); the dogs' catch "looks very werid" (19 Dec). All in `CHANGE-BRIEF.md` at `e1f8713`.
- **PF, Problem Formulation:** my learning objectives and exercise designs for Assignment 9, written before teach/ was built (`CHANGE-BRIEF.md` at `a9`); exercise 3's check (12 Dec).
- **TO, Tool Orchestration:** this assignment's runs in order, each ending in HANDOFF.md, the films in a session of their own (`0debb23` to `c674b85`); the city's parallel sessions (16 to 20 Dec).
- **IJ, Interpretive Judgment:** the catcher's fight as rounds of swings to read (20 Dec); the beanie given back at his tree (20 Dec).
- **EI, Executive Integration:** the pitch about the whole game, not one level (`a8`); every earlier assignment's piece kept in one build (`CHANGE-BRIEF.md` section 9).
