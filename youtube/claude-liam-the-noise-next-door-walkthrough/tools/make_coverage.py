#!/usr/bin/env python3
"""Write coverage.json for Film 1 from the takes in capture/ (hashes them) and the feature list below.

build_id: SHA-256 of `git ls-tree -r d54d16a` (every tracked file's blob hash at the filmed commit), the source
snapshot. The human take was played on main's working tree, whose game source is d54d16a's (later commits: docs,
the export preset, the audit script, records), so it carries the same build_id; CAPTURE.md says so.
"""
import hashlib, json
from pathlib import Path
BUILD = "91c0bcaf279c62470bccb706f08cd61adf19c97b2a7a22ea9b1cf6cdc7b62569"
CAPS = {"launch": "scripted-input", "camp2": "scripted-input", "run": "scripted-input",
        "continue2": "scripted-input", "home": "scripted-input", "city-human": "human-input"}
LOGS = {k: f"capture/{k}-inputs.jsonl" for k in CAPS}
LOGS["city-human"] = "capture/city-human-inputs.md"
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def ev(cap, beat, s, a, e, obs, riff): return {"capture": cap, "beat_id": beat, "start_s": s, "action_s": a,
                                             "end_s": e, "observation": obs, "riff": riff}
F = [
 ("title", [ev("launch", "B02", 0.0, 3.6, 9.4, "The title over his tree; Continue faint, New Game picked; Enter at 3.6 s.", "No save yet, so New Game.")]),
 ("wake-leap", [ev("launch", "B03", 9.4, 10.5, 12.0, "'Move to wake up' shows; F at 10.5 s; he's out of the hollow by 11.2 s.", "Out of the hollow.")]),
 ("jump", [ev("launch", "B03", 15.0, 16.0, 17.5, "F on the trail at 16.0 s: the rig's jump clip.", "Assignment Seven's jump.")]),
 ("moth-guide", [ev("launch", "B03", 17.0, 18.0, 25.0, "A small moth just ahead of his nose on the trail (frame at 18 s).", "The moth leads.")]),
 ("camp", [ev("camp2", "B04", 0.0, 2.0, 4.1, "The camp at F1's fire point: cones, the fire's smoke, the cooler on the table.", "Earlier assignments in place.")]),
 ("f3-map", [ev("camp2", "B04", 3.0, 4.1, 11.0, "F3 at 4.1 s: the label 'Occupancy map (F3) asleep'.", "The shared map, asleep.")]),
 ("one-man-sent", [ev("camp2", "B05", 11.0, 13.3, 17.5, "The laugh at 11.3 s; the map wakes with one lead; a ring and a line to the lowpoly man, who walks to it (state INVESTIGATE).", "One man to the noise.")]),
 ("others-look", [ev("camp2", "B05", 11.0, 13.3, 17.5, "The girl and the keeper turn with '?' where they stand, then go back to work.", "The rest only look.")]),
 ("map-sleeps", [ev("camp2", "B06", 17.5, 19.3, 23.3, "Cells clear blue as he looks; leads 0 and the map asleep at 19.3 s.", "Back to sleep.")]),
 ("chase-roll", [ev("run", "B07", 0.0, 14.0, 15.0, "'RUN!', the gully, 'Sneak under' at the slab (8.8 s), the roll at 14.0 s, out of the keys.", "Down to the road.")]),
 ("card-save", [ev("run", "B08", 15.0, 20.3, 24.6, "The car's near miss, the card 'To be continued / Next: the city'; save.cfg seen at 20.3 s ([meta] version=1, [game] level=2); the title, Continue lit.", "The save is written.")]),
 ("continue", [ev("continue2", "B09", 0.0, 3.6, 20.0, "A new process, the same user folder: Continue chosen at 3.6 s; Level 2 opens.", "The save outlived a restart.")]),
 ("car-hit", [ev("city-human", "B10", 9.0, 12.0, 14.0, "Human input: a car reaches him at ~12.0 s; curled and thrown back at ~12.5 s.", "Hit by a car.")]),
 ("recovery", [ev("city-human", "B10", 12.0, 12.75, 38.6, "On the verge again at ~12.75 s; crosses, sneaks under the town fence, the road task ticked.", "A strip of road, not the level.")]),
 ("ending", [ev("home", "B11", 0.0, 24.0, 32.0, "The van at his tree, the carrier, the van away, him asleep, 'The End?', the title (28.1 s).", "Home.")]),
]
# Built but not filmed (the six town tasks, the dogs, the catcher's fight) are not "planned": they're left out here
# and named in the film's Verdict and in RIFF.md as unshown. Only what the build lacks is planned.
PLANNED = [("level-3", "The GDD 1.x third level, the block: never built (the pitch ledger's 'dropped').")]
cov = {"schema_version": 1, "game": {"name": "The Noise Next Door", "build_id": BUILD, "commit": "d54d16a",
       "build_id_method": "sha256 of `git ls-tree -r d54d16a`"},
       "captures": {k: {"build_id": BUILD, "method": m, "input_log": LOGS[k], "path": f"capture/{k}.mp4",
                        "sha256": h(f"capture/{k}.mp4")} for k, m in CAPS.items()},
       "features": [{"id": i, "status": "implemented", "evidence": e} for i, e in F] +
                   [{"id": i, "status": "planned", "reason": r, "evidence": []} for i, r in PLANNED]}
Path("coverage.json").write_text(json.dumps(cov, indent=2, ensure_ascii=False), encoding="utf-8")
print("coverage.json written")
