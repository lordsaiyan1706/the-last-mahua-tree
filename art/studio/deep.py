"""
"The Hidden Sky" (0.90), between The Ridge of Winds and Chapter 4: under the forest. Earth walls with roots in them, caps that open where there is light, bells that keep it, roots that are afraid
of it, and the great root of the Mahua in the hall at the bottom. Nothing here is copied from a real cave; the marks have no meaning.        python3 art/studio/deep.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import wild
from gouache import gouache
OUT = f"{ROOT}/game/assets/environment/deep"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 5200, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 904), (700, 896), (1500, 912), (2096, 900)], [(2904, 900), (3600, 892), (5400, 904)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2100, 1700, 1500, (900, 1500)
C.AIR = "night"; C.HONOURED = ((800, 1400),)
C.life_at = lambda x: .8
RG = np.random.default_rng
EARTH = [(30, 20, 24), (62, 42, 42), (112, 78, 62), (190, 138, 96)]
FARTHER = [(16, 17, 30), (28, 30, 50), (46, 52, 80), (78, 92, 124)]
PALE = [(70, 48, 40), (136, 96, 70), (196, 150, 104), (246, 212, 156)]


def fades(a, top=0, low=0, left=0, right=0):
    Y, X = np.mgrid[0:a.h, 0:a.w].astype(float); f = np.ones((a.h, a.w)); r = RG(3); j = np.interp(np.arange(a.w), np.arange(0, a.w + 40, 40), r.uniform(.5, 1, len(np.arange(0, a.w + 40, 40)))); i = np.interp(np.arange(a.h), np.arange(0, a.h + 40, 40), r.uniform(.6, 1, len(np.arange(0, a.h + 40, 40))))
    if top: f *= np.clip(Y / (top * j[None]), 0, 1)
    if low: f *= np.clip((a.h - 1 - Y) / (low * j[None]), 0, 1)
    if left: f *= np.clip(X / (left * i[:, None]), 0, 1)
    if right: f *= np.clip((a.w - 1 - X) / (right * i[:, None]), 0, 1)
    a.px[:] = (a.px * f[..., None]).astype(np.uint8); return a


def side(k):
    """The wall of a shaft, seen from inside it: earth and stones held by roots. 640 x 1400; what she touches is its right side, about x = 560; to the left it is lost in the dark."""
    w, h = 640, 1400; L = Layer(w, h); r = RG(20 + k)
    for q, x in enumerate((40, 160, 280, 400, 490)):
        L.tube([(x, h + 60), (x, h), (x + r.normal(0, 24), h * .7), (x + r.normal(0, 30), h * .35), (x, 0), (x, -60)], [150, 150, 150 * r.uniform(.8, 1.2), 150 * r.uniform(.8, 1.2), 150, 150], EARTH, 30 + q + 11 * k, 20, .25, plates=2.0, wobble=.55)
    for q in range(4): x = r.uniform(240, 520); y = r.uniform(0, h * .5); L.tube([(x - 160, y), (x, y + 150), (x + r.uniform(-10, 40), y + 380), (x - r.uniform(0, 120), y + 640)], [12, 44, 34, 8], PALE, 60 + q + 9 * k, 9, .3, plates=.7, wobble=.5)
    a = L.brushed(seed=8 + k, length=26, width=10)
    for q in range(9):                                                                     # stones in the earth
        x, y, s = r.uniform(180, 520), r.uniform(60, h - 120), r.uniform(20, 52); gouache(a, spline([(x + s * 1.2 * math.cos(t) * r.uniform(.85, 1.15), y + s * .8 * math.sin(t) * r.uniform(.85, 1.15)) for t in np.linspace(0, 6.283, 9)[:-1]]), (92, 78, 80), 12, seed=q + k, size=.8, along=8)
    for q in range(12): x = r.uniform(470, 560); y = r.uniform(20, h - 300); n = r.uniform(80, 260); a.brush(spline([(x, y), (x + r.normal(8, 12), y + n * .5), (x + r.normal(4, 22), y + n)], False), [5, 4, 1], PALE[int(r.integers(1, 3))], .9)
    foliage(a, [(r.uniform(430, 560), r.uniform(40, h - 60), 44, 22) for _ in range(7)], 13, LEAF_GREEN, k, .55, heart=.4)
    return fades(a, low=180, left=420), dict(wall=560)


def back(k):
    """Far behind: folds of rock and hanging roots, blue, almost nothing. 1700 x 1400."""
    w, h = 1700, 1400; L = Layer(w, h); r = RG(40 + k)
    for q in range(9): x = 90 + q * 190; L.tube([(x, h + 60), (x, h), (x + r.normal(0, 60), h * .6), (x + r.normal(0, 60), h * .3), (x, 0), (x, -60)], [250, 250, 220, 260, 250, 250], FARTHER, 400 + q + 20 * k, 18, .02, plates=2.2, wobble=.5)
    for q in range(5): x = r.uniform(200, 1500); L.tube([(x, -40), (x + r.normal(0, 120), h * .4), (x + r.normal(0, 200), h * r.uniform(.6, .95))], [60, 40, 6], FARTHER, 460 + q + k, 10, .5, plates=.8, wobble=.5)
    a = L.brushed(density=.7, seed=60 + k, length=44, width=10); return fades(a, top=120, low=220, left=200, right=200), {}


def ledge(k):
    """A stone that sticks out of the wall, grown over. Top at y = 50."""
    w = (560, 400, 280)[k]; h = 300; a = Art(w, h); r = RG(70 + k); H = w / 2 - 16; cx = w / 2
    P = spline([(cx - H, 66), (cx - H * .7, 52), (cx, 48), (cx + H * .7, 53), (cx + H, 68), (cx + H * .72, 128), (cx + H * .3, 190 + 20 * k), (cx - H * .24, 206), (cx - H * .74, 134)])
    gouache(a, P, (116, 88, 76), 34, None, seed=k, along=6, rim=.9)
    for q in range(9): x = cx + r.uniform(-.8, .8) * H; n = r.uniform(50, 130); y = 120 + 50 * (1 - abs(x - cx) / H); a.brush(spline([(x, y), (x + r.normal(0, 10), y + n * .5), (x + r.normal(0, 16), y + n)], False), [6, 4, 1], PALE[int(r.integers(1, 3))], .95)
    foliage(a, [(x, 58, 44, 18) for x in np.arange(cx - H + 20, cx + H - 10, 36)], 13, LEAF_GREEN, 80 + k, .7, heart=.5)
    for q in range(6): blades(a, cx - H * .8 + H * 1.6 * q / 5, 52, 18, 5, q + k)
    return a, dict(top=50, half=H - 8)


def turf(k):
    """The floor of a room: trodden earth with moss on it. 1000 x 240, the ground at y = 60. It fits on itself."""
    w, h = 1000, 240; a = Art(w, h); r = RG(300 + k)
    for q in range(2600): x, y = r.uniform(-20, w + 20), 64 + abs(r.normal(0, 70)); c = mix((126, 92, 72), (38, 26, 32), np.clip((y - 60) / 130, 0, 1)); a.brush(np.array([(x - 22, y + r.normal(0, 3)), (x, y), (x + 22, y + r.normal(0, 3))]), [6, 13, 6], tuple(np.array(c) * r.uniform(.8, 1.2)), .8)
    a.brush(np.array([(-10, 62), (500, 60), (1010, 62)]), [8, 9, 8], (176, 134, 98), .8)
    foliage(a, [(x, 62, 40, 16) for x in np.arange(0, w + 30, 46) if r.random() < .6], 12, LEAF_GREEN, 20 + k, .6, heart=.4)
    for q in range(22): blades(a, r.uniform(10, w - 10), 62, 15, 4, q + k)
    return fades(a, low=90), dict(top=60)


def roof(k):
    """What hangs from the ceiling of a room: roots that have come through. 1000 x 420, the ceiling at y = 40."""
    w, h = 1000, 420; L = Layer(w, h); r = RG(340 + k)
    for q in range(5): y = 20; x0 = q * 230 - 60; L.tube([(x0, y), (x0 + 120, y + 26), (x0 + 280, y)], [70, 64, 70], EARTH, 350 + q + k, 14, .2, plates=1.2, wobble=.4)
    for q in range(13): x = r.uniform(20, w - 20); n = r.uniform(90, 360); L.tube([(x, 10), (x + r.normal(0, 24), 30 + n * .5), (x + r.normal(0, 44), 40 + n)], [r.uniform(14, 40), r.uniform(9, 20), 3], PALE if q % 3 else BARK, 360 + q + 20 * k, 9, .2, plates=.6, wobble=.4)
    return fades(L.brushed(seed=35 + k, length=22, width=8), top=14), dict(top=40)


CAP = ((176, 150, 214), (240, 214, 255), (255, 206, 130))
def cap(open_):
    """What opens in the light: a pale cap as broad as a table, on a long stem. Shut it is a folded thing one cannot stand on. 440 x 620, the top of the open cap at y = 60."""
    w, h = 440, 620; a = Art(w, h); cx = 220
    stem = [(cx, 90), (cx + 6, 240), (cx - 8, 420), (cx + 2, 619)]; gouache(a, Limb(stem, [30, 24, 28, 40]) if False else outline(stem, [30, 24, 28, 40]), (150, 130, 160), 12, None, seed=3, along=3)
    if open_:
        for q in range(15): u = -1 + 2 * q / 14; a.brush(spline([(cx + u * 30, 128), (cx + u * 110, 112), (cx + u * 186, 92)], False), [3, 7, 4], (255, 226, 190), .8)
        P = spline([(cx - 206, 98), (cx - 170, 70), (cx - 80, 58), (cx, 55), (cx + 80, 58), (cx + 170, 70), (cx + 206, 98), (cx + 120, 104), (cx, 108), (cx - 120, 104)])
        def pat(l, f): l.brush(spline([(cx - 200, 72), (cx, 58), (cx + 200, 72)], False), [18] * 3, CAP[1], .8); kit.dots_on(l, spline([(cx - 176, 88), (cx, 82), (cx + 176, 88)], False), 30, 5.5, CAP[2], RG(1))
        gouache(a, P, CAP[0], 20, pat, seed=5, along=4, rim=1.0, glow=.5)
    else:
        for q in range(5): u = (q - 2) / 2; P = spline([(cx + u * 20, 130), (cx + u * 46 - 16, 90), (cx + u * 34 - 6, 30), (cx + u * 30 + 8, 24), (cx + u * 46 + 18, 88)]); gouache(a, P, mix(CAP[0], (70, 54, 96), .35 + .2 * abs(u)), 10, None, seed=q, size=.8, along=90)
    return fades(a, low=240), dict(top=60, half=190)


def outline(P, W):
    S_ = spline(P, False); W_ = np.interp(np.linspace(0, 1, len(S_)), np.linspace(0, 1, len(W)), W); d = np.gradient(S_, axis=0); n = np.stack([-d[:, 1], d[:, 0]], 1) / np.maximum(1e-6, np.hypot(*d.T))[:, None]; return np.r_[S_ + n * W_[:, None] / 2, (S_ - n * W_[:, None] / 2)[::-1]]


def bell(lit):
    """A flower that closes round whatever shines and keeps it. 260 x 380: it hangs from a bent stem that grows out of the ground at (60, 372). The flower about (168, 150)."""
    a = Art(260, 380); gouache(a, outline([(60, 378), (54, 250), (70, 120), (116, 52), (168, 76)], [20, 15, 12, 9, 7]), (96, 112, 72), 8, None, seed=2, along=3)
    for q in range(3): leaf(a, 58 + 4 * q, 300 - 60 * q, (1 if q % 2 else -1) * 1.1 - 1.57, 66 - 8 * q, LEAF_GREEN, q) if False else foliage(a, [(58 + 6 * q + (24 if q % 2 else -22), 310 - 66 * q, 20, 12)], 20, LEAF_GREEN, q, .9, heart=.4)
    c = ((214, 116, 40), (255, 196, 92)) if lit else ((104, 70, 76), (150, 106, 100))
    for q in range(5):
        u = (q - 2) / 2; top = (168 + 8 * u, 82); mid_ = (168 + 58 * u, 158); tip = (168 + (34 if lit else 20) * u, 236 if lit else 216)
        P = spline([top, (mid_[0] - 22, mid_[1]), (tip[0], tip[1]), (mid_[0] + 22, mid_[1])]); gouache(a, P, mix(c[0], c[1], .5 - .4 * abs(u)), 12, lambda l, f, u=u: kit.dots_on(l, spline([(168 + 10 * u, 110), (168 + 58 * u, 160), (168 + 30 * u, 214)], False), 20, 3, (255, 236, 190), RG(2)), seed=q, size=.8, along=90, glow=.6 if lit else .2)
    return a, dict(foot=372, light=[168, 160])


def shy(shut):
    """Roots that reach across the way where there is light, and draw back where there is none. 460 x 700, both ends in the earth."""
    w, h = 460, 700; L = Layer(w, h); r = RG(90)
    for q in range(11):
        x = 40 + q * 38; b = r.uniform(-70, 70)
        if shut: L.tube([(x, -30), (x + b, h * .25), (x - b, h * .5), (x + b * .8, h * .75), (x - b * .2, h + 30)], [34, 26, 30, 26, 34], BARK_RED, 300 + q, 9, .2, plates=.6, wobble=.5)
        else: L.tube([(x, -30), (x + b * .5, 60 + r.uniform(0, 50)), (x + b, 110 + r.uniform(10, 70))], [34, 22, 4], BARK_RED, 320 + q, 9, .2, plates=.6, wobble=.5); L.tube([(x, h + 30), (x + b * .5, h - 50), (x + b * .9, h - 80 - r.uniform(0, 50))], [34, 20, 4], BARK_RED, 340 + q, 9, .2, plates=.6, wobble=.5)
    a = L.brushed(seed=33, length=20, width=7)
    if shut:
        for q in range(26): x, y = r.uniform(40, w - 40), r.uniform(60, h - 60); a.brush(np.array([(x, y), (x + r.normal(0, 8), y - 12), (x + r.normal(0, 14), y - 24)]), [6, 4, 1], (222, 150, 96), .9)
    return a, {}


def great(gold):
    """The root of the last Mahua, where it comes through the roof of the hall: it comes as one and goes as a hundred. 2800 x 2400. gold: only the veins in it, for the light that wakes them: the same lines exactly."""
    w, h = 2800, 2400; r = RG(507); arms = []
    def grow(x, y, way, wide, long, deep):          # way: radians from straight down
        P = [(x, y)]; n = 6; bend = r.normal(0, .16)
        for i in range(n): way = way * .86 + bend + r.normal(0, .13); P.append((P[-1][0] + math.sin(way) * long / n, P[-1][1] + math.cos(way) * long / n))
        if deep: P[0] = (x, y)
        W = list(np.linspace(wide, 5 if deep > 1 else wide * .2, n + 1)); arms.append((P, W, deep))
        if deep < 3:
            for _ in range(int(r.integers(2, 4)) if deep else 3):
                k = r.uniform(.25, .85); q = min(n - 1, int(k * n)); f = k * n - q; p = np.array(P[q]) * (1 - f) + np.array(P[q + 1]) * f; grow(p[0], p[1], way * .6 + r.choice([-1, 1]) * r.uniform(.35, .95), W[q] * r.uniform(.42, .62), long * r.uniform(.42, .66), deep + 1)
    for x, a_, wd, ln in ((1400, .04, 430, 1900), (1290, -.42, 330, 1750), (1520, .46, 340, 1700), (1200, -.92, 260, 1500), (1610, .98, 250, 1500), (1440, .22, 240, 1500)): grow(x, -40, a_, wd, ln, 0)
    arms.sort(key=lambda q: q[1][0])
    if not gold:
        L = Layer(w, h)
        for q, (P, W, d) in enumerate(arms): L.tube(P, W, BARK, 510 + q, 20 if W[0] > 300 else (12 if W[0] > 90 else 7), .30, plates=1.5 if W[0] > 90 else .6, wobble=.45)
        a = L.brushed(seed=51, length=40, width=11)
        for q in range(90): (P, W, d) = arms[int(r.integers(0, len(arms)))]; S_ = spline(P, False); p = S_[int(r.uniform(.3, .98) * (len(S_) - 1))]; n = r.uniform(60, 260); a.brush(spline([tuple(p), (p[0] + r.normal(0, 20), p[1] + n * .5), (p[0] + r.normal(0, 40), p[1] + n)], False), [5, 3, 1], PALE[int(r.integers(1, 3))], .9)
        return fades(a, top=60, low=60), {}
    a = Art(w, h)
    for q, (P, W, d) in enumerate(arms):
        S_ = spline(P, False); W_ = np.interp(np.linspace(0, 1, len(S_)), np.linspace(0, 1, len(W)), W); g = np.gradient(S_, axis=0); n = np.stack([-g[:, 1], g[:, 0]], 1) / np.maximum(1e-6, np.hypot(*g.T))[:, None]; T = np.linspace(0, 1, len(S_)); m_ = 4 if d == 0 else (2 if d == 1 else 1)
        if d == 1 and q % 2 or d == 2 and q % 3: continue
        for m in range(m_):
            u0 = (m - (m_ - 1) / 2) / max(1.2, m_ * .55); f = r.uniform(2, 5); ph = r.uniform(0, 6); line = S_ + n * (W_ * .40 * (u0 + .22 * np.sin(T * f * 3 + ph)))[:, None]; i0, i1 = int(r.uniform(0, .06) * len(S_)), int(r.uniform(.84, 1) * len(S_)); v = line[i0:i1:6]; s = 1.0 if d == 0 else (.8 if d == 1 else .55)
            if len(v) > 4: a.brush(v, [26 * s, 32 * s, 22 * s, 8 * s], (255, 140, 40), .18); a.brush(v, [7 * s, 9 * s, 7 * s, 2], (255, 196, 92), .95); a.brush(v, [2.4 * s, 3 * s, 2 * s, 1], (255, 246, 214), .95)
    return fades(a, top=60, low=60), {}


def hall(k):
    """The sides of the hall: pillars of old rock where stone has dripped for longer than anybody has lived. 1700 x 1500, hanging (0) or standing (1)."""
    w, h = 1700, 1500; L = Layer(w, h); r = RG(600 + k)
    for q in range(13):
        x = r.uniform(60, w - 60); n = r.uniform(.35, .96) * h; W = r.uniform(90, 250); P = [(x, -50), (x + r.normal(0, 14), n * .4), (x + r.normal(0, 18), n * .8), (x, n)]; V = [W, W * .72, W * .3, 6]
        if k: P = [(a_, h - b_) for a_, b_ in P]
        L.tube(P, V, FARTHER, 610 + q + 20 * k, 20, .05, plates=1.7, wobble=.4)
    a = L.brushed(seed=63 + k, length=34, width=10); return fades(a, top=0 if k else 40, low=40 if k else 0, left=150, right=150), dict(foot=h - 20) if k else {}


def island():
    """Where she comes down: a back of stone and moss in still water. 1700 x 420, top about y = 60."""
    w, h = 1700, 420; a = Art(w, h); P = spline([(20, 300), (160, 150), (420, 84), (850, 62), (1280, 82), (1540, 150), (1680, 300), (1500, 360), (850, 390), (200, 360)]); gouache(a, P, (104, 84, 80), 50, None, seed=4, along=4, rim=.9)
    foliage(a, [(x, 74 + 90 * abs((x - 850) / 760) ** 2.4, 60, 22) for x in np.arange(190, 1520, 40)], 14, LEAF_GREEN, 6, .7, heart=.5)
    for q in range(26): x = 200 + 50 * q; blades(a, x, 68 + 90 * abs((x - 850) / 760) ** 2.4, 24, 6, q)
    return fades(a, low=90), dict(top=62)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, **{f"side_{k}": (side, k) for k in range(3)}, **{f"back_{k}": (back, k) for k in range(2)}, **{f"ledge_{k}": (ledge, k) for k in range(3)}, "turf_0": (turf, 0), "turf_1": (turf, 1), "roof_0": (roof, 0), "roof_1": (roof, 1), "cap_open": (cap, 1), "cap_shut": (cap, 0), "bell": (bell, 0), "bell_lit": (bell, 1),
        "shy": (shy, 1), "shy_open": (shy, 0), "great": (great, 0), "great_gold": (great, 1), "hang": (hall, 0), "stand": (hall, 1), "island": (island,)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=86); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j and (want or j not in book)], chunksize=1): book.update(r); json.dump(book, open(f"{OUT}/pieces.json", "w"))
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
