"""Makes Happy Birthday, the camp's music once the camper's cake is coming out.

Asked for on 9 Dec 2026 ("also when it intiates the happy birthday music starts": the cake, the girl's birthday, once
every one of the camp's tasks is done; camp_finale.gd). There was no track, so Claude Code wrote this to build one from
plain synthesised sounds, as make_party_beat.py builds the party's. It isn't a generated asset: no model made it. The
tune, "Happy Birthday to You", is in the public domain; this is its melody alone, arranged here.

It's a music-box waltz in F on the level music's beat grid, so the game keeps its time as it keeps the forest loop's
(campsite.gd `_keep_the_beat`: the dancers, the speaker's thump and the sound waves):
  - its beat is the forest loop's (16 bars in 41.768 s, 91.94 beats a minute), and like that loop it starts 50 ms
    before its first beat;
  - it's 24 beats long, a multiple of the dance's 4 and the waves' 8, so they don't jump at the wrap. It starts on the
    pickup ("Hap-py"), so the tune comes in from its start, and its last "you" is held two beats into the next pickup;
  - the tune on a bell-like pluck, an octave up (C5 to C6), with the waltz under it: a round bass on each bar's first
    beat and soft chords on its second and third (F, C7, C7, F, F, Bb, F with C7, F), a soft kick on the first and a
    quiet shaker on the other two;
  - each note's tail carries on round the loop's end into its start, so there's no click at the wrap.
It's levelled to the forest loop's loudness (its RMS), never over -1 dBFS.

The output is 48 kHz, 16-bit mono, with a 'smpl' loop marker over the whole file (the same layout as forest-loop.wav),
and its .import loops it (edit/loop_mode 2). It's the same every time it's run (the noise comes from a seeded
generator).

Run it from the project folder:
    python design/music/make_happy_birthday.py
"""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LEVEL_LOOP = ROOT / "assets/audio/music/forest-loop.wav"
OUT = ROOT / "assets/audio/music/happy-birthday.wav"

RATE = 48000
BEATS = 24
# The level loop starts this far before its first downbeat.
DOWNBEAT = 0.05
PEAK = 0.89     # -1 dBFS

C5, D5, E5, F5, G5, A5, BB5, C6 = 523.251, 587.330, 659.255, 698.456, 783.991, 880.0, 932.328, 1046.502
F3, A3, C4, E3, G3, BB3, D4 = 174.614, 220.0, 261.626, 164.814, 195.998, 233.082, 293.665
F2, C3, BB2 = 87.307, 130.813, 116.541
# The tune: (beat from the pickup, length in beats, note).
TUNE = [
    (0, 0.75, C5), (0.75, 0.25, C5),
    (1, 1, D5), (2, 1, C5), (3, 1, F5),
    (4, 2, E5), (6, 0.75, C5), (6.75, 0.25, C5),
    (7, 1, D5), (8, 1, C5), (9, 1, G5),
    (10, 2, F5), (12, 0.75, C5), (12.75, 0.25, C5),
    (13, 1, C6), (14, 1, A5), (15, 1, F5),
    (16, 1, E5), (17, 1, D5), (18, 0.75, BB5), (18.75, 0.25, BB5),
    (19, 1, A5), (20, 1, F5), (21, 1, G5),
    (22, 2, F5),
]
F_CHORD, C7_CHORD, BB_CHORD = [F3, A3, C4], [E3, G3, BB3, C4], [F3, BB3, D4]
# Each bar from beat 1 (the pickup's beat 0 is bar 8's third): its bass, and its chords on its second and third beats.
BARS = [
    (F2, F_CHORD, F_CHORD), (C3, C7_CHORD, C7_CHORD), (C3, C7_CHORD, C7_CHORD), (F2, F_CHORD, F_CHORD),
    (F2, F_CHORD, F_CHORD), (BB2, BB_CHORD, BB_CHORD), (F2, F_CHORD, C7_CHORD), (F2, F_CHORD, F_CHORD),
]
GAIN = {"tune": 0.34, "bass": 0.36, "chord": 0.09, "kick": 0.42, "shaker": 0.05}


def main():
    with wave.open(str(LEVEL_LOOP)) as w:
        level_frames, level_rate = w.getnframes(), w.getframerate()
        level_width, level_channels = w.getsampwidth(), w.getnchannels()
        raw = w.readframes(level_frames)
    beat = level_frames / level_rate / 64           # 16 bars of 4
    frames = round(BEATS * beat * RATE)
    mix = [0.0] * frames
    rng = random.Random(9122026)

    def add(at_beat, samples, gain):
        """Adds `samples` from beat `at_beat` (from the first downbeat), wrapping round the end of the loop so its
        tail carries on at the start."""
        start = round((DOWNBEAT + at_beat * beat) * RATE)
        for i, s in enumerate(samples):
            mix[(start + i) % frames] += s * gain

    for at, length, note in TUNE:
        add(at, bell(note, length * beat), GAIN["tune"])
    for k, (root, chord2, chord3) in enumerate(BARS):
        first = 1 + 3 * k
        add(first, bass(root, beat * 0.9), GAIN["bass"])
        add(first, kick(), GAIN["kick"])
        for offset, chord in ((1, chord2), (2, chord3)):
            for note in chord:
                add(first + offset, soft(note), GAIN["chord"] / len(chord) * 3)
            add(first + offset, shaker(rng), GAIN["shaker"])

    # Levelled to the forest loop's loudness, never over PEAK.
    level = rms_of(raw, level_width, level_channels)
    here = math.sqrt(sum(x * x for x in mix) / len(mix))
    gain = level / here if here > 0 else 1.0
    top = max(abs(x) for x in mix) * gain
    if top > PEAK:
        gain *= PEAK / top
    write(OUT, [x * gain for x in mix])
    print("wrote %s: %d frames (%.3f s), %d beats of %.6f s, gain %.3f" % (OUT, frames, frames / RATE, BEATS, beat, gain))


def rms_of(raw, width, channels):
    assert width == 2, width
    count = len(raw) // 2
    total = 0.0
    for (v,) in struct.iter_unpack("<h", raw[: count * 2]):
        x = v / 32768.0
        total += x * x
    return math.sqrt(total / count)


def bell(f, length):
    """The tune's voice: a bell-like pluck, its upper partials dying first, let go a little after its length."""
    out = []
    ring = length + 0.25
    for i in range(round((ring + 0.06) * RATE)):
        t = i / RATE
        env = min(1.0, t / 0.004) * math.exp(-t / (0.35 + 0.35 * length))
        if t > ring:
            env *= math.exp(-(t - ring) / 0.015)
        out.append((math.sin(2 * math.pi * f * t)
                    + 0.45 * math.sin(4 * math.pi * f * t) * math.exp(-t / 0.18)
                    + 0.18 * math.sin(6 * math.pi * f * t) * math.exp(-t / 0.07)
                    + 0.08 * math.sin(2 * math.pi * f * 4.2 * t) * math.exp(-t / 0.04)) * env)
    return out


def bass(f, length):
    """A round bass: a sine with a little of its octave and twelfth."""
    out = []
    for i in range(round((length + 0.05) * RATE)):
        t = i / RATE
        env = min(1.0, t / 0.006) * math.exp(-t / 0.4)
        if t > length:
            env *= math.exp(-(t - length) / 0.015)
        out.append((math.sin(2 * math.pi * f * t) + 0.35 * math.sin(4 * math.pi * f * t)
                    + 0.12 * math.sin(6 * math.pi * f * t)) * env)
    return out


def soft(f):
    """A chord's note: a soft pluck, a sine with a little of its octave, dying away."""
    out = []
    for i in range(round(0.5 * RATE)):
        t = i / RATE
        out.append((math.sin(2 * math.pi * f * t) + 0.25 * math.sin(4 * math.pi * f * t))
                   * min(1.0, t / 0.005) * math.exp(-t / 0.16))
    return out


def kick():
    """A soft kick: a sine falling from 110 to 50 Hz."""
    out = []
    phase = 0.0
    for i in range(round(0.3 * RATE)):
        t = i / RATE
        f = 50.0 + 60.0 * math.exp(-t / 0.03)
        phase += 2 * math.pi * f / RATE
        out.append(math.sin(phase) * math.exp(-t / 0.1) * min(1.0, t / 0.002))
    return out


def shaker(rng):
    """A quiet shaker: a short burst of noise, its low end taken off."""
    out = []
    prev = 0.0
    for i in range(round(0.06 * RATE)):
        t = i / RATE
        n = rng.uniform(-1.0, 1.0)
        out.append((n - prev) * math.exp(-t / 0.018) * min(1.0, t / 0.004))
        prev = n
    return out


def write(path, samples):
    data = bytearray()
    for x in samples:
        data += struct.pack("<h", max(-32768, min(32767, round(x * 32767))))
    fmt = struct.pack("<HHIIHH", 1, 1, RATE, RATE * 2, 2, 16)
    # One forward loop over the whole file, the same layout as forest-loop.wav.
    smpl = struct.pack("<9I", 0, 0, round(1e9 / RATE), 60, 0, 0, 0, 1, 0)
    smpl += struct.pack("<6I", 0, 0, 0, len(samples), 0, 0)
    body = b"WAVE" + b"fmt " + struct.pack("<I", len(fmt)) + fmt
    body += b"data" + struct.pack("<I", len(data)) + bytes(data)
    body += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"RIFF" + struct.pack("<I", len(body)) + body)


if __name__ == "__main__":
    main()
