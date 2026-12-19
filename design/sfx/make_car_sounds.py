"""Makes the city's traffic sounds: the cars' and the trucks' engines, and their horns.

Asked for on 17 Dec 2026 ("add the sfx for the cars zooms and random horns": the city's highway, highway.gd and
road_car.gd; CHANGE-BRIEF.md's revision "what phase 2 of the city builds, its third piece, the cars' sounds"). Claude Code
wrote this to build them from plain synthesised sounds, as make_happy_birthday.py builds the cake's music. They aren't
generated assets: no model made them, and nothing in them is downloaded.

  - assets/audio/sfx/car-engine.wav and truck-engine.wav: a loop each, heard from the car as it goes (road_car.gd). The
    zoom is the game's: each car raises its engine's pitch as it comes and drops it as it goes, and its loudness falls
    off with how far away it is. Each loop is an engine's firing note and its overtones, lowered as a muffler would, a
    slow throb, the tyres' roar (noise from 150 to 900 Hz, a truck's lower) and a little wind; the truck's is a diesel,
    lower and rougher, with a clatter on each firing. Every tone fits a whole number of times into the loop, and the
    noise's end is blended into its start, so there's no click at the wrap.
  - car-horn-1.wav, car-horn-2.wav and car-horn-3.wav: a car's two-tone electric horn, each a different car's (its two
    notes a major third apart, buzzy, as such horns are): one beep, a double beep, and a long blare.
  - truck-horn.wav: a truck's air horn, three notes of a chord, lower and softer-edged.

The output is 48 kHz, 16-bit mono (for 3D). The engines have a 'smpl' loop marker over the whole file, as
happy-birthday.wav has, and their .import loops them from it (edit/loop_mode 0, from the file). Each is the same every
time it's made (the noise comes from a seeded generator).

Run it from the project folder, then reimport (Godot's --import):
    python design/sfx/make_car_sounds.py
"""
import math
import random
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/audio/sfx"

RATE = 48000
LOOP = 2.0
SEED = 1717


def write(path, samples, loop=False):
    data = bytearray()
    for x in samples:
        data += struct.pack("<h", max(-32768, min(32767, round(x * 32767))))
    fmt = struct.pack("<HHIIHH", 1, 1, RATE, RATE * 2, 2, 16)
    body = b"WAVE" + b"fmt " + struct.pack("<I", len(fmt)) + fmt
    body += b"data" + struct.pack("<I", len(data)) + bytes(data)
    if loop:
        smpl = struct.pack("<9I", 0, 0, round(1e9 / RATE), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<6I", 0, 0, 0, len(samples), 0, 0)
        body += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)


def peak_to(samples, db):
    top = max(abs(x) for x in samples) or 1.0
    g = 10 ** (db / 20) / top
    return [x * g for x in samples]


def lowpass(xs, hz):
    a = 1.0 - math.exp(-2.0 * math.pi * hz / RATE)
    y = 0.0
    out = []
    for x in xs:
        y += a * (x - y)
        out.append(y)
    return out


def highpass(xs, hz):
    low = lowpass(xs, hz)
    return [x - l for x, l in zip(xs, low)]


def looped_noise(rng, n, lo_hz, hi_hz, blend):
    """Noise from lo_hz to hi_hz, n samples long, its end blended into its start over `blend` samples (equal power)."""
    warm = RATE // 10
    raw = [rng.uniform(-1.0, 1.0) for _ in range(warm + n + blend)]
    band = lowpass(highpass(raw, lo_hz), hi_hz)[warm:]
    out = band[:n]
    for i in range(blend):
        t = i / blend
        out[i] = out[i] * math.sin(t * math.pi / 2) + band[n + i] * math.cos(t * math.pi / 2)
    return out


def engine(f0, harmonics, cutoff, half_orders, throb_hz, throb, roar_band, roar, wind, clatter, rng):
    """A loop LOOP long: the firing note f0 and its overtones (each lowered as a one-pole filter at `cutoff` would), a
    little of the half orders (an uneven engine's), a throb, the tyres' roar and the wind, and a clatter per firing."""
    n = round(LOOP * RATE)
    tone = [0.0] * n
    parts = []
    for h in range(1, harmonics + 1):
        parts.append((f0 * h, 1.0 / h ** 1.1))
    for h in range(1, harmonics, 2):
        parts.append((f0 * h * 0.5, half_orders / h))
    for f, a in parts:
        # A whole number of times into the loop.
        f = round(f * LOOP) / LOOP
        a /= math.sqrt(1.0 + (f / cutoff) ** 2)
        phase = rng.uniform(0.0, 2.0 * math.pi)
        w = 2.0 * math.pi * f / RATE
        for i in range(n):
            tone[i] += a * math.sin(w * i + phase)
    throb_hz = round(throb_hz * LOOP) / LOOP
    for i in range(n):
        tone[i] *= 1.0 + throb * math.sin(2.0 * math.pi * throb_hz * i / RATE)
    top = max(abs(x) for x in tone)
    tone = [x / top for x in tone]
    blend = RATE // 20
    tyres = looped_noise(rng, n, roar_band[0], roar_band[1], blend)
    top = max(abs(x) for x in tyres)
    tyres = [x / top for x in tyres]
    air = looped_noise(rng, n, 2000.0, 6000.0, blend)
    top = max(abs(x) for x in air)
    air = [x / top for x in air]
    out = [0.55 * t + roar * r + wind * a for t, r, a in zip(tone, tyres, air)]
    if clatter > 0.0:
        # A short burst of noise on each firing, its tail carried round the loop's end.
        knock = looped_noise(rng, n, 600.0, 3000.0, blend)
        top = max(abs(x) for x in knock)
        period = RATE / (round(f0 * LOOP) / LOOP)
        for i in range(n):
            since = (i % period) / RATE
            out[i] += clatter * knock[i] / top * math.exp(-since / 0.004)
    return peak_to(out, -3.0)


def horn(notes, beeps, buzz, attack, release, bend, cutoff, rng):
    """A horn: `notes` (Hz) sounding together, each with its overtones, made buzzy by soft clipping (`buzz`), sounding
    for each (start, length) of `beeps` (s), rising into its pitch by `bend` (a share) over its attack."""
    end = max(s + l for s, l in beeps) + release + 0.02
    n = round(end * RATE)
    out = [0.0] * n
    for start, length in beeps:
        phases = [rng.uniform(0.0, 2.0 * math.pi) for _ in notes]
        i0 = round(start * RATE)
        i1 = min(n, round((start + length + release) * RATE))
        acc = list(phases)
        for i in range(i0, i1):
            t = (i - i0) / RATE
            if t < attack:
                env = t / attack
            elif t < length:
                env = 1.0
            else:
                env = max(0.0, 1.0 - (t - length) / release)
            pitch = 1.0 - bend * math.exp(-t / max(attack, 1e-3))
            x = 0.0
            for k, f in enumerate(notes):
                acc[k] += 2.0 * math.pi * f * pitch / RATE
                for h in range(1, 9):
                    if f * h > cutoff * 2.5:
                        break
                    x += math.sin(acc[k] * h) / h
            out[i] += env * math.tanh(buzz * x / len(notes)) / math.tanh(buzz)
    out = lowpass(out, cutoff)
    return peak_to(out, -1.0)


def main():
    rng = random.Random(SEED)
    car = engine(f0=92.0, harmonics=14, cutoff=900.0, half_orders=0.25, throb_hz=3.5, throb=0.08,
                 roar_band=(150.0, 900.0), roar=0.38, wind=0.07, clatter=0.0, rng=rng)
    write(OUT / "car-engine.wav", car, loop=True)
    truck = engine(f0=47.0, harmonics=22, cutoff=650.0, half_orders=0.4, throb_hz=2.5, throb=0.12,
                   roar_band=(90.0, 600.0), roar=0.45, wind=0.05, clatter=0.22, rng=rng)
    write(OUT / "truck-engine.wav", truck, loop=True)
    write(OUT / "car-horn-1.wav", horn([420.0, 525.0], [(0.0, 0.30)], 2.2, 0.008, 0.035, 0.015, 3500.0, rng))
    write(OUT / "car-horn-2.wav", horn([466.0, 587.0], [(0.0, 0.12), (0.19, 0.17)], 2.6, 0.006, 0.03, 0.01, 4000.0, rng))
    write(OUT / "car-horn-3.wav", horn([392.0, 494.0], [(0.0, 0.85)], 2.0, 0.01, 0.06, 0.02, 3200.0, rng))
    write(OUT / "truck-horn.wav", horn([185.0, 233.0, 277.0], [(0.0, 0.9)], 1.4, 0.035, 0.12, 0.04, 1600.0, rng))
    for name in ["car-engine", "truck-engine", "car-horn-1", "car-horn-2", "car-horn-3", "truck-horn"]:
        p = OUT / (name + ".wav")
        print(f"{p.relative_to(ROOT)}: {p.stat().st_size} bytes")


if __name__ == "__main__":
    main()
