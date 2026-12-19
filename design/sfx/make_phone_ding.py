"""Makes the customer's phone ding, for the diner's patio (task 2, "Pinch the pie while they scroll"; the canvas's hint:
"Wait for the phone ding").

Asked for on 18 Dec 2026, with the customer (CHANGE-BRIEF.md's revision "what phase 3 of the city builds, the customer
and the pie"). Claude Code wrote this to build it from plain synthesised tones, as make_car_sounds.py builds the
traffic's. It isn't a generated asset: no model made it, and nothing in it is downloaded.

  - assets/audio/sfx/phone-ding.wav: a phone's message chime, two soft bell notes a fifth apart (E6, then B6), each a
    sine with a little of its octave and a quick fade, 0.55 s in all.

48 kHz, 16-bit mono (for 3D). The same every time it's made. Run it from the project folder, then reimport:
    python design/sfx/make_phone_ding.py
"""
import math
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RATE = 48000
OUT = ROOT / "assets" / "audio" / "sfx" / "phone-ding.wav"


def note(freq, start, length, total):
    out = [0.0] * total
    for i in range(int(start * RATE), min(total, int((start + length) * RATE))):
        t = i / RATE - start
        env = min(1.0, t / 0.004) * math.exp(-t * 9.0)
        out[i] = env * (math.sin(2 * math.pi * freq * t) + 0.25 * math.sin(4 * math.pi * freq * t))
    return out


def main():
    total = int(0.55 * RATE)
    a = note(1318.5, 0.0, 0.4, total)
    b = note(1975.5, 0.12, 0.43, total)
    mix = [0.42 * (x + y) for x, y in zip(a, b)]
    data = b"".join(struct.pack("<h", max(-32767, min(32767, int(v * 32767)))) for v in mix)
    head = b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVEfmt " + struct.pack("<IHHIIHH", 16, 1, 1, RATE, RATE * 2, 2, 16)
    OUT.write_bytes(head + b"data" + struct.pack("<I", len(data)) + data)
    print(OUT, OUT.stat().st_size, "bytes")


if __name__ == "__main__":
    main()
