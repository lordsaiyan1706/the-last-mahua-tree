"""
Chapter 6, "The Heart of the Mahua": ground, the heart among the roots, the balance, the inside of the tree.
    python3 art/studio/chapter6.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import wild
OUT = f"{ROOT}/game/assets/environment/chapter6"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 15000, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 900), (900, 912), (2100, 896), (3200, 904), (3900, 900, 1)], [(5600, 900, 1), (5900, 902), (6140, 900, 1), (6150, 1210, 1), (6450, 1210, 1), (6460, 900, 1), (7300, 906), (8250, 900, 1), (8262, 1480, 1), (8900, 1490), (9438, 1480, 1), (9450, 900, 1), (10600, 908), (12000, 900), (15200, 904)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 1790, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(36, 22, 16), (82, 52, 35), (134, 90, 57), (206, 152, 96)]
C.AIR = "heart"; C.HONOURED = ((300, 850), (9600, 10500), (13000, 14400))
C.life_at = lambda x: .8
RG = np.random.default_rng


def heart(lit):
    """A seed the size of a house, held in roots. Asleep it is wood; awake there is light between the plates."""
    w = h = 900; a = Art(w, h); L = Layer(w, h); r = RG(3)
    for q in range(16):
        t = q / 16 * 6.283 + r.normal(0, .1); x, y = 450 + 420 * math.cos(t), 450 + 440 * math.sin(t); m = (450 + 270 * math.cos(t + .5), 450 + 300 * math.sin(t + .5)); L.tube([(x * 1.06 - 27, y * 1.06 - 27), m, (450 + 150 * math.cos(t + 1.3), 450 + 210 * math.sin(t + 1.3))], [7, r.uniform(38, 58), 14], wild.SAL, q, 6, .1, plates=1.2)
    if lit: a.dot(450, 450, 300, (255, 196, 110), .30, blur=90); a.dot(450, 450, 180, (255, 214, 140), .5, blur=50)
    a.over(L.brushed(density=.7)); P = spline([(450, 190), (560, 280), (606, 440), (560, 610), (450, 716), (340, 610), (294, 440), (340, 280)]); a.fill(P, (36, 24, 18)); a.c.save(); a.c.clipPath(kit.to_path(P), True)
    if lit: a.dot(450, 450, 210, (255, 176, 84), .9, blur=60)
    warm, cold = ((214, 150, 84), (92, 46, 26)) if lit else ((150, 106, 70), (58, 38, 28))
    for i in range(10):                                                              # plates of old wood, each with its own light: a round body, lit from above on the right
        y = 200 + i * 56
        for j in range(-3, 4):
            x = 450 + (j + (i % 2) * .5) * 76; u = (x - 440) / 165; b = max(0., 1 - (u - .28) ** 2 * .95) * (1.08 - .42 * (y - 190) / 520); c = np.array(cold) + (np.array(warm) - np.array(cold)) * np.clip(b, 0, 1); hw = 33 * math.sqrt(max(.12, 1 - min(.98, abs(u)) ** 2 * .7))
            S_ = spline([(x, y - 34), (x + hw, y + 2), (x, y + 42), (x - hw, y + 2)]); a.fill(S_, c * .72); a.c.save(); a.c.clipPath(kit.to_path(S_), True)
            for q in range(26):                                                      # strokes along the grain
                v = r.uniform(-34, 40); xx = x + r.uniform(-hw, hw); k = 1.12 - .010 * (v + 34) + r.normal(0, .10); a.brush(np.array([[xx - 3, y + v - 13], [xx + r.normal(0, 3), y + v + 13]]), [2, r.uniform(4, 9), 1.5], np.clip(c * k, 0, 255), .62)
            a.brush(np.array([[x - hw * .7, y - 6], [x, y - 28], [x + hw * .8, y - 5]]), [1.5, 5, 1.5], np.clip(c * 1.5 + 14, 0, 255), .55); a.brush(np.array([[x - hw * .8, y + 10], [x, y + 37], [x + hw * .8, y + 10]]), [2, 9, 2], (20, 12, 10), .5); a.c.restore()
            if lit: a.line(S_, (255, 214, 138), 5, .85, closed=True)
            [a.dot(x + dx, y + 4 + dy, 3.2, (250, 222, 160) if lit else np.clip(c * 1.35, 0, 255), .75) for dx, dy in ((0, -11), (-8, 2), (8, 2), (0, 15))]
    a.brush(spline([(330, 250), (296, 440), (336, 650)], False), [30, 92, 30], (12, 8, 10), .62, blur=22); a.brush(spline([(380, 700), (450, 716), (530, 690)], False), [30, 70, 30], (12, 8, 10), .55, blur=20); a.brush(spline([(500, 238), (572, 330), (590, 430)], False), [4, 13, 4], (255, 214, 150), .20, blur=6); a.c.restore()
    F = Layer(w, h)                                                                  # and the roots that hold it, over it
    for q in range(5): t = -2.4 + q * 1.15; F.tube([(450 + 330 * math.cos(t), 450 + 350 * math.sin(t)), (450 + 190 * math.cos(t + .4), 450 + 250 * math.sin(t + .4)), (450 + 60 * math.cos(t + 1.2), 450 + 190 * math.sin(t + 1.2))], [6, 32, 7], wild.SAL, 20 + q, 6, .25, plates=1.1)
    a.over(F.brushed(density=.75)); return a, {}


def pan():
    a = Art(360, 90)
    for i in range(9): x = 20 + i * 36; a.fill(spline([(x, 24, 1), (x + 33, 22, 1), (x + 33, 50, 1), (x, 52, 1)]), np.array((142, 88, 50)) * (.85 + .3 * ((i * 7) % 5) / 5)); a.line(np.array([[x + 2, 26], [x + 31, 24]]), (232, 178, 112), 3, .85)
    a.brush(np.array([(14, 58), (346, 58)]), [15, 15], (84, 48, 30)); return a, dict(top=22)


def beam():
    L = Layer(1000, 200); L.tube([(10, 120), (260, 92), (500, 84), (760, 94), (990, 122)], [44, 60, 74, 58, 40], wild.SAL, 5, 7, .2, plates=1.3); a = G_.small_bark(L.brushed(density=.7), [(10, 120), (260, 92), (500, 84), (760, 94), (990, 122)], [44, 60, 74, 58, 40], (.16, .33, .62, .80), 1, 9); a.dot(500, 86, 24, (58, 32, 22)); a.dot(500, 86, 13, (214, 150, 88)); return a, {}


def inner(k):
    """The living wall inside the trunk: long folds of wood, running up."""
    L = Layer(700, 1500); r = RG(30 + k)
    for q in range(7): x = 60 + q * 98 + r.normal(0, 14); L.tube([(x, 1540), (x + r.normal(0, 40), 1000), (x + r.normal(0, 50), 500), (x + r.normal(0, 40), -40)], [r.uniform(110, 150), 118, 128, 116], wild.SAL, q + 10 * k, 12, .1, plates=1.6)
    a = L.brushed(density=.6, length=40); m = Art(700, 1500); [[G_.row(m, spline([(40, y + q * 19), (200, y - 26 + q * 19), (350, y + 8 + q * 19), (520, y - 22 + q * 19), (660, y + q * 19)], False), kind, c, r_, g_, q) for q, (kind, c, r_, g_) in enumerate(G_.BANDS[(z + k) % 4])] for z, y in enumerate((260, 760, 1220))]; G_.lay(a, m, .82, .6, k); X = np.arange(700.0); a.px[:] = (a.px * (step(0, 60, X) * (1 - step(640, 699, X)))[None, :, None]).astype(np.uint8); return a, {}


def perch(k):
    """A shelf of living wood growing out of the wall."""
    w = (380, 520)[k]; L = Layer(w, 190); L.tube([(16, 92), (w * .22, 78), (w * .5, 62), (w * .8, 58), (w - 14, 66)], [12, 74, 62, 44, 14], wild.SAL, 7 + k, 6, .45, plates=1.0); a = G_.small_bark(L.brushed(density=.8), [(16, 92), (w * .22, 78), (w * .5, 62), (w * .8, 58), (w - 14, 66)], [12, 74, 62, 44, 14], (.30, .60), k, 8)
    for q in range(5 + k * 2): x = 50 + q * 70; wild.spray(a, [(x, 74), (x + 6, 110), (x - 4, 130 + 24 * (q % 2))], 4, 19, wild.LEAF_, q, 0, 7)
    return a, dict(top=36, half=w / 2 - 18)


def limb():
    """The great bough in the crown that she comes out on."""
    L = Layer(2600, 420); L.tube([(24, 176), (260, 140), (700, 122), (1300, 126), (1950, 104), (2590, 70)], [14, 120, 190, 168, 128, 54], wild.SAL, 11, 10, .4, plates=1.6); L.tube([(700, 140), (900, 260), (1150, 330)], [90, 60, 14], wild.SAL, 12, 6, .3); a = L.brushed(density=.6)
    for q in range(16): x = 120 + q * 150; wild.spray(a, [(x, 180), (x + 10, 250), (x - 6, 290 + 60 * (q % 3))], 5, 24, wild.LEAF_, q, 0, 8)
    return a, dict(top=62)


def cloud(k):
    """A bank of cloud in dry brush, light from below on the right, as at sunrise. Grey-white: the air of the hour gives it its colour."""
    w, h = 1500, 520; a = Art(w, h); r = RG(70 + k); n = (9, 7, 11)[k]
    puffs = sorted(((r.uniform(.10, .90) * w, h * (.52 + .16 * math.sin(q * 1.7 + k)) + r.normal(0, 26), r.uniform(60, 150)) for q in range(n * 3)), key=lambda q: q[1])
    for x, y, s in puffs:
        s *= .35 + .65 * math.sin(math.pi * x / w)
        for q in range(34):
            t = r.uniform(0, 6.283); d = s * math.sqrt(r.random()); X, Y = x + d * 1.5 * math.cos(t), y + d * .62 * math.sin(t); up = -math.sin(t) * d / s; L_ = r.uniform(26, 80); v = 188 + 40 * (-up) * .6 + 26 * (X / w - .5) + r.normal(0, 9)
            a.brush(spline([(X - L_, Y + r.normal(0, 6)), (X, Y - 5), (X + L_, Y + r.normal(0, 6))], False), [2, r.uniform(9, 26), 2], np.clip(np.array([v * 1.02, v * .985, v * .95]), 0, 255), .34)
    for q in range(26): x = r.uniform(.1, .85) * w; y = h * .74 + r.normal(0, 22); a.brush(np.array([[x, y], [x + r.uniform(60, 220), y + r.normal(0, 8)]]), [1.5, 7, 1.5], (255, 246, 226), .30)
    yy = np.linspace(0, 1, h)[:, None]; xx = np.linspace(0, 1, w)[None]; fade = np.clip(np.sin(np.pi * xx) * 2.4, 0, 1) * np.clip(np.sin(np.pi * yy) * 1.7, 0, 1); a.px[:] = (a.px * fade[..., None]).astype(np.uint8); return a, {}


def pipe(front):
    """A hollow root: four strands grown round an empty place, with gaps to look in through. What is inside is drawn between the back and the front."""
    L = Layer(320, 1480); Y = np.linspace(1500, -30, 13)
    for q in ((0, 2) if front else (1, 3)):
        ph = q * math.pi / 2; X = 160 + 84 * np.sin(Y / 236 + ph) + 7 * np.sin(Y / 61 + q); keep = [(float(x), float(y)) for x, y in zip(X, Y)]; L.tube(keep, [58 - 14 * abs(i / 12 - .5) + (26 if i < 2 else 0) for i in range(13)], wild.SAL, 40 + q, 9, .3, plates=1.2)
    a = L.brushed(density=.75)
    if front:
        for q in range(9): x, y = 60 + (q * 83) % 210, 90 + q * 156; wild.spray(a, [(x, y), (x + 8, y + 44), (x - 6, y + 84)], 4, 20, wild.LEAF_, q, 0, 7)
    else: a.px[..., :3] = (a.px[..., :3] * .58).astype(np.uint8)
    return a, {}


def knot():
    """Where two roots have grown through the hollow one and closed it."""
    L = Layer(560, 260); L.tube([(10, 170), (150, 126), (290, 134), (420, 96), (550, 60)], [30, 66, 88, 62, 24], wild.SAL, 51, 8, .3, plates=1.3); L.tube([(20, 60), (150, 100), (280, 128), (410, 150), (548, 196)], [22, 52, 82, 58, 28], wild.SAL, 52, 8, .3, plates=1.3); a = G_.small_bark(L.brushed(density=.8), [(10, 170), (150, 126), (290, 134), (420, 96), (550, 60)], [30, 66, 88, 62, 24], (.3, .5, .7), 2, 9)
    for q in range(6): x = 90 + q * 74; wild.spray(a, [(x, 150), (x + 6, 196), (x - 6, 226)], 4, 19, wild.LEAF_, q, 0, 7)
    return a, {}


def seed(on):
    """A seed with a wing, pale; and warm, once it has been where the veins meet."""
    a = Art(160, 160); c = ((196, 214, 226), (255, 206, 112))[on]; kit.halo_glow(a, 80, 84, 66, ((150, 190, 230), (255, 176, 80))[on], .42)
    a.fill(spline([(76, 92), (70, 60), (84, 26), (116, 10), (138, 20), (128, 48), (104, 74)]), tuple(int(v * .88) for v in c), .92); [a.line(spline([(80, 88), (84 + q * 9, 56 - q * 4), (104 + q * 13, 20 + q * 7)], False), (255, 255, 255), 2.2, .75) for q in (0, 1, 2)]
    a.fill(spline([(64, 82), (86, 80), (98, 98), (90, 118), (70, 122), (56, 106)]), c); a.fill(spline([(70, 90), (84, 90), (88, 102), (78, 112), (66, 104)]), (255, 252, 238), .9)
    return a, {}


JOBS = {"pipe_0": (pipe, 0), "pipe_1": (pipe, 1), "knot": (knot,), "seed_0": (seed, 0), "seed_1": (seed, 1), "limb": (limb,), **{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "cloud_0": (cloud, 0), "cloud_1": (cloud, 1), "cloud_2": (cloud, 2), "heart_asleep": (heart, 0), "heart_awake": (heart, 1), "pan": (pan,), "beam": (beam,), "inner_0": (inner, 0), "inner_1": (inner, 1), "perch_0": (perch, 0), "perch_1": (perch, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
