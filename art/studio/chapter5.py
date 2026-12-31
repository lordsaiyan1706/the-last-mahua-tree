"""
Chapter 5, "The Lost Patterns": ground, and an old settlement of sandstone and mud, as it is now and as it was.
Its marks are this game's own dots, strokes and steps; it is no real place, and nothing in it is a shrine.
    python3 art/studio/chapter5.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
import wild, village as V
OUT = f"{ROOT}/game/assets/environment/chapter5"
C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 30720, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 700), (900, 706), (1700, 694), (2300, 690, 1)],
          [(3650, 690, 1), (4300, 698), (5050, 690, 1), (5062, 1180, 1), (5500, 1190), (5998, 1180, 1), (6010, 420, 1), (6500, 424), (7288, 420, 1), (7300, -240, 1), (7800, -236), (8320, -240, 1)],
          [(11080, 240, 1), (12000, 250), (13500, 238), (15200, 250), (16300, 236), (17400, 252), (18500, 240), (19700, 250), (22120, 246), (23820, 240, 1)],          # from 15350 to 20470: where the Watcher comes back (0.33)
          [(25160, 240, 1), (25920, 246), (26280, 240, 1)], [(26760, 300, 1), (27720, 320), (29120, 316), (31120, 320)]]
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2000, 1570, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(38, 22, 16), (88, 54, 38), (142, 94, 62), (212, 158, 104)]
C.AIR = "ruin"; C.HONOURED = ((300, 850), (12000, 13000), (16300, 17300))
C.life_at = lambda x: .8
SAND = (178, 134, 92); SAND_D = (74, 46, 34); RG = np.random.default_rng


def block(a, x, y, w, h, seed, c=SAND, worn=.5, tilt=0.0):
    """One dressed stone: corners gone, a soft face, a little lichen."""
    r = RG(seed); k = 5 + 9 * worn; P = [(x + r.uniform(0, k), y + r.uniform(0, k)), (x + w / 2, y + r.uniform(-2, 3)), (x + w - r.uniform(0, k), y + r.uniform(0, k)), (x + w + r.uniform(-3, 2), y + h / 2), (x + w - r.uniform(0, k), y + h - r.uniform(0, k)), (x + w / 2, y + h + r.uniform(-3, 2)), (x + r.uniform(0, k), y + h - r.uniform(0, k)), (x + r.uniform(-2, 3), y + h / 2)]
    P = np.array(P, float); m = P.mean(0); cs, sn = math.cos(tilt), math.sin(tilt); P = (P - m) @ np.array([[cs, sn], [-sn, cs]]) + m; Q = spline([tuple(p) for p in P]); c = np.clip(np.array(c, float) * r.uniform(.84, 1.10), 0, 255)
    kit.shape(a, Q, tuple(int(v) for v in c), lambda l, f: [l.brush(np.array([[px - 10, py], [px + 10, py + r.normal(0, 3)]]), [2, 6, 1], np.clip(c * r.uniform(.78, 1.16), 0, 255), .45) for px, py in zip(r.uniform(x, x + w, int(w * h / 300)), r.uniform(y, y + h, int(w * h / 300)))], volume=min(w, h) * .26, light=.62, ink=4.2, seed=seed % 97, rim=.5)
    if worn > .3:                                                                        # moss sits on it
        for _ in range(int(9 * worn * w / 60)): px = r.uniform(x + 4, x + w - 4); q = r.uniform(.5, 1.2); a.brush(np.array([[px - 7 * q, y + 3], [px + 6 * q, y + 2 + r.normal(0, 2)], [px + 5 * q, y + r.uniform(5, 17) * worn]]), [5 * q, 8 * q, 2], ramp(np.array(r.uniform(.35, .85)), *MOSS), .92)


def course(a, x, y, w, h, n, seed, worn=.5, skip=0.0, c=SAND):
    r = RG(seed); cut = np.sort(np.r_[0, r.uniform(.12, .88, n - 1), 1]) if n > 1 else np.array([0, 1]); cut = np.linspace(0, 1, n + 1) * .7 + cut * .3
    if skip == 0 and w > 120: a.fill(np.array([[x + 4, y + 4], [x + w - 6, y + 4], [x + w - 6, y + h + 3], [x + 4, y + h + 3]]), (58, 34, 26))
    for i in range(n):
        if r.random() >= skip: block(a, x + cut[i] * w, y, (cut[i + 1] - cut[i]) * w - 3, h - 3, seed * 31 + i, c, worn)


def marks(a, x0, x1, y, k, c=(246, 222, 178), al=.86, s=1.0):
    """A band of the settlement's own marks, cut and once painted: strokes, steps, dots."""
    al = min(1.0, al * 1.05); L = lambda d: np.array([[x0, y + d * s], [x1, y + d * s]]); W_, Y, R_, B_, T_, O = G_.WHITE, G_.YELLOW, G_.RED, G_.BLUE, G_.TEAL, G_.ORANGE
    a.fill(np.array([[x0 - 4, y - 21 * s], [x1 + 4, y - 21 * s], [x1 + 4, y + 21 * s], [x0 - 4, y + 21 * s]]), (R_, B_, (52, 34, 28))[k % 3], al * .86)
    for d in (-17, 17): G_.row(a, L(d), "line", Y if k % 3 != 2 else O, 2.6 * s, 0, k, al)
    if k % 3 == 0: G_.row(a, L(0), "tooth", [W_, Y], 6.5 * s, 21 * s, k, al)
    elif k % 3 == 1: G_.row(a, L(0), "diamond", [O, W_, T_], 7 * s, 23 * s, k, al)
    else: G_.row(a, L(-7), "dot", W_, 2.6 * s, 11 * s, k, al); G_.row(a, L(1), "dash", T_, 2.6 * s, 17 * s, k, al); G_.row(a, L(9), "dot", Y, 2.6 * s, 11 * s, k, al)


def gateway(then):
    """A wall across the way. As it was: a clean passage through it. Now: it has come down and fills the passage."""
    w, h, g = 760, 900, 870; a = Art(w, h); r = RG(4)
    if then:
        for i in range(11):
            y = g - 62 * (i + 1); mid = i < 6
            if mid: course(a, 40, y, 210, 62, 3, i + 5, .12); course(a, 510, y, 210, 62, 3, i + 50, .12)
            else: course(a, 40 + 6 * (i - 6), y, 680 - 12 * (i - 6), 62, 8 if i > 6 else 5, i + 90, .12)
        marks(a, 70, 690, g - 62 * 7 + 30, 0); marks(a, 80, 680, g - 62 * 9 + 30, 1); marks(a, 60, 236, g - 62 * 4 + 30, 2); marks(a, 526, 700, g - 62 * 4 + 30, 2)
    else:
        for i in range(11):
            y = g - 62 * (i + 1); course(a, 40 + r.uniform(0, 10), y, 200 - max(0, i - 6) * 34, 62, 3, i + 5, .8) if i < 7 else None; course(a, 520, y, 200 - max(0, i - 3) * 40, 62, 3, i + 50, .8) if i < 5 else None
        for q in range(64): t = r.random(); x = 380 + r.normal(0, 1) * 190 * (1 - .55 * t); y = g - 30 - t * 400 * max(.1, 1 - ((x - 380) / 330) ** 2); block(a, x - 44, y - 26, r.uniform(54, 104), r.uniform(38, 60), 300 + q, SAND, .9, r.normal(0, .5))
        for q in range(5): wild.spray(a, [(200 + q * 90, g - 380 + 20 * q), (210 + q * 90, g - 300), (190 + q * 100, g - 200 + q * 12)], 5, 24, wild.LEAF_, q, 0, 9)
        wild.leaves(a, 380, g - 330, 210, 60, 190, 20, wild.LEAF_, 5)
    return a, dict(foot=g)


def span(then):
    """The bridge. Stone piers and long planks; now two broken ends."""
    w, h = 1420, 420; a = Art(w, h); wood = (142, 88, 50)
    if then:
        for x in (330, 700, 1070): [block(a, x - 38 - i * 5, 96 + i * 54, 76 + i * 10, 52, int(x + i), SAND, .2) for i in range(6)]
        for x in np.arange(20, 1396, 34): r = RG(int(x)); y = 60 + 14 * math.sin(math.pi * x / 1420) * -1; a.fill(spline([(x, y, 1), (x + 31, y - 1, 1), (x + 31, y + 24, 1), (x, y + 25, 1)]), np.array(wood) * r.uniform(.8, 1.25)); a.line(np.array([[x + 2, y + 2], [x + 29, y + 1]]), (232, 178, 112), 3, .85)
        a.brush(spline([(10, 92), (710, 78), (1410, 92)], False), [15, 17, 15], (74, 42, 26))
        for x in np.arange(30, 1400, 190): a.brush(np.array([(x, 64), (x + 2, -6)]), [13, 9], (104, 62, 36))
        a.line(spline([(30, 10), (220, 24), (410, 8), (600, 22), (790, 6), (980, 22), (1170, 8), (1390, 14)], False), (206, 156, 92), 6)
    else:
        for x, n in ((330, 5), (700, 3), (1070, 4)): [block(a, x - 38 - i * 5 + (6 - n) * 2, 96 + i * 54, 76 + i * 10, 52, int(x + i), SAND, .9) for i in range(6 - n, 6)]
        for x0, s in ((14, 1), (1406, -1)):
            for i in range(4 if s > 0 else 3): x = x0 + s * i * 36; a.c.save(); a.c.translate(x, 62 + i * i * 5); a.c.rotate(s * i * 9); a.fill(np.array([[0, 0], [s * 32, 0], [s * 32, 22], [0, 23]]), np.array(wood) * .62); a.c.restore()
            a.brush(spline([(x0, 92), (x0 + s * 90, 118), (x0 + s * 150, 176)], False), [13, 11, 3], (46, 36, 30))
    return a, dict(top=60)


def slab(k):
    """A lintel hanging in the roots. 0: as it was, dressed and marked. 1: as it is, cracked and grown over."""
    w, h = 400, 200; a = Art(w, h); worn = .1 if k == 0 else .9
    if k: [wild.spray(a, [(60 + q * 46, 66), (64 + q * 46, 110), (50 + q * 48, 130 + 40 * (q % 3))], 4, 20, wild.LEAF_, q, -.05, 7) for q in range(7)]
    course(a, 22, 26, 356, 52, 2 if k == 0 else 3, 7 + k, worn)
    if k == 0: marks(a, 44, 350, 53, 0)
    else: wild.leaves(a, 200, 30, 150, 12, 60, 15, wild.LEAF_, 3)
    return a, dict(top=28, half=178)


def pillar(k):
    """A tall standing post, broad enough to stand behind."""
    w, h, g = 260, 640, 618; a = Art(w, h); n = (9, 6, 8)[k]
    for i in range(n): course(a, 60 + (i % 2) * 3, g - 60 * (i + 1), 140 - (i % 2) * 6, 58, 1 if i % 3 else 2, i + 40 * k, .6)
    block(a, 36, g - 60 * n - 38, 188, 40, 77 + k, SAND, .7, (0, .06, -.04)[k]); [marks(a, 74, 188, g - 60 * q + 30, q, al=.5) for q in (2, 4, 5)]
    wild.leaves(a, 120, g - 30, 90, 26, 60, 18, wild.LEAF_, k); wild.creeper(a, resample(spline([(90, g), (76, g - 200), (110, g - 60 * n + 20)], False), 10), k, 36, 15); return a, dict(foot=g)


def cube():
    """The stone that must be moved: a heavy trough block with marks on its side."""
    a = Art(190, 190); block(a, 14, 14, 160, 160, 3, SAND, .35); marks(a, 36, 150, 70, 2, s=1.2); marks(a, 36, 150, 118, 1, s=1.2); return a, dict(foot=174)


def roots_on():
    a = Art(300, 240); r = RG(2)
    for q in range(9): x = 40 + q * 27; a.brush(spline([(x, 4), (x + r.normal(0, 22), 90), (x + r.normal(0, 40), 170), (x + r.normal(0, 60), 236)], False), [9, 13, 10, 3], (84, 50, 32)); a.brush(spline([(x + 3, 6), (x + r.normal(0, 22), 90), (x + r.normal(0, 40), 170)], False), [2, 3, 1], (206, 146, 84), .30)
    return a, dict(foot=226)


def plate():
    a = Art(260, 70); block(a, 10, 26, 240, 34, 9, SAND, .3); marks(a, 40, 220, 42, 1, s=.9); return a, dict(foot=60)


def door():
    """A slab that slides up in its frame."""
    a = Art(220, 620)
    for i in range(9): block(a, 30, 30 + i * 62, 160, 60, 60 + i, SAND, .3)
    [marks(a, 46, 178, 62 + i * 62, i, al=.65) for i in range(1, 9, 2)]; return a, dict(foot=590)


def hut(k):
    """What is left of a home: a mud wall, a doorway, posts, a roof beam on the ground."""
    w, h, g = 900, 620, 596; a = Art(w, h); r = RG(20 + k); top = [(60, g), (60, 330), (150, 250), (240, 300), (330, 180), (420, 210), (520, 320), (610, 300), (700, 420), (800, 440), (840, g)]
    if k: top = [(w - x, y) for x, y in top][::-1]
    MUD = (166, 98, 60)
    def wall(l, f):
        for _ in range(520): x, y = r.uniform(40, 860), r.uniform(160, g); l.brush(np.array([[x - 18, y], [x + 18, y + r.normal(0, 7)]]), [3, 11, 3], np.array(MUD) * r.uniform(.80, 1.18), .5)
        l.fill(np.array([[30, g], [30, g - 150], [870, g - 150], [870, g]]), (122, 58, 36), .55); marks(l, 60, 860, g - 60, 0, (246, 222, 178), .82, 1.3); marks(l, 60, 860, g - 110, 1, (246, 222, 178), .72, 1.3)
    def wall_(l, f): wall(l, f); x = 640 if not k else 230; G_.deer_(l, x - 60, g - 146, .80, G_.WHITE, G_.RED, bool(k)); G_.bird_(l, x + 86, g - 160, .95, G_.BLUE, G_.YELLOW, bool(k))
    kit.shape(a, np.array(top, float), MUD, wall_, volume=46, light=.6, ink=5, seed=3 + k, rim=.6); d = 380 if not k else 470; a.fill(np.array([[d - 58, g], [d - 54, 390], [d + 54, 390], [d + 58, g]]), (38, 22, 17)); a.brush(np.array([(d - 64, 388), (d + 64, 388)]), [16, 16], (110, 66, 38)); a.brush(np.array([(d - 60, 384), (d + 60, 384)]), [4, 4], (214, 150, 88), .8)
    for i in range(70): x = r.uniform(70, 830); y = float(np.interp(x, [q[0] for q in top[1:-1]], [q[1] for q in top[1:-1]])); a.brush(np.array([[x - 8, y + 2], [x + 8, y + 1], [x + r.normal(0, 5), y + r.uniform(8, 34)]]), [7, 9, 2], ramp(np.array(r.uniform(.3, .85)), *MOSS), .92)
    for x0, y0, x1, y1 in ((120, g, 96, 130), (640, g, 676, 90), (760, 470, 470, 160)): kit.shape(a, stroke_poly(np.array([(x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2), (x1, y1)], float), [24, 21, 16]), (118, 70, 40), volume=10, light=.7, ink=4, seed=2, rim=.8)
    wild.leaves(a, 330, 210, 170, 40, 150, 20, wild.LEAF_, k); [wild.spray(a, [(280 + q * 50, 220), (284 + q * 50, 300), (270 + q * 54, 360 + 40 * (q % 2))], 5, 22, wild.LEAF_, q, 0, 9) for q in range(6)]; return a, dict(foot=g)


def hall():
    """Where the Watcher lies until it wakes: two old piers of stone, what is left of the beam over them, and the dark between. On the stones are paintings of animals, very old.
    (The lead's picture has people and a hunt there. Those are not ours to paint: GOND_ART.md.)"""
    w, h, g = 1560, 1080, 1040; a = Art(w, h); r = RG(77); STONE = (112, 74, 50)
    dark = np.zeros((h, w), np.float32); yy, xx = np.mgrid[0:h, 0:w]; dark = step(210, 330, xx + 0.) * step(1350, 1230, xx + 0.) * step(120, 420, yy + 60 * np.sin(xx / 170.)) * .93; b = Art(w, h); b.px[..., 3] = (dark * 255).astype(np.uint8); b.px[..., :3] = (np.array([13, 15, 17])[None, None] * dark[..., None]).astype(np.uint8); a.over(b)
    for x0, x1, top, n in ((60, 330, 250, 13), (1226, 1500, 330, 12)):                      # the piers, wider at the foot
        for i in range(n):
            y = g - 62 * (i + 1); out = 26 if i < 2 else (12 if i < 5 else 0)
            if y < top - 30: break
            course(a, x0 - out, y, x1 - x0 + 2 * out, 60, 2 + (i % 2), i * 7 + x0, .55, 0.0, STONE)
        block(a, x0 - 34, y + 20 if y < top - 30 else y - 44, x1 - x0 + 68, 46, x0, STONE, .7, .02 if x0 < 500 else -.03)
    block(a, 300, 236, 330, 56, 5, STONE, .8, .07); block(a, 1120, 316, 170, 50, 9, STONE, .85, -.12); course(a, 150, g - 44, 1270, 46, 8, 3, .6, 0.0, STONE); course(a, 60, g - 4, 1440, 40, 9, 8, .6, 0.0, STONE)
    m = Art(w, h); W_, C_ = (226, 206, 172), (206, 150, 84)
    for x, y, k in ((195, 430, 0), (190, 610, 1), (196, 790, 2), (1364, 500, 3), (1360, 680, 4), (1366, 850, 0)):          # one animal to a stone
        if k == 0: G_.deer_(m, x, y + 60, .74, W_, C_, x > 700)
        elif k == 1: G_.bird_(m, x, y + 40, 1.0, W_, C_, False)
        elif k == 2: G_.tree_(m, x, y + 76, 120, W_, (C_, W_, C_), 3, .7)
        elif k == 3: G_.bird_(m, x, y + 40, 1.0, C_, W_, True)
        else: G_.fish_(m, x, y + 24, 1.0, W_, C_, True)
        G_.row(m, np.array([[x - 96, y + 84], [x + 96, y + 84]]), "dash", C_, 2.4, 11, k)
    G_.lay(a, m, .80, .46, 12)
    for i in range(420):                                                                  # moss and grass on every ledge
        x = float(r.choice([r.uniform(40, 350), r.uniform(1200, 1520), r.uniform(150, 1420)])); y = float(r.choice([g - 44, g - 2])) if 350 < x < 1200 else float(r.choice([g - 44, g - 2, 238 if x < 700 else 330])); a.brush(np.array([[x - 7, y + 2], [x + 7, y + 1], [x + r.normal(0, 6), y + r.uniform(6, 26)]]), [6, 8, 2], ramp(np.array(r.uniform(.25, .9)), *MOSS), .9)
    wild.leaves(a, 190, 226, 190, 52, 190, 20, wild.LEAF_, 3); wild.leaves(a, 1372, 306, 170, 46, 150, 20, wild.LEAF_, 5); wild.leaves(a, 480, 226, 120, 26, 60, 18, wild.LEAF_, 6)
    for q, (x, y0, y1) in enumerate(((346, 250, 560), (420, 262, 480), (560, 274, 430), (1218, 340, 640), (1150, 350, 500), (92, 260, 640), (1470, 340, 700))): wild.spray(a, [(x, y0), (x + 8, (y0 + y1) / 2), (x - 8, y1)], 5, 22, wild.LEAF_, q, 0, 9)
    return a, dict(foot=g)


def together(k):
    """The painting at the way into the hall. 0: the old wall it is on, its colours nearly gone. 1: the colours alone, as they were: the Watcher, and the people of the place standing with it.
    watcher_pose.webp is the game's own Watcher, photographed on an empty stage, so that she knows it again. The people are ours, in the manner of the village's wall (village.py: mural): solid, dressed, no stick figures. They stand with it as with a neighbour. Nothing here is a rite."""
    from PIL import Image
    w, h, g = 1080, 900, 860; top = [(40, g), (30, 330), (52, 96), (150, 62), (330, 84), (560, 48), (760, 70), (930, 52), (1034, 120), (1046, 420), (1036, g)]; f = 742
    m = Art(w, h); W_, G_R, R_, S_, L_, I_ = V.WHITE, V.GERU, V.RAMRAJ, V.SOOT, V.LEAFG, V.INDIGO; SKIN = (112, 62, 38)
    def one(x, s, c, c2, kind, face=1, arm="down", hair="knot", y=f, seed=0):
        q = lambda P: V.T(P, x, y, s, face < 0); man = hair == "cloth"; hip = -58 if man else -10
        for d in (-7, 8): m.line(q([(d, hip), (d + 1, -5), (d + 9, -2)]), SKIN, 7 * s)
        V.figure(m, q(spline([(-19, hip), (19, hip), (15, -72), (20, -104), (-8, -108), (-20, -74)])), c, c2, kind, seed, 8, w=2.2)
        hand = {"down": (22, -66), "up": (34, -118), "out": (40, -92), "carry": (12, -152)}[arm]; m.line(q([(9, -98), ((9 + hand[0]) / 2 + 5, (hand[1] - 98) / 2 + 8), hand]), SKIN, 6 * s)
        m.dot(*q([(3, -124)])[0], 15 * s, SKIN); m.dot(*q([(9, -126)])[0], 2.6 * s, W_)
        if man: m.fill(q(spline([(-14, -128), (-8, -145), (10, -146), (19, -132), (4, -134)])), W_); m.line(q([(-10, -136), (15, -138)]), G_R, 2.2 * s)
        else: m.fill(q(spline([(-13, -118), (-14, -136), (2, -142), (16, -134), (2, -131)])), S_); m.dot(*q([(-15, -122)])[0], 7 * s, S_)
        if arm == "carry": V.figure(m, q(spline([(-24, -143), (30, -143), (21, -164), (-15, -164)])), R_, S_, "dash", seed, w=2); [m.dot(*q([(z, -169)])[0], 5 * s, W_) for z in (-10, 0, 10, 20)]
        if arm == "up": m.fill(q([(24, -124), (46, -124), (40, -114), (30, -114)]), G_R); m.fill(q(spline([(30, -126), (35, -146, 1), (40, -126)])), R_)
    V.digna(m, 74, 1000, 100, 30, 5); V.digna(m, 60, 1012, f + 14, 40, 3); [m.dot(x, 142, 4, (W_, R_, G_R)[(x // 22) % 3]) for x in range(84, 1000, 22)]
    for i, x in enumerate(range(84, 1010, 58)): V.sprig_(m, x, f, 190 + 70 * (i * 7 % 4), (L_, (104, 138, 62), G_R)[i % 3], i)
    for x, s, c, c2, kind, face, arm, hair in ((118, 1.24, I_, W_, "dash", 1, "carry", "knot"), (196, 1.32, W_, G_R, "slant", 1, "out", "cloth"), (900, 1.26, G_R, W_, "dots", -1, "down", "knot"), (978, 1.30, L_, W_, "slant", -1, "carry", "knot")): one(x, s, c, c2, kind, face, arm, hair)
    p = Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "watcher_pose.webp")).convert("RGBA"); p = p.resize((610, round(610 * p.height / p.width)), Image.LANCZOS); b = Art(w, h); b.px[f - p.height + 4:f + 4, 262:262 + 610] = np.asarray(p); m.over(b)
    for x, s, c, c2, kind, face, arm, hair in ((300, .80, R_, G_R, "dots", 1, "out", "knot"), (590, 1.16, G_R, W_, "dash", -1, "up", "knot"), (662, .72, I_, W_, "dots", -1, "down", "knot"), (820, 1.28, W_, I_, "dash", -1, "out", "cloth")): one(x, s, c, c2, kind, face, arm, hair, f + 6)
    r = RG(6); n = V.noise(np.arange(w)[None] / 7 + np.zeros((h, 1)), np.arange(h)[:, None] / 7 + np.zeros((1, w)), 1); m.px[:] = (m.px * np.clip(.80 + .42 * n, .6, 1)[..., None]).astype(np.uint8)
    f_ = V.noise(np.arange(w)[None] / 150 + 5 + np.zeros((h, 1)), np.arange(h)[:, None] / 120 + 2 + np.zeros((1, w)), 1) * .6 + V.noise(np.arange(w)[None] / 38 + np.zeros((h, 1)), np.arange(h)[:, None] / 34 + np.zeros((1, w)), 2) * .4; far = np.hypot((np.arange(w)[None] - 560) / 560., (np.arange(h)[:, None] - 470) / 460.); f_ = f_ + .22 * far - .5 * step(500, 560, np.arange(h)[:, None] + 0.) * step(830, 770, np.arange(h)[:, None] + 0.); cut = float(np.quantile(f_, .925)); gone = step(cut, cut + .008, f_)          # where the plaster fell: never over the middle
    m.px[:] = (m.px * (1 - gone)[..., None]).astype(np.uint8)
    if k: return m, dict(foot=g)
    a = Art(w, h); MUD = (150, 98, 62)
    def wall(l, q): V.plaster(l, [(0, 0), (w, 0), (w, h), (0, h)], MUD, 31, .8)
    kit.shape(a, np.array(top, float), MUD, wall, volume=40, light=.55, ink=5, seed=8, rim=.6); inside = a.px[..., 3:] / 255.; old = np.array((96, 62, 42)) * (.8 + .4 * V.noise(np.arange(w)[None] / 15 + np.zeros((h, 1)), np.arange(h)[:, None] / 9 + np.zeros((1, w)), 4))[..., None]
    a.px[..., :3] = (a.px[..., :3] * (1 - gone[..., None]) + old * gone[..., None]).clip(0, 255).astype(np.uint8); ghost = m.px[..., 3:] / 255. * .40 * inside; a.px[..., :3] = (a.px[..., :3] * (1 - ghost) + (m.px[..., :3] * .62 + np.array((150, 116, 84)) * .38) * ghost).astype(np.uint8)
    for _ in range(5):
        x, y, t_ = r.uniform(120, 960), r.uniform(80, 240), r.uniform(1.2, 1.9); Q = [(x, y)]
        for q in range(int(r.integers(9, 20))): t_ = float(np.clip(t_ + r.normal(0, .28), .7, 2.4)); d = r.uniform(12, 28); x += math.cos(t_) * d; y += math.sin(t_) * d; Q.append((x, y))
        a.brush(np.array(Q), [3, 2.4, .8], (48, 28, 18), .7)
    for i in range(70): x = r.uniform(60, 1020); y = float(np.interp(x, [q[0] for q in top[2:-2]], [q[1] for q in top[2:-2]])); a.brush(np.array([[x - 8, y + 3], [x + 8, y + 2], [x + r.normal(0, 5), y + r.uniform(8, 32)]]), [7, 9, 2], ramp(np.array(r.uniform(.3, .85)), *MOSS), .92)
    wild.leaves(a, 190, 60, 150, 34, 70, 19, wild.LEAF_, 4); wild.leaves(a, 940, 66, 120, 36, 60, 19, wild.LEAF_, 7); [wild.spray(a, [(x, 70), (x + 6, 70 + d / 2), (x - 6, 70 + d)], 5, 22, wild.LEAF_, q, 0, 9) for q, (x, d) in enumerate(((84, 260), (1000, 330), (150, 120)))]
    return a, dict(foot=g)


def keep(k):
    """A wall right across the way, with no door in it. 0: as it was. 1: as it is, split and leaning. 2: after something far heavier than she is has put a foot through it."""
    w, h, g = 620, 930, 900; a = Art(w, h); r = RG(60 + k)
    if k < 2:
        for i in range(14):
            y = g - 62 * (i + 1); course(a, 96 + (i % 2) * 5 + (0 if k == 0 else r.uniform(-7, 9)), y, 420 - (i % 2) * 8, 62, 5, i + 200, .12 if k == 0 else .8)
        if k == 0: [marks(a, 116, 504, g - 62 * q + 30, j) for j, q in enumerate((4, 8, 12))]
        else:
            [marks(a, 116, 504, g - 62 * q + 30, j, al=.34) for j, q in enumerate((4, 8, 12))]
            for P in ([(330, 40), (296, 190), (352, 330), (300, 480), (344, 640), (310, 880)], [(352, 330), (430, 410), (452, 520)], [(300, 480), (206, 560), (190, 690)], [(296, 190), (210, 236), (170, 330)]): a.brush(spline(P, False), [5, 17, 12, 15, 4], (26, 15, 13)); a.brush(spline([(x + 7, y + 2) for x, y in P], False), [2, 4, 3, 2], (226, 176, 118), .55)
            for q in range(5): wild.spray(a, [(140 + q * 84, 44), (136 + q * 86, 120), (150 + q * 84, 180 + 60 * (q % 3))], 5, 22, wild.LEAF_, q, 0, 8)
            wild.leaves(a, 310, 46, 200, 26, 90, 19, wild.LEAF_, 5)
    else:
        for i in range(14):
            y = g - 62 * (i + 1); left = 118 - 7 * i + r.uniform(-14, 14) if i < 9 else 0; right = 104 - 9 * i + r.uniform(-12, 12) if i < 7 else 0
            if left > 44: course(a, 92, y, left, 62, 1, i + 200, .75)
            if right > 40: course(a, 520 - right, y, right, 62, 1, i + 260, .75)
        for q in range(26): side = -1 if q % 2 else 1; x = 306 + side * r.uniform(120, 262); block(a, x - 34, g - 26 - r.uniform(0, 26), r.uniform(44, 82), r.uniform(26, 40), 700 + q, SAND, .9, r.normal(0, .4))
        for q in range(16): x = r.uniform(170, 450); block(a, x, g - 12, r.uniform(20, 40), r.uniform(12, 18), 760 + q, SAND, .9, r.normal(0, .3))
    return a, dict(foot=g)


def seen(k):
    """Painted slabs. 0: a lamp somebody keeps then, and what comes to it now. 1: the lamp by a wall, and what is left of the wall. Then is gold, now is cool, as in the game."""
    w, h = 560, 400; a = Art(w, h); Q = __import__("heroine"); Q.Study.on(a, seed=k * 7 + 41).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 80), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], G_.C_[("clay", "brown")[k]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h); g = 334; W_, Y_, R_, B_ = G_.WHITE, G_.YELLOW, G_.RED, G_.BLACK
    left = np.array([[62, 146], [276, 146], [276, 338], [62, 338]]); m.fill(left if k == 0 else left, (206, 142, 48) if k == 0 else (44, 74, 92), .95); m.fill(left + (226, 0), (44, 74, 92), .95); G_.border(m, 58, 508, 116, 24, 0); G_.border(m, 58, 508, 340, 18, 1)
    def lamp(x, on):
        if on: [m.dot(x, 262, q, (250, 190, 90), .24) for q in (50, 36, 24)]
        m.brush(np.array([[x, g], [x, 286]]), [9, 7], (92, 52, 34)); m.fill(np.array([[x - 22, 274], [x + 22, 274], [x + 12, 290], [x - 12, 290]]), (150, 84, 48)); G_.row(m, np.array([[x - 14, 281], [x + 14, 281]]), "dot", W_, 2, 7)
        if on: m.fill(spline([(x - 9, 272), (x, 240, 1), (x + 9, 272)]), Y_)
    def girl(x, way): m.fill(np.array([[x - 11, g], [x + 11, g], [x + 5, g - 34], [x - 5, g - 34]]), R_); m.dot(x, g - 42, 8, B_); m.brush(np.array([[x, g - 28], [x + 20 * way, g - 36]]), [4, 3], B_)
    def tall(x, to, foot=None):                                                         # the Watcher as it is since 0.44 (watcher.py): one head, a long neck, four limbs, a tail; and the light of its eye
        w = -1 if to < x else 1; q = lambda *P: spline([(x + X * w, g - Y) for X, Y in P], False); O_, I_, L_ = (196, 88, 32), (52, 68, 132), (64, 108, 52)
        m.fill(np.array([[to - 4, 214], [to + 4, 214], [to + 30, g], [to - 30, g]]), (236, 240, 214), .26); m.brush(q((-40, 44), (-56, 62), (-40, 82), (-14, 78), (-6, 92), (-22, 102)), [9, 8, 6, 3], I_)
        for X, c in ((24, L_), (14, I_)): m.brush(q((X, 46), (X + 5, 24), (X + 2, 3)), [8, 7, 5], c); m.brush(q((X + 2, 3), (X + 13, 1)), [5, 2], O_)
        for X, c in ((-20, L_), (-34, I_)): m.brush(q((X, 36), (X - 12, 10), (X + 24, 5)), [13, 8, 5], c); m.brush(q((X + 24, 5), (X + 36, 2)), [5, 2], O_)
        if foot: m.brush(spline([(x + 16 * w, g - 60), ((x + foot) / 2, g - 118), (foot, g - 8)], False), [9, 8, 6], I_); m.brush(np.array([(foot, g - 8), (foot + 10, g)]), [6, 2], O_)
        N = [(-44, 48), (-10, 38), (22, 52), (28, 82), ((to - x) * w - 14, 118), ((to - x) * w - 3, 124)]
        for d, wd, c in ((0, [24, 36, 34, 24, 15, 13], B_), (0, [20, 32, 30, 20, 12, 10], I_), (6, [9, 13, 12, 9, 6, 5], O_), (-9, [3, 7, 6, 3, 2, 1], L_)): m.brush(q(*[(X - (d * .6 if Y > 60 else 0), Y + (d if Y < 70 else 0)) for X, Y in N]), wd, c)
        G_.row(m, q(*N), "dash", W_, 1.5, 7); h = lambda X, Y: (to + X * w, 206 - Y); m.fill(spline([h(-13, 0), h(-6, 11), (h(6, 9)), h(20, -3), h(10, -11), h(-8, -10)]), O_); m.fill(spline([h(-13, -1), h(4, -6), h(8, -11), h(-8, -11)]), L_); [m.fill(spline([h(X, 9), h(X - 5, 19), h(X - 1, 29), h(X + 4, 18)]), c) for X, c in ((-6, O_), (3, L_))]; m.dot(to, 206, 5.4, W_); m.dot(to + 1.5 * w, 207, 2.6, B_)
    if k == 0: lamp(200, 1); girl(150, 1); lamp(336, 1); tall(424, 336); girl(484, 1)
    else:
        for x in (232, 458): 
            for j in range(9):
                y = g - 18 * (j + 1)
                if x == 458 and 0 <= j < 6: continue
                m.fill(np.array([[x - 18, y], [x + 18, y], [x + 18, y + 15], [x - 18, y + 15]]), (190, 146, 100))
        m.brush(np.array([(234, 178), (226, 220), (238, 262), (228, g)]), [3, 5, 4, 3], (40, 24, 20)); lamp(176, 1); girl(98, 1); lamp(356, 1); tall(372, 352, 458)
        [m.fill(np.array([[446 + q * 9, g], [452 + q * 9, g - 9], [458 + q * 9, g]]), (190, 146, 100)) for q in range(-2, 5)]
    G_.lay(a, m, .98, .28, 60 + k, floor=.78); [foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN if x % 3 else LEAF_GOLD, x, 1, heart=0) for x in range(40, 530, 26)]; rooted(a, 372, k + 5); return a, dict(foot=372)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "gateway_then": (gateway, 1), "gateway_now": (gateway, 0), "span_then": (span, 1), "span_now": (span, 0), "slab_then": (slab, 0), "slab_now": (slab, 1), **{f"pillar_{k}": (pillar, k) for k in range(3)}, "cube": (cube,), "roots_on": (roots_on,), "plate": (plate,), "door": (door,), "together": (together, 0), "together_art": (together, 1), "hall": (hall,), "hut_0": (hut, 0), "hut_1": (hut, 1), **{f"keep_{k}": (keep, k) for k in range(3)}, "seen_0": (seen, 0), "seen_1": (seen, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
