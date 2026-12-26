"""
The great Mahua: the symbol of the game.

Construction: five ribbons, each one continuous from root tip, through the trunk, to a limb.
Botany kept from life: leaves gather in whorls at the ends of twigs, and the fleshy cream
flowers hang mouth-down in clusters beneath them.
States share one skeleton: "bloom", "fading" (dry leaves, no flowers), "bare".
"""
import sys
from kit import *

OX, OY = 130, 130                       # margin around the drawing coordinates below
W, H, GROUND = 2600 + 2 * OX, 2200 + OY, 2168 + OY

A = [(1.1, RED, "dots", CREAM), (.8, OCHRE, "blocks", RUST), (.9, MOSS, "eyes", IVORY), (.8, TERRA, "leafs", MUSTARD)]
B = [(.8, OCHRE, "slant", RUST), (1.1, RED, "dots", CREAM), (.7, BARK, "dots", MUSTARD), (.9, LEAF, "leafs", CREAM)]
C = [(.8, MOSS, "dots", CREAM), (.9, TERRA, "blocks", IVORY), (1.0, RED, "dots", CREAM), (.8, OCHRE, "leafs", RUST), (.7, BARK, "dots", MUSTARD)]
D = [(.9, LEAF, "eyes", IVORY), (1.1, RED, "dots", CREAM), (.8, OCHRE, "blocks", RUST), (.8, TERRA, "slant", CREAM)]
E = [(.9, TERRA, "leafs", MUSTARD), (.8, BARK, "dots", MUSTARD), (.9, OCHRE, "eyes", RUST), (1.1, RED, "dots", CREAM)]

RIBBONS = [  # drawn back to front
    ([(860, 2175), (1060, 2090), (1185, 1900), (1240, 1600), (1225, 1270), (1120, 930), (950, 650), (760, 450), (560, 350)],
     [50, 130, 200, 190, 170, 130, 90, 60, 22], B),
    ([(1780, 2175), (1560, 2095), (1435, 1900), (1385, 1600), (1405, 1270), (1530, 950), (1720, 700), (1950, 520), (2150, 450)],
     [50, 130, 200, 190, 170, 130, 90, 58, 22], D),
    ([(1300, 2190), (1290, 2000), (1322, 1700), (1290, 1370), (1235, 1060), (1300, 760), (1390, 480), (1370, 240)],
     [150, 190, 210, 190, 140, 100, 62, 22], C),
    ([(330, 2168), (640, 2140), (930, 2040), (1125, 1840), (1180, 1590), (1085, 1350), (850, 1215), (570, 1175), (240, 1250)],
     [24, 80, 165, 215, 205, 165, 118, 74, 22], A),
    ([(2010, 2168), (1770, 2130), (1580, 2010), (1450, 1790), (1400, 1500), (1500, 1200), (1740, 1000), (2060, 930), (2370, 985)],
     [30, 90, 165, 195, 190, 160, 112, 72, 22], E),
]
SIDE = [  # (ribbon, position along it, turn in degrees, length)
    (0, .62, 60, 330), (0, .70, -50, 300), (0, .80, 48, 270), (0, .88, -52, 220), (0, .95, 45, 170),
    (1, .62, -60, 330), (1, .70, 50, 300), (1, .80, -48, 280), (1, .88, 52, 230), (1, .95, -45, 170),
    (2, .60, -55, 300), (2, .66, 52, 320), (2, .77, -56, 270), (2, .85, 54, 260), (2, .94, -48, 170), (2, .97, 48, 150),
    (3, .68, 62, 300), (3, .76, 55, 270), (3, .80, -55, 230), (3, .87, 58, 240), (3, .91, -58, 210), (3, .96, 45, 160),
    (4, .68, -62, 300), (4, .76, -55, 270), (4, .80, 55, 230), (4, .87, -58, 240), (4, .91, 58, 210), (4, .96, -45, 160),
]
TWIG = [[(1, RED, "dots", CREAM), (1, OCHRE, "blocks", RUST)], [(1, LEAF, "dots", CREAM), (1, RED, "dots", MUSTARD)]]
WHOLE = {"bloom": [(LEAF, MUSTARD), (MOSS, LEAF), (OCHRE, MUSTARD), (LEAF, OCHRE), (MOSS, MUSTARD)],
         "fading": [(RUST, OCHRE), (TERRA, OCHRE), (mix(BARK, OCHRE, .5), OCHRE)]}


def skeleton():
    rng = np.random.default_rng(12)
    twigs, tips = [], []
    lines = [resample(spline(p, False), 7) for p, _, _ in RIBBONS]
    for r, t, turn, L in SIDE:
        S = lines[r]
        i = int(t * (len(S) - 1))
        d = S[min(i + 6, len(S) - 1)] - S[i - 6]
        a = math.atan2(d[1], d[0]) + math.radians(turn)
        p = [S[i]]
        for k in range(3):
            p.append(p[-1] + np.array([math.cos(a), math.sin(a)]) * L / 3)
            a += math.radians(rng.uniform(4, 16)) * (-1 if turn > 0 else 1)     # curl back toward the light
        w = np.interp(t, np.linspace(0, 1, len(RIBBONS[r][1])), RIBBONS[r][1])
        twigs.append((np.array(p), [min(46, w * .55), 30, 20, 9]))
        tips.append((p[-1], math.degrees(a)))
        # one finer fork from the middle of each side branch
        b = a + math.radians(rng.choice([-1, 1]) * rng.uniform(50, 75))
        q = np.array([p[1] * .4 + p[2] * .6, p[2] + np.array([math.cos(b), math.sin(b)]) * L * .28, p[2] + np.array([math.cos(b + .2), math.sin(b + .2)]) * L * .55])
        twigs.append((q, [18, 13, 7]))
        tips.append((q[-1], math.degrees(b)))
    for S in lines:
        d = S[-1] - S[-10]
        tips.append((S[-1], math.degrees(math.atan2(d[1], d[0]))))
    return twigs, tips


def mound(art, x, y, r, seed):
    """Concentric arches where roots break the ground, straight from the reference."""
    P = [(x + r * math.cos(a), y - r * .72 * math.sin(a)) for a in np.linspace(0, math.pi, 30)]
    P = np.array(P + [(x - r, y + 14), (x + r, y + 14)])
    cols = [(RED, CREAM, "dots"), (OCHRE, RUST, "slant"), (MOSS, CREAM, "dots"), (TERRA, MUSTARD, "dots"), (LEAF, IVORY, "dash"), (RED, CREAM, "dots")]

    def pat(lay, f):
        rng = np.random.default_rng(seed)
        th = r / 5.4
        for k in range(6):
            q = r - k * th
            if q <= 0: break
            arc = lambda z: np.array([(x + z * math.cos(a), y - z * .72 * math.sin(a)) for a in np.linspace(-.4, math.pi + .4, 60)])
            c, m, mo = cols[(k + seed) % 6]
            lay.fill(arc(q), c)
            lay.line(arc(q), INK, 4)
            mid = arc(q - th / 2)
            if q > th:
                if mo == "dots": dots_on(lay, mid, th * .62, th * .21, m, rng)
                else: dashes_on(lay, mid, th * .42, th * .62, th * .16, m, rng, 90 if mo == "dash" else 55)
    shape(art, P, RED, pat, volume=r * .5, light=.6, ink=5, seed=seed, rim=.3)


def draw(state="bloom"):
    twigs, tips = skeleton()
    order = np.random.default_rng(5)
    back, wood, leaves, flowers = (Art(W, H) for _ in range(4))
    for l in (back, wood, leaves, flowers):
        l.c.translate(OX, OY)
    # hazy leaf mass behind the limbs gives the crown a single readable silhouette
    if state == "bloom":
        for (x, y), a in tips:
            for k in range(11):
                g = a + order.uniform(-180, 180)
                leaf(back, x + order.normal(0, 85), y + order.normal(-15, 70), order.uniform(130, 210), -g, mix(TEAL, MOSS, .45), mix(TEAL, MOSS, .2),
                     vein=mix(MOSS, OCHRE, .25), seed=k, ink=2, dots=False, light=.2)
    for k, (p, w) in enumerate(twigs):
        tube(wood, spline(p, False), w, TWIG[k % 2], seed=k, ink=3.2, light=.6)
    for k, (p, w, lanes) in enumerate(RIBBONS):
        tube(wood, spline(p, False), w, lanes, seed=k * 3, ink=5.5, light=.8, rim=.45)
        if k == 1:
            mound(wood, 1010, 2165, 150, 2); mound(wood, 1640, 2165, 140, 4)
    mound(wood, 1255, 2175, 118, 1); mound(wood, 760, 2172, 92, 3); mound(wood, 1470, 2178, 84, 0); mound(wood, 1900, 2172, 84, 5)

    if state != "bare":
        for i, ((x, y), a) in enumerate(tips):
            n = 10 if state == "bloom" else (3 if i % 2 else 0)
            for k in range(n):
                g = a + (k - (n - 1) / 2) * (300 / max(1, n)) + order.uniform(-14, 14)
                if state == "fading":
                    g = 90 + order.uniform(-50, 50)
                c1, c2 = WHOLE[state][order.integers(len(WHOLE[state]))]
                leaf(leaves, x, y, order.uniform(100, 172) * (.8 if state == "fading" else 1), -g, c1, c2, seed=i * 9 + k, ink=3,
                     bend=order.uniform(-.14, .16), vein=IVORY if state == "bloom" else mix(OCHRE, IVORY, .4))
    if state == "bloom":
        for i, ((x, y), a) in enumerate(tips):
            n = [4, 0, 2, 5, 0, 3, 1][i % 7]
            for k in range(n):
                u = (k - (n - 1) / 2)
                fx, fy = x + u * 37 + order.normal(0, 5), y + 52 + abs(u) * -8 + order.uniform(0, 62)
                flowers.brush(spline([(x, y), ((x + fx) / 2 + u * 5, (y + fy) / 2 - 8), (fx, fy)], False), [7, 5], INK)
                flowers.brush(spline([(x, y), ((x + fx) / 2 + u * 5, (y + fy) / 2 - 8), (fx, fy)], False), [3.5, 2.5], LEAF)
                blossom(flowers, fx, fy, order.uniform(64, 88), 90 - u * 9, glow=.55, seed=i + k)
    return {"back": back, "wood": wood, "leaves": leaves, "flowers": flowers}


def flat(state):
    L = draw(state)
    out = Art(W, H)
    for k in ("back", "wood", "leaves", "flowers"):
        out.over(L[k])
    return out, L


if __name__ == "__main__":
    out, _ = flat(sys.argv[1] if len(sys.argv) > 1 else "bloom")
    bg = Art(W, H); bg.c.drawPaint(paint(mix(TEAL, INK, .35))); bg.over(out)
    bg.save(sys.argv[2], scale=.5)
