"""
Chapter 5, "The Lost Patterns": ground, and an old settlement of sandstone and mud, as it is now and as it was.
Its marks are this game's own dots, strokes and steps; it is no real place, and nothing in it is a shrine.
    python3 art/studio/chapter5.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import wild, village as V
OUT = f"{ROOT}/game/assets/environment/chapter5"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 25600, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 700), (900, 706), (1700, 694), (2300, 690, 1)],
          [(3650, 690, 1), (4300, 698), (5050, 690, 1), (5062, 1180, 1), (5500, 1190), (5998, 1180, 1), (6010, 420, 1), (6500, 424), (7288, 420, 1), (7300, -240, 1), (7800, -236), (8320, -240, 1)],
          [(11080, 240, 1), (12000, 250), (13500, 238), (15200, 250), (17000, 246), (18700, 240, 1)],
          [(20040, 240, 1), (20800, 246), (21160, 240, 1)], [(21640, 300, 1), (22600, 320), (24000, 316), (26000, 320)]]
C.BOTTOM, C.DEEPEST = 2000, 1500
C.SOIL = [(20, 20, 18), (50, 48, 42), (96, 92, 78), (166, 158, 132)]
C.life_at = lambda x: .5
SAND = (128, 106, 82); SAND_D = (58, 50, 46); RG = np.random.default_rng


def block(a, x, y, w, h, seed, c=SAND, worn=.5, tilt=0.0):
    """One dressed stone: corners gone, a soft face, a little lichen."""
    r = RG(seed); k = 5 + 9 * worn; P = [(x + r.uniform(0, k), y + r.uniform(0, k)), (x + w / 2, y + r.uniform(-2, 3)), (x + w - r.uniform(0, k), y + r.uniform(0, k)), (x + w + r.uniform(-3, 2), y + h / 2), (x + w - r.uniform(0, k), y + h - r.uniform(0, k)), (x + w / 2, y + h + r.uniform(-3, 2)), (x + r.uniform(0, k), y + h - r.uniform(0, k)), (x + r.uniform(-2, 3), y + h / 2)]
    P = np.array(P, float); m = P.mean(0); cs, sn = math.cos(tilt), math.sin(tilt); P = (P - m) @ np.array([[cs, sn], [-sn, cs]]) + m; Q = spline([tuple(p) for p in P]); c = np.clip(np.array(c, float) * r.uniform(.84, 1.10), 0, 255)
    a.fill(Q, SAND_D); a.c.save(); a.c.clipPath(kit.to_path(Q), True); a.fill(Q, c)
    for _ in range(int(w * h / 260)): px, py = r.uniform(x, x + w), r.uniform(y, y + h); a.brush(np.array([[px - 9, py], [px + 9, py + r.normal(0, 3)]]), [2, 5, 1], np.clip(c * r.uniform(.72, 1.18), 0, 255), .28)
    a.brush(np.array([[x, y + 3], [x + w, y + 3]]), [5, 5], np.clip(c * 1.4 + 14, 0, 255), .55, blur=1.6); a.brush(np.array([[x, y + h - 3], [x + w, y + h - 3]]), [9, 9], SAND_D, .6, blur=3); a.brush(np.array([[x + 3, y], [x + 3, y + h]]), [8, 8], SAND_D, .4, blur=3)
    if worn > .3:
        for _ in range(int(3 * worn * w / 60)): px, py = r.uniform(x, x + w), y + abs(r.normal(0, h * .3)); a.dot(px, py, r.uniform(3, 11), (86, 94, 62), .30, blur=2)
    a.c.restore()


def course(a, x, y, w, h, n, seed, worn=.5, skip=0.0, c=SAND):
    r = RG(seed); cut = np.sort(np.r_[0, r.uniform(.12, .88, n - 1), 1]) if n > 1 else np.array([0, 1]); cut = np.linspace(0, 1, n + 1) * .7 + cut * .3
    if skip == 0 and w > 120: a.fill(np.array([[x + 4, y + 4], [x + w - 6, y + 4], [x + w - 6, y + h + 3], [x + 4, y + h + 3]]), (36, 32, 30))
    for i in range(n):
        if r.random() >= skip: block(a, x + cut[i] * w, y, (cut[i + 1] - cut[i]) * w - 3, h - 3, seed * 31 + i, c, worn)


def marks(a, x0, x1, y, k, c=(196, 178, 138), al=.75, s=1.0):
    """A band of the settlement's own marks, cut and once painted: strokes, steps, dots."""
    X = np.arange(x0, x1, 22 * s)
    for i, x in enumerate(X):
        if k % 3 == 0: a.line(np.array([[x, y + 9 * s], [x + 9 * s, y - 9 * s], [x + 18 * s, y + 9 * s]]), c, 3.2 * s, al)
        elif k % 3 == 1: a.dot(x + 9 * s, y, 4.4 * s, c, al); a.dot(x + 20 * s, y - 7 * s, 2.2 * s, c, al * .8)
        else: a.line(np.array([[x, y + 8 * s], [x, y], [x + 9 * s, y], [x + 9 * s, y - 8 * s], [x + 19 * s, y - 8 * s]]), c, 3.0 * s, al)


def gateway(then):
    """A wall across the way. As it was: a clean passage through it. Now: it has come down and fills the passage."""
    w, h, g = 760, 900, 870; a = Art(w, h); r = RG(4)
    if then:
        for i in range(11):
            y = g - 62 * (i + 1); mid = i < 6
            if mid: course(a, 40, y, 210, 62, 3, i + 5, .12); course(a, 510, y, 210, 62, 3, i + 50, .12)
            else: course(a, 40 + 6 * (i - 6), y, 680 - 12 * (i - 6), 62, 8 if i > 6 else 5, i + 90, .12)
        marks(a, 70, 690, g - 62 * 7 + 30, 0); marks(a, 80, 680, g - 62 * 9 + 30, 1); marks(a, 60, 236, g - 62 * 4 + 30, 2); marks(a, 526, 700, g - 62 * 4 + 30, 2)
    else:
        for i in range(11):
            y = g - 62 * (i + 1); course(a, 40 + r.uniform(0, 10), y, 200 - max(0, i - 6) * 34, 62, 3, i + 5, .8) if i < 7 else None; course(a, 520, y, 200 - max(0, i - 3) * 40, 62, 3, i + 50, .8) if i < 5 else None
        for q in range(64): t = r.random(); x = 380 + r.normal(0, 1) * 190 * (1 - .55 * t); y = g - 30 - t * 400 * max(.1, 1 - ((x - 380) / 330) ** 2); block(a, x - 44, y - 26, r.uniform(54, 104), r.uniform(38, 60), 300 + q, SAND, .9, r.normal(0, .5))
        for q in range(5): wild.spray(a, [(200 + q * 90, g - 380 + 20 * q), (210 + q * 90, g - 300), (190 + q * 100, g - 200 + q * 12)], 5, 24, wild.LEAF_, q, 0, 9)
        wild.leaves(a, 380, g - 330, 210, 60, 190, 20, wild.LEAF_, 5)
    return a, dict(foot=g)


def span(then):
    """The bridge. Stone piers and long planks; now two broken ends."""
    w, h = 1420, 420; a = Art(w, h); wood = (92, 72, 52)
    if then:
        for x in (330, 700, 1070): [block(a, x - 38 - i * 5, 96 + i * 54, 76 + i * 10, 52, int(x + i), SAND, .2) for i in range(6)]
        for x in np.arange(20, 1396, 34): r = RG(int(x)); y = 60 + 14 * math.sin(math.pi * x / 1420) * -1; a.fill(spline([(x, y, 1), (x + 31, y - 1, 1), (x + 31, y + 24, 1), (x, y + 25, 1)]), np.array(wood) * r.uniform(.8, 1.25)); a.line(np.array([[x + 2, y + 2], [x + 29, y + 1]]), (176, 146, 104), 2.4, .7)
        a.brush(spline([(10, 92), (710, 78), (1410, 92)], False), [15, 17, 15], (58, 44, 34))
        for x in np.arange(30, 1400, 190): a.brush(np.array([(x, 64), (x + 2, -6)]), [11, 8], (70, 54, 40))
        a.line(spline([(30, 10), (220, 24), (410, 8), (600, 22), (790, 6), (980, 22), (1170, 8), (1390, 14)], False), (150, 126, 88), 6)
    else:
        for x, n in ((330, 5), (700, 3), (1070, 4)): [block(a, x - 38 - i * 5 + (6 - n) * 2, 96 + i * 54, 76 + i * 10, 52, int(x + i), SAND, .9) for i in range(6 - n, 6)]
        for x0, s in ((14, 1), (1406, -1)):
            for i in range(4 if s > 0 else 3): x = x0 + s * i * 36; a.c.save(); a.c.translate(x, 62 + i * i * 5); a.c.rotate(s * i * 9); a.fill(np.array([[0, 0], [s * 32, 0], [s * 32, 22], [0, 23]]), np.array(wood) * .62); a.c.restore()
            a.brush(spline([(x0, 92), (x0 + s * 90, 118), (x0 + s * 150, 176)], False), [13, 11, 3], (46, 36, 30))
    return a, dict(top=60)


def slab(k):
    """A lintel hanging in the roots. 0: as it was, dressed and marked. 1: as it is, cracked and grown over."""
    w, h = 400, 200; a = Art(w, h); worn = .1 if k == 0 else .9
    if k: [wild.spray(a, [(60 + q * 46, 66), (64 + q * 46, 110), (50 + q * 48, 130 + 40 * (q % 3))], 4, 20, wild.LEAF_, q, -.05, 7) for q in range(7)]
    course(a, 22, 26, 356, 52, 2 if k == 0 else 3, 7 + k, worn)
    if k == 0: marks(a, 44, 350, 53, 0)
    else: wild.leaves(a, 200, 30, 150, 12, 60, 15, wild.LEAF_, 3)
    return a, dict(top=28, half=178)


def pillar(k):
    """A tall standing post, broad enough to stand behind."""
    w, h, g = 260, 640, 618; a = Art(w, h); n = (9, 6, 8)[k]
    for i in range(n): course(a, 60 + (i % 2) * 3, g - 60 * (i + 1), 140 - (i % 2) * 6, 58, 1 if i % 3 else 2, i + 40 * k, .6)
    block(a, 36, g - 60 * n - 38, 188, 40, 77 + k, SAND, .7, (0, .06, -.04)[k]); [marks(a, 74, 188, g - 60 * q + 30, q, al=.5) for q in (2, 4, 5)]
    wild.leaves(a, 120, g - 30, 90, 26, 60, 18, wild.LEAF_, k); wild.creeper(a, resample(spline([(90, g), (76, g - 200), (110, g - 60 * n + 20)], False), 10), k, 36, 15); return a, dict(foot=g)


def cube():
    """The stone that must be moved: a heavy trough block with marks on its side."""
    a = Art(190, 190); block(a, 14, 14, 160, 160, 3, SAND, .35); marks(a, 36, 150, 70, 2, s=1.2); marks(a, 36, 150, 118, 1, s=1.2); return a, dict(foot=174)


def roots_on():
    a = Art(300, 240); r = RG(2)
    for q in range(9): x = 40 + q * 27; a.brush(spline([(x, 4), (x + r.normal(0, 22), 90), (x + r.normal(0, 40), 170), (x + r.normal(0, 60), 236)], False), [9, 13, 10, 3], (50, 42, 36)); a.brush(spline([(x + 3, 6), (x + r.normal(0, 22), 90), (x + r.normal(0, 40), 170)], False), [2, 3, 1], (112, 98, 76), .5)
    return a, dict(foot=226)


def plate():
    a = Art(260, 70); block(a, 10, 26, 240, 34, 9, SAND, .3); marks(a, 40, 220, 42, 1, s=.9); return a, dict(foot=60)


def door():
    """A slab that slides up in its frame."""
    a = Art(220, 620)
    for i in range(9): block(a, 30, 30 + i * 62, 160, 60, 60 + i, SAND, .3)
    [marks(a, 46, 178, 62 + i * 62, i, al=.65) for i in range(1, 9, 2)]; return a, dict(foot=590)


def hut(k):
    """What is left of a home: a mud wall, a doorway, posts, a roof beam on the ground."""
    w, h, g = 900, 620, 596; a = Art(w, h); r = RG(20 + k); top = [(60, g), (60, 330), (150, 250), (240, 300), (330, 180), (420, 210), (520, 320), (610, 300), (700, 420), (800, 440), (840, g)]
    if k: top = [(w - x, y) for x, y in top][::-1]
    a.fill(np.array(top), (92, 72, 56)); a.c.save(); a.c.clipPath(kit.to_path(np.array(top, float)), True)
    for _ in range(900): x, y = r.uniform(40, 860), r.uniform(160, g); a.brush(np.array([[x - 16, y], [x + 16, y + r.normal(0, 6)]]), [2, 9, 2], np.array((92, 72, 56)) * r.uniform(.7, 1.3), .3)
    marks(a, 60, 860, g - 60, 0, (176, 150, 112), .5, 1.3); marks(a, 60, 860, g - 110, 1, (176, 150, 112), .4, 1.3); a.c.restore(); d = 380 if not k else 470; a.fill(np.array([[d - 58, g], [d - 54, 390], [d + 54, 390], [d + 58, g]]), (22, 20, 20))
    for x0, y0, x1, y1 in ((120, g, 96, 130), (640, g, 676, 90), (760, 470, 470, 160)): a.brush(np.array([(x0, y0), (x1, y1)]), [20, 14], (54, 44, 36))
    wild.leaves(a, 330, 210, 170, 40, 150, 20, wild.LEAF_, k); [wild.spray(a, [(280 + q * 50, 220), (284 + q * 50, 300), (270 + q * 54, 360 + 40 * (q % 2))], 5, 22, wild.LEAF_, q, 0, 9) for q in range(6)]; return a, dict(foot=g)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "gateway_then": (gateway, 1), "gateway_now": (gateway, 0), "span_then": (span, 1), "span_now": (span, 0), "slab_then": (slab, 0), "slab_now": (slab, 1), **{f"pillar_{k}": (pillar, k) for k in range(3)}, "cube": (cube,), "roots_on": (roots_on,), "plate": (plate,), "door": (door,), "hut_0": (hut, 0), "hut_1": (hut, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
