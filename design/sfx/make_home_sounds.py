"""Makes the ending's two sounds, for home at his tree (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's finale, the
catcher's arrival, the marshmallow trap, and home to his tree", step 4; STORYBOARD.md panel 14, "Hear: the engine
idling, a car door, the car fading away, then only crickets").

Claude Code wrote this on 20 Dec 2026 to build them from plain synthesised tones and noise, as make_trap_sounds.py builds
the carrier's slam and the trombone. They aren't generated assets: no model made them, and nothing in them is
downloaded.

  - assets/audio/sfx/car-door.wav: a van's door shut, 0.7 s: the latch's click, a deep hollow thunk (a low knock, its
    pitch dropping fast, with the door panel's resonance over it), a short metallic ring dying away, and a faint rattle.
  - assets/audio/sfx/crickets-loop.wav: the forest's crickets at night, 4 s, with a 'smpl' loop marker over the whole
    file: five near crickets, each chirping its own pitch (4.1 to 5.2 kHz) in its own rhythm, a chirp of three or four
    quick pulses, and a soft bed of farther ones. Every cricket's rhythm divides 4 s, so the loop has no seam.

48 kHz, 16-bit mono (for 3D). The same every time it's made (its noise and its far crickets from seeded generators).
Run it from the project folder, then reimport:
    python design/sfx/make_home_sounds.py
"""
import math
import random
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RATE = 48000
SFX = ROOT / "assets" / "audio" / "sfx"


def write(path, samples, loop=False):
    data = b"".join(struct.pack("<h", max(-32767, min(32767, int(v * 32767)))) for v in samples)
    body = b"WAVEfmt " + struct.pack("<IHHIIHH", 16, 1, 1, RATE, RATE * 2, 2, 16)
    body += b"data" + struct.pack("<I", len(data)) + data
    if loop:
        # A 'smpl' loop marker over the whole file, as make_cart_sounds.py's alarm has: its .import loops it from it
        # (edit/loop_mode 0, from the file).
        smpl = struct.pack("<9I", 0, 0, round(1e9 / RATE), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<6I", 0, 0, 0, len(samples), 0, 0)
        body += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    path.write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)  # body starts with "WAVE": RIFF counts from it
    print(path, path.stat().st_size, "bytes,", len(samples), "samples")


def car_door():
    rng = random.Random(1214)
    total = int(0.7 * RATE)
    out = []
    knock = 0.0
    panel = 0.0
    rattle = [0.0] * 160
    for i in range(total):
        t = i / RATE
        # The latch: a click of bright noise, a moment before the door lands.
        click = rng.uniform(-1.0, 1.0) * math.exp(-t / 0.003) * 0.5
        d = max(0.0, t - 0.012)
        landed = 1.0 if t >= 0.012 else 0.0
        # The thunk: a low knock dropping from 140 to 55 Hz, hollow (a touch of its octave).
        f = 55.0 + 85.0 * math.exp(-d / 0.025)
        knock += 2 * math.pi * f / RATE
        thunk = (math.sin(knock) + 0.3 * math.sin(2 * knock)) * math.exp(-d / 0.09) * 0.95 * landed
        # The door panel's resonance over it.
        panel += 2 * math.pi * 185.0 / RATE
        body = math.sin(panel) * math.exp(-d / 0.05) * 0.35 * landed
        # A short metallic ring: two inharmonic partials dying away.
        ring = (math.sin(2 * math.pi * 1240.0 * d) * 0.6 + math.sin(2 * math.pi * 2310.0 * d) * 0.4)
        ring *= math.exp(-d / 0.06) * 0.12 * landed
        # A faint rattle: noise through a short ringing comb.
        n = rng.uniform(-1.0, 1.0) * math.exp(-d / 0.02) * 0.2 * landed
        k = i % len(rattle)
        r = n + 0.75 * rattle[k]
        rattle[k] = r
        v = click + thunk + body + ring + r * 0.25 * math.exp(-d / 0.15)
        out.append(math.tanh(1.3 * v) * 0.85)
    return out


def crickets():
    length = 4.0
    total = int(length * RATE)
    out = [0.0] * total
    # (pitch Hz, chirp every s, pulses, pulse gap s, first chirp at s, loudness): each chirp period divides 4 s.
    near = [
        (4500.0, 0.5, 3, 0.034, 0.05, 0.30),
        (4850.0, 0.8, 4, 0.030, 0.31, 0.22),
        (4120.0, 1.0, 3, 0.038, 0.62, 0.26),
        (5200.0, 0.4, 3, 0.028, 0.17, 0.14),
        (4330.0, 2.0, 4, 0.036, 1.43, 0.20),
    ]
    rng = random.Random(8123)
    far = []
    for _ in range(14):
        period = rng.choice([0.25, 0.4, 0.5, 0.8, 1.0])
        far.append((rng.uniform(3900.0, 5600.0), period, rng.choice([2, 3]), rng.uniform(0.025, 0.04),
                    rng.uniform(0.0, period), rng.uniform(0.03, 0.06)))
    pulse_len = 0.016
    for pitch, period, pulses, gap, first, loud in near + far:
        chirps = int(round(length / period))
        for c in range(chirps):
            for p in range(pulses):
                start = (first + c * period + p * gap) % length
                s0 = int(start * RATE)
                for j in range(int(pulse_len * RATE)):
                    i = (s0 + j) % total
                    u = j / (pulse_len * RATE)
                    env = math.sin(math.pi * u) ** 2
                    # The pulse rises a touch in pitch, as a cricket's wing stroke does.
                    tt = j / RATE
                    v = math.sin(2 * math.pi * pitch * (1.0 + 0.01 * u) * tt)
                    out[i] += v * env * loud * (1.0 - 0.15 * p / pulses)
    peak = max(abs(v) for v in out) or 1.0
    return [math.tanh(1.1 * v / peak) * 0.55 for v in out]


if __name__ == "__main__":
    write(SFX / "car-door.wav", car_door())
    write(SFX / "crickets-loop.wav", crickets(), loop=True)
