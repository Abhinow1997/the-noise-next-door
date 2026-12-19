# Plan: the downhill run to the lights

`the-noise-next-door` · Drafted and kept 14 Dec 2026 · on `main` at `d335553` · Claude Code's draft, kept by the author

**Status (14 Dec 2026).** Nothing is built.
- **The direction:** you picked B, "Downhill to the lights", over the fenced lane: "yea this feels natural and appropriate and correct for us".
- **The fences:** on the drawing, you kept them from the camp to the footbridge: "yea the fences should be there to guide the player in the direction like i have done it should feel natural".
- **The rest:** you kept the gully for the downhill and the five decisions below: "yea keep the gully for downhill, all five picks are fine".
- **The images:** all nine in on 14 Dec 2026. What they settle is under "What the images settle".
- **The four points they left open:** settled the same day, as decisions 6 to 9:
  - 6, the fences: the camping pack's own post-and-rail;
  - 7, where they end: on past the bridge, to where the gully's banks start;
  - 8, a light: one man's, as a task of its own, once the run's built;
  - 9, the beanie: he wears it.
- **The brief:** drafted on 14 Dec 2026 as a dated revision of CHANGE-BRIEF.md ("the cake's chase runs downhill to the road's lights"), for you to keep before the build's first prompt. Where it differs from this plan, the brief's is the one to build:
  - the lip's edge, new: he can go down the bank only while he holds the beanie, so he can't be stuck on the verge;
  - the lip in the hedge's line, x 78.2, not x ≈ 80;
  - the tests changed with each phase, not at the end, and the phases regrouped to allow it;
  - `tests/test_moth_guide.gd` untouched: it never reaches the run.

![The run from above](layout.svg)

## In short

The cake's chase stops running down a fenced farm lane.
- **The fenced path:** from the camp, over the east footbridge, to where the gully starts, fences still guide him. Now they're the camping pack's rustic post-and-rail, wandering with the path, so they no longer look like a farm's.
- **The fall:** past the east footbridge the forest floor starts to fall away to the east, toward the highway.
- **The run:** he runs down a dry gully while the road's light grows on the trunks ahead. He squeezes under a fallen trunk that the men have to go round.
- **The drop:** at the forest's edge he jumps down a bank onto the verge. The men can't follow. They stop at the top, angry.
- **The beanie:** he wears it all the way, the one red thing in the dark.

That drop is the GDD's "no going back", with no gate.

## What changes, and what stays

| Now | With the downhill run |
|---|---|
| Plank fences both sides, 3 m apart, all the way | From the camp, over the footbridge, to where the gully starts: the camping pack's post-and-rail, wandering with the path, still solid. From there: the forest's own walls, the gully's banks, rocks, roots and thick undergrowth |
| The paddock, and the broken board he sneaks under | A fallen trunk across the gully. He sneaks under it, and the men climb round over the bank |
| Shut field gates where the forest's path crosses | Kept, the lane's own (the pack has no gate): the path's still cut there |
| The farm gate in the hedge, slammed by the camper | The bank at the forest's edge. He jumps down, and nobody can follow |
| Flat ground, a glow at the end | A 3 m fall to the bank, then 1.8 m down it, with the road's light on the trunks ahead |
| "To be continued" 22 m past the gate | "To be continued" on the verge, till the highway's built |
| The beanie in his mouth | On his head: he wears it |
| The forest's own light all the way | Darker as the run starts, with the road's light growing ahead. One man's light comes later, as a task of its own |

**What stays:**
- the lane's mouth by the cake's table;
- its way to the east footbridge, fenced on both sides, flaring out at the mouth and closing in to the bridge's rails. The fences' look changes, and they go on past the bridge;
- the footbridge, the stream's only crossing;
- the moth leading him;
- the men chasing along the walkways (PURSUE), and their anger at the end (ANGRY);
- the beanie as what he holds (`held`): he fetches it as now, and only where it sits changes.

The camp, its occupancy map, and everything west of the footbridge stay where they are. The ground's height is 0 there.

## The run, beat by beat

The numbers are the drawing's.

1. **The fenced path, to the footbridge and just past it,** your fences from the drawing.
   - **Their job:** to guide him from the camp's edge to the bridge, as now, and on to the gully.
   - **Their pieces** (decision 6): the camping pack's post-and-rail, `SM_Fence_Section` and `SM_Fence_Post`, at 0.8 of their size. So they stand 0.93 m high, as the lane's fences do now, in sections of 1.72 m.
   - **Their look:** each section turned a little at each post and leaning a little, so the line wanders as in your drawing. The pack's ferns, tall grass and berry bushes, for brambles, grow along their foot, so they look as closed as they are.
   - **Their shape:** they flare out at the mouth and close in to the bridge's rails, as now. They're still solid, so where they stand is where he can't go.
   - **Where they end** (decision 7): they go on past the bridge's north end, about 8 m, to where the gully's banks start. Their last posts lean into the bank's undergrowth, so the fence seems to give way to the forest, and there's no gap between the two he could leave by.
   - **Without the pack** (a copy cloned from GitHub): the lane's own plank fences, along the same line. Their colliders are the lane's either way, so where he can go is the same with or without it.
2. **The ground tips:** just past the bridge's north end, between the fences' last stretch, the floor starts to fall to the east, the screen's right. The trees thin a little, and the first warm light shows on their right-hand sides.
3. **The gully:** a dry creek bed 2.5 to 3 m wide between earth banks about 1 m high, with stones on its floor and roots on its sides. It bends once, so the run isn't a straight line.
4. **The squeeze:** a fallen trunk with its root plate lies across the gully, 0.45 m clear under it. It's the broken board's rule: solid to him except while he's sneaking, and always solid to the men. They go up and over the bank beside it, about 6 m further.
5. **The lights:** the gully opens onto the slope's last stretch. Headlight beams sweep between the trunks from the right, and an orange glow lies on the ground. Reflector posts and a guardrail's end stand at the forest's edge.
6. **The drop:** the bank at the forest's edge, 1.8 m down to the verge.
   - He jumps down, and can't jump back up: his best jump is 0.51 m.
   - The walkways don't go down it either, so the men stop at the lip, angry.
   - The stream goes over a little fall in the bank, into a culvert under the road (the highway plan's drain).
7. **The verge:** a strip of grass by the road. For now "To be continued" comes a few metres on. Later, the highway plan's crossing starts here (CHANGE-BRIEF.md at `d01b26e`, "a playable highway from the forest to the city").

## What the camera can show

This matters most for the reference images.

- **The game's camera** looks down at 27°, through a long lens (a 15° field of view), from 19.2 m (`main.gd` `CAMERA_*`).
  - It shows about 9 m of ground across and 11 m deep.
  - It never shows the sky.
- **So the town's skyline can't be seen in play.** The lights have to reach him as light: on the trunks, the ground and the undergrowth. A reference with a skyline shows a view the game can't give, so images 2 to 7 are from the game's camera.
- **Falling east is the readable way.** He runs to the screen's right, the slope is seen side-on, and the trees step down to the right. A slope falling away from the camera (north) would flatten out on the screen.
- **The road comes into view late.** The camera keeps him in the middle of the frame from side to side (its 0.5 m "ahead" is up the screen, not the way he runs). So the road comes into the frame only about 4.5 m before the drop (the dashed frame in the drawing). So I propose a pull-back: the camera eases out down the slope, to about 1.4 times as far at the lip, the same as the highway plan's on the road.

## The numbers

These are Claude Code's, to tune in play.

| What | Value |
|---|---|
| Where the fall starts | x ≈ 67, just past the footbridge's north end, north of the stream (so the stream and the bridge stay level) |
| How far it falls | 3 m over about 13 m (13°), to the bank's lip at x ≈ 80, where the hedge is now |
| The bank | 1.8 m down to the verge |
| The gully | 2.5 to 3 m wide, its banks about 1 m |
| The fences | the pack's at 0.8 of their size: 0.93 m high, sections 1.72 m. They go on about 8 m past the bridge's north end |
| The squeeze | 0.45 m clear and 0.9 m wide, as the broken board's |
| The men's way round it | about 6 m further than his |
| The verge | 4.5 m wide, then the highway plan's road |
| The camera | as now at the top of the slope, about 1.4 times as far at the lip |

## How it'd be built

In this order. You play and keep each phase before the next starts.

0. **Your reference images** (below).
1. **The ground's height, in grey.**
   - `forest.gd` gets a height for every point: 0 west of the footbridge, falling east past it.
   - The ground, the trees, the small things, the path, the walkways and the moth all sit on it.
   - The fences past the footbridge, the paddock and the farm gate go. The fences from the camp to the footbridge stay, as they are for now.
   - He wears the beanie from when he fetches it (decision 9), so you can see how it reads at the game camera from the start.
   - No dressing yet. This phase is for your eyes at the game camera: does the slope read?
2. **The walls:**
   - the fences on to the gully's banks, in the pack's pieces where it's on disk, and the lane's planks where it isn't. Their gates stay the lane's own;
   - the gully's banks, rocks, roots and undergrowth, all solid;
   - the fallen trunk on the gap's layer.
3. **The lights:**
   - the night darker as the run starts, past the mouth, by where he is. It changes what's drawn, not what anyone sees: their sight is the cones' rule, not the light's;
   - the road's glow, and headlights sweeping on a fixed timetable on the physics tick, as the highway plan's traffic;
   - presentation only: they decide nothing;
   - a headless run draws nothing, so only your eyes can judge them.
4. **The drop and the end:** the bank, the men stopping at its lip angry, the camera's pull-back, and "To be continued" on the verge.
5. **The tests** (below).

After those, the camper's phone light, a task of its own (below).

## What it touches

- **`scripts/chase_lane.gd`:** mostly rewritten. It keeps the route and the fences from the camp to the footbridge, in their new look and on to the gully, and gains the gully's walls and the squeeze. The rest of the lane's fences, the paddock and the farm gate go. Its name could change.
- **`scripts/forest.gd`:**
  - the ground's height, with the trees and small things set on it;
  - the hedge opened along the bank;
  - the ground past the edge lowered to the verge.
- **`scripts/camp_finale.gd`:**
  - the end at the drop, not the gate (`EXIT`, `AWAY`);
  - the beanie on his head, not in his mouth: its `hold_offset` and `hold_rotation` (`_throw_beanie()`).
- **`scripts/camp_person.gd`:** the men stop at the lip in place of the gate (`to_gate()`), and there's no slam.
- **`scripts/main.gd`:** the camera's pull-back on the slope, a named change to the camera.
- **`scripts/campsite.gd` `_bake_walkways()`:** the run's floor on the slope, stopping at the lip.
- **Not touched:**
  - the camp;
  - the occupancy map (its grid stops at x = 62.5, before the slope);
  - `shaders/` and the clips;
  - the camping pack's files. The run only reads them where they're on disk, as the camp does (`camp_dressing.gd`). They're never copied or committed, and play is the same without them.

**Checked by reading, not yet in play:**
- **His movement on a slope:** `player.gd` keeps Godot's floor defaults (45° at most, 0.1 m snap). Running down 13° at 4 m/s drops 0.015 m a tick, inside the snap. His movement code stays as it is, but his jump and landing on the slope need a look in phase 1.
- **The men on a slope:** they walk the walkways, whose bake allows slopes up to 45°.
- **The beanie on his head:**
  - `player.gd` `_carry()` places whatever he holds from the mouth's marker, which rides his head bone, by the thing's own `hold_offset` and `hold_rotation`. So wearing it is a new offset and turn, onto his crown.
  - `_carry()` stays its one writer, and it's still what he holds (`held`). That's all `test_cake_finale.gd` reads of it.
  - It's the camper's beanie, so on him it's big. That may read as the joke it is, or it can be made smaller while he wears it: for your eyes in phase 1.
  - Under the squeeze's trunk, the beanie's top may touch the trunk while he sneaks: for your eyes in phase 2.

## The tests it would change

An earlier test's expected value changes only with a revision that names the change (CLAUDE.md).
- **`tests/test_chase_lane.gd`** (14 checks), rewritten for the run:
  - the fences from the camp to the footbridge, and the two shut gates where the path crosses, as now;
  - the fences going on to the gully's banks, with no gap between them that he could leave by;
  - the same colliders with the camping pack and without it;
  - the squeeze, and the men going round it;
  - the walkways down the gully;
  - the moth's way;
  - the drop they can't follow.
- **`tests/test_cake_finale.gd`:** the end at the drop, not the gate, and no slam. It reads what he holds, not where, so wearing the beanie changes none of its values.
- **`tests/test_moth_guide.gd`:** its way down the run.
- **Every other test** runs unchanged, the camp's included.

## A task of its own, after the run: the camper's phone light

Decision 8. You asked for it written up and made a task of its own: "you'll have to update a writing for that and create a new task for it". So it's here, and it's built on its own once you've kept the run's phases.

- **Who:** one man, the camper.
  - The beanie's his, and he's the one chasing hardest.
  - STORYBOARD.md has him with his phone light out (panel 7).
  - The phone comes back in the town: the beanie's photo on it is how he finds the raccoon (panel 14).
- **When:** it comes on as the run starts, at the lane's mouth, where the night gets darker (phase 3). It goes off when the chase is over.
- **What you see:**
  - a phone in his hand, a small dark slab built in code, so it's there with or without the camping pack;
  - a cold white light from it, ahead of him and a little down, with a soft beam: a mesh in a StandardMaterial3D, as the headlights' beams are;
  - at the lip, its light on the raccoon down on the verge.
- **What it isn't:** it decides nothing. What he sees stays his cone's rule (`vision_cone.gd`), light or no light, and the light changes no game state.
- **Who writes it:** `camp_person.gd` places the phone in his hand, as it places the mallet there (TAKE), and aims the light where he faces. One writer, as for everything the campers hold.
- **What it touches:** `camp_person.gd`, the phone and the light's aim; `camp_finale.gd`, on as the run starts and off when it's over.
- **Its checks,** a test of its own, headless:
  - the light's on only in the cake's chase, from the mouth on, and it's the camper's;
  - the chase's decisions are the same with it as without it.
  - Whether the beam reads at the game camera, and what it costs to draw, are for your eyes in a windowed run: a headless run draws nothing.
- **The other way, if you'd rather:** the pack's flashlight, `SM_Flashlight` (0.19 m long, its lens glowing), in his hand in place of the phone. It shows only where the pack's on disk.

## Decisions

All five kept by you on 14 Dec 2026. Decision 4 came from your drawing, and the other four are Claude Code's picks: "yea keep the gully for downhill, all five picks are fine".

Decisions 6 to 9 settle the four points the images left open (A to D), the same day:
- **9 is yours:** "There's no need to put it in the mouth. It basically wears it."
- **8 is yours:** one man, a task of its own, and on as the run starts, where the night gets darker: "Maybe one person can, or if you have, maybe we can have it, but you'll have to update a writing for that and create a new task for it", "as the run starts and we move towards a more darker light in the game". Which man, and a phone rather than a flashlight, are Claude Code's.
- **6 and 7 are Claude Code's calls, at your word:** "If you have the fences in our existing materials, you can utilize them", and "Make informed decision based on what you think aligns better".

| # | Decision | Kept | The other option |
|---|---|---|---|
| 1 | The point of no return | The drop alone | A gate at the top of the drop as well, slammed by the camper |
| 2 | The squeeze | Kept, as the fallen trunk across the gully | Dropped |
| 3 | The camera | The pull-back down the slope | The camera as it is |
| 4 | The first stretch, camp to footbridge | Its fences stay, to guide him, made to look natural. Downhill, the gully guides him, with no fences | Natural edges like the rest |
| 5 | The brief | A dated revision of CHANGE-BRIEF.md | A new brief, if this is the next assignment's |
| 6 | Which fences (A) | The camping pack's post-and-rail, at 0.8 of its size, where it's on disk; the lane's planks where it isn't. The same colliders either way | New pieces, built from image 2 |
| 7 | Where the fences end (B) | On past the bridge, about 8 m, to where the gully's banks start | At the bridge, as first drawn, which leaves a gap he could leave by |
| 8 | A light (C) | One man's: the camper's phone light, as STORYBOARD.md has it in panel 7. A task of its own, after the run | The pack's flashlight in his hand, or none |
| 9 | The beanie (D) | He wears it | In his mouth, as now |

---

## The reference images

**Where they are:** `design/level1/downhill/ref/` (the plan first said `refs/`), saved as JPEGs on 14 Dec 2026. Which tool made them is still to note, for SOURCES.md.

**What matters most:** images 2 to 7, from the game's camera. Image 1 is the feeling, image 8 the props to build, and image 9 the colours.

**If your tool can take a style picture,** give it `design/reference/the-forest.jpg` for the low-poly look and `design/level1/campsite/02_game_camera_by_the_fire_by-claude.png` for the night and the camera.

**Paste before every prompt (the style):**
> Stylised low-poly 3D game art: faceted, flat-shaded polygons, no textures, matte surfaces. Night. A muted blue-green forest: dark teal pines, olive broadleaf trees, a few birches, grey-blue rocks, dusty paths. The only red in the picture is a red knitted beanie: no red car lights, no red signs. 16:9.

**Paste for images 2 to 7 (the game's camera):**
> Seen from high up and behind, looking down at about 27 degrees through a long telephoto lens. The ground fills the frame: no sky and no horizon. About 9 metres of ground across the frame, so the characters are small.

**The characters** (use these words wherever a prompt says "the raccoon" or "the men"):
- **The raccoon:** a small blue-grey low-poly raccoon with a dark mask and a black-ringed tail, running, a red knitted beanie with a pompom in his mouth.
- **The men:** three low-poly campers in outdoor jackets and jeans, holding flashlights, one of them bareheaded.

| # | File | What it's for | Prompt (after the style, and the camera's for 2 to 7) |
|---|---|---|---|
| 1 | `01_mood.jpeg` | The feeling of the whole run. A design view, like a storyboard frame, not the game's camera | A wide side view of a forested hillside at night, sloping down to the right toward a highway in a valley. A small town's glow beyond the road, with a pink neon cup sign on a diner's roof. The raccoon running down a dry gully, tiny in the frame. Three flashlight beams at the top of the hill behind him. |
| 2 | `02_the_fenced_path.jpeg` | Fences that guide him but look natural | A trodden dirt path about 3 metres wide winding away from a campsite toward a small wooden footbridge over a stream. Old rustic fences on both sides of it, made of rough unpainted poles: the posts lean, the rails sag, one rail is missing, ferns and brambles grow round the posts. The fences flare apart where the path leaves the campsite and close in at the footbridge. The raccoon running along the path. Show a few kinds side by side if you can: post-and-rail, zigzag split-rail, woven branches. |
| 3 | `03_the_ground_tips.jpeg` | Where the slope starts, and the first light | Just past a small wooden footbridge over a stream at the left of the frame, the forest floor starts to tilt down toward the right. The trees thin out a little. Faint warm orange light on the right-hand sides of the trunks. The raccoon running to the right. |
| 4 | `04_the_gully.jpeg` | The run's walls, with no fences | A dry creek bed about 3 metres wide between two earth banks about 1 metre high, flat grey stones on its floor, tree roots showing in the banks, ferns and bushes along their tops. The raccoon running down it to the right. White flashlight beams coming from behind, at the left. |
| 5 | `05_the_squeeze.jpeg` | The sneak beat, and the men going round | A fallen tree lying across the gully with its root plate standing up at one end, a low gap under the trunk just big enough for a raccoon crawling flat. The raccoon crawling under it. One of the men climbing up the bank beside it to get round. |
| 6 | `06_the_lights.jpeg` | The road's light arriving before the road | The last stretch of the slope, the trees thinning toward the right. Long beams of white car headlights sweeping between the trunks from the right, orange street-light glow on the ground, white reflector posts and the end of a metal guardrail at the right edge of the frame. The raccoon running toward them. |
| 7 | `07_the_drop.jpeg` | The point of no return | The forest ends at the top of a steep earth bank about 2 metres high, dropping to a strip of grass beside an asphalt road at the right. The raccoon landing on the grass below. At the top of the bank the three men stop at the edge, the bareheaded one shaking his fist, their flashlights pointing down at him. |
| 8 | `08_props.jpeg` | The pieces to build | A turnaround sheet of low-poly props on a plain grey background, each seen from the front at three-quarters and labelled with its size: a rustic fence post, a rough fence rail, a broken rail, a rustic field gate, an earth bank piece, flat creek stones, a fallen trunk with its root plate, a fern clump, a guardrail section, a white reflector post, the back of a green road sign, a concrete culvert mouth, a sodium street lamp. |
| 9 | `09_colours.jpeg` | The colours from forest to road | A colour script: five small frames from left to right. A deep blue-green forest at night; the same forest with warm orange light on the trunks; the trees thinning into orange road light; a road at night with white headlights; a town's pink neon. Flat colours. |

## What the images settle

I looked at each image beside the drawing on 14 Dec 2026. All nine are in `ref/`.

**What they settle:**
- **The look:** the game's own night forest, with teal pines, olive broadleaf trees, birches and grey-blue rocks. Ferns and brambles are new to the forest, and they do a lot of the work, round the fences' posts and along the gully's tops.
- **The fences (image 2):** their feel. They lean and wander, and they guide him without looking like a farm's. The pieces are the camping pack's (decision 6), not the image's.
- **The gully (4):** a cut bank on its uphill side, about 1 m of earth with roots showing, and a low side of rocks and bushes. Stones on its floor.
- **The squeeze (5):** a fallen trunk across the gully, its root plate holding one end up, and the gap under it. One man climbs the bank to get round. It's as the plan has it.
- **The lights (6 and 9):** the warm light grows as he nears the road. Image 9 has the order: the blue-green forest, then orange on the trunks, then orange on the ground, then the road's white headlights.
- **The drop (7):** a bank with roots showing, the men stopped at its top, and the verge and the road below. It's as the plan has it.
- **The props (8):** the shape of each piece the camping pack doesn't have: the banks, the trunk with its root plate, the culvert, the reflector posts, the guardrail, the road sign's back and the street lamp. They're built in code, as the forest's things are.
  - Where the pack has the piece, its own is used where it's on disk, as the camp's props are: the fence, rocks, ferns, berry bushes for brambles, pebbles for the creek's stones, logs and stumps. Anything that blocks him has its own collider, so play is the same without the pack.
  - Where the sheet's sizes differ from the game's, the game's stay. Its fences stay about 0.9 m high, so he's seen over them; the sheet's 1.4 m post is the game's gatepost.
  - The rest agree with the plan: the bank piece (1 m), the trunk (6.5 m), the culvert (1.8 × 1.2 m), the reflector post (1.1 m), the guardrail's sections (4 m) and the lamp (6.5 m).

**Where they differ from the game,** so they're looks, not layouts:
- **The camera:** they're seen from higher and further back than the game's camera, 20 to 30 m across against its 9 m. The game shows a closer slice of each. So the camera's pull-back (decision 3) matters more. In phase 1 you can try amounts yourself with the camera panel (V in the game).
- **The layout:** in images 2 and 3 the stream runs down the screen and the bridge across it. In the game it's the other way round.
- **The slope:** images 3 to 7 look almost flat, and image 1 is steep. What sells "downhill" in them is the banks, the roots and the drop. So the plan's 3 m fall may be enough, and phase 1 will show it.
- **The beanie:** he wears it in every image, and now he will in the game too (decision 9).
- **The men:** they aren't the game's three. The game's own models play them. Their flashlights were the image tool's idea: one man gets a light, as a task of its own (decision 8).
- **Red:** image 1's cars have red tail lights, and image 9's diner a red trim. Neither is to be copied: red is the beanie's alone (STORYBOARD.md).
- **The beams:** the beams you can see in images 1, 4, 5, 6 and 7 can't come from volumetric fog without fogging the whole forest, and `shaders/` is yours. So they'd be soft meshes in a StandardMaterial3D, each with a light for its pool on the ground.

**Settled:** the four points the images left open are decisions 6 to 9, under Decisions.

**Still to note:** which tool made the images, for SOURCES.md.

(Drafted by Claude Code on 14 Dec 2026 from your pick of direction B and the code at `d335553`. Keeping the fences from the camp to the footbridge, made to look natural, is your decision, from the drawing. The gully for the downhill and the other four decisions are Claude Code's picks, kept by you the same day. The route, the beats, the numbers, the camera's pull-back, the image list and the prompts are Claude Code's, for you to keep, change or replace. The images are yours, made on 14 Dec 2026. What they settle is Claude Code's reading of them, the same day. Of the four points they left open, decision 9 and a light for one man, as a task of its own, are your words. The fences' pieces, where they end, and the light being the camper's phone are Claude Code's calls at your word, for you to keep or change.)
