"""
Chapter 1 forest, as independent parallax layers (back to front):

  sky      dawn light breaking through haze          far      misty trunks and crowns, two depths
  mid      patterned trees, hazed so they recede     ground   the walkable path (own collision profile)
  plants   reusable props standing on the path       front    dark leaves that frame the lens

Value plan: the background is light and cool, the path dark and rich, the characters warm with a
pale keyline, so the playable plane always reads first.
1 px here = 1 world px in the game. Every layer is W wide.
"""
import sys, json
from kit import *
from kit import _jit

W, H = 4096, 1800
HAZE = (0x8F, 0xB0, 0x8C)
DAWN = (0xF6, 0xD9, 0x92)


def tinted(art, c, a):
    """Atmospheric perspective: push a layer toward the haze colour without touching its alpha."""
    al = art.px[..., 3:4] / 255.0
    art.px[..., :3] = (art.px[..., :3] * (1 - a) + np.array(c) * al * a).astype(np.uint8)
    return art


def blurred(art, s):
    out = Art(art.w, art.h)
    for k in range(4):
        out.px[..., k] = ndi.gaussian_filter(art.px[..., k].astype(np.float32), s)
    return out


def sky():
    a = Art(W, H)
    sh = skia.GradientShader.MakeLinear([(0, 0), (0, H)], [col(mix(TEAL, INK, .25)), col(mix(TEAL, FOREST, .5)), col(mix(HAZE, DAWN, .45)), col(mix(HAZE, FOREST, .3))], [0, .32, .74, 1])
    a.c.drawPaint(skia.Paint(Shader=sh))
    halo_glow(a, 2350, 1050, 1500, DAWN, .85)
    halo_glow(a, 700, 1150, 900, mix(DAWN, HAZE, .5), .5)
    rng = np.random.default_rng(3)
    # soft gaps of light between leaves
    for _ in range(170):
        x, y = rng.uniform(0, W), rng.uniform(40, 1000)
        r = rng.uniform(10, 46)
        near = math.exp(-((x - 2350) / 1100)**2)
        a.dot(x, y, r, mix(HAZE, DAWN, near), .05 + .22 * near, blur=r * .25)
    f = a.px[..., :3].astype(np.float32)
    f *= (1 + .035 * np.tile(_t(0), (2, 4))[:H, :W, None] + .012 * np.tile(_t(1), (2, 4))[:H, :W, None])
    a.px[..., :3] = np.clip(f, 0, 255)
    return a


def _t(k):
    import kit
    return (kit._soft, kit._dry)[k]


def crown(a, x, y, r, c, rng, vein=None):
    t = np.linspace(0, 2 * math.pi, 15)[:-1]
    B = spline([(x + r * .86 * math.cos(q) * _jit(rng, .3), y + r * .56 * math.sin(q) * _jit(rng, .3)) for q in t])
    a.fill(B, mix(c, INK, .42) if vein else c)
    for _ in range(int(r / (2.1 if vein else 5))):
        t, q = rng.uniform(0, 2 * math.pi), r * math.sqrt(rng.random())
        L = rng.uniform(.30, .5) * r
        ang = math.degrees(t) + rng.normal(0, 30)
        px, py = x + q * math.cos(t), y + q * .62 * math.sin(t)
        cc = mix(c, DAWN, rng.uniform(0, .16) * (1 if math.cos(t) > 0 else .3))
        if vein is None:
            m = np.array([[0, 0], [L * .5, L * .08], [L, 0]]); g = math.radians(ang)
            R = np.array([[math.cos(g), math.sin(g)], [-math.sin(g), math.cos(g)]])
            a.fill(stroke_poly(spline(m @ R + (px, py), False, 6), [1, L * .34, 1]), cc)
        else:
            leaf(a, px, py, L, ang, cc, mix(cc, INK, .16), vein=vein, seed=int(rng.integers(99)), ink=2.4, dots=False, light=.25)


def far():
    a = Art(W, H)
    rng = np.random.default_rng(21)
    for depth, (n, c, base) in enumerate([(17, mix(HAZE, FOREST, .28), 1500), (13, mix(HAZE, FOREST, .62), 1560)]):
        hill = np.array([(x, base - 110 + 46 * math.sin(x / 390 + depth * 2) + 22 * math.sin(x / 140 + depth)) for x in range(-20, W + 40, 20)])
        a.fill(np.r_[hill, [[W + 40, H], [-20, H]]], c)
        for i in range(n):
            x = (i + .5 + rng.uniform(-.3, .3)) * W / n
            w = rng.uniform(26, 48) * (1 + depth * .5)
            top = rng.uniform(420, 720) - depth * 40
            lean = rng.uniform(-90, 90)
            S = spline([(x, base), (x - lean * .35, base - 260), (x + lean * .6, base - 620), (x + lean, top)], False)
            a.brush(S, [w * 1.7, w, w * .8, w * .55], c)
            for s in (-1, 1):
                a.brush(spline([S[-10], S[-10] + (s * 90, -90), S[-10] + (s * 210, -120)], False), [w * .5, w * .3, 4], c)
            for k in range(3 + depth):
                crown(a, x + lean + rng.normal(0, 130), top + rng.normal(-20, 60), rng.uniform(120, 200), mix(c, FOREST, .10), rng)
        # mist pooling between the two depths
        g = fog(W, H, 1050, 1600, mix(HAZE, DAWN, .55), 0, .62)
        a.over(g)
    return blurred(a, 1.6)


LANES = [[(1, MOSS, "dots", IVORY), (1, RED, "dots", CREAM), (1, OCHRE, "blocks", RUST), (.8, LEAF, "leafs", CREAM)],
         [(1, BARK, "dots", MUSTARD), (1, TERRA, "leafs", MUSTARD), (.9, MOSS, "eyes", IVORY), (1, OCHRE, "slant", RUST)]]


def mid():
    a = Art(W, H)
    rng = np.random.default_rng(8)
    for i, (x, w, bow, top) in enumerate([(150, 150, 120, 430), (880, 100, -130, 540), (1480, 125, 110, 400), (2960, 105, -110, 500), (3440, 165, 140, 370), (3960, 120, -120, 480)]):
        s = 1 if bow > 0 else -1
        for k in range(5):
            crown(a, x + bow * 1.4 + (k - 2) * 135 + rng.normal(0, 40), top + abs(k - 2) * 55 + rng.normal(-70, 40), rng.uniform(200, 250), mix(FOREST, LEAF, rng.uniform(.0, .3)), rng, mix(LEAF, OCHRE, .4))
        root = lambda q: [(x + q * w * 2.1, 1650), (x + q * w * 1.0, 1575), (x + q * w * .30, 1430)]
        for q in (-1, 1):
            tube(a, spline(root(q), False), [w * .12, w * .5, w * .55], LANES[(i + 1) % 2], seed=i + 5, ink=4, rim=.15)
        # a second ribbon leaves the trunk low and becomes the opposite limb
        tube(a, spline([(x - s * w * .25, 1600), (x - bow * .15, 1330), (x + bow * .35, 1060), (x + bow * .2 - s * 120, 830), (x - s * 330, top + 190), (x - s * 440, top + 170)], False), [w * .7, w * .62, w * .55, w * .45, w * .28, w * .1], LANES[(i + 1) % 2], seed=i, ink=4.5, rim=.2)
        tube(a, spline([(x + s * w * .15, 1640), (x - bow * .1, 1350), (x + bow * .5, 1060), (x + bow * .7, 800), (x + bow * 1.6, top + 180), (x + bow * 2.6, top + 60)], False), [w * 1.15, w * .92, w * .85, w * .7, w * .42, w * .12], LANES[i % 2], seed=i, ink=5, rim=.25)
        for k in range(4):
            crown(a, x + bow * 1.4 + (k - 1.5) * 200 + rng.normal(0, 30), top + abs(k - 1.5) * 60 + rng.normal(-60, 40), rng.uniform(130, 185), mix(LEAF, OCHRE, rng.uniform(.0, .5)), rng, mix(OCHRE, IVORY, .3))
    for x in np.arange(60, W, 150):
        frond(a, x + rng.normal(0, 40), 1610, rng.uniform(170, 330), rng.uniform(-20, 20), [(MOSS, LEAF), (FOREST, MOSS)][int(rng.integers(2))], int(x))
    tinted(a, mix(HAZE, TEAL, .35), .40)
    a.over(fog(W, H, 1250, 1720, mix(HAZE, DAWN, .4), 0, .5), blend=skia.BlendMode.kSrcATop)
    return blurred(a, .7)


# ------------------------------------------------------------------ props

def frond(a, x, y, h, lean, cols, seed, pairs=3, vein=IVORY, ink=3):
    """Undergrowth: arching stems with alternate two-tone leaves, as in the reference's lower corners."""
    rng = np.random.default_rng(seed)
    stems = [(lean, 1.0)] + ([(lean + rng.choice([-1, 1]) * h * rng.uniform(.28, .42), rng.uniform(.6, .8))] if h > 190 else [])
    for off, q in stems[::-1]:
        hh = h * q
        S = spline([(x, y), (x + off * .25, y - hh * .5), (x + off * 1.25, y - hh)], False)
        a.brush(S, [h * .045, h * .035, h * .018], INK); a.brush(S, [h * .026, h * .02, h * .009], mix(cols[0], RED, .45))
        side = rng.choice([-1, 1])
        for k in range(pairs * 2 - (q < 1)):
            t = .16 + .72 * k / (pairs * 2)
            p = S[int(t * (len(S) - 1))]
            L = hh * (.50 - .22 * t) * _jit(rng, .3)
            side = -side
            c = cols if rng.random() < .7 else cols[::-1]
            leaf(a, *p, L, -90 + side * (66 - 26 * t + rng.uniform(-9, 9)), *c, width=.5, seed=seed + k, ink=ink, vein=vein, bend=.14 * side)
        leaf(a, *S[-1], hh * .36, -90 + off * .35, cols[1], cols[0], width=.5, seed=seed, ink=ink, vein=vein)


def fern(a, x, y, h, seed, c=MOSS, n=6):
    rng = np.random.default_rng(seed)
    for k in range(n):
        g = math.radians(-90 + (k - (n - 1) / 2) * 27 + rng.uniform(-6, 6))
        S = spline([(x, y), (x + math.cos(g) * h * .55, y + math.sin(g) * h * .65), (x + math.cos(g) * h * 1.1, y + math.sin(g) * h * .72 + abs(math.cos(g)) * h * .12)], False)
        for i in range(4, len(S) - 1, 3):
            t = i / len(S)
            d = S[min(i + 1, len(S) - 1)] - S[i - 1]; b = math.atan2(d[1], d[0])
            for s in (-1, 1):
                L = h * .22 * math.sin(math.pi * min(1, t * .9 + .1)) + 4
                q = S[i] + np.array([math.cos(b + s * 1.15), math.sin(b + s * 1.15)]) * L
                a.brush(np.array([S[i], (S[i] + q) / 2, q]), [h * .02, h * .055, 1], INK)
                a.brush(np.array([S[i], (S[i] + q) / 2, q]), [h * .01, h * .035, 1], mix(c, MUSTARD if k % 2 else LEAF, .55 * t))
        a.brush(S, [h * .03, h * .012], INK); a.brush(S, [h * .012, h * .005], OCHRE)


def grass(a, x, y, h, seed, n=7):
    rng = np.random.default_rng(seed)
    for k in range(n):
        g = (k - (n - 1) / 2) / n
        q = [(x + g * h * .5, y + 4), (x + g * h * .9, y - h * .55 * _jit(rng, .3)), (x + g * h * 1.7, y - h * _jit(rng, .4) * (1 - abs(g) * .5))]
        c = [MOSS, LEAF, mix(LEAF, MUSTARD, .5)][int(rng.integers(3))]
        a.brush(spline(q, False), [h * .13, h * .10, 1], INK); a.brush(spline(q, False), [h * .07, h * .06, .5], c)


def stone(a, x, y, w, h, seed):
    rng = np.random.default_rng(seed)
    P = spline([(x - w / 2, y), (x - w * .46, y - h * .55), (x - w * .18, y - h * _jit(rng, .15)), (x + w * .2, y - h * .94), (x + w * .47, y - h * .5), (x + w / 2, y), (x, y + h * .1)])
    g = mix(TEAL, IVORY, .22)
    shape(a, P, g, rings([(h * .16, None, None, 0, 0), (h * .13, None, "dots", mix(IVORY, g, .25), h * .035), (h * .13, None, "line", mix(OCHRE, g, .3), h * .022)], seed), volume=h * .5, light=.8, ink=5, seed=seed, rim=.4)
    for k in np.linspace(-.40, .36, 11):
        yy = y - h * (.98 - 2.2 * k * k)
        grass(a, x + k * w, yy + 5, h * .16, int(k * 100) + 60, 4)


# ------------------------------------------------------------------ the path

def profile():
    """Surface heights: gentle walk, a rise under the Mahua, a gap with a root arch over it, then on."""
    K = [(-40, 1470), (300, 1462), (620, 1478), (900, 1440), (1180, 1392), (1500, 1372), (2300, 1372), (2560, 1398), (2800, 1452), (3100, 1470), (3420, 1420), (3700, 1404), (W + 40, 1430)]
    return spline(K, False, 40)


STRATA = [(16, MOSS, None, None), (30, RED, "dots", CREAM), (9, INK, None, None), (26, OCHRE, "slant", RUST), (9, INK, None, None), (30, MOSS, "dots", IVORY), (9, INK, None, None),
          (32, TERRA, "tri", MUSTARD), (9, INK, None, None), (27, BARK, "dots", MUSTARD), (9, INK, None, None), (32, RUST, "dots", mix(CREAM, RUST, .3)), (9, INK, None, None), (28, mix(FOREST, INK, .3), "slant", OCHRE), (9, INK, None, None), (30, mix(RUST, INK, .4), "dots", OCHRE)]


def ground():
    a = Art(W, H)
    S = profile()
    body = np.r_[S, [[W + 40, H + 60], [-40, H + 60]]]
    N = np.array([0, 1.0])

    def pat(l, f):
        rng = np.random.default_rng(4)
        sway = lambda d: np.c_[np.zeros(len(S)), d * .16 * np.sin(S[:, 0] / 210 + d / 90)]
        d = 0
        for th, c, motif, mc in STRATA:
            top, bot = S + N * d + sway(d), S + N * (d + th) + sway(d + th)
            if d < 30: top, bot = S + N * d, S + N * (d + th)
            l.fill(np.r_[top, bot[::-1]], c)
            m = (top + bot) / 2
            if motif == "dots": dots_on(l, m, th * .78, th * .24, mc, rng)
            elif motif == "slant": dashes_on(l, m, 17, th * .72, 6, mc, rng, 55)
            elif motif == "tri":
                for x, y in resample(m, 34): l.fill(np.array([[x - 14, y + 10], [x + 14, y + 10], [x, y - 11]]), mc)
            d += th
        # arches swelling up through the strata, as in the reference's hills
        import mahua
        for x, r, sd in ((420, 170, 1), (1080, 130, 3), (2900, 190, 2), (3560, 150, 0)):
            y = np.interp(x, S[:, 0], S[:, 1])
            mahua.mound(l, x, y + 330, r, sd)
        l.c.drawPaint(skia.Paint(Shader=skia.GradientShader.MakeLinear([(0, 1470), (0, H)], [col(INK, 0), col(INK, .78)])))
    shape(a, body, RUST, pat, volume=60, light=.35, ink=6, seed=3)
    # moss lip: overlapping short leaves and grass along the whole edge
    rng = np.random.default_rng(9)
    P = resample(S, 15)
    for i, (x, y) in enumerate(P):
        L = rng.uniform(20, 38)
        a.brush(np.array([[x, y - 6], [x + rng.normal(0, 4), y + L * .5], [x + rng.normal(0, 7), y + L]]), [24, 18, 2], INK)
    for i, (x, y) in enumerate(P):
        L = rng.uniform(16, 32)
        a.brush(np.array([[x, y - 5], [x + rng.normal(0, 4), y + L * .5], [x + rng.normal(0, 7), y + L]]), [18, 13, 1], [MOSS, LEAF, mix(MOSS, LEAF, .5), mix(LEAF, MUSTARD, .35)][int(rng.integers(4))])
    a.brush(S, [15, 15], mix(LEAF, MUSTARD, .30)); a.brush(S - (0, 5), [4, 4], mix(MUSTARD, GLOW, .5), .8)
    for i, (x, y) in enumerate(resample(S, 46)):
        grass(a, x + rng.normal(0, 12), y + 2, rng.uniform(16, 34), i, 5)
    return a


def plants():
    a = Art(W, H)
    S = profile()
    at = lambda x: float(np.interp(x, S[:, 0], S[:, 1])) + 8
    for x, w, h, s in ((760, 210, 120, 1), (870, 130, 74, 4), (2700, 180, 112, 2), (3300, 240, 150, 3)):
        stone(a, x, at(x), w, h, s)
    A, B, C = (LEAF, MUSTARD), (MOSS, LEAF), (OCHRE, MUSTARD)
    for x, h, l, c in ((90, 250, 10, B), (190, 330, -14, A), (300, 210, 22, C), (980, 230, -12, A), (1060, 170, 16, B), (2480, 190, 14, A), (2590, 270, -10, B), (2830, 220, 20, C), (3150, 290, -16, A), (3480, 200, 12, B), (3620, 330, 16, A), (3760, 230, -20, C), (3960, 310, 8, B)):
        frond(a, x, at(x), h, l, c, int(x))
    for x, h in ((250, 130), (640, 150), (1140, 110), (2380, 120), (2780, 150), (3080, 130), (3420, 140), (3860, 150)):
        fern(a, x, at(x), h, int(x))
    return a


def front():
    """Near-black leaves against the lens; soft, low-contrast, only at the edges of the frame."""
    a = Art(W, H)
    rng = np.random.default_rng(31)
    c = [mix(TEAL, INK, .55), mix(FOREST, INK, .6), mix(TEAL, INK, .4)]
    for x in (-30, 140, 1010, 1180, 2420, 3230, 3390, 4060):
        for k in range(6):
            leaf(a, x + rng.normal(0, 46), H + 60, rng.uniform(200, 360), -90 + (k - 2.5) * 25 + rng.uniform(-8, 8), c[int(rng.integers(3))], c[int(rng.integers(3))], vein=mix(OCHRE, INK, .55), seed=k, ink=5, light=.2)
    return blurred(a, 2.4)


LAYERS = {"sky": sky, "far": far, "mid": mid, "ground": ground, "plants": plants, "front": front}

def render(name):
    """Render one layer to art/_work (each runs in its own process)."""
    LAYERS[name]().save(f"{WORK}/{name}.png")


WORK = __import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "_work")

if __name__ == "__main__":
    from multiprocessing import Pool
    __import__("os").makedirs(WORK, exist_ok=True)
    with Pool(4) as p:
        p.map(render, LAYERS, chunksize=1)
