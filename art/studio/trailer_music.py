"""The trailer's music, 43.2 seconds: 100 beats a minute, a bar is 2.4 s. Nearly nothing, then the forest wakes at bar 2. Written for this game; no traditional music is used or imitated."""
import sys
import numpy as np
from sound import *

BAR = 2.4; BEAT = .6; LEN = 43.2
out = np.zeros(int((LEN + 5) * SR)); g = np.random.default_rng(4)
def pad(ch, at, s, k):
    t = T(s); e = np.minimum(1, t / (s * .25)) * np.minimum(1, (s - t) / (s * .3))
    for n in ch:
        for d in (-7, 0, 6): add(out, k * e * (np.sin(2 * np.pi * NOTE(n) * 2 ** (d / 1200) * t + .25 * np.sin(2 * np.pi * 4.7 * t)) + .30 * np.sin(4 * np.pi * NOTE(n) * t) * e + .12 * np.sin(6 * np.pi * NOTE(n) * t) * e), at)
def kal(n, at, k): t = T(1.7); f = NOTE(n); add(out, k * np.minimum(1, t / .003) * (np.sin(2 * np.pi * f * t + .7 * np.sin(2 * np.pi * f * 3.01 * t) * np.exp(-t * 16)) * np.exp(-t * 3.2) + .2 * np.sin(4 * np.pi * f * t) * np.exp(-t * 5)), at)
def drum(at, k, f=92): t = T(.7); add(out, k * (np.sin(2 * np.pi * np.cumsum(f * .62 + f * .9 * np.exp(-t * 30)) / SR) * np.exp(-t * 7) + band(N(.7, int(at * 10) % 99), 400, 2400) * np.exp(-t * 55) * .3), at)
def tick(at, k): t = T(.12); add(out, k * band(N(.12, int(at * 100) % 97), 3500, 9000) * np.exp(-t * 45), at)
def flute(n, at, s, k): t = T(s); v = np.sin(2 * np.pi * 5 * t) * np.minimum(1, t / .5); add(out, k * np.minimum(1, t / .09) * np.minimum(1, (s - t) / .25) * (np.sin(2 * np.pi * NOTE(n) * t + .9 * v) + .17 * np.sin(4 * np.pi * NOTE(n) * t + 1.8 * v)), at)
CH = [(-24, -12, 0, 4, 7), (-27, -15, -3, 0, 4), (-19, -7, 0, 5, 9), (-17, -5, 2, 7, 11)]
# bars 0-1: a held breath
pad((-24, -12, -5), 0, 5.4, .035); [kal(n, a, .05) for n, a in ((12, .9), (7, 2.1), (4, 3.3))]
# bar 2 (4.8 s): the first flower
pad((-24, -12, -5, 0, 4, 7, 14), 4.75, 5.4, .040); drum(4.8, .5, 70); [add(out, bell(NOTE(n), 2.6) * .10, 4.8 + i * .075) for i, n in enumerate((0, 4, 7, 12, 14, 16, 19, 24, 28))]
for b in range(3, 15):
    c = CH[(b - 3) % 4]; at = b * BAR; full = b >= 7; peak = b >= 11
    pad(c, at - .1, BAR + .7, .020 + .006 * full + .004 * peak)
    pat = (0, 2, 4, 2, 7, 4, 2, 4) if b % 2 else (0, 4, 7, 9, 7, 4, 2, 4)
    for i, n in enumerate(pat): kal([m for m in c[2:]][n % 3] + 12 + (12 if i in (4,) else 0), at + i * .3, .075 if i % 2 == 0 else .05)
    if full:
        [drum(at + q * BEAT, k) for q, k in ((0, .42), (1.5, .24), (2, .34), (3.5, .22))]; [tick(at + i * .3, .10 if i % 2 else .05) for i in range(8)]
    if peak: [drum(at + i * .15 + 3 * BEAT, .10 + .05 * i, 130) for i in range(4)]; [kal(m + 24, at + i * .15, .028) for i, m in enumerate((c[2], c[3], c[4], c[3]) * 4)]
for b, notes in ((7, ((12, 0, 1.1), (14, 1.2, .5), (16, 1.8, 1.7))), (8, ((14, 1.2, .5), (12, 1.8, 1.0))), (9, ((9, .6, .5), (12, 1.2, 1.1))), (10, ((14, 0, 1.0), (11, 1.2, 1.1))), (11, ((16, 0, 1.1), (19, 1.2, 1.1))), (12, ((21, 0, .9), (19, 1.2, 1.1))), (13, ((16, 0, .55), (17, .6, .55), (21, 1.2, 1.1))), (14, ((19, 0, 1.6),))):
    [flute(n, b * BAR + a, s, .058) for n, a, s in notes]
# bar 15 (36 s): the name
pad((-24, -12, -5, 0, 4, 7, 12), 35.95, 7.4, .040); drum(36, .5, 66); [add(out, bell(NOTE(n), 3) * .09, 36 + i * .09) for i, n in enumerate((0, 7, 12, 16, 19, 24))]
[flute(n, 37.4 + a, s, .05) for n, a, s in ((12, 0, .9), (14, 1.0, .5), (16, 1.6, 2.4))]
x = room(out, 2.6, .34); x = x[:int(LEN * SR)]; x = x if x.ndim == 2 else np.stack([x, x], 1)
x *= np.minimum(1, (LEN - np.arange(len(x)) / SR) / 2.5)[:, None]; x = np.tanh(x / np.abs(x).max() * 1.5); x = x / np.abs(x).max() * .84
import wave
w = wave.open(sys.argv[1], "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes()); w.close(); print("music", len(x) / SR)
