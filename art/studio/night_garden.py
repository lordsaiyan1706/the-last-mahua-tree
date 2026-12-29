"""
"The Night Garden", played in the middle of Chapter 4: ground, flowers that keep a light, boughs that are only there in the dark, a moonflower
on a stone, the flower that shines when the moon finds it, the great one, and three painted slabs. An invented place; no mark has a meaning.
    python3 art/studio/night_garden.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter4 as V4
from chapter4 import *
import chapter5 as V5
OUT = f"{ROOT}/game/assets/environment/garden"; RG = np.random.default_rng
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 18600, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 900), (700, 906), (1520, 900, 1)], [(2700, 900, 1), (3200, 905), (3720, 900, 1)], [(4860, 900, 1), (5300, 904), (5720, 900, 1)],
          [(7050, 900, 1), (8600, 904), (10600, 898), (12640, 900, 1), (12650, 280, 1), (13800, 284), (15320, 280, 1)], [(16900, 280, 1), (17600, 276), (18900, 280)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 1710, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(26, 22, 34), (56, 48, 68), (94, 80, 96), (168, 142, 138)]
C.AIR = "night"
PALE = [(190, 206, 240), (150, 174, 226), (214, 196, 232)]


def petals(a, cx, cy, n, L, wide, a0, a1, cols, seed=0, dots=True, k=1.0):
    order = sorted(range(n), key=lambda j: -abs(j - (n - 1) / 2))
    for j in order:
        t = a0 + (a1 - a0) * (j + .5) / n; b = np.array([cx, cy]); d = np.array([math.cos(t), math.sin(t)]); m = np.array([-d[1], d[0]]); q = L * (1 - .10 * (j % 2)); tip = b + d * q; M = b + d * q * .55; W = q * wide
        kit.shape(a, spline([tuple(b - m * W * .3), tuple(M - m * W), (*tip, 1), tuple(M + m * W), tuple(b + m * W * .3)]), tuple(np.array(cols[j % len(cols)]) * k), (lambda l, f, b=b, M=M, tip=tip, m=m, W=W: [G_.row(l, spline([b + m * s * W * .2, M + m * s * W * .5, tip], False), "dot", G_.WHITE if s else G_.YELLOW, min(6.5, max(1.6, L * .017)), min(26, L * .085), 1, .9 * k) for s in (-1, 0, 1)]) if dots else None, volume=L * .12, light=.6, ink=3, seed=seed + j, rim=.5)


def lantern():
    """A flower like a bowl. It keeps a light that is brought to it. Frame 0 empty, 1 with a light."""
    sh = Art(520, 420)
    for f in (0, 1):
        a = Art(260, 420); k = 1.0 if f else .55
        kit.tube(a, spline([(150, 416), (162, 330), (122, 250), (130, 168)], False), [22, 18, 14, 12], [(1, (52, 92, 92), "dots", kit.CREAM), (1, (70, 86, 52), "leafs", kit.LEAF)], seed=3, ink=4); kit.leaf(a, 150, 340, 88, -25, (62, 104, 96), (60, 84, 52), seed=1); kit.leaf(a, 132, 270, 74, -160, (62, 104, 96), (60, 84, 52), seed=2)
        if f: kit.halo_glow(a, 130, 96, 120, (255, 206, 120), .75)
        petals(a, 130, 172, 5, 118, .30, -2.62, -.52, [(150, 126, 190), (118, 104, 172)], 1, k=k)
        if f: a.dot(130, 104, 34, (255, 240, 190), .95, blur=9)
        petals(a, 130, 178, 5, 84, .36, -2.86, -.28, [(196, 164, 214), (168, 134, 200)], 9, k=k); sh.over(a, f * 260, 0)
    return sh, dict(frames=2, foot=416, bowl=[130, 104])


def shy(k):
    """A bough that is there only while no light touches it: blue-grey wood and pale leaves."""
    b, info = C.bough_platform(k); px = b.px.astype(np.float32); al = px[..., 3:4]; g = px[..., :3].mean(-1, keepdims=True); px[..., :3] = np.clip((g * .55 + px[..., :3] * .45) * np.array([.72, .84, 1.34]), 0, al); b.px[:] = px.astype(np.uint8); r = RG(k)
    for x in np.linspace(120, b.w - 120, 6): q = r.uniform(9, 13); [b.dot(x + q * math.cos(t), 62 + q * .8 * math.sin(t), q * .62, (224, 214, 246)) for t in np.linspace(0, 6.283, 6)[:-1]]; b.dot(x, 62, q * .42, (250, 214, 130))
    return b, info


def rose_dots(k):
    """What light shows of it: nothing but a few rose-coloured points."""
    a, info = V4.dotted(k); px = a.px.astype(np.float32); lum = px[..., :3].max(-1, keepdims=True); px[..., :3] = lum * np.array([1.0, .46, .60]); a.px[:] = np.clip(px, 0, px[..., 3:4]).astype(np.uint8); return a, info


def planter():
    """The stone the moonflower grows from: it can be pushed."""
    a = Art(190, 190); V5.block(a, 14, 14, 160, 160, 9, (126, 128, 158), .3); m = Art(190, 190)
    for y, kind, c, r, g in ((44, "dot", G_.WHITE, 3.4, 13), (62, "line", G_.BLUE, 5, 0), (92, "diamond", [G_.TEAL, G_.WHITE, G_.ROSE], 9, 27), (122, "line", G_.BLUE, 5, 0), (140, "dot", G_.WHITE, 3.4, 13)): G_.row(m, np.array([[28, y], [160, y]]), kind, c, r, g, 1)
    G_.lay(a, m, .96, .2, 2, floor=.75); foliage(a, [(60, 18, 34, 8), (130, 18, 34, 8)], 17, LEAF_GREEN, 1, 1, heart=0); return a, dict(foot=174)


def lamp_flower():
    """The flower that shines over a whole wall when the moon finds it. Frame 0 shut, 1 open."""
    sh = Art(840, 460)
    for f in (0, 1):
        a = Art(420, 460); k = 1.0 if f else .5; kit.tube(a, spline([(210, 456), (196, 390), (214, 330)], False), [40, 30, 24], [(1, (52, 92, 92), "dots", kit.CREAM), (1, (70, 86, 52), "leafs", kit.LEAF)], seed=5, ink=4)
        for x, t in ((206, -165), (208, -14)): kit.leaf(a, x, 420, 120, t, (62, 104, 96), (60, 84, 52), seed=x)
        if f: kit.halo_glow(a, 210, 230, 210, (214, 230, 255), .7); petals(a, 210, 336, 9, 196, .22, -3.0, -.14, PALE, 2, k=k); petals(a, 210, 336, 6, 130, .28, -2.6, -.54, [(250, 226, 170), (240, 200, 140)], 20, k=k); a.dot(210, 298, 30, (255, 252, 230), .95, blur=8)
        else: petals(a, 210, 336, 5, 190, .20, -1.95, -1.19, PALE, 2, k=k)
        sh.over(a, f * 420, 0)
    return sh, dict(frames=2, foot=452)


def great(f):
    """The great night flower. Asleep it is a hill of folded leaves; awake it holds the moon."""
    w, h = 1300, 1100; a = Art(w, h); k = 1.0 if f else .42; c = (650, 900)
    for q, (x0, x1) in enumerate(((180, 60), (330, 250), (520, 480), (780, 820), (960, 1050), (1110, 1240))): kit.tube(a, spline([(650 + (x0 - 650) * .3, 900), ((650 + x0) / 2, 1010), (x1, 1092)], False), [70, 56, 16], [(1, (46, 66, 72), "dots", (150, 180, 190)), (1, (54, 62, 52), "leafs", (90, 110, 60))], seed=q, ink=5)
    if f:
        kit.halo_glow(a, 650, 560, 560, (226, 236, 255), .55); petals(a, *c, 13, 700, .14, -2.80, -.34, PALE, 1, k=k); petals(a, *c, 10, 560, .17, -2.90, -.24, [(196, 150, 206), (232, 190, 214), (170, 140, 210)], 30, k=k); petals(a, *c, 8, 420, .20, -2.75, -.39, [(250, 214, 150), (244, 178, 110)], 60, k=k); petals(a, *c, 6, 260, .26, -2.6, -.54, [(255, 240, 200), (255, 222, 160)], 80, k=k); a.dot(650, 770, 92, (255, 252, 232), .96, blur=22)
    else: petals(a, *c, 7, 700, .15, -2.05, -1.09, [(150, 164, 206), (126, 132, 184)], 1, k=k); petals(a, *c, 5, 560, .19, -1.95, -1.19, [(166, 128, 176), (140, 112, 170)], 30, k=k); petals(a, *c, 6, 380, .24, -2.9, -.24, [(80, 118, 112), (62, 92, 84)], 60, k=.7)
    return a, dict(foot=1084, heart=[650, 770])


def told(k):
    """Slabs: a light left behind; what the light hides; a stone's shadow. Gold is lit, blue is dark."""
    w, h = 560, 400; a = Art(w, h); Q = __import__("heroine"); Q.Study.on(a, seed=k * 7 + 31).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("sand", "brown", "clay")[k]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h); GOLD, DARK = (206, 142, 48), (36, 52, 92)
    L_ = np.array([[62, 146], [276, 146], [276, 338], [62, 338]]); m.fill(L_, GOLD, .95); m.fill(L_ + (226, 0), DARK, .95); G_.border(m, 58, 508, 116, 24, 0); G_.border(m, 58, 508, 340, 18, 1)
    def bowl(x, y, lit): m.brush(np.array([[x, 336], [x, y]]), [5, 4], G_.GREEN); m.fill(np.array([(x - 24, y - 20), (x + 24, y - 20), (x + 12, y + 8), (x - 12, y + 8)]), G_.ROSE); (m.dot(x, y - 30, 13, G_.WHITE), G_.row(m, np.array([(x + 26 * math.cos(t), y - 30 + 26 * math.sin(t)) for t in np.linspace(3.3, 6.1, 8)]), "dot", G_.WHITE, 3, 10)) if lit else None
    def she(x, y): m.fill(np.array([(x - 11, y), (x + 11, y), (x + 5, y - 28), (x - 5, y - 28)]), G_.RED); m.dot(x, y - 36, 8, G_.BLACK); m.dot(x - 5, y - 45, 5, G_.BLACK)
    def bough(x, y, solid): m.brush(np.array([[x - 36, y], [x + 36, y]]), [9, 9], G_.WHITE if solid else (0, 0, 0), 1.0 if solid else 0); G_.row(m, np.array([[x - 38, y], [x + 38, y]]), "dot", G_.TEAL if solid else G_.RED, 3.2, 11)
    if k == 0: bowl(110, 260, True); bough(214, 300, True); she(214, 294); bowl(336, 260, False); G_.row(m, np.array([[402, 300], [478, 300]]), "dot", G_.TEAL, 2.6, 13)
    elif k == 1: bowl(120, 250, True); G_.row(m, np.array([[176, 300], [252, 300]]), "dot", G_.RED, 2.6, 13); bough(440, 300, True); she(440, 294); [m.dot(x, y, 2.4, G_.WHITE) for x, y in ((320, 176), (372, 200), (420, 168), (470, 190))]
    else:
        [G_.row(m, np.array([[70, y], [186, y]]), "dash", G_.WHITE, 4, 17, 1) for y in (296, 312)]; P = np.array([(196, 334), (196, 272), (256, 272), (256, 334)], float); m.fill(P, (150, 146, 170)); m.line(P, G_.BLACK, 4, closed=True)
        bough(352, 300, True); bough(420, 252, True); bough(462, 204, True); she(462, 198)
    G_.lay(a, m, .98, .30, 70 + k, floor=.78); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "lantern": (lantern,), "shy_0": (shy, 0), "shy_1": (shy, 1), "rose_0": (rose_dots, 0), "rose_1": (rose_dots, 1), "planter": (planter,), "lamp_flower": (lamp_flower,), "great_asleep": (great, 0), "great_awake": (great, 1), **{f"night_{k}": (told, k) for k in range(3)}}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
