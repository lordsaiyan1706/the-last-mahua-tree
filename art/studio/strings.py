"""
Instruments built from physics rather than samples: a nylon guitar with paired strings, a bamboo flute, a mandar and a timki.
Pitches are half steps from A3 (220 Hz).
"""
import numpy as np
from functools import lru_cache
from scipy.signal import fftconvolve
from sound import SR, T, N, NOTE, band, add


@lru_cache(None)
def body():
    """The wooden box: air and top resonances, ringing briefly."""
    t = T(.35); g = np.random.default_rng(5); ir = np.zeros(len(t)); ir[0] = 1.0
    for f, a, d in ((101, .75, 16), (196, .95, 20), (233, .60, 24), (388, .60, 34), (522, .50, 42), (735, .45, 55), (1010, .45, 70), (1480, .40, 95), (2300, .45, 130), (3100, .35, 170)): ir += a * 2 * d / SR * np.sin(2 * np.pi * f * t + g.uniform(0, 6)) * np.exp(-t * d)       # a: how much louder at that pitch
    return ir


def string(f0, s, vel, seed, pos=.19, slide=0.0):
    """One string. Partials die the faster the higher they are; the string also swings sideways, which gives the slow second decay."""
    g = np.random.default_rng(seed); t = T(s); out = np.zeros(len(t)); dark = .050 + .15 * (1 - vel)
    bend = 2 ** ((slide * np.exp(-t / .045) + 5 * vel * np.exp(-t * 9)) / (12 if slide else 1200) * (1 if slide else 1)) if slide else 2 ** (4.5 * vel * np.exp(-t * 9) / 1200)
    ph = 2 * np.pi * np.cumsum(f0 * bend) / SR
    for k in range(1, int(min(46, 7600 / f0)) + 1):
        a = abs(np.sin(np.pi * k * pos)) / k ** .92 * np.exp(-k * dark) * g.uniform(.88, 1.12); fk = k * f0; r = .78 * (f0 / 110) ** .42 + .0021 * fk + 2.2e-7 * fk ** 2; q = k * np.sqrt(1 + 3.2e-5 * k * k)
        if a < 4e-4: continue
        out += a * (np.sin(q * ph + g.uniform(-.25, .25)) * np.exp(-t * r) + .30 * np.sin(q * ph * (1 + .00045) + g.uniform(0, 6)) * np.exp(-t * r * .42))
    out *= np.minimum(1, t / (.0016 + .003 * (1 - vel)))
    tick = N(.03, seed + 900) * np.exp(-T(.03) * 260); out[:len(tick)] += band(tick, 500, 3400) * .10 * vel
    return out


@lru_cache(None)
def _guitar(n, v, kind, slide, s):
    vel = v / 10; f = NOTE(n); a = string(f * 2 ** (-1.3 / 1200), s, vel, kind * 31 + int(n + 60), slide=slide); b = string(f * 2 ** (1.7 / 1200), s, vel * .9, kind * 57 + int(n + 90), .16, slide)
    lag = int((.007 + .004 * kind) * SR); a[lag:] += .62 * b[:-lag]                          # paired strings, never struck quite together
    x = fftconvolve(a, body())[:len(a)]; e = np.ones(len(x)); q = int(.09 * SR); e[-q:] = np.cos(np.linspace(0, np.pi / 2, q)); return x * e * .34


def guitar(n, vel=.6, s=4.5, slide=0.0, k=0): return _guitar(n, int(round(vel * 10)), k % 3, slide, s) * vel ** .7


def pluck2(n, vel, dur, slide=0.0, k=0, octave=False):
    """A note that is stopped when the finger moves on, as on a real neck; octave: the pair whose second string is tuned an octave up."""
    x = guitar(n, vel, 5.0, slide, k).copy()
    if octave: o = guitar(n + 12, vel * .55, 5.0, 0.0, k + 1); lag = int(.009 * SR); x[lag:] += .5 * o[:-lag]
    m = int(dur * SR)
    if m < len(x): f = int(.11 * SR); e = np.ones(len(x)); e[m:m + f] = np.cos(np.linspace(0, np.pi / 2, len(e[m:m + f]))) ** 2; e[m + f:] = 0; x = x[:m + f] * e[:m + f]
    return x


def voices(notes, high=True, singers=5, seed=0, vel=1.0):
    """People humming together, opening now and then into "oh". No words. notes: (pitch, start, length); they slide from one to the next, slowest going down.
    Nobody is quite together or quite the same height: that is what makes it people."""
    end = max(a + s for _, a, s in notes) + .8; t = T(end); g = np.random.default_rng(seed); out = np.zeros((len(t), 2)); step = 32; tc = t[::step]
    for v in range(singers):
        late = g.normal(0, .035); off = g.normal(0, .055); p = np.zeros(len(tc)); e = np.zeros(len(tc)); o = np.zeros(len(tc))
        for j, (n, a, s) in enumerate(notes):
            q = tc - (a + late); on = q >= 0; before = notes[j - 1][0] if j else n - 1.2; T_ = .13 if before > n else .075; p = np.where(on, n + (before - n) * np.exp(-np.clip(q, 0, None) / T_), p if j else before)
            body_ = np.clip(q / .10, 0, 1) * np.clip((a + s + late - tc) / (.30 if j == len(notes) - 1 else .10), 0, 1); e = np.maximum(e, body_ * (.8 + .2 * np.sin(np.pi * np.clip(q / s, 0, 1)))); o = np.maximum(o, body_ * np.clip(q / .35, 0, 1) * min(1, s / 1.0))
        drift = np.interp(tc, np.linspace(0, end, 9), g.normal(0, .07, 9)); vib = .13 * np.sin(2 * np.pi * (4.9 + g.uniform(-.5, .5)) * tc + g.uniform(0, 6)) * np.clip(o, 0, 1); f0 = NOTE(p + off + drift + vib)
        f0 = np.interp(t, tc, f0); e = np.interp(t, tc, np.convolve(e, np.hanning(41) / np.hanning(41).sum(), "same")); o = np.interp(t, tc, o) * .75; ph = 2 * np.pi * np.cumsum(f0) / SR; x = np.zeros(len(t)); size = (1.0 if high else .86) * g.uniform(.96, 1.05); f = f0[::step]
        F = lambda h, c, w: 1 / (1 + ((h - c * size) / w) ** 2)
        for k in range(1, 15 if high else 24):
            h = k * f; hum = F(h, 260, 110) + .05 * F(h, 1050, 220) + .02 * F(h, 2300, 300); oh = F(h, 440, 95) + .42 * F(h, 800, 120) + .07 * F(h, 2650, 260) + .03 * F(h, 3400, 300); q = o[::step]; a = ((1 - q) * hum * .8 + q * oh) / k ** .55
            x += np.interp(t, tc, a) * np.sin(k * ph + g.uniform(0, 6))
        x = (x + band(N(end, seed * 9 + v)[:len(t)], 900, 4200) * .018 * o) * e; pan = g.uniform(-.35, .35); out += np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)], 1)
    return out / singers ** .75 * vel * .16


def jingle(vel=.2, seed=0): t = T(.5); g = np.random.default_rng(seed); return sum(np.sin(2 * np.pi * f * t + g.uniform(0, 6)) * np.exp(-(t - d) * 22) * (t > d) for f, d in ((5200, 0), (6100, .012), (7350, .021), (4600, .034), (6800, .05))) * vel * .05


def fire(s, seed=3):
    """A small fire close by: a low breath and dry snaps."""
    g = np.random.default_rng(seed); out = np.zeros((int(s * SR), 2)); n = N(s, seed); out += (band(n, 90, 420) * .05 + band(n, 1500, 5000) * .006)[:len(out), None]
    for _ in range(int(s * 3.2)): q = g.uniform(.004, .022); c = band(N(q + .01, g.integers(9999)), 900, 7500) * np.exp(-T(q + .01) * g.uniform(160, 420)) * g.exponential(.10); place(out, c, g.uniform(0, s - .1), g.uniform(-.5, .5))
    return out


def squeak(seed): t = T(.16); f = 2100 + 900 * np.random.default_rng(seed).random(); return band(N(.16, seed), f * .8, f * 1.5) * np.sin(np.pi * t / .16) ** 2 * .012


def flute(notes, vel=1.0, seed=0):
    """A breath of notes on a bamboo flute: (pitch, start, length). They run into one another; the breath is heard. Each long tone wakes slowly into vibrato."""
    end = max(a + s for _, a, s in notes) + .4; t = T(end); g = np.random.default_rng(seed); p = np.zeros(len(t)); e = np.zeros(len(t))
    for j, (n, a, s) in enumerate(notes):
        i0, i1 = int(a * SR), int((a + s) * SR); q = T((i1 - i0) / SR)
        q = q[:i1 - i0]; m = min(len(q), i1 - i0); scoop = -.55 if j == 0 else (notes[j - 1][0] - n) * 1.0
        p[i0:i0 + m] = n + scoop * np.exp(-q[:m] / (.055 if j else .08)) + .16 * np.sin(2 * np.pi * (4.7 * q[:m] + .25 * np.sin(q[:m] * 1.1))) * np.clip((q[:m] - .45) / .9, 0, 1)
        if s > .5: e[i0:i0 + m] = np.maximum(e[i0:i0 + m], (.72 + .28 * np.sin(np.pi * np.clip(q[:m] / s, 0, 1)) ** .7))
        else: e[i0:i0 + m] = .74
    last = int((notes[-1][1] + notes[-1][2]) * SR); p[last:] = notes[-1][0]; first = int(notes[0][1] * SR); p[:first] = notes[0][0]
    k = np.hanning(int(.085 * SR)); e = np.maximum(0, np.convolve(e[::16], k[::16] / k[::16].sum(), 'same')); e = np.interp(np.arange(len(t)), np.arange(len(e)) * 16, e) ** 1.25
    ph = 2 * np.pi * np.cumsum(NOTE(p)) / SR; air = N(end, seed + 7)[:len(t)]
    x = np.sin(ph) + .23 * e * np.sin(2 * ph + .4) + .11 * e ** 2 * np.sin(3 * ph + 1) + .03 * np.sin(4 * ph)
    return (x * e + band(air, 900, 5200) * (.085 + .05 * e) * e ** .6 + band(air, 400, 1500) * .06 * e) * vel * .20


def mandar(low, vel=.6, seed=0):
    """A long clay drum: the wide head speaks deep and bends downward, the small head rings high and dry."""
    s = 1.1 if low else .42; t = T(s); g = np.random.default_rng(seed)
    if low: x = np.sin(2 * np.pi * np.cumsum(78 + 34 * np.exp(-t * 26)) / SR) * np.exp(-t * 5.4) + .28 * np.sin(2 * np.pi * np.cumsum(164 + 30 * np.exp(-t * 30)) / SR) * np.exp(-t * 11)
    else: x = sum(a * np.sin(2 * np.pi * 296 * r * t + g.uniform(0, 6)) * np.exp(-t * d) for r, a, d in ((1, .6, 15), (2.01, .4, 20), (3.02, .22, 28), (4.1, .1, 40)))
    return (x + band(N(s, seed + 40), 250, 2600) * np.exp(-t * 85) * .30) * np.minimum(1, t / .0015) * vel * .5


def timki(vel=.5, seed=0): t = T(.22); return (sum(a * np.sin(2 * np.pi * 505 * r * t) * np.exp(-t * d) for r, a, d in ((1, .6, 32), (1.59, .4, 42), (2.3, .25, 60))) + band(N(.22, seed + 70), 1500, 6000) * np.exp(-t * 130) * .4) * vel * .28


def place(buf, x, at, pan=0.0):
    """Into a stereo buffer. pan -1 left .. 1 right."""
    add(buf, np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)], 1) * 1.2, max(0, at))
