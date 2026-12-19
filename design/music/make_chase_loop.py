"""Cuts the chase's music, assets/audio/music/chase-loop.wav, from the author's Suno take (MUS-CHASE, "Cartoon
Gallop", design/music/cartoon-gallop.mp3; CHANGE-BRIEF.md's revision "the chase gets music of its own", 16 Dec 2026).

The take is a whole song, 89.5 s at about 167 beats a minute, galloping from its first beat to an ending at about
86 s. The game plays it from its start, as he drops off the bear bag's limb, then loops: on to LOOP_END, back to
LOOP_BEGIN, and round again, as the lullaby does (lullaby-loop.wav). So the file is the song from its start to the
loop's end, and its Godot import loops forward from the loop's begin to the file's end.

Where: the loop's end is searched for on the beat grid between END_FROM and END_TO s, before the ending, and its
begin between BEGIN_FROM s and LOOP_LEAST s before the end. The pair kept is the one whose music after the begin is
most like the music after the end, over MATCH s (log-mel bands, beat by beat), so what's heard after the jump is
what the song would have played. Then the begin is moved, within SLIDE ms, to where the waveforms either side line
up best (cross-correlation), and the last BLEND ms before the end are an equal-power blend into the BLEND ms before
the begin, so the wrap carries straight on. No EQ, compression or level change; 44.1 kHz 16-bit stereo, as the take.

Run with a Python that has numpy (Blender's has; the system's hasn't), from the project folder:
  "C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe" design/music/make_chase_loop.py
It needs ffmpeg on the path to decode the MP3, and prints the loop's samples for the .import. It's the same every
time it's run. Written by Claude Code on 16 Dec 2026.
"""
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "design/music/cartoon-gallop.mp3"
OUT = ROOT / "assets/audio/music/chase-loop.wav"
SR = 44100
HOP = 441  # 10 ms
END_FROM, END_TO = 55.0, 84.0
BEGIN_FROM = 4.0
LOOP_LEAST = 20.0
MATCH = 6.0
SLIDE = 25.0
BLEND = 40.0


def decode(path: Path) -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(path), "-f", "f32le",
                          "-ac", "2", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype="<f4").reshape(-1, 2).astype(np.float64)


def mel_bands(mono: np.ndarray, bands: int = 40) -> np.ndarray:
    """Log energy in `bands` mel-spaced bands, every HOP samples, over a 2048-sample Hann window."""
    n = 2048
    frames = (len(mono) - n) // HOP
    window = np.hanning(n)
    idx = np.arange(n)[None, :] + HOP * np.arange(frames)[:, None]
    spec = np.abs(np.fft.rfft(mono[idx] * window, axis=1)) ** 2
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    mel = 2595.0 * np.log10(1.0 + freqs / 700.0)
    edges = np.linspace(mel[1], 2595.0 * np.log10(1.0 + 11000.0 / 700.0), bands + 2)
    fb = np.zeros((bands, len(freqs)))
    for b in range(bands):
        lo, mid, hi = edges[b], edges[b + 1], edges[b + 2]
        fb[b] = np.clip(np.minimum((mel - lo) / (mid - lo), (hi - mel) / (hi - mid)), 0.0, None)
    return np.log10(spec @ fb.T + 1e-10)


def onsets(logmel: np.ndarray) -> np.ndarray:
    flux = np.maximum(np.diff(logmel, axis=0), 0.0).sum(axis=1)
    flux = np.concatenate([[0.0], flux])
    flux -= np.convolve(flux, np.ones(50) / 50, mode="same")
    return np.maximum(flux, 0.0)


def beat_period(flux: np.ndarray) -> float:
    """The beat's period in frames, by autocorrelation over the steady middle, refined between lags."""
    s = flux[int(5 * 100):int(84 * 100)]
    s = s - s.mean()
    ac = np.correlate(s, s, mode="full")[len(s) - 1:]
    lo, hi = int(60 / 200 * 100), int(60 / 120 * 100)
    k = lo + int(np.argmax(ac[lo:hi]))
    a, b, c = ac[k - 1], ac[k], ac[k + 1]
    return k + 0.5 * (a - c) / (a - 2 * b + c)


def beat_grid(flux: np.ndarray, period: float) -> np.ndarray:
    """The beats' frames: the phase that lands most onsets on the grid, then each beat to its strongest onset
    within a tenth of a beat."""
    best, phase = -1.0, 0.0
    for p in np.arange(0.0, period, 0.25):
        pts = np.arange(p, len(flux) - 1, period).astype(int)
        score = flux[pts].sum()
        if score > best:
            best, phase = score, p
    beats = []
    reach = max(1, int(period * 0.1))
    for t in np.arange(phase, len(flux) - 1, period):
        i = int(round(t))
        lo, hi = max(0, i - reach), min(len(flux), i + reach + 1)
        beats.append(lo + int(np.argmax(flux[lo:hi])))
    return np.array(beats)


def main() -> None:
    audio = decode(SOURCE)
    mono = audio.mean(axis=1)
    logmel = mel_bands(mono)
    flux = onsets(logmel)
    period = beat_period(flux)
    beats = beat_grid(flux, period)
    bpm = 60.0 * 100.0 / period
    print("%s: %.2f s, %.2f beats a minute, %d beats" % (SOURCE.name, len(mono) / SR, bpm, len(beats)))
    # Beat-synchronous features: each beat's mean log-mel, normalised per band.
    feats = np.array([logmel[beats[i]:beats[i + 1]].mean(axis=0) for i in range(len(beats) - 1)])
    feats = (feats - feats.mean(axis=0)) / (feats.std(axis=0) + 1e-9)
    span = int(round(MATCH * bpm / 60.0))
    best = (np.inf, 0, 0)
    for e in range(len(feats) - span):
        te = beats[e] / 100.0
        if not END_FROM <= te <= END_TO:
            continue
        for s in range(len(feats) - span):
            ts = beats[s] / 100.0
            if ts < BEGIN_FROM or ts > te - LOOP_LEAST:
                continue
            # Before the cut and after it, so both the bars leading in and the bars after carry on.
            after = np.mean((feats[e:e + span] - feats[s:s + span]) ** 2)
            before = np.mean((feats[e - 4:e] - feats[s - 4:s]) ** 2) if s >= 4 else np.inf
            cost = after + 0.5 * before
            if cost < best[0]:
                best = (cost, s, e)
    cost, s, e = best
    end = int(beats[e] * HOP)
    begin = int(beats[s] * HOP)
    # Slide the begin to where the waveform after it best matches the waveform after the end.
    slide = int(SLIDE / 1000 * SR)
    w = int(0.08 * SR)
    ref = mono[end:end + w]
    scores = [np.dot(ref, mono[begin + d:begin + d + w]) / (np.linalg.norm(mono[begin + d:begin + d + w]) + 1e-9)
              for d in range(-slide, slide + 1)]
    begin += int(np.argmax(scores)) - slide
    print("loop: end %.3f s (beat %d), begin %.3f s (beat %d), %.3f s long, match cost %.3f" % (
        end / SR, e, begin / SR, s, (end - begin) / SR, cost))
    # The last BLEND ms before the end blend into the BLEND ms before the begin, equal power.
    out = audio[:end].copy()
    n = int(BLEND / 1000 * SR)
    t = np.linspace(0.0, 1.0, n)[:, None]
    out[end - n:end] = audio[end - n:end] * np.cos(t * np.pi / 2) + audio[begin - n:begin] * np.sin(t * np.pi / 2)
    pcm = np.clip(np.round(out * 32767.0), -32768, 32767).astype("<i2")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(pcm.tobytes())
    print("wrote %s: %d samples; import loop_begin=%d loop_end=%d" % (OUT.relative_to(ROOT), end, begin, end))


if __name__ == "__main__":
    sys.exit(main())
