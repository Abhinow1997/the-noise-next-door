"""Makes the marshmallow trap's two sounds, for the city's finale (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's
finale, the catcher's arrival, the marshmallow trap, and home to his tree", step 3; STORYBOARD.md panel 13, "a snap and
a clang as the door shuts", and "a sad trombone goes 'wah-wah'").

Claude Code wrote this on 20 Dec 2026 to build them from plain synthesised tones and noise, as make_cart_sounds.py
builds the car park's. They aren't generated assets: no model made them, and nothing in them is downloaded.

  - assets/audio/sfx/carrier-slam.wav: a plastic pet carrier's wire door slamming shut, 0.6 s: a sharp snap (a click of
    noise), a hollow plastic thump (a low knock with a quick drop in pitch), and the wire door rattling, dying away.
  - assets/audio/sfx/sad-trombone.wav: the "wah-wah-wah-waaah", 2.8 s: four notes sliding down a semitone each (D, C#,
    C, then B held with a wobble), each a brassy tone (its harmonics, louder the brighter it gets) through a "wah" that
    opens and closes, as a plunger mute does.

48 kHz, 16-bit mono (for 3D). The same every time it's made (its noise from a seeded generator). Run it from the project
folder, then reimport:
    python design/sfx/make_trap_sounds.py
"""
import math
import random
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RATE = 48000
SFX = ROOT / "assets" / "audio" / "sfx"


def write(path, samples):
    data = b"".join(struct.pack("<h", max(-32767, min(32767, int(v * 32767)))) for v in samples)
    body = b"WAVEfmt " + struct.pack("<IHHIIHH", 16, 1, 1, RATE, RATE * 2, 2, 16)
    body += b"data" + struct.pack("<I", len(data)) + data
    path.write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)  # body starts with "WAVE": RIFF counts from it
    print(path, path.stat().st_size, "bytes,", len(samples), "samples")


def slam():
    rng = random.Random(2012)
    total = int(0.6 * RATE)
    out = []
    phase = 0.0
    rattle = [0.0] * 220
    for i in range(total):
        t = i / RATE
        # The snap: a few milliseconds of bright noise.
        snap = rng.uniform(-1.0, 1.0) * math.exp(-t / 0.004) * 0.9
        # The thump: a low knock, its pitch dropping fast, its body hollow (a touch of its octave).
        freq = 95.0 + 140.0 * math.exp(-t / 0.02)
        phase += 2 * math.pi * freq / RATE
        thump = (math.sin(phase) + 0.35 * math.sin(2 * phase)) * math.exp(-t / 0.07) * 0.8
        # The wire door's rattle: noise through a short ringing comb, in a few quick bursts.
        burst = sum(math.exp(-max(0.0, t - b) / 0.03) if t >= b else 0.0 for b in (0.0, 0.07, 0.13, 0.2))
        n = rng.uniform(-1.0, 1.0) * burst * 0.25
        k = i % len(rattle)
        r = n + 0.82 * rattle[k]
        rattle[k] = r
        tail = math.exp(-t / 0.18)
        v = snap + thump + r * 0.35 * tail
        out.append(math.tanh(1.4 * v) * 0.85)
    return out


def trombone():
    notes = [(293.66, 0.0, 0.42), (277.18, 0.5, 0.42), (261.63, 1.0, 0.42), (246.94, 1.5, 1.3)]
    total = int(2.85 * RATE)
    out = [0.0] * total
    for freq, start, length in notes:
        phase = 0.0
        held = length > 1.0
        for j in range(int(length * RATE)):
            i = int(start * RATE) + j
            if i >= total:
                break
            t = j / RATE
            # Each note slides in from a little sharp, and the last wobbles.
            f = freq * (1.0 + 0.03 * math.exp(-t / 0.04))
            if held:
                f *= 1.0 + 0.018 * math.sin(2 * math.pi * 5.5 * max(0.0, t - 0.25)) * min(1.0, max(0.0, t - 0.25) * 3)
            phase += 2 * math.pi * f / RATE
            # The "wah": the mute opening and closing, each note opening once (the last opening slowly, closing as
            # it dies away).
            if held:
                wah = min(1.0, t / 0.35) * max(0.0, 1.0 - max(0.0, t - 0.8) / 0.5)
            else:
                wah = math.sin(math.pi * min(1.0, t / length))
            bright = 0.25 + 0.75 * wah
            v = 0.0
            for h in range(1, 9):
                v += math.sin(h * phase) * (bright ** (h - 1)) / h
            env = min(1.0, t / 0.02) * min(1.0, (length - t) / 0.06)
            out[i] += v * env * (0.35 + 0.35 * wah)
    peak = max(abs(v) for v in out) or 1.0
    return [math.tanh(1.2 * v / peak) * 0.8 for v in out]


if __name__ == "__main__":
    write(SFX / "carrier-slam.wav", slam())
    write(SFX / "sad-trombone.wav", trombone())
