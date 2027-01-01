"""
The girl in her cream dress, with a long braid (0.87, the lead's three reference sheets). Face, hands, brushes and mixed colours are those she always had (heroine.py, wanderer.py,
angles.py); new are the dress, her bare legs, the braid, the patterned scarf and what it becomes when it opens. Everything that bends is painted laid out straight: the game bends it
(game/src/puppet.gd, docs/characters/MOVING.md).
    python3 art/studio/maiden.py look out.png
"""
import sys
import wanderer as W_
import angles as V
from wanderer import *
from wanderer import _HEAD, _q
import heroine as Q_

CREAM = (238, 214, 172); RUST = (176, 44, 28); CORD = (150, 40, 24); SASH = (122, 66, 34); WHITE = (252, 232, 200)
RAMP[CREAM] = [(150, 106, 72), (206, 168, 120), (236, 210, 164), (248, 230, 192), (255, 246, 222)]
RAMP[SASH] = [(44, 22, 12), (84, 44, 22), (122, 66, 34), (160, 94, 50), (226, 156, 90)]
V.Q_.head_tie = lambda s: None; V.tie_view = lambda s, yaw: None; V.Q_.head_bun = lambda s: None          # her hair goes back into the braid now


def hem_pattern(l, line, k=1.0, seed=1):
    """Red stitching that goes round: a band, a row of small diamonds and dots. line(d): the line d px above the edge."""
    paint_dabs(l, line(13 * k), 9 * k, RUST, seed); lozenges(l, line(40 * k), 22 * k, 20 * k, RUST, seed + 1)
    Q = resample(line(40 * k), 31 * k)
    for x, y in Q[::1]: l.dot(x, y - 21 * k, 2.9 * k, RUST, .9)
    paint_dabs(l, line(72 * k), 5 * k, RUST, seed + 2, .05)


# ------------------------------------------------------------------ dress

def torso(a, yaw=0):
    X, v, front = 668, abs(yaw), yaw > 0
    SIDE = [(660, 546), (712, 560), (738, 612), (740, 684), (733, 750), (730, 832), (668, 838), (608, 832), (604, 756), (595, 690), (594, 616), (612, 566)]
    HALF = [(X - 4, 546), (X + 44, 556), (X + 76, 596), (X + 79, 672), (X + 71, 750), (X + 69, 832), (X, 838), (X - 69, 832), (X - 71, 756), (X - 79, 680), (X - 82, 606), (X - 52, 556)]
    FULL = [(X, 546), (X + 40, 552), (X + 84, 580), (X + 86, 640), (X + 77, 730), (X + 73, 832), (X, 838), (X - 73, 832), (X - 77, 730), (X - 86, 640), (X - 84, 580), (X - 40, 552)]
    P = V._of(yaw, SIDE, HALF, FULL)

    def pat(l, f):
        for k, w in ((-34, 12), (4, 9), (36, 11)): l.brush(spline([(X + k * .7, 640), (X + k, 720), (X + k * .7, 820)], False), [2, w, 5], (164, 118, 80), .42, blur=3)
        if front or v == 0:
            s = 0 if v == 90 else (1 - v / 90) * 26; l.brush(spline([(X + s, 600), (X + s + 3, 690), (X + s, 772)], False), [5, 5, 4], RUST, .85)
            for y in range(628, 770, 24): lozenges(l, np.array([(X + s - 12, y), (X + s + 14, y)]), 11, 10, RUST, y)
    gouache(a, spline(P), CREAM, 64, pat, seed=5, soft=True)


def skirt(a, yaw=0):
    """Full, in soft folds. Painted hanging: the game lets it swing, lifts it over her knees and blows it out."""
    X = 668; c = math.cos(math.radians(yaw)); t = min(1, abs(yaw) / 45)
    SIDE = [(599, 800), (668, 810), (737, 800), (778, 900), (826, 1046), (736, 1074), (652, 1066), (572, 1076), (494, 1042), (556, 900)]; TURNED = [(X - 72, 800), (X, 810), (X + 72, 800), (X + 112, 904), (X + 160, 1042), (X + 80, 1072), (X, 1079), (X - 80, 1072), (X - 160, 1042), (X - 112, 904)]
    M = [tuple(np.array(u) * (1 - t) + np.array(w) * t) for u, w in zip(SIDE, TURNED)]; P = spline([(*q, 1) if i in (0, 2, 4, 8) else q for i, q in enumerate(M)]); H = M[8:3:-1]
    lo = lambda d: spline([(x + (X - x) * .0009 * d, y - d) for x, y in H], False)

    def pat(l, f):
        for i, (x0, x1) in enumerate(((-48, -118), (-26, -62), (-4, -10), (20, 50), (46, 112))):
            l.brush(spline([(X + x0, 824), (X + (x0 + x1) / 2, 940), (X + x1, 1074)], False), [2, 15, 30], (160, 112, 74), .50, blur=4); l.brush(spline([(X + x0 + 13, 830), (X + (x0 + x1) / 2 + 20, 940), (X + x1 + 28, 1070)], False), [2, 10, 20], (255, 248, 226), .55, blur=4)
        hem_pattern(l, lo, 1.0, 7)
    gouache(a, P, CREAM, 84, pat, seed=7, along=90, size=1.1, soft=True)
    B = spline([(X - 72, 800), (X, 816), (X + 72, 800)], False); over(a, stroke_poly(B, [30, 33, 30]), SASH, 16, seed=9, along=3, size=.8)
    if a.mode != "ink":
        for d, cc in ((-8, CORD), (9, CORD)): a.brush(spline([(X - 69, 801 + d), (X, 816 + d), (X + 69, 801 + d)], False), [4, 5, 4], cc, .9)


def wrap(a, yaw=0):
    if yaw == 0: W_.wrap(a)
    else: V.wrap_turned(a, yaw)
    if a.mode == "ink": return
    for x, y in ((604, 582), (634, 592), (664, 598), (694, 604), (722, 608)): a.dot(x if yaw == 0 else 668 + (x - 664) * 1.1, y + (0 if yaw == 0 else 2), 3.4, WHITE, .92)


# ------------------------------------------------------------------ limbs, laid out straight: the line through their joints runs down at x = 120

ARM = (60.0, 232.6, 424.0)               # shoulder, elbow, wrist
LEG = (60.0, 350.0, 628.0)               # hip, knee, ankle


def arm(a):
    s, e, w = ARM; x = 120
    gouache(a, spline([(x - 24, s), (x - 25, s + 90), (x - 22, e - 14), (x - 23, e + 26), (x - 21, e + 90), (x - 14, w - 8), (x - 12, w + 12), (x, w + 20), (x + 12, w + 12), (x + 14, w - 8), (x + 20, e + 90), (x + 22, e + 26), (x + 21, e - 12), (x + 24, s + 90), (x + 24, s)]), SKIN, 24, seed=20, soft=True)
    if a.mode != "ink": [paint_dabs(a, spline([(x - 15 - i, w - 22 - 15 * i), (x, w - 17 - 15 * i), (x + 15 + i, w - 22 - 15 * i)], False), 7.5, c, i) for i, c in enumerate((RUST, GOLDEN, RUST))]
    P = spline([(x - 31, s + 6), (x - 20, s - 27), (x + 4, s - 33), (x + 26, s - 22), (x + 33, s + 10), (x + 37, s + 88, 1), (x, s + 97), (x - 37, s + 88, 1)])

    def pat(l, f): at = lambda y, k=36: spline([(x - k, y), (x, y + 8), (x + k, y)], False); paint_dabs(l, at(s + 80), 7, RUST, 3); lozenges(l, at(s + 60), 14, 13, RUST, 4); paint_dabs(l, at(s + 42, 34), 3.5, RUST, 5); l.brush(spline([(x + 6, s - 10), (x + 10, s + 40), (x + 14, s + 84)], False), [2, 9, 5], (164, 118, 80), .5, blur=3)
    gouache(a, P, CREAM, 33, pat, seed=21, along=86, soft=True)


def leg(a):
    h, k, n = LEG; x = 120
    gouache(a, spline([(x - 46, h - 20), (x - 48, h + 60), (x - 42, h + 180), (x - 34, k - 30), (x - 32, k + 14), (x - 37, k + 70), (x - 35, k + 120), (x - 24, k + 200), (x - 18, n - 20), (x - 17, n + 10), (x, n + 20), (x + 17, n + 10), (x + 16, n - 24), (x + 20, k + 190), (x + 25, k + 100), (x + 29, k + 36), (x + 34, k), (x + 33, k - 34), (x + 42, h + 180), (x + 48, h + 60), (x + 46, h - 20), (x, h - 44)]), SKIN, 42, seed=2, soft=True)
    if a.mode == "ink": return
    a.brush(spline([(x + 8, k - 20), (x + 22, k - 2), (x + 10, k + 18)], False), [1.5, 6, 1.5], (150, 70, 34), .40, blur=2.5); a.brush(spline([(x + 6, k - 12), (x + 13, k), (x + 6, k + 9)], False), [2, 9, 2], (255, 214, 150), .55, blur=3)


def foot(a, yaw=0):
    """Bare, with a thin ring of beads at the ankle. Bound at (642, 1424)."""
    if yaw == 0:
        keep = W_.paint_dabs; W_.paint_dabs = lambda *k, **q: None; W_.foot(a, False); W_.paint_dabs = keep
    else: keep = V.paint_dabs; V.paint_dabs = lambda *k, **q: None; V.foot_turned(a, yaw); V.paint_dabs = keep
    if a.mode != "ink":
        for i, (x, y) in enumerate(((622, 1424), (630, 1429), (639, 1431), (648, 1430), (656, 1426), (663, 1420))): a.dot(x, y, 4.6, GOLDEN if i % 2 else RUST)


def hand(a, kind):
    """At the wrist (120, 60), fingers down. fist: round the staff. open: spread a little."""
    x, w = 120, 60
    if kind == "fist":
        gouache(a, spline([(x - 13, w - 12), (x - 22, w + 10), (x - 27, w + 34), (x - 20, w + 54), (x + 4, w + 60), (x + 25, w + 48), (x + 27, w + 22), (x + 16, w), (x + 12, w - 12), (x, w - 18)]), SKIN, 20, seed=24, soft=True)
        if a.mode == "ink": return
        for d in (-11, 1, 13): a.brush(spline([(x + d, w + 26), (x + d + 1, w + 42), (x + d, w + 55)], False), [1.6, 3, 2], UMBER, .7)
        over(a, spline([(x + 18, w + 2), (x + 33, w + 20), (x + 31, w + 38), (x + 18, w + 36), (x + 9, w + 18)]), SKIN, 9, seed=25, soft=True, contour=2.2); return
    gouache(a, spline([(x - 12, w - 12), (x - 19, w + 12), (x - 21, w + 36), (x - 17, w + 66), (x - 9, w + 80), (x - 3, w + 70), (x, w + 86), (x + 7, w + 84), (x + 9, w + 66), (x + 15, w + 72), (x + 19, w + 62), (x + 18, w + 34), (x + 15, w + 10), (x + 11, w - 12), (x, w - 18)]), SKIN, 17, seed=26, soft=True)
    over(a, spline([(x + 12, w + 8), (x + 29, w + 24), (x + 34, w + 42), (x + 26, w + 44), (x + 13, w + 30)]), SKIN, 8, seed=27, soft=True, contour=2)
    if a.mode != "ink": [a.brush(spline([(x + d, w + 46), (x + d * 1.1, w + 68)], False), [1.4, 2.6], UMBER, .55) for d in (-9, 1)]


# ------------------------------------------------------------------ braid, scarf: laid out straight to the right from x = 40, middle at y = 100

BRAID = 470.0


def braid(a):
    L, n = BRAID, 9; f = lambda u: 33 * (1 - .46 * u) * (1 if u > .04 else .9); H = [(20, 10, 7), (34, 19, 12), (56, 31, 19), (86, 48, 27), (164, 98, 50)]
    tip = spline([(40 + L * .84, 84), (40 + L * .93, 80), (40 + L * 1.03, 90), (40 + L * 1.09, 112, 1), (40 + L * 1.0, 118), (40 + L * .90, 120), (40 + L * .84, 114)]); gouache(a, tip, H, 16, seed=3, along=8)
    for i in range(n - 1, -1, -1):
        for q in (1, -1):
            u = (i + (.5 if q > 0 else 0)) / n * .84; x = 40 + L * u; w = f(u); l = L * .84 / n * 1.5
            P = spline([(x - 2, 100 + q * w * .96), (x + l * .36, 100 + q * w * 1.03), (x + l, 100 + q * w * .15), (x + l * .94, 100 - q * w * .34), (x + l * .5, 100 - q * w * .30), (x + 4, 100 + q * w * .28)]); gouache(a, P, H, 17, seed=10 + i * 2 + (q > 0), along=-q * 34, size=.7)
            if a.mode != "ink":
                for k in (.30, .55, .78): a.brush(spline([(x + l * .10, 100 + q * w * k), (x + l * .5, 100 + q * w * k * .75), (x + l * .86, 100 + q * w * (k * .5 - .22))], False), [.8, 2.6, .8], (176, 104, 54) if k == .55 else (12, 7, 5), .62)
    for u, w in ((.0, 27), (.83, 21)):
        x = 40 + L * u; gouache(a, spline([(x - 9, 100 - w), (x + 11, 100 - w * 1.06), (x + 14, 100), (x + 11, 100 + w * 1.06), (x - 9, 100 + w), (x - 13, 100)]), SHAWL, 15, seed=40 + int(u * 9), along=88, size=.6)
        if a.mode != "ink": [a.brush(spline([(x + d, 100 - w), (x + d + 3, 100), (x + d, 100 + w)], False), [2, 3, 2], (112, 14, 14), .6) for d in (-3, 5)]


def motifs(l, x0, x1, y0, y1, cols, rows, seed=0, k=1.0):
    """White on red, drawn by hand: stems with leaves, and dots round them, every one a little different. No sign of anything: only marks that belong to her cloth."""
    r = np.random.default_rng(seed)
    for i in range(cols):
        for j in range(rows):
            x, y = x0 + (x1 - x0) * (i + .5 + .5 * (j % 2) * (rows > 1)) / (cols + .5 * (rows > 1)), y0 + (y1 - y0) * (j + .5) / rows; s = k * r.uniform(.85, 1.15); t = r.uniform(-.5, .5) + (math.pi if (i + j) % 2 else 0); u = np.array([math.cos(t), math.sin(t)]); m = np.array([-u[1], u[0]]); o = np.array([x, y])
            l.brush(spline([tuple(o - u * 26 * s), tuple(o + m * 5 * s), tuple(o + u * 28 * s)], False), [2.2 * s, 3.4 * s, 1.6 * s], WHITE, .95)
            for d, q in ((-14, 1), (-4, -1), (8, 1), (18, -1)):
                b = o + u * d * s; e = b + u * 13 * s + m * q * 15 * s; c = (b + e) / 2; n = np.array([-(e - b)[1], (e - b)[0]]) / 19 * 4.6; l.fill(spline([tuple(b), tuple(c + n), tuple(e), tuple(c - n)]), WHITE, .95)
            for d, q in ((-26, 12), (30, 9), (2, 26), (0, -26)): z = o + u * d * s + m * q * s; l.dot(*z, 2.7 * s, WHITE, .9)


SCARF_L, SCARF_W = 760.0, 62.0


def scarf(a):
    """The end that flies behind her: narrow at her neck, full in the middle, fringed."""
    L = SCARF_L; f = lambda u: SCARF_W * np.interp(u, [0, .10, .30, .62, 1], [.42, .62, .95, 1.0, .90]); U = np.linspace(0, 1, 15); x = lambda u: 40 + L * u
    for i in range(11): y = 100 + (i - 5) * 10.3; a.brush(np.array([(x(1) - 4, y), (x(1) + 20 + 7 * (i % 2), y + 2)]), [8, 4] if a.mode == "ink" else [6, 3.4], UMBER if a.mode == "ink" else (WHITE if i % 3 == 1 else (196, 36, 22)))
    P = [(x(u), 100 - f(u)) for u in U] + [(x(u), 100 + f(u)) for u in U[::-1]]

    def pat(l, f_):
        for v, c, w in ((.52, (122, 14, 16), 20), (-.10, (128, 16, 16), 15), (-.58, (240, 88, 48), 17), (.22, (238, 84, 48), 13)): l.brush(spline([(x(u), 100 + f(u) * (v + .10 * math.sin(u * 9 + v * 7))) for u in U], False), [4, w, w * 1.2, w], c, .55, blur=5)
        for q in (-1, 1): l.brush(spline([(x(u), 100 + q * (f(u) - 9)) for u in U], False), [2.5, 3.6, 3.6], WHITE, .95); [l.dot(x(u), 100 + q * (f(u) - 18), 2.4, WHITE, .9) for u in np.linspace(.06, .97, 46)]
        motifs(l, x(.10), x(.84), 100 - SCARF_W * .48, 100 + SCARF_W * .48, 7, 1, 3, .98)
        for u, w in ((.875, 5), (.905, 3), (.965, 4)): l.brush(np.array([(x(u), 100 - f(u)), (x(u), 100 + f(u))]), [w, w], WHITE, .95)
        lozenges(l, np.array([(x(.936), 100 - f(.93) + 6), (x(.936), 100 + f(.93) - 6)]), 15, 15, WHITE, 5)
    gouache(a, P, SHAWL, 40, pat, seed=12, along=0, rim=.7)


SAIL = (1260, 560)


def sail(a):
    """The same cloth, open: what the wind fills above her. Flat as on a table; light and fold come from the game."""
    w, h = SAIL; P = [(20, 20, 1), (w - 20, 20, 1), (w - 20, h - 20, 1), (20, h - 20, 1)]

    def pat(l, f):
        r = np.random.default_rng(8)
        for i in range(26): y = r.uniform(30, h - 30); x = r.uniform(20, w - 300); l.brush(spline([(x, y), (x + 160, y + r.normal(0, 9)), (x + 320, y + r.normal(0, 14))], False), [3, r.uniform(9, 22), 3], [(150, 20, 18), (236, 76, 44), (214, 44, 28)][i % 3], .30, blur=4)
        box = lambda d: np.array([(d, d), (w - d, d), (w - d, h - d), (d, h - d), (d, d)], float)
        for d, t in ((36, 5), (48, 3), (92, 3), (102, 5)):
            B = box(d)
            for p, q in zip(B, B[1:]): l.brush(np.array([p, (p + q) / 2, q]), [t, t, t], WHITE, .95)
        B = box(70)
        for p, q in zip(B, B[1:]): lozenges(l, np.array([p, q]), 26, 26, WHITE, 4)
        motifs(l, 120, w - 120, 122, h - 122, 9, 3, 5, 1.42)
    gouache(a, P, SHAWL, 30, pat, seed=14, along=0, rim=.2, contour=0)


def painted(fn, w=400, h=700, modes=("ink", "fill"), dx=0, dy=0):
    a = Art(w, h); a.c.translate(dx, dy)
    for m in modes: a.mode = m; a.c.save(); fn(a); a.c.restore()
    a.mode = None; return varnish(a)


if __name__ == "__main__":
    o = Art(2600, 1500); o.c.drawPaint(paint((96, 104, 84)))
    for i, y in enumerate((0, 45, 90, -45)):
        k = {0: 0, 45: 45, 90: 90, -45: -45}[y]
        for fn in ((lambda a: torso(a, k)), (lambda a: skirt(a, k)), (lambda a: W_.neck(a)), (lambda a: wrap(a, k)), (lambda a: W_.head(a) if k == 0 else V.head_turned(a, k))): o.over(painted(fn, 1000, 1200), i * 400 - 360, -130)
    for i, (fn, w, h) in enumerate(((arm, 240, 480), (leg, 240, 680), (lambda a: hand(a, "fist"), 240, 180), (lambda a: hand(a, "open"), 240, 180))): o.over(painted(fn, w, h), 1640 + i * 220, 20)
    o.over(painted(lambda a: foot(a), 800, 1520), 1500, -700); o.over(painted(braid, 640, 200), 40, 1000); o.over(painted(scarf, 880, 200), 40, 1200); o.over(painted(sail, *SAIL), 1120, 880); o.save(sys.argv[2], scale=.7)
