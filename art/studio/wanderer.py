"""
The Traveller, fifth painting (docs/characters/TRAVELLER.md): the concept of heroine.py brought into the game. Head, bun, tie and basket are
the concept's own drawing at half its size; body, limbs, shawl and staff keep the puppet's shapes and are painted with the same brushes.

Same joints as before, so the same puppet moves her. Side view, facing right; the sole line is y = 1492.
    python3 art/studio/wanderer.py out.png [expression ...]      a look at her;  export_puppet.py cuts her for the game
"""
import sys
from gouache import *
import heroine as Q_
W, H, FEET = 1300, 1600, 1492
SKIN = (226, 126, 58); HAIR = (38, 20, 13); DRESS = (204, 36, 22); SHAWL = (222, 40, 26); PINK = (246, 196, 158); STRAP = (84, 62, 32); LEATHER = (112, 70, 38); STRAW = (232, 176, 102); WOOD = (98, 46, 26); LEGS = (86, 50, 32); GOLDEN = (236, 176, 62)


RAMP = {SKIN: Q_.SKIN, DRESS: Q_.RED, SHAWL: Q_.RED, STRAP: Q_.STRAP, LEATHER: Q_.STRAP, STRAW: Q_.STRAW, WOOD: Q_.WOOD, LEGS: [(34, 18, 11), (60, 34, 20), (92, 54, 31), (128, 78, 44), (190, 122, 66)]}


def gouache(a, P, c, vol, pat=None, soft=False, along=None, size=1.0, rim=.8, contour=3.2, seed=0, expose=0.0, **_):
    """One form with the brushes of the concept. c: a colour of this file, or five mixed colours. Under limbs that share a joint lies a dark shape."""
    P = np.asarray(P, float)[:, :2]
    if a.mode == "ink": a.fill(P, UMBER); a.line(P, UMBER, 2.6, closed=True); return
    C = RAMP.get(tuple(c)) if not isinstance(c, list) else c
    if C is None: k = np.array(c, float); C = [tuple(k * .34), tuple(k * .62), tuple(k), tuple(np.minimum(255, k * 1.24)), tuple(np.minimum(255, k * 1.5 + 30))]
    s = Q_.Study.on(a, seed=seed); s.form(P, C, vol, (lambda m: pat(m, None)) if pat else None, along=along, soft=soft, size=.72 * size, expose=expose, rim=min(1, rim + .1), rimw=1.15, contour=.55 if contour else 0, patch=.12 if soft else .85, edge=.7)


def varnish(a):
    """The warm glaze that goes over the finished paint, as on the concept."""
    p = a.px[..., :3].astype(np.float32); al = np.maximum(a.px[..., 3:4].astype(np.float32), 1); v = np.clip(p / al, 0, 1); v = v * 1.13; v = np.clip(v, 0, 1); v = v * v * (3 - 2 * v) * .42 + v * .58; a.px[..., :3] = np.clip(v * np.array([1.0, .99, .97]) * al, 0, a.px[..., 3:4]).astype(np.uint8); return a


def _far(C): return [tuple(int(v) for v in np.array(c) * np.array([.60, .56, .60]) + np.array([12, 9, 9])) for c in C]


def _t(far): return (lambda c: _far(RAMP[tuple(c)]) if tuple(c) in RAMP else mix(c, (58, 36, 28), .46)) if far else (lambda c: c)
WRAP = (244, 200, 138); RAMP[WRAP] = [(120, 74, 50), (176, 122, 78), (224, 172, 114), (246, 204, 142), (255, 230, 174)]
def _one(c): return c[2] if isinstance(c, list) else c
_dabs = paint_dabs
def paint_dabs(a, line, w, c, *k, **q): _dabs(a, line, w, _one(c), *k, **q)
def _q(P, x): return [(p[0] + x, *p[1:]) for p in P]


def over(a, *args, **k):
    """A form that lies on another one of the same part."""
    if a.mode == "ink": return
    gouache(a, *args, **k)


# ------------------------------------------------------------------ legs

def thigh(a, far, x=0): gouache(a, capsule(spline([(646 + x, 850), (650 + x, 990), (654 + x, 1150)], False), [100, 90, 68]), _t(far)(LEGS), 44, seed=1, along=86, rim=-.1, contour=0)


def shin(a, far, x=0):
    t = _t(far)
    gouache(a, spline(_q([(623, 1140), (614, 1196), (619, 1262), (630, 1338), (629, 1430), (658, 1434), (662, 1340), (678, 1240), (686, 1180), (680, 1138), (652, 1112)], x)), t(SKIN), 30, seed=2, soft=True)
    gouache(a, spline(_q([(617, 1130), (611, 1190), (614, 1268, 1), (648, 1277), (684, 1266, 1), (689, 1180), (684, 1132), (652, 1104)], x)), t(LEGS), 36, seed=3, along=86, rim=-.1, contour=0)
    if a.mode != "ink": paint_dabs(a, spline(_q([(616, 1254), (648, 1263), (682, 1252)], x), False), 9, t(PINK), 2); [gouache(a, _q([(619 + (y - 1290) * .07, y - 9), (646, y - 2), (674 - (y - 1290) * .13, y - 10), (674 - (y - 1290) * .13, y + 8), (646, y + 16), (619 + (y - 1290) * .07, y + 9)], x), t(c), 10, size=.6, rim=.5, contour=0, seed=y) for y, c in ((1290, WRAP), (1308, DRESS), (1326, WRAP), (1344, DRESS), (1362, WRAP))]


def foot(a, far, x=0):
    t = _t(far); gouache(a, spline(_q([(626, 1406), (616, 1448), (612, 1478), (626, 1491), (664, 1490), (692, 1491), (724, 1491), (735, 1480), (719, 1466), (692, 1451), (674, 1432), (660, 1404)], x)), t(SKIN), 22, seed=4, soft=True)
    if a.mode == "ink": return
    for k in range(3): a.brush(np.array(_q([(714 - k * 11, 1471 - k * 2), (710 - k * 11, 1484)], x)), [1.6, 3], UMBER, .7)
    for y, c in ((1404, UMBER), (1412, PINK), (1421, UMBER)): paint_dabs(a, spline(_q([(626, y), (644, y + 7), (663, y - 1)], x), False), 8, t(c), y)


# ------------------------------------------------------------------ dress, basket, shawl

def torso(a, pose=None):
    def pat(l, f):
        lozenges(l, spline([(640, 742), (690, 748), (746, 738)], False), 19, 15, PINK, 3, 1); paint_dabs(l, spline([(640, 726), (690, 731), (746, 722)], False), 6, PINK, 4)
    gouache(a, spline([(612, 566), (660, 546), (712, 560), (740, 616), (742, 690), (732, 760), (730, 826, 1), (610, 826, 1), (604, 760), (594, 690), (593, 616)]), DRESS, 66, pat, seed=5)
    over(a, stroke_poly(spline([(618, 566), (674, 612), (708, 690), (690, 772), (628, 812)], False), [26, 28, 28, 27, 22]), STRAP, 14, seed=6, along=60, size=.8, rim=.5)


def skirt(a, pose=None):
    P = spline([(604, 802, 1), (668, 814), (734, 802, 1), (774, 910), (814, 1040, 1), (730, 1070), (650, 1060), (574, 1072), (510, 1036, 1), (562, 910)]); lo = lambda d, k=1.0: spline([(510 + 50 * (1 - k), 1038 - d), (576, 1070 - d), (650, 1059 - d), (728, 1068 - d), (814 - 40 * (1 - k), 1040 - d)], False)

    def pat(l, f):
        for x0, x1 in ((624, 566), (652, 632), (688, 706), (716, 764)): l.brush(spline([(x0, 816), ((x0 + x1) / 2, 930), (x1, 1070)], False), [3, 12, 24], (96, 14, 14), .50, blur=2)
        lozenges(l, lo(128, .5), 23, 22, PINK, 5); paint_dabs(l, lo(74, .8), 9, PINK, 6, .05); lozenges(l, lo(47), 27, 24, PINK, 7, 1); paint_dabs(l, lo(22), 9, PINK, 8, .05)
    gouache(a, P, DRESS, 80, pat, seed=7, along=88, size=1.1)
    over(a, stroke_poly(spline([(604, 818), (574, 890), (548, 990)], False), [22, 30, 36]), LEATHER, 14, seed=8, along=106, size=.9, rim=.5)                                         # the end of the belt, hanging behind
    B = spline([(600, 806), (668, 821), (738, 805)], False); over(a, stroke_poly(B, [36, 38, 36]), LEATHER, 18, lambda l, f: paint_dabs(l, spline([(604, 806), (668, 821), (734, 805)], False), 14, STRAW, 9, .12), seed=9, along=4, size=.8)


def neck(a, pose=None): gouache(a, capsule(spline([(674, 452), (666, 505), (660, 566)], False), [66, 58, 64]), mix(SKIN, UMBER, .28), 30, seed=10, soft=True, rim=.5)


def wrap(a, pose=None):
    P = spline([(586, 530), (636, 516), (696, 510), (740, 530), (762, 574), (756, 612), (728, 626), (682, 610), (628, 602), (582, 598), (570, 560)])

    def pat(l, f):
        for F, w in (([(584, 566), (654, 566), (742, 598)], [5, 15, 6]), ([(640, 536), (708, 548), (750, 596)], [3, 11, 4])): l.brush(spline(F, False), w, (112, 14, 16), .8, blur=2)
        for F, w in (([(590, 542), (660, 548), (744, 592)], [4, 12, 4]), ([(590, 586), (664, 586), (736, 614)], [3, 10, 4])): l.brush(spline(F, False), w, (238, 84, 48), .75, blur=2)
    gouache(a, P, SHAWL, 38, pat, seed=11, along=22)


SCARF = [(620, 560), (548, 566), (470, 600), (380, 640), (292, 636), (198, 590)]


def scarf_tail(a, pose=None):
    """Two long ends that part near the tip. The game bends this strip along a simulated chain."""
    S = spline((pose or {}).get("scarf", SCARF), False); N = normals(S); L = len(S); T = np.linspace(0, 1, L)

    def band(o0, o1, w, stop, c, seed, bright):
        k = int(L * stop); o = np.interp(T, [0, .45, 1], [o0 * .3, o0, o1])[:k, None]; C = S[:k] + N[:k] * o; ww = np.interp(np.linspace(0, 1, 6), np.linspace(0, 1, len(w)), w); P = stroke_poly(C, ww); e, tt = C[-1], C[-1] - C[-6]; tt = tt / np.linalg.norm(tt); m = np.array([-tt[1], tt[0]])
        for i in range(8):
            q = e + m * (i - 3.5) * ww[-1] / 8.2; a.brush(np.array([q - tt * 4, q + tt * (23 + 6 * (i % 2)) + m * 2]), [9, 5] if a.mode == "ink" else [7, 4], UMBER if a.mode == "ink" else mix(_one(c), (240, 90, 50), .35 * (i % 2)))

        def pat(l, f):
            n = normals(C); u = np.interp(np.linspace(0, 1, k), np.linspace(0, 1, 6), ww)[:, None]
            for v, cc, z in ((.22, (118, 14, 16), 1), (-.10, (120, 16, 16), .8), (-.30, (240, 92, 52), .8), (.05, (236, 84, 48), .8)): l.brush(C + n * u * v, [3, 12 * z, 16 * z, 9], cc, .62 * bright, blur=2)
            for d, ww_, g in ((.80, 7, .3), (.845, 9, 0), (.90, 9, 0)): i = int(k * d); paint_dabs(l, np.array([C[i] - n[i] * ww[-1] * .55, C[i] + n[i] * ww[-1] * .55]), ww_, PINK, seed + int(d * 100), g)
        gouache(a, P, c, 34, pat, seed=seed, along=math.degrees(math.atan2(*(S[L // 2 + 3] - S[L // 2 - 3])[::-1])), rim=.9)
    band(14, 26, [34, 50, 58, 56], .84, [tuple(int(v * .72) for v in c) for c in Q_.RED], 12, .8); band(-8, -22, [40, 60, 72, 66], 1.0, SHAWL, 13, 1)


def basket(a, pose=None):
    if a.mode != "ink": Q_.basket(Q_.Study.on(a, -450, -276, .5, .8, 40))


# ------------------------------------------------------------------ head: the concept's, at half its size

_HEAD = (-369.0, -428.0, .5, .85)                    # where the concept's sheet lies under the puppet, and its scale


def bun(a, pose=None):
    if a.mode != "ink": Q_.head_bun(Q_.Study.on(a, *_HEAD, 50))


EXPRESSIONS = {"neutral": dict(eye=1.0, look=(0, 0), brow=(0, 0), mouth="soft"), "curious": dict(eye=1.14, look=(2, -2), brow=(6, 1), mouth="open"), "determined": dict(eye=.78, look=(1, 0), brow=(-4, -5), mouth="firm"),
               "joyful": dict(eye=0, look=(0, 0), brow=(5, 1), mouth="smile", glad=True), "worried": dict(eye=1.10, look=(1, 1), brow=(3, 6), mouth="open"), "sad": dict(eye=.60, look=(0, 4), brow=(0, 6), mouth="down"),
               "effort": dict(eye=.45, look=(1, 1), brow=(-5, -4), mouth="firm"), "resting": dict(eye=0, look=(0, 0), brow=(0, 1), mouth="soft")}


def head(a, pose=None):
    if a.mode == "ink": return
    e = EXPRESSIONS[(pose or {}).get("face", "neutral")]; s = Q_.Study.on(a, *_HEAD, 60); Q_.head_face(s, "ahead", e["mouth"], e); Q_.head_tie(s)


# ------------------------------------------------------------------ arms, stick

SH, EL, HAND = (650, 596), (664, 768), (800, 838); FSH, FEL, FHAND = (698, 596), (714, 768), (730, 930); GRIP = (836, 848); X_FAR = 46


def arm(a, sh, el, hand, far, seg):
    t = _t(far); v = np.subtract(el, sh); n = np.array([-v[1], v[0]]) / np.linalg.norm(v)
    if seg == "upper":
        gouache(a, capsule(spline([sh, ((sh[0] + el[0]) / 2 - 2, (sh[1] + el[1]) / 2), el], False), [50, 47, 43]), t(SKIN), 23, seed=20, soft=True)
        m = np.add(sh, v * .56); P = spline([tuple(np.add(sh, n * 36)), tuple(np.subtract(sh, v * .19)), tuple(np.subtract(sh, n * 36)), (*(m - n * 41), 1), (*(m + n * 39), 1)]); at = lambda k, w=44: spline([tuple(sh + v * k + n * w), tuple(sh + v * (k + .03)), tuple(sh + v * k - n * w)], False)

        def pat(l, f): lozenges(l, at(.335), 15, 15, t(PINK), 21, 1); l.line(at(.475), _one(t(STRAP)), 25); [l.dot(x, y, 4.4, t(PINK)) for x, y in resample(at(.475), 14)]
        gouache(a, P, t(DRESS), 34, pat, seed=21, along=80); return
    v = np.subtract(hand, el); u = v / np.linalg.norm(v); n = np.array([-u[1], u[0]]); h = np.asarray(hand, float)
    gouache(a, capsule(spline([el, np.add(el, v * .5) - n * 2, hand], False), [43, 40, 30]), t(SKIN), 20, seed=22, soft=True)
    if a.mode != "ink":
        for i, k in enumerate((.50, .575, .65, .725, .80)): q = np.add(el, v * k); w = 20 - i * 1.2; paint_dabs(a, spline([tuple(q - n * w), tuple(q + u * 4), tuple(q + n * w)], False), 11.5, t(LEATHER if i % 2 == 0 else PINK), i)
    if far: gouache(a, spline([tuple(h - n * 13), tuple(h + u * 24 - n * 17), tuple(h + u * 50 - n * 8), tuple(h + u * 48 + n * 9), tuple(h + u * 18 + n * 16), tuple(h + n * 13)]), t(SKIN), 14, seed=23, soft=True); return
    gouache(a, spline([tuple(h - u * 8 - n * 17), tuple(h + u * 22 - n * 26), tuple(h + u * 50 - n * 21), tuple(h + u * 57 + n * 3), tuple(h + u * 47 + n * 26), tuple(h + u * 14 + n * 23), tuple(h - u * 8 + n * 15)]), SKIN, 20, seed=24, soft=True)
    if a.mode == "ink": return
    for k in (-9, 4, 16): a.brush(spline([tuple(h + u * 25 + n * k), tuple(h + u * 40 + n * (k + 1)), tuple(h + u * 53 + n * k)], False), [1.6, 3, 2.2], UMBER, .75)
    over(a, spline([tuple(h + u * 2 - n * 19), tuple(h + u * 26 - n * 33), tuple(h + u * 42 - n * 30), tuple(h + u * 36 - n * 19), tuple(h + u * 15 - n * 11)]), SKIN, 9, seed=25, soft=True, contour=2.2)


def staff(a, pose=None):
    """Dark wood with facets where a knife went, a collar, and a round knob."""
    S = spline([(852, 396), (846, 600), (838, 860), (816, 1488)], False)
    gouache(a, stroke_poly(S, [23, 26, 27, 22]), WOOD, 14, seed=26, along=92, dabs=1.6, size=.9, rim=1)
    gouache(a, stroke_poly(np.array([(836, 414), (868, 416)]), [20, 20]), LEATHER, 9, seed=27, rim=.8)
    gouache(a, np.array([(853 + 37 * math.cos(q), 372 + 36 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 40, endpoint=False)]), (128, 66, 36), 36, seed=28, dabs=1.7, size=1.05, rim=1)


JOINTS = {
    "root": (None, (668, 850)), "thigh_near": ("root", (646, 856)), "shin_near": ("thigh_near", (654, 1146)), "foot_near": ("shin_near", (642, 1424)),
    "thigh_far": ("root", (692, 856)), "shin_far": ("thigh_far", (700, 1146)), "foot_far": ("shin_far", (688, 1424)),
    "spine": ("root", (668, 806)), "skirt": ("root", (668, 806)), "basket": ("spine", (604, 630)), "scarf": ("spine", (620, 560)), "neck": ("spine", (662, 552)), "head": ("neck", (672, 506)), "bun": ("head", (512, 378)),
    "arm_near": ("spine", SH), "forearm_near": ("arm_near", EL), "staff": ("forearm_near", GRIP), "arm_far": ("spine", FSH), "forearm_far": ("arm_far", FEL)}
_f = lambda fn, *k: (lambda a, p: fn(a, *k))
_low = lambda fn, y=48: (lambda a, p: (a.c.save(), a.c.translate(0, y), fn(a, p), a.c.restore()))
GROUPS = [
    [("arm_far", _f(arm, FSH, FEL, FHAND, True, "upper")), ("forearm_far", _f(arm, FSH, FEL, FHAND, True, "fore"))],
    [("thigh_far", _f(thigh, True, X_FAR)), ("shin_far", _f(shin, True, X_FAR)), ("foot_far", _f(foot, True, X_FAR))],
    [("basket", basket)], [("scarf", lambda a, p: scarf_tail(a, p))],
    [("thigh_near", _f(thigh, False)), ("shin_near", _f(shin, False)), ("foot_near", _f(foot, False))],
    [("spine", torso)], [("skirt", skirt)], [("neck", neck)], [("spine", wrap)], [("bun", bun)], [("head", head)], [("staff", staff)],
    [("forearm_near", _f(arm, SH, EL, HAND, False, "fore")), ("arm_near", _f(arm, SH, EL, HAND, False, "upper"))]]


def draw(face="neutral"):
    a = Art(W, H)
    for g in GROUPS:
        for m in ("ink", "fill"):
            for _, fn in g: a.mode = m; a.c.save(); fn(a, {"face": face}); a.c.restore()
    a.mode = None; return varnish(a)


if __name__ == "__main__":
    F = sys.argv[2:] or ["neutral"]; out = Art(W * len(F), H); out.c.drawPaint(paint((150, 118, 62)))
    for i, f in enumerate(F): out.over(draw(f), i * W)
    out.save(sys.argv[1], scale=.55 if len(F) < 3 else .3)
