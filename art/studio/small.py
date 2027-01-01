"""Small lives that move through the levels (game/src/life.gd): a kingfisher in flight, a dragonfly, a night moth. In the colours and dots of the other painted animals.
    python3 art/studio/small.py      -> game/assets/environment/life"""
import json, math, os
import numpy as np
from painterly import *
import kit
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../game/assets/environment/life")); RG = np.random.default_rng


def body(a, P, c, seed=1, vol=9, dots=None):
    kit.shape(a, P, c, dots, volume=vol, light=.5, ink=2.4, seed=seed)


def row(P, gap, r, c): return lambda l, f: kit.dots_on(l, spline(P, False), gap, r, c, RG(1))


def kingfisher():
    """4 frames of 200: wings up, level, down, and folded for the dive. It flies to the right."""
    s = Art(800, 200); blue, deep, breast = (38, 128, 168), (24, 74, 118), (206, 104, 48)
    for i, lift in enumerate((-62, -8, 48, None)):
        a = Art(200, 200)
        if lift is None:
            body(a, spline([(60, 92), (104, 80), (142, 92), (104, 112)]), blue, 1, 10); body(a, spline([(52, 88), (96, 74), (120, 84), (92, 96)]), deep, 2, 8, row([(60, 87), (110, 83)], 8, 1.8, kit.CREAM)); body(a, spline([(88, 104), (122, 98), (136, 102), (112, 112)]), breast, 3, 6); a.fill(spline([(56, 90), (28, 82), (30, 98)]), deep)
        else:
            far = spline([(96, 92), (112, 92 + lift * .9), (90, 92 + lift * 1.15), (74, 96)]); a.fill(far, tuple(int(q * .7) for q in deep)); body(a, spline([(52, 96), (92, 78), (140, 86), (134, 108), (92, 116)]), blue, 1, 10); body(a, spline([(76, 108), (112, 102), (134, 106), (100, 117)]), breast, 3, 6); a.fill(spline([(58, 96), (26, 90), (30, 104)]), deep)
            body(a, spline([(88, 94), (108, 94 + lift * .55), (92, 94 + lift * 1.25), (66, 94 + lift * 1.05), (66, 98)]), deep, 2, 8, row([(84, 94 + lift * .3), (80, 94 + lift * 1.0)], 8, 1.9, kit.CREAM))
        x, y = (150, 90); body(a, spline([(x - 18, y), (x - 6, y - 15), (x + 10, y - 9), (x + 11, y + 6), (x - 6, y + 11)]), blue, 4, 8); a.fill(np.array([(x + 8, y - 6), (x + 44, y - 1), (x + 8, y + 5)]), (40, 34, 34)); a.dot(x + 1, y - 3, 3.0, kit.INK); a.dot(x + 2, y - 4, 1.1, kit.CREAM); a.dot(x - 9, y + 5, 3.2, kit.CREAM)
        s.over(a, i * 200, 0)
    return s, dict(frames=4)


def dragonfly():
    """2 frames of 110: wings up and down, half seen."""
    s = Art(220, 90)
    for i in (0, 1):
        a = Art(110, 90); k = -1 if i == 0 else .55
        for x, w in ((66, 40), (56, 34)):
            P = spline([(x, 46), (x - 10, 46 + k * w * .5), (x - 20, 46 + k * w), (x - 27, 46 + k * w * .9), (x - 12, 46 + k * w * .3)]); a.fill(P, (214, 236, 232), .55); a.line(P, (90, 130, 132), 1.4, .7, closed=True)
        a.brush(np.array([(14, 50), (44, 47), (72, 45)]), [3, 4.5, 7], (188, 58, 40)); [a.dot(x, 48.5 - (x - 14) * .06, 1.5, (246, 220, 160)) for x in range(18, 66, 7)]; a.dot(76, 44, 6, (188, 58, 40)); a.dot(79, 41, 3, (40, 30, 34)); s.over(a, i * 110, 0)
    return s, dict(frames=2)


def night_moth():
    """3 frames of 70: open, half, closed. Pale, so that light gives it its colour."""
    s = Art(210, 70)
    for i, w in enumerate((1.0, .62, .22)):
        a = Art(70, 70)
        for q in (-1, 1):
            f = lambda x, y: (35 + q * x * w, y); a.fill(spline([f(0, 30), f(16, 10), f(29, 16), f(24, 36), f(8, 40)]), (226, 214, 192)); a.fill(spline([f(1, 38), f(17, 38), f(20, 54), f(7, 57)]), (196, 176, 150)); a.dot(*f(18, 24), 3.0 * max(.5, w), (128, 92, 72)); a.dot(*f(18, 24), 1.3, (250, 240, 214)); [a.dot(*f(24 - k * 5, 33 + k), 1.1, (128, 92, 72)) for k in range(3)]
        a.brush(np.array([(35, 22), (35, 40), (35, 52)]), [4, 6, 3], (108, 82, 66)); s.over(a, i * 70, 0)
    return s, dict(frames=3)


def ground_flower():
    """6 frames of 100 by 130: a flower that comes straight out of the forest floor, as the bhui champa of these woods does in the hot weather: from a shut bud to open. Pale, with violet in its lip."""
    s = Art(600, 130); white, violet, throat, green = (232, 218, 226), (150, 84, 156), (222, 178, 92), (112, 132, 52)
    for i, o in enumerate((0.0, .14, .36, .62, .84, 1.0)):
        a = Art(100, 130); x, y = 50, 70 - 10 * o
        for k, (q, h) in enumerate(((-17, 34), (15, 28), (-5, 22))): a.brush(np.array([(50 + q * .3, 128), (50 + q * .8, 128 - h * .6), (50 + q * 1.35, 128 - h)]), [3.5, 5.5, 1.2], tuple(int(c * (.72 + .14 * k)) for c in green))
        a.brush(np.array([(50, 128), (49, 102), (x, y + 8)]), [3.6, 3.2, 3.4], (134, 96, 104))
        n = 7
        for k in (0, 6, 1, 5, 2, 4, 3):                                       # the outer ones first
            u = (k - 3) / 3; ang = u * (.16 + 1.28 * o); L = 31 + 9 * o - 5 * abs(u); w = 4.2 + 3.4 * o
            d = np.array([math.sin(ang), -math.cos(ang)]); p = np.array([-d[1], d[0]]); b = np.array([x, y + 8.0]); droop = np.array([0, 9 * o * u * u])
            lip = k in (2, 3, 4); c = white if not lip else tuple(int(white[j] * (1 - .62) + violet[j] * .62) for j in range(3))
            P = spline([tuple(b), tuple(b + d * L * .45 + p * w), tuple(b + d * L + droop), tuple(b + d * L * .45 - p * w)])
            a.fill(P, tuple(int(v * (.90 - .12 * abs(u))) for v in c)); a.brush(np.array([b + d * 5, b + d * L * .6 + droop * .4, b + d * L * .92 + droop]), [1.0, 2.4, .8], tuple(min(255, int(v * 1.08)) for v in c), .8)
            a.brush(np.array([b + d * 3, b + d * L * .5 - p * w * .5]), [1.6, .6], tuple(int(v * .62) for v in c), .55)
        if o > .3: a.dot(x, y + 2, 2.2 + 1.6 * o, throat); a.dot(x - 1, y + .5, 1.2, (250, 226, 150))
        s.over(a, i * 100, 0)
    return s, dict(frames=6)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); book = {}
    for f in (kingfisher, dragonfly, night_moth, ground_flower): a, info = f(); a.save(f"{OUT}/{f.__name__}.webp", quality=92); book[f.__name__] = {**info, "size": [a.w, a.h]}
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(book)
