#!/usr/bin/env python3
"""Computes all sound effects of the app. Needs numpy only.

Everything is made from sine waves and noise, so no foreign recordings are
involved. Usage: tool/art/make_sounds.py
"""
import wave
from pathlib import Path

import numpy as np

RATE = 22050
OUT = Path(__file__).resolve().parents[2] / "app/assets/sounds"
rng = np.random.default_rng(7)


def time(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def noise(seconds, low, high):
    """Noise between two frequencies with soft edges."""
    n = len(time(seconds))
    spectrum = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / RATE)
    spectrum *= 1 / (1 + (f / high) ** 6)
    spectrum *= 1 - 1 / (1 + (f / max(low, 1)) ** 6)
    x = np.fft.irfft(spectrum, n)
    return x / np.abs(x).max()


def fade(x, attack=0.005, release=0.03):
    a, r = int(RATE * attack), int(RATE * release)
    x = x.copy()
    x[:a] *= np.linspace(0, 1, a)
    x[-r:] *= np.linspace(1, 0, r)
    return x


def mix(seconds, *parts):
    """Adds (start, volume, samples)."""
    out = np.zeros(len(time(seconds)))
    for start, volume, x in parts:
        i = int(RATE * start)
        x = x[: len(out) - i]
        out[i : i + len(x)] += volume * x
    return out


def tone(freq, seconds, harmonics=(1, 0.5, 0.3, 0.15, 0.08), decay=0):
    t = time(seconds)
    x = sum(v * np.sin(2 * np.pi * freq * (i + 1) * t) for i, v in enumerate(harmonics))
    return fade(x / sum(harmonics) * np.exp(-decay * t), 0.012, 0.05)


def sweep(start, end, seconds, decay):
    t = time(seconds)
    f = end + (start - end) * np.exp(-t * 18)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-decay * t)


def boom(seconds, depth, decay):
    t = time(seconds)
    body = noise(seconds, 25, 420) * np.exp(-decay * t)
    crack = noise(seconds, 500, 5000) * np.exp(-38 * t)
    return fade(1.1 * body + 0.6 * crack + 0.9 * sweep(depth * 3, depth, seconds, decay), 0.002, 0.1)


def echo(x, delay=0.09, amount=0.25, repeats=3):
    out = x.copy()
    for n in range(1, repeats + 1):
        i = int(RATE * delay * n)
        out[i:] += amount**n * x[:-i]
    return out


def brass(freq, seconds):
    t = time(seconds)
    x = sum(np.sin(2 * np.pi * freq * k * t + 0.3 * np.sin(2 * np.pi * 5 * t)) / k**1.25 for k in range(1, 9))
    return fade(x / 2.4 * (0.75 + 0.25 * np.exp(-6 * t)), 0.03, 0.09)


def melody(length, notes, voice=brass):
    return echo(mix(length, *((at, vol, voice(f, d)) for at, f, d, vol in notes)))


C4, E4, G4, A4, C5, D5, E5, G5 = 261.6, 329.6, 392.0, 440.0, 523.3, 587.3, 659.3, 784.0


def march():
    step = lambda: fade(noise(0.09, 90, 900) * np.exp(-45 * time(0.09)), 0.002, 0.02)
    return mix(0.42, *((at, v, step()) for at, v in ((0, 1), (0.02, 0.5), (0.2, 0.8), (0.225, 0.4))))


def drive():
    # Tracks that clatter over a deep engine.
    n = 0.62
    t = time(n)
    shape = np.sin(np.pi * t / n) ** 1.2
    f = 38 + 14 * np.sin(np.pi * t / n)
    phase = 2 * np.pi * np.cumsum(f) / RATE
    engine = sum(np.sin(phase * k + 0.4 * k) / k**0.8 for k in range(1, 9)) / 3
    link = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 21 * t))
    return fade((0.8 * engine + 0.35 * drive_noise(n) * (0.3 + 0.7 * link)) * shape)


def drive_noise(n):
    # Other dice, so that all other sounds stay as they are.
    global rng
    kept, rng = rng, np.random.default_rng(31)
    x = noise(n, 700, 3600)
    rng = kept
    return x


def sail():
    t = time(0.75)
    water = noise(0.75, 250, 1800) * np.sin(np.pi * t / 0.75) ** 2
    engine = np.sin(2 * np.pi * 52 * t) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t)) * np.sin(np.pi * t / 0.75)
    return fade(0.7 * water + 0.5 * engine)


def fly():
    t = time(0.8)
    f = 112 - 26 * t / 0.8
    phase = 2 * np.pi * np.cumsum(f) / RATE
    engine = sum(np.sin(phase * k) / k for k in range(1, 9))
    hum = engine * (0.75 + 0.25 * np.sin(phase / 2))
    return fade((0.6 * hum + 0.35 * noise(0.8, 200, 1500)) * np.sin(np.pi * t / 0.8) ** 1.4)


def guns():
    shot = lambda: fade(noise(0.12, 180, 4200) * np.exp(-42 * time(0.12)), 0.001, 0.02)
    return echo(mix(0.95, *((0.075 * i + rng.uniform(0, 0.012), rng.uniform(0.6, 1), shot()) for i in range(8))), 0.12, 0.3)


def cannon():
    return echo(mix(1.4, (0, 1, boom(0.9, 42, 6)), (0.27, 0.75, boom(0.9, 36, 6))), 0.16, 0.3)


def explosion():
    return echo(mix(1.6, (0, 1, boom(1.4, 32, 3.6)), (0.1, 0.4, noise(1.2, 60, 1500) * np.exp(-4 * time(1.2)))), 0.13, 0.25)


def built():
    hit = lambda f: fade(tone(f, 0.35, (1, 0.1, 0.6, 0.05, 0.5, 0.3), 14) + 0.3 * np.pad(noise(0.02, 1500, 8000), (0, len(time(0.35)) - len(time(0.02)))), 0.001)
    return mix(0.75, (0, 0.9, hit(610)), (0.19, 0.7, hit(640)), (0.38, 1, hit(610)))


def horn():
    t = time(1.1)
    x = sum(np.sin(2 * np.pi * f * k * t) / k**1.5 for f in (98, 147) for k in range(1, 7))
    return fade((x / 3 + 0.05 * noise(1.1, 200, 900)), 0.09, 0.35)


def sonar():
    t = time(1.0)
    return echo(fade(np.sin(2 * np.pi * 1080 * t) * np.exp(-6 * t), 0.004, 0.1), 0.19, 0.35)


def alarm():
    t = time(1.3)
    f = 430 + 170 * np.sin(2 * np.pi * 1.55 * t - np.pi / 2)
    phase = 2 * np.pi * np.cumsum(f) / RATE
    return fade(sum(np.sin(phase * k) / k for k in (1, 2, 3, 4)) / 2, 0.05, 0.25)



def launch():
    # A rocket: the roar begins at once, climbs and is lost in the distance.
    n = 1.9
    t = time(n)
    own = np.random.default_rng(41)
    f = np.fft.rfftfreq(len(t), 1 / RATE)
    def roar(low, high):
        x = np.fft.irfft(np.fft.rfft(own.standard_normal(len(t))) / (1 + (f / high) ** 4) * (1 - 1 / (1 + (f / low) ** 4)), len(t))
        return x / np.abs(x).max()
    far = t / n
    x = 1.1 * roar(40, 260) * np.exp(-1.2 * t) + 0.8 * roar(250, 1300) * np.exp(-0.7 * t) + 0.35 * roar(1200, 4200) * (1 - far)
    crackle = 1 + 0.5 * np.sign(roar(20, 60)) * np.abs(roar(20, 60)) ** 0.5
    return fade(x * crackle * np.minimum(1, t / 0.12) * (1 - far) ** 0.8, 0.02, 0.3)


def nuke():
    # A crack, a very deep blow and a long rumble that comes back from afar.
    n = 3.4
    t = time(n)
    own = np.random.default_rng(43)
    f = np.fft.rfftfreq(len(t), 1 / RATE)
    def rumble(low, high):
        x = np.fft.irfft(np.fft.rfft(own.standard_normal(len(t))) / (1 + (f / high) ** 4) * (1 - 1 / (1 + (f / low) ** 4)), len(t))
        return x / np.abs(x).max()
    blow = sweep(120, 27, n, 1.6)
    back = np.exp(-((t - 0.95) / 0.5) ** 2) + 0.6 * np.exp(-((t - 1.9) / 0.7) ** 2)
    x = (0.7 * rumble(600, 5000) * np.exp(-22 * t) + 1.1 * blow + rumble(25, 330) * (np.exp(-2.2 * t) + 0.8 * back)
         + 0.25 * rumble(300, 1100) * back)
    return fade(x, 0.002, 0.7)


def supply():
    # Two crates are set down.
    own = np.random.default_rng(47)
    def crate(low):
        t = time(0.3)
        f = np.fft.rfftfreq(len(t), 1 / RATE)
        wood = np.fft.irfft(np.fft.rfft(own.standard_normal(len(t))) / (1 + (f / 1500) ** 4), len(t))
        return fade(sweep(low * 1.6, low, 0.3, 16) + 0.5 * wood / np.abs(wood).max() * np.exp(-50 * t), 0.002, 0.05)
    return echo(mix(0.75, (0, 0.8, crate(150)), (0.24, 1, crate(120))), 0.1, 0.2)


def shortage():
    # The same two notes as a question that goes down.
    return melody(1.1, [(0, E4, 0.22, 0.9), (0.26, C4, 0.6, 1)])


SOUNDS = {
    "tap": (0.35, lambda: fade(tone(880, 0.07, (1, 0.4), 60), 0.001, 0.01)),
    "march": (0.7, march),
    "drive": (0.5, drive),
    "sail": (0.45, sail),
    "fly": (0.45, fly),
    "guns": (0.7, guns),
    "cannon": (0.9, cannon),
    "explosion": (0.9, explosion),
    "built": (0.5, built),
    "supply": (0.6, supply),
    "shortage": (0.4, shortage),
    "turn": (0.35, horn),
    "sighted": (0.45, sonar),
    "alarm": (0.32, alarm),
    "capture": (0.5, lambda: melody(1.25, [(0, G4, 0.14, 0.8), (0.15, C5, 0.14, 0.9), (0.3, E5, 0.6, 1), (0.3, C5, 0.6, 0.5)])),
    "victory": (0.55, lambda: melody(2.9, [
        (0, G4, 0.18, 0.8), (0.2, G4, 0.18, 0.8), (0.4, C5, 0.38, 1), (0.8, E5, 0.38, 1),
        (1.2, D5, 0.18, 0.9), (1.4, E5, 0.18, 0.9), (1.6, G5, 1.0, 1), (1.6, C5, 1.0, 0.6), (1.6, E5, 1.0, 0.6)])),
    "defeat": (0.55, lambda: melody(2.7, [
        (0, A4, 0.45, 0.8), (0.5, G4, 0.45, 0.8), (1.0, E4, 0.45, 0.8), (1.5, 220.0, 1.0, 1), (1.5, C4, 1.0, 0.6)])),
    "launch": (0.7, launch),
    "nuke": (0.95, nuke),
}

OUT.mkdir(parents=True, exist_ok=True)
for name, (volume, make) in SOUNDS.items():
    x = make()
    x = np.tanh(1.3 * x / np.abs(x).max()) / np.tanh(1.3) * volume
    # Always ends in silence, so nothing clicks.
    x[-60:] *= np.linspace(1, 0, 60)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((x * 32000).astype("<i2").tobytes())
    print(f"{name:10} {len(x) / RATE:.2f} s, peak {np.abs(x).max():.2f}, mean {np.sqrt((x**2).mean()):.3f}")
