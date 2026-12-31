"""
Hanging roots of the banyan to swing on, and the limb they come from (0.68).     python3 art/studio/banyan.py

After a picture of the project lead's: "thin, delicate banyan aerial roots. Naturally twisted, slightly irregular brown fibres with subtle smaller rootlets and occasional tiny leaves. Lightweight and organic, not thick or braided like cables."
root_0..2: one whole root each, lying on its side (left is where it hangs from); the game bends it along a line (rope.gd). limb_0, limb_1: a long mossy bough in two pieces. bough: a shorter one.
"""
import json, os
from painterly import *
import chapter1 as C1
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = f"{ROOT}/game/assets/environment/banyan"
RG = np.random.default_rng
DARK, MID, PALE = (50, 32, 20), (116, 78, 46), (178, 134, 84)
LEAFS = ((96, 124, 38), (140, 158, 48), (190, 186, 66), (74, 104, 36))
W, H = 1040, 104


def root(k):
    a = Art(W, H); r = RG(60 + k); x = np.arange(-6, W + 6, 5.0); y0 = H / 2 + 3.4 * np.sin(x / 150 + k * 2) + 2.2 * np.sin(x / 57 + k)
    turn = np.cumsum(5.0 / (46 + 24 * np.sin(x / 90 + k * 1.7) + 12 * np.sin(x / 37 + k)))                     # how far the fibres have wound: never quite evenly
    wide = np.interp(x, [0, 120, 700, W], [6.4, 5.0, 4.2, 2.8]) * (1 + .42 * np.sin(x / 71 + k) + .20 * np.sin(x / 29)); slim = np.interp(x, [0, 160, 800, W], [1.25, 1.0, .9, .62])
    # rootlets first: they come out from under the fibres, and hang the way the root hangs
    for _ in range(46):
        i = int(r.integers(12, len(x) - 26)); s = r.choice((-1, 1)); n = r.uniform(16, 62) * (1.5 if r.random() < .14 else 1); d = r.uniform(.18, .75); P = [(x[i], y0[i] + s * 3)]
        for q in np.linspace(.25, 1, 5): P.append((x[i] + n * q, y0[i] + s * (3 + n * d * q ** .7 * .62) + r.normal(0, 1.6)))
        P = np.clip(spline(P, False, 8), (0, 3), (W, H - 3)); w = r.uniform(1.0, 2.1); a.brush(P + (0, .8), [w + 1.0, w * .8 + .8, .6], DARK, .55); a.brush(P, [w, w * .7, .4], tuple(np.array(MID) * r.uniform(.8, 1.3)), .95)
        if r.random() < .3: j = len(P) // 2; e = P[j] + (r.uniform(9, 20), s * r.uniform(3, 9)); a.brush(np.array([P[j], (P[j] + e) / 2 + (0, r.normal(0, 1)), e]), [w * .6, .4], MID, .9)
    a.brush(np.c_[x, y0 + 1.6], [w_ * 2.3 + 3 for w_ in wide[::20]], (30, 20, 14), .5)
    F = [(k_, p) for k_, p in enumerate((0, 2.7, 4.1))]
    for i in range(0, len(x) - 3, 2):                                            # piece by piece, what lies behind first
        for k_, p in sorted(F, key=lambda f: math.cos(turn[i] + f[1])):
            s = slice(i, i + 4); P = np.c_[x[s], y0[s] + wide[s] * np.sin(turn[s] + p)]; front = .5 + .5 * math.cos(turn[i] + p); b = (7.0, 4.6, 2.6)[k_] * slim[i] * (1 + .25 * math.sin(i * .11 + k_ * 2))
            c = np.array(DARK) * (1 - front) + np.array((MID, (134, 96, 54), (98, 74, 46))[k_]) * front; c = c * (1 + .16 * math.sin(i * .9 + k_ * 3))
            a.brush(P + (0, 1.0), [b + 1.6, b + 1.6], tuple(np.array(DARK) * .8), .8 * front + .15); a.brush(P, [b, b], tuple(np.clip(c, 0, 255)), 1); a.brush(P - (0, b * .24), [b * .30, b * .30], PALE, .75 * front)
    for _ in range(26): i = int(r.integers(4, len(x) - 14)); s = r.choice((-1, 1)); a.brush(np.c_[x[i:i + 9], y0[i:i + 9] + s * wide[i] * r.uniform(.4, 1.3) + r.normal(0, .6)], [1.1, 1.3, .5], tuple(np.array(PALE) * r.uniform(.6, 1)), .8)
    for u in r.uniform(.05, .82, 7):
        i = int(u * len(x)); s = r.choice((-1, 1)); q = (x[i] + 13, y0[i] + s * 13); a.brush(np.array([(x[i], y0[i]), q]), [1.8, 1.2], (92, 104, 40), .95)
        for j in range(int(r.integers(1, 4))): one_leaf(a, *q, r.uniform(18, 30), s * r.uniform(14, 78), LEAFS[int(r.integers(4))], .36, 0, r.uniform(.95, 1.25))
    return a


def limb(w, h, pts, widths, seed, roots, clumps):
    """A bough with moss on it, fine roots under it, and leaves where it comes from and where the swings hang."""
    L = Layer(w, h); r = RG(seed); L.tube(pts, widths, BARK, seed, 8, .8, plates=.6)
    ends = []
    for _ in range(3):
        i = 1 + _ * (len(pts) - 3) // 2; x, y = pts[i]; e = (x + r.uniform(150, 230), y - r.uniform(56, 100)); ends.append(e); L.tube([(x, y), (x + r.uniform(60, 110), y - r.uniform(20, 46)), e], [widths[i] * .40, widths[i] * .25, 6], BARK, seed + _ + 1, 6, .8, plates=.5)
    clumps = clumps + [(ex, ey, 62, 34, 22) for ex, ey in ends]
    a = L.brushed(length=20, width=5); S = resample(spline(pts, False, 20), 9); wd = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(widths)), widths)
    for i in range(3, len(S) - 3):                                               # moss along its back
        for _ in range(4):
            if r.random() < .8: q = S[i] + (r.normal(0, 7), -wd[i] * r.uniform(.16, .50)); a.brush(np.array([q, q + (r.normal(0, 5), r.uniform(4, 13))]), [5, 2], ramp(np.array(np.clip(r.normal(.55, .22), 0, 1)), *MOSS), .92)
    for i in range(4, len(S) - 4, 2):
        if r.random() > roots: continue
        n = r.uniform(24, 130) * (1.4 if r.random() < .12 else 1); p = S[i] + (r.normal(0, 4), wd[i] * .34); P = [p]
        for q in np.linspace(.2, 1, 5): P.append(p + (r.normal(0, 3) + 5 * math.sin(q * 3 + i), n * q))
        P = spline(P, False, 8); P[:, 1] = np.minimum(P[:, 1], h - 3); z = r.uniform(1.6, 4.0); a.brush(P + (1, 0), [z + 1.2, z * .7 + 1, .7], DARK, .6); a.brush(P, [z, z * .7, .5], tuple(np.array(MID) * r.uniform(.75, 1.2)), .96)
    for x, y, rx, ry, n in clumps:
        for j in range(n):
            t, q = r.uniform(0, 6.283), math.sqrt(r.uniform(0, 1)); p = (x + rx * q * math.cos(t), y + ry * q * math.sin(t)); u = j / n; c = np.array(LEAFS[(3, 0, 1, 2)[min(3, int(u * 4))]]) * r.uniform(.86, 1.2) * (.62 + .5 * u)
            one_leaf(a, *p, r.uniform(34, 66), r.normal(74, 44), tuple(np.clip(c, 0, 255)), .33, r.normal(0, .12), .8 + .4 * u)
    return a


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); book = {}
    for k in range(3): root(k).save(f"{OUT}/root_{k}.webp", quality=92); book[f"root_{k}"] = dict(size=[W, H])
    # from over the grove to over the shelf beyond the chasm: 1980 px, the three roots hang at 320, 860 and 1400 of it
    U = 340; w, h = 1980, 420 + U; up = lambda P: [(x, y + U) for x, y in P]          # both ends rise into the crowns: it dips out of them and goes back
    a = limb(w, h, [(40, -30), (62, 180), (130, 370)] + up([(320, 168), (560, 196), (860, 176), (1130, 150), (1400, 172), (1640, 140)]) + [(1840, 330), (1910, 150), (1930, -30)], [84, 78, 68, 58, 52, 50, 46, 44, 42, 42, 44, 46], 5, .30,
                          [(70, 90, 80, 130, 46), (150, 330, 90, 60, 30)] + [(x, y + U, *q) for x, y, *q in [(330, 172, 74, 40, 22), (868, 184, 80, 42, 24), (1406, 180, 76, 40, 22), (600, 186, 60, 24, 10), (1140, 142, 70, 26, 12), (1700, 124, 90, 40, 22)]] + [(1880, 200, 80, 120, 44)])
    fade = step(0, 120, np.arange(h))[:, None, None]; a.px[:] = (a.px * fade).astype(np.uint8)
    for i in range(2): t = Art(w // 2, h); t.px[:] = a.px[:, i * w // 2:(i + 1) * w // 2]; t.save(f"{OUT}/limb_{i}.webp", quality=90); book[f"limb_{i}"] = dict(size=[w // 2, h])
    w = 900; a = limb(w, h, [(60, -30), (84, 190), (190, 420), (450, 168 + U), (690, 450), (800, 220), (820, -30)], [66, 60, 54, 46, 42, 44, 46], 9, .30, [(90, 110, 80, 120, 40), (456, 176 + U, 76, 40, 24), (800, 210, 70, 120, 38)]); fade = step(0, 120, np.arange(h))[:, None, None]; a.px[:] = (a.px * fade).astype(np.uint8); a.save(f"{OUT}/bough.webp", quality=90); book["bough"] = dict(size=[w, h])
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print("painted")
