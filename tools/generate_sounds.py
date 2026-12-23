#!/usr/bin/env python3
"""Make the new Creative Adults X sounds: 24-bit, 48,000 Hz, stereo, uncompressed WAV.

The menu, right, wrong and other basic sounds come from Words with Cristy &
Marshall (also made from scratch). The sounds below are new. All are made
here from scratch, no recordings, so they are free to share.

Run: nix-shell -p 'python3.withPackages(p: [p.numpy])' --run 'python3 tools/generate_sounds.py'
"""

import os
import wave

import numpy as np

RATE = 48000
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "sounds")
rng = np.random.default_rng(2112)


def t_axis(sec):
    return np.arange(int(RATE * sec)) / RATE


def env(n, attack=0.005, release=0.05):
    e = np.ones(n)
    a = min(n, max(1, int(RATE * attack)))
    r = min(n, max(1, int(RATE * release)))
    e[:a] = np.linspace(0, 1, a)
    e[n - r:] *= np.linspace(1, 0, r)
    return e


def decay(n, rate):
    return np.exp(-np.arange(n) / RATE * rate)


def sine(freq, sec, vol=0.5):
    t = t_axis(sec)
    if np.isscalar(freq):
        return np.sin(2 * np.pi * freq * t) * vol
    return np.sin(2 * np.pi * np.cumsum(freq) / RATE) * vol


def noise(sec):
    return rng.uniform(-1, 1, int(RATE * sec))


def lowpass(x, amount):
    # amount near 1 is darker
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = acc * amount + v * (1 - amount)
        y[i] = acc
    return y


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += p
    return out


def at(x, sec, total):
    out = np.zeros(int(RATE * total))
    s = int(RATE * sec)
    end = min(len(out), s + len(x))
    out[s:end] += x[:end - s]
    return out


def save(name, mono, width=0.0):
    peak = np.max(np.abs(mono)) or 1.0
    mono = mono / peak * 0.8
    left = mono
    right = mono
    if width:
        d = int(RATE * width)
        right = np.concatenate([np.zeros(d), mono])[:len(mono)]
    data = np.stack([left, right], axis=1)
    ints = (np.clip(data, -1, 1) * (2 ** 23 - 1)).astype(np.int32)
    raw = bytearray()
    for v in ints.flatten():
        raw += int(v).to_bytes(4, "little", signed=True)[:3]
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(3)
        w.setframerate(RATE)
        w.writeframes(bytes(raw))
    print("made", name)


def host():
    # Roxy, the party host: a warm two-note rising chime.
    a = sine(660, 0.18, 0.5) * env(int(RATE * 0.18), 0.005, 0.12) * decay(int(RATE * 0.18), 6)
    b = sine(990, 0.3, 0.5) * env(int(RATE * 0.3), 0.005, 0.25) * decay(int(RATE * 0.3), 5)
    b += sine(1980, 0.3, 0.12) * decay(int(RATE * 0.3), 9)
    save("host", mix(a, at(b, 0.09, 0.4)))


def brewmaster():
    # Barrel Bob, the brew master: a low wooden knock and hum.
    n = int(RATE * 0.35)
    knock = lowpass(noise(0.05), 0.9) * decay(int(RATE * 0.05), 60) * 3
    hum = (sine(140, 0.35, 0.5) + sine(210, 0.35, 0.25)) * env(n, 0.02, 0.15)
    save("brewmaster", mix(knock, at(hum, 0.03, 0.4)))


def card_deal():
    n = int(RATE * 0.12)
    x = noise(0.12) * decay(n, 35)
    x = x - lowpass(x, 0.7)
    save("card_deal", x)


def pour():
    sec = 1.4
    n = int(RATE * sec)
    x = lowpass(noise(sec), 0.92) * env(n, 0.1, 0.3)
    glug = np.sin(2 * np.pi * 7 * t_axis(sec)) * 0.4 + 0.6
    tone = sine(300 + 500 * t_axis(sec) / sec, sec, 0.08)
    save("pour", x * glug + tone, 0.0004)


def shake():
    sec = 1.0
    out = np.zeros(int(RATE * sec))
    for i in range(8):
        hit = noise(0.06) * decay(int(RATE * 0.06), 50)
        hit = hit - lowpass(hit, 0.5)
        out += at(hit * (0.6 + 0.4 * (i % 2)), i * 0.12, sec)
    save("shake", out, 0.0006)


def bubble():
    sec = 1.2
    out = np.zeros(int(RATE * sec))
    for i in range(9):
        f0 = rng.uniform(400, 900)
        d = 0.06
        b = sine(np.linspace(f0, f0 * 1.8, int(RATE * d)), d, 0.5) * env(int(RATE * d), 0.002, 0.03)
        out += at(b, rng.uniform(0, sec - 0.1), sec)
    save("bubble", out)


def dice():
    sec = 0.9
    out = np.zeros(int(RATE * sec))
    times = [0.0, 0.14, 0.26, 0.36, 0.45, 0.52, 0.58, 0.63]
    for i, s in enumerate(times):
        hit = noise(0.03) * decay(int(RATE * 0.03), 120) + sine(rng.uniform(1800, 2600), 0.03, 0.3) * decay(int(RATE * 0.03), 90)
        out += at(hit * (1 - i * 0.08), s, sec)
    save("dice", out, 0.0005)


def applause():
    sec = 2.2
    out = np.zeros(int(RATE * sec))
    for _ in range(260):
        c = noise(0.015) * decay(int(RATE * 0.015), 250)
        c = c - lowpass(c, 0.6)
        out += at(c * rng.uniform(0.3, 1.0), rng.uniform(0, sec - 0.05), sec)
    out *= env(len(out), 0.15, 0.7)
    save("applause", out, 0.0008)


def clink():
    sec = 0.9
    n = int(RATE * sec)
    x = (sine(2650, sec, 0.5) + sine(3720, sec, 0.3) + sine(5300, sec, 0.15)) * decay(n, 7) * env(n, 0.001, 0.2)
    y = (sine(2810, sec, 0.4) + sine(3950, sec, 0.25)) * decay(n, 8)
    save("clink", mix(x, at(y, 0.02, sec)))


def buzzer():
    sec = 0.5
    n = int(RATE * sec)
    t = t_axis(sec)
    x = np.sign(np.sin(2 * np.pi * 110 * t)) * 0.4 + np.sign(np.sin(2 * np.pi * 116 * t)) * 0.3
    save("buzzer", lowpass(x, 0.6) * env(n, 0.01, 0.1))


def sizzle():
    # A spicy sound for Spicy Dice and dares.
    sec = 0.8
    n = int(RATE * sec)
    x = noise(sec)
    x = x - lowpass(x, 0.3)
    swell = sine(np.linspace(300, 700, n), sec, 0.3)
    save("sizzle", (x * 0.5 + swell) * env(n, 0.2, 0.3))


if __name__ == "__main__":
    for f in (host, brewmaster, card_deal, pour, shake, bubble, dice, applause, clink, buzzer, sizzle):
        f()
