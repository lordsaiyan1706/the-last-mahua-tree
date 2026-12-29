"""
"The Water Stairs", played in the middle of Chapter 2: ground cut into pools, the great leaf that floats, the wheel that calls the water, painted slabs.
An invented place; no mark has a meaning.      python3 art/studio/water_stairs.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter5 as V5
from chapter5 import *
OUT = f"{ROOT}/game/assets/environment/stairs"; RG = np.random.default_rng
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 14600, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 900), (500, 905), (900, 900, 1), (912, 1300, 1), (1400, 1304), (1888, 1300, 1), (1900, 745, 1), (2068, 748, 1), (2080, 690, 1), (2280, 694), (2500, 690, 1), (2512, 1060, 1), (3000, 1064), (3488, 1060, 1), (3500, 690, 1), (4000, 690), (4400, 690, 1), (4412, 1060, 1),
           (5488, 1060, 1), (5500, 690, 1), (6200, 694), (6900, 690, 1), (6912, 1090, 1), (7888, 1090, 1), (7900, 690, 1), (8500, 690, 1), (8512, 1090, 1), (9488, 1090, 1), (9500, 340, 1), (9900, 343), (10300, 340, 1), (10312, 780, 1), (11500, 786), (12588, 780, 1),
           (12600, -90, 1), (13500, -94), (14900, -90)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 1710, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(38, 26, 18), (84, 58, 36), (138, 98, 56), (212, 166, 100)]
C.AIR = "river"
C.life_at = lambda x: .9
LEAFC = [(40, 74, 40), (70, 112, 48), (108, 146, 58), (154, 176, 74), (226, 218, 128)]


def leaf_raft():
    """A lily leaf as wide as a room: a dish with a turned-up rim. Its top is flat, so that a stone will slide on it."""
    a = Art(420, 170); s = __import__("heroine").Study.on(a, seed=4); y = 48
    for k, (x, l) in enumerate(((120, 96), (200, 112), (280, 92), (330, 60))): a.brush(spline([(x, y + 20), (x + 10 * (-1) ** k, y + 20 + l * .5), (x - 6, y + 20 + l)], False), [7, 5, 2], (62, 84, 48))
    s.form([(24, y - 4), (60, y + 26), (210, y + 40), (360, y + 26), (396, y - 4), (300, y + 6), (120, y + 6)], [(34, 48, 34), (74, 58, 52), (122, 74, 66), (164, 104, 84), (222, 168, 130)], 26, lambda m: [G_.row(m, spline([(48, y + 12 + q), (210, y + 26 + q), (372, y + 12 + q)], False), k_, c, r, g, q) for q, (k_, c, r, g) in enumerate((("dot", G_.WHITE, 2.8, 12),))], size=.5, contour=.9)
    s.form([(20, y - 10), (60, y - 22), (210, y - 26), (360, y - 22), (400, y - 10), (360, y + 6), (210, y + 12), (60, y + 6)], LEAFC, 18, lambda m: [G_.row(m, np.array([[210, y - 6], [210 + 186 * math.cos(t), y - 7 + 15 * math.sin(t)]]), "dot", G_.YELLOW, 2.0, 11, k) for k, t in enumerate(np.linspace(0, 6.283, 13)[:-1])], size=.5, contour=.9)
    G_.row(a, spline([(26, y - 12), (62, y - 22), (210, y - 26), (358, y - 22), (394, y - 12)], False), "dot", G_.WHITE, 2.6, 12, 2, .8); return a, dict(top=26, half=176)


def sluice(on):
    """The wheel that calls the water: a stone disc on a post, waves cut in it. 0 at rest, 1 with the water here."""
    a = Art(260, 320); c = (130, 128); kit.shape(a, np.array([(108, 150), (152, 150), (164, 308), (96, 308)], float), (118, 74, 44), volume=14, light=.7, ink=4, seed=1, rim=.7); ring = lambda q: np.array([(c[0] + q * math.cos(t), c[1] + q * math.sin(t)) for t in np.linspace(0, 6.283, 40)[:-1]])
    kit.shape(a, ring(104), (146, 150, 138) if on else (128, 112, 90), volume=28, light=.65, ink=5, seed=2, rim=.8); m = Art(260, 320); k = 1.0 if on else .6
    G_.row(m, ring(90), "dot", G_.WHITE, 4, 16, 1, k); G_.row(m, ring(76), "line", G_.BLUE if on else G_.RED, 5, 0, 2, k)
    for j in range(4): G_.row(m, np.array([(74 + q * 8, 100 + j * 18 + 5 * math.sin(q * .9)) for q in range(15)]), ("line", "dot")[j % 2], ((120, 214, 226), G_.WHITE)[j % 2] if on else (G_.YELLOW, G_.WHITE)[j % 2], 3.6, 12, j, k)
    G_.lay(a, m, .97, .2, 5, floor=.75)
    if on: kit.halo_glow(a, *c, 70, (120, 220, 226), .35)
    for j in range(6): t = j * math.pi / 3 + .3; kit.shape(a, stroke_poly(np.array([(c[0] + 98 * math.cos(t), c[1] + 98 * math.sin(t)), (c[0] + 122 * math.cos(t), c[1] + 122 * math.sin(t))]), [16, 13]), (128, 78, 44), volume=8, light=.7, ink=3.2, seed=j, rim=.8)
    return a, dict(foot=304)


def told(k):
    """Slabs: one water, two pools; a leaf that lifts; a stone upon a leaf."""
    w, h = 560, 400; a = Art(w, h); Q = __import__("heroine"); Q.Study.on(a, seed=k * 7 + 61).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("sand", "clay", "brown")[k]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h)
    F_ = np.array([[62, 146], [502, 146], [502, 338], [62, 338]]); m.fill(F_, (222, 188, 116), .95); G_.border(m, 58, 508, 116, 24, 0); G_.border(m, 58, 508, 340, 18, 1)
    def pool(x0, x1, top, floor, wet):
        m.fill(np.array([[x0, top], [x1, top], [x1, floor], [x0, floor]]), (74, 52, 40), .95)
        if wet is not None: m.fill(np.array([[x0 + 4, wet], [x1 - 4, wet], [x1 - 4, floor - 3], [x0 + 4, floor - 3]]), G_.BLUE, .95); [G_.row(m, np.array([[q, y + 3 * math.sin(q * .2)] for q in range(int(x0) + 10, int(x1) - 6, 9)]), ("dot", "line")[j % 2], (G_.WHITE, G_.TEAL)[j % 2], 2.6, 11, j) for j, y in enumerate(np.arange(wet + 10, floor - 6, 16))]
    leaf = lambda x, y: (m.brush(np.array([[x - 38, y], [x + 38, y]]), [9, 9], G_.GREEN), G_.row(m, np.array([[x - 34, y], [x + 34, y]]), "dot", G_.WHITE, 2, 10)); block_ = lambda x, y: (m.fill(np.array([(x - 20, y), (x - 20, y - 38), (x + 20, y - 38), (x + 20, y)]), G_.RED), G_.row(m, np.array([[x - 14, y - 19], [x + 14, y - 19]]), "diamond", G_.WHITE, 5, 14))
    def she(x, y): m.fill(np.array([(x - 11, y), (x + 11, y), (x + 5, y - 28), (x - 5, y - 28)]), G_.RED); m.dot(x, y - 36, 8, G_.BLACK); m.dot(x - 5, y - 45, 5, G_.BLACK)
    if k == 0: pool(96, 246, 220, 326, 236); pool(318, 468, 220, 326, None); [G_.row(m, spline([(250, 200 + q * 6), (282, 180 + q * 6), (314, 200 + q * 6)], False), "dash", G_.TEAL, 3, 11, q) for q in range(2)]
    elif k == 1: pool(96, 246, 200, 326, None); leaf(171, 320); she(171, 314); pool(318, 468, 200, 326, 224); leaf(393, 220); she(393, 214)
    else: pool(200, 360, 240, 326, 258); leaf(280, 254); block_(280, 249); she(280, 209); m.fill(np.array([[364, 180], [500, 180], [500, 336], [364, 336]]), (120, 84, 54), .95); m.fill(np.array([[64, 250], [196, 250], [196, 336], [64, 336]]), (120, 84, 54), .95)
    G_.lay(a, m, .98, .30, 80 + k, floor=.75); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN if x % 3 else LEAF_GOLD, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


def basin(k):
    """A pool's far wall of old dressed stone, with a painted band where the water stands."""
    w, h = 1160, 520; a = Art(w, h); a.fill(np.array([[0, 30], [w, 30], [w, h], [0, h]]), (30, 22, 18))
    for j in range(8): course(a, -6, 24 + j * 62, w + 12, 64, 8 + (j + k) % 3, 900 + k * 60 + j, .45 if j < 2 else .25)
    marks(a, 0, w, 74, (2, 1, 0)[k % 3], al=.66, s=1.0); yy = np.arange(h)[:, None, None] / h; a.px[..., :3] = np.clip(a.px[..., :3] * (np.clip(.74 - .40 * yy, .3, 1) * np.array([.92, .97, .94])), 0, a.px[..., 3:4]).astype(np.uint8)
    foliage(a, [(x, 34, 60, 13) for x in range(30, w, 90)], 18, LEAF_GREEN, k, .7, bright=.85, heart=0); return a, {}


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "leaf_raft": (leaf_raft,), "sluice_rest": (sluice, 0), "sluice_here": (sluice, 1), **{f"water_{k}": (told, k) for k in range(3)}, "basin_0": (basin, 0), "basin_1": (basin, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
