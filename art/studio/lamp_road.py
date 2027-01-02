"""
"The Lamp Road", played after Chapter 1: an old road of lamps from the village to the tree. A seed lamp that rolls, roots that rise in its light, briars that close in it,
posts that take its fire. An invented place; no mark has a meaning.      python3 art/studio/lamp_road.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter5 as V5
from chapter5 import *
import heroine as Q
from PIL import Image
OUT = f"{ROOT}/game/assets/environment/lamps"; RG = np.random.default_rng
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 14400, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
# the road: bank, ledge, a gap, thorns, a ledge, the gorge (0.93: what is down there is placed by scene_lamps.py), a stream in its cut, the last gap, the hill of the tree
C.LAND = [[(-300, 900), (700, 904), (1496, 900, 1), (1508, 540, 1), (2000, 544), (2300, 540, 1)],
          [(3700, 540, 1), (4300, 543), (5296, 540, 1), (5308, 180, 1), (5700, 184), (6000, 180, 1)],
          [(6948, 180, 1), (7300, 183), (7500, 180, 1), (7512, 760, 1), (9000, 764), (10288, 760, 1), (10300, 240, 1), (10600, 244), (10900, 240, 1)],
          [(11700, 240, 1), (12100, 226), (12600, 150), (13200, 120), (14700, 116)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 1510, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(36, 26, 24), (78, 56, 44), (130, 96, 66), (206, 160, 110)]
C.AIR = "night"
C.life_at = lambda x: .72
ROOTC = [(40, 26, 22), (92, 58, 38), (150, 98, 58), (204, 150, 92), (246, 206, 140)]
CLAYC = [(60, 26, 20), (128, 60, 36), (184, 96, 54), (222, 142, 88), (250, 206, 150)]
W_, Y_, R_, T_, O_ = G_.WHITE, G_.YELLOW, G_.RED, G_.TEAL, G_.ORANGE


def lamp(lit):
    """The rolling lamp: a round jar of clay as high as her hip, windows cut in it, a lid. The windows are drawn apart so that it can turn."""
    a = Art(190, 190); s = Q.Study.on(a, seed=6); c = (95, 95); ring = lambda q, n=40: [(c[0] + q * math.cos(t), c[1] + q * math.sin(t)) for t in np.linspace(0, 6.283, n)[:-1]]
    def pat(m):
        G_.row(m, np.array(ring(66) + ring(66)[:1]), "dot", W_, 3, 12, 1); G_.row(m, np.array(ring(57) + ring(57)[:1]), "line", Y_, 3.4, 0); G_.row(m, np.array(ring(24) + ring(24)[:1]), "dot", W_, 2.6, 10, 2)
    s.form(ring(76), CLAYC, 60, pat, size=.5, rim=1, contour=1.1)
    for k in range(6):                                                                          # six windows round it, like seeds in a pod
        t = k * math.pi / 3; d = np.array([math.cos(t), math.sin(t)]); n = np.array([-d[1], d[0]]); P = spline([tuple(np.array(c) + d * 30), tuple(np.array(c) + d * 42 + n * 10), tuple(np.array(c) + d * 54), tuple(np.array(c) + d * 42 - n * 10)])
        a.fill(P, (255, 226, 140) if lit else (44, 24, 20)); a.line(P, (255, 246, 210) if lit else (24, 14, 12), 2.4, closed=True)
        if lit: a.fill(spline([tuple(np.array(c) + d * 35), tuple(np.array(c) + d * 42 + n * 5), tuple(np.array(c) + d * 49), tuple(np.array(c) + d * 42 - n * 5)]), (255, 252, 226))
    if lit: kit.halo_glow(a, *c, 92, (255, 190, 90), .45)
    return a, {}


def lift():
    """A great root that comes up out of the ground with a flat back. Its stem goes a long way down."""
    a = Art(420, 760); s = Q.Study.on(a, seed=9); r = RG(3)
    for k, (x0, x1, w) in enumerate(((150, 110, 56), (270, 316, 50), (206, 206, 84))):
        M = spline([(x0, 60), (x0 + (x1 - x0) * .4 + 14 * (-1) ** k, 300), (x1, 560), (x1 + 10 * (-1) ** k, 760)], False); s.form(resample(kit.stroke_poly(M, [w, w * .8, w * .72, w * .8]), 9), ROOTC, w * .4, lambda m, M=M, w=w, k=k: [G_.row(m, M[int(len(M) * u):int(len(M) * u) + 3] * 1.0, "dot", W_, 3, 9, 1) for u in ()], size=.6, rim=.9, contour=.9)
        m = Art(420, 760); [G_.bound(m, [tuple(p) for p in M[::6]], [w, w * .8, w * .72, w * .8], (.24, .55), k, gap=13, bold=1.0)]; G_.lay(a, m, .9, .4, k, floor=.6)
    P = [(34, 44), (70, 24), (210, 18), (350, 24), (386, 44), (340, 78), (210, 92), (80, 78)]
    s.form(P, ROOTC, 30, lambda m: [G_.row(m, spline([(52, 48 + q), (210, 42 + q * 1.3), (368, 48 + q)], False), k_, c, rr, g, i) for i, (q, k_, c, rr, g) in enumerate(((0, "dot", W_, 3.2, 13), (13, "tooth", [Y_, O_], 6, 18), (27, "dot", T_, 3, 13)))], size=.6, rim=1, contour=1.0)
    foliage(a, [(x, 24 + 6 * abs(x - 210) / 180, 16, 6) for x in range(60, 370, 34)], 14, LEAF_GREEN, 4, .8, heart=0); return a, dict(top=26)


GW = 460
def strands():
    """The roots that wind round each other up the great one: (depth, x at height y, width). They come round again every 1400, so the stem fits on itself."""
    out = []
    for k, (x0, w, sw, ph, n) in enumerate(((230, 190, 10, 0, 1), (120, 92, 34, 1.2, 1), (340, 96, 32, 4.0, 1), (226, 78, 96, 2.4, 1), (238, 66, 104, 5.4, 1), (90, 44, 26, 3.1, 2), (372, 46, 24, .6, 2), (230, 34, 128, .9, 1))): out.append((k, lambda y, x0=x0, sw=sw, ph=ph, n=n: x0 + sw * np.sin(2 * np.pi * n * np.asarray(y, float) / 1400 + ph), w))
    return out


def giant(gold):
    """The stem of the great root of the gorge, as thick as a tree: 460 x 1400. gold: only the veins that light up in it, the same lines."""
    w, h = GW, 1400; Y = np.arange(-140, h + 141, 70)
    if not gold:
        L = Layer(w, h)
        for k, x, wd in strands(): L.tube([(float(x(y)), float(y)) for y in Y], [wd * (1 + .12 * math.sin(2 * math.pi * y / 700 + k)) for y in Y], ROOTC, 700 + k, 12, .30, plates=1.1, wobble=.35)
        a = L.brushed(seed=71, length=34, width=10)
        foliage(a, [(x, y, 26, 14) for x, y in ((90, 240), (350, 520), (130, 830), (370, 1130), (220, 1290))], 13, LEAF_GREEN, 7, .7, heart=.3); return a, {}
    a = Art(w, h); Y = np.arange(-40, h + 41, 14)
    for k, x, wd in strands()[1:]:
        for m in range(2 if wd > 60 else 1):
            o = (m - .5) * wd * .4 if wd > 60 else 0; v = np.stack([x(Y) + o + 4 * np.sin(2 * np.pi * Y / 350 + k + m), Y.astype(float)], 1); a.brush(v, [15] * 4, (255, 140, 40), .15); a.brush(v, [4] * 4, (255, 190, 90), .85); a.brush(v, [1.6] * 4, (255, 244, 210), .9)
    return a, {}


def crown(gold):
    """Its head: the same roots, which open at the top and lie together as a table. 620 x 880, the back at y = 60; the stem goes on below, 80 to the right of the edge."""
    w, h = 620, 880; L = Layer(w, h); r = RG(77); ways = []
    for k, x, wd in strands():
        low = [(80 + float(x(y)), 700 + float(y)) for y in range(-420, 351, 70)]; side = (-1, -1, 1, 1, -1, -1, 1, .5)[k]; x0, y0 = low[0]; reach = (60, 196, 196, 150, 120, 214, 214, 90)[k]
        ways.append(([(310 + side * reach * 1.0, 84), (310 + side * reach * .86, 112), ((310 + side * reach * .55 + x0) / 2, 170), *low], [wd * .16, wd * .42, wd * .8] + [wd] * len(low), k))
    if gold:
        a = Art(w, h)
        for P, W, k in ways[1:]:
            v = spline(P, False)[2::3]; wd = W[-1]; deep = np.clip((v[:, 1] - 90) / 260, 0, 1)
            for m in range(2 if wd > 60 else 1):
                u = v.copy(); u[:, 0] += ((m - .5) * wd * .4 if wd > 60 else 0) * deep + 4 * np.sin(2 * np.pi * (v[:, 1] - 700) / 350 + k + m) * deep; u = u[:np.searchsorted(u[:, 1], 715)] if (np.diff(u[:, 1]) >= 0).all() else u[u[:, 1] < 715]
                a.brush(u, [8, 15, 15, 15], (255, 140, 40), .15); a.brush(u, [1, 4, 4, 4], (255, 190, 90), .85); a.brush(u, [.6, 1.6, 1.6, 1.6], (255, 244, 210), .9)
        return a, dict(top=60)
    for P, W, k in ways: L.tube(P, W, ROOTC, 700 + k, 12, .30, plates=1.1, wobble=.35)
    L.tube([(96, 92), (190, 76), (310, 74), (430, 76), (524, 92)], [20, 40, 46, 40, 20], ROOTC, 760, 11, .55, plates=.9, wobble=.3)
    a = L.brushed(seed=72, length=26, width=8); m = Art(w, h); S_ = spline([(116, 84), (210, 76), (310, 74), (410, 76), (504, 84)], False); G_.row(m, S_, "dot", W_, 3.2, 14, 1); G_.row(m, S_ + (0, 13), "dash", Y_, 3, 17, 2); G_.lay(a, m, .9, .3, 3, floor=.6)
    foliage(a, [(x, 64, 30, 9) for x in range(124, 510, 32)], 14, LEAF_GREEN, 9, .8, heart=.3)
    for q in range(8): blades(a, 130 + 48 * q, 62, 16, 4, q)
    X = np.arange(w)[None]; y = np.arange(h)[:, None]; f = np.clip((h - 10 - y - 60 * noise(X / 30 + np.zeros((h, 1)), y / 60 + np.zeros((1, w)), 5)) / 90, 0, 1)[..., None]; a.px[:] = (a.px * f).astype(np.uint8)          # it goes over into the stem
    return a, dict(top=60)


def shaft(k):
    """The wall of the gorge (0.93), where the painted bank sinks into the dark: a wall of The Hidden Sky whose top fades into what is above it."""
    a = Art(640, 1400); a.px[:] = np.array(Image.open(f"{ROOT}/game/assets/environment/deep/side_{k}.webp").convert("RGBA")); a.px[..., :3] = (a.px[..., :3] * (a.px[..., 3:4] / 255.0)).astype(np.uint8)
    y = np.arange(1400)[:, None]; x = np.arange(640)[None]; f = np.clip((y - 60 * noise(x / 50 + np.zeros((1400, 1)), y / 50 + np.zeros((1, 640)), 3)) / 300, 0, 1)[..., None]; a.px[:] = (a.px * f).astype(np.uint8); return a, dict(wall=560)


def bough(k):
    """A root that reaches out sideways to be stood on, with a leaf or two at its end."""
    a = Art(330, 150); s = Q.Study.on(a, seed=20 + k); M = spline([(10, 78), (90, 60 + 6 * k), (190, 50), (300, 46)], False) if k != 1 else spline([(320, 78), (240, 60), (140, 50), (30, 46)], False)
    s.form(resample(kit.stroke_poly(M, [46, 44, 36, 20]), 8), ROOTC, 17, None, size=.55, rim=1, contour=.9); m = Art(330, 150); G_.row(m, M[4:-4] - (0, 6), "dot", W_, 3.2, 13, k); G_.row(m, M[6:-6] + (0, 6), "dash", (Y_, T_, O_)[k], 3, 16, k); G_.lay(a, m, .95, .3, k, floor=.65)
    e = (296, 44) if k != 1 else (34, 44); foliage(a, [(e[0], e[1] + 4, 18, 10), (165, 38, 60, 6)], 15, LEAF_GREEN if k else LEAF_GOLD, k, 1.0, heart=0); return a, dict(top=34)


def span(k):
    """A length of the root bridge, 100 wide; the lengths meet."""
    a = Art(140, 150); s = Q.Study.on(a, seed=40 + k); r = RG(k)
    for j, y in enumerate((64, 48)): M = spline([(-4, y + 6 * (j == 0)), (44, y - 5 + r.normal(0, 3)), (96, y + 4 + r.normal(0, 3)), (144, y + 6 * (j == 0))], False); s.form(resample(kit.stroke_poly(M, [27, 31, 28, 27]), 7), ROOTC, 12, None, size=.5, rim=.9, contour=.8)
    m = Art(140, 150); G_.row(m, np.array([(6, 44), (70, 42), (134, 44)]), "dot", W_, 3, 12, k); G_.row(m, np.array([(8, 64), (70, 64), (132, 64)]), ("tooth", "diamond", "dash")[k], [Y_, O_, T_], 5, 17, k); G_.lay(a, m, .95, .25, k, floor=.7)
    for x in (30, 92): x += r.normal(0, 14); L = r.uniform(26, 62); a.brush(spline([(x, 72), (x + r.normal(0, 8), 72 + L * .5), (x + r.normal(0, 12), 72 + L)], False), [5, 3, .8], (92, 60, 40))
    foliage(a, [(r.uniform(20, 120), 34, 16, 5)], 13, LEAF_GOLD if k == 1 else LEAF_GREEN, k, .8, heart=0); return a, dict(top=34)


def briar(k):
    """0: what is left of it in the dark; 1: closed. Thorns, and small pale flowers that open in the light."""
    a = Art(340, 560); r = RG(8); n = 11 if k else 5; H = 520 if k else 70
    for j in range(n):
        x = 60 + 220 * j / (n - 1); h = H * r.uniform(.72, 1); M = spline([(x, 550), (x + r.normal(0, 46), 550 - h * .35), (170 + (x - 170) * r.uniform(.2, 1.1), 550 - h * .7), (170 + r.normal(0, 60), 550 - h)], False); w = r.uniform(9, 17) * (1 if k else .8)
        a.brush(M, [w * 1.25, w * 1.1, w * .8, 3], (22, 14, 20)); a.brush(M + (-1.5, 0), [w, w * .85, w * .6, 1.5], (92, 50, 62)); a.brush(M + (-w * .2, 0), [w * .3, w * .26, w * .16, .6], (196, 116, 110), .8); S_ = resample(M, 21); N = normals(S_)
        for i in range(1, len(S_) - 1): d = (-1) ** i; q = r.uniform(12, 22); a.fill(np.array([S_[i] + (0, 6), S_[i] + N[i] * d * q + (0, -7), S_[i] + (0, -6)]), (232, 176, 150) if k else (150, 104, 100))
        if k and j % 2 == 0: G_.row(a, S_[2:-1], "dot", W_, 2.2, 24, j, .7)
    if k:
        for _ in range(12): x, y = r.uniform(70, 270), r.uniform(60, 470); [a.fill(kit.stroke_poly(np.array([(x, y), (x + 7 * math.cos(t), y + 7 * math.sin(t)), (x + 12 * math.cos(t), y + 12 * math.sin(t))]), [3, 8, 6]), (244, 206, 214)) for t in np.linspace(0, 6.283, 6)[:-1]]; a.dot(x, y, 3.6, Y_)
    return a, dict(foot=548)


def post(lit):
    """A post of the road with its bowl. As she is: the bowl is over her head."""
    a = Art(220, 470); s = Q.Study.on(a, seed=31); s.form([(88, 458), (94, 300), (90, 150), (130, 150), (126, 300), (134, 458)], G_.C_["brown"], 18, lambda m: G_.bound(m, [(110, 455), (110, 300), (110, 150)], [46, 32, 38], (.10, .42, .74), 1, gap=12), size=.6, rim=1, contour=1.0)
    s.form([(38, 96), (52, 138), (110, 160), (168, 138), (182, 96), (146, 104), (110, 107), (74, 104)], CLAYC, 26, lambda m: [G_.row(m, spline([(52, 112 + q), (110, 124 + q), (168, 112 + q)], False), k_, c, rr, g, i) for i, (q, k_, c, rr, g) in enumerate(((0, "dot", W_, 3, 11), (14, "tooth", [Y_, W_], 5, 15)))], size=.5, rim=1, contour=1.0)
    s.form([(36, 94), (74, 84), (110, 82), (146, 84), (184, 94), (146, 104), (110, 107), (74, 104)], CLAYC, 8, size=.4, rim=.8, contour=.7); a.fill(spline([(56, 94), (110, 87), (164, 94), (110, 101)]), (40, 20, 16) if not lit else (255, 190, 90))
    if lit:
        for q, c in ((1, (240, 110, 34)), (.72, (255, 178, 60)), (.42, (255, 244, 196))): a.fill(spline([(110 - 30 * q, 92), (110 - 24 * q, 92 - 34 * q), (110 - 4 * q, 92 - 84 * q, 1), (110 + 20 * q, 92 - 40 * q), (110 + 30 * q, 92)]), c, .95)
        kit.halo_glow(a, 110, 66, 64, (255, 186, 90), .6)
    foliage(a, [(110, 456, 44, 7)], 15, LEAF_GOLD, 2, .8, heart=0); return a, dict(foot=452)


def great(lit):
    """The last bowl, at the foot of the tree's hill: wide enough to lie in."""
    a = Art(560, 420); s = Q.Study.on(a, seed=33)
    for x in (150, 280, 410): s.form([(x - 34, 408), (x - 24, 250), (x + 24, 250), (x + 34, 408)], G_.C_["brown"], 20, lambda m, x=x: G_.bound(m, [(x, 405), (x, 330), (x, 250)], [66, 52, 48], (.2, .6), x // 130, gap=12), size=.6, rim=1, contour=1.0)
    s.form([(24, 172), (60, 246), (170, 290), (280, 300), (390, 290), (500, 246), (536, 172), (420, 192), (280, 198), (140, 192)], CLAYC, 50, lambda m: [G_.row(m, spline([(52, 196 + q), (160, 224 + q * 1.1), (280, 232 + q * 1.1), (400, 224 + q * 1.1), (508, 196 + q)], False), k_, c, rr, g, i) for i, (q, k_, c, rr, g) in enumerate(((0, "dot", W_, 4, 16), (17, "line", Y_, 4.4, 0), (31, "diamond", [O_, W_, T_], 8, 24), (47, "line", Y_, 4.4, 0)))], size=.7, rim=1, contour=1.1)
    s.form([(22, 170), (140, 150), (280, 146), (420, 150), (538, 170), (420, 192), (280, 198), (140, 192)], CLAYC, 10, size=.5, rim=.8, contour=.8); a.fill(spline([(54, 170), (280, 154), (506, 170), (280, 188)]), (40, 20, 16) if not lit else (255, 190, 90))
    if lit:
        for q, c in ((1, (240, 110, 34)), (.74, (255, 178, 60)), (.42, (255, 244, 196))): [a.fill(spline([(x - 52 * q, 172), (x - 40 * q, 172 - 44 * q), (x - 8 * q, 172 - h * q, 1), (x + 34 * q, 172 - 54 * q), (x + 52 * q, 172)]), c, .92) for x, h in ((170, 100), (280, 156), (390, 110))]
        kit.halo_glow(a, 280, 110, 210, (255, 186, 90), .6)
    return a, dict(foot=400)


def told(k):
    """Slabs: a root that rises under a lamp; thorns that close in its light, and sleep when its lid is shut."""
    w, h = 560, 400; a = Art(w, h); Q.Study.on(a, seed=k * 7 + 91).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("clay", "brown")[k % 2]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h)
    m.fill(np.array([[62, 146], [502, 146], [502, 338], [62, 338]]), (40, 30, 44), .95); G_.border(m, 58, 508, 116, 24, 0); G_.border(m, 58, 508, 340, 18, 1); m.fill(np.array([[282, 146], [286, 146], [286, 338], [282, 338]]), W_, .8)
    def jar(x, y, on):
        if on: [m.dot(x, y, q, (240, 170, 60), .22) for q in (70, 52, 36)]
        m.dot(x, y, 20, R_ if on else (120, 70, 52)); G_.row(m, np.array([(x + 14 * math.cos(t), y + 14 * math.sin(t)) for t in np.linspace(0, 6.283, 20)]), "dot", W_, 2, 7); m.dot(x, y, 6, Y_ if on else G_.BLACK)
    if k == 0:
        for x, y, on in ((172, 306, 0), (394, 226, 1)): m.brush(np.array([[x - 46, y + 26], [x + 46, y + 26]]), [13, 13], (150, 96, 56)); G_.row(m, np.array([[x - 40, y + 26], [x + 40, y + 26]]), "dot", W_, 2.4, 11); jar(x, y, on)
        for q in (-16, 0, 16): m.brush(np.array([[394 + q, 254], [394 + q * 1.8, 336]]), [9, 12], (150, 96, 56))
        G_.row(m, np.array([(470, 330), (470, 236)]), "tooth", Y_, 7, 22)
    else:
        for x0, on in ((172, 1), (394, 0)):
            jar(x0 - 56, 310, on)
            for j in range(6): x = x0 + 26 + j * 11; t = 160 if on else 314; m.brush(np.array([[x, 336], [x + 9 * (-1) ** j, (336 + t) / 2], [x, t]]), [5, 5, 2], (214, 92, 104)); G_.row(m, np.array([[x, 330], [x, t]]), "dash", W_, 1.8, 13, j)
    G_.lay(a, m, .98, .26, 95 + k, floor=.8); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN if x % 3 else LEAF_GOLD, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "lamp_shut": (lamp, 0), "lamp_open": (lamp, 1), "lift": (lift,), "giant": (giant, 0), "giant_gold": (giant, 1), "giant_head": (crown, 0), "giant_head_gold": (crown, 1), "shaft_0": (shaft, 0), "shaft_1": (shaft, 2), **{f"bough_{k}": (bough, k) for k in range(3)}, **{f"span_{k}": (span, k) for k in range(3)}, "briar_0": (briar, 0), "briar_1": (briar, 1), "post_0": (post, 0), "post_1": (post, 1), "great_0": (great, 0), "great_1": (great, 1), "road_0": (told, 0), "road_1": (told, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
