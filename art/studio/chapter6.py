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
C.BOTTOM, C.DEEPEST = 2300, 1800
C.SOIL = [(36, 22, 16), (82, 52, 35), (134, 90, 57), (206, 152, 96)]
C.AIR = "heart"
C.life_at = lambda x: .8
RG = np.random.default_rng


def heart(lit):
    """A seed the size of a house, held in roots. Asleep it is wood; awake there is light between the plates."""
    w = h = 900; a = Art(w, h); L = Layer(w, h); r = RG(3)
    for q in range(16):
        t = q / 16 * 6.283 + r.normal(0, .1); x, y = 450 + 420 * math.cos(t), 450 + 440 * math.sin(t); m = (450 + 270 * math.cos(t + .5), 450 + 300 * math.sin(t + .5)); L.tube([(x * 1.06 - 27, y * 1.06 - 27), m, (450 + 150 * math.cos(t + 1.3), 450 + 210 * math.sin(t + 1.3))], [7, r.uniform(38, 58), 14], wild.SAL, q, 6, .1, plates=1.2)
    if lit: a.dot(450, 450, 300, (255, 196, 110), .30, blur=90); a.dot(450, 450, 180, (255, 214, 140), .5, blur=50)
    a.over(L.brushed(density=.7)); P = spline([(450, 190), (560, 280), (606, 440), (560, 610), (450, 716), (340, 610), (294, 440), (340, 280)]); a.fill(P, (40, 28, 22)); a.c.save(); a.c.clipPath(kit.to_path(P), True)
    for i in range(9):
        y = 220 + i * 58
        for j in range(-3, 4):
            x = 450 + (j + (i % 2) * .5) * 78; q = 1 - ((x - 450) / 170) ** 2 * .5; S = spline([(x, y - 36), (x + 36, y + 2), (x, y + 44), (x - 36, y + 2)]); a.fill(S, np.array((112, 84, 58)) * (.62 + .5 * q) if not lit else np.array((150, 108, 66)) * (.7 + .5 * q)); a.line(S, (255, 206, 128) if lit else (30, 22, 18), 7 if lit else 6, .95, closed=True)
            [a.dot(x + dx, y + 4 + dy, 3.6, (232, 206, 150) if lit else (150, 126, 92), .8) for dx, dy in ((0, -12), (-9, 2), (9, 2), (0, 16))]
    a.brush(spline([(350, 250), (310, 440), (350, 640)], False), [20, 70, 20], (14, 10, 12), .5, blur=20); a.c.restore()
    for q in range(5): t = -2.4 + q * 1.15; a.brush(spline([(450 + 330 * math.cos(t), 450 + 350 * math.sin(t)), (450 + 190 * math.cos(t + .4), 450 + 250 * math.sin(t + .4)), (450 + 60 * math.cos(t + 1.2), 450 + 190 * math.sin(t + 1.2))], False), [4, 30, 6], (46, 37, 31))
    return a, {}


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


JOBS = {"limb": (limb,), **{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "heart_asleep": (heart, 0), "heart_awake": (heart, 1), "pan": (pan,), "beam": (beam,), "inner_0": (inner, 0), "inner_1": (inner, 1), "perch_0": (perch, 0), "perch_1": (perch, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
