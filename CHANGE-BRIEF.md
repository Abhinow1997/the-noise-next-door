# Change brief: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 7: animation · Draft v1, 21 Nov 2026 · branch `assignment-7`

The plan for this assignment's change, written before the work. As the course asks, this file now holds only Assignment 7. The earlier briefs are in history: Assignment 2 at tag `a2`, Assignment 3 at `a3`, Assignment 5 at `a5`, Assignment 6 at `a6`. Later changes go below as dated revisions, and the original text stays.

**Before this brief** (from tag `a6` to `dc8ff17`, game work, not part of the animation): Raid the bear bag, the campers' confused head-scratch, the music from the speaker, the tutorial's run back, the tasks written out and calmer cones.

**Status (21 Nov 2026).** Draft v1, for me to check before it's committed, and committed before the first agent prompt.

## The two clips

| | What it is | Route | Its job | Loops or commits | Its one authority |
|---|---|---|---|---|---|
| **The jump** | The raccoon crouches, springs up snout first, then lands: two clips, `jump` and `jump_land` | Imported 3D rig: new actions in `raccoon_v2.glb` | "Airborne, to reach things not generally reachable" (my words, in full below) | **Commits** | `scripts/raccoon_model.gd`, `_change_animation()`, reading the jump's phase from `scripts/player.gd` |
| **The balloon's float** | A party balloon bobbing on its string | `Sprite3D` with an `AnimationPlayer` frame track | "One of the tasks that enables user to spoil the party" (my words, in full below) | **Loops** | Each balloon's own script, the only caller of `play()` on its own `AnimationPlayer` |

**Not graded, built after the two above:** the balloon's `pop` (a one-shot on the same sprite, when it's bitten) and the moths round the campfire (a loop).

**My decisions** (21 Nov 2026, from Claude Code's options): the jump, with a crouch added before takeoff; the balloons as the graded sprite clip, from a sheet Claude Code found; the moth kept as an extra. Pop the balloons replaced four other task ideas I turned down ("These are all bad, man").

## Facts from the code

(Claude Code's, 21 Nov 2026, from the files named; the clips' numbers read back headlessly on Godot 4.7.2.)

**The raccoon's rig and clips.**
- `assets/characters/raccoon_v2.glb`, exported from `raccoon_v2.blend` by `assets/characters/export_raccoon_v2.py`. Its actions are built in Blender by `design/character/raccoon_v2/anim.py` at 24 fps.
- Seven clips, all looping in play: `idle` 4.0 s, `walk` 1.0 s, `run` 0.667 s, `sneak` 2.0 s, `bored` 4.0 s, `sleep` 4.0 s, `climb` 1.0 s. Each has 26 tracks.
- **They're imported as `LOOP_NONE`.** The `.import` file has `animation/fps=24` and `_subresources={}`. They loop only because `_build_rigged()` sets `LOOP_LINEAR` on every clip at runtime (`scripts/raccoon_model.gd:385`).
- Their `step` is 1/24 s (0.0417), from the importer's 24 fps.
- The rig's `AnimationPlayer` is found at runtime (`raccoon_model.gd:384`). Its `callback_mode_process` reads back 1, `ANIMATION_CALLBACK_MODE_PROCESS_IDLE`.

**Who plays his clips.**
- `_process_rigged()`, on the process tick, asks `_rigged_state()` for a clip name and calls `_change_animation()`, which calls `_anim.play(name, blend)` (`raccoon_model.gd`).
- The same script also sets `speed_scale` (the gaits' rate), `seek()`s the run clip to hold poses for leaps and hops, and has `forced_animation` for screenshots.
- `_rigged_state()` today, in order:
  - a leap → `run`, sought to a pose;
  - asleep → `sleep`;
  - a hop → `run`;
  - climbing → `climb`;
  - crouched → `sneak`;
  - fast → `run`;
  - moving or turning → `walk`;
  - still → `idle`, then `bored` after 5 s.
- Three more scripts write his bones after the `AnimationPlayer`, as `SkeletonModifier3D`s: `scripts/raccoon_flex.gd` (his give in turns), `scripts/raccoon_eat.gd` and its `TwoBoneIK3D`s (eating).

**The jump today** (`scripts/player.gd`).
- F calls `jump()`, which keeps the press for `JUMP_BUFFER` 0.12 s. He takes off on the physics tick it's seen while he's on the floor, or within `JUMP_COYOTE` 0.1 s of leaving it: `velocity.y = sqrt(2 × 20 × 0.55)`, 4.69 m/s. There's no startup today.
- He rises under `JUMP_GRAVITY` 20, or 2.5 times that (`JUMP_CUT`) once F is let go, and falls under `FALL_GRAVITY` 28. In the air he has `AIR_CONTROL` 0.35 of his steering.
- **Worked out on 60 ticks a second:**
  - held: he lands 26 ticks after takeoff (0.433 s), peaking at 0.511 m;
  - a tap: he lands after 12 ticks (0.2 s), peaking at 0.183 m.
- On landing, `_jump_pose()` emits `landed` and he soaks it up for `LAND_TIME` 0.2 s.
- His pose through it all is the run clip, sought through `JUMP_AIR`, with squash and pitch.
- **Who reads it:**
  - `scripts/cone_driver.gd:96` (`jumping` shows the campers' cones);
  - `_on_landed()` in `scripts/campsite.gd`, a noise heard 6 m round (`HEAR_STEPS`).
- Physics runs at 60 ticks a second at every frame rate, under `--fixed-fps` too (CLAUDE.md).

**The sheets.**
- **Balloons:** "Balloon Pop Sprite" by metalx1000 (Kris Occhipinti), https://opengameart.org/content/balloon-pop-sprite.
  - Licence: CC-BY-SA 4.0; credit: "Balloon Sprite by Kris Occhipinti http://filmsbykris.com". Checked 21 Nov 2026.
  - Five colours, each committed as downloaded in `assets/sprites/balloons/` (`balloon_red_4.png`, `balloon_yellow.png`, `balloon_green_4.png`, `balloon_purple_2.png`, `balloon_blue_4.png`), with `ATTRIBUTION.md`.
- **Moth:** "Ambient Pixel Art Insects" by madameberry, CC0, https://opengameart.org/content/ambient-pixel-art-insects. Checked 21 Nov 2026.
  - `assets/sprites/cutebugs/cutebugs_by_madameberry.zip` as downloaded; `bugs.png` from it, unchanged; `ATTRIBUTION.md`.
- Both sheets' `.import` files have `detect_3d/compress_to=1`. When the editor first sees them used in 3D, it would switch them to compressed, which blurs pixel art.

**The view.** 1280 × 720. The camera has a 15° field of view from 19.2 m (`scripts/main.gd`), about 142 px per metre at the default zoom. The raccoon is about 0.61 m tall. His mouth is about 0.3 m up when standing (`RIGGED_MOUTH` 0.37 m at his scale of 0.8).

---

## The sheet, for each sprite clip

| | Balloon (graded) | Moth (extra) |
|---|---|---|
| Source, author, licence, checked | As above: metalx1000 (Kris Occhipinti), CC-BY-SA 4.0, 21 Nov 2026 | As above: madameberry, CC0, 21 Nov 2026 |
| Original file, as downloaded | `assets/sprites/balloons/balloon_<colour>.png` (one file per colour; there's no zip) | `assets/sprites/cutebugs/cutebugs_by_madameberry.zip` |
| Sheet used | Each colour's PNG, 48 × 64 px | `bugs.png`, 32 × 24 px |
| Cell size | 16 × 32 px | 8 × 8 px |
| Grid | `hframes` 3 × `vframes` 2 (cells 0–5) | `hframes` 4 × `vframes` 3 (cells 0–11) |
| Frame order | Float: cells 0, 1, 2 (only the string sways). Pop: cells 3, 4, 5 (cracks, bursts, shreds) | Moth: cells 4, 5 (wings out, wings up) |
| Registration | The balloon's body sits in the same 14 × 19 px box in cells 0–2, so it doesn't drift. Checked on all five colours | The body stays in the same columns in both cells |

Cells are numbered left to right, then down. The sheets aren't edited; any fix is on the node.

## The cycle spec: the balloon's float

- **Frames:** four keys over three cells, out and back: 0, 1, 2, 1.
- **Frame rate:** 24 fps, each cell held 6 frames (0.25 s).
- **Keys:** frames 0, 6, 12 and 18 (0, 0.25, 0.5, 0.75 s). Length 24 frames, 1.0 s. `Animation.step` 1/24 s.
- **Track:** a value track on the `Sprite3D`'s `frame`, `UPDATE_DISCRETE`.
- **Loop mode:** `Animation.LOOP_LINEAR`.
- **The seam rule, for a frame track:** no duplicate across the wrap: the last key is cell 1 and the first is cell 0. The gap from the last key to the length (0.75 s to 1.0 s) equals the key interval, 0.25 s.
- **The balloons:** three, red, yellow and blue, each 0.3 m across (`pixel_size` 0.3 / 14), tied low at the party by the speaker's table, with the body's middle about 0.7 m up. Each starts its float at its own offset, set by its own script, so they don't sway in step.

(Picked by me on 21 Nov 2026 from Claude Code's options, its recommendation: out and back, 1 s. The plain 0, 1, 2 loop snaps the string back to straight at every wrap.)

## The phase table: the jump

At **24 fps**, `Animation.step` 1/24 s, the importer's rate for this rig. Frame 0 is the physics tick F is seen. Every boundary below falls on a physics tick (2 frames = 5 ticks).

| Phase | Frames | Begins on | Seconds | Physics ticks | What the player may do | What the game reads |
|---|---|---|---|---|---|---|
| **Startup:** the crouch | 2 | frame 0 | 0 – 0.083 | 0 – 4 | It can't be cancelled: the jump will happen. Moving and steering as on the ground today. F again does nothing; letting go of F still takes off, as a small hop | On the floor; `jumping` true from frame 0 |
| **Active:** the bite | 4 | frame 2 (takeoff) | 0.083 – 0.25 | 5 – 14 | Steer at `AIR_CONTROL`; let go of F to cut the rise | **The bite:** a balloon whose middle is within 0.25 m of his mouth pops (one a jump) |
| **Recovery:** the rest of the air | to landing: about 6.4 more frames held, none on a tap that lands early | frame 6 | 0.25 – landing | 15 – landing (31 held, 17 on a tap) | Steer; a press up to 0.12 s before landing is kept | In the air; no bite |
| **Recovery:** the landing | 4 | landing | landing + 0.167 | landing + 0 – 9 | A kept or new F press starts the next crouch at once, cutting the landing; moving as now | `landed`, heard 6 m round as now |

**The keys built from it.**
- **`jump`**, length 12 frames, `LOOP_NONE`. Keys at frames 0 (standing), 2 (deep crouch, the push), 4 (stretched up, snout first), 6 (the bite's end, gathering) and 12 (paws reaching down, held until he lands).
- **`jump_land`**, length 4 frames, `LOOP_NONE`. Keys at frames 0 (paws down, the squash) and 4 (back in his stance).
- Two clips, not one, because the time in the air depends on how long F is held: `jump` holds its last pose until `landed`.
- Claude Code keys both in `anim.py` from this table and lists each key's time beside the frame it comes from.

**What changes in the game.**
- Takeoff now comes 5 ticks (0.083 s) after the press. Today it's on the press.
- The landing is 10 ticks (0.167 s). Today it's 0.2 s.
- During the jump his pose comes from these clips, not from seeking the run clip. Leaps from the hollow and hops keep the run clip as they are.

(Picked by me on 21 Nov 2026 from Claude Code's options, its recommendations: a 2-frame crouch and a 4-frame landing; the bite in the 4 frames from takeoff. Claude Code first recommended a 3-frame crouch and a 5-frame landing, and corrected itself the same day, before I'd written anything: at 24 fps only every second frame lands on a 60 Hz physics tick, so 3 frames would put takeoff between two ticks.)

## The state machine

The raccoon's clips are played by `raccoon_model.gd` from `_rigged_state()`, a code state table over `player.gd`'s state, on one `AnimationPlayer`. There's no `AnimationTree`, so there's no `advance_expression_base_node` or `advance_mode` to name.

| State | Its clip | Into it when | Out of it when |
|---|---|---|---|
| `idle`, `walk`, `run`, `sneak`, `bored`, `sleep`, `climb` | the clip of the same name | as today | as today, or F (to `jump`) |
| `jump` (new) | `jump` | F seen, or kept from up to 0.12 s before landing, while on the floor or within 0.1 s of leaving it | `landed` (to `jump_land`) |
| `jump_land` (new) | `jump_land` | `landed` | 10 ticks later, back to the state for how he's moving; or F (to `jump`) |

The balloon's float runs from its scene's start. When a bite lands in the active frames, the balloon's script plays `pop` once, then hides the balloon. The moths' driver shows them while the fire `burning()`, and hides them while it doesn't.

## The two clocks

| Clip | Its player | `callback_mode_process` | Advances on |
|---|---|---|---|
| `jump`, `jump_land` | the rig's `AnimationPlayer`, inside the imported scene | `ANIMATION_CALLBACK_MODE_PROCESS_IDLE` (read back: 1), left as it is | the process tick |
| `float`, `pop` | each balloon's `AnimationPlayer` | `ANIMATION_CALLBACK_MODE_PROCESS_IDLE`, set in its scene | the process tick |
| the moth's `flutter` | the moths' `AnimationPlayer` | `ANIMATION_CALLBACK_MODE_PROCESS_IDLE`, set in its scene | the process tick |

- No `AnimatedSprite2D` or `AnimatedSprite3D` is used.
- **Gameplay reads the jump on the physics tick.** `player.gd` counts ticks from the press: takeoff at 5, the bite open on ticks 5–14, then the landing's 10. The bite is checked on the physics tick.
- The clips are keyed from the same table, so a boundary is the same instant in both. The pose shows it on the next process tick. The largest disagreement is predicted to be one physics tick, 1/60 s (0.017 s), and is to be measured.
- No method tracks.

## Boundaries

(What this change must not touch.)
- Collision, the campers' states and timings, the tutorial, the existing tests' expectations, my `shaders/`, my Assignment 6 effects, and every other object stay as they are, except where this brief names a change.
- Movement and input stay as they are, except two jump timings: takeoff 5 ticks after the press, and the 10-tick landing. No new keys.
- **Named changes:**
  - the two new raccoon clips;
  - the raccoon's loop modes moved from `raccoon_model.gd:385` into `raccoon_v2.glb.import`'s per-animation settings;
  - the jump's state in `player.gd` and `raccoon_model.gd`;
  - a new task, "Pop the balloons", under Rock the party, with the hint "Jump and bite all three.": three balloons, the bite check, each pop heard as far as his laugh (`HEAR_CHITTER`, 8 m), and the task ticked when all three are popped;
  - the moths and their driver;
  - `detect_3d/compress_to` set to 0 on the two sheets.
- Presentation code may read game state; it never writes it. The bite check, the pops and the task are game code.

## The evidence split

| Rule | Checked by | How |
|---|---|---|
| Every track resolves to a real node and property or bone | Read-back | Branching on track type: a bone track names a bone of the `Skeleton3D` |
| The jump's keys at the phase table's frames, `step` 1/24, `LOOP_NONE`; the seven loops `LOOP_LINEAR` | Read-back, from an empty import cache | Key times within half a frame (1/48 s), never `==` |
| The float's keys (cells 0, 1, 2, 1 at 0, 0.25, 0.5, 0.75 s), length 1 s, `step` 1/24, `LOOP_LINEAR`, `UPDATE_DISCRETE`, every cell below `hframes × vframes` | Read-back | The same, against the balloon's scene |
| The seam: no duplicate across the wrap, and the last gap equals the interval | Read-back, then my eyes | Five wraps at normal speed |
| The state machine plays `jump` and `jump_land` on the right states, and every clip it asks for exists | Structure test and state test | Real input through `Input.parse_input_event`, reading `current_animation` |
| Takeoff on tick 5, the bite on ticks 5–14 only, a 10-tick landing | Pins (re-pinned as this brief predicts) and edge tests | An input, or a balloon at his mouth, one tick before, on and one tick after each boundary |
| An interrupt in each phase does what the table says | Edge tests | F again, F let go, and a move key in each phase |
| One authority over each animated node | Structure test, then my reading of the code | Only the named script calls `play()` or `seek()` on each `AnimationPlayer` |
| How the jump reads, phase by phase | The frame strip, then my eyes in play | At 1280 × 720, many jumps, an interrupt in each phase |
| The balloons and the moths against the camp at night | My eyes | Over the darkest and lightest ground they're seen on |
| The task: three pops tick it, each pop is heard | A state test | Through real input |

## The frame strip

- **The preview's background:** the camp's party area by the speaker's table, with a red balloon at his mouth's height on a held jump. It uses the game camera's angle and distance, at night, as in play.
- **The trigger:** F at frame 10, at 30 fps, held; captured with `--quit-after 60`.
- At 30 fps the boundaries fall between frames, so both sides are read.

| Frame | Time after F | What it should show |
|---|---|---|
| 10 | 0 | F: still standing, the crouch starting |
| 12, 13 | 0.067, 0.1 (takeoff at 0.083) | The deepest crouch, then just off the ground, stretching up |
| 17, 18 | 0.233, 0.267 (the bite closes at 0.25) | Snout up at the balloon, which pops in the window; then gathering |
| 25, 26 | 0.5, 0.533 (landing at about 0.517) | Paws reaching down, then touching down, squashed |
| 30, 31 | 0.667, 0.7 (the landing ends at 0.683) | Rising out of the squash, then back in his stance |
| 40 | 1.0 | In his stance, the balloon gone |

## Predicted failures

| # | What could go wrong | The check that would catch it |
|---|---|---|
| 1 | The loops come from runtime code, so from an empty import cache the seven clips import as `LOOP_NONE` and only the code hides it | The read-back from an empty cache, once the runtime line is gone (mutation 4) |
| 2 | The float's frame track is left on continuous updates, so the cells change halfway between keys | The read-back's update-mode check |
| 3 | A balloon is sliced on the wrong grid (3 × 1, or 6 × 1), showing the wrong cells with no error | The read-back's `hframes`, `vframes` and frame-range checks |
| 4 | The run clip's seek for leaps still runs during the jump: two writers to one `AnimationPlayer` | The state test reads `current_animation` as `jump` on every tick of the jump |
| 5 | The bite is read from the clip's position, on the process tick, so whether a pop lands depends on the frame rate | The edge tests at 30, 60 and 144 fps |
| 6 | `step` is left at its default 1/30 s, so the clips' keys snap off the 24 fps grid | The read-back's `step` check |

## Short answers

1. **Which route does each clip use, and what does that route's read-back see that the other route's does not?**
   The jump is on the imported 3D rig; the balloon's float is a `Sprite3D` with an `AnimationPlayer` frame track.
   - The rig's read-back sees bone tracks, whose subname is a bone of the `Skeleton3D`, not a property. It sees loop modes that only last if they're in the importer's settings, so it has to run from an empty import cache.
   - The frame track's read-back sees a value track on `frame`: its discrete update mode, and whether every key is a cell the sheet has (below `hframes × vframes`). Neither of those exists on a bone track.
2. **If your frame track is left on continuous updates, what does the sprite show between two keys, and why?**
   The cell changes partway between keys instead of on them. Continuous updates interpolate `frame` between the two keys' values, and the integer shows whichever cell that value becomes; how it rounds on 4.7.2 is to be seen. Where two keys are more than one cell apart, it sweeps through every cell in between: on a plain 0, 1, 2 loop, from cell 2 back to cell 0, it would flash cell 1.
3. **Your brief is in frames at your stated frame rate. What will `Animation.step` be, and what happens to your key times if you leave it at its default?**
   1/24 s (0.0417), one frame at 24 fps; the rig's clips already import with it. At the default 1/30 s, keys set in the editor snap to the 30 fps grid. For example, 0.25 s is 7.5 thirtieths, so it lands at 0.233 or 0.267 s, off the table. The read-back checks `step` and every key time to within half a frame.
4. **Which node is the one authority over each animated node, and what else in your project could write to it?**
   - **The rig's `AnimationPlayer`:** `raccoon_model.gd`, `_change_animation()`. In the same script, `seek()` for leaps and hops and `forced_animation` for screenshots could also write to it; the jump's states keep them out. The `SkeletonModifier3D`s (`raccoon_flex.gd`, `raccoon_eat.gd`, the eating IK) write his bones after it, by design, without touching the player.
   - **Each balloon's `AnimationPlayer`:** that balloon's own script. Nothing else.
   - **The moths' `AnimationPlayer`:** their driver.
5. **Which tick does each clip advance on, and which tick does gameplay read the fact your committing action's active window depends on? If they differ, what is the largest disagreement in seconds?**
   Every clip advances on the process tick (`ANIMATION_CALLBACK_MODE_PROCESS_IDLE`). Gameplay reads the bite window on the physics tick, counting ticks from the press. They differ: the pose can show a boundary up to one physics tick after the game has acted on it, 1/60 s (0.017 s). This is predicted, and is to be measured.
6. **For your cycle: what is the seam rule for its track type, and what would a duplicated frame at the wrap look like in play?**
   A frame track has no duplicate across the wrap, and the gap from the last key to the length equals the key interval. Here the last key is cell 1 and the first is cell 0, 0.25 s apart, the same as every other gap. A duplicated frame, say keys 0, 1, 2, 1, 0 with the last 0 at the end, would hold the straight string for twice as long: a hitch in the sway once a second.
7. **If your rig is imported: where does loop mode have to live so that a reimport keeps it, and how will you prove it survived an empty import cache?**
   In `raccoon_v2.glb.import`'s per-animation settings (`_subresources`, under each animation, `settings/loop_mode`), not in the scene and not in code. To prove it: delete `.godot/`, run `--import`, and run the read-back. It must read `LOOP_LINEAR` on the seven loops and `LOOP_NONE` on `jump` and `jump_land`. With `raccoon_model.gd:385` removed, nothing else can set them.

---

**The clips' jobs, in my own words.**
- **The jump:** "The jump tells the player the raccoon is airborne, to reach things not generally reachable." (21 Nov 2026; Claude Code added the capital and a comma.)
- **The balloons:** "Balloon is one of the tasks that enables user to spoil the party, and one of the movable objects within the task, so that helps." (21 Nov 2026, as I wrote it.)
- **The moths (not graded):** "an indicator of the fire being on, and like surveillance being on." (21 Nov 2026, as I wrote it.) While the fire burns, standing in its light he's seen half as far again, as the smoke already shows.

**Provenance.**
- **My decisions** (21 Nov 2026):
  - the jump as the committing action;
  - adding the crouch;
  - the bite window;
  - the balloons as the graded loop;
  - the moth kept as an extra;
  - Pop the balloons as the new task;
  - the jobs, in my own words.
  Each was picked from Claude Code's options, as marked.
- **Claude Code's specifics, kept at my word** (21 Nov 2026, "Keep them"):
  - three balloons, red, yellow and blue, 0.3 m across, their middles about 0.7 m up by the speaker's table;
  - the bite's reach of 0.25 m, and one pop a jump;
  - each pop heard 8 m round;
  - the hint "Jump and bite all three.";
  - the cones seeing a jump from the press, and E and C unchanged in every phase;
  - the crouch moving as on the ground, and not cancellable;
  - the edge tests stepping in physics ticks.
- **Claude Code's contributions:**
  - the options, and the facts from the code;
  - finding and downloading the sheets, and checking their slicing;
  - the numbers in the phase table and cycle spec;
  - the state table, the evidence split, the strip, the predicted failures, and the drafts of the short answers;
  - this draft of the brief.
- **Generative models:** none.

---

### Revised 21 Nov 2026: a held jump lands 25 ticks after takeoff (the pins)

The pins (`tests/jump_pins.gd`, `1232706`) measured the jump as it is today. Four of the brief's worked-out numbers are off, and each is replaced here. The original text stays above, as this file's rule is.
- **A held jump** lands **25 ticks after takeoff (0.417 s)**, not 26 (0.433 s). It still peaks at 0.511 m. The game counts him down on the tick his capsule is back on the floor, a tick before the worked-out height reaches 0.
- **A quick tap** (F let go the tick after it's pressed, as a quick key press is) peaks at **0.228 m** and still lands after 12 ticks. The brief's 0.183 m assumed F let go at the instant of takeoff, which no key press does.
- **A press kept from before landing** takes off **the tick after he lands**, not on it: he's counted down after that tick's takeoff check.
- **The pins' "tick after F"** is this brief's frame 0: the test presses F on one tick, and the game sees it on the next.

**What it changes in the phase table** (frame 0 is the tick F is seen; takeoff on tick 5, as the brief has it):
- **Landing:** a held jump lands on **tick 30, 0.5 s, exactly frame 12** (was tick 31, about 0.517 s). A quick tap lands on tick 17, 0.283 s. The landing then ends on tick 40 (0.667 s, frame 16) for a held jump.
- **`jump`'s length:** its 12 frames now end exactly as a held jump touches down. Its last key, "paws reaching down", is held only through a longer fall (off a ledge, say).
- **A kept press:** from the landing, the next crouch starts on the tick after he lands, as a kept press does today.

**What it changes in the frame strip** (F at frame 10, at 30 fps):
- the landing at 0.5 s falls exactly on **frame 25**: touching down, squashed;
- the landing's end at 0.667 s falls exactly on **frame 30**: back in his stance;
- the frames to read are 10, 12, 13, 17, 18, 25, 30 and 40.

(Drafted by Claude Code on 21 Nov 2026 from the pins' measurements. Kept by me the same day, before any clip was set up: "Keep and commit".)

---

### Revised 21 Nov 2026: F while asleep or climbing, the task's tests, and the extras' timings (Step 5's findings)

The Step 5 plan (`design/a7/session-5.jsonl`) found four things the brief didn't settle. This revision settles three of them; the fourth (a finished one-shot reads `current_animation` as `""`, so the clip check uses `assigned_animation`) is code, not the brief's.

**F while asleep or climbing.** The state table said F starts `jump` "from all seven states". Today F does nothing while he's asleep (input is locked), and up a tree it hops him off, as E does. From now:
- **Asleep, in the hollow:** F wakes him into the leap out, exactly as a move key does today: he wakes, uncurls and leaps out, posed through the run clip as before. This is an input change: F joins the move keys as a way to wake him. It doesn't start `jump`.
- **Climbing, on the trunk or a limb:** F hops him off as today, with the same timing and the same path, as E still does. The hop is now shown with the jump's clips: `jump` from its takeoff pose (frame 2, so no crouch, since he's already leaving the tree) until he's down, then `jump_land`'s 4 frames. This is presentation only: the hop's timing, movement and input are unchanged, and there's no bite in it.
- This replaces "Leaps from the hollow and hops keep the run clip". The leap out of the hollow, the dive into the bush and its hop out, the startle's leaps and the hop to and from the rest spot keep the run clip. Only the hops off a tree change.
- **In the state table:** from `sleep`, F gives the leap out, not `jump`. From `climb`, F gives the hop off, shown as `jump` from frame 2, then `jump_land`.

**The task's tests.** "Pop the balloons", a new sub-task of Rock the party, changes five existing tests. Each change is only the new task, nothing else:
- `scripts/cones_test.gd:107`, `scripts/tasks_test.gd:74` and `scripts/tutorial_test.gd:268`: the expected task-id strings gain `balloons` after `bearbag`.
- `scripts/cones_test.gd:160` ("Rock the party is ticked off"), `scripts/tasks_test.gd:232` ("All six tasks done", now seven) and `scripts/sound_test.gd:168` ("Every task done"): each still expects `true`. Each test now also ticks `balloons` on its way there, as it ticks the other sub-tasks.
- Their checks' names may change to match ("All six" becomes "All seven"); their counts of checks stay the same.

**The extras' timings and places** (not graded; each gets a light read-back like the float's):
- **The balloon's `pop`:**
  - cells 3, 4, 5, each held 2 frames at 24 fps;
  - keys at 0, 2/24 and 4/24 s; length 6/24 s (0.25 s); `step` 1/24; `LOOP_NONE`; discrete;
  - played once by the balloon's own script when it's bitten, then the balloon is hidden. It goes in the balloon scene's library beside `float`, as `animations/balloon_pop.tres`.
- **The moths' `flutter`:**
  - cells 4, 5 of `bugs.png`, each held 2 frames at 24 fps;
  - keys at 0 and 2/24 s; length 4/24 s; `step` 1/24; `LOOP_LINEAR`; discrete;
  - the seam: the last cell (5) differs from the first (4), and the last gap (2/24 s) equals the interval.
  - It's saved as `animations/moth_flutter.tres`.
- **The moths:**
  - four, round the campfire, each circling 0.55–0.9 m out and 0.85–1.5 m up, each 0.1 m across (`pixel_size` 0.1 / 8), billboarded with nearest filtering;
  - each starts its flutter at its own offset, so they don't flap in step;
  - shown while the fire `burning()`, hidden while it isn't, by their driver, which reads the fire and writes nothing in the game;
  - `bugs.png`'s `detect_3d/compress_to` set to 0.
  - This is as the throwaway preview showed them, and that preview is not reused.

(Drafted by Claude Code on 21 Nov 2026 from my answers to Step 5's findings: "Make F jump there too", then "F wakes him into the leap out" and "The hop off uses the jump clips"; "Draft a brief revision"; and "Add them" for the extras' timings, which are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 21 Nov 2026: the balloon is a low-poly sheet I generated, and it's out of the camp with the girl

The pixel-art balloons didn't suit the game ("look absolute trash, don't suit the game at all"): flat toy-bright pixels in a matte, low-poly camp at night. They're replaced by a low-poly balloon I generated. Everything else about the balloon stays: the grid, the frame order, the float's and the pop's keys, its scene, its script and the task.

**The sheet.**
- **Generated by me** with Google Gemini (its version wasn't recorded), from a prompt Claude Code wrote: `design/a7/balloon-prompt.txt`. Whether I used it word for word or added follow-ups wasn't recorded. No artist, brand or character is named. SOURCES.md has the model and its terms.
- **The file kept** is the copy I pasted into the session: `assets/sprites/balloon_lowpoly/balloon_lowpoly_gemini.webp`, 765 × 1024, 26,338 bytes, SHA-256 `b11e42f1def7e3d22a6b181b23dcb3b9e4c1202ad01aa54f890cbfe0e4ce2ddf`. It's a re-compressed WebP; Gemini's own file wasn't kept ("Use this copy").
- **Made into the sheet** by `tools/make_balloon_sheet.gd`, a committed script, run headless. It does four things, and nothing is resampled or repainted:
  - keys the green to transparent, with the green spill taken out of the edges and the string;
  - lines up the float's three frames, moving cells 1 and 2 by 1 and 2 px so the body's box is the same in all three;
  - clears a 3-px frame round each cell, where Gemini's faint lines between the cells crossed;
  - writes `assets/sprites/balloon_lowpoly/balloon_lowpoly.png`, 765 × 1024, SHA-256 `cb5ea4a45aa5541c640234a8a0b99326ccb98758c11310c31ccbac75f9967b7b`.

**The slicing, the same as before:**
- cells of 255 × 512 px, `hframes` 3, `vframes` 2;
- float cells 0, 1, 2 (only the string sways);
- pop cells 3, 4, 5 (a tear, the burst, the shreds).

The float's keys (0, 1, 2, 1 at 0, 0.25, 0.5 and 0.75 s) and the pop's (3, 4, 5, 2 frames each) are unchanged. **Registration:** the body sits in the same 163 × 204 px box at (45, 41) in cells 0–2 (measured by the script).

**On the node.**
- **One off-white sheet for all three balloons,** each tinted with the `Sprite3D`'s `modulate`: red, yellow or blue, in the camp's matte palette. So all three share the same frames.
- **Size:** still 0.3 m across, now across a 163 px body, so `pixel_size` is 0.3 / 163. `offset` is (1, −113) px, so the node's origin is the body's middle and the 0.7 m height and the 0.25 m reach are measured from it.
- **Filtering:** smooth filtering with mipmaps, since it's no longer pixel art. Its import is lossless with mipmaps on and `detect_3d/compress_to` 0.
- **Lighting:** shaded, so the night and the fire light it like the camp's props.

**The old sheets.** The five CC-BY-SA pixel-art sheets (`assets/sprites/balloons/`) and their ATTRIBUTION.md come out of the repo; they're in history at `d878213`. With them out of the game and the film, their credit leaves SOURCES.md's Assignment 7 section. The section notes that they were used, then replaced.

**What changes with it:**
- `props/party_balloon.tscn`: the texture, filtering, size, offset and lighting;
- `props/party_balloon.gd`: the colour picks a tint, not a sheet;
- the read-back's and the task test's expected sheet: the low-poly one, tinted, in place of "one of the five balloon sheets". That's a read-back's expected value changing with a kept change, the brief revised to match, as the course allows.

**Where the balloons are, and the girl.** They were tied by the speaker in the middle of the party, for no reason in the game ("why are the balloons randomly kept in the middle of the camp?").
- **The place:** the three balloons are now tied at a clear spot just outside the camp, beyond `CAMP_ZONE` (12.5 m from its middle). The exact spot is picked in the build where the ground is clear and she can walk to it, then named in its commit.
- **The girl minds them:** a new step in her routine. She walks out to the balloons and stays by them about as long as a dance (30–45 s, `GIRL_DANCE_TIME`), then goes back to the party. The rest of her routine (dancing, warming her hands) is as before.
- **Scaring her off:** what she already does when she sees him. She runs to her protector and cowers (`camp_person.gd`), unchanged, and that leaves the balloons free. Her protector and the others react as they already do.
- **Popping:** any time, with no new rule. If he sneaks up unseen and bites, it pops; scaring her off first is the easy way. Each pop is still heard 8 m round, so out there it may not reach the party.
- **These are named changes** to the campers' routines, which were otherwise out of bounds. Only the girl's routine changes, by this one step. If an existing test expects her old routine, the plan stops and says which test and line.

(Drafted by Claude Code on 21 Nov 2026 from my answers: "give me a prompt u need i will create the assest for u", then the image, then "Use this copy"; and, for the place, "have the girl use somewhere in the out side of the camp area we initially scare her make her run away to pop them", then "Minding the balloons" and "Any time". The keying, alignment, tints, size, offset, filtering and lighting, and the routine step's length, are Claude Code's. Kept by me the same day: "Yes, both".)

---

### Revised 21 Nov 2026: the girl's new step comes after warming her hands (the tasks test)

The build stopped, as the last revision told it to. `scripts/tasks_test.gd` expects the girl's old routine: after warming her hands she's back dancing within 15 s (lines 100–103).
- **Where the step goes:** after warming her hands. Her routine becomes dance → warm → mind the balloons → dance. That way the test's line 84 ("roast drink warm") still holds as it is.
- **`scripts/tasks_test.gd:100–103` changes to match**, and only there:
  - after `warm` is cut short, she walks out to the balloons;
  - that step is cut short too, the same way (`_step_left = 0.01`);
  - then she's back dancing, as the check still expects (`true`).
  - The check's name may change to say so. Its count stays the same.

(Drafted by Claude Code on 21 Nov 2026 from the build's report. Kept by me the same day: "Yes, both".)

---

### Revised 21 Nov 2026: the balloons are 3D, and the moth is the graded sprite clip

My generated balloon sheet looks right as a picture, but in the game it's a flat card: a `Sprite3D` facing the camera beside the camp's real 3D props. "it looks weird in the game". So the balloons become real low-poly 3D, and the sprite-sheet clip the course grades moves to the moth, which is already built and checked.

**The two clips now:**

| | What it is | Route | Its job | Loops or commits | Its one authority |
|---|---|---|---|---|---|
| **The jump** | unchanged | Imported 3D rig | unchanged | **Commits** | unchanged |
| **The moth's flutter** | Four moths flapping round the campfire while it burns | `Sprite3D` with an `AnimationPlayer` frame track | "an indicator of the fire being on, and like surveillance being on" (my words, above) | **Loops** | Each moth's own `AnimationPlayer`, played and sought only by the moths' driver, `props/moths.gd` |

- **The moth's sheet** is as "The sheet, for each sprite clip" gives it: madameberry's CC0 "Ambient Pixel Art Insects", the zip as downloaded, `bugs.png` from it, 8 × 8 cells, `hframes` 4 × `vframes` 3, the moth cells 4 and 5.
- **Its cycle spec** is the one the revision of the extras gave:
  - cells 4, 5, each held 2 frames at 24 fps;
  - keys at 0 and 2/24 s; length 4/24 s; `step` 1/24; `LOOP_LINEAR`; discrete.
  - The seam rule for a frame track: the last cell (5) differs from the first (4), and the last gap (2/24 s) equals the interval. So no frame repeats across the wrap.
- **Its read-back** is `tests/test_moth_flutter.gd`: the course's track check, discrete updates, every key inside the sheet (below 12), key times within half a frame, `step` exactly, `LOOP_LINEAR`, the seam. Its state check is `tests/test_moths_state.gd`.
- **The mutations** move with it:
  - the loop flip sets `flutter` to `LOOP_NONE`;
  - the bad cell keys cell 12, which `bugs.png` doesn't have.
- **Registration** is checked on the moth's two cells.
- **Its job** as a gameplay signal overlaps the smoke's (the fire is lit). That's what I chose it to say.

**The balloons, now 3D:**
- **The model:** low-poly balloons built in code like the camp's other props: a faceted egg-shaped body with few sides, a small knot and a thin string, matte and flat-shaded. Each is tinted with the same red, yellow and blue as before, 0.3 m across, its middle about 0.7 m up.
- **Their bob:** a clip saved as a resource on each balloon's own `AnimationPlayer`. It's a gentle rise and fall with a slight sway, `LOOP_LINEAR`, each balloon starting at its own offset.
- **Their pop:** a short clip saved as a resource (a quick swell, about 0.1 s), then the balloon is hidden.
- **Authority:** the balloon's own script plays them, the only caller of `play()` on that player.
- **Not graded:** both clips get a light read-back.
- **Unchanged:** the task, its place outside the camp, the girl minding them, the bite check and the pops' noise.

**What goes:**
- the 2D balloon's `float` and `pop` clips (`animations/balloon_float.tres`, `animations/balloon_pop.tres`), its `Sprite3D` scene setup, and their read-backs (`tests/test_balloon_float.gd`, `tests/test_balloon_pop.gd`);
- the course's track check, which the moth's read-back borrows from the float test: it moves to the moth's test (or a small shared helper), unchanged;
- my generated sheet, its import files and `tools/make_balloon_sheet.gd`: out of the repo, kept in history at `7bd4aea`. SOURCES.md notes it was made and then replaced.
- `tests/test_balloon_task.gd` changes only where the balloon's look does (its sprite and sheet checks become the 3D balloon's).

(Drafted by Claude Code on 21 Nov 2026 from my answer, "3D balloons, moth graded". The balloons' build, the bob's and the pop's clips, and the removals are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 21 Nov 2026: the tasks test settles the fire keeper too; what the girl does out there

Part 2 is built: the balloons are beyond `CAMP_ZONE`, and the girl minds them after warming her hands. The build stopped on two things.

**`scripts/tasks_test.gd` fails 3 of its 48 checks:** the marshmallows, "nobody noticed", "a man snatches it back". Nothing it measures changed. The girl's longer walk out and back, about 25 s more game time, moves where the fire keeper's routine has reached. Now he's stoking the fire as the raccoon unzips the backpack, sees him, and raises the alarm. The test's `_settle()` (lines 311–321) puts the camper, the man and the girl at a fixed step before each scene, but never the keeper.
- **The fix:** `_settle()` also puts the fire keeper at a fixed step of his routine, the first (eating at the table, away from the backpack), as it does the other three.
- **Only how it measures changes.** No expected value changes, and the count stays 48. That's what CLAUDE.md allows a test.

**What the girl does when she sees him at the balloons.** The revision said she "runs to her protector and cowers". The unchanged code (`camp_person.gd:929-940`) sends her behind her protector only when he's within 6 m. At the balloons he's about 14 m away, so she backs off from the raccoon a few steps and cowers there. That's what she does anywhere her protector is far. Her reactions stay unchanged, and the brief now says what they are: seen at the balloons, she backs off and cowers; that still leaves the balloons, and him, free. The test checks that.

(Drafted by Claude Code on 21 Nov 2026 from the build's report. Kept by me the same day: "Keep it".)

---

### Revised 21 Nov 2026: the jump plays as it did before, in three phases of its own; the bite comes out

"remodel the jump for the assignment's requirement but it can't be just a jump and bite, it will be like it was previously". The crouch and the bite made the jump into a balloon-popping move. It goes back to the jump the game had, a general move for reaching things (my job line). Its phases now come from that jump itself.

**The movement, back to before** (`scripts/player.gd` as at `dc8ff17`'s jump):
- he takes off on the tick F is seen, with no crouch, and the same lift;
- letting go of F while he rises still cuts the height (`JUMP_CUT`);
- `JUMP_BUFFER`, `JUMP_COYOTE` and `AIR_CONTROL` as before;
- he soaks up the landing for 0.2 s (`LAND_TIME`, 12 ticks).

Step 1's crouch, `TAKEOFF_TICK`, the 10-tick landing, and `bite_open()`, `use_bite()` and `mouth_point()` all go.

**The phase table, replacing the one above and its first revision.** At 24 fps, `Animation.step` 1/24 s, for a held jump. Frame 0 is takeoff, the tick F is seen.

| Phase | Frames | Begins on | Physics ticks | What the player may do | What the game reads |
|---|---|---|---|---|---|
| **Startup:** the push and rise | 6 | frame 0 (takeoff) | 0–14 | Let go of F to cut the height; steer at `AIR_CONTROL` | `jumping` true (the cones see him); rising |
| **Active:** the top and the fall | 4 | frame 6 (the top) | 15–24 | Steer; a press up to 0.12 s before landing is kept | `jumping`; falling |
| **Recovery:** the landing | 12 ticks (4.8 frames) | landing (tick 25 held) | landing + 0–11 | A kept or new press starts the next jump at once | `landed`, heard 6 m round |

- A held jump peaks between ticks 14 and 15. The pins measured that it lands 25 ticks after takeoff, so the top falls exactly on frame 6 and the landing on frame 10.
- A tap (F let go early) peaks lower and sooner, and lands after 12 ticks. The startup is shorter; the clip simply hands over to `jump_land` when he's down.

**The keys built from it:**
- **`jump`**, re-keyed in Blender (`design/character/raccoon_v2/anim.py`, rebuilt with `anim_jump.py`, re-exported), length 10 frames, `LOOP_NONE`. Keys at frames 0 (the push-off, hind legs extending), 3 (stretched up, snout first), 6 (gathered at the top) and 10 (front paws reaching down), each key's time listed beside its frame.
- **`jump_land`** stays as it is (4 frames). The landing's 12 ticks hold its last pose for the 2 ticks after it ends.
- **A hop off a tree** plays `jump` from frame 0, its push-off, in place of frame 2.

**The bite comes out.** There's no bite in the jump. The balloons stay where they are, out by the girl, who still minds them, but they can't be popped until I give the balloon task its design. `scripts/camp_balloons.gd`'s bite check comes out. `tests/test_balloon_task.gd` keeps its checks of the balloons, their place and the girl, and its pop checks come out until that design.

**What the tests show:**
- **`tests/test_jump_states.gd`** changes with this revision: no crouch, no bite, the 12-tick landing, `jump` from frame 0 off a tree.
- **The pins (`tests/jump_pins.gd`)** go back to passing on the jump's timing: takeoff on the tick after F, a held jump landing 25 ticks later at 0.511 m, a tap's 12 ticks and 0.228 m, a 12-tick landing, the buffered press as before. The only pins the brief still says will change are the clips: `jump` and `jump_land` where the run clip was (the two "posed through the run clip", the clips in order, and the clip on the tick after takeoff). That's Step 6's re-pin.
- **`tests/test_raccoon_rig.gd`** reads `jump`'s new length (10/24 s) and its keys at 0, 3, 6 and 10.

(Drafted by Claude Code on 21 Nov 2026 from my answers: "Approve the remodel" and "Take the bite out now". The phases' boundaries and the clip's new keys are Claude Code's. Kept by me the same day: "Yes, all".)

---

### Revised 21 Nov 2026: the balloon task is "Let the balloons go"

"the ballons can be blown up by the girl maybe tie somewhere a bit outside on something near the camp and we can get it off and float them away to annoy the campers". This replaces popping, which the last revision took out. The balloons stay 3D, at the spot outside the camp, and the girl's step stays where it is in her routine.

**The girl blows them up:**
- On her first balloon step she sets out a folding camp chair at the spot, built in code like the camp's props.
- She blows up the three balloons one by one: each grows from a small, limp bud to full size over about 3 s, an `inflate` clip saved as a resource on the balloon's own `AnimationPlayer`.
- She ties each string to the chair as it's done, then goes back to the party.
- On her later balloon steps she minds them, as now.
- Until she's blown them up, there's nothing there to untie.

**He lets them go:**
- The three strings are knotted together low on the chair, in his reach. He walks up and presses E (grab) to tug the knot loose. That's the grab he already has; there's no jump in it.
- The bunch floats away: it rises about 8 m over about 5 s, swaying, then it's gone. That's a `float_away` clip, saved as a resource, on the bunch.
- That ticks the task. As before, he can do it whenever he can reach the knot unseen, or once he's scared her off.

**The girl calls the others:**
- When she sees the balloons float away, or comes back to find the chair empty, she's upset. She takes fright as she does on seeing him, and calls the others.
- Each of them comes to look where the balloons were tied, searching round the chair as they search after a fright (`camp_person.gd`'s search). That's a risk if he's still about.
- Then they go back to their routines.
- This is a named change to the campers' reactions: one new trigger (the balloons gone) for reactions they already have. How they search and what they do on seeing him are unchanged.

**The task:** "Let the balloons go", under Rock the party, with the hint "Untie them, let them fly." (5 words). It replaces "Pop the balloons" in `camp_tasks.gd`. The five tests the last task revision named keep its id, `balloons`.

**What goes and what changes:**
- The `pop` clip goes, and `inflate` and `float_away` come in. `bob` stays while they're tied.
- `scripts/camp_balloons.gd`: the chair, the inflating, the knot and the release, plus the girl's call.
- `scripts/campsite.gd`: her step now blows them up the first time.
- `props/party_balloon.gd` and `.tscn`: the new clips. The balloon's own script stays the only caller of `play()` on its player; the bunch's release is played by `camp_balloons.gd` on the bunch's own player, its only caller.
- `tests/test_balloon_task.gd` and `tests/test_balloon_3d.gd` change to match:
  - she blows them up and ties them;
  - E at the knot frees them, they float away, and the task ticks;
  - seeing it, or finding the chair empty, she calls the others, who search there.
- If an existing test expects the campers not to react to the balloons, the build stops and says which.

(Drafted by Claude Code on 21 Nov 2026 from my words above and my answers: "A camp chair or stake", "E at the knot", "The girl calls the others". The chair, the clips' timings and the hint are Claude Code's. Kept by me the same day: "Yes, all".)

---

### Revised 21 Nov 2026: every raccoon animation meets the assignment's requirements, not only the jump

The jump has its phase table, and the moth's flutter its cycle spec. The raccoon's seven looping clips are already in the rig's read-back (`tests/test_raccoon_rig.gd`: every bone track resolves, `step` is exactly 1/24, `LOOP_LINEAR`, from an empty import cache). They now get written cycle specs, and their seam is checked. Their keys aren't changed: the gaits are timed so his paws don't slide (`raccoon_model.gd`'s `GAITS`).

**The cycle specs.** All are made by `design/character/raccoon_v2/anim.py` at 24 fps, `Animation.step` 1/24 s, imported with `Animation.LOOP_LINEAR` set in `raccoon_v2.glb.import`'s per-animation settings. Each has 26 bone tracks (rotation and position, continuous):

| Clip | Frames | Length | How it's made (`anim.py`) |
|---|---|---|---|
| `idle` | 96 | 4.0 s | standing, glancing about |
| `walk` | 24 | 1.0 s | a trot, timed off its foot contacts |
| `run` | 16 | 0.667 s | a lope, the head steadied afterwards (`steady_head`) |
| `sneak` | 48 | 2.0 s | a stalk, one paw at a time |
| `bored` | 96 | 4.0 s | slumped on his rump |
| `sleep` | 96 | 4.0 s | curled up |
| `climb` | 24 | 1.0 s | belly to the trunk |

**The seam rule, for a continuous track:** each track's value at time 0 matches its value at the clip's length. `anim.py` makes them that way: it samples each loop at u = f / frames for f from 0 to frames, from a pose that repeats every cycle, so the last frame is the first again (for `run`, after its head is steadied too).

**The check:** `tests/test_raccoon_rig.gd` gains, for each of the seven loops, that every track's value at 0 and at the length match. Rotations are compared with `is_equal_approx`, accepting a quaternion or its negative, which are the same turn. Positions and scales are compared within 1 mm. A clip that hitched at the wrap would fail it. The jump's one-shots are left out: their last pose is their own.

**Every requirement the course sets for a looping clip, for each of the seven** ("do requirements for all the animations, not just jump"). A phase table is the course's requirement for a committing action, so the jump keeps its own; a loop's equivalent is its cycle spec and seam.
- **The cycle spec:** each clip's above. For the four gaits, `anim.py`'s own foot timing is written out in frames as their phases:

| Clip (frames) | Its phases at 24 fps, from `anim.py` |
|---|---|
| `walk` (24) | A trot. Front-left and hind-right down on frames 0–14, front-right and hind-left from 12 to about frame 2 of the next cycle (the pairs overlap: all four down at the hand-overs, about frames 1 and 13). The body is highest at the hand-overs and lowest mid-support (about frames 7 and 19). |
| `run` (16) | A lope. The hind feet land together on frame 0 and push off by about frame 7; the front feet land on frame 8 and push off by about frame 15. No foot is down at about frames 7.5 and 15.5, when the body rises. |
| `sneak` (48) | A stalk, three paws always down. The swings: hind-left frames 37–48, front-left 1–12, hind-right 13–24, front-right 25–36. |
| `climb` (24) | Diagonal pairs on the trunk: front-left and hind-right from frame 0, front-right and hind-left from frame 12. |

  `idle`, `bored` and `sleep` have no footfalls: they're slow cycles of the head, the tail and the ears (`anim.py` gives no action any breathing).
- **The read-back,** for all seven:
  - every bone track resolves;
  - the length is the spec's (frames / 24);
  - `step` is exactly 1/24;
  - `LOOP_LINEAR`, from an empty import cache;
  - the seam, as above.
- **The mutations** (Step 6): the loop-flip mutation is run on each of the seven in turn (`LOOP_NONE` in the importer's settings), and the read-back must fail each one. The broken-subname mutation covers their bone tracks too.
- **The state machine:** the structure test already asserts every clip the state machine can ask for exists, all nine. The state test (`tests/test_jump_states.gd`) gains a check, through real input, that each of the seven states plays its clip, read as `current_animation`:
  - idle: standing;
  - walk: W;
  - run: W with Shift;
  - sneak: Ctrl with W;
  - bored: standing still past `BORED_AFTER`;
  - sleep: in the hollow;
  - climb: on a trunk.
- **The two clocks:** all nine are on the rig's one `AnimationPlayer`, on the process tick. The one-tick lag measured for the jump is measured for a gait change too.
- **My eyes:** a preview scene, `previews/raccoon_loops_preview.tscn`, shows the seven loops side by side in the real camp at night, each looping, so I can watch each one's seam over at least five wraps at normal speed and at `--time-scale 0.25`. I write what I see in TEST-REPORT.md for each.
- **The jump's own requirements** (phase table, edge tests, pins, the strip and the tuning) stay the jump's, as the course asks of the committing action.

(Drafted by Claude Code on 21 Nov 2026 at my request: "Yes, add them", then "do requirements for all the animations not just jump". The numbers and the gaits' phases are from `anim.py` and the read-back. Kept by me the same day: "Keep it".)

---

### Revised 21 Nov 2026: what the jump really does at its edges (the edge tests)

The edge tests (`tests/test_jump_edges.gd`, `5c06182`) interrupted the jump one tick before, on and after each boundary, at 30, 60 and 144 fps. The jump is the original game's, unchanged, and in two places the phase table above promised more than it does. The game stays as it is; the table says what it really does ("Revise the brief").

- **Air control starts the tick after takeoff.** On the takeoff tick itself he still steers at full control. The game picks how hard he can steer before it starts the jump on that tick. Startup's "steer at `AIR_CONTROL`" holds from tick 1.
- **A press is kept for landing only within 5 ticks of it (0.083 s), not 0.12 s.** The kept press can only take off on the tick after he lands, and `JUMP_BUFFER`'s 0.12 s has run out by then for a press made earlier.
  - Measured on a held jump that lands on tick 25: a press on tick 20 (5 ticks before) is kept, and the next jump takes off on tick 26.
  - Presses on ticks 18 and 19 (7 and 6 ticks before) are dropped: no second jump, and the full 12-tick landing.
  - The active phase's "a press up to 0.12 s before landing is kept" now reads "within 5 ticks (0.083 s) of landing".
- **The top.** A held jump peaks on tick 13 (0.511 m). It's still rising into tick 14 (+0.024 m/s) and falling from tick 15, so letting go of F changes nothing from tick 15 on. The active phase still begins on tick 15. The table's "peaks between ticks 14 and 15" now reads "rises until tick 14, falls from tick 15". Letting go on tick 14 only lowers the very last of the rise.
- **The two clocks at 30 fps.** At 60 and 144 fps the clip shows each change one tick after the game, as predicted (0.017 s). At 30 fps a frame is two ticks, so the lag is one or two ticks: up to 0.033 s. Short answer 5's "largest disagreement" is 0.017 s at 60 fps or more, and 0.033 s at 30 fps.
- **The frame rate changes a quick tap.** Input arrives once a frame, so at 30 fps a tap's release is seen a tick later than at 60, and it peaks a little higher (0.269 m against 0.228 m). A held jump is the same at every rate.

**The edge test changes to match,** and only its expected values for these:
- air control from tick 1;
- a press within 5 ticks of landing kept, and 6 or 7 ticks before it dropped.

Every other check stays.

(Drafted by Claude Code on 21 Nov 2026 from the edge tests' measurements. Kept by me the same day: "Revise the brief", the choice that said the revision would state what the jump really does.)

---

### Revised 21 Nov 2026: the jump's frame strip

The strip above is the crouch jump's, from before the remodel. This one is the jump as it is now, for the preview `previews/jump_preview.tscn`.

- **The background:** the game's own level at night. He stands at the camp's edge by the fire (the developer menu's "free" point), at the game camera's pitch, yaw, field of view and distance, held where he took off, as the game's camera stays at a jump's take-off height.
- **The setup:** the campers' cones are off for the capture, so being seen doesn't break the jump off.
- **The trigger:** F is seen on **frame 10** at 30 fps, held, and let go once he's down. It's captured with `--fixed-fps 30 --quit-after 60`.
- **The log:** the preview writes `logs/jump_preview_frames.log`, one line a frame (the ticks since takeoff, his height, the game's state, the clip and its position), so frame N of the strip reads against line N.
- **The ticks:** at 30 fps each frame holds two physics ticks, and frame N shows the later one.

| Frame | Ticks since takeoff | What it should show (from the preview's headless log) |
|---|---|---|
| 10 | 0–1 | **Takeoff:** just off the ground (0.14 m), the push-off, hind legs extending (`jump` at 0 s) |
| 13, 14 | 6–9 | Rising (0.43, 0.48 m): stretched up, snout first (`jump` near its key at 0.125 s) |
| 16 | 12–13 | The peak (0.512 m, tick 13): gathering |
| 17 | 14–15 | **The top's boundary:** falling from tick 15, gathered (`jump` near its key at 0.25 s) |
| 21 | 22–23 | Coming down (0.11 m): front paws reaching for the ground |
| 22 | 24–25 | **Landing**, tick 25: touching down, squashed (`jump_land` at 0 s) |
| 27 | 34–35 | The landing's end: rising out of the squash, `jump_land` held at its last pose |
| 28 | 36–37 | **The landing's end**, tick 37: back in his stance (`idle`) |
| 40 | 60–61 | In his stance |

The frames to keep are 10, 13, 14, 16, 17, 21, 22, 27, 28 and 40. The rest of the sequence is deleted, as the course asks.

(Drafted by Claude Code on 21 Nov 2026 from the preview's headless run at 30 fps. What each frame should show is Claude Code's reading of the log, a prediction for me to check against the capture. Kept by me the same day: "Keep and commit".)

---

### Revised 21 Nov 2026: the jump's push-off key, bunched (tuning r1)

- **`jump`'s key at frame 0** (the push-off) now has the hind legs bunched under his hips: thighs folded, hind paws forward under his belly, the hips 2 cm lower. They drive straight out to the stretch at frame 3. Before, they started near straight, "hind legs extending".
- **Nothing else changes:** the frames, the timing, the other keys (3, 6, 10), `jump_land` and the phase table.
- **Why:** from my play, "the hind legs don't particularly move". Measured in the clip, the thigh's swing from frame 0 to frame 3 grew from 22.7° to 72.6°.
- **With it,** `tests/test_raccoon_rig.gd` counts a key the importer dropped as held when the keys either side are within 0.1°, so the shins, straight by frame 2, pass at frame 3.
- **TUNING.md** has the revision: what I saw, the change, Claude Code's prediction, the strips r0 and r1 and Claude's comparison, and my verdict.

(Kept by me on 21 Nov 2026 after play, from Claude Code's proposal in Step 7: "Yes, make r1", then "Yes, keep r1".)

---

### Revised 22 Nov 2026: a frame strip for each of the seven loops

"the thing we did for jump u havent done for other animations of the raccoon". The seven loops have their cycle specs, read-backs, mutations and state checks (the revision "every raccoon animation meets the assignment's requirements"). But that revision left the strip and the tuning to the jump. From now on, each loop gets a strip as the jump did, read against its cycle spec, and my verdict.
- **This replaces,** for the strip and the tuning only, "The jump's own requirements (phase table, edge tests, pins, the strip and the tuning) stay the jump's".
- **The phase table, the pins and the edge tests stay the jump's.** They test a committing action's timing at its boundaries, and a loop has no takeoff or landing. Each loop's timing (its length, `step` and seam) is already checked by the rig's read-back.

**The preview:** `previews/raccoon_loops_preview.tscn`, as built.
- It shows the seven loops side by side in the camp at night, at the game camera's angle and distance.
- Each copy plays its loop at rate 1 through the model's own `forced_animation`, so the model's script stays its `AnimationPlayer`'s only writer.
- **It gains a log,** `logs/raccoon_loops_preview_frames.log`:
  - one line a frame: each clip's position, its frame (the position × 24) and its wraps so far;
  - once, at the top: each copy's place on the screen, for the cropping.

**The capture** (mine, windowed, with Movie Maker):
- **24 fps, the clips' own rate,** so each captured frame is one frame of every clip: `--fixed-fps 24 --quit-after 240` (10 s).
- **Each strip is read from the clip's second wrap.** The first wrap blends in from his standing pose (0.2–0.3 s).
- **Each strip ends on the seam into the third wrap,** which comes at 8 s for the 4 s loops.

**The strips:**
- A committed tool script, `tools/crop_loop_strips.gd`, run headless, crops each kept frame round that loop's copy, at the place the log gives. Nothing is resampled.
- Each strip goes in `captures/loops/r0/<clip>/`, and the full frames aren't kept.
- For each frame below, the captured frame is the one where the log shows the clip on that frame in its second wrap.

**The frames each strip keeps** (clip frames at 24 fps). The last two of each row are the seam: the clip's last frame, then frame 0 of the next wrap.

| Clip (frames) | Frames kept | What each should show (from `anim.py` and the cycle spec) |
|---|---|---|
| `idle` (96) | 0, 24, 29, 48, 60, 72, 95 → 0 | Looking ahead (0); glancing to one side, near its farthest (24); the blink (29); back past the middle (48); the left ear's flick (60); glancing the other way (72); the seam |
| `walk` (24) | 0, 1, 7, 13, 19, 23 → 0 | The hand-over, front-left and hind-right taking his weight (0); all four down, the body at its highest (1); front-right and hind-left mid-swing, the body at its lowest (7); all four down, the other hand-over (13); front-left and hind-right mid-swing, the body low again (19); the seam |
| `run` (16) | 0, 4, 7, 8, 12, 15 → 0 | The hind feet landing together (0); the hind feet driving, the front reaching (4); the hind feet pushing off, just before the flight at about 7.5 (7); the front feet landing (8); the front feet driving (12); the front feet pushing off, just before the flight at about 15.5 (15); the seam, the hind feet landing again |
| `sneak` (48) | 0, 6, 12, 18, 24, 30, 36, 42, 47 → 0 | Three paws down in every frame. The front-left paw lifted mid-step (6), the hind-right (18), the front-right (30) and the hind-left (42). One paw setting down as the next lifts (0, 12, 24, 36); the seam |
| `bored` (96) | 0, 24, 36, 53, 77, 95 → 0 | Slumped on his rump, breathed in, the sigh at its top (0); breathed out, at his lowest (24); the tail's tip at the top of its flick (36); the slow blink (53); starting to breathe in (77); the seam |
| `sleep` (96) | 0, 48, 95 → 0 | Curled up, the same in every frame (see below); the seam |
| `climb` (24) | 0, 6, 12, 18, 23 → 0 | Front-left and hind-right gripping as front-right and hind-left finish their reach (0); front-right and hind-left reaching up mid-swing (6); all four gripping (12); front-left and hind-right reaching up mid-swing (18); front-left and hind-right finishing their reach (23); the seam |

**Then:**
- **My reading:** Claude Code reads each strip against this table in TUNING.md. These are Claude's claims, on fixture captures.
- **My verdict:** in play and in the preview, at normal speed and at `--time-scale 0.25`, each loop over five wraps.
- **A change only where I ask for one.** It's a tuning revision, as the jump's r1 was: what I saw, the one change, Claude's prediction, a second strip and my verdict.
- **How a changed loop is rebuilt:** only in `anim.py`, rebuilt alone, re-exported and fingerprinted, as r1 was. Its length, frames and seam don't change, and the rig's read-back still passes. A gait's timing stays as it is, since the gaits are timed so his paws don't slide (`raccoon_model.gd`'s `GAITS`).

**Found while drafting: `sleep` holds one pose.**
- `anim.py`'s `sleep()` doesn't change with time. Read back on 22 Nov 2026, no bone in the rig's `sleep` turns more than 0.04° over its 4 s.
- The revision of 21 Nov said "`idle`, `bored` and `sleep` have no footfalls: they're slow cycles of the head, the tail and the ears". That's true of `idle` and `bored` only.
- Its strip will show it holding still. Whether he breathes in his sleep is mine to decide after the strip, as a tuning revision.

**What changes with it:**
- the loops preview's log and its screen places;
- `tools/crop_loop_strips.gd`;
- `captures/loops/r0/`;
- a section for the loops in TUNING.md.

No game script, clip or test changes.

(Drafted by Claude Code on 22 Nov 2026 from my words above and "Yes, draft it". The frames to keep and what each should show are Claude Code's, from `anim.py`; `sleep`'s stillness is its read-back. Kept by me the same day: "Keep it".)

---

### Revised 22 Nov 2026: the short answers, for the clips as built

The seven short answers above were written for the first plan: the balloon's 2D float as the sprite clip, and the bite window as the jump's active phase. Neither is in the game now. These answers replace them, for the jump as it plays (its three phases from "the jump plays as it did before") and the moth's flutter as the graded sprite loop. The originals stay above, as this file's rule is. Every number here was measured on Godot 4.7.2 and is named with where it was measured.

1. **Which route does each clip use, and what does that route's read-back see that the other route's does not?**
   The jump (`jump` and `jump_land`) is on the imported 3D rig, `raccoon_v2.glb`, with the seven loops. The moth's flutter is a `Sprite3D` with an `AnimationPlayer` frame track (`animations/moth_flutter.tres`).
   - **The rig's read-back** (`tests/test_raccoon_rig.gd`) sees bone tracks: rotations and positions whose subname is a bone of the `Skeleton3D`, which the course's track check (`tests/track_check.gd`) looks up by track type. It sees loop modes that last only if they're in the importer's settings, so it's run from an empty import cache. And it sees continuous tracks, whose seam is each track's value at 0 matching its value at the length. It also found a fact of the route: the importer drops a key its neighbours already give, so a pose held across a key reads as held within 0.1°.
   - **The frame track's read-back** (`tests/test_moth_flutter.gd`) sees one value track on the sprite's `frame`, a property, not a bone. It checks the track's update mode (discrete), and that every key is a cell `bugs.png` has (below `hframes` × `vframes`, 12). None of those exist on a bone track. And no importer touches a `.tres`, so its loop mode can't be lost on a reimport.
   - **Each read-back failed when its route was broken** (`logs/a7-mutations/`):
     - the moth's track renamed to `.:fram`: 5 checks failed;
     - a key on cell 12: 2 failed;
     - each loop's mode flipped to `LOOP_NONE`, one at a time, the moth's and each of the seven raccoon loops: 1 failed each time.
2. **If your frame track is left on continuous updates, what does the sprite show between two keys, and why?**
   Measured on 22 Nov 2026 on a copy of the moth's clip, changed only in memory, sampled every 1/240 s. It depends on the track's interpolation as well:
   - **With the track's interpolation at nearest,** as shipped, continuous updates show nothing different. Nearest holds each key's cell until the next key, the same as discrete. So the read-back checks the update mode itself: the picture wouldn't show the mistake.
   - **With linear interpolation,** the value is blended between the keys, and the integer `frame` takes the nearest cell. So the cell changes halfway between keys, not on them: cell 5 shows from frame 1, not frame 2, and cell 4 comes back just after frame 3, not on frame 4. The flap's timing is off by a frame each way.
   - **Where two keys are more than a cell apart** (tried with 4 then 6), it shows every cell in between, both ways: cell 5 flashes between 4 and 6.
   - Discrete updates set the cell only on a key, whatever the interpolation. That's why the flutter is discrete.
3. **Your brief is in frames at your stated frame rate. What will `Animation.step` be, and what happens to your key times if you leave it at its default?**
   - **1/24 s (0.0417 s), one frame at 24 fps, on every clip:**
     - the rig's nine, from the importer's `animation/fps=24`;
     - the moth's flutter, from `step = 0.041666668` in its `.tres`.
   - **At the default 1/30 s,** keys set in the editor snap to thirtieths and land off the tables:
     - the flutter's second key, at 2/24 s (0.083 s), is 2.5 thirtieths, so it lands at 0.067 or 0.1 s;
     - the jump's stretch, at 3/24 s (0.125 s), lands at 0.133 s;
     - its reach, at 10/24 s (0.417 s), is 12.5 thirtieths, so it lands at 0.4 or 0.433 s.
   - **The read-backs compare `step` exactly** (`is_equal_approx`), and every key time within half a frame (1/48 s). Within half a frame wouldn't do for `step`: 1/30 s is only 0.008 s from 1/24 s. The first balloon read-back made that mistake, and it was fixed in `86e22ed` and proved in a worktree.
4. **Which node is the one authority over each animated node, and what else in your project could write to it?**
   - **The rig's `AnimationPlayer`:** `scripts/raccoon_model.gd`.
     - **What it does to the player:** it plays the clip `_rigged_state()` picks, sets `speed_scale` (1 for the jump's clips), and seeks twice: to hold the run clip for a leap, and to carry a gait's stride into the next.
     - **What else could write to it:**
       - that leap seek, which is kept out of the jump (`not jumping`);
       - `forced_animation`, set by the previews and screenshot flags, though the model's script still does the playing;
       - the three `SkeletonModifier3D`s (`raccoon_flex.gd`, `raccoon_eat.gd` and the eating IK), which write his bones after it, by design, without touching the player.
     - **What `player.gd` writes:** only the model's inputs (`jumping`, `landing`, `jump_id`).
     - **The state test checks it:**
       - all 5 of the script's `play()`, `seek()` and `speed_scale` calls are on `_anim`;
       - no other script reaches `_anim`;
       - `player.gd` has no `AnimationPlayer`.
   - **Each moth's `AnimationPlayer`:** the moths' driver, `props/moths.gd`. It plays `flutter` once on each moth and seeks it to that moth's own offset. Nothing else plays it, and the moths' state test checks that the driver plays and seeks only the moths' players.
   - **Not this change's:** the dancers' players already have two writers (`camp_person.gd` plays them, `campsite.gd` seeks them to the beat). They're left as they are, and not copied.
5. **Which tick does each clip advance on, and which tick does gameplay read the fact your committing action's active window depends on? If they differ, what is the largest disagreement in seconds?**
   - **Every clip advances on the process tick** (`ANIMATION_CALLBACK_MODE_PROCESS_IDLE`):
     - the rig's player, read back as 1;
     - the moths' players, set in `props/moths.tscn`.
   - **Gameplay reads the jump on the physics tick.** The active window, the top and the fall (ticks 15–24 of a held jump), is counted in physics ticks from takeoff. So are the landing and its 12 ticks, and `landed`. Nothing in the game reads the clip's position.
   - **They differ, measured** (`tests/test_jump_states.gd`, `tests/test_jump_edges.gd`): the clip shows each change one physics tick after the game.
     - That's 0.017 s for the jump at 60 and 144 fps, and for a gait change at 60 (walk to run, 1 tick).
     - At 30 fps a frame holds two ticks, so it's one or two ticks: **the largest disagreement is 0.033 s, at 30 fps.**
6. **For your cycle: what is the seam rule for its track type, and what would a duplicated frame at the wrap look like in play?**
   - **The moth's flutter, a frame track:** no key repeats across the wrap. The last cell (5) differs from the first (4), and the gap from the last key to the length (2/24 s) equals the key interval.
     - A duplicated frame would be cell 4 keyed again before the wrap: keys 4, 5, 4 at 0, 2/24 and 4/24 s, with the length 6/24 s.
     - Cell 4 would then show for four frames running (two at the end, two at the start), so the wings would hang open twice as long as they're up: a limp in the flutter, four times a second.
   - **The raccoon's loops, continuous tracks:** each track's value at 0 matches its value at the length, so the key at the length is the wrap itself, not a frame of its own. A duplicated frame there would hold one pose for an extra frame at every wrap: a hitch once a second in the walk.
   - The rig's read-back checks every track of the seven at 0 against its value at the length. The moth's read-back checks its seam rule. The strips show each seam (TUNING.md, "Loops r0").
7. **If your rig is imported: where does loop mode have to live so that a reimport keeps it, and how will you prove it survived an empty import cache?**
   - **Where it lives:** in `assets/characters/raccoon_v2.glb.import`, under `_subresources` → `"animations"` → the clip's name → `"settings/loop_mode"`. That's 1 (`LOOP_LINEAR`) for the seven loops, and 0 (`LOOP_NONE`) for `jump` and `jump_land`. Not in the scene, and not in code: `raccoon_model.gd`'s runtime loop line is gone, and the state test checks that no `loop_mode =` is left there or in `player.gd`.
   - **Proved on 21 Nov 2026** (`logs/a7-mutations/`, M4): in a worktree with no `.godot/`, `--import` ran clean, and the rig's read-back passed 51 of 51, reading the seven as `LOOP_LINEAR` and the two as `LOOP_NONE`.
   - **The contrast:** the same empty-cache import with the seven's modes taken out of the importer failed 7 checks, one for each loop. The old runtime-code way would have hidden that.

(Drafted by Claude Code on 22 Nov 2026 at my request, "Draft short answers", from the code, the tests' logs and the mutations. Answer 2's numbers are from Claude Code's scratch measurement that day. Kept by me the same day: "Keep it".)

---

### Revised 22 Nov 2026: a developer flag that keeps the campers from seeing him

During my seam check: "We need a dev flag to disable the human NPCs, 'cause they scare away for us to test the element we need to."
- **What it does:** `-- --dev-unseen`, with `--dev-start=free` or `fire`, in a debug run, turns the campers' sight off (`campsite.gd` `cones_on`), as the tests and previews already do. They carry on with their routines but never spot him, so their reactions don't break off a check.
- **What it doesn't change:** anything in normal play, any timing, or any test's expected value. It's set in `scripts/main.gd` after the tutorial's own check of the campers' sight, so the tutorial doesn't start.
- **Without a free-play start, or outside a debug run,** it does nothing and prints a warning.

(Drafted by Claude Code on 22 Nov 2026 from my words above and "Yes, add it".)

---

### Revised 22 Nov 2026: one moth, on my own low-poly sheet, over the fire

"take this moth and update it just have one moth in the game over the fire".
- **What changes:** the pixel-art moth (`bugs.png`, cells 4 and 5) is replaced by a low-poly moth I generated, and the four moths become one, over the fire.
- **What doesn't:** the moth stays the graded sprite clip. Its route (a `Sprite3D` with an `AnimationPlayer` frame track), its job, its one authority (the moths' driver) and its clock all stay as they are.

**The sheet.**
- **Generated by me,** with Google Gemini (its version wasn't recorded; I named it the same day: "Yes, Gemini"), from the prompt Claude Code wrote, `design/a7/moth-prompt.txt`. I pasted the prompt back word for word.
- **The file kept** is the copy I pasted into the session: `assets/sprites/moth_lowpoly/moth_lowpoly_generated.webp`, 1024 × 1024, 43,322 bytes, SHA-256 `369695c8c84b4be32013d3c452414a8cb7ca95078253297973242a08b0fe7d1c`.
- **Made into the sheet** by `tools/make_moth_sheet.gd`, a committed script, run headless:
  - it keys the green to transparent and takes the green spill out of the edges and the antennae;
  - it clears a 6-px frame round each cell, where the image's dark lines between the cells were;
  - nothing is moved, resampled or repainted;
  - it writes `assets/sprites/moth_lowpoly/moth_lowpoly.png`, 1024 × 1024, SHA-256 `48da1c9c5f4a261ddf210567ded705234a970a4019b807eac7b40a508cfccc7d`.
- **The slicing:** cells of 512 × 512 px, `hframes` 2 × `vframes` 2 (cells 0–3). Read left to right, then down: wings raised (0), halfway up (1), spread flat (2), angled down (3).
- **Registration,** measured by the script: the moth's left eye sits within 1.5 px in all four cells (x 239.0–240.5, y 205.3–206.2), and the abdomen's tip is on row 377 in each. So nothing was shifted.

**The cycle spec,** replacing the two-cell flutter's:
- **Frames:** six keys over four cells, out and back: 0, 1, 2, 3, 2, 1.
- **Frame rate:** 24 fps, each cell held one frame (1/24 s).
- **Keys:** at frames 0 to 5 (0, 1/24, 2/24, 3/24, 4/24 and 5/24 s).
- **Length and step:** 6/24 s (0.25 s), so a flap four times a second; `Animation.step` 1/24 s.
- **Track and loop:** a value track on the `Sprite3D`'s `frame`, `UPDATE_DISCRETE`; `Animation.LOOP_LINEAR`.
- **The seam rule, for a frame track:** no cell repeats across the wrap. The last key is cell 1 and the first is cell 0, and the gap from the last key to the length (5/24 to 6/24 s) equals the key interval, 1/24 s.

**The moth in the game:**
- **One moth, not four:** circling slowly just over the fire, about 0.4 m out from its middle and about 1.2 m up, above the flames, with the same gentle bob. Its driver still shows it while the fire `burning()` and hides it while it doesn't, and writes nothing in the game.
- **Size:** 0.15 m across its spread wings, so `pixel_size` is 0.15 / 488 (cell 2's wings span 488 px). It's a little bigger than the pixel moths' 0.1 m, so one moth alone still reads.
- **Filtering:** smooth, with mipmaps, since it's no longer pixel art. Its import is lossless with mipmaps on and `detect_3d/compress_to` 0.
- **Lighting and sorting:** billboarded and unshaded, as before. It's cut out against a depth pre-pass, so it sorts cleanly against the smoke.
- **Its start:** the flutter starts half a frame in (1/48 s). So at 24 and 60 fps its wrap doesn't land exactly on the clip's length, where the engine shows the last cell (TEST-REPORT.md, the cycle seam).

**What changes with it:**
- `props/moths.tscn` (one moth: the new sheet, its slicing, size, filtering and cut-out) and `props/moths.gd` (one circle, the half-frame start);
- `animations/moth_flutter.tres`, re-keyed to the spec above;
- `previews/moth_preview.tscn` and `.gd`, on the new sheet;
- the read-backs' expected values, changing with this kept change, as the course allows:
  - `tests/test_moth_flutter.gd`: the new sheet sliced 2 × 2, cells 0–3, the keys above, length 6/24 s, smooth filtering;
  - `tests/test_moths_state.gd`: one moth, cells 0–3 shown;
- the moth's mutations, run again on the new clip: a broken subname, the loop flipped, and a key on cell 4, which the sheet doesn't have;
- `bugs.png`, its zip and its `ATTRIBUTION.md`, which come out of the repo. They stay in history, and SOURCES.md notes that the sheet was used, then replaced;
- CLAUDE.md's moth lines;
- the moth's two human checks, done again on the new sheet: Registration, on its four cells, and the seam in play.

(Drafted by Claude Code on 22 Nov 2026 from my words above and the image I pasted. The keying, the cycle spec, the size, filtering, cut-out, circle and half-frame start are Claude Code's. Kept by me the same day: "Keep it, build it".)

---

### Revised 22 Nov 2026: the moth guides him to the camp; the waves come in bursts

"I don't think the moth is being utilized. It's just roaming around the fire ... enough indicators about the fire. So let's utilize the moth a bit better. So when the game starts, when a new game starts, user when he gets down, we let's bring in the moth ... make it a like sort of annoyance ... let the moth be the one who guides the like raccoon to the particular campsite, and it can be like an annoying, like a fly ... it can come to the raccoon, but it should be always like away from it. Raccoon should not be able to catch it, if just trying to sit on his head or something. But as soon as the raccoon moves, we can take it away and guide it towards the campsite." And for the waves: "like in a frequency of like maybe 5 seconds wave, like a vibration wave, and it should only be at the corner of the screen, similar to what it is at this point of time, but it should be like coming and going, sort of fading in, like a vibration, zing, zing, zing, not constantly now how it is at this point of time."

**This was built before this revision, at my request:** "Do the development first, let me play it, and then we can do the draft". I played it: "Feels right". This revision records what's in the game.

**The moth's job, for this assignment:** "he helps user navigate to the main area" (22 Nov 2026, in my words).
- It replaces the job the moth had as the graded sprite clip, "an indicator of the fire being on, and like surveillance being on" (the revision "the balloons are 3D, and the moth is the graded sprite clip").
- Once he's at the camp the moth is over the fire, so it still shows that the fire's on. That's now a side effect, not its job.
- **The two clips now:**

| | What it is | Route | Its job | Loops or commits | Its one authority |
|---|---|---|---|---|---|
| **The jump** | unchanged | Imported 3D rig | unchanged | **Commits** | unchanged |
| **The moth's flutter** | One moth flapping as it guides him from his tree to the camp on a New Game, then over the fire while it burns | `Sprite3D` with an `AnimationPlayer` frame track | "he helps user navigate to the main area" (my words) | **Loops** | The moth's own `AnimationPlayer`, played and sought only by its driver, `props/moths.gd` |

**The moth as a guide** (`props/moths.gd` `guide()`, called from `scripts/main.gd`):
- **When it appears:** on a New Game, before he's first reached the camp. It also runs from the developer menu's "den" start. It waits while he's in the hollow, and flutters in from the trees once he's out.
- **While he's still:** it buzzes round his head, 0.42 m out and 0.18 m over it, going round at 3.2 rad/s.
  - Every 2.4 s it dips as if to land on his head (0.45 s), then darts out to 0.8 m.
  - It never comes within 0.25 m of his head. Nothing in the game reaches it, so he can't catch it.
- **As soon as he moves** (faster than 0.4 m/s), it flies ahead of him along the trail toward the camp (`forest.gd` `TRAIL_POINTS`):
  - 3 m on from where he is, and 0.95 m up;
  - never more than 4.5 m from him;
  - no faster than 6.5 m/s (he runs at 4).
- **At the camp's edge** ("Investigate the music" ticked, `main.gd`), it flies to the fire. From then on it's the fire's moth: over the flames while they burn, gone while the fire's out. When the tutorial starts the fire's out, so the moth stays gone until the keeper lights it.
- **Presentation only:** it reads him, the trail, the task and the fire, and writes nothing in the game.
- **What stays as it was:** its clip, its sheet and its one authority (`moths.gd`). The developer menu's free and fire starts skip the hollow, and with it the guide.
- **Its job** is the one above: "he helps user navigate to the main area".

**The waves** (`scripts/sound_waves.gd`):
- **In bursts:** every 8 beats of the music (5.2 s at 91.94 BPM), three sets, one on each of the first three beats (about 0.65 s apart). Each fades in and out over 0.9 s, then it's quiet until the next burst.
- **Before,** a set came every 2 beats and lasted 1.6 s, so they never let up.
- **Where they show is unchanged:** at the edge of the screen the music comes from, and kept to the speaker once he's reached the camp.

**What changes with it:**
- **The game:** `props/moths.gd` (the guide), `scripts/main.gd` (handing the moth to him), `scripts/sound_waves.gd` (the bursts).
- **`scripts/waves_test.gd`:** its expected timing changes with the bursts. It now checks:
  - three sets in a burst's period (5.22 s);
  - each on one of the burst's first three beats, a new check (14 checks become 15);
  - at most 2 out at once (each lasts 0.9 s).
- **`scripts/title_test.gd`:** "In: the party's sound waves are rolling out" now asks whether any have gone out since New Game, not whether one is out at that instant, which a quiet gap can miss. This changes how it measures, not its expected value.
- **`tests/test_moth_guide.gd`** (new): it runs the real level from the den, with 9 checks: still by his tree, walked along the trail, then at the camp.
- **CLAUDE.md's test list.**
- **Scope:** the moth's guidance at the start of the game, and the waves' timing, are named changes. The tutorial, the campers and the tasks are unchanged.

(Drafted by Claude Code on 22 Nov 2026 from my words above, after the build I asked for and played: "Feels right". The moth's job is mine: "update the moths usage as well focusing on this assignement he helps user navigate to the main area". The guide's distances, speeds and timings, and the bursts', are Claude Code's. Kept by me the same day: "Keep and commit".)

---

### Revised 22 Nov 2026: Rock the party comes out of the code

"Rock the party remove this it should be just tasks", then "Remove it from code".
- **Where it stood:** since 8 Nov 2026 the TO DO page has shown no main task, just the tasks. Rock the party was left in `scripts/camp_tasks.gd` as a hidden main task over the camp's six, ticked when all six were done.
- **The change:** it comes out of the code. The camp's six tasks are a plain list, each marked `camp`, and the tutorial still reveals them together. Nothing changes on the screen.
- **What changes with it:**
  - `scripts/camp_tasks.gd` and `scripts/plan_note.gd`: no main task;
  - four tests' expected values, named here, with each check's count unchanged:
    - `scripts/cones_test.gd`: its list without `party`, and "Rock the party is ticked off" becomes "every task is ticked off" (`all_done()`), with the same values;
    - `scripts/tasks_test.gd` and `scripts/tutorial_test.gd`: their expected lists without `party`;
    - `tests/test_balloon_task.gd`: the balloon task on the camp's list (`camp`), not under `party`.
- **Steal the marshmallows** is unchanged: the tutorial crosses it off when it ends, as since 11 Nov 2026.

(Drafted by Claude Code on 22 Nov 2026 from my words above.)

---

### Revised 22 Nov 2026: a coin and a pencil scribble for a task done

"use the sound effect when u complete a task replace it with the current vesrion", with the two sounds I downloaded from Pixabay: "Get Coin" by KoiRoylers and "Scribble" (Tomoyo Ichijouji, from Freesound). Both are under the Pixabay Content License, checked the same day.
- **The coin** plays as a task is done, in place of the raccoon's laugh. When it plays, how loud it is and how the music dips under it are as before.
- **The pencil scribble** loops while a task is written out and crossed off, in place of the chalk scribble. How it's timed is as before.
- **How they're made:** `tools/make_task_sounds.gd`. There's no ffmpeg here, so Godot decodes each MP3, and the tool levels and trims it. The MP3s stay out of GitHub, in `design/sfx/`; SOURCES.md has their hashes.
- **`scripts/sound_test.gd`:** the sound it counts is renamed from `SFX-TASK-LAUGH` to `SFX-TASK-DONE`, with the same expected counts (0, 0, 1).
- **The old sounds** (`task-laugh.wav`, `scribble-loop.wav`) stay in the repo, unplayed.

(Drafted by Claude Code on 22 Nov 2026 from my words above. Kept by me after listening in the game the same day: "Sounds good, commit".)

---

### Revised 22 Nov 2026: the chair by the table, and the girl sits on it

"u know what can u move the chair near the table we have at camp ? and make the girl dance and come and sit on the chair for some time", then "so we can use the ballons" and "and the ballon task".

**The place.**
- **The chair and the balloons** move from just outside the camp (beyond `CAMP_ZONE`, 12.5 m out) to the party's corner by the table: `camp_balloons.gd` `PLACE`, 0.8 m east and 4.3 m north of the fire. That's 2.75 m east of the table, 1.55 m east of the speaker and 2.4 m from where she dances.
- **The chair is turned to face the fire** (`campsite.gd`).
- **The knot moves** from the chair's front to its back right leg, still low (0.08 m up), so the balloons don't float in her lap once she's sitting.
- **The three balloons** fan out from the knot, to the chair's side and behind its back, each 0.3 m out and 65° round from the next. Each one's middle is 0.69 m up (the brief's "about 0.7 m"), and at least 0.31 m from her elbow as she sits (measured).

**The girl's routine:** dance → warm → the balloons → sit → dance.
- **Her first time at the balloons** she blows them up as before (the chair, then each one: about 11 s), then goes on to sit, not back to dancing.
- **Later,** her balloon step is only on her way to the chair: she goes straight on to sit. She no longer stays a dance's length to mind them.
- **Sitting:** on the chair, facing its way (toward the fire), for 20–30 s (`campsite.gd` `GIRL_SIT_TIME`), playing a new clip, `sit`. Then she dances again.
- **Seeing him,** she does what she always does: takes fright, flees and cowers. Unchanged.

**Her `sit` clip** (a named change to a camper's clips; not graded):
- keyed in Blender by `tools/blender/animate_simple_girl.py` with the chubby man's solver, and exported into `simple_girl.glb`. `animate_chubby.py` gains a hook for extra clips (`EXTRA_CLIPS`), empty for the two men;
- 100 frames at 25 fps (4 s), the campers' rate; looping, set in `simple_girl.glb.import`'s per-animation settings, as her other loops are;
- her hips over the seat's middle (measured 0.03 m across and 0.11 m above it), her hands in her lap, a breath, and a look one way and then the other;
- re-keyed alone (`SIMPLE_GIRL_ONLY=sit`). Her other eight clips are unchanged, checked by comparing their keys before and after.

**Letting them go, now.** The task, the knot (E), the bunch's float and her call are unchanged.
- She calls the others either way: at once if she's calm and sees them go, or when her step next takes her past the chair.
- Every step of her routine is now within her sight of the chair (7 m), so it's usually at once, unless he's scared her off first.
- Sitting, she faces the fire with the knot behind her.

**The tests.**
- **`tests/test_balloon_task.gd`** changes with this revision, from 69 checks to 71:
  - her routine has four steps, `sit` last, and a new check of that step (on the chair, facing its way, `sit`, `GIRL_SIT_TIME`);
  - she walks over to the table, inside the camp, not out beyond `CAMP_ZONE`. Each balloon is by the table (within 3.5 m of it), inside the camp, not just outside it;
  - with the third tied she goes on to sit, not to dance;
  - later visits: "she minds them for a dance's length" becomes two checks. She goes straight on to the chair, all three still tied. Then she sits there (on her spot, facing its way, playing `sit`, her hips over the seat) for her drawn `GIRL_SIT_TIME`, then dances;
  - E is pressed with her sitting on the chair, not minding them;
  - the second level: with all her routine in sight of the chair, the test puts her across the camp (9.7 m from the chair, beyond her 7 m sight) before E, where it used to wait for her to dance out of sight. Its expected values are the same.
  - How it measures: her spots are read in the balloons' turned space, he's put by the knot from the chair's side, and it waits up to 90 s, not 20, for the fire keeper to be back from tending the fire.
- **Every other test passes unchanged:** tasks 48, camp 31, cones 43, tutorial 34, plan 22, sound, bear bag 41, tent 16, balloon 3D 35, moth guide 9, moths state 15.

**What changes with it:**
- the game: `scripts/camp_balloons.gd` and `scripts/campsite.gd`;
- the girl: `assets/characters/simple_girl.blend`, `.glb` and `.glb.import`, `tools/blender/animate_simple_girl.py` and `animate_chubby.py`;
- `tests/test_balloon_task.gd`;
- the README's balloon lines, SOURCES.md (her new clip) and CLAUDE.md's campers line.

(Drafted by Claude Code on 22 Nov 2026 from my words above. The chair's spot and turn, the knot, the balloons' fan, the sit's length and the clip are Claude Code's. Kept by me the same day: "Keep and commit".)

---

### Revised 23 Nov 2026: the girl's edges smoothed (after the a7 tag)

"The humans model we need to work on can we use blender and make the edges on them smother for the models take the girl 1st lets work on it and then we can move to others", then "Smooth twice".

This comes after the `a7` tag (`e21bb3a`) and isn't part of Assignment 7's submission. It's a named change to one camper's look, the girl's. The two men stay as they are until a revision of their own.

**What was rough** (measured on 23 Nov 2026 in `simple_girl.blend`):
- She was already smooth-shaded all over (1,283 faces, no sharp edges), so it wasn't her shading.
- It was her outline. She had 2,132 triangles, and the typical bend between two neighbouring faces was 23°, so her hair, her fringe and her arms showed corners.

**The change:**
- `tools/blender/prepare_simple_girl.py` puts a Subdivision Surface modifier (Catmull-Clark, two levels, `SMOOTH_LEVELS`) ahead of her Armature, so the rig bends the smoothed mesh. Her texture's UVs keep their boundaries, and her hair's open edges are rounded too.
- `tools/blender/animate_simple_girl.py` exports her `.glb` with modifiers applied. The exporter leaves the Armature out and exports her skin as before. The men's export is unchanged.
- She goes from 2,132 triangles to 37,584 (23,021 vertices), and `simple_girl.glb` from 1.69 MB to 3.03 MB.
- One level gave 9,396 triangles and looked almost the same; two is my pick.

**What doesn't change:**
- Her mesh in the `.blend`. Her clips are measured on it, so their keys are unchanged: all nine (`walk` … `sit`) are byte for byte the old `.glb`'s. So are her skin's 20 binds, her bones and their rest poses.
- Her `.glb.import`, her routine, and every test's expected value.
- Rebuilding: from the download, or by re-keying the saved `.blend`, both give the same `.glb` (SHA-256 `f9bfb26c2f15fab354fbb5567158bcd3fa8e1d57a1aad6b10815d14c8069a4fe`).

**What the rounding moves:** the top of her hair is 7 mm lower (1.673 m), her soles 2 mm higher, and her front 12 mm in. Her nose's tip comes out a little more pointed.

**The checks:**
- The new `.glb` posed in `dance`, `sit`, `run` and `cower`: it bends without tearing (`design/girl_smooth_poses.png`, old above, new below). The levels compared: `design/girl_smooth_compare.png`.
- Godot imports her with 3 surfaces, every vertex weighted, 20 binds and the nine clips at their loop modes.
- **The tests:** the A7 baseline's whole list, run on 23 Nov 2026, matches it check for check (camp 31, tasks 48, cones 43 at 30, 60 and 144 fps, tutorial 34, balloon task 71, and the rest). `cost_effects` fails as at the baseline (the fire out), and nothing else does.
- **Headless frame cost:** run back to back with the old girl and the new, twice each, the camp's frame costs the same (+1.31 and +1.28 ms over an empty scene with the old, +1.31 and +1.27 with the new). Headless draws nothing, so what her extra triangles cost the GPU isn't measured.
- **My eyes:** her look in play, at the game's camera, by the fire at night.

(Drafted by Claude Code on 23 Nov 2026 from my words above and "Smooth twice". The modifier's settings and the measurements are Claude Code's. Kept by me the same day: "Keep and commit".)

---

### Revised 23 Nov 2026: the two men's edges smoothed too, his beanie with them; one thread for the rebuilds

"Yes, both men", and for the chubby man's beanie, "Smooth it too". As the girl's revision above, this comes after the `a7` tag and is a named change to the campers' look: now the two men's too, and with them the fire keeper, who is a copy of the low-poly man.

**The change:**
- `tools/blender/prepare_chubby.py` and `prepare_lowpoly_man.py` put the girl's Subdivision Surface (two levels, `SMOOTH_LEVELS`) ahead of the Armature: on the chubby man's body and his beanie, and on the low-poly man.
- **The chubby man's beanie** is smooth-shaded now. It was flat-shaded on purpose (the camper's faceted hat), and smoothed that way its facets came out lumpy; side by side, my pick was the soft round one. Nothing in the game drops it, so nothing else has to match it.
- `animate_chubby.py`'s export settings now apply modifiers, for all three figures (the girl's own override comes out).
- **Triangles:** the chubby man 2,035 → 36,136 and his beanie 313 → 7,512; the low-poly man 2,034 → 36,112. The `.glb` files grow from 1.87 to 3.33 MB and from 2.48 to 3.76 MB.

**One thread for the rebuilds (a correction to the girl's revision):**
- Blender's subdivision isn't the same to the last bit from run to run on several threads. Her `.glb` came out three ways in four rebuilds of the same `.blend`: a couple of vertices split or not, with every clip, the skin and the bounds the same.
- So the girl's revision's "both give the same `.glb`" held for the runs it was measured on, not for every run. Its hash (`f9bfb26…`) came from a run that can't be repeated.
- **With `-t 1`** (one thread) on Blender's command line, every rebuild is byte-identical: each man twice, and the girl from the download and by re-keying. The three figures' scripts now say so in their run commands, and `animate_chubby.py`'s `export_glb` stops with an error without it.
- **All three are rebuilt with it:**
  - `simple_girl.glb`: SHA-256 `47cdda1132d7cc2b4dabb506f5046be72236bb6b65f3a3e0b651c8ed43054565`;
  - `chubby_boy.glb`: `d5a16cbd02526a363f83f2788e1f1e02b6c2c6b1b32aac296f8333ada5fbbefc`;
  - `lowpoly_man.glb`: `2e061f47c178c6bde8e61aef961fedc92e2b6edaa3264e45db9cb343d5fec144`.

**What doesn't change:** their meshes in the `.blend` files (their clips are measured on them), so every clip is byte for byte the old `.glb`'s (ten for the chubby man, nine for the low-poly man and the girl), with the skin's 20 binds and the bones. Their `.glb.import` files, their routines and every test's expected value.

**The beanie's fit:**
- The fit check in `prepare_chubby.py`, on his meshes as built, still finds nothing of his head poking out.
- Run on the smoothed meshes, the same check counts 64 points. They're his forehead and hair just under the rounded rim, at his front and right.
- Renders side by side, the beanie red and him grey, show the same forehead and hair under the cuff as before, and nothing of him through it. So the check isn't run on the smoothed meshes; the renders are its evidence.

**What the rounding moves:** the low-poly man's head 5 mm lower (1.795 m), and the chubby man's 3 mm; their soles 2 mm higher.

**The checks:**
- Each man as he was, smoothed once and smoothed twice (`design/chubby_boy_smooth_compare.png`, `design/lowpoly_man_smooth_compare.png`), and the beanie's two options (`design/chubby_boy_beanie_options.png`).
- The new `.glb` files posed in four clips each, old above and new below: no tearing (`design/chubby_boy_smooth_poses.png`, `design/lowpoly_man_smooth_poses.png`).
- **The tests:** the A7 baseline's whole list, run on 23 Nov 2026 in a worktree of `b171123` with only this change (the tutorial's work in progress left out), matches it check for check. `cost_effects` fails as at the baseline (the fire out), and nothing else does. Its headless frame cost (+1.33 ms over an empty scene) is in line with the girl's runs the same day; headless draws nothing, so the GPU's cost isn't measured.
- **My eyes:** the three campers and the fire keeper in play, at the game's camera, by the fire at night.

(Drafted by Claude Code on 23 Nov 2026 from my words above, "Yes, both men" and "Smooth it too". The settings, the one-thread finding and the measurements are Claude Code's. Kept by me the same day: "Keep and commit".)

---

### Revised 23 Nov 2026: the cake, his laces, his beanie, and the chase out of the camp

"after some time maybe the fat guy can like go in the tent, maybe bring out a cake or something, put it on the ... table, and he's like standing alongside the cake, and then we come up and tie his lace, something of that sort of a task, and then eventually when the he walks away, he falls, and he the cake falls on him, and the beanie sort of slips out, and we will grab it. As soon as we grab the [red] beanie, like the next is we'll start a cutscene ... a quick like 10 seconds or 20 seconds cutscene, and then eventually we'll start a chase that will lead on to a new location." Earlier the same evening: "after 4 or 5 tasks".

As the girl's smoothing above, this comes after the `a7` tag and isn't part of Assignment 7's submission. It's the next phase the GDD gives level 1 (its game flow, step 4, and the storyboard's panel 8): he leaves the camp with the camper's red beanie and the campers chase him. **It was built before this revision, at my word ("Let's build that right now"),** and this revision records what's in the game.

**The unlock.**
- Once **5 of the camp's tasks** are done (the tutorial's marshmallows count), the camper goes for a cake **6 s later**, the next time he's at his routine.
- The camp has 8 tasks now, counting Eat the pizza and Scare a camper, which are still being built.

**The cake** (`scripts/camp_finale.gd`, and the camper's new states in `scripts/camp_person.gd`):
- He walks to his tent's door and bends in at it (1.8 s). He comes out with a cake in both hands, carrying it (his new `carry` clip).
- He takes it to a little folding table of his own, out behind his tent at the camp's east edge. He sets it down (1.2 s).
- **His routine gains a step:** standing at the table facing the cake, for 20–30 s, each time his routine comes round to it.
- The table stands clear of the camp's walkways. Those are worked out before it's built, so in its first place, by the tent, it blocked his way to the door.
- **The cake:** two round tiers in white frosting on a board, with cherries round the top and three lit candles. It's built in code like the camp's props.

**Tie his laces**, a new key task, shown at the bottom of the screen like "Investigate the music":
- **Its hint** is "Sneak behind him, hold E." (5 words).
- While he stands at the cake, E held at his heels for **2.5 s** ties his laces together.
- He then moves on within **2.5 s**. Anything that sets him moving trips him too, such as a fright.

**The fall:**
- His first step, he falls (his new `trip` clip): back onto his heels, windmilling. He grabs at the table and the cake goes with him, and he lands flat on his back.
- The cake flies off the table as he grabs and lands upside down on his face as he hits the ground. Its candles go out.
- His beanie slips off. The one on his head is hidden, and a loose one, thrown off by his head, lies on the ground.
- **The loose beanie** is the worn beanie's own smoothed mesh, so it matches him. The A3 dropped beanie (`assets/props/beanie_dropped.glb`, still faceted) isn't used.
- **Swipe his red beanie** becomes the key task, with the hint "Grab it, quick!".
- He stays down until the beanie's taken.

**The cutscene** (10.2 s): E takes the beanie, and the cutscene starts.
- Black bars come on and the keys are held. The camera goes to the camper.
- **At 2 s** he gets up (his new `get_up` clip): he sits up dazed with a hand on his bare head, looks one way and the other, and stands. The cake slides off.
- **At 4.4 s** he stamps at the raccoon. The girl takes fright, and the other two men go after him.
- **At 6.6 s** the raccoon runs off on his own toward the trees, north-east (`player.gd`'s `run_off`), with the men after him.
- He can't be caught while the cutscene holds him.

**The chase:**
- "RUN!" flashes, the bars go, and the keys are his. **Get away with it** becomes the key task ("Follow the moth, run!").
- **The pursuers:** the camper, the low-poly man and the fire keeper. They chase him out of the camp and on through the forest, and never give up (`camp_person.gd` PURSUE).
- **Caught,** he's shooed, drops the beanie and leaps away, as in the camp.
- **The moth** flies ahead of him, leading the way, as it leads him to the camp (`props/moths.gd`'s new `guide_along`). It heads for a warm glow past the forest's north-east edge.
- **The end:** reaching that edge with the beanie, the screen fades to "To be continued", and the game goes back to the title. **The new location isn't built yet.**

**The camper's three new clips** (`tools/blender/animate_chubby.py`, at his 25 fps):
- **`carry`:** 28 frames, looping, set in `chubby_boy.glb.import`'s per-animation settings as his other loops are.
- **`trip`:** 45 frames. He hits the ground on frame 26.
- **`get_up`:** 60 frames.
- **How they're built:** re-keyed alone (`CHUBBY_ONLY`, as the girl's `SIMPLE_GIRL_ONLY`) on one thread (`-t 1`).
- **His other ten clips, his mesh and his skin** are byte for byte the old `.glb`'s (compared clip by clip).
- **`chubby_boy.glb`:** SHA-256 `cf37c419cdf6f0663a7ab683fe0b9340ddcf517326391475f3f225f9232ea202`.
- **Played only by `camp_person.gd`,** his `AnimationPlayer`'s one authority. The cake and the beanie are props moved in code by `camp_finale.gd`.

**Named changes:**
- **The camper's routine:** the cake step.
- **His reactions:** fetching the cake, falling with his laces tied, getting up.
- **The others' reaction:** to the beanie taken (the girl's fright, the men's chase).
- **The moth's job:** it now leads the getaway too.
- **The task list:** the cake's three tasks are added to the list only when each comes up. `all_done()` doesn't count them, so every test that reads the list or `all_done()` reads what it read before.
- **A developer start:** "cake" (F1, or `--dev-start=cake`), with five tasks done and the camper going straight for his cake. `--dev-unseen` works with it.

**The tests:** `tests/test_cake_finale.gd`, 19 checks, through real input, passing at 30, 60 and 144 fps:
- the clips' loop modes;
- the fetch, the carry and the table;
- the laces;
- the fall, the cake and the beanie;
- the grab and the cutscene's beats and length (between 10 and 20 s);
- the chase out of the camp, and a catch;
- the end.

**In play:** I played it the same day, from the developer menu's cake start: "yea feels good for now".

**Still to come:** what the new location is.

(Drafted by Claude Code on 23 Nov 2026 from my words above, after the build I asked for and played. The cake, its table's place, the timings, the hints, the cutscene's beats, the chase's route and the moth leading it are Claude Code's.)

---

### Revised 23 Nov 2026: everyone round the cake

"when the cake comes he is doing it all alone everyone should be there when it is happening". The cake was the camper's alone: the others carried on with their routines while he brought it out, stood at it and fell. Now it's the camp's moment.

**When they come:**
- As he carries the cake out of his tent, the low-poly man, the girl and the fire keeper come round its table.
- They come again each time his routine brings him back to it, and they stay as long as he's at it.
- Once his laces are tied, and while he's down after his fall, they stay too. So he falls in front of all of them, and they're right there for the cutscene: the girl's fright, and the men's chase.
- **Each comes once they're at their routine,** as for any interruption. If one is tending the fire or putting the plug back, they finish first.
- **When he leaves the cake** (his time at it up, his laces untied), they go back to where their routines had got to.

**Where they stand** (`camp_finale.gd` GATHER_AT), facing the cake:
- the low-poly man to its north;
- the girl to its south, the camera's side;
- the fire keeper to its north-east.
- Each place is reached from the camp without passing the table. The camp's walkways are worked out before the table is built, so a place on its far side left the keeper walking into it.

**What they do there:** they lean in to look at the cake (`bend`, again and again).
- **The camper, at his cake step, does the same,** in place of the `guard` stance he had there. The campers have no plain standing clip, so standing still they fell back on `guard` (the girl on `cower`), which read as "stay back".
- No clip is new or changed.

**What they see, watching it:** only 0.35 of their sight (`camp_person.gd` CAKE_SIGHT), 2.45 m, or 1.35 m while he sneaks.
- Each stands 1.4 m or more from the camper's heels. So sneaking up behind him to tie his laces, he isn't seen; walking up, he is.
- It's the same idea as the dancers seeing less, lost in the music.
- **Seeing him is a fright,** as anywhere, and the others catch it, as ever.

**Named changes:** the others' routines gain this interruption (`camp_person.gd` GATHER, `gather()` and `end_gather()`). The camper's cake step plays `bend`.

**The tests:** `tests/test_cake_finale.gd` gains 4 checks (19 become 23), passing at 30, 60 and 144 fps:
- the others come round the table, each at their place, facing the cake;
- watching it, they see 2.45 m;
- he leaves the cake, and they go back to their routines;
- back at it, they come again.
- **Its fall check** now also asks that they're all round him.

(Drafted by Claude Code on 23 Nov 2026 from my words above. Where they stand, what they do there, how far they see and when they go are Claude Code's.)

---

### Revised 24 Nov 2026: the campers say "huh?"

"I have added sound like a sound effect. So whenever the NPCs are confused, human NPCs specifically ... we can use that." The sound is "Huh SFX @MRSTOKES302" by Mrstokes302 from Pixabay, under the Pixabay Content License, checked the same day. As the cake above, this comes after the `a7` tag.

**When they say it:** as the "?" comes up over a camper's head (`camp_input.gd`). That's both times the "?" shows:
- wondering about a noise (INVESTIGATE): his laugh, his running, his landing, a rustle in the keeper's box;
- confused after losing him (SEARCH), and when the girl calls them to look where the balloons were.

**How often:** once each time the "?" comes up. Not again while it stays up (from wondering into confused, say), and not again within 4 s of their last (`HUH_AGAIN`).

**How it sounds:**
- **Where it's heard from:** their head, through his ear (`main.gd`). It's at full volume within 4 m (`HUH_NEAR`), fainter further off, and silent past 22 m (`HUH_FAR`).
- **When it plays:** 0.05–0.3 s after the "?" (`HUH_DELAY`), and only if the "?" is still up then.
- **Each a little different:** each camper's pitch is their own (0.92–1.04), and the girl's is 1.12 times higher. So several at once don't land as one.

**What doesn't change:** what they do, any timing, any test's expected value. It's presentation only: its random numbers are its own, so their routines draw the same numbers as before.

**How it's made:** `tools/make_task_sounds.gd` gains a job (`-- huh` makes only that one):
- it's raised 3 times (the MP3 peaks at -12.4 dB);
- it's trimmed to `assets/audio/sfx/camper-huh.wav`, 0.26 s;
- it's imported as mono.
- The MP3 is in `design/sfx/`, out of GitHub; SOURCES.md has its hash.

**The test:** `tests/test_camper_huh.gd`, 6 checks, passing at 30, 60 and 144 fps:
- each camper's sound;
- a laugh beside them: one "huh?" each, after the "?";
- no second one while they still wonder, or once they're confused;
- called to look once calm again: one more.
- **Every other test passes unchanged:** camp 31, tasks 48, cones 43 at 30, 60 and 144 fps, tutorial 34, plan 22, sound, bubble 87, balloon task 71, balloon 3D 35, cake 23 at 30, 60 and 144 fps, box 16, pizza 21, moth guide 9, tent 16, bear bag 41, title.

(Drafted by Claude Code on 24 Nov 2026 from my words above. Using it for the noise's "?" as well as the confusion's was Claude Code's suggestion, kept by me the same day: "yes for noises too". The distances, the delay and the pitches are Claude Code's.)

---

### Revised 24 Nov 2026: the pot hangs from a crossbar, put up one piece at a time

"take the reference of this fir space and recretae our fire place simiar to this", with a low-poly picture of a campfire. Then: "u know waht no need for a complete rebuild the tripod we have in this img looks good we can use that something the human sets up slowly taking things from the box one by one eventually for the raccon to tip over the pot". As with the cake above, this comes after the `a7` tag.

**The reference:**
- It's kept as `design/reference/campfire-lowpoly.webp`: 1920 × 1080, 40,100 bytes, SHA-256 `93b27970fe7d68017ac77413b4a7fdd4b253441168477d4eb4e151ad1d4142cb`.
- Only the pot's stand is taken from it. The ring of stones and the logs stay as they are. The picture's shovel, stump and axe, standing logs and grill aren't built, at my word ("no need for a complete rebuild").

**The stand** (`scripts/camp_fire.gd`), in place of the three-stick tripod:
- **Two posts:** squared sticks forked at the top, stood 0.82 m out from the pit's middle, just outside its stones. The near one is where the tripod's leg was (south-west, the camera's left); the far one is across the pit from it.
- **The crossbar:** squared too, laid in their forks, 0.92 m up at its middle, running 0.13 m past each post.
- **The pot:** a faceted black cauldron, 0.44 m across and 0.28 m deep, with water in it. It hangs from the bar's middle by a wire bail that runs along the bar, as the picture's does. Its bottom is 0.47 m up, in the flames' tips.
- Matte and low-poly, built in code like the camp's other props. No colliders, as the tripod had none, so the campers' walkways are baked as before.

**Tipping it:** E held at the near post, with the twinkle on its foot, as before, but for **5 s, not 1 s** (after play: "have the push be on for 5 seconds it seems too easy currently"; `camp_fire.gd` `TIP_TIME`). Holding it, he makes the same scrabbling noise as before, heard 2 m round, every 0.5 s, so ten times where it was twice.
- The keeper sets it back up from where he did at the tripod's leg (`bucket_spot`, 1.22 m out from the pit's middle).
- **E from further off** (after play: "the E for tipping it over is very specific position"): his mouth may be up to 0.95 m from the post's foot, and up to 120° from facing it (`camp_fire.gd` `TIP_REACH`, `TIP_FACING`). It was 0.6 m and 75°. Which way the post is from him is judged from his middle, not his mouth (`interactable.gd`, for a `push` job only): right up at the post his snout is past it, and from his mouth it was behind him, so E was refused there.
- **He shoves at it on his hind legs** (after play: "the raccon should have trying animation standing on its hind legs and hold E to tip"):
  - **While E is held,** he walks up to the post (in about 0.3 s from 0.75 m off), rears up and shoves at it for the rest of the 5 s, playing his new `push` clip. The pot rocks just after each shove, more as the hold fills.
  - **He's brought to it:** turned and moved so the post is at his front paws, ahead of his right shoulder (`player.gd` `PUSH_AT`, `_push_process`), on whichever side he came to it from. The move keys and F do nothing meanwhile; letting go of E ends it. Once he's at it, only letting go of E (or the pot closing to him) stops the hold, since rearing up moves his head (`interactable.gd` `push`). This is a named change to his movement, while E is held at the post only.
  - **As it tips,** he drops back onto all fours and watches it go.
- **The `push` clip** (a named change to the raccoon's clips; not graded): keyed by `design/character/raccoon_v2/anim.py` (`push`), built alone by `anim_push.py`, as `drag` is by `anim_drag.py`, and exported by `assets/characters/export_raccoon_v2.py`:
  - 24 frames at 24 fps (1 s), `step` 1/24, looping, `LOOP_LINEAR` in `raccoon_v2.glb.import`'s per-animation settings, as the other loops are. Its seam: every track's first key matches its last;
  - two shoves a second. He's reared up on his hind legs, braced on his tail, his front paws planted on the post on either side of it, his head turned aside so his cheek is by it. Each shove drives him into the post off his hind legs, fast (the first 30% of it), then he eases back. His ears are flat and his eyes squeezed on each shove;
  - the other ten clips are unchanged key for key (compared clip by clip in Godot, old `.glb` against new);
  - `raccoon_v2.glb`: SHA-256 `91cf1e74cded8bebf961ecfc20df47bf9073900ec21ab703a157f10a955123bd` (832,616 bytes); `raccoon_v2.blend` `428348e7d6384baa666332cff9c9b46e65fb72684607e2dcabd7e04e0655cf20`;
  - played only by `raccoon_model.gd`, the rig's one authority, from `pushing`, which `player.gd` sets, as `dragging` is.
- **`tests/test_raccoon_rig.gd`** gains `push` among its loops: its length, `step`, `LOOP_LINEAR` and seam, and "all eleven clips exist". So 56 checks become 61, as `drag` made 51 into 56.
- **The pot turns 80° on its lugs,** onto its side toward the camera, so its empty inside shows. On the tripod it turned 115°, away from him. Its lugs are under the bar, so past about 82° its rim would swing through the bar.
- **It moves smoothly** (after play: "the animation for the tipping over needs to be smother"; it snapped over and back). This is presentation only, in `camp_fire.gd`, and the game reads none of it:
  - while E is held at the post, the pot rocks on its lugs, up to 7° either way, just after each of his shoves, more as the hold fills;
  - tipped, it swings over in 0.55 s, easing in and out, then rocks back about 4° and settles, never past 80°;
  - its water drains as it passes 12° to 50°, and pours from its rim into the pit for 0.8 s, while the wet spreads over the pit;
  - set back up by the keeper, it swings upright in 0.7 s, wobbles a little and fills again over 0.5 s, while the wet dries.
- The douse, the hiss, the fire going out (in 0.5 s, as before) and the keeper's tending are unchanged.

**The keeper puts it up one piece at a time** (`scripts/camp_tutorial.gd` `_fetch_pot`):
- **When:** as he comes back at the tutorial's end, as before.
- **The trips:** he goes to his box for the far post, carries it to the pit and bends to stand it up. Then the near post, then the bar (from the pit's far side), and last the pot, each a trip of its own. Before, he took the tripod and pot out in one trip.
- **In his hand:** each piece shows in his right hand while he carries it. The posts and the bar are held level along the way he walks, and the pot hangs from its bail. Each piece is up as he bends at the pit.
- **How long:** each trip takes about 22 s, so about 90 s in all. Then his own routine (eating, stoking) comes back where it was.
- **A named change:** at the tutorial's end the stand used to go up at once, whether or not he'd got to it. Now, if he's started, he goes on putting it up in the open world, and the pot can't be tipped till it hangs. If he never started (no intro, or he wasn't away), it's up from the start, as in free play.
- **Interrupted:** if he takes fright or goes to tend the fire on the way, the piece leaves his hand, and it's back once he's at it again.

**What doesn't change:**
- the fire's life, the keeper's tending, the smoke and the other effects;
- the moth: it circles 1.2 m up, over the bar;
- every test's expected value, except the rig read-back's new `push` checks (above).

**The checks:**
- **The tests:** the whole list, run on 24 Nov 2026 with the push in, passes at its counts. That's rig 61 (56 with the `drag` clip since `7adb941`, and the 5 `push` checks), pins 26, states 89, edges 239, 238 and 238, moth 22, moths 15, guide 9, balloon 3D 35, balloon task 71, camp 31, tasks 48, cones 43 and the cone shader 93 at 30, 60 and 144 fps, tutorial 34, plan 22, sound, bubble 87, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, box 16, huh 6 at 30, 60 and 144 fps, cake 23 at 30, 60 and 144 (but see below), tent 16, bear bag 41, waves 15, title, and the asset, material and config checks.
  - `cost_effects` fails as at the baseline (3 of 4, the fire out).
  - **With the 5 s hold,** run again: fire 25, smoke 20 and 8, moths 15. The two tests that tip the pot hold E for `TIP_TIME` and a little more, so they follow it; no expected value changes.
  - The cake test's check "they chase him out of the camp and on" failed in 2 of its 12 runs this session, once at 30 fps and once at 60: both times the camper closed 3.4 m of the 4 m it needs in 3 s. The other ten runs passed it, at 30, 60 and 144 fps. That chase is out in the forest, away from the stand, and the stand adds nothing to the walkways.
- **Shots at the game camera at night:** taken in the campfire preview (`previews/campfire_smoke_preview.tscn`), driven by a scratch script that isn't kept. They show the stand burning, tipped, with two posts up, and the keeper carrying each piece through his real fetch. The smoothed tip was read frame by frame at 30 fps, from the hold through the swing, the pour and the settle to the pot set back up and full. The push was read frame by frame at 30 fps in free play with the fire burning, at the game camera: E held from 0.75 m off and turned 80° away from the post, he walks up, rears up and shoves, the post at his paws by 0.6 s, and the pot tips at 1 s. With the 5 s hold, the same run had him shoving for the whole hold, the pot rocking more and more, and the pot tipping at 5.0 s.
- **My eyes:** in play.

(Drafted by Claude Code on 24 Nov 2026 from my words above, and after play: "the animation for the tipping over needs to be smother", then "the E for tipping it over is very specific position and the raccon should have trying animation standing on its hind legs and hold E to tip". The stand's sizes and places, the order of the pieces, the tip's angle and the trips, the smoothing's timings, the reach, and the `push` clip's pose and timing are Claude Code's.)

---

### Revised 24 Nov 2026: no food thought over the raccoon

"remove the food notation for the raccon". This comes after the `a7` tag, as the cake does.

**What goes:** the apple thought over his head as he faces food up close (`thought_bubbles.gd` `food_thoughts`).
- Since 8 Nov 2026 it was off during the tutorial ("remove the food bubble when the raccoon reaches the campsite") and came back on at its end.
- Now it's off everywhere in the game (`scripts/main.gd`), and the tutorial no longer turns it back on at its end (`scripts/camp_tutorial.gd`).

**What stays:**
- **The tutorial's served marshmallow:** the plate is lit with no words, and his hungry thought shows over him. The tutorial pops that thought itself, and `scripts/tutorial_test.gd` checks it.
- **The bubble demo's yard** (`--bubble-demo`), where `scripts/bubble_test.gd` checks the thought itself, with its expected values unchanged.
- **Every other thought:** the sparkles over loot, the "!" when he's seen, the bulb, the bored face, the laugh and the z's.

**The tests:** every expected value is unchanged. Run on 24 Nov 2026 after the change: bubble 87, tutorial 34, cones 43, tasks 48, camp 31, plan 22, sound, and the cake test twice at 60 fps, 23 each.

(Drafted by Claude Code on 24 Nov 2026 from my words above. Keeping the tutorial's marshmallow beat is Claude Code's reading, for me to confirm.)

---

### Revised 24 Nov 2026: the fire pit's circle of sight comes out; one "huh?" for several

"also remove the vision cone of the firepit its making it almost impossible to push over cause its alerting the npcs also one hhuh sound is fine ven if multiple npcs see u". As with the cake above, this comes after the `a7` tag.

**The fire pit's circle of sight comes out** (`scripts/camp_fire.gd`):
- **What it was:** since 8 Nov 2026 ("the firepit and the surrounding campsite when the fire is lit should have the vision cone in circle"), a vision cone all the way round the burning fire, drawn on the ground as far as its light. Moving upright in it, he was spotted, and the nearest calm camper was alerted to him. So shoving at the pot for 5 s, he was nearly always caught.
- **Now:** there's no circle, and nothing is drawn round the fire. Nothing but the campers' own eyes spots him there.
- **What stays:**
  - in the firelight, the campers see him half as far again (`campsite.gd` `in_firelight`), as since 11 Nov 2026;
  - campers by the fire burning high still have no cone drawn (`campsite.gd` `FIRE_NEAR`, since 11 Nov 2026: "remove the vision cones for npcs when they are closer to the fire pit with the fire fully up"). The circle showed the danger there; now nothing does. They still see as ever, and a spotting still shows red.
- **`scripts/fire_test.gd`** changes with it: five checks, with the count staying at 25.
  - "no circle of sight with the fire out" and "the circle shows, as far as the firelight" become: there's no circle, out or burning;
  - "in the circle, crouching and moving" and "standing still: not spotted" keep their expected values, read from the camp's own record of when he was last seen (`last_seen`);
  - "walking upright: spotted, the nearest camper alerted" becomes "not spotted either, nobody alerted", with the campers frozen as before. He walks for 0.5 s, about as long as the circle used to take to spot him.

**One "huh?" for several** (`scripts/camp_person.gd`, `scripts/campsite.gd`):
- **Before:** each camper whose "?" came up said "huh?" in a voice of their own, so several wondering at once made several.
- **Now:** whoever's "huh?" comes first plays, and nobody else's plays within 2 s of it (`camp_person.gd` `HUH_TOGETHER`, `campsite.gd` `huh_at`). Each camper's own 4 s between theirs (`HUH_AGAIN`) is as before, and so is when the "?" shows.
- **`tests/test_camper_huh.gd`** changes with it, in one check, with its count staying at 6: "each who wonders says 'huh?' once" becomes "one 'huh?' for all who wonder, said by one of them". Its timing check (a moment after the "?" comes up) is as before.

**The tests:** the whole list, run on 24 Nov 2026 after this change, passes at its counts: fire 25 and huh 6 (at 30, 60 and 144 fps) with the checks above, rig 61, cake 23 at 30, 60 and 144, tutorial 34, tasks 48, camp 31, cones 43 and the cone shader 93 at all three rates, and the rest as in the campfire revision. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 24 Nov 2026 from my words above. The 2 s for "at once" is Claude Code's, for me to confirm. Keeping the campers' cones hidden by the fire is mine, asked the same day: "Keep them hidden".)

---

### Revised 24 Nov 2026: tugging the plug out

"Pull the plug under the table (hold E) so Turn the music off is crossed off", then "this tasks seems soo cluncky". As with the cake above, this comes after the `a7` tag.

**What was clunky,** seen in play at the game camera (free play, the campers unseeing):
- **He stood still** for the 0.8 s hold, and then the plug jumped from its socket into his mouth.
- **E took a tight spot:** his mouth within 0.6 m of the socket, and facing it within 75°. Coming in from the camera's side, the table's front-right leg stops him just short of it.

**Now** (`scripts/camp_puzzles.gd`, `scripts/player.gd`, `scripts/interactable.gd`):
- **He tugs at it:** while E is held he turns to face the plug and tugs at it in his jaws, playing his `drag` clip (the one made on 23 Nov 2026 "we might use for other things as well"). The socket is the first job marked `drag` (`interactable.gd`); the tablecloth and the keeper's box are dragged by his grip, as before.
- **The plug comes out:** it jerks 2 cm toward him in its socket with each tug, two a second in time with the clip. Over the last third of the hold it slides out into his jaws, so it's in his mouth as the hold's done, as before. Let go early, and it slides back in as the hold runs back. This is presentation only: it's out when the hold is done, as before.
- **E from further off:** his mouth may be up to 0.85 m from the socket, and up to 110° from facing it (`PLUG_REACH`, `PLUG_FACING`). Which way it is is judged from his middle, as for the pot's post, since up close his snout is past it.
- **What doesn't change:** the 0.8 s hold and its noise, the music stopping, the dancers freezing, the low-poly man putting it back, dragging it off on its cord, and the task.

**The tests:** every expected value is unchanged. The whole list, run on 24 Nov 2026 after this change, passes at its counts: tasks 48 (it tugs the plug out through real input, with its 0.8 s hold, and the low-poly man puts it back), sound, cones 43 and the cone shader 93 at 30, 60 and 144 fps, tutorial 34, camp 31, cake 23 at 30, 60 and 144, and the rest as in the revisions above. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 24 Nov 2026 from my words above and Claude Code's look at it in play. The tug, the plug's jerks and slide, and the reach are Claude Code's.)

---

### Revised 24 Nov 2026: the speaker moved, and a second bush

"update a hiding bush here update the postion of the music syatem where i have inidcated along with the same the wire to music system", on a screenshot of the camp from the game, with a bush's place and the speaker's place drawn on it. As with the cake above, this comes after the `a7` tag.

**Where the marks are:** worked out from the game camera, not guessed.
- The raccoon was in the middle of the screenshot, by the socket, so the camera was centred on him there. Placed so the string lights' poles and the cooler land where they do in the screenshot (to about 15 px, 0.1 m), the camera's rays through the two marks meet the ground at the places below.
- Markers there, seen at the same camera, sat in the drawn circle and the drawn box.

**The speaker** (`scripts/campsite.gd` `SPEAKER`):
- Now 1.0 m east and 3.45 m north of the fire, out on the dance floor's north side between the table and the girl, turned to face the fire. Before: beside the table, 0.75 m west and 4.3 m north of the fire, turned 10°.
- **Its cord** follows it: it still runs along the ground to the socket under the table, now 2.7 m long, within its 4 m (`camp_puzzles.gd` `CORD_LEN`). The socket and Turn the music off are where they were.
- **What follows it, as before:** the party's music and the level's music play from it, the sound waves keep to it once he's at the camp, and "Investigate the music" ticks once it's well on the screen. It's solid, as before, so the campers' walkways are baked round it.

**A second bush to hide in** (`campsite.gd` `BACK_BUSH`):
- At the camp's north edge, 2.45 m west and 9.9 m north of the fire, past the string lights behind the table, by the trail, 1.3 m west of a tree (nudged 0.15 m west of the mark, to keep its leaves off the trunk).
- It's like the first: one of the forest's bushes, see-through round him, dived into, rustling, his eyes peeking out (`hide_spot.gd`). The leaf burst bursts from it too: the one listener now follows both bushes, each burst at the bush it came from (`scripts/leaf_bursts.gd` `more_bushes`, set in `scripts/main.gd`), with the effect's settings as they are (`effects/leaf_burst.tscn`). A second listener made `tests/cost_effects.gd` hang: it takes the level's one listener to measure, and found the wrong one.
- The tutorial's bush is still the first; the second has no part in the tutorial.

**The tests:** every expected value is unchanged. The whole list, run on 24 Nov 2026 after this change, passes at its counts: waves 15 (the waves keep to the speaker where it stands now), sound, tasks 48, balloon task 71 (the girl's walk to her chair, round the speaker), tutorial 34, moth guide 9, title, leaf burst 37, cones 43 at 30, 60 and 144 fps, and the rest as in the revisions above. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 24 Nov 2026 from my words and marks above. The exact places, the speaker's turn and the bush's nudge are Claude Code's, from the marks.)

---

### Revised 24 Nov 2026: the plug is pulled from the speaker; the balloons' chair where he stood

"the music system should be the one to interact to switch it off rather than the adaptor under the table also update the position of the chair for ballons diagonally opposite to what it is right now on the other side edge of the table". Then, on a screenshot from the game: "chair where the raccon is sittong", "facing the fire ofc". As with the cake above, this comes after the `a7` tag.

**Turn the music off, at the speaker** (`scripts/camp_puzzles.gd`):
- **The cord is the other way round:** its far end is plugged into the power strip under the table for good, and its plug goes into the speaker's side, low on its left (toward the table), near its back (`SPEAKER_SOCKET`). Before, the plug was in the strip and the cord came from the speaker.
- **He pulls it out at the speaker:** E there, held, tugs it out in his jaws as before (the `drag` clip, the plug jerking and coming out into his mouth, the 0.8 s hold, its noise). The strip under the table is no longer anything to use.
- **On its cord:** he can still drag the plug off, now up to 4 m from the strip (`CORD_LEN`), as it was from the speaker.
- **The low-poly man** puts it back into the speaker, standing 0.55 m out from its socket side (`FIX_STAND`).
- **What doesn't change:** the task and its hint ("Pull the plug, get away."), the music stopping, the dancers freezing, everyone wondering, and the man going to fix it.

**The balloons' chair where he stood** (`scripts/camp_balloons.gd` `PLACE`):
- **Now** south-west of the fire, on the camera's side of it, between the fire and the first bush: the chair's middle is 1.3 m west and 4.3 m south of the fire, where he stood in my screenshot, facing the fire as ever. The balloons' place, 0.3 m nearer the fire than the chair's middle, is 1.25 m west and 4.05 m south of it.
- **How the spot was found:** from the screenshot, not guessed. A mapping from its pixels to the ground was fitted to seven things whose places are known (the fire, the woodpile, the table, the cooler, the speaker, the backpack and the first bush), and it puts each within 0.11 m of where it is. Through it, the ground under him is the spot above.
- **The ground under it** is kept clear of rocks and tufts, as the camp's other places are (`campsite.gd` `CLEARINGS`, 0.9 m round). There was a small rock right by his paws.
- **Before** (since 22 Nov 2026), east of the table, behind where the speaker now stands: 0.8 m east and 4.3 m north of the fire.
- **On the way,** the same day: moved first to the table's far (west) end, diagonally across the table. There the balloon test's "then she flees and cowers, further from him" failed: the test puts him 2.5 m in front of her, toward the fire, and from there that was right by the low-poly man, 2.3 m from her. So she ran to hide behind him, as she does when her protector is within 6 m (`camp_person.gd` `_hiding_place`, unchanged), past the raccoon. The build stopped on it, and I chose where he stood instead. From there the man is more than 6 m off, so she backs away from the raccoon, and the check passes as it is.
- **What moves with it:** the knot, the balloons, where the girl minds them and sits, and where she sees them from. Her routine, the task and her call are as before.
- **`tests/test_balloon_task.gd`** changes with it, with the count staying at 71:
  - its three checks "by the table, within 3.5 m of it" become "by the fire on its south-west side, within 5.5 m of it", each still inside the camp;
  - "from warming her hands she walks over to the table" is renamed "… to the chair's place". It only printed how far the table was, and its expected value is as before.

**The tests:** the whole list, run on 24 Nov 2026 after this change, passes at its counts: tasks 48 (he tugs the plug out of the speaker, and the man puts it back), balloon task 71 (with the checks above), sound, cones 43 at 30, 60 and 144 fps, tutorial 34, camp 31, and the rest as in the revisions above. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 24 Nov 2026 from my words above. The socket's place on the speaker, which way the cord runs, and the chair's exact place from my screenshot are Claude Code's.)

---

### Revised 24 Nov 2026: no cutscene; the chase starts as he takes the beanie

"for the cake sequence just start the chase sequence u do the benie swap and start the run". As the cake above, this comes after the `a7` tag.

**What goes:** the 10.2 s cutscene after he took the beanie:
- the black bars and the held keys;
- the camera on the camper;
- the raccoon running off on his own (`player.gd`'s `run_off`).

**What happens now, as E takes the beanie** (`scripts/camp_finale.gd` `_start_chase`):
- **The chase starts at once.** "RUN!" flashes and the keys stay yours. Get away with it is the key task ("Follow the moth, run!"), and the moth leads the way, as before.
- **The camper gets up at once** (`get_up`), bare-headed. The cake slides off his face 0.6 s in, as he sits up (`CAKE_OFF_AFTER`). Once he's up, he stamps at the raccoon for 0.3 s (`CAMPER_STAMP`), then goes after him.
- **The other two men stamp at him first,** each for 1.0–1.3 s (`MEN_STAMP`), then go after him. That stamp is his head start: they were standing round the cake, a couple of metres off.
- **The girl takes fright,** as before.
- **What doesn't change:** the chase itself (never giving up, caught he drops the beanie), the moth, the glow at the forest's north-east edge, and "To be continued".

**"The beanie swap"** I've taken as his grabbing the beanie the camper lost. He still carries it in his mouth: he doesn't put it on.

**The tests:** `tests/test_cake_finale.gd` stays at 23 checks, passing at 30, 60 and 144 fps. Its five cutscene checks are replaced by five for the chase's start:
- the chase starts at once, with the keys his;
- the camper gets up, the other men stamp and the girl takes fright;
- the cake slides off;
- the men run after him once their stamp is over;
- the camper goes after him once he's up.
- **The tests that unlock the cake** pass at their counts: tasks 48, cones 43, sound.

(Drafted by Claude Code on 24 Nov 2026 from my words above. The stamps' lengths, which give him his head start, and reading "the benie swap" as the grab, are Claude Code's.)

---

### Revised 24 Nov 2026: the cooler up on a picnic table

"for the raid the cooler task wtf are w supposed to do i have nvr in gameplay been able to to get it", then "check out the zip i have added it has another table in it use it and put the coller over it", and after play, "have the tables part too close they are". Then: "make sure to reach the table raccon needs to jump aslo when humans are interacting with the cooler handel the same". As with the cake above, this comes after the `a7` tag.

**What was wrong:** nothing told him what the raid was. The cooler sat on the ground by the party's table, E at its front nosed the lid open, and the task ticked only once the sausages lay in his stash at his tree, 37 m away, with the men able to snatch them back on the way.

**The table** (`scripts/campsite.gd` `PICNIC`):
- **From the zip I added:** the picnic table, benches and gingham cloth from saarta's "YALFA" pack, under the MIT licence. Its `gltf/table.glb` is kept unchanged in `assets/props/picnic_table/`, with the pack's licence and an ATTRIBUTION.md; SOURCES.md has its hashes.
- **Size:** 0.7 of the model's, so its top is 0.64 m up and 3.2 m long, and its benches 0.32 m up.
- **Where:** at the camp's west side, its middle 5.6 m west and 1.2 m north of the fire, its length running north and south. That's 2.5 m clear of the party's table (first put 1 m nearer, east and south: "too close").
- **Solid:** box colliders built in code for its top, its benches and its legs' frames, so the campers' walkways are baked round it. The top is a block down to the ground: with room under it, its edge caught the front of him as he jumped up from a bench and threw him back.
- **The ground round it** is kept clear of rocks and tufts (`CLEARINGS`, 2.2 m round), in place of the cooler's 1 m.

**The cooler on it:** on the top's south end, 1.25 m from its middle, facing south, toward the camera.

**The low-poly man's drink, at the table** (`scripts/campsite.gd` `DRINK_AT`; a named change to a camper's routine and clips):
- **Where he stands:** at the table's open end, 0.7 m from the cooler's middle, 0.34 m from the table, as near as the walkways reach. It was 0.8 m out, with the cooler on the ground.
- **What he does there:** a new clip, `drink`, in place of `take_away`, which stooped to the ground. He leans in over the table's end with his left hand on the cooler's rim, feels about inside it with his right, straightens up with the can at his chest, takes a long swig with his head back, and lowers it. The lid opens as he gets there, as before.
- **The clip:** keyed by `tools/blender/animate_lowpoly_man.py` (`drink_clip`) with the chubby man's solver, as his other clips are, for that spot and the cooler's rim 0.92 m up. 75 frames at 25 fps (3 s, the drink's shortest), one-shot, so it isn't in his `.glb.import`'s loops. Re-keyed alone (`LOWPOLY_MAN_ONLY=drink`) on one thread.
  - His hands miss their marks by 12 mm at most.
  - His other nine clips are key for key the old `.glb`'s (compared clip by clip in Godot).
  - `lowpoly_man.glb`: SHA-256 `c7fede92c0491e525e62e337bf5c97189e562a893e38e82d3aa9df8ee708e0ce` (3,829,568 bytes). The fire keeper, a copy of him, has the clip too, and never plays it.
- **What doesn't change:** when he goes for his drink, how long it lasts, the lid opening and sometimes being left open.

**Raiding it** (`scripts/camp_puzzles.gd`):
- **He gets up there only by jumping:** onto a bench (0.32 m, under his held jump's 0.51 m), then from the bench onto the top. Walking into a bench, he can't step up onto it. The top is too high to jump to from the ground.
- **E only from up there:** the lid's E (held for 2 s, as before) and the sausages are his only while he's on the top within 1.2 m of the cooler (`up_with_cooler`), from any side of it, within 120° of facing it. From the ground or a bench, it isn't.
- **The task ticks as he takes the sausages** in his mouth. No more trek to his stash. Caught with them after that, he drops them as he drops anything, and the men don't take them home, as the task's done.
- **The hint** becomes "Jump up, grab the sausages." (5 words), in place of "Open it, take the sausages."
- **What doesn't change:** the lid's 2 s and its clunk, and the pack.

**The tests:**
- **`scripts/tasks_test.gd`** changes how it measures, with its expected value the same and its count staying at 48: it puts him up on the top behind the cooler, not on the ground in front of it. Its check "dropped in his stash, the task's done" is renamed "the task's done (since he took them; here dropped in his stash too)", still expecting `true`.
- **`tests/test_cooler_table.gd`** (new), 11 checks through real input, passing at 30, 60 and 144 fps:
  - the cooler on the top's south end;
  - E refused from the ground by it;
  - walking into the east bench for 1.5 s without jumping, he stays on the ground (1 mm up at most), stopped at it;
  - walking at it and jumping lands him on the bench, where E is still refused;
  - jumping again lands him on the top;
  - there E noses the lid open and the sausages can be reached;
  - the task waits for them, and a tap of E takes them and ticks it.
- **The man's drink:** `tasks_test.gd`'s "the low-poly man gets to the cooler and opens it for a drink" checks it as before. Seen at the game camera at night: he walks to the table's end, plays `drink` from its start, and the lid's open.

(Drafted by Claude Code on 24 Nov 2026 from my words above. The table's size, place and colliders, the cooler's spot on it, the reach up there, ticking the task on the grab, the hint, and the man's spot and `drink` clip are Claude Code's.)

### Revised 26 Nov 2026: he bows to pick things up

"for the object grabs can u see this animation add the same in our game as well meake it feel the items grabed need to natural motion at this current version it feels very harsh and clunky", with a screenshot from another game of a goose bending down to take something off the ground. As with the cake above, this comes after the `a7` tag. Only the motion is taken from it.

**What was harsh:** E put the thing straight in his mouth, on the tick it was pressed, from wherever it lay within his reach (up to 0.55 m off), and he didn't move. Letting go, it just left his mouth.

**Picking up, now** (`scripts/player.gd` `GRAB_*`; `scripts/raccoon_grab.gd`, new), in seconds from the press:
- **0–0.16 s, the reach:** he leans forward onto his front legs, pivoting on his hind paws, which stay where they are. His back and chest bow, his neck stretches down and his head turns to it, so his mouth meets it where it lies, beside him too. His front paws stay put and flat, his elbows bending under him. His eyes narrow as his jaws close on it.
- **0.13–0.21 s, the bite:** it comes the last of the way into his jaws, never lower than it lay. Something further ahead than he can reach from where he stands, he gets down to as far out as he can, and it comes the rest of the way.
- **0.21–0.47 s, the lift:** he lifts his head with it.
- **Then a toss:** he lifts his chin a little as his head comes up (0.24 s), and settles. It's all over 0.58 s after the press.
- **Something already at his mouth** (the speaker's plug, tugged out) is just in it, as before.

**Letting go** (`DROP_*`): a nod toward the ground ahead as it leaves his mouth, a third of a full reach, down in 0.08 s and back up by 0.3 s. Let go of mid-reach, that reach eases out instead.

**Only on his feet:** none of it in the air, up a tree, curled up, eating, dragging or shoving. Reaching for something gets him up out of his bored slump.

**What doesn't change:**
- It's his the moment E is pressed (`held`), and it leaves his mouth the moment he lets go, with the same toss. So everything that reads what he has (the tasks, the campers taking it back, the thoughts over him) reads what it did, on the same tick.
- His movement: he can walk on while he reaches.
- His clips and the rig's `AnimationPlayer`. The reach is laid over whatever clip is playing, as his give in turns and his eating are.

**How it's built** (presentation, read from `player.gd`'s grab and drop):
- `player.gd` keeps the grab's and the drop's time on the physics tick, and tells the model how far he reaches, where for, and his chin's toss (`raccoon_model.gd` `reach`, `reach_at`, `reach_toss`), this tick and the last. The model draws them between ticks.
- `raccoon_grab.gd` is a `SkeletonModifier3D` after `raccoon_eat.gd`: a few passes from his lean to his head find the reach (CCD), each part turning only so far, and it's shown part way by how far he reaches.
- It holds his front paws with the eating IK's `TwoBoneIK3D`, and its `PawsFlat` turns them flat again after it.
- `player.gd` `_carry()` is still the only thing that places what he holds. It's drawn from where it lay to his jaws.

**Checked:**
- **The reach, read back headlessly** (a scratch fixture, not kept): with a can under his snout his mouth gets within 2 mm of it, with one 0.4 m off to his side within 1 cm, and his front paws move less than 1 mm. A can 10 cm ahead of his snout comes the last 8 cm.
- **Frames at the game's camera and side on**, in the camp at night (a scratch capture, not kept): the bow, his mouth at the can, the lift with it and the toss, and the nod as he drops it. His front legs first folded into a Z, with his paws tipped up; they're flat now, which is why `PawsFlat` is there.
- **The tests:** every expected value is unchanged. The whole list, run on 26 Nov 2026, passes at its counts:
  - rig 61, pins 26, states 89, and edges 239, 238 and 238;
  - moth 22, moths 15, guide 9, balloon 3D 35, balloon task 71;
  - camp 31, tasks 48, plan 22, tutorial 34, sound, and bubble 87, which picks things up and drops them;
  - fire 25, leaf burst 37, smoke 20 and 8, pizza 21, box 16, tent 16, bear bag 41, waves 15, title;
  - cones 43 and the cone shader 93, huh 6, cake 23 and cooler 11, each at 30, 60 and 144 fps;
  - the asset, material and config checks.
  - `cost_effects` fails as at the baseline (3 of 4, the fire out).

**In play:** I played it the same day, with the moth's wandering and the lines below: "All feel right".

(Drafted by Claude Code on 26 Nov 2026 from my words above. The lean, the timings, the toss and the nod are Claude Code's.)

---

### Revised 26 Nov 2026: the moth wanders as it leads him

"Also, the moth that shows us the line to the campsite is very straight line. It needs to do a little bit more, like feel a bit natural, like a moth in terms of going randomly here or there, but eventually, sort of going coming to or guiding the user. It feels all very much on the right hand side, always on the screen. Can you make it a little natural in terms of guiding? It shouldn't be always sticking to the right hand side. It should sort of guide a little bit more innocuously." As with the cake above, this comes after the `a7` tag.

**What it did** (the revision of 22 Nov, "the moth guides him to the camp"): leading, it sat 3 m on along the trail and 0.95 m up, give or take 5 cm. The trail runs east and the camera looks north, so, measured walking him along it, it was 2.6 m right of his head on the screen on every tick, varying by 0.1 m: about four-fifths of the way across.

**Leading him, now** (`props/moths.gd` `_lead()`; its job, its clip, its sheet and its one authority are as they were):
- **How far ahead** of him on the way it is drifts between 0.5 and 2.2 m (`LEAD_NEAR`, `LEAD_FAR`).
- **It strays** off the way to either side, up to 1.2 m (`STRAY`), and drifts between 0.55 and 1.3 m over the ground (`LEAD_LOW`, `LEAD_HIGH`).
- **Each of those three drifts** on two slow waves of its own (`WAVES`), so they never line up.
- **It flits:** every 0.25–0.7 s it darts to a new spot up to 0.35 m off (`FLIT`).
- **It comes back to him:** every 3–5.5 s it goes once round his head, 0.55 m out and 0.2 m over it, in 1.6 s, then flies on ahead again (`VISIT_*`). It still never comes within 0.25 m of his head.
- **It swings** on a softer spring than it buzzes him on, so it swoops and overshoots a little. It aims on ahead by as much as that spring lags behind him, so running he's still led.
- **Its own random numbers** (`SEED`), so nothing else in the game draws different ones.
- **What doesn't change:** buzzing round his head while he's still, flying in from the trees, never more than 4.5 m from him (`LEASH`), off to the fire once he's at the camp, and leading the chase out of the camp, which goes the same way (`guide_along()`).

**Measured,** walking him along the trail at 2 m/s (the guide test's walk):
- it's 1.14 m right of his head on average, from 0.2 to 1.8 m (the middle 80%), and left of him one tick in twelve;
- it leads him by 1.2 m on the way on average, and is behind him 8% of the time, on its visits back;
- running at 4 m/s, it's 0.9 m right of him on average, and leads him by 1.1 m.

**Seen** at the game camera at night, walking him along the trail with the move keys (a scratch capture, not kept): it loops round his head, then wanders on ahead above and below the trail. Before, it sat in a tight clump out on the right for the whole walk.

**The test:** `tests/test_moth_guide.gd` changes with this revision, from 9 checks to 11, passing at 30, 60 and 144 fps:
- "walking: ahead of him on the way on every tick" becomes "ahead of him on the way at least 3 ticks in 4";
- new: "now and then it comes back round him", behind him on the way on some ticks;
- new: "not stuck out to one side of the screen": under 1.6 m right of his head on average, and left of him on some ticks;
- every other check stays. The moth as it was fails both new checks (2.64 m right on average, never left of him or behind).

**The other tests that read the moth** pass at their counts: moths 15, flutter 22, cake 23 at 30, 60 and 144 fps, tutorial 34, camp 31, states 89, title, waves 15.

**In play:** I played it the same day: "All feel right".

(Drafted by Claude Code on 26 Nov 2026 from my words above. The distances, the waves, the flits, the visits and the spring are Claude Code's.)

---

### Revised 26 Nov 2026: lines burst round what he takes

"also the lines from the object add that as well when grabed", from the same screenshot as the bow above: short lines round the thing being picked up. As with the cake above, this comes after the `a7` tag.

**What shows:** as a thing comes into his jaws (0.21 s after E, or at once if it was at his mouth already), seven short white lines burst out all round it. They ride up with it as he lifts it, fly out, thin and are gone 5 steps later (0.42 s). The sparkles over the loot have already gone as he took it, so the lines take over from them.

**How it's drawn:** as a scribble of the thought icons', in their hand-drawn white strokes with their faint shadow, so it matches the sparkles and the bulb's rays:
- `scripts/scribbles.gd` `grab`: the lines at their own uneven turns round the thing (`GRAB_TURNS`), and how far out each starts and ends and how thick it is on each of its 5 steps (`GRAB`), for a thing 7 cm across its middle (`GRAB_FOR`);
- `scripts/thought_bubble.gd`: it plays through once at its own size, with no pop or bob, and is gone (`ONCE`);
- `scripts/thought_bubbles.gd`: it's put on the thing's middle every frame, and sized to it by its `grab_radius`, between 0.85 and 1.7 times (`GRAB_SIZES`);
- `scripts/player.gd`: a new signal, `took`, as the thing comes into his jaws. It's presentation only: what he holds is his from the press, as before.

**Seen** at the game camera at night, picking up a can in the camp (a scratch capture, not kept): the sparkles over the can, then the lines bursting round it as his jaws close, riding up with it and gone as he finishes lifting it.

**The tests:** every expected value is unchanged. Run on 26 Nov 2026 after this change, the ones that pick things up, and the rest that read him, pass at their counts: bubble 87, tasks 48, camp 31, cake 23 at 30, 60 and 144 fps, cooler 11, sound, tutorial 34, bear bag 41, balloon task 71, pizza 21, cones 43, states 89, rig 61, guide 11.

**In play:** I played it the same day: "All feel right".

(Drafted by Claude Code on 26 Nov 2026 from my words above. The lines' number, sizes and timing are Claude Code's.)

---

### Revised 26 Nov 2026: the camp dressed from a camping pack

"the current version we have seems very empty", then, with the pack and its link, "can u add the planks and assests in the camp more ? it feels really empty currently" ("planks" taken as plants). As with the cake above, this comes after the `a7` tag.

**The pack:** "Low Poly Camping & Survival Pack" by GGiedrius (https://ggiedrius.itch.io/lowpoly-camping-survival-pack, 85 props, v1.1). Its terms: "Royalty-free for personal and commercial projects. You may not resell or redistribute the raw asset files." This repo is public, so, at my word ("Yes, keep them out"), the files stay on disk only, in `assets/props/camping_pack/`, kept out of git, as the MP3s are. SOURCES.md has the rest.

**What was empty:** seen from above, the camp's props sat within about 4 m of the fire. The ground south of it (nearest the camera), round the second tent, east of the keeper's box, the trail's way in and the strip behind the string lights were bare.

**What's there now** (`scripts/camp_dressing.gd`, 78 props from 31 of the pack's models):
- **The way in from the trail:** a signpost, and a notice board.
- **The picnic table's north end,** away from the cooler: a lantern, a loaf and an apple.
- **The back corner behind the party's table:** a crate with a lantern on it, and a barrel.
- **Behind the string lights:** a mossy fallen log, with ferns, flowers and mushrooms.
- **The north-east:** a gear corner under a blue tarp (a crate with a rope coil on it, a barrel, a jerrycan, a bucket and a lantern), and a lantern at the camper's tent.
- **The bear bag's tree:** mushrooms and ferns at its foot.
- **By the woodpile:** a stump with the axe on it, split logs and a wooden bucket.
- **The second tent:** a lantern at its door, a sleeping bag laid out and one rolled up, and a little cooking spot (a stove, a mug and an open can).
- **The fire's south side:** a kettle and a mug, and low plants a little further out.
- **The far south edge:** a third tent (a dome), with a lantern, a camp chair and a rolled sleeping bag; a hammock in the south-west corner.
- **Plants all round the camp's edges and the tents' feet:** berry bushes, ferns, flowers, tall grass and tufts, a little bigger than the pack's (up to 1.6 times) so they read from the game's camera.

**How they go in:**
- **Only if their files are there,** so a fresh clone without the pack has the camp as it was.
- **Low things in the foreground,** where the camera looks over them; tall and solid ones round the edges, away from the campers' routines and the camp's tasks. Nothing solid is within 4 m of the fire.
- **The solid ones** (the crates, barrels, stump, fallen log, signpost, notice board, dome tent, chair and the hammock's posts) have collider boxes. They block him, and the campers' sight, as anything solid does, so out at the edges they give him a little more cover. They go in before the campers' walkways are baked, so the campers walk round them.
- **Their look:** matte like the camp's own props (rough, no specular), with the pack's palette sampled nearest so far off its colours don't run into each other.
- **The seven lanterns** glow, as the pack makes them, and each lights a little round it (3.2 m, warm).
- **Presentation only:** nothing here is used by a task.

**Seen** at the game camera at night, from six spots round the camp (a scratch capture, not kept), and from straight above.

**After play** (27 Nov 2026), on a screenshot of the gear corner: "remove the tent u added the blue tent". The blue tarp over the gear corner came out; the gear under it stays, at my word ("Keep the gear"). So it's 77 props from 30 of the pack's models. The tarp had no collider, so nothing the campers or he do changes.

**The berry bushes, after play** (27 Nov 2026), on a screenshot of one: "these bushes seem off the beeries on them", then "also ur able to go through them that shouldnt happen".
- **Their berries:** in the pack's model, some hang in the air beyond its leaves. Each berry is a small loose piece of the bush's one mesh, so `camp_dressing.gd` (`TUCKED`, `_tucked`) finds them by size and moves each in along the line from the bush's middle till it sits on the leaves, half in them. Berries already in the leaves stay put, and the model's file isn't touched. Seen close up and at the game camera at night: none floats now.
- **They're solid** (`BUSH_SOLID`, a box a little inside the leaves). Walking him straight at one with the move keys, he stopped at its leaves, 0.62 m from its middle. The five are at the camp's edges, 10–12 m from the fire, so they give him a little cover there, as the other solid props do.
- **The ferns, grass, flowers and mushrooms stay walk-through,** as low plants.
- **The tests,** the whole list run on 27 Nov 2026 with the solid bushes: every one at its count, as above. `cost_effects` fails as at the baseline (3 of 4, the fire out).

**The gear corner's jerrycan and metal bucket, and the green tent's sleeping bag, after play** (28 Nov 2026), on a screenshot of each: "remove both of these objects", then "remove the bed as well".
- **They come out** of `camp_dressing.gd`:
  - the jerrycan and the metal bucket by the crate and barrel. The crate, the barrel and the rope's coil (the trip line's, `camp_trip.gd`) and the lantern stay;
  - the sleeping bag laid out beside the second (green) tent. The rolled sleeping bags stay.
- **None of them was solid** or used by anything, so nothing the campers or he do changes.
- **What's left of the dressing:** 71 props from 26 of the pack's models. The trip line took the crate, the coil and the barrel on 27 Nov 2026.
- **Seen** at the game camera at night (a scratch capture, not kept): the crate, the barrel with the coil twinkling on it, and the lantern, with nothing between; the green tent with the ground bare beside it.
- **The tests,** run the same day: camp 31, tasks 48, the trip line 18 and box scare 20 at 60 fps, each at its count.

**The tests:** every expected value is unchanged. Run on 26 Nov 2026:
- **With the pack on disk,** the whole list passes at its counts: the rig 61, pins 26, states 89, edges 239, 238 and 238, the guide 11, bubble 87, camp 31, tasks 48, tutorial 34, balloon task 71, fire 25, bear bag 41, tent 16, cones 43, the cone shader 93, huh 6, cake 23 and cooler 11 at 30, 60 and 144 fps, and the rest. `cost_effects` fails as at the baseline (3 of 4, the fire out).
- **With it moved aside,** as a fresh clone has it, the camp's tests pass at the same counts: camp, tasks, tutorial, bubble, sound, fire, balloon task, pizza, box, guide, states, cones at 30, 60 and 144 fps, cake, cooler and bear bag.
- **Headless frame cost:** the camp is +1.60 ms over an empty scene either way (+1.598 with the pack, +1.602 without). Headless draws nothing, so what the props and the lanterns' lights cost the GPU isn't measured.

(Drafted by Claude Code on 26 Nov 2026 from my words above. What goes where, the plants' sizes and the lanterns' light are Claude Code's.)

---

### Revised 26 Nov 2026: the tutorial at the camp lets him do only what each step asks

"the tuturial is out of wack completely free roam interms of tht things we nned to do for the user sycn it up and make it stricter in terms of what level of frredom user can have interms of actions when he reaches the campsite". As with the cake above, this comes after the `a7` tag.

**What was loose:** the tutorial held him still only while it held the game (the pan, the laugh, the lost moment, the caught beat, eating, the list). In between (hiding, waiting in the bush, the roasting, the plate, the getaway) he could do anything:
- jump, laugh (which the campers hear), climb a tree, or wander off out of the camp;
- leave the bush while told to wait in it;
- and do the camp's tasks before the TO DO list showed them: unzip the backpack, pull the speaker's plug, open the cooler or eat the pizza. The tablecloth, the bear bag, the tent pegs, the balloons, the keeper's box and the pot already waited for the list.

**Now** (`scripts/camp_tutorial.gd` `_freedom`, `ROAM`; `scripts/player.gd` `allowed`, `can()`, `roam_radius`):

| Step | What he can do |
|---|---|
| The pan, the laugh, the lost moment, the caught beat, eating, the list | Nothing, as before |
| "Hide!" | Move, to get to the bush |
| In the bush, waiting for them to look away | Nothing: he stays in it till the first marshmallow's on its way |
| The roasting ("Sneak out") | Move, out of the bush and sneaking up |
| The plate lit | Move, and E to take it |
| The getaway ("Runnn!") | Move, run, sneak and jump, and E to eat it once they've calmed |
| "Yum!", till he opens the list | Nothing but Tab |
| After the list | Everything, as before |

- **Kept to the camp:** till the getaway, he can go no further than 14 m from the camp's middle (it reaches 12.5 m). At that edge he slides along it. In the getaway he's free to run.
- **No laughing or climbing** till the tutorial's done.
- **The camp's tasks wait for the list,** all of them now: the backpack's zipper, the speaker's plug, the cooler's lid and eating the pizza join the rest (`camp_tasks.gd` `revealed`). So none can be done, or ticked, before the list shows them. The checks that skip the tutorial reveal the list at their start, as before.
- **What doesn't change:** the tutorial's beats, timings and words, the campers, and everything after it.

**The tests:**
- **`scripts/tutorial_test.gd`** changes with this revision, from 34 checks to 41, passing at 30, 60 and 144 fps. The new checks, each through real input where it's an action:
  - hiding: F and Space do nothing (no jump, no laugh);
  - hiding: no E or climbing, and the backpack, the plug and the cooler are closed;
  - hiding: walking off the camp, he's stopped at its edge;
  - waiting in the bush: a move key doesn't hop him out;
  - the getaway: he can jump and isn't kept to the camp, still with no laughing or climbing;
  - after "Yum!": a move key doesn't move him;
  - after the list: everything allowed again, anywhere.
- With the steps' rules switched off, the seven fail, and five of the old checks with them: the laugh and the early hop out of the bush throw the tutorial off.
- **Every other test passes unchanged,** the whole list run on 26 Nov 2026 after this change: camp 31, tasks 48, cones 43 and the cone shader 93 at 30, 60 and 144 fps, bubble 87, sound, plan 22, fire 25, balloon task 71, pizza 21, box 16, cake 23 and cooler 11 at 30, 60 and 144, bear bag 41, tent 16, the rig 61, pins 26, states 89, edges 239, 238 and 238, the guide 11, waves 15, title, and the asset, material and config checks. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 26 Nov 2026 from my words above. What each step allows, the 14 m and the checks are Claude Code's.)

---

### Revised 26 Nov 2026: the campers' cones reach half as far

"the vision cones range too large reduce it to half to what it is currently". As with the cake above, this comes after the `a7` tag.

**The change** (`scripts/camp_person.gd`):
- **Calm,** they see 3.5 m (was 7 m): `SIGHT`.
- **Wondering about a noise, or searching** after losing him, 4.5 m (was 9 m): `CURIOUS_SIGHT`.
- Their cones are drawn as far as they see, so they're half as long on the ground.
- **Every share of it stays as it was,** so each of those halves too:
  - sneaking, 0.55 of it: 1.9 m calm (was 3.85 m);
  - dancing, 0.6: 2.1 m (was 4.2 m);
  - round the cake, 0.35: 1.2 m (was 2.45 m);
  - standing in the firelight, half as far again: 5.25 m (was 10.5 m).
- **Alarmed, they still see 14 m** (`ALERT_SIGHT`), as before. That one isn't drawn (an alarmed one's cone stays as long as it was), and it's what keeps a chase on him.

**What follows from it:**
- **The girl sees her balloons float away** only within her sight of the chair (`camp_balloons.gd`, `CampPerson.SIGHT`), now 3.5 m. Further off, she finds the chair empty when her step next takes her past it, as before. Kept so at my word, asked the same day: "Keep it at 3.5 m".
- **Tying the camper's laces:** the others round the cake stand 1.4 m or more from his heels, beyond their 1.2 m now. So walking up to tie them he isn't seen either; before, only sneaking up kept him unseen.

**Seen** at the game camera at night, from the camp's bush, before and after (a scratch capture, not kept): the dancers' cones reached past the fire to the screen's edge, and now stop at about the fire.

**The tests:** every expected value is unchanged.
- **`scripts/camp_test.gd` and `scripts/cones_test.gd`** change how they measure, with their counts staying at 31 and 43. Each put him in plain sight 5 m in front of the camper, which is beyond his sight now. Now they put him halfway between how far the camper sees him sneaking and standing (`PLAIN`, 2.7 m, from the constants; with the old sight that was 5.4 m). The two checks that named "5 m" name that distance instead.
- **The whole list,** run on 26 Nov 2026 after this change, passes at its counts: camp 31, cones 43 at 30, 60 and 144 fps, the cone shader 93 at all three, tasks 48, tutorial 41, fire 25, balloon task 71, cake 23 and cooler 11 at 30, 60 and 144, bubble 87, sound, plan 22, pizza 21, box 16, bear bag 41, tent 16, huh 6 at all three, the rig 61, pins 26, states 89, edges 239, 238 and 238, the guide 11, waves 15, title, and the asset, material and config checks. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 26 Nov 2026 from my words above. Leaving the alarmed sight as it was, and how the two tests measure, are Claude Code's.)

---

### Revised 27 Nov 2026: a smaller bored thought

"reduce the bored bubble size it too big". As with the cake above, this comes after the `a7` tag.
- **The bored thought** (`scripts/scribbles.gd` `_bored`) is drawn at 0.6 of its size from the mock-up (`BORED_SIZE`). It was 1.6 times his height across, and now it's about his height.
- **It shrinks toward the point it hangs over,** so it sits closer over his head and its tail still points at him.
- **Its lines are a little thinner** (`BORED_LINE`, 0.85), so they don't look heavy on the smaller loop.
- **What doesn't change:** when it shows, the bored face, the sigh beside it, and every other thought.
- **Seen** at the game camera at night, standing still till he's bored, before and after (a scratch capture, not kept).
- **The tests:** `scripts/bubble_test.gd` passes at its count, 87, with its expected values unchanged.

(Drafted by Claude Code on 27 Nov 2026 from my words above. The size and the lines' thickness are Claude Code's.)

---

### Revised 27 Nov 2026: one F hops him up onto the picnic table at its ends

"raid the coller task now we need to work on polish it better currrently the jump up to the table is also difficult clunky can't do it from the sides". Then, as it was built: "from the sides it shouldnt be able to direrctly go to the top", "but the side oneside ones atleast". As with the cake above, this comes after the `a7` tag.

**What was clunky:** the table's top is 0.64 m up, and his best jump rises 0.51 m. So from either end, where there's no bench (the cooler's end faces the camera), he couldn't get up at all. From the long sides it takes two jumps: onto a 0.31 m bench, then onto the top.

**The hop-up** (`scripts/player.gd` `HOP_UP_*`, `_hop_up_spot`; the table in the "hop_up" group, `campsite.gd`):
- **At the table's ends,** F on the ground scrambles him up onto the top in one go. It works with a ledge ahead that's too high to jump onto but not too high (0.42–0.85 m over his feet), on the picnic table.
- **From its long sides it doesn't:** a line that meets the table's own bench before its top isn't a hop-up (`HOP_UP_STEP_UP`). So there he jumps onto the bench, then from the bench onto the top, as before.
- **Where he lands:** it looks ahead along his facing out to 1.2 m, and to either side of that line (0.3 m and 0.55 m). He lands 0.25 m in past the edge, on the line nearest his facing where he has room, facing the way he faced. So at the cooler's end, heading straight at the cooler, he lands beside it, not on it.
- **How it looks:** it takes 0.34 s, rising 0.3 m over the straight line, shown with the jump's clips. He lands as from a jump: the landing's squash, and `landed`, heard round as a jump's is.
- **Everywhere else, F jumps as before,** and the jump's timing is unchanged. Nothing else counts as a ledge, not the crates, the keeper's box or the party's table, so nothing else in the game changes.

**Seen** at the game camera at night, from the cooler's end (a scratch capture, not kept): he springs up and lands on the top beside the cooler.

**The tests:**
- **`tests/test_cooler_table.gd`** changes with this revision, from 11 checks to 14, passing at 30, 60 and 144 fps:
  - new: from the north end, a tap of F hops him onto the top;
  - new: from the south end, the cooler's, a tap of F hops him onto the top, beside the cooler and up there with it;
  - new: from the west side, a tap of F is a plain jump, and doesn't put him on the top;
  - every other check stays as it was, the east side's two jumps (onto the bench, then the top) among them.
- **Switched off,** the hop-up fails the two ends' checks and the raid after them. Without the side rule (he'd hop straight up from the sides), the west side's check fails, and the east side's two jumps with it.
- **The whole list,** run on 27 Nov 2026 after this change, passes at its counts: the jump's pins 26, states 89 and edges 239, 238 and 238, the rig 61, the tutorial 41, tasks 48, camp 31, cones 43 and the cone shader 93 at 30, 60 and 144 fps, cake 23 at all three, bubble 87, and the rest. `cost_effects` fails as at the baseline (3 of 4, the fire out).

(Drafted by Claude Code on 27 Nov 2026 from my words above. The hop-up's heights, reach, landing and timing are Claude Code's.)

---

### Revised 27 Nov 2026: he digs in the cooler for a fish, and eats it there and then

"the search should take more time also for the cooler what can we get from it needs to be better food and the eat animation should be available sooner currently it takes a lot of time to get the eat option make sure the animation of searching is done better". From Claude Code's options, my picks: "His rummage in the cooler", "The cooler's food" and "A fish". As with the cake above, this comes after the `a7` tag.

**What it was:** E held for 2 s nosed the lid open, and a tap of E took a pack of sausages. That was the task, and there was nothing to eat.

**Inside the cooler** (`scripts/camp_puzzles.gd`):
- **It's open inside.** `cooler.glb`'s body was a solid box, so the game takes its top face out. Its sides keep their paint (`materials/cooler_body.tres`, untouched).
- **Inside it:** a white liner, a bed of ice with cubes tumbled on it, two cans standing in the ice, and a fish lying under the ice.
- **The fish** is the camping pack's (`SM_Fish`) when the pack is on disk, made matte like the camp's other props. Without the pack, the game builds a low-poly fish of its own. Either way it's 0.24 m long.

**Digging for it:**
- **The lid** opens as before: E held for 2 s, or the low-poly man's drink.
- **With the lid up,** the fish sparkles as loot, till he starts digging.
- **E held at the cooler's east or west rim** digs for it, for 3.5 s (`RUMMAGE_TIME`). It's heard 2.5 m round every 0.5 s (`RUMMAGE_NOISE`). Let go early, and it runs back slowly, as any hold does.
- **He's brought to the rim:** turned to face across the cooler, and moved so the rim is just ahead of his shoulders (`player.gd` `DIG_AT`), as he's brought to the pot's post. Meanwhile the cooler's box doesn't stop him (a collision exception), since up over the rim his front is inside it. Once he lets go, it eases him back out, about 0.15 m. The move keys and F do nothing while he digs. This is a named change to his movement, while E is held at the rim only.
- **Ice flies out** as he digs: small cubes, up over the rim and away. They bounce once off whatever they land on, lie there for 5 s, then melt away over 0.8 s. This is presentation only.
- **Done,** he comes up with the fish across his jaws, on a slant, its tail drooping. The lines burst round it and he tosses his chin, as for a grab. That ticks the task.
- **The hint** becomes "Jump up, dig for fish." (5 words), in place of "Jump up, grab the sausages.".

**Eating it, straight away** (`can_eat_fish()`):
- **When he can:** once he has it, standing still (under 0.3 m/s, `EAT_STILL`) on his feet, out of any hiding spot, and nobody's seen him for 1 s (`EAT_UNSEEN`).
- **How:** holding E eats it in 3 bites over 2.4 s, sat up with it in his paws, as he eats the pizza and the marshmallow (`raccoon_eat.gd`). It's shorter after each bite.
- **Stopping:** moving or being seen stops it, and what's eaten stays eaten.
- **What's left:** its bones, lying where he ate it.
- **Caught with it in his mouth,** he keeps it. The men take back only a thing he holds (`camp_person.gd`), and the task's already done.

**His `rummage` clip** (a named change to the raccoon's clips; not graded):
- **How it's made:** keyed by `design/character/raccoon_v2/anim.py` (`rummage`), built alone by `anim_rummage.py`, as `push` is by `anim_push.py`, and exported by `assets/characters/export_raccoon_v2.py`.
- **Its timing:** 48 frames at 24 fps (2 s), `step` 1/24, looping, `LOOP_LINEAR` in `raccoon_v2.glb.import`'s per-animation settings, as the other loops are.
- **Its seam:** every track's first key matches its last (`anim_rummage.py`'s report: none differ).
- **The pose:** he's up over the cooler's near wall, its rim ahead of his shoulders (`RIM`, the game's 0.28 m at his scale of 0.8). His chest is over it, his front paws down inside on the ice, and his head down in after them.
- **The digging:** for the first 60% of the loop his paws scoop by turns, four scoops in all. Each one rakes back toward him and up, over the rim, as his snout roots between them and his head worries from side to side.
- **The glance:** from 62% to 92% his head comes up out of the cooler, turned to his left, ears up and eyes wide, as if checking for the campers. Then it goes back down to dig.
- **The other eleven clips** are unchanged key for key (compared clip by clip in Godot, old `.glb` against new: the largest difference in any component is 0.0).
- **The files:**
  - `raccoon_v2.glb`: SHA-256 `13890e0fdfdfb3916e5e48a0c0afb7bb496cd37a836bce1e077f064ee359dbce` (896,592 bytes);
  - `raccoon_v2.blend`: `a6121ecda1d77f25a54b368c613583524fea06ce161bcd86a24646a68fc1647f`.
- **Played only by `raccoon_model.gd`,** the rig's one authority, from `rummaging`, which `player.gd` sets, as `pushing` is.

**The tests:**
- **`tests/test_cooler_table.gd`** changes with this revision, from 14 checks to 18, passing at 30, 60 and 144 fps. Its three sausage checks become seven, through real input:
  - not done yet: the task waits for the fish;
  - with the lid up, E at its rim is his to dig in it;
  - holding E, he's up over its rim digging, his `rummage` clip on, ice flying out;
  - not before 3.5 s of it, and a move key held meanwhile doesn't take him off it (he stays within `PUSH_THERE` of the rim, with 0.02 m to spare);
  - done, he comes up with the fish in his mouth, and the task's done;
  - standing still with it, unseen, E is his to eat it;
  - holding E, he sits up and eats it from his paws, and its bones are left lying there.
- **`scripts/tasks_test.gd`** changes with it, its count staying at 48. Each check still expects `true`:
  - "the sausages can be reached" becomes "he can dig in it for the fish";
  - "E takes the sausages" becomes "holding E, he digs it out, the fish in his mouth";
  - "the task's done (since he took them; here dropped in his stash too)" becomes "the task's done as he comes up with it". It no longer carries them to his stash.
- **`tests/test_raccoon_rig.gd`** gains `rummage` among its loops: its length, `step`, `LOOP_LINEAR`, update modes and seam, and "all twelve clips exist". So 61 checks become 66, as `push` made 56 into 61.
- **The whole list,** run on 27 Nov 2026 after this change, passes at its counts: the rig 66, pins 26, states 89, edges 239, 238 and 238, tasks 48, the cooler 18 at 30, 60 and 144 fps, camp 31, tutorial 41, bubble 87, sound, plan 22, cones 43 and the cone shader 93 at all three rates, cake 23 and huh 6 at all three, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, box 16, balloon 3D 35, balloon task 71, moth 22, moths 15, guide 11, tent 16, bear bag 41, waves 15, title, and the asset, material and config checks. `cost_effects` fails as at the baseline (3 of 4, the fire out).
- **With the pack moved aside,** as a fresh clone has it (so the fish is the one built in code), the cooler's tests pass at the same counts: the cooler 18 at 30, 60 and 144 fps, and tasks 48.

**Seen** at the game camera at night, and close up, from his place on the table east of the cooler (a scratch capture, not kept):
- he goes up over the rim head first, and the E's ring fills as he digs;
- ice lands on the table round him;
- he looks round once a loop;
- the lines burst as he comes up with the fish;
- he sits up and eats it, and the bones are left.

(Drafted by Claude Code on 27 Nov 2026 from my words above and my picks. How long he digs, the noise, the ice, the clip's pose and timing, the fish and its bones, and when he may eat it are Claude Code's.)

---

### Revised 27 Nov 2026: a smaller twinkle that fades in and out

"also the twinkle for the interactable items is too big make smaller and they should be fade in and out slowly". As with the cake above, this comes after the `a7` tag.

**The twinkle** is one icon wherever it shows: the three glints over what he can take or use (`thought_bubbles.gd` "shiny"). That's the loot, the pot's post, the bucket, the tent pegs, the bear bag's knot and the cooler's fish.

**What it was:**
- The biggest glint was 0.54 by 0.78 of his height across, about 49 by 70 px at the game's camera.
- It popped in, grew past its size and settled; each glint popped up and out again in about a second; and it shrank away in a quarter of a second.

**Now** (`scripts/scribbles.gd` `SPARKLE_*`, `TWINKLE_*`; `scripts/thought_bubble.gd` `FADES`):
- **Smaller:** drawn at 0.55 of its size (`SPARKLE_SIZE`), toward the point it hangs over, so it sits closer to the thing. The biggest glint is now about 27 by 39 px at the game's camera. Its lines are a little thinner (`SPARKLE_LINE`, 0.8).
- **Each glint fades:**
  - it fades in over 0.75 s (`TWINKLE_IN`, 9 steps), swelling from 0.8 of its size;
  - it holds for 0.5 s (`TWINKLE_HOLD`);
  - it fades out over 0.75 s (`TWINKLE_OUT`), shrinking back;
  - then it's gone till its turn comes round.
  - The three take turns 1 s apart over a 3 s cycle (`TWINKLE_CYCLE`, `TWINKLE_APART`), so two are out at a time.
- **The twinkle as a whole** fades in over 0.6 s as he comes near the thing, and fades out over 0.6 s as he leaves it or the thing stops twinkling, with no pop or shrink.
- **What doesn't change:**
  - what twinkles, and when: within 5 m, as before (`SHINY_RANGE`);
  - every other icon, and how they pop and go;
  - the E over what he can use.
- **It's presentation only.** The game reads which things are twinkling (`glinting()`), and that list is the same as before, on the same tick.

**Seen** at the game's own camera at night, at its default zoom and zoomed in (a scratch capture, not kept). He stood on the picnic table by the cooler with its lid up, the fish twinkling. The capture shut the lid, and the twinkle faded out; it opened it again, and the twinkle faded back in.

**The tests:** every expected value is unchanged. Run on 27 Nov 2026 after this change: bubble 87 (which checks every icon still draws), bear bag 41, fire 25 and tent 16 (each checks its thing twinkles), tutorial 41, tasks 48, camp 31, cooler 18, balloon task 71 and pizza 21.

(Drafted by Claude Code on 27 Nov 2026 from my words above. The size, the fades and their timings are Claude Code's.)

---

### Revised 27 Nov 2026: the TO DO page's tasks written smaller

"reduce the font size of the tasks we have", then "in the tasks panel". As with the cake above, this comes after the `a7` tag.

- **The tasks on the TO DO page** (Tab, `scripts/plan_note.gd` `TASK_SIZE`) are written at 32, in the page's own pixels (it's 1024 by 572, scaled to the window). They were at 40, since 8 Nov 2026 ("also reduce the font size for them"), and 50 before that.
- **What follows the writing:** its crossing-off, and the chalk mark and wavy line under a task the mouse is over, as before.
- **The chalk paw after the key task** comes down with it, from 38 to 30 (`PAW_SIZE`), so it's as big beside the writing as it was.
- **What doesn't change:**
  - the page's title, its rules and their spacing;
  - the boxes and the paw-and-tick stamps at the lines' ends;
  - the scraps along the bottom of the screen (the key task, a task just done and the tutorial's notes);
  - which tasks show, and in what order.
- **Seen** at 1280 by 720, with the page up in free play at night and two tasks crossed off, before and after (a scratch capture, not kept). All nine tasks sit between their rules with room to spare.
- **The tests:** every expected value is unchanged. Run on 27 Nov 2026 after this change: plan 22, which reads the page, and tutorial 41, which picks a task off it.

(Drafted by Claude Code on 27 Nov 2026 from my words above. The size, and the paw's, are Claude Code's.)

---

### Revised 27 Nov 2026: the keeper's box is a real cardboard box, alive as he drags it

"for the scare the camper the box needs to be like a real moveable model where it doesnt feel like a box at at all". From Claude Code's options, my picks: "A real cardboard box" and "Dragged, but alive". As with the cake above, this comes after the `a7` tag.

**What it was:** Viktor Sano's CC0 cube (`Box1`), a closed block with a photo texture, its top cut into two flat flaps in code. Dragged, it slid about flat and rigid, as one block, and it was drawn in steps of a physics tick.

**The box** (`tools/blender/build_keeper_box.py`, new; `assets/props/keeper_box/`):
- **Built from numbers** by Claude Code in a background Blender. Nothing in it is downloaded.
- **An open cardboard box, the size the old one was shown at:** 0.56 × 0.44 m, 0.354 m tall (`keeper_box.gd` `SIZE`). So his reach, his grip, the hiding place and the campers' walkways round it are as they were.
- **Card 8 mm thick:** brown outside, duller inside, its cut edge pale along the rim. Flat-shaded and matte, like the camp's props.
- **A few dents:** the back wall pushed in near a top corner, the left end pushed in low, a crumpled top corner and a scuffed foot.
- **Its print:** the tape it was shut with, cut down the middle, half along each long flap's edge and down each end; on its front, toward the camera, a shipping label with a barcode and lines of writing, and two "this way up" arrows.
- **Four flaps,** each on its own hinge, each half the box's depth deep, as a real box's are. Shut, the long ones lie over the short ones.
- **`keeper_box.glb`:** 27,716 bytes, SHA-256 `60671964c90d8df2b62d5a9292dee65ae54dbcb8a379898ee4b686b722d3969e`. Built twice on one thread (`-t 1`), byte-identical.

**Its flaps** (`scripts/keeper_box.gd`; presentation):
- **Empty, they stand open,** each its own way: 98°, 108°, 116° and 126° from shut (`REST`), loose on their creases.
- **They sway as the box moves.** Each is a spring on its hinge (2.6 Hz, damped), shoved a little the other way as its hinge is shoved: a few degrees as he drags it.
- **Diving in,** they flop shut over him, the short ones first, then the long ones 0.12 s later, over them. Once they're shut (0.35 s in), the long flap away from the camera opens a crack (18°, as before), and his eyes peek out under it.
- **F in it:** it shakes, as before, and its shut flaps rattle.
- **Coming out,** they're flung open and bounce, out to 165° at most.
- **In his jaws,** the flap on his side is pushed down flat against the outside of its wall (264°, `GRIP_FLAP`), out of his face, his teeth on the rim. Creased, it stays down once he lets go, till the flaps flop shut over him.

**Dragged, alive:**
- **His tugs tip it toward him,** while he holds it still: each heave of his `drag` clip tips it onto its near bottom edge, up to 3.5° at the top of the heave (`TUG_TIP`), and it drops flat again as he eases forward. It's read from how high his mouth is: from 0.25 m, his head down, to 0.35 m, heaved back to the rim (`TUG_FROM`, `TUG_TO`). Stepping with it, his head stays up at the rim, so there's no tug.
- **It leans a little the way it's going,** tipping on its leading bottom edge: 1.2° for each m/s, 5° at most, all told.
- **It catches on the ground** every 0.12–0.28 m of the way: it tips on a little, and swings on its middle (up to 3°), which springs back.
- **Let go,** it drops back flat, rocks past it once, and settles in about half a second.
- **E bursting him out** kicks it back from the way he goes.
- **On the physics tick:** it's worked out there, from where `camp_box.gd` puts it, with its own random numbers. The box is now drawn between ticks, as he is (physics interpolation, reset when it's put down). His mouth moves with his clip, which advances on the process tick, so the tugs' timing can differ by a tick between frame rates.

**What doesn't change:**
- where it stands, its size and its hiding place;
- dragging it: E and the move keys, any way, 1.4 m/s, stopped by anything solid (but see "Then, after play" below: he steps in to it first, and it trails him). `camp_box.gd` is still the only thing that moves it. It now also tells the box the side he has it by (`held_side`), his mouth (`held_mouth`, read for his tugs) and which way E burst him out (`burst`);
- F and E in it, who comes to look, the frights, the task and its hint;
- the keeper taking the pot's stand out of it.
- **The CC0 pack's three files** stay in the repo, unused. SOURCES.md and their ATTRIBUTION.md say so.

**The tests:**
- **`tests/test_box_scare.gd`** changes with this revision, from 16 checks to 20:
  - "its top two flaps, shut" becomes "open, its four flaps standing up";
  - "it's three-quarters of the model's size" becomes "its walls are 0.56 × 0.44 m, 0.354 m tall, the size the old box was shown at";
  - new: "he steps in to it, his snout on its rim (0.41 m from its side), and it waits for him";
  - new: "as he pulls it, it tips toward him a little, jolts and swings on its middle, his side's flap down";
  - new: "pulling, he steps back with it (drag_walk); pushing, he steps forward (it backwards); still, he tugs (drag)";
  - "sideways, it goes with him too" (since 23 Nov 2026: the box sliding along beside him, square, as far as he goes) becomes "sideways, it swings round to trail him, the side he has it by to him, his snout still on its rim";
  - new: "held still, his tugs tip it toward him and it drops flat between; let go, it drops back flat, rocking past it, and settles";
  - diving in, it also asks that its flaps are shut over him but for the far one, ajar; and popping out with nobody near, that they're flung open again.
  - How it measures: the tent check asks where the box is clear with its whole place and turn (`_in_the_way` takes a transform now); after the sideways drag, "toward him" is read from where he is, since the box has turned.
  - It passes at 30, 60 and 144 fps. Pulled, it leans up to 2.8° toward him and swings up to 0.9° at each, with his side's flap at 265° on average. He steps back on 48 of 50 ticks of the pull, and forward on 30 of 30 of the push. Taken sideways 0.93 m, it trails him 0.40 m, turned 57°. Held still, his tugs tip it from 0.9° away to 4.5–4.6° toward him, and let go it rocks 1.0–1.1° past flat.
- **`tests/test_raccoon_rig.gd`** gains `drag_walk` among its loops: its length (16/24 s), `step`, `LOOP_LINEAR`, update modes and seam, and "all thirteen clips exist". So 66 checks become 71, as `rummage` made 61 into 66.
- **The whole list,** run on 27 Nov 2026:
  - **In the working tree with this change,** before the balloons' removal (another session's, in progress at the same time) reached it: every test at its count, among them box scare 18, tasks 48, tutorial 41, camp 31, bubble 87, plan 22, sound, fire 25, the rig 66, cake 23, cooler 18, huh 6, cones 43 and the cone shader 93 at 30, 60 and 144 fps, and edges 239, 238 and 238. The tent, the bear bag, waves and title weren't reached there.
  - **On this change alone,** in a worktree of `6111ef6` with only its files: every test at that commit's counts, the tent 16, bear bag 41, waves 15 and title among them, and box scare 18 at 30, 60 and 144 fps.
  - Both times `cost_effects` fails as at the baseline (3 of 4, the fire out).

**Seen** at the game camera at night, at its default zoom and zoomed in (a scratch capture, not kept): the box standing open by him, the flaps shut over him with his eyes under the far one, and the flaps flung open as he bursts out.

**After play** (27 Nov 2026): "looks completely off when we try to drag it anywhere".
- **What was off,** in a scratch capture of six drags (pulled, pushed and taken sideways, from its long side and its end):
  - the flap on his side stood up (84°) right where his head is. Gripping it from behind, his face was hidden behind it, as if his head were in the box;
  - it leaned 3° toward him just held and 4.5° for each m/s, 13° at most, so it rode along tipped 8–13° on one edge, its far side 6–8 cm off the ground, whichever way it went;
  - its other flaps swung up to 40° either way as it went.
- **Now,** as above: his side's flap is pushed down outside its wall; it tips toward him only with his tugs, and only a little the way it's going (5° at most, all told); the jolts and the swing on its middle are a third to a half of what they were; the other flaps sway a few degrees.
- **Seen again,** the same six drags at the game camera, zoomed in (a scratch capture, not kept): his face over the near rim, his snout at it, the box nearly flat, rocking toward him with his tugs.
- `tests/test_box_scare.gd`'s two new checks above were written again to match, and its count stays 18. With it, tutorial 41 and tasks 48 pass, run the same day.

**Then, after play** (27 Nov 2026): "still its soo bad the animation for draging the a raccon doesnt move this his legs just stand and it floats to the direction u go there is a gap btw the box and raccon itself as well".
- **What was wrong:**
  - his `drag` clip is in place, so going any way with the box he slid along on still legs;
  - he held it from wherever he stood when he pressed E, which can be well short of it;
  - the box kept its turn and its place beside him, so taken sideways the two slid along side by side.
- **He steps in to it** (`player.gd` `grip_ready`, `GRIP_THERE`, `GRIP_IN_MOST`; `camp_box.gd` `grip_stand`, `HOLD_AT`): taking it in his jaws, he first walks in until he's 0.41 m out from the middle of the side he has it by, his snout on its rim, as he's brought to the pot's post. That takes at most 0.4 s. Meanwhile the move keys wait, and the box doesn't move.
- **It trails his mouth** (`camp_box.gd` `_drag`): each tick it's put with the side he has it by at his mouth (0.41 m ahead of him), hanging back from there the way it already lies, turned so that side faces him. Pulled straight back or pushed ahead, it goes straight. Taken sideways, it swings round behind him, as a thing dragged by one edge does. Anything solid in its way still stops him where he was.
- **His legs step** (his new `drag_walk` clip): played while he moves with the box. Held still, he tugs (`drag`) as before. Backing off with it, it plays forward; pushing it ahead, backward, which is a forward step. It's paced like his gaits (`raccoon_model.gd` `DRAG_WALK`), up to 4 times its own speed: at his 1.4 m/s, 2.5 times.
- **The tablecloth stays on `drag`:** how far it's pulled follows his mouth in that clip (`camp_pizza.gd`), and `tests/test_pizza_task.gd` expects `drag` on every tick of the pull. So `drag_walk` is only for the box.
- **These are named changes:** his movement while he drags the box (the step in), the box's turn as it trails him, and a new raccoon clip.

**His `drag_walk` clip** (not graded):
- **How it's made:** keyed by `design/character/raccoon_v2/anim.py` (`drag_walk`), built alone by `anim_drag_walk.py`, as `rummage` is by `anim_rummage.py`, and exported by `assets/characters/export_raccoon_v2.py`.
- **Its timing:** 16 frames at 24 fps (0.667 s), `step` 1/24, looping, `LOOP_LINEAR` in `raccoon_v2.glb.import`'s per-animation settings, as the other loops are.
- **Its seam:** every track's first key matches its last (`anim_drag_walk.py`'s report: none differ).
- **The pose:** the walk's trot run backwards, each paw planted and pushing forward under him as he backs off, then lifted and set down behind, a 0.28 m stride (the walk's is 0.26). Above the legs, `drag`'s pose near the top of a heave: braced back on his haunches, head low and jaws set at the box's rim, ears flat, eyes narrowed, worrying it a little with each step.
- **The other twelve clips** are unchanged key for key (compared clip by clip in Godot, old `.glb` against new: the largest difference in any component is 0.0).
- **The files:**
  - `raccoon_v2.glb`: SHA-256 `08353eafa49be9e010b90ad521067f0875f1880aa8a97234e81e51531490a87e` (929,468 bytes);
  - `raccoon_v2.blend`: `bc5eb9df24290685f73233a1d4fd48c157247f8167a7eb31255a35e004214761`.
- **Played only by `raccoon_model.gd`,** the rig's one authority, from `dragging`, `speed` and `drag_way`, which `player.gd` sets.

**Seen** at the game camera, zoomed in (a scratch capture, not kept): his snout on the rim with no gap; his paws stepping back frame by frame as he pulls it; taken sideways, the box swinging round behind him until he's backing away with it.

**The tests,** run on 27 Nov 2026 after this: box scare 20 at 30, 60 and 144 fps, the rig 71, states 89, pins 26, edges 238 at 60, pizza 21, tasks 48, tutorial 41, camp 31, bubble 87, cooler 18, trip line 18, cake 23 and sound, each at its count.

(Drafted by Claude Code on 27 Nov 2026 from my words above and my picks. The box's build, its colours, dents and print, the flaps' angles and springs, the tip with his tugs, the lean and the jolts, the step in, the box trailing him, the `drag_walk` clip, and their numbers, are Claude Code's.)

---

### Revised 27 Nov 2026: a trip line takes the balloons' place; longer task names

"what abt the ballons go i need to remove that tasks looks and is very cluncky we have a hammock i want some sophisticate tasks we have other tools now as well give me ideas what we can do ?" From Claude Code's five ideas, the trip line: "Yeah, I like this idea. We can implement this, update this for maybe the balloon. We can remove the balloon routine and update this." Then, from its options: "Anyone who walks into it" and "Keep the chair and her sit". And for the list: "the task in the to-do list need to be a little longer ... they don't need to be like complete sentences, but like 4 to 5 words, like maybe 6 to 7 words". As with the cake above, this comes after the `a7` tag.

**What goes:** Let the balloons go, and everything that was only the balloons':
- `scripts/camp_balloons.gd`, `props/party_balloon.tscn` and `.gd`, `props/balloon_bunch.tscn`, and their clips, `animations/balloon_bob.tres`, `balloon_inflate.tres` and `balloon_float_away.tres`;
- their tests, `tests/test_balloon_3d.gd` (35 checks) and `tests/test_balloon_task.gd` (71);
- the girl's balloon step: blowing them up the first time, and minding them after.
- They're all at the `a7` tag and in history. The girl's call to the others (`camp_person.gd` `call_out`, `called`) stays, unused by the game.

**The girl:** her routine is dance → warm her hands → sit → dance.
- **Her chair** stands where it was, south-west of the fire, facing it, from the start (`scripts/camp_chair.gd`, the balloons' chair kept as it was).
- **She sits on it** for 20–30 s, as before (`GIRL_SIT_TIME`, her `sit` clip).

**Trip a camper with the crate's rope** (`scripts/camp_trip.gd`), a camp task in the balloons' place, id `trip`, its hint "Tie the rope across paths." (5 words):
- **The rope:** a coil on a barrel in the gear corner, north-east (from the fire, 8.7 m east and 5.7 m north), with a crate beside it.
  - From the ground it's out of his reach. He hops up onto the crate (F, as onto the picnic table's ends) and takes the coil in his mouth (E). It twinkles while it's his to take.
  - The crate, the barrel and the coil are the camping pack's when it's on disk, made matte; without it, they're built in code. (They were camp_dressing.gd's, which no longer places them.)
- **Tying it:** with the coil in his mouth, at one of the camp's upright things, holding E for 1.2 s ties its end there, as he tugs at it (his `drag` clip). The places:
  - the string lights' three poles, the bear bag's tree, the party table's two legs nearest the fire, the speaker, the pot's two posts (once each is up), each log seat's two ends, and the girl's chair;
  - they were picked from where the campers walk: in a scratch run of their routines (10 minutes), every line between two of these through the middle of the camp was walked across within about 40 s, by whoever's way it lay on.
  - While he has the coil, the places he could tie at twinkle.
- **The rope pays out** behind him as he carries the coil off, 5.5 m at most (`ROPE_LEN`). Further, it's pulled out of his mouth, as the speaker's cord is, and lies just back from the end, his to take again.
- **Across:** at a second place 1.5 to 5.5 m from the first, with the line keeping 0.75 m clear of the fire's middle, holding E ties the line across, 0.15 m up. The coil's left lying at its foot.
- **The trip:** anyone whose step crosses the line goes over it, forward. That's anyone walking or running, chasing him too; not the camper carrying his cake, nor anyone round it, nor anyone already down.
  - **Their fall** is heard 8 m round, as his laugh is (`HEAR_FALL`), so the others wonder and come to look.
  - **The second knot gives:** the rope lies slack from the first, and the coil's his to take and tie again.
  - **The first trip ticks the task.**
- **After the fall:** they lie there 1 s after the fall (`STUMBLE_LIE`), get up, and are confused where they fell ("?", a "huh?"), then go back to their routine. One who was chasing him in the cake's chase is after him again.
- **Untying:** with his mouth empty, holding E for 0.8 s at the knot he tied last unties it, and the coil's in his mouth.
- **Seen tying,** they react as they always do; nothing new.
- **Named changes:** the campers' reaction to the line (`camp_person.gd` `trip_over`), the girl's routine, and his grab: something kept up high, the coil on its barrel, is his only once he's up there too (`player.gd`, its `grab_above`).

**Every camper's two new clips** (a named change to their clips; not graded), keyed by `tools/blender/animate_chubby.py` (`stumble_clip`, `stumble_up_clip`) from each one's own measurements (how high their hips are, how long their legs and feet, how far their belly stands out), for the chubby man, the low-poly man and the girl. The fire keeper, a copy of the low-poly man, has them too.
- **`stumble`:** 30 frames at 25 fps (1.2 s), one-shot. A foot catches behind; a lurching step with the arms flung out; diving forward onto the hands; flat on the front, the feet behind on their toes, the head lifted; a bounce, and lying there.
- **`stumble_up`:** 55 frames (2.2 s), one-shot. Pushing up on the arms, the knees under, kneeling up, a foot forward, standing, and brushing the legs off.
- **Re-keyed alone** (`CHUBBY_ONLY`, `LOWPOLY_MAN_ONLY`, `SIMPLE_GIRL_ONLY`) on one thread. Every other clip of the three is key for key the old `.glb`'s (compared clip by clip in Godot: the largest difference in any component is 0.0).
- **The files** (SHA-256):
  - `chubby_boy.glb` `018ec1a13bda2d15e55ca9ee810c7cbe8c013a6869901ce9ed1f0d78a5c62831` (3,558,136 bytes), `chubby_boy.blend` `ff1eaf17656e22c3faa8b82f96b57254d9b395df3be3b337213c829e29341824`;
  - `lowpoly_man.glb` `f904affc1277b0d0a2bcbb2a7b6203a0f6b29341ca5ca8f28df25663fed38f43` (3,925,084 bytes), `lowpoly_man.blend` `dfbe67ef04c4e18d4d4e56290c31a6e68612aca6b23acc8cca7b4ca0179ce04b`;
  - `simple_girl.glb` `019e64a65969285df0ba7e6a836efcd908d0eb52dbfb0be02aad960a1dd6b3e7` (3,123,516 bytes), `simple_girl.blend` `c25d0a443ab7da8ef0200df6395b2e7563c3fbb54f2d67baee9492c253e25bc4`.
- **Played only by `camp_person.gd`,** each camper's player's one authority.

**The TO DO list's names,** 4 to 7 words now (camp_tasks.gd, and the cake's in camp_finale.gd); the hints are as they were:

| Was | Now |
|---|---|
| Investigate the music | Follow the music through the woods |
| Steal the marshmallows | Steal the marshmallows from the backpack |
| Turn the music off | Shut off the party's music |
| Raid the cooler | Raid the cooler on the picnic table |
| Dismantle the tent | Bring the camper's tent down |
| Raid the bear bag | Raid the bear bag in the tree |
| Let the balloons go | Trip a camper with the crate's rope |
| Eat the pizza | Eat the pizza off the party table |
| Scare a camper | Give a camper a nasty scare |
| Tie his laces | Tie the camper's laces together |
| Swipe his red beanie | Swipe the camper's red beanie |
| Get away with it | Get away with the red beanie |

- The longest, "Steal the marshmallows from the backpack", is 495 of the page's 535 px at its size 32, so each fits on its line with its box beside it.
- They're written out a little longer when one's done, as the writing's timed by its letters (`plan_note.gd` `write_time`).

**The tests:**
- **`tests/test_trip_line.gd`** (new), 18 checks through real input, passing at 30, 60 and 144 fps:
  - the task on the list, its name 4–7 words, its hint 5 at most, no balloons;
  - the gear corner, the coil out of reach from the ground, the hop up, the coil taken;
  - the twinkles, the first knot, the rope pulling the coil from his mouth, taking it again;
  - which places the second end may go (too far, or through the fire, refused), the line tied across;
  - the low-poly man, his routine moved on as tasks_test.gd moves theirs, walking into it: `stumble`, the task done, heard, the knot giving;
  - lying, `stumble_up`, confused;
  - untying;
  - tied again, the camper chasing him (PURSUE) going over it, and after him again once he's up.
- **Expected values changing with this revision,** each count staying as it was:
  - `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/tutorial_test.gd`: their task lists with `trip` in place of `balloons`; cones_test.gd, tasks_test.gd and `scripts/sound_test.gd` tick `trip` on their way to every task done;
  - `scripts/tasks_test.gd`'s routine check: after warming her hands she goes to sit, not out to the balloons, then dances ("Routines: then to her chair to sit, and round again: she's back dancing");
  - `tests/test_box_scare.gd`, `tests/test_pizza_task.gd` and `tests/test_cake_finale.gd`: each one's task name, the new one;
  - `scripts/plan_test.gd` changes how it measures only: it times the writing from the task's own name.
- **`scripts/camp_test.gd` changes how it measures,** its count staying at 31: it puts him far off once he's down from a shoo's leap, not at 13.5 s whatever he's doing. Without the pack, the new timing had him mid-leap at 13.5 s; a leap carries him on from where it was, so he stayed in their reach and the men kept after him. Its expected values are as they were.
- **The whole list,** run on 27 Nov 2026 after this change, passes at its counts: the rig 66, pins 26, states 89, edges 239, 238 and 238, moth 22, moths 15, guide 11, tasks 48, camp 31, tutorial 41, plan 22, bubble 87, sound, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, box 18, huh 6, cake 23, cooler 18 and the trip line 18 (each of those four at 30, 60 and 144 fps), cones 43 and the cone shader 93 at all three rates, tent 16, bear bag 41, waves 15, title, and the asset, material and config checks. `cost_effects` fails as at the baseline (3 of 4, the fire out).
- **With the pack moved aside,** as a fresh clone has it (the crate, the barrel and the coil built in code): the trip line 18 at 30, 60 and 144 fps, cones 43 at all three, tasks 48, camp 31, tutorial 41, plan 22, bubble 87, sound, fire 25, pizza 21, box 18, guide 11, states 89, cake 23, cooler 18 and bear bag 41.

**Seen:**
- **At the game camera at night,** the campers unseeing, through real input (a scratch capture, not kept): he hops onto the crate and takes the coil off the barrel; ties it at the party table's leg; walks off south with the rope paying out to the west log seat's end, and ties it across. The low-poly man, his routine moved on, walks into it, lurches with his arms flung out and lands flat on his front, the rope going slack; he lies there, kneels up and stands, and the keeper comes over with a "?".
- **The fall and the get-up** from the side and from above, on all three figures, frame by frame (Blender renders, not kept), before they were exported.
- **The TO DO page,** at 1280 by 720: all nine names, each on its line beside its box.

(Drafted by Claude Code on 27 Nov 2026 from my words and picks above. The rope's length, the places to tie, the timings, the clips and the names are Claude Code's.)

---

### Revised 27 Nov 2026: the stream is solid and flows; lose the camper's mallet in it

"if you can make flowing water that we have at this point, we can walk over the water in the game. So I don't want that. So update that we can't walk over the water. It's flowing. Some animation, if you can add it to the water, that'll be nice. And then eventually, we want a task in which is like to lose the hammer. So after the third guy is done with the hammer, he puts it down right after he's put up the tent. So let's put the hammer, steal the hammer, and put it into the the water. So it basically floats away." Then, from Claude Code's options for what he does when it's gone, "Looks for it, gives up": "yes and he starts looking for the hammer around and then gives up and then goes to eat pizza"; and, with a picture of someone scratching their head under a thought of what they'd lost, "the huh for the bald guys sould be something like this with the hammer". As with the cake above, this comes after the `a7` tag.

**The stream** (`scripts/forest.gd`).
- **What it was:** since 23 Oct 2026 ("remove the barriers u have in the game"), it had no wall of its own, and he walked across it as if it were ground. Its water was flat colour.
- **Solid now:** boxes over the water all along it, 1.08 m either side of its middle (`WATER_SOLID`: the water's widest, with its wobble), 8 m high (`WATER_TALL`), so no jump or hop off a tree lands on top.
  - They're on a physics layer of their own (`WATER_LAYER`, layer 11), which only he (`player.gd`) and the campers (`camp_person.gd`) collide with. The campers' sight crosses the water, and a thing dropped over it falls through to it.
  - The campers' walkways keep off it where it runs past the camp's north edge (`campsite.gd` `_bake_walkways`).
  - Walking at it from the bank, he stops 1.37 m from its middle: his front paws at the water's edge, his mouth over it (0.93 m from the middle).
- **The footbridges:** the cabin's, as it was, and a second plank footbridge like it where the cake's chase crosses the stream, square to it (`EAST_BRIDGE_X`, x 64.4). Without it the chase couldn't reach the forest's north-east edge (`camp_finale.gd` `CHASE_WAY`). I was asked how the chase should cross and didn't answer; the second bridge is Claude Code's pick. It's 0.4 m east of the chase's line, which clears a birch at its north end.
- **Nothing else in the forest moves:** the water's built after everything else, with its own random numbers, and the cabin's bridge draws the same numbers as before.
- **Flowing:** two layers of pale ripple streaks over the water (`props/stream_flow.tscn`).
  - Each layer is a ribbon along the stream, its texture soft dashes made in code (256 x 64, repeating along the stream), with an unshaded material that adds its colour over the water. Nothing in `shaders/` is touched.
  - Their textures slide east by a clip saved as a resource, `animations/stream_flow.tres`: 5 s, `step` 1/24 s, `LOOP_LINEAR`, two value tracks on the layers' `material_override:uv1_offset`, linear and continuous, from 0 to -1 tile.
  - A tile is 3 m on the first layer and 2 m on the second (`FLOW_TILES`): 0.6 and 0.4 m/s, so they drift past each other. The texture repeats every tile, so the wrap doesn't show.
  - `forest.gd` plays it once, as the level is built, its one authority.
- **Named changes:** his movement and the campers' (neither can walk onto the water), and the forest's look (the streaks, the second bridge).

**The camper's mallet** (`scripts/camp_mallet.gd`, new).
- **"The third guy"** is the camper in the red beanie, the only one with a mallet: his `hammer` clip, pegging out his tent's guy rope (`campsite.gd`).
- **Before,** the mallet lying by the peg while he wasn't hammering was a picture of it, nothing anyone could take.
- **Now it's the mallet itself.** While he hammers (his peg step, 25–35 s at the start of his routine, or pitching his tent again), it's in his hand. The rest of the time it lies by the peg, where the picture lay (`MALLET_DOWN`). So once his first pegging's done, he's put it down.
- **Taking it:** lying there, once the tutorial has shown the camp's tasks, it twinkles and E takes it in his mouth, as any loot (`player.gd` `held`, `_carry`). He holds it across his jaws by the handle, turned so its head sticks out ahead of his snout.
- **Caught with it,** he drops it and the camper who caught him takes it back to the peg, as anything of theirs (`camp_person.gd` TAKE).
- **Into the stream:** let go of over it, or within 0.35 m of its edge (`IN_REACH`), it falls in.
  - A splash of rings spreads on the water, and the task's done there and then.
  - It drifts off east at the water's speed (0.6 m/s, `forest.gd` `FLOW_SPEED`, easing up over 1.5 s), turning slowly and bobbing, a ring spreading round it now and then.
  - After 10 s it goes under (`FLOAT_TIME`, then 1.4 s), gone for good.
- **The task:** "Lose the camper's hammer in the stream" (7 words), id `mallet`, its hint "Steal it, drop it in." (5 words), on the camp's list after Give a camper a nasty scare. The name and hint are Claude Code's.

**What the camper does when it's gone** (`camp_person.gd` LOOK).
- **When:** next at his peg with it not there (in the stream, in the raccoon's mouth, or left lying somewhere else).
- **He scratches his head** (`confused`) for 2.2 s under a thought of the mallet, with a "huh?".
  - The thought (`scribbles.gd` "mallet", drawn by `camp_input.gd` in place of the "?"): a filled white bubble with a dark scribbled rim, two small puffs down to his head, and the mallet in it, tilted, its handle wood and its head dark, as in the picture.
  - Unlike the raccoon's thoughts it's filled, so it reads over the camp at night. It's about 0.55 m across and follows his head as he bends.
- **He looks round where it lay:** he walks to three places about it (1 to 1.8 m out), and bends over the ground at each for 1.4 s.
- **He gives up:** he scratches his head again (1.6 s), then goes to have his pizza. About 13.5 s in all.
- **Gone for good** (in the stream), he leaves his pegging out of his routine from then on: roast, then pizza. And he can't hammer his tent's pegs back in, so pulled down, the tent stays down.
- **Not gone for good,** he looks again the next time his routine brings him to his peg. Lying loose within 2.5 m of where it goes, he finds it, picks it up, puts it back and hammers again.
- **Seeing the raccoon** meanwhile is a fright, as at his routine.
- **Named changes:** the camper's routine and reactions (the look, leaving his pegging out, no pitching his tent without it). No clip is new or changed: he uses `confused`, `bend`, `walk` and `hammer`.

**The tests.**
- **`tests/test_mallet_stream.gd`** (new), 21 checks through real input, passing at 30, 60 and 144 fps:
  - the task on the list, its name 4–7 words and its hint 5 at most;
  - the flow's clip read back (every track resolves, 5 s, `step` 1/24, `LOOP_LINEAR`, linear and continuous), playing, both layers moving east at 0.6 and 0.4 m/s;
  - the water's layer, and the walkways keeping 1.48 m off its middle;
  - walking at it, he's stopped on the bank; over each footbridge, he gets across;
  - the mallet in the camper's hand at first, then down by the peg, twinkling, and E takes it;
  - left lying near the peg, the camper finds it and puts it back; caught with it, the low-poly man takes it back;
  - at the water's edge, E lets it fall in: the task's done, the splash; it drifts 2.05 m east in 4 s, on the water; then it's gone;
  - the camper looks for it (the thought, the head-scratch, a "huh?"), bends in three places round it, gives up after 13.5 s and goes to his pizza; then his pegging's left out and he can't pitch his tent;
  - chasing the raccoon from across the stream, the camper can't wade it.
- **Expected values changing with this revision,** each count staying as it was:
  - `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/tutorial_test.gd`: their task lists gain `mallet` after `scare`;
  - `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/sound_test.gd` tick `mallet` on their way to every task done. Two checks' names follow: "All eight done" becomes "All nine done", and "All nine tasks done" becomes "All ten tasks done".
- **The whole list,** run on 28 Nov 2026 after this change: every test passes at its count. At 60 fps: the tutorial 41, tasks 48, camp 31, plan 22, bubble 87, sound, fire 25, tent 16, bear bag 41, leaf burst 37, smoke 20 and 8, pizza 21, the rig 71, pins 26, states 89, moth 22, moths 15, and the asset, material and config checks; waves 15 and title in real time; and at 30, 60 and 144 fps, cones 43, the cone shader 93, cake 23, cooler 18, the trip line 18, box scare 20, huh 6, the guide 11 and edges 239, 238 and 238. `cost_effects` fails as at the baseline (3 of 4, the fire out).

**Seen** at the game camera at night (a scratch capture, not kept):
- the streaks sliding along the stream, half a second apart;
- him walking at the water and stopping on the bank;
- the mallet lying by the peg, twinkling, and in his mouth;
- the splash at the edge, and the mallet drifting off downstream;
- the camper scratching his head under the mallet's thought, bending over the ground round the peg with it over him, then off to his pizza;
- him on the chase's footbridge.

**What changes with it:** `scripts/forest.gd`, `props/stream_flow.tscn`, `animations/stream_flow.tres`, `scripts/camp_mallet.gd`, `scripts/campsite.gd`, `scripts/camp_person.gd`, `scripts/camp_tasks.gd`, `scripts/camp_input.gd`, `scripts/scribbles.gd`, one line of `scripts/player.gd` (his collision with the water), the four tests above, the new test, and CLAUDE.md's test list and one-authority lines.

(Drafted by Claude Code on 28 Nov 2026 from my words and picks above. The water's colliders and layer, the second bridge, the streaks and their speeds, the mallet's hold, the drift and its timings, the look's places and timings, the thought's drawing, and the task's name and hint are Claude Code's.)

---

### Revised 28 Nov 2026: the keeper's logs lifted, carried and lobbed on; thoughts of a log and a pizza

"Similar to the hammer of the as the user wants. Identify some other aspects in user routines that we can add in which, for example, the fire, in which the guy needs log, so you can identify, okay, logs are needed. Also, the animation for logs is a little bad. Can you update that to getting and fetching the logs and how he's carrying it? It feels completely off. So we can add that in, and you can identify and let me know, looking at the other routines, how we can add the bubble for specific items. You can add the pizza one to the fat guy as well later on when he walks to the pizza and all." As with the cake above, this comes after the `a7` tag.

**What was off** (seen at the game camera at night, a scratch capture, not kept):
- At the woodpile he bent with his hands on his knees, peering (`bend`), beside the pile rather than at it.
- He walked off with a shrunk copy of the whole woodpile, all five logs, in one hand, swinging with his walk.
- At the fire he peered again (`bend`), and the log vanished as the fire took it.

**The log now** (`scripts/camp_person.gd` `_tend`; `scripts/camp_fire.gd` `log_mesh`, `log_on_pile`, `log_landing`):
- **One log,** as the pile's are: 0.62 m long and 0.07 m thick (`LOG_LONG`, `LOG_R`).
- **At the woodpile:** as he gets there, a log lies on the pile's top, across his front.
  - He steps in the last bit, to 0.6 m from the pile's middle (`PILE_STAND`; it was 0.75 m).
  - He squats and leans in, both hands onto the log near its ends, palms down, and grips it 0.68 s in (`LIFT_GRIP`).
  - Turning his palms up under it, he stands with it across his belly. That's his new `lift`, 2 s.
- **Carrying it:** across his belly in both hands, palms up under it near its ends, his forearms steady as he walks (his new `carry`, a looping walk).
  - It rides on his palms: it's placed from his two hand bones every frame, in his skeleton's own space, so it's drawn with his hands at any frame rate.
- **At the fire:** he dips at the knees, swings the log down a little, then up and out in front of him, and lets go 0.68 s in (`TOSS_LET_GO`). He follows through and stands. That's his new `toss`, 1.6 s.
  - It flies 0.45 s in an arc onto the burning logs (`LOG_FLY`), turning a little.
  - The fire takes it as it lands (`add_log`, game code, on the physics tick).
  - Then it burns down into the flames over 1.2 s and is gone (`LOG_BURN`).
- **Frightened with it in his hands,** it's gone from them, as before. Once it's left his hands, it carries on to the fire.
- **Setting the pot back up** is as before (`bend`).
- **Timing:** a log now takes him about 8.8 s, from one going on to the next (the fire test's log times: 13.15, 21.92, 30.70 and 39.60 s). It was about 7.7 s. The fire test's "about 8 s" allows 6.5 to 9.5 s, and its expected value is unchanged.

**His three clips** (a named change to the low-poly man's clips, and so the fire keeper's, a copy of him; not graded), keyed by `tools/blender/animate_lowpoly_man.py` with the chubby man's solver, at 25 fps:
- **`lift`** (`lift_clip`): 50 frames (2 s), one-shot.
- **`carry`:** 28 frames (1.12 s), looping, `LOOP_LINEAR` in `lowpoly_man.glb.import`'s per-animation settings, as his other loops are. It's his walk with his arms solved to the log's hold (`_carry_hold`).
- **`toss`** (`toss_clip`): 40 frames (1.6 s), one-shot.
- **His hands** miss their marks by 8.4 mm at most. `log_points` prints where each palm's middle is in its hand bone and which way it faces; the game holds the log from those (`LOG_PALMS`).
- **Re-keyed alone** (`LOWPOLY_MAN_ONLY=lift,carry,toss`) on one thread, twice, byte-identical. His other twelve clips are key for key the old `.glb`'s (compared clip by clip in Godot: the largest difference in any component is 0.0).
- **The files:**
  - `lowpoly_man.glb`: SHA-256 `3e9d9704a84cac1e823aca6bdc221853617c3f805285ff1f898f86f2b393b851` (4,044,948 bytes);
  - `lowpoly_man.blend`: `83a1648ae26f27d737258834a280ffc53756cba16d0936596300298cac590b71`.
- **Played only by `camp_person.gd`,** each camper's player's one authority.

**Thoughts of what they're going for** (`camp_person.gd` `thought`, drawn by `camp_input.gd`; `scribbles.gd` "log" and "pizza"): the mallet's bubble, filled white with a dark rim, now for what they go for as well as what they've lost.
- **The keeper's log:** while he heads for the woodpile; gone once he has it.
- **The camper's pizza:** a slice, its crust and three pepperoni, while he walks to his pizza (`campsite.gd`, his pizza step's `thought`); gone once he's there. Walking to roast, or anywhere else, there's none.
- **No "huh?"** with these: only looking for something lost has one.
- **The mallet's thought** is as it was.

**The tests:**
- **`tests/test_keeper_logs.gd`** (new), 11 checks through the real level, passing at 30, 60 and 144 fps:
  - the keeper's clips: `lift` 2 s and `toss` 1.6 s once through, `carry` 1.12 s looping; every track resolves;
  - heading for the woodpile he thinks of a log, nothing in his hands;
  - there, the log lies on the pile's top as he starts to lift; it's in his hands 0.683 s in, its ends on his palms (2 mm off); the thought's gone;
  - he carries it to the fire, `carry` on every tick of the walk, its ends on his palms all the way (at most 8 mm off at 30 fps, 4 mm at 60, 2 mm at 144), lying level;
  - at the fire he lobs it: it leaves his hands 0.683 s in and flies 0.467 s, and the fire gains 0.30 only as it lands;
  - it lands in the pit's middle, burns down into the fire and is gone after 1.18 s;
  - frightened with a log in his hands, it's gone from them;
  - the camper walking to his pizza thinks of it; walking to roast, or there, he doesn't;
  - the thoughts' drawings: a filled bubble with the log in it, and with the pizza.
- **No expected value changes.**
- **The whole list,** run on 28 Nov 2026 after this change: every test passes at its count. At 60 fps: the tutorial 41, tasks 48, camp 31, plan 22, bubble 87, sound, fire 25, tent 16, bear bag 41, leaf burst 37, smoke 20 and 8, pizza 21, the rig 71, pins 26, states 89, moth 22, moths 15, and the asset, material and config checks; waves 15 and title in real time; and at 30, 60 and 144 fps, cones 43, the cone shader 93, cake 23, cooler 18, the trip line 18, box scare 20, huh 6, the guide 11, the mallet 21, the logs 11 and edges 239, 238 and 238. `cost_effects` fails as at the baseline (3 of 4, the fire out).

**Seen** at the game camera at night, the camera following the keeper, then the camper (a scratch capture, not kept):
- the keeper heading for the woodpile under his log thought;
- squatting at the pile and gripping the log, standing with it across his belly, and carrying it;
- at the fire, his dip, the lob, the log in the air over the pot, and the log in the flames;
- the camper walking past his tent to the table under his pizza thought, and the thought gone at the table.

**What changes with it:** `scripts/camp_person.gd`, `scripts/camp_fire.gd`, `scripts/campsite.gd`, `scripts/camp_input.gd`, `scripts/scribbles.gd`; `tools/blender/animate_lowpoly_man.py`, `assets/characters/lowpoly_man.blend`, `.glb` and `.glb.import`; the new test, and CLAUDE.md's test list and one-authority lines.

(Drafted by Claude Code on 28 Nov 2026 from my words above. The log's size and places, the three clips' poses and timings, the flight and the burning, the thoughts' drawings, and which thoughts go where are Claude Code's.)

---

### Revised 28 Nov 2026: her birthday cake, his plan bent four ways to the cake on his face

"Look at the tie the laces i want more built up to the this task cause its the final act before we initate the transtion to the nxt phase ... sub tasks that build up to something that happens it need not be just the tie the laces ... multiple tasks to evntually something like cake on the face". Then: "It doesn't have to be just one action task like E and something happens. We have aspects of gameplay within the game as like we are able to hide, we are able to move around things ... we are able to drag things around and stuff. Like the hammer". From Claude Code's options, my pick: "Bend his plan". As with the cake above, this comes after the `a7` tag.

**What was thin:** once the cake was out, the finale was one hold. E at his heels for 2.5 s while he stood at his table, and 2.5 s later he walked off and fell by himself. Nothing built up to it.

**Now:** it's the girl's birthday, and the cake is his surprise for her. He has a plan: light its candles, call everyone to her chair, and give it to her while they sing. Each step of the finale bends that plan with something different the raccoon does (taking, dragging, shoving, sneaking, hiding, pouncing), and each leaves the camp changed for the next.

**The tasks,** each added to the list as it comes up, as the cake's are (`camp_tasks.gd` `add_finale`):

| Task (4–7 words) | Hint (5 at most) | On the list when | Ticked when |
|---|---|---|---|
| Steal the lighter off his table | Hop up while he's inside. | he puts his lighter down and goes into his tent | he gives up looking for it |
| Drag the keeper's box by her chair | Drag it, don't be seen. | he sets off for the fire with the cake | the box stands by her chair |
| Douse the fire while they sing | Tip the pot mid-song. | the candles are lit | the fire's out while they sing |
| Tie the camper's laces together | Sneak behind him, hold E. | the song starts | his laces are tied |
| Spring out of the box at him | Hide in it, pounce! | his laces are tied | he falls |

Then Swipe the camper's red beanie and Get away with the red beanie, as now.

**1. The lighter: taking it.**
- **Unlocked as now:** 5 of the camp's tasks done, then 6 s, the next time he's at his routine.
- **He walks to his folding table** and puts his lighter down on its corner (1 s, `bend`). Then he goes into his tent for the cake as now: bent in at its door 1.8 s, then out with it in both hands (`carry`).
- **The lighter:** a small red one, built in code. It twinkles while it's the raccoon's to take.
- **Getting at it:** it's on the table's top, so he has to be up there too, as for the rope's coil on its barrel (`grab_above`). F at the table hops him up onto it, from any side. The table joins the picnic table's ends and the crate as a hop-up (a named change).
- **The window:** about 11 s, from the lighter going down to the cake set down beside it (4.3 m each way at his walk, the 1.8 s in the tent, and the 1.2 s to set it down).
- **Back, he reaches for it.**
  - **Gone:** he looks for it as he looks for his hammer (`camp_person.gd` LOOK). He scratches his head under a thought of the lighter, with a "huh?". He bends over three places round the table, scratches his head again, and gives up. That's about 12 s, and it ticks the task.
  - **Lying loose within 2.5 m of where it was** (`LOOK_FIND`), he finds it, as he does the hammer.
  - **Found, or never taken,** he lights the candles at his table (2.5 s, `bend`) and calls the others. They come round his table (`GATHER_AT`), sing (`SONG_TIME`), and she blows the candles out. Then they go back to their routines. There's no laces task at his table.
  - **The next go:** 15 s later (`AGAIN_AFTER`), the next time he's at his routine, he puts the lighter down again and goes in for new candles.
- **Once he's given up,** wherever the raccoon leaves the lighter, it stays there. He doesn't look again.

**2. To the fire: the plan bent.**
- **With no lighter,** he lights the candles from the fire.
- **He carries the cake** to the log seat west of the fire (`campsite.gd` `LOGS`, the first, by his roasting place), under a thought of a flame, and sets it down there.
- **He holds a twig in the flames** (his `roast`, 2 s; the twig in his hand as the mallet is), then lights the candles with it (`bend`, 2.5 s).
- **The fire out as he gets there:** he waits by the cake till the keeper has it going again. The keeper tends it from his routine, as he does now: the pot set back up, then a log.

**3. The box: dragging it.**
- **From its place** at the camp's south-east edge (6.5 m east and 8.3 m south of the fire) to her chair is about 9 m.
- **He drags it as ever:** E held, at 1.4 m/s. Anyone who sees him at it sees him.
- **It's by her chair** once its middle is within 1.2 m of the chair's (`BOX_NEAR`). Then the camper, standing before her, is within its reach for a pounce (`SCARE_REACH`, 2 m). If it's there already, the task is ticked as it comes up.

**4. The song.**
- **Candles lit,** he picks the cake up (1.2 s) and calls them.
  - **The girl** goes to her chair and sits (`sit`).
  - **The low-poly man and the keeper** come to either side of where he'll stand, at his shoulders, facing the cake.
  - **Each comes once they're at their routine,** as they come for the cake now.
- **He stands before her,** 0.8 m in front of her chair with his back to the fire, holding the lit cake out to her (his new `present` clip).
- **With them all there, they sing** for `SONG_TIME`, 30 s. The men sway (their `dance` at 0.4, as at the pizza).
- **The song's sound** is one I'll add, as the coin and the "huh?" were. Till then they sing without one, and the party's music plays on.
- **What they see, singing.** Their eyes are on the candles.
  - **While the fire burns:** `SONG_SIGHT` (0.5) of their sight, 1.75 m, or 0.96 m while he sneaks.
  - **With the fire out:** only the candles light them, and they see `SONG_DARK` (0.15) of it, 0.53 m, or 0.29 m sneaking.
  - **So, at his heels:** the men stand about 0.7 m from them. Sneaking up in the fire's light, he's seen; in the dark, he isn't.
- **What they hear, singing:** nothing. The hiss, his footfalls and a rustle don't break the song. Seeing him, or a fright, does. Until they're all there and singing, they hear as ever.
- **The fire stays out:** the keeper, singing, doesn't tend it. Once it's out, it stays out till the song's over.

**5. The fire: shoving at the pot.**
- **As ever:** E held at the near post for 5 s, the pot over, and the fire out in 0.5 s.
- **Out of their reach:** the near post is about 3 m from them. That's outside their sight even with the fire lit, and its scrabbling (heard 2 m round) doesn't reach them.
- **Ticked** when the fire's out while they're singing, whenever it was put out.
- **Too early,** before the candles are lit: he waits by the cake at the fire while the keeper gets it going again, and they're all about the fire meanwhile.

**6. The laces: sneaking up in the dark.**
- **As before:** E held at his heels for 2.5 s (`LACE_TIME`), his mouth within 0.75 m of them. Now only while they sing at her chair.
- **Tied, he no longer moves on by himself** (`LEAVE_AFTER` goes). The song goes round again, and again, till something frightens him.

**7. The pounce: hiding, then out.**
- **Into the box** beside them (it's a hiding place, as ever), then E bursts out at them. Each within 2 m takes fright, as ever.
- **He jumps back from it.** His laces catch, and over he goes backwards (his `trip`, as now).
- **The cake** goes up out of his hands at his grab (`TRIP_GRABS`), and comes down on his face as he hits the ground (`TRIP_LANDS`), its candles out.
- **His beanie** slips off and lands behind him, as now.
- **The others:** the men's fright gives way to his fall, and they come round him, as now. The girl, frightened, cowers, as she does.
- **Anything else** that frightens him with his laces tied (seeing the raccoon, his laugh) sets him off the same way. The task is ticked at his fall, whatever set it off.
- **From there it's as now:** Swipe the camper's red beanie, then Get away with the red beanie.

**A song missed** (over with his laces untied, or broken off by a fright):
- She blows the candles out, and they go back to their routines.
- He takes the cake back to his table. 15 s later (`AGAIN_AFTER`), the next time he's at his routine, he goes into his tent for new candles, then back to the fire to light them.
- **The douse comes off the list as not done** (`camp_tasks.gd`, a new `undo`), since the fire will be lit again for the next song. The lighter and the box stay done.

**What changes from the cake as it was:**
- **The others don't come round his table** as he carries the cake out, or while he's at it, since it's a surprise for her. They come only for a song: round his table if he still has his lighter, or round her chair. They're all there for the song and the fall, as asked on 23 Nov 2026: "everyone should be there when it is happening".
- **His cake step** in his routine (`ADMIRE_TIME`) becomes the next go.
- **The laces** are tied at her chair, not at his table, and `LEAVE_AFTER` goes.
- **The developer's cake start** (F1, `--dev-start=cake`) starts the plan at once, as it did the cake.
- **As before:** the cake's look, the fall, the beanie, the chase and the end.

**New to make:**
- **Props and thoughts:** the lighter and the twig, and thoughts of the lighter and a flame (`scribbles.gd`, as the hammer's, the log's and the pizza's).
- **The camper's `present` clip:** standing, holding the cake out at his chest in both hands, swaying a little.
  - It loops, `LOOP_LINEAR`, in `chubby_boy.glb.import`'s per-animation settings.
  - It's keyed by `tools/blender/animate_chubby.py`, re-keyed alone on one thread, his other clips key for key as they were.
  - It's played only by `camp_person.gd`.
- **The song's sound,** when I add it.

**Named changes:**
- the camper's routine and his cake (the plan);
- the others' reaction to his call (the song, what they see and hear singing);
- his fall from the pounce;
- the cake's table as a hop-up;
- the finale's tasks.

No other camper's clip changes. The jump, the pot and the box work as they do.

**The tests:**
- **`tests/test_cake_finale.gd`** changes with this revision, through real input, at 30, 60 and 144 fps.
  - **What goes:** its checks of the others round his table as he carries the cake out, the laces at his table, and his moving on by himself.
  - **What comes in, the plan's:**
    - the lighter on his table as he goes in, and the task; F hops him onto the table, and E takes it;
    - he looks for it under its thought with a "huh?", and gives up: the task is done;
    - left by the table, he finds it. Kept, he lights the candles at his table, they sing round it with no laces task, and 15 s later the lighter goes down again;
    - without it, to the fire, and the box task. The candles lit from the fire, and the douse task;
    - the fire out first: he waits till the keeper has it going;
    - the box by her chair ticks its task;
    - the song: she sits, the men at his sides, him before her playing `present`, singing; the laces task;
    - in the fire's light, sneaking to his heels he's seen; with it out, he isn't;
    - singing, the hiss doesn't break the song, the keeper doesn't tend the fire, and the douse is ticked;
    - a song missed: the candles out, the douse not done, the cake back on his table, the next go 15 s later;
    - tied: he stays put, they sing on, and the pounce task;
    - the pounce: they flinch, he jumps back and falls; the cake from his hands onto his face; the beanie; the men round him.
  - **What stays:** its checks of the clips, the beanie, the chase and the end.
- **Every other test** is expected to pass unchanged. If one expects the cake's old steps, the build stops and says which test and line.

(Drafted by Claude Code on 28 Nov 2026 from my words above and my pick from its options, "Bend his plan". The plan's steps, the places, the timings, what they see and hear singing, the tasks' names and hints, and the `present` clip are Claude Code's.)

---

### Revised 28 Nov 2026: the bear bag dropped on the girl, lured under it in her own chair

"the bear bag task is sooo cluncky what even do we nned to do that ?", then "can we come with a better version". Of Claude Code's options, dropping it on someone, but not waiting for them: "We need to have some task in which we can lure someone down there by doing something, and then eventually, when we are up, we can drop it on that person". Then: "Let's forget about the hammer ... We can come up with new routines as well ... Object that is existing, we can use that and then draw them below and drop it on them." From Claude Code's options, my pick: "The girl's chair". As with the cake above, this comes after the `a7` tag.

**What was clunky:** three holds of E in a row, then a trek.
- **Down:** E held 4 s at the knot on the trunk, out in the open, or 2 s up on the limb over the bag.
- **Its thump** brought them over just as he had to stand at it.
- **Open:** E held 2 s at its drawstring, and the three treats spilled out.
- **Ticked** only once a treat lay in his stash at his tree, about 37 m off. Nothing said so: the hint was "Drop it, grab a treat."

**Now:** he drags the girl's chair under the bag, climbs up and out along the limb, and when she comes to sit, he drops the bag on her head. It bursts, the treats spill, and a treat in his mouth ticks the task.

**1. Her chair: dragging it** (`scripts/camp_chair.gd`).
- **As the keeper's box is dragged** (`camp_box.gd`): E held at its back or a side takes it in his jaws, and the move keys take him and it, at 1.4 m/s. It trails his mouth, and he plays `drag` and `drag_walk` as with the box.
- **What stops it:** anything solid in its way, tested as the box's way is. It still isn't solid itself (no collider, as now), so the campers' walkways and their sight are as they are.
- **What it can't be:** dragged while she's on it, dragged out of the camp (it stops 0.3 m inside `CAMP_ZONE`'s edge), dragged while the trip line is tied to it, or taken while the burst bag lies by it, its treats spilled round it, so that E there is for them.
- **From her place by the fire to under the bag** is about 8 m, across the open middle of the camp.
- **While he has it in his jaws,** the ground under the bag twinkles, as the trip line's places do while he has the coil. It shows from 12 m off (`UNDER_GLINT`), from across the camp.
- **Seen at it,** they react as ever.

**2. Her sitting: wherever it stands.**
- **Her sit step's place and the way she faces** are read from the chair where it stands, each time she goes to sit, not from its first place (`campsite.gd` `_chair_spot`, `_chair_yaw`). A named change to her routine.
- **Her routine is as it was:** dance (30–45 s), warm her hands (12–18 s), sit (20–30 s). So a chair moved while she's warming her hands has her in it within 18 s, and one moved as she starts dancing, within about a minute.
- **Once it's moved, it stays where it's left,** and she sits there from then on.
- **The trip line's tie place at the chair** follows it (`camp_trip.gd`).

**3. Up the tree: as now.** Walking into the trunk climbs it; W takes him up; the keys pointing out along the limb walk him out over the bag. It gives under him, and up there they can't see him.

**4. The drop.**
- **Chewing the rope over the bag** is as now: E held 2 s on the limb (`CHEW_LIMB`), with no noise.
- **On her:** she's under it while her head is within 0.4 m of the bag's line down (`BONK_REACH`).
  - It lands on her head, rolls off down her front, 0.7 m out from her (`ROLL_OUT`, in 0.3 s), away from the chair, and bursts. The three treats spill round it (`SPILL`).
  - **She takes fright,** facing the bag, and calls the others (`camp_person.gd` `call_out`, as the balloons' did till 27 Nov 2026). She's up off the chair and away, cowering, as she does. The others come to look round the bag.
  - **The thump** is heard 9 m round, as now.
- **On nobody:** it lands with its thump, as now, but shut: its drawstring holds, and no treats come out. The camper hangs it up again once he's at his routine (HANG, as now).
- **The knot at the trunk** is no longer a way down. It stays, as where the camper ties it off.

**5. The treats.**
- **E held at one** (0.3 s, as the marshmallow off its plate) takes it in his mouth: that ticks the task, as the cooler's fish does. It's no longer loot to carry off: it's to eat.
- **Eating it, as the fish:** standing still on his feet, out of any hiding spot, and unseen for 1 s, holding E eats it in 3 bites over 2.4 s. Eaten, it's gone. With the others coming to look, that's usually somewhere else.
- **Caught with one in his mouth,** he keeps it, as the fish. (Till now a treat was loot, dropped when he was caught and carried back to the bag.)
- **The camper** hangs the bag up again once he's calm, with the treats lying by it back in, as now.

**The hint:** "Drag her chair beneath it." (5 words), in place of "Drop it, grab a treat.". The task's name stays "Raid the bear bag in the tree".

**What goes** (`scripts/camp_bear_bag.gd`):
- chewing the knot at the trunk (`CHEW_KNOT`, `KNOT_NOISE`, its twinkle);
- opening the bag with E (`OPEN_TIME`, `OPEN_NOISE`);
- the stash: a treat at his tree no longer ticks it (`_stash_check`).

**What stays:** the tree, its limb, the bag and its three treats (the cookies, the chocolate and the trail mix), climbing, the thump, and the camper hanging it up again.

**With the cake revision** (drafted the same day, not yet kept): it brings the cake to her chair, so with both kept, that's wherever the chair stands.

**Named changes:**
- the girl's chair, dragged, and her sitting wherever it stands;
- her reaction to the bag landing on her (her fright and her call, reactions she has, with one new cause);
- the bag's way down, how it opens, and what ticks the task;
- the trip line's tie place at the chair following it.

No clip is new or changed.

**The tests:**
- **`scripts/bear_bag_test.gd`** changes with this revision, through real input, at 60 fps (`--bearbag-test 60 300`).
  - **What goes:** its checks of chewing the knot (before the open world, then it can, its twinkle, half chewed, chewed through, landing, the ropes going with it), opening the bag with E, and the treat in his stash ticking the task.
  - **What comes in:**
    - E at her chair takes it in his jaws, and the move keys drag it; not while she's on it; stopped by something solid; and the ground under the bag twinkles meanwhile;
    - left under the bag, she goes to sit there, facing its way, at her next sit;
    - up on the limb, the rope chewed through over her: it lands on her head, she takes fright and calls the others, the treats spill, and the thump is heard;
    - E takes a treat: the task is done. Standing still and unseen, holding E eats it, and it's gone;
    - dropped on nobody, it lands shut with no treats, and the camper hangs it up again;
    - the knot at the trunk can't be chewed.
  - **What stays:** its checks of the start, the limb, a treat taken back, and the camper hanging it up again.
- **Every other test** is expected to pass unchanged. `cones_test.gd`, `tasks_test.gd` and `sound_test.gd` tick `bearbag` themselves, and `tutorial_test.gd` only reads its id. If one expects the chair or the bag as they were, the build stops and says which test and line.
- **As built** (28 Nov 2026): `scripts/bear_bag_test.gd` has 43 checks (it had 41), passing at 30, 60 and 144 fps. Dragged by the move keys, the chair came 8.3 m across the camp to 0.03 m from under the bag; sitting in it, her head was 0.06 m off the bag's line down.
- **The other tests,** run the same day after this change, each at its count: tasks 48, camp 31, sound, tutorial 41, plan 22, bubble 87, fire 25, tent 16, pizza 21, huh 6, the mallet 21, the logs 11, the cooler 18 and the guide 11 at 60 fps; and the trip line 18, cake 23, cones 43 and box scare 20 at 30, 60 and 144 fps. The rig, the jump's pins, states and edges, the moth's, the effects', waves, title and `cost_effects` weren't run: nothing they load changed.
- **Not yet seen** at the game camera: the drag, her sitting under the bag, the bag landing on her and bursting, and her fright from the chair. That's for my eyes in play.

(Drafted by Claude Code on 28 Nov 2026 from my words above and my pick from its options, "The girl's chair". The chair's dragging, her sitting where it stands, the reach for her head, the bag bursting on her, the tick on taking a treat, and the hint are Claude Code's. Kept by me the same day: "Keep it, build it". As built, Claude Code's too: the bag rolling off down her front, away from the chair; the chair kept put while the burst bag lies by it; and a taken treat being his to eat, kept if he's caught, as the fish.)

---

### Revised 29 Nov 2026: her chair behind the speaker, toward the bear bag's tree

"put the chair she sits on near the tree", then, on a screenshot from the game, "look where i am standing put her chair where the raccoon is". As with the cake above, this comes after the `a7` tag.

**Where he stood:** worked out from the screenshot, not guessed.
- **The game's camera** (27° down, turned 14°, 15° tall, 19.2 m off, `main.gd`) was fitted to eight things in the screenshot whose places are known: the pot's rim, the speaker's foot, the feet of the string lights' middle and west poles, the party table's two front feet, and the bear bag's top and bottom.
- **The fit:** it came out at the camera's own zoom (1.0), and puts each of the eight within 0.11 m of where it is.
- **Through it,** the ground under the middle of him is 0.29 m east and 4.68 m north of the fire: behind the speaker, toward the string lights' middle pole.
- **A cross-check:** the camera leans toward the camper roasting at the fire (`main.gd` `LEAN`), and with him standing there, that lean puts the camera where the fit has it, to within 0.1 m.

**The chair** (`scripts/camp_chair.gd` `PLACE`):
- **Its middle is there now,** facing the fire, as ever. Before, it was south-west of the fire, 1.3 m west and 4.3 m south of it.
- **It's 4.1 m from under the bear bag** (it was 8.3 m), and 1.1 m from the speaker.
- **She sits there** at her sit step, facing the fire, till it's dragged somewhere else.
- **The trip line's tie place at the chair** goes with it, as it does when it's dragged.
- **The ground there:** nothing of the camp's dressing is within 2 m of it, and it's already clear of the forest's small things (the first of `campsite.gd`'s `CLEARINGS`). The old place's clearing stays, so the small things are where they were.

**What follows from it:**
- **The bear bag:** dragging the chair under the bag is about 4 m, not 8. Everything else in the bear bag revision is as it was.
- **The cake revision** (drafted 28 Nov 2026, not yet kept): its song at her chair, "his back to the fire" and the pot's post "about 3 m from them" were worked out at the chair's old place. If it's kept, they're worked out again from here when it's built.

**The tests:**
- **`scripts/bear_bag_test.gd`** changes how it measures, with its count staying at 43 and its expected values as they were: it drags the chair from its new place, round clear of the string lights' middle pole.
  - It passes at 30, 60 and 144 fps. The chair was dragged 4.1 m to 0.03 m from under the bag, and sitting in it, her head was 0.05–0.06 m off the bag's line down.
- **Found on the way:** standing right up at the chair, his snout past its edge, E at it was refused. The place he takes it by was beside his mouth, 77° round from his facing, past the 75° allowed.
  - Which way it is is now judged from his middle, not his mouth, as for the plug and the pot's post (`interactable.gd` `drag`).
  - That's a named change to how E finds the chair, and nothing else.
- **The other tests,** run after the move, each at its count at 60 fps: tasks 48, camp 31, tutorial 41, the trip line 18, cake 23, cones 43, sound, bubble 87, box scare 20, pizza 21, huh 6, plan 22 and fire 25. They ran before the fix above, which touches only E at the chair, and none of them takes it.
- **Not yet seen** at the game camera: her sitting there. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words and screenshot above. The camera fit, and the spot from it, are Claude Code's.)

---

### Revised 29 Nov 2026: her chair is solid to him, and a tug at it with her on it alerts her

"when she sits on the chair we are goin through the object", then "it should alert her if tried to move". As with the cake above, this comes after the `a7` tag.

**What was wrong:** the chair had no collider, so he walked straight through it, with her sitting in it or not.

**Solid to him** (`scripts/camp_chair.gd` `SOLID`; `scripts/player.gd` `PROP_LAYER`):
- **A box round the chair,** 0.52 m across, 0.5 m deep (its back leaning out behind it), and as high as its back's top, 0.85 m. That's more than his jump, so he can't jump onto it.
- **On a layer of its own,** which only he runs into (`PROP_LAYER`, layer 12), as the stream's water is on a layer of its own. So it's as it was for everything else:
  - she still sits in it, and the people walk through it as before;
  - their sight sees past it;
  - their walkways (baked on layer 1) are as they were.
- **Dragging it,** it doesn't stop him (a collision exception while it's in his jaws), and it's solid to him again once he lets go.
- **The bear bag:** dropping off the limb over it, he still lands on the ground beside it, not on it.

**A tug with her on it** (`camp_chair.gd` `_take`):
- **E at it while she's sitting in it** alerts her, as being seen does (`camp_person.gd` `alert`). She takes fright, and the others catch it, as ever. The chair stays put, and he doesn't take it in his jaws.
- **So the E shows there** with her on it, where before it didn't: it's his to try, and to regret.
- **Without her on it,** E takes it as before.

**Named changes:** his collision (the chair's layer, `PROP_LAYER`), and the girl's reaction to a tug at her chair (her fright, a reaction she has, with one new cause).

**The tests:**
- **`scripts/bear_bag_test.gd`** changes with this revision, from 43 checks to 44, through real input:
  - "with her on it, it can't be taken" becomes "with her on it, walking into it from its side, he's stopped at it";
  - new: "with her sitting on it, E at it alerts her, and it stays put", after the camper's hung the bag up again.
  - It passes at 30, 60 and 144 fps. Walked into from its side, he's stopped 0.55 m from its middle.
- **The other tests,** run after this change, each at its count at 60 fps: tasks 48, camp 31, tutorial 41, the trip line 18, cake 23, cones 43, sound, bubble 87, box scare 20, pizza 21, the mallet 21, the logs 11, the cooler 18, the guide 11, pins 26, states 89, edges 238, fire 25, tent 16, huh 6 and plan 22.
- **Not yet seen** at the game camera: walking into her chair, and her fright at a tug. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words above. The box's size, its layer, and the E showing with her on it are Claude Code's.)

---

### Revised 29 Nov 2026: the camp's loose things solid to him, the small ones his to pick up

"also many objects there are like that make all solid and interactable for the small ones to pick them". As with the cake above, this comes after the `a7` tag.

**What he walked through:**
- the string lights' three poles;
- the pot stand's two posts;
- the camping pack's lanterns, kettle, mugs, tin can, stove, loaf, apple, split logs, wooden bucket and rolled sleeping bags.

**Solid to him,** on `player.gd` `PROP_LAYER`, which only he runs into, as the girl's chair is:
- **The poles:** each a post 0.05 m round, the pole's height (`campsite.gd`).
- **The pot stand's posts:** each while it's up (the keeper puts them up one at a time after the tutorial). The near one isn't while he shoves at it, since he's brought right to it (`camp_fire.gd`).
- **The pack's bigger loose things:** the split logs, the wooden bucket and the rolled sleeping bags, each with a box round it (`camp_dressing.gd` `SOLID_TO_HIM`).
- **The people pass through them,** as before. Their sight sees past them, and their walkways (baked on layer 1) are as they were.

**His to pick up** (`camp_dressing.gd` `PICK`, with the pack on disk):
- **The small things:** the seven lanterns, the loaf, the apple, the stove, the two mugs, the tin can and the kettle, 13 in all.
- **Loose:** each is a light body (0.25 kg, `PICK_MASS`) in a box round it, no smaller than 0.14 m across (`PICK_LEAST`). A mug's tinier box jittered on the ground and never settled.
- **Walking into one,** he can't go through it. A light one he shoves; a lantern hardly moves.
- **E picks one up** in his jaws, as any loot, and E again drops it. A lantern's light goes with it.
- **Up on a table or a crate** (the loaf, the apple and two lanterns), it's his only once he's up there too, as the rope's coil on its barrel is (`grab_above`).
- **Nobody's loot:** no task and no twinkle. Caught with one, he drops it, and nobody carries it back.
- **The people pass through them too** (collision exceptions, since the loose things rest on layer 1, where the people are).
- **The kettle and the mug by the fire** sit on the log seat there now, 0.34 m up. They'd stood inside it, which showed once they were loose: the log kept pushing them out.

**What stays walk-through:**
- the plants: the ferns, flowers, grass and mushrooms;
- the axe, which lies on its solid stump;
- the hammock's net, between its solid posts.

**Without the pack,** only the poles and the posts change.

**Named changes:**
- his collision: `PROP_LAYER` on the poles, the posts and the pack's loose things;
- the pack's small things, his to pick up;
- the kettle and the mug moved onto the log seat.

**The tests:**
- **`tests/test_solid_props.gd`** (new), 10 checks through real input:
  - the poles are on `PROP_LAYER`, which no camper runs into;
  - walking at the middle pole, and at the pot stand's near post from outside the pit, he's stopped (0.34 m and 0.32 m from each);
  - with the pack: 13 loose things, his to pick up, on `PROP_LAYER`;
  - left alone for 2 s, they rest where they're put;
  - walking into a lantern, he doesn't go through it (his middle no nearer than 0.26 m);
  - E picks it up, and E again drops it on the ground;
  - the apple on the picnic table isn't his from the ground;
  - the wooden bucket stops him (0.49 m from its middle);
  - without the pack, its checks are skipped, and nothing loose is placed.
  - It passes at 30, 60 and 144 fps with the pack on disk, and at 60 fps without it (4 checks, the pack's skipped).
- **The other tests,** run after this change with the pack on disk, each at its count at 60 fps: the bear bag 44, tasks 48, camp 31, tutorial 41, the trip line 18, cake 23, cones 43, sound, bubble 87, box scare 20, pizza 21, the mallet 21, the logs 11, the cooler 18, the guide 11, pins 26, states 89, edges 238, fire 25, tent 16, huh 6, plan 22, smoke 20 and leaf burst 37.
- **With the pack moved aside,** as a fresh clone has it: camp 31, tasks 48, the bear bag 44 and the trip line 18, at 60 fps.
- **Not run:** `cost_effects`, which fails as at the baseline (the fire out); the 13 loose things are asleep at rest, and headless draws nothing.
- **Not yet seen** at the game camera: bumping into them, a lantern carried with its light, and the kettle and the mug on the log seat. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words above. Which things are solid, which small things are his to pick up, the sizes, and the kettle and the mug moved onto the log seat are Claude Code's. Leaving the plants walk-through is mine, asked the same day: "Keep them walk-through".)

---

### Revised 29 Nov 2026: after him while they can see him; angry, not puzzled, when he gets away

"when caught and chasing if not out of sight the shoing shoulnt stop they just stop currently even if we are not out of sight or maybe we need some work way around if shoed out a range from the camp it should be anger rather than huh". As with the cake above, this comes after the `a7` tag.

**What was wrong** (`scripts/camp_person.gd`):
- **After a shoo,** a man went after him again only if someone had seen him in the last 0.5 s, and only if he was inside the camp itself (`CAMP_ZONE`, 12.5 m from its middle). A shoo's leap often lands him just past that edge, in plain view. Then they were puzzled ("?", "huh?") and went back.
- **Chasing him,** they stopped 3 m past the camp's edge and shooed after him, then were puzzled too, though they'd watched him go.

**Now:**
- **The chase's range** is the camp and 3 m past its edge (`CHASE_OUT`), where the chase already stopped.
- **After a shoo,** with him seen within the last 2.5 s (`LOSE`, how long they already kept chasing him out of sight) and last seen within the range, they're after him again.
- **Where he was last seen, not where he is:** slipped out of the range unseen, they keep on to where they last saw him, and lose him there (puzzled). Only seeing him out past it makes them angry.
- **Seen getting away past the range** (from a chase, a shoo or standing guard), they're angry (`ANGRY`):
  - where they stopped, they stamp and shoo after him (`shoo`, again and again), facing where he went, for 2.4 s (`ANGRY_TIME`);
  - a small red anger mark throbs over them (`camp_input.gd` `ANGRY_MARK`; the one over him when he's frustrated, `scribbles.gd` "scribble"). It's drawn at a little over half the "!"'s size (0.9 of `MARK`, the "!"'s 1.6), after play: "the anger mark should be smaller";
  - no "?", and no "huh?";
  - then they go back to their routines;
  - back within the range and in sight meanwhile, they're after him again.
- **Lost from sight** (hidden, or out of sight for 2.5 s), they're puzzled, as before: "?" and "huh?".
- **What doesn't change:** the girl (she cowers and calms as before), the cake's chase (`PURSUE`, they never give up), their shooing up a tree (they give up, as before), and the tutorial's lost moment (`lose_him`).

**Where he was last seen** (`scripts/vision_cone.gd` `seen_at`): each camper's eyes now keep where they saw him on the tick they did, and that's what's recorded as where he was last seen (`campsite.gd` `saw`). Before, it was where he was by the time it was read. That's the same in play, where he moves a few centimetres a tick. In a test that puts him somewhere else mid-tick, it recorded a sighting where nobody saw him: 33 m off, it made them angry.

**Named changes:** the men's reaction at a chase's end (a new state, `ANGRY`, from the `shoo` clip they have), and the anger mark over them.

**The tests:**
- **`tests/test_chase_anger.gd`** (new), 6 checks:
  - caught after lingering in plain sight, he's shooed, and with him still in sight in the camp, the camper's after him again;
  - shooed to just past the camp's edge (1.5 m out), in sight, he's after him again, not puzzled;
  - seen out past the range, the camper stops and is angry;
  - angry, he's shooing, with no "?";
  - then he's back to his routine, never puzzled, and with no "huh?" from him;
  - lost from sight in the camp (in the bush), he's puzzled as before, with a "huh?".
  - It passes at 30, 60 and 144 fps.
  - **With the old rule put back for one run** (after a shoo, after him again only if seen in the last 0.5 s and inside the camp itself; chasing, a shoo 3 m past its edge), at 60 fps, 3 of the 6 fail: the second (shooed, then puzzled), the third (shooing, not angry) and the fifth (puzzled). The fourth passes either way, since the old stop past the range played the `shoo` clip too, with no "?" yet.
- **`scripts/cones_test.gd` and `tests/cone_shader_test.gd`** change how they measure, with their counts and expected values as they were. Each sent him "away, out of the camp and out of everyone's sight" to (20, 6.5), 24 m from the camp's middle, which a man at the camp's west edge can still see with his alarmed sight (14 m). They send him to a trail point 33 m out instead (11.2, 6.9).
- **`tests/cone_shader_test.gd`** also changes how it stages its last spotting, a camper at work at `time_scale` 2.0, with its count (93) and expected values as they were.
  - **Before,** it picked the spot as soon as the cones were back. At 30 fps the fire keeper was still walking back to his routine then, and he isn't one of the three it checks the spot against. He walked into seeing it and spotted him again, unstaged, so "spot 5: re-spotted during its red more than a frame later" failed.
  - **Now** it waits, up to 30 s, until every other camper, the keeper too, is at their activity, and picks a spot none of them sees. If that never comes, it's reported NOT STAGED and fails, as its other cases do.
  - It passes 93 of 93 at 30, 60 and 144 fps.
- **The other tests,** run after this change, each at its count: cones 43 at 30, 60 and 144 fps; and at 60 fps camp 31, tasks 48, tutorial 41, sound, bubble 87, huh 6, box scare 20, pizza 21, cake 23, the trip line 18, the mallet 21, the logs 11, the cooler 18, the bear bag 44, fire 25, tent 16, plan 22, solid props 10, the guide 11, pins 26 and states 89.
- **Not yet seen** at the game camera: the anger, and its mark's size. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words above. The range kept where the chase stopped, the 2.5 s, going by where he was last seen, the anger's length and its mark are Claude Code's. The mark's size after play is mine: "the anger mark should be smaller".)

---

### Revised 29 Nov 2026: either tent comes down for the task

"for tent task it should be any of the two tents u have built". As with the cake above, this comes after the `a7` tag.

**What it was:** only the camper's tent (`campsite.gd` `CAMPER_TENT`) had the four corner pegs he pulls (`scripts/camp_tent.gd`). The green tent (`OTHER_TENT`, south-east of the fire) was only a prop.

**Now:**
- **The green tent has its own four corner pegs** (`campsite.gd` `other_tent_pegs`), the same in every way as the camper's tent's:
  - each twinkles near him, and E held 1 s pulls it out, a little noisily;
  - each out lets the tent sag, and the fourth out brings it down, with everyone alerted;
  - seen with pegs out, or with it down, the camper pitches it again once he's calm, with his mallet (and not without it, as for his own tent).
- **The first of the two tents to fall ticks the task.**
- **Its name** is "Bring one of the tents down" (6 words), in place of "Bring the camper's tent down". It still has no hint, at my word since 8 Nov 2026.

**Named changes:** the green tent's pegs and its fall, the camper pitching it again, and the task's name.

**The tests:**
- **`scripts/tent_test.gd`** changes with this revision, from 16 checks to 21, through real input. Before the camper's tent, as before:
  - the task names either tent;
  - the green tent has four pegs in, and stands;
  - its four pegs pulled, it falls flat, every one of them is alerted, and the task's done;
  - the camper's tent still stands, all its pegs in;
  - calm again, the camper pitches the green tent again, and it stands.
  - The camper's tent's 16 checks follow, as they were. Its "the task's done" is already true by then.
  - It passes at 30, 60 and 144 fps (`--tent-test`, with 300 s).
- **The other tests that read the task list or the camper's pitching,** run after this change, each at its count at 60 fps: tasks 48, camp 31, tutorial 41, plan 22, cones 43, sound, the mallet 21, cake 23, bubble 87 and the solid props 10.
- **Not yet seen** at the game camera: the green tent's pegs, its fall, and the camper pitching it again. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words above. The task's new name is Claude Code's.)

---

### Revised 29 Nov 2026: a fallen tent pitched again puts the task back on the list, quietly

"if the hammer is not thrown the fat guy builts the fallen tent again make it such and also the task becomes available again in the todo list no need for a notification for the same". As with the cake above, this comes after the `a7` tag.

**What was there already:** seen with a tent's pegs out or with it down, the camper, once he's calm, pitches it again with his mallet (`camp_person.gd` `pitch`). With the mallet in the stream he can't (`can_hammer`, since 27 Nov 2026), so the tent stays down. That's as it was, for both tents.

**Now** (`scripts/camp_tent.gd` `peg_back`; `scripts/camp_tasks.gd` `undo`; `scripts/plan_note.gd`):
- **When a fallen tent stands again,** with no tent down, the task "Bring one of the tents down" is back on the list, not done.
- **Quietly:** it isn't ticked or written out. There's no coin and no scrap at the bottom. On the page it just shows not crossed off, and any scrap of it still at the bottom goes.
- **Brought down again,** it's ticked as ever, with its coin and its scrap.
- **A peg or two hammered back in,** with the tent never down, changes nothing on the list.
- **The mallet in the stream:** the tent stays down, and the task stays done.
- **The cake's unlock** (5 of the camp's tasks done, `camp_finale.gd`) counts what's done when it looks. A tent task undone before then is one fewer; once the cake's out, it stays out.

**Named changes:** the task list's undo (`undo`, `reopened`), and the tent task coming back.

**The tests:**
- **`scripts/tent_test.gd`** changes with this revision, from 21 checks to 23:
  - new: after the camper pitches the green tent again, the task's back on the list, not done, with no tick and no scrap;
  - new: the same after he pitches his own tent again;
  - its "the task's done" for the camper's tent now ticks it again, rather than finding it already done.
  - It passes at 30, 60 and 144 fps (`--tent-test`, with 300 s).
- **The other tests that read the task list,** run after this change, each at its count at 60 fps: plan 22, tasks 48, cones 43, sound, tutorial 41, camp 31, the mallet 21, cake 23 and bubble 87.
- **Not yet seen** in play: the task coming back on the page after the camper's pitched a tent again. That's for my eyes.

(Drafted by Claude Code on 29 Nov 2026 from my words above. Coming back only when no tent is down, and doing it again ticking as ever, are Claude Code's reading.)

---

### Revised 29 Nov 2026: the one scared out of the box falls over, and the box is taken away into a tent

"update the scare from box task tht when the scare happens tht one person who is scared needs to fall and then he should pick the box up and get it away somewhere else out of access". As with the cake above, this comes after the `a7` tag.

**What it was:** E bursting him out of the keeper's box frightened everyone within 2 m, as on seeing him, and ticked the task. The box stayed where it was, his to hide in and drag about again.

**The fall** (`scripts/camp_box.gd` `_burst`; `scripts/camp_person.gd` `fall_from_fright`):
- **Who falls:** the one who came to look at the rustle, or the nearest within 2 m if nobody did. The others within 2 m take fright, as before, and the rest catch it, as ever.
- **The camper** goes over backwards in his `trip` (the cake's), facing the box, so he lands away from it.
- **The others** have no fall backwards. They whirl round to run (0.3 s, in their `scared` flinch) and go flat on their faces away from the box (`stumble`, the trip line's).
- **They lie there** 1 s (`STUMBLE_LIE`), then get up (`get_up`, or `stumble_up`).
- **The girl,** once she's up, flees and cowers, as she does.

**The box is theirs from the fall** (`claimed`):
- it's no longer a hiding place, and E doesn't take it in his jaws;
- lying on the ground, it's solid to him alone (`keeper_box.gd` `solid_to_him`, on `player.gd` `PROP_LAYER`), so walking into it he's stopped at it, not dived in.

**Taken away** (`camp_person.gd` STOW):
- **Who takes it:** the man who fell, as soon as he's up. If it was the girl, the nearest man at his routine comes for it once nobody's taken fright for 4 s (`CALM_FIRST`).
- **Lifting it:** he stands 0.55 m from its middle on one of its long sides (the other side if that one's blocked).
  - The low-poly man and the fire keeper lift it in their `lift`, the log's. It's in their hands 0.68 s in, and comes up into their hold by 1.68 s.
  - The camper bends for it (`bend`, 1.6 s), and it's in his hands.
- **Carrying it** in both hands (`carry`), its bottom on their palms, to the door of the nearest tent that's standing (the green one, or the camper's).
  - The low-poly man and the keeper hold it out 0.12 m past their palms, so it's just clear of their bellies; it's about 1 m up.
  - The camper holds it centred on his hands, where he holds the cake, about 1.25 m up.
  - It's placed from their hands on the process tick, in their skeleton's space, as the keeper's log is.
- **Putting it away:** at the door, 1.5 m out from the tent's middle, he bends in (1.8 s). It goes into the tent 0.6 s into that, out of sight and out of his reach for good. Then he goes back to his routine.
- **While he takes it away** he minds nothing else: his eyes are on the box, so he doesn't see the raccoon.
- **Interrupted** (frightened, or over the trip line): he puts it down 0.55 m in front of him, still theirs, and a man comes back for it once the camp's calm.
- **The task** stays done.

**What doesn't change:** the rustle and who comes to look, dragging and hiding in the box before the scare, the frights of the others near, the task and its hint.

**Named changes:**
- the campers' reaction to the scare (the fall);
- a new errand of theirs (STOW: lifting, carrying and putting the box away);
- the box out of his reach (no hiding or dragging, solid to him);
- `camp_box.gd` placing the box in their hands.

No clip is new or changed: `trip`, `get_up`, `stumble`, `stumble_up`, `lift`, `carry` and `bend` are theirs already.

**The tests:**
- **`tests/test_box_scare.gd`** changes with this revision, from 20 checks to 30, through real input. It now runs with a 300 s timeout.
  - "E bursts him out at them: they take fright" becomes "the one who came to look falls over". Here that's the girl.
  - new: she whirls round and goes flat on her face (`stumble`), away from the box;
  - new: the box is theirs: walking into it, he's stopped at it, and E at it doesn't take it;
  - new: she gets up (`stumble_up`) and flees, leaving the box;
  - new: once the camp's calm, a man at his routine comes and lifts it into his hands;
  - new: frightened with it in his hands, he puts it down in front of him, and it's still theirs;
  - new: once it's calm again, a man comes back for it and carries it to a tent in both hands, riding in them all the way;
  - new: at the tent's door he bends in, it's gone in there for good, he's back at his routine, and the task's still done;
  - new: a fresh box by the camper, rustled: he comes to look, and E fells him;
  - new: he goes over backwards (`trip`), facing the box;
  - new: he gets up and takes it away himself into a tent.
  - It passes at 30, 60 and 144 fps (with 300 s), the same at each rate: the girl falls; the fire keeper comes for the box and puts it down when frightened; the low-poly man comes back for it, carries it with its bottom 0.97–1.02 m up, and puts it in the tent; then the camper falls over backwards and puts the fresh box away himself.
- **The other tests,** run after this change, each at its count at 60 fps: tasks 48, camp 31, cones 43, tutorial 41, the trip line 18, cake 23, the bear bag 44, huh 6, chase anger 6, solid props 10, the logs 11, the mallet 21, pizza 21, bubble 87, sound, plan 22, fire 25, tent 23 and the cone shader 93.
- **Not yet seen** at the game camera: the falls, the lift, the box in their hands, and the tent. That's for my eyes in play.

(Drafted by Claude Code on 29 Nov 2026 from my words above. Who falls, which way and in which clips; the box solid to him; the tent as where it goes; the lift, the hold and their numbers; a man coming for it if the girl fell; and his minding nothing else while he takes it away are Claude Code's.)

---

### Revised 30 Nov 2026: the speaker on a stump, shoved off it; no plug

"move the music speakers location everything is cluter in the same area of the camp for the tasks also the mechinc for the unpluging the wire needs update think of something else for stoping the music rather than unpluging it". Shown a map of the camp's tasks with three open spots for the speaker, and four ways to stop the music, then: "u know what let the postion be". The way to stop it wasn't picked; this is the one Claude Code recommended, "Knock it off its stump". As with the cake above, this comes after the `a7` tag.

**Where it stands:** where it was (`campsite.gd` `SPEAKER`), north of the fire between the party's table and the dancers, facing the fire.

**The stump** (`campsite.gd` `_build_stump`, `SPEAKER_STUMP`):
- A tree stump under the speaker: 0.28 m high, 0.2 m round at its sawn top and a little wider at its foot, with bark round its sides and a pale ring on top. Built in code, like the camp's other props.
- **The speaker stands on it,** its foot 0.28 m up.
- **Solid:** it's built before the walkways are baked, so the people go round it, and he's stopped at it (0.49 m from its middle, walking at it).

**What goes** (`scripts/camp_puzzles.gd`):
- the plug in the speaker's side, its tug and its jerks;
- the cord, the power strip under the table, and dragging the plug off;
- the low-poly man finding the plug and putting it back in.

**Shoving it off** (`camp_puzzles.gd` `_build_shove`, `_knock_off`):
- **E held at it,** from up to 0.95 m and 120° round, as at the pot's post: he's brought to its foot and shoves at it up on his hind legs, in his `push` clip, for 2 s (`SHOVE_TIME`). It's heard 1.5 m round (`SHOVE_NOISE`).
- **He's let through the stump and the speaker while he shoves,** as through the pot's post: up on his hind legs, his paws are at its foot, where his body can't otherwise get. That lasts till he's stepped clear of the stump, 0.52 m from its middle (`CLEAR_OF`).
- **It rocks on the stump** as he shoves: its near edge lifts just after each of his shoves, two a second, up to 6° as the hold fills (`ROCK`).
- **Let go early,** it drops back down onto the stump, and the music plays on.
- **Held to the end,** it topples off the far side, away from him. It goes over the far edge of its foot, falling faster as it goes, and lands on the face toward the way he shoved it, 0.03 m clear of the stump (`TOPPLE`, 0.45 s), with a little bounce (`BOUNCE`).
- **As it lands, the music stops.** That ticks the task. The dancers stop dead, and everyone wonders where the music went, as before (`FREEZE`, `SILENCE_HEARD`).
- **Lying there,** it isn't his to shove.
- **It's moved on the physics tick** and drawn between ticks, and nothing else moves it (`camp_puzzles.gd`, its one authority).

**Setting it back up** (`camp_person.gd` FIX, `fix`):
- **The low-poly man** goes to it 2.5 s after the music stops (`FIX_AFTER`, as before).
- He stands beside it as it lies, 0.55 m out to one side (`FIX_STAND`), and bends to it (`bend`, 1.6 s).
- **It swings back up** onto the stump over 0.7 s (`RIGHT_TIME`), to exactly where it stood. Then the music comes on again, from where it stopped, and he goes back to his routine.
- **Seeing him meanwhile** is a fright, as at his routine.

**The hint:** "Shove it off its stump." (5 words), in place of "Pull the plug, get away.". The task's name stays "Shut off the party's music".

**The trip line:** its tie place at the speaker is round the stump now (`camp_trip.gd`, the stump's radius), not round the speaker.

**Named changes:**
- the music task's way (the shove, the fall, the stump);
- his movement while E is held at the speaker (brought to it, let through the stump);
- the low-poly man's fixing (setting it back up, not the plug);
- the plug, the cord and the strip coming out;
- the trip line's tie place there.

No clip is new or changed: `push` and `bend` are theirs already.

**The tests:**
- **`tests/test_speaker_stump.gd`** (new), 12 checks through real input:
  - the hint, and no plug or cord left;
  - the speaker on its stump, and the stump solid;
  - E held at it, he's brought to its foot and shoves (`push`), and it rocks on the stump and stays on it;
  - let go early, it sits back down, and the music plays on;
  - held 2 s, it topples off, the music playing as it falls and stopping as it lands;
  - it lies on the ground off the stump, on the far side from him;
  - lying there, it isn't his to shove;
  - the low-poly man comes and bends to it beside it; it swings back up over 0.7 s to where it stood, and the music's on, the task still done;
  - he's back at his routine.
  - Without his being let through the stump, the shove check fails: 0 of 72 ticks shoving, the stump holding him off its foot.
- **`scripts/tasks_test.gd`** changes with this revision, its count staying at 48:
  - "the plug comes out in his mouth" becomes "he shoves the speaker off its stump, and it falls";
  - "he drops the plug away from the socket" becomes "it lies on the ground, off its stump";
  - "the low-poly man goes to put it back" becomes "… to set it back up";
  - "he plugs it back in and the music's on" becomes "he sets it back on its stump and the music's on".
  - Its other music checks (the music stops, the speaker's quiet, the task's done, the dancers stop dead, they don't see him get away, they wonder, the task stays done) are as they were.
- **`scripts/tutorial_test.gd`** changes how it measures, with its count and expected values as they were: its "no E" check reads the shove's spot, in place of the plug's.
- **`tests/test_speaker_stump.gd`** passes at 30, 60 and 144 fps.
- **The other tests,** run after this change, each at its count: tasks 48, tutorial 41, sound, cones 43, camp 31, the trip line 18, the guide 11, box scare 30, the bear bag 44, cake 23, pizza 21, bubble 87, plan 22, chase anger 6, solid props 10, huh 6, fire 25, the logs 11, the mallet 21, tent 23 and the cone shader 93, at 60 fps; and waves 15 and title in real time.
- **Not yet seen** at the game camera: the stump, the shove, the fall, and the man setting it back up. That's for my eyes in play.

(Drafted by Claude Code on 30 Nov 2026 from my words above. The way to stop the music is Claude Code's recommendation, since I left it unpicked. The stump, the shove's timings, the rock, the fall and the setting up are Claude Code's. Kept by me the same day: "Keep the stump".)

**Then** (30 Nov 2026): "make the animation for it better".
- **What was weak:**
  - its rocking was a smooth sway;
  - let go early, it eased down;
  - it tipped off slowly from rest, so he was back on all fours before it seemed to go;
  - it landed with one small bounce;
  - the low-poly man bent with his hands on his knees while it swung back up onto the stump by itself.
- **Rocking** (`camp_puzzles.gd` `_rock`): each of his shoves kicks its near edge up, up to 6° as the hold fills. Then it drops back onto the stump under its own weight and clacks there, bouncing a little (`ROCK_FALL`, `ROCK_BOUNCE`). Let go early, it drops back the same way.
- **The topple** (`_topple`, 0.62 s to the ground):
  - it goes over with what his last shove gave it (`TOPPLE_PUSH`), then falls faster and faster (`TOPPLE_EASE`);
  - the edge of its foot slips off the stump's rim 0.32 s in (`SLIP_AT`) and drops to the ground as it falls;
  - it lands flat on its side, and the music stops as it does.
- **The landing:**
  - it bounces up off the ground three times, 9°, 3° and 1° (`BOUNCES`);
  - it slides on 5 cm the way it fell and twists up to 5° (`SLIDE`, `TWIST`);
  - a puff of 12 tan clods of dirt flies up at its foot, falls back and lies a moment (`DIRT`, flown as the cooler's ice is).
- **Its light** (the speaker's blue LED) goes out while the music's off.
- **The low-poly man sets it back up by hand** (`camp_person.gd` `_fix`):
  - he stands beside it as it lies, 0.68 m from its middle (`LIFT_OFF`);
  - he lifts it in his `lift` (the keeper's log's). It's in his hands at the clip's grip, 0.68 s in, and up in them as he stands, by 1.68 s;
  - he carries it in both hands to the stump (`carry`), upright, held by its sides at its middle in front of his chest, his head clear over it (`HOLD_UP`, `HOLD_OUT`). Held by its foot, as the log is, it hid his face at the game camera;
  - at the stump he plays his `lift` back, from its end. It goes from his hands onto the stump over the same part of the clip and leaves them at its grip, exactly where it stood;
  - then the music and its light come on, and he stands up and goes back to his routine.
  - Frightened with it in his hands, he puts it down lying in front of him, and comes back for it.
- **It's placed in his hands** from his palms on the process tick, in his skeleton's space, as the keeper's log and box are. It isn't solid while he has it.
- **No clip is new or changed:** `lift` is played backwards for setting it down (`play_backwards`, by `camp_person.gd`, the man's clips' one authority).
- **Seen** at the game camera at night, zoomed in, at 30 fps, shoved from either side (a scratch capture, not kept):
  - his last shove and the tip;
  - the slip off the rim;
  - the landing, its bounce and the dirt;
  - the man squatting to it, coming up with it in front of him, walking it to the stump and bending to set it down there.
- **The tests:**
  - **`tests/test_speaker_stump.gd`** changes with this, from 12 checks to 13. "the low-poly man comes, stands beside it and bends to it" and "it swings back up over 0.7 s" become three checks:
    - he lifts it (`lift`), and it's in his hands;
    - he carries it to the stump upright in both hands (`carry`), by its sides in front of his chest, its foot about 0.7 m up;
    - he sets it down on the stump, playing his `lift` back, where it stood, the music and its light on again.
  - Its fall check also asks that its light is out and dirt flew. How it measures: what a lambda sees is kept in a dictionary, since a lambda keeps its own copy of a local.
  - It passes at 30, 60 and 144 fps.
  - **The other tests,** run after this, each at its count: tasks 48, tutorial 41, sound, cones 43, camp 31, the trip line 18, box scare 30, the bear bag 44, cake 23, pizza 21, bubble 87, plan 22, chase anger 6, solid props 10, huh 6, fire 25, the logs 11, the mallet 21, tent 23 and the guide 11, at 60 fps; and waves 15 and title in real time.
- **Not yet seen** in play: how it feels with the keys. That's for my eyes.

---

### Revised 30 Nov 2026: funny names on the TO DO list; the cake's three off it

"clean up the todo list what do we ahve curreently ?", then, with the list pasted back: "make the names of tasks funny", "remove no need to specifically mention 13,12, 11". Shown the names first ("give me the tasks before changing"), then: "Use these names". As with the cake above, this comes after the `a7` tag.

**The names** (`scripts/camp_tasks.gd`), still 4 to 7 words; every hint as it was:

| Was | Now |
|---|---|
| Follow the music through the woods | Sniff out the racket next door |
| Steal the marshmallows from the backpack | Free the marshmallows from backpack jail |
| Shut off the party's music | Cancel the party's terrible playlist |
| Raid the cooler on the picnic table | Go ice fishing in the cooler |
| Bring one of the tents down | Turn a tent into a pancake |
| Raid the bear bag in the tree | Make the bear bag rain snacks |
| Trip a camper with the crate's rope | Introduce a camper to the ground |
| Eat the pizza off the party table | Snatch a slice, act natural |
| Give a camper a nasty scare | Scare a camper off their feet |
| Lose the camper's hammer in the stream | Send the hammer for a swim |

- **The ids are as they were,** so everything that ticks a task or reads it ticks and reads the same.
- **Seen** on the TO DO page at 1280 by 720, with three crossed off (`--plan-test`'s shots, a scratch capture, not kept): all ten sit on their lines, and the longest, "Free the marshmallows from backpack jail", ends clear of the boxes.

**The cake's three come off the list** (`scripts/camp_finale.gd`): Tie the camper's laces together, Swipe the camper's red beanie and Get away with the red beanie.
- **They're no longer put on the list** (`add_finale`) or ticked. So none of them shows on the page or as the key task at the bottom of the screen, and there's no coin or scrap for them.
- **The cake plays as before:**
  - the E at his heels for the laces;
  - the fall, and the loose beanie twinkling;
  - E taking it, "RUN!" and the moth leading the way;
  - the end at the forest's north-east edge.
- **`all_done()`** never counted them, so it's as it was.
- **Kept, unused:** their names and hints (`LACES_TASK`, `BEANIE_TASK`, `GETAWAY_TASK`) and `camp_tasks.gd` `add_finale`.

**The tests:**
- **The names' expected values change with this revision,** each count staying as it was:
  - `scripts/tent_test.gd`: "The task names either tent" becomes "The task names a tent, any tent", expecting "Turn a tent into a pancake";
  - `tests/test_box_scare.gd`: its task check expects "Scare a camper off their feet";
  - `tests/test_pizza_task.gd`: its task check expects "Snatch a slice, act natural".
- **`tests/test_cake_finale.gd`** changes with this revision, its count staying at 23:
  - "Tie the camper's laces together is the key task" becomes "the laces aren't on the TO DO list, and there's no key task at the bottom of the screen";
  - "Swipe his red beanie is the key task" becomes "nothing on the TO DO list for it";
  - "Get away with it is the key task" becomes "nothing on the TO DO list";
  - the laces tied, and the end reached, are checked without their tasks' ticks.
- **The tests,** run after this change, each at its count: cake 23 at 30, 60 and 144 fps; and at 60 fps tent 23, box scare 30, pizza 21, plan 22, tutorial 41, tasks 48, cones 43, sound, camp 31, bubble 87, the trip line 18, the mallet 21, the speaker's stump 13, the bear bag 44 and the guide 11; and title in real time.
- **Not yet seen** in play: the page as the tasks get done. That's for my eyes.

(Drafted by Claude Code on 30 Nov 2026 from my words above. The names are Claude Code's, kept at my word, "Use these names".)

---

### Revised 30 Nov 2026: no grass or flowers on the trail and the paths

"remove grass from the road", then "Noo need to put any grass there just remove flower and grass on the rad". As with the cake above, this comes after the `a7` tag.

**What was there:**
- **The forest's grass tufts** (`scripts/forest.gd`) kept off the path and its forks only by a coarse mask, with cells 0.5 m across, so some stood on their edges. Nothing at all kept them off the trail to the camp.
- **Measured in a window** (headless keeps no instance positions): 23 tufts had their middles on a way, or within 0.3 m of its trodden edge, where their blades lie over it.
- **The camping pack's plants:** Flowers 0.83 m in from the trail's edge at the camp's way in, and a Grass_Tuft on its edge (`scripts/camp_dressing.gd`).

**Now:**
- **No tuft** has its middle within 0.3 m of the trail's edge or of the path's and its forks' (`forest.gd` `WAY_CLEAR`, `_on_a_way`). The edge is measured on the way's own line, where its widest wobble reaches. The 0.3 m is how far a tuft's blades reach, about 0.2 m, and a little more.
- **The pack's Flowers and Grass_Tuft on the trail come out.** The dressing is now 69 props, from the same 26 of the pack's models.
- **Nothing goes in their place,** at my word.
- **The rest of the forest is as it was.** A tuft is still picked where it would have been, then left out, as in the camp's clearings, so everything after it draws the same random numbers. Measured, every other kind (trees, bushes, rocks, stumps, mushrooms, leaves, reeds) has the same count as before, and only the tufts went, from 821 to 798.
- **What stays:** the rocks and the stump by the trail, the fallen leaves, and the plants beside the ways.

**Seen** at the game camera at night, before and after, at six spots on the trail and the paths (a scratch capture, not kept). The tufts on the trail and at the path's edge are gone, and so are the flowers and the tuft by the signpost.

**The tests:** every expected value is unchanged.
- **Run on 30 Nov 2026 after this change,** each at its count at 60 fps: the guide 11 (which walks him along the trail), the tutorial 41, camp 31, tasks 48, cake 23 (its chase through the forest), the mallet 21, solid props 10, states 89, pins 26, cones 43, plan 22, bubble 87, leaf burst 37 and the trip line 18; and title in real time.

(Drafted by Claude Code on 30 Nov 2026 from my words above. The 0.3 m is Claude Code's.)

---

### Revised 30 Nov 2026: the repo cleaned up

"clean up the repo now remove the uncessary files". From Claude Code's list of what nothing uses, my picks: the dead game files, the Blender backups, the full loops capture and the two recordings. As with the cake above, this comes after the `a7` tag.

**Out of the repo** (still in history):
- **`assets/props/cardboard_box/`,** Viktor Sano's CC0 pack (7.1 MB), with its ATTRIBUTION.md. It's been unused since the keeper's box was rebuilt on 27 Nov 2026. This replaces "The CC0 pack's three files stay in the repo, unused" (the revision of 27 Nov, "the keeper's box is a real cardboard box").
- **`assets/audio/sfx/task-laugh.wav` and `scribble-loop.wav`,** with their imports, unplayed since 22 Nov 2026. This replaces "The old sounds ... stay in the repo, unplayed" (the revision of 22 Nov, "a coin and a pencil scribble"). Their tool, `design/sfx/make_scribble.py`, stays.
- **`logs/test_balloon_3d_60fps.log` and `logs/test_balloon_task_60fps.log`:** their tests went on 27 Nov 2026. The balloon logs in `logs/a7-*` stay, as Assignment 7's evidence.

**Deleted from disk** (never in GitHub, so gone for good):
- two scratch logs from probes that aren't kept, `logs/grass_on_ways_60fps.log` and `logs/pack_by_ways_60fps.log`;
- the four Blender backups, `assets/characters/*.blend1` (7 MB);
- the loops' full Movie Maker capture, `captures/loops/full/` (241 files, 57 MB). Its strips, in `captures/loops/r0/`, stay;
- two recordings from 24 Nov 2026, `captures/recording-2.mp4` (43 MB) and `recording -3.mp4` (26 MB);
- `CC22_Woven_Gathering_Basket.glb.zip`, never used, and its line in `.gitignore`.

**What stays:** everything the game, its tests or the records use. That includes:
- the earlier assignments' prompts, launchers, asset room and hint experiment;
- the `logs/a7-*` evidence;
- the camping pack and its zip;
- the MP3s in `design/sfx/`;
- the sessions' transcripts;
- the pitch film's working media in `pitch/`, at my word ("Keep them").

**SOURCES.md** says what came out and when.

**The tests,** run after the clean-up, each at its count at 60 fps: sound, plan 22, tasks 48, tutorial 41, camp 31, box scare 30, the asset check and the material check. None of them loads a removed file.

**The earlier assignments' names,** at my word the same day: "remove the references and names for previous assignement", then "Wording in docs and code".
- **Where they came out:** the README, SOURCES.md, CLAUDE.md, the records (TEST-REPORT.md, FRICTIONAL.md, TUNING.md, SUBMISSION.md), the other docs, the launchers and the code's comments. Each one is named by what it was instead: the asset slice, the three Blender assets, the shaders and materials, the particle effects, the animation, the pitch film.
- **A tag used as a point in time** names its commit and date instead, for example `e21bb3a` (22 Nov 2026). Links pinned to a tag point at its commit.
- **What stays as it was:** file and folder names (`design/a7/`, `logs/a7-*`, `tests/a3_asset_check.gd`, `Look at the A3 assets.bat`), quotes, this brief's text above, and the tags themselves.
- **The tests:** the asset check, cones 43, states 89, the rig 71, pins 26, the moth 22, the moths 15 and the normal-map calibration pass after it, at 60 fps. Every link in the docs resolves.

(Drafted by Claude Code on 30 Nov 2026 from my words above and my picks.)

---

### Revised 30 Nov 2026: the cake's chase runs down a fenced lane

"for the final chase not very specific player can run anywhere design it better do we have boards railing items ??". From Claude Code's options, my picks: "Fenced lane", and of its beats, "Gap under a fence". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What it was:** with the beanie, he ran from the camp to the glow at the forest's north-east edge over open forest. The moth led along five points, and he could go any way. The men ran straight at him.

**The lane** (`scripts/chase_lane.gd`, new; built by `scripts/forest.gd`):
- **A trodden track 3 m wide** (`HALF`, 1.5 m either side of its middle), about 41 m long. It runs from just past the camp's east edge by the cake's table (its mouth, 1.6 m out), over the east footbridge, to the chase's end, where it ends in a gateway (`camp_finale.gd` EXIT, where it was).
- **Plank fences on both sides:** posts every 2 m and three boards, 0.9 m high, in the footbridges' planks' colour, built in code like their rails.
  - At the mouth they flare out a little each side, toward the camp.
  - At the footbridge they close in to its rails, over 2.5 m.
  - Where the forest's path crosses the lane, each fence has a shut field gate: the path is cut there.
  - They're drawn see-through round him, as the trees are, so he's seen behind them.
- **Solid:** a collider along each bay, 1.4 m high, over his best jump (0.51 m). They're on the stream's water's layer, so he and the campers run into them, and the campers' sight sees over them.
- **Nothing grows or lies in it.** The trees in it are worked out as before but left out, as on the trail; the rocks, mushrooms, tufts and leaves are left out as in the camp's clearings. Every other tree, rock and leaf in the forest is where it was.

**The paddock and the broken board:**
- **The paddock:** halfway along the lane's north half, off its west side, 6 m out and 8.2 m long. A fence runs across the lane and the paddock both.
- **The broken board:** on the lane's middle, that fence's bottom board is broken out, 0.9 m wide, a stub hanging from each end and a piece lying past it.
  - Upright, he's stopped at it.
  - Sneaking (Ctrl held), he squeezes under it: 0.88 s through, measured.
  - Near it (2.2 m), and not sneaking yet, its key shows over it, as the keeper's box's do: Ctrl, "Sneak under" (2 words).
  - Its gap is on a physics layer of its own (layer 13, `player.gd` GAP_LAYER). The campers always run into it; he does only while he isn't sneaking.
- **The gate:** the campers can't get under. They go round by the gate at the paddock's far end, standing open: 14.2 m from one side of the board to the other, against 3 m straight.

**The chase down it:**
- **The moth** leads him down the lane's middle, through the gap (`chase_lane.gd` `way_from`), in place of the five points.
- **The men** chase him along the campers' walkways (`camp_person.gd` PURSUE), round its fences, and round by the gate when he's under the board. Before, they ran straight at him. Off the walkways, out in the trees, they still run straight at him.
- **The walkways** run down the lane now. They're baked with the camp's (`campsite.gd` `_bake_walkways`; a scratch bake of that size took 78 ms, against 44 for the camp's alone), from the camp's middle to the lane's end, 60.7 m.
- **No catch across a fence:** they can't catch him through one, or while he's under the board.
- **The end** is where it was: with the beanie, near the gateway, "To be continued".
- **In free play** the lane is there too, so the east footbridge is reached only through it.

**Named changes:**
- the forest's look: the lane, and the trees and small things left out of it;
- his movement and the campers': the fences and the broken board;
- the chase's route and the moth's way;
- the men's chase along the walkways.

No clip is new or changed.

**The tests:**
- **`tests/test_chase_lane.gd`** (new), 14 checks through real input, passing at 30, 60 and 144 fps:
  - where it runs, from just past the camp's edge over the footbridge to EXIT;
  - nothing solid in it but the footbridge's rails, and no trunk;
  - its fences on the water's layer, its gap on its own;
  - walking at its fence, he's stopped in it; running and jumping at it (F held, up to 0.51 m), he doesn't get over;
  - the two shut gates where the path crosses, and walking along the path at the lane from outside, he's stopped;
  - upright, the board stops him; sneaking, he's through it in 0.88 s;
  - its Ctrl's marker at the gap;
  - the walkways down the lane from the camp to its end, and round by the gate across the board;
  - a man chasing him from right across the board, 0.8 m off, doesn't catch him through it, goes round by the gate and catches him on the far side 4.1 s on;
  - the moth's way from the camp runs down the lane.
- **Broken on purpose, for one run each, at 60 fps:**
  - the fences' colliders 0.3 m high: the jump check fails (he jumped over);
  - catches allowed through the fence: the two chase checks fail.
- **Every other test passes unchanged,** the whole list run on 30 Nov 2026 after this change, each at its count:
  - at 60 fps: the rig 71, pins 26, states 89, moth 22, moths 15, guide 11, sound, bubble 87, camp 31, tasks 48, plan 22, tutorial 41, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, huh 6, tent 23, bear bag 44, and the asset, material and config checks;
  - in real time: waves 15 and title;
  - at 30, 60 and 144 fps: cake 23, cooler 18, the trip line 18, the mallet 21, the logs 11, solid props 10, chase anger 6, the speaker's stump 13, cones 43, the cone shader 93, edges 239, 238 and 238, and box scare 30.
  - `cost_effects` fails as at the baseline (3 of 4, the fire out).

**Seen** at the game camera at night (a scratch capture, not kept):
- the lane's fences and track, the shut gates on the path, the fences closing in to the footbridge;
- the broken board with its Ctrl over it, and him squeezing under it;
- the paddock, and a man heading off west from the board, toward its gate;
- the end's gateway, with the glow past it.
- **Not changed, for me to decide:** from the cake's table, two trees at the camp's south-east edge, at (54.9, 5.9) and (54.7, 10.0), hold their crowns over the lane's mouth on the screen. They're the camp's, so they're as they were.

(Drafted by Claude Code on 30 Nov 2026 from my words above and my picks. The lane's route, its sizes, the fences, the paddock, the gate, the gap's width, its key and words, and the men's chase along the walkways are Claude Code's.)

---

### Revised 30 Nov 2026: a playable highway from the forest to the city (a plan, not built)

"we are moving into a city so plan the same as we go forward rathern than just a cutscene for the chase maybe we can do a playable highhways section for the transtion and then onto the new section of the city". From Claude Code's options, my picks: "Cross the traffic", "One continuous world", "Kenney's CC0 kits" and "Highway first". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What changes in the GDD:** §3's step 4 and §7.4 say "The chase and the highway play as a cutscene". This makes them playable, with no cut from the chase to the city. It's a change to a design decision, so when this is kept, the GDD gets a minor version and an entry in GDD-CHANGELOG.md.

**What it is now:** with the beanie, he runs down the fenced lane to its gateway at the forest's north-east (`camp_finale.gd` EXIT). The screen fades to "To be continued", and the game goes back to the title. Past the gateway the hedge closes the world off at x = 78 (`forest.gd` REACH), and the ground runs on 30 m further with nothing on it.

**The plan: one run in three beats, in one continuous world, with no fade.**

**1. Out of the forest: the gate slams behind him.**
- **A gap in the hedge** opens at the lane's end, and the lane's gateway gets a farm gate, standing open. The hedge's collider is split round the gap, so nothing invisible stands in it.
- **The men stop at the gate:** they chase him down the lane as now (PURSUE), and as he's through they pull up there, angry. They stamp and shoo after him (`camp_person.gd` ANGRY, since 29 Nov 2026), with the anger mark over them.
- **The camper slams the gate shut behind him.** That's the GDD's "no going back": the forest is closed. Level 1 is done there, with no fade.

**2. The highway: crossing the traffic** (the GDD's Level 2 task "Cross the road", scaled up).
- **Where:** just past the forest's east edge, running north and south, so that crossing it is left to right on the screen. A car coming up or down the screen is seen over more ground than one crossing it sideways: about 11 m deep, against 9 m wide.
- **Its shape** (each size Claude Code's, to tune in play):
  - a grass verge from the gate;
  - a shoulder, 2.5 m;
  - two lanes south-bound, 3.5 m each;
  - a median 2 m wide, with a concrete barrier he can crouch behind;
  - two lanes north-bound, another shoulder, and a verge on the town side.
  - That's about 21 m across, and about 40 m long between two tunnel mouths through low hills, north and south.
- **The traffic:** cars, vans and trucks from Kenney's Car Kit on the four lanes.
  - Each lane has its own speed, 8–12 m/s (slower than real cars, so they read at the game's camera), with gaps of 2–5 s between them. Trucks are slower and longer.
  - The traffic follows a fixed timetable from its own random numbers, moved on the physics tick, so it's the same at every frame rate.
  - Running at 4 m/s, a half of the road (7 m) takes him 1.75 s.
- **The warnings:**
  - each car's headlights throw a pool of light on the road well ahead of it;
  - before it's on the screen, a mark shows at the edge it's coming from, as the music's waves show at the edge;
  - its engine is heard from where it is.
- **Hit, he isn't hurt** (the GDD's §7.5: there's no losing):
  - the car honks, and its gust tumbles him back onto the last strip he stood on (a shoulder, or the median), as a shoo's leap does;
  - he keeps the beanie, and only the crossing starts again.
- **The drain, the slow way that's safe:**
  - a culvert's mouth in the verge on the forest side;
  - he sneaks into it (as under the broken board), and he's out of sight inside;
  - his eyes peek out of a grate in the median;
  - he comes out on the town side's verge, about 6 s after he went in.
- **The ends:**
  - the shoulders end at the tunnels' portal walls;
  - a step onto a lane toward a tunnel is a honk and a tumble back, not an invisible wall.
- **The camera** pulls back a little on the highway (about 1.4 times as far), so a car is seen sooner. That's a named change to the camera, for the highway only.

**3. Onto the town's first street: the edge of town** (storyboard panel 9).
- **The way down:** past the far shoulder, a frontage road and the off-ramp lead down to the first suburban street, built from Kenney's City Kit (Suburban) and (Roads): houses, a streetlight, trash bags and a bin by the kerb.
- **The arrival beat:**
  - he stops dead;
  - the forest's crickets fade under the town's traffic and a distant siren;
  - a smell trail rises from the nearest bags to his nose, and he grins.
- **Then control stays his,** and Level 2's TO DO list comes up.
- **"To be continued"** moves here, after the arrival, until Level 2's tasks are built.

**Open, for me to decide when this is kept:**
- **"Cross the road":** whether the highway *is* Level 2's "Cross the road", its first task, ticked as he reaches the far shoulder (Claude Code's recommendation), or the town keeps a street crossing of its own as well.
- **Level 2's other tasks** stay as the GDD has them, to be planned on their own: the diner's dumpster, the raccoon-proof bin, Steal a slice, and Shake off the dogs.
- **The town's music** (`design/music/cities-unknown-roads.wav`, "Not yet" in the GDD) isn't made yet. Till then the forest's loop plays on.

**The kits** (checked on Kenney's site on 30 Nov 2026; each is CC0, so it can be committed, unlike the camping pack):
- [Car Kit](https://kenney.nl/assets/car-kit): 45 files.
- [City Kit (Roads)](https://kenney.nl/assets/city-kit-roads): 90 pieces, with road signs and traffic lights since its v2.1.
- [City Kit (Suburban)](https://kenney.nl/assets/city-kit-suburban): 40 pieces.
- **Each download is asked for first,** with its file name, where it's from and its size. Each is kept as downloaded, with an ATTRIBUTION.md, and SOURCES.md gets their hashes.
- **Listed in SOURCES.md** ("After the animation", its candidates for the highway and the town) since 30 Nov 2026, at my word: "add the sources in the references".
- **Their look:** they're made matte like the camping pack (rough, no specular). Whether they sit right beside the code-built forest at night is for my eyes at the game camera.

**The order** ("Highway first"; the export comes after, with the highway in it), each phase played and kept by me before the next starts:
1. **The hand-over:** the gap in the hedge, the gate, the men stopping at it angry, the slam. "To be continued" goes, for now, to the far side of the bare ground past the gate.
2. **The highway, standing still:** the kits downloaded; the road, the shoulders, the median's barrier, the lamps, the signs, the tunnel mouths and the drain.
3. **The traffic:** the cars on their timetable, their headlights, the edge marks, the honk and the tumble back, and the camera pulled back.
4. **The far side:** the off-ramp, the first street, the arrival beat, and Level 2's list.
5. **The export:** a Windows build of the game so far, from the title to the town's edge.

**Named changes, when it's built:**
- the forest's edge: the gap in the hedge and the gate;
- the men's reaction at the gate (ANGRY, a reaction they have, with one new place for it), and the camper's slam;
- the end of the chase, with no fade and no "To be continued" at the forest's edge;
- the highway, its traffic and the drain, his tumble back, and the camera on the highway;
- the town's first street and the arrival.

**The tests** (planned):
- **`tests/test_highway.gd`** (new), through real input, at 30, 60 and 144 fps:
  - through the gate onto the verge, the men stop at it angry, and it's shut behind him;
  - the traffic is the same at every frame rate (the same cars at the same places on the same ticks);
  - running across in a gap reaches the far shoulder;
  - stepping in front of a car: a honk, back on the last strip, the beanie still his;
  - the drain: sneaking in, out of sight, his eyes at the median's grate, out on the far verge;
  - at a tunnel's mouth: a tumble back, never a dead stop;
  - down the off-ramp: the arrival, and Level 2's list.
- **`tests/test_cake_finale.gd`** changes with it: its last two checks ("To be continued" at the forest's north-east edge) become the gate and the highway.
- **Every other test** is expected to pass unchanged. If one doesn't, the build stops and says which test and line.
- **The cost of one bigger world:** every test loads it, so the start-up time and the headless frame cost are measured at each phase, against the camp's +1.60 ms over an empty scene (26 Nov 2026). The campers' walkways don't need the highway, since the men stop at the gate.

**Risks:**
- **The cars' speed** against what the camera shows: at 8–12 m/s a car crosses the 11 m of ground in view in about a second. The headlight pools and the edge marks are the warning, tuned in play.
- **One continuous world:** if the start-up or the frame cost grows too much, the town's street can be built only as he nears the far shoulder.
- **The kits' look** beside the forest's: if they don't sit right, the road and the barriers can be built in code instead, keeping only the cars.

(Drafted by Claude Code on 30 Nov 2026 from my words above and my picks. The three beats, the gate's slam, the highway's sizes, the traffic's speeds and gaps, the warnings, the tumble back, the drain, the tunnel mouths, the camera, the arrival beat, the order, the tests and the risks are Claude Code's. Kept by me the same day: "looks good". Nothing of it is built yet.)

**Phase 1, the hand-over, built** (30 Nov 2026): "Start phase 1".
- **The lane's end moves to the hedge.** It ended in a gateway at (73, −36), 5 m short of the east hedge. Its last 5 m now run on east to the hedge's line, x 78.2 (`chase_lane.gd` `END`; `camp_finale.gd` EXIT moves with it).
- **The gap in the hedge** (`forest.gd` `_build_edge`):
  - the hedge's bushes from 1.5 m past one of the gate's posts to 1.5 m past the other are left out (`GATE_GAP_CLEAR`). They're worked out all the same, so nothing after them moves;
  - its wall behind them is in two pieces either side of the gap, each reaching 0.1 m past a post. So nothing invisible stands in the gap.
- **The farm gate** (`chase_lane.gd` `_build_gate`): four bars, a stile at each end and a brace, in the fences' planks, hung on the north post.
  - **Shut outside the cake's chase:** it's solid then (a box on the water's layer, as the fences are). So in free play the forest is closed, as before.
  - **Open for the chase:** it swings open outward in 1.2 s as the chase starts (`open_gate`), and nothing stands in the gap.
  - **Slammed:** it swings shut in 0.25 s, falling faster as it goes, and bounces back a little off the post (`slam_gate`). It's solid again, for good.
  - **Its swing is presentation.** The game reads only whether it's open, and its body.
  - **No sound yet:** there's no sound file for the slam.
- **The chase ends at the gate** (`camp_finale.gd` AWAY):
  - **Through it with the beanie,** the chase is over. Each man still after him goes to the gate (`camp_person.gd` GATE, `to_gate`): the camper to its middle, 0.9 m inside it, the other two either side of him, 1.4 m in.
  - **The camper slams it** once he's there and the raccoon is clear of its leaf's swing (3.4 m from its hinge, `clear_of_gate`). He shoos as he does it, and it shuts 0.35 s in.
  - **Then they're angry at it:** each stamps and shoos out through it, with the anger mark over them (ANGRY, facing out), for 2.4 s, then goes back to their routine. None of them comes through.
  - **Back through before it's slammed,** the chase is on again.
  - **If one can't get to the gate,** he stops where he is after 60 s (`GATE_STUCK`). From the far end of the lane the camper takes about 20 s, round by the paddock's gate.
- **"To be continued"** comes 22 m past the gate, out on the bare ground (`AWAY_PAST`), with the beanie in his mouth. The moth leads him on there. Till then it came at the lane's end.
- **The tests:**
  - **`tests/test_chase_lane.gd`** gains 3 checks (14 become 17), passing at 30, 60 and 144 fps:
    - its end is a farm gate in the hedge's line, shut outside the chase: walking at it, he's stopped;
    - opened, as for the chase, he walks out through the gap, nothing in it;
    - slammed shut, he can't come back in.
  - **`tests/test_cake_finale.gd`** changes with this, from 23 checks to 25, passing at 30, 60 and 144 fps. "The beanie at the forest's north-east edge: away with it" becomes three checks:
    - through the lane's gate with the beanie, the chase is over: the camper comes and slams it shut behind him, angry at it, and none of them comes through;
    - no going back: walking at the shut gate from outside, he's stopped;
    - on across the bare ground past it, away with it: the keys held, the chase over.
  - **Broken on purpose, for one run each, at 60 fps:**
    - the hedge's wall left whole across the gap: the lane test's two open-gate checks fail;
    - the slam doing nothing: the cake test's last four checks fail.
  - **Every other test passes unchanged,** the whole list run on 30 Nov 2026 after this change, each at its count:
    - at 60 fps: the rig 71, pins 26, states 89, moth 22, moths 15, guide 11, sound, bubble 87, camp 31, tasks 48, plan 22, tutorial 41, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, huh 6, tent 23, bear bag 44, and the asset, material and config checks;
    - in real time: waves 15 and title;
    - at 30, 60 and 144 fps: cooler 18, the trip line 18, the mallet 21, the logs 11, solid props 10, chase anger 6, the speaker's stump 13, cones 43, the cone shader 93, edges 239, 238 and 238, and box scare 30.
    - `cost_effects` fails as at the baseline (3 of 4, the fire out).
- **Seen** at the game camera at night (a scratch capture, not kept):
  - the gate shut across the lane's end;
  - standing open, swung outward from the north post;
  - the camper at it, shooing, as it swings shut behind the raccoon;
  - the bare ground past the hedge, empty, as it stays till phase 2.
  - How the slam feels in play is for my eyes.

---

### Revised 7 Dec 2026: the cake waits on the picnic table, and his laces are tied while they sing to her

"the final tasks feels sooo cluncky tie the laces its like suddenly something happens they go to the cake soo werid it feels". From Claude Code's options, my pick: "Laces during her song". Then: "let's bring the cake out after a couple of tasks. Put it on the big table that we have. The table for the cake as well is like so far away ... It needs to be in the camp only ... Somebody puts the cake on the big table, and then eventually when we want to trigger it, everybody sort of comes in and yeah, starts with the cake task. And then also update the animations for the lace tying. If the raccoon is like taking a long time, he goes into the board state again when he's tying". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What's clunky** (as built, `scripts/camp_finale.gd`):
- **Nothing warns you.** 6 s after the fifth task, the camper goes into his tent and comes out with a cake. Since 30 Nov nothing shows on the screen for it.
- **The others have no reason to go.** They drop their routines, walk to his little folding table out at the camp's east edge (11.6 m from the fire, behind his tent), and lean in at it again and again.
- **The fall isn't yours.** Once his laces are tied, he walks off within 2.5 s on his own and falls.
- **Tying, the raccoon just stands at his heels.** If he's stood still more than 5 s (`raccoon_model.gd` BORED_AFTER), counting the wait before it, he slumps into his bored pose as he ties.

**The plan: it's the girl's birthday.**

**1. The cake comes out early, onto the picnic table.**
- **When:** once 3 of the camp's tasks are done (the tutorial's marshmallows count, so two after the tutorial), 6 s later, the next time he's at his routine (`CAKE_OUT_AFTER`).
- **The fetch:** he goes to his tent under a thought of the cake (`scribbles.gd` "cake", as the pizza's). He bends in at its door (1.8 s), and comes out with the cake in both hands (`carry`).
- **On the table:** he sets it down on the picnic table's north end, from the table's end (1.2 s, `bend`). Its candles are unlit. The camping pack's lantern, loaf and apple there move aside to make room.
- **Then** he goes back to his routine, and the cake waits there, in the camp. It isn't the raccoon's: no E and no twinkle.
- **"The big table":** I've taken it as the picnic table, the cooler's: 3.2 m long, the camp's biggest, 5.7 m west of the fire. The party table, 1.28 by 0.83 m, is the other.
- **The folding table** behind his tent goes.

**2. The song.**
- **When:** once 5 of the camp's tasks are done, as now (`UNLOCK_AFTER`), 6 s later, the next time he's at his routine.
- **He lights the candles** at the picnic table (2.5 s, `bend`), a flame catching on each.
- **He picks the cake up** (1.2 s) and carries it to the girl's chair, wherever it stands (it can be dragged, since 28 Nov 2026).
- **Everyone comes,** as he lifts it, each once they're at their routine, as for any interruption:
  - the girl to her chair, where she sits (`sit`);
  - the low-poly man and the keeper to either side of where he'll stand, a step back from his shoulders, facing her.
- **He stands 1 m in front of her chair,** facing her, holding the lit cake out to her (his new `present` clip).
- **With them all there, they sing** for 25 s (`SONG_TIME`). The men sway (`dance` at 0.4, as at the pizza), and she sits. The party's music plays on: there's no song sound yet. One I'll add.
- **The hint** shows at the bottom of the screen while they sing: "Sneak behind him, hold E." (5 words), as the tutorial's notes show. It isn't put on the TO DO list.
- **What they see, singing:** their eyes are on the candles, so they see 0.3 of their sight (`SONG_SIGHT`): 1.05 m, or 0.58 m while he sneaks. The men face her, so the camper's heels are behind them. Sneaking up there, nobody sees him; walking up in the firelight, where they see half as far again (1.58 m), the girl may.

**3. The laces, mid-song.**
- **E held at the camper's heels** for 2.5 s (`LACE_TIME`), as now, but only while they sing.
- **He ties them** (his new `tie` clip). He's brought to the heels and turned to face them, as he's brought to the pot's post (`player.gd`). Crouched low, his front paws work at the laces by turns, his snout in among them, with a tug of his jaws to pull the knot tight.
- **No bored slump:** while he holds E at any job, he doesn't slump into `bored`. `raccoon_model.gd`'s still timer stays at 0.
- **Tied, the camper doesn't move off on his own** (`LEAVE_AFTER` goes). The song ends 4 s later (`SONG_LAST`), or at its own end if that's sooner.

**4. The song's end: he steps forward to hand her the cake.**
- **Tied:** at his first step he goes over backwards (his `trip`, as now).
  - The cake flies up out of his hands as he goes, and lands upside down on his face as he hits the ground (TRIP_LANDS). Its candles go out.
  - His beanie slips off behind him. They're all round him, and the girl stays in her chair.
  - Then it's as now: Swipe the camper's red beanie, the chase down the lane, and the gate.
- **Not tied:** he hands her the cake, she blows the candles out, and they go back to their routines.
  - He takes the cake back to the picnic table.
  - 40 s later (`AGAIN_AFTER`), the next time he's at his routine, he lights new candles and they sing again.
- **Seen mid-song:** a fright breaks it off, as anywhere. With his laces untied, it's as if the song had ended untied. With them tied, his first step trips him, as now.

**The two new clips** (named changes; not graded):
- **The raccoon's `tie`:**
  - keyed by `design/character/raccoon_v2/anim.py` (`tie`), built alone by `anim_tie.py`, as `rummage` is by `anim_rummage.py`, and exported by `export_raccoon_v2.py`;
  - 24 frames at 24 fps (1 s), `step` 1/24, looping, `LOOP_LINEAR` in `raccoon_v2.glb.import`'s per-animation settings. Its seam: every track's first key matches its last;
  - his other thirteen clips unchanged key for key;
  - played only by `raccoon_model.gd`, the rig's one authority, from a new input, `tying`, which `player.gd` sets.
- **The camper's `present`:**
  - keyed by `tools/blender/animate_chubby.py` (`EXTRA_CLIPS`), re-keyed alone (`CHUBBY_ONLY`) on one thread;
  - standing, holding the cake out at his chest in both hands, swaying a little;
  - looping, `LOOP_LINEAR` in `chubby_boy.glb.import`'s per-animation settings;
  - his other clips unchanged key for key;
  - played only by `camp_person.gd`.

**What goes:**
- the folding table (`TABLE_AT`, `_build_table`);
- the gathering round it (`GATHER_AT`);
- the cake step in his routine (`ADMIRE_TIME`);
- his moving on by himself once tied (`LEAVE_AFTER`).

**This replaces** the draft of 28 Nov 2026, "her birthday cake, his plan bent four ways", which was never kept. Its lighter, box, douse and pounce don't come in.

**What stays:**
- the cake's look;
- the fall and its clip;
- the beanie;
- the chase down the lane, and the gate.
- **The developer's cake start** (F1, `--dev-start=cake`) now starts with the cake on the picnic table, and the song starts at once.

**Named changes:**
- the camper's routine: the cake out, the song, and again;
- the others' reaction to the song: coming, and what they see;
- the girl's sit for the song;
- his fall at the song's end;
- the raccoon's movement while he ties (brought to the heels);
- the two new clips;
- no bored slump during a job.

**The tests:**
- **`tests/test_cake_finale.gd`** changes with it, through real input, at 30, 60 and 144 fps.
  - **What goes:** its checks of the folding table, the others round it, and his moving on by himself.
  - **What comes in:**
    - the cake out after 3 tasks, under its thought, onto the picnic table's north end, unlit, not the raccoon's to take;
    - the song after 5: the candles lit, the cake carried to her chair, all of them there, singing, him playing `present`;
    - the hint at the bottom of the screen, and nothing on the list;
    - sneaking to his heels, unseen;
    - tying, with `tie`, and no `bored` however long he waited;
    - tied: the song ends within 4 s, he steps and falls, the cake on his face, the beanie off;
    - untied: she blows the candles out, the cake goes back on the table, and they sing again 40 s later.
  - **What stays:** its checks of the clips, the beanie, the chase, the gate and the end.
- **`tests/test_raccoon_rig.gd`** gains `tie` among its loops, so 71 checks become 76.
- **Every other test** is expected to pass unchanged. The tests that tick every task (tasks, cones, sound) now bring the cake out sooner. If one expects the camper somewhere else then, the build stops and says which test and line.

(Drafted by Claude Code on 7 Dec 2026 from my words above and my pick from its options, "Laces during her song". Reading "the big table" as the picnic table and "a couple of tasks" as two after the tutorial is Claude Code's. So are the places, the timings, the hint's place and the two clips. Kept by me the same day: "Yes, build it".)

**Built** (7 Dec 2026): "Yes, build it". It's as the plan has it, with these specifics.

**The cake out:**
- **Where it goes:** 6 s after the third task, he goes into his tent under the cake's thought. He sets it down on the picnic table's north end, 1.35 m north of the table's middle (`camp_finale.gd` `CAKE_ON`). He stands off the table's end to do it, 2 m from its middle (`STAND_OUT`). Then he goes back to his routine.
- **The thought** (`scribbles.gd` "cake") is the camper's filled bubble, as the pizza's. In it is a round cake from the side: its sponge under white frosting that drips over its edge, a cherry, and a lit candle. It shows while he heads for his tent, and while he heads for the table to light it.
- **The table's things:** the camping pack's lantern stood where the cake goes, so it moves about 1 m nearer the table's middle (`camp_dressing.gd`). The loaf and the apple stay where they were, beside the cake.

**The song:**
- **Where they stand:**
  - her place is her chair's, read where it stands (`camp_chair.gd` `sit_yaw`);
  - he stands 1 m in front of its middle, facing it (`PRESENT_OUT`);
  - the men stand 0.75 m to either side of him (`MEN_SIDE`) and 0.55 m behind him (`MEN_BACK`), facing it.
- **The men's step back is 0.55 m, not 0.35 m.** At 0.35 m, with her chair where it stands now, the keeper's place was right by the speaker's stump. He was held up 0.31 m short of it and kept walking at it, so he still saw as far as ever. He saw the raccoon and broke the song off.
- **Held up short:** someone stopped within 0.45 m of their place, moving under 0.15 m/s for 0.5 s, counts as there (`camp_person.gd` `GATHER_NEAR`, `GATHER_STUCK`). They stop and play their clip there. Measured, everyone is within 0.14 m of their place.
- **Someone who doesn't come** (scared off, say): they sing anyway after 20 s (`GATHER_WAIT`).
- **What they see:** 0.3 of their sight while they sing. That goes for him too, while he holds the cake out.

**The laces:**
- **The job:** E held at his heels is a new kind of job, `tie` (`interactable.gd`), like `push` and `dig`. His mouth may be up to 0.75 m from the laces (`LACE_REACH`).
- **He's brought to them:** turned to face them, and moved till they're 0.46 m ahead of his middle at his scale 1 (`player.gd` `TIE_AT`). That's where his paws work in the clip (0.31–0.40 m) and his mouth is over them (0.48–0.52 m). The camper's body doesn't stop him meanwhile (a collision exception).
- **The reach is measured from where he'll be brought,** not from his mouth as it is. Slumped bored, his mouth was back over his rump, 0.8 m from the laces, so E wasn't his.
- **Measured:** tied in 2.50 s (2.52 s at 30 fps). His mouth is 0.055–0.065 m from the laces, and he plays `tie` on every tick of it, never `bored`.
- **No bored slump at any job:** `raccoon_model.gd`'s still timer stays at 0 while E is held at one (`working`, which `player.gd` sets).
- **Tied:** the song ends 4 s later (measured 4.03 s). He steps forward and goes over backwards. The cake leaves his hands as he goes over, at frame 5 of his `trip` (`TRIP_LETS_GO`). Till now it was frame 21, his grab at the folding table.

**The developer's cake start:** checked in a scratch run, not kept. The cake is on the table on the run's third tick, he goes off to light it, and they're singing 22.6 s in.

**The raccoon's `tie`:**
- **The pose:** he's crouched low behind the heels, his belly about 6 cm off the ground, his front paws on the ground either side of his snout.
- **The movement:**
  - the left paw pulls a lace back toward him and across (frames 0–8), then the right (8–16);
  - then a tug in his jaws (16–21): his head goes 3.4 cm back and 2 cm up;
  - a blink near the loop's end, and a flick of the tail's tip after the tug.
- **Read back:** 26 tracks, 1.0 s, `step` 1/24, `LOOP_LINEAR`, every track a real bone. At the seam, 25 tracks are keyed at the length and 1 is held; the largest rotation gap is 0.000691 rad, with 0 mm.
- **His other thirteen clips are unchanged.** Compared in a scratch Godot project, old `.glb` against new: 13 clips, 338 tracks, 6,523 keys, and the largest difference in any component is 0.0.
- **The exporter:** `export_raccoon_v2.py` gains `tie` in its list. The clip was first exported with a scratch copy of the exporter. Rebuilt with the real one from the `.blend` to a scratch copy, the `.glb` is byte for byte the one in the repo.
- **The files:**
  - `raccoon_v2.glb`: SHA-256 `8249d9b6f4e09e5e4d339b021174cefb0ac2830ea4c912e065b0e62c9527121e` (970,220 bytes);
  - `raccoon_v2.blend`: `915f108b62de8796103e0db92b27b9d640ed0ec4041ec44e54d30329c5829db6` (523,036 bytes).

**The camper's `present`:**
- **Its timing:** 50 frames at 25 fps (2 s), looping, keyed on every frame.
- **The sway:** his weight goes over his left foot, then his right, once a loop (3.6 cm). His hips roll 3.5°, his body 3° and his head 5° with it.
- **The beat:** four beats a loop, his knees giving about 1 cm and his head nodding 2.5° on each. His head is tilted 12° down toward the cake.
- **His hands:** on `carry`'s hold, carried by his chest bone, 0.00 mm off their marks. The middle of his palms is within 0.15 mm of where the game puts the cake (`CAKE_HELD`).
- **Its seam:** frame 50 is frame 0. In Godot the first and last keys differ by at most 6e-8.
- **His other fifteen clips are unchanged** key for key (compared in a scratch Godot project, the largest difference 0.0), and so are his meshes, his 20 skin binds and his bones' rests.
- **Built twice on one thread,** byte-identical.
- **The files:**
  - `chubby_boy.glb`: SHA-256 `5f541292e5fea47152922931f5bac2674af4cfd748c379e0e0cf7e90596e39c9` (3,610,600 bytes);
  - `chubby_boy.blend`: `13133e91e86f461cdd4fc127061ee84d36fd7cc371f1d2cc426394f635dd8aa6` (2,237,338 bytes).
- **Found in passing:** his `confused` is keyed as a loop, but it has no entry in his `.glb.import`, so it imports as `LOOP_NONE`. That was so before this change, and it's left as it is.

**The tests:**
- **`tests/test_cake_finale.gd`** changes with this revision, from 25 checks to 30, passing at 30, 60 and 144 fps.
  - **What comes in:**
    - his clips, `present` among them;
    - two tasks done and no cake. A third: the fetch under its thought, and the cake on the picnic table's north end, unlit, with nobody gathering. It isn't his to take, and nothing's on the list for it;
    - four done, the cake waits. Five: the candles lit, the cake carried to her chair and held out to her (`present`). Everyone comes, and they sing;
    - their sight while they sing, 1.05 m, which is 0.3 of their sight. The hint at the bottom of the screen, and nothing on the list;
    - untied at the song's end: the candles out, the hint gone, everyone back to their routines, and the cake back on the table. Then again 40 s later, not sooner;
    - sneaking at his heels while they sing, with their sight on, nobody sees him;
    - stood still behind him till he's bored, E held: he's brought to the laces and ties them in 2.5 s, playing `tie`, never `bored`;
    - tied, the song ends 4 s later and he goes over backwards, with all of them round him.
  - **What stays:** the cake on his face, the beanie, the chase, the gate and the end.
  - **How it measures:**
    - it ticks the camp's tasks one by one from the developer menu's "fire" start;
    - it cuts the first song short by setting `_song_t` 0.5 s before its end, and waits out the 40 s in full;
    - it checks the sight against the brief's 0.3, not the code's constant.
- **Broken on purpose, for one run each, at 60 fps:**
  - **`SONG_SIGHT` at 1.0:** the sight check fails (1.05 m expected, 3.50 m read).
    - Written first against the code's constant, that check passed with it.
    - The sneak check passes either way: the men face her, so his heels are behind every one of them. It rests on where they stand, not on how far they see.
  - **No `tie` clip** (run before it was built): he played `walk` at the heels, and the tie check failed.
  - **`TIE_AT` at 0.32 m:** his mouth ended 0.157–0.198 m from the laces, and the tie check failed (0.12 m at most).
- **`tests/test_raccoon_rig.gd`** gains `tie` among its loops, so 71 checks become 76.
- **The whole list,** run on 7 Dec 2026 after this change: every test at its count. At 60 fps: the rig 76, pins 26, states 89, moth 22, moths 15, guide 11, sound, tasks 48, bubble 87, camp 31, plan 22, tutorial 41, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, tent 23, bear bag 44, and the asset, material and config checks. In real time: waves 15 and title. At 30, 60 and 144 fps: cake 30, cooler 18, the trip line 18, the mallet 21, the logs 11, solid props 10, chase anger 6, huh 6, the speaker's stump 13, the chase lane 17, cones 43, the cone shader 93, edges 239, 238 and 238, and box scare 30. `cost_effects` fails as at the baseline (3 of 4, the fire out).
- **Not checked:** "walking up in the firelight, the girl may [see him]" isn't tested.
- **In play:** I played it the same day, from the developer menu's cake start with the campers unseeing: "Feels right". That start has the cake already on the picnic table, so the fetch and its thought weren't in it.

---

### Revised 7 Dec 2026: the rope across his way trips him with the cake, and the beanie's taken on its own

Played normally after the revision above was kept: "It still feels very clunky. When he brings the cake, people surround him, and we have to, in the surrounding of them, we are trying to tie his [laces]. So it feels as a weird in that particular sense." Then: "Can we think of something else rather than just tying his lace? Because something we do beforehand that will eventually have an impact rather than tying his lace, because it feels very static that we need to do it right now and then it happens." From Claude Code's options, my pick: "Rope across his way". Then: "That can be one of the tasks, and then when eventually that is done, after that, we can have the trigger for maybe for the cake and all, and that eventually trips him." And for the beanie: "it needs to happen naturally. I don't think we the player needs to do it. Something as soon as he trips, maybe we can start a sequence um, of the beanie flying away, and then us grabbing it on its own and starting the sequence of running away." As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What's clunky** (the revision above, as built):
- **You tie his laces in the middle of all of them,** at her chair.
- **It's done on the spot:** E held at his heels, and then it happens. Nothing you did beforehand counts.
- **The beanie is a second E,** as he lies there.

**The plan: you set the trap, and the cake walks into it.**

**1. The cake out, and his way.**
- **As now:** once 3 of the camp's tasks are done, he sets the cake down, unlit, on the picnic table's north end.
- **New: he paces out his surprise.** Setting it down, he walks over to the girl's chair, wherever it stands, and looks it over (`bend`, 1.5 s). Then he goes back to his routine from there. That walk is his way, and you've seen it.
- **A task goes on the TO DO list then:** "Give the birthday cake a crash landing" (7 words), its hint "Rope across his path." (4 words).
  - It's the first of the cake's tasks on the list since 30 Nov.
  - `all_done()` doesn't count it, as it never counted the cake's tasks.

**2. The rope across his way.**
- **The crate's rope,** as for Introduce a camper to the ground: hop onto the crate, take the coil, tie one end, then the other, 5.5 m apart at most.
- **His way:** the path the campers' walkways give from his place off the picnic table's end to his place in front of her chair. It's worked out again whenever her chair is dragged.
- **Across it:** the rope's line crosses that path, not within 0.2 m of a knot, as for any trip.
- **The picnic table's two north legs** join the places to tie at, so his way can be crossed where it starts, whichever way her chair has been dragged.
- **Showing it:** while the coil's in your mouth and the cake waits, his way shows faintly on the ground, as a line of his footprints.
- **Tied across it:** the task's ticked, with its coin and its scrap, so you know it counts.
- **Sprung first:** anyone else walking across it before he does goes over it as ever, and the second knot gives. Or you untie it. Either way the task's back on the list, quietly (as the tent's is), and you can tie it again.
- **The rope's own task,** Introduce a camper to the ground, is ticked by its first trip as ever, whoever that is.

**3. The rope brings out the cake.** Once it's across his way, the next time he's at his routine (at once, if he is):
- he lights the candles at the picnic table (2.5 s, `bend`), and calls them;
- they come to her chair: she sits, and the men stand either side of where he'll stand. On their way there they don't trip on the rope: `can_trip` already leaves out anyone gathering;
- once they're all there (or after 20 s, `GATHER_WAIT`), he picks the cake up and carries it to her, slowly, his eyes on the candles. They sing as he comes. There's no song sound yet.
- The fifth task no longer brings it out (`UNLOCK_AFTER` goes).

**4. The fall.**
- **Crossing the rope, he goes over forward:** his `stumble`, the trip line's fall, in place of the laces' backward `trip`.
- **The cake** flies out of his hands as he lurches. It lands on the ground ahead of him, and he goes down face first into it. As he lifts his head, it's on his face, its candles out.
- **As for any trip:** the rope gives, and his fall is heard 8 m round.
- **The men come round him,** as now, and the girl stays in her chair.

**5. The beanie, on its own.**
- **As he hits the ground,** his beanie flies off ahead of him, tumbling, and lands about 2 m on.
- **The raccoon goes for it by himself:** the keys are held, and he comes out of any hiding spot or down from wherever he is. He runs to it and snatches it up: his grab, with the lines bursting round it. Nobody can catch him meanwhile.
- **With it in his mouth,** "RUN!", the keys are his again, and the chase starts as now:
  - the camper gets up (his `stumble_up`, in place of `get_up`), and the cake slides off his face;
  - the men stamp, then chase him; the girl takes fright; the moth leads;
  - down the lane to the gate.
- **There's no E for it,** and its hint, "Grab it, quick!", goes.

**6. A miss.** If the rope's gone before he gets to it (sprung, or untied):
- he gets to her chair with the cake and holds it out (`present`);
- they sing for the song's length (`SONG_TIME`), and she blows the candles out;
- he takes the cake back to the table, and the task's back on the list;
- tied across his way again, the rope brings him back for it, with no 40 s wait (`AGAIN_AFTER` goes).

**What goes:**
- **the laces:** the E at his heels, its hint, `LACE_TIME`, `TIE_AT`, the `tie` job in `interactable.gd`, and the song's end with them tied;
- **the triggers:** the fifth task's (`UNLOCK_AFTER`) and the 40 s wait (`AGAIN_AFTER`);
- **the beanie's E** and its hint;
- **his pass on the rope:** `can_trip` no longer leaves him out while he carries the lit cake to her. Carrying it out of his tent to the table, he's still left out.

**What stays:**
- the cake out after 3 tasks, on the picnic table, and its thought;
- the gathering at her chair, and their sight while they sing (0.3);
- **the raccoon's `tie` clip,** in the rig, unplayed, and in the rig's read-back (76 checks);
- **his no-bored-at-a-job rule** (`working`);
- **the camper's `present`,** for a miss;
- the chase, the lane, the gate and the end.
- **The developer's cake start** (F1, `--dev-start=cake`): the cake on the table, the task on the list, and the coil on its barrel.

**Named changes:**
- the cake's trigger: the rope across his way;
- the camper's routine: pacing out his way;
- the trip line: the picnic table's legs as places to tie at, his footprints shown, and his tripping with the cake;
- his fall with the cake (`stumble`), the beanie's flight, and the raccoon's run to it on his own, with the keys held (a named change to his movement);
- the task on the list.

No clip is new: `stumble`, `stumble_up` and the raccoon's grab are there already.

**The tests:**
- **`tests/test_cake_finale.gd`** changes with it, through real input, at 30, 60 and 144 fps.
  - **What goes:** its checks of the laces, the tie, the song's end with them tied, and E taking the beanie.
  - **What comes in:**
    - the cake out after 3 tasks, and his walk to her chair and back to his routine;
    - the task on the list, with its hint; his way's footprints while the coil's in his mouth;
    - the rope tied across his way ticks the task. Tied across somewhere else, it doesn't;
    - sprung by someone else first, the task comes back quietly;
    - tied across his way: he lights the cake, they gather at her chair, and he carries it and trips over the rope;
    - the cake on his face, the beanie flying off, and the raccoon running to it on his own, the keys held. He takes it, "RUN!", and the keys are his;
    - a miss (untied before he gets there): the song at her chair, the cake back on the table, and the task back on the list.
  - **What stays:** its checks of the clips, the chase, the gate and the end.
- **`tests/test_trip_line.gd`** gains checks: the camper carrying the lit cake to her trips, and the picnic table's legs are places to tie at.
- **Every other test** is expected to pass unchanged. If one that reads the task list (cones, tasks, tutorial) sees the new task, the build stops and says which test and line.

(Drafted by Claude Code on 7 Dec 2026 from my words above and my pick from its options, "Rope across his way". Reading "that can be one of the tasks ... when eventually that is done" as the rope tied across his way bringing out the cake, and ticking the task as it's tied, are Claude Code's. So are the pacing out of his way, the footprints, the picnic table's legs, the forward fall into the cake, the beanie's flight and the raccoon's run to it, the miss, and the task's name and hint. Kept by me the same day: "Yes, build it".)

**Built** (7 and 8 Dec 2026): "Yes, build it". It's as the plan has it, with these specifics.

**The cake out, and his way** (`camp_finale.gd`; `camp_person.gd` `_pace`):
- **Pacing it out:** set down, he walks to his place in front of her chair (1 m out, `PRESENT_OUT`), bends there facing it for 1.5 s (`PACE_LOOK`), and goes back to his routine. Nobody gathers.
- **His way** (`his_way()`): the campers' walkways' path from his place off the picnic table's end (2 m out, `STAND_OUT`) to his place in front of her chair. It's worked out again every second (`WAY_AGAIN`), so a dragged chair moves it.
- **Across it** (`across_his_way()`): the rope's line crosses that path at least 0.6 m from either of its ends (`WAY_CLEAR`), and at least 0.2 m from either knot (`CampTrip.END_CLEAR`). The 0.6 m keeps a rope at her chair or at the table's end, where he stands still, from counting.
- **The task** is ticked as the rope's tied across, with its coin and its scrap. It's undone quietly (`undo`) as soon as the rope isn't across: sprung, untied, or her chair dragged so his way no longer crosses it.
- **The footprints** (`_show_steps`): while the coil's in his mouth and the cake waits, a pale print every 0.42 m along his way, by turns 0.1 m either side of it, each 0.09 by 0.2 m (`STEP_*`). Measured: 14 prints along 5.9 m, none more than 0.1 m off the way.
- **The picnic table's two north legs** (`camp_trip.gd`, "picnic leg east" and "picnic leg west") are places to tie at, either side of its north end.

**Bringing it out** (`camp_person.gd` `bring_cake`, the song's stages 10 to 17):
- With the rope across his way, the next time he's at his routine, he goes to the table's end and lights the candles (2.5 s). Lit, he waits by it while they come to her chair: she sits, and the men stand either side of where he'll stand.
- Once they're all there, or after 20 s (`GATHER_WAIT`), he picks it up (1.2 s) and carries it to her (`carry`), and they sing as he comes.
- **Who trips:** he does only while carrying it to her (`carrying_to_her()`): not carrying it out of his tent, walking to the table or taking it back. Nobody trips on their way to her chair: `can_trip` leaves out anyone gathering.

**The fall** (`camp_finale.gd` `_on_fell`, `_fallen`):
- **Over forward,** in his `stumble`. As for any trip, the second knot gives, the fall is heard 8 m round, and it ticks Introduce a camper to the ground if that isn't done yet.
- **The cake** leaves his hands at frame 5 of his `stumble` (0.2 s, `STUMBLE_LETS_GO`). It flies, tumbling, to the ground 1.49 m ahead of where he fell from, under where his face comes down (`CAKE_ON_GROUND`), and lands the right way up at frame 14 (0.56 s). At frame 16 (0.64 s) his face comes down onto it: it's on his face (his head bone), squashed, its candles out. (Measured on the clip: his face is lowest at frames 16 and 17, 4 cm and 0.4 cm off the ground.)
- **The beanie** is thrown off his head as his face lands, a loose body, at 2.6 m/s ahead and 2.4 m/s up, spinning. It bounces and rolls to a stop: measured, 1.3 m on ahead of his head. The plan said about 2 m.
- **The men** come round him, either side of his middle (0.95 m out, 0.8 m along toward his head), on the walkways. The girl stays in her chair.
- **While he lies there,** they let the raccoon be (`campsite.gd` `finale_hold`, read by `let_be()`, as when they give up on him up a tree): they don't take fright at him, and anyone chasing him, guarding or angry goes back. Nobody can catch him.

**The raccoon's fetch** (`player.gd` `fetch()`, `_fetch_process`; a named change to his movement):
- **The keys are held** while he's sent for something (`input_locked` reads true).
- **Getting free:** he lets go of whatever he holds, hops out of a hiding spot, and comes down off a tree or its limb.
- **The run:** he runs to it along the campers' walkways (`run_off`), the way worked out again every 0.5 s.
- **Taking it:** once his mouth reaches it and it has slowed below 0.4 m/s (`FETCH_SETTLED`), with his grab and the lines bursting round it.
- **If he never gets there:** after 8 s (`FETCH_GIVE_UP`) it comes to his jaws wherever he is.
- **Measured:** from where he'd stood to watch, with a move key held the other way, he had it 3.6 s after the fall.
- **Then** "RUN!", and the chase starts as the plan has it. Pushing himself up (`stumble_up`), the camper drops the cake off his face onto the ground under it, the right way up and squashed.

**A miss, measured:**
- The song at her chair, everyone within 0.15 m of their places, seeing 1.05 m (0.3 of their sight).
- At its end, the candles out, the cake back on the table, and the task not done.
- Tied across his way again, he came 11.6 s later.

**What went,** as planned:
- the laces' job (`interactable.gd` `tie`, `tied_by`) and `TIE_AT`;
- the model's `tying` input, and `tie` among the clips it can ask for (`raccoon_model.gd` CLIPS);
- `UNLOCK_AFTER` and `AGAIN_AFTER`;
- the beanie's E.
- The `tie` clip stays in the rig, unplayed. `LACES_TASK` and `BEANIE_TASK` stay, unused, as since 30 Nov.

**The developer's cake start** (F1, `--dev-start=cake`): the cake's on the picnic table at once and its task on the list (`fetch_now()`); the coil's on its barrel, as ever.

**The tests:**
- **`tests/test_cake_finale.gd`** changes with it, from 30 checks to 31, through real input from the developer menu's "fire" point, passing at 30, 60 and 144 fps.
  - **What goes:** its checks of the fifth task bringing the song, the laces (unseen at his heels, tied with `tie`, no bored slump), the song ending 4 s after they're tied, the 40 s wait, and E taking the beanie.
  - **What comes in:**
    - the clips: `carry` and `present` looping, `stumble` and `stumble_up` one-shots;
    - the cake out after 3 tasks, then his pacing out his way to her chair and back to his routine, nobody gathering;
    - the task on the list, its name and hint, the key task at the bottom of the screen, not counted by `all_done()`;
    - five done with no rope across his way: the cake waits;
    - the footprints along his way, with the coil in his mouth;
    - tied between the picnic table's legs, not across his way: not ticked; untied, the coil's his again;
    - tied across his way: ticked once, and he goes to light it;
    - sprung by the low-poly man walking over it: the knot gives, and the task's back on the list with no second tick;
    - the miss: the song at her chair, their sight, the cake back on the table, the task not done;
    - tied across again: ticked again, and he comes again (11.6 s) with no wait;
    - the trip: all of them at her chair singing, his `stumble`, the knot giving;
    - the cake out of his hands, on the ground ahead, then on his face, unlit;
    - the beanie flying ahead, the men round him, the girl in her chair;
    - the raccoon's fetch, with a move key held the other way: he has it 3.5 s later at 30 fps, 3.6 s at 60 and 144;
    - the chase's start with nothing on the list, the camper's `stumble_up`, and the cake off his face onto the ground the right way up.
  - **What stays:** the men running after him, the chase out of the camp, the catch, the gate, no going back, and "To be continued".
  - **How it measures:** it ticks the camp's tasks one by one, and ties and unties the rope through real input (F onto the crate, E for the coil, E held at each place). To spring it, it puts the low-poly man walking on one side of the rope on one tick and the other side on the next.
- **`tests/test_trip_line.gd`** changes with it, from 18 checks to 20, passing at 30, 60 and 144 fps. New:
  - the picnic table's two north legs are places to tie at;
  - the camper trips with the cake only while he carries it to her (`can_trip` by his stage: not carrying it out of his tent to the table, yes carrying it lit to her, not taking it back).
- **Not broken on purpose.** That run (`can_trip` refusing the camper carrying the cake to her) was stopped before it finished, and the break was left in the checkout.
  - The revision below found the cake and trip line tests failing here from it ("never lets the camper trip while he carries the cake to her").
  - It's put back, and every run below is after that.
- **The whole list,** run on 8 Dec 2026 after it, in this checkout with the next revision's walk, run, carry and dance in it too, each at its count:
  - at 60 fps: the rig 76, pins 26, states 89, moth 22, moths 15, guide 11, bubble 87, camp 31, plan 22, tutorial 41, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, sound, tasks 48, tent 23, bear bag 44, and the asset, material, normal-map and config checks;
  - in real time: waves 15 and title;
  - at 30, 60 and 144 fps: cake 31, the trip line 20, huh 6, cooler 18, the mallet 21, the logs 11, solid props 10, chase anger 6, the speaker's stump 13, the chase lane 17, cones 43, the cone shader 93, edges 239, 238 and 238, and box scare 30;
  - `cost_effects` fails as at the baseline (3 of 4, the fire out).
  - The tests that read the task list (cones, tasks, tutorial) pass unchanged, so the build didn't stop on them.
- **In play:** I played it on 8 Dec 2026, from the developer menu's cake start with the campers unseeing: "It worked".
  - That start has the cake already on the table, so the camper's pacing out his way wasn't in it.
  - I first asked how to set it off ("how do i even trigger the cake thing ?"), and Claude Code walked me through it: the coil, the footprints, and the two ends tied across them.

---

### Revised 8 Dec 2026: the campers walk, run, carry and dance like people, and start, stop and turn like them

"For the human npcs the animations can u make them natural the way they walk feels every box like". Then, the same day: "the dancing animation as well", and, asked whether to smooth how they start, stop and turn too, "Yes, smooth them". As with the cake above, this comes after `e21bb3a` (22 Nov 2026). It's a named change to the campers' clips: `walk`, `run` and `dance` for all three figures (the fire keeper, a copy of the low-poly man, with him), and `carry` for the two men. It's a named change to their movement too: how they start, stop and turn (`camp_person.gd` `_go`).

**What was boxy,** measured on 7 Dec 2026 on the walk as keyed since 22 Oct 2026 (the three figures' walks came out alike, from `animate_chubby.py`'s one solver):
- **The knee** came down 22° bent as the heel landed, and only straightened late in the step.
- **The thigh hitched** as the foot left the ground: back, forward and back again, at every step.
- **The foot** hardly tipped up as it pushed off; the shin did all the bending.
- **The elbows** were still for half of every swing (28.5°), and **the head** never moved at all.

**Now** (`tools/blender/animate_chubby.py`: `NaturalGait`, `natural_pose`, `NATURAL_WALK`, `NATURAL_RUN`). The timing of each joint is taken from people's walking and jogging, and fitted to each figure's own legs:
- **The knee:** about 4° bent as the heel lands, 15–16° under the weight at an eighth of the step, nearly straight (5°) by 0.38 of it, 10° as the other heel lands, 40° as the toes leave, and 60° at its most, a third of the way into the swing. Then it opens out to about 7° just before the heel lands.
- **The thigh:** about 22° forward as the heel lands, back to −15° at the push, furthest forward (25°) at 0.62 of the swing, then back a little to land. No hitch.
- **The foot:** it rolls down off its heel (15° toes up as it lands, flat by a tenth of the step). The heel lifts from a third of the step, as far up as his legs need by the other heel's landing: 10° for the chubby man, 8° for the low-poly man, 6° for the girl. It tips up to about 40° as the toes leave, and the ankle flexes up to clear the toes mid-swing.
- **The pelvis** rides on the leg he stands on: its height on every frame is what puts that knee on its curve. So the bob comes out of the legs, 2.4–3.2 cm, lowest just after the heel lands and highest as he passes over the foot. His hips turn, dip and surge a little with each step.
- **The body:** his chest turns a beat after his hips; his head nods 1.5° with his steps and turns a little with his shoulders.
- **The arms:** the elbows bend and open all the way through the swing (10–30° on the chubby man and the girl, 8–28° on the low-poly man), the forearm and the hand a beat behind, a little across him going forward.
- **The run:** the knee 18° as the foot lands, 39° under the weight, 22° as the toes leave and 94° in the swing, the heel kicked up behind; the ankle flexes up as the foot comes through under him, so the toes clear the ground there.
- **The carry:** his walk's legs. The chubby man's arms are as they were, so the cake sits where it did (`cake_points`: held in his chest bone at (0.0003, −0.0143, 0.3398), as before) and `present`'s hands are unchanged. The low-poly man's arms are still solved to the log's hold.

**The dance** ("the dancing animation as well"), for all three figures (the fire keeper has it too):
- **What was stiff,** measured on 8 Dec 2026 on the dance as keyed since 23 Oct 2026 (`DANCE_BEFORE`, left in the script):
  - the knees bent and straightened on a plain wave, both alike;
  - the pelvis stayed midway between the feet, so the weight was never on either foot;
  - the hips popped to one side and then the other on alternate beats, not with the foot that stepped;
  - the head stayed level, looking the same way whatever the body did;
  - the arms swung on smooth waves with nothing following through, and the chest and the wrists never turned.
- **Now** (`natural_dance_pose`, `NATURAL_DANCE`): the same step-touch on the same beats. The right foot steps out to the right on beat 1, the left closes up and touches on 2, the left steps back out on 3, and the right closes and touches on 4. Each keeps their own arms: the chubby man's forearms swinging in turn, the low-poly man's right fist punching up on every beat, the girl's hands up over her head.
  - **The bounce** drops fast into each beat, lowest just after it, and rises slowly to its top at 0.7 of the beat: 3.5 cm on the chubby man, 4 cm on the low-poly man and 3 cm on the girl. The knee they stand on gives with it (34–49° on the chubby man).
  - **The weight** goes over onto the foot that steps, from a quarter of a beat before it lands to 0.3 of a beat after. The pelvis is carried 3 cm past that foot, that hip pops up, and it stays there while the other foot touches. From side to side the pelvis travels 22 cm on the chubby man, 24 cm on the low-poly man and 21 cm on the girl.
  - **The feet:** the one that steps lands on its ball, its heel down on the beat. The one that touches lifts its heel 12° as the weight leaves it, comes in by the other, and taps its toes down on the beat, its heel up 18°.
  - **The body:** the hips turn the touching leg forward, and the shoulders turn against them a little after (0.06 of a beat). The body dips forward 2° on each beat, the chest 1.5° more.
  - **The head** nods down a moment after the beat (0.08 of a beat), tips against the body's travel from side to side, and turns half as far as the shoulders.
  - **The arms** swing out a little against the body's travel. The elbows' pump comes 0.08 of a beat after the beat, and the wrists' flick (6°) 0.14 after.
- **Every beat is where it was:** frames 0, 16, 32 and 48 of its 64 (2.56 s at 25 fps), since the game keeps the dancers on the music's beat (`campsite.gd` `_keep_the_beat`). The men's sway at the pizza and in the song is the same clip at 0.4 of its rate.

**How they start, stop and turn** (`scripts/camp_person.gd` `_go`), asked whether to smooth them too: "Yes, smooth them".
- **What was wrong:** they went at full speed from their first step and stopped dead. They turned at 6 rad/s (`TURN`) while already walking the new way, so at a corner of their way they slid sideways, or even backwards, for a moment. In a scratch capture of 90 s of free play at 25 fps, the fire keeper went up to 159° off the way he faced (67 frames over 30°), the low-poly man 86°, the girl 52° and the camper 13°.
- **Setting off:** from standing they speed up to their full speed over 0.15 s (`GO_UP`), their clip speeding up with them.
- **Turning as they go:** they turn at 10 rad/s (`GO_TURN`) and step no more than 20° off the way they face (`GO_CRAB`). The further round they have to turn, the slower they go. From 100° round (`GO_PIVOT`) they turn where they stand first, their clip at 0.45 of its rate (`GO_CLIP`).
- **Stopping:** they slow over 0.2 s (`GO_DOWN`), coming into where they're going at 0.4 of their speed (`GO_SETTLE`). Each place they walk to has its own "near enough" (`_go`'s `arrive`, where its caller stops them), so they ease into that. Chasing him, they don't slow down at all.
- **The fire keeper** turns for where he goes next in the last 0.4 s of each job at the fire (`TEND_TURN`): setting the pot back up, lifting a log, lobbing it on. So he sets off facing his way.
- **At a job,** they still turn at `TURN`, as before.
- **Measured** in the same capture, run again: none of them goes more than 20° off the way they face (the keeper, the low-poly man and the girl 20°, the camper 15°). Setting off, their speed climbs over about four frames (0.12, 0.24, 0.49 m/s and on). Their last frame before they stop is at 0.53–0.85 m/s, where it was their full speed, 1.1–1.32 m/s.
- **One step is as it was:** at the woodpile the keeper comes to 0.3 m from his place, stands for a tick, and steps the last of the way in at 0.8 m/s as he starts to lift (since 28 Nov 2026). He now comes into it at about 0.53 m/s, not 1.32.
- **What it does to the timings:** a log now takes the keeper 8.95 s at 60 fps (the fire test's log times: 12.87, 21.82, 30.77 and 40.12 s), where it took 8.75–8.77 s. The fire test's "about 8 s" allows 6.5 to 9.5 s from the second log to the third, so it has 0.55 s to spare. The third to the fourth, which it doesn't check, took 9.35 s. In the chase lane's test, the man who goes round by the paddock's gate catches him 4.3 s on, where it was 4.1 s.
- **`tests/test_chase_anger.gd` changes how it stages one check,** with its count (6) and expected values as they were. "Seen out past the chase's range" put him 1.5 m past the range, straight out in front of the camper, where a row of low things on the ground hid him. The camper saw him only through a gap, as he slid off sideways at full speed on his first tick. Turning before he steps, he never saw him there, so 3 of the 6 checks failed at 30, 60 and 144 fps. Now the test puts him where the camper does see him past the range: a step to the side or a little nearer, 1.0 m past it here. If there's nowhere, the check fails as not staged.

**What doesn't change:**
- each clip's length and frames: `walk` 28 frames (1.12 s), `run` 16 (0.64 s), `carry` 28 (1.12 s), `dance` 64 (2.56 s), at 25 fps;
- each figure's steps, so the speeds the game plays them at (`campsite.gd` `CAMPER_SPEEDS`, `MAN_SPEEDS`, `GIRL_SPEEDS`);
- their loop modes (`LOOP_LINEAR`, in each `.glb.import`);
- every other clip, key for key;
- where the campers go and when: their routines, their reactions and their full speeds;
- every test's expected value.

**How it's built:**
- `animate_chubby.py`'s `cycle_pose` hands a gait with `natural` set to `natural_pose`, and `dance_pose` a dance with `natural` set to `natural_dance_pose`. The old walk, run and dance stay in the script (`WALK_BEFORE`, `RUN_BEFORE`, `DANCE_BEFORE`), to compare.
- `animate_lowpoly_man.py` and `animate_simple_girl.py` take the natural numbers over their own steps, sway and arms, as the chubby man does. Each gives its own elbow, and keeps its own dance's arms.
- Re-keyed alone (`CHUBBY_ONLY`, `LOWPOLY_MAN_ONLY`, `SIMPLE_GIRL_ONLY`: `walk,run,carry`, the girl's `walk,run`; then `dance`) on one thread (`-t 1`). Each `.glb` came out byte-identical every time it was built (two or three times each). The `.blend` files don't: they differ from build to build, even from the same starting copy, so the `.glb` is the fingerprint.
- **The files** (SHA-256):
  - `chubby_boy.glb` `2579659a7dc267ef68eafe74ce2a71d79371fca009db1a7fd784575d21626ae9` (3,610,600 bytes), `chubby_boy.blend` `e6fc3f8398418dadee9862aedec843311524a6117c951905176d3e594ff1e83a`;
  - `lowpoly_man.glb` `4453eb40a31b7dc8fefbd7edb01cfa83c714f927bb823dcd21949e2ecb3b1437` (4,044,948 bytes), `lowpoly_man.blend` `785fa324a83d15410c147e67b507110aec88dad82eda322e250a1f4b298eb317`;
  - `simple_girl.glb` `66afa5b5015e46a5615c384928ba77655dc0c17991b1768298fe1ce62d1b188b` (3,123,516 bytes), `simple_girl.blend` `6c7cc4bc1505ab9a6852478bb3924c784243ede56f48ca316c478e6d7f3db105`.
- **Played only by `camp_person.gd`,** each camper's player's one authority, as before.

**Checked:**
- **The legs reach their marks** on every frame of all four clips: no limb falls short of its target (0.0 mm).
- **The feet in the air** never go into the ground, nor does any shoe in the dance (the lowest at 0.0 mm). While building the walk, a heel dipped 2 mm into the ground just before landing; lifting the heel from a third of the step (it was 0.40) fixed it.
- **The hands:** measured on each figure's deformed mesh on every frame, the forearms and hands don't go into the torso, hips or thighs: 0.8 mm at most, on one frame of the chubby man's walk, and 0 elsewhere, in the dance too. The old clips measured 0. (The same measure finds the chubby man's hands 4–6 cm into his thighs in `bend`, where they rest on his knees.)
- **In Godot,** each figure's `.glb` before against after, loaded clip by clip: every other clip is the same to the last bit (0.0 in any component). Against the originals, leaving out the three gait clips, that's 14,104 keys on the chubby man, 13,999 on the low-poly man and 11,952 on the girl. Against the walk's files, leaving out the dance, it's 14,515, 14,480 and 11,768. The four clips keep their lengths, and their loop modes after the import. The dance's chest and wrists now turn (19 tracks after the import, where it had 16).
- **Side on, every second frame,** before and after: `design/campers_walk_before_after.png` (each figure's old walk above its new). **From the front, every fourth frame:** `design/campers_dance_before_after.png` (each figure's old dance above its new, the whole loop).
- **The tests,** run on 8 Dec 2026 in a worktree of `d01b26e`:
  - **With this change alone:** the whole list, every test at its count, each with the same expected values. That's at 60 fps camp 31, tasks 48, tutorial 41, fire 25, sound, bubble 87, plan 22, tent 23, bear bag 44, pizza 21, leaf burst 37, smoke 20 and 8, the guide 11, moths 15, the jump's states 89 and pins 26, and the asset and material checks; in real time, waves 15 and title; and at 30, 60 and 144 fps cones 43, the cone shader 93, the keeper's logs 11 (the log on his palms all the way as he carries it), the speaker's stump 13 (the low-poly man carrying it), box scare 30 (the box carried to a tent), cake 30, the trip line 18, the chase lane 17, chase anger 6 (staged as above), the mallet 21, the cooler 18, huh 6 and solid props 10. `cost_effects` fails as at the baseline (3 of 4, the fire out).
  - **With the other session's work in progress in this checkout too** (the rope across his way): the same list, every test at its count but two. The cake test (31 checks) and the trip line (20) fail at 30, 60 and 144 fps, from the rope work's own `can_trip()` in this checkout, which never lets the camper trip while he carries the cake to her. The cake test's trip and the two checks after it fail, and it never reaches its result; the trip line fails its one check of `can_trip()` then. The cake test's own run in this checkout at 60 fps, before this change was in it, failed the same three checks. With `can_trip()` letting him trip then (`carrying_to_her()`, a scratch change, not kept), both pass with this change: cake 31 at 30 and 60 fps, the trip line 20 at 60 and 144. Since then the rope work's own `can_trip()` is back in this checkout, and both pass here (see "Then", below).
  - **Not run:** the rig read-back, the jump's edges, the moth's flutter, the normal-map calibration and the effects' configs. This change touches nothing they load.
- **Not yet seen** at the game camera in play: the walk, the dance, and how they set off, stop and turn. That's for my eyes.

**Then** (8 Dec 2026): "now when they are looking areound as well that animation". It's a named change to two more of the campers' clips, a new `look_about` and `confused`, for all three figures (the fire keeper too), and to how they look about at a noise (`camp_person.gd` `_investigate`).

**What was stiff,** in the two places they look about:
- **Wondering about a noise** (INVESTIGATE), they stood in `guard` (the girl in `cower`: arms out in front, "stay back"). The game turned the whole of them 50° each way on a sine (`LOOK_SWING`), feet and all.
- **Confused** once he's got away (SEARCH, and the camper looking for his lost mallet, LOOK), only the head turned, 40° each way, as asked on 10 Nov 2026 ("only the head should look around"). Nothing else moved in its 3 s: not the hips, the chest or the free arm, nor a breath.

**`look_about`** (new; `tools/blender/animate_chubby.py` `look_about_clip`, `LOOK`), as they look about at a noise:
- **Its timing:** 75 frames at 25 fps (3 s, the game's `LOOK_TIME`), looping, `LOOP_LINEAR` in each `.glb.import`'s per-animation settings.
- **The looks:** standing at ease, facing the noise, they look to their left (48°), peer, glance back a little (to 42°), look across to their right (50°), peer, glance back (to 44°), and look ahead again. Each look is a quick, smooth turn into a hold, at most 214°/s.
- **The head leads.** The body comes round after it, a fifth as far (up to 10°), the chest taking a share of that, and the hips a little after, the feet planted. The neck takes half of the rest of the turn.
- **Peering:** the head dips in each hold and comes up a little as it turns, tipping into the look, and they lean in a little.
- **The weight** goes over onto the foot on the side they look to, that hip up: 1.2 cm each way. They breathe in and out once a loop.
- **The arms** hang loose, swinging a little behind the body as it turns. The girl's are up at her chest, wary, and she's a little hunched (her `REACT`'s `look_wary`).

**`confused`, made natural** (`confused_clip`, `CONFUSED_LOOK`; the old one is kept as `confused_before_clip`, to compare):
- **As before:** 75 frames (3 s), looping; the right hand scratching; the head looking 40° each way, from frame 14 and from frame 46, with its tilt into the hand.
- **Now:** the head glances back a little in each hold (to 36°) and dips to peer. The chest follows each look a touch (4.8° at most), with the hips and feet still, so it's still the head that looks about.
- **And:** a breath, the weight's shift (0.5 cm each way), the free arm loose, and the scratching easing off as the head turns (`rub_turning`).

**In the game** (`scripts/camp_person.gd` `_investigate`):
- **Turning to the noise,** while it's more than 0.6 rad (34°) round (`HUH_STEP`), they step round in their walk at 0.45 of its rate (`GO_CLIP`), as when they turn where they stand to set off. Nearer, they stand at ease in `look_about`'s first frame. Before, they turned in `guard` or `cower`, their feet sliding.
- **Looking about,** they play `look_about`, still turning to face the noise, and their eyes look where the head does (`_head_turn()`), as when they're confused. So their sight sweeps 50° to their right and 48° to their left of the noise, where the whole of them swung 50° each way.
- **The loop modes move into the import settings.** `_ready` set `confused` to loop in code since 10 Nov 2026, as no `.glb.import` listed it, and CLAUDE.md's ownership rule doesn't allow that. The line goes: `confused` and `look_about` loop from each `.glb.import`, as the figures' other loops do. That settles what the cake's revision of 7 Dec found in passing, the chubby man's `confused` imported as `LOOP_NONE`.
- **What doesn't change:**
  - when they look about, and for how long (`LOOK_TIME`);
  - the "?" and the "huh?";
  - the men walking over to where the noise came from;
  - how far they see, and a fright on seeing him.
  - A figure without `look_about` would look about as before; all three have it.

**How it's built:**
- `keyed_pose` turns the chest and the neck about the vertical too, when a clip's keys name them (`chest_y`, `neck_y`). No other clip names them.
- `animate_simple_girl.py` gives her `look_wary` and lists `look_about`. `animate_lowpoly_man.py` takes it from `animate_chubby.py`'s `REACT_CLIPS`.
- Re-keyed alone (`CHUBBY_ONLY`, `LOWPOLY_MAN_ONLY`, `SIMPLE_GIRL_ONLY` set to `confused,look_about`) on one thread (`-t 1`). Built twice, each `.glb` came out byte-identical.
- **The files** (SHA-256):
  - `chubby_boy.glb` `b5c32be238255d911f01105adcefd28bf9b789a1b9a88f3ac78de98155a1762c` (3,684,472 bytes), `chubby_boy.blend` `c420682ad471ed40b9ff6183a59dc3cae435b7b6e52aaf746bc0d69d25955049`;
  - `lowpoly_man.glb` `bdcca27ecd66bbc3d0f9e365897c0b1cefd716297f7746dc40ee8e9fd51c65da` (4,116,732 bytes), `lowpoly_man.blend` `7673e7b52998ab2f77ef0ebf259ec9175cda9c64b37167101e893167f9be096f`;
  - `simple_girl.glb` `06cdd8d31f66e00da6640b8b4ed98e92071716939e50104b6cd3d1078eb0b46f` (3,200,388 bytes), `simple_girl.blend` `ef83b8688303a311e719a883454d32f08ba5b371cd8b889f3c6f003927fc9a11`.
- **Played only by `camp_person.gd`,** as before.

**Checked:**
- **The feet stay planted and the scratching hand reaches its mark** on every frame of both clips, on all three: no limb falls short of its target (0.0 mm).
- **The hands,** measured on each figure's deformed mesh on every frame:
  - in `look_about` they don't go into the body (0.0 mm). The chubby man's right forearm first went 6.7 mm into his hip near the loop's end; holding the loose arms out 6°, not 3°, fixed it;
  - in `confused`, the same for the chubby man and the girl. The low-poly man's scratching forearm goes 25.7 mm into his shoulder, where the old clip's went 28.8 mm.
- **In Godot,** each figure's `.glb` before against after, clip by clip: every other clip is the same to the last bit (0.0 in any component). That's 15 clips and 14,541 keys on the chubby man, 14 and 14,506 on the low-poly man, and 10 and 11,794 on the girl.
- **From an empty import cache** (`--import` in a worktree with no `.godot/`): on all three, `confused` and `look_about` read 3.0 s and `LOOP_LINEAR`, with 19 tracks each.
- **Before and after,** at the game camera's angle, every fifth frame of a whole loop:
  - `design/campers_look_before_after.png`: each figure's old look about, the whole of them turning in `guard` or `cower`, above `look_about`;
  - `design/campers_confused_before_after.png`: each figure's old `confused` above its new.
- **The tests,** run on 8 Dec 2026 in a worktree of `d01b26e` holding this checkout's changes (the rope across his way, the walk and the dance, and the look). The whole list passes, every test at its count, each with the same expected values:
  - at 60 fps: the rig 76, pins 26, states 89, moth 22, moths 15, guide 11, sound, bubble 87, camp 31, tasks 48, plan 22, tutorial 41, fire 25, leaf burst 37, smoke 20 and 8, pizza 21, and the asset, material, normal-map and config checks;
  - in real time: waves 15 and title;
  - at 30, 60 and 144 fps: cones 43, the cone shader 93, edges 239, 238 and 238, huh 6, cake 31, the trip line 20, the cooler 18, the mallet 21, the keeper's logs 11, solid props 10, chase anger 6, the speaker's stump 13, the chase lane 17, box scare 30, tent 23 and bear bag 44.
  - `cost_effects` fails as at the baseline (3 of 4, the fire out).
  - **Pizza at 30 fps,** which the list doesn't ask for, fails 2 of its 21 checks. Let go of, the cloth reads 1 mm further on, and a slice isn't back in its box, with him still eating. It fails the same two at `d01b26e`, before any of the campers' work, so they aren't this change's. At 60 and 144 fps it passes.
- **Not yet seen** at the game camera in play: the look about at a noise, and the head-scratch. That's for my eyes.

(Drafted by Claude Code on 8 Dec 2026 from my words above. The joints' timings and the dance's, the looks' angles and timings, the movement's numbers, every measurement and the way they're built are Claude Code's. The looks, `look_about` and the natural `confused`, were kept by me on 9 Dec 2026, asked whether to keep them: "Keep them".)

---

### Revised 8 Dec 2026: the rope's own task comes off the list

"the tasks names need updates now intro humans to ground needs to be removed now with cake its two times no ?" As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What was doubled:** since the rope across his way (7 Dec 2026), the crate's rope ticked two tasks.
- **Introduce a camper to the ground** (id `trip`): ticked by anyone's first trip over it.
- **Give the birthday cake a crash landing:** ticked as it's tied across the camper's way.
- So the one rope did both. A trip by anyone else ticked the first and undid the second.

**Now** (`scripts/camp_tasks.gd`, `scripts/camp_trip.gd`):
- **Introduce a camper to the ground comes off the list.** The TO DO list has nine tasks now, eight of them the camp's.
- **The rope stays,** for the cake: the coil, the places to tie at, and the line. Anyone who walks into it still goes over, heard 8 m round, and the second knot gives.
- **A trip ticks nothing now.** The cake's task is ticked as the rope's tied across his way, as since 7 Dec 2026.
- **This replaces** two lines of the rope revision above:
  - "The rope's own task, Introduce a camper to the ground, is ticked by its first trip as ever, whoever that is";
  - and, in its Built section, "it ticks Introduce a camper to the ground if that isn't done yet".
- **The cake** still comes out after 3 of the camp's tasks, now 3 of eight.
- **No other task's name or hint changes.**

**The tests:** expected values changing with this revision, each count staying as it was.
- **The task lists:** `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/tutorial_test.gd` expect theirs without `trip`.
- **Every task done:** `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/sound_test.gd` no longer tick `trip` on their way there. Two checks' names follow:
  - "All nine done" becomes "All eight done";
  - "All ten tasks done" becomes "All nine tasks done".
- **`tests/test_trip_line.gd`:**
  - "the task is on the camp's list, its name 4 to 7 words and its hint 5 at most" becomes "the rope has no task of its own on the list";
  - its fall check no longer asks that the task's done.
- **Run on 8 Dec 2026 after this change,** each at its count:
  - at 60 fps: tasks 48, tutorial 41, sound, plan 22, camp 31 and cake 31;
  - at 30, 60 and 144 fps: the trip line 20 and cones 43.
- **Not yet seen** in play: the TO DO page without it. That's for my eyes.

(Drafted by Claude Code on 8 Dec 2026 from my words above.)

---

### Revised 8 Dec 2026: the box task is "A box full of scares"

"update the box task - to be 'a box full of scares'". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).
- **Its name** (`scripts/camp_tasks.gd`, id `scare`) is "A box full of scares" (5 words), in place of "Scare a camper off their feet" (since 30 Nov 2026). The capital A is Claude Code's, as the list's other names have one.
- **What doesn't change:** its hint ("Rustle the box, then pounce."), the task itself, and every other name.
- **The tests:** `tests/test_box_scare.gd`'s task check expects the new name, its count staying at 30. Run on 8 Dec 2026 after the change, each at its count at 60 fps: box scare 30 and plan 22, which times the writing from each task's own name.
- **Not yet seen** in play: the TO DO page with it. That's for my eyes.

(Drafted by Claude Code on 8 Dec 2026 from my words above.)

---

### Revised 8 Dec 2026: the pizza task's name says pizza

"update the task name for pizza should be there", then "pizza". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).
- **Its name** (`scripts/camp_tasks.gd`, id `pizza`) is "Snatch a pizza slice, act natural" (6 words), in place of "Snatch a slice, act natural" (since 30 Nov 2026). Keeping the rest of the old name is Claude Code's.
- **It fits on its line:** at 33 letters it's shorter than the list's longest, "Free the marshmallows from backpack jail" (40), which takes 495 of the page's 535 px.
- **What doesn't change:** its hint ("Pull the cloth, then eat."), the task itself, and every other name.
- **The tests:** `tests/test_pizza_task.gd`'s task check expects the new name, its count staying at 21. Run on 8 Dec 2026 after the change, each at its count at 60 fps: pizza 21 and plan 22, which times the writing from each task's own name.
- **Not yet seen** in play: the TO DO page with it. That's for my eyes.

(Drafted by Claude Code on 8 Dec 2026 from my words above.)

---

### Revised 8 Dec 2026: the camp's food his to eat, and the bucket by the woodpile gone

"all the food items should be eatable apart from the cake also remove the water bucket near the logs". Then, asked about the marshmallow bag and the donut, which the first build left as they were: "Yes, both". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What wasn't his to eat:**
- **the three s'mores** on the log seat by the camper's roasting place: each a model standing there, nothing he could take;
- **the donut** on the party table, by the laptop: out of his reach up there (0.742 m);
- **the bag of marshmallows** from the camper's backpack: loot, his to carry off in his jaws, and its task ticked once it's in his stash;
- **with the camping pack, the loaf and the apple** on the picnic table's north end: since 29 Nov 2026 his to pick up and drop, as the pack's other small things are, but not to eat.
- **What he could eat already:** the tutorial's marshmallow, the cooler's fish, the bear bag's treats and the pizza.

**Now** (`scripts/camp_food.gd`, new):
- **Picking it up:** each is his to pick up in his jaws with E and carry about, as loot is, and a tap of E drops it again.
  - The s'mores and the donut are light loose bodies (0.25 kg, their box at least 0.14 m across), solid to him alone (`player.gd` `PROP_LAYER`), as the pack's small things are. The people pass through them.
  - They're his to pick up only once the camp's tasks are on the list, so they don't get in the tutorial's way on its log.
- **Eating it,** as the cooler's fish: with it in his jaws, standing still on his feet, out of hiding, where nobody's seen him for 1 s, the E shows over him.
  - **A tap** of E still drops it (`interactable.gd` `TAP_TIME`, 0.25 s, new: a tap at a job with `tap` set).
  - **Held,** he sits up with it in his paws and eats it in 3 bites over 2.4 s, smaller after each.
  - **Once he's started on it,** it's his snack (`player.gd` `hand_over`, new: out of his jaws as a thing he holds, with no toss). Let go of E, and it's back in his mouth, smaller, and no longer his to drop. Held on, it's gone for good.
  - **Seen or moving,** E drops it, as ever.
- **Caught with it in his jaws,** before he's started on it, he drops it as he drops anything he holds: the bag's snatched back, as ever, and nobody carries the others back. Caught once he's started on it, he keeps it, as the fish.
- **The donut moves** to the other log seat, by the fire's south side, 0.3 m along it from its middle (`campsite.gd` `DONUT_ON`). The kettle and the mug are on its other half.
- **The s'mores** stand on their log's top (0.34 m up) as bodies. Before, each model's middle was 0.33 m up.
- **The bag:** once he's started on it, it's gone from the camp for good, the backpack left open, and if its task wasn't done, that's it done (`camp_puzzles.gd` `bag_eaten`), as getting it home would. Getting it home still does it, too.
- **The loaf and the apple** stay the pack's loose things, picked up and dropped as before, and now his to eat (`camp_dressing.gd` FOOD).
- **None of them twinkles,** and only the bag has a task.

**The bucket:** the wooden bucket by the woodpile comes out (`camp_dressing.gd`). It stood 3.3 m east and 3.4 m south of the fire, solid to him since 29 Nov 2026. The dressing is now 68 props, from 25 of the pack's models.

**Not food here:** the cans in the cooler, the mugs, the kettle and the open tin can.

**Named changes:**
- his eating the s'mores, the donut, the marshmallow bag, the loaf and the apple, and a tap of E dropping them;
- the s'mores as bodies on their log, and the donut moved to the other log seat;
- the bag's task done by eating it, too;
- the bucket gone.

No clip is new or changed: he eats them as the fish, with the clips and the eating IK he has.

**The tests:**
- **`tests/test_camp_food.gd`** (new), 16 checks through real input, passing at 30, 60 and 144 fps with the pack on disk:
  - the food: three s'mores, the donut, the marshmallow bag, the loaf and the apple, and no cake among them; the s'mores and the donut loose on `PROP_LAYER`, nobody's loot;
  - before the camp's tasks are on the list, a s'more isn't his to pick up; then it is;
  - left alone for 2 s, the s'mores and the donut stay on their logs, the donut 0.3 m from the other log seat's middle;
  - E picks a s'more up in his jaws;
  - seen just now, he can't eat it: E drops it, as ever;
  - unseen and still, a tap of E still drops it;
  - held, he sits up and eats it from his paws, and it's his snack now;
  - let go part way, it's back in his mouth at 0.53 of its size, and a tap doesn't drop it now;
  - held on, it's eaten and gone;
  - the donut picked up off its log seat and eaten;
  - the backpack unzipped, the bag picked up and eaten: it's gone, the backpack left open, and its task's done (it wasn't before, at the "free" start);
  - the loaf isn't his from the ground at its table's end, 0.64 m under it; up on the table, he picks it up and eats it there;
  - the wooden bucket by the woodpile is gone.
  - Without the pack, it would check all but the loaf and the bucket. That wasn't run: moving the pack aside would break the other session's runs in this checkout.
- **Broken on purpose, for one run each at 60 fps:**
  - with the height rule off for the things built here (`UP_THERE` 5 m), in the first build, the loaf's "not from the ground" check failed;
  - with the tap's drop taken out, "a tap of E still drops it" fails.
- **`tests/test_solid_props.gd`** changes how it measures, its count staying at 10 and its expected values as they were:
  - "walking at the wooden bucket, he's stopped at it" becomes "walking at a split log by the woodpile, he's stopped at it, and no bucket there". He's stopped 0.51 m from its middle. It walks him in from the south, since from the east the other split log is in the way;
  - its count of the pack's small things is 13, as before.
  - It passes at 30, 60 and 144 fps.
- **The other tests,** run after this change, each at its count at 60 fps: camp 31, tasks 48 (the bag carried home and dropped in his stash, as before), tutorial 41, bubble 87, sound, cones 43, bear bag 44, the cooler 18, cake 31, the trip line 20, pizza 21, the keeper's logs 11, the guide 11, fire 25, the speaker's stump 13 and the mallet 21.

**Not yet seen** at the game camera in play: picking them up, eating them, the donut on its log seat, and the woodpile without the bucket. That's for my eyes.

(Drafted by Claude Code on 8 Dec 2026 from my words above. Which things count as food, the tap and the hold, the donut's new place and eating the bag ticking its task are Claude Code's. A first build the same day had him take them as the bear bag's treats are, E held at them, with the loaf and the apple no longer dropped; it was changed for this before I'd played it, once the bag was to be eaten too.)

---

### Revised 9 Dec 2026: the bear bag on her head is the task; her chair in line with it

"also the bear bag on above the tree can we have the girls chair right infront of the bear bag ? The chair should be in line with the bag so the user is able to drag in a strigh line and the girl entually sits underneath the bag for us to drop it down on her head and that needs to be the task rather than get the food from the bag and even if the user just drops the bag down they would be alerted and chase him away but tie it back up and the task wont be completed until it is dropped on her head". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**Her chair** (`scripts/camp_chair.gd` `PLACE`):
- **Where it stands:** right in front of the bag, on the line from under the bag to the fire. Its middle is 2.42 m east and 1.54 m north of the fire, 1.5 m from under the bag.
- **Which way it faces:** the fire, as ever ("facing the fire ofc", 24 Nov 2026). So its back is to the bag.
- **The drag:** he takes it by its back and pulls it straight back, and it's under the bag.
- **Before:** since 29 Nov 2026 it stood behind the speaker, 4.1 m from under the bag, and the way there went round the string lights' middle pole.
- **She sits there** at her sit step, as she sits wherever it stands. The ground there was already clear of the forest's small things (the first of `campsite.gd`'s `CLEARINGS`).

**The task** (`scripts/camp_bear_bag.gd`):
- **It's done as the bag lands on her head** (`_land`), with its coin and its scrap.
- **Taking a treat no longer ticks it.** The treats still spill out, and each is still his to take and eat, as the cooler's fish.
- **Landing on anyone else's head:** it bursts and they take fright, as before. It doesn't tick the task.
- **The task's name and hint stay:** "Make the bear bag rain snacks", "Drag her chair beneath it.".

**Dropped on nobody:**
- **It lands shut, as before.** Nothing comes out, and it doesn't tick the task.
- **They're all alerted** (`camp_person.gd` `alert`, as when a tent comes down). The girl takes fright and flees, as she does.
- **The men go after him** (`chase_next`).
- **Up its tree:** they can't see him up there. So for 8 s while he stays up it (`SEEN_UP`), they know where he is (`campsite.gd` `saw`). That's long enough for them to get to its foot.
- **At its foot:** they shoo up at him for 4 s, then give up on him up there, as up any tree (`camp_person.gd` SHOO, `TREED_TIME`).
- **Down on the ground:** they chase him as ever.
- **Then the camper ties it back up,** once he's at his routine, as before (`camp_person.gd` HANG).
- **Without the 8 s:** the men's chase loses him 2.5 s after the alert (`LOSE`), before most of them reach the tree. They were confused instead.

**Named changes:**
- her chair's place;
- what ticks the task;
- the campers' reaction to the bag landing on nobody: their alert and the men's chase, reactions they have, with one new cause.

No clip is new or changed.

**The tests:**
- **`scripts/bear_bag_test.gd`** changes with this revision, from 44 checks to 51, through real input. It passes at 30, 60 and 144 fps (`--bearbag-test`, with 300 s).
  - **New at the start:** her chair stands in front of the bag, in line with it, its back to it. Measured: 1.50 m off, 0.2° round.
  - **Dropped on nobody moves to the start,** while the task's still to do. "On nobody, it lands shut: nothing comes out" now also asks that it's not the task. Six checks are new:
    - chewed through over nobody;
    - they're all alerted;
    - all three men come after him;
    - the first of them to get to the tree's foot shoos up at him;
    - then they give up on him up there;
    - calm, the camper ties it back up, its three treats in it, and the task's still to do.
  - **The drag:** "dragged across the camp (4.1 m), it stands under the bag" becomes "pulled straight back (1.5 m), it stands under the bag". One way is held all the way, never steered. Measured: 0.02 m off the line at most, and 0.06 m from under the bag.
  - **The landing on her:**
    - "chewed through over her" also asks that the task isn't done yet;
    - new: "on her head: that's the task".
  - **The treats:** "not done yet: the task waits for a treat" goes. "E held takes it in his mouth, and that's the task" becomes "… (the task done already)", with the same expected value.
  - **How it measures:** it stands him facing the trunk before he walks at it to climb. The first climb now comes straight after a check that leaves him facing away from it. Without this, he turned as he walked, slid round the trunk and never pushed into it.
- **Broken on purpose, for one run at 60 fps:** with `SEEN_UP` at 0, the shoo and the give-up checks fail. The men's chase lost him before any of them got to the tree.
- **The other tests,** run after this change, each at its count at 60 fps:
  - tasks 48, camp 31, tutorial 41, cones 43 and the cone shader 93;
  - cake 31, the trip line 20, box scare 30, chase anger 6 and huh 6;
  - solid props 10, the camp's food 16, fire 25, sound, the speaker's stump 13, the mallet 21, the keeper's logs 11, pizza 21 and the cooler 18;
  - plan 22, bubble 87 and tent 23.
- **Not yet seen** at the game camera in play: the chair's new place, the pull, the drop on her, and the men coming to the tree. That's for my eyes.

(Drafted by Claude Code on 9 Dec 2026 from my words above. The chair's distance from the bag, the 8 s and reading "chase him away" as the men going after him to the tree's foot are Claude Code's.)

**Then** (9 Dec 2026): "the chair doesnt need to be exactly below the the hit box is a bit too strict".
- **The reach** (`camp_bear_bag.gd` `BONK_REACH`): it lands on whoever's head is within 1 m of its line down as it falls. It was 0.4 m (since 28 Nov 2026), so her chair had to be within about 0.35 m of right under it.
- **It swings onto her head as it falls** (`_aim`). From where it was cut, it moves over onto the head it's falling for, all the way there by the time it's down to it, easing in and out. Without that, from 1 m off it would stop in the air beside her.
- **Whose head:** the nearest within the reach, under it. On anyone else's, it's as before: it bursts, they take fright, and it isn't the task.
- **What doesn't change:** the twinkle under the bag while he has her chair, the drop on nobody, and the task.

**Then** (9 Dec 2026): "there should be a enough animation of something busting on her head than the normal drop of the bag", "currentrly u cant tell the difference".
- **What it was:** on her head it stopped, gave the same small squash it gives on the ground, and rolled off down her front in 0.3 s. The treats showed round it only once it lay on the ground.
- **Now, on someone's head** (`camp_bear_bag.gd` `_bonk`, `_burst`):
  - **it splats:** squashed flat on their head (1.33 times as wide and 0.45 as tall, `SPLAT`), burst open there. It sits there for 0.3 s (`BONK_HOLD`), riding their head as they flinch, then slides off down their front as before;
  - **its treats fly out of it** from their head, tumbling, in arcs that land them 0.55 s later (`FLING_TIME`) round them: 0.85 m out to either side, and 0.95 m in front (`FLING`);
  - **crumbs burst out:** 24 bits of cookie, chocolate and trail mix, 4.5 cm across (`CRUMBS`, `CRUMB_SIZE`), up and out all round. They fall, lie 0.8 s and are gone over 0.5 s;
  - **lines burst round their head:** the grab's white lines at 2.2 times their size (`thought_bubbles.gd` `burst_at`, `BONK_LINES`), gone in under half a second.
- **On nobody,** as before: it lands shut with its small squash, and nothing comes out.
- **What doesn't change:** her fright and her call, the thump, the task on her head, the treats his to take and eat, and the camper hanging it up again.
- **Presentation only,** but for where the treats land, which is game state, since they're his to take there. The crumbs have their own random numbers.
- **Seen** at the game camera, in a windowed run of the bear bag test at 30 fps (its frames not kept):
  - on her: the bag splatted on her head inside the lines, the treats and the crumbs flying out, then the bag sliding off as she gets up in fright;
  - on nobody: the bag lying shut on the ground.
  - In that run the crumbs were 3 cm and mostly dark, only specks on the ground at night. They're 4.5 cm and mostly pale now, and that hasn't been seen.
- **`scripts/bear_bag_test.gd`** changes with these two, from 51 checks to 55, through real input:
  - the second drag leaves her chair 0.6 m short of under the bag (`SHORT`), back toward where it stood;
  - "sitting, her head's under the bag" becomes "left 0.6 m short of under the bag, sitting, her head's {off} m off its line down: not right under it, but in its reach" (more than 0.4 m, under 1 m);
  - "it lands on her head, rolls off her and lands" also asks that it's swung onto her head by the time it's down to it (within 0.1 m);
  - new: on nobody, no burst: no crumbs, no lines, just its small squash;
  - new: on her head it splats flat, bursts open there and sits a beat (`BONK_HOLD`, within a tick) on her head before it slides off;
  - new: its three treats fly out of it from her head, the crumbs fly and the lines burst round her head;
  - new: the treats lie on the ground round where she sat (0.7–1.1 m from her), within 0.3 m of where they flew to;
  - how it measures: it watches the bag on her head tick by tick, and stands him at a treat from the side away from her chair, not the bag's.
  - It passes at 30, 60 and 144 fps (`--bearbag-test`, with 300 s). Left 0.6 m short, her head was 0.69 m off the bag's line down. The bag was on her head as it got there (0.00 m off). It sat there 19 ticks, within 0.04 m of her head (0.08 m at 30 fps, where it's moved twice a frame). The treats lay 0.06, 0.06 and 0.13 m from where they flew to.
- **Not yet seen** in play: the bag swinging onto her from off to one side, and the paler crumbs. That's for my eyes.

**Then** (9 Dec 2026): "also update the name of the task some sugeestion of the girls head".
- **Its name** (`scripts/camp_tasks.gd`, id `bearbag`) is "Crown her with the bear bag" (6 words), in place of "Make the bear bag rain snacks" (since 30 Nov 2026).
- **Its hint** stays "Drag her chair beneath it.".
- **It fits on its line:** at 27 letters it's shorter than the list's longest, "Free the marshmallows from backpack jail" (40).
- **The tests:** no test expects its name. Run after the change, each at its count at 60 fps: plan 22, which times the writing from each task's own name, and tasks 48 and tutorial 41, which read the list.
- **Not yet seen** in play: the TO DO page with it. That's for my eyes.

(Drafted by Claude Code on 9 Dec 2026 from my words above. The 1 m, the swing, the splat, the treats' flight, the crumbs, the lines and their numbers, and the task's new name, are Claude Code's.)

---

### Revised 9 Dec 2026: no bushes but the two to hide in

"removet the bushes u cant hide in". As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**What there was:**
- **In the camp,** five berry bushes from the camping pack (`camp_dressing.gd`, since 26 Nov 2026), at the camp's edges 10–12 m from the fire. They'd been solid since 27 Nov 2026, with their berries tucked onto their leaves.
- **By his tree,** four of the forest's bushes huddled behind the bench (`forest.gd` `_build_bench`), solid. They're the same bushes as the two he hides in.
- **The two to hide in:** the camp's bush (`campsite.gd` `BUSH`) and the second bush at its north edge (`BACK_BUSH`), each one of the forest's bushes.

**Now:**
- **The berry bushes come out** (`camp_dressing.gd`), and with them the code that tucked their berries (`TUCKED`, `_tucked`). The dressing is now 63 props, from 24 of the pack's models.
- **The bench's four bushes come out** (`forest.gd`). Each is still worked out (its turn, and which bush) and its place kept, as the tufts on the ways are, so nothing else in the forest moves.
  - **Checked:** built in a scratch worktree before and after, every one of the forest's other 34 batches (trees, rocks, stumps, mushrooms, tufts, leaves, reeds) is placed exactly as before. The bushes go from 309 to 305, which is the bench's four.
  - **Found on the way:** the first build drew only the turn, not which bush. That moved every tree and small thing placed after the bench, and two tests failed: the jump's pins (he ran into something and stopped dead from a run) and the chase lane (the walkways' way). With both numbers drawn, both pass.
- **The two to hide in stay,** as they were.
- **Nothing goes in their place.**

**What stays, for me to decide:** the hedge round the world's edge (`forest.gd` `_build_edge`). Its bushes are the same as the two he hides in, but it's the edge of the world: solid, with a wall behind it and the chase's farm gate in it. Without it, he'd be stopped at the edge by nothing he can see.

**Named changes:** the camp's look and the forest's, and with them where he and the campers are stopped and what they can see past. The berry bushes were solid on layer 1, so at the camp's edges the campers' walkways now go where the bushes stood, and their sight sees past where they stood.

**The tests:** every expected value is unchanged.
- Run on 9 Dec 2026 after this change and the bear bag's above, each at its count:
  - at 60 fps: camp 31, tasks 48, tutorial 41, the guide 11, cones 43, cake 31, the chase lane 17, solid props 10, leaf burst 37, the mallet 21, states 89, pins 26, the camp's food 16, the trip line 20, chase anger 6, huh 6, box scare 30, the cone shader 93, fire 25, sound, the speaker's stump 13, the keeper's logs 11, pizza 21, the cooler 18, plan 22, bubble 87, tent 23 and the bear bag 55;
  - the bear bag 55 at 30 and 144 fps too, and title in real time.
- **Not run:** the rig, the moth's, the effects' configs, the jump's edges, waves, `cost_effects`, and the tests above at 30 and 144 fps. The pack wasn't moved aside, as other sessions were running tests in this checkout.
- **Not yet seen** at the game camera in play: the camp's edges and the bench without them. That's for my eyes.

(Drafted by Claude Code on 9 Dec 2026 from my words above. Reading it as every bush but the two to hide in, and keeping the hedge, are Claude Code's.)

---

### Revised 9 Dec 2026: the tasks in a new order, the cake after all of them, and Happy Birthday

"make sure when the new game starts if the user does a tab to look at the tasks / todo listing it should only be "investigate the music" just reorder the sequence of the tasks casual tasks so : Also make sure all these tasks are finished for the final task ie. birthday cake to initiate also when that happens make sure only that task is listed in the todo listing also when it intiates the happy birthday music starts", with the eight in order. As with the cake above, this comes after `e21bb3a` (22 Nov 2026).

**At a new game** (`scripts/camp_tasks.gd` `shown()`):
- Tab shows only the first task. Its name stays "Sniff out the racket next door", the funny name since 30 Nov 2026 for what was "Investigate the music".
- **That was so already:** the camp's tasks are hidden until the tutorial reveals them (`revealed`, since 8 Nov 2026), and a new game builds a new list. `scripts/title_test.gd` now checks it.

**The order** (`camp_tasks.gd`), the camp's eight as I listed them:
1. Free the marshmallows from backpack jail (`marshmallows`)
2. Cancel the party's terrible playlist (`music`)
3. Snatch a pizza slice, act natural (`pizza`)
4. Go ice fishing in the cooler (`cooler`)
5. Send the hammer for a swim (`mallet`)
6. Turn a tent into a pancake (`tent`)
7. Crown her with the bear bag (`bearbag`)
8. A box full of scares (`scare`)
- **It's the list's order, not a lock:** each can still be done whenever, as before. Only the page's order changes.
- **What doesn't change:** the names, the hints, the ids and the tasks.

**The cake after all eight** (`scripts/camp_finale.gd` `_check_unlock`; `camp_tasks.gd` `camp_count()`):
- **When:** once every one of the camp's tasks is done. Till now it came out after 3 (`CAKE_OUT_AFTER`, kept, unused).
- **How:** the camper goes for it `FETCH_AFTER` (6 s) later, the next time he's at his routine, as before. From there it's as the rope revision of 7 Dec 2026 has it.
- **Undone first:** a tent pitched again puts its task back, quietly (since 29 Nov 2026). So the cake waits till that tent's down again.
- **The developer's cake start** (F1, `--dev-start=cake`) ticks all eight first (`main.gd` `CAKE_START_TASKS`; it ticked five).

**Only the cake's task on the list** (`camp_tasks.gd` `shown()`):
- Once its task is on the list, "Give the birthday cake a crash landing", it's all the page shows. That's as the cake's set down on the picnic table, as before (`add_finale`).
- **Till then,** while he fetches it, the page shows the eight crossed off.
- **After it:** the cake's task alone, crossed off once the rope's across his way, through the chase and the gate.

**Happy Birthday** (`design/music/make_happy_birthday.py`, new; `assets/audio/music/happy-birthday.wav`):
- **When it starts:** as the last of the eight is done. It takes over from the forest loop, from the speaker, from its start, and loops (`main.gd` `birthday_music`).
- **With the speaker down** just then, it waits paused and comes on as the speaker's set back up, as the forest loop would.
- **It plays on** through the cake, the song, the chase and the gate, till the level is loaded again.
- **There was no track,** so Claude Code wrote a script to build one from plain synthesised sounds, as `make_party_beat.py` builds the party's. No model made it. The tune, "Happy Birthday to You", is in the public domain; this is its melody alone, arranged here.
- **What it is:**
  - a music-box waltz in F: the tune on a bell-like pluck, an octave up (C5 to C6);
  - under it, a round bass on each bar's first beat and soft chords on its second and third (F, C7, C7, F, F, Bb, F with C7, F), a soft kick on the first and a quiet shaker on the other two.
- **On the forest loop's beat,** so the game keeps its time as it keeps the loop's (`campsite.gd` `_keep_the_beat`: the dancers, the speaker's thump and the sound waves):
  - 91.94 beats a minute, starting 50 ms before its first beat (`MUSIC_DOWNBEAT`), as the loop does;
  - 24 beats long (15.66 s), a multiple of the dance's 4 and the waves' 8, so they don't jump at the wrap;
  - it starts on the pickup ("Hap-py"), and its last "you" is held two beats into the next pickup;
  - each note's tail carries on round the loop's end into its start, so there's no click at the wrap.
- **How loud:** levelled to the forest loop's loudness (its RMS), never over -1 dBFS.
- **The file:** 48 kHz, 16-bit mono, 751,819 frames, with a loop marker over the whole file, as `forest-loop.wav` has. Its `.import` loops it (`edit/loop_mode` 2). It's the same every time it's made (its noise comes from a seeded generator).

**Named changes:**
- the list's order;
- the cake's unlock, after all eight;
- only the cake's task on the page once it's out;
- the camp's music once the cake's coming out.

No clip is new or changed.

**The tests:**
- **Expected values changing with this revision,** each count staying as it was: `scripts/cones_test.gd`, `scripts/tasks_test.gd` and `scripts/tutorial_test.gd` expect their task lists in the new order.
- **`scripts/title_test.gd`** gains a check: "Up: the TO DO page lists the first task alone, Sniff out the racket next door".
- **`tests/test_cake_finale.gd`** changes with this revision, from 31 checks to 32:
  - "two tasks done and no cake; a third: the fetch" becomes "seven of the camp's eight tasks done: no cake yet, and the forest loop still on";
  - new: "the eighth: Happy Birthday takes over the camp's music, from the speaker, from its start";
  - "then he goes into his tent for the cake", as the third did;
  - its task on the list also asks that it's all the list shows, on the page as in `shown()`;
  - "four done, the cake waits; five, no rope across his way" becomes "no rope across his way: the cake waits".
  - It passes at 30, 60 and 144 fps. Happy Birthday was on, playing, at 0.00 s, on the tick the eighth was done.
- **The other tests,** run on 9 Dec 2026 after this change, each at its count:
  - at 60 fps: tutorial 41, tasks 48, cones 43, sound, plan 22, camp 31, the trip line 20, box scare 30, pizza 21, the mallet 21, the camp's food 16, the guide 11, the chase lane 17, chase anger 6, huh 6, bubble 87, fire 25, the speaker's stump 13, the keeper's logs 11, the cooler 18, solid props 10, the cone shader 93, leaf burst 37, tent 23 and the bear bag 55;
  - cones 43 at 30 and 144 fps too;
  - in real time: title (with its new check) and waves 15.
- **Not run:** the rig, the jump's pins, states and edges, the moth's, the effects' configs and `cost_effects`. Nothing they load changed.
- **Not yet seen or heard** in play: the page at a new game and once the cake's out, and Happy Birthday from the speaker. That's for my eyes and ears.

(Drafted by Claude Code on 9 Dec 2026 from my words above. The track, its arrangement and loudness, keeping the first task's funny name, and the cake's task coming on the page as the cake's set down, are Claude Code's.)
