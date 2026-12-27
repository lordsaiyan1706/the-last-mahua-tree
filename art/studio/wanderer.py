"""
The Traveller, second design (docs/characters/TRAVELLER.md). A real girl of about twelve in handloom cotton, barefoot, with a stick she
found and a basket she wove; the one red thing in the forest is her shawl. No ink line: flat, soft forms, lit by the engine.

Same interface as traveller.py, so the same puppet moves her. Side view, facing right; the sole line is y = 1492.
    python3 art/studio/wanderer.py out.png [expression ...]      a look at her;  export_puppet.py cuts her for the game
"""
import math, sys
import numpy as np
import skia
from kit import Art, spline, stroke_poly, capsule, resample, normals, mix, paint, to_path, col
W, H, FEET = 1300, 1600, 1492
SKIN = (128, 82, 57); SKIN_D = (84, 54, 42); HAIR = (30, 24, 24); SHAWL = (134, 46, 36); SHAWL_D = (86, 31, 29); ASH = (74, 78, 78); ASH_D = (44, 48, 52); OCHRE = (122, 100, 70); OCHRE_D = (76, 62, 46); CANE = (128, 98, 60); STICK = (74, 56, 42); CREAM = (214, 200, 168); INK = (20, 17, 18)


def form(a, P, c, dark=None, soft=26, light=.30, seed=0, edge=True):
    """A flat shape with one soft turn of light: brighter to the upper right, darker to the lower left, a little weave in it."""
    P = np.asarray(P, float)[:, :2]; dark = dark or mix(c, (18, 16, 24), .45)
    if a.mode == "ink": a.fill(P, dark); return
    x0, y0 = P.min(0); x1, y1 = P.max(0); p = to_path(P); a.fill(P, c); a.c.save(); a.c.clipPath(p, True)
    g = skia.GradientShader.MakeLinear([(float(x1), float(y0)), (float(x0), float(y1))], [col(mix(c, (255, 226, 176), light), .9), col(c, 0.0), col(dark, .95)], [0.0, .42, 1.0]); q = skia.Paint(AntiAlias=True, Shader=g); a.c.drawPaint(q)
    if edge: a.line(np.r_[P, P[:1]], dark, soft * .55, .38, closed=True, blur=soft * .36)
    r = np.random.default_rng(seed + 3)
    for _ in range(int((x1 - x0) * (y1 - y0) / 900)): x, y = r.uniform(x0, x1), r.uniform(y0, y1); a.brush(np.array([[x, y], [x + r.normal(0, 3), y + r.uniform(8, 20)]]), [1.6, .6], mix(c, (240, 220, 180) if r.random() < .5 else dark, .5), .22)
    a.c.restore()


def fold(a, P, w, c, k=.5):
    if a.mode != "ink": a.brush(spline(P, False), w, c, k, blur=2.2)


def _far(c, far): return mix(c, (40, 44, 52), .42) if far else c


# ------------------------------------------------------------------ legs

def thigh(a, far, x=0): form(a, capsule(spline([(646 + x, 850), (650 + x, 990), (654 + x, 1150)], False), [98, 86, 62]), _far(ASH_D, far), seed=1)


def shin(a, far, x=0):
    q = lambda P: [(p[0] + x, *p[1:]) for p in P]
    form(a, spline(q([(623, 1140), (617, 1196), (622, 1262), (630, 1338), (629, 1430), (656, 1434), (660, 1340), (676, 1240), (684, 1180), (680, 1138), (652, 1112)])), _far(SKIN, far), seed=2, light=.22)
    form(a, spline(q([(620, 1130), (616, 1190), (622, 1236, 1), (650, 1243), (678, 1232, 1), (686, 1180), (682, 1132), (652, 1106)])), _far(ASH_D, far), seed=3)       # the end of her leggings, below the knee


def foot(a, far, x=0):
    q = lambda P: [(p[0] + x, *p[1:]) for p in P]
    form(a, spline(q([(626, 1406), (616, 1448), (614, 1478), (628, 1491), (664, 1489), (692, 1491), (722, 1491), (731, 1481), (717, 1468), (692, 1453), (674, 1432), (660, 1404)])), _far(SKIN, far), soft=16, seed=4, light=.2)
    if a.mode != "ink": S = spline(q([(626, 1412), (644, 1420), (662, 1410)]), False); a.line(S, _far((168, 160, 142), far), 5)                                           # one thin anklet


# ------------------------------------------------------------------ body

def torso(a, pose=None):
    form(a, spline([(618, 566), (660, 548), (706, 560), (728, 612), (728, 690), (716, 770), (722, 822, 1), (616, 822, 1), (612, 760), (602, 690), (600, 616)]), ASH, seed=5)
    fold(a, [(690, 600), (676, 690), (690, 800)], [2, 7, 3], ASH_D); fold(a, [(640, 640), (636, 720), (650, 806)], [2, 6, 2], ASH_D, .4)
    if a.mode != "ink": S = spline([(626, 570), (668, 640), (704, 730), (700, 800)], False); a.brush(S, [15, 17, 17, 13], mix(CANE, INK, .35)); a.brush(S, [9, 11, 11, 8], CANE, .9)        # the basket's one strap


def skirt(a, pose=None):
    """A length of cotton wrapped and tucked, to just above the knee."""
    form(a, spline([(612, 800, 1), (668, 812), (726, 800, 1), (752, 900), (776, 1040, 1), (716, 1058), (650, 1050), (582, 1062), (548, 1036, 1), (586, 900)]), OCHRE, OCHRE_D, seed=6)
    if a.mode == "ink": return
    P = spline([(612, 800, 1), (668, 812), (726, 800, 1), (752, 900), (776, 1040, 1), (716, 1058), (650, 1050), (582, 1062), (548, 1036, 1), (586, 900)]); a.c.save(); a.c.clipPath(to_path(P), True)
    lo = lambda d: spline([(540, 1036 - d), (582, 1062 - d), (650, 1050 - d), (716, 1058 - d), (786, 1040 - d)], False)
    a.line(lo(18), SHAWL_D, 15); a.line(lo(33), CREAM, 2.4, .75)
    for i, (x, y) in enumerate(resample(lo(44), 17)): a.brush(np.array([[x, y - 4], [x + 5, y + 4]]) if i % 2 else np.array([[x + 5, y - 4], [x, y + 4]]), [2.6, 2.6], CREAM, .7)                 # a woven edge: small strokes, nothing more
    for x0, x1 in ((640, 606), (668, 662), (700, 730)): a.brush(spline([(x0, 812), ((x0 + x1) / 2, 930), (x1, 1056)], False), [2, 7, 11], OCHRE_D, .42, blur=3)
    a.c.restore(); form(a, stroke_poly(spline([(606, 806), (668, 820), (732, 806)], False), [26, 28, 26]), SHAWL_D, soft=8, seed=7); form(a, stroke_poly(spline([(700, 816), (716, 860), (712, 912)], False), [16, 20, 15]), SHAWL_D, soft=8, seed=8)


def neck(a, pose=None): form(a, capsule(spline([(672, 462), (664, 510), (660, 566)], False), [58, 52, 60]), SKIN_D, soft=14, seed=9, light=.1)


def wrap(a, pose=None):
    """The shawl round her shoulders, thrown loose: high at the nape, a deep fold in front."""
    form(a, spline([(604, 520), (640, 536), (690, 520), (722, 540), (746, 590), (738, 640), (700, 668), (650, 650), (606, 640), (584, 600), (586, 548)]), SHAWL, SHAWL_D, seed=10)
    fold(a, [(612, 540), (664, 574), (726, 566)], [3, 9, 2], SHAWL_D, .75); fold(a, [(596, 582), (650, 618), (732, 610)], [2, 10, 3], SHAWL_D, .65); fold(a, [(640, 556), (690, 566), (728, 556)], [1, 4, 1], (206, 98, 70), .5)


SCARF = [(620, 560), (548, 566), (470, 600), (380, 640), (292, 636), (198, 590)]


def scarf_tail(a, pose=None):
    """The long end of it. The game bends this strip along a simulated chain."""
    S = spline((pose or {}).get("scarf", SCARF), False); w = [40, 58, 78, 92, 96, 86]; P = stroke_poly(S, w); form(a, P, SHAWL, SHAWL_D, seed=11)
    if a.mode == "ink": return
    n = normals(S); u = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, 6), w)[:, None]
    for o in (-.22, .06, .27): a.brush(S + n * u * o, [2, 7, 9, 5], SHAWL_D, .5, blur=2)
    for o in (-.45, .45): a.line(S + n * u * o, CREAM, 2.6, .55)
    e, t = S[-1], S[-1] - S[-6]; t = t / np.linalg.norm(t); m = np.array([-t[1], t[0]]); k0 = int(len(S) * .90)
    for o in (0, 12): a.brush(np.array([S[k0] + t * o - m * 41, S[k0] + t * o + m * 41]), [4, 4], CREAM, .7)
    for k in range(9): a.brush(np.array([e + m * (k - 4) * 9.5, e + m * (k - 4) * 9.5 + t * (22 + 5 * (k % 2))]), [4.4, 2.6], SHAWL_D)


def basket(a, pose=None):
    """Small, round, woven; two sprigs of leaf in it."""
    if a.mode != "ink":
        for x, y, L, g in ((520, 612, 62, 112), (548, 610, 78, 78), (572, 612, 54, 52)): g = math.radians(g); e = (x + L * math.cos(g), y - L * math.sin(g)); a.fill(spline([(x, y), ((x + e[0]) / 2 - 13 * math.sin(g), (y + e[1]) / 2 - 13 * math.cos(g)), e, ((x + e[0]) / 2 + 13 * math.sin(g), (y + e[1]) / 2 + 13 * math.cos(g))]), (62, 74, 46))
    P = spline([(488, 618, 1), (540, 630), (606, 616, 1), (612, 690), (600, 768), (570, 794), (528, 790), (502, 760), (488, 690)]); form(a, P, CANE, (66, 48, 34), seed=12)
    if a.mode == "ink": return
    a.c.save(); a.c.clipPath(to_path(P), True)
    for r, y in enumerate(range(636, 800, 15)):
        for k, x in enumerate(range(482, 620, 17)): a.brush(np.array([[x + 8 * (r % 2), y + 3], [x + 8 * (r % 2) + 10, y]]), [5.5, 5.5], mix(CANE, (228, 196, 140), .30) if (r + k) % 2 else (84, 62, 42), .7)
    a.c.restore(); a.brush(spline([(484, 616), (544, 632), (610, 614)], False), [13, 15, 13], (72, 54, 38)); a.brush(spline([(486, 613), (544, 628), (608, 611)], False), [5, 7, 5], mix(CANE, CREAM, .25), .8)


# ------------------------------------------------------------------ head

def bun(a, pose=None):
    """An untidy knot tied with a strip of the shawl, and the hair that got away from it."""
    if a.mode != "ink":
        for P, w in (([(604, 300), (556, 332), (530, 392)], [9, 6, 1]), ([(612, 318), (580, 366), (572, 432)], [9, 6, 1]), ([(592, 262), (536, 258), (500, 288)], [6, 4, 1]), ([(576, 216), (548, 190), (536, 160)], [5, 3, 1])): a.brush(spline(P, False), w, HAIR)
    form(a, spline([(616, 286), (576, 304), (540, 288), (524, 248), (540, 208), (580, 192), (616, 206), (630, 244)]), HAIR, (12, 10, 12), soft=14, seed=13, light=.16)
    if a.mode != "ink":
        for k in range(4): a.brush(np.array([(578 + (40 - k * 9) * math.cos(t), 248 + (42 - k * 9) * math.sin(t)) for t in np.linspace(.6 + k * .7, 4.6 + k * .7, 22)]), [1.4, 2.6, 1.2], (78, 62, 52), .6)
        a.brush(spline([(606, 200), (632, 238), (622, 292)], False), [12, 15, 12], SHAWL)


EXPRESSIONS = {"neutral": dict(eye=1.0, look=(0, 0), brow=(0, 0), mouth="soft"), "curious": dict(eye=1.14, look=(2, -2), brow=(6, 1), mouth="open"), "determined": dict(eye=.78, look=(1, 0), brow=(-4, -5), mouth="firm"),
               "joyful": dict(eye=.62, look=(0, 0), brow=(4, 1), mouth="smile"), "worried": dict(eye=1.10, look=(1, 1), brow=(3, 6), mouth="open"), "sad": dict(eye=.60, look=(0, 4), brow=(0, 6), mouth="down"),
               "effort": dict(eye=.45, look=(1, 1), brow=(-5, -4), mouth="firm"), "resting": dict(eye=0, look=(0, 0), brow=(0, 1), mouth="soft")}


def head(a, pose=None):
    e = EXPRESSIONS[(pose or {}).get("face", "neutral")]
    form(a, spline([(752, 268), (768, 300), (772, 330), (769, 345), (782, 368), (791, 384), (787, 393), (776, 397), (781, 407), (779, 416), (774, 420), (777, 430), (770, 440), (768, 456), (750, 470), (722, 470), (690, 454), (664, 424), (654, 380), (660, 310), (700, 262)]), SKIN, SKIN_D, soft=18, seed=14, light=.26)
    if a.mode != "ink":
        a.dot(742, 412, 17, (164, 82, 58), .30, blur=9); a.brush(spline([(768, 352), (756, 360), (750, 372)], False), [1, 5, 1], SKIN_D, .35, blur=2)
    form(a, spline([(758, 276, 1), (742, 288), (716, 302), (696, 330), (690, 368), (680, 396), (668, 412, 1), (640, 424), (618, 396), (600, 344), (602, 286), (632, 240), (684, 220), (734, 236)]), HAIR, (12, 10, 12), soft=16, seed=15, light=.18)
    if a.mode == "ink": return
    for k in range(9): t = k / 8; a.brush(spline([(752 - 78 * t, 274 + 116 * t ** 1.2), (690 - 40 * t, 248 + 88 * t), (618, 262 + 24 * t)], False), [.8, 2.2, 1], (74, 58, 50), .5)
    for P, w in (([(748, 262), (770, 282), (776, 312)], [5, 4, 1]), ([(738, 262), (752, 292), (750, 322)], [4, 3, .8]), ([(672, 404), (664, 438), (672, 470)], [5, 4, 1])): a.brush(spline(P, False), w, HAIR)                       # loose hair at brow and nape
    form(a, spline([(676, 360), (694, 354), (702, 370), (696, 392), (682, 400), (674, 384)]), SKIN, SKIN_D, soft=7, seed=16, light=.12); a.dot(684, 404, 4.2, (170, 140, 82))                                                          # ear, one small stud
    lift, tilt = e["brow"]; a.brush(spline([(720, 324 - lift + tilt), (742, 314 - lift), (765, 320 - lift - tilt * .6)], False), [2, 6.4, 2.6], HAIR, .95)
    o = e["eye"]; cx, cy = 747, 348
    if o > .05:
        P = spline([(727, cy + 4, 1), (738, cy - 9 * o), (753, cy - 10 * o), (765, cy, 1), (755, cy + 9 * o), (738, cy + 9 * o)]); a.fill(P, (226, 214, 194)); a.c.save(); a.c.clipPath(to_path(P), True); dx, dy = e["look"]; a.dot(752 + dx, cy + dy, 9.4, (46, 27, 20)); a.dot(752 + dx, cy + dy, 5.0, INK); a.dot(755.5 + dx, cy - 4 + dy, 2.4, (250, 244, 228)); a.brush(np.array([(722, cy - 9 * o), (768, cy - 9 * o)]), [7, 7], INK, .35, blur=2); a.c.restore()
        a.brush(spline([(723, cy + 4), (738, cy - 10 * o), (754, cy - 11 * o), (768, cy - 1)], False), [1.5, 4.6, 4.8, 2.4], INK)
    else: a.brush(spline([(725, cy), (744, cy + 8), (766, cy + 3)], False), [1.5, 4.2, 2.4], INK)
    a.brush(spline([(783, 392), (775, 390), (772, 384)], False), [1, 2.6, 1], (74, 40, 32), .8)
    M = {"soft": [(777, 418), (766, 419), (757, 415)], "firm": [(777, 419), (766, 420), (756, 421)], "down": [(777, 419), (766, 420), (756, 426)], "smile": [(778, 417), (764, 420), (750, 408)], "open": [(778, 416), (768, 417), (760, 414)]}[e["mouth"]]; a.brush(spline(M, False), [3.4, 3.2, 1], (92, 40, 34))
    if e["mouth"] == "open": a.fill(spline([(779, 416), (768, 416), (763, 420), (769, 428), (778, 426)]), (62, 24, 24))


# ------------------------------------------------------------------ arms, stick

SH, EL, HAND = (650, 596), (664, 768), (800, 838); FSH, FEL, FHAND = (698, 596), (714, 768), (730, 930); GRIP = (836, 848); X_FAR = 46


def arm(a, sh, el, hand, far, seg):
    v = np.subtract(el, sh); n = np.array([-v[1], v[0]]) / np.linalg.norm(v)
    if seg == "upper":
        form(a, capsule(spline([sh, ((sh[0] + el[0]) / 2 - 2, (sh[1] + el[1]) / 2), el], False), [44, 42, 37]), _far(SKIN, far), soft=12, seed=17, light=.2)
        m = np.add(sh, v * .60); form(a, spline([tuple(np.add(sh, n * 30)), tuple(np.subtract(sh, v * .16)), tuple(np.subtract(sh, n * 30)), (*(m - n * 30), 1), (*(m + n * 28), 1)]), _far(ASH, far), soft=14, seed=18); return
    v = np.subtract(hand, el); u = v / np.linalg.norm(v); n = np.array([-u[1], u[0]]); h = np.asarray(hand, float)
    form(a, capsule(spline([el, np.add(el, v * .5) - n * 2, hand], False), [37, 35, 25]), _far(SKIN, far), soft=11, seed=19, light=.2)
    if a.mode != "ink": q = np.add(el, v * .86); a.line(np.array([q - n * 14, q + n * 14]), _far(SHAWL_D, far), 6); a.line(np.array([q - n * 14 - u * 8, q + n * 14 - u * 8]), _far((176, 166, 142), far), 3)       # a thread, a bangle
    if not far: form(a, spline([tuple(h - u * 6 - n * 14), tuple(h + u * 22 - n * 21), tuple(h + u * 46 - n * 17), tuple(h + u * 52 + n * 2), tuple(h + u * 42 + n * 20), tuple(h + u * 14 + n * 19), tuple(h - u * 6 + n * 12)]), SKIN, soft=9, seed=20, light=.2)
    if not far and a.mode != "ink": [a.brush(np.array([h + u * 24 + n * k, h + u * 48 + n * k]), [1.5, 2.4], SKIN_D, .6) for k in (-7, 2, 10)]
    if far: form(a, spline([tuple(h - n * 11), tuple(h + u * 24 - n * 15), tuple(h + u * 52 - n * 6), tuple(h + u * 50 + n * 7), tuple(h + u * 20 + n * 14), tuple(h + n * 11)]), _far(SKIN, True), soft=9, seed=21, light=.1)


def staff(a, pose=None):
    """A stick with a bend in it and a knob where a branch was. A twist of the shawl keeps her grip."""
    S = spline([(856, 372), (838, 470), (850, 600), (836, 760), (838, 900), (824, 1180), (816, 1488)], False); form(a, stroke_poly(S, [18, 22, 21, 22, 21, 19, 13]), STICK, (36, 28, 26), soft=8, seed=22, light=.34)
    form(a, spline([(838, 402), (836, 366), (858, 344), (884, 356), (888, 386), (870, 408), (852, 414)]), STICK, (36, 28, 26), soft=10, seed=23, light=.36)
    if a.mode != "ink":
        for y in range(812, 884, 10): a.brush(np.array([[826, y], [850, y - 5]]), [7, 7], SHAWL_D if (y // 10) % 2 else SHAWL)
        a.brush(spline([(846, 880), (858, 912), (850, 946)], False), [6, 5, 2], SHAWL)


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
