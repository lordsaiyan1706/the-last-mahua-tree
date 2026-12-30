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
    """Under the old roots: slow air in a hollow place, and water dripping a long way off."""
    s = 24; r = np.random.default_rng(3); out = np.stack([band(N(s, k), 60, 240) * (.55 + .7 * slow(s, .3, k + 5)) + band(N(s, k + 7), 280, 620) * .10 * slow(s, .4, k + 9) ** 2 for k in (1, 2)], 1) * .5
    for j in range(13): add(out, room(drop(r.uniform(700, 1500)) * r.uniform(.10, .28), 2.4, 1.4), r.uniform(0, s - 3))
    return loop(out, 3)


NOTE = lambda n: 220 * 2 ** (n / 12)





def chase():
    """The forest coming down behind her: wood tearing, leaves whipped along the ground, and the air sucked backward."""
    s = 18; out = np.zeros((int((s + 2) * SR), 2)); r = np.random.default_rng(71)
    for ch in (0, 1): n = N(s + 2, 270 + ch); out[:, ch] = band(n, 40, 190) * (.9 + .9 * slow(s + 2, .9, 3)) + band(n, 900, 5200) * (.10 + .55 * slow(s + 2, 1.3, 5 + ch) ** 2) + band(n, 300, 800) * .30 * slow(s + 2, .8, 8 + ch)
    for j in range(15): c = mono(crack() if j % 3 else creak()); add(out, c[:, None] * r.uniform(.25, .75) * [r.uniform(.3, 1), r.uniform(.3, 1)], r.uniform(0, s - .5))
    for j in range(5): add(out, (band(N(.9, 300 + j), 30, 130) * env(int(.9 * SR), .004, .22) * 2.6)[:, None] * [1, 1], r.uniform(0, s - 1))                     # trunks meeting the ground
    return loop(out, 2)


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
    """Under water: a soft weight on the ears, currents turning over, bubbles."""
    s = 20; out = np.stack([band(N(s, 160 + c), 40, 240) * (.6 + .6 * slow(s, .5, c)) + band(N(s, 164 + c), 300, 900) * .10 * slow(s, .8, 4 + c) ** 2 for c in (0, 1)], 1)
    r = np.random.default_rng(16)
    for j in range(18): add(out, bubble_()[:, None] * r.uniform(.1, .3) * [r.random(), r.random()], r.uniform(0, s - 2.6))
    return loop(out, 2)


def bubble_(): out = np.zeros(int(.7 * SR)); r = np.random.default_rng(17); [add(out, sweep(f, f * 1.9, .06) * np.sin(np.pi * np.linspace(0, 1, int(.06 * SR))) * .6, j * .08 + r.uniform(0, .04)) for j, f in enumerate(r.uniform(320, 760, 7))]; return out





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
    """Something old straining in the ground: roots groaning, earth moving, wind that cannot settle."""
    s = 20; out = np.zeros((int((s + 2) * SR), 2)); r = np.random.default_rng(72)
    for ch in (0, 1): n = N(s + 2, 280 + ch); out[:, ch] = band(n, 28, 110) * (.7 + 1.5 * slow(s + 2, .6, 4) ** 2) + band(n, 200, 760) * .32 * slow(s + 2, .5, 6 + ch) ** 1.5 + band(n, 1500, 6000) * .10 * slow(s + 2, .9, 9 + ch) ** 2
    for j in range(16):
        q = r.uniform(.5, 1.3); t = T(q); f = r.uniform(52, 110); g = np.sign(np.sin(2 * np.pi * np.cumsum(f * (1 + .35 * slow(q, 6, 400 + j))) / SR)); add(out, (band(g, 90, 900) * np.sin(np.pi * t / q) ** 1.5 * (.4 + .6 * slow(q, 22, 420 + j)) * r.uniform(.12, .34))[:, None] * [r.uniform(.4, 1), r.uniform(.4, 1)], r.uniform(0, s - 1))
    return loop(out, 2)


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
def mono(x): return x if x.ndim == 1 else x.mean(1)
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


def dark():
    """The night's own voices: an owl far off and another answering, a nightjar knocking, frogs in some wet place."""
    s = 46; r = np.random.default_rng(76); out = np.zeros((int((s + 6) * SR), 2))
    def put(x, at, gain, far, p): c = room(x * gain, 2.0, far); i = int(at * SR); e = min(len(out), i + len(c)); out[i:e] += c[:e - i] * [1.3 * (1 - p), 1.3 * p]
    def owl(f): x = np.zeros(int(2.4 * SR)); [add(x, whistle((f * .97, f, f * .95), q) * v, a) for a, q, v in ((0, .22, .7), (.42, .16, .5), (.66, .62, 1))]; return x
    def jar(): x = np.zeros(int(3 * SR)); [add(x, whistle((1150, 900), .055) * (.4 + .6 * min(1, i / 5)), i * .17) for i in range(14)]; return x
    for at, f, g_, far, p in ((3, 392, .30, .8, .2), (7.2, 350, .16, 1.2, .9), (25, 392, .24, .9, .3), (29.5, 350, .15, 1.2, .85)): put(owl(f), at, g_, far, p)
    for at, p in ((14, .75), (36, .2)): put(jar(), at, .13, .7, p)
    for j in range(26): f = r.choice((640, 720, 830)); q = .09; x = np.zeros(int(.5 * SR)); [add(x, whistle((f, f * 1.12), q) * (.5 + .5 * np.sin(2 * np.pi * 60 * T(q))), k * .13) for k in range(r.integers(1, 4))]; put(x, r.uniform(0, s - 1), r.uniform(.03, .08), .5, r.uniform(.55, .95))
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
    """What water and roots remember: the forest as it once was, heard from very far away, coming nearer, and gone."""
    s = 12; t = T(s); out = np.zeros((int(15 * SR), 2)); e = np.sin(np.pi * t / s) ** 1.7; r = np.random.default_rng(75)
    for ch in (0, 1): out[:len(t), ch] += (band(N(s, 530 + ch), 700, 4800) * (.16 + .5 * slow(s, .5, ch)) + band(N(s, 534 + ch), 50, 260) * .9 + band(N(s, 538 + ch), 300, 900) * .20 * slow(s, 3, 3 + ch)) * e
    for j in range(16): at = r.uniform(1.5, 9.5); c = room(chirp(60 + j) * .20 * np.sin(np.pi * at / s) ** 1.5, 2.2, 1.0); p = r.random(); add(out, c * [1.3 * (1 - p), 1.3 * p], at)
    c = room(koel(2) * .10, 2.4, 1.0); add(out, c[:int(7 * SR)], 4.0); return out


def swing(): n = N(.24, 41); return band(n, 420, 2600) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .7) ** 3
def hit(): t = T(.34); return sweep(230, 62, .34) * np.exp(-t * 15) + band(N(.34, 42), 300, 3000) * env(len(t), .001, .03) * .9 + .3 * pluck(196, .34, .4)
def knock(): return pluck(150, .4, .35) + band(N(.4, 43), 800, 3600) * env(int(.4 * SR), .001, .016) * .8
def hurt(): t = T(.5); return sweep(190, 70, .5) * np.exp(-t * 8) + band(N(.5, 44), 100, 700) * np.exp(-t * 12) * 1.2
def creak(): out = np.zeros(int(.7 * SR)); r = np.random.default_rng(45); [add(out, sweep(f, f * r.uniform(.8, 1.3), .05) * env(int(.05 * SR), .002, .015) * r.uniform(.2, .7), .55 * j / 16) for j, f in enumerate(r.uniform(140, 380, 16))]; return room(out, .5, .3)
def rush(): n = N(.42, 46); t = T(.42); return band(n, 300, 5200) * np.sin(np.pi * (t / .42) ** .45) ** 2 * .8 + sweep(520, 180, .42) * np.exp(-t * 9) * .2
def bloom():
    """A ring of light opens: one gust thrown outward, leaves lifting all round, and wings."""
    s = 1.8; t = T(s); out = np.zeros((int(2.6 * SR), 2))
    for ch in (0, 1): out[:len(t), ch] += band(N(s, 550 + ch), 60, 420) * np.minimum(1, t / .03) * np.exp(-t * 4.5) * 2.2 + band(N(s, 554 + ch), 1000, 7000) * np.sin(np.pi * np.clip(t / 1.5, 0, 1) ** .6) ** 2 * .50
    add(out, mono(wings())[:, None] * .5 * [1, .7], .35); return out
def free():
    """What was held comes loose: dry wood gives way, air rushes in, and many small wings go up."""
    out = np.zeros((int(4.4 * SR), 2)); add(out, mono(crack())[:, None] * .8 * [1, .8], 0); t = T(2.6)
    for ch in (0, 1): out[int(.3 * SR):int(.3 * SR) + len(t), ch] += band(N(2.6, 560 + ch), 500, 6500) * np.sin(np.pi * t / 2.6) ** 1.4 * .5
    for j in range(5): add(out, mono(wings())[:, None] * (.6 - .08 * j) * [1 - j * .15, .4 + j * .15], .5 + j * .22)
    for at, k in ((1.6, 31), (2.1, 44), (2.6, 52)): add(out, room(chirp(k) * .18, 1.4, .6)[:int(1.7 * SR)], at)
    return out
def storm():
    s = 16; out = np.zeros((int(s * SR), 2)); r = np.random.default_rng(61)
    for ch in (0, 1): n = N(s, 170 + ch); out[:, ch] = band(n, 1400, 7600) * (.30 + .14 * slow(s, .8, ch)) + band(n, 120, 620) * (.25 + .75 * slow(s, .45, 3 + ch) ** 2) + band(n, 560, 640, 1) * 1.1 * slow(s, .5, 8 + ch) ** 3
    return loop(out, 2)


def gallop():
    """Riding: only hooves on wet earth, never quite even, and what they throw up."""
    s = 14; out = np.zeros((int((s + 1) * SR), 2)); r = np.random.default_rng(73); n = 32; b = s / n
    for i in range(n):
        for k, d in enumerate((0, .085, .17, .235)): v = (.75, .5, .62, .42)[k] * r.uniform(.8, 1.1); x = sweep(150, 52, .11) * env(int(.11 * SR), .001, .030) * .9 + band(N(.11, i * 4 + k), 260, 1500) * env(int(.11 * SR), .001, .022) * .55 + band(N(.11, 700 + i * 4 + k), 2000, 7000) * env(int(.11 * SR), .006, .030) * .12; add(out, (x * v)[:, None] * ([1, .8] if k % 2 else [.8, 1]), i * b + d + r.normal(0, .006))
        if i % 2: add(out, (band(N(.34, 800 + i), 260, 1700) * np.sin(np.pi * T(.34) / .34) ** 2 * .16)[:, None] * [1, 1], i * b + .2)                                    # the deer's breath
    return ring(out, s)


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
def drop(f): s = .16; t = T(s); return np.sin(2 * np.pi * np.cumsum(f * (1 + .9 * (t / s) ** 1.6)) / SR) * np.minimum(1, t / .002) * np.exp(-t * 30)
def flower(): out = np.zeros(int(.9 * SR)); add(out, band(N(.22, 501), 1400, 6500) * np.sin(np.pi * T(.22) / .22) ** 2 * .30, 0); add(out, drop(620) * .28, .10); add(out, band(N(.12, 502), 900, 3500) * np.sin(np.pi * T(.12) / .12) ** 2 * .18, .20); return room(out, .7, .2)


def pick(): out = np.zeros(int(.7 * SR)); add(out, band(N(.07, 505), 1600, 7000) * env(int(.07 * SR), .002, .016) * .55, 0); add(out, drop(840) * .34, .035); add(out, band(N(.18, 506), 2200, 7000) * np.sin(np.pi * T(.18) / .18) ** 2 * .10, .06); return room(out, .6, .2)
def reach(k):
    """Her arm goes out: the sleeve, and one small warm note of wood. Three of them, A C D, high enough for the small speaker of a phone."""
    out = np.zeros(int(1.3 * SR)); add(out, band(N(.30, 520 + k), 700, 3600) * np.sin(np.pi * T(.30) / .30) ** 2 * .30, 0); t = T(1.1); f = NOTE((12, 15, 17)[k])
    add(out, (np.sin(2 * np.pi * f * t) * np.exp(-t * 5.5) + .28 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 22) + .10 * band(N(1.1, 524 + k), 600, 2600) * np.exp(-t * 90)) * np.minimum(1, t / .003) * .55, .07); return room(out, 1.1, .3)
def touched():
    """Her hand is on something that knows her: it answers from inside, low, and opens."""
    s = 2.6; t = T(s); e = np.minimum(1, t / .16) * np.exp(-t * 1.5); x = sum(a * np.sin(2 * np.pi * NOTE(n) * t + i) for i, (n, a) in enumerate(((-7, .9), (0, .6), (5, .5), (12, .22)))) * e * .4
    [add(x, mono(bell(NOTE(n), 1.6)) * v, a) for n, a, v in ((17, .10, .10), (24, .24, .07))]; return room(x, 2.0, .45)
def tap():
    """A brush knocked against the rim of a small clay bowl."""
    s = .5; t = T(s); return room(sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in ((1180, .7, 34), (1890, .42, 46), (2960, .22, 70), (420, .35, 60))) + band(N(s, 540), 1800, 6500) * env(len(t), .001, .006) * .5, .4, .12)
def pat(): n = N(.3, 530); return room(band(n, 110, 420) * env(len(n), .004, .05) * 1.5 + band(n, 1200, 4800) * env(len(n), .01, .05) * .22, .5, .2)     # nothing here but moss
def feather():
    """A bird goes up close by, and calls once from above."""
    out = np.zeros(int(2.6 * SR)); add(out, mono(wings()) * .8, 0); add(out, whistle((2300, 3050, 2700), .22) * .34, .85); add(out, whistle((2500, 3300, 2900, 3100), .30) * .30, 1.18); return room(out, 1.6, .45)


def lamp():
    """A small flame takes: a breath, the catch, and its first dry snaps."""
    s = 2.4; t = T(s); r = np.random.default_rng(74); x = band(N(s, 503), 120, 700) * (np.exp(-((t - .28) / .16) ** 2) * 1.3 + .22 * np.minimum(1, t / .5) * np.exp(-t * 1.1)) + band(N(s, 504), 1200, 5000) * np.exp(-((t - .25) / .12) ** 2) * .30
    for j in range(15): add(x, band(N(.02, 510 + j), 1000, 7500) * np.exp(-T(.02) * r.uniform(180, 420)) * r.uniform(.3, 1.1), r.uniform(.25, 2.1))
    return room(x, .9, .2)


def wake():
    """Something old stirs: the ground takes a breath, wood turns in its sleep, leaves answer all the way up, and then a few birds."""
    s = 4.6; t = T(s); out = np.zeros((int(6 * SR), 2)); e = np.sin(np.pi * np.clip(t / 2.6, 0, 1)) ** 1.5; l = np.sin(np.pi * np.clip((t - .7) / 3.6, 0, 1)) ** 1.8
    for ch in (0, 1): out[:len(t), ch] += band(N(s, 520 + ch), 32, 130) * e * 2.0 + band(N(s, 524 + ch), 1100, 6500) * l * .42 + band(N(s, 528 + ch), 240, 800) * l * .22
    add(out, mono(creak())[:, None] * .7 * [1, .6], .3); add(out, mono(creak())[:, None] * .45 * [.5, 1], 1.1)
    for at, k in ((2.3, 31), (2.9, 52), (3.5, 38)): add(out, room(chirp(k) * .20, 1.5, .7), at)
    return out


def stone_wakes():
    """An old painted stone answers a hand: one low tone in the rock, a second one opening a fifth above it, and air drawn in. No bell, no chord."""
    s = 4.2; t = T(s); out = np.zeros(int((s + .4) * SR)); e = np.minimum(1, t / .5) * np.exp(-np.maximum(0, t - .6) / 1.1); f = np.minimum(1, np.maximum(0, t - .9) / .9) * np.exp(-np.maximum(0, t - 1.9) / .8)
    tone = lambda h, w: sum(np.sin(2 * np.pi * h * m * t + .8 * m) * w / m ** 1.5 for m in (1, 2, 3, 4)) * (1 + .05 * np.sin(2 * np.pi * 4.3 * t))
    out[:len(t)] = tone(98, .8) * e + tone(147, .55) * f + band(N(s, 610), 260, 1500) * .16 * np.sin(np.pi * np.clip(t / 2.4, 0, 1)) ** 2; return room(out, 2.2, .5)


def tree_remembers():
    """The one held tone of the chapter: it comes with the colour in the bare tree and goes with it. Its shape follows _the_mahua in chapter1.gd."""
    s = 8.4; t = T(s); e = np.sin(np.pi / 2 * np.clip(t / 3.6, 0, 1)) ** 2 * (1 - np.clip((t - 4.4) / 3.8, 0, 1)) ** 1.6; out = np.zeros((int(9 * SR), 2)); r = np.random.default_rng(77)
    for f, w, p in ((73.4, .9, .5), (110, .7, .4), (146.8, .6, .6), (220, .30, .3), (293.7, .16, .7)):
        for d in (-.35, .3): out[:len(t)] += (np.sin(2 * np.pi * (f + d) * t + r.uniform(0, 6)) * (.8 + .2 * slow(s, .7, int(f))) * w * e)[:, None] * [1.2 - p, .2 + p]
    for ch in (0, 1): out[:len(t), ch] += band(N(s, 620 + ch), 900, 5200) * e ** 2 * .22 * (.4 + slow(s, 1.1, 8 + ch))
    return room(out, 2.0, .4)


def grow():
    s = 3; out = np.zeros(int((s + .6) * SR)); r = np.random.default_rng(5)
    for j in range(46): q = r.uniform(.02, .07); f = r.uniform(130, 520); add(out, sweep(f, f * r.uniform(.7, 1.5), q) * env(int(q * SR), .002, q / 3) * r.uniform(.1, .5) + band(N(q, j), 400, 2400) * .22, s * r.random() ** .8)
    return room(band(out, 90, None) + np.r_[band(N(s, 6), 60, 240) * np.sin(np.pi * T(s) / s) * .9, np.zeros(len(out) - int(s * SR))], .9, .3)
def crack(): out = np.zeros(int(1.4 * SR)); r = np.random.default_rng(6); [add(out, band(N(.05, j), 500, 4200) * env(int(.05 * SR), .001, .012) * r.uniform(.4, 1.2), .5 * r.random() ** 2) for j in range(16)]; add(out, sweep(120, 45, .5) * env(int(.5 * SR), .004, .14) * .9, .1); return room(out, .9, .3)
def fall(): out = np.zeros(int(3 * SR)); add(out, grow()[:int(1.1 * SR), 0] * .8, 0); add(out, band(N(1.6, 2), 40, 260) * env(int(1.6 * SR), .005, .30) * 3, 1.0); add(out, band(N(1.2, 3), 1200, 6000) * env(int(1.2 * SR), .03, .28) * .5, 1.0); return room(out, 1, .3)
def roar(): s = 3.4; t = T(s); n = N(s, 12); return room(np.tanh((band(n, 30, 140) * 4 + band(n, 240, 800) * .7) * np.sin(np.pi * (t / s) ** .55) ** 2 * 1.3) + sweep(70, 34, s) * np.sin(np.pi * t / s) * .5, 1.6, .4)
def held(): out = np.zeros((int(5 * SR), 2)); add(out, roar()[::-1][:int(2.2 * SR)] * .5 * np.linspace(1, 0, int(2.2 * SR))[:, None], 0); add(out, wake()[int(.6 * SR):int(4.4 * SR)] * .9, .5); return out


def caught(): s = 1.2; t = T(s); return band(N(s, 15), 60, 900) * np.minimum(1, t / .25) * np.exp(-np.maximum(0, t - .25) * 4) * 1.6 + sweep(300, 60, s) * np.exp(-t * 3) * .35
def wings(): out = np.zeros(int(.8 * SR)); [add(out, band(N(.06, j), 700, 3600) * np.sin(np.pi * np.linspace(0, 1, int(.06 * SR))) * (.5 - j * .05), j * .085) for j in range(8)]; add(out, chirp(77) * .16, .1); return out
def hooves(): out = np.zeros(int(1.7 * SR)); [add(out, (sweep(170, 70, .08) * env(int(.08 * SR), .002, .02) + band(N(.08, j), 300, 1500) * .2) * (.8 - i * .14), i * .36 + j * .07) for i in range(5) for j in range(3)]; return room(out, .7, .3)
def rustle(k): n = N(.24, 200 + k); return band(n, 1100, 5200) * np.sin(np.pi * np.linspace(0, 1, len(n)) ** .7) ** 2 * .32


# ------------------------------------------------------------------ mist: what the forest sounds like when nothing happens

def cave(x, s=6.0, wet=1.0, k=1, dark_=2600):
    """A very long, dark echo: a valley full of fog."""
    n = int(s * SR); out = []
    for ch in (0, 1): ir = np.random.default_rng(900 + k * 10 + ch).normal(0, 1, n) * np.exp(-np.arange(n) / SR * 5.2 / s) * np.clip(np.arange(n) / SR / .09, 0, 1); ir = band(ir, 140, dark_); ir /= np.sqrt((ir ** 2).sum()); w = fftconvolve(x, ir); out.append(w * wet + np.r_[x, np.zeros(n - 1)][:len(w)])
    return np.stack(out, 1)


def mist():
    """Air moving through a great many trees, so slowly that it almost becomes a chord. Breath, not strings: narrow bands of wind on low D, A and D, swelling one after another."""
    s = 48; out = np.zeros((int((s + 5) * SR), 2))
    for ch in (0, 1):
        for i, (f, g) in enumerate(((73.4, 1.5), (110, 1.0), (146.8, .85), (220, .42), (261.6, .22), (349.2, .13))):
            n = N(s + 5, 700 + i * 2 + ch); out[:, ch] += band(n, f * .988, f * 1.012, 1) * g * 5.5 * (.12 + .88 * slow(s + 5, .13, 720 + i) ** 2)
        out[:, ch] += band(N(s + 5, 740 + ch), 180, 700) * .20 * slow(s + 5, .16, 742 + ch) ** 1.5 + band(N(s + 5, 744 + ch), 2200, 6000) * .035 * slow(s + 5, .2, 746 + ch) ** 2
    return loop(out, 5)


TINGS = (17, 20, 22, 24, 27, 29, 32, 34)                # D F G A C D F G, high up: the notes of "By the Fire"
def ting(k):
    """A drop of water on something thin and hard, a long way inside the fog."""
    f = NOTE(TINGS[k]); s = 2.4; t = T(s); r = np.random.default_rng(750 + k)
    x = sum(a * np.sin(2 * np.pi * f * q * t + r.uniform(0, 6)) * np.exp(-t * d) for q, a, d in ((1, 1, 2.6), (2.756, .20, 7), (5.40, .06, 15), (1.003, .5, 2.2))) * np.minimum(1, t / .004)
    x += .10 * band(N(s, 760 + k), 2500, 7000) * np.exp(-t * 70); return cave(x * .5, 6.5, .85, k)


def far(k):
    """Something, somewhere: a hollow trunk knocked by the wind, old wood turning, one bird asking, a branch letting go."""
    if k == 0: x = np.zeros(int(2.2 * SR)); [add(x, pluck(118 * q, .7, .5) * v, a) for a, q, v in ((0, 1, 1), (.34, 1.06, .6), (1.3, .94, .4))]
    elif k == 1: x = np.zeros(int(2.4 * SR)); [add(x, mono(creak()) * v, a) for a, v in ((0, .8), (.8, .5), (1.5, .3))]; x = band(x, 90, 900) * 1.6
    elif k == 2: x = np.zeros(int(2.6 * SR)); add(x, whistle((880, 1046, 988), .7, .001) * .7, 0); add(x, whistle((988, 880, 784), .9, .001) * .5, 1.1)
    elif k == 3: x = np.zeros(int(2 * SR)); add(x, mono(crack()) * .6, 0); add(x, band(N(.9, 780), 60, 260) * np.exp(-T(.9) * 7) * 1.5, .7)
    else: x = np.zeros(int(3 * SR)); [add(x, whistle((f, f * 1.02, f * .98), .42, .002) * v, a) for a, f, v in ((0, 523, .6), (.75, 523, .5), (1.5, 466, .45))]
    return cave(x, 7.0, 2.2, 20 + k, 1500)


LOOPS = dict(mist=mist, forest=forest, lonely=lonely, deep=deep, fade=fade, breath=breath, river=river, rapids=rapids, falls=falls, under=under, storm=storm, gallop=gallop, cloth=cloth, rolling=rolling, morning=morning, insects=insects, leaves=leaves, dark=dark)          # chase() and battle() are the old loops: songs.py makes the ones in the game
ONCE = {**{f"ting_{k}": (ting, k) for k in range(8)}, **{f"far_{k}": (far, k) for k in range(5)}, **{f"step_{k}": (step, k) for k in range(5)}, **{f"rustle_{k}": (rustle, k) for k in range(3)}, **{f"reach_{k}": (reach, k) for k in range(3)}, "touched": (touched,), "pat": (pat,), "tap": (tap,), **{f.__name__: (f,) for f in (land, hop, openair, boing, flower, feather, lamp, wake, stone_wakes, tree_remembers, grow, crack, fall, roar, held, caught, wings, hooves, splash, surface, stroke, bubble, flood, opening, prologue, swing, hit, knock, hurt, creak, rush, bloom, free, thunder, twang, memory, sing, pick)}}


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
