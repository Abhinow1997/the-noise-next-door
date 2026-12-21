"""Makes the catcher's fight's two sounds (CHANGE-BRIEF.md, revised 20 Dec 2026: "the catcher's fight, read his swings",
piece 4: "a whoosh for each swing and a thwack as a net lands").

Claude Code wrote this on 20 Dec 2026 to build them from plain synthesised noise and tones, as make_cart_sounds.py builds
the car park's and make_trap_sounds.py the carrier's slam. They aren't generated assets: no model made them, and nothing
in them is downloaded.

  - assets/audio/sfx/net-whoosh.wav: a net swung hard through the air, 0.45 s: noise through a band-pass whose middle
    sweeps up from 400 to 2200 Hz and back down, swelling and dying away, with a faint flutter of the mesh.
  - assets/audio/sfx/net-thwack.wav: a net slapped down on something, 0.35 s: a soft low thump, a crack of noise, and the
    mesh's rattle dying away.

48 kHz, 16-bit mono (for 3D). The same every time it's made (its noise from a seeded generator). Run it from the project
folder, then reimport:
    python design/sfx/make_fight_sounds.py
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


def bandpass(rng, n, centre, q=2.2):
    """Noise through a two-pole band-pass whose middle is centre(i) Hz at sample i."""
    out, y1, y2 = [], 0.0, 0.0
    for i in range(n):
        f = centre(i)
        r = math.exp(-math.pi * f / q / RATE)
        c = 2.0 * r * math.cos(2.0 * math.pi * f / RATE)
        y = (1.0 - r) * (rng.uniform(-1.0, 1.0)) + c * y1 - r * r * y2
        y2, y1 = y1, y
        out.append(y)
    return out


def whoosh():
    rng = random.Random(2012)
    n = int(0.45 * RATE)
    sweep = lambda i: 400.0 + 1800.0 * math.sin(math.pi * min(1.0, i / n * 1.15))
    raw = bandpass(rng, n, sweep)
    peak = max(abs(v) for v in raw) or 1.0
    out = []
    for i, v in enumerate(raw):
        t = i / n
        env = math.sin(math.pi * t) ** 1.6
        flutter = 1.0 + 0.25 * math.sin(2 * math.pi * 38.0 * i / RATE)
        out.append(v / peak * env * flutter * 0.8)
    return out


def thwack():
    rng = random.Random(2013)
    n = int(0.35 * RATE)
    rattle = bandpass(rng, n, lambda i: 3200.0, 6.0)
    rp = max(abs(v) for v in rattle) or 1.0
    out = []
    for i in range(n):
        t = i / RATE
        thump = math.sin(2 * math.pi * (95.0 - 40.0 * t / 0.35) * t) * math.exp(-t * 22.0) * 0.9
        crack = rng.uniform(-1.0, 1.0) * math.exp(-t * 90.0) * 0.6
        mesh = rattle[i] / rp * math.exp(-t * 14.0) * 0.35
        edge = min(1.0, i / (0.001 * RATE), (n - 1 - i) / (0.004 * RATE))
        out.append(math.tanh((thump + crack + mesh) * 1.2) * 0.85 * edge)
    return out


if __name__ == "__main__":
    write(SFX / "net-whoosh.wav", whoosh())
    write(SFX / "net-thwack.wav", thwack())
