"""
Chapter 2, "The River's Memory": riverbed, rocks, water life.

    python3 art/studio/chapter2.py            everything
    python3 art/studio/chapter2.py ground     only pieces whose name contains "ground"
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
OUT = f"{ROOT}/game/assets/environment/chapter2"

C.WORLD, C.MAHUA_X = 26600, -1e6
C.LAND = [[(-300, 900), (500, 896), (1000, 905), (1400, 950), (1560, 1120), (1800, 1400), (2200, 1440), (2480, 1320), (2640, 1120, 1), (2660, 930, 1), (3000, 918), (3300, 922, 1),   # bank, first pool
           (3320, 2252, 1), (3560, 2262), (3780, 2130), (4010, 1880), (4400, 1790), (5200, 1780), (5560, 1690, 1), (5580, 930, 1), (5900, 915), (6120, 905, 1), (6134, 768, 1), (6290, 762, 1), (6304, 620, 1), (6470, 614, 1), (6484, 474, 1), (6640, 466, 1), (6652, 338, 1), (6872, 335, 1),                                      # the gorge pool, bank
           (6895, 2090, 1), (7300, 2110), (7880, 2090, 1), (7895, 335, 1), (8300, 330), (8760, 340, 1),                                                                              # the well, high bank
           (8780, 1000, 1), (9800, 1060), (10880, 1000, 1), (10900, 360, 1), (11300, 352), (11700, 360, 1),                                                                          # the grey lake, high bank
           (11720, 900, 1), (14000, 960), (17000, 960), (18900, 820), (19400, 510, 1),                                                                                               # the river she rides
           (19430, 2050, 1), (20500, 2120), (21600, 2040), (22100, 1780), (22700, 1450), (23000, 1425), (23600, 1440, 1),                                                             # under the falls, the shore
           (23620, 2330, 1), (24400, 2400), (25180, 2330, 1), (25200, 1440, 1), (25700, 1420), (26900, 1410)]]                                                                         # the still pool
C.ROCKS = [([(3950, 430), (4150, 380), (4380, 440)], [(4400, 1370), (4180, 1480), (3965, 1390)]),
           ([(4750, 500), (4960, 460), (5180, 490)], [(5200, 1230), (4960, 1330), (4740, 1250)]),
           ([(7640, 1574), (7780, 1560), (7935, 1560)], [(7935, 1820), (7760, 1780)]),
           ([(6850, 1912), (7000, 1905), (7135, 1922)], [(7150, 2180), (6850, 2180)])]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2900, 2570, 1700, (1450, 1750)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(38, 24, 15), (86, 56, 32), (142, 98, 52), (212, 166, 96)]
C.VAULT = (6860, 6960, 7760, 7900)
C.AIR = "river"; C.HONOURED = ((300, 850), (19300, 20400), (25000, 26300))
C.life_at = lambda x: float(np.interp(x, [0, 5000, 8000, 11000, 12500, 19000, 26000], [.62, .55, .5, .42, .8, 1, .95]))
RIVER = (38, 120, 124)


def fish():
    """River fish, ornamented like the other animals. Two shapes by three tail beats."""
    a = Art(200 * 3, 120 * 2)
    for row, (body, fin, spots) in enumerate((((214, 104, 44), kit.TEAL, kit.CREAM), ((40, 118, 118), kit.RUST, kit.MUSTARD))):
        for k, bend in enumerate((-13, 0, 13)):
            a.c.save(); a.c.translate(k * 200, row * 120)
            kit.shape(a, spline([(62, 60), (34, 38 + bend), (12, 26 + bend), (22, 58 + bend), (14, 94 + bend), (36, 82 + bend)]), fin, lambda l, f: [l.brush(np.array([[58, 60], [20, y + bend]]), [2, 3], kit.CREAM, .8) for y in (36, 48, 72, 86)], volume=8, light=.5, ink=3.4, seed=k)
            kit.shape(a, spline([(92, 32), (116, 14), (134, 28), (124, 38)]), fin, volume=6, light=.5, ink=3, seed=2)
            def pat(l, f):
                l.fill(spline([(60, 78), (110, 84), (160, 72), (150, 100), (70, 100)]), kit.CREAM, .85, blur=4)
                for i, x in enumerate(range(78, 142, 14)):
                    for y in (46, 60, 74): l.brush(spline([(x + 5, y - 7), (x - 2, y), (x + 5, y + 7)], False, 5), [2.4, 3, 2.4], spots if (i + y) % 2 else kit.INK, .9)
                l.brush(spline([(146, 38), (138, 60), (146, 82)], False), [4, 5, 4], kit.INK, .8)
            kit.shape(a, spline([(54, 60), (84, 34), (128, 28), (166, 46), (184, 62), (164, 78), (126, 90), (84, 86)]), body, pat, volume=24, light=.6, ink=4, seed=3, rim=.4)
            a.dot(163, 56, 7.4, kit.CREAM); a.dot(164, 56, 5.2, kit.INK); a.dot(166, 54, 1.7, kit.CREAM)
            a.c.restore()
    return a, dict(frames=6)


def turtle():
    """A river turtle broad enough to stand on. Three strokes of the flippers."""
    W, H = 460, 250; a = Art(W * 3, H); skin = (92, 122, 74)
    for k, sw in enumerate((-22, 0, 24)):
        a.c.save(); a.c.translate(k * W, 0)
        spots = lambda pts: (lambda l, f: [l.dot(x, y, 4, kit.CREAM) for x, y in pts])
        kit.shape(a, spline([(344, 150), (384, 172 + sw), (398, 214 + sw), (366, 222 + sw), (326, 190)]), skin, spots([(362, 180 + sw), (374, 200 + sw), (350, 176)]), volume=12, light=.5, ink=4, seed=1)
        kit.shape(a, spline([(112, 156), (82, 186 - sw), (54, 212 - sw), (86, 220 - sw), (140, 186)]), skin, spots([(96, 190 - sw), (80, 206 - sw)]), volume=12, light=.5, ink=4, seed=2)
        kit.shape(a, spline([(66, 140), (30, 150), (14, 160), (70, 164)]), skin, volume=6, light=.5, ink=3.4, seed=4)
        def hd(l, f): [l.dot(x, y, 3.4, kit.CREAM) for x, y in ((376, 124), (388, 116), (386, 134), (402, 108))]
        kit.shape(a, spline([(356, 116), (392, 84), (424, 78), (446, 96), (440, 118), (412, 128), (378, 150)]), skin, hd, volume=16, light=.55, ink=4.4, seed=5, rim=.4)
        a.dot(424, 96, 7, kit.CREAM); a.dot(426, 96, 5, kit.INK); a.dot(428, 94, 1.6, kit.CREAM); a.brush(spline([(440, 112), (426, 114), (416, 110)], False), [2.4, 2.4, 1], kit.INK)
        kit.shape(a, spline([(64, 136), (230, 150), (372, 132), (360, 172), (230, 186), (84, 176)]), (206, 170, 104), volume=14, light=.5, ink=4.4, seed=6)
        def shell(l, f):
            for x, y, r in ((132, 104, 25), (188, 78, 28), (246, 76, 28), (302, 98, 26), (216, 122, 21), (160, 132, 13), (276, 130, 15)):
                for q, c in ((r, kit.MUSTARD), (r * .78, kit.INK), (r * .66, kit.TEAL), (r * .36, kit.CREAM), (r * .18, kit.RUST)): l.dot(x, y, q, c)
                for j in range(12): l.dot(x + (r + 6) * math.cos(j * .5236), y + (r + 6) * math.sin(j * .5236), 2.3, kit.CREAM)
        kit.shape(a, spline([(52, 142), (70, 92), (130, 54), (216, 40), (304, 54), (362, 96), (382, 138), (300, 152), (216, 156), (120, 152)]), (134, 66, 36), shell, volume=52, light=.65, ink=5.4, seed=7, rim=.5)
        a.c.restore()
    return a, dict(frames=3, top=46)


def raft():
    """A drifting trunk to ride: mossy along the top, sawn by the river, not by hand."""
    L = Layer(560, 210)
    L.tube([(24, 96), (130, 84), (280, 80), (430, 86), (534, 98)], [44, 74, 82, 74, 40], BARK_RED, 61, 12, .85, plates=.9)
    L.tube([(410, 76), (446, 34), (458, 6)], [30, 20, 6], BARK, 62, 6, .5, plates=.5)
    a = G_.small_bark(L.brushed(length=26, width=6), [(24, 96), (130, 84), (280, 80), (430, 86), (534, 98)], [44, 74, 82, 74, 40], (.24, .60), 0, 10); strands(a, 90, 250, 116, 54, 2); strands(a, 300, 470, 114, 60, 5)
    for x in (120, 210, 330, 480): blades(a, x, 50, 22, 6, x)
    foliage(a, [(456, 24, 30, 18)], 20, LEAF_GREEN, 3, 1.1, heart=0)
    return a, dict(top=42)


def snag():
    """A dead branch standing out of the river: jump it."""
    L = Layer(220, 330)
    L.tube([(120, 330), (112, 220), (96, 120), (70, 26)], [58, 46, 34, 9], BARK_GREY, 71, 8, .2, plates=1.1)
    L.tube([(104, 150), (150, 104), (184, 52)], [26, 18, 5], BARK_GREY, 72, 6, .2, plates=.9); L.tube([(108, 210), (60, 176), (26, 150)], [24, 15, 4], BARK_GREY, 73, 6, .2, plates=.9)
    return L.brushed(length=20, width=5), dict(foot=200)


def lily(n):
    a = Art(300, 130); r = np.random.default_rng(n)
    for k in range(4 + n): x, y, w = 60 + k * (190 / (3 + n)) + r.normal(0, 8), 84 + r.normal(0, 7), r.uniform(34, 52); P = spline([(x - w, y), (x - w * .5, y - 9), (x + w * .4, y - 9), (x + w, y), (x + w * .4, y + 9), (x - w * .5, y + 9)]); a.fill(P + (0, 4), (14, 34, 24)); a.fill(P, ramp(np.array(r.uniform(.45, .7)), *LEAF_GREEN)); a.brush(np.array([[x - w * .8, y - 2], [x + w * .7, y - 3]]), [1, 3], (206, 214, 130), .5)
    if n: 
        for s in (-1, 0, 1): a.fill(spline([(150 + s * 12, 82), (150 + s * 34 - 9, 52), (150 + s * 24, 30 + abs(s) * 10), (150 + s * 30 + 9, 54)]), (244, 214, 206) if s else (252, 236, 226))
        a.dot(150, 66, 7, (246, 190, 80))
    return a, {}


def reed(n):
    a = Art(200, 420); r = np.random.default_rng(20 + n)
    for k in range(13): x = 100 + r.normal(0, 30); h = r.uniform(180, 390); t = r.normal(0, 26); a.brush(spline([(100 + (x - 100) * .5, 412), (x + t * .3, 412 - h * .5), (x + t, 412 - h)], False), [6, 8, 1], ramp(np.array(r.uniform(.25, .75)), *(LEAF_GREEN if n == 0 else [(12, 34, 34), (28, 72, 62), (66, 122, 88), (140, 178, 110)])))
    return a, dict(foot=408)


def river_stone():
    """The river's standing stone: rings spreading on water. Decoration, not a symbol of any real tradition."""
    L = Layer(280, 330); L.tube([(140, 350), (136, 220), (142, 92)], [190, 172, 110], BARK_GREY, 33, 10, .42, plates=1.2)
    a = L.brushed(length=22, width=6)
    def motif(b, c1, c2, c3, al):
        g = np.random.default_rng(5); cx, cy = 140, 196
        b.dot(cx, cy, 9, c2, al)
        for r, n, s, c in ((22, 11, 3.6, c1), (36, 17, 3.8, c2), (51, 23, 4.2, c3)):
            for k in range(n): b.dot(cx + r * 1.15 * math.cos(k * 6.283 / n), cy + r * .82 * math.sin(k * 6.283 / n), s * g.uniform(.85, 1.1), c, al)
        for k in range(3): b.line(spline([(82, 262 + k * 17), (110, 252 + k * 17), (140, 264 + k * 17), (170, 274 + k * 17), (198, 262 + k * 17)], False), (c1, c2, c3)[k], 4, al)
    asleep = Art(280, 330); asleep.over(a); motif(asleep, (84, 88, 80), (100, 102, 90), (78, 84, 78), .65)
    awake = Art(280, 330); motif(awake, (96, 226, 214), (240, 250, 226), (54, 164, 190), 1.0)
    return {"river_asleep": asleep, "river_awake": awake}, dict(foot=312)


def lotus(k):
    """The sleeping lotus: 0 a grey bud, 4 wide open in its own light. Broad enough to carry her."""
    a = Art(460, 330); cx, y = 230, 232; o = k / 4; grey = lambda c: tuple(np.array(c) * (.30 + .70 * o) + np.array((74, 80, 84)) * .55 * (1 - o))
    pad = spline([(cx - 170, y + 22), (cx - 90, y + 2), (cx + 90, y + 2), (cx + 170, y + 22), (cx + 90, y + 46), (cx - 90, y + 46)]); a.fill(pad + (0, 9), grey((16, 44, 32))); kit.shape(a, pad, grey((74, 118, 58)), lambda l, f: [l.line(np.array([[cx, y + 22], [cx + 190 * math.cos(t), y + 22 + 34 * math.sin(t)]]), grey((150, 178, 92)), 2.4) for t in np.linspace(0, 6.283, 15)[:-1]], volume=10, light=.5, ink=4, seed=1)
    if k: kit.halo_glow(a, cx, y - 40, 60 + 100 * o, (255, 214, 150), .75 * o)
    for ring, (n, L, c) in enumerate(((7, 1.0, (226, 120, 132)), (6, .84, (242, 164, 160)), (5, .64, (252, 214, 196)))):
        for j in sorted(range(n), key=lambda j: -abs(j - (n - 1) / 2)):
            u = (j - (n - 1) / 2) / ((n - 1) / 2); t = u * (.16 + 1.22 * o) * (1 - .14 * ring); H = 168 * L; w = 27 + 13 * o; tip = np.array([cx + math.sin(t) * H, y + 10 - math.cos(t) * H * (1 - .16 * o)]); b = np.array([cx + u * 16, y + 12]); d = (tip - b) / np.linalg.norm(tip - b); m = np.array([-d[1], d[0]]); M = b + (tip - b) * .55
            def pat(l, f, b=b, tip=tip, M=M, m=m, w=w, ring=ring): l.line(np.array([b, tip]), grey(kit.CREAM), 2.2, .8); [kit.dots_on(l, spline([b + m * q * w * .3, M + m * q * w * .62, tip], False), 13, 2.6, grey((kit.CREAM, (255, 236, 190), kit.RUST)[ring]), np.random.default_rng(3)) for q in (-1, 1)]
            kit.shape(a, spline([tuple(b - m * 9), tuple(M - m * w), (*tip, 1), tuple(M + m * w), tuple(b + m * 9)]), grey(c), pat, volume=18, light=.6, ink=3.6, seed=j, rim=.4)
    if o > .4: [a.dot(cx + 27 * math.cos(t) * o, y - 20 + 11 * math.sin(t), 5, (255, 206, 92)) for t in np.linspace(0, 6.283, 14)[:-1]]; a.dot(cx, y - 20, 13 * o, (255, 236, 170))
    return a


def mahua_root():
    """A root of the great Mahua, come all this way down to the water: the tree's own wood, with the same marks painted on it."""
    L = Layer(960, 1560); T = [([(250, -40), (300, 220), (190, 520), (330, 840), (560, 1080)], [150, 134, 110, 70, 6]), ([(420, -40), (360, 240), (500, 560), (420, 900), (250, 1200), (160, 1420)], [160, 150, 122, 88, 50, 6]), ([(330, -40), (430, 300), (330, 640), (480, 960), (690, 1230), (842, 1352), (900, 1452)], [170, 160, 146, 122, 88, 48, 6])]
    for q, w in (([(640, 1190), (700, 1330), (680, 1470)], [34, 22, 5]), ([(350, 1040), (400, 1200), (520, 1330)], [30, 20, 5]), ([(250, 700), (120, 800), (60, 960)], [40, 26, 6]), ([(470, 520), (640, 620), (700, 780)], [40, 24, 6])): L.tube(q, w, BARK, 5, 6, .1, plates=.6)
    for k, (q, w) in enumerate(T): L.tube(q, w, BARK_RED if k % 2 else BARK, 2 + k, 15, .12, plates=.9)
    a = L.brushed(length=28, width=6.5); r = np.random.default_rng(4)
    for k, (q, w) in enumerate(T):
        S = resample(spline(q, False), 4); n = normals(S); W = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(w)), w) * .5
        for f in (.18, .44, .66):
            for j in range(4):
                Q = []
                for u in np.linspace(-.8, .8, 13): i = int(np.clip(len(S) * f + j * 6 + 2 * math.sin(u * 6.5 + k), 0, len(S) - 1)); Q.append(S[i] + n[i] * u * W[i])
                if j % 2 == 0: a.brush(spline(Q, False, 5), [3, 6, 5, 6.5, 3], (246, 222, 178), .72)
                else: [a.dot(x, y, r.uniform(3.4, 5), (246, 222, 178), .76) for x, y in Q[::2]]
    return a, {}


def wellwall():
    """The far wall of the well: old wet rock in ledges, roots grown through it, daylight only from above."""
    W, H = 680, 1180; L = Layer(W, H); g = np.random.default_rng(31)
    for y in range(H + 60, 10, -62): L.tube([(-60, y + g.normal(0, 14)), (W * .3, y + g.normal(0, 24)), (W * .7, y + g.normal(0, 24)), (W + 60, y + g.normal(0, 14))], [120, 150, 138, 126], BARK_GREY, int(y) % 97, 15, .28, plates=1.5)
    for k, (x, lean) in enumerate(((90, 40), (300, -70), (600, -34))): L.tube([(x, 20), (x + lean, 330), (x - lean, 700), (x + lean * .6, 1010), (x, H + 40)], [46, 38, 30, 26, 16], BARK_GREY, 50 + k, 9, .5, plates=1.0)
    a = L.brushed(length=26, width=6.5); m = Art(W, H); G_.fish_(m, 200, 470, 2.3, G_.ORANGE, G_.YELLOW, seed=1); G_.fish_(m, 470, 660, 2.6, G_.TEAL, G_.ROSE, True, 2); G_.fish_(m, 230, 860, 1.9, G_.YELLOW, G_.RED, seed=3); [G_.row(m, [(60 + q * 20, 980 + j * 26 + 14 * math.sin(q * .5 + j * .5)) for q in range(29)], ("dot", "line", "dash")[j], (G_.WHITE, G_.TEAL, G_.YELLOW)[j], 5, 17, j) for j in range(3)]; G_.lay(a, m, .9, .6, 3)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); y, x = yy / H, xx / W
    beam = np.exp(-((x - (.76 - .30 * y)) / .20) ** 2)
    lit = .20 + .50 * np.exp(-y * 2.6) + .42 * beam * np.exp(-y * .9); lit *= .45 + .55 * step(0, .16, x) * (1 - step(.84, 1, x))
    warm = beam[..., None] * np.exp(-y * 1.2)[..., None]; tint = np.array([.74, .92, .96]) * (1 - warm) + np.array([1.12, .98, .74]) * warm
    lip = 26 * noise(xx[0] / 46, np.full(W, 2.2), 1) + 9 * noise(xx[0] / 9, np.full(W, 5.1), 2); a.px[...] = (a.px * step(-3, 5, yy - lip[None])[..., None]).astype(np.uint8)
    for x_ in range(6, W, 9): blades(a, x_, float(lip[x_]) + 5, g.uniform(9, 20), 4, x_, LEAF_GOLD if g.random() < .5 else LEAF_GREEN)
    a.px[..., :3] = np.clip(a.px[..., :3].astype(np.float32) * lit[..., None] * tint * 1.25 + np.array([4, 9, 10]) * (a.px[..., 3:4] / 255.), 0, a.px[..., 3:4])
    return a, {}


def wellroot():
    """An old dead root across the shaft: to be steered round."""
    L = Layer(620, 190); L.tube([(-30, 88), (150, 78), (330, 96), (480, 88), (604, 104)], [96, 84, 66, 44, 7], BARK_GREY, 81, 12, .45, plates=1.1); L.tube([(250, 88), (330, 40), (400, 14)], [34, 20, 5], BARK_GREY, 82, 7, .3, plates=.9); L.tube([(390, 92), (470, 140), (520, 172)], [30, 18, 4], BARK_GREY, 83, 7, .3, plates=.9)
    a = L.brushed(length=22, width=5.5); strands(a, 60, 340, 122, 60, 4); return a, {}


def elder():
    """The old fish of the gorge: a great mahseer, every scale ornamented, some of them glowing."""
    W, H = 980, 430; sh = Art(W * 3, H)
    for k, bend in enumerate((-30, 0, 30)):
        a = Art(W, H); g = np.random.default_rng(2); B = lambda x: bend * max(0, (330 - x) / 330) ** 1.6
        P = lambda pts: spline([(x, y + B(x)) for x, y in pts])
        kit.shape(a, P([(196, 206), (110, 120), (24, 52), (66, 200), (20, 366), (112, 286)]), kit.RUST, lambda l, f: [l.line(np.array([[190, 206 + B(190)], [30, y + B(30)]]), kit.MUSTARD, 4) for y in range(60, 370, 30)], volume=20, light=.5, ink=6, seed=1)
        for q in ([(420, 96), (500, 14), (586, 34), (600, 90)], [(430, 316), (400, 388), (460, 398), (520, 322)], [(640, 312), (590, 384), (650, 404), (710, 318)]): kit.shape(a, P(q), kit.RUST, lambda l, f, q=q: kit.dots_on(l, P(q), 22, 4, kit.CREAM, g), volume=12, light=.5, ink=5, seed=2)
        def pat(l, f):
            l.fill(P([(190, 260), (460, 316), (760, 300), (800, 380), (300, 400)]), kit.CREAM, .7, blur=10)
            for j, y in enumerate(range(104, 330, 25)): G_.row(l, spline([(200, y + B(200)), (460, y + (y - 206) * .18), (760, y)], False), ("dot", "diamond", "dash")[j % 3], (kit.CREAM, [kit.MUSTARD, kit.TEAL, (232, 132, 56)], (130, 226, 206))[j % 3], (4, 8, 4)[j % 3], (17, 27, 24)[j % 3], j)
            l.line(P([(200, 206), (420, 190), (740, 206), (740, 208), (420, 192), (200, 208)]), (150, 255, 236), 4, .8)
        kit.shape(a, P([(170, 206), (320, 104), (520, 78), (720, 104), (872, 178), (930, 222), (872, 262), (720, 318), (500, 332), (310, 300)]), (150, 84, 40), pat, volume=80, light=.65, ink=7, seed=3, rim=.45)
        kit.shape(a, P([(744, 116), (872, 178), (930, 222), (872, 262), (742, 308), (770, 212)]), (182, 104, 46), lambda l, f: kit.dots_on(l, P([(758, 128), (786, 212), (756, 298)]), 17, 4, kit.CREAM, g), volume=40, light=.6, ink=6, seed=4)
        a.dot(832, 190, 21, kit.CREAM); a.dot(835, 190, 15, kit.INK); a.dot(840, 184, 5, (255, 255, 255)); a.brush(spline([(926, 226), (890, 234), (862, 228)], False), [4, 5, 2], kit.INK)
        for q in ((912, 246, 900, 300), (896, 254, 868, 312)): a.brush(spline([(q[0], q[1]), (q[0] + 6, (q[1] + q[3]) / 2), (q[2], q[3])], False), [6, 5, 1], kit.RUST)
        sh.over(a, k * W, 0)
    return sh, dict(frames=3)


JOBS = {"lotus": (lambda: (__import__("foes").frames(5, 460, 330, lotus), dict(frames=5, top=196)),), "mahua_root": (mahua_root,), "wellwall": (wellwall,), "wellroot": (wellroot,), "elder": (elder,), **{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "fish": (fish,), "turtle": (turtle,), "raft": (raft,), "snag": (snag,), "lily_0": (lily, 0), "lily_1": (lily, 1), "reed_0": (reed, 0), "reed_1": (reed, 1), "river": (river_stone,)}


def run(name):
    fn, *k = JOBS[name]; art, info = fn(*k); res = {}
    if name == "elder": S2 = Art(art.w // 2, art.h // 2); S2.c.drawImageRect(art.image(), skia.Rect.MakeWH(art.w, art.h), skia.Rect.MakeWH(S2.w, S2.h), skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)); art = S2
    for n, a in (art.items() if isinstance(art, dict) else {name: art}.items()): (rooted(a, info["foot"], 5) if n == "river_asleep" else None); a.save(f"{OUT}/{n}.webp", quality=88); res[n] = {**info, "size": [a.w, a.h]}
    return res


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True)
    book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(0)[::3].tolist() + [top_line(0)[-1].tolist()], 1).tolist()]; book["rocks"] = [np.round(rock(k)[::4], 1).tolist() for k in range(len(C.ROCKS))]
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
