#!/usr/bin/env python3
"""Computes the quiet background of a game: sea, all kinds of land, ports,
building sites and unknown country.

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
             "-c:a", codec[0], *codec[1:], str(OUT / kind / f"{name}.{kind}")],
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

# --- For rules in which people build and the sea is deep. New dice again.
rng = np.random.default_rng(37)


def add(x, start, sound, volume):
    """Lets [sound] ring out beyond the end into the next round."""
    at = int(RATE * start)
    x[(at + np.arange(len(sound))) % N] += volume * sound


def strike(partials, length):
    """Something hit once: [partials] are pitch, volume and decay."""
    k = np.arange(int(RATE * length)) / RATE
    x = sum(v * np.sin(2 * np.pi * f * k) * np.exp(-k / d) for f, v, d in partials)
    # Without a click at either end.
    return x * np.minimum(1, k / 0.002) * np.minimum(1, (length - k) / 0.02)


# Far from any coast: long, dark swell without surf, and wind above it.
deep = noise(28, 170) * (0.55 + 0.45 * swell(3)) + 0.8 * noise(260, 900, 3) * (0.25 + 0.75 * swell(4, 1.5, 0.3))
# Small loudspeakers cannot do much with the lowest part.
deep += 0.6 * howl(420, 110, 45, wander(5)) * (0.3 + 0.7 * wander(5))
save("deep", from_quietest(deep), -31)

# Small waves against a quay, gulls, a buoy bell and once a ship far away.
port = 0.5 * noise(120, 600, 3) * (0.3 + 0.7 * wander(26)) + 0.14 * noise(900, 2600, 3) * wander(31) ** 2
for start, calls, volume in ((2.4, 3, 0.9), (9.8, 5, 0.6), (20.3, 2, 1.0), (26.1, 4, 0.5)):
    for i in range(calls):
        n = int(RATE * 0.3)
        s = np.arange(n) / n
        phase = 2 * np.pi * np.cumsum(1950 - 750 * s + 180 * np.sin(np.pi * s)) / RATE
        cry = (np.sin(phase) + 0.45 * np.sin(2 * phase) + 0.2 * np.sin(3 * phase)) * np.sin(np.pi * s) ** 1.3
        add(port, start + 0.42 * i, cry, volume * (1 - 0.1 * i))
bell = strike([(620, 1, 1.1), (1490, 0.45, 0.6), (2310, 0.2, 0.3)], 4)
for start, volume in ((6.6, 0.55), (7.9, 0.4), (15.7, 0.5), (24.0, 0.45)):
    add(port, start, bell, volume)
n = int(RATE * 2.6)
k = np.arange(n) / RATE
horn = sum(np.sin(2 * np.pi * f * k) * v for f, v in ((116, 1), (174, 0.6), (232, 0.4), (348, 0.2)))
add(port, 17.6, horn * np.sin(np.pi * np.arange(n) / n) ** 0.5, 0.5)
save("port", from_quietest(port), -33)

# Hammers on wood and steel, a saw and a shovel, all some way off.
work = 0.22 * noise(80, 400, 3)
wood = strike([(410, 1, 0.03), (690, 0.6, 0.02), (1240, 0.3, 0.012)], 0.2)
steel = strike([(1310, 1, 0.16), (2170, 0.5, 0.1), (3480, 0.25, 0.06)], 0.7)
for start, hits, gap, sound, volume in (
    (1.2, 5, 0.46, wood, 3.4),
    (5.4, 4, 0.62, steel, 1.0),
    (13.1, 6, 0.44, wood, 2.8),
    (17.7, 3, 0.7, steel, 0.8),
    (24.6, 5, 0.5, wood, 3.2),
    (29.2, 3, 0.62, steel, 0.9),
):
    for i in range(hits):
        add(work, start + gap * i + rng.uniform(-0.02, 0.02), sound, volume * rng.uniform(0.8, 1.05))
for start, strokes, low, high, length, volume in (
    (9.0, 6, 1100, 3200, 0.42, 0.75),
    (20.4, 6, 1100, 3200, 0.42, 0.65),
    (16.2, 2, 500, 1900, 0.5, 0.6),
    (27.6, 2, 500, 1900, 0.5, 0.6),
):
    grit = noise(low, high, 3)
    for i in range(strokes):
        n = int(RATE * length)
        shape = np.sin(np.pi * np.arange(n) / n) ** 1.5
        # To and fro does not sound the same.
        add(work, start + (length + 0.08) * i, grit[i * n : (i + 1) * n] * shape, volume * (1 if i % 2 else 0.7))
save("work", from_quietest(work), -34)

# --- For rules with missiles. New dice again.
rng = np.random.default_rng(53)

# Wasteland: a hollow, low wind, loose sheet metal far away and the clicks of
# a Geiger counter that never come regularly.
dust = wander(6)
waste = (
    1.0 * howl(135, 40, 22, dust) * (0.4 + 0.6 * dust)
    + 0.5 * howl(268, 80, 30, wander(5)) * (0.2 + 0.8 * dust) ** 1.6
    + 0.3 * noise(40, 150)
)
often = wander(9) ** 2
click = strike([(2100, 1, 0.0022), (3900, 0.7, 0.0014), (900, 0.4, 0.003)], 0.03)
for _ in range(420):
    start = rng.uniform(0, SECONDS)
    # Sometimes many, sometimes hardly any.
    if rng.random() < 0.12 + 0.88 * often[int(start * RATE) % N]:
        add(waste, start, click, rng.uniform(1.2, 2.8))
sheet = strike([(233, 1, 0.9), (391, 0.7, 0.6), (677, 0.5, 0.4), (1130, 0.25, 0.25)], 3)
for start, volume in ((4.7, 0.5), (5.3, 0.3), (18.9, 0.55), (27.2, 0.35)):
    add(waste, start, sheet, volume)
save("waste", from_quietest(waste), -34)

# What satellites send down: short groups of soft tones over radio noise.
orbit = 0.10 * noise(700, 2600, 3) * (0.5 + 0.5 * wander(8)) + 0.12 * howl(90, 12, 8, wander(3))


def beep(pitch, length):
    n = int(RATE * length)
    k = np.arange(n) / RATE
    return np.sin(2 * np.pi * pitch * k) * np.minimum(1, np.minimum(k, length - k) / 0.012)


for start, group, volume in (
    (1.1, [(1240, 0.09)] * 3, 1.0),
    (4.6, [(1240, 0.09), (1240, 0.09), (930, 0.2)], 0.8),
    (9.2, [(1560, 0.06)] * 5, 0.5),
    (12.9, [(1240, 0.09)] * 3, 1.0),
    (16.4, [(1240, 0.09), (1240, 0.09), (930, 0.2)], 0.8),
    (21.8, [(1860, 0.05), (1560, 0.05)] * 3, 0.4),
    (24.9, [(1240, 0.09)] * 3, 0.9),
    (28.6, [(930, 0.2), (1240, 0.12)], 0.8),
):
    at = start
    for pitch, length in group:
        add(orbit, at, beep(pitch, length), volume)
        # And once more from far away.
        add(orbit, at + 0.31, beep(pitch, length), 0.25 * volume)
        at += length + 0.1
save("orbit", from_quietest(orbit), -37)

# --- For rules with oil fields. New dice again.
rng = np.random.default_rng(61)

# Pumpjacks: a low motor, and eight times per round the beam goes down with a
# sigh, creaks and comes up again with a dull thud.
beat = swell(8, 1.0)
oil = (
    0.45 * noise(45, 110) * (0.6 + 0.4 * beat)
    + 0.22 * howl(82, 3, 4, wander(4)) * (0.5 + 0.5 * beat)
    + 0.16 * noise(300, 900, 3) * beat**5
)
thud = strike([(58, 1, 0.16), (97, 0.6, 0.09), (171, 0.25, 0.05)], 0.6)
clank = strike([(412, 1, 0.07), (655, 0.6, 0.05), (1090, 0.3, 0.03)], 0.4)
for i in range(8):
    down = SECONDS / 8 * i
    add(oil, down + 0.3 + rng.uniform(-0.03, 0.03), thud, rng.uniform(2.2, 3.0))
    add(oil, down + 2.3 + rng.uniform(-0.03, 0.03), thud, rng.uniform(1.2, 1.7))
    add(oil, down + 2.42 + rng.uniform(-0.03, 0.03), clank, rng.uniform(0.25, 0.5))
    # The creak of the beam slides up a little.
    n = int(RATE * 0.7)
    s = np.arange(n) / n
    pitch = 240 + 70 * s + 6 * np.sin(2 * np.pi * 9 * s)
    creak = np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.sin(np.pi * s) ** 2
    creak *= 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 34 * s)) * np.sin(np.pi * s)
    add(oil, down + 1.2 + rng.uniform(-0.1, 0.1), creak, rng.uniform(0.1, 0.22))
save("oil", from_quietest(oil), -35)
