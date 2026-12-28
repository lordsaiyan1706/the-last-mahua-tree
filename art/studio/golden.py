"""
The evolved forest: natural, painted, lit by a low golden sun. Independent pieces, not a picture.

    python3 art/studio/golden.py            all pieces (runs in parallel)
    python3 art/studio/golden.py mahua      only pieces whose name contains "mahua"

Pieces are painted at full contrast in neutral air. Distance, haze, blur, wind and coloured light are added
by the engine, so one trunk can stand near or far. Ornament appears only on the Mahua and in the earth at its roots.
"""
import os, sys, json
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from painterly import *
import kit
import gond as G_

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = f"{ROOT}/game/assets/environment/golden"
WORLD, TOP, BOTTOM = 6144, 1180, 1800

GROUND = [(-60, 1366), (260, 1358), (560, 1344), (820, 1362), (1000, 1420), (1180, 1530), (1380, 1566), (1560, 1536), (1740, 1436), (1900, 1372), (2160, 1356), (2440, 1336), (2700, 1306), (3000, 1296), (3320, 1306), (3600, 1346), (3880, 1408), (4180, 1446), (4520, 1462), (4900, 1458), (5260, 1476), (5620, 1452), (5920, 1440), (WORLD + 60, 1446)]
LOG = [(770, 1392), (960, 1330), (1240, 1306), (1520, 1316), (1800, 1350), (1950, 1392)]      # centre line of the fallen trunk
LOG_W = [150, 176, 178, 170, 156, 128]


def ground_line():
    return spline(GROUND, False, 24)


# ------------------------------------------------------------------ trees

def trunk(kind, figure=True):
    w, h = 760, 1750
    L = Layer(w, h)
    c = 380
    if kind == "a":
        main, W = [(c - 10, h + 20), (c - 24, 1420), (c + 26, 960), (c - 4, 480), (c + 46, -20)], [300, 210, 176, 160, 150]
        extra = [([(c + 8, 520), (c + 110, 330), (c + 260, 190), (c + 372, 150)], [80, 58, 40, 24])]
    elif kind == "b":
        main, W = [(c + 30, h + 20), (c + 6, 1380), (c - 60, 940), (c - 20, 470), (c - 90, -20)], [230, 156, 132, 118, 104]
        extra = [([(c - 40, 760), (c - 150, 560), (c - 262, 430), (c - 360, 400)], [66, 48, 34, 16]), ([(c - 20, 420), (c + 90, 240), (c + 150, -20)], [70, 56, 46])]
    else:
        main, W = [(c - 40, h + 20), (c + 20, 1360), (c + 70, 1000), (c - 30, 600), (c - 10, 260), (c + 60, -20)], [380, 280, 236, 206, 200, 210]
        extra = [([(c - 30, 560), (c - 180, 380), (c - 370, 300)], [110, 76, 50])]
    for k, (p, q) in enumerate(extra): L.tube(p, q, BARK, 20 + k, 9, .5, plates=.7)
    for k, (dx, r) in enumerate(((-300, 78), (270, 90), (-170, 100), (150, 104))):
        L.tube([(c + dx * .10, h - 420), (c + dx * .30, h - 190), (c + dx * .72, h - 66), (c + dx * 1.18, h - 8)], [r * .9, r, r * .7, r * .28], BARK, 30 + k + ord(kind), 11, .75, plates=.8)
    L.tube(main, W, BARK, ord(kind), 17, .28, knots=[(c + 20, 900, 60)] if kind != "b" else [])
    return G_.bark(L.brushed(seed=ord(kind)), kind, figure), dict(foot=h - 26)


def canopy(kind):
    w, h = 1700, 760
    a = Art(w, h)
    rng = np.random.default_rng(ord(kind))
    B = [(850 + (k - 3.5) * 185 + rng.normal(0, 30), 330 + abs(k - 3.5) * 38 + rng.normal(0, 46), rng.uniform(190, 260), rng.uniform(120, 175)) for k in range(8)]
    pal = {"a": LEAF_GREEN, "b": LEAF_GOLD, "c": LEAF_RUST}[kind]
    foliage(a, B, 25, pal, ord(kind), 1.0)
    foliage(a, [(x + rng.normal(0, 60), y - 40 + rng.normal(0, 30), rx * .55, ry * .5) for x, y, rx, ry in B[1:-1]], 22, pal, 5, .8, bright=1.18, heart=0)
    foliage(a, [(x + rng.normal(0, 70), y + 95, rx * .42, ry * .62) for x, y, rx, ry in B[::2]], 25, pal, 7, .7, droop=.75, bright=.86, heart=0)
    return a, {}


def bough():
    """A leafy branch that reaches in from above, for framing the lens."""
    w, h = 1800, 820
    L = Layer(w, h)
    L.tube([(60, 90), (420, 120), (900, 210), (1360, 200), (1720, 300)], [20, 74, 54, 36, 12], BARK, 4, 9, .4, plates=.7)
    L.tube([(620, 150), (760, 300), (820, 470)], [40, 26, 8], BARK, 5, 6, .4, plates=.6)
    a = L.brushed()
    foliage(a, [(110, 110, 180, 120), (260, 150, 300, 130), (640, 220, 270, 140), (830, 470, 170, 150), (1060, 260, 260, 130), (1420, 260, 250, 120), (1640, 360, 130, 100)], 44, LEAF_GREEN, 3, .75, droop=.6, heart=.6)
    return a, {}


# ------------------------------------------------------------------ the ground

def ornament(a, G, cx):
    """The old earth bands, kept, but only where the Mahua's roots reach. They fade into plain soil."""
    import forest as F
    b = Art(a.w, a.h); b.c.translate(0, -TOP)
    rng = np.random.default_rng(4)
    S = G[(G[:, 0] > cx - 1150) & (G[:, 0] < cx + 1150)]
    d = 62
    for th, c, motif, mc in F.STRATA[1:11]:
        t, u = S + (0, d), S + (0, d + th)
        b.fill(np.r_[t, u[::-1]], c)
        m = (t + u) / 2
        if motif == "dots": kit.dots_on(b, m, th * .78, th * .24, mc, rng)
        elif motif == "slant": kit.dashes_on(b, m, 17, th * .72, 6, mc, rng, 55)
        elif motif == "tri":
            for x, y in resample(m, 34): b.fill(np.array([[x - 14, y + 10], [x + 14, y + 10], [x, y - 11]]), mc)
        d += th
    yy, xx = np.mgrid[0:a.h, 0:a.w].astype(np.float32)
    n = noise(xx / 90, yy / 46, 1) * .6 + noise(xx / 26, yy / 20, 2) * .4
    m = np.exp(-((xx - cx) / 620) ** 2) * 1.5 - .25
    m = step(.36, .80, m - n * .70 + .30)
    base = a.px[..., :3].astype(np.float32)
    relief = np.clip(ndi.gaussian_filter(base.mean(-1), 1.2) / 62, .42, 1.55)[..., None]      # keep the light and the bumps of the soil underneath
    orn = b.px[..., :3] * relief * np.array([1.06, .98, .84])
    k = (m * (b.px[..., 3] / 255.0) * .88)[..., None]
    a.px[..., :3] = np.clip(base * (1 - k) + orn * k, 0, a.px[..., 3:4])
    return a


def ground():
    G = ground_line()
    L = Layer(WORLD, BOTTOM - TOP)
    H = 760
    L.tube([(x, y + H / 2 - TOP + 5) for x, y in GROUND], [H, H], BARK_RED, 7, 26, .46, plates=1.5, wobble=0)
    rng = np.random.default_rng(3)
    # roots and stones that break the surface: the path is made of the forest, not laid on it
    at = lambda x: float(np.interp(x, G[:, 0], G[:, 1])) - TOP
    for k in range(34):
        x = rng.uniform(60, WORLD - 400); n = rng.uniform(240, 560); near = math.exp(-((x + n / 2 - 3000) / 700) ** 2)
        dep = rng.uniform(30, 190)
        L.tube([(x, at(x) + 26), (x + n * .3, at(x + n * .3) + dep * .4 + 14), (x + n * .65, at(x + n * .65) + dep), (x + n, at(x + n) + dep * 1.5 + 60)], [24 + 22 * near, 52 + 30 * near, 44 + 20 * near, 12], BARK if k % 3 else BARK_GREY, 50 + k, 9, .7, plates=.7)
    a = L.brushed(length=30, width=7)
    a = ornament(a, G, 3000)
    # depth: the earth sinks into shadow
    yy = np.mgrid[0:a.h, 0:a.w][0].astype(np.float32)
    top = np.interp(np.arange(a.w), G[:, 0], G[:, 1]) - TOP
    k = 1 - .93 * step(50, 400, yy - top[None])
    mystery = step(3700, 4500, np.arange(a.w, dtype=float))[None]
    a.px[..., :3] = (a.px[..., :3] * k[..., None] * (1 - mystery[..., None] * np.array([.42, .30, .20]))).astype(np.uint8)
    # soft living edge: moss, short grass, fallen leaves
    for i, (x, y) in enumerate(resample(G, 13)):
        yy_ = y - TOP + 3
        t = .30 + .5 * noise(np.array(x / 130), np.array(3.3), 1) - .16 * float(mystery[0, int(np.clip(x, 0, WORLD - 1))])
        for j in range(9):
            xx_, q = x + rng.normal(0, 10), rng.uniform(.4, 1.2)
            c = ramp(np.array(np.clip(t + rng.normal(0, .17) + .06 - .02 * j, 0, 1)), *MOSS)
            a.brush(np.array([[xx_, yy_ - 7 * q], [xx_ + rng.normal(0, 3), yy_ + 4 * q], [xx_ + rng.normal(0, 7), yy_ + rng.uniform(5, 26) * q]]), [2, rng.uniform(4, 8), .6], c, .9)
        if rng.random() < .55: blades(a, x, yy_ - 2, rng.uniform(16, 38), 5, i, LEAF_GOLD if rng.random() < .6 else LEAF_GREEN)
        if rng.random() < .30:
            foliage(a, [(x + rng.normal(0, 10), yy_ + rng.uniform(-3, 12), 8, 4)], rng.uniform(13, 21), LEAF_RUST if rng.random() < .7 else LEAF_GOLD, i, 3, droop=0, heart=0)
    return a, {}


def fallen_log():
    x0, y0 = 560, 1120
    w, h = 1620, 420
    L = Layer(w, h)
    P = [(x - x0, y - y0) for x, y in LOG]
    L.tube([(560, 190), (626, 110), (660, 40)], [70, 48, 22], BARK_RED, 3, 9, .5, plates=.7)
    L.tube(P, LOG_W, BARK_RED, 9, 17, .60, plates=1.15, knots=[(760, 200, 44), (1120, 215, 36)])
    L.tube([(260, 250), (200, 310), (110, 352)], [80, 50, 8], BARK_RED, 5, 9, .6, plates=.7)
    L.tube([(1320, 250), (1400, 310), (1480, 340)], [70, 42, 8], BARK_RED, 6, 9, .6, plates=.7)
    a = G_.small_bark(L.brushed(length=30, width=7), P, LOG_W, (.22, .50, .76), 1, 14)
    S = spline(P, False)
    under = lambda X: np.interp(X, S[:, 0], S[:, 1]) + np.interp(X, S[:, 0], np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), LOG_W)) * .42
    for k, (p, q, l) in enumerate(((350, 520, 120), (590, 700, 170), (840, 1090, 130), (1160, 1240, 180))): strands(a, p, q, under, l, k)
    top = lambda X: float(np.interp(X, S[:, 0], S[:, 1]) - np.interp(X, S[:, 0], np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), LOG_W)) * .47)
    for k, X in enumerate((350, 470, 840, 960, 1230)): blades(a, X, top(X) + 5, 34, 14, k)
    mushrooms(a, 1070, top(1070) + 8, 26, 5, 4)
    return a, dict(at=[x0, y0])


def stump():
    L = Layer(560, 520); c = 280
    for k, (dx, r) in enumerate(((-250, 70), (240, 78), (-130, 90), (120, 90))): L.tube([(c + dx * .25, 260), (c + dx * .5, 390), (c + dx * .85, 470), (c + dx * 1.1, 510)], [r, r, r * .6, r * .2], BARK, 40 + k, 10, .8, plates=.7)
    L.tube([(c, 560), (c + 4, 380), (c - 4, 190)], [300, 236, 226], BARK, 8, 18, .45)
    a = G_.small_bark(L.brushed(), [(c, 560), (c + 4, 380), (c - 4, 190)], [300, 236, 226], (.36,), 2, 13); a.px[:176] = 0                                                # the saw cut
    E = lambda q: spline([(c - 4 + 116 * q * math.cos(t) * (1 + .05 * math.sin(5 * t)), 186 + 27 * q * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 22)[:-1]])
    a.fill(E(1.06), (44, 24, 14)); a.fill(E(1), (172, 118, 66))
    for k in range(9, 0, -1): a.line(E(k / 9.5), (112, 68, 36) if k % 2 else (206, 156, 92), 2.6, .55, closed=True)
    a.fill(E(.9) + (18, -4), (255, 214, 140), .22, blur=16)
    strands(a, 172, 262, 208, 90, 3); strands(a, 330, 392, 208, 60, 4)
    for x in (184, 214, 366): blades(a, x, 202, 26, 9, x)
    return a, dict(foot=496)


# ------------------------------------------------------------------ mysterious places

def root_arch():
    """An ancient root vault: great limbs that rise, cross and come down again."""
    w, h = 1900, 1500
    L = Layer(w, h)
    B = BARK_GREY
    back = [([(260, 1520), (330, 1100), (560, 700), (960, 520), (1340, 640), (1560, 1000), (1640, 1520)], [150, 120, 104, 96, 100, 116, 150], 1),
            ([(70, 900), (240, 600), (640, 430), (1100, 440), (1500, 400), (1800, 560)], [60, 106, 100, 92, 96, 26], 2)]
    front = [([(120, 1540), (150, 1160), (330, 760), (700, 470), (1080, 380), (1420, 470), (1660, 760), (1770, 1130), (1800, 1540)], [290, 210, 176, 158, 150, 156, 176, 214, 300], 3),
             ([(60, 330), (240, 490), (560, 540), (900, 420), (1260, 280), (1560, 230), (1810, 330)], [30, 130, 140, 126, 128, 110, 24], 4),
             ([(330, 1540), (350, 1220), (270, 900), (290, 600), (200, 300), (120, -40)], [210, 150, 136, 150, 170, 200], 5),
             ([(1620, 1540), (1600, 1240), (1690, 900), (1650, 560), (1740, 240), (1820, -40)], [200, 150, 140, 150, 176, 210], 6)]
    for p, q, s in back: L.tube(p, q, B, s, 14, .45, shade=.55)
    for p, q, s in front: L.tube(p, q, B, s, 19, .5, plates=1.15)
    rng = np.random.default_rng(5)
    for k in range(14):                                                            # finer roots that hang into the opening
        x = rng.uniform(420, 1500); y = 520 + abs(x - 950) * .28 + rng.uniform(-60, 20); n = rng.uniform(90, 330)
        L.tube([(x, y), (x + rng.normal(0, 26), y + n * .4), (x + rng.normal(0, 40), y + n)], [30, 17, 4], B, 60 + k, 5, .4, plates=.5)
    a = L.brushed(length=30, width=7); [G_.small_bark(a, p, q, (.16, .38, .62, .84), z, 15) for z, (p, q, _) in enumerate(front) if z != 1]
    for k, (p, q, y, l) in enumerate(((430, 640, 610, 190), (760, 1010, 500, 230), (1120, 1330, 520, 180), (1400, 1530, 690, 210), (150, 260, 1180, 130))): strands(a, p, q, y, l, k + 9)
    foliage(a, [(420, 420, 130, 60), (900, 330, 170, 64), (1380, 250, 170, 70)], 22, LEAF_GREEN, 6, .7, heart=.4)
    return a, dict(foot=1470)


def seed_lamp():
    """Our own light source: a Mahua bud on a long stem, glowing from inside. Kin to the great tree's flowers."""
    a = Art(220, 620)
    S = spline([(110, 0), (120, 160), (100, 330), (112, 430)], False)
    a.brush(S, [7, 6, 5], (34, 30, 14)); a.brush(S + (1.5, 0), [2.5, 2, 2], (150, 140, 60))
    foliage(a, [(110, 408, 42, 26)], 30, LEAF_GOLD, 2, 1.6, droop=.7, heart=0)
    kit.halo_glow(a, 112, 480, 104, (255, 190, 90), .85)
    kit.blossom(a, 112, 430, 92, 90, glow=1.0)
    a.dot(112, 474, 26, (255, 236, 180), .85, blur=13)
    return a, dict(light=[112, 474])


# ------------------------------------------------------------------ small plants

def tuft(k):
    a = Art(220, 170); blades(a, 110, 158, [90, 124, 76][k], [34, 26, 44][k], 5 + k, [LEAF_GOLD, LEAF_GREEN, LEAF_RUST][k], 1.1); return a, dict(foot=156)


def fern_(k):
    a = Art(420, 300); fern(a, 210, 286, [210, 170][k], 3 + k, [LEAF_GREEN, LEAF_GOLD][k], [9, 7][k]); return a, dict(foot=284)


def bush(k):
    """A thicket: leaves in shadow behind, broad-leaved plants in the light in front. One green, one gold."""
    a = Art(640, 420); P = [LEAF_GREEN, LEAF_GOLD][k]
    foliage(a, [(320, 250, 160, 104), (190, 316, 124, 76), (456, 312, 128, 80)], 27, P, k + 2, .85, bright=.70)
    for i, (x, h, n) in enumerate(((160, 150, 9), (480, 158, 9), (320, 190, 11), (92, 112, 8), (556, 116, 8), (236, 128, 9), (402, 132, 9))): plant(a, x, 398, h, n, 20 + i + k * 9, P, bright=[.80, .84, .98, 1.0, 1.05, 1.0, 1.12][i])
    return a, dict(foot=396)


def tree(kind):
    """A whole tree with a round crown on a bent trunk, as it is seen from some way off."""
    w, h = 1200, 1300; pal = {"a": LEAF_GREEN, "b": LEAF_GOLD, "c": LEAF_RUST}[kind]; r = np.random.default_rng(ord(kind)); s = {"a": 1, "b": -1, "c": 1}[kind]; c = w / 2; L = Layer(w, h)
    for k, (dx, q) in enumerate(((-190, 66), (180, 70), (-90, 80), (100, 84))): L.tube([(c + dx * .12, h - 300), (c + dx * .34, h - 130), (c + dx * .8, h - 46), (c + dx * 1.35, h - 6)], [q * .8, q, q * .6, q * .2], BARK, 60 + k, 9, .5, plates=.7)
    T = (c + s * 20, h - 640)
    for k, (dx, dy, q) in enumerate(((-300, -190, 66), (310, -210, 62), (-120, -330, 58), (150, -340, 54), (-400, -40, 40), (410, -60, 40))): L.tube([(T[0] - s * 6, T[1] + 90), (T[0] + dx * .35, T[1] - 10 + dy * .3), (T[0] + dx * .8, T[1] + dy * .8), (T[0] + dx, T[1] + dy)], [q * 1.1, q, q * .6, q * .25], BARK, 70 + k, 8, .3, plates=.7)
    L.tube([(c - s * 30, h + 10), (c - s * 60, h - 260), (c + s * 46, h - 470), T, (T[0] + s * 10, T[1] - 180)], [190, 134, 116, 104, 60], BARK, ord(kind) + 3, 14, .35)
    a = G_.small_bark(L.brushed(length=30, width=7), [(c - s * 30, h + 10), (c - s * 60, h - 260), (c + s * 46, h - 470), T, (T[0] + s * 10, T[1] - 180)], [190, 134, 116, 104, 60], (.14, .42), ord(kind), 13); back = Art(w, h)
    B = [(c - 330, 500, 200, 130), (c + 330, 490, 206, 134), (c - 190, 330, 220, 150), (c + 190, 316, 226, 154), (c, 210, 240, 150), (c - 20, 430, 230, 120), (c - 470, 620, 110, 74), (c + 474, 610, 112, 76)]
    foliage(back, [(x, y + 40, rx * .95, ry * .95) for x, y, rx, ry in B], 30, pal, 5, .7, bright=.52); back.over(a); foliage(back, B, 30, pal, 7, .85, heart=.55)
    foliage(back, [(x + 34 + r.normal(0, 24), y - ry * .52, rx * .66, ry * .42) for x, y, rx, ry in B], 29, pal, 9, .9, bright=1.22, heart=0)
    return back, dict(foot=h - 22)


def ridge(k):
    """Far hills with a fringe of round trees, almost one tone: air does the rest."""
    r = np.random.default_rng(k + 40); w, h = 2400, 760; a = Art(w, h); X = np.linspace(0, w, 60); e = np.minimum(X, w - X) / 420
    for lay, (base, amp, C) in enumerate(((330, 150, (104, 112, 74)), (440, 100, (82, 92, 52)), (540, 60, (62, 72, 36)))):
        Y = h - (h - base) * step(-.05, 1.0, e) ** .7 * (1 if lay == 0 else .92) + amp * (noise(X / 430 + k * 3 + lay * 7, np.full(60, k + lay * 2.2), 1) - .5); S = np.c_[X, Y]; a.fill(np.r_[S, [(w, h), (0, h)]], C)
        for i in range(150 - lay * 20):
            q = r.uniform(120, w - 120); y = float(np.interp(q, X, Y)); s = r.uniform(16, 42) * (1 + lay * .35)
            for j in range(7): a.fill(spline([(q + math.cos(t) * s * r.uniform(.7, 1.1) + r.normal(0, s * .5), y - s * .35 + math.sin(t) * s * r.uniform(.5, .85)) for t in np.linspace(0, 6.283, 7)[:-1]], n=5), np.array(C) * r.uniform(.86, 1.22) + np.array([10, 7, -2]) * r.random(), .85)
    a.px[:] = (a.px * (step(0, 260, np.arange(w, dtype=float)) * (1 - step(w - 260, w - 1, np.arange(w, dtype=float))))[None, :, None]).astype(np.uint8); touch(a, 0, 0, w, h, 1.6, .7, k, .3); return a, dict(foot=h - 20)


def sapling():
    a = Art(420, 620); rng = np.random.default_rng(6)
    S = spline([(200, 612), (212, 420), (190, 240), (226, 60)], False)
    a.brush(S, [15, 10, 7, 3], (52, 30, 18)); a.brush(S + (2.5, 0), [4, 3, 2, 1], (170, 108, 56))
    foliage(a, [(226, 90, 96, 60), (120, 190, 90, 48), (300, 230, 92, 48), (130, 330, 74, 38), (286, 380, 62, 34)], 34, LEAF_GREEN, 8, 1.1, heart=0)
    return a, dict(foot=606)


def shrooms(k):
    a = Art(520, 300); a.c.translate(100, 80)
    if k: mushrooms(a, 160, 178, 62, 9, 4, cap=((34, 58, 52), (78, 128, 104), (196, 236, 190)), glow=(130, 214, 170))
    else: mushrooms(a, 160, 178, 60, 9, 2)
    return a, dict(foot=256)


def speck(k):
    a = Art(64, 64)
    if k == 0: foliage(a, [(32, 32, 1, 1)], 52, LEAF_GOLD, 1, 300, droop=0, heart=0, bright=1.3)
    a = Art(64, 64) if k else Art(64, 64)
    if k == 0:
        a.c.translate(6, 32); a.c.scale(52, 36); a.c.drawPath(kit.skia.Path(__import__("painterly")._LEAF), paint((214, 170, 60))); a.c.drawPath(__import__("painterly")._VEIN, paint((120, 78, 24), stroke=.05))
    else: a.c.translate(8, 32); a.c.scale(48, 44); a.c.drawPath(__import__("painterly")._LEAF, paint((255, 238, 196)))
    return a, {}


# ------------------------------------------------------------------ the Mahua, relit

def mahua():
    """The great tree. Same limbs, same place: now living wood in gouache, with the old marks painted on it in cream, broad leaves, and flowers that hang like lamps."""
    import mahua as M
    K = .6; w, h = round(M.W * K), round(M.H * K); T = lambda p: [((x + M.OX) * K, (y + M.OY) * K) for x, y, *_ in p]; tw, tips = M.skeleton(); L = Layer(w, h)
    for k, (p, q) in enumerate(tw): L.tube(T(p), [v * K for v in q], BARK, k, 6, .12, plates=.6)
    for k, (p, q, _) in enumerate(M.RIBBONS): L.tube(T(p), [v * K * 1.06 for v in q], BARK_RED if k % 2 else BARK, k * 3, 17, .20, plates=.9)
    for k, (dx, r_) in enumerate(((-620, 60), (-400, 84), (430, 84), (640, 62))): c = (1320 + M.OX) * K; L.tube([(c + dx * .3, h - 190), (c + dx * .55, h - 92), (c + dx * .85, h - 44), (c + dx * 1.12, h - 14)], [r_, r_, r_ * .6, r_ * .2], BARK, 90 + k, 10, .5, plates=.8)
    wood = L.brushed(length=30, width=6.5); r = np.random.default_rng(6); CR = (246, 222, 180)
    marks = Art(w, h)                                                                    # waves and dots, laid across each limb: decoration, no stated meaning
    for k, (p, q, _) in enumerate(M.RIBBONS):
        S = resample(spline(T(p), False), 4); n = normals(S); W_ = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(q)), q) * K * .5
        for t0, rows in ((.33, 5), (.66, 3)):
            i0 = int(len(S) * t0) + (k % 3) * 3
            for j in range(rows):
                P = []
                for u in np.linspace(-.80, .80, 15): i = int(np.clip(i0 + j * 6.2 + 1.9 * math.sin(u * 6.5 + k), 0, len(S) - 1)); P.append(S[i] + n[i] * u * W_[i])
                if j % 2 == 0: marks.brush(spline(P, False, 5), [4, 7, 6, 7.5, 4], CR, .95)
                else: [marks.dot(x, y, r.uniform(3.8, 5.6), CR, .95) for x, y in P[::2]]
    front = np.zeros((h, w), np.float32); lum = wood.px[..., :3].astype(np.float32).mean(-1); shade = np.clip(ndi.gaussian_filter(lum, 5) / 70, .50, 1.10)[..., None]; g = np.clip(.62 + .5 * noise(*np.mgrid[0:h, 0:w][::-1].astype(np.float32) / 9, 3), 0, 1)[..., None]
    A = marks.px[..., 3:4] / 255.0 * g * (wood.px[..., 3:4] > 200); wood.px[..., :3] = np.clip(wood.px[..., :3] * (1 - A) + marks.px[..., :3] / np.maximum(marks.px[..., 3:4] / 255.0, .01) * shade * A, 0, wood.px[..., 3:4])
    out = {"mahua_wood": wood}; P = np.array([t[0] for t in tips]); P = (P + (M.OX, M.OY)) * K
    c = Art(w, h); foliage(c, [(x * .94 + 52 + r.normal(0, 26), y + r.normal(0, 26), r.uniform(110, 160), r.uniform(80, 116)) for x, y in P], 26, LEAF_GREEN, 3, .85, bright=.84); foliage(c, [(x + 24, y - 34, 74, 46) for x, y in P if x > 560], 24, LEAF_GOLD, 4, .8, heart=0); out["mahua_crown"] = c
    lv, dry, fl = Art(w, h), Art(w, h), Art(w, h)
    for i, ((x, y), (_, g_)) in enumerate(zip(P, tips)):
        for k in range(9): one_leaf(lv, x, y, r.uniform(66, 104), g_ + (k - 4) * 36 + r.uniform(-14, 14), ramp(np.array(np.clip(.30 + .30 * r.random() + (x - 500) / 2600 - (y - 480) / 2400, 0, 1)), *(LEAF_GREEN if r.random() < .55 else LEAF_GOLD)), r.uniform(.34, .46), r.uniform(-.14, .16))
        for k in range(3 if i % 2 else 0): one_leaf(dry, x, y, r.uniform(52, 82), 90 + r.uniform(-50, 50), ramp(np.array(r.uniform(.25, .60)), *LEAF_RUST), .40, r.uniform(-.2, .2))
        m = [3, 0, 2, 4, 0, 2, 1][i % 7]
        for k in range(m):
            u = k - (m - 1) / 2; fx, fy = x + u * 34 + r.normal(0, 4), y + 34 + abs(u) * -6 + r.uniform(0, 44); fl.brush(spline([(x, y), ((x + fx) / 2 + u * 4, (y + fy) / 2 - 6), (fx, fy)], False), [4.5, 3.4], (86, 56, 26)); kit.blossom(fl, fx, fy, r.uniform(50, 68), 90 - u * 13, glow=.45, seed=i + k)
    touch(lv, 0, 0, w, h, .8, 1.0, 2); touch(fl, 0, 0, w, h, .5, .8, 3, .25); out |= {"mahua_leaves": lv, "mahua_leaves_dry": dry, "mahua_flowers": fl}
    return out, dict(foot=M.GROUND * K - 6)


JOBS = {**{f"trunk_{k}_plain": (trunk, k, False) for k in "abc"}, "ground": (ground,), "trunk_a": (trunk, "a"), "trunk_b": (trunk, "b"), "trunk_c": (trunk, "c"), "canopy_a": (canopy, "a"), "canopy_b": (canopy, "b"), "canopy_c": (canopy, "c"), "bough": (bough,), "fallen_log": (fallen_log,), "stump": (stump,),
        "root_arch": (root_arch,), "seed_lamp": (seed_lamp,), "mahua": (mahua,), "tuft_0": (tuft, 0), "tuft_1": (tuft, 1), "tuft_2": (tuft, 2), "fern_0": (fern_, 0), "fern_1": (fern_, 1), "bush_0": (bush, 0), "bush_1": (bush, 1), "sapling": (sapling,), "mushrooms_0": (shrooms, 0), "mushrooms_1": (shrooms, 1),
        "tree_a": (tree, "a"), "tree_b": (tree, "b"), "tree_c": (tree, "c"), "ridge_0": (ridge, 0), "ridge_1": (ridge, 1),
        "leaf": (speck, 0), "petal": (speck, 1)}


def run(name):
    fn, *k = JOBS[name]
    art, info = fn(*k)
    res = {}
    for n, a in (art.items() if isinstance(art, dict) else {name: art}.items()):
        tiles = [(n, a)]
        if name == "ground":                                                       # three tiles: keeps every texture under 2048 wide
            tiles = []
            for i in range(3):
                t = Art(2048, a.h); t.px[:] = a.px[:, i * 2048:(i + 1) * 2048]; tiles.append((f"ground_{i}", t))
        for m, t in tiles:
            t.save(f"{OUT}/{m}.webp", quality=90); res[m] = dict(size=[t.w, t.h], **info)
    return res


SOFT = {"far": (3.4, 3, ("trunk_a", "trunk_b", "trunk_c", "canopy_a", "canopy_b", "bush_0", "tree_a", "tree_b", "ridge_0", "ridge_1")),
        "mid": (1.5, 2, ("trunk_a", "trunk_b", "trunk_c", "canopy_a", "canopy_b", "canopy_c", "bush_0", "bush_1", "fern_0", "tree_a", "tree_b", "tree_c")),
        "soft": (6.0, 3, ("trunk_a", "trunk_b", "trunk_c", "bough", "bush_0", "fern_0", "tuft_0", "tuft_1"))}


def soften(job):
    """Lens blur, baked: small pictures for what is far away or against the lens."""
    from PIL import Image
    tag, sigma, k, name = job
    q = np.asarray(Image.open(f"{OUT}/{name}{'_plain' if name.startswith('trunk') else ''}.webp").convert("RGBA").convert("RGBa"), np.float32)
    m = 24 * k                                                                     # room for the blur to spread
    q = np.pad(q, ((m, m), (m, m), (0, 0)))
    q = np.dstack([ndi.gaussian_filter(q[..., c], sigma) for c in range(4)])
    h, w = (q.shape[0] // k) * k, (q.shape[1] // k) * k
    q = q[:h, :w].reshape(h // k, k, w // k, k, 4).mean((1, 3))
    Image.fromarray(np.clip(q + .5, 0, 255).astype(np.uint8), "RGBa").convert("RGBA").save(f"{OUT}/{name}_{tag}.webp", quality=88, method=4)
    return f"{name}_{tag}", dict(of=name, k=k, margin=m)


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""
    os.makedirs(OUT, exist_ok=True)
    book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, sorted((j for j in JOBS if want in j), key=lambda j: j not in ("ground", "root_arch", "mahua")), chunksize=1): book.update(r)
        for n, v in p.imap_unordered(soften, [(t, s, k, n) for t, (s, k, names) in SOFT.items() for n in names if want in n]): book[n] = v
    G = resample(ground_line(), 24)
    S = resample(spline(LOG, False), 24)
    w = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), LOG_W)
    top = np.c_[S[:, 0], S[:, 1] - w * .47]
    at = lambda x: float(np.interp(x, G[:, 0], G[:, 1])) + 8                          # both ends dive under the path, so she can simply walk on
    top = resample(np.r_[[[670, at(670)]], top[top[:, 0] > 800][:-4], [[2010, at(2010)]]], 24)
    book["lines"] = dict(ground=np.round(G, 1).tolist(), log=np.round(top, 1).tolist())
    json.dump(book, open(f"{OUT}/pieces.json", "w"))
    print(len(book), "entries")
