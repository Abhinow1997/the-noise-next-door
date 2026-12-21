"""Makes the car park's two sounds, for its shopping cart task (CHANGE-BRIEF.md, revised 20 Dec 2026: "what the city
builds, the car park's shopping cart"; the author's pick "Just a racket": a parked car hit, its alarm goes off).

Claude Code wrote this on 20 Dec 2026 to build them from plain synthesised tones and noise, as make_car_sounds.py builds
the traffic's and make_phone_ding.py the customer's ding. They aren't generated assets: no model made them, and nothing
in them is downloaded.

  - assets/audio/sfx/car-alarm.wav: a car alarm, 2 s, with a 'smpl' loop marker over the whole file: a second of a fast
    warble between two tones (950 and 1250 Hz, eight changes a second), then a second of four rising whoops (600 to
    1500 Hz), each a harsh square-ish wave (its first three odd harmonics) a little clipped, as a cheap alarm's horn
    sounds.
  - assets/audio/sfx/cart-crash.wav: a shopping cart slamming into a row of others, 0.9 s: a low thud, a burst of
    rattling metal (noise through a ringing comb), and a few clanging inharmonic partials dying away.

48 kHz, 16-bit mono (for 3D). The same every time it's made (its noise from a seeded generator). Run it from the project
folder, then reimport:
    python design/sfx/make_cart_sounds.py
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
        # A 'smpl' loop marker over the whole file, as make_car_sounds.py's engines have: its .import loops it from it
        # (edit/loop_mode 0, from the file).
        smpl = struct.pack("<9I", 0, 0, round(1e9 / RATE), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<6I", 0, 0, 0, len(samples), 0, 0)
        body += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    path.write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)  # body starts with "WAVE": RIFF counts from it
    print(path, path.stat().st_size, "bytes,", len(samples), "samples")


def alarm():
    total = 2 * RATE
    out = []
    phase = 0.0
    for i in range(total):
        t = i / RATE
        if t < 1.0:
            freq = 950.0 if int(t * 8) % 2 == 0 else 1250.0
        else:
            w = ((t - 1.0) * 4.0) % 1.0
            freq = 600.0 + 900.0 * w
        phase += 2 * math.pi * freq / RATE
        v = math.sin(phase) + math.sin(3 * phase) / 3 + math.sin(5 * phase) / 5
        v = math.tanh(1.6 * v) * 0.55
        # A few milliseconds' fade at each end, so the loop's seam doesn't click.
        edge = min(1.0, i / (0.004 * RATE), (total - 1 - i) / (0.004 * RATE))
        out.append(v * edge)
    return out


def crash():
    total = int(0.9 * RATE)
    rng = random.Random(2012)
    out = [0.0] * total
    # The thud.
    for i in range(int(0.25 * RATE)):
        t = i / RATE
        out[i] += 0.7 * math.exp(-t * 22.0) * math.sin(2 * math.pi * (95.0 - 40.0 * t) * t)
    # The rattle: noise through a comb that rings at a metal cage's pitch, dying away.
    delay = int(RATE / 410.0)
    comb = [0.0] * total
    for i in range(total):
        t = i / RATE
        noise = (rng.random() * 2 - 1) * math.exp(-t * 7.0)
        comb[i] = noise + (0.6 * comb[i - delay] if i >= delay else 0.0)
        out[i] += 0.22 * comb[i]
    # The clangs.
    for freq, amp, decay in ((523.0, 0.25, 6.0), (1187.0, 0.18, 8.0), (1731.0, 0.12, 9.0), (2412.0, 0.08, 11.0)):
        for i in range(total):
            t = i / RATE
            out[i] += amp * math.exp(-t * decay) * math.sin(2 * math.pi * freq * t)
    peak = max(abs(v) for v in out)
    return [0.85 * v / peak for v in out]


def main():
    write(SFX / "car-alarm.wav", alarm(), loop=True)
    write(SFX / "cart-crash.wav", crash())


if __name__ == "__main__":
    main()
