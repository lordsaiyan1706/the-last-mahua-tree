"""
The hidden river of Chapter 2 and the cave at its end (0.66).     python3 art/studio/hollow.py     (chapter2.py first: the wall of the gorge is its door)

The lead: "make the river longer and make the 2nd secret area that fish will guide but dont tell to follow the fish. A new painting a new fact".
hollow_0..3: the rock round the lower river, painted like the ground of the chapter, and the wall behind it. fish_ghost: what is left of the painting.
fish_black, _yellow, _red, _white, _green: the painting, one picture for each of its colours: they come back one after another (chapter2.gd). heaps: where the colours came from.
Our own fish: plain dots, dashes, triangles and diamonds. No scales, no water drops, nobody's signature.
"""
import json, sys
import gond as G_
import village as V_
import chapter2 as C2
from chapter2 import *
RG = np.random.default_rng
SURFACE = 1930
# the open space, seen from the gorge: along its floor to the west, up the end wall, back along its roof
FLOOR = [(3320, 2252), (3000, 2300), (2600, 2335), (2200, 2320), (1900, 2262), (1700, 2170), (1530, 2045), (1410, 1945), (1310, 1896), (1160, 1890), (900, 1890), (700, 1896), (612, 1880)]
ROOF = [(590, 1760), (640, 1560), (770, 1430), (960, 1378), (1180, 1386), (1370, 1470), (1500, 1640), (1600, 1850), (1720, 1965), (1900, 2010), (2120, 2030), (2290, 1960), (2370, 1820), (2460, 1776), (2550, 1826), (2610, 1950), (2760, 2010), (3000, 1995), (3200, 1962), (3320, 1938)]
X0, X1, Y0, Y1 = 400, 3680, 1250, 2620
WALL, SCALE = (1030, 1664), .80                          # the middle of the painting, and its size on the wall
floor_line = lambda: spline(FLOOR, False, 30)
roof_line = lambda: spline(ROOF, False, 30)


def cave():
    w, h = X1 - X0, Y1 - Y0; F, T = floor_line(), roof_line(); void = np.r_[F, T]
    gorge = C.top_line(0); g = gorge[(gorge[:, 0] > 3290) & (gorge[:, 0] < X1 + 40)]; wall = g[(g[:, 1] < 1938) & (g[:, 0] < 3330)]; bed = g[g[:, 1] > 2245]
    bed = bed[bed[:, 0] > 3321]
    # all that is rock: the great block, with the cave cut out of it and open to the gorge
    rock_ = np.r_[[[X0 - 200, wall[0, 1]]], wall, T[::-1], F[::-1], bed, [[X1 + 200, bed[-1, 1]], [X1 + 200, 2900], [X0 - 200, 2900]]]
    R = resample(np.r_[wall, T[::-1], F[::-1], bed], 5)
    E = C.Earth(X0, Y0, w, h); E._soil(rock_, R, 11); a = E.brushed(); yy, xx = np.mgrid[Y0:Y1, X0:X1].astype(np.float32); d = E.v
    sink = step(200, 430, d)[..., None]; px = a.px[..., :3].astype(np.float32); al = a.px[..., 3:4] / 255.0
    grey = px @ np.array([.3, .55, .15]); px = px * .62 + np.dstack([grey * .74, grey * .98, grey * .96]) * .38                       # wet, and no sun has seen it
    a.px[..., :3] = np.clip(px * (1 - sink) + np.array(C.DEEP_EARTH) * al * sink, 0, 255).astype(np.uint8)
    # the wall behind: broad quiet strokes of wet stone, lighter where light falls in
    B = Art(w, h); r = RG(21); n = noise(xx / 260, yy / 150, 1) * .6 + noise(xx / 70, yy / 44, 2) * .4; hall = np.exp(-(((xx - 1010) / 520) ** 2 + ((yy - 1640) / 330) ** 2)) + .55 * np.exp(-(((xx - 2455) / 200) ** 2 + ((yy - 1900) / 170) ** 2))
    t = np.clip(.10 + .34 * n + .55 * hall * (.6 + .5 * n), 0, 1); B.px[..., :3] = np.clip(ramp(t, (10, 20, 24), (28, 50, 54), (74, 92, 82), (150, 138, 106)), 0, 255).astype(np.uint8); B.px[..., 3] = 255; flatc = B.px.copy()
    for size, count, alpha in ((74, 2300, .55), (40, 3600, .6), (20, 5200, .6)):
        for _ in range(count):
            x, y = r.uniform(0, w - 1), r.uniform(0, h - 1); c = flatc[int(y), int(x), :3].astype(float) * r.uniform(.80, 1.24); q = r.normal(.10, .30); n_ = size * r.uniform(.6, 1.4)
            B.brush(np.array([[x - n_ * math.cos(q), y - n_ * math.sin(q)], [x + r.normal(0, 3), y + r.normal(0, 3)], [x + n_ * math.cos(q), y + n_ * math.sin(q)]]), [size * .12, size * r.uniform(.2, .42), size * .10], tuple(np.clip(c, 0, 255)), alpha)
    out = step(2650, 3300, xx)[..., None]; B.px[..., :3] = (B.px[..., :3] * (1 - out) + np.array((8, 13, 13)) * out).astype(np.uint8)          # at its mouth it is as dark as the gorge
    # shade under the roof and above the floor
    edge = cKDTree(resample(void, 14)).query(np.c_[xx[::4, ::4].ravel(), yy[::4, ::4].ravel()])[0].reshape(xx[::4, ::4].shape); edge = np.kron(edge, np.ones((4, 4)))[:h, :w]
    B.px[..., :3] = (B.px[..., :3] * (.34 + .66 * step(0, 120, edge))[..., None]).astype(np.uint8)
    m = Art(w, h); m.c.translate(-X0, -Y0); m.fill(np.r_[void, [[3330, 1938], [3330, 2252]]], (255, 255, 255)); B.px[:] = (B.px * (ndi.gaussian_filter(m.px[..., 3].astype(np.float32), 1.0) / 255.0)[..., None]).astype(np.uint8)
    B.over(a); a = B
    # roots that came through the roof, and what grows where no sun is
    for x, n_, q in ((720, 210, 9), (800, 120, 6), (1290, 230, 10), (1350, 150, 7), (1440, 190, 8), (2400, 96, 6), (2500, 120, 7), (1990, 90, 6), (2860, 110, 7)):
        y = float(np.interp(x, T[:, 0], T[:, 1])); L = [(x - X0, y - Y0 - 20)]
        for j in range(1, 6): L.append((L[-1][0] + r.normal(0, 13), L[-1][1] + n_ / 5))
        a.brush(spline(L, False) + (3, 2), [q, q * .8, 1.5], (16, 14, 14), .6); a.brush(spline(L, False), [q, q * .8, 1.2], (92, 74, 48), .95); a.brush(spline(L, False) - (1.5, 1), [q * .3, q * .25, .5], (176, 150, 96), .8)
    for x in np.arange(640, 1330, 17.0):
        y = float(np.interp(x, F[::-1, 0], F[::-1, 1])) - Y0 + 2
        if r.random() < .8: blades(a, x - X0, y, r.uniform(9, 24), 5, int(x), LEAF_GREEN if r.random() < .7 else LEAF_GOLD)
    for x, s in ((690, 30), (1356, 26), (1290, 20)): mushrooms(a, x - X0, float(np.interp(x, F[::-1, 0], F[::-1, 1])) - Y0 + 4, s, 4, int(x))
    # the crack the day comes in by
    c = np.array([(1176, 1352), (1170, 1376), (1181, 1384), (1174, 1412), (1192, 1398), (1190, 1382), (1201, 1370), (1194, 1352)], float) * (.55, 1) + (1186 * .45, 0) - (X0, Y0); a.fill(c, (255, 240, 190), .95, blur=3); a.fill(c, (255, 250, 222), 1)
    # it goes over softly into the ground that is there already: above, below, and where the gorge begins
    f = step(Y0 + 4, Y0 + 110, yy) * step(Y1 - 4, Y1 - 120, yy) * step(X0 + 4, X0 + 150, xx) * (1 - step(3470, 3660, xx)); right = (xx > 3318) & (yy < float(bed[0, 1]) - 40); f = f * ~right
    a.px[:] = (a.px * f[..., None]).astype(np.uint8)
    return a


# ------------------------------------------------------------------ the painting
MW, MH = 980, 500
BLACK, YELLOW, RED, WHITE, GREEN = (34, 26, 26), (232, 170, 54), (178, 58, 34), (244, 230, 200), (78, 122, 52)
EYES = []
NAMES = ("black", "yellow", "red", "white", "green")


def painting():
    L = {n: Art(MW, MH) for n in NAMES}; K, Y, R, W, G = (L[n] for n in NAMES); r = RG(8)
    # the great fish, looking to the water
    body = spline([(236, 300), (330, 208), (500, 170), (664, 200), (772, 268), (806, 304), (772, 342), (660, 398), (496, 420), (330, 384)]); head = spline([(664, 200), (772, 268), (806, 304), (772, 342), (662, 398), (690, 300)])
    tail = spline([(262, 300), (196, 232), (92, 172), (138, 300), (84, 432), (190, 368)]); R.fill(body, RED, .97); Y.fill(tail, YELLOW, .96)
    fins = [spline([(420, 184), (470, 104), (586, 92), (622, 118), (604, 186)]), spline([(404, 408), (384, 472), (448, 474), (510, 418)]), spline([(588, 412), (580, 462), (636, 458), (662, 398)])]
    for f in fins: Y.fill(f, YELLOW, .96)
    along = lambda k, a, b: spline([(a, 300 + k * 13), (400, 300 + k * 26), (520, 296 + k * 29), (b, 300 + k * 22)], False)
    ring = lambda m, q, s: G_.inside(m, body, [q], s, 999, 2)
    ring(W, ("dot", WHITE, 4.4, 14), 13); ring(Y, ("tooth", YELLOW, 6.4, 19), 31); ring(K, ("dot", BLACK, 2.8, 12), 47)
    G_.row(Y, along(0, 318, 636), "diamond", YELLOW, 11, 30); G_.row(W, along(-1, 322, 632), "dot", WHITE, 4.6, 14); G_.row(W, along(1, 322, 632), "dot", WHITE, 4.6, 14); G_.row(W, along(-1.75, 370, 620), "dash", WHITE, 4.0, 17); G_.row(W, along(1.75, 370, 620), "dash", WHITE, 4.0, 17)
    G_.row(K, along(0, 304, 624), "dot", BLACK, 4.2, 30)
    R.fill(head, RED, .97); hood = Art(MW, MH); hood.fill(head, (255, 255, 255))
    for m in (Y, W, K): m.px[:] = (m.px * (1 - hood.px[..., 3:4] / 255.0)).astype(np.uint8)          # the rows end at the gill
    Y.fill(spline([(700, 236), (770, 280), (796, 304), (768, 336), (700, 374), (716, 304)]), YELLOW, .5); G_.row(W, spline([(676, 214), (698, 300), (674, 388)], False), "dot", WHITE, 5.0, 15)
    W.dot(746, 286, 19, WHITE); K.dot(750, 286, 11, BLACK); EYES.append((750, 286, 10)); K.brush(spline([(802, 306), (778, 314), (756, 308)], False), [3, 4, 1.5], BLACK)
    for f in fins + [tail]:
        c = f.mean(0)
        for q in np.linspace(.12, .88, 7): e = f[int(q * len(f))]; K.line(np.array([c * .8 + e * .2, c * .12 + e * .88]), BLACK, 2.6, .9)
        G_.inside(W, f, [("dot", WHITE, 2.8, 11)], 7.0, 9, 3)
    for P in (body, head, tail, *fins): K.brush(np.r_[P, P[:1]], [4.2, 5.4, 4.2], BLACK, .96)
    # a bough of the Mahua over it, and its flowers
    for s, P in ((1, [(30, 40), (210, 62), (400, 44), (560, 26), (700, 34)]), (-1, [(950, 36), (880, 66), (790, 70), (720, 44)])):
        B = spline(P, False); R.fill(kit.stroke_poly(B, np.linspace(17, 6, len(B))), RED, .96); K.brush(B + (0, 8), [2, 2.4, 1], BLACK, .8); q = resample(B, 34); N = normals(q)
        for j in range(1, len(q) - 1):
            for u in (-1, 1):
                d = q[j + 1] - q[j]; d = d / np.linalg.norm(d); e = q[j] + (N[j] * u * .85 + d * .6) * r.uniform(28, 38); G.fill(kit.stroke_poly(np.array([q[j], (q[j] + e) / 2, e]), [2, 17, 2]), GREEN, .96); K.line(np.array([q[j], q[j] * .2 + e * .8]), BLACK, 1.6, .8)
        for j in range(2, len(q) - 1, 4):
            c = q[j] + (0, 44); K.line(np.array([q[j], c - (0, 14)]), BLACK, 2)
            for t in np.linspace(.35, 2.8, 5): W.fill(kit.stroke_poly(np.array([c - (0, 6), c + (13 * math.cos(t), 12 * math.sin(t)), c + (24 * math.cos(t), 25 * math.sin(t))]), [3, 9, 2]), WHITE, .97)
            Y.dot(c[0], c[1] - 8, 7.5, YELLOW)
    # what lives round it
    for x, y, s, f, c in ((160, 128, .9, 0, R), (886, 196, .95, 1, R), (884, 408, .85, 1, R), (300, 462, .7, 0, R)):
        P = G_.at(spline([(-52, 0), (-18, -22), (24, -20), (54, 0), (24, 18), (-18, 20)]), x, y, s, f); Q = G_.at(spline([(-46, 0), (-78, -20), (-66, 0), (-78, 20)]), x, y, s, f); c.fill(P, RED, .96); Y.fill(Q, YELLOW, .96); G_.row(W, G_.at([(-34, 0), (26, 0)], x, y, s, f), "dash", WHITE, 2.4, 10)
        for Z in (P, Q): K.brush(np.r_[Z, Z[:1]], [2.4, 3, 2.4], BLACK)
        e = G_.at([(36, -5)], x, y, s, f)[0]; W.dot(*e, 4.4, WHITE); K.dot(*e, 2.4, BLACK); EYES.append((e[0], e[1], 2))
    for x, hh in ((40, 120), (84, 80), (212, 66), (716, 64), (820, 84), (944, 118), (904, 56)):
        S = spline([(x, 478), (x + 6 * math.sin(x), 478 - hh * .5), (x + 10 * math.sin(x * 2), 478 - hh)], False); G.brush(S, [4, 4, 2], GREEN); q = resample(S, 14); N = normals(q)
        for j in range(1, len(q)):
            for u in (-1, 1): e = q[j] + N[j] * u * 17 + (0, -9); G.fill(kit.stroke_poly(np.array([q[j], (q[j] + e) / 2, e]), [1.5, 8, 1.5]), GREEN, .96)
    R.fill(np.array([(20, 480), (960, 480), (960, 498), (20, 498)]), RED, .96)
    for x in range(28, 952, 24): K.fill(np.array([(x, 497), (x + 10, 482), (x + 20, 497)]), BLACK, .95); W.dot(x + 22, 486, 2.6, WHITE)
    for x, y, q in EYES: yy, xx = np.mgrid[0:MH, 0:MW]; W.px[:] = (W.px * np.clip(np.hypot(xx - x, yy - y) - q, 0, 1)[..., None]).astype(np.uint8)          # the dark of an eye lies in the white
    void = Art(MW, MH); void.c.scale(1 / SCALE, 1 / SCALE); void.c.translate(-(WALL[0] - MW * SCALE / 2), -(WALL[1] - MH * SCALE / 2)); void.fill(np.r_[floor_line(), roof_line()], (255, 255, 255)); inside_ = ndi.gaussian_filter(ndi.minimum_filter(void.px[..., 3], 15).astype(np.float32), 4) / 255.0
    for a in L.values(): a.px[:] = (a.px * inside_[..., None]).astype(np.uint8)
    n = noise(np.arange(MW)[None] / 7 + np.zeros((MH, 1)), np.arange(MH)[:, None] / 7 + np.zeros((1, MW)), 1); worn = np.clip(.66 + .62 * n, .45, 1)[..., None]
    for a in L.values(): a.px[:] = (a.px * worn).astype(np.uint8)          # pigment on rough stone
    return L


STACK = ("red", "yellow", "green", "black", "white")       # what lies over what
def ghost(L):
    a = Art(MW, MH)
    for n in STACK: a.over(L[n])
    k = a.px[..., 3:4] / 255.0; c = a.px[..., :3] / np.maximum(k, .01); g = c.mean(-1, keepdims=True); f = noise(np.arange(MW)[None] / 60 + np.zeros((MH, 1)), np.arange(MH)[:, None] / 46 + np.zeros((1, MW)), 3)[..., None]
    a.px[..., :3] = np.clip((g * .55 + np.array((86, 84, 72))) * k * (.10 + .34 * f), 0, 255).astype(np.uint8); a.px[..., 3:4] = (255 * k * (.10 + .34 * f)).astype(np.uint8); return a


HEAPS = (("black", 70), ("yellow", 230), ("red", 390), ("white", 550), ("green", 710))
def heaps():
    """Charcoal, yellow earth, red earth, white earth, leaves: each on a flat stone."""
    a = Art(780, 120); r = RG(4)
    for (n, x), c in zip(HEAPS, (BLACK, YELLOW, RED, WHITE, GREEN)):
        kit.shape(a, spline([(x - 62, 100), (x - 44, 86), (x + 40, 84), (x + 64, 98), (x + 48, 114), (x - 50, 116)]), (92, 88, 76), volume=16, light=.6, ink=3, seed=x)
        if n == "green":
            for _ in range(26): q = r.uniform(-34, 34); y = 92 - r.uniform(0, 1) * (30 - abs(q) * .8); one_leaf(a, x + q, y, r.uniform(20, 32), r.uniform(-3.0, .1), tuple(np.array(GREEN) * r.uniform(.8, 1.3)), .34)
        elif n == "black":
            for _ in range(22): q = r.uniform(-34, 34); y = 90 - r.uniform(0, 1) * (28 - abs(q) * .7); t = r.uniform(-.5, .5); b = r.uniform(9, 17); a.brush(np.array([[x + q - b * math.cos(t), y - b * math.sin(t)], [x + q + b * math.cos(t), y + b * math.sin(t)]]), [r.uniform(6, 10), r.uniform(6, 9)], tuple(np.array(BLACK) * r.uniform(.8, 1.6))); a.brush(np.array([[x + q - b * .6, y - 3], [x + q + b * .6, y - 3]]), [1.6, 1.6], (110, 98, 92), .7)
        else:
            kit.shape(a, spline([(x - 42, 94), (x - 24, 66), (x - 2, 52), (x + 20, 64), (x + 42, 93), (x, 100)]), c, volume=22, light=.7, ink=2.4, seed=x + 1)
            for _ in range(70): q = r.normal(0, 24); a.dot(x + q, 96 - max(0, 34 - abs(q)) * r.uniform(0, 1), r.uniform(1.2, 3), tuple(np.clip(np.array(c) * r.uniform(.8, 1.25), 0, 255)), .8)
    return a


if __name__ == "__main__":
    C.ROCKS_ = None; a = cave(); book = json.load(open(f"{OUT}/pieces.json")); w = 1024
    for i in range(math.ceil(a.w / w)):
        t = Art(min(w, a.w - i * w), a.h); t.px[:] = a.px[:, i * w:i * w + t.w]; t.save(f"{OUT}/hollow_{i}.webp", quality=88); book[f"hollow_{i}"] = dict(at=[X0 + i * w, Y0], size=[t.w, t.h])
    # earth over all of it but the mouth, until she is in: from the first pool above one saw the light of the cave (0.67)
    q = 4; cw, ch = (X1 - X0) // q, (Y1 - Y0) // q; c = Art(cw, ch); c.c.scale(1 / q, 1 / q); c.c.translate(-X0, -Y0); c.fill(np.r_[floor_line(), roof_line()], (255, 255, 255)); m = c.px[..., 3].astype(np.float32) / 255.0
    m = ndi.gaussian_filter((ndi.distance_transform_edt(m < .5) < 26).astype(np.float32), 7); m = np.clip(m * 1.25, 0, 1) * (1 - step(2780, 3040, np.arange(cw) * q + X0))[None]; c = Art(cw, ch); c.px[..., :3] = (np.array(C.DEEP_EARTH) * m[..., None]).astype(np.uint8); c.px[..., 3] = (255 * m).astype(np.uint8); c.save(f"{OUT}/hollow_cover.webp", quality=90); book["cover"] = dict(at=[X0, Y0], size=[cw, ch], k=q)
    L = painting()
    for n in NAMES: L[n].save(f"{OUT}/fish_{n}.webp", quality=90); book[f"fish_{n}"] = dict(size=[MW, MH])
    ghost(L).save(f"{OUT}/fish_ghost.webp", quality=88); book["fish_ghost"] = dict(size=[MW, MH]); heaps().save(f"{OUT}/heaps.webp", quality=90); book["heaps"] = dict(size=[780, 120], foot=112, at=[x for _, x in HEAPS])
    book["hollow"] = dict(floor=np.round(floor_line()[::3].tolist() + [floor_line()[-1].tolist()], 1).tolist(), roof=np.round(roof_line()[::3].tolist() + [roof_line()[-1].tolist()], 1).tolist(), surface=SURFACE, wall=list(WALL), scale=SCALE)
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print("painted")
