"""
"The Ridge of Winds", played after Chapter 3: open highland above the bamboo. Sandstone, golden grass, trees the wind has shaped, woven screens that turn it,
canes that bow in it, and at the end hollow canes that hum when it comes through them. An invented place; no mark has a meaning.
    python3 art/studio/ridge_of_winds.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter5 as V5
from chapter5 import *
import heroine as Q, chapter3 as B3
OUT = f"{ROOT}/game/assets/environment/ridge"; RG = np.random.default_rng
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 15000, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 900), (700, 896), (1500, 900, 1), (1512, 200, 1), (2100, 204), (2600, 200, 1)],
          [(4300, 200, 1), (4600, 203), (4950, 200, 1), (4962, 1120, 1), (5600, 1126), (6140, 1120, 1), (6152, -560, 1), (6700, -556), (7090, -560, 1), (7102, -1230, 1), (7300, -1227), (7500, -1230, 1)],
          [(9900, -560, 1), (10100, -557), (10400, -560, 1), (10412, 300, 1), (10900, 306), (11388, 300, 1), (11400, -560, 1), (11600, -560, 1), (11612, 300, 1), (12100, 306), (12588, 300, 1), (12600, -560, 1), (13100, -640), (13700, -668), (15300, -660)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 2200, 1500, (820, 1480)
C.SOIL = [(74, 34, 24), (146, 72, 42), (206, 120, 66), (244, 186, 116)]
C.MOSS = [(96, 66, 22), (168, 122, 36), (222, 176, 62), (250, 226, 128)]
C.AIR = "ruin"
C.DEEP_EARTH = (84, 42, 30)                          # in this light even the depth of the rock is red
C.life_at = lambda x: .74
C.LEAF_GREEN, C.LEAF_GOLD = LEAF_GOLD, [(92, 62, 18), (160, 112, 30), (214, 166, 52), (248, 214, 104), (255, 242, 176)]
W_, Y_, R_, T_, O_, L_ = G_.WHITE, G_.YELLOW, G_.RED, G_.TEAL, G_.ORANGE, G_.BLUE
STRAW = [(84, 54, 22), (150, 104, 44), (204, 156, 74), (240, 204, 124), (255, 238, 184)]


def mesa(k):
    """A table hill of banded sandstone, far away; rows of marks run along its beds."""
    w, h = 1700, 760; a = Art(w, h); r = RG(k + 5); X = np.linspace(40, w - 40, 60); top = 150 + 26 * noise(X / 200 + k * 5, 0 * X, 2) + (np.where(X < w * (.30 + .1 * k), 130 * step(w * (.30 + .1 * k), w * (.18 + .1 * k), X), 0) if k else 60 * step(w * .62, w * .72, X)); side = np.minimum(X - 40, w - 40 - X); Y = top + 560 * np.clip(1 - side / 190, 0, 1) ** 1.7; S_ = np.c_[X, Y]; a.fill(np.r_[S_, [(w - 20, h), (20, h)]], (176, 98, 62)); y_at = lambda x: float(np.interp(x, X, Y))
    a.c.save(); a.c.clipPath(kit.to_path(np.r_[S_, [(w - 20, h), (20, h)]]), True)
    for i in range(3400):
        x = r.uniform(60, w - 60); v = y_at(x) + 6 + abs(r.normal(0, 190)); bed = .5 + .5 * math.sin((v + 14 * math.sin(x / 130)) / 17.0); c = mix(mix((236, 160, 98), (150, 74, 50), np.clip((v - y_at(x)) / 420, 0, 1)), (252, 208, 142), bed * .4); L = r.uniform(20, 60); a.brush(np.array([(x - L, v + r.normal(0, 3)), (x, v), (x + L, v + r.normal(0, 3))]), [2, r.uniform(6, 13), 2], c, .7)
    for i in range(60): x = r.uniform(140, w - 140); v = y_at(x) + 20; L = r.uniform(60, 260); a.brush(spline([(x, v), (x + r.normal(0, 8), v + L * .5), (x + r.normal(0, 14), v + L)], False), [7, 9, 2], (120, 60, 44), .28)
    a.c.restore()
    m = Art(w, h); xs = np.arange(150, w - 150, 12.0)
    for q, (kind, c, rr, g) in enumerate([("dot", W_, 4, 15), ("line", Y_, 4, 0), ("tooth", R_, 7, 24), ("dot", W_, 4, 15), ("dash", W_, 4, 22), ("diamond", O_, 7, 26), ("dash", W_, 4, 22)]): L = np.array([(x, y_at(x) + 40 + q * 22 + (60 if q > 3 else 0) + 5 * math.sin(x / 70)) for x in xs]); G_.row(m, L, kind, c, rr, g, q)
    G_.lay(a, m, .9, .5, k, 8, .6); yy = np.arange(h)[:, None, None]; a.px[:] = (a.px * (1 - step(h - 220, h - 10, yy.astype(float)))).astype(np.uint8); return a, dict(foot=h - 60)


def cloud(k):
    """A long flat cloud in loaded strokes, a row of dots under its lit edge."""
    w, h = 1300, 300; a = Art(w, h); r = RG(k + 9); n = 9; P = [(90 + i * (w - 180) / (n - 1), 170 - 100 * math.sin(math.pi * i / (n - 1)) * r.uniform(.45, 1)) for i in range(n)]; T = spline(P, False)
    for i in range(520): u = r.random(); x, y = T[int(u * (len(T) - 1))]; d = abs(r.normal(0, 40)); L = r.uniform(30, 120) * math.sin(math.pi * u) ** .4; c = mix((255, 248, 226), (232, 170, 138), np.clip(d / 90, 0, 1)); a.brush(np.array([(x - L, y + d + 4), (x, y + d - 3), (x + L, y + d + 4)]), [2, r.uniform(8, 22), 2], c, .8)
    for q, (kind, c) in enumerate((("dot", W_), ("dash", O_), ("dot", W_))): G_.row(a, T[8:-8] + (0, 12 + q * 13), kind, c, 3, 15, q, .75)
    return a, {}


def field(k):
    """Tall grass, a long row of it, leaning with the wind."""
    w, h = 1700, 330; a = Art(w, h); r = RG(k + 60); P = [STRAW, C.LEAF_GOLD, LEAF_RUST]
    for i in range(1900): x = r.uniform(-20, w); e = min(1, min(x + 40, w - x) / 200); H = r.uniform(110, 285) * (.45 + .55 * e); b = h - r.uniform(0, 34); s = r.uniform(26, 90); c = ramp(np.array(np.clip(r.uniform(.15, .95), 0, 1)), *P[0 if r.random() < .74 else (1 if r.random() < .7 else 2)]); M = spline([(x, b), (x + s * .3, b - H * .6), (x + s, b - H)], False); a.brush(M, [r.uniform(2.6, 5), 2.6, .5], c, .95); (r.random() < .16) and [a.brush(np.array([(M[-1][0] - j * 5, M[-1][1] + j * 8), (M[-1][0] - j * 5 + 7, M[-1][1] + j * 8 - 7)]), [4, 1], (250, 226, 160)) for j in range(5)]
    return a, dict(foot=h - 26)


def bent(k):
    """A tree the wind has written on: everything of it goes one way."""
    w, h = 1100, 820; a = Art(w, h); s = Q.Study.on(a, seed=70 + k); r = RG(k + 2); T = [(300, 800), (330, 640), (300, 500), (400, 380), (560, 310)] if k == 0 else [(260, 800), (250, 660), (330, 520), (480, 440), (680, 400)]
    M = spline(T, False); s.form(resample(kit.stroke_poly(M, [104, 74, 60, 48, 26]), 10), G_.C_["brown"], 34, None, size=.9, rim=1, contour=1.1); G_.small_bark(a, T, [100, 72, 58, 46, 26], (.16, .52), k, gap=15)
    for j in range(9): u = .42 + .06 * j; b = M[int(u * (len(M) - 1))]; e = b + (r.uniform(160, 420), r.uniform(-190, 40)); N = spline([tuple(b), tuple((b + e) / 2 + (0, -46)), tuple(e)], False); a.brush(N, [22 - j, 12, 4], (74, 44, 30)); a.brush(N - (0, 2), [8, 5, 1.5], (170, 110, 66), .7); foliage(a, [(*p, 62, 24) for p in N[len(N) // 3::9]], 21, LEAF_GOLD if j % 3 else LEAF_GREEN, k * 9 + j, 1.2, droop=.25, heart=.2)
    return a, dict(foot=790)


def post_():
    """What a screen hangs on: two forked poles with a bar between them."""
    a = Art(330, 420); s = Q.Study.on(a, seed=80)
    for x in (64, 262): s.form([(x - 15, 408), (x - 11, 230), (x - 13, 60), (x - 26, 22), (x - 8, 26), (x, 48), (x + 10, 26), (x + 26, 22), (x + 13, 60), (x + 11, 230), (x + 15, 408)], G_.C_["brown"], 12, lambda m, x=x: G_.bound(m, [(x, 405), (x, 230), (x, 60)], [30, 22, 24], (.14, .46, .76), x // 60, gap=11), size=.5, rim=1, contour=.9)
    a.brush(np.array([(22, 47), (304, 47)]), [17, 17], (70, 48, 22)); a.brush(np.array([(22, 44), (304, 44)]), [11, 11], (190, 154, 78)); a.brush(np.array([(22, 41), (304, 41)]), [3.5, 3.5], (250, 230, 160)); foliage(a, [(64, 406, 34, 6), (262, 406, 34, 6)], 14, STRAW, 3, .7, heart=0); return a, dict(foot=400, bar=44)


def mat_():
    """The woven screen itself, hung by its upper edge; it swings round the bar."""
    a = Art(330, 330); r = RG(4); x0, x1, y0, y1 = 44, 286, 18, 306; a.fill(np.array([[x0, y0], [x1, y0], [x1, y1], [x0, y1]]), (96, 66, 30)); q = 22
    for i in range(int((x1 - x0) / q)):
        for j in range(int((y1 - y0) / q)):
            c = ramp(np.array(np.clip(r.uniform(.5, .85) + (.08 if (i + j) % 2 else -.10), 0, 1)), *STRAW); x, y = x0 + (i + .5) * q, y0 + (j + .5) * q; d = 10.5
            for t in (-6, 0, 6): a.brush(np.array([(x - d, y + t), (x + d, y + t)]) if (i + j) % 2 else np.array([(x + t, y - d), (x + t, y + d)]), [5, 5.6, 5], np.clip(np.array(c) * r.uniform(.9, 1.08), 0, 255))
    m = Art(330, 330)
    for y, kind, c, rr, g in ((44, "tooth", [R_, W_], 9, 24), (66, "line", R_, 5, 0), (150, "diamond", [L_, W_, O_], 11, 30), (180, "dot", W_, 4, 15), (120, "dot", W_, 4, 15), (258, "line", R_, 5, 0), (282, "tooth", [W_, R_], 9, 24)): G_.row(m, np.array([(x0 + 10, y), ((x0 + x1) / 2, y + 1), (x1 - 10, y)]), kind, c, rr, g, int(y))
    G_.lay(a, m, .95, .25, 5, 5, .8)
    for y in (y0, y1): a.brush(np.array([(x0 - 14, y), (x1 + 14, y)]), [15, 15], (80, 54, 24)); a.brush(np.array([(x0 - 14, y - 3), (x1 + 14, y - 3)]), [7, 7], (214, 178, 96))
    return a, dict(bar=18)


def wheel():
    """A wheel of leaves that turns when wind comes to it."""
    a = Art(320, 320); s = Q.Study.on(a, seed=90); c = np.array([160., 160.])
    for j in range(8): t = j * math.pi / 4; d = np.array([math.cos(t), math.sin(t)]); n = np.array([-d[1], d[0]]); s.form([tuple(c + d * 22), tuple(c + d * 70 + n * 40), tuple(c + d * 138 + n * 30), tuple(c + d * 130 - n * 4), tuple(c + d * 70 - n * 8)], G_.C_[("red", "yellow", "white", "teal")[j % 4]], 14, lambda m, d=d, n=n: G_.row(m, np.array([c + d * 40 + n * 10, c + d * 122 + n * 14]), "dot", W_ if j % 4 != 2 else R_, 3, 11, 1), size=.4, rim=.9, contour=.8)
    a.dot(160, 160, 25, (92, 54, 32)); a.dot(158, 157, 18, (214, 158, 92)); a.dot(157, 156, 7, (250, 230, 180)); return a, {}


def organ(k):
    """Hollow canes as thick as trees, cut at a slant, open to the wind."""
    w, h = 300, 1240; a = Art(w, h); H = (1180, 960, 1080, 820, 1010)[k]; x = 150; t = (150, 126, 140, 116, 132)[k]; B3.cane(a, x, h - 6, h - H, t, [(64, 50, 24), (136, 112, 52), (206, 178, 96), (248, 228, 156)], 90 + k, 0, 0); m = Art(w, h)
    for q, u in enumerate((.10, .34, .60, .83)):
        for z, (kind, c, rr, g) in enumerate(G_.BANDS[(q + k) % 4]): y = h - H * u - z * 15; G_.row(m, np.array([(x + v * t * .46, y + 9 * (1 - v * v)) for v in np.linspace(-1, 1, 9)]), kind, c, rr * 1.35, g * 1.3, q * 7 + z)
    G_.lay(a, m, .95, .3, k, 6, .7); y = h - H; a.fill(np.array([(x + t * .5 * math.cos(q), y + 6 + 26 * math.sin(q) - 20 * math.cos(q)) for q in np.linspace(0, 6.283, 40)]), (222, 190, 110)); a.fill(np.array([(x + t * .39 * math.cos(q), y + 8 + 19 * math.sin(q) - 16 * math.cos(q)) for q in np.linspace(0, 6.283, 40)]), (34, 22, 14)); foliage(a, [(x, h - 14, t * .6, 7)], 18, STRAW, k, .9, heart=0); return a, dict(foot=h - 20, mouth=y + 6)


def told(k):
    """Slabs: a screen laid flat lets the wind go on, one hung aslant sends it up; canes bow and spring back."""
    w, h = 560, 400; a = Art(w, h); Q.Study.on(a, seed=k * 7 + 191).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("sand", "clay")[k % 2]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h)
    m.fill(np.array([[62, 146], [502, 146], [502, 338], [62, 338]]), (86, 52, 38), .95); G_.border(m, 58, 508, 116, 24, 2); G_.border(m, 58, 508, 340, 18, 0); m.fill(np.array([[282, 146], [286, 146], [286, 338], [282, 338]]), W_, .8)
    def she(x, y): m.fill(np.array([(x - 11, y), (x + 11, y), (x + 5, y - 28), (x - 5, y - 28)]), R_); m.dot(x, y - 36, 8, G_.BLACK); m.dot(x - 5, y - 45, 5, G_.BLACK); m.brush(spline([(x - 4, y - 30), (x - 22, y - 38), (x - 40, y - 34)], False), [5, 5, 2], R_)
    if k == 0:
        for x0, up in ((72, 0), (292, 1)):
            for q in (0, 1): m.brush(np.array([[x0 + 92, 336], [x0 + 92, 214]]), [6, 6], (170, 110, 60))
            m.brush(np.array([[x0 + 60, 214], [x0 + 124, 214]]) if not up else np.array([[x0 + 66, 312], [x0 + 118, 214]]), [11, 11], Y_)
            for q in range(3):
                if not up: G_.row(m, np.array([(x0 + 4, 250 + q * 24), (x0 + 200, 250 + q * 24)]), "dash", W_, 3.4, 16, q)
                else: G_.row(m, spline([(x0 + 2, 262 + q * 22), (x0 + 60, 262 + q * 18), (x0 + 96 + q * 12, 214), (x0 + 118 + q * 16, 156)], False), "dash", W_, 3.4, 16, q)
            if up: she(x0 + 172, 214)
    else:
        for x0, bow in ((76, 1), (296, 0)):
            for q in range(4): x = x0 + q * 30; m.brush(spline([(x, 336), (x, 262), (x + 14, 232), (x + 66, 226)], False) if bow else np.array([[x, 336], [x, 170]]), [7, 6, 4], G_.GREEN); G_.row(m, spline([(x, 330), (x, 262), (x + 14, 236)], False) if bow else np.array([[x, 330], [x, 180]]), "dot", W_, 2.2, 13, q)
            if bow: she(x0 + 112, 220); G_.row(m, np.array([(x0, 186), (x0 + 190, 186)]), "dash", W_, 3.4, 16)
            else: she(x0 + 160, 206); G_.row(m, np.array([(x0 + 160, 300), (x0 + 160, 226)]), "tooth", Y_, 7, 20)
    G_.lay(a, m, .98, .26, 195 + k, floor=.8); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, STRAW if x % 3 else LEAF_GOLD, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "mesa_0": (mesa, 0), "mesa_1": (mesa, 1), "cloud_0": (cloud, 0), "cloud_1": (cloud, 1), "field_0": (field, 0), "field_1": (field, 1), "bent_0": (bent, 0), "bent_1": (bent, 1), "stand": (post_,), "screen": (mat_,), "wheel": (wheel,), **{f"organ_{k}": (organ, k) for k in range(5)}, "wind_0": (told, 0), "wind_1": (told, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
