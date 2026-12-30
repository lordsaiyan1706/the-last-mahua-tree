"""
The hidden house of Chapter 1: a painted home the forest has taken back.     python3 art/studio/old_house.py

After a picture of the project lead's (30 Dec 2026): a broken wall under a tiled roof, a tree with birds, peacocks and deer painted on it.
Drawn with this game's own village and Gond brushes. Plain dots, dashes, triangles and diamonds only; nothing copied from a painter.
old_house: the house as it stands. old_mural: the painting in all its colour (it wakes over the pale ghost that is part of the wall).
"""
import json, math, os
import wild
import gond as G_
import village as V_
from painterly import *
import kit
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = f"{ROOT}/game/assets/environment/old_house"
W, H, g = 1900, 940, 900
RG = np.random.default_rng
DOOR = (250, 400)                                 # the doorway, left and right
MID = 1090                                        # the painted tree stands here
eave = lambda x: 292 - 74 * x / W + 9 * math.sin(x / 170)


def peafowl(m, x, y, s, flip=False, seed=0):
    """Standing, the long train folded behind it. Feet at (x, y)."""
    f = lambda p: G_.at(spline(p), x, y, s, flip); r = RG(seed)
    train = f([(-6, -78), (-40, -74), (-92, -40), (-134, 14), (-150, 60), (-128, 78), (-96, 66), (-52, 16), (-10, -44)])
    m.fill(train, (40, 84, 78), .95)
    for u, n in ((.30, 2), (.46, 3), (.62, 3), (.78, 4), (.93, 3)):
        c = np.array([(-22, -62), (-60, -36), (-94, 2), (-122, 46), (-136, 66)]); t = u * 4; i = min(3, int(t)); p = c[i] + (c[i + 1] - c[i]) * (t - i); d = c[i + 1] - c[i]; d = d / np.linalg.norm(d); N = np.array([-d[1], d[0]])
        for k in range(n):
            q = G_.at([p + N * (k - (n - 1) / 2) * 17], x, y, s, flip)[0]
            for z, col in ((8.6, G_.GREEN), (6.4, G_.YELLOW), (4.2, G_.ORANGE), (2.3, (38, 74, 124))): m.dot(q[0], q[1], z * s, col, .96)
    m.brush(np.r_[train, train[:1]], [2.2 * s, 2.6 * s, 2.2 * s], G_.WHITE, .95)
    for lx in (6, 20): m.brush(G_.at([(lx, -34), (lx + 3, -14), (lx + 1, 0)], x, y, s, flip), [3.2 * s, 2.6 * s], G_.YELLOW); m.brush(G_.at([(lx - 7, 0), (lx + 12, 0)], x, y, s, flip), [2 * s, 2 * s], G_.YELLOW)
    G_.flat(m, f([(-26, -62), (-6, -88), (22, -92), (38, -74), (30, -46), (8, -32), (-14, -40)]), (44, 84, 138), [("dot", G_.WHITE, 1.9 * s, 7 * s), ("dash", G_.YELLOW, 1.7 * s, 9 * s), ("dot", G_.TEAL, 1.8 * s, 7 * s)], w=2.2 * s, gap=6.5 * s, seed=seed)
    G_.flat(m, f([(-20, -60), (0, -74), (20, -66), (4, -48)]), G_.ORANGE, [("bar", G_.WHITE, 1.5 * s, 6 * s)], w=1.8 * s, seed=seed + 1)
    G_.flat(m, f([(14, -88), (26, -120), (28, -150), (36, -164), (50, -162), (54, -150), (44, -140), (42, -112), (38, -76)]), (44, 84, 138), [("dot", G_.WHITE, 1.6 * s, 6.5 * s)], w=2.2 * s, seed=seed + 2)
    m.fill(G_.at([(52, -158), (70, -150), (52, -146)], x, y, s, flip), G_.YELLOW)
    for q in (-20, 0, 20): t = math.radians(q - 92); a, b = (42, -164), (42 + 22 * math.cos(t), -164 + 22 * math.sin(t)); m.line(G_.at([a, b], x, y, s, flip), G_.TEAL, 1.9 * s); m.dot(*G_.at([b], x, y, s, flip)[0], 3.2 * s, G_.YELLOW)
    e = G_.at([(44, -154)], x, y, s, flip)[0]; m.dot(*e, 3.2 * s, G_.WHITE); m.dot(e[0] + .5 * s, e[1], 1.7 * s, G_.BLACK)


def painting():
    m = Art(W, H); y = g - 112; r = RG(5)
    G_.border(m, MID - 560, MID + 560, y + 14, 40, 0); G_.row(m, np.array([[MID - 556, y + 66], [MID + 556, y + 66]]), "dot", G_.WHITE, 4.2, 17)
    # the tree: a broad trunk, and boughs that reach out to both sides
    B = [spline([(MID + s * 8, y - 290), (MID + s * 60, y - 372 - 10 * q), (MID + s * (190 - 34 * q), y - (404 + 34 * q)), (MID + s * (408 - 122 * q), y - (356 + 74 * q))], False) for s in (-1, 1) for q in (0, 1, 2)] + [spline([(MID, y - 290), (MID - 5, y - 390), (MID, y - 468)], False)]
    for P in B: m.fill(kit.stroke_poly(P, np.linspace(30, 8, len(P))), (150, 56, 32), .96)
    T = spline([(MID - 78, y + 4), (MID - 38, y - 70), (MID - 27, y - 180), (MID - 30, y - 290), (MID, y - 330), (MID + 30, y - 290), (MID + 27, y - 180), (MID + 38, y - 70), (MID + 78, y + 4)])
    G_.flat(m, T, (150, 56, 32), [("dot", G_.WHITE, 3.4, 11), ("line", G_.YELLOW, 3.4, 0), ("tooth", G_.WHITE, 4.0, 13)], w=3.6, gap=11)
    for i, P in enumerate(B):
        G_.row(m, P, "tooth" if i % 2 else "dot", G_.WHITE if i % 2 else G_.YELLOW, 2.8, 12, i); S = resample(P[len(P) // 5:], 25); N = normals(S)
        for j in range(1, len(S)):
            for s in (-1, 1):
                d = S[j] - S[j - 1]; d = d / (np.linalg.norm(d) + 1e-6); q = S[j] + (N[j] * s * .9 + d * .5) * r.uniform(30, 40); L = kit.stroke_poly(np.array([S[j], (S[j] + q) / 2, q]), [2, 17, 2])
                m.fill(L, ((58, 104, 60), (98, 130, 54), (58, 104, 60), (206, 150, 52))[(j * 2 + (s > 0) + i) % 4], .96); m.line(np.array([S[j], S[j] * .25 + q * .75]), G_.WHITE, 1.9, .9)
        e = S[-1]
        for t in np.linspace(0, 6.283, 7)[:-1]: m.dot(e[0] + 10 * math.cos(t), e[1] - 8 + 10 * math.sin(t), 5.6, G_.WHITE)
        m.dot(e[0], e[1] - 8, 5, G_.ORANGE)
    G_.bird_(m, MID - 176, y - 412, 1.0, (150, 62, 40), G_.YELLOW, False, 1, (44, 84, 138)); G_.bird_(m, MID + 176, y - 412, 1.0, (150, 62, 40), G_.YELLOW, True, 2, (44, 84, 138))
    peafowl(m, MID - 218, y - 146, 1.36, False, 3); peafowl(m, MID + 218, y - 146, 1.36, True, 4)
    G_.deer_(m, MID - 176, y + 6, .98, (168, 66, 38), G_.WHITE, False, False, 5); G_.deer_(m, MID + 176, y + 6, .98, (168, 66, 38), G_.WHITE, True, False, 6)
    for x in (-452, -404, -92, 96, 408, 456): V_.sprig_(m, MID + x, y + 6, r.uniform(52, 78), ((70, 118, 62), (158, 58, 36))[int(abs(x)) % 2])
    for x, dy in ((-470, -170), (-440, -262), (470, -170), (440, -262), (-330, -44), (330, -44), (-92, -196), (92, -196)):
        for a_ in np.linspace(0, 6.283, 7)[:-1]: m.dot(MID + x + 9 * math.cos(a_), y + dy + 9 * math.sin(a_), 5, G_.WHITE)
        m.dot(MID + x, y + dy, 4.6, G_.ORANGE)
    n = noise(np.arange(W)[None] / 7 + np.zeros((H, 1)), np.arange(H)[:, None] / 7 + np.zeros((1, W)), 1); m.px[:] = (m.px * np.clip(.70 + .5 * n, .52, 1)[..., None]).astype(np.uint8)          # pigment on rough clay
    return m


def house(paint):
    a = Art(W, H); r = RG(12); wall = [(150, g), (146, eave(150) + 6)] + [(x, eave(x) + 6) for x in range(200, 1760, 60)] + [(1772, eave(1772) + 10), (1764, 420), (1792, 470), (1770, 560), (1812, 640), (1800, g)]
    V_.plaster(a, wall, (150, 84, 56), 31, .9); yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); on = a.px[..., 3] > 200
    # the smoother, paler coat that carries the painting; it has come away in ragged pieces
    f = noise(xx / 210 + 4, yy / 160 + 2, 2) * .56 + noise(xx / 62, yy / 50 + 6, 3) * .30 + noise(xx / 19, yy / 17, 1) * .14; box = np.maximum(np.abs(xx - MID) / 660, np.abs(yy - (g - 340)) / 410); coat = f - 1.7 * np.clip(box - .84, 0, 2) + .34 * (1 - step(.62, .92, box))
    k = step(.30, .315, coat)[..., None] * on[..., None]; edge = (step(.285, .30, coat) - step(.30, .33, coat)).clip(0, 1)[..., None] * on[..., None]; P = Art(W, H); V_.plaster(P, [(0, 0), (W, 0), (W, H), (0, H)], (214, 156, 104), 77, .9)
    px = a.px[..., :3].astype(np.float32); px = px * (1 - k) + P.px[..., :3] * k; px = px * (1 - .62 * edge) + np.array((72, 38, 26)) * .62 * edge
    A = paint.px[..., 3:4] / 255.0 * k; c = paint.px[..., :3] / np.maximum(paint.px[..., 3:4] / 255.0, .01); grey = c.mean(-1, keepdims=True); pale = c * .35 + grey * .30 + np.array((206, 150, 104)) * .42; wear = np.clip(.40 + .5 * noise(xx / 34, yy / 26, 5), .2, .8)[..., None]; px = px * (1 - A * .42 * wear) + pale * A * .42 * wear          # what the rains have left of it
    a.px[..., :3] = np.clip(px, 0, a.px[..., 3:4]).astype(np.uint8); mask = k[..., 0]
    b = Art(W, H)
    for _ in range(8):
        x, y, t = r.uniform(420, 1740), r.uniform(eave(900) + 40, 460), r.uniform(1.2, 1.9); Q = [(x, y)]
        for q in range(int(r.integers(9, 20))): t = float(np.clip(t + r.normal(0, .3), .7, 2.4)); n = r.uniform(10, 24); x += math.cos(t) * n; y += math.sin(t) * n; Q.append((x, y))
        b.brush(np.array(Q) + (2, 1.5), [2, 2, .8], (224, 178, 128), .35); b.brush(np.array(Q), [2.6, 2.2, .7], (52, 28, 18), .7)
    for _ in range(80): x = r.uniform(170, 1780); n = r.uniform(40, 240); y = eave(x); b.brush(np.array([[x, y], [x + r.normal(0, 5), y + n * .5], [x + r.normal(0, 8), y + n]]), [r.uniform(8, 26), 14, 3], (66, 60, 38) if r.random() < .5 else (56, 30, 24), .20)
    for _ in range(420): x = r.uniform(150, 1800); y = g - abs(r.normal(0, 46)); n = r.uniform(10, 26); b.brush(np.array([[x - n, y + r.normal(0, 3)], [x, y], [x + n, y + r.normal(0, 3)]]), [3, r.uniform(5, 11), 3], (78, 88, 40) if r.random() < .6 else (52, 58, 34), .26)
    b.px[:] = (b.px * on[..., None]).astype(np.uint8); a.over(b)
    # the doorway: dark within, old timber round it
    d0, d1 = DOOR; top = 470; a.fill(np.array([[d0, g], [d0, top], [d1, top], [d1, g]]), (30, 20, 20))
    for x in range(d0, d1, 6): u = (x - d0) / (d1 - d0); a.brush(np.array([[x, top + 8], [x, g - 4]]), [7, 7], tuple(np.array((38, 26, 24)) + np.array((34, 26, 14)) * max(0, 1 - abs(u - .35) * 3)), .5)
    for P_, w in (([(d0 - 8, g), (d0 - 12, 690), (d0 - 6, top - 8)], 34), ([(d1 + 8, g), (d1 + 14, 690), (d1 + 8, top - 6)], 34), ([(d0 - 62, top - 22), ((d0 + d1) / 2, top - 32), (d1 + 66, top - 18)], 40)): kit.shape(a, kit.stroke_poly(np.array(P_, float), [w, w * .92, w]), (112, 62, 38), lambda l, f_: [l.brush(np.array(P_, float) + (q, q), [1.6, 1.4], (62, 32, 22), .6) for q in (-8, -2, 5)], volume=12, light=.7, ink=3, seed=4, rim=.8)
    # rafters, then the country tiles, some of them gone
    V_.shade(a, [(150, eave(150)), (1790, eave(1790)), (1790, eave(1790) + 120), (150, eave(150) + 120)], .62, .0, (34, 14, 14))
    for x in range(210, 1800, 176): y = eave(x); kit.shape(a, kit.stroke_poly(np.array([(x - 26, y - 34), (x + 8, y + 16), (x + 26, y + 54)], float), [26, 28, 26]), (104, 56, 36), volume=11, light=.6, ink=3, seed=x, rim=.7)
    R = Art(W, H); span = 1760
    for i in range(7):
        for x in np.arange(84, 1846, 25.0):
            y = eave(x) - 96 + i * 19 + 4 * math.sin(x / 31 + i); q = r.uniform(.6, 1.12)
            if y < 20 or (i < 3 and abs(x - 640) < 62 - i * 14) or (i > 4 and (abs(x - 1420) < 44 or r.random() < .05)): continue
            base = np.array(ramp(np.array(np.clip(.40 + .26 * q - .45 + r.normal(0, .11) + .05 * i, 0, 1)), (72, 30, 22), (140, 62, 38), (188, 96, 58), (222, 142, 92)))
            R.fill(spline([(x - 14, y - 12), (x - 12, y + 12, 1), (x, y + 17), (x + 12, y + 12, 1), (x + 14, y - 12), (x, y - 16)], True, 5), base * .66); R.brush(np.array([[x - 1, y - 12], [x + 1, y + 11]]), [21, 24], base, .95); R.brush(np.array([[x + 6, y - 9], [x + 7, y + 8]]), [2.4, 3.4], np.clip(base * 1.36, 0, 255), .65)
            if r.random() < .13: R.brush(np.array([[x - 13, y + 5], [x + 13, y + 8]]), [4, 6], (92, 108, 46), .75)
    a.over(R)
    for x in range(120, 1850, 46):
        if r.random() < .55: wild.leaves(a, x, eave(x) - 106, 24, 8, 9, 11, wild.LEAF_, x)
    # the forest: leaves over the roof, long strands down the wall, never over the middle of the painting
    for x, w, n in ((250, 190, 170), (560, 120, 90), (1560, 170, 150), (1790, 110, 110)): wild.leaves(a, x, eave(x) - 60, w, 34, n, 21, wild.LEAF_, x)
    for i, (x, n) in enumerate(((176, 330), (226, 150), (446, 420), (498, 250), (560, 330), (610, 130), (1500, 190), (1580, 330), (1640, 210), (1712, 440), (1764, 300))): y = eave(x); wild.spray(a, [(x, y - 24), (x + r.normal(0, 9), y + n * .5), (x + r.normal(0, 14), y + n)], int(n / 34), 23, wild.LEAF_, i, 0, 9)
    for x in range(140, 1810, 22):
        if not DOOR[0] - 6 < x < DOOR[1] + 6: blades(a, x, g + 4, r.uniform(20, 46), 6, x, LEAF_GREEN if r.random() < .7 else LEAF_GOLD)
    lit = np.clip(.70 + .42 * step(500, 1700, xx) + .10 * step(500, 250, yy), .6, 1.12)[..., None] * np.array([1.0, .99, .96]); a.px[..., :3] = np.clip(a.px[..., :3] * lit, 0, a.px[..., 3:4]).astype(np.uint8)          # the sun stands to the right
    return a, mask



CW, CH = 1040, 640
def card():
    """The ground of a card: dark wall, a worn line of ochre round it, a flower above, a bird and a sprig. The words are the game's own."""
    a = Art(CW, CH); r = RG(3); rag = lambda d, s: spline([(x + RG(s + i).normal(0, 2.2), y + RG(s + 50 + i).normal(0, 2.2)) for i, (x, y) in enumerate([(40 + d, 70 + d), (300, 60 + d), (520, 62 + d), (760, 60 + d), (CW - 40 - d, 70 + d), (CW - 32 - d, 220), (CW - 34 - d, 420), (CW - 42 - d, CH - 44 - d), (760, CH - 36 - d), (520, CH - 38 - d), (280, CH - 35 - d), (40 + d, CH - 46 - d), (32 + d, 420), (34 + d, 220)])], True, 24)
    sh = Art(CW, CH); sh.fill(rag(-8, 1) + (4, 10), (0, 0, 0), .55, blur=9); a.over(sh); a.fill(rag(0, 2), (43, 27, 25), .97); a.fill(np.array([(CW / 2 + 56 * math.cos(t), 62 + 46 * math.sin(t)) for t in np.linspace(0, 6.283, 40)]), (43, 27, 25), 1)
    b = Art(CW, CH)
    for _ in range(900): x, y = r.uniform(44, CW - 44), r.uniform(78, CH - 50); n = r.uniform(14, 44); b.brush(np.array([[x - n, y + r.normal(0, 4)], [x, y], [x + n, y + r.normal(0, 4)]]), [2, r.uniform(4, 11), 2], (62, 40, 34) if r.random() < .5 else (32, 20, 20), .24)
    b.px[:] = (b.px * (a.px[..., 3:4] > 240)).astype(np.uint8); a.over(b)
    for d, w, al in ((20, 5.5, .95), (30, 1.8, .55)):
        L = rag(d, 9 + d); L = np.r_[L, L[:1]]
        for i in range(0, len(L) - 7, 6):
            if r.random() < .93: a.brush(L[i:i + 7], [w * r.uniform(.5, .9), w * r.uniform(.8, 1.2), w * r.uniform(.4, .9)], (184, 104, 62), al)
    a.fill(np.array([(CW / 2 + 60 * math.cos(t), 66 + 44 * math.sin(t)) for t in np.linspace(math.pi, 6.283, 30)] + [(CW / 2 + 60, 100), (CW / 2 - 60, 100)]), (43, 27, 25), 1)
    for t in np.linspace(-1.57, 4.71, 6)[:-1]: c = (CW / 2 + 23 * math.cos(t), 62 + 23 * math.sin(t)); a.fill(np.array([(c[0] + 17 * math.cos(u), c[1] + 15 * math.sin(u)) for u in np.linspace(0, 6.283, 20)[:-1]]), (250, 232, 196), 1); a.line(np.array([(CW / 2 + 9 * math.cos(t), 62 + 9 * math.sin(t)), c]), (214, 150, 92), 2.4)
    a.dot(CW / 2, 62, 9, (222, 104, 40))
    G_.bird_(a, CW - 158, 208, 1.15, (176, 78, 40), G_.YELLOW, True, 3, (150, 62, 40))
    S = spline([(CW - 250, CH - 66), (CW - 190, CH - 84), (CW - 130, CH - 124), (CW - 92, CH - 176)], False); a.brush(S, [3, 4, 2], (206, 150, 70), .95); q = resample(S, 23); N = normals(q)
    for j in range(1, len(q)):
        for s in (-1, 1): d = q[j] - q[j - 1]; d = d / np.linalg.norm(d); e = q[j] + (N[j] * s * .8 + d * .7) * 27; a.fill(kit.stroke_poly(np.array([q[j], (q[j] + e) / 2, e]), [2, 12, 2]), (206, 150, 70), .95)
    return a


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); m = painting(); a, mask = house(m)
    mask = mask * (np.arange(H)[:, None] > np.array([eave(x) + 20 for x in range(W)])[None]); w = Art(W, H); w.px[:] = (m.px * np.clip(mask, 0, 1)[..., None]).astype(np.uint8); w.px[:] = (w.px * (a.px[..., 3:4] > 0)).astype(np.uint8)
    a.save(f"{OUT}/old_house.webp", quality=90); w.save(f"{OUT}/old_mural.webp", quality=90)
    card().save(f"{OUT}/card.webp", quality=92)
    json.dump({"old_house": dict(size=[W, H], foot=g, mural=[MID - W / 2, g - 380]), "old_mural": dict(size=[W, H], foot=g), "card": dict(size=[CW, CH])}, open(f"{OUT}/pieces.json", "w")); print("painted")
