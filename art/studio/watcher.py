"""The Watcher (0.44): an old painting of the forest that got up. After the lead's reference of 30 Dec 2026; everything here is drawn anew, nothing is cut from it.
One head on a long neck, one body, four limbs, a tail. Each part is painted STRAIGHTENED OUT, as if one could unroll it, and the game bends it along a living
curve (game/src/watcher.gd): so the leaf veins and rows of dots go round every bend with the body.
Marks: only leaf veins, fine strokes, dots (docs/GOND_ART.md).      python3 art/studio/watcher.py"""
import json, math, os, sys
import numpy as np, skia
import kit
from kit import Art, spline, mix, stroke_poly, resample
D = 1.6                                                      # picture dots per px of the game
OUT = os.path.abspath(f"{os.path.dirname(os.path.abspath(__file__))}/../../game/assets/environment/watcher")
INDIGO, ORANGE, GREEN, DARK = (44, 58, 118), (196, 88, 32), (52, 92, 44), (30, 25, 38)
MUSTARD, CREAM, AMBER, SLATE, RUSTY, MOSS = (232, 170, 62), (250, 226, 172), (238, 142, 54), (104, 112, 172), (118, 40, 20), (26, 52, 28)
INKY = (16, 12, 18)
LANE = {"O": (ORANGE, RUSTY, MUSTARD), "B": (INDIGO, AMBER, SLATE), "G": (GREEN, MUSTARD, MOSS), "K": (DARK, AMBER, SLATE)}          # ground, and the two strokes that take turns
R = np.random.default_rng(4)
lerp = lambda s, T: np.interp(s, [t[0] for t in T], [t[1] for t in T])
def ease(s, T):
    n = len(s) // 9 * 2 + 1; w = np.hanning(n + 2)[1:-1]; return np.convolve(np.pad(lerp(s, T), n // 2, mode="reflect", reflect_type="odd"), w / w.sum(), "valid")


def ground(a, P, c, ox=0):
    """Gouache: the colour, with washes and dry streaks in it."""
    P = np.asarray(P, float); x0, y0 = np.floor(P.min(0)).astype(int) - 2; x1, y1 = np.ceil(P.max(0)).astype(int) + 2; w, h = x1 - x0, y1 - y0; lay = Art(w, h); lay.c.translate(-float(x0), -float(y0)); lay.fill(P, c)
    n = 1 + .16 * np.clip(kit.tex(kit._soft, h, w, x0 % 900 + ox, y0 % 900), -1.6, 1.6) + .055 * np.clip(kit.tex(kit._dry, h, w, x0 % 900, y0 % 900), -2, 2); lay.px[..., :3] = np.clip(lay.px[..., :3] * n[..., None], 0, lay.px[..., 3:4]).astype(np.uint8); a.over(lay, int(x0), int(y0))


def vein(a, mid, up, dn, kind, gap=14.5, thick=2.7, slant=1.0, dots=True, first=0):
    """A lane: a cream vein along its middle, and from it fine strokes to both edges, leaning back, two colours in turn. As on a long leaf."""
    base, c1, c2 = LANE[kind]; L = resample(mid, 2.0); n = len(L)
    if n < 8: return
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]; T = np.gradient(L, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9; N = np.c_[-T[:, 1], T[:, 0]]; k = first
    for q in np.arange(-70 * D, s[-1], gap * D * .5):          # it begins before the lane does, or its corner would stay bare
        i = min(int(np.searchsorted(s, max(q, 0))), n - 1); back = T[i] * min(q, 0); c = (c1, c2)[k % 2]; k += 1
        for side, far in ((-1, up), (1, dn)):
            h = float(np.interp(L[i, 0], far[:, 0], abs(far[:, 1] - np.interp(far[:, 0], mid[:, 0], mid[:, 1])))) if isinstance(far, np.ndarray) else far
            h -= 3.2 * D
            if h < 3 * D: continue
            r = R.normal(0, .05); a0 = L[i] + back + N[i] * side * 1.2 * D; a1 = a0 + N[i] * side * h + T[i] * h * (slant + r); m = (a0 + a1) / 2 + T[i] * h * .10
            a.brush(spline([tuple(a0), tuple(m), tuple(a1)], False, 6), [thick * D * R.uniform(.85, 1.1), thick * D, thick * D * .45], c, .96)
    a.brush(L, [2.2 * D, 3.4 * D, 2.6 * D], CREAM, .97)


def dotted(a, line, gap, r, c, seed=0): kit.dots_on(a, line, gap * D, r * D, c, np.random.default_rng(seed), .97)


def finish(a, line=2.0):
    """A fine warm line round the painted form, so that it stands clear of the dark and of the leaves."""
    return kit.keyline(a, line, (214, 150, 74), .85)


def body():
    """From the back of the head to the root of the tail."""
    long, high = 980, 300; W, H = int(long * D), int(high * D); a = Art(W, H); X = np.linspace(0, 1, 400); x = X * (W - 24) + 6; half = ease(X, [(0, 41), (.10, 50), (.25, 63), (.37, 83), (.50, 108), (.64, 127), (.80, 128), (.90, 112), (.97, 78), (1, 40)]) * D; half[-46:] *= np.sqrt(np.clip(1 - np.linspace(0, .995, 46) ** 2.6, 0, 1))
    share = np.array([ease(X, t) for t in ([(0, 0), (.15, 0), (.30, .13), (.46, .15), (.60, .09), (.74, 0), (1, 0)], [(0, .47), (.30, .38), (.50, .29), (.64, .26), (.80, .25), (.93, .10), (1, 0)], [(0, .53), (.30, .36), (.50, .24), (.64, .22), (.80, .21), (.93, .13), (1, 0)], [(0, 0), (.10, .02), (.30, .13), (.50, .22), (.64, .28), (.80, .37), (.93, .77), (1, 1)], [(0, 0), (.34, 0), (.48, .10), (.64, .15), (.80, .17), (.92, 0), (1, 0)])]); share /= share.sum(0)
    edge = H / 2 - half + 2 * half * np.vstack([np.zeros_like(X), np.cumsum(share, 0)]); full = np.r_[np.c_[x, edge[0]], np.c_[x, edge[-1]][::-1]]; a.fill(full, INKY); a.line(full, INKY, 5 * D, closed=True); a.c.save(); a.c.clipPath(kit.to_path(full), skia.ClipOp.kIntersect, True)
    for k, kind in enumerate("GOBKG"):
        t, b = edge[k], edge[k + 1]; on = np.where(b - t > 2.2 * D)[0]
        if not len(on): continue
        i0, i1 = on[0], on[-1]; q = slice(i0, i1 + 1); ground(a, np.r_[np.c_[x[q], t[q]], np.c_[x[q], b[q]][::-1]], LANE[kind][0], k * 170); up, dn = np.c_[x[q], t[q]], np.c_[x[q], b[q]]; vein(a, (up + dn) / 2, up, dn, kind, first=k)
    for k in range(1, 5):
        on = np.where((share[k - 1] * 2 * half > 2.2 * D) & (share[k] * 2 * half > 2.2 * D))[0]
        if len(on) > 5: L = np.c_[x[on], edge[k][on]]; a.line(L, INKY, 4.6 * D); dotted(a, L, 9.5, 2.1, MUSTARD, k)
    a.c.restore(); inner = lambda e, d: np.c_[x[4:-10], e[4:-10] + d * D]; dotted(a, inner(edge[0], 3.4), 9.5, 1.9, MUSTARD, 8); dotted(a, inner(edge[-1], -3.4), 9.5, 1.9, MUSTARD, 9); return finish(a), dict(long=long, high=high, half=[round(float(v) / D, 1) for v in np.interp(np.linspace(0, 1, 33), X, half)])


def limb(kind, long, widths, high=120):
    W, H = int(long * D), int(high * D); a = Art(W, H); X = np.linspace(0, 1, 200); x = X * (W - 16) + 8; h = ease(X, widths) * D / 2; h[:22] *= np.sqrt(np.clip(1 - np.linspace(.97, 0, 22) ** 2, 0, 1)); up, dn = np.c_[x, H / 2 - h], np.c_[x, H / 2 + h]; full = np.r_[up, dn[::-1]]
    a.fill(full, INKY); a.line(full, INKY, 4.4 * D, closed=True); a.c.save(); a.c.clipPath(kit.to_path(full), skia.ClipOp.kIntersect, True); ground(a, full, LANE[kind][0], 60); vein(a, np.c_[x, x * 0 + H / 2], up, dn, kind, gap=13.0, thick=2.5); a.c.restore()
    dotted(a, up[6:-6] + [0, 2.9 * D], 9, 1.7, MUSTARD, 3); dotted(a, dn[6:-6] - [0, 2.9 * D], 9, 1.7, MUSTARD, 5); return finish(a), dict(long=long, high=high, half=[round(float(v) / D, 1) for v in np.interp(np.linspace(0, 1, 33), X, h)])


def hand(kind):
    """Wrist at the left, the claws reach to the right and curve down: slender, not a beast's paw."""
    a = Art(int(132 * D), int(104 * D)); base, c1, c2 = LANE[kind]; q = lambda x, y: (x * D, y * D)
    F = [[(46, 34), (74, 18), (104, 26), (120, 52)], [(52, 42), (82, 34), (106, 50), (112, 76)], [(48, 52), (72, 52), (88, 70), (88, 94)], [(34, 54), (42, 68), (44, 82), (36, 98)]]; W = [17, 13.5, 9, 2.0]; C = [spline([q(*p) for p in f], False, 16) for f in F]; palm = spline([q(*p) for p in ((6, 26), (24, 20), (46, 22), (62, 34), (60, 52), (42, 62), (22, 58), (8, 52))])
    for c in C: a.brush(c, [w * D + 5 * D for w in W], INKY)
    a.fill(palm, INKY); a.line(palm, INKY, 5 * D, closed=True)
    for c in C:
        a.brush(c, [w * D for w in W], base); L = resample(c, 2.0); T = np.gradient(L, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; N = np.c_[-T[:, 1], T[:, 0]]; n = len(L); cut = int(n * .52); a.brush(L[cut:], [11.4 * D, 7.6 * D, 1.6 * D], ORANGE)          # the claw itself
        for i in range(5, n - 5, 7): h = np.interp(i / n, [0, .33, .66, 1], W) * D * .40; col = ((c1, c2)[i // 7 % 2] if i < cut else (MUSTARD, RUSTY)[i // 7 % 2]); [a.brush(np.array([L[i], L[i] + N[i] * s * h + T[i] * h * .8]), [2.3 * D, 1.2 * D], col) for s in (-1, 1)]
        a.brush(L[:-6], [2.6 * D, 1.6 * D], CREAM)
    a.c.save(); a.c.clipPath(kit.to_path(palm), skia.ClipOp.kIntersect, True); ground(a, palm, base)
    for f in F[:3] + [[(34, 54)]]: P = np.array([q(6, 40), q(*f[0])]); d = P[1] - P[0]; a.brush(P, [2.8 * D, 2.2 * D], CREAM); [a.brush(np.array([P[0] + d * t, P[0] + d * (t + .16) + np.array([-d[1], d[0]]) * s * .22]), [2.2 * D, 1.2 * D], (c1, c2)[int(t * 10) % 2]) for t in np.arange(.25, .95, .2) for s in (-1, 1)]
    a.c.restore(); return finish(a), dict(at=[8, 40], high=104, long=132)


def head():
    """In profile to the right. Neck joint, eye and ears are places the game knows. The eye is only its hollow here: the game puts the living one in."""
    S = D * 1.0; w, h = 212, 158; a = Art(int(w * S), int(h * S)); q = lambda *P: [(x * S, y * S) for x, y in P]
    P = spline(q((22, 84), (24, 52), (42, 28), (74, 20), (106, 32), (132, 54), (158, 68), (186, 78), (194, 92), (184, 106), (160, 120), (126, 134), (88, 138), (52, 130), (30, 110))); a.fill(P, INKY); a.line(P, INKY, 5 * S, closed=True); a.c.save(); a.c.clipPath(kit.to_path(P), skia.ClipOp.kIntersect, True); ground(a, P, (206, 104, 36))
    jaw = spline(q((10, 78), (44, 82), (78, 100), (104, 110), (128, 122), (134, 150), (60, 156), (10, 140))); ground(a, jaw, GREEN, 90); r = np.random.default_rng(5)
    face, chin = kit.to_path(P), kit.to_path(jaw); pts = []
    for k in range(2600):                                    # short touches that stream from the eye to the nose, and dots on the jaw
        x, y = r.uniform(20, 196), r.uniform(22, 140)
        if any((x - u) ** 2 + (y - v) ** 2 < 6.3 ** 2 for u, v in pts) or (x - 102) ** 2 + (y - 73) ** 2 < 25 ** 2: continue
        pts.append((x, y))
        if chin.contains(x * S, y * S): a.dot(x * S, y * S, r.uniform(1.3, 2.2) * S, (MUSTARD, (170, 176, 78), CREAM)[k % 3])
        else:
            g = math.atan2(y - 73, x - 102) if (x - 102) ** 2 + (y - 73) ** 2 < 46 ** 2 else math.radians(20 + (y - 70) * .35); u = np.array([math.cos(g), math.sin(g)]) * 3.4 * S; o = np.array([x, y]) * S; a.brush(np.array([o - u, o + u]), [2.5 * S, 1.4 * S], (RUSTY, (96, 32, 18), MUSTARD, INKY)[k % 4])
    a.line(spline(q((10, 78), (44, 82), (78, 100), (104, 110), (128, 122)), False), INKY, 4.0 * S); dotted(a, spline(q((14, 80), (46, 84), (80, 102), (104, 111)), False), 8, 1.9, MUSTARD, 2); a.c.restore()
    # the smile: small, and it does not say why
    M = spline(q((108, 98), (128, 110), (154, 113), (184, 102), (166, 118), (140, 124), (118, 116))); a.fill(M, CREAM); a.line(M, INKY, 3.4 * S, closed=True); a.line(spline(q((112, 104), (136, 116), (162, 116)), False), (214, 178, 120), 1.6 * S); a.brush(spline(q((108, 98), (101, 100), (96, 106)), False), [3.4 * S, 1.6 * S], INKY)
    a.brush(spline(q((184, 82), (189, 86), (187, 90)), False), [3 * S, 1.5 * S], INKY)
    a.dot(102 * S, 73 * S, 27 * S, INKY); a.dot(102 * S, 73 * S, 24.6 * S, MUSTARD); a.dot(102 * S, 73 * S, 22.4 * S, INKY); [a.dot((102 + 29.0 * math.cos(t)) * S, (73 + 29.0 * math.sin(t)) * S, 1.9 * S, CREAM) for t in np.linspace(0, 6.283, 23)[:-1]]
    return finish(a), dict(neck=[34, 84], eye=[102, 73], ears=[[58, 34], [92, 32]], long=w, high=h)


def ear(kind):
    """A leaf. Its stalk is at the bottom."""
    w, h = 56, 104; a = Art(int(w * D), int(h * D)); q = lambda *P: [(x * D, y * D) for x, y in P]; P = spline(q((28, 98), (14, 76), (10, 48), (18, 22), (27, 5), (38, 24), (46, 50), (42, 78))); a.fill(P, INKY); a.line(P, INKY, 4.4 * D, closed=True); a.c.save(); a.c.clipPath(kit.to_path(P), skia.ClipOp.kIntersect, True); ground(a, P, LANE[kind][0], 40); c1, c2 = LANE[kind][1:]
    for k, y in enumerate(np.arange(16, 98, 6.2)):
        for s in (-1, 1): a.brush(np.array(q((28, y), (28 + s * 18, y - 15))), [2.6 * D, 1.3 * D], (c1, c2)[k % 2])
    a.brush(np.array(q((28, 98), (28, 10))), [3.6 * D, 1.8 * D], CREAM); a.c.restore(); return finish(a), dict(root=[28, 96], long=w, high=h)


def eye():
    a = Art(int(48 * D), int(48 * D)); a.dot(24 * D, 24 * D, 21 * D, (246, 232, 200)); a.dot(24 * D, 24 * D, 21 * D, (196, 150, 90), .35, stroke=3 * D); return a, dict(r=21)
def pupil(): a = Art(int(40 * D), int(40 * D)); a.dot(20 * D, 20 * D, 13.5 * D, INKY); a.dot(25 * D, 14.5 * D, 3.4 * D, CREAM); a.dot(16 * D, 24 * D, 1.6 * D, (220, 160, 80)); return a, dict(r=13.5)
def lid():
    a = Art(int(52 * D), int(52 * D)); P = np.array([(26 * D + 23 * D * math.cos(t), 26 * D + 23 * D * math.sin(t)) for t in np.linspace(0, 6.283, 60)[:-1]]); a.fill(P, INKY); a.c.save(); a.c.clipPath(kit.to_path(P * .94 + 26 * D * .06), skia.ClipOp.kIntersect, True); ground(a, P, (206, 104, 36)); [a.brush(spline([(4 * D, y * D), (26 * D, (y + 7) * D), (48 * D, y * D)], False), [1.4 * D, 2.8 * D, 1.4 * D], c) for y, c in ((8, RUSTY), (15, MUSTARD), (22, RUSTY), (29, MUSTARD), (36, RUSTY), (42, CREAM))]; a.c.restore(); return a, dict(r=23)


JOBS = {"body": body, "tail": lambda: limb("B", 760, [(0, 74), (.35, 62), (.7, 42), (.92, 18), (1, 5)], 100), "arm_far": lambda: limb("G", 330, [(0, 74), (.3, 62), (.6, 46), (.9, 38), (1, 36)], 96), "arm_near": lambda: limb("K", 330, [(0, 70), (.3, 58), (.6, 46), (.9, 38), (1, 36)], 96),
        "leg_far": lambda: limb("G", 520, [(0, 108), (.25, 92), (.45, 58), (.6, 48), (.9, 40), (1, 38)], 128), "leg_near": lambda: limb("K", 520, [(0, 120), (.25, 104), (.45, 62), (.6, 50), (.9, 41), (1, 38)], 138), "hand_far": lambda: hand("G"), "hand_near": lambda: hand("K"), "head": head, "ear_0": lambda: ear("O"), "ear_1": lambda: ear("G"), "eye": eye, "pupil": pupil, "lid": lid}
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); book = {}
    for n, f in JOBS.items(): a, info = f(); a.save(f"{OUT}/{n}.webp", quality=92); book[n] = info; print(n, a.w, a.h)
    json.dump({**book, "dots": D}, open(f"{OUT}/pieces.json", "w"))
