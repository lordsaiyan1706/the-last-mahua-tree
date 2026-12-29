"""
What she sees at the end from the crown: the forest from above, first grey, then in colour and in flower, and every place she came through.
    python3 art/studio/view.py [name-filter]          -> game/assets/environment/view
The places are the game's own paintings, made small and set among the crowns; the forest is highland.py's, with a fifth of its crowns in blossom.
"""
import sys
from PIL import Image
from highland import *
E_ = f"{ROOT}/game/assets/environment"; OUT_V = f"{E_}/view"; CREAM = [(176, 150, 104), (226, 200, 146), (250, 234, 194), (255, 247, 224), (255, 253, 242)]


def crowns(k, flowers):
    """The same crowns as highland.forest_, stroke for stroke; with flowers, every fifth one is the colour of the Mahua's blossom and the rest greener."""
    a = Art(W2, 1000); r = RG(k + 12); X, Y = edge(W2, 74, k + 21, 190); a.fill(np.r_[np.c_[X, Y + 40], [(W2, 1000), (0, 1000)]], (18, 48, 50) if not flowers else (30, 62, 42))
    PAL = [(16, 44, 46), (28, 74, 62), (58, 112, 70), (128, 150, 74), (226, 196, 98)] if not flowers else [(24, 58, 38), (48, 98, 50), (96, 142, 62), (170, 178, 82), (244, 214, 120)]
    for row in range(8):
        for x in np.arange(-40, W2 + 60, 92 + row * 10):
            q = x + r.normal(0, 24); y = np.interp(q % W2, X, Y) + 26 + row * (52 + row * 9) + r.normal(0, 14); R = r.uniform(58, 92) * (1 + row * .11); dim = 1 - row * .085; b = flowers and int(x / (92 + row * 10) * 7 + row * 5) % 5 == 0
            for off in ((0, -W2, W2) if q < 160 or q > W2 - 160 else (0,)):
                g = RG(int(row * 997 + x * 3 + k + 900)); a.fill([(q + off + R * math.cos(t), y + R * .66 * math.sin(t)) for t in np.linspace(0, 6.28, 22)], PAL[0] if not b else (124, 130, 74), .85)
                for i in range(58): t, d = g.uniform(0, 6.28), g.random() ** .6; u, v = d * math.cos(t), d * math.sin(t); l = np.clip(.40 + .34 * (-v) + .22 * u + g.normal(0, .08) + (.22 if b else 0), 0, .999) * dim; L = R * .11; a.brush(np.array([(q + off + u * R - L, y + v * R * .7 + 2), (q + off + u * R, y + v * R * .7 - 2), (q + off + u * R + L, y + v * R * .7 + 1)]), [R * .05, R * .19, R * .05], ramp(np.array(l), *(CREAM if b else PAL)), .88)
    return a


def small(path, w, crop=None):
    i = Image.open(f"{E_}/{path}.webp").convert("RGBA"); i = i.crop(crop) if crop else i; return i.resize((int(w), int(i.height * w / i.width)), Image.LANCZOS)


def place(name):
    """One place: 640 x 480, its foot at y 420. What lies under that sinks into the crowns before it."""
    c = Image.new("RGBA", (640, 480)); put = lambda i, x, foot: c.alpha_composite(i, (int(x - i.width / 2), int(foot - i.height))) if x - i.width / 2 >= 0 and foot - i.height >= 0 else None; r = RG(len(name))
    if name == "home":
        for x, y, w, k in ((180, 372, 210, 0), (452, 366, 220, 1), (318, 424, 270, 0)): h = small(f"village/house_{k}", w); h.alpha_composite(small(f"village/house_{k}_art", w)); put(h, x, y)
    elif name == "lamps":
        for i in range(6): put(small("lamps/post_1", 44 + i * 9), 70 + i * 100, 330 + 22 * math.sin(i * 1.1) + i * 14)
    elif name == "river":                                                                    # it winds down through the crowns, and falls once
        a = Art(640, 480); C = spline([(610, 150), (470, 176), (380, 206), (430, 250), (300, 282), (150, 300)], False); a.fill(kit.stroke_poly(C, np.linspace(16, 60, len(C))), (52, 126, 150)); a.fill(kit.stroke_poly(C + (0, -3), np.linspace(9, 38, len(C))), (98, 178, 190)); [a.brush(C[j:j + 4] + (0, r.uniform(-9, 9) * j / len(C)), [2, 4, 2], (232, 246, 240), .8) for j in range(2, len(C) - 4, 3)]
        F = np.array([(122, 300), (178, 306), (188, 440), (116, 440)]); a.fill(F, (92, 168, 186)); [a.brush(np.array([(x, 304 + r.uniform(0, 14)), (x + r.normal(0, 3), 372), (x + r.normal(0, 5), 438)]), [3, 5, 4], (240, 250, 246), .75) for x in r.uniform(124, 182, 26)]; [a.dot(r.uniform(90, 212), 438 + r.normal(0, 9), r.uniform(5, 13), (246, 252, 250), .5) for _ in range(34)]; c = Image.fromarray(a.px.copy(), "RGBA") if a.px.shape[2] == 4 else c
    elif name == "bamboo":
        put(small("ridge/mesa_0", 560), 320, 404)
        for x, w, k in ((96, 96, 0), (172, 90, 1), (546, 92, 2)): put(small(f"chapter3/clump_{k}", w, (0, 0, 760, 1700)), x, 430)
        put(small("ridge/wheel", 150), 372, 246); a = Art(640, 480); a.brush(np.array([(372, 172), (366, 262)]), [9, 11], (112, 70, 42)); b = Image.fromarray(a.px.copy(), "RGBA"); b.alpha_composite(c); c = b
    elif name == "night":
        put(small("garden/great_awake", 330), 330, 392)
        for x, w, y in ((120, 74, 400), (540, 80, 404), (212, 60, 424), (470, 60, 430)): put(small("garden/lantern", w, (260, 0, 520, 420)), x, y)
    elif name == "wall":
        m = small("village/mural_wall", 420); [m.alpha_composite(small(f"village/mural_{k}", 420)) for k in ("tree", "deer", "people", "birds")]; put(m, 366, 424); put(small("chapter5/gateway_then", 190), 116, 428)
        put(small("chapter5/pillar_0", 78), 588, 432)
    elif name == "well":
        s = Image.open(f"{E_}/story/well_full.webp").convert("RGBA").crop((0, 90, 2200, 975)); put(s.resize((430, 173), Image.LANCZOS), 320, 430); put(small("well/arcade", 330), 320, 262)
    return c


def go(n):
    os.makedirs(OUT_V, exist_ok=True)
    if n.startswith("crowns"): _, k, f = n.split("_"); crowns(int(k), f == "1").save(f"{OUT_V}/{n}.webp", quality=86)
    else: place(n).save(f"{OUT_V}/{n}.webp", quality=90)


if __name__ == "__main__":
    J = [n for n in ("crowns_0_0", "crowns_0_1", "crowns_1_0", "crowns_1_1", "home", "lamps", "river", "bamboo", "night", "wall", "well") if len(sys.argv) < 2 or sys.argv[1] in n]
    with Pool(4) as p: p.map(go, J)
    print(J)
