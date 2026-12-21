#!/usr/bin/env python3
"""Apply a beat's lead_silence_s (B01's typing head start) and tail_hold_s (the outro's 1.0 s hold) to its narration
file, after generate_audio_kokoro.py, and set actual_duration_s to the padded length (the compiler wants a beat's
length within 0.15 s of its audio). Run once per fresh narration: a file already padded (pad_applied_s) is skipped.

    python tools/pad_audio.py --reel <reel>
"""
import argparse
import json
import subprocess
from pathlib import Path


def probe(path: Path) -> float:
    return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0",
                                 str(path)], capture_output=True, text=True, check=True).stdout.strip())


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--reel", required=True)
    reel = Path(ap.parse_args().reel).resolve()
    sheet_path = reel / "beat_sheet.json"
    sheet = json.loads(sheet_path.read_text(encoding="utf-8"))
    for beat in sheet["beats"]:
        lead, tail = float(beat.get("lead_silence_s", 0)), float(beat.get("tail_hold_s", 0))
        if not (lead or tail):
            continue
        mp3 = reel / beat.get("audio_file", f"mp3/beat-{beat['beat_id']}.mp3")
        now = probe(mp3)
        if abs(beat.get("pad_applied_s", -1) - now) < 0.02:
            print(beat["beat_id"], "already padded")
            continue
        tmp = mp3.with_name(mp3.stem + "-pad.mp3")
        af = []
        if lead:
            af.append(f"adelay={int(lead * 1000)}:all=1")
        if tail:
            af.append(f"apad=pad_dur={tail}")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(mp3), "-af", ",".join(af), "-c:a", "libmp3lame",
                        "-q:a", "2", str(tmp)], check=True)
        tmp.replace(mp3)
        beat["audio_file"] = mp3.relative_to(reel).as_posix()
        beat["pad_applied_s"] = probe(mp3)
        beat["actual_duration_s"] = round(beat["pad_applied_s"], 3)
        print(f"{beat['beat_id']}: {now:.2f} s + lead {lead} + tail {tail} = {beat['actual_duration_s']} s")
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
