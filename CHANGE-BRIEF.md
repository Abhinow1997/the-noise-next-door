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
