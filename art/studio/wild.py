"""
The forest of the second art direction (docs/ART_DIRECTION.md): sal, saja and mahua country in the Satpura hills, in mist.
Big quiet shapes; little detail, all of it running with the growth. The engine adds light, distance and wind.

    python3 art/studio/wild.py [name-filter]

It repaints the plants of golden.py under their old names (so every scene keeps working), and adds ridges, groves and what
stands against the lens, in environment/wild.
"""
import json, os, sys, math
from multiprocessing import Pool
import golden
from painterly import *
ROOT = golden.ROOT; GOLD = golden.OUT; OUT = f"{ROOT}/game/assets/environment/wild"
RG = np.random.default_rng
SAL = [(20, 17, 15), (44, 38, 32), (74, 64, 52), (112, 98, 76)]                  # grey-brown, furrowed
LEAF_ = [(12, 18, 12), (28, 40, 22), (52, 68, 32), (92, 102, 48), (150, 146, 78)]   # deep green to olive
DRY = [(20, 16, 10), (48, 38, 20), (88, 70, 34), (138, 112, 56), (196, 166, 92)]    # straw and ochre
OLIVE = [(14, 18, 11), (36, 42, 20), (70, 74, 32), (116, 112, 50), (172, 156, 84)]


# ------------------------------------------------------------------ trees

def tree(L, pts, w, seed, relief=7, moss=.12): L.tube(pts, w, SAL, seed, relief, moss, plates=1.5, wobble=.55)


def creeper(a, S, seed, n=60, size=20, pal=LEAF_):
    """A climber: big soft leaves hugging one side of a trunk, thinning upward."""
    r = RG(seed)
    for j in range(n):
        q = r.random() ** 1.5; p = S[int((1 - q) * (len(S) - 1))]; x, y = p + (r.normal(0, 26), r.normal(0, 14)); t = r.uniform(.2, .75); s = size * r.uniform(.7, 1.3); g = r.uniform(.5, 2.4)
        a.fill(spline([(x, y), (x + s * math.cos(g - .5), y + s * math.sin(g - .5)), (x + s * 1.7 * math.cos(g), y + s * 1.7 * math.sin(g)), (x + s * math.cos(g + .5), y + s * math.sin(g + .5))]), ramp(np.array(t), *pal))


def trunk(kind):
    w, h, c = 760, 1750, 380; L = Layer(w, h)
    if kind == "a":                                                                  # two sal, close together, straight as pillars
        A = [(c - 96, h + 20), (c - 88, 1500), (c - 74, 900), (c - 70, 300), (c - 62, -20)]
        for k, (dx, r) in enumerate(((-120, 46), (110, 52))): L.tube([(c - 90 + dx * .1, h - 230), (c - 90 + dx * .5, h - 80), (c - 90 + dx, h - 6)], [r, r * .9, r * .3], SAL, 30 + k, 6, .3, plates=1.2)
        tree(L, A, [170, 122, 108, 98, 92], 3); tree(L, [(c + 128, h + 20), (c + 132, 1300), (c + 120, 700), (c + 146, -20)], [84, 62, 54, 48], 9, 5)
        tree(L, [(c + 124, 620), (c + 176, 500), (c + 250, 430)], [22, 14, 5], 12, 3)
    elif kind == "b":                                                                # one slender, leaning a little, broken side branch, a climber
        A = [(c + 40, h + 20), (c + 24, 1400), (c - 22, 860), (c - 30, 380), (c - 76, -20)]
        tree(L, A, [150, 104, 88, 78, 70], 5); tree(L, [(c - 18, 930), (c + 70, 790), (c + 96, 640)], [40, 26, 12], 14, 4); tree(L, [(c - 30, 460), (c - 140, 300), (c - 190, 120), (c - 250, -20)], [46, 34, 26, 20], 15, 4)
    else:                                                                            # an old giant with buttresses and a deep fork
        A = [(c - 10, h + 20), (c + 8, 1380), (c + 22, 980), (c - 4, 640), (c - 90, 300), (c - 150, -20)]
        for k, (dx, r) in enumerate(((-330, 84), (-190, 110), (210, 116), (330, 80))): L.tube([(c + dx * .16, h - 560), (c + dx * .34, h - 260), (c + dx * .68, h - 84), (c + dx * 1.05, h - 6)], [r * .7, r, r * .75, r * .25], SAL, 40 + k, 8, .3, plates=1.3)
        tree(L, A, [370, 262, 222, 206, 150, 124], 7, 10, .18); tree(L, [(c + 10, 720), (c + 90, 480), (c + 160, 220), (c + 190, -20)], [150, 118, 98, 86], 8, 8)
    a = L.brushed(seed=ord(kind), density=.8, length=34, width=7)
    if kind != "a": S = resample(spline(A, False), 10); creeper(a, S[:len(S) * 3 // 4], 4 + ord(kind), 90 if kind == "c" else 46, 19 if kind == "c" else 15)
    return a, dict(foot=h - 26)


def leaves(a, x, y, rx, ry, n, size, pal, seed, light=.0, droop=.5):
    """Many separate leaves, each lit by where it hangs: dark inside, pale where it reaches the sky. No outline, no lump."""
    r = RG(seed); t = r.uniform(0, 6.283, n); q = np.sqrt(r.random(n)); X = x + np.cos(t) * q * rx; Y = y + np.sin(t) * q * ry; d = r.random(n); o = np.argsort(d); p = skia.Paint(AntiAlias=True)
    k = noise(X / 60 + seed, Y / 48, 1) - .5
    for j in o:
        v = np.clip(.10 + .40 * d[j] - .22 * (Y[j] - y) / ry + k[j] * .5 + light, 0, 1); g = math.degrees(math.atan2(Y[j] - y, X[j] - x)) * (1 - droop) + 90 * droop + r.normal(0, 32); s = size * r.uniform(.6, 1.25)
        a.c.save(); a.c.translate(float(X[j]), float(Y[j])); a.c.rotate(float(g)); a.c.scale(float(s), float(s * r.uniform(.6, 1.1))); p.setColor(col(ramp(np.array(v), *pal))); a.c.drawPath(_LEAF, p); a.c.restore()


from painterly import _LEAF


def spray(a, P, w, size, pal, seed, light=0.0, n=9, droop=.6):
    """A twig with leaves along it."""
    S = resample(spline(P, False), 9); r = RG(seed); a.brush(S, [w, w * .6, 1.2], (34, 28, 22))
    p = skia.Paint(AntiAlias=True)
    for i in range(3, len(S)):
        for _ in range(max(1, n // 6)):
            d = S[i] - S[i - 1]; g = math.degrees(math.atan2(d[1], d[0])) * (1 - droop) + 90 * droop + r.choice([-1, 1]) * r.uniform(15, 70); s = size * r.uniform(.6, 1.2) * (1 - .35 * i / len(S)); v = np.clip(.22 + .5 * r.random() + light, 0, 1)
            a.c.save(); a.c.translate(float(S[i, 0]), float(S[i, 1])); a.c.rotate(float(g)); a.c.scale(float(s), float(s * r.uniform(.5, .85))); p.setColor(col(ramp(np.array(v), *pal))); a.c.drawPath(_LEAF, p); a.c.restore()


def canopy(kind):
    """The roof of the forest: a ragged band of leaf with sky showing through, twigs hanging out of it."""
    w, h = 1700, 760; a = Art(w, h); r = RG(ord(kind)); pal = {"a": LEAF_, "b": OLIVE, "c": DRY}[kind]; k = {"a": 1.0, "b": .85, "c": .42}[kind]
    for q in range(9): x = 120 + q * 182 + r.normal(0, 40); spray(a, [(x, 60), (x + r.normal(0, 60), 240), (x + r.normal(0, 130), 420 + r.uniform(-40, 210))], 9, 30, pal, 40 + q, -.05, 8 if kind != "c" else 4)
    for q in range(15):
        x = 90 + q * 108 + r.normal(0, 34); y = 175 + 74 * math.sin(q * 1.3 + ord(kind)) + r.normal(0, 22); s = 1 - .45 * abs(q - 7) / 7
        leaves(a, x, y, 150 * s + 40, (128 + r.uniform(-20, 40)) * s + 20, int(420 * k * s), 23, pal, q * 7 + ord(kind))
    for q in range(12): x = 140 + q * 130 + r.normal(0, 40); y = 280 + r.uniform(-40, 40); spray(a, [(x, y), (x + r.normal(0, 40), y + 80), (x + r.normal(0, 80), y + r.uniform(120, 260))], 5, 25, pal, 80 + q, .08, 7)
    return a, {}


def bough():
    """A branch reaching in from above: one long line, leaves hanging off it, nothing at the ends."""
    w, h = 1800, 820; L = Layer(w, h); M = [(40, -10), (300, 90), (760, 190), (1240, 210), (1700, 330)]
    L.tube(M, [64, 56, 40, 24, 5], SAL, 4, 6, .2, plates=1.2, wobble=.6); a = L.brushed(density=.7); S = resample(spline(M, False), 12); r = RG(3)
    for i in range(4, len(S) - 1, 3): x, y = S[i]; q = 1 - abs(i / len(S) - .45); spray(a, [(x, y), (x + r.uniform(-30, 70), y + 70 * q), (x + r.uniform(-40, 150), y + r.uniform(110, 330) * q)], 7, 34, LEAF_, i, .0, 9)
    for i in range(6, len(S) - 1, 5): x, y = S[i]; spray(a, [(x, y), (x + 40, y - 40), (x + 110, y - 62)], 5, 30, LEAF_, 200 + i, .1, 7, .1)
    return a, {}


# ------------------------------------------------------------------ what grows low

def bush(k):
    a = Art(640, 420); r = RG(k + 2); pal = (LEAF_, OLIVE)[k]
    for q in range(26):
        g = r.uniform(-1.25, 1.25); L = r.uniform(170, 330) * (1 - .22 * abs(g)); x = 320 + r.normal(0, 34); spray(a, [(x, 400), (x + g * L * .35, 400 - L * .55), (x + g * L * .80, 400 - L * (.98 - .30 * abs(g)))], 5, 34 - 6 * k, pal, q + k * 50, -.12 + .012 * q, 9, .12)
    return a, dict(foot=396)


def fern_(k):
    a = Art(420, 300); r = RG(3 + k)
    for q in np.argsort(r.random(11 - 2 * k)):
        n = 11 - 2 * k; g = (q - (n - 1) / 2) / n * 2.3 + r.normal(0, .07); L = (225, 185)[k] * r.uniform(.8, 1.15); S = spline([(210, 288), (210 + g * L * .40, 288 - L * .74), (210 + g * L * .98, 288 - L * (.80 - .44 * abs(g)))], False, 22); N = normals(S); t = r.uniform(.16, .5) - .10 * abs(g)
        for i in range(3, len(S) - 1):
            u = i / len(S); R = L * .17 * math.sin(math.pi * min(1, u * .90 + .14)); d = S[i] - S[i - 1]; d = d / (np.linalg.norm(d) + 1e-6)
            for s in (-1, 1): e = S[i] + (N[i] * s * .80 + d * .62) * R; a.fill(stroke_poly(np.array([S[i], (S[i] + e) / 2 + d * R * .06, e]), [R * .06, R * .19, .3]), ramp(np.array(np.clip(t + .22 * u + r.normal(0, .04), 0, 1)), *(LEAF_, OLIVE)[k]))
        a.brush(S, [3.4, 1.0], ramp(np.array(.30), *OLIVE))
    return a, dict(foot=284)


def tuft(k):
    """Long forest grass, some of it in seed."""
    a = Art(220, 170); r = RG(5 + k); n, H, pal = ((40, 128, OLIVE), (30, 150, DRY), (46, 96, LEAF_))[k]
    for q in np.argsort(r.random(n)):
        g = r.normal(0, .46); L = H * r.uniform(.45, 1.0); x = 110 + g * 24 + r.normal(0, 9); S = spline([(x, 162), (x + g * L * .22, 160 - L * .62), (x + g * L * .74 + r.normal(0, 5), 160 - L * (1 - .22 * abs(g)))], False, 9); t = r.uniform(.12, .62); a.fill(stroke_poly(S, [2.9, 2.6, 1.6, .3]), ramp(np.array(t), *pal))
        if k < 2 and r.random() < .22:
            for u in range(6): e = S[-1] + (S[-3] - S[-1]) * u * .22; a.brush(np.array([e, e + (r.normal(0, 4), -5)]), [2.2, .5], ramp(np.array(min(1, t + .32)), *DRY))
    return a, dict(foot=156)


def sapling():
    a = Art(420, 620); r = RG(6); S = resample(spline([(205, 612), (214, 440), (196, 260), (222, 70)], False), 8); a.brush(S, [11, 7, 5, 2], (40, 33, 26))
    for i in range(18, len(S) - 1, 5): x, y = S[i]; s = 1 if (i // 5) % 2 else -1; L = 60 + 110 * (1 - i / len(S)); spray(a, [(x, y), (x + s * L * .5, y - 26), (x + s * L, y - 8)], 4, 30, LEAF_, i, .02, 9, .25)
    spray(a, [(222, 110), (226, 60), (240, 20)], 3, 26, LEAF_, 99, .15, 8, .0)
    return a, dict(foot=606)


# ------------------------------------------------------------------ far country, and against the lens

def ridge_(k):
    """Hills. A long slow line with the forest as a nap along it."""
    w, h = 2400, 640; X = np.arange(w); f = X / w * 2 * np.pi; r = RG(60 + k); y = 210 + sum(r.uniform(.5, 1) * 74 / n * np.sin(f * n + r.uniform(0, 6)) for n in (1, 2, 3, 5)); y = y + (noise(X / 26, X * 0 + k, 0) - .5) * 24 + (noise(X / 8, X * 0 + k + 9, 1) - .5) * 13
    Y = np.arange(h)[:, None]; al = np.clip(Y - y[None], 0, 1) * (1 - step(330, 630, Y.astype(float))) * (step(0, 200, X.astype(float)) * (1 - step(w - 200, w - 1, X.astype(float))))[None]; d = np.clip((Y - y[None]) / 260, 0, 1); n = noise(X[None] / 30 + np.zeros((h, 1)), Y / 22 + np.zeros((1, w)), 2)
    c = ramp(np.clip(.62 - .5 * d + (n - .5) * .16, 0, 1), (24, 32, 28), (52, 64, 52), (96, 104, 82)); a = Art(w, h); a.px[..., :3] = (c * al[..., None]).astype(np.uint8); a.px[..., 3] = (al * 255).astype(np.uint8); return a, dict(foot=560)


def grove(k):
    """A stand of sal seen far off: thin straight stems, some leaning together, high small crowns."""
    w, h = 1300, 1700; a = Art(w, h); r = RG(70 + k); n = (7, 10, 5, 8)[k]; pick = np.sort(r.uniform(120, w - 120, n)); order = r.permutation(n)
    for j in order:
        x = pick[j]; W = r.uniform(20, 64) * (1.35 if k == 2 else 1); le = r.normal(0, 46); S = spline([(x, h - 10), (x + le * .3 + r.normal(0, 10), h * .55), (x + le, 60)], False, 30); t = r.uniform(.25, .6); c = ramp(np.array(t), *SAL)
        a.fill(stroke_poly(S, [W * 1.5, W, W * .86, W * .7]), c); a.fill(stroke_poly(S + (W * .26, 0), [W * .3, W * .24, W * .2]), ramp(np.array(min(1, t + .2)), *SAL), .7)
        for q in range(r.integers(1, 4)): i = r.integers(len(S) // 2, len(S) - 3); s = r.choice([-1, 1]); L = r.uniform(60, 190); spray(a, [tuple(S[i]), (S[i, 0] + s * L * .5, S[i, 1] - L * .35), (S[i, 0] + s * L, S[i, 1] - L * .45)], W * .22, 20, LEAF_, int(j * 9 + q), -.05, 7, .3)
        for q in range(5): leaves(a, S[-1, 0] + r.normal(0, 70), 120 + r.uniform(-60, 150), r.uniform(60, 130), r.uniform(36, 74), 95, 17, LEAF_, int(j * 31 + q), -.02)
    return a, dict(foot=h - 20)


def thicket(k):
    """The line where forest meets its floor: bushes, bamboo tips, grass, all one mass."""
    w, h = 1500, 460; a = Art(w, h); r = RG(80 + k)
    for q in range(74): x = r.uniform(90, w - 90); L = r.uniform(110, 300) * (.55 + .45 * math.sin(math.pi * x / w)); g = r.normal(0, .5); spray(a, [(x, h - 14), (x + g * L * .4, h - L * .6), (x + g * L * .9, h - L)], 4, 25, (LEAF_, OLIVE)[q % 2], q + 100 * k, -.14 + .003 * q, 8, .1)
    return a, dict(foot=h - 24)


def lens(k):
    """What stands right against the lens. Drawn black; the engine keeps it so."""
    r = RG(90 + k); B = (16, 20, 17)
    if k == 0:                                                                       # fronds from below
        a = Art(1300, 760)
        for q in range(7):
            g = (q - 3) * .36 + r.normal(0, .06); L = r.uniform(430, 700); S = spline([(650 + g * 170, 760), (650 + g * L * .62, 760 - L * .72), (650 + g * L * 1.05, 760 - L * (.84 - .36 * abs(g)))], False, 28); N = normals(S)
            for i in range(3, len(S) - 1):
                R = L * .16 * math.sin(math.pi * min(1, i / len(S) * .9 + .14)); d = S[i] - S[i - 1]; d = d / np.linalg.norm(d)
                for s in (-1, 1): e = S[i] + (N[i] * s * .8 + d * .6) * R; a.fill(stroke_poly(np.array([S[i], (S[i] + e) / 2, e]), [R * .07, R * .22, .5]), B)
            a.brush(S, [9, 3], B)
        return a, dict(foot=750)
    if k == 1:                                                                       # creepers from above
        a = Art(1100, 1000)
        for q in range(9): x = 90 + q * 115 + r.normal(0, 30); L = r.uniform(260, 960) * (1 if q % 3 else .5); spray(a, [(x, -10), (x + r.normal(0, 40), L * .5), (x + r.normal(0, 60), L)], 8, 40, [B, B], q, 0, 7, .7)
        return a, {}
    if k == 2:                                                                       # one great stem
        L = Layer(620, 1900); L.tube([(290, 1920), (320, 1300), (280, 700), (330, -20)], [215, 160, 146, 158], SAL, 4, 10, .1, plates=1.4); L.tube([(300, 640), (440, 420), (620, 330)], [60, 40, 22], SAL, 6, 5, .1); a = L.brushed(density=.4); creeper(a, resample(spline([(330, 1800), (400, 1200), (380, 700)], False), 10), 7, 60, 30, [B, B]); return a, dict(foot=1880)
    a = Art(1100, 420)                                                               # long grass
    for q in range(210): x = r.uniform(120, 980); g = r.normal(0, .35); L = r.uniform(130, 390) * math.sin(math.pi * (x - 60) / 980); S = spline([(x, 420), (x + g * L * .3, 420 - L * .6), (x + g * L * .9 + 20, 420 - L)], False, 9); a.fill(stroke_poly(S, [7, 6, 3.4, .6]), B)
    return a, dict(foot=410)


OLD = {**{f"trunk_{k}": (trunk, k) for k in "abc"}, **{f"canopy_{k}": (canopy, k) for k in "abc"}, "bough": (bough,), **{f"bush_{k}": (bush, k) for k in (0, 1)}, **{f"fern_{k}": (fern_, k) for k in (0, 1)}, **{f"tuft_{k}": (tuft, k) for k in range(3)}, "sapling": (sapling,)}
NEW = {**{f"ridge_{k}": (ridge_, k) for k in range(3)}, **{f"grove_{k}": (grove, k) for k in range(4)}, **{f"thicket_{k}": (thicket, k) for k in range(2)}, **{f"lens_{k}": (lens, k) for k in range(4)}}
BLUR = {"ridge": (1.5, 2), "grove": (2.0, 2), "thicket": (2.4, 2), "lens": (6.0, 4)}


def run(name):
    fn, *k = (OLD | NEW)[name]; a, info = fn(*k); a.save(f"{GOLD if name in OLD else OUT}/{name}.webp", quality=90); return name, dict(size=[a.w, a.h], **info)


def soft(name):
    """Small and out of focus: k times smaller, with room for the blur."""
    from PIL import Image
    s, k = BLUR[name.split("_")[0]]; q = np.asarray(Image.open(f"{OUT}/{name}.webp").convert("RGBA").convert("RGBa"), np.float32); m = 12 * k; q = np.pad(q, ((m, m), (m, m), (0, 0))); q = np.dstack([ndi.gaussian_filter(q[..., c], s) for c in range(4)]); H_, W_ = q.shape[0] // k * k, q.shape[1] // k * k
    q = q[:H_, :W_].reshape(H_ // k, k, W_ // k, k, 4).mean((1, 3)); Image.fromarray(np.clip(q + .5, 0, 255).astype(np.uint8), "RGBa").convert("RGBA").save(f"{OUT}/{name}.webp", quality=88, method=4); return name, dict(k=k, margin=m)


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); gp, wp = f"{GOLD}/pieces.json", f"{OUT}/pieces.json"; G = json.load(open(gp)); B_ = json.load(open(wp)) if os.path.exists(wp) else {}
    with Pool(4) as p:
        for n, v in p.imap_unordered(run, [n for n in OLD | NEW if want in n]): (G if n in OLD else B_)[n] = v
        for n, v in p.imap_unordered(soft, [n for n in NEW if want in n]): B_[n].update(v)
        for n, v in p.imap_unordered(golden.soften, [(t, s, k, n) for t, (s, k, names) in golden.SOFT.items() for n in names if want in n and n in OLD]): G[n] = v
    json.dump(G, open(gp, "w")); json.dump(B_, open(wp, "w")); print(len(B_), "new")
