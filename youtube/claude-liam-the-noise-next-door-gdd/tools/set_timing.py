#!/usr/bin/env python3
"""Time Film 2's Remotion beats to their measured narration, after generate_audio_kokoro.py and pad_audio.py.

    python tools/set_timing.py

Each beat's durationSeconds becomes its actual_duration_s. A board's cards light in turn, spread evenly from 15 % to
75 % of the beat, in the order the narration takes them up (written so).
"""
import json
import re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]


def main() -> None:
    p = REEL / "beat_sheet.json"
    sheet = json.loads(p.read_text(encoding="utf-8"))
    for beat in sheet["beats"]:
        props = beat.get("shot", {}).get("remotion", {}).get("props")
        dur = beat.get("actual_duration_s")
        if props is None or not dur:
            continue
        if "durationSeconds" in props or beat["shot"]["remotion"]["pattern"] in (
                "GodotDesignBoard", "GodotDesignFigure", "LectureEvidenceTable", "ClaudeVerdictArtifact"):
            props["durationSeconds"] = round(float(dur), 3)
        cards = props.get("cards")
        if cards and beat["shot"]["remotion"]["pattern"] in ("GodotDesignBoard", "GodotDesignFigure"):
            lead = float(beat.get("lead_silence_s", 0))
            n = len(cards)
            cues = [{"at": round(lead + (dur - lead) * (0.15 + 0.6 * i / max(1, n - 1)), 2), "card": i}
                    for i in range(n)]
            props["cues"] = cues
        print(beat["beat_id"], props.get("durationSeconds"), [q["at"] for q in props.get("cues", [])] or "")
    p.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
