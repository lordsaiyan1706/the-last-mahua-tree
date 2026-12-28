"""
The lights that lead into another level: a ring of living roots with a painted picture of what lies beyond. An ordinary light is a crook with a seed lamp (chapter1.py).
way_water leads to The Water Stairs, way_night to The Night Garden. Invented; the marks have no meaning.     python3 art/studio/ways.py
"""
import json
import chapter5 as V5
from chapter5 import *
OUT = f"{ROOT}/game/assets/environment/ways"
KIND = {"water": dict(deep=(24, 62, 88), light=(110, 214, 232), glow=(110, 220, 236)), "night": dict(deep=(40, 30, 78), light=(196, 160, 255), glow=(176, 146, 255))}


def picture(a, kind, on):
    """What lies beyond, painted on the disc."""
    c, K = (190, 170), KIND[kind]; k = 1.0 if on else .62; m = Art(380, 400); ring = lambda q, n=48: np.array([(c[0] + q * math.cos(t), c[1] + q * math.sin(t)) for t in np.linspace(0, 6.283, n)[:-1]])
    deep = tuple(int(v * (1.35 if on else .9)) for v in K["deep"]); kit.shape(a, ring(112), deep, volume=20, light=.6, ink=4, seed=3, rim=.5)
    G_.row(m, ring(98), "dot", G_.WHITE, 5, 17, 1, k)
    if kind == "water":                                                               # one pool over another, and a leaf afloat
        for j, y in enumerate((158, 178, 198, 218, 238)):
            half = math.sqrt(max(0, 84 ** 2 - (y - c[1]) ** 2)); G_.row(m, np.array([(x, y + 5 * math.sin(x * .09 + j)) for x in np.arange(c[0] - half, c[0] + half, 6)]), ("line", "dot")[j % 2], (K["light"], G_.WHITE)[j % 2], 4.4, 13, j, k)
        m.brush(np.array([[146, 142], [234, 142]]), [13, 13], G_.GREEN); G_.row(m, np.array([[150, 142], [232, 142]]), "dot", G_.YELLOW, 3, 13)
        for x, y in ((160, 104), (190, 92), (220, 104)): G_.row(m, np.array([[x, y], [x, y + 20]]), "dash", K["light"], 4, 11, x, k)
    else:                                                                             # a flower that keeps a light, and fireflies
        G_.row(m, spline([(190, 250), (184, 214), (190, 184)], False), "line", G_.GREEN, 7, 0, 1, k)
        for t in (-.95, -.48, 0, .48, .95):
            tip = (190 + 66 * math.sin(t), 186 - 66 * math.cos(t)); side = (13 * math.cos(t), 13 * math.sin(t)); mid = (190 + 36 * math.sin(t), 186 - 36 * math.cos(t))
            m.fill(np.array([(190, 188), (mid[0] - side[0], mid[1] - side[1]), tip, (mid[0] + side[0], mid[1] + side[1])]), K["light"] if on else (122, 104, 160)); G_.row(m, np.array([(190 + 14 * math.sin(t), 186 - 14 * math.cos(t)), (190 + 54 * math.sin(t), 186 - 54 * math.cos(t))]), "dot", G_.WHITE, 2.6, 9, 1, k)
        for x, y in ((126, 128), (150, 96), (232, 98), (256, 132), (124, 186), (254, 190), (148, 222), (236, 224)): m.dot(x, y, 5, G_.YELLOW, k)
    G_.lay(a, m, .97, .2, 5, floor=.8)


def way(kind):
    """Two roots that grow round and meet. Asleep, and its light as a separate picture over it."""
    L = Layer(380, 400); c = (190, 170); arc = lambda t0, t1, q: [(c[0] + q * math.cos(t), c[1] + q * math.sin(t)) for t in np.linspace(t0, t1, 9)]
    L.tube([(120, 404), (118, 340)] + arc(2.2, 4.9, 130), [44, 38, 32, 30, 28, 26, 24, 22, 18, 14, 7], BARK, 41, 6, .75, plates=.5)
    L.tube([(262, 404), (262, 340)] + arc(.94, -1.95, 134), [44, 38, 32, 30, 28, 26, 24, 22, 18, 14, 7], BARK, 42, 6, .75, plates=.5)
    for i, (x, e) in enumerate(((120, 34), (262, 350))): L.tube([(x, 356), ((x + e) / 2, 380), (e, 396)], [28, 18, 6], BARK, 43 + i, 5, .8, plates=.5)
    a = Art(380, 400); picture(a, kind, False); a.over(L.brushed(length=16, width=4), 0, 0)
    foliage(a, [(80, 84, 26, 14), (292, 72, 28, 14), (190, 38, 30, 12)], 34, LEAF_GREEN, 5, 1.2, heart=0)
    b = Art(380, 400); kit.halo_glow(b, *c, 175, KIND[kind]["glow"], .55); picture(b, kind, True); kit.halo_glow(b, *c, 90, KIND[kind]["glow"], .28)
    return {f"way_{kind}": a, f"way_{kind}_light": b}, dict(foot=386)


if __name__ == "__main__":
    book = {}
    for kind in KIND:
        arts, info = way(kind)
        rooted(arts[f"way_{kind}"], info["foot"], 4)
        for n, art in arts.items(): art.save(f"{OUT}/{n}.webp", quality=90); book[n] = {**info, "size": [art.w, art.h]}
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "pieces")
