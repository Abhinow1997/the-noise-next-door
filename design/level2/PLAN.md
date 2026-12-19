# Plan: Level 2, the city

`the-noise-next-door` · Drafted 16 Dec 2026 · on `main`, uncommitted · Claude Code's draft, kept by you the same day

**Status (16 Dec 2026).** Kept by you the same day, its eight decisions as picked: "Keep it". Nothing is built.
- **The design** is the claude.ai canvas "The city: Level 2 design" ([link](https://claude.ai/artifact/MzLCsURxJmFjnFGskWGzwV)), made on 4 Dec 2026. Its map, its way in, the arrival, the nine tasks and the town's rules are what this plan builds. Two of its pages, "The places, up close" and "The finale: three dogs and a van", were never written; the plan doesn't need them to start.
- **Lined up with Level 1** on 16 Dec 2026, at your word: "dont change anything update the city to align with the current design we have the raccon cant go back from the place he lands and cretae the city level from there".
- **The road he rolls onto** is the highway's southbound side: Claude Code's call on the canvas, kept by you: "Keep it".
- **Asked for** the same day: "Start a build plan".
- **Next:** drafted the same day as CHANGE-BRIEF.md's revision "Level 2, the city, from where the roll leaves him", at your word ("Draft the revision"), and kept by you the same day ("Keep it"). The build waits on Level 1's step 3.

## In short

Level 2 opens where Level 1 leaves him: on the highway's verge, below the forest's bank, which he can't climb back up.
- **The highway:** he crosses it in the gaps, or goes under it through the stream's culvert.
- **The town:** past the town fence, he works the diner, the backyards and the back lane, and the town snaps photos of him.
- **The dogs:** three dogs chase him, and he leaves them barking up the wrong tree.
- **The van:** their barking brings animal control, and he slips under its van, through the east gate, toward Level 3, the block.

It's built in grey first, the whole level playable, then its look and its sound. Each phase is played and kept by you before the next.

## Where it starts: the hand-over from Level 1

Level 1 ends as its kept revisions have it (CHANGE-BRIEF.md, 16 Dec 2026, "the men climb the stone, and he rolls down to the road"):
1. He rolls from the gully's bend, over the lip and down the bank.
2. He comes to rest on the road's near edge, dizzy, and a car just misses him.
3. A card, "To be continued" and "Next: the city", then the title.

**What Level 2 adds there:**
- **A save,** written as that card shows: the game's first. The GDD has save states as "Planned", and the title's Continue can't be picked without one (`title_test.gd`).
- **Continue** opens Level 2, where Level 1 left him: on the verge's edge where the car missed him, the bank behind him, a little back from where he came to rest.
- **New Game** starts Level 1, as now.

**Not changed in Level 1:** the roll, the road, the car and the card, as its revisions have them. Level 1's step 3 (the road, the car, the card) isn't built yet. It comes first, and Level 2 reuses its road and its car.

## The level, and its tasks

The canvas has the map and each task's detail. In brief, west to east:

| Area | What's there | Tasks |
|---|---|---|
| **The bank's foot** | The forest's bank (1.8 m; his best jump is 0.51 m), the verge (4.5 m), reflector posts, a guardrail's end, the stream's culvert 23 m south | — |
| **The highway** | Two lanes south (Level 1's road), the median and its barrier, two lanes north, the far shoulder and verge, tunnel mouths north and south | 0, the key task |
| **The town's edge** | The town fence and the gap under it, the kerb strip, the frontage road, the trash bags | — (the arrival) |
| **The diner** | The Bottomless Cup: its patio, its service yard, the dumpster, the back door, the cook, the customer | 1, 2, 3 |
| **The backyards** | Four lots behind picket fences, their backs to the back lane: lot 1's raccoon-proof bin and motion light, lot 2's birdbath | 4, 5 |
| **The back lane** | The wheelie bins, the big dog asleep, the streetlight the moth stays at | 6 |
| **The car park and the pocket park** | Cars to hide under, the oak (the wrong tree) and the maple (to climb) | 7, required |
| **The east gate** | Padlocked till the van comes. Past it, Level 3 | 8, the key task |

**The nine tasks,** as the canvas names them (4 to 7 words, hints 5 at most):

| # | Task | Hint | Built in |
|---|---|---|---|
| 0 | Cross the road like a chicken | Time the gaps, or tunnel. | Phase 2 |
| 1 | Order off the dumpster's secret menu | Hop in while it's open. | Phase 3 |
| 2 | Pinch the pie while they scroll | Wait for the phone ding. | Phase 3 |
| 3 | Swipe the cook's coffee-break donut | Make a racket elsewhere. | Phase 3 |
| 4 | Prove the raccoon-proof bin wrong | Three cords. Stay dark. | Phase 4 |
| 5 | Wash dinner in the birdbath, obviously | Bring food. Mind the dog. | Phase 4 |
| 6 | Topple the bins like dominoes | Shove the first one. | Phase 4 |
| 7 | Send the dogs up the wrong tree | Circle a tree, then vanish. | Phase 5 |
| 8 | Slip past the dogcatcher's van | Under it, not past it. | Phase 6 |

The GDD's Level 2 has five tasks. Four of these are its own, and "Steal a slice" is task 2, made a pie since the camp already has a pizza. Tasks 3, 5, 6 and 8 are new.

## What it reuses, and what's new

**Reused, as they are:**
- **The raccoon:** `player.gd` and his rig: his gaits, sneaking under a gap (the gap's layer, as under the rock slab), climbing the trees he's given (`player.trees`), carrying, E held, his chitter.
- **What people see and hear:** `vision_cone.gd`; noise heard round, as `campsite.gd` `noise()` has it.
- **The screen:** the TO DO page (`plan_note.gd`), the key task at the bottom of the screen, the pause page, the thought bubbles and scribbles.
- **The night:** `night.gd`.
- **The moth.**
- **Level 1's car,** from its step 3, built in code.
- **The rigs:**
  - the low-poly man's (its `lift`, `carry`, `toss`, `bend`, `shoo`), for the cook;
  - the girl's (`sit`), for the customer;
  - `human_male.glb`, for lot 1's owner and the officer: Josephbburg's figure, on disk since 21 Oct 2026, rigged with 62 bones and not yet in the level. It's plain clay, so it needs clothes, colours and clips first. Its licence needs Josephbburg credited (SOURCES.md, the README).

**New:**
- **The level:** `scripts/city.gd`, built in code as `campsite.gd` builds the camp, with its ground (`town.gd`), the highway and its traffic, the culvert, the buildings, fences and props.
- **The town's people,** in a script of their own (`town_person.gd`): the cook, the customer, lot 1's owner and the officer. It uses the camp's cone and hearing. `camp_person.gd` stays the camp's.
- **The lit windows:** a noise lights them, and they see 6 m in a 70° cone, snap photos and call out.
- **The dogs** (`dog.gd`): three, each with a sense of its own. The sausage dog follows his nose along a scent trail, the last 20 s of where he's been. The big dog hears, and the tiny dog sees.
- **Photos and fame:** a flash and a click when someone sees him, and a lamppost poster every 3 photos.
- **The city's TO DO list:** the nine tasks, as `camp_tasks.gd` keeps the camp's.
- **The save,** and Continue.
- **New clips,** each a resource made in Blender as their others are, each with one player:
  - the raccoon's `sniff` and `rub_paws`. The epilogue's paw rub can use `rub_paws` too;
  - the dogs': run, bark, sniff, sit, sleep, wake;
  - the customer's phone: looking down at it, and looking round;
  - the officer's torch sweep and catch-pole lunge.
- **New rigs:** the three dogs, the game's first new characters since the campers.

## How it'd be built

Each phase is played and kept by you before the next starts. Each ends with its tests at 30, 60 and 144 fps, and the whole list passing.

**Before it:** Level 1's step 3, the road, the car and the card, built and kept.

0. **The brief:** this plan, once kept, drafted as a dated revision of CHANGE-BRIEF.md. CLAUDE.md is brought up to it, with your OK.
1. **The way in, and the level in grey:**
   - the save at Level 1's card, Continue, and Level 2 built in place of the forest and the camp;
   - F1's "The city: where he lands";
   - the whole map in grey boxes and colliders: the bank, the highway with no traffic, the town fence and its gap, the kerb strip, the frontage road, the diner, the houses, their yards and fences, the back lane, the car park, the park's two trees (his to climb), the padlocked gate, the tunnels' portals;
   - the walkways (a navmesh, as the camp's), for the people and the dogs to come.

   For your eyes: does the layout read at the game camera, and are its sizes right?
2. **The highway (task 0), and the arrival:**
   - the traffic on a fixed timetable, the same at every frame rate;
   - the headlights' pools, the marks at the screen's edge, the engines heard from where they are;
   - hit: a honk and a tumble back onto the verge or the median, never hurt, the beanie still his;
   - the culvert: Ctrl in, 6 s out of sight, his eyes at the median's grate, out of the kerb drain;
   - the camera at 1.4× on the highway, 1.0× past the fence;
   - the arrival on the kerb strip, with his `sniff` and `rub_paws`;
   - the city's TO DO page, the moth's guiding done at the lane's streetlight.
3. **The diner (tasks 1, 2, 3):**
   - the cook and his trash run, the dumpster's lid, the crates;
   - the customer, her phone and its ding;
   - the cook's coffee break;
   - photos and posters;
   - light: in the streetlights and the diner's light he's seen 1.5 times as far, as in the camp's firelight.
4. **The backyards and the lane (tasks 4, 5, 6):**
   - lot 1's bin, its three cords, the motion light, and its owner with his broom;
   - lot 2's birdbath;
   - the five wheelie bins;
   - the windows that light up and snap photos;
   - the big dog asleep in the lane as a grey stand-in, till phase 5.
5. **The dogs (task 7):**
   - their three rigs and clips;
   - their senses, and the scent trail;
   - restless once four of tasks 1 to 6 are done, or woken early;
   - the wrong tree: three laps of the oak, out of the tiny dog's sight, up the maple;
   - caught: barked at, never bitten, and the dogs start over.
6. **The van and the officer (task 8), and the end:**
   - the van turning into the lane as the dogs bark;
   - the officer's torch, and the gate he leaves open;
   - under the van, through the gate;
   - a card, "To be continued" and "Next: the block", then the title, the save moved on.
7. **The look:**
   - the town dressed: the diner and its props in code, as the camp's are, and Kenney's City Kits where you choose them;
   - its night: the streetlights, the neon cup, the lit windows, the highway's lamps;
   - the cars in their own models, if you choose the Car Kit.
8. **The sound:**
   - traffic, a horn, the neon's buzz, a siren, a camera's click, a clang, a twang, the dominoes, three barks, the van;
   - the town's theme and the dogs' chase: the GDD's `cities-unknown-roads.wav` and `cities-dogs-chase-trouble.wav`, both "Not yet" and not on disk.

   As with the chitter and the car's horn, what's made from a prompt is yours to make.

## What it touches

- **New:** `scripts/city.gd`, `town.gd`, `highway.gd`, `town_person.gd`, `dog.gd`, `scent.gd`, the city's tasks, the save; their tests.
- **Changed:**
  - `scripts/main.gd`: which level to build, Continue, and F1's city start;
  - `title_screen.gd` and `title_menu.gd`: Continue with a save;
  - `dev_menu.gd`: the city's points;
  - `camp_finale.gd`: the save, as the card shows;
  - `player.gd`: only if the city needs something he can't yet do.
- **New assets:**
  - the three dogs' rigs;
  - the new clips on the raccoon's, the girl's, the low-poly man's and `human_male`'s rigs;
  - Kenney's kits, if chosen. They're CC0, so they can be committed, unlike the camping pack.
- **Not touched:**
  - the camp, its occupancy map, the forest and the run;
  - every existing test's expected values;
  - `shaders/`;
  - `project.godot`: new keys go in code, as F3's did;
  - the camping pack.

## The tests

- **New, one or more each phase,** through real input, at 30, 60 and 144 fps:
  - `tests/test_city_ground.gd`: the bank stops him, walking and jumping; the portals and the edges hold; the fence's gap only while he sneaks; every area reachable on foot; Continue only with a save;
  - `tests/test_highway.gd`: the traffic the same at every frame rate; a crossing in a gap; a hit and the tumble back, the beanie kept; the culvert; a tunnel's mouth; the arrival and the list;
  - one per task after that, and the dogs' and the van's.
- **Existing tests:** all of them, unchanged. Level 2 is built only when it's chosen, so Level 1's runs, their cost and their decisions (`test_camp_leads.gd`'s `DECISIONS`) stay as they are. `title_test.gd`'s "Continue can't be picked without a save" still holds with no save.
- **For your eyes,** each phase, in a windowed run.

## The numbers

From the canvas, to tune in play:

| What | Value |
|---|---|
| The bank, the verge | 1.8 m high; 4.5 m wide |
| The highway | Two carriageways of two lanes, 7 m each; a 2 m median, its barrier 0.8 m (a hop); the tunnels' portal walls end the verges |
| Its traffic | Southbound 10 and 12 m/s, northbound 9.5 and 8 m/s (the trucks); gaps of 2.5 to 5 s |
| Its warnings | Headlights light the road 12 m ahead; a mark at the screen's edge 1.5 s before a car's in view |
| The culvert | 23 m south of where he lands; 6 s through |
| The kerb strip, the frontage road | 1.5 m; 6 m, a car every 15 to 25 s |
| Heights | Crates 0.5 m, the patio chair 0.45 m, bins 1.05 m, the dumpster's rim 1.2 m, a hop (F) at a time |
| Heard | Steps 6 m, a chitter 8 m, the lid's clang 10 m, the dominoes 14 m, the tiny dog's yaps 10 m, the big dog's bark 20 m |
| The cook's trash run | Every 50 to 70 s, the lid up 12 s, E held 3 s to dig; a coffee break every other run, 20 to 30 s; a noise 5 m off sends him to look for 8 s |
| The customer | Sees 2 m eating, 0.6 m scrolling, 3.5 m looking round; a ding gives 8 s, seeing 0.4 m |
| The windows | Lit by a noise, they see 6 m in a 70° cone |
| The bin's cords | E held 1.2 s each; the motion light 5 m, the owner out after 2 s in it |
| The birdbath | E held 2 s, heard 3 m |
| The dominoes | E held 1.5 s; five bins over in 1.6 s, heard 14 m |
| Fame | A poster every 3 photos |
| Light | Seen 1.5 times as far |
| The dogs | Restless once four of tasks 1 to 6 are done; the scent trail 20 s, washed out by water; three laps make a ring; 5 s barking up the oak; the tiny dog can't reach 0.6 m up |
| The van | 0.35 m clear under it, about 1.4 s to sneak through |

## Decisions, kept

| # | Decision | Claude Code's pick | The other way |
|---|---|---|---|
| 1 | How Level 2 starts | Continue on the title, from a save written at Level 1's card | Straight on after the card, with no title between |
| 2 | Where it lives in the code | One scene: `main.gd` builds the city in place of the forest and the camp, its camera, screen and pause shared | A scene of its own, after taking the camera, screen and pause out of `main.gd`, which touches Level 1 |
| 3 | The town's people | A script of their own, on the camp's cone and hearing | Inside `camp_person.gd` (2,727 lines, the camp's routines) |
| 4 | Lot 1's owner and the officer | `human_male.glb`, on disk and rigged, with its credit | The chubby boy's rig, as the canvas had the owner. But that's the camper's, and he has to stay recognisable when he drives the raccoon home (STORYBOARD.md, panel 14) |
| 5 | The order | Grey first for the whole level, then the look and the sound | Each area finished, look and all, before the next |
| 6 | The cars | Level 1's car, in code, in grey; Kenney's Car Kit, as the canvas has it, at the look, its download asked for first | The Car Kit from the start |
| 7 | The dogs' rigs | Made in Blender, in the game's flat shapes, as the raccoon was | A CC0 pack, each asked for before it's downloaded |
| 8 | The occupancy map in town | Not in this build: the cook and the owner come when they hear, as the camp's people did before it | One person sent to each noise, as at the camp |

## Risks

- **Size:** it's the biggest change yet: nine tasks, five kinds of people, three dogs and their rigs. The phases keep each piece small enough to play and keep.
- **Two levels in one `main.gd`:** every place it reaches for the forest or the camp needs to know which level it's in. Level 1's whole list after phase 1 shows whether anything moved.
- **The dogs:** following a scent, and being fooled by it, is new to the game. It gets its own phase and its own tests.
- **The cars' speed** against what the camera shows, as the 30 Nov plan said: the headlights' pools and the edge marks are the warning, tuned in play.
- **Licences:** Kenney's kits are CC0; `human_male` needs its credit in the README and SOURCES.md; the camping pack stays off the town.

## Once it's in

- **The GDD** needs a minor version and an entry in GDD-CHANGELOG.md:
  - its §3 and §7.4 still have the chase and the highway as a cutscene;
  - its Level 2 has five tasks, not nine;
  - its save states would be built.
- **STORYBOARD.md** panel 9 matches as it is: the car with its headlights is Level 1's, and the noise and the smell are the arrival.

(Drafted by Claude Code on 16 Dec 2026 from the canvas, the GDD, STORYBOARD.md and the code at `d335553` with the uncommitted work on top, at your word: "Start a build plan". The phases, the code's shape, the tests, the decisions' picks and the risks are Claude Code's. Kept by you the same day: "Keep it".)
