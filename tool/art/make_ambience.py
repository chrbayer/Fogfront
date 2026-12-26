#!/usr/bin/env python3
"""Computes the quiet background of a game: sea, all kinds of land and
unknown country.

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


def from_quietest(x):
    """Begins where it is quietest: encoders are a little off at both ends."""
    n = RATE // 10
    power = np.convolve(np.r_[x[-n:], x, x[:n]] ** 2, np.ones(2 * n), "same")[n:-n]
    middle = int(power.argmin())
    # At a moment when the wave passes zero anyway.
    near = np.arange(middle - n // 2, middle + n // 2) % N
    at = near[np.argmin(np.abs(x[near]) + np.abs(x[near - 1]))]
    return np.roll(x, -at)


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


def pulse(times, sharp, shift):
    return swell(times, sharp, shift)


# --- For rules in which it matters what land is like. New dice, so that the
# files above stay as they are.
rng = np.random.default_rng(23)

# Leaves that rustle closely, and many birds.
forest = 0.55 * noise(1800, 5200, 3) * (0.35 + 0.65 * wander(9)) + 0.25 * noise(100, 300)
for start, notes, volume in (
    (1.6, [(3000, 3700, 0.12), (3300, 4100, 0.12)], 1.5),
    (5.9, [(2300, 2700, 0.22), (2500, 2200, 0.25)], 1.1),
    (9.3, [(4200, 3700, 0.07)] * 6, 0.9),
    (14.8, [(2900, 3500, 0.13), (3100, 3900, 0.11), (2900, 3400, 0.15)], 1.4),
    (19.2, [(1150, 1010, 0.24)] * 2, 1.3),
    (23.7, [(3600, 4300, 0.09)] * 4, 0.9),
    (28.0, [(2300, 2700, 0.22), (2500, 2200, 0.25)], 0.9),
):
    forest += chirp(start, notes, volume)
save("forest", from_quietest(forest), -34)

# Wind high up: thin and whistling.
heights = wander(8)
mountain = (
    1.0 * howl(720, 260, 40, heights) * (0.3 + 0.7 * heights) ** 1.6
    + 0.6 * howl(1080, 320, 55, wander(6)) * (0.15 + 0.85 * heights) ** 2.2
    + 0.45 * howl(210, 60, 40, wander(4))
    + 0.12 * noise(50, 160)
)
save("mountain", from_quietest(mountain), -34)

# Dry sand that hisses over the ground, almost nothing else.
drift = wander(10)
desert = 0.8 * noise(3200, 7500, 4) * (0.12 + 0.88 * drift) ** 2 + 0.5 * howl(170, 45, 25, wander(5))
save("desert", from_quietest(desert), -37)

# Water that gurgles without a pause.
river = 0.3 * noise(300, 900, 3) + 0.16 * noise(1500, 4200, 3)
for _ in range(1100):
    at = rng.integers(0, N)
    n = int(RATE * rng.uniform(0.02, 0.07))
    k = np.arange(n) / RATE
    low = rng.uniform(420, 1500)
    drop = np.sin(2 * np.pi * (low * k + low * rng.uniform(2, 7) * k**2)) * np.sin(np.pi * np.arange(n) / n) ** 2
    river[(at + np.arange(n)) % N] += rng.uniform(0.15, 0.7) * drop
save("river", from_quietest(river), -33)

# Crickets, a frog here and there and still water.
swamp = 0.4 * noise(80, 260)
for pitch, times, volume, shift in ((4350, 5, 0.32, 0.0), (4720, 7, 0.22, 0.4)):
    pitch = round(pitch * SECONDS) / SECONDS
    trill = 0.5 + 0.5 * np.sin(2 * np.pi * round(27 * SECONDS) / SECONDS * t)
    swamp += volume * np.sin(2 * np.pi * pitch * t) * trill**2 * pulse(times, 0.7, shift)
for start, pitch in ((3.1, 150), (3.7, 150), (11.4, 118), (17.9, 150), (18.5, 150), (19.1, 150), (26.3, 118)):
    n = int(RATE * 0.34)
    k = np.arange(n) / RATE
    croak = np.sign(np.sin(2 * np.pi * pitch * k)) * (0.5 + 0.5 * np.sin(2 * np.pi * 31 * k))
    f = np.fft.rfftfreq(n, 1 / RATE)
    croak = np.fft.irfft(np.fft.rfft(croak) / (1 + ((f - 520) / 260) ** 2), n)
    at = int(RATE * start)
    swamp[at : at + n] += 1.9 * croak * np.sin(np.pi * np.arange(n) / n) ** 0.7
save("swamp", from_quietest(swamp), -35)
