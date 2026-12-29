"""
The painted village of the opening.     python3 art/studio/village.py [name-filter]

Built from sources, listed in docs/VILLAGE_RESEARCH.md: hand-plastered mud walls, khappara tiles, low doors, the double sloping
roof with a grain loft (patan), white raised clay relief (nohdora), digna geometry, wall pictures of animals and trees
(bhittichitra), bamboo fences, Mahua flowers drying at home. The infill marks are our own plain dots, dashes and lines:
no living artist's signature pattern is imitated, and nothing here shows a deity or a rite.
"""
import json, os, sys, math
from multiprocessing import Pool
from painterly import *
import kit
from kit import CREAM, INK, RED, RUST, MUSTARD, OCHRE, TEAL, TERRA, LEAF, MOSS, IVORY
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = f"{ROOT}/game/assets/environment/village"
WHITE = (244, 236, 214); GERU = (158, 58, 36); RAMRAJ = (220, 168, 62); SOOT = (44, 34, 30); LEAFG = (70, 118, 62); INDIGO = (38, 74, 104)
RG = np.random.default_rng


def plaster(a, P, c, seed, rough=1.0):
    """Mud wall smoothed by hand: overlapping arcs of the palm."""
    P = np.asarray(P, float); a.fill(P, c); r = RG(seed); x0, y0 = P.min(0); x1, y1 = P.max(0)
    b = Art(a.w, a.h); area = (x1 - x0) * (y1 - y0)
    for _ in range(int(area / 230 * rough)):
        x, y, s = r.uniform(x0, x1), r.uniform(y0, y1), r.uniform(12, 34); t = r.uniform(-.5, .5); k = r.normal(0, 13)
        b.brush(np.array([[x - s, y + s * .25 + t * 9], [x, y - s * .12], [x + s, y + s * .25 - t * 9]]), [2, r.uniform(5, 10), 2], tuple(np.clip(np.array(c) + k + np.array([4, 1, -3]) * r.normal(), 0, 255)), .34)
    for _ in range(int(area / 2600)): x, y = r.uniform(x0, x1), r.uniform(y0, y1); b.brush(np.array([[x, y], [x + r.normal(0, 9), y + r.normal(0, 4)]]), [1.2, 1], (210, 176, 112), .5)      # straw in the mud
    m = Art(a.w, a.h); m.fill(P, (255, 255, 255)); b.px[:] = (b.px * (m.px[..., 3:4] / 255.0)).astype(np.uint8); a.over(b)


def shade(a, P, top=.0, bottom=.35, c=(40, 18, 10)):
    P = np.asarray(P, float); m = Art(a.w, a.h); m.fill(P, (255, 255, 255)); y0, y1 = P[:, 1].min(), P[:, 1].max(); g = np.clip((np.arange(a.h) - y0) / max(1, y1 - y0), 0, 1)
    k = (top + (bottom - top) * g)[:, None] * (m.px[..., 3] / 255.0); a.px[..., :3] = (a.px[..., :3] * (1 - k[..., None]) + np.array(c) * k[..., None] * (a.px[..., 3:4] / 255.0)).astype(np.uint8)


def tiles(a, x0, x1, y0, y1, slope, seed):
    """Khappara: rows of half-round country tiles, laid by hand, no two alike."""
    r = RG(seed); rows = max(3, int((y1 - y0) / 16)); a.fill(np.array([[x0 + slope, y0 - 10], [x1 - slope, y0 - 10], [x1 + 4, y1 + 8], [x0 - 4, y1 + 8]]), (58, 27, 17))
    for i in range(rows):
        v = i / (rows - 1); y = y0 + (y1 - y0) * v; a0, a1 = x0 + slope * (1 - v), x1 - slope * (1 - v); n = int((a1 - a0) / 21)
        a.fill(np.array([[a0, y - 12], [a1, y - 12], [a1, y + 12], [a0, y + 12]]), (48, 22, 14))
        for k in range(n):
            x = a0 + (k + .5) * (a1 - a0) / n + r.normal(0, 1.2); q = r.uniform(.62, 1.12); sag = 4 * math.sin(k * .35 + i); w = (a1 - a0) / n * .56
            base = np.array(ramp(np.array(np.clip(.42 + .28 * q - .5 + r.normal(0, .10) + .18 * v, 0, 1)), (70, 30, 18), (134, 62, 34), (182, 96, 54), (214, 138, 86)))
            a.fill(spline([(x - w, y - 11 + sag), (x - w * .8, y + 11 + sag, 1), (x, y + 15 + sag), (x + w * .8, y + 11 + sag, 1), (x + w, y - 11 + sag), (x, y - 15 + sag)], True, 5), base * .72)
            a.brush(np.array([[x - w * .1, y - 11 + sag], [x + w * .1, y + 11 + sag]]), [w * .9, w * 1.1], base, .95); a.brush(np.array([[x + w * .3, y - 8 + sag], [x + w * .36, y + 8 + sag]]), [2, 3], np.clip(base * 1.35, 0, 255), .6)
            if r.random() < .05: a.brush(np.array([[x - w, y + 6 + sag], [x + w, y + 9 + sag]]), [3, 5], (92, 104, 44), .7)


# ------------------------------------------------------------------ wall pictures: our own plain marks inside clear shapes

def fillmarks(l, P, c, kind, seed=0, step=10):
    P = np.asarray(P, float); r = RG(seed); x0, y0 = P.min(0); x1, y1 = P.max(0); path = kit.to_path(P)
    l.c.save(); l.c.clipPath(path, True)
    if kind == "dots":
        for i, y in enumerate(np.arange(y0, y1, step)):
            for x in np.arange(x0 + (i % 2) * step / 2, x1, step): l.dot(x + r.normal(0, .5), y + r.normal(0, .5), step * .19, c, .95)
    elif kind == "dash":
        for i, y in enumerate(np.arange(y0, y1, step)):
            for x in np.arange(x0 + (i % 2) * step * .8, x1, step * 1.6): l.brush(np.array([[x, y], [x + step * .8, y + r.normal(0, .8)]]), [1.8, 2.2], c, .95)
    elif kind == "chain":
        for i, y in enumerate(np.arange(y0, y1, step)):
            for x in np.arange(x0 + (i % 2) * step / 2, x1, step): l.dot(x, y, step * .30, c, .95) if i % 2 else l.line(np.array([(x + step * .32 * math.cos(t), y + step * .32 * math.sin(t)) for t in np.linspace(0, 6.283, 9)]), c, 1.7, .95)
    else:
        for q in np.arange(x0 - (y1 - y0), x1, step): l.line(np.array([[q, y1], [q + (y1 - y0) * .8, y0]]), c, 1.8, .95)
    l.c.restore()


def figure(a, P, base, c, kind, seed=0, step=10, edge=WHITE, w=3.4):
    a.fill(np.asarray(P), base); fillmarks(a, P, c, kind, seed, step); a.line(np.asarray(P), edge, w, closed=True)


def T(P, x, y, s, flip=False): P = np.asarray(P, float)[:, :2]; return np.c_[x + P[:, 0] * s * (-1 if flip else 1), y + P[:, 1] * s]


def vine(a, x, y0, y1, seed=0):
    """Raised clay: a stem with paired leaves and a flower on top."""
    S = spline([(x, y0), (x + 6, (y0 + y1) / 2), (x, y1 + 12)], False); nohdora(a, S, 6)
    for j, v in enumerate(np.linspace(.12, .86, max(3, int((y0 - y1) / 26)))):
        yy = y0 + (y1 - y0) * v
        for q in (-1, 1): P = spline([(x + 3, yy), (x + q * 13, yy - 13), (x + q * 22, yy - 9), (x + q * 13, yy - 1)]); a.fill(P + (2, 4), (60, 28, 16), .4); a.fill(P, WHITE); a.fill((P - P.mean(0)) * .45 + P.mean(0), (GERU, RAMRAJ)[j % 2])
    rosette(a, x, y1, 11)


def rosette(a, x, y, q, n=8):
    for t in range(n): c = (x + q * 1.05 * math.cos(t * 6.283 / n), y + q * 1.05 * math.sin(t * 6.283 / n)); a.dot(c[0] + 2, c[1] + 4, q * .42, (60, 28, 16), .4); a.dot(*c, q * .42, WHITE)
    a.dot(x, y, q * .62, GERU); a.dot(x, y, q * .30, RAMRAJ)


def sprig_(a, x, y, h, c=LEAFG, seed=0):
    S = spline([(x, y), (x + h * .05, y - h * .5), (x - h * .03, y - h)], False); a.line(S, SOOT, 2.6)
    for j in range(4, len(S) - 1, 4):
        for q in (-1, 1): P = kit.stroke_poly(np.array([S[j], S[j] + (q * h * .16, -h * .07), S[j] + (q * h * .30, -h * .17)]), [1, h * .07, 1]); a.fill(P, c); a.line(P, WHITE, 1.2, closed=True)
    a.dot(S[-1][0], S[-1][1] - 3, h * .06 + 2, RAMRAJ); a.dot(S[-1][0], S[-1][1] - 3, h * .03 + 1, GERU)


def deer(a, x, y, s, base=GERU, c=WHITE, kind="dots", flip=False, seed=0):
    S = lambda p: T(spline(p), x, y, s, flip); L = lambda p, w=5, k=base: a.line(T(spline(p, False), x, y, s, flip), k, w * s)
    for lx in (-44, -30, 34, 48): L([(lx, -46), (lx + 5, -24), (lx + 1, 0)], 7)
    figure(a, S([(-62, -66), (-30, -86), (20, -82), (52, -92), (60, -62), (30, -42), (-30, -40), (-58, -48)]), base, c, kind, seed, 9 * max(s, .7), w=2.6 * max(s, .8))
    figure(a, S([(44, -86), (58, -120), (70, -148), (96, -138), (108, -128), (86, -122), (72, -96), (60, -72)]), base, c, "dash", seed, 9 * max(s, .7), w=2.6 * max(s, .8))
    for p in ([(74, -146), (66, -176), (46, -196)], [(70, -166), (84, -188), (82, -206)], [(80, -146), (92, -170), (116, -186)], [(92, -168), (92, -190)]): L(p, 3.4, WHITE)
    a.dot(*T([(84, -136)], x, y, s, flip)[0], 3 * s, WHITE)


def bird(a, x, y, s, base=INDIGO, c=RAMRAJ, flip=False, tail=True, seed=0):
    S = lambda p: T(spline(p), x, y, s, flip); 
    if tail:
        for k in range(6): p = S([(-24, -10), (-70 - k * 5, -30 + k * 17), (-98, -36 + k * 20), (-66, -16 + k * 14)]); a.fill(p, mix_(base, LEAFG, k / 6)); a.line(p, WHITE, 1.8, closed=True); a.dot(*T([(-88, -30 + k * 19)], x, y, s, flip)[0], 4.4 * s, c)
    figure(a, S([(-30, -8), (-6, -32), (24, -30), (34, -58), (48, -64), (58, -54), (48, -44), (44, -10), (18, 8), (-12, 6)]), base, c, "chain", seed, 9 * max(s, .7), w=2.4)
    a.fill(T([(57, -58), (72, -53), (57, -49)], x, y, s, flip), RAMRAJ); a.dot(*T([(48, -56)], x, y, s, flip)[0], 2.8 * s, WHITE)
    for lx in (6, 18): a.line(T([(lx, 4), (lx + 2, 24)], x, y, s, flip), base, 2.6 * s)


def fish(a, x, y, s, base=TEAL, c=WHITE, flip=False, seed=0):
    S = lambda p: T(spline(p), x, y, s, flip); figure(a, S([(-52, 0), (-20, -22), (22, -20), (50, 0), (22, 18), (-20, 20)]), base, c, "chain", seed, 11 * max(s, .7), w=2.6); figure(a, S([(-48, 0), (-78, -22), (-70, 0), (-78, 22)]), RAMRAJ, base, "dash", seed, 7, w=2.2); a.dot(*T([(34, -4)], x, y, s, flip)[0], 3 * s, WHITE)


def tree(a, x, y, h, base=GERU, leaf_=LEAFG, seed=0, flowers=True):
    """A painted tree: trunk of parted lines, leaves set in pairs, flowers at the tips."""
    r = RG(seed); W = h * .10
    a.fill(kit.stroke_poly(spline([(x, y), (x - W * .3, y - h * .3), (x, y - h * .5)], False), np.linspace(W * 1.5, W * .7, 30)[: len(spline([(x, y), (x - W * .3, y - h * .3), (x, y - h * .5)], False))]), base)
    for k in range(-3, 4):
        tip = (x + k * h * .15, y - h * (.98 - .055 * k * k)); B = spline([(x, y - h * .36), (x + k * h * .05, y - h * .6), tip], False); a.fill(kit.stroke_poly(B, np.linspace(W * .55, 3, len(B))), base); a.line(B, WHITE, 1.6, .9)
        for j in range(6, len(B) - 1, 3):
            t = B[min(j + 1, len(B) - 1)] - B[j - 1]; t = t / max(1e-6, np.linalg.norm(t)); n = np.array([-t[1], t[0]])
            for s in (-1, 1): q = B[j] + (n * s * .85 + t * .5) * h * .055; P = kit.stroke_poly(np.array([B[j], (B[j] + q) / 2, q]), [1.5, h * .026, 1]); a.fill(P, leaf_ if (j + s) % 3 else RAMRAJ); a.line(P, WHITE, 1.1, .85, closed=True)
        if flowers:
            for d in (-1, 0, 1): a.dot(tip[0] + d * h * .028, tip[1] - (4 if d == 0 else 0), h * .017, WHITE); a.dot(tip[0] + d * h * .028, tip[1] - (4 if d == 0 else 0) - h * .012, h * .008, RED)
    for v in np.linspace(.03, .33, 7): a.dot(x, y - h * v, 3.4, WHITE)


def digna(a, x0, x1, y, h, seed=0, cs=(GERU, WHITE, RAMRAJ, SOOT)):
    """A band of digna: lines, triangles and steps, as painted along walls and floors."""
    a.fill(np.array([[x0, y], [x1, y], [x1, y + h], [x0, y + h]]), cs[0]); r = RG(seed); k = seed % 3; n = max(1, round((x1 - x0) / (h * .95))); s = (x1 - x0) / n
    for yy in (y + h * .07, y + h * .93): a.line(np.array([[x0, yy], [x1, yy]]), cs[1], h * .055)
    for i in range(n):
        x = x0 + (i + .5) * s; m = y + h * .5
        if k == 0:
            a.fill(np.array([[x - s * .42, y + h * .82], [x, y + h * .20], [x + s * .42, y + h * .82]]), cs[1]); a.fill(np.array([[x - s * .24, y + h * .74], [x, y + h * .40], [x + s * .24, y + h * .74]]), cs[2] if i % 2 else cs[3])
        elif k == 1:
            for q, c in ((.44, cs[1]), (.31, cs[3]), (.20, cs[2]), (.08, cs[1])): a.fill(np.array([[x - s * q, m], [x, m - h * q * .82], [x + s * q, m], [x, m + h * q * .82]]), c)
        else:
            for q in (.40, .27, .14): a.line(np.array([[x - s * q, y + h * .82], [x - s * q, m - h * q * .7], [x + s * q, m - h * q * .7], [x + s * q, y + h * .82]]), cs[1] if q != .27 else cs[2], h * .055)


def nohdora(a, P, w=9, dots=None):
    """A raised line of white clay on the wall, with its small shadow."""
    a.line(np.asarray(P) + (2.4, 4.2), (60, 28, 16), w, .42); a.line(np.asarray(P), (224, 208, 176), w); a.line(np.asarray(P) + (-.8, -1.6), WHITE, w * .5)


mix_ = lambda p, q, t: tuple(p[i] + (q[i] - p[i]) * t for i in range(3))


def house(k):
    """Three homes. Two pictures each: the house, and the paint on it (which can fade)."""
    W, H = [(1080, 780), (900, 770), (1240, 790)][k]; a, b = Art(W, H), Art(W, H); g = H - 40; L, R = 90, W - 90; wall = [(206, 142, 84), (222, 196, 150), (190, 118, 70)][k]
    eave, top = g - 262, g - 262
    # plinth, then the wall
    plaster(a, [(L - 34, g), (R + 34, g), (R + 26, g - 40), (L - 26, g - 40)], (128, 78, 50), 5 + k); plaster(a, [(L, g - 38), (R, g - 38), (R - 6, eave - 6), (L + 6, eave - 6)], wall, 9 + k)
    up = eave - 176                                                                  # the loft (patan) between the two slopes
    plaster(a, [(L + 130, eave - 60), (R - 130, eave - 60), (R - 134, up - 30), (L + 134, up - 30)], mix_(wall, (120, 70, 44), .18), 20 + k)
    for x in (W * .5 - 90, W * .5 + 90): a.fill(np.array([[x - 17, up + 18], [x + 17, up + 18], [x + 17, up + 48], [x - 17, up + 48]]), (34, 18, 12)); [a.brush(np.array([[x + q, up + 16], [x + q, up + 50]]), [4, 4], (132, 88, 48)) for q in (-12, -4, 4, 12)]
    tiles(a, L + 110, R - 110, up - 118, up + 2, 86, 30 + k); a.brush(np.array([[L + 190, up - 126], [R - 190, up - 128]]), [22, 24], (150, 78, 46)); a.brush(np.array([[L + 196, up - 131], [R - 200, up - 133]]), [6, 7], (206, 134, 86), .8)
    # doors are low; the frame is worked wood
    doors = [[W * .5], [W * .36], [W * .30, W * .74]][k]
    for x in doors:
        a.fill(np.array([[x - 58, g - 38], [x + 58, g - 38], [x + 55, g - 206], [x - 55, g - 206]]), (70, 38, 22)); a.fill(np.array([[x - 44, g - 38], [x + 44, g - 38], [x + 42, g - 194], [x - 42, g - 194]]), (26, 14, 10))
        leaf_ = np.array([[x - 44, g - 38], [x - 8, g - 38], [x - 10, g - 190], [x - 42, g - 194]]); a.fill(leaf_, (112, 62, 32)); [a.brush(np.array([[x - 40 + q * 9, g - 42], [x - 39 + q * 8.4, g - 188]]), [2, 2], (72, 38, 20), .8) for q in range(4)]
        for q in range(9): a.dot(x - 52 + q * 13, g - 200, 3, (206, 160, 90))
    # verandah: posts and the lower slope
    for x in np.linspace(L - 6, R + 6, 4 + k % 2 + (k == 2)): 
        if all(abs(x - d) > 74 for d in doors): S = spline([(x, g - 36), (x + 3, g - 150), (x - 2, eave + 2)], False); a.fill(kit.stroke_poly(S, np.full(len(S), 19.0)), (84, 48, 28)); a.brush(S + (4, 0), [5, 5], (162, 104, 58), .7); a.brush(np.array([[x - 2, eave + 20], [x - 26, eave + 2]]), [9, 8], (84, 48, 28)); a.brush(np.array([[x - 2, eave + 20], [x + 24, eave + 2]]), [9, 8], (100, 58, 33))
    shade(a, [(L, g - 38), (R, g - 38), (R, eave), (L, eave)], .50, .0)
    tiles(a, L - 66, R + 66, eave - 96, eave + 26, 96, 40 + k)
    for x in np.arange(L - 50, R + 60, 34): a.brush(np.array([[x, eave + 34], [x, eave + 46]]), [9, 8], (74, 42, 24))                 # rafter ends
    # ---- the paint
    digna(b, L + 4, R - 4, g - 84, 46, k); [b.fill(np.array([[x - 60, g - 90], [x + 60, g - 90], [x + 60, g - 30], [x - 60, g - 30]]), (0, 0, 0), 1) for x in ()]
    for i, (x0, x1) in enumerate(zip([L] + [d + 58 for d in doors], [d - 58 for d in doors] + [R])):
        c, w = (x0 + x1) / 2, x1 - x0
        if w < 120: continue
        base = g - 90; r = RG(k * 10 + i)
        if k == 0: items = [("tree", 0, 156), ("deer", -96, .56), ("bird", 96, .58), ("deer2", 168, .42), ("bird2", -176, .46)]
        elif k == 1: items = [("ros", 0, 34), ("deer", -96, .56), ("deer2", 96, .56), ("bird", -182, .46), ("bird2", 182, .46)]
        else: items = [("tree", 0, 150), ("fish", -84, .56), ("fish2", 84, .56), ("deer", -170, .5), ("deer2", 170, .5)]
        for n_, q, z in items:
            X = c + q
            if abs(q) + 50 > w / 2: continue
            if n_ == "tree": tree(b, X, base, z, (GERU, INDIGO, GERU)[(k + i) % 3], LEAFG, i)
            elif n_ == "ros": [rosette(b, X, base - 76, v, m) for v, m in ((44, 18), (30, 14), (15, 8))]; [sprig_(b, X + u, base, 44, LEAFG) for u in (-26, 26)]
            elif n_[:4] == "deer": deer(b, X, base, z, (GERU, SOOT, (186, 84, 44))[(i + len(n_)) % 3], WHITE, ("dots", "dash", "slant")[(i + k) % 3], n_ == "deer2", i)
            elif n_[:4] == "bird": bird(b, X, base - 26 - (30 if n_ == "bird2" else 0), z, (INDIGO, GERU, TEAL)[(i + k) % 3], RAMRAJ, q > 0, True, i)
            else: [fish(b, X, base - 30 - u * 48, z, (TEAL, INDIGO, GERU)[(u + i) % 3], WHITE, (q > 0) ^ bool(u % 2), u) for u in range(3)]
        for x in np.arange(x0 + 34, x1 - 30, 46): sprig_(b, x + r.normal(0, 4), base, r.uniform(26, 44), (LEAFG, (104, 138, 62), GERU)[int(r.integers(3))])
        for x in np.arange(x0 + 26, x1 - 20, 23): b.dot(x, g - 232, 5, (WHITE, RAMRAJ, GERU)[int(x / 23) % 3])
        b.line(np.array([[x0 + 14, g - 222], [x1 - 14, g - 222]]), WHITE, 3)
        for q in (-1, 1):
            if w > 150: vine(b, c + q * (w / 2 - 26), g - 92, g - 200, i)
    for d in doors:                                                                  # relief round each door
        nohdora(b, spline([(d - 72, g - 40, 1), (d - 72, g - 214, 1), (d + 72, g - 214, 1), (d + 72, g - 40)], False, 8), 8)
        for q in range(7): b.dot(d - 60 + q * 20, g - 226, 5, RAMRAJ if q % 2 else WHITE)
    digna(b, L + 138, R - 138, eave - 126, 26, (k + 1) % 3)                          # and on the wall of the loft
    for x in np.arange(L + 168, R - 160, 74):
        if abs(abs(x - W * .5) - 90) > 34: rosette(b, x, up + 28, 11)
    digna(b, L - 22, R + 22, g - 32, 22, 0, (WHITE, GERU, SOOT, RAMRAJ))              # along the plinth
    m = Art(W, H); [m.fill(np.array([[d - 56, g - 36], [d + 56, g - 36], [d + 54, g - 207], [d - 54, g - 207]]), (255, 255, 255)) for d in doors]; b.px[:] = (b.px * (1 - m.px[..., 3:4] / 255.0)).astype(np.uint8)
    n = noise(np.arange(W)[None] / 6 + np.zeros((H, 1)), np.arange(H)[:, None] / 6 + np.zeros((1, W)), 1); b.px[:] = (b.px * np.clip(.72 + .5 * n, .5, 1)[..., None]).astype(np.uint8)       # pigment on rough clay
    return {f"house_{k}": a, f"house_{k}_art": b}, dict(foot=g + 4, doors=[float(d - W / 2) for d in doors])


def worn_wall():
    """The same wall, long after: plaster come away in patches, cracks, the green of many rains, and what is left of the pigment."""
    W, H = 2200, 1100; a, info = None, {}; r = RG(91); a = Art(W, H); plaster(a, [(0, 0), (W, 0), (W, H), (0, H)], (150, 104, 70), 78, .9); digna(a, 0, W, H - 128, 92, 1); digna(a, 0, W, H - 34, 34, 0, (SOOT, WHITE, RAMRAJ, GERU))
    from PIL import Image
    for n, k in (("tree", .20), ("deer", .15), ("people", .13), ("birds", .12)):          # a ghost of every painting, nearly washed away
        g = np.asarray(Image.open(f"{os.path.dirname(os.path.abspath(__file__))}/../../game/assets/environment/village/mural_{n}.webp").convert("RGBA").resize((W, H)), np.float32); m = (g[..., 3:] / 255) * k * np.clip(ndi.zoom(r.random((12, 23)), (H / 12, W / 23), order=1)[:H, :W, None] * 1.9 - .35, 0, 1); a.px[..., :3] = (a.px[..., :3] * (1 - m) + g[..., :3] * m).astype(np.uint8)
    b = Art(W, H); yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)                        # where the plaster fell, ragged, the older mud shows, with a pale broken edge
    f = noise(xx / 330 + 7, yy / 240 + 3, 1) * .60 + noise(xx / 90 + 2, yy / 74 + 9, 2) * .28 + noise(xx / 22, yy / 20, 3) * .12; f += .10 * np.abs(yy / H - .5) + .05 * np.abs(xx / W - .5); cut = float(np.quantile(f, .875)); gone = step(cut, cut + .006, f)[..., None]; rim = (step(cut - .016, cut - .004, f) - step(cut, cut + .006, f))[..., None].clip(0, 1); lit = np.gradient(f, axis=0)[..., None] < 0
    old = np.array((108, 72, 48)) * (.78 + .44 * noise(xx / 17, yy / 9, 4))[..., None]; hollow = 1 - .35 * (step(cut, cut + .03, f) - step(cut + .03, cut + .07, f)).clip(0, 1)[..., None]; px = a.px[..., :3].astype(np.float32); px = px * (1 - gone) + old * hollow * gone; px = px * (1 - rim * .7) + np.where(lit, np.array((214, 172, 124)), np.array((60, 36, 24))) * rim * .7; a.px[..., :3] = px.clip(0, 255).astype(np.uint8)
    for _ in range(9):                                                                 # cracks: long, thin, wandering down
        x, y, t = r.uniform(0, W), r.uniform(0, H * .35), r.uniform(1.2, 1.9); Q = [(x, y)]
        for q in range(int(r.integers(14, 34))): t = float(np.clip(t + r.normal(0, .28), .7, 2.4)); n = r.uniform(12, 30); x += math.cos(t) * n; y += math.sin(t) * n; Q.append((x, y))
        b.brush(np.array(Q) + np.array([2, 1.5]), [2, 2, .8], (206, 160, 112), .35); b.brush(np.array(Q), [2.6, 2.2, .7], (48, 28, 18), .7)
    for _ in range(90): x = r.uniform(0, W); n = r.uniform(60, 420); b.brush(np.array([[x, 0], [x + r.normal(0, 6), n * .5], [x + r.normal(0, 9), n]]), [r.uniform(8, 30), 16, 3], (74, 84, 44) if r.random() < .6 else (52, 38, 30), .17)      # the rains
    for _ in range(260): x = r.uniform(0, W); y = H - abs(r.normal(0, 90)); b.brush(np.array([[x, y], [x + r.normal(0, 10), y - 18]]), [7, 3], (86, 98, 42), .35)
    a.over(b); shade(a, [(0, 0), (W, 0), (W, H), (0, H)], .34, .20); return {"mural_worn": a}, {}


def mural():
    """The great wall painting the opening starts on. The wall, then four paintings that arrive one after another."""
    W, H = 2200, 1100; wall = Art(W, H); plaster(wall, [(0, 0), (W, 0), (W, H), (0, H)], (196, 126, 74), 77, .9); digna(wall, 0, W, H - 128, 92, 1); digna(wall, 0, W, H - 34, 34, 0, (SOOT, WHITE, RAMRAJ, GERU)); shade(wall, [(0, 0), (W, 0), (W, H), (0, H)], .30, .06)
    t = Art(W, H); x, y = 1100, 950                                                  # the tree
    r = RG(4)
    for k in range(-5, 6):
        B = spline([(x + k * 16, y), (x + k * 7, y - 190), (x + k * 26, y - 400), (x + k * 92 + (30 if k > 0 else -30), y - 560 - (5 - abs(k)) * 44)], False); a_ = (GERU, SOOT, (186, 84, 44))[k % 3]
        t.fill(kit.stroke_poly(B, np.linspace(30, 9, len(B))), a_); kit.dots_on(t, B, 15, 3.6, WHITE if k % 2 else RAMRAJ, RG(k + 9))
        for j in range(12 + (k * 3) % 7, len(B), 6):
            d = B[min(j + 1, len(B) - 1)] - B[j - 1]; d = d / max(1e-6, np.linalg.norm(d)); n = np.array([-d[1], d[0]])
            for s in (-1, 1): q = B[j] + (n * s * .9 + d * .45) * r.uniform(46, 84); P = kit.stroke_poly(spline([B[j], (B[j] + q) / 2 + d * 7, q], False, 6), [2, 11, 21, 25, 22, 16, 9, 5, 3, 2, 1, 1][:len(spline([B[j], (B[j] + q) / 2 + d * 7, q], False, 6))]); figure(t, P, (LEAFG, (104, 138, 62), RAMRAJ)[(j + s) % 3], WHITE if (j + s) % 3 else SOOT, "slant", j, 8, w=2)
        for q in range(3): e = B[-1] + (q * 26 - 26, 14 + 12 * (q != 1)); kit.blossom(t, e[0], e[1] - 16, 44, 90, glow=0)
    for q in range(5): bird(t, 760 + q * 172, (330, 250, 420, 250, 330)[q], .62, (GERU, INDIGO, TEAL, GERU, INDIGO)[q], RAMRAJ, q > 2, True, q)
    d = Art(W, H); digna(d, 0, W, 0, 62, 2); [d.dot(x, 78, 5, (WHITE, RAMRAJ, GERU)[int(x / 26) % 3]) for x in range(13, W, 26)]
    [sprig_(d, x, 952, 70 + 60 * ((x // 70) % 3), (LEAFG, (104, 138, 62), GERU)[(x // 70) % 3]) for x in range(40, W, 70) if abs(x - 1100) > 120]
    deer(d, 560, 950, 2.1, GERU, WHITE, "dots", False, 1); deer(d, 250, 952, 1.45, SOOT, RAMRAJ, "dash", False, 2); deer(d, 1690, 950, 1.9, (188, 92, 44), WHITE, "slant", True, 3)
    b = Art(W, H); [bird(b, *q) for q in ((330, 330, 1.5, INDIGO, RAMRAJ, False, True, 1), (1840, 300, 1.5, TEAL, WHITE, True, True, 2), (1980, 560, 1.15, GERU, WHITE, True, True, 3), (150, 600, 1.0, LEAFG, WHITE, False, True, 4))]
    f = Art(W, H); [fish(f, 100 + k * 300, 1010 - (k % 2) * 0 - 640 * 0, .9, (TEAL, INDIGO)[k % 2], WHITE, bool(k % 2), k) for k in ()]
    [fish(f, 860 + (k % 5) * 120, 716 + (k // 5) * 60 + 14 * math.sin(k), .62, (TEAL, INDIGO, GERU)[k % 3], WHITE, k // 5 == 1, k) for k in (0, 4, 5, 9)]
    for (cx, cy, s) in ((1100, 128, 1.0),):                                          # a sun of dots, as decoration
        for q, n, c in ((26, 1, RAMRAJ), (44, 16, WHITE), (60, 22, RAMRAJ), (76, 30, GERU), (92, 36, WHITE)):
            if n == 1: f.dot(cx, cy, q, c); continue
            for j in range(n): f.dot(cx + q * math.cos(j * 6.283 / n), cy + q * math.sin(j * 6.283 / n), 5, c)
    for (cx, w_) in ((430, 1), (1790, -1)):                                          # women carrying baskets, in the wall's own flat manner
        for j in range(3):
            X, Y, s = cx + j * 92 * w_, 500 + j * 10, 1.25; fl = w_ < 0
            figure(f, T(spline([(-16, 0), (16, 0), (12, -40), (20, -66), (-6, -70), (-18, -40)]), X, Y, s, fl), (GERU, INDIGO, LEAFG)[j], WHITE, ("dots", "dash", "slant")[j], j, 8, w=2.2); f.dot(X + 4 * w_ * s, Y - 84 * s, 12 * s, SOOT); f.line(T([(4, -64), (22, -84), (16, -104)], X, Y, s, fl), SOOT, 5 * s); figure(f, T(spline([(-22, -100), (28, -100), (18, -118), (-12, -118)]), X, Y, s, fl), RAMRAJ, SOOT, "dash", j, 7, w=2)
            [f.dot(X + (q * 9 - 14) * s * (1 if not fl else -1), Y - 122 * s, 5, WHITE) for q in range(4)]
    n = noise(np.arange(W)[None] / 7 + np.zeros((H, 1)), np.arange(H)[:, None] / 7 + np.zeros((1, W)), 1)
    for l in (t, d, b, f): l.px[:] = (l.px * np.clip(.76 + .45 * n, .55, 1)[..., None]).astype(np.uint8)
    return {"mural_wall": wall, "mural_tree": t, "mural_deer": d, "mural_birds": b, "mural_people": f}, {}


# ------------------------------------------------------------------ people: drawn like the Traveller, plainly dressed, at their own work

def person(a, x, g, cloth, border, skin=(150, 88, 52), kind="woman", legs=(0, 0), arm=0.0, load=None, bend=0.0, h=1.0, flip=False, hair=(24, 18, 18)):
    """Side view, facing right, feet at g. arm: angle of the near arm (0 down, -1.5 forward, -2.9 up)."""
    a.c.save(); a.c.translate(x, g); a.c.scale(-h if flip else h, h); hip = np.array([0, -104.0]); R_ = lambda v, t: np.array([v[0] * math.cos(t) - v[1] * math.sin(t), v[0] * math.sin(t) + v[1] * math.cos(t)])
    U = lambda px, py: tuple(hip + R_(np.array([px, py + 104.0]), bend)); ps = lambda l: spline([U(*p) for p in l])
    man = kind in ("man", "elder", "boy")
    for i, d in enumerate((legs[1], legs[0])):                                       # legs
        c = mix_(skin, (40, 24, 18), .3 if i == 0 else 0); S = spline([(0 + (4 if i else -4), -100), (d * .45 + 5, -52), (d, -8)], False); a.fill(kit.stroke_poly(S, np.linspace(21, 12, len(S))), c); a.line(kit.stroke_poly(S, np.linspace(21, 12, len(S))), INK, 2.6, closed=True); a.fill(spline([(d - 9, -10), (d + 8, -12), (d + 22, -2), (d - 8, 0)]), c); a.line(spline([(d - 9, -10), (d + 8, -12), (d + 22, -2), (d - 8, 0)]), INK, 2.4, closed=True)
        if not man: a.dot(d + 1, -15, 4, (226, 222, 206))
    far = kit.stroke_poly(spline([U(2, -168), U(20 - 26 * math.sin(arm * .4), -138), U(34, -118)], False), 11 * np.ones(29)[:len(spline([U(2, -168), U(20, -138), U(34, -118)], False))])
    # cloth
    sk = [(-26, -112), (20, -112), (24 + max(legs) * .5, -58 if man else -40), (10 + max(legs) * .3, -50 if man else -30), (-16 + min(legs) * .4, -50 if man else -30), (-30 + min(legs) * .4, -62 if man else -44)]
    kit.shape(a, spline(sk), WHITE if man else cloth, (lambda l, f: [l.line(np.array([[-50, y], [60, y + 3]]), border, 3) for y in ((-58, -64) if man else (-44, -52, -58))] + ([] if man else [l.dot(-40 + (q % 9) * 11 + (q // 9 % 2) * 5, -70 - (q // 9) * 11, 2.2, border) for q in range(36)])), volume=18, light=.5, ink=3, seed=1)
    kit.shape(a, ps([(-24, -108), (22, -108), (20, -142), (14, -174), (-12, -176), (-24, -146)]), (skin if man and kind != "elder" else cloth if not man else WHITE), None if man else (lambda l, f: [l.line(spline([U(-22, -112), U(2, -146), U(14, -176)], False) + (q * 5, 0), border, 3) for q in (0, 1, 2)]), volume=18, light=.5, ink=3, seed=2)
    if man: a.fill(kit.stroke_poly(spline([U(-20, -120), U(-4, -150), U(12, -176)], False), np.full(29, 13.0)[:len(spline([U(-20, -120), U(-4, -150), U(12, -176)], False))]), cloth)
    n = U(4, -178); a.brush(np.array([n, U(6, -194)]), [13, 12], skin)
    hd = U(9, -210); P = np.array([(hd[0] + 19 * math.cos(t) * (1 + .05 * math.cos(3 * t)), hd[1] + 22 * math.sin(t)) for t in np.linspace(0, 6.283, 26)[:-1]]); P = np.where((np.abs(P - (hd[0] + 19, hd[1] + 3)).sum(1) < 9)[:, None], P + (6, 0), P); kit.shape(a, P, skin, volume=12, light=.5, ink=3, seed=3)
    H_ = lambda l: spline([(hd[0] + q[0], hd[1] + q[1]) for q in l])
    if kind in ("man", "elder"): kit.shape(a, H_([(-23, -4), (-19, -23), (0, -31), (18, -23), (21, -9), (0, -13)]), (232, 222, 200) if kind == "elder" else border, lambda l, f: [l.line(H_([(-24, -8 - q * 7), (0, -17 - q * 7), (22, -11 - q * 6)])[:29], mix_(border, SOOT, .3), 2) for q in range(3)], volume=8, light=.5, ink=2.8, seed=4)
    else:
        a.fill(H_([(-20, 9), (-23, -9), (-12, -24), (7, -25), (17, -14), (0, -11), (-8, 1), (-9, 12)]), hair)
        if kind == "woman": a.fill(H_([(-20, 2), (-36, -4), (-40, 9), (-28, 17), (-17, 12)]), hair); a.dot(hd[0] - 28, hd[1] - 5, 4.4, WHITE); a.dot(hd[0] - 34, hd[1] - 1, 3.6, RED)
    a.dot(hd[0] + 9, hd[1] - 1, 4.2, CREAM); a.dot(hd[0] + 10.4, hd[1] - 1, 2.8, INK); a.brush(np.array([[hd[0] + 4, hd[1] - 9], [hd[0] + 15, hd[1] - 9]]), [2, 2], INK); a.brush(np.array([[hd[0] + 10, hd[1] + 11], [hd[0] + 17, hd[1] + 10]]), [1.8, 1.8], (96, 40, 30))
    if kind == "elder": a.brush(np.array([[hd[0] + 6, hd[1] + 9], [hd[0] + 19, hd[1] + 6]]), [5, 4], (226, 220, 206))
    if not man:
        for q, c in ((0, RAMRAJ), (1, (214, 226, 232)), (2, RAMRAJ)): kit.dots_on(a, spline([U(-9, -181 + q * 6), U(4, -172 + q * 8), U(15, -178 + q * 6)], False), 5.5, 2.1, c, RG(q))       # strings of yellow and bluish-white beads
        a.dot(hd[0] - 4, hd[1] + 9, 3, RAMRAJ)
    # near arm
    s0 = np.array(U(-2, -166)); el = s0 + R_(np.array([0, 36.0]), arm + bend * .3 - .1); ha = el + R_(np.array([0, 34.0]), arm * 1.12 + bend * .3 - .22); A = kit.stroke_poly(spline([s0, el, ha], False), np.linspace(15, 10, len(spline([s0, el, ha], False)))); a.fill(A, skin); a.line(A, INK, 2.6, closed=True); a.dot(*ha, 6.5, skin); 
    for q in (0, 1, 2) if not man else (): v = el + (ha - el) * (.62 + q * .11); a.dot(*v, 5.6 - q * .3, (RED, WHITE, RAMRAJ)[q])
    if load: load(a, hd, ha)
    a.c.restore()


def basket_(full, w=46):
    def f(a, hd, ha, at=None):
        x, y = at or (hd[0] - 2, hd[1] - 26); a.fill(spline([(x - w, y - 22, 1), (x + w, y - 22, 1), (x + w * .68, y + 4), (x - w * .68, y + 4)]), (166, 116, 58)); [a.line(np.array([[x - w * (1 - q * .1), y - 18 + q * 7], [x + w * (1 - q * .1), y - 18 + q * 7]]), (104, 66, 30), 2.4) for q in range(3)]; [a.line(np.array([[x + q * w * .22, y - 21], [x + q * w * .16, y + 3]]), (120, 78, 38), 1.8) for q in range(-4, 5)]
        a.line(np.array([[x - w, y - 22], [x + w, y - 22]]), INK, 3)
        if full: r = RG(3); [(a.dot(x + r.uniform(-w * .85, w * .85), y - 23 - r.uniform(0, 8), 6, (176, 150, 82)), a.dot(x + (q % 9 - 4) * w * .2, y - 25 - (q // 9) * 6, 5.4, (250, 238, 190) if q % 4 else (232, 214, 140))) for q in range(20)]
    return f


def bundle(a, hd, ha): x, y = hd[0] - 4, hd[1] - 24; kit.shape(a, spline([(x - 40, y - 4), (x - 34, y - 38), (x - 4, y - 50), (x + 32, y - 38), (x + 38, y - 4), (x, y + 6)]), (150, 132, 112), lambda l, f: [l.line(np.array([[x - 40, y - 24 + q * 12], [x + 40, y - 30 + q * 12]]), (110, 88, 70), 3) for q in range(2)], volume=16, light=.5, ink=3, seed=2); a.fill(spline([(x - 8, y - 50), (x - 16, y - 64), (x, y - 58), (x + 14, y - 66), (x + 8, y - 50)]), (150, 132, 112))


STEP = [(26, -24), (8, -6), (-22, 26), (-4, 10)]
def sheet(n, w, h, draw): a = Art(w * n, h); [(a.c.save(), a.c.translate(k * w, 0), draw(a, k), a.c.restore()) for k in range(n)]; return a


def people():
    out = {}; w, h = 240, 340; g = h - 14
    P = lambda name, n, f, **k: out.__setitem__(name, (sheet(n, w, h, f), dict(frames=n, foot=g, **k)))
    P("carrier", 4, lambda a, k: person(a, 110, g, (170, 44, 40), RAMRAJ, legs=STEP[k], arm=-2.75, load=basket_(True)))
    P("carrier_b", 4, lambda a, k: person(a, 110, g, (46, 92, 86), WHITE, (134, 78, 46), legs=STEP[k], arm=-2.75, load=basket_(True)))
    P("gatherer", 3, lambda a, k: person(a, 100, g, (206, 138, 44), GERU, legs=(24, -12), arm=(-.55, -.25, -1.1)[k], bend=(1.02, 1.12, .82)[k]))
    P("gatherer_b", 3, lambda a, k: person(a, 100, g, (112, 48, 92), RAMRAJ, (134, 78, 46), legs=(20, -16), arm=(-.35, -.95, -.6)[k], bend=(1.10, .84, 1.0)[k]))
    P("painter", 3, lambda a, k: person(a, 100, g, (40, 82, 116), WHITE, legs=(8, -8), arm=(-1.75, -2.05, -1.45)[k], load=lambda a, hd, ha: (a.brush(np.array([ha, ha + (24, -14)]), [4, 3], (120, 80, 44)), a.dot(*(ha + (26, -15)), 5, GERU))))
    P("elder", 2, lambda a, k: person(a, 100, g, (196, 160, 110), GERU, (128, 78, 50), "elder", legs=(10, -6), arm=-.9 - .05 * k, load=lambda a, hd, ha: a.brush(np.array([ha + (0, -12), (ha[0] + 6, 0)]), [6, 5], (98, 60, 32))))
    P("child", 4, lambda a, k: person(a, 110, g, (226, 118, 48), WHITE, kind="girl" if True else "", legs=[(38, -36), (10, -4), (-32, 38), (0, 12)][k], arm=(-1.2, -.4, .5, -.3)[k], bend=.12, h=.66))
    P("boy", 4, lambda a, k: person(a, 110, g, (60, 120, 84), RAMRAJ, (134, 78, 46), "boy", legs=[(-32, 38), (0, 12), (38, -36), (10, -4)][k], arm=(.5, -.3, -1.2, -.4)[k], bend=.12, h=.70))
    P("leaving", 4, lambda a, k: person(a, 110, g, (118, 82, 80), (176, 166, 150), (126, 80, 56), legs=STEP[k], arm=-2.75, bend=.06, load=bundle))
    P("leaving_man", 4, lambda a, k: person(a, 110, g, (120, 112, 98), (168, 150, 128), (120, 76, 52), "man", legs=STEP[(k + 2) % 4], arm=-.7, bend=.10, load=lambda a, hd, ha: (a.brush(np.array([(ha[0] - 70, ha[1] - 58), (ha[0] + 44, ha[1] - 40)]), [6, 6], (110, 74, 42)), bundle(a, (ha[0] - 66, ha[1] + 8), ha))))
    P("leaving_child", 4, lambda a, k: person(a, 110, g, (128, 104, 86), (170, 160, 146), (126, 80, 56), "girl", legs=[(22, -20), (6, -4), (-18, 22), (0, 8)][k], arm=-1.2, h=.62))
    P("waiting", 1, lambda a, k: person(a, 100, g, (112, 62, 58), (166, 150, 124), legs=(6, -6), arm=-.25, load=lambda a, hd, ha: basket_(False, 34)(a, hd, ha, (ha[0] + 14, ha[1] + 20))))
    return {k: v[0] for k, v in out.items()}, {k: v[1] for k, v in out.items()}


def cow():
    a = Art(420, 280)
    for lx in (96, 124, 262, 288): S = spline([(lx, 160), (lx + 4, 214), (lx, 262)], False); a.fill(kit.stroke_poly(S, np.linspace(28, 15, len(S))), (206, 190, 166)); a.line(kit.stroke_poly(S, np.linspace(28, 15, len(S))), INK, 3, closed=True)
    kit.shape(a, spline([(72, 118), (110, 92), (200, 100), (258, 84), (286, 66), (312, 96), (314, 150), (276, 178), (170, 184), (92, 170)]), (226, 212, 188), lambda l, f: [l.fill(spline([(130, 100), (176, 96), (190, 132), (150, 150), (122, 132)]), (170, 104, 62)), kit.dots_on(l, spline([(240, 110), (276, 120), (300, 148)], False), 11, 3, GERU, RG(1))], volume=34, light=.5, ink=4, seed=1)
    kit.shape(a, spline([(298, 82), (328, 72), (352, 86), (382, 128), (376, 144), (350, 138), (318, 124)]), (226, 212, 188), volume=16, light=.5, ink=4, seed=2)
    for p in ([(322, 74), (318, 48), (338, 30)], [(334, 74), (344, 50), (364, 40)]): S = spline(p, False); a.brush(S, [10, 8, 3], INK); a.brush(S, [6, 4, 1], (196, 90, 50))
    a.fill(spline([(312, 82), (290, 78), (278, 92), (300, 98)]), (206, 186, 160)); a.dot(344, 96, 4.4, INK); a.brush(spline([(74, 122), (58, 160), (62, 204)], False), [7, 5, 9], (150, 120, 92)); kit.dots_on(a, spline([(304, 92), (300, 124), (308, 148)], False), 9, 4, RAMRAJ, RG(2)); return a, dict(foot=264)


def small(k):
    """Things of the courtyard."""
    if k == "pots":
        a = Art(260, 170)
        for x, y, s in ((60, 158, 1.0), (136, 160, 1.25), (206, 158, .85), (100, 98, .7)):
            kit.shape(a, spline([(x - 30 * s, y - 30 * s), (x - 18 * s, y - 60 * s), (x - 14 * s, y - 70 * s, 1), (x + 14 * s, y - 70 * s, 1), (x + 18 * s, y - 60 * s), (x + 30 * s, y - 30 * s), (x + 14 * s, y), (x - 14 * s, y)]), (170, 84, 48), lambda l, f, x=x, y=y, s=s: (l.line(np.array([[x - 40 * s, y - 44 * s], [x + 40 * s, y - 44 * s]]), WHITE, 3), [l.dot(x + q * 10 * s, y - 34 * s, 2.6, WHITE) for q in range(-3, 4)]), volume=20, light=.6, ink=3.4, seed=1); a.fill(spline([(x - 15 * s, y - 70 * s), (x, y - 74 * s), (x + 15 * s, y - 70 * s), (x, y - 66 * s)]), (40, 20, 14))
        return a, dict(foot=162)
    if k == "kothi":                                                                  # clay grain store
        a = Art(240, 330); plaster(a, spline([(34, 316, 1), (206, 316, 1), (196, 110), (150, 66), (90, 66), (44, 110)]), (188, 126, 78), 3); b = Art(240, 330); [nohdora(b, spline([(48, y), (90, y - 16), (120, y), (150, y - 16), (192, y)], False), 7) for y in (150, 250)]; deer(b, 116, 236, .5, GERU, WHITE); digna(b, 40, 200, 272, 30, 0); a.over(b); a.fill(spline([(90, 68), (120, 58), (150, 68), (120, 78)]), (60, 32, 20)); return a, dict(foot=314)
    if k in ("mat", "mat_empty"):                                                     # Mahua flowers drying in the sun
        a = Art(460, 90); P = np.array([[40, 76], [420, 76], [384, 34], [78, 34]]); a.fill(P, (176, 134, 74)); [a.line(np.array([[40 + q * 14.6, 76], [78 + q * 11.8, 34]]), (138, 98, 50), 2) for q in range(27)]; a.line(P, INK, 3, closed=True); r = RG(6)
        if k == "mat":
            for _ in range(430): v = r.random(); x, y = 78 - 38 * v + r.random() * (306 + 74 * v) + 0, 36 + 38 * v; x = min(max(x, 86 - 36 * v), 376 + 36 * v); a.dot(x, y + 2, 5 * (.7 + .4 * v), (150, 112, 54)); a.dot(x, y, 4.4 * (.7 + .4 * v), [(248, 236, 188), (232, 208, 132), (206, 164, 88)][r.integers(3)])
        return a, dict(foot=74)
    if k == "fence":
        a = Art(520, 210); r = RG(2); [a.brush(np.array([[-10, y], [530, y + r.normal(0, 3)]]), [9, 9], (150, 116, 62)) for y in (92, 150)]
        for q in range(27): x = 6 + q * 19.6; t = 40 + r.uniform(0, 30); S = np.array([[x, 200], [x + r.normal(0, 3), t]]); a.brush(S, [13, 11], (66, 46, 24)); a.brush(S, [10, 8], tuple(np.clip(np.array((188, 156, 88)) + r.normal(0, 14), 0, 255))); [a.brush(np.array([[x - 5, y], [x + 5, y]]), [2, 2], (98, 72, 36)) for y in (80, 122, 166)]
        return a, dict(foot=196)
    if k == "cot":                                                                    # a string cot
        a = Art(360, 150)
        for x in (44, 312): a.brush(np.array([[x, 138], [x, 60]]), [13, 11], (92, 54, 30))
        a.brush(np.array([[24, 82], [336, 82]]), [13, 13], (112, 68, 38)); a.fill(np.array([[44, 74], [320, 74], [300, 58], [64, 58]]), (214, 194, 150)); [a.line(np.array([[52 + q * 15, 74], [66 + q * 13.6, 58]]), (156, 130, 86), 2) for q in range(18)]; return a, dict(foot=138)
    if k == "shed":                                                                   # thatch for the cattle
        a = Art(520, 360); [a.brush(np.array([[x, 348], [x + 2, 130]]), [15, 13], (84, 50, 28)) for x in (70, 250, 440)]; r = RG(8); a.fill(spline([(10, 176, 1), (90, 52, 1), (430, 46, 1), (512, 172, 1)]), (150, 112, 56))
        for _ in range(900): x, v = r.uniform(0, 1), r.random(); X = 90 - 78 * v + x * (340 + 160 * v); Y = 50 + 126 * v; a.brush(np.array([[X, Y - 18], [X + (x - .5) * 14, Y + 16]]), [3, 1], [(196, 156, 84), (166, 124, 62), (112, 78, 38)][r.integers(3)], .8)
        return a, dict(foot=346)
    if k == "lamp": a = Art(80, 60); a.fill(spline([(12, 34), (40, 30), (68, 34), (54, 52), (26, 52)]), (150, 76, 44)); a.line(spline([(12, 34), (40, 30), (68, 34), (54, 52), (26, 52)]), INK, 2.4, closed=True); a.dot(58, 24, 6, (255, 214, 110)); a.dot(58, 20, 4, (255, 246, 214)); return a, dict(foot=52)
    a = Art(130 * 2, 100)                                                              # hens
    for q in range(2): X = q * 130; kit.shape(a, spline([(X + 22, 44), (X + 14, 26), (X + 40, 42), (X + 70, 40), (X + 82, 18), (X + 98, 22), (X + 96, 44), (X + 82, 70), (X + 48, 76), (X + 28, 62)]), (190, 88, 44), lambda l, f, X=X: [l.dot(X + 40 + u * 9, 54 + (u % 2) * 8, 2.4, CREAM) for u in range(5)], volume=14, light=.5, ink=3, seed=q); a.fill(spline([(X + 82, 20), (X + 84, 8), (X + 90, 14), (X + 96, 7), (X + 98, 20)]), RED); a.fill(np.array([[X + 98, 28], [X + 110, 32], [X + 97, 36]]), RAMRAJ); a.dot(X + 92, 27, 2.4, INK); [a.brush(np.array([[X + u + (q * 6 if u > 55 else -q * 6), 90], [X + u, 74]]), [3, 3], (206, 150, 60)) for u in (50, 64)]
    return a, dict(foot=91, frames=2)


def ground():
    """Swept courtyard earth, with a digna border along its edge."""
    import chapter1 as C
    C.WORLD, C.MAHUA_X, C.VAULT, C.ROCKS = 7168, -1e6, (-9e5, -8e5, -7e5, -6e5), []; C.LAND = [[(-300, 1012), (1200, 1006), (2600, 1010), (4200, 1004), (5600, 1012), (7600, 1010)]]; C.SOIL = [(52, 26, 16), (112, 62, 36), (170, 104, 60), (218, 152, 96)]; C.life_at = lambda x: .8
    out, info = {}, {}
    for i, y0, y1 in C.tiles():
        y1 = y0 + 520; a, k = C.ground(i, y0, y1); S = C.top_line(0); X = np.arange(a.w) + i * 1024; top = np.interp(X, S[:, 0], S[:, 1]); b = Art(a.w, a.h); 
        for n in range(-1, 17): x = n * 64 - 0; q = Art(66, 74); digna(q, 0, 64, 4, 64, 0 if (i + n // 6) % 2 else 1); yy = int(np.interp(x + i * 1024 + 32, S[:, 0], S[:, 1]) - y0 + 30); b.over(q, x, yy) if 0 <= x < a.w else None
        m = np.clip(.62 + .5 * noise(X[None] / 40 + np.zeros((a.h, 1)), np.arange(a.h)[:, None] / 24 + np.zeros((1, a.w)), 1), .35, 1)[..., None]; b.px[:] = (b.px * m * .92).astype(np.uint8)
        out[f"earth_{i}"] = a; out[f"earth_{i}_art"] = b; info[f"earth_{i}"] = info[f"earth_{i}_art"] = k
    return out, info


JOBS = {**{f"house_{k}": (house, k) for k in range(3)}, "mural": (mural,), "worn": (worn_wall,), "people": (people,), "cow": (cow,), **{k: (small, k) for k in ("pots", "kothi", "mat", "mat_empty", "fence", "cot", "shed", "lamp", "hen")}, "earth": (ground,)}


def run(name):
    fn, *k = JOBS[name]; art, info = fn(*k); res = {}; art = art if isinstance(art, dict) else {name: art}
    for n, a in art.items(): a.save(f"{OUT}/{n}.webp", quality=88); res[n] = {**(info.get(n, info) if isinstance(info.get(n), dict) else info), "size": [a.w, a.h]}
    return res


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j]): book.update(r)
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
