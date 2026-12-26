#!/usr/bin/env python3
"""Computes the quiet background of a game: sea, land and unknown country.

Everything is made from sine waves and noise, as in make_sounds.py. All parts
repeat after exactly the length of the file, so it can go round without a
seam. Needs numpy and ffmpeg. Usage: tool/art/make_ambience.py
"""
import subprocess
from pathlib import Path

import numpy as np

RATE = 22050
SECONDS = 32
OUT = Path(__file__).resolve().parents[2] / "app/assets/music"
N = RATE * SECONDS
t = np.arange(N) / RATE
rng = np.random.default_rng(11)


def noise(low, high, steep=4):
    """Endless noise between two frequencies: made of whole waves only."""
    f = np.fft.rfftfreq(N, 1 / RATE)
    spectrum = np.exp(2j * np.pi * rng.random(len(f)))
    spectrum = spectrum / (1 + (f / high) ** steep) * (1 - 1 / (1 + (f / low) ** steep))
    x = np.fft.irfft(spectrum, N)
    return x / x.std()


def swell(times, sharp=1.0, shift=0.0):
    """Rises and falls [times] times per round, between 0 and 1."""
    return (0.5 - 0.5 * np.cos(2 * np.pi * (times * t / SECONDS + shift))) ** sharp


def wander(fastest):
    """Goes up and down irregularly between 0 and 1, never faster than
    [fastest] times per round."""
    x = sum(
        rng.random() ** 0.5 / k**0.6 * np.cos(2 * np.pi * (k * t / SECONDS + rng.random()))
        for k in range(1, fastest + 1)
    )
    return (x - x.min()) / (x.max() - x.min())


def howl(pitch, range_, width, where):
    """Noise in a narrow band around a pitch that follows [where]."""
    f = np.fft.fftfreq(N, 1 / RATE)
    spectrum = np.exp(2j * np.pi * rng.random(N)) * np.exp(-0.5 * (f / width) ** 2)
    slow = np.fft.ifft(spectrum)
    phase = np.cumsum(pitch + range_ * (2 * where - 1)) / RATE
    # Whole turns only, so that the end meets the beginning.
    phase *= round(phase[-1]) / phase[-1]
    x = (slow * np.exp(2j * np.pi * phase)).real
    return x / x.std()


def chirp(start, notes, volume):
    """A distant bird."""
    out = np.zeros(N)
    for i, (low, high, length) in enumerate(notes):
        n = int(RATE * length)
        s = np.arange(n) / n
        f = low + (high - low) * np.sin(np.pi * s)
        x = np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.sin(np.pi * s) ** 2
        at = int(RATE * (start + 0.17 * i))
        out[at : at + n] += volume * x
    return out


def save(name, x, loudness):
    x = x / np.sqrt(np.mean(x**2)) * 10 ** (loudness / 20)
    assert np.abs(x).max() < 1
    raw = (x * 32767).astype("<i2").tobytes()
    for kind, codec in (("ogg", ["libvorbis", "-q:a", "3"]), ("mp3", ["libmp3lame", "-q:a", "5"])):
        subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-",
             "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
             "-c:a", codec[0], *codec[1:], str(OUT / f"{name}.{kind}")],
            input=raw, check=True,
        )


# Waves of different length that break one after another.
sea = 0.5 * noise(50, 350)
for times, shift in ((5, 0.0), (4, 0.3), (3, 0.65)):
    sea += 0.5 * noise(250, 1400, 3) * swell(times, 2.5, shift)
    # The foam runs out a little later than the wave.
    sea += 0.16 * noise(1500, 5000, 3) * swell(times, 4, shift - 0.06)
save("sea", sea, -30)

# Wind that howls softly around a corner: a narrow band whose pitch wanders. No
# broad hiss that comes and goes, or it would sound like waves.
gusts = wander(7)
land = (
    1.0 * howl(330, 130, 45, gusts) * (0.5 + 0.5 * gusts) ** 1.2
    + 0.55 * howl(610, 210, 70, gusts) * (0.35 + 0.65 * gusts) ** 2
    + 0.3 * howl(240, 50, 35, wander(5)) * (0.4 + 0.6 * wander(6))
    + 0.22 * noise(60, 220)
    + 0.035 * noise(2500, 6000, 3)
)
for start, notes, volume in (
    (5.2, [(2900, 3500, 0.13), (3100, 3900, 0.11), (2900, 3400, 0.15)], 0.55),
    (13.6, [(4100, 3600, 0.08)] * 4, 0.35),
    (24.1, [(2500, 3000, 0.2), (2700, 2400, 0.22)], 0.45),
):
    land += chirp(start, notes, volume)
save("land", land, -33)

# Hollow and far away.
fog = noise(40, 160) * (0.6 + 0.4 * swell(2)) + 0.18 * noise(300, 700, 6) * swell(3, 2, 0.2)
save("fog", fog, -31)
