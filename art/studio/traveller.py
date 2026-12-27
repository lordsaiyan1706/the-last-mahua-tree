"""
The Traveller, side view facing right. Drawn as separate parts in one shared coordinate space,
so the same drawings serve as the concept and as the pieces of the animated puppet.

Read at a glance by three shapes: the high bun with its red tie, the big woven basket, the
long scarf that trails behind.
"""
import sys
from kit import *
from rig import Rig

W, H, FEET = 1300, 1600, 1492            # bind canvas; the sole line
SKIN_D = mix(SKIN, RUST, .35)
HAIR = (0x24, 0x18, 0x16)
CLOTH = (0xC2, 0x4A, 0x2C)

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


def tint(far):
    """Far limbs sink toward teal so near and far never merge at game size."""
    return (lambda c: mix(c, TEAL, .42)) if far else (lambda c: c)


def thigh(a, far, x=0):
    t = tint(far)
    P = capsule(spline([(640 + x, 1000), (644 + x, 1110), (648 + x, 1232)], False), [116, 104, 84])
    shape(a, P, t(RED), loft([(580 + x, 1000), (710 + x, 1000)], [(604 + x, 1232), (692 + x, 1232)], [(.56, .64, t(MUSTARD), None, 0, 0), (.70, .88, t(RUST), "dots", t(IVORY), 7)], 2),
          volume=46, light=.55, ink=5, seed=2, rim=.3)


def shin(a, far, x=0):
    """Knee, calf and ankle in one outline: the calf swells behind, the shin stays straight."""
    t = tint(far)
    q = lambda P: [(p[0] + x, *p[1:]) for p in P]
    P = spline(q([(607, 1226), (601, 1272), (606, 1326), (618, 1384), (620, 1436), (664, 1436), (668, 1384), (680, 1320), (690, 1262), (690, 1222), (668, 1194), (630, 1194)]))
    shape(a, P, t(SKIN_D if far else SKIN), volume=36, light=.5, ink=5, seed=3, rim=.3)
    C = spline(q([(607, 1226), (601, 1272), (606, 1334, 1), (644, 1344), (680, 1332, 1), (690, 1262), (690, 1222), (668, 1194), (630, 1194)]))
    m, a.mode = a.mode, (a.mode if a.mode == "ink" else "fill")
    shape(a, C, t(RED), loft(q([(596, 1200), (696, 1200)]), q([(600, 1342), (688, 1340)]), [(.34, .46, t(MUSTARD), None, 0, 0), (.62, .72, t(IVORY), None, 0, 0), (.82, 1.04, t(OCHRE), "slant", t(RUST), 7)], 2),
          volume=40, light=.55, ink=5, seed=2)
    a.mode = m
    a.brush(spline(q([(603, 1337), (644, 1347), (682, 1335)]), False), [4, 6, 4], INK)


def foot(a, far, x=0):
    t = tint(far)
    q = lambda P: [(p[0] + x, *p[1:]) for p in P]
    P = spline(q([(616, 1412), (606, 1450), (604, 1476), (618, 1491), (654, 1490), (688, 1485), (720, 1492), (754, 1490), (764, 1476), (750, 1461), (716, 1448), (684, 1428), (668, 1408), (642, 1398)]))
    shape(a, P, t(SKIN_D if far else SKIN), volume=26, light=.5, ink=5, seed=4, rim=.25)
    if a.mode != "ink":
        for k in range(3):
            a.brush(np.array(q([(738 - k * 13, 1464 - k * 2), (733 - k * 13, 1480)])), [2, 4], INK, .75)
        L = spline(q([(613, 1418), (642, 1427), (671, 1414)]), False)                # one clear anklet instead of two thin ones
        a.line(L, INK, 14); a.line(L, t(MUSTARD), 8)


SCARF = [(598, 640), (520, 646), (440, 690), (350, 736), (262, 730), (168, 672)]


def scarf_tail(art, pose=None):
    """Four-bone cloth: narrow at the neck, full in the middle, so it reads as cloth and not as a plank."""
    S = spline((pose or {}).get("scarf", SCARF), False)
    P = stroke_poly(S, [46, 60, 76, 90, 92, 78])

    def pat(l, f):
        rng = np.random.default_rng(3)
        for c_ in f.iso(8): l.line(c_, MUSTARD, 6, closed=True)
        n = normals(S)
        w = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), [46, 60, 76, 90, 92, 78])[:, None]
        for o in (-.235, .235): dots_on(l, S + n * w * o, 27, 6.4, CREAM, rng)
        leafs = resample(S, 46)
        for (x, y), (nx, ny) in zip(leafs[1:-1], normals(leafs)[1:-1]):
            tx, ty = ny, -nx
            l.fill(stroke_poly(np.array([[x - tx * 14, y - ty * 14], [x + nx * 2, y + ny * 2], [x + tx * 14, y + ty * 14]]), [1, 14, 1]), MUSTARD)
    shape(art, P, RED, pat, volume=36, light=.6, ink=5.5, seed=5, rim=.4)
    e, t = S[-1], S[-1] - S[-6]
    t = t / np.linalg.norm(t); m = np.array([-t[1], t[0]])
    for k in range(5):
        o = e + m * (k - 2) * 16
        q = o + t * (32 + 5 * (k % 2)) + m * (k - 2) * 3
        art.brush(np.array([o, q]), [11, 9], INK); art.brush(np.array([o, q]), [6.5, 5], MUSTARD)
        art.dot(*q, 7, INK); art.dot(*q, 4.6, CREAM)


BASKET = mix(OCHRE, IVORY, .22)


def basket(art, pose=None, cx=0):
    """Built like a real pack basket: round open rim, tapered body, padded back, two lugs for the straps."""
    X = lambda P: [(p[0] + cx, *p[1:]) for p in P]
    rim = np.array([(452 + cx + 122 * math.cos(t), 664 + 27 * math.sin(t) + 8 * math.cos(t)) for t in np.linspace(0, 2 * math.pi, 44, endpoint=False)])
    shape(art, rim, mix(BARK, INK, .3), volume=20, light=.3, ink=5, seed=1)           # inside of the basket
    if art.mode != "ink":
        m, art.mode = art.mode, None
        for x, y, L, g, c1, c2 in ((392, 668, 112, 124, LEAF, MUSTARD), (440, 672, 140, 98, MOSS, LEAF), (486, 672, 120, 64, LEAF, OCHRE), (520, 672, 86, 40, OCHRE, MUSTARD)):
            leaf(art, x + cx, y, L, -g, c1, c2, seed=x, ink=4)
        art.mode = m
    P = spline(X([(330, 660, 1), (376, 684), (452, 694), (528, 692), (574, 672, 1), (572, 770), (552, 884), (516, 914), (452, 922), (392, 912), (358, 880), (338, 770)]))

    def pat(l, f):
        for r, y in enumerate(range(700, 940, 30)):
            for k, x in enumerate(range(318, 600, 34)):
                up = (r + k) % 2
                l.c.save(); l.c.translate(x + 13 + cx, y + 10 - ((x - 452) / 122)**2 * 10); l.c.rotate(-(x - 452) * .045)
                l.c.drawRoundRect(skia.Rect.MakeLTRB(-17.5, -13, 17.5, 13), 8, 8, paint(BASKET if up else mix(OCHRE, BARK, .36)))
                l.c.drawLine(-11, -4, 11, -4, paint(mix(IVORY, BASKET, .3) if up else mix(OCHRE, BARK, .15), .8, stroke=3))
                l.c.drawRoundRect(skia.Rect.MakeLTRB(-17.5, -13, 17.5, 13), 8, 8, paint(INK, .85, stroke=3))
                l.c.restore()
        T, B = X([(320, 772), (452, 800), (590, 776)]), X([(326, 818), (452, 848), (586, 822)])
        loft(T, B, [(0, 1, RED, "tri", CREAM, 27)], 1)(l, f)
        for q in (T, B): l.line(spline(q, False), INK, 5)
    shape(art, P, mix(OCHRE, BARK, .5), pat, volume=92, light=.75, ink=6, seed=6, rim=.3)
    if art.mode != "ink":
        F = rim[(np.linspace(0, 2 * math.pi, 44, endpoint=False) < math.pi + .05)]     # front half of the rim
        art.brush(F, [32, 38, 32], INK); art.brush(F, [22, 28, 22], OCHRE)
        dashes_on(art, F, 17, 19, 6, RUST, np.random.default_rng(2), 60)


STRAP = [(588, 650), (640, 660), (700, 712), (712, 776), (668, 838), (572, 868)]


def torso(art, pose=None):
    P = spline([(582, 640), (650, 618), (726, 634), (764, 700), (770, 786), (752, 900, 1), (582, 900, 1), (560, 800), (556, 700)])

    def pat(l, f):
        scatter(56, sprig(CREAM, 16), 30, 2)(l, f)
        for c in f.iso(14): l.line(c, RUST, 17, closed=True); dots_on(l, c, 21, 6, MUSTARD, np.random.default_rng(2))
    shape(art, P, CLOTH, pat, volume=80, light=.6, ink=5.5, seed=7, rim=.3)
    if art.mode == "ink": return
    m, art.mode = art.mode, None                                                    # strap: over the shoulder, under the arm, back to the base of the basket
    S = spline(STRAP, False)
    shape(art, stroke_poly(S, [30, 34, 34, 34, 32, 28]), OCHRE, lambda l, f: dashes_on(l, S, 16, 20, 5, BARK, np.random.default_rng(1), 60), volume=16, light=.5, ink=5, seed=1, rim=.3)
    art.mode = m


def skirt(art, pose=None):
    """pose["skirt_sway"] slides the hem (px), pose["skirt_lift"] raises its back edge: two values the game drives with a spring."""
    p = pose or {}
    sw, up = p.get("skirt_sway", 0), p.get("skirt_lift", 0)
    h = lambda x, y: (x + sw * (1 - (x - 494) / 700), y - up * max(0, (836 - x) / 342)**1.3)
    top, hem = [(578, 872), (668, 884), (758, 868)], [h(494, 1092), h(572, 1126), h(660, 1112), h(744, 1132), h(836, 1086)]
    mid = lambda x, y: (x + sw * .4, y - up * .35 * (x < 600))
    P = spline([(578, 872, 1), (668, 884), (758, 868, 1), mid(806, 980), (*hem[4], 1), hem[3], hem[2], hem[1], (*hem[0], 1), mid(530, 980)])

    def pat(l, f):
        scatter(60, sprig(MUSTARD, 18), 24, 5)(l, f)
        loft(top, hem, [(.56, .60, MUSTARD, None, 0, 0), (.60, .755, RUST, "dots", CREAM, 10), (.755, .795, MUSTARD, None, 0, 0),
                        (.795, .945, OCHRE, "tri", RED, 24), (.945, 1.01, MOSS, None, 0, 0)], 4)(l, f)
        for x0, x1 in ((600, 556), (640, 640), (696, 726), (734, 792)):             # folds
            l.brush(spline([(x0, 880), ((x0 + x1) / 2, 990), (x1, 1130)], False), [2, 7, 13], INK, .22, blur=3)
    shape(art, P, CLOTH, pat, volume=88, light=.62, ink=5.5, seed=9, rim=.3)
    m, art.mode = art.mode, (None if art.mode == "fill" else art.mode)
    S = [(572, 878), (668, 892), (764, 874)]
    B = stroke_poly(spline(S, False), [44, 46, 42])
    shape(art, B, MUSTARD, loft([(572, 858), (668, 872), (764, 854)], [(572, 898), (668, 912), (764, 894)], [(0, .2, RUST, None, 0, 0), (.3, .7, None, "dots", RUST, 7.5), (.8, 1, RUST, None, 0, 0)]), volume=22, light=.6, ink=5, seed=3, rim=.3)
    for x, L in ((590, 96), (606, 74)):                                             # sash ends
        Q = stroke_poly(spline([(x + 6, 896), (x - 10, 896 + L * .5), (x - 14, 896 + L)], False), [16, 24, 28])
        shape(art, Q, MUSTARD, loft([(x - 20, 890 + L * .62), (x + 20, 890 + L * .62)], [(x - 26, 896 + L), (x + 14, 896 + L)], [(0, .3, RED, None, 0, 0), (.45, .65, RUST, None, 0, 0)]), volume=12, light=.4, ink=4, seed=2)
    art.mode = m


def scarf_wrap(art, pose=None):
    P = spline([(578, 596), (640, 612), (722, 584), (744, 618), (728, 662), (660, 684), (588, 668), (564, 632)])
    top, bot = [(566, 596), (650, 618), (740, 588)], [(570, 664), (656, 690), (742, 650)]
    shape(art, P, RED, loft(top, bot, [(.12, .2, MUSTARD, None, 0, 0), (.24, .5, None, "dots", CREAM, 7.5), (.52, .6, INK, None, 0, 0), (.62, .82, None, "slant", MUSTARD, 8)], 3), volume=34, light=.65, ink=5.5, seed=8, rim=.35)


def neck(art, pose=None):
    limb_skin(art, [(664, 540), (656, 590), (656, 650)], [108, 92, 100], 5, True)


def bun(art, pose=None, side=True):
    """Sits higher than before: clear of the skull in profile, and just visible from the front."""
    P = spline([(520, 262), (486, 312), (426, 326), (366, 296), (340, 236), (358, 174), (412, 144), (470, 152), (514, 200)])
    for p, w in () if not side else (([(372, 290), (322, 318), (304, 374)], [26, 19, 2]), ([(396, 312), (368, 356), (376, 398)], [22, 14, 2])):   # two soft locks, not three wires
        S = spline(p, False)
        if art.mode == "ink": art.brush(S, [w[0] + 9, w[1] + 9, 8], INK)
        else: art.brush(S, w, HAIR); art.brush(S, [2, 3, 1], mix(HAIR, OCHRE, .42), .8)

    def pat(l, f):
        for k in range(6):
            r = 84 - k * 14
            l.line(np.array([(428 + r * math.cos(t), 236 + r * math.sin(t) * .98) for t in np.linspace(.4 + k * .5, 5.2 + k * .5, 40)]), mix(HAIR, OCHRE, .46), 3.4, .8)
    shape(art, P, HAIR, pat, volume=70, light=.6, ink=5, seed=1, rim=.55)
    if not side: return
    T = spline([(478, 170), (516, 158), (556, 206), (558, 270), (524, 304), (490, 268)])  # the red tie is now big enough to be a landmark
    shape(art, T, RED, lambda l, f: [l.brush(spline([(476, y), (520, y - 8), (566, y - 2)], False), [7, 8, 7], MUSTARD) for y in (200, 250)], volume=24, light=.6, ink=5, seed=2, rim=.45)


# expression: eye opening 0..1, look (dx, dy), brow (lift, inner tilt: + worried, - determined), mouth, blush
EXPRESSIONS = {
    "neutral": dict(eye=1, look=(0, 0), brow=(0, 0), mouth="soft"),
    "curious": dict(eye=1.12, look=(8, -6), brow=(16, 4), mouth="open"),
    "determined": dict(eye=.80, look=(5, 0), brow=(-12, -13), mouth="firm"),
    "joyful": dict(eye=0, look=(0, 0), brow=(12, 2), mouth="laugh", blush=.75),
    "worried": dict(eye=1.05, look=(4, 3), brow=(4, 16), mouth="worry"),
    "sad": dict(eye=.62, look=(0, 12), brow=(-2, 14), mouth="down"),
    "effort": dict(eye=.42, look=(2, 2), brow=(-14, -10), mouth="teeth"),
    "resting": dict(eye=-1, look=(0, 0), brow=(0, 2), mouth="soft"),
}


def head(art, pose=None):
    e = dict(blush=.5); e.update(EXPRESSIONS[(pose or {}).get("face", "neutral")])
    if art.mode == "ink":
        art.c.drawCircle(616, 492, 23, paint(INK, stroke=17))
    F = spline([(690, 196), (750, 222), (783, 280), (788, 328), (782, 354), (797, 384), (816, 408), (813, 424), (792, 431), (799, 444), (801, 454), (789, 462, 1),
                (796, 473), (789, 486), (779, 493), (778, 514), (756, 537), (712, 545), (660, 526), (610, 480), (584, 420), (566, 330), (600, 226)])
    shape(art, F, SKIN, lambda l, f: l.dot(728, 438, 40, TERRA, e["blush"], blur=16), volume=95, light=.42, ink=5.5, seed=3, rim=.35, wash=.045)
    C = spline([(746, 220, 1), (706, 262), (668, 306), (650, 356), (646, 416, 1), (628, 382), (604, 384), (590, 420), (596, 470, 1), (546, 456), (500, 398), (480, 322), (504, 236), (568, 170), (652, 150), (716, 174)])

    def strands(l, f):
        for k in range(12):
            t = k / 11
            l.line(spline([(742 - 150 * t, 216 + 250 * t**1.15), (640 - 60 * t, 194 + 158 * t), (516, 224 + 44 * t)], False), mix(HAIR, OCHRE, .24 + .32 * (k % 3 == 1)), 3.2, .85)
        l.brush(spline([(700, 186), (620, 172), (540, 212)], False), [2, 11, 2], mix(HAIR, IVORY, .35), .5, blur=2)
    shape(art, C, HAIR, strands, volume=80, light=.5, ink=5, seed=4, rim=.6)
    if art.mode == "ink": return
    art.brush(spline([(746, 220), (706, 262), (668, 306), (650, 356), (646, 416)], False), [4, 5, 5, 4], INK)      # hairline
    m, art.mode = art.mode, None
    E = spline([(600, 398), (630, 388), (646, 412), (638, 448), (614, 466), (598, 440)])
    shape(art, E, SKIN, lambda l, f: l.brush(spline([(613, 410), (629, 414), (624, 438)], False), [3, 5, 2], mix(SKIN, RUST, .6)), volume=18, light=.4, ink=4.5, seed=2)
    art.mode = m
    art.c.drawCircle(616, 492, 23, paint(INK, stroke=13)); art.c.drawCircle(616, 492, 23, paint(MUSTARD, stroke=7.5))
    # brow: a single bar, thick enough to carry the expression at game size
    lift, tilt = e["brow"]
    art.brush(spline([(674, 300 - lift + tilt * .5), (716, 268 - lift - tilt * .2), (768, 274 - lift - tilt)], False), [5, 15, 8], HAIR)
    o = e["eye"]
    if o > 0:
        c = np.array([722, 354.0])
        q = lambda P: [(p[0], c[1] + (p[1] - c[1]) * o, *p[2:]) for p in P]
        O = spline(q([(672, 358, 1), (700, 324), (740, 315), (770, 334), (773, 364), (742, 388), (702, 383)]))
        dx, dy = e["look"]
        art.mode = None
        shape(art, O, (0xFA, 0xF2, 0xDC), lambda l, f: (l.dot(740 + dx, 351 + dy, 29, (0x4A, 0x26, 0x14)), l.dot(740 + dx, 351 + dy, 18, INK), l.dot(750 + dx, 340 + dy, 8.5, (255, 250, 235)), l.dot(730 + dx, 362 + dy, 4, OCHRE)), volume=20, light=.18, ink=3, seed=1, wash=.01)
        art.mode = m
        art.brush(spline(q([(652, 366), (698, 324), (740, 311), (776, 331)]), False), [3, 10, 12, 6], INK)
        art.brush(spline(q([(674, 360), (704, 385), (742, 391), (772, 368)]), False), [2, 4, 5, 2], INK)
    elif o == 0:                                                                    # smiling, arched up
        art.brush(spline([(662, 372), (700, 340), (740, 336), (772, 360)], False), [4, 12, 12, 5], INK)
    else:                                                                           # resting, curved down
        art.brush(spline([(662, 350), (702, 374), (742, 376), (772, 358)], False), [4, 10, 10, 5], INK)
    art.brush(spline([(805, 424), (793, 421), (788, 414)], False), [2, 4.5, 2], RUST)
    M = e["mouth"]
    curve = {"soft": [(791, 462), (776, 464), (760, 453)], "firm": [(791, 462), (774, 463), (758, 463)], "worry": [(791, 463), (776, 460), (762, 468)],
             "down": [(791, 463), (775, 463), (760, 474)]}.get(M)
    if curve: art.brush(spline(curve, False), [6, 6, 2], RUST)
    else:
        P = {"open": [(796, 452), (780, 451), (772, 463), (780, 478), (795, 474)], "laugh": [(799, 450), (772, 452), (744, 438), (752, 470), (776, 490), (796, 480)],
             "teeth": [(799, 450), (776, 452), (756, 450), (758, 474), (778, 480), (797, 476)]}[M]
        art.mode = None
        shape(art, spline(P), (0x5A, 0x1C, 0x18), lambda l, f: (l.fill(spline([(810, 452), (750, 448), (752, 472 if M == "teeth" else 459), (810, 474 if M == "teeth" else 463)]), CREAM) if M != "open" else None,
              l.dot(776, 492, 14, TERRA) if M == "laugh" else None), volume=10, light=.2, ink=4, seed=1)
        art.mode = m


def staff(art, pose=None):
    S = spline([(906, 440), (896, 700), (880, 1000), (856, 1488)], False)
    P = stroke_poly(S, [28, 32, 32, 26])
    rng = np.random.default_rng(1)

    def pat(l, f):
        for d in (9,):
            dots_on(l, S, 32, 5.6, OCHRE, rng)
        for t0, t1, c in ((.05, .10, MUSTARD), (.12, .15, RED), (.52, .55, MUSTARD), (.90, .94, MUSTARD)):
            a, b = int(t0 * len(S)), max(int(t1 * len(S)), int(t0 * len(S)) + 2)
            l.brush(S[a:b], [40, 40], c)
    shape(art, P, RUST, pat, volume=14, light=.7, ink=5, seed=3, rim=.4)
    K = np.array([(908 + 50 * math.cos(a), 404 + 48 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 40, endpoint=False)])
    shape(art, K, RUST, rings([(15, OCHRE, "dots", RUST, 5.8), (8, INK, None, 0, 0), (30, RED, None, 0, 0)]), volume=40, light=.6, ink=5.5, seed=2, rim=.45)


def arm(art, sh, el, hand, far, seg):
    tone = tint(far)
    if seg in ("upper", "upper_sleeve"):
        if seg == "upper": limb_skin(art, [sh, ((sh[0] + el[0]) / 2, (sh[1] + el[1]) / 2), el, (el[0] + 4, el[1] + 8)], [66, 62, 56, 54], 2, far)
        v = np.subtract(el, sh); m = np.add(sh, v * .62); n = np.array([-v[1], v[0]]) / np.linalg.norm(v)
        P = spline([sh + n * -44 + v * -.10, sh + v * -.2, sh + n * 44 + v * -.06, m + n * 47, m - n * 50])
        if art.mode == "fill": art.mode, back = None, "fill"
        else: back = art.mode
        P = spline([tuple(sh + n * 40 - v * .10), tuple(sh - v * .24), tuple(sh - n * 40 - v * .06), (*(m - n * 52), 1), (*(m + n * 48), 1)])
        shape(art, P, tone(CLOTH), many(scatter(42, dotted(tone(CREAM), 6, 1), 12, 1), loft([tuple(sh + n * 50), tuple(sh - n * 54)], [tuple(m + n * 50), tuple(m - n * 54)],
              [(.62, .7, tone(MUSTARD), None, 0, 0), (.7, .9, tone(RUST), "dots", tone(CREAM), 7.5), (.9, 1.02, tone(MUSTARD), None, 0, 0)])), volume=40, light=.6, ink=5.5, seed=4, rim=.3)
        art.mode = back
        return
    v = np.subtract(hand, el); L = np.linalg.norm(v); u = v / L; n = np.array([-u[1], u[0]])
    limb_skin(art, [np.subtract(el, u * 6), np.add(el, v * .5) - n * 3, hand], [54, 52, 38], 6, far)
    for t, c in () if art.mode == "ink" else ((.66, MUSTARD), (.79, RED)):          # two bold bangles
        q = np.add(el, v * t); B = spline([tuple(q - n * 25), tuple(q + u * 5), tuple(q + n * 25)], False)
        art.line(B, INK, 15); art.line(B, tone(c), 9.5)
    h = np.asarray(hand, float)
    if not far:                                                                     # closed hand around the staff
        P = spline([tuple(h - u * 12 - n * 24), tuple(h + u * 26 - n * 34), tuple(h + u * 60 - n * 26), tuple(h + u * 68 + n * 6), tuple(h + u * 56 + n * 34), tuple(h + u * 14 + n * 32), tuple(h - u * 12 + n * 20)])
        shape(art, P, SKIN, volume=26, light=.45, ink=5, seed=7, rim=.3)
        for k in (-13, 4, 20):
            art.brush(spline([tuple(h + u * 26 + n * k), tuple(h + u * 46 + n * (k + 2)), tuple(h + u * 64 + n * k)], False), [2, 4, 3], RUST)
        if art.mode == "ink": return
        art.mode = None
        T = spline([tuple(h + u * 2 - n * 26), tuple(h + u * 34 - n * 44), tuple(h + u * 54 - n * 40), tuple(h + u * 46 - n * 26), tuple(h + u * 20 - n * 14)])
        shape(art, T, SKIN, volume=14, light=.45, ink=4.5, seed=3)
        art.mode = "fill"
    else:
        P = spline([tuple(h - n * 18), tuple(h + u * 30 - n * 24), tuple(h + u * 58 - n * 10), tuple(h + u * 56 + n * 12), tuple(h + u * 20 + n * 22), tuple(h + n * 18)])
        shape(art, P, SKIN_D, volume=20, light=.45, ink=5, seed=7)


SH, EL, HAND = (636, 690), (674, 822), (846, 840)
FSH, FEL, FHAND = (722, 690), (742, 822), (762, 926)
X_FAR = 62

JOINTS = {
    "root": (None, (668, 1000)),
    "thigh_near": ("root", (640, 1004)), "shin_near": ("thigh_near", (648, 1232)), "foot_near": ("shin_near", (642, 1424)),
    "thigh_far": ("root", (702, 1004)), "shin_far": ("thigh_far", (710, 1232)), "foot_far": ("shin_far", (704, 1424)),
    "spine": ("root", (668, 890)), "skirt": ("root", (668, 880)),
    "basket": ("spine", (574, 690)), "scarf": ("spine", (598, 640)),
    "neck": ("spine", (656, 640)), "head": ("neck", (656, 566)), "bun": ("head", (520, 262)),
    "arm_near": ("spine", SH), "forearm_near": ("arm_near", EL), "staff": ("forearm_near", (888, 842)),
    "arm_far": ("spine", FSH), "forearm_far": ("arm_far", FEL),
}
_f = lambda fn, *k: (lambda a, p: fn(a, *k))
_low = lambda fn, y=26: (lambda a, p: (a.c.save(), a.c.translate(0, y), fn(a, p), a.c.restore()))      # head sits low on the neck
GROUPS = [
    [("arm_far", _f(arm, FSH, FEL, FHAND, True, "upper")), ("forearm_far", _f(arm, FSH, FEL, FHAND, True, "fore"))],
    [("thigh_far", _f(thigh, True, X_FAR)), ("shin_far", _f(shin, True, X_FAR)), ("foot_far", _f(foot, True, X_FAR))],
    [("basket", basket)], [("scarf", lambda a, p: scarf_tail(a, p.get("cloth", {})))],
    [("thigh_near", _f(thigh, False)), ("shin_near", _f(shin, False)), ("foot_near", _f(foot, False))],
    [("spine", torso)], [("skirt", skirt)], [("neck", neck)], [("spine", scarf_wrap)], [("bun", _low(bun, 4))], [("head", _low(head))],
    [("staff", staff)],
    [("forearm_near", _f(arm, SH, EL, HAND, False, "fore")), ("arm_near", _f(arm, SH, EL, HAND, False, "upper"))],
]
SOLES = [("foot_near", (610, 1492)), ("foot_near", (756, 1492)), ("foot_far", (672, 1492)), ("foot_far", (818, 1492))]
RIG = Rig(JOINTS, GROUPS, SOLES, FEET, (1900, 1760), (330, 200))
ORIGIN_X, GROUND = 330 + 668, 200 + FEET

# angles in degrees; positive turns clockwise on screen, so a leg swings forward with a negative angle
POSES = {
    "stand": {},
    "test": {"thigh_near": -95, "shin_near": 125, "foot_near": -10, "thigh_far": 48, "shin_far": 85, "foot_far": 30, "arm_near": -120, "forearm_near": -55, "staff": 150, "arm_far": -70, "forearm_far": -100, "spine": 22, "head": -22, "basket": 10, "air": 60, "face": "effort", "skirt_lift": 70, "skirt_sway": 30},
    "walk": {"spine": 3, "thigh_near": 23, "shin_near": 14, "foot_near": 0, "thigh_far": -26, "shin_far": 8, "foot_far": 6, "arm_near": -7, "forearm_near": 5, "staff": 5,
             "arm_far": 26, "forearm_far": -16, "head": -2, "bun": 4, "basket": -2, "skirt_sway": -14,
             "cloth": {"scarf": [(598, 640), (520, 654), (438, 706), (346, 728), (256, 690), (170, 706)]}},
    "run": {"spine": 17, "thigh_near": 40, "shin_near": 58, "foot_near": 26, "thigh_far": -62, "shin_far": 62, "foot_far": -4, "air": 46, "arm_near": -4, "forearm_near": 2, "staff": 60,
            "arm_far": 58, "forearm_far": -74, "neck": -5, "head": -9, "bun": 14, "basket": 7, "skirt": 6, "skirt_sway": -46, "skirt_lift": 62, "face": "determined",
            "cloth": {"scarf": [(598, 640), (510, 610), (420, 612), (330, 566), (232, 556), (130, 484)]}},
    "jump": {"spine": 5, "thigh_near": 26, "shin_near": 44, "foot_near": 34, "thigh_far": -80, "shin_far": 96, "foot_far": 20, "air": 190, "arm_near": -46, "forearm_near": -12, "staff": 112,
             "arm_far": 62, "forearm_far": -34, "neck": -4, "head": -10, "bun": 18, "basket": 6, "skirt_sway": -18, "skirt_lift": -14, "face": "curious",
             "cloth": {"scarf": [(598, 640), (528, 690), (470, 776), (398, 850), (316, 886), (238, 968)]}},
}


# ------------------------------------------------------------------ the other views
# Same landmarks as the profile: crown 176, chin 563, shoulder 640, waist 880, hem 1120, knee 1232, sole 1492.
CX = 650


def _iris(l, x, y, r, dx=0):
    l.dot(x + dx, y, r, (0x4A, 0x26, 0x14)); l.dot(x + dx, y, r * .62, INK); l.dot(x + dx + r * .34, y - r * .38, r * .30, (255, 250, 235)); l.dot(x + dx - r * .34, y + r * .38, r * .14, OCHRE)


def _eye(a, x, y, w, h, side, look=0):
    """side: +1 when the outer corner is on the right."""
    q = lambda P: [(x + p[0] * w * side, y + p[1] * h, *p[2:]) for p in P]
    shape(a, spline(q([(-.50, .10, 1), (-.26, -.36), (.12, -.46), (.54, -.02, 1), (.24, .40), (-.20, .42)])), (0xFA, 0xF2, 0xDC), lambda l, f: _iris(l, x - .02 * w * side, y - h * .02, h * .40, look), volume=20, light=.18, ink=3, seed=1, wash=.01)
    a.brush(spline(q([(-.54, .14), (-.28, -.40), (.12, -.52), (.62, -.08)]), False), [6, 12, 11, 4], INK)
    a.brush(spline(q([(-.48, .14), (-.18, .45), (.24, .43), (.54, .02)]), False), [2, 5, 4, 2], INK)


def _hoop(a, x, y):
    a.c.drawCircle(x, y, 22, paint(INK, stroke=13)); a.c.drawCircle(x, y, 22, paint(MUSTARD, stroke=7.5))


def _legs(a, xs, back=False, turn=0):
    for x, far in xs:
        t = tint(far)
        for part in ("thigh", "shin"):
            if part == "thigh":
                shape(a, capsule(spline([(x, 1000), (x, 1232)], False), [116, 88]), t(RED), loft([(x - 70, 1000), (x + 70, 1000)], [(x - 46, 1232), (x + 46, 1232)], [(.56, .64, t(MUSTARD), None, 0, 0), (.70, .88, t(RUST), "dots", t(IVORY), 7)], 2), volume=46, light=.5, ink=0, seed=2)
                a.line(spline([(x - 57, 1010), (x - 51, 1120), (x - 44, 1216)], False), INK, 5); a.line(spline([(x + 57, 1010), (x + 51, 1120), (x + 44, 1216)], False), INK, 5)
            else:
                P = spline([(x - 40, 1325, 1), (x - 34, 1366), (x - 25, 1430), (x + 25, 1430), (x + 34, 1366), (x + 40, 1325, 1)])
                shape(a, P, t(SKIN_D if far or back else SKIN), volume=36, light=.5, ink=5, seed=3)
                C = spline([(x - 44, 1210, 1), (x - 46, 1284), (x - 39, 1338, 1), (x, 1348), (x + 39, 1338, 1), (x + 46, 1284), (x + 44, 1210, 1)])
                shape(a, C, t(RED), loft([(x - 50, 1200), (x + 50, 1200)], [(x - 44, 1342), (x + 44, 1342)], [(.34, .46, t(MUSTARD), None, 0, 0), (.62, .72, t(IVORY), None, 0, 0), (.82, 1.04, t(OCHRE), "slant", t(RUST), 7)], 2), volume=40, light=.5, ink=0, seed=2)
                for q in ([(x - 44, 1210), (x - 46, 1284), (x - 39, 1338), (x, 1348), (x + 39, 1338), (x + 46, 1284), (x + 44, 1210)],): a.line(spline(q, False), INK, 5)
        d = turn
        if back: F = [(x - 28, 1404), (x - 36, 1452), (x - 40, 1484), (x - 20, 1494), (x + 20, 1494), (x + 40, 1484), (x + 36, 1452), (x + 28, 1404)]
        else: F = [(x - 27, 1404), (x - 36, 1444), (x - 44 + d * .3, 1476), (x - 30 + d * .4, 1494), (x + 20 + d, 1496), (x + 44 + d, 1484), (x + 40 + d * .8, 1454), (x + 28, 1404)]
        shape(a, spline(F), t(SKIN_D if far or back else SKIN), volume=28, light=.5, ink=5, seed=4)
        if not back:
            for k in range(4): a.brush(np.array([[x - 20 + d * .8 + k * 14, 1474 + (k % 2)], [x - 21 + d * .8 + k * 14, 1490]]), [2, 4], INK, .7)
        L = spline([(x - 31, 1416), (x, 1427), (x + 31, 1416)], False); a.line(L, INK, 14); a.line(L, t(MUSTARD), 8)


def _skirt(a, top, hem):
    n = lambda P: [(*P[0], 1), *P[1:-1], (*P[-1], 1)]
    l0, r0, l1, r1 = top[0], top[-1], hem[0], hem[-1]
    P = spline(n(top) + [((r0[0] + r1[0]) / 2 + 8, 980)] + n(hem[::-1]) + [((l0[0] + l1[0]) / 2 - 8, 980)])
    shape(a, P, CLOTH, many(scatter(60, sprig(MUSTARD, 18), 24, 5), loft(top, hem, [(.56, .60, MUSTARD, None, 0, 0), (.60, .755, RUST, "dots", CREAM, 10), (.755, .795, MUSTARD, None, 0, 0), (.795, .945, OCHRE, "tri", RED, 24), (.945, 1.01, MOSS, None, 0, 0)], 4),
          lambda l, f: [l.brush(spline([(x, 890), (x + (x - 650) * .3, 1000), (x + (x - 650) * .6, 1130)], False), [2, 7, 13], INK, .2, blur=3) for x in (590, 635, 680, 720)]), volume=88, light=.55, ink=5.5, seed=9, rim=.3)
    u = lambda dy: [(x, y + dy) for x, y in top]
    ends = [(top[0][0] - 6, top[0][1]), *top[1:-1], (top[-1][0] + 6, top[-1][1])]
    shape(a, stroke_poly(spline(ends, False), [44, 46, 44]), MUSTARD, loft(u(-20), u(20), [(0, .2, RUST, None, 0, 0), (.3, .7, None, "dots", RUST, 7.5), (.8, 1, RUST, None, 0, 0)]), volume=22, light=.6, ink=5, seed=3, rim=.3)


def _sash(a, x):
    for dx, L in ((-8, 96), (10, 74)):
        Q = stroke_poly(spline([(x + dx + 4, 896), (x + dx - 4, 896 + L * .5), (x + dx - 6, 896 + L)], False), [16, 24, 28])
        shape(a, Q, MUSTARD, loft([(x + dx - 24, 890 + L * .62), (x + dx + 20, 890 + L * .62)], [(x + dx - 24, 896 + L), (x + dx + 20, 896 + L)], [(0, .3, RED, None, 0, 0), (.45, .65, RUST, None, 0, 0)]), volume=12, light=.4, ink=4, seed=2)


def _tunic(a, P):
    shape(a, spline(P), CLOTH, many(scatter(56, sprig(CREAM, 16), 30, 2), lambda l, f: [(l.line(c, RUST, 17, closed=True), dots_on(l, c, 21, 6, MUSTARD, np.random.default_rng(2))) for c in f.iso(14)]), volume=90, light=.5, ink=5.5, seed=7, rim=.3)


def _strap(a, P):
    S = spline(P, False)
    shape(a, stroke_poly(S, [28, 32, 32, 30]), OCHRE, lambda l, f: dashes_on(l, S, 16, 20, 5, BARK, np.random.default_rng(1), 60), volume=16, light=.5, ink=5, seed=1, rim=.3)


def _wrap(a, P, top, bot):
    shape(a, spline(P), RED, loft(top, bot, [(.12, .2, MUSTARD, None, 0, 0), (.24, .5, None, "dots", CREAM, 7.5), (.52, .6, INK, None, 0, 0), (.62, .82, None, "slant", MUSTARD, 8)], 3), volume=34, light=.6, ink=5.5, seed=8, rim=.35)


def _arm(a, sh, el, hand, far=False):
    for a.mode in ("ink", "fill"):
        limb_skin(a, [sh, el], [64, 56], 2, far)
        limb_skin(a, [el, hand], [56, 40], 6, far)
    a.mode = None
    arm(a, sh, el, hand, far, "upper_sleeve")
    t = tint(far)
    v = np.subtract(hand, el); n = np.array([-v[1], v[0]]) / np.linalg.norm(v); u = v / np.linalg.norm(v)
    for k, c in ((.66, MUSTARD), (.79, RED)):
        q = np.add(el, v * k); B = spline([tuple(q - n * 25), tuple(q + u * 5), tuple(q + n * 25)], False); a.line(B, INK, 15); a.line(B, t(c), 9.5)


def _fist(a, x, y, side=1):
    P = spline([(x - 26, y - 30), (x + 18, y - 34), (x + 34, y - 10), (x + 32, y + 22), (x + 6, y + 36), (x - 26, y + 28), (x - 34, y)])
    shape(a, P, SKIN, volume=26, light=.45, ink=5, seed=7, rim=.3)
    for k in (-14, 2, 17): a.brush(spline([(x - 22 * side, y + k), (x + 6 * side, y + k + 2), (x + 26 * side, y + k - 2)], False), [2, 4, 3], RUST)


def _open_hand(a, x, y, far=False, side=1):
    P = spline([(x - 18, y - 6), (x - 23, y + 26), (x - 14, y + 58), (x + 8, y + 62), (x + 20, y + 34), (x + 18, y - 6)])
    shape(a, P, SKIN_D if far else SKIN, volume=20, light=.45, ink=5, seed=7)
    a.brush(spline([(x + 16 * side, y + 8), (x + 28 * side, y + 26), (x + 22 * side, y + 42)], False), [15, 14, 9], INK); a.brush(spline([(x + 16 * side, y + 8), (x + 27 * side, y + 26), (x + 22 * side, y + 40)], False), [8, 8, 4], SKIN_D if far else SKIN)


def _staff_at(a, x, lean=0):
    a.c.save(); a.c.translate(x - 888, 0); a.c.rotate(lean, 888, 842); staff(a); a.c.restore()


def _tail_down(a, S):
    scarf_tail(a, {"scarf": S})


def _strands(l, frm, to, n, seed=0):
    A, B = resample(spline(frm, False), 3), np.asarray(to, float)
    for k in range(n):
        p = A[int((k + .5) / n * (len(A) - 1))]
        m = (p + B) / 2 + (p - B) @ np.array([[0, .14], [-.14, 0]]) * (1 if p[0] < B[0] else -1)
        l.line(spline([p, m, B], False), mix(HAIR, OCHRE, .24 + .32 * (k % 3 == 1)), 3.2, .85)


def view_front(face=True):
    a = Art(W, H); c = CX
    _tail_down(a, [(740, 660), (806, 690), (852, 752), (884, 830), (900, 900), (934, 966)])
    a.c.save(); a.c.translate(c - 452, 0); basket(a); a.c.restore()
    _legs(a, ((c - 58, False), (c + 58, False)))
    _tunic(a, [(c - 112, 652), (c - 56, 624), (c + 56, 624), (c + 112, 652), (c + 104, 760), (c + 88, 900, 1), (c - 88, 900, 1), (c - 104, 760)])
    for s in (-1, 1): _strap(a, [(c + s * 78, 636), (c + s * 72, 712), (c + s * 84, 790), (c + s * 106, 846)])
    _skirt(a, [(c - 90, 872), (c, 886), (c + 90, 872)], [(c - 172, 1090), (c - 90, 1128), (c, 1114), (c + 90, 1130), (c + 172, 1090)])
    _sash(a, c - 62)
    _arm(a, (c + 112, 692), (c + 138, 826), (c + 134, 936)); _open_hand(a, c + 134, 940, side=-1)
    limb_skin(a, [(c, 540), (c, 650)], [108, 104], 5, True)
    _wrap(a, [(c - 100, 610), (c, 634), (c + 100, 610), (c + 116, 648), (c + 60, 690), (c, 700), (c - 60, 690), (c - 116, 648)], [(c - 112, 612), (c, 640), (c + 112, 612)], [(c - 104, 664), (c, 706), (c + 104, 664)])
    a.c.save(); a.c.translate(c - 428, 4); bun(a, side=False); a.c.restore()
    shape(a, spline([(c, 176), (c + 90, 192), (c + 146, 262), (c + 160, 350), (c + 150, 440), (c + 118, 490), (c - 118, 490), (c - 150, 440), (c - 160, 350), (c - 146, 262), (c - 90, 192)]), HAIR,
          lambda l, f: (_strands(l, [(c - 140, 420), (c - 128, 320), (c - 60, 262), (c, 256), (c + 60, 262), (c + 128, 320), (c + 140, 420)], (c, 170), 16), l.brush(spline([(c - 86, 218), (c - 10, 196), (c + 70, 208)], False), [2, 11, 2], mix(HAIR, IVORY, .35), .5, blur=2)), volume=80, light=.5, ink=5, seed=4, rim=.6)
    for s in (-1, 1):
        shape(a, spline([(c + s * 128, 392), (c + s * 154, 396), (c + s * 162, 424), (c + s * 148, 462), (c + s * 126, 470)]), SKIN, volume=18, light=.4, ink=4.5, seed=2); _hoop(a, c + s * 144, 500)
    F = [(c, 256), (c + 66, 268), (c + 116, 318), (c + 136, 392), (c + 128, 464), (c + 88, 526), (c + 34, 560), (c, 564), (c - 34, 560), (c - 88, 526), (c - 128, 464), (c - 136, 392), (c - 116, 318), (c - 66, 268)]
    shape(a, spline(F), SKIN, lambda l, f: [l.dot(c + s * 82, 466, 32, TERRA, .5, blur=14) for s in (-1, 1)], volume=95, light=.36, ink=5, seed=3, rim=.3, wash=.045)
    for s in (-1, 1):
        _eye(a, c + s * 66, 382, 88, 74, s)
        a.brush(spline([(c + s * 30, 306), (c + s * 68, 288), (c + s * 110, 306)], False), [6, 13, 4], HAIR)
    a.brush(spline([(c - 14, 448), (c - 2, 456), (c + 14, 448)], False), [3, 6, 3], RUST); a.brush(spline([(c + 10, 400), (c + 14, 430), (c + 16, 446)], False), [1, 5, 3], RUST, .55)
    a.brush(spline([(c - 32, 492), (c - 12, 502), (c + 12, 502), (c + 32, 492)], False), [3, 6, 6, 3], RUST)
    _arm(a, (c - 112, 692), (c - 160, 820), (c - 224, 850)); _staff_at(a, c - 250, 0); _fist(a, c - 244, 850)
    return a


def view_rear(face=True):
    a = Art(W, H); c = CX
    _legs(a, ((c - 58, False), (c + 58, False)), back=True)
    _tunic(a, [(c - 112, 652), (c - 56, 624), (c + 56, 624), (c + 112, 652), (c + 104, 760), (c + 88, 900, 1), (c - 88, 900, 1), (c - 104, 760)])
    _skirt(a, [(c - 90, 872), (c, 880), (c + 90, 872)], [(c - 172, 1090), (c - 90, 1126), (c, 1116), (c + 90, 1128), (c + 172, 1090)])
    _sash(a, c + 78)
    _arm(a, (c - 112, 692), (c - 138, 826), (c - 134, 936)); _open_hand(a, c - 134, 940, side=1)
    _staff_at(a, c + 250, 0); _arm(a, (c + 112, 692), (c + 160, 820), (c + 224, 850)); _fist(a, c + 242, 850, -1)
    limb_skin(a, [(c, 530), (c, 650)], [108, 104], 5, True)
    _wrap(a, [(c - 100, 606), (c, 622), (c + 100, 606), (c + 116, 644), (c + 60, 680), (c, 686), (c - 60, 680), (c - 116, 644)], [(c - 112, 608), (c, 626), (c + 112, 608)], [(c - 104, 660), (c, 690), (c + 104, 660)])
    a.c.save(); a.c.translate(c - 452, 0); basket(a); a.c.restore()
    _tail_down(a, [(c + 24, 636), (c + 50, 690), (c + 44, 770), (c + 16, 850), (c + 22, 930), (c + 54, 1006)])
    for s in (-1, 1):
        shape(a, spline([(c + s * 128, 392), (c + s * 154, 396), (c + s * 162, 424), (c + s * 148, 462), (c + s * 126, 470)]), SKIN_D, volume=18, light=.4, ink=4.5, seed=2); _hoop(a, c + s * 144, 500)
    shape(a, spline([(c, 176), (c + 90, 192), (c + 146, 262), (c + 158, 350), (c + 140, 440), (c + 92, 510), (c + 40, 548), (c, 538), (c - 40, 548), (c - 92, 510), (c - 140, 440), (c - 158, 350), (c - 146, 262), (c - 90, 192)]), HAIR,
          lambda l, f: _strands(l, [(c - 100, 210), (c - 150, 300), (c - 140, 430), (c - 60, 530), (c + 60, 530), (c + 140, 430), (c + 150, 300), (c + 100, 210)], (c, 280), 26), volume=90, light=.5, ink=5, seed=4, rim=.6)
    R = np.array([(c + 98 * math.cos(t), 262 + 92 * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 40, endpoint=False)])
    shape(a, R, RED, lambda l, f: dashes_on(l, np.r_[R, R[:1]] * .93 + np.array([c, 262]) * .07, 40, 26, 10, MUSTARD, np.random.default_rng(1)), volume=26, light=.6, ink=5, seed=2, rim=.4)
    a.c.save(); a.c.translate(c - 428, 8); bun(a, side=False); a.c.restore()
    return a


def view_three_quarter(face=True):
    a = Art(W, H); c = CX
    _arm(a, (c + 88, 692), (c + 116, 824), (c + 122, 930), True); _open_hand(a, c + 122, 934, True, -1)
    _tail_down(a, [(c - 60, 640), (c - 150, 660), (c - 232, 706), (c - 320, 736), (c - 402, 716), (c - 480, 668)])
    a.c.save(); a.c.translate(c - 452 - 112, 0); basket(a); a.c.restore()
    _legs(a, ((c + 50, True), (c - 46, False)), turn=34)
    _tunic(a, [(c - 100, 650), (c - 40, 622), (c + 60, 626), (c + 104, 660), (c + 106, 770), (c + 92, 900, 1), (c - 80, 900, 1), (c - 98, 770)])
    _strap(a, [(c - 62, 640), (c - 34, 712), (c - 38, 790), (c - 88, 858)]); _strap(a, [(c + 76, 640), (c + 88, 712), (c + 92, 790), (c + 98, 836)])
    _skirt(a, [(c - 84, 872), (c + 10, 888), (c + 92, 870)], [(c - 166, 1092), (c - 84, 1128), (c + 12, 1114), (c + 94, 1132), (c + 176, 1088)])
    _sash(a, c - 48)
    limb_skin(a, [(c + 8, 540), (c, 650)], [108, 102], 5, True)
    _wrap(a, [(c - 90, 602), (c + 10, 632), (c + 98, 602), (c + 110, 640), (c + 66, 686), (c + 6, 698), (c - 66, 684), (c - 106, 640)], [(c - 100, 604), (c + 6, 638), (c + 106, 602)], [(c - 96, 660), (c + 4, 704), (c + 100, 658)])
    a.c.save(); a.c.translate(74, 4); bun(a); a.c.restore()
    shape(a, spline([(c + 136, 270), (c + 96, 206), (c + 16, 176), (c - 74, 188), (c - 136, 250), (c - 158, 340), (c - 146, 430), (c - 104, 492), (c - 60, 500), (c - 40, 400), (c + 40, 290)]), HAIR,
          lambda l, f: (_strands(l, [(c - 84, 470), (c - 80, 390), (c - 40, 316), (c + 30, 268), (c + 90, 254), (c + 134, 268)], (c - 118, 236), 14), l.brush(spline([(c - 60, 222), (c + 20, 200), (c + 86, 226)], False), [2, 11, 2], mix(HAIR, IVORY, .35), .5, blur=2)), volume=80, light=.5, ink=5, seed=4, rim=.6)
    F = [(c + 34, 262), (c + 92, 256), (c + 132, 282), (c + 144, 334), (c + 134, 372), (c + 142, 418), (c + 134, 470), (c + 104, 528), (c + 58, 562), (c + 22, 560), (c - 40, 526), (c - 84, 470), (c - 92, 400), (c - 74, 344), (c - 28, 292)]
    shape(a, spline(F), SKIN, lambda l, f: (l.dot(c - 26, 466, 34, TERRA, .5, blur=14), l.dot(c + 120, 464, 20, TERRA, .45, blur=10)), volume=95, light=.4, ink=5, seed=3, rim=.35, wash=.045)
    shape(a, spline([(c - 100, 398), (c - 72, 390), (c - 60, 418), (c - 72, 458), (c - 94, 468), (c - 108, 440)]), SKIN, volume=18, light=.4, ink=4.5, seed=2); _hoop(a, c - 90, 498)
    _eye(a, c + 98, 380, 60, 72, 1, 3); _eye(a, c - 8, 384, 94, 76, -1, 6)
    a.brush(spline([(c + 78, 304), (c + 102, 291), (c + 128, 306)], False), [6, 11, 4], HAIR); a.brush(spline([(c + 32, 306), (c - 10, 286), (c - 58, 308)], False), [6, 13, 4], HAIR)
    a.brush(spline([(c + 66, 392), (c + 86, 432), (c + 82, 450), (c + 58, 454)], False), [1, 5, 7, 3], RUST, .9)
    a.brush(spline([(c + 26, 492), (c + 52, 504), (c + 76, 503), (c + 94, 492)], False), [3, 6, 6, 3], RUST)
    _staff_at(a, c + 208, 0); _arm(a, (c - 92, 694), (c - 44, 826), (c + 152, 846)); _fist(a, c + 196, 846)
    return a


VIEWS = {"front": view_front, "three_quarter": view_three_quarter, "rear": view_rear}


def view(name, outline=5):
    if name == "side": return draw("stand", outline)
    a = VIEWS[name](); a.mode = None
    return keyline(a, outline)


def draw(pose="stand", outline=5):
    return RIG.draw(POSES[pose] if isinstance(pose, str) else pose, outline)


if __name__ == "__main__":
    names = sys.argv[2:] or list(POSES)
    bg = Art(1900 * len(names), 1760); bg.c.drawPaint(paint(mix(TEAL, INK, .3)))
    for i, n in enumerate(names): bg.over(view(n) if n in VIEWS else draw(n), i * 1900 + (300 if n in VIEWS else 0), 200 if n in VIEWS else 0)
    bg.save(sys.argv[1], scale=.5 if len(names) < 3 else .28)
