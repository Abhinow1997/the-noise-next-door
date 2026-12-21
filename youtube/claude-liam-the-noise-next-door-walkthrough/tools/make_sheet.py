#!/usr/bin/env python3
"""Write Film 1's beat sheet (godot-waikthrough, walker mode) from the narration and shots below.

    python tools/make_sheet.py [--force]

It writes beat_sheet.json fresh: measured fields (actual_duration_s, audio_file, qc) come back when
generate_audio_kokoro.py and tools/cut_clips.py run again. Refuses to overwrite without --force.
Narration states only what the takes show, what the code says (FACTCHECK.md marks which), and what's untested.
"""
import json
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
TITLE = "The Noise Next Door: The Walkthrough"
SLUG = "claude-liam-the-noise-next-door-walkthrough"
GREETING = "Hej, Liam"
CAPTURE_LABEL = "SCRIPTED INPUT · not a playtest"


def remotion(beat_id, act, pattern, props, narration, show, role, **extra):
    beat = {"beat_id": beat_id, "act": act, "role_note": role, "narration_text": narration, "voice": "am_onyx",
            "engine": "kokoro", "estimated_duration_s": max(6, round(len(narration.split()) / 2.6)),
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
                     "remotion": {"pattern": pattern, "props": props}}}
    beat.update(extra)
    return beat


def capture(beat_id, take, start, narration, shows, show, features):
    return {"beat_id": beat_id, "act": "BODY", "design_status": "observed", "narration_text": narration,
            "voice": "am_onyx", "engine": "kokoro", "estimated_duration_s": max(6, round(len(narration.split()) / 2.6)),
            "features": features,
            "shot": {"type": "CAPTURE", "capture": {"take": take, "start": start, "window": "capture/clips.json",
                                                    "shows": shows},
                     "label": f"{CAPTURE_LABEL} · {start}", "show": show}}


BEATS = [
    remotion("B00", "ASK", "ClaudeComposerAsk", {
        "greeting": GREETING,
        "topic": "CSYE 7270 · A10 · THE ASK, RECONSTRUCTED",
        "segment": "The Noise Next Door",
        "command": ("Please use Walker to convert my game design document about a raccoon who wrecks the noisy "
                    "camping party next door, then gets chased into the city, into a walkthrough of the build I'm "
                    "handing in: launch to ending, every scripted capture labelled."),
        "runningText": "reading GDD.md, scripts/main.gd and the submitted commit…",
        "folderLabel": "the-noise-next-door",
        "modelLabel": "Opus 5.5",
        "effortLabel": "High",
        "output": ["Two levels and an ending, played from launch.",
                   "Scripted input through the game's own keys, labelled.",
                   "Feel and fun stay the author's to judge."],
        "animateTyping": True,
    }, ("Hej — this is Liam, in for Bear. The Noise Next Door is a Godot game about a raccoon whose quiet night is "
        "wrecked by a camping party next door, so he wrecks it back. It's a final project, so the ask was a walk "
        "through the build being handed in: from launch to the ending, played through the game's own keys."),
        [{"at": "0.02", "event": "composer card fades in on cream"},
         {"at": "0.12", "event": f"greeting '{GREETING}' above the composer"},
         {"at": "0.28", "event": "the Walker ask types itself"},
         {"at": "0.75", "event": "three result lines land below the card"}],
        "WALKER B00. The composer is a reconstruction of the ask (eyebrow says so), not a screenshot of a session."),
    remotion("B01", "BLUF", "BrutalistHesitantWriter", {
        "contextTitle": "BLUF",
        "text": "The Noise Next Door has three levels.\nA camp to sabotage, a city to cross,\nand the ride home to his tree.",
        "triggerWords": "three", "replacementWords": "two",
        "fontSize": 84, "lineSpacing": 2.7, "align": "center", "seed": "7270", "mistakeRate": 2,
        "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8, "durationSeconds": 15.0,
        "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5",
    }, ("The design document still promises three levels. The build has two, and an ending: a camp to sabotage, "
        "a city to cross, and home to his tree. And it saves the level you reach."),
        [{"at": "0.0", "event": "cream page; typing begins in the lead silence"},
         {"at": "0.3", "event": "'three' struck through, 'two' typed in"},
         {"at": "0.8", "event": "the corrected lines settle"}],
        "WALKER B01. Misconception corrected: the GDD's three levels; the build has two and an ending.",
        lead_silence_s=0.8),
    capture("B02", "launch", "from launch", (
        "Every capture here is scripted input, labelled on screen. It opens on the title, over his tree at night. There's no save yet, so New Game is the one picked, and "
        "Continue sits faint. Enter, and the camera glides down to him, asleep in the hollow."),
        "the title over his tree, Continue faint, New Game chosen, the glide down to the hollow",
        [{"at": 0.0, "event": "the title: Continue faint, New Game picked"},
         {"at": "Enter", "event": "the camera glides down to him asleep"}],
        ["title", "new-game"]),
    capture("B03", "launch", "from launch", (
        "The prompt says move to wake up, and he leaps out of the hollow. On the trail, F is the jump from "
        "Assignment Seven: the rig's own jump clip. Just ahead of his nose flutters a small moth, a four-cell "
        "sprite sheet, guiding him toward the music: the piano loop from Assignment Two, playing from the camp's "
        "speaker."),
        "the wake prompt, the leap out of the hollow, a jump on the trail, the moth leading him to the camp",
        [{"at": 0.0, "event": "the wake prompt; he wakes and leaps out"},
         {"at": "On the trail", "event": "F: the jump"},
         {"at": "The moth", "event": "the moth ahead of him down the trail"}],
        ["wake-leap", "jump", "moth-guide", "music"]),
    capture("B04", "camp", "F1 start point 'fire'", (
        "Jumping ahead, and labelled: the developer menu's fire point. The campers' sight cones are Assignment "
        "Five's shader, the fire's smoke is Assignment Six's particles, and the cooler on the table is Assignment "
        "Three's Blender model. F3 shows their shared map, asleep."),
        "F3 on in the camp: the cones, the fire's smoke, the cooler, the map's label",
        [{"at": 0.0, "event": "the camp at the fire point"},
         {"at": "F3", "event": "the map's label appears"}],
        ["camp", "f3-map", "cones", "smoke", "cooler"]),
    capture("B05", "camp", "F1 start point 'fire'", (
        "He laughs beside the bush and slips in. The map wakes: heat round the laugh, a ring on the lead, and a "
        "line from the one man sent. The others only turn and look from where they stand."),
        "the laugh, the map waking, one man sent with a line to the lead, the others looking",
        [{"at": 0.0, "event": "the laugh beside the bush"},
         {"at": "The map wakes", "event": "heat round the laugh, a ring on the lead"},
         {"at": "One man is sent", "event": "the line from the sent man"}],
        ["laugh", "one-man-sent", "others-look"]),
    capture("B06", "camp", "F1 start point 'fire'", (
        "He walks up and looks about. The cells he sees clear blue, the lead closes, and the map goes back to "
        "sleep."),
        "the sent man looking about, going back, the map asleep",
        [{"at": 0.0, "event": "the man looks about"},
         {"at": "the map goes back to sleep", "event": "the label reads asleep"}],
        ["map-sleeps"]),
    capture("B07", "run", "F1 start point 'run'", (
        "Another labelled jump: the run start, with the chase on and its own music. Down the gully, the rock slab "
        "stops him, until he sneaks through the gap underneath. From the bend he rolls, out of the player's "
        "hands, down toward the road."),
        "the chase down the gully, the squeeze under the slab, the roll",
        [{"at": 0.0, "event": "running down the gully"},
         {"at": "sneaks through", "event": "through the gap under the slab"},
         {"at": "he rolls", "event": "the roll down to the road"}],
        ["chase", "squeeze", "roll"]),
    capture("B08", "run", "F1 start point 'run'", (
        "A car's near miss, then the card: to be continued, next, the city. As the card shows, the game writes "
        "its save to the user folder. Then it's back to the title."),
        "the road, the car's near miss, the card, back to the title",
        [{"at": 0.0, "event": "the car's near miss"},
         {"at": "the card", "event": "'To be continued'"}],
        ["card", "save-written"]),
    capture("B09", "continue", "relaunched, the same user folder", (
        "Now the game is closed and launched again: a new process, the same user folder. Continue is lit, and "
        "picked first. Enter opens Level Two on the highway's verge, where the roll left him."),
        "a fresh launch: Continue lit and picked, Level 2's verge",
        [{"at": 0.0, "event": "the title: Continue lit"},
         {"at": "Enter", "event": "Level 2 opens on the verge"}],
        ["continue"]),
    capture("B10", "continue", "relaunched, the same user folder", (
        "Here's the failure. He steps out as a car comes, and it hits him. He's tumbled back, curled up, onto the "
        "strip he last stood on. The script reads the cars to pick its moment, where a player reads the warning "
        "marks at the screen's edge. On a gap, he crosses."),
        "a car hits him, he's knocked back a strip, then crosses on a gap",
        [{"at": 0.0, "event": "he steps out; the car hits him"},
         {"at": "tumbled back", "event": "knocked back onto the last strip"},
         {"at": "On a gap", "event": "across"}],
        ["car-hit", "recovery"]),
    capture("B11", "home", "F1 start point 'home'", (
        "Last labelled jump: the ending, at his tree. The van is parked, the carrier opens, and the beanie goes "
        "back to the camper. A wave, the van drives away, and: The End? Then the title."),
        "the ending at his tree, 'The End?', the title",
        [{"at": 0.0, "event": "the van at his tree"},
         {"at": "The End?", "event": "the end card"}],
        ["ending"]),
    remotion("B12", "VERDICT", "ClaudeVerdictArtifact", {
        "artifactTitle": "Verdict",
        "artifactHeading": "The Noise Next Door, as handed in.",
        "brandLabel": "The Noise Next Door",
        "artifactLines": ["Plays from launch to its ending on the game's own keys.",
                          "One man is sent to a laugh; the others only look.",
                          "A hit costs a strip of road, not the level.",
                          "The save outlives a restart: Continue opens the city."],
    }, ("Verdict. The build plays from launch to its ending through its own keys. The camp's map does what its "
        "brief says: one man to a laugh, and the rest only look. A car costs him a strip of road, not the level, "
        "and the save survives a restart. What this film can't tell you is whether it's fun: that was a script, "
        "not a playtest. And it skips most of the city: its six tasks, the dogs, and the dogcatcher's fight are "
        "in the build, but not on screen here."),
        [{"at": "0.0", "event": "artifact panel fades in"},
         {"at": "0.2", "event": "four verdict lines land in turn"}],
        "WALKER VERDICT."),
    remotion("B13", "HANDOFF", "ClaudeComposerAsk", {
        "greeting": "Your turn.",
        "topic": "GODOT-WAIKTHROUGH · YOUR GAME",
        "segment": "Your Godot Project",
        "command": ("Read my GDD and the scene my game starts in. Play it from launch with scripted input through "
                    "its own keys, label every capture, and list what the film shows and what it leaves out."),
        "runningText": "reading your Godot project…",
        "folderLabel": "your-game",
        "modelLabel": "Opus 5.5",
        "effortLabel": "High",
        "output": ["Route played; captures labelled.",
                   "Shown and not shown, listed.",
                   "Check: does it match what you built?"],
        "animateTyping": True,
    }, ("Your turn. Here's the prompt: read my GDD and the scene my game starts in. Play it from launch with "
        "scripted input through its own keys, label every capture, and list what the film shows and what it "
        "leaves out. The last part matters most. A walkthrough that hides what it skipped reads as complete when "
        "it isn't, so ask for the gaps by name, then check them against what you built. Liam, in for Bear."),
        [{"at": "0.02", "event": "composer card fades in"},
         {"at": "0.12", "event": "the prompt types itself"},
         {"at": "0.75", "event": "result lines land"}],
        "WALKER YOUR TURN. Liam reads the prompt aloud, discusses it, and signs off."),
    remotion("B14", "OUTRO", "ClaudeTitleOutro", {"title": TITLE, "slug": SLUG},
             f"{TITLE}. At Nik Bear Brown.",
             [{"at": "0.0", "event": "the title on cream"}, {"at": "0.3", "event": "@NikBearBrown beneath"}],
             "OUTRO-LOCK: exact title, 'At Nik Bear Brown.', 1.0 s tail hold, no jingle.",
             kind="outro_voice", tail_hold_s=1.0),
]


def main() -> None:
    out = REEL / "beat_sheet.json"
    if out.exists() and "--force" not in sys.argv:
        raise SystemExit(f"{out} exists: pass --force to write it fresh")
    sheet = {"metadata": {
        "title": TITLE, "slug": SLUG, "topic": "CSYE 7270 · ASSIGNMENT 10 · WALKTHROUGH", "kind": "walkthrough",
        "skill": "godot-waikthrough", "mode": "walker", "playlist": "The Noise Next Door", "brand": "claude-liam",
        "audience": "the course's graders and fellow students", "register": "Walkthrough",
        "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx", "palette": "claude",
        "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "contain", "captions": False,
        "folderLabel": "the-noise-next-door", "greeting": GREETING,
        "greeting_note": "hello lexicon: Hej (Swedish). Liam never takes Wagwan (ai-explainer SKILL.md).",
        "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
        "final_height": 2160, "fps": 30,
        "game": {"name": "The Noise Next Door", "engine": "Godot 4.7.2 stable", "revision": "PENDING"},
        "capture_note": ("Every gameplay beat is a scripted-input capture (capture/drive.gd), labelled on screen; "
                         "not a playtest. Developer-menu start points are named in the label. CAPTURE.md has "
                         "the method, the hashes and the input logs."),
    }, "beats": BEATS}
    out.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {out}: {len(BEATS)} beats, ~{sum(b['estimated_duration_s'] for b in BEATS)} s estimated")


if __name__ == "__main__":
    main()
