"""
The Traveller, side view facing right. Drawn as separate parts in one shared coordinate space,
so the same drawings serve as the concept and as the pieces of the animated puppet.

Read at a glance by three shapes: the high bun with its red tie, the big woven basket, the
long scarf that trails behind.
"""
import sys
from kit import *

W, H, FEET = 1300, 1600, 1492
SKIN_D = mix(SKIN, RUST, .35)
HAIR = (0x24, 0x18, 0x16)
CLOTH = (0xC2, 0x4A, 0x2C)

PIVOT = {  # joint positions, used by the puppet rig
    "scarf": (596, 640), "arm_far": (716, 676), "forearm_far": (760, 806), "leg_far": (704, 1062), "shin_far": (730, 1236), "foot_far": (724, 1424),
    "basket": (560, 660), "leg_near": (634, 1062), "shin_near": (644, 1236), "foot_near": (622, 1424), "skirt": (668, 872),
    "torso": (668, 880), "neck": (656, 616), "head": (660, 560), "bun": (520, 300), "staff": (842, 846), "arm_near": (636, 676), "forearm_near": (650, 822),
}


def dotted(c, r, seed):
    return lambda l, x, y, g: l.dot(x + g.normal(0, 1), y + g.normal(0, 1), r * _jit(g, .4), c, .95)


from kit import _jit


def sprig(c, s):
    def d(l, x, y, g):
        l.brush(np.array([[x, y + s], [x, y - s * .6]]), [s * .18, s * .1], c, .95)
        for k in (-1, 1):
            l.fill(stroke_poly(np.array([[x, y + s * .3], [x + k * s * .5, y - s * .1], [x + k * s * .75, y - s * .65]]), [s * .08, s * .42, s * .05]), c, .95)
    return d


def limb_skin(art, spine, w, seed, dark=False):
    P = capsule(spline(spine, False), w)
    shape(art, P, SKIN_D if dark else SKIN, volume=w[0] * .5, light=.5, ink=5, seed=seed, rim=.25)
    return P


def leg(art, hip, knee, ankle, toe, far, seg):
    """seg: 'thigh', 'shin' or 'foot'."""
    dark = far
    tone = (lambda c: mix(c, TEAL, .32)) if far else (lambda c: c)
    if seg == "foot":
        ax, ay = ankle
        P = spline([(ax - 26, ay - 26), (ax + 24, ay - 28), (ax + 34, ay + 8), (ax + 74, ay + 30), (ax + 108, ay + 44), (ax + 114, ay + 62), (ax + 90, ay + 68), (ax - 20, ay + 68), (ax - 40, ay + 50), (ax - 36, ay + 8)])
        shape(art, P, SKIN_D if far else SKIN, volume=26, light=.5, ink=5, seed=4)
        for k in range(3):
            art.brush(np.array([[ax + 88 + k * 9, ay + 47 + k * 4], [ax + 84 + k * 9, ay + 58 + k * 2]]), [2, 3], INK, .7)
        rng = np.random.default_rng(1)
        for dy in (-20, -8):                                                        # anklets
            L = np.array([[ax - 31, ay + dy + 2], [ax, ay + dy + 8], [ax + 31, ay + dy]])
            art.line(spline(L, False), INK, 10); art.line(spline(L, False), tone(MUSTARD), 6)
        return
    if seg == "thigh":
        S = [hip, ((hip[0] + knee[0]) / 2 + 6, (hip[1] + knee[1]) / 2), knee, (knee[0] + (ankle[0] - knee[0]) * .12, knee[1] + (ankle[1] - knee[1]) * .12)]
        w = [98, 94, 80, 72]
    else:
        S = [(knee[0] - (ankle[0] - knee[0]) * .10, knee[1] - (ankle[1] - knee[1]) * .10), knee, ((knee[0] + ankle[0]) / 2 - 8, (knee[1] + ankle[1]) / 2), ankle]
        limb_skin(art, [((S[1][0] + S[2][0]) / 2, (S[1][1] + S[2][1]) / 2), S[2], S[3]], [60, 62, 46], 3, far)
        S = S[:3]; w = [78, 80, 74]
    P = stroke_poly(spline(S, False), w)
    n = len(P) // 2
    a, b = P[0], P[-1]; c, d = P[n - 1], P[n]
    bands = [(k / 7, k / 7 + .09, tone(MUSTARD if k % 2 else IVORY), None, 0, 0) for k in range(1, 7)] if seg == "thigh" else \
        [(.0, .12, tone(RUST), None, 0, 0), (.30, .42, tone(MUSTARD), None, 0, 0), (.62, .72, tone(IVORY), None, 0, 0), (.80, 1, tone(OCHRE), "slant", tone(RUST), 6)]
    if seg == "thigh":
        bands = [(.45, .55, tone(MUSTARD), None, 0, 0), (.66, .84, tone(RUST), "dots", tone(IVORY), 5), (.9, 1, tone(MUSTARD), None, 0, 0)]
    if seg == "thigh":
        P = capsule(spline(S, False), w)
    else:                                                                           # round at the knee, cut straight at the cuff
        Q = capsule(spline(S, False), w); P = np.r_[Q[:n], Q[n + 10:]]
    shape(art, P, tone(RED), loft([a, b], [c, d], bands, 2), volume=42, light=.55, ink=5, seed=2)


def scarf_tail(art):
    S = spline([(600, 636), (520, 640), (430, 690), (330, 716), (222, 676), (92, 640)], False)
    P = stroke_poly(S, [52, 66, 78, 88, 92, 84])

    def pat(l, f):
        rng = np.random.default_rng(3)
        for d, r, c in ((9, 0, MUSTARD),):
            for c_ in f.iso(d): l.line(c_, c, 5, closed=True)
        n = normals(S)
        for o, r, c in ((-17, 5, CREAM), (17, 5, CREAM)):
            dots_on(l, S + n * o, 21, r, c, rng)
        leafs = resample(S, 34)
        for (x, y), (nx, ny) in zip(leafs[1:-1], normals(leafs)[1:-1]):
            tx, ty = ny, -nx
            l.fill(stroke_poly(np.array([[x - tx * 11, y - ty * 11], [x + nx * 2, y + ny * 2], [x + tx * 11, y + ty * 11]]), [1, 11, 1]), MUSTARD)
    shape(art, P, RED, pat, volume=36, light=.6, ink=5.5, seed=5, rim=.4)
    e, t = S[-1], S[-1] - S[-6]
    t = t / np.linalg.norm(t); m = np.array([-t[1], t[0]])
    for k in range(6):                                                              # fringe
        o = e + m * (k - 2.5) * 14.5
        q = o + t * (34 + 5 * (k % 2)) + m * (k - 2.5) * 3
        art.brush(np.array([o, q]), [8, 7], INK); art.brush(np.array([o, q]), [4.5, 3.5], MUSTARD)
        art.dot(*q, 6, INK); art.dot(*q, 4, CREAM)


def basket(art):
    rng = np.random.default_rng(8)
    for x, y, L, a, c1, c2 in ((400, 640, 128, 112, LEAF, MUSTARD), (440, 636, 142, 82, MOSS, LEAF), (478, 640, 116, 58, LEAF, OCHRE), (372, 648, 96, 140, OCHRE, MUSTARD)):
        leaf(art, x, y, L, -a, c1, c2, seed=int(x), ink=4)
    P = spline([(338, 640, 1), (548, 660, 1), (560, 760), (536, 890), (500, 918), (400, 912), (358, 880), (334, 760)])
    body = mix(OCHRE, IVORY, .22)

    def pat(l, f):
        for r, y in enumerate(range(668, 930, 25)):                                 # over-under weave
            for k, x in enumerate(range(318, 580, 27)):
                up = (r + k) % 2
                l.c.save(); l.c.translate(x + 13, y + (x - 440) * .06); l.c.rotate(4)
                l.c.drawRoundRect(skia.Rect.MakeLTRB(-14, -10, 14, 10), 6, 6, paint(body if up else mix(OCHRE, BARK, .38)))
                l.c.drawLine(-10, -3, 10, -3, paint(mix(IVORY, body, .3) if up else mix(OCHRE, BARK, .15), .8, stroke=2.4))
                l.c.drawRoundRect(skia.Rect.MakeLTRB(-14, -10, 14, 10), 6, 6, paint(INK, .8, stroke=2.6))
                l.c.restore()
        T, B = [(320, 760), (440, 778), (575, 772)], [(320, 800), (440, 818), (575, 812)]
        loft(T, B, [(0, 1, RED, "tri", CREAM, 22)], 1)(l, f)
        for q in (T, B): l.line(spline(q, False), INK, 4)
    shape(art, P, mix(OCHRE, BARK, .5), pat, volume=95, light=.75, ink=6, seed=6, rim=.3)
    R = stroke_poly(spline([(326, 640), (440, 660), (560, 662)], False), [34, 38, 34])
    shape(art, R, OCHRE, loft([(326, 626), (440, 644), (560, 646)], [(326, 656), (440, 676), (560, 678)], [(.1, .9, None, "slant", RUST, 7)]), volume=17, light=.6, ink=5, seed=6, rim=.4)


def torso(art):
    P = spline([(586, 634), (650, 618), (722, 634), (764, 700), (770, 786), (752, 892, 1), (582, 896, 1), (556, 800), (552, 700)])

    def pat(l, f):
        scatter(37, sprig(CREAM, 11), 26, 2)(l, f)
        for c in f.iso(13): l.line(c, RUST, 13, closed=True)
        for c in f.iso(13): dots_on(l, c, 14, 3.6, MUSTARD, np.random.default_rng(2))
    shape(art, P, CLOTH, pat, volume=80, light=.6, ink=5.5, seed=7, rim=.3)
    S = spline([(606, 640), (690, 720), (760, 838)], False)                         # basket strap
    shape(art, stroke_poly(S, [30, 32, 30]), OCHRE, lambda l, f: dashes_on(l, S, 12, 20, 4, BARK, np.random.default_rng(1), 60), volume=16, light=.5, ink=4.5, seed=1)


def skirt(art):
    top, hem = [(578, 872), (668, 884), (758, 868)], [(494, 1092), (572, 1128), (660, 1112), (744, 1134), (836, 1086)]
    P = spline([(578, 872, 1), (668, 884), (758, 868, 1), (806, 980), (836, 1086, 1), (744, 1134), (660, 1112), (572, 1128), (494, 1092, 1), (530, 980)])

    def pat(l, f):
        scatter(43, sprig(MUSTARD, 13), 20, 5)(l, f)
        loft(top, hem, [(.60, .635, MUSTARD, None, 0, 0), (.635, .76, RUST, "dots", CREAM, 7.5), (.76, .795, MUSTARD, None, 0, 0),
                        (.795, .93, OCHRE, "tri", RED, 17), (.93, 1.0, MOSS, "dots", CREAM, 5)], 4)(l, f)
        for x0, x1 in ((600, 556), (640, 640), (696, 726), (734, 792)):             # folds
            l.brush(spline([(x0, 880), ((x0 + x1) / 2, 990), (x1, 1130)], False), [2, 7, 13], INK, .22, blur=3)
    shape(art, P, CLOTH, pat, volume=88, light=.62, ink=5.5, seed=9, rim=.3)
    S = [(572, 878), (668, 892), (764, 874)]
    B = stroke_poly(spline(S, False), [44, 46, 42])
    shape(art, B, MUSTARD, loft([(572, 858), (668, 872), (764, 854)], [(572, 898), (668, 912), (764, 894)], [(0, .2, RUST, None, 0, 0), (.3, .7, None, "dots", RUST, 6), (.8, 1, RUST, None, 0, 0)]), volume=22, light=.6, ink=5, seed=3, rim=.3)
    for x, L in ((590, 96), (606, 74)):                                             # sash ends
        Q = stroke_poly(spline([(x + 6, 896), (x - 10, 896 + L * .5), (x - 14, 896 + L)], False), [16, 24, 28])
        shape(art, Q, MUSTARD, loft([(x - 20, 890 + L * .62), (x + 20, 890 + L * .62)], [(x - 26, 896 + L), (x + 14, 896 + L)], [(0, .3, RED, None, 0, 0), (.45, .65, RUST, None, 0, 0)]), volume=12, light=.4, ink=4, seed=2)


def scarf_wrap(art):
    P = spline([(578, 596), (640, 612), (722, 584), (744, 618), (728, 662), (660, 684), (588, 668), (564, 632)])
    top, bot = [(566, 596), (650, 618), (740, 588)], [(570, 664), (656, 690), (742, 650)]
    shape(art, P, RED, loft(top, bot, [(.12, .2, MUSTARD, None, 0, 0), (.24, .5, None, "dots", CREAM, 6), (.52, .6, INK, None, 0, 0), (.62, .82, None, "slant", MUSTARD, 6)], 3), volume=34, light=.65, ink=5.5, seed=8, rim=.35)


def neck(art):
    limb_skin(art, [(668, 520), (656, 580), (658, 640)], [100, 84, 92], 5, True)


def bun(art):
    P = spline([(508, 318), (470, 352), (410, 356), (362, 322), (344, 262), (366, 204), (418, 178), (474, 190), (512, 236)])

    def pat(l, f):
        for k in range(7):                                                          # coiled strands
            r = 84 - k * 12
            l.line(np.array([(430 + r * math.cos(a) * 1.0, 268 + r * math.sin(a) * .98) for a in np.linspace(.4 + k * .5, 5.2 + k * .5, 40)]), mix(HAIR, OCHRE, .42), 2.6, .75)
    shape(art, P, HAIR, pat, volume=70, light=.6, ink=5, seed=1, rim=.5)
    for p in ([(366, 300), (322, 330), (300, 372)], [(388, 338), (356, 372), (350, 408)], [(350, 250), (310, 256), (286, 280)]):
        art.brush(spline(p, False), [16, 11, 2], HAIR)
    T = spline([(494, 226), (526, 218), (546, 262), (540, 318), (510, 330), (496, 280)])
    shape(art, T, RED, lambda l, f: [l.line(np.array([[490, y], [550, y - 6]]), MUSTARD, 5) for y in (246, 274, 302)], volume=20, light=.6, ink=5, seed=2, rim=.4)


def head(art, eye="open"):
    F = spline([(690, 196), (750, 222), (783, 280), (788, 328), (782, 354), (797, 384), (816, 408), (813, 424), (792, 431), (799, 444), (801, 454), (789, 462, 1),
                (796, 473), (789, 486), (779, 493), (778, 514), (756, 537), (712, 545), (660, 526), (610, 480), (584, 420), (566, 330), (600, 226)])

    def face(l, f):
        l.dot(728, 438, 40, TERRA, .5, blur=16)                                    # cheek
        None
    shape(art, F, SKIN, face, volume=95, light=.42, ink=5.5, seed=3, rim=.35, wash=.045)
    # ear and hoop
    E = spline([(604, 392), (634, 384), (648, 410), (640, 446), (616, 464), (600, 440)])
    shape(art, E, SKIN, lambda l, f: l.brush(spline([(616, 404), (634, 408), (628, 436)], False), [3, 5, 2], RUST, .8), volume=18, light=.4, ink=4.5, seed=2)
    art.c.drawCircle(618, 490, 21, paint(INK, stroke=11)); art.c.drawCircle(618, 490, 21, paint(MUSTARD, stroke=6)); art.dot(618, 513, 8, INK); art.dot(618, 513, 5.4, CREAM)
    # hair cap with strands that follow the pull toward the tie
    C = spline([(746, 220, 1), (706, 262), (668, 306), (648, 356), (642, 420, 1), (626, 380), (600, 392), (592, 440), (590, 486, 1), (546, 466), (504, 404), (484, 330), (506, 236), (570, 170), (652, 150), (716, 174)])

    def strands(l, f):
        for k in range(15):
            t = k / 14
            a = (742 - 150 * t, 216 + 270 * t**1.15)
            l.line(spline([a, (640 - 60 * t, 196 + 170 * t), (516, 262 + 28 * t)], False), mix(HAIR, OCHRE, .20 + .30 * (k % 3 == 1)), 2.6, .85)
        l.brush(spline([(700, 186), (620, 172), (540, 220)], False), [2, 9, 2], mix(HAIR, IVORY, .35), .5, blur=2)
    shape(art, C, HAIR, strands, volume=80, light=.5, ink=5, seed=4, rim=.55)
    art.brush(spline([(735, 214), (764, 238), (772, 270)], False), [7, 5, 1], HAIR)
    # brow, eye
    art.brush(spline([(676, 300), (716, 268), (768, 272)], False), [3, 11, 5], HAIR)
    if eye == "open":
        O = spline([(672, 358, 1), (700, 324), (740, 315), (770, 334), (773, 364), (742, 388), (702, 383)])
        shape(art, O, (0xFA, 0xF2, 0xDC), lambda l, f: (l.dot(742, 351, 28, (0x4A, 0x26, 0x14)), l.dot(742, 351, 17, INK), l.dot(751, 340, 8, (255, 250, 235)), l.dot(733, 361, 3.2, OCHRE)), volume=20, light=.18, ink=3, seed=1, wash=.01)
        art.brush(spline([(654, 366), (698, 324), (740, 311), (775, 331)], False), [3, 9, 10, 5], INK)
        art.brush(spline([(674, 360), (704, 385), (742, 391), (772, 368)], False), [2, 4, 4, 2], INK)
    else:
        art.brush(spline([(664, 350), (704, 372), (742, 374), (770, 358)], False), [3, 9, 9, 4], INK)
    art.brush(spline([(791, 462), (776, 464), (760, 453)], False), [6, 5, 2], RUST)     # mouth
    art.brush(spline([(805, 424), (793, 421), (788, 414)], False), [2, 4.5, 2], RUST)   # nostril


def staff(art):
    S = spline([(876, 440), (868, 700), (844, 1000), (806, 1488)], False)
    P = stroke_poly(S, [26, 28, 28, 22])
    rng = np.random.default_rng(1)

    def pat(l, f):
        for d in (9,):
            dots_on(l, S + normals(S) * 0, 22, 4.2, OCHRE, rng)
        for t0, t1, c in ((.05, .10, MUSTARD), (.11, .13, RED), (.36, .38, MUSTARD), (.70, .72, MUSTARD), (.73, .75, RED)):
            a, b = int(t0 * len(S)), max(int(t1 * len(S)), int(t0 * len(S)) + 2)
            l.brush(S[a:b], [40, 40], c)
    shape(art, P, RUST, pat, volume=14, light=.7, ink=5, seed=3, rim=.4)
    K = np.array([(880 + 46 * math.cos(a), 408 + 44 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 40, endpoint=False)])
    shape(art, K, RUST, rings([(13, OCHRE, "dots", RUST, 4), (9, INK, None, 0, 0), (12, RED, None, 0, 0), (30, MUSTARD, None, 0, 0)]), volume=40, light=.6, ink=5.5, seed=2, rim=.45)


def arm(art, sh, el, hand, far, seg):
    tone = (lambda c: mix(c, TEAL, .32)) if far else (lambda c: c)
    if seg == "upper":
        limb_skin(art, [sh, ((sh[0] + el[0]) / 2, (sh[1] + el[1]) / 2), el, (el[0] + 4, el[1] + 8)], [62, 60, 54, 48], 2, far)
        v = np.subtract(el, sh); m = np.add(sh, v * .62); n = np.array([-v[1], v[0]]) / np.linalg.norm(v)
        P = spline([sh + n * -44 + v * -.10, sh + v * -.2, sh + n * 44 + v * -.06, m + n * 47, m - n * 50])
        P = spline([tuple(sh + n * 40 - v * .10), tuple(sh - v * .24), tuple(sh - n * 40 - v * .06), (*(m - n * 52), 1), (*(m + n * 48), 1)])
        shape(art, P, tone(CLOTH), many(scatter(30, dotted(tone(CREAM), 4, 1), 10, 1), loft([tuple(sh + n * 50), tuple(sh - n * 54)], [tuple(m + n * 50), tuple(m - n * 54)],
              [(.62, .7, tone(MUSTARD), None, 0, 0), (.7, .9, tone(RUST), "dots", tone(CREAM), 5.5), (.9, 1.02, tone(MUSTARD), None, 0, 0)])), volume=40, light=.6, ink=5.5, seed=4, rim=.3)
        return
    v = np.subtract(hand, el); L = np.linalg.norm(v); u = v / L; n = np.array([-u[1], u[0]])
    limb_skin(art, [np.subtract(el, u * 6), np.add(el, v * .5) - n * 3, hand], [54, 52, 38], 6, far)
    for t, c in ((.62, MUSTARD), (.70, RED), (.78, MUSTARD)):                       # bangles
        q = np.add(el, v * t); B = spline([tuple(q - n * 25), tuple(q + u * 5), tuple(q + n * 25)], False)
        art.line(B, INK, 12); art.line(B, tone(c), 7)
    h = np.asarray(hand, float)
    if not far:                                                                     # closed hand around the staff
        P = spline([tuple(h - u * 12 - n * 24), tuple(h + u * 26 - n * 34), tuple(h + u * 60 - n * 26), tuple(h + u * 68 + n * 6), tuple(h + u * 56 + n * 34), tuple(h + u * 14 + n * 32), tuple(h - u * 12 + n * 20)])
        shape(art, P, SKIN, volume=26, light=.45, ink=5, seed=7, rim=.3)
        for k in (-13, 4, 20):
            art.brush(spline([tuple(h + u * 26 + n * k), tuple(h + u * 46 + n * (k + 2)), tuple(h + u * 64 + n * k)], False), [2, 4, 3], RUST)
        T = spline([tuple(h + u * 2 - n * 26), tuple(h + u * 34 - n * 44), tuple(h + u * 54 - n * 40), tuple(h + u * 46 - n * 26), tuple(h + u * 20 - n * 14)])
        shape(art, T, SKIN, volume=14, light=.45, ink=4.5, seed=3)
    else:
        P = spline([tuple(h - n * 18), tuple(h + u * 30 - n * 24), tuple(h + u * 58 - n * 10), tuple(h + u * 56 + n * 12), tuple(h + u * 20 + n * 22), tuple(h + n * 18)])
        shape(art, P, SKIN_D, volume=20, light=.45, ink=5, seed=7)


NEAR = ((634, 1050), (644, 1236), (622, 1424)); FAR = ((704, 1050), (730, 1236), (724, 1424))
PARTS = [  # back to front
        ("arm_far", lambda a: arm(a, (716, 676), (760, 806), (748, 906), True, "upper")), ("forearm_far", lambda a: arm(a, (760, 806), (760, 806), (750, 912), True, "fore")),
    ("leg_far", lambda a: leg(a, *FAR, 0, True, "thigh")), ("foot_far", lambda a: leg(a, *FAR, 0, True, "foot")), ("shin_far", lambda a: leg(a, *FAR, 0, True, "shin")),
    ("basket", basket), ("scarf", scarf_tail),
    ("leg_near", lambda a: leg(a, *NEAR, 0, False, "thigh")), ("foot_near", lambda a: leg(a, *NEAR, 0, False, "foot")), ("shin_near", lambda a: leg(a, *NEAR, 0, False, "shin")),
    ("torso", torso), ("skirt", skirt), ("neck", neck), ("scarf_wrap", scarf_wrap), ("bun", bun), ("head", head),
    ("staff", staff), ("arm_near", lambda a: arm(a, (636, 680), (650, 822), (0, 0), False, "upper")), ("forearm_near", lambda a: arm(a, (0, 0), (650, 826), (806, 846), False, "fore")),
]


DROP = {"head": 26, "bun": 26}      # the head sits low on the neck


def part(name, fn, out):
    out.c.save(); out.c.translate(0, DROP.get(name, 0)); fn(out); out.c.restore()


def draw(outline=5):
    out = Art(W, H)
    for name, fn in PARTS:
        part(name, fn, out)
    return keyline(out, outline) if outline else out


if __name__ == "__main__":
    bg = Art(W, H); bg.c.drawPaint(paint(mix(TEAL, INK, .3))); bg.over(draw()); bg.save(sys.argv[1], scale=.75)
