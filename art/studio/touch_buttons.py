"""The buttons on the glass (0.60): a dark ground with a brushed ring of gold, and a small painted picture of what her hands will do.
Pictures of doing only: a leap, a staff, a rush, a light, a hand, a stone to hold. They mean nothing else.    python3 art/studio/touch_buttons.py"""
import os, math
import numpy as np, skia
from PIL import Image
from kit import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/ui/touch"); os.makedirs(OUT, exist_ok=True)
N = 288; C = N / 2; GOLD, PALE, DEEP, DARK = (236, 168, 72), (255, 220, 150), (168, 98, 36), (30, 19, 12)


def save(a, n):
    p = a.px.astype(float); al = p[..., 3:4]; q = np.dstack([np.where(al > 0, p[..., :3] * 255 / np.maximum(al, 1), GOLD), al]); Image.fromarray(np.clip(q, 0, 255).astype(np.uint8), "RGBA").save(f"{OUT}/{n}.webp", quality=95, exact=True)


def around(r, a0=0.0, a1=2 * math.pi, n=90, wob=.012, seed=1):
    k = np.random.default_rng(seed); f = k.uniform(0, 6, 4); t = np.linspace(a0, a1, n); R = r * (1 + wob * (np.sin(3 * t + f[0]) + .6 * np.sin(7 * t + f[1]))); return np.c_[C + R * np.cos(t), C + R * np.sin(t)]


def stroke(a, P, w, c=GOLD, lit=True, al=1.0):
    """One pull of a loaded brush: body, a lighter side, a darker one."""
    P = np.asarray(P, float); a.brush(P, w, c, al)
    if lit: N_ = np.array([-.55, -.84]); a.brush(P + N_ * max(w) * .18, [v * .34 for v in w], PALE, .75 * al); a.brush(P - N_ * max(w) * .24, [v * .22 for v in w], DEEP, .60 * al)


def ground():
    a = Art(N, N); P = around(C * .87, seed=3)[:-1]; a.fill(P, DARK, .92)
    r = np.random.default_rng(4); a.c.save(); a.c.clipPath(to_path(P), skia.ClipOp.kIntersect, True)
    for i in range(70): y = r.uniform(20, N - 20); x = r.uniform(10, N * .7); a.brush(np.array([(x, y), (x + r.uniform(30, 110), y + r.uniform(-5, 5))]), [1, r.uniform(2, 7), 1], (62, 40, 24) if i % 2 else (18, 11, 7), .22)
    a.c.restore(); save(a, "ground")


def ring(name, seed, gaps):
    a = Art(N, N); r = np.random.default_rng(seed)
    for g0, g1 in gaps: P = around(C * .87, g0, g1, 70, seed=seed); stroke(a, P, [3, 9, 11, 8, 3], GOLD)
    for t in np.linspace(0, 2 * math.pi, 17)[:-1]: a.dot(C + C * .725 * math.cos(t + .1), C + C * .725 * math.sin(t + .1), 2.7 + r.uniform(-.4, .5), PALE, .75)
    save(a, name)


def leap():
    a = Art(N, N)                                                                          # an arc from the ground, and where it goes
    stroke(a, spline([(92, 192), (104, 138), (138, 100), (182, 94)], False), [5, 13, 14, 9]); stroke(a, spline([(158, 70), (190, 94), (166, 124)], False), [7, 13, 7])
    for x in (76, 104, 132, 160, 188, 212): a.dot(x, 208, 4.2, PALE, .9)
    save(a, "jump")


def staff():
    a = Art(N, N); stroke(a, np.array([(92, 206), (150, 144), (192, 96)]), [8, 11, 10]); a.dot(199, 88, 17, GOLD); a.dot(195, 83, 7, PALE, .9)
    for r_, k in ((98, 1.0), (118, .75)): P = np.c_[92 + r_ * 1.0 * np.cos(np.linspace(-1.28, -.15, 24)) + 14, 196 + r_ * np.sin(np.linspace(-1.28, -.15, 24)) + 22]; a.brush(P, [1, 6 * k, 1], PALE, .55 * k)
    save(a, "strike")


def rush():
    a = Art(N, N)
    for y, x0, x1, w in ((112, 78, 178, 11), (144, 60, 204, 14), (176, 86, 170, 10)): stroke(a, spline([(x0, y + 5), ((x0 + x1) / 2, y - 6), (x1, y)], False), [1.5, w * .7, w, 3])
    stroke(a, spline([(188, 110), (222, 143), (190, 176)], False), [5, 12, 5]); save(a, "dash")


def light():
    a = Art(N, N)                                                                          # a flower that opens
    for i in range(5):
        g = -math.pi / 2 + (i - 2) * .56; u, v = np.array([math.cos(g), math.sin(g)]), np.array([-math.sin(g), math.cos(g)]); o = np.array([C, 194.0]); L = 92 - 7 * abs(i - 2); P = spline([tuple(o), tuple(o + u * L * .45 + v * 15), (*(o + u * L), 1), tuple(o + u * L * .45 - v * 15)]); a.fill(P, GOLD if i % 2 == 0 else (214, 140, 54)); a.brush(np.array([o + u * L * .22, o + u * L * .82]), [2, 6, 1], PALE, .8); a.line(P, DEEP, 2.2, .8, closed=True)
    for i in range(5): g = -math.pi / 2 + (i - 2) * .5; a.dot(C + 116 * math.cos(g), 194 + 116 * math.sin(g), 4, PALE, .95)
    save(a, "bloom")


def hand():
    a = Art(N, N); palm = spline([(112, 158), (120, 206), (146, 218), (176, 206), (184, 160), (166, 146), (128, 148)]); F = [[(121, 162), (108, 116), (104, 92)], [(138, 156), (133, 100), (132, 74)], [(155, 156), (158, 102), (160, 78)], [(172, 162), (184, 120), (189, 100)], [(116, 190), (90, 172), (76, 152)]]
    for q in F: stroke(a, spline(q, False), [15, 16, 12])
    a.fill(palm, GOLD); a.brush(spline([(130, 180), (150, 172), (170, 178)], False), [2, 6, 2], PALE, .7); a.brush(spline([(128, 198), (150, 206), (170, 196)], False), [2, 5, 2], DEEP, .6); save(a, "interact")


def hold():
    a = Art(N, N)                                                                          # a stone, and the two ways it goes
    P = spline([(106, 190), (100, 146), (116, 108), (150, 98), (180, 112), (190, 150), (184, 190), (146, 196)]); a.fill(P, GOLD); a.brush(spline([(116, 128), (134, 110), (160, 110)], False), [2, 9, 2], PALE, .8); a.brush(spline([(122, 182), (152, 186), (178, 176)], False), [2, 8, 2], DEEP, .7); a.brush(spline([(134, 146), (150, 138), (164, 148)], False), [1, 4, 1], DEEP, .5)
    for q in (-1, 1): stroke(a, spline([(C + q * 72, 120), (C + q * 96, 148), (C + q * 72, 176)], False), [5, 12, 5])
    for x in (84, 114, 144, 174, 204): a.dot(x, 218, 4.0, PALE, .9)
    save(a, "grip")


def thumb():
    a = Art(N, N)                                                                          # the lead's diamond, as in the menus
    D = lambda k: np.array([(C, C - k), (C + k, C), (C, C + k), (C - k, C)]); a.fill(D(84), DARK, .55)
    for i in range(4): P, Q = D(84)[i], D(84)[(i + 1) % 4]; stroke(a, np.array([P * .97 + Q * .03, (P + Q) / 2, P * .03 + Q * .97]), [7, 11, 7])
    a.fill(D(40), GOLD); a.fill(D(18), DARK); a.dot(C, C, 6, PALE); save(a, "thumb")


def pause():
    a = Art(N, N)
    for x in (112, 176): stroke(a, spline([(x + 2, 88), (x - 2, 144), (x + 1, 200)], False), [15, 20, 14])
    save(a, "pause")


if __name__ == "__main__":
    ground(); ring("ring", 7, [(-2.2, 1.0), (1.12, 3.95)]); leap(); staff(); rush(); light(); hand(); hold(); thumb(); pause()
