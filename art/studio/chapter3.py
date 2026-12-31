"""
Chapter 3, "The Bamboo Realm": ground, bamboo, decks, and the Pale Moth.
    python3 art/studio/chapter3.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import foes as X
OUT = f"{ROOT}/game/assets/environment/chapter3"

C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 26600, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 900), (700, 896), (1400, 904), (1740, 900, 1), (1756, 470, 1), (2100, 460), (2620, 466, 1)],                         # the grove's edge, a wall to be flung over
          [(4480, 480, 1), (4900, 474), (5500, 480), (6000, 470, 1)],                                                                     # beyond the swings
          [(7600, 520, 1), (8000, 515), (8500, 520, 1), (8520, -560, 1), (9000, -566), (9700, -560), (10500, -540), (11600, -380), (12500, -130, 1)],     # the tower, and the ride begins
          [(12920, -100, 1), (14000, 60), (14900, 210, 1)], [(15340, 200, 1), (16500, 330), (17300, 460, 1)], [(17720, 440, 1), (18800, 520), (19600, 520, 1)],
          [(21000, 640, 1), (21600, 650), (22300, 640), (24600, 640), (26900, 628)]]                                                      # after the great leap: the clearing
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2300, 1510, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(38, 26, 14), (84, 62, 30), (138, 108, 50), (212, 178, 96)]
C.AIR = "bamboo"; C.HONOURED = ((300, 850), (9300, 10050), (22200, 24150))
C.life_at = lambda x: float(np.interp(x, [0, 6000, 9000, 20500, 22000, 26000], [.95, .8, .6, .5, .6, .9]))
CANE = [(20, 34, 18), (54, 86, 34), (112, 146, 58), (190, 208, 106)]; OLD = [(38, 32, 20), (96, 82, 42), (168, 146, 76), (228, 208, 132)]; ASHC = [(18, 20, 24), (52, 56, 62), (104, 106, 110), (168, 166, 162)]


def cane(a, x, y0, y1, w, pal=CANE, seed=0, lean=0.0, marks=0.0):
    """One stalk: rounded light, rings at the joints, now and then a painted band."""
    r = np.random.default_rng(seed); n = max(2, int((y0 - y1) / (w * r.uniform(4.2, 5.4)))); X_ = lambda y: x + lean * (y0 - y) + math.sin((y0 - y) * .0016 + seed) * w * .5
    for i in range(n):
        ya, yb = y0 + (y1 - y0) * i / n, y0 + (y1 - y0) * (i + 1) / n
        for k in range(9):
            u = (k + .5) / 9; t = .16 + .80 * math.sin(math.pi * min(1, u * .84 + .06)) ** 1.5 * (.62 + .38 * u); a.brush(np.array([[X_(ya) + (u - .5) * w, ya], [X_(yb) + (u - .5) * w * .97, yb]]), [w / 7.4, w / 7.6], ramp(np.array(np.clip(t + r.normal(0, .03), 0, 1)), *pal))
        for _ in range(3): q = r.uniform(-.4, .4) * w; yy = r.uniform(yb, ya); a.brush(np.array([[X_(yy) + q, yy], [X_(yy - 30) + q, yy - r.uniform(14, 60)]]), [1.4, .6], ramp(np.array(r.uniform(.1, .9)), *pal), .4)
        a.brush(np.array([[X_(yb) - w * .56, yb], [X_(yb), yb + w * .10], [X_(yb) + w * .56, yb]]), [w * .10, w * .15, w * .10], ramp(np.array(.10), *pal)); a.brush(np.array([[X_(yb) - w * .50, yb - w * .11], [X_(yb) + w * .52, yb - w * .11]]), [w * .06, w * .09], ramp(np.array(.96), *pal), .85)
        if r.random() < marks:
            ym = (ya + yb) / 2
            for j, c in ((-1, kit.RUST), (0, kit.CREAM), (1, kit.RUST)): S = np.array([[X_(ym) + (u - .5) * w * .94, ym + j * w * .30 + 3 * math.sin(u * 3.14)] for u in np.linspace(0, 1, 7)]); a.line(S, c, w * .16) if j else kit.dots_on(a, S, w * .24, w * .085, c, r)


def leaves(a, x, y, s, n, seed=0, pal=LEAF_GREEN, spread=1.0):
    """Bamboo leaves: long thin blades in hanging fans."""
    r = np.random.default_rng(seed)
    for _ in range(n):
        bx, by = x + r.normal(0, 60 * spread) * s, y + r.normal(0, 26) * s; side = r.choice([-1, 1])
        for k in range(r.integers(3, 7)):
            L = r.uniform(60, 120) * s; t = .35 + k * .30 + r.normal(0, .12); e = np.array([bx + side * L * math.cos(t), by + L * math.sin(t)]); m = (np.array([bx, by]) + e) / 2 + (side * 5 * s, -9 * s); S = spline([(bx, by), m, e], False, 8); c = ramp(np.array(np.clip(r.uniform(.2, .95) - .1 * k, 0, 1)), *pal)
            a.fill(kit.stroke_poly(S, np.interp(np.linspace(0, 1, len(S)), [0, .3, .75, 1], [1.5, 8.5, 6, .4]) * s), c); a.line(S, tuple(np.array(c) * .72), 1.0 * s, .7)


def clump(k):
    W, H = 760, 1900; a = Art(W, H); r = np.random.default_rng(60 + k); xs = np.sort(r.uniform(90, W - 90, 9 + k))
    for i in r.permutation(len(xs)): cane(a, xs[i], H - 10 + r.uniform(-20, 0), r.uniform(-60, 60), r.uniform(30, 56), CANE if r.random() < .72 else OLD, k * 50 + i, r.normal(0, .026), .10)
    for i in range(20): leaves(a, r.uniform(60, W - 60), r.uniform(40, 1150) ** 1.0, r.uniform(.8, 1.35), 4, k * 90 + i)
    for i in range(7): leaves(a, r.uniform(60, W - 60), r.uniform(1250, 1750), .6, 2, k * 70 + i, LEAF_GOLD)
    return a, dict(foot=H - 24)


def crown(k):
    a = Art(1500, 620); r = np.random.default_rng(80 + k)
    for i in range(24): x = 70 + i * 58; S = spline([(x, -20), (x + r.uniform(-60, 60), 160), (x + r.uniform(-150, 150), r.uniform(250, 420))], False); a.brush(S, [9, 6, 2], ramp(np.array(.35), *CANE))
    for i in range(44): leaves(a, r.uniform(60, 1440), r.uniform(10, 420) * (1 - .3 * r.random()), r.uniform(.85, 1.4), 5, k * 33 + i, LEAF_GREEN if r.random() < .8 else LEAF_GOLD, 1.3)
    return a, {}


def pole():
    """The stalk she bends. Drawn upright; the game bends it along a line."""
    a = Art(64, 1000); cane(a, 32, 1000, 0, 40, CANE, 5, 0, .55); return a, {}


def tip(): a = Art(420, 300); leaves(a, 210, 110, 1.25, 12, 6, LEAF_GREEN, 1.2); leaves(a, 210, 100, .9, 6, 7, LEAF_GOLD, .9); return a, {}


def deck(n):
    """Canes lashed together to stand on."""
    w = (300, 420)[n]; a = Art(w + 60, 150); r = np.random.default_rng(n)
    for i, y in enumerate((74, 58, 44)):
        for u in range(9): v = (u + .5) / 9; a.brush(np.array([[18 + r.uniform(-6, 6), y + (v - .5) * 22], [w + 42 + r.uniform(-6, 6), y + (v - .5) * 22 + r.normal(0, 1)]]), [3.4, 3.4], ramp(np.array(np.clip(.95 * math.sin(math.pi * (1 - v) * .8 + .2) ** 1.4 - .10 * (2 - i), .05, 1)), *(OLD if i == 1 else CANE)))
        for x in np.arange(40 + 30 * i, w + 30, 92): a.brush(np.array([[x, y - 12], [x + 1, y + 12]]), [4, 4], ramp(np.array(.14), *CANE)); a.brush(np.array([[x + 4, y - 11], [x + 5, y + 11]]), [2, 2], ramp(np.array(.95), *CANE), .8)
    for x in (60, w / 2 + 30, w): [a.brush(np.array([[x + q * 5 - 10, 34], [x + q * 5 - 6 + (q % 2) * 5, 88]]), [4, 4], ((112, 66, 34), (176, 116, 62))[q % 2]) for q in range(5)]; a.brush(spline([(x, 88), (x + 8, 112), (x - 4, 138)], False), [4, 3, 1], (150, 96, 50))
    kit.dots_on(a, np.array([[80, 74], [w - 20, 74]]), 19, 3.2, kit.CREAM, r); return a, dict(top=33)


def fallen():
    """A bundle of storm-felled bamboo lying across the way: to be leapt."""
    a = Art(330, 170); r = np.random.default_rng(4)
    for i, (x, y, w) in enumerate(((60, 128, 40), (112, 130, 44), (168, 128, 42), (222, 130, 44), (272, 128, 38), (88, 92, 42), (142, 90, 44), (198, 92, 42), (246, 94, 36), (116, 56, 40), (172, 54, 42), (222, 58, 34))):
        for q, t in ((1, .2), (.9, .62), (.62, .85), (.5, .30), (.36, .12)): a.dot(x, y, w * .5 * q, ramp(np.array(t), *(OLD if i % 3 else CANE)))
        a.line(np.array([(x + w * .5 * math.cos(t), y + w * .5 * math.sin(t)) for t in np.linspace(0, 6.283, 20)]), (22, 20, 12), 2.6, closed=True)
    leaves(a, 90, 40, .6, 3, 3, LEAF_GREEN); leaves(a, 240, 44, .6, 3, 5, LEAF_GOLD); return a, dict(foot=150)


def stalk(k):
    """A dead cane that spits splinters. 0 still, 1 swelling, 2 spitting."""
    a = Art(200, 330); s = (0, 1, -1)[k]; cane(a, 100, 320, 84, 46 + 6 * (k == 1), ASHC, 8, .03); cane(a, 64, 320, 190, 30, ASHC, 9, -.10); cane(a, 138, 322, 210, 26, ASHC, 10, .12)
    a.fill(spline([(74, 92), (128, 84 - 6 * s), (134, 58), (106, 40 + 8 * s), (78, 58)]), (34, 36, 42)); a.fill(spline([(112, 56), (150 + 10 * s, 50 + 4 * s), (150 + 10 * s, 78 - 4 * s), (112, 80)]), (22, 24, 28)); a.dot(148 + 9 * s, 64, 7 + 6 * (k > 0), (206, 236, 240) if k else (90, 100, 110)); X.eye(a, 98, 62, 5.4)
    for q in (-1, 1): S = spline([(100, 46), (100 + q * 26, 22), (100 + q * 58, 24 + 8 * k)], False, 8); a.fill(kit.stroke_poly(S, np.interp(np.linspace(0, 1, len(S)), [0, .4, 1], [2, 9, .5])), (62, 64, 70))
    X.worn(a, [(88, 300), (92, 200), (98, 110)], 3); return a


def pale(k, colour):
    """The Pale Moth: grey, with every pattern it has eaten showing faintly in its wings; and as it was meant to be."""
    W, H = 1040, 760; a = Art(W, H); flap = (-.62, -.2, .35, .8)[k]; cx, cy = W / 2, 400
    P1, P2 = ((150, 142, 134), (96, 92, 92)) if not colour else ((214, 104, 44), (40, 118, 118)); r = np.random.default_rng(3)
    for q in (-1, 1):
        for up in (0, 1):
            pts = [(0, 0), (120, -150), (300, -230), (450, -220), (470, -120), (400, 10), (250, 60), (90, 40)] if up else [(10, 10), (150, 40), (310, 90), (360, 200), (300, 300), (190, 320), (90, 210), (30, 90)]
            f = lambda x, y: (cx + q * (20 + x * (1 - .10 * abs(flap))), cy - 40 + y * (1 - .15 * flap) + (flap * x * .42 if up else flap * x * .26)); S = spline([f(*p) for p in pts])
            def pat(l, F, up=up, f=f):
                c1, c2, c3 = ((206, 200, 190), (60, 58, 62), (176, 160, 146)) if not colour else (kit.CREAM, kit.INK, kit.MUSTARD); al = .55 if not colour else 1
                ex, ey, er = (320, -120, 58) if up else (220, 190, 48)
                for R, c in ((er, c1), (er * .80, c2), (er * .58, c3), (er * .34, c2), (er * .16, c1)): l.dot(*f(ex, ey), R, c, al)
                for j in range(20): l.dot(f(ex, ey)[0] + (er + 13) * math.cos(j * .314), f(ex, ey)[1] + (er + 13) * math.sin(j * .314), 4.4, c1, al)
                for m in range(4 if up else 3):
                    B = spline([f(30 + m * 26, (-20 - m * 30) if up else (30 + m * 34)), f(170 + m * 14, (-110 - m * 22) if up else (110 + m * 30)), f(440, (-200 + m * 60) if up else (190 + m * 40))], False); l.line(B, c2, 3, al * .8); kit.dots_on(l, B + (0, 9), 17, 3.2, c1 if m % 2 else c3, r, al)
                E = S[int(len(S) * .28):int(len(S) * .72)]; C_ = np.array(f(200, -60 if up else 140)); kit.dots_on(l, C_ + (E - C_) * .93, 19, 6, c1, r, al); l.line(C_ + (E - C_) * .86, c3, 5, al)
            kit.shape(a, S, P1 if up else P2, pat, volume=46, light=.55, ink=6, seed=up + 1, rim=.4)
    kit.shape(a, spline([(cx - 34, cy - 60), (cx, cy - 86), (cx + 34, cy - 60), (cx + 40, cy + 40), (cx + 24, cy + 170), (cx, cy + 226), (cx - 24, cy + 170), (cx - 40, cy + 40)]), (120, 114, 112) if not colour else (166, 60, 36), lambda l, F: [l.line(np.array([[cx - 60, cy + y], [cx, cy + y + 10], [cx + 60, cy + y]]), (76, 72, 74) if not colour else kit.CREAM, 6, .9) for y in range(-20, 210, 34)], volume=34, light=.55, ink=6, seed=5)
    kit.shape(a, np.array([(cx + 34 * math.cos(t), cy - 98 + 30 * math.sin(t)) for t in np.linspace(0, 6.283, 24)[:-1]]), (134, 128, 124) if not colour else kit.OCHRE, volume=18, light=.5, ink=5, seed=6)
    for q in (-1, 1):
        B = spline([(cx + q * 12, cy - 122), (cx + q * 60, cy - 196), (cx + q * 130, cy - 214)], False); a.brush(B, [6, 5, 2], kit.INK); [a.brush(np.array([p, p + (q * 10, 18)]), [2.4, 1], kit.INK) for p in B[4::3]]
        (X.eye(a, cx + q * 15, cy - 98, 7) if not colour else (a.dot(cx + q * 15, cy - 98, 8, kit.CREAM), a.dot(cx + q * 15, cy - 98, 5, kit.INK)))
    return a


def painted_cane(): a = Art(120, 1500); cane(a, 60, 1500, 0, 74, CANE, 15, 0, .95); return a, {}


def rope():
    a = Art(128, 30)
    for k in range(-2, 12): S = spline([(k * 16 - 14, 26), (k * 16, 15), (k * 16 + 14, 4)], False, 6); a.brush(S, [6, 10, 6], (52, 40, 20)); a.brush(S + (0, -1), [4, 7, 4], ((150, 122, 66), (118, 128, 60))[k % 2]); a.brush(S + (1, -3), [1, 2.4, 1], (214, 190, 120), .8)
    return a, {}


def firefly(): a = Art(32, 32); kit.halo_glow(a, 16, 16, 15, (220, 255, 140), .9); a.dot(16, 16, 3, (250, 255, 220)); return a, {}


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, **{f"clump_{k}": (clump, k) for k in range(3)}, "crown_0": (crown, 0), "crown_1": (crown, 1), "pole": (pole,), "tip": (tip,), "rope": (rope,), "deck_0": (deck, 0), "deck_1": (deck, 1), "fallen": (fallen,), "firefly": (firefly,), "painted_cane": (painted_cane,),
        "stalk": (lambda: (X.frames(3, 200, 330, stalk), dict(foot=318)),), "pale_moth": (lambda: (X.frames(4, 1040, 760, lambda k: pale(k, False)), {}),), "bright_moth": (lambda: (X.frames(4, 1040, 760, lambda k: pale(k, True)), {}),)}


def run(name):
    fn, *k = JOBS[name]; art, info = fn(*k); res = {name: {**info, "size": [art.w, art.h]}}
    if name.endswith("moth"): im = art.image(); s = Art(art.w // 2, art.h // 2); s.c.drawImageRect(im, skia.Rect.MakeWH(art.w, art.h), skia.Rect.MakeWH(s.w, s.h), skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)); s.save(f"{OUT}/{name}.webp", quality=90); return res
    art.save(f"{OUT}/{name}.webp", quality=88)
    if name.startswith(("clump", "crown")):                                          # lens-blurred copies for distance and for the front
        for kind, q, b, m in (("far", 3, 1.4, 8), ("mid", 2, 1.0, 8), ("soft", 3, 3.4, 16)):
            px = art.px.astype(np.float32); pad = np.pad(px, ((m * q, m * q), (m * q, m * q), (0, 0))); pad = np.dstack([ndi.gaussian_filter(pad[..., c], b * q) for c in range(4)])[::q, ::q]; s = Art(pad.shape[1], pad.shape[0]); s.px[:] = np.clip(pad, 0, 255).astype(np.uint8); s.save(f"{OUT}/{name}_{kind}.webp", quality=84); res[f"{name}_{kind}"] = dict(of=name, k=q, margin=m * q)
    return res


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
