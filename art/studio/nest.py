"""
"The Hornbill Tree" (0.90), between Chapter 3 and The Ridge of Winds: the ground at its roots, the giant tree outside and inside, what grows on it, and the walls of the nest.
An invented tree; the marks on it have no meaning.        python3 art/studio/nest.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import wild
from gouache import gouache
from kit import Field
OUT = f"{ROOT}/game/assets/environment/nest"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 5200, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 904), (500, 900), (1000, 908), (1420, 900, 1), (5400, 906)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2100, 1700, 1500, (900, 1500)
C.AIR = "night"; C.HONOURED = ((300, 900),)
C.life_at = lambda x: .8
RG = np.random.default_rng
DARK = [(26, 15, 11), (58, 34, 22), (104, 64, 38), (176, 116, 66)]
SPOT = [-1040, -830, -610, -390, -180, 40, 250, 470, 690, 900, 1060]                     # where the strands of the trunk cross every seam: so the pieces fit on each other in any order


def torn(a, deep=190, seed=1):
    """Its lower edge runs out in strips, so that it can lie over the piece below it without a seam."""
    r = RG(seed); w, h = a.w, a.h; edge = np.interp(np.arange(w), np.arange(0, w + 24, 24), deep * (.25 + .75 * r.random(len(np.arange(0, w + 24, 24))))); yy = np.arange(h)[:, None]; f = np.clip((h - yy - 8) / np.maximum(edge[None], 1), 0, 1); a.px[:] = (a.px * f[..., None]).astype(np.uint8); return a


def giant(k):
    """The trunk from outside: a whole family of stems grown into one. 2400 wide, 1400 high."""
    w, h = 2400, 1400; L = Layer(w, h); r = RG(200 + k); order = [0, 10, 1, 9, 2, 8, 5, 3, 7, 4, 6]
    for q in order:
        x = 1200 + SPOT[q]; wide = [170, 230, 270, 300, 310, 330, 310, 300, 280, 230, 160][q]
        L.tube([(x, h + 60), (x, h), (x + r.normal(0, 46), h * .68), (x + r.normal(0, 46), h * .34), (x, 0), (x, -60)], [wide, wide, wide * r.uniform(.86, 1.1), wide * r.uniform(.86, 1.1), wide, wide], BARK, 300 + q + 20 * k, 16, .22 + .2 * (q > 6), plates=1.25, wobble=.35, knots=[(x + 20, r.uniform(300, 1100), 70)] if r.random() < .3 else [])
    for q in range(3): x = r.uniform(300, 2100); L.tube([(x, h * .1), (x + r.normal(0, 190), h * .42), (x + r.normal(0, 240), h * .9)], [10, 46, 14], BARK_RED, 380 + q + 9 * k, 9, .7, plates=.8)
    a = L.brushed(seed=40 + k, length=36, width=9)
    for q in range(9): x = r.uniform(240, 2160); y = r.uniform(120, 1150); wild.spray(a, [(x, y), (x + r.uniform(-20, 20), y + 90), (x + r.uniform(-30, 30), y + 190)], 7, 22, wild.LEAF_, 10 * k + q, 0, 8)
    foliage(a, [(r.uniform(260, 2140), r.uniform(100, 1300), 60, 26) for _ in range(5)], 20, LEAF_GREEN, k, .8, heart=.5); return torn(a, 200, k), {}


def hollow(k):
    """Inside it: dead heartwood, long folds, old galleries of insects. 1700 wide, 1400 high. The light comes from holes, not from here."""
    w, h = 1700, 1400; L = Layer(w, h); r = RG(240 + k)
    for q in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        x = 90 + q * 190; L.tube([(x, h + 60), (x, h), (x + r.normal(0, 40), h * .6), (x + r.normal(0, 40), h * .3), (x, 0), (x, -60)], [250, 250, 230, 260, 250, 250], DARK, 400 + q + 20 * k, 14, .02, plates=1.9, wobble=.3)
    a = L.brushed(density=.7, seed=60 + k, length=44, width=9)
    for q in range(16):                                                                     # galleries
        x, y = r.uniform(120, w - 120), r.uniform(100, h - 200); P = [(x, y)]; [P.append((P[-1][0] + r.normal(0, 26), P[-1][1] + r.uniform(28, 70))) for _ in range(r.integers(3, 7))]; a.brush(spline(P, False), [3, 10, 8, 3], (20, 11, 9), .75); a.brush(spline([(u + 5, v) for u, v in P], False), [1, 3, 2, 1], (150, 98, 58), .4)
    X = np.arange(w) / w; sh = .30 + .70 * np.sin(np.pi * np.clip(X, 0, 1)) ** .8; a.px[..., :3] = (a.px[..., :3] * sh[None, :, None]).astype(np.uint8); return torn(a, 200, k + 9), {}


def rim(k):
    """The broken edge of the shell, cut through: bark to the left, wood to the right. 300 wide, 1400 high; its right side is the wall she meets, at x = 236."""
    w, h = 320, 1400; L = Layer(w, h); r = RG(270 + k)
    L.tube([(196, h + 60), (196, h), (190, h * .6), (200, h * .3), (196, 0), (196, -60)], [90] * 6, [(54, 32, 20), (124, 78, 44), (188, 128, 74), (238, 186, 116)], 440 + k, 9, 0, plates=1.5, wobble=.15)
    for x, q in ((60, 110), (126, 120)): L.tube([(x, h + 60), (x, h), (x + r.normal(0, 14), h * .6), (x + r.normal(0, 14), h * .3), (x, 0), (x, -60)], [q] * 6, BARK, 450 + k + x, 14, .3, plates=1.0, wobble=.3)
    a = L.brushed(seed=80 + k, length=30, width=8)
    for q in range(5): y = r.uniform(60, h - 300); wild.spray(a, [(40, y), (26, y + 60), (34, y + 120)], 5, 20, wild.LEAF_, q + k, 0, 8)
    return torn(a, 150, k + 20), dict(wall=236)


SHELF = [(206, 138, 74), (232, 176, 104), (176, 84, 44), (246, 214, 158)]
def shelf(k):
    """A bracket fungus as broad as a door: what one climbs on. Its top is level at y = 46; k: how wide, and which kind."""
    w = (420, 320, 240)[k]; a = Art(w, 200); r = RG(k)
    for q, (dx, dy, s) in enumerate(((-.16, 66, .52), (.20, 92, .40), (0, 0, 1))):
        cx = w / 2 + dx * w; W_ = (w / 2 - 14) * s; y = 46 + dy; P = spline([(cx - W_, y + 10), (cx - W_ * .6, y + 1), (cx, y - 2), (cx + W_ * .6, y + 1), (cx + W_, y + 9), (cx + W_ * .82, y + 32 * s + 6), (cx + W_ * .3, y + 54 * s + 6), (cx - W_ * .3, y + 54 * s + 6), (cx - W_ * .82, y + 32 * s + 6)])
        def pat(l, f, cx=cx, W_=W_, y=y, s=s):
            l.brush(spline([(cx - W_, y + 30 * s), (cx, y + 58 * s), (cx + W_, y + 30 * s)], False), [30 * s] * 3, (120, 62, 36), .9); l.brush(spline([(cx - W_, y + 6), (cx, y), (cx + W_, y + 6)], False), [14 * s] * 3, SHELF[1], .9)
            kit.dots_on(l, spline([(cx - W_ * .84, y + 22 * s + 6), (cx, y + 28 * s + 6), (cx + W_ * .84, y + 22 * s + 6)], False), 22 * s + 4, 3.6 * s + .8, SHELF[3], RG(q))          # one row of dots, nothing nested (docs/GOND_ART.md)
        gouache(a, P, (150, 84, 48), 16 * s, pat, seed=q + 5 * k, along=4, rim=.9)
    for q in range(4): blades(a, 60 + (w - 120) * q / 3, 48, 16, 5, q + k)
    return a, dict(top=46, half=w / 2 - 18)


def plug(broken):
    """A thin place in the shell, cracked: behind it there is light. Whole, 360 by 420; broken, only its ragged edge is left."""
    a = Art(420, 480); r = RG(5); P = spline([(60, 90), (150, 46), (270, 50), (356, 110), (372, 240), (350, 370), (262, 434), (150, 430), (66, 360), (44, 220)])
    if not broken:
        gouache(a, P, (126, 82, 50), 26, seed=3, along=86, size=1.4)
        for q, L_ in enumerate((((210, 60), (196, 150), (226, 210), (204, 300), (224, 424)), ((226, 210), (290, 190), (360, 160)), ((204, 300), (130, 330), (76, 350)), ((196, 150), (130, 140), (64, 170)), ((204, 300), (280, 330), (340, 370)))): a.brush(spline(list(L_), False), [3, 9, 5, 2], (32, 18, 13), .95); a.brush(spline([(x + 2, y) for x, y in L_], False), [1, 3.4, 2, 1], (255, 196, 110), .85)
        G_.lay(a, (lambda m: (G_.row(m, np.array([(210 + 140 * math.cos(t), 240 + 166 * math.sin(t)) for t in np.linspace(0, 6.283, 50)]), "dot", G_.WHITE, 4.2, 20, 1), m)[1])(Art(420, 480)), .8, .5, 3)
    else:
        for i in range(26):
            t = i / 26 * 6.283 + r.normal(0, .05); c = np.array([210, 240]); o = c + np.array([172 * math.cos(t), 204 * math.sin(t)]); n = c + np.array([172 * math.cos(t + .1), 204 * math.sin(t + .1)]) * r.uniform(.66, .86); s = np.array([-math.sin(t), math.cos(t)]) * r.uniform(18, 30)
            gouache(a, np.array([o - s, n, o + s, o * 1.06 - c * .06]), (168, 112, 66), 9, seed=i, size=.7, contour=2)
    return a, {}


def cliff(k):
    """The edge of the high land: slabs of dark stone that lean on each other, lit from the left where the sun comes up, moss on some of the steps. 2600 x 1500. k 1: what goes on below."""
    w, h = 2600, 1500; a = Art(w, h); r = RG(700 + k)
    def row(seed, rise, tone0, wide):
        q_ = RG(seed); cols = [-30.0]
        while cols[-1] < w: cols.append(cols[-1] + q_.uniform(*wide))
        for i in range(len(cols) - 1):
            x0, x1 = cols[i] - 22, cols[i + 1] + 16; d = max(0, 5 - i) * 105; y0 = (150 + rise + d + q_.uniform(-60, 150)) if k == 0 else -30; lean = q_.uniform(-26, 26); cut = q_.uniform(-46, 46)
            if k == 0 and i == 0: continue
            poly = np.array([(x0 + lean, y0 + 12 + max(0, cut)), (x0 + lean + 16, y0 + max(0, cut)), ((x0 + x1) / 2 + lean, y0 + q_.uniform(-14, 14)), (x1 + lean - 10, y0 + max(0, -cut)), (x1 + lean, y0 + 20 + max(0, -cut)), (x1, h), (x0, h)]); a.c.save(); a.c.clipPath(kit.to_path(poly), True)
            tone = tone0 * q_.uniform(.80, 1.14); joints = np.sort(q_.uniform(y0 + 90, h, q_.integers(4, 9))); tilt = q_.uniform(-.16, .16, len(joints)); W_d = x1 - x0; ridge_ = q_.uniform(.22, .52)          # a slab has two faces: one to the sun, one away
            for bx in np.arange(x0 - 30, x1 + 50, 34): a.brush(np.array([(bx + lean * .5, y0 - 30), (bx, (y0 + h) / 2), (bx, h + 30)]), [60, 60, 60], tuple(np.array((150, 104, 84) if (bx - x0) / W_d < ridge_ else (54, 44, 62)) * tone), 1.0)
            for n in range(int(W_d * (h - y0) / 260)):
                x = q_.uniform(x0 - 26, x1 + 26); y = q_.uniform(y0 - 20, h); u = (x - x0 - lean * (1 - (y - y0) / (h - y0))) / W_d; face = 1.0 if u < ridge_ else max(0.0, .34 - .3 * (u - ridge_)); dj = y - (joints + tilt * (x - x0)); m = np.argmin(np.abs(dj)); edge = .24 if 4 < dj[m] < 24 else (-.5 if -9 < dj[m] <= 4 else 0)
                c = mix((34, 28, 46), (232, 166, 122), np.clip(face * .74 + q_.normal(0, .09) + edge * (.5 + face), 0, 1)); c = tuple(np.clip(np.array(c) * tone, 0, 255)); L = q_.uniform(12, 46)
                a.brush(np.array([(x, y - L), (x + q_.normal(0, 5), y), (x + q_.normal(0, 6), y + L)]), [6, 15, 6], c, .8)
            a.brush(spline([(x0 + lean + W_d * ridge_, y0), (x0 + W_d * ridge_ + lean * .5, (y0 + h) / 2), (x0 + W_d * ridge_, h)], False), [3, 6, 4], (255, 206, 156), .40 * tone); a.brush(spline([(x1 + lean - 4, y0), (x1 + lean * .5 - 4, (y0 + h) / 2), (x1 - 4, h)], False), [14, 22, 16], (18, 14, 28), .6); a.c.restore()
            if k == 0 and rise >= 0: foliage(a, [(x + lean, y0 + max(0, cut if x < (x0 + x1) / 2 else -cut) - 2 + q_.uniform(-6, 10), 54, 26) for x in np.arange(x0 + 20, x1, 40)], 17, LEAF_GREEN, 900 + i, .9, heart=.5)
            for j_ in joints:
                if q_.random() < .30: b = x0 + W_d * q_.uniform(.1, .5); foliage(a, [(x, j_ + 2, 42, 20) for x in np.arange(b, b + W_d * q_.uniform(.2, .45), 34)], 15, LEAF_GREEN, 940 + i, .8, heart=.5)
            if q_.random() < .35: x = q_.uniform(x0 + 20, x1 - 10); y = q_.choice(joints); wild.spray(a, [(x, y), (x + q_.uniform(-14, 14), y + 90), (x + q_.uniform(-20, 20), y + 190)], 8, 20, wild.LEAF_, i, 0, 8)
    row(710 + k, -90, .62, (150, 320)); row(720 + k, 60, 1.0, (190, 420))
    return (torn(a, 200, 77) if k == 0 else a), {}


def chip(k):
    a = Art(120, 90); r = RG(k); gouache(a, spline([(14, 50, 1), (40, 20), (98, 16, 1), (106, 46, 1), (70, 72), (30, 74, 1)]), ((168, 112, 66), (126, 82, 50), (206, 150, 92))[k], 10, seed=k, size=.7, along=20 * k); return a, {}


def crust(state):
    """The wall the hen has built across the door of her nest: clay, pressed on in small lumps, a slit left open for his bill. whole: shut; worn: broken on one side, where the chick fell out."""
    a = Art(560, 620); r = RG(11); c = np.array([280, 310]); O = spline([(280 + 250 * math.cos(t) * (1 + .05 * math.sin(3 * t)), 310 + 286 * math.sin(t) * (1 + .04 * math.cos(2 * t))) for t in np.linspace(0, 6.283, 14)[:-1]])
    for i in range(40): t = i / 40 * 6.283; L_ = r.uniform(.96, 1.1); p = c + np.array([262 * math.cos(t), 296 * math.sin(t)]) * L_; gouache(a, spline([(p[0] + 34 * math.cos(u) * r.uniform(.8, 1.2), p[1] + 30 * math.sin(u) * r.uniform(.8, 1.2)) for u in np.linspace(0, 6.28, 7)[:-1]]), (132, 84, 50), 12, seed=i, size=.8)          # lips of healed bark
    a.fill(O, (24, 14, 12)); a.dot(280, 360, 190, (92, 48, 26), .55, blur=60)
    clay = (150, 102, 66); E = lambda q, n=40: [(280 + 248 * q * math.cos(t) * (1 + .03 * math.sin(3 * t)), 310 + 284 * q * math.sin(t)) for t in np.linspace(0, 6.283, n)[:-1]]
    if state == "whole": parts = [spline([p for p in E(1) if p[0] < 282] + [(276, 30), (252, 150), (246, 310), (258, 470), (272, 590)]), spline([p for p in E(1) if p[0] > 300] + [(300, 592), (330, 470), (336, 310), (322, 150), (304, 30)])]
    else: parts = [spline([p for p in E(1) if p[0] < 282] + [(276, 30), (252, 150), (244, 310), (262, 400), (230, 450), (268, 520), (272, 590)]), spline([p for p in E(1) if p[0] > 300 and p[1] < 210] + [(470, 226), (430, 196), (392, 214), (346, 180), (322, 120), (304, 30)]), spline([p for p in E(1) if p[0] > 300 and p[1] > 500] + [(330, 592), (360, 540), (410, 556), (450, 510)])]
    for q, P in enumerate(parts):
        gouache(a, np.asarray(P), clay, 30, seed=30 + q, size=1.2, contour=4)
        f = Field(np.asarray(P)[:, :2]); ys, xs = np.nonzero(f.d > 12)
        for i in range(0, len(xs), max(1, len(xs) // 62)):                                                                  # pressed on with the side of a bill, lump by lump: dents, and the light on their lower lips
            x, y = xs[i] + f.x + r.normal(0, 14), ys[i] + f.y + r.normal(0, 14); g = r.normal(.3, .5); d = np.array([math.cos(g), math.sin(g)]) * r.uniform(12, 24)
            a.brush(np.array([(x - d[0], y - d[1]), (x, y + 3), (x + d[0], y + d[1])]), [3, r.uniform(8, 15), 3], (98, 62, 40), .55); a.brush(np.array([(x - d[0], y - d[1] + 9), (x, y + 13), (x + d[0], y + d[1] + 9)]), [1, 5, 1], (206, 154, 104), .5)
    return a, dict(hole=[300, 310])


def figs(k):
    """A bunch of ripe figs on a twig: what he used to bring."""
    a = Art(170, 170); a.brush(spline([(84, 4), (80, 50), (88, 90)], False), [7, 6, 4], (96, 60, 38)); r = RG(k)
    for q, (x, y, s) in enumerate(((56, 84, 22), (104, 78, 20), (82, 112, 24), (124, 112, 19), (48, 122, 18), (92, 144, 18))): gouache(a, spline([(x + s * math.cos(t), y + s * .95 * math.sin(t)) for t in np.linspace(0, 6.28, 8)[:-1]]), ((186, 62, 40), (206, 96, 44), (158, 44, 42))[q % 3], 9, seed=q + 9 * k, size=.5); a.dot(x + 5, y + 7, 2.6, (250, 214, 150), .8)
    wild.leaves(a, 84, 34, 46, 22, 9, 22, wild.LEAF_, k); return a, dict(top=4)


def crown(k):
    """A mass of leaves seen from the side and a little from above: the upper side of the forest, lit. 1800 by 640."""
    a = Art(1800, 640); r = RG(50 + k); P = []
    for i in range(15): x = 90 + i * 116 + r.normal(0, 20); u = math.sin(math.pi * (i + .6) / 15.4); P.append((x, 440 - 250 * u ** .7 + r.normal(0, 26), 150 * (.55 + .5 * u), 84 * (.6 + .5 * u)))
    foliage(a, [(x, y + 130, rx * 1.1, ry) for x, y, rx, ry in P], 25, LEAF_GREEN, k + 3, .9, bright=.55, heart=.9); foliage(a, [(x, y + 50, rx, ry) for x, y, rx, ry in P], 24, LEAF_GREEN, k, .95, bright=.85, heart=.6); foliage(a, [(x + 12, y - 16, rx * .82, ry * .62) for x, y, rx, ry in P], 21, LEAF_GOLD if k != 1 else LEAF_GREEN, k + 7, 1.0, bright=1.1, heart=.15)
    fade = np.clip((640 - np.arange(640)) / 190, 0, 1)[:, None, None]; a.px[:] = (a.px * fade).astype(np.uint8); return a, dict(top=150)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, **{f"giant_{k}": (giant, k) for k in range(3)}, **{f"hollow_{k}": (hollow, k) for k in range(2)}, **{f"rim_{k}": (rim, k) for k in range(2)}, **{f"shelf_{k}": (shelf, k) for k in range(3)},
        "cliff_0": (cliff, 0), "cliff_1": (cliff, 1), "plug": (plug, 0), "plug_gone": (plug, 1), **{f"chip_{k}": (chip, k) for k in range(3)}, "crust": (crust, "whole"), "crust_worn": (crust, "worn"), "figs_0": (figs, 0), "figs_1": (figs, 1), **{f"over_{k}": (crown, k) for k in range(3)}}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=86); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j and (want or j not in book)], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
