"""
Every sound in the game, synthesised here from noise and plain tones. No recordings, and no quotation of any
traditional or sacred music.     python3 art/studio/sound.py [name-filter]     (needs ffmpeg)
"""
import os, sys, subprocess, tempfile
from multiprocessing import Pool
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
from scipy.io import wavfile
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "game", "assets", "sound")); SR = 44100
T = lambda s: np.arange(int(s * SR)) / SR
N = lambda s, k=0: np.random.default_rng(k).normal(0, 1, int(s * SR))


def band(x, lo=None, hi=None, order=2):
    if lo and hi: return sosfilt(butter(order, [lo, hi], "band", fs=SR, output="sos"), x)
    return sosfilt(butter(order, lo or hi, "high" if lo else "low", fs=SR, output="sos"), x)


def env(n, a, d, p=1.0): t = np.arange(n) / SR; return np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a) / d) ** p
def slow(s, rate, k): n = int(s * SR); m = max(3, int(s * rate)); v = np.random.default_rng(k).random(m); v = np.r_[v, v[0]]; x = np.linspace(0, m, n, endpoint=False); i = x.astype(int); f = x - i; f = f * f * (3 - 2 * f); return v[i] * (1 - f) + v[i + 1] * f


def room(x, s=1.6, wet=.3, k=1):
    """Stereo space: early air and a soft tail."""
    n = int(s * SR); out = []
    for ch in (0, 1):
        ir = np.random.default_rng(k * 10 + ch).normal(0, 1, n) * np.exp(-np.arange(n) / SR * 4.6 / s); ir = band(ir, None, 5200); ir /= np.sqrt((ir ** 2).sum())
        dry = x if x.ndim == 1 else x[:, ch]
        out.append(np.r_[dry, np.zeros(n)] + wet * fftconvolve(dry, ir)[:len(dry) + n] if len(fftconvolve(dry, ir)) >= len(dry) + n else np.r_[dry, np.zeros(n)] + wet * np.r_[fftconvolve(dry, ir), np.zeros(len(dry) + n)][:len(dry) + n])
    return np.stack(out, 1)


def loop(x, over=1.5):
    """Folds the tail over the start so it repeats without a seam."""
    n = int(over * SR); f = np.linspace(0, 1, n); f = f[:, None] if x.ndim == 2 else f
    body = x[:-n].copy(); body[:n] = body[:n] * np.sqrt(f) + x[-n:] * np.sqrt(1 - f); return body


def ring(x, s):
    """A loop of exactly s seconds: whatever sounds past the end comes round to the beginning."""
    n = int(s * SR); out = np.zeros((n, 2)); 
    for i in range(0, len(x), n): c = x[i:i + n]; out[:len(c)] += c
    return out


def pluck(f, s=1.4, soft=1.0):
    """A wooden bar: a fundamental with quickly dying uneven overtones."""
    t = T(s); return (np.sin(2 * np.pi * f * t) * np.exp(-t * 3.4 / soft) + .32 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 13) + .10 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-t * 34)) * np.minimum(1, t / .003)


def bell(f, s=2.2): t = T(s); return sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * d) for r, a, d in ((1, 1, 2.2), (2.01, .42, 3.6), (3.02, .18, 6), (4.2, .08, 9))) * np.minimum(1, t / .006)


def sweep(f0, f1, s, p=1.0): t = T(s); f = f0 * (f1 / f0) ** ((t / s) ** p); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def add(buf, x, at): i = int(at * SR); e = min(len(buf), i + len(x)); buf[i:e] += x[:e - i]


def chirp(k):
    """One bird phrase."""
    r = np.random.default_rng(k); out = np.zeros(int(1.6 * SR)); at = 0; f = r.uniform(2300, 4300); kind = r.integers(3)
    for j in range(r.integers(2, 6)):
        s = r.uniform(.05, .17); up = r.uniform(.78, 1.35) if kind else (1.25 if j % 2 else .8); n = sweep(f, f * up, s, r.uniform(.6, 1.7)) * np.sin(np.pi * np.linspace(0, 1, int(s * SR))) ** 1.3
        if kind == 2: n *= .6 + .4 * np.sin(2 * np.pi * 34 * T(s))
        add(out, n, at); at += s + r.uniform(.02, .11)
    return out


def forest():
    s = 26; r = np.random.default_rng(4); out = np.zeros((int((s + 3) * SR), 2))
    for ch in (0, 1): out[:, ch] = band(N(s + 3, ch), 180, 900) * (.10 + .22 * slow(s + 3, .4, ch)) + band(N(s + 3, 5 + ch), 1600, 5200) * (.02 + .07 * slow(s + 3, .6, 9 + ch) ** 2)
    for j in range(17):
        p, d = r.random(), r.uniform(.10, .42); c = room(chirp(j) * d * .30, 1.4, .8 - d); at = int(r.uniform(0, s) * SR); e = min(len(out), at + len(c)); out[at:e] += c[:e - at] * [1.3 * (1 - p), 1.3 * p]
    return loop(out, 3)


def lonely():
    s = 22; out = np.zeros((int(s * SR), 2))
    for ch in (0, 1):
        n = N(s, 20 + ch); out[:, ch] = band(n, 120, 480) * (.15 + .3 * slow(s, .3, ch)) + band(n, 640, 690, 1) * .9 * slow(s, .35, 30 + ch) ** 3 + band(n, 940, 985, 1) * .6 * slow(s, .3, 40 + ch) ** 3
    return loop(out, 3) * .8


def deep():
    s = 24; t = T(s); r = np.random.default_rng(3); d = sum(a * np.sin(2 * np.pi * f * t + p) for f, a, p in ((55, .5, 0), (55.4, .4, 1), (82.4, .22, 2), (110.3, .10, 3))) * (.5 + .3 * slow(s, .25, 1)); out = np.stack([d, np.roll(d, 700)], 1) * .5 + np.stack([band(N(s, k), 90, 320) for k in (1, 2)], 1) * .12
    for j in range(11): f = r.uniform(700, 1500); c = room(sweep(f, f * 1.7, .07) * env(int(.07 * SR), .002, .02) * r.uniform(.08, .22), 2.4, 1.6); add(out, c, r.uniform(0, s - 3))
    return loop(out, 3)


NOTE = lambda n: 220 * 2 ** (n / 12)


def calm():
    """Quiet bed: slow open chords and a few wooden notes, invented for this game."""
    s = 48; out = np.zeros(int((s + 4) * SR)); r = np.random.default_rng(8)
    for k, ch in enumerate(((0, 7, 14, 16), (-3, 4, 12, 16), (-7, 0, 9, 14), (-5, 2, 11, 14))):
        n = int(14 * SR); t = np.arange(n) / SR; e = np.sin(np.pi * np.clip(t / 14, 0, 1)) ** 1.3
        for q in ch:
            for dt in (-.13, .12): add(out, .055 * e * (np.sin(2 * np.pi * (NOTE(q - 12) * 2 ** (dt / 24)) * t) + .22 * np.sin(4 * np.pi * NOTE(q - 12) * t)), k * 12)
        for j in range(3): add(out, pluck(NOTE(ch[r.integers(4)] + 12), 2.2, 1.8) * r.uniform(.05, .11), k * 12 + 1.5 + j * 3 + r.uniform(0, 1.6))
    return ring(room(out, 3, .8), s)


def chase():
    """120 beats a minute: a heart, a wooden figure that never settles, and air rising."""
    s = 16; out = np.zeros(int((s + 2) * SR)); b = .25
    for i in range(int(s / b)):
        q = i % 16
        if q in (0, 3, 6, 8, 11, 14): n = sweep(105, 42, .26) * env(int(.26 * SR), .002, .085); add(out, n * (.95 if q in (0, 8) else .6), i * b); add(out, band(N(.03, i), 900, 3000) * .10, i * b)
        n = (0, 7, 3, 7, 10, 7, 3, 7)[i % 8] + (0, 0, -4, -2)[(i // 16) % 4]; add(out, pluck(NOTE(n), .5, .5) * (.24 if i % 4 == 0 else .15), i * b)
        if q % 2: add(out, band(N(.05, 50 + i), 5000, 9000) * env(int(.05 * SR), .001, .014) * .10, i * b)
    t = T(s + 2); out += sum(np.sign(np.sin(2 * np.pi * f * t)) * a for f, a in ((55, .03), (55.3, .03))) * (.6 + .4 * np.sin(2 * np.pi * t / 4))
    return ring(room(out, .9, .22), s)


def fade():
    s = 12; t = T(s); out = np.zeros((len(t), 2))
    for ch in (0, 1):
        n = N(s, 60 + ch); g = band(n, 28, 110) * 3.0 * (.6 + .5 * slow(s, 3, ch)) + band(n, 300, 1100) * .35 * slow(s, 5, 3 + ch) ** 2 + band(n, 3000, 8000) * .14 * slow(s, 9, 7 + ch) ** 3
        out[:, ch] = np.tanh(g * .8)
    return loop(out, 1.5)


def river():
    s = 14; out = np.zeros((int(s * SR), 2)); r = np.random.default_rng(31)
    for ch in (0, 1): n = N(s, 130 + ch); out[:, ch] = band(n, 260, 900) * (.25 + .3 * slow(s, 2, ch)) + band(n, 1200, 4200) * .22 * slow(s, 7, 4 + ch) ** 2
    for j in range(90): f = r.uniform(420, 1300); q = r.uniform(.03, .08); c = sweep(f, f * r.uniform(1.3, 2.2), q) * np.sin(np.pi * np.linspace(0, 1, int(q * SR))) * r.uniform(.05, .2); at = int(r.uniform(0, s - .2) * SR); p = r.random(); out[at:at + len(c)] += np.stack([c * (1 - p), c * p], 1)
    return loop(out, 1.5)


def rapids(): s = 10; return loop(np.stack([np.tanh(band(N(s, 140 + c), 70, 420) * 1.9 * (.7 + .4 * slow(s, 4, c)) + band(N(s, 142 + c), 900, 5200) * .5 * (.6 + .5 * slow(s, 6, 3 + c))) for c in (0, 1)], 1), 1.5)
def falls(): s = 10; return loop(np.stack([band(N(s, 150 + c), 50, 5200, 1) * (.8 + .2 * slow(s, 5, c)) + band(N(s, 152 + c), 40, 160) * 1.6 for c in (0, 1)], 1), 1.5)


def under():
    s = 20; t = T(s); out = np.stack([band(N(s, 160 + c), 40, 240) * (.5 + .4 * slow(s, .5, c)) for c in (0, 1)], 1); d = sum(a * np.sin(2 * np.pi * f * t) for f, a in ((110, .16), (110.6, .14), (164.8, .09), (220.4, .05))) * (.4 + .5 * slow(s, .3, 9)); out += d[:, None]
    r = np.random.default_rng(16)
    for j in range(14): add(out, bubble_()[:, None] * r.uniform(.1, .3) * [r.random(), r.random()], r.uniform(0, s - 2.6))
    return loop(out, 2)


def bubble_(): out = np.zeros(int(.7 * SR)); r = np.random.default_rng(17); [add(out, sweep(f, f * 1.9, .06) * np.sin(np.pi * np.linspace(0, 1, int(.06 * SR))) * .6, j * .08 + r.uniform(0, .04)) for j, f in enumerate(r.uniform(320, 760, 7))]; return out


def ride():
    """The rapids: wide rolling drums and a bright wooden figure in five notes, twice as long as the chase and hopeful."""
    s = 16; out = np.zeros(int((s + 2) * SR)); b = .25
    for i in range(64):
        q = i % 16
        if q in (0, 4, 7, 10, 12, 15): add(out, sweep(120, 56, .3) * env(int(.3 * SR), .002, .10) * (.9 if q in (0, 12) else .55), i * b)
        n = (0, 7, 12, 14, 16, 14, 12, 7)[i % 8] + (0, 5, -3, 7)[(i // 16) % 4]; add(out, pluck(NOTE(n), .6, .7) * (.24 if i % 4 == 0 else .15), i * b); add(out, band(N(.05, i), 4000, 9000) * env(int(.05 * SR), .001, .016) * .08, i * b)
    t = T(4)
    for k, ch in enumerate(((0, 7, 16), (5, 12, 21), (-3, 4, 12), (7, 14, 23))): add(out, sum(np.sin(2 * np.pi * NOTE(n) * t) for n in ch) * np.sin(np.pi * t / 4) ** .8 * .07, k * 4)
    return ring(room(out, 1.2, .28), s)


def opening():
    """Music for the opening, invented for it: warmth, a held breath as the tree fades, then flight with the petal."""
    out = np.zeros(int(48 * SR)); r = np.random.default_rng(18)
    def pad(ch, at, s, g=.06): t = T(s); e = np.sin(np.pi * np.clip(t / s, 0, 1)) ** .9; [add(out, g * e * (np.sin(2 * np.pi * NOTE(n) * 2 ** (d / 1200) * t) + .3 * np.sin(4 * np.pi * NOTE(n) * t) * e), at) for n in ch for d in (-6, 5)]
    for at, ch in ((0, (-12, 0, 7, 16)), (4.6, (-7, 0, 9, 17))): pad(ch, at, 6)
    for i, n in enumerate((16, 14, 12, 7, 9, 12, 14, 16, 19)): add(out, pluck(NOTE(n), 2.4, 2) * .16, 1.4 + i * .85)
    pad((-12, -9, -2, 3), 9.4, 7, .055); add(out, sweep(70, 46, 5) * np.sin(np.pi * T(5) / 5) * .3, 10)
    for i, n in enumerate((15, 10, 3)): add(out, bell(NOTE(n), 3) * .16, 11 + i * 1.3)
    for k, ch in enumerate(((-12, 0, 7, 12, 16), (-5, 2, 11, 14, 19), (-3, 4, 9, 12, 16), (-7, 5, 9, 12, 21))):
        pad(ch, 16 + k * 4, 5.6, .06 + .008 * k)
        for i in range(16): add(out, pluck(NOTE(ch[1 + i % 4] + (12 if i % 8 > 3 else 0)), 1.3, 1.1) * (.10 + .012 * k), 16 + k * 4 + i * .25)
        for i in (0, 1.5, 2.5): add(out, sweep(96, 48, .4) * env(int(.4 * SR), .004, .13) * (.22 + .08 * k), 16 + k * 4 + i)
    pad((-12, 0, 7, 12, 16, 24), 32, 13, .065); [add(out, bell(NOTE(n), 3.4) * .20, 32 + i * .32) for i, n in enumerate((12, 16, 19, 24, 28))]
    return room(out, 3, .6)


def battle():
    """The Choked Root: slow heavy drums, a low figure that turns on itself, breath between."""
    s = 16; out = np.zeros(int((s + 2) * SR)); b = 60 / 96 / 2
    n = int(s / b)
    b = s / n
    for i in range(n):
        q = i % 12
        if q in (0, 3, 5, 8, 10): add(out, sweep(96, 38, .4) * env(int(.4 * SR), .002, .13) * (1 if q in (0, 8) else .6), i * b); add(out, band(N(.06, i), 600, 2400) * env(int(.06 * SR), .001, .02) * .3, i * b)
        if q in (2, 6, 9, 11): add(out, band(N(.09, 90 + i), 2200, 7000) * env(int(.09 * SR), .001, .022) * .16, i * b)
        add(out, pluck(NOTE((-12, -5, -9, -5, -2, -5)[i % 6] + (0, 0, 1, -4)[(i // 12) % 4]), .7, .7) * .24, i * b)
    t = T(4)
    for k, ch in enumerate(((-12, -5, 3), (-11, -4, 1), (-14, -5, 2), (-12, -6, 3))): add(out, sum(np.sin(2 * np.pi * NOTE(n_) * t) + .3 * np.sin(4 * np.pi * NOTE(n_) * t) for n_ in ch) * np.sin(np.pi * t / 4) ** .7 * .07, k * 4)
    return ring(room(out, 1.4, .3), s)


def prologue():
    """Music for the long opening. Its tune is written for this game and quotes no tradition.
    0 village at dawn, 38 the great tree, 49 the fading, 56 the empty village, 82 the petal's flight, 98 home."""
    out = np.zeros(int(112 * SR)); r = np.random.default_rng(28)
    def pad(ch, at, s, g=.05): t = T(s); e = np.sin(np.pi * np.clip(t / s, 0, 1)) ** .8; [add(out, g * e * (np.sin(2 * np.pi * NOTE(n) * 2 ** (d / 1200) * t) + .28 * np.sin(4 * np.pi * NOTE(n) * t) * e), at) for n in ch for d in (-6, 5)]
    def flute(n, at, s, g=.10): t = T(s); v = NOTE(n) * (1 + .005 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t / .5)); e = np.minimum(1, t / .09) * np.minimum(1, (s - t) / .25); add(out, g * e * (np.sin(2 * np.pi * np.cumsum(v) / SR) + .16 * np.sin(4 * np.pi * np.cumsum(v) / SR)) + g * .10 * e * band(N(s, int(at * 7)), 900, 3800), at)
    tune = ((0, 12, 1.4), (1.5, 14, .7), (2.2, 16, 1.6), (4, 19, 1.2), (5.2, 16, .8), (6, 14, 1.9), (8, 12, 1.0), (9, 9, .9), (10, 12, 2.2), (12.4, 14, .8), (13.2, 16, 2.4))
    for k, ch in enumerate(((-12, 0, 7, 16), (-15, -3, 4, 12), (-8, -1, 7, 11), (-7, 0, 9, 16)) * 2 + ((-12, 0, 7, 14, 16),)): pad(ch, .6 + k * 4.2, 6.2, .046 + .001 * k)
    for a, n, s in tune: flute(n, 7 + a, s); flute(n + (0 if a < 8 else 0), 22.5 + a, s, .12)
    for i in range(112): 
        if i > 8: add(out, pluck(NOTE((12, 19, 16, 24, 14, 19, 16, 21)[i % 8] - (0, 3, 4, 5)[(i // 14) % 4] % 5), 1.3, 1.2) * (.05 + .035 * min(1, i / 50)), 4 + i * .3)
    for i in range(28): add(out, sweep(110, 60, .3) * env(int(.3 * SR), .003, .10) * (.18 if i % 4 else .30), 10.6 + i * 1.0 + (.15 if i % 4 == 3 else 0))
    for at, ch in ((37.6, (-12, 0, 7, 16, 19)), (42.4, (-7, 0, 9, 17, 21))): pad(ch, at, 6.8, .06)
    for i, n in enumerate((16, 19, 24, 21, 19, 16, 14, 12)): add(out, bell(NOTE(n + 12), 2.6) * .12, 39 + i * 1.1)
    pad((-12, -9, -2, 3), 48.4, 8, .055); add(out, sweep(70, 44, 6) * np.sin(np.pi * T(6) / 6) * .34, 49); [add(out, bell(NOTE(n), 3) * .13, 50 + i * 1.5) for i, n in enumerate((15, 10, 3))]
    for k, ch in enumerate(((-12, -5, 0, 3), (-14, -5, -2, 3), (-16, -4, 0, 3), (-17, -5, -1, 2))): pad(ch, 55 + k * 6.4, 8.6, .040)                    # the same tune, minor and alone
    for a, n, s in ((0, 12, 2.2), (2.6, 14, 1.0), (3.6, 15, 2.6), (7, 14, 1.4), (8.6, 10, 3.0), (13, 12, 1.6), (14.8, 7, 3.6), (20, 3, 1.6), (21.8, 7, 3.4)): flute(n, 56 + a, s, .085)
    for k, ch in enumerate(((-12, 0, 7, 12, 16), (-5, 2, 11, 14, 19), (-3, 4, 9, 12, 16), (-7, 5, 9, 12, 21))):
        pad(ch, 82 + k * 4, 5.6, .06 + .008 * k); [add(out, pluck(NOTE(ch[1 + i % 4] + (12 if i % 8 > 3 else 0)), 1.3, 1.1) * (.10 + .012 * k), 82 + k * 4 + i * .25) for i in range(16)]; [add(out, sweep(96, 48, .4) * env(int(.4 * SR), .004, .13) * (.22 + .08 * k), 82 + k * 4 + i) for i in (0, 1.5, 2.5)]
    for a, n, s in tune[:8]: flute(n, 84 + a * 1.4, s * 1.4, .10 + .003 * a)
    pad((-12, 0, 7, 12, 16, 24), 98, 13, .065); [add(out, bell(NOTE(n), 3.4) * .20, 98 + i * .32) for i, n in enumerate((12, 16, 19, 24, 28))]
    return room(out, 3, .55)


def thunder(): s = 4.6; t = T(s); n = N(s, 62); return room(np.tanh((band(n, 26, 130) * 5 * (np.exp(-t * .9) * (1 + .6 * slow(s, 5, 63))) + band(n, 700, 5200) * np.exp(-t * 9) * 1.1)), 2, .4)
def twang(): s = .9; t = T(s); return sweep(150, 420, s, .25) * np.exp(-t * 5) * .5 * (1 + .6 * np.sin(2 * np.pi * 27 * t)) + pluck(262, s, .5) * .5 + band(N(s, 64), 900, 4000) * np.exp(-t * 20) * .5
def whistle(fs, s, wob=0.0): t = T(s); f = np.interp(t / s, np.linspace(0, 1, len(fs)), fs) * (1 + wob * np.sin(2 * np.pi * 26 * t)); p = 2 * np.pi * np.cumsum(f) / SR; return (np.sin(p) + .16 * np.sin(2 * p) + .05 * np.sin(3 * p)) * np.sin(np.pi * np.clip(t / s, 0, 1)) ** .7
def koel(k):
    """The koel: ku-OO, again and again, each a little higher."""
    out = np.zeros(int(7 * SR)); g = np.random.default_rng(k); at = 0
    for i in range(4 + k % 2): h = 1 + .035 * i; add(out, whistle((760 * h, 800 * h), .16) * .5, at); add(out, whistle((820 * h, 1180 * h, 1290 * h, 1190 * h), .46) * (.7 + .08 * i), at + .19); at += 1.12 + g.uniform(-.05, .05)
    return out
def dove(k):
    """A spotted dove: soft, from somewhere above."""
    out = np.zeros(int(4 * SR))
    for r in range(2): [add(out, whistle((q * .96, q, q * .97), s, .012) * v, r * 1.75 + a) for a, s, q, v in ((0, .16, 545, .4), (.24, .15, 560, .4), (.48, .52, 530, .75))]
    return out
def barbet(k): out = np.zeros(int(9 * SR)); [add(out, whistle((672, 690, 676), .12) * (.5 + .5 * min(1, i / 5)), i * .56) for i in range(14)]; return out


def morning():
    """The forest awake: birds of central India near and far, each with its own room between the trees."""
    s = 44; r = np.random.default_rng(12); out = np.zeros((int((s + 8) * SR), 2))
    def put(x, at, gain, far, p): c = room(x * gain, 2.2, far); i = int(at * SR); e = min(len(out), i + len(c)); out[i:e] += c[:e - i] * [1.3 * (1 - p), 1.3 * p]
    for j in range(34): put(chirp(200 + j), r.uniform(0, s - 2), r.uniform(.05, .17), r.uniform(.25, .8), r.random())
    for at, k, g, p in ((4, 1, .075, .2), (26, 2, .055, .85)): put(koel(k), at, g, .55, p)
    for at, g, p in ((16, .070, .15), (37, .085, .75)): put(dove(1), at, g, .40, p)
    put(barbet(1)[:int(4.6 * SR)], 11, .024, .45, .95)
    return ring(out, s)


def insects():
    """Warm air singing: crickets close by, cicadas swelling and falling away in the crowns."""
    s = 30; t = T(s); out = np.zeros((len(t), 2)); r = np.random.default_rng(6)
    for ch in (0, 1): out[:, ch] = band(N(s, 210 + ch), 4300, 5600) * (.55 + .45 * np.sin(2 * np.pi * (13 + ch) * t)) * (.05 + .30 * slow(s, .22, 50 + ch) ** 2) + band(N(s, 214 + ch), 6200, 8000) * .05 * slow(s, .3, 54 + ch)
    for f, rate, p in ((4150, 1.45, .2), (4620, 1.13, .8), (3890, .82, .5)):
        for i in range(int(s * rate) - 1): c = sum((np.r_[np.zeros(int(q * .028 * SR)), np.sin(2 * np.pi * f * T(.02)) * np.hanning(int(.02 * SR)), np.zeros(int((2 - q) * .028 * SR))])[:int(.075 * SR)] for q in range(3)); add(out, c[:, None] * .05 * [1 - p, p], .1 + i / rate + r.normal(0, .012))
    return loop(out, 3)


def leaves():
    """Wind walking through leaves: thousands of small dry touches, never even."""
    s = 28; out = np.zeros((int(s * SR), 2)); r = np.random.default_rng(9)
    for ch in (0, 1):
        gust = slow(s, .28, 60) * .7 + slow(s, .5, 61 + ch) * .3; n = N(s, 220 + ch); touch = np.clip(band(np.abs(N(s, 230 + ch)), None, 70) - .78, 0, None) * 6
        out[:, ch] = band(n, 1100, 6800) * (.10 + 1.0 * gust ** 2) * (.45 + touch) + band(n, 200, 700) * .20 * gust ** 1.5
    return loop(out, 3)


def sing():
    """The forest wakes: a gust runs through the leaves, small wings go up, and the birds begin."""
    s = 6.5; t = T(s); out = np.zeros((int(8.5 * SR), 2)); e = np.sin(np.pi * np.clip(t / 3.6, 0, 1)) ** 1.6
    for ch in (0, 1): out[:len(t), ch] += band(N(s, 240 + ch), 900, 6500) * e * .42 + band(N(s, 244 + ch), 160, 600) * e * .30
    for j in range(16): add(out, (band(N(.05, 250 + j), 700, 4000) * np.hanning(int(.05 * SR)) * .30)[:, None] * [1 - j / 16, j / 16], .55 + j * .062)
    for j, (at, k) in enumerate(((1.0, 31), (1.5, 44), (1.9, 52), (2.4, 38), (3.0, 61), (3.5, 47), (4.2, 70))): c = room(chirp(k) * .17, 1.5, .7); add(out, c * [1.3 * (j % 3) / 2, 1.3 * (1 - (j % 3) / 2)], at)
    return out


def memory():
    """The root wakes: one low breath, a slow climb of bells, and the Mahua's own few notes from the opening."""
    out = np.zeros(int(16 * SR))
    def pad(ch, at, s, g): t = T(s); e = np.sin(np.pi * np.clip(t / s, 0, 1)) ** .9; [add(out, g * e * (np.sin(2 * np.pi * NOTE(n) * 2 ** (d / 1200) * t) + .3 * np.sin(4 * np.pi * NOTE(n) * t) * e), at) for n in ch for d in (-6, 5)]
    pad((-24, -12, -5), 0, 6, .07); pad((-12, 0, 7, 12), 3.2, 6.5, .06); pad((-7, 5, 9, 16, 21), 8, 7.5, .06)
    [add(out, bell(NOTE(n), 2.8) * .15, .5 + i * .42) for i, n in enumerate((-5, 0, 2, 7, 12, 14, 19, 24))]
    for i, (n, a) in enumerate(((12, 0), (14, 1.1), (16, 1.7), (19, 3.2), (16, 4.3), (14, 5.1))): s = 1.7; t = T(s); add(out, .13 * np.minimum(1, t / .09) * np.minimum(1, (s - t) / .3) * (np.sin(2 * np.pi * NOTE(n) * t + .9 * np.sin(2 * np.pi * 5 * t)) + .16 * np.sin(4 * np.pi * NOTE(n) * t)), 6.6 + a)
    return room(out, 3, .6)


def swing(): n = N(.24, 41); return band(n, 420, 2600) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .7) ** 3
def hit(): t = T(.34); return sweep(230, 62, .34) * np.exp(-t * 15) + band(N(.34, 42), 300, 3000) * env(len(t), .001, .03) * .9 + .3 * pluck(196, .34, .4)
def knock(): return pluck(150, .4, .35) + band(N(.4, 43), 800, 3600) * env(int(.4 * SR), .001, .016) * .8
def hurt(): t = T(.5); return sweep(190, 70, .5) * np.exp(-t * 8) + band(N(.5, 44), 100, 700) * np.exp(-t * 12) * 1.2
def creak(): out = np.zeros(int(.7 * SR)); r = np.random.default_rng(45); [add(out, sweep(f, f * r.uniform(.8, 1.3), .05) * env(int(.05 * SR), .002, .015) * r.uniform(.2, .7), .55 * j / 16) for j, f in enumerate(r.uniform(140, 380, 16))]; return room(out, .5, .3)
def rush(): n = N(.42, 46); t = T(.42); return band(n, 300, 5200) * np.sin(np.pi * (t / .42) ** .45) ** 2 * .8 + sweep(520, 180, .42) * np.exp(-t * 9) * .2
def bloom(): out = np.zeros(int(2.8 * SR)); t = T(1.2); add(out, sweep(70, 36, 1.2) * np.exp(-t * 3.4) * .9 + band(N(1.2, 47), 300, 6000) * np.exp(-t * 6) * .4, 0); [add(out, bell(NOTE(n + 12), 2.2) * .26, i * .05) for i, n in enumerate((0, 7, 12, 16, 19, 24))]; return room(out, 1.8, .5)
def free(): out = np.zeros(int(1.8 * SR)); [add(out, pluck(NOTE(n + 12), .9, .9) * .3 + bell(NOTE(n + 24), .9) * .12, i * .065) for i, n in enumerate((0, 4, 7, 12, 16, 19))]; return room(out, 1.3, .45)
def storm():
    s = 16; out = np.zeros((int(s * SR), 2)); r = np.random.default_rng(61)
    for ch in (0, 1): n = N(s, 170 + ch); out[:, ch] = band(n, 1400, 7600) * (.30 + .14 * slow(s, .8, ch)) + band(n, 120, 620) * (.25 + .75 * slow(s, .45, 3 + ch) ** 2) + band(n, 560, 640, 1) * 1.1 * slow(s, .5, 8 + ch) ** 3
    return loop(out, 2)


def gallop():
    """Riding: four hooves and a rising figure over open fifths, 132 beats a minute."""
    s = 16; out = np.zeros(int((s + 2) * SR)); n = 70; b = s / n
    for i in range(n):
        if i % 2 == 0: [add(out, (sweep(180, 74, .07) * env(int(.07 * SR), .001, .018) + band(N(.07, i * 4 + k), 300, 1600) * .16) * (.62 - .10 * k), i * b + d) for k, d in enumerate((0, .075, .16))]
        if i % 8 in (0, 3, 6): add(out, sweep(104, 44, .34) * env(int(.34 * SR), .002, .11) * .85, i * b)
        q = (0, 7, 12, 7, 14, 12, 16, 19)[i % 8] + (0, 3, -2, 5, 7)[(i // 14) % 5]; add(out, pluck(NOTE(q), .5, .55) * (.25 if i % 4 == 0 else .16), i * b)
        add(out, band(N(.045, 300 + i), 4500, 9000) * env(int(.045 * SR), .001, .012) * (.10 if i % 2 else .05), i * b)
    for k, ch in enumerate(((0, 7, 12), (3, 10, 15), (-2, 5, 10), (5, 12, 17), (7, 14, 19))): t = T(3.4); e = np.minimum(1, t / .15) * np.minimum(1, (3.4 - t) / .5); add(out, sum(np.sin(2 * np.pi * NOTE(m) * t) + .35 * np.sin(4 * np.pi * NOTE(m) * t) + .15 * np.sin(6 * np.pi * NOTE(m) * t) for m in ch) * e * .055, k * 3.2)
    return ring(room(out, 1.1, .24), s)


def breath(): s = 8; return loop(np.stack([band(N(s, 70 + c), 260, 1500) * (.35 + .25 * slow(s, 1.2, c)) for c in (0, 1)], 1), 1.5)
def cloth(): s = 4; n = band(N(s, 80), 240, 2100); return loop(n * (.22 + .5 * np.abs(np.sin(2 * np.pi * 5.5 * T(s) + 2 * slow(s, 2, 1))) ** 3), .5)
def rolling(): s = 5; n = N(s, 90); return loop(band(n, 50, 210) * 1.6 * (.4 + .6 * slow(s, 7, 1)) + band(n, 700, 2600) * .16 * slow(s, 14, 2) ** 3, .8)


def step(k): r = np.random.default_rng(100 + k); s = .17; n = N(s, 100 + k); return band(n, 900 * r.uniform(.8, 1.3), 4800) * env(len(n), .006, .026) * .5 + band(n, 90, 260) * env(len(n), .003, .022) * 1.4 + sum(np.roll(band(N(s, 300 + k * 9 + j), 2500, 8000) * env(len(n), .001, .006), int(r.uniform(.01, .09) * SR)) for j in range(4)) * .22
def land(): n = N(.4, 7); return band(n, 60, 190) * env(len(n), .003, .07) * 2.6 + band(n, 700, 3600) * env(len(n), .008, .07) * .5
def hop(): n = N(.28, 8); return band(n, 500, 2400) * np.sin(np.pi * np.linspace(0, 1, len(n))) ** 2 * .5
def openair(): n = N(.5, 9); t = T(.5); return band(n, 300, 1900) * np.sin(np.pi * np.minimum(1, t / .5) ** .5) ** 2 * .9 + sweep(180, 420, .5) * env(len(t), .06, .12) * .10
def splash(): n = N(.8, 21); e = env(len(n), .004, .16); return band(n, 300, 3200) * e * .9 + band(n, 70, 260) * env(len(n), .003, .07) * 2 + np.r_[np.zeros(int(.12 * SR)), bubble_(), np.zeros(SR)][:len(n)] * .5
def surface(): n = N(.5, 22); return band(n, 700, 4600) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .6) ** 2 * .5
def stroke(): n = N(.5, 23); return band(n, 160, 700) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .7) ** 2
def bubble(): return bubble_()
def flood(): s = 4.2; n = N(s, 24); t = T(s); return room(np.tanh((band(n, 40, 260) * 3 + band(n, 500, 4000) * .8) * np.minimum(1, (t / 2.2) ** 2) * np.exp(-np.maximum(0, t - 2.6) * 1.6) * 1.2), 1.4, .3)
def boing(): s = .7; t = T(s); f = 95 + 190 * (1 - np.exp(-t * 9)) + 26 * np.sin(2 * np.pi * 11 * t) * np.exp(-t * 6); return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 6.5) + .3 * pluck(330, s, .4) + band(N(s, 3), 80, 300) * env(len(t), .002, .04) * 1.5
def flower(): return room(bell(880, 1.4) * .5 + np.r_[np.zeros(int(.07 * SR)), bell(1318.5, 1.33)[:len(bell(880, 1.4)) - int(.07 * SR)]] * .4, 1.2, .35)
def feather(): out = np.zeros(int(2.6 * SR)); [add(out, bell(NOTE(n + 12), 1.8) * .4, i * .10) for i, n in enumerate((0, 4, 7, 11, 14, 19))]; return room(out, 1.8, .4)
def lamp(): out = np.zeros(int(3 * SR)); t = T(2.4); add(out, sum(np.sin(2 * np.pi * NOTE(n) * t) for n in (0, 7, 12)) * np.sin(np.pi * t / 2.4) ** 1.4 * .16, 0); [add(out, bell(NOTE(n + 12), 1.8) * .30, .25 + i * .18) for i, n in enumerate((0, 7, 16))]; return room(out, 2.2, .5)
def wake(): out = np.zeros(int(5 * SR)); t = T(4); add(out, sum(np.sin(2 * np.pi * NOTE(n) * t + k) for k, n in enumerate((-12, -5, 0, 7, 14))) * np.sin(np.pi * (t / 4) ** .7) ** 1.5 * .16, 0); [add(out, pluck(NOTE(n + 12), 1.6, 1.3) * .30, .3 + i * .16) for i, n in enumerate((0, 2, 7, 9, 14, 16, 21, 26))]; return room(out, 2.6, .5)
def grow():
    s = 3; out = np.zeros(int((s + .6) * SR)); r = np.random.default_rng(5)
    for j in range(46): q = r.uniform(.02, .07); f = r.uniform(130, 520); add(out, sweep(f, f * r.uniform(.7, 1.5), q) * env(int(q * SR), .002, q / 3) * r.uniform(.1, .5) + band(N(q, j), 400, 2400) * .22, s * r.random() ** .8)
    return room(band(out, 90, None) + np.r_[band(N(s, 6), 60, 240) * np.sin(np.pi * T(s) / s) * .9, np.zeros(len(out) - int(s * SR))], .9, .3)
def crack(): out = np.zeros(int(1.4 * SR)); r = np.random.default_rng(6); [add(out, band(N(.05, j), 500, 4200) * env(int(.05 * SR), .001, .012) * r.uniform(.4, 1.2), .5 * r.random() ** 2) for j in range(16)]; add(out, sweep(120, 45, .5) * env(int(.5 * SR), .004, .14) * .9, .1); return room(out, .9, .3)
def fall(): out = np.zeros(int(3 * SR)); add(out, grow()[:int(1.1 * SR), 0] * .8, 0); add(out, band(N(1.6, 2), 40, 260) * env(int(1.6 * SR), .005, .30) * 3, 1.0); add(out, band(N(1.2, 3), 1200, 6000) * env(int(1.2 * SR), .03, .28) * .5, 1.0); return room(out, 1, .3)
def roar(): s = 3.4; t = T(s); n = N(s, 12); return room(np.tanh((band(n, 30, 140) * 4 + band(n, 240, 800) * .7) * np.sin(np.pi * (t / s) ** .55) ** 2 * 1.3) + sweep(70, 34, s) * np.sin(np.pi * t / s) * .5, 1.6, .4)
def held(): out = np.zeros(int(4.5 * SR)); add(out, roar()[:, 0][::-1][:int(2.2 * SR)] * .5 * np.linspace(1, 0, int(2.2 * SR)), 0); add(out, wake()[:int(4 * SR), 0] * .9, .2); return room(out, 2, .3)
def caught(): s = 1.2; t = T(s); return band(N(s, 15), 60, 900) * np.minimum(1, t / .25) * np.exp(-np.maximum(0, t - .25) * 4) * 1.6 + sweep(300, 60, s) * np.exp(-t * 3) * .35
def wings(): out = np.zeros(int(.8 * SR)); [add(out, band(N(.06, j), 700, 3600) * np.sin(np.pi * np.linspace(0, 1, int(.06 * SR))) * (.5 - j * .05), j * .085) for j in range(8)]; add(out, chirp(77) * .16, .1); return out
def hooves(): out = np.zeros(int(1.7 * SR)); [add(out, (sweep(170, 70, .08) * env(int(.08 * SR), .002, .02) + band(N(.08, j), 300, 1500) * .2) * (.8 - i * .14), i * .36 + j * .07) for i in range(5) for j in range(3)]; return room(out, .7, .3)
def rustle(k): n = N(.24, 200 + k); return band(n, 1100, 5200) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .7) ** 2 * .32


LOOPS = dict(forest=forest, lonely=lonely, deep=deep, calm=calm, chase=chase, fade=fade, breath=breath, river=river, rapids=rapids, falls=falls, under=under, ride=ride, battle=battle, storm=storm, gallop=gallop, cloth=cloth, rolling=rolling, morning=morning, insects=insects, leaves=leaves)
ONCE = {**{f"step_{k}": (step, k) for k in range(5)}, **{f"rustle_{k}": (rustle, k) for k in range(3)}, **{f.__name__: (f,) for f in (land, hop, openair, boing, flower, feather, lamp, wake, grow, crack, fall, roar, held, caught, wings, hooves, splash, surface, stroke, bubble, flood, opening, prologue, swing, hit, knock, hurt, creak, rush, bloom, free, thunder, twang, memory, sing)}}


def run(name):
    x = LOOPS[name]() if name in LOOPS else ONCE[name][0](*ONCE[name][1:])
    if name not in LOOPS: n = min(len(x), int(.02 * SR)); f = np.linspace(1, 0, n); x[-n:] = x[-n:] * (f[:, None] if x.ndim == 2 else f)
    peak = np.abs(x).max(); rms = np.sqrt((x ** 2).mean()); g = min(.89 / peak, (.12 if name in LOOPS else 9) / rms); x = x * g
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        wavfile.write(w.name, SR, (x * 32767).astype(np.int16)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "4", f"{OUT}/{name}.ogg"], check=True)
    seam = float(np.abs(x[0] - x[-1]).max()) if name in LOOPS else 0
    return name, len(x) / SR, seam, bool(np.isfinite(x).all())


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); want = sys.argv[1] if len(sys.argv) > 1 else ""
    with Pool(4) as p:
        for n, s, seam, ok in p.imap_unordered(run, [n for n in (*LOOPS, *ONCE) if want in n]): print(f"{n:10s} {s:5.1f} s" + (f"  seam {seam:.3f}" if seam else "") + ("" if ok else "  BROKEN"))
