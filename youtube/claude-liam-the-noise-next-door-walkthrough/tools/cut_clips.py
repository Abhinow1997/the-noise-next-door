#!/usr/bin/env python3
"""Cut a film's gameplay beats from its scripted-input takes, at 4K, and mix the game's sound under the narration.

Adapted on 20 Dec 2026 from pitch/tools/cut_clips.py (Assignment 8's, 1080p, human input, muted) for Assignment 10's
films: native 3840 x 2160 takes, scripted input, the game's audio kept quietly under Liam.

    python tools/cut_clips.py --reel <reel>          (after generate_audio_kokoro.py has measured the narration)

Reads <reel>/capture/clips.json:
    {"label": "SCRIPTED INPUT · not a playtest", "revision": "<sha7>",
     "takes": {"camp": {"start": "F1 start point 'fire'"}},
     "segments": [{"beat": "B04", "take": "camp", "start": 0.0, "end": 9.5, "note": "..."}],
     "game_db": -16}
Each gameplay beat gets, in <reel>/media/<beat>.mp4:
- each segment at its real speed (never retimed), 30 fps, its frames as captured;
- the game's picture at 80 % (3072 x 1728) inside the 5 % title-safe box on a dark matte, the presentation the pitch
  used (the toolkit's, godot-trailer "Traps already met"), so the label never covers the game's own text;
- under it, in the matte, "<label> · <take's start> · <revision>" at 80 px, and the segment's note on a second line;
- if the narration is longer than the action, the last frame held for the rest, labelled "HELD FRAME".
And in <reel>/mp3/mix-<beat>.mp3: the beat's narration (Kokoro) over the segment's own game audio at game_db, the
game audio carrying on alone where the action outlasts the words; exactly as long as the clip. The beat's audio_file
and actual_duration_s are set to it. It writes each beat's qc declaration (the label's regions), and prints hashes.
"""
import argparse
import hashlib
import json
import os
import subprocess
import tempfile
from pathlib import Path

FPS = 30
W, H = 3840, 2160
GAME_W, GAME_H = 3072, 1728
GAME_X, GAME_Y = (W - GAME_W) // 2, 108
MATTE = "0b0d10"
SIZE = 80
X = GAME_X
Y2 = 1958
Y = Y2 - 104
FONT_FILE = Path(__file__).resolve().parents[4] / "brutalist.art/runtime/fonts/Inter/static/Inter_28pt-Medium.ttf"
FONT = ""


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def run(cmd, cwd):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit(f"ffmpeg failed: {' '.join(map(str, cmd))}\n{r.stderr[-1500:]}")
    return r


def probe(path: Path) -> float:
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         capture_output=True, text=True, check=True).stdout
    return float(out.strip())


def text_filter(textfile: str, x: int, y: int, enable: str = "", box: bool = False) -> str:
    f = f"drawtext=fontfile={FONT}:textfile={textfile}:x={x}:y={y}:fontsize={SIZE}:fontcolor=white"
    if box:
        f += ":box=1:boxcolor=black@0.7:boxborderw=20"
    return f + (f":enable='{enable}'" if enable else "")


def label_boxes(lines) -> list:
    from PIL import ImageFont
    font = ImageFont.truetype(str(FONT_FILE), SIZE)
    boxes = []
    for label, text, y in lines:
        width = font.getlength(text)
        if X + width > W - 192:
            raise SystemExit(f"label line runs past the title-safe edge ({X + width:.0f} px): {text}")
        box = [(X - 16) / W, (y + 4) / H, (X + width + 16) / W, (y + 106) / H]
        boxes.append({"label": label, "box": [round(v, 4) for v in box]})
    return boxes


def lines_for(plan, segs) -> list:
    take = plan["takes"][segs[0]["take"]]
    lines = [("capture label", f"{take.get('label', plan['label'])} · {take['start']} · {take.get('revision', plan['revision'])}", Y)]
    notes = {s["note"] for s in segs if s.get("note")}
    if len(notes) > 1:
        raise SystemExit(f"{segs[0]['beat']}: one note a beat, not {sorted(notes)}")
    if notes:
        lines.append(("note", notes.pop(), Y2))
    return lines


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--reel", required=True)
    reel = Path(ap.parse_args().reel).resolve()
    global FONT
    FONT = os.path.relpath(FONT_FILE, reel).replace("\\", "/")
    plan = json.loads((reel / "capture" / "clips.json").read_text(encoding="utf-8"))
    sheet_path = reel / "beat_sheet.json"
    sheet = json.loads(sheet_path.read_text(encoding="utf-8"))
    game_db = float(plan.get("game_db", -16))
    beats = {}
    for seg in plan["segments"]:
        beats.setdefault(seg["beat"], []).append(seg)
    takes = {}
    for take in sorted({s["take"] for s in plan["segments"]}):
        p = reel / "capture" / f"{take}.mp4"
        if not p.is_file():
            raise SystemExit(f"no capture/{take}.mp4")
        takes[take] = p
        print(f"take {p.name} sha256 {sha256(p)}")
    (reel / "media").mkdir(exist_ok=True)
    by_id = {b["beat_id"]: b for b in sheet["beats"]}
    with tempfile.TemporaryDirectory(dir=reel) as tmp:
        work = Path(tmp)
        rel = work.name
        (work / "held.txt").write_text("HELD FRAME", encoding="utf-8")
        for beat_id, segs in beats.items():
            beat = by_id[beat_id]
            narration = reel / f"mp3/beat-{beat_id}.mp3"
            if not narration.is_file():
                raise SystemExit(f"{beat_id}: no narration yet (mp3/beat-{beat_id}.mp3)")
            words = probe(narration)
            texts = []
            lines = lines_for(plan, segs)
            for i, (_, text, y) in enumerate(lines):
                (work / f"{beat_id}-line{i}.txt").write_text(text, encoding="utf-8")
                texts.append(text_filter(f"{rel}/{beat_id}-line{i}.txt", X, y))
            parts, sounds = [], []
            for i, seg in enumerate(segs):
                vf = [f"fps={FPS}", f"scale={GAME_W}:{GAME_H}:flags=lanczos:out_range=tv",
                      f"pad={W}:{H}:{GAME_X}:{GAME_Y}:color=0x{MATTE}", "setsar=1"] + texts
                part = work / f"{beat_id}-{i}.mp4"
                run(["ffmpeg", "-v", "error", "-y", "-ss", f"{seg['start']:.3f}", "-to", f"{seg['end']:.3f}",
                     "-i", f"capture/{takes[seg['take']].name}", "-vf", ",".join(vf), "-an",
                     "-c:v", "h264_nvenc", "-preset", "p5", "-rc", "vbr", "-cq", "16", "-b:v", "0",
                     "-pix_fmt", "yuv420p", "-color_range", "tv", str(part)], reel)
                parts.append(part)
                snd = work / f"{beat_id}-{i}.wav"
                run(["ffmpeg", "-v", "error", "-y", "-ss", f"{seg['start']:.3f}", "-to", f"{seg['end']:.3f}",
                     "-i", f"capture/{takes[seg['take']].name}", "-vn", "-ar", "48000", "-ac", "2", str(snd)], reel)
                sounds.append(snd)
            action = sum(s["end"] - s["start"] for s in segs)
            frames = round(max(words + 0.25, action) * FPS)
            total = frames / FPS
            hold = total - action
            listing = work / f"{beat_id}.txt"
            listing.write_text("".join(f"file '{p.name}'\n" for p in parts), encoding="utf-8")
            vf = f"tpad=stop_mode=clone:stop_duration={hold:.3f}" if hold > 0.02 else "null"
            if hold > 0.02:
                vf += "," + text_filter(f"{rel}/held.txt", GAME_X + 28, GAME_Y + 28, f"gte(t,{action:.3f})", box=True)
            out = reel / "media" / f"{beat_id}.mp4"
            run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(listing), "-vf", vf,
                 "-frames:v", str(frames), "-an", "-c:v", "h264_nvenc", "-preset", "p5", "-rc", "vbr", "-cq", "16",
                 "-b:v", "0", "-pix_fmt", "yuv420p", "-r", str(FPS), str(out)], reel)
            # The sound: the game's own audio for the action (silence over a held frame), Liam on top.
            slist = work / f"{beat_id}-snd.txt"
            slist.write_text("".join(f"file '{p.name}'\n" for p in sounds), encoding="utf-8")
            mix = reel / "mp3" / f"mix-{beat_id}.mp3"
            run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(slist), "-i", str(narration),
                 "-filter_complex",
                 f"[0:a]volume={game_db}dB,apad,atrim=0:{total:.6f}[g];"
                 f"[1:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:{total:.6f}[n];"
                 f"[g][n]amix=inputs=2:duration=first:normalize=0,atrim=0:{total:.6f}[a]",
                 "-map", "[a]", "-ar", "48000", "-c:a", "libmp3lame", "-q:a", "2", str(mix)], reel)
            beat["audio_file"] = f"mp3/mix-{beat_id}.mp3"
            beat["actual_duration_s"] = round(total, 6)
            beat["narration_measured_s"] = round(words, 3)
            beat["game_audio_db"] = game_db
            regions = label_boxes(lines)
            beat["qc"] = {
                "typography_regions": regions,
                "typography_fill": f"#{MATTE}",
                "typography_reason": ("The picture is the game as captured at 3840 x 2160, shown at 80 % inside the "
                                      "title-safe box; its HUD is the game's own text at its own size. The film's own "
                                      "type on this beat is the label in the matte under the picture: these are its "
                                      "lines, measured from the font and size tools/cut_clips.py draws them with."),
                "contrast_regions": regions,
                "contrast_reason": ("The picture is the game's night scene, dark by design; the text a viewer must "
                                    "read here is the burned-in label, white on the matte, measured there."),
            }
            print(f"{beat_id}: {action:.2f} s of play, {hold:.2f} s held, words {words:.2f} s, "
                  f"media sha256 {sha256(out)}, mix {probe(mix):.3f} s")
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
