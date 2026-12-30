"""
"The Stepped Well", the level between Chapters 5 and 6: ground, the old water-bridge, the wheel, and three painted slabs that show an idea before it is needed.
An invented place: not a real well, not a shrine; its marks have no meaning.
    python3 art/studio/well.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter5 as V5
from chapter5 import *
OUT = f"{ROOT}/game/assets/environment/well"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 14300, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
#         the lamp's ledge, the garden, the rim, three great steps, the floor, the wheel's ledge, the far rim
C.LAND = [[(-300, 284), (1200, 280), (2500, 280, 1), (2512, 900, 1), (3600, 906), (5000, 898), (5700, 900, 1), (5712, 1150, 1), (6100, 1150, 1), (6112, 1400, 1), (6500, 1400, 1), (6512, 1650, 1), (6900, 1650, 1), (6912, 1900, 1),
           (7800, 1904), (8688, 1900, 1), (8700, 1440, 1), (8958, 1440, 1), (8970, 900, 1), (10400, 904), (12200, 898), (14600, 902)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2900, 2240, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.AIR = "ruin"
C.life_at = lambda x: .85


def arcade():
    """The water-bridge: a long stone channel on arches. Its feet are lost in the mist."""
    w, h = 1500, 760; a = Art(w, h); r = RG(8)
    for i in range(3):
        x = 90 + i * 560
        for j in range(9): course(a, x + (j % 2) * 4, 150 + j * 62, 200 - (j % 2) * 8, 62, 2 if j % 2 else 3, i * 20 + j, .55)
    for i in range(2):                                                                   # the arches, stone by stone
        cx, cy = 90 + 200 + i * 560 + 180, 330
        for t in np.linspace(math.pi, 0, 11): x, y = cx + 212 * math.cos(t), cy - 212 * math.sin(t) * .95; block(a, x - 34, y - 26, 68, 54, 500 + i * 20 + int(t * 9), SAND, .5, math.pi / 2 - t)
    for j in range(2): course(a, 10, 44 + j * 54, w - 20, 54, 13, 90 + j, .45)
    marks(a, 30, w - 30, 124, 1, s=.95); marks(a, 30, w - 30, 70, 2, al=.7, s=.8)
    wild.leaves(a, 420, 44, 330, 12, 90, 16, wild.LEAF_, 2); wild.leaves(a, 1150, 46, 240, 12, 70, 16, wild.LEAF_, 3); [wild.spray(a, [(90 + q * 130, 140), (94 + q * 130, 200), (80 + q * 132, 240 + 50 * (q % 3))], 5, 22, wild.LEAF_, q, 0, 8) for q in range(11)]
    fade = np.clip((h - 20 - np.arange(h)) / 330, 0, 1)[:, None, None]; a.px[:] = (a.px * fade).astype(np.uint8); return a, dict(top=46)


def shaft(k):
    """The well's far wall: wet dressed stone going down, a painted band at each height the water once stood, its lip broken and grown over."""
    w, h = 1660, 1120; a = Art(w, h); r = RG(60 + k); a.fill(np.array([[0, 70], [w, 70], [w, h], [0, h]]), (30, 20, 16))
    for j in range(17):
        y = 60 + j * 62
        for q in range(4):
            if j == 0 and r.random() < .45: continue
            course(a, q * 415 - 6, y, 424, 64, 3 if (j + q) % 2 else 4, 700 + k * 100 + j * 5 + q, .55 if j < 3 else .25)
    for y, m in ((152, 1), (400, 2), (650, 1), (900, 0)): marks(a, 0, w, y, m, al=.62, s=1.05)
    yy = np.arange(h)[:, None, None] / h; sh = np.clip(.80 - .52 * yy, .24, 1) * np.array([.86, .96, .98]); a.px[..., :3] = np.clip(a.px[..., :3] * sh, 0, a.px[..., 3:4]).astype(np.uint8)
    for q in range(12): x = 60 + q * 140 + r.normal(0, 24); wild.spray(a, [(x, 66), (x + 8, 160), (x - 6, 220 + 190 * r.random())], 6, 24, wild.LEAF_, q + k * 20, -.05, 9)
    foliage(a, [(x, 74 + r.normal(0, 8), 60, 16) for x in range(30, w, 88)], 19, LEAF_GREEN, k, .8, bright=.8, heart=0); return a, {}


def wheel(then):
    """The water wheel's stone: whole and painted then; split and grown over now."""
    a = Art(300, 320); c = (150, 150); post = [(128, 160), (172, 160), (184, 306), (116, 306)]
    kit.shape(a, np.array(post, float), (118, 74, 44), volume=14, light=.7, ink=4, seed=1, rim=.7)
    ring = lambda q, n=40: np.array([(c[0] + q * math.cos(t), c[1] + q * math.sin(t)) for t in np.linspace(0, 6.283, n)[:-1]])
    kit.shape(a, ring(118), SAND if then else (140, 110, 82), volume=30, light=.65, ink=5, seed=2, rim=.8); m = Art(300, 320); al = 1.0 if then else .5
    G_.row(m, ring(102), "tooth", [G_.WHITE, G_.YELLOW], 7, 27, 1, al); G_.row(m, ring(80), "line", G_.RED, 6, 0, 2, al); G_.row(m, ring(62), "dot", G_.WHITE, 4.4, 17, 3, al); G_.row(m, ring(44), "diamond", [G_.TEAL, G_.ORANGE], 8, 27, 4, al); G_.lay(a, m, .95, .15 if then else .8, 5, floor=.7)
    a.dot(*c, 24, (70, 42, 28)); a.dot(*c, 15, (206, 152, 84))
    for k in range(4): t = k * math.pi / 2 + .4; kit.shape(a, stroke_poly(np.array([(c[0] + 96 * math.cos(t), c[1] + 96 * math.sin(t)), (c[0] + 142 * math.cos(t), c[1] + 142 * math.sin(t))]), [17, 14]), (128, 78, 44), volume=8, light=.7, ink=3.4, seed=k, rim=.8)
    if not then:
        a.brush(spline([(96, 40), (138, 110), (120, 170), (168, 262)], False), [3, 9, 6, 2], (34, 22, 18)); wild.leaves(a, 90, 80, 60, 40, 50, 17, wild.LEAF_, 4); [wild.spray(a, [(60 + q * 40, 60), (58 + q * 40, 130), (66 + q * 42, 200)], 5, 20, wild.LEAF_, q, 0, 7) for q in range(4)]
    return a, dict(foot=302)


def told(k):
    """Painted slabs that show an idea: a seedling and its tree; one stone, two times; a wheel and two waters."""
    w, h = 560, 400; a = Art(w, h); Q = __import__("heroine"); Q.Study.on(a, seed=k * 7 + 3).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("sand", "clay", "brown")[k]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h)
    left = np.array([[62, 146], [276, 146], [276, 338], [62, 338]]); right = left + (226, 0); GOLD, COOL_ = (206, 142, 48), (44, 74, 92)
    m.fill(left, GOLD, .95); m.fill(right, COOL_, .95)                                    # then is gold, now is cool: as in the game
    G_.border(m, 58, 508, 116, 24, 0); G_.border(m, 58, 508, 340, 18, 1)
    if k == 0:
        x = 168; m.brush(spline([(x, 334), (x + 2, 300), (x - 2, 268)], False), [7, 4], G_.BLACK); [m.fill(stroke_poly(np.array([(x, 300 - q * 14), (x + s * 18, 290 - q * 14), (x + s * 32, 276 - q * 14)]), [2, 13, 2]), G_.GREEN) for q in range(2) for s in (-1, 1)]
        [m.dot(x - 60 + q * 9, 250 + q * 13, 4, G_.BLUE) for q in range(6)]; G_.tree_(m, 395, 334, 178, G_.RED, seed=3, spread=.9)
    elif k == 1:
        for x in (168, 395): P = np.array([(x - 36, 334), (x - 38, 266), (x + 38, 264), (x + 36, 334)], float); m.fill(P, (236, 224, 196)); m.line(P, G_.BLACK, 4, closed=True); [G_.row(m, np.array([[x - 28, y], [x + 28, y]]), "diamond", [G_.TEAL, G_.ORANGE], 5, 15, 1) for y in (286, 312)]; [m.line(np.array([(x + 54 * math.cos(t), 300 + 54 * math.sin(t)), (x + 68 * math.cos(t), 300 + 68 * math.sin(t))]), G_.WHITE, 4) for t in np.linspace(3.5, 5.9, 7)]
        G_.tree_(m, 92, 334, 120, G_.RED, seed=1, spread=.5); [m.fill(np.array([(462 + dx, 334), (450 + dx, 306), (474 + dx, 300), (486 + dx, 334)]), (120, 96, 76)) for dx in (-6, 14)]
    else:
        for x0, top in ((62, 196), (288, 300)): [G_.row(m, np.array([[x0 + 8 + q * 11, y + 5 * math.sin(q * .7 + y)] for q in range(19)]), ("dot", "line", "dash")[j % 3], (G_.WHITE, G_.BLUE, G_.TEAL)[j % 3], 3.4, 11, j) for j, y in enumerate(range(top, 334, 15))]
        for x, y in ((168, 168), (395, 214)): m.dot(x, y, 25, G_.RED); G_.row(m, np.array([(x + 17 * math.cos(t), y + 17 * math.sin(t)) for t in np.linspace(0, 6.28, 12)]), "dot", G_.WHITE, 2.8, 9); m.dot(x, y, 5, G_.YELLOW)
    G_.lay(a, m, .98, .30, 60 + k, floor=.75); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN if x % 3 else LEAF_GOLD, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


def kept():
    """The stone time does not touch: paler than any other, painted, whole."""
    a = Art(190, 190); block(a, 14, 14, 160, 160, 5, (222, 210, 184), .05); m = Art(190, 190); sq = lambda q: np.array([(94 - q, 94 - q), (94 + q, 94 - q), (94 + q, 94 + q), (94 - q, 94 + q), (94 - q, 94 - q)])
    G_.row(m, sq(64), "dot", G_.TEAL, 3.6, 13, 1); G_.row(m, sq(50), "line", G_.ORANGE, 5, 0, 2); D = np.array([(94, 56), (132, 94), (94, 132), (56, 94)]); m.fill(D, G_.TEAL); m.line(D, G_.WHITE, 4, closed=True); m.fill((D - 94) * .5 + 94, G_.YELLOW); m.dot(94, 94, 5, G_.WHITE); G_.lay(a, m, 1.0, .05, 2, floor=.85); return a, dict(foot=174)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "arcade": (arcade,), "shaft_0": (shaft, 0), "shaft_1": (shaft, 1), "wheel_then": (wheel, 1), "wheel_now": (wheel, 0), "told_0": (told, 0), "told_1": (told, 1), "told_2": (told, 2), "kept": (kept,)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
