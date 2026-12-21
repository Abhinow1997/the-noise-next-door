#!/usr/bin/env python3
"""Write Film 2's beat sheet (godot-gdd, walker mode) and its GDD evidence ledger, from GDD.md v2.0.

    python tools/make_sheet.py --gdd evidence/GDD.md [--force]

Each board's excerpt is found in the GDD by a unique piece of its line and shown exactly as that whole line reads,
so gdd-evidence.json's line ranges come from the document itself. Narration states the GDD's own labels, what Film 1's
takes show (observed), and what the records say; feel and fun stay the author's.
Measured fields (actual_duration_s, audio_file) come back when generate_audio_kokoro.py runs again.
"""
import argparse
import hashlib
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
TITLE = "The Noise Next Door: The GDD Against the Build"
SLUG = "claude-liam-the-noise-next-door-gdd"
GREETING = "Merhaba, Liam"
HANDLE = "The Noise Next Door · GDD 2.0"


def board(beat_id, status, title, section, find, source_note, gstatus, visual, cards, narration, show,
          layout="cards", image="", sections=()):
    return {"beat_id": beat_id, "act": "BODY", "design_status": status, "gdd_sections": list(sections),
            "narration_text": narration, "voice": "am_onyx", "engine": "kokoro",
            "estimated_duration_s": max(8, round(len(narration.split()) / 2.6)),
            "excerpt_find": find,
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
                     "remotion": {"pattern": "GodotDesignBoard", "props": {
                         "title": title, "section": section, "excerpt": "", "source": source_note,
                         "status": gstatus, "visualLabel": visual, "layout": layout, "cards": cards,
                         "cues": [], "image": image, "durationSeconds": 20, "handle": HANDLE}}}}


def plain(beat_id, act, pattern, props, narration, show, role="", status=None, sections=(), **extra):
    beat = {"beat_id": beat_id, "act": act, "narration_text": narration, "voice": "am_onyx", "engine": "kokoro",
            "estimated_duration_s": max(6, round(len(narration.split()) / 2.6)),
            "shot": {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
                     "remotion": {"pattern": pattern, "props": props}}}
    if role:
        beat["role_note"] = role
    if status:
        beat["design_status"] = status
    if sections:
        beat["gdd_sections"] = list(sections)
    beat.update(extra)
    return beat


def c(label, text):
    return {"label": label, "text": text}


BEATS = [
    plain("B00", "ASK", "ClaudeComposerAsk", {
        "greeting": GREETING, "topic": "CSYE 7270 · A10 · THE ASK, RECONSTRUCTED", "segment": "The Noise Next Door",
        "command": ("Please use Walker to convert my game design document about a raccoon who wrecks the noisy "
                    "camping party next door into a check against the build I'm handing in: what it proposed, what's "
                    "built, what's tested, and what's still my call."),
        "runningText": "reading GDD.md 2.0, CHANGE-BRIEF.md and the test logs…",
        "folderLabel": "the-noise-next-door", "modelLabel": "Opus 5.5", "effortLabel": "High",
        "output": ["Every GDD section, with its label.", "Built claims shown, with their tests.",
                   "Open calls left to the author."], "animateTyping": True},
        ("Merhaba — this is Liam, in for Bear. The Noise Next Door has a design document, and a build that outgrew "
         "it. The ask was to walk that document, section by section, against the build being handed in, and keep "
         "four things apart: what it proposed, what got built, what's tested, and what's still the author's call."),
        [{"at": "0.02", "event": "composer card on cream"}, {"at": "0.28", "event": "the Walker ask types"},
         {"at": "0.75", "event": "three result lines"}],
        "WALKER B00. The composer is a reconstruction of the ask (eyebrow says so)."),
    plain("B01", "BLUF", "BrutalistHesitantWriter", {
        "contextTitle": "BLUF",
        "text": "Every claim in the GDD is tested.\nFour labels, and the evidence for each,\nkept apart.",
        "triggerWords": "tested", "replacementWords": "labelled",
        "fontSize": 84, "lineSpacing": 2.7, "align": "center", "seed": "2026", "mistakeRate": 2,
        "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8, "durationSeconds": 12.0,
        "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5"},
        ("It's tempting to read a design document as a test report. Version two point oh isn't one. It labels "
         "every claim: proposed, implemented, tested, or a decision still pending, and it keeps them apart."),
        [{"at": "0.0", "event": "typing begins in the lead silence"},
         {"at": "0.3", "event": "'tested' struck, 'labelled' typed"}],
        "WALKER B01. Misconception: a GDD as a test report.", lead_silence_s=0.8),
    board("B02", "comparison", "Four labels", "How to read this version · and Provenance",
          'What "tested" doesn\'t mean:', "GDD.md 2.0, its opening section", "HOW THE DOCUMENT SORTS ITS CLAIMS",
          "The four labels, as GDD 2.0 defines them",
          [c("proposed", "Designed, not built"), c("implemented", "In the code, with no passing test"),
           c("tested", "A named automated test passes"),
           c("human decision pending", "The author's call: fun, feel, what reads in play")],
          ("The labels come first. Proposed means designed, not built. Implemented means it's in the code with no "
           "passing test. Tested means a named test passes. Pending is the author's call. And the document says it "
           "itself: a passing test checks the code, not the play. Its provenance says who wrote what: the design "
           "is the author's; sections four and ten, and these labels, were drafted by Claude Code."),
          [{"at": 0.0, "event": "the excerpt; the four labels light in turn"}],
          sections=["How to read this version: the status labels", "Provenance"]),
    board("B03", "comparison", "What the game is", "2. Concept",
          "two levels, each free to roam within its own edges", "GDD.md 2.0, section 2",
          "TESTED: two levels · IMPLEMENTED: not one world · PROPOSED: a controller · PENDING: genre, tone, player",
          "The concept, as built",
          [c("tested · test_city_ground.gd", "Two levels, each roamed on foot within its edges"),
           c("implemented · main.gd", "Not one connected world: Level 2 is built in Level 1's place"),
           c("proposed", "Controller support"),
           c("human decision pending", "Genre, tone, target player: no player has checked them")],
          ("Sections one and two: the name, and the concept. As built, there are two levels, each free to roam "
           "within its own edges, and a test walks them. It isn't the one connected world the design asked for: "
           "Level Two is built in Level One's place, and the save is the way between them. Genre, tone and the "
           "target player are pending, because no player has checked them. The controller is still proposed."),
          [{"at": 0.0, "event": "the excerpt; the four cards light"}],
          sections=["1. Name of the game", "2. Concept"]),
    board("B04", "comparison", "The game's flow", "3. Game flow",
          "7. **Ending.** He's caught, the camper drives him home", "GDD.md 2.0, section 3",
          "TESTED: steps 1 to 5 · PROPOSED: Level 3 · IMPLEMENTED: the ending (its test fails 8 of 18)",
          "The seven steps, as built", layout="flow", cards=[
              c("1–2 · tested", "The title, the glide to his hollow, the tutorial"),
              c("3–4 · tested", "The camp, the chase, the roll, the card"),
              c("5 · tested", "The city: the highway, the town, the dogcatcher's fight"),
              c("6–7", "Level 3: proposed · the ending: implemented")],
          narration=("Section three walks the flow. The title, the intro, the camp, the chase and the city are all "
                     "labelled tested, each with named tests, and Film One plays through them. The chase isn't the "
                     "cutscene the design wanted: it's playable, down to a roll that takes the controls away. Level "
                     "Three, the block, is proposed: never built. The ending is only implemented, because its own "
                     "test fails eight of eighteen checks. What you saw of it in Film One is footage, not a pass."),
          show=[{"at": 0.0, "event": "the excerpt; the flow's four steps light in order"}],
          sections=["3. Game flow"]),
    board("B05", "observed", "Saving", "3. Game flow · Saving",
          "**Saving.** The game has save states.", "GDD.md 2.0, section 3",
          "TESTED: test_save_rules.gd, 26 checks · OBSERVED: Film 1, a save surviving a relaunch",
          "One line of design, and what's under it",
          [c("tested · test_save_rules.gd", "Missing, corrupt, newer, unwritable, and the version read first"),
           c("tested · test_city_ground.gd", "Continue, with and without a save"),
           c("observed · Film 1", "Saved as Level 1's card shows; relaunched, Continue opens the city"),
           c("implemented", "No stage select; after the ending the save stays at Level 2")],
          ("Saving is one line in the design. As built, it's one save, the level he's reached, written as Level "
           "One's card shows, and the volumes and full screen in a file of their own. Film One shows it surviving a "
           "restart: the card, a fresh launch of the game, and Continue opens the city."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["3. Game flow"]),
    plain("B06", "BODY", "LectureEvidenceTable", {
        "title": "The save rules, written before any code",
        "headers": ["If the file is", "the game", "and the file"],
        "rows": [["missing", "starts at Level 1, no warning", "is written at the card"],
                 ["corrupt", "warns: Save couldn't be read.", "is renamed .bad at the next save"],
                 ["newer", "warns: Save from a newer version.", "is never written over"],
                 ["unwritable", "warns: Couldn't save your progress.", "stays as it was"]],
        "note": ("Read the version first; check the whole file before anything changes; write to a temp file, then "
                 "rename. The settings follow the same rules. CHANGE-BRIEF.md §3 · safe_config.gd · "
                 "test_save_rules.gd, 26 of 26 (HANDOFF.md)"),
        "durationSeconds": 20},
        ("Under that line sit rules written before any code. A missing file is a first run. A corrupt one warns "
         "and plays on, and it's renamed, not lost, at the next save. A newer one is never written over. Every "
         "write goes to a temporary file, then a rename. The version is read first, so a newer file full of "
         "nonsense still counts as newer. The settings follow the same rules, and twenty-six checks cover both."),
        [{"at": 0.0, "event": "the table's four rows land in turn"}], status="implemented",
        sections=["3. Game flow"]),
    plain("B07", "BODY", "GodotDesignFigure", {
        "title": "Elements and assets", "status": "MOSTLY TESTED · the block's props PROPOSED",
        "image": "", "imageLabel": "", "source": "GDD.md 2.0, section 4",
        "cards": [c("tested · test_raccoon_rig.gd", "His rig: 21 clips, 111 checks"),
                  c("tested · test_dog_rigs.gd", "Two town dogs, built in Blender; the big dog cut"),
                  c("implemented", "The ending at his tree: test_home.gd fails"),
                  c("proposed", "The block's barbecue; the thermos and the sock")],
        "cues": [], "durationSeconds": 20},
        ("Section four, the asset list, is mostly tested now: the raccoon's rig with twenty-one clips, the four "
         "campers, two town dogs built in Blender, and the props of both levels' tasks. The big dog was cut, and "
         "its rig is still checked but never used. What's proposed is what was never made: the block's barbecue, "
         "and the thermos and the sock of two dropped camp tasks."),
        [{"at": 0.0, "event": "a frame from Film 1's capture; the cards light"}], status="comparison",
        sections=["4. Game elements and assets"]),
    board("B08", "comparison", "The raccoon and his story", "5. Main character · 6. Story",
          "At the end he gives it back to the camper", "GDD.md 2.0, section 5",
          "TESTED: the beanie, cake to city · IMPLEMENTED: given back · PROPOSED: the new party · PENDING: does it read",
          "The beanie, the story's thread",
          [c("tested · test_cake_finale.gd", "It flies off at the cake; he wears it through Level 2"),
           c("implemented", "He gives it back at the end"),
           c("proposed", "The epilogue's new party, and the paw rub"),
           c("human decision pending", "His personality; the photo on the phone, without words")],
          ("Sections five and six: the raccoon, and his story. The red beanie is the thread, and it's tested from "
           "the cake to the city. The design had him keep it at the end; the build has him give it back, labelled "
           "implemented, because the ending's test fails. The epilogue's new party is proposed. And whether his "
           "personality comes across, or the photo on the camper's phone reads without words, is pending."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["5. Main character", "6. Story"]),
    board("B09", "observed", "The search stage", "7.2 Game mechanics · the occupancy map",
          "**One man to each noise:**", "GDD.md 2.0, section 7.2",
          "TESTED: test_camp_leads.gd, 105 checks · OBSERVED: Film 1 · PENDING: a laugh past the map's edge",
          "Assignment 9's element, in the finished camp", layout="cards",
          cards=[c("tested · test_camp_leads.gd", "105 checks on a clean checkout; 106 with the camping pack"),
                 c("observed · Film 1", "One laugh by the bush: one man walked up, the others looked"),
                 c("not running", "In the tutorial, the city and the ending"),
                 c("human decision pending", "A laugh just past the map's edge: what should he do?")],
          narration=("Section seven's search stage is the occupancy map, still at work in the finished camp. One man "
                     "is sent to each noise, the free man with the shortest walk, and the others look from where "
                     "they stand. Film One shows exactly that, with the map on screen. It runs only in the camp, not "
                     "in the tutorial, the city or the ending, and while the party's music plays, a dull noise "
                     "carries six tenths as far. One case was never specified: a laugh just past the map's edge. "
                     "What the man should do there is the author's call."),
          show=[{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["7. Gameplay"]),
    board("B10", "comparison", "Levels and tasks", "7.4 Levels and challenges",
          "two levels and an ending. The block isn't built", "GDD.md 2.0, section 7.4",
          "TESTED: every built task · PROPOSED: Level 3, two camp tasks · PENDING: the dogcatcher's fight",
          "Three levels designed, two built",
          [c("Level 1 · tested", "Eight tasks: four of 1.0's six, and four new"),
           c("proposed", "Spill the cocoa; a sock for a marshmallow"),
           c("Level 2 · tested", "Cross the road, then six town tasks, then the dogcatcher"),
           c("human decision pending", "Is the dogcatcher's fight fair, too long, too hard?")],
          ("Section seven point four: three levels designed, two built. Level One has eight tasks, four of the "
           "design's six and four new, each with a passing test. Spill the cocoa and the sock swap are proposed, "
           "never built. Level Two opens by crossing the road, has six town tasks in any order, and ends with the "
           "dogcatcher. Whether his fight is fair, too long or too hard is pending: no test can say."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["7. Gameplay"]),
    board("B11", "comparison", "Losing", "7.5 Losing or restarting",
          'One exception, against my "no losing":', "GDD.md 2.0, section 7.5",
          "TESTED: shooed, items back, the fight's reload · OBSERVED: a car's hit · PENDING: keep the reload?",
          "No losing, with one exception",
          [c("tested · --camp-test", "Caught by a person: shooed, never losing the beanie"),
           c("tested · test_caught.gd", "Netted three times: the carrier, and that round again"),
           c("observed · Film 1", "A car's hit: tumbled back a strip, not the level"),
           c("human decision pending", "Keep the reload, against 7.5's no losing?")],
          ("Section seven point five said there's no losing. Mostly that holds: caught by a person, he's shooed "
           "and keeps the beanie, and what he carried is taken back. Film One shows a car's hit costing him a strip "
           "of road, not the level. The exception is the dogcatcher's fight: netted three times, he's put in the "
           "carrier and the round starts again. That's a reload, and whether it stays is the author's call."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["7. Gameplay"]),
    board("B12", "comparison", "The look and the sound", "8. Graphics · 9. Music and sound effects",
          "not all piano any more.", "GDD.md 2.0, section 9",
          "TESTED: the music and effects · IMPLEMENTED: the look, the camera · PROPOSED: the dogs' music and barks",
          "What Film 1 lets you hear",
          [c("implemented", "Low-poly and flat-shaded; the camera 27° down, turned 14°"),
           c("tested · --sound-test", "The forest loop, the chase's gallop, City Unknown"),
           c("proposed", "The dogs' chase music, their barks, the zipper"),
           c("human decision pending", "Does the look hold across both levels?")],
          ("Sections eight and nine, the look and the sound. The low-poly look and the fixed three-quarter camera "
           "are implemented, as designed. The music is tested, and you heard it under Film One: no longer all "
           "piano, with a gallop for the chase and a town theme with bass and clarinet. The dogs' chase music and "
           "their barks are proposed. Whether the look holds across both levels is pending."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}],
          sections=["8. Graphics and styling", "9. Music and sound effects"]),
    board("B13", "pending", "Platform and export", "10. Technical description",
          "A Windows Desktop export preset, exported and run headless", "GDD.md 2.0, section 10",
          "IMPLEMENTED: the Windows export · TESTED: 190 runs · PENDING: a windowed play of the export",
          "The target, and what's checked",
          [c("implemented · run 6", "Windows Desktop, Forward Plus, exported and run headless"),
           c("excluded from the export", "The camping pack, the tests, teach/ and design/"),
           c("tested · scripts/test-list.txt", "190 runs at the baseline; the failing ones named"),
           c("human decision pending", "Playing the exported build in a window")],
          ("Section ten, the technical side. The target is Windows Desktop on the renderer the game was built on. "
           "The export is implemented: exported, and run headless. Playing that exported build in a window is "
           "still the author's to do. The camping pack's models, licensed for local use, are kept out of it, as "
           "are the tests. And the whole test list is a hundred and ninety runs, with the failing ones named in "
           "the document instead of hidden."),
          [{"at": 0.0, "event": "the excerpt; the cards light"}], sections=["10. Technical description"]),
    plain("B14", "BODY", "LectureEvidenceTable", {
        "title": "The pitch's twenty promises, from 24 Nov",
        "headers": ["", "Items", "For example"],
        "rows": [["Delivered", "7", "Cross the road · the dumpster · the photos · the end screen"],
                 ["Changed", "8", "three dogs → two · the officer → the camper · the trap → a surprise"],
                 ["Dropped", "3", "Level 3 · the raccoon-proof bin · a macOS build"],
                 ["The author's", "2", "the export templates · the Windows build"]],
        "note": "CHANGE-BRIEF.md §10, the pitch ledger, as predicted on 20 Dec 2026; each 'changed' and 'dropped' needs the author's reason",
        "durationSeconds": 20},
        ("Then the pitch. On the twenty-fourth of November it promised twenty things. As predicted in the brief: "
         "seven delivered, like crossing the road and the neighbours' photos. Eight changed: three dogs became two, "
         "the animal-control officer became the camper, and the marshmallow trap became a surprise at an open "
         "gate. Three dropped, Level Three among them. Two were the author's: the export templates, and with them "
         "the Windows build. Each change and drop still needs the author's reason, in their words."),
        [{"at": 0.0, "event": "the ledger's four rows land"}], status="comparison"),
    plain("B15", "VERDICT", "ClaudeVerdictArtifact", {
        "artifactTitle": "Verdict", "artifactHeading": "Five supervisory moments, the author's picks.",
        "brandLabel": "The Noise Next Door",
        "artifactLines": [
            "Plausibility auditing: the jump's push-off, the pack-bound test, the jump's edges (437e482, 3f827c8, 9e214ec).",
            "Problem formulation: distraction over the hunt; the A10 choices before any run (38ea701, 0debb23).",
            "Tool orchestration: the city split across sessions, each piece kept before the next (cf1daf7).",
            "Interpretive judgment: 'predicted' without a tryout; surprise over a working trap (16ed4ab, cf1daf7).",
            "Executive integration: 'Keep it all', the game frozen before any A10 run (e1f8713)."]},
        ("Verdict, as five supervisory moments, each picked by the author from the history. Plausibility "
         "auditing: hearing that the jump's push-off was wrong, that the camp test leaned on a pack a clean clone "
         "lacks, and that the jump's edges broke its brief. Problem formulation: turning the map from a hunt to "
         "distraction, and choosing this assignment's save, target and audit before any run. Tool orchestration: "
         "the city, split across sessions, each piece kept before the next. Interpretive judgment: calling the "
         "teaching kit predicted without a tryout, and turning down a trap that worked, for surprise. Executive "
         "integration: keep it all, the whole game frozen as the baseline before anything touched it."),
        [{"at": "0.0", "event": "artifact panel"}, {"at": "0.15", "event": "the five lines land in turn"}],
        "WALKER VERDICT. The five capacities and their commits are the author's picks (design/a10/films/CAPACITIES.md)."),
    plain("B16", "HANDOFF", "ClaudeComposerAsk", {
        "greeting": "Your turn.", "topic": "GODOT-GDD · YOUR DOCUMENT", "segment": "Your Design Document",
        "command": ("Read my GDD section by section against my build. Label each claim proposed, implemented, "
                    "tested, or my call, and name the test, the commit or the footage behind it."),
        "runningText": "reading your GDD and your tests…", "folderLabel": "your-game",
        "modelLabel": "Opus 5.5", "effortLabel": "High",
        "output": ["Every section labelled.", "Evidence named for each.", "Check: which calls are yours?"],
        "animateTyping": True},
        ("Your turn. Here's the prompt: read my GDD section by section against my build. Label each claim "
         "proposed, implemented, tested, or my call, and name the test, the commit or the footage behind it. The "
         "label without the evidence is the trap: implemented with no test is only a claim, and a passing test "
         "still says nothing about fun. Keep the calls that are yours as yours. Liam, in for Bear."),
        [{"at": "0.02", "event": "composer card"}, {"at": "0.12", "event": "the prompt types"}],
        "WALKER YOUR TURN."),
    plain("B17", "OUTRO", "ClaudeTitleOutro", {"title": TITLE, "slug": SLUG}, f"{TITLE}. At Nik Bear Brown.",
          [{"at": "0.0", "event": "the title on cream"}, {"at": "0.3", "event": "@NikBearBrown beneath"}],
          "OUTRO-LOCK: exact title, 'At Nik Bear Brown.', 1.0 s tail hold, no jingle.",
          kind="outro_voice", tail_hold_s=1.0),
]


def find_line(lines, needle, beat_id):
    hits = [i for i, line in enumerate(lines) if needle in line]
    if len(hits) != 1:
        raise SystemExit(f"{beat_id}: '{needle}' is on {len(hits)} lines of the GDD, not one")
    return hits[0] + 1


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gdd", required=True, type=Path)
    ap.add_argument("--force", action="store_true")
    a = ap.parse_args()
    out = REEL / "beat_sheet.json"
    if out.exists() and not a.force:
        raise SystemExit(f"{out} exists: pass --force")
    gdd = a.gdd.resolve()
    text = gdd.read_text(encoding="utf-8")
    lines = text.splitlines()
    sha = hashlib.sha256(gdd.read_bytes()).hexdigest()
    headings = [line[3:].strip() for line in lines if line.startswith("## ")]
    excerpts, cover = [], {h: [] for h in headings}
    for beat in BEATS:
        find = beat.pop("excerpt_find", None)
        for s in beat.get("gdd_sections", []):
            if s not in cover:
                raise SystemExit(f"{beat['beat_id']}: no heading '## {s}' in the GDD")
            cover[s].append(beat["beat_id"])
        if find:
            n = find_line(lines, find, beat["beat_id"])
            exact = lines[n - 1]
            props = beat["shot"]["remotion"]["props"]
            props["excerpt"] = exact
            props["source"] = f"{props['source']}, line {n} · v2.0, sha256 {sha[:12]}"
            beat["gdd_excerpt_lines"] = [n, n]
            excerpts.append({"beat_id": beat["beat_id"], "start_line": n, "end_line": n, "text": exact})
    missing = [h for h, ids in cover.items() if not ids]
    if missing:
        raise SystemExit(f"GDD sections with no beat: {missing}")
    sheet = {"metadata": {
        "title": TITLE, "slug": SLUG, "topic": "CSYE 7270 · ASSIGNMENT 10 · THE GDD", "kind": "gdd",
        "skill": "godot-gdd", "mode": "walker", "playlist": "The Noise Next Door", "brand": "claude-liam",
        "audience": "the course's graders and fellow students", "register": "Design review",
        "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx", "palette": "claude",
        "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "contain", "captions": False,
        "folderLabel": "the-noise-next-door", "greeting": GREETING,
        "greeting_note": "hello lexicon: Merhaba (Turkish). Liam never takes Wagwan (ai-explainer SKILL.md).",
        "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
        "final_height": 2160, "fps": 30,
        "gdd": {"path": a.gdd.as_posix(), "version": "2.0, 20 Dec 2026", "sha256": sha},
        "game": {"name": "The Noise Next Door", "revision": "d54d16a"},
    }, "beats": BEATS}
    out.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    ledger_path = REEL / "gdd-evidence.json"
    old = json.loads(ledger_path.read_text(encoding="utf-8")) if ledger_path.exists() else {}
    ledger = {"schema_version": 1,
              "document": {"path": a.gdd.as_posix(), "version": "2.0, 20 Dec 2026", "sha256": sha},
              "sections": [{"heading": h, "beat_ids": ids} for h, ids in cover.items()],
              "excerpts": excerpts, "evidence": old.get("evidence", [])}
    ledger_path.write_text(json.dumps(ledger, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {len(BEATS)} beats (~{sum(b['estimated_duration_s'] for b in BEATS)} s), "
          f"{len(excerpts)} excerpts, {len(headings)} sections covered; GDD sha256 {sha}")


if __name__ == "__main__":
    main()
