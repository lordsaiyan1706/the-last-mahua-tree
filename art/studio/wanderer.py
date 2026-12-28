"""
The Traveller, third design (docs/characters/TRAVELLER.md): the proportions, movement and long shawl of the second, painted the way the
first one was. Every form is round: light from the upper right, a warm bright edge, shadow turning to teal beneath, an ink line, and
patterns that follow the cloth. The volume comes from kit.shape().

Same interface as traveller.py, so the same puppet moves her. Side view, facing right; the sole line is y = 1492.
    python3 art/studio/wanderer.py out.png [expression ...]      a look at her;  export_puppet.py cuts her for the game
"""
import sys
from kit import *
W, H, FEET = 1300, 1600, 1492
SKIN = (0xBC, 0x72, 0x3E); SKIN_D = mix(SKIN, RUST, .38); HAIR = (0x26, 0x19, 0x17); CLOTH = (0xC6, 0x4C, 0x2C); SHAWL = (0xB4, 0x2E, 0x22); CANE = mix(OCHRE, IVORY, .24); WOOD = (0x86, 0x4A, 0x2A)


def form(a, P, c, vol, pat=None, light=.66, ink=4.6, rim=.38, seed=0, wash=.055):
    """One round form."""
    return shape(a, np.asarray(P, float)[:, :2], c, pat, volume=vol, light=light, ink=ink, seed=seed, rim=rim, wash=wash)


def whole(a, *args, **k):
    """A form that lies on another one of the same part: it brings its own ink line."""
    if a.mode == "ink": return
    m, a.mode = a.mode, None; form(a, *args, **k); a.mode = m


def sprig(c, s):
    def d(l, x, y, g):
        l.brush(np.array([[x, y + s], [x, y - s * .6]]), [s * .2, s * .12], c, .95)
        for k in (-1, 1): l.fill(stroke_poly(np.array([[x, y + s * .3], [x + k * s * .5, y - s * .1], [x + k * s * .75, y - s * .65]]), [s * .1, s * .45, s * .06]), c, .95)
    return d


def _t(far): return (lambda c: mix(c, TEAL, .44)) if far else (lambda c: c)              # the far side sinks back: this is what gives her depth
def _q(P, x): return [(p[0] + x, *p[1:]) for p in P]


# ------------------------------------------------------------------ legs

def thigh(a, far, x=0):
    t = _t(far); form(a, capsule(spline([(646 + x, 850), (650 + x, 990), (654 + x, 1150)], False), [98, 88, 64]), t(RED), 42, loft([(596 + x, 860), (706 + x, 860)], [(618 + x, 1150), (692 + x, 1150)], [(.66, .72, t(MUSTARD), None, 0, 0), (.76, .92, t(RUST), "dots", t(IVORY), 6)], 2), seed=1)


def shin(a, far, x=0):
    t = _t(far)
    form(a, spline(_q([(623, 1140), (614, 1196), (619, 1262), (630, 1338), (629, 1430), (658, 1434), (662, 1340), (678, 1240), (686, 1180), (680, 1138), (652, 1112)], x)), t(SKIN), 30, seed=2, light=.6)
    P = spline(_q([(618, 1130), (612, 1190), (616, 1256, 1), (648, 1264), (682, 1254, 1), (688, 1180), (683, 1132), (652, 1104)], x))
    bands = loft(_q([(606, 1106), (694, 1106)], x), _q([(610, 1262), (690, 1260)], x), [(.36, .46, t(MUSTARD), None, 0, 0), (.58, .68, t(IVORY), None, 0, 0), (.80, 1.05, t(OCHRE), "slant", t(RUST), 6)], 2)
    form(a, P, t(RED), 34, bands, seed=3)
    if a.mode != "ink": a.brush(spline(_q([(614, 1258), (648, 1267), (684, 1256)], x), False), [3, 5, 3], INK)


def foot(a, far, x=0):
    t = _t(far)
    form(a, spline(_q([(626, 1406), (616, 1448), (612, 1478), (626, 1491), (664, 1490), (692, 1491), (724, 1491), (735, 1480), (719, 1466), (692, 1451), (674, 1432), (660, 1404)], x)), t(SKIN), 22, seed=4, light=.6, rim=.3)
    if a.mode == "ink": return
    for k in range(3): a.brush(np.array(_q([(714 - k * 11, 1470 - k * 2), (710 - k * 11, 1483)], x)), [1.8, 3.4], INK, .7)
    L = spline(_q([(624, 1414), (644, 1424), (664, 1412)], x), False); a.line(L, INK, 12); a.line(L, t(MUSTARD), 7)


# ------------------------------------------------------------------ body

def torso(a, pose=None):
    def pat(l, f):
        scatter(48, sprig(CREAM, 13), 24, 2)(l, f)
        for c in f.iso(12): l.line(c, RUST, 15, closed=True); dots_on(l, c, 19, 5.4, MUSTARD, np.random.default_rng(2))
    form(a, spline([(614, 566), (660, 546), (710, 560), (734, 612), (734, 690), (720, 770), (726, 826, 1), (612, 826, 1), (606, 760), (596, 690), (595, 616)]), CLOTH, 62, pat, seed=5, light=.72)
    S = spline([(622, 574), (668, 640), (704, 724), (700, 806)], False); whole(a, stroke_poly(S, [22, 25, 25, 20]), OCHRE, 12, lambda l, f: dashes_on(l, S, 13, 15, 4, BARK, np.random.default_rng(1), 60), ink=4, seed=1)


def skirt(a, pose=None):
    """Printed cotton to just above the knee: a border of dots, a border of teeth, a green hem, as she always wore."""
    top, hem = [(606, 806), (668, 818), (732, 804)], [(546, 1038), (586, 1064), (650, 1052), (716, 1062), (780, 1040)]
    P = spline([(606, 802, 1), (668, 814), (732, 802, 1), (756, 910), (780, 1040, 1), (716, 1062), (650, 1052), (586, 1064), (546, 1038, 1), (582, 910)])

    def pat(l, f):
        scatter(50, sprig(MUSTARD, 14), 18, 5)(l, f)
        loft(top, hem, [(.54, .585, MUSTARD, None, 0, 0), (.585, .75, RUST, "dots", CREAM, 8.5), (.75, .79, MUSTARD, None, 0, 0), (.79, .94, OCHRE, "tri", RED, 20), (.94, 1.02, MOSS, None, 0, 0)], 4)(l, f)
        for x0, x1 in ((628, 590), (654, 640), (686, 704), (712, 752)): l.brush(spline([(x0, 816), ((x0 + x1) / 2, 930), (x1, 1064)], False), [2, 8, 15], INK, .30, blur=3)
        for x0, x1 in ((642, 616), (672, 674), (702, 730)): l.brush(spline([(x0, 830), ((x0 + x1) / 2, 940), (x1, 1050)], False), [1, 5, 9], GLOW, .16, blur=3)                # the lit side of each fold
    form(a, P, CLOTH, 72, pat, seed=6, light=.74)
    B = [(602, 806), (668, 821), (736, 805)]
    whole(a, stroke_poly(spline(B, False), [34, 36, 34]), MUSTARD, 17, loft([(x, y - 15) for x, y in B], [(x, y + 15) for x, y in B], [(0, .2, RUST, None, 0, 0), (.3, .7, None, "dots", RUST, 6), (.8, 1, RUST, None, 0, 0)]), ink=4.4, seed=3)
    for x, L in ((704, 100), (718, 74)):
        whole(a, stroke_poly(spline([(x, 822), (x + 9, 822 + L * .5), (x + 8, 822 + L)], False), [14, 21, 24]), MUSTARD, 10, loft([(x - 8, 822 + L * .6), (x + 26, 822 + L * .6)], [(x - 6, 822 + L), (x + 26, 822 + L)], [(0, .3, RED, None, 0, 0), (.48, .68, RUST, None, 0, 0)]), ink=3.8, seed=2)


def neck(a, pose=None): form(a, capsule(spline([(672, 462), (664, 510), (660, 566)], False), [60, 54, 62]), SKIN_D, 26, seed=9, light=.6)


def wrap(a, pose=None):
    """The shawl round her shoulders, thrown loose: high at the nape, deep folds in front, each with its own light."""
    P = spline([(604, 520), (640, 536), (690, 520), (722, 540), (746, 590), (738, 640), (700, 668), (650, 650), (606, 640), (584, 600), (586, 548)])

    def pat(l, f):
        for F, w in (([(590, 556), (650, 588), (740, 574)], [4, 15, 5]), ([(588, 604), (650, 630), (738, 620)], [4, 15, 5])): l.brush(spline(F, False), w, (70, 14, 16), .75, blur=3)
        for F, w in (([(600, 534), (660, 560), (730, 552)], [2, 10, 3]), ([(596, 578), (654, 608), (738, 596)], [2, 10, 3]), ([(616, 628), (668, 648), (722, 642)], [2, 7, 3])): l.brush(spline(F, False), w, (238, 106, 64), .62, blur=3)
        dots_on(l, spline([(594, 624), (650, 641), (702, 654), (742, 622)], False), 18, 4.6, CREAM, np.random.default_rng(4)); l.line(spline([(592, 636), (648, 652), (704, 667), (748, 632)], False), MUSTARD, 6)
    form(a, P, SHAWL, 40, pat, seed=10, light=.8, rim=.5)


SCARF = [(620, 560), (548, 566), (470, 600), (380, 640), (292, 636), (198, 590)]


def scarf_tail(a, pose=None):
    """The long end of it. The game bends this strip along a simulated chain."""
    S = spline((pose or {}).get("scarf", SCARF), False); w = [40, 58, 78, 92, 96, 86]; P = stroke_poly(S, w)
    n = normals(S); u = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), w)[:, None]; k0 = int(len(S) * .88)

    def pat(l, f):
        for o in (-.20, .10, .30): l.brush(S + n * u * o, [3, 9, 12, 7], (74, 14, 16), .55, blur=3)
        for o in (-.30, -.04, .20): l.brush(S + n * u * o, [2, 6, 8, 5], (236, 104, 62), .5, blur=3)
        for o in (-.44, .44): l.line(S + n * u * o, MUSTARD, 6.5)
        for o in (-.335, .335): dots_on(l, S[:k0] + (n * u * o)[:k0], 23, 4.6, CREAM, np.random.default_rng(3))
        m = n[k0]; tt = (S[-1] - S[k0]) / np.linalg.norm(S[-1] - S[k0])
        for o, c, q in ((0, MUSTARD, 8), (13, CREAM, 5), (25, MUSTARD, 8)): l.brush(np.array([S[k0] + tt * o - m * 50, S[k0] + tt * o + m * 50]), [q, q], c)
    form(a, P, SHAWL, 36, pat, seed=11, light=.78, rim=.45, ink=5)
    e, t = S[-1], S[-1] - S[-6]; t = t / np.linalg.norm(t); m = np.array([-t[1], t[0]])
    for k in range(6):
        o = e + m * (k - 2.5) * 14; q = o + t * (25 + 5 * (k % 2)); a.brush(np.array([o, q]), [10, 8], INK)
        if a.mode != "ink": a.brush(np.array([o, q]), [6, 4.5], MUSTARD)
        a.dot(*q, 6, INK)
        if a.mode != "ink": a.dot(*q, 3.9, CREAM)


def basket(a, pose=None):
    """The old pack basket at the new size: open rim, woven blocks, a band of white teeth, leaves in it."""
    R = np.array([(548 + 64 * math.cos(q), 622 + 15 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 40, endpoint=False)]); form(a, R, mix(BARK, INK, .3), 12, seed=1, light=.3)
    if a.mode != "ink":
        m, a.mode = a.mode, None
        for x, y, L, g, c1, c2 in ((516, 626, 84, 122, LEAF, MUSTARD), (544, 628, 106, 98, MOSS, LEAF), (572, 626, 84, 62, LEAF, OCHRE)): leaf(a, x, y, L, -g, c1, c2, seed=x, ink=3.6)
        a.mode = m
    P = spline([(484, 620, 1), (508, 634), (548, 640), (590, 636), (612, 622, 1), (616, 690), (602, 768), (572, 796), (528, 793), (500, 762), (486, 690)])

    def pat(l, f):
        for r, y in enumerate(range(640, 806, 21)):
            for k, x in enumerate(range(474, 632, 24)):
                up = (r + k) % 2; l.c.save(); l.c.translate(x + 8, y + 6 - ((x - 548) / 66) ** 2 * 6); l.c.rotate(-(x - 548) * .07); q = skia.Rect.MakeLTRB(-12.4, -9.2, 12.4, 9.2)
                l.c.drawRoundRect(q, 6, 6, paint(CANE if up else mix(OCHRE, BARK, .36))); l.c.drawLine(-8, -3, 8, -3, paint(mix(IVORY, CANE, .3) if up else mix(OCHRE, BARK, .12), .8, stroke=2.4)); l.c.drawRoundRect(q, 6, 6, paint(INK, .85, stroke=2.4)); l.c.restore()
        T, B = [(478, 694), (548, 710), (622, 694)], [(480, 728), (548, 746), (620, 728)]
        loft(T, B, [(0, 1, RED, "tri", CREAM, 19)], 1)(l, f)
        for q in (T, B): l.line(spline(q, False), INK, 4)
    form(a, P, mix(OCHRE, BARK, .5), 58, pat, seed=12, light=.85)
    if a.mode != "ink": F = R[np.linspace(0, 2 * math.pi, 40, endpoint=False) < math.pi + .05]; a.brush(F, [20, 24, 20], INK); a.brush(F, [13, 17, 13], OCHRE); dashes_on(a, F, 12, 12, 4, RUST, np.random.default_rng(2), 60)


# ------------------------------------------------------------------ head

def bun(a, pose=None):
    """A high knot, a red tie, and the hair that got away from it."""
    for P, w in (([(596, 300), (556, 332), (532, 388)], [15, 11, 2]), ([(612, 314), (582, 362), (576, 420)], [13, 9, 2])):
        q = spline(P, False)
        if a.mode == "ink": a.brush(q, [w[0] + 8, w[1] + 8, 7], INK)
        else: a.brush(q, w, HAIR); a.brush(q, [2, 2.6, 1], mix(HAIR, OCHRE, .45), .8)

    def pat(l, f):
        for k in range(5): r = 46 - k * 9.5; l.line(np.array([(576 + r * math.cos(q), 248 + r * math.sin(q)) for q in np.linspace(.4 + k * .5, 5.2 + k * .5, 34)]), mix(HAIR, OCHRE, .50), 2.8, .85)
        l.brush(spline([(566, 204), (598, 204), (616, 224)], False), [2, 8, 2], mix(HAIR, IVORY, .42), .55, blur=2)
    form(a, spline([(620, 288), (576, 306), (538, 290), (520, 248), (536, 206), (578, 189), (618, 204), (634, 244)]), HAIR, 44, pat, seed=13, light=.7, rim=.6)
    whole(a, spline([(606, 200), (630, 196), (650, 226), (648, 268), (626, 292), (608, 268)]), SHAWL, 16, lambda l, f: [l.brush(spline([(600, y), (628, y - 5), (656, y - 1)], False), [5, 6, 5], MUSTARD) for y in (224, 258)], seed=2, rim=.5, ink=4.2)


EXPRESSIONS = {"neutral": dict(eye=1.0, look=(0, 0), brow=(0, 0), mouth="soft"), "curious": dict(eye=1.14, look=(2, -2), brow=(6, 1), mouth="open"), "determined": dict(eye=.78, look=(1, 0), brow=(-4, -5), mouth="firm"),
               "joyful": dict(eye=0, look=(0, 0), brow=(5, 1), mouth="smile", glad=True), "worried": dict(eye=1.10, look=(1, 1), brow=(3, 6), mouth="open"), "sad": dict(eye=.60, look=(0, 4), brow=(0, 6), mouth="down"),
               "effort": dict(eye=.45, look=(1, 1), brow=(-5, -4), mouth="firm"), "resting": dict(eye=0, look=(0, 0), brow=(0, 1), mouth="soft")}


def head(a, pose=None):
    e = EXPRESSIONS[(pose or {}).get("face", "neutral")]
    def flesh(l, f):
        l.dot(738, 410, 24, TERRA, .55, blur=10); l.brush(spline([(752, 366), (740, 384), (738, 402)], False), [2, 8, 2], SKIN_D, .28, blur=4)
        l.brush(spline([(778, 372), (786, 386)], False), [3, 5], GLOW, .5, blur=2); l.brush(spline([(700, 452), (734, 468), (768, 458)], False), [4, 13, 4], SKIN_D, .55, blur=5)
    form(a, spline([(752, 268), (768, 300), (772, 330), (769, 345), (782, 368), (791, 384), (787, 393), (776, 397), (781, 407), (779, 416), (774, 420), (777, 430), (770, 440), (768, 456), (750, 470), (722, 470), (690, 454), (664, 424), (654, 380), (660, 310), (700, 262)]), SKIN, 60, flesh, seed=14, light=.56, rim=.4, wash=.04)

    def strands(l, f):
        for k in range(10): q = k / 9; l.line(spline([(754 - 80 * q, 272 + 128 * q ** 1.15), (694 - 44 * q, 244 + 92 * q), (618, 258 + 26 * q)], False), mix(HAIR, OCHRE, .30 + .34 * (k % 3 == 1)), 2.5, .85)
        l.brush(spline([(722, 240), (680, 232), (634, 256)], False), [2, 9, 2], mix(HAIR, IVORY, .42), .6, blur=2)
    form(a, spline([(758, 276, 1), (742, 288), (716, 302), (696, 330), (690, 368), (680, 396), (668, 412, 1), (640, 424), (618, 396), (600, 344), (602, 286), (632, 240), (684, 220), (734, 236)]), HAIR, 50, strands, seed=15, light=.62, rim=.6)
    if a.mode == "ink": a.c.drawCircle(682, 424, 13, paint(INK, stroke=12)); return
    a.brush(spline([(758, 276), (716, 302), (696, 330), (690, 368), (680, 396)], False), [3, 4, 4, 3], INK)
    for P, w in (([(748, 262), (770, 282), (775, 310)], [6, 4, 1]), ([(672, 404), (663, 438), (670, 468)], [6, 4, 1])): a.brush(spline(P, False), w, HAIR)
    whole(a, spline([(674, 358), (694, 352), (704, 370), (698, 394), (682, 404), (672, 386)]), SKIN, 12, lambda l, f: l.brush(spline([(682, 366), (693, 370), (689, 386)], False), [2, 3.6, 1.6], mix(SKIN, RUST, .6)), seed=16, ink=3.8, light=.5)
    a.c.drawCircle(682, 424, 13, paint(INK, stroke=9.5)); a.c.drawCircle(682, 424, 13, paint(MUSTARD, stroke=5.4))
    lift, tilt = e["brow"]; a.brush(spline([(712, 318 - lift + tilt), (738, 305 - lift), (766, 311 - lift - tilt * .7)], False), [3, 9.5, 4.5], HAIR)
    o = e["eye"]; cx, cy = 744, 349
    if o > .05:
        r = lambda P: [(p[0], cy + (p[1] - cy) * o, *p[2:]) for p in P]; O = spline(r([(717, 352, 1), (731, 335), (749, 331), (764, 340), (767, 354), (750, 367), (731, 365)])); dx, dy = e["look"]
        whole(a, O, (0xFA, 0xF2, 0xDC), 10, lambda l, f: (l.dot(748 + dx, 349 + dy, 14.5, (0x4A, 0x26, 0x14)), l.dot(748 + dx, 349 + dy, 8.6, INK), l.dot(753 + dx, 343.5 + dy, 4.4, (255, 250, 235)), l.dot(743 + dx, 355 + dy, 2.2, OCHRE)), light=.2, ink=2.4, rim=0, wash=.01, seed=1)
        a.brush(spline(r([(711, 356), (730, 334), (749, 329), (769, 340)]), False), [2, 6.4, 7.4, 3.6], INK); a.brush(spline(r([(718, 354), (732, 367), (750, 369), (766, 357)]), False), [1.4, 2.6, 3, 1.4], INK)
    elif e.get("glad"): a.brush(spline([(714, 360), (732, 342), (750, 340), (768, 354)], False), [2.6, 7, 7, 3], INK)
    else: a.brush(spline([(714, 348), (734, 360), (752, 361), (767, 352)], False), [2.6, 6, 6, 3], INK)
    a.brush(spline([(784, 393), (776, 391), (773, 385)], False), [1.4, 3.2, 1.4], RUST)
    M = {"soft": [(777, 418), (765, 420), (754, 413)], "firm": [(777, 419), (765, 420), (754, 420)], "down": [(777, 419), (765, 420), (754, 427)], "smile": [(778, 416), (763, 422), (746, 405)], "open": [(778, 416), (767, 416), (757, 412)]}[e["mouth"]]; a.brush(spline(M, False), [4.4, 4.6, 1.6], RUST)
    if e["mouth"] == "open": whole(a, spline([(779, 416), (767, 415), (760, 420), (767, 431), (778, 428)]), (0x5A, 0x1C, 0x18), 6, ink=2.6, rim=0)


# ------------------------------------------------------------------ arms, stick

SH, EL, HAND = (650, 596), (664, 768), (800, 838); FSH, FEL, FHAND = (698, 596), (714, 768), (730, 930); GRIP = (836, 848); X_FAR = 46


def arm(a, sh, el, hand, far, seg):
    t = _t(far); v = np.subtract(el, sh); n = np.array([-v[1], v[0]]) / np.linalg.norm(v)
    if seg == "upper":
        form(a, capsule(spline([sh, ((sh[0] + el[0]) / 2 - 2, (sh[1] + el[1]) / 2), el], False), [46, 44, 40]), t(SKIN), 21, seed=17, light=.62)
        m = np.add(sh, v * .58); P = spline([tuple(np.add(sh, n * 33)), tuple(np.subtract(sh, v * .18)), tuple(np.subtract(sh, n * 33)), (*(m - n * 36), 1), (*(m + n * 34), 1)])
        spots = scatter(30, lambda l, x, y, g: l.dot(x, y, 4.6, t(CREAM), .95), 9, 1); hem = loft([tuple(sh + n * 38), tuple(sh - n * 38)], [tuple(m + n * 37), tuple(m - n * 38)], [(.60, .68, t(MUSTARD), None, 0, 0), (.68, .90, t(RUST), "dots", t(CREAM), 6), (.90, 1.04, t(MUSTARD), None, 0, 0)])
        (form if a.mode == "ink" else whole)(a, P, t(CLOTH), 30, many(spots, hem), seed=18, light=.74, rim=.45); return
    v = np.subtract(hand, el); u = v / np.linalg.norm(v); n = np.array([-u[1], u[0]]); h = np.asarray(hand, float)
    form(a, capsule(spline([el, np.add(el, v * .5) - n * 2, hand], False), [40, 38, 28]), t(SKIN), 19, seed=19, light=.62)
    if a.mode != "ink":
        for k, c in ((.70, MUSTARD), (.84, RED)): q = np.add(el, v * k); B = spline([tuple(q - n * 17), tuple(q + u * 4), tuple(q + n * 17)], False); a.line(B, INK, 11.5); a.line(B, t(c), 7)
    if far: form(a, spline([tuple(h - n * 13), tuple(h + u * 24 - n * 17), tuple(h + u * 50 - n * 8), tuple(h + u * 48 + n * 9), tuple(h + u * 18 + n * 16), tuple(h + n * 13)]), t(SKIN), 14, seed=21); return
    form(a, spline([tuple(h - u * 8 - n * 16), tuple(h + u * 22 - n * 24), tuple(h + u * 48 - n * 19), tuple(h + u * 55 + n * 3), tuple(h + u * 45 + n * 24), tuple(h + u * 14 + n * 22), tuple(h - u * 8 + n * 14)]), SKIN, 19, seed=20, light=.6)
    if a.mode == "ink": return
    for k in (-8, 4, 15): a.brush(spline([tuple(h + u * 24 + n * k), tuple(h + u * 38 + n * (k + 1)), tuple(h + u * 51 + n * k)], False), [1.6, 3.2, 2.4], RUST)
    whole(a, spline([tuple(h + u * 2 - n * 18), tuple(h + u * 26 - n * 31), tuple(h + u * 41 - n * 28), tuple(h + u * 35 - n * 18), tuple(h + u * 15 - n * 10)]), SKIN, 9, ink=3.6, seed=3)


def staff(a, pose=None):
    """The bend and the knob of a found branch, painted red and gold: rings, dots, a band where she holds it."""
    S = spline([(856, 372), (838, 470), (850, 600), (836, 760), (838, 900), (824, 1180), (816, 1488)], False)

    def pat(l, f):
        dots_on(l, S, 27, 4.6, OCHRE, np.random.default_rng(1))
        for t0, t1, c in ((.055, .095, MUSTARD), (.115, .14, CREAM), (.38, .44, RED), (.44, .455, MUSTARD), (.88, .93, MUSTARD)): i, j = int(t0 * len(S)), max(int(t1 * len(S)), int(t0 * len(S)) + 2); l.brush(S[i:j], [34, 34], c)
    form(a, stroke_poly(S, [22, 26, 25, 26, 25, 23, 17]), mix(RUST, WOOD, .35), 13, pat, seed=22, light=.85, rim=.5)
    K = spline([(836, 404), (832, 366), (856, 340), (888, 352), (894, 386), (874, 411), (852, 417)])
    form(a, K, RUST, 32, rings([(11, OCHRE, "dots", RUST, 4.4), (5, INK, None, 0, 0), (30, RED, None, 0, 0)]), seed=23, light=.75, rim=.55)


JOINTS = {
    "root": (None, (668, 850)), "thigh_near": ("root", (646, 856)), "shin_near": ("thigh_near", (654, 1146)), "foot_near": ("shin_near", (642, 1424)),
    "thigh_far": ("root", (692, 856)), "shin_far": ("thigh_far", (700, 1146)), "foot_far": ("shin_far", (688, 1424)),
    "spine": ("root", (668, 806)), "skirt": ("root", (668, 806)), "basket": ("spine", (604, 630)), "scarf": ("spine", (620, 560)), "neck": ("spine", (662, 552)), "head": ("neck", (672, 506)), "bun": ("head", (622, 278)),
    "arm_near": ("spine", SH), "forearm_near": ("arm_near", EL), "staff": ("forearm_near", GRIP), "arm_far": ("spine", FSH), "forearm_far": ("arm_far", FEL)}
_f = lambda fn, *k: (lambda a, p: fn(a, *k))
_low = lambda fn, y=28: (lambda a, p: (a.c.save(), a.c.translate(0, y), fn(a, p), a.c.restore()))
GROUPS = [
    [("arm_far", _f(arm, FSH, FEL, FHAND, True, "upper")), ("forearm_far", _f(arm, FSH, FEL, FHAND, True, "fore"))],
    [("thigh_far", _f(thigh, True, X_FAR)), ("shin_far", _f(shin, True, X_FAR)), ("foot_far", _f(foot, True, X_FAR))],
    [("basket", basket)], [("scarf", lambda a, p: scarf_tail(a, p))],
    [("thigh_near", _f(thigh, False)), ("shin_near", _f(shin, False)), ("foot_near", _f(foot, False))],
    [("spine", torso)], [("skirt", skirt)], [("neck", neck)], [("spine", wrap)], [("bun", _low(bun))], [("head", _low(head))], [("staff", staff)],
    [("forearm_near", _f(arm, SH, EL, HAND, False, "fore")), ("arm_near", _f(arm, SH, EL, HAND, False, "upper"))]]


def draw(face="neutral"):
    a = Art(W, H)
    for g in GROUPS:
        for m in ("ink", "fill"):
            for _, fn in g: a.mode = m; a.c.save(); fn(a, {"face": face}); a.c.restore()
    a.mode = None; return a


if __name__ == "__main__":
    F = sys.argv[2:] or ["neutral"]; out = Art(W * len(F), H); out.c.drawPaint(paint((128, 134, 118)))
    for i, f in enumerate(F): out.over(draw(f), i * W)
    out.save(sys.argv[1], scale=.55 if len(F) < 3 else .3)
