"""
Baghdev, tiger guardian. CONCEPT PROPOSAL: every design choice here is for the project lead's review.

Side view facing right, in parts. A real tiger's build and stillness come first (long back,
heavy shoulder, low head, level gaze); pattern lives between the stripes, so from far away he
is a tiger and up close he is a painting. Closed mouth, no bared teeth, no ornaments,
no halo or ritual marks.
"""
import sys
from kit import *
from kit import _jit
from rig import Rig

W, H, FEET = 2300, 1350, 1236
COAT = (0xD0, 0x76, 0x2A)
PALE = (0xF3, 0xE2, 0xBC)

def stripe(l, pts, w, c=INK):
    """Tapered brush stripe with a thin echo line beside it."""
    S = spline(pts, False)
    l.brush(S, [w * .12, w * .8, w, w * .7, w * .1], c)


def coat(stripes, gap=17, size=4.6, seed=0, dark=1.0, zones=()):
    """Stripes first, then rows of dots and fine lines that echo each stripe across the gap between them."""
    def fn(l, f):
        rng = np.random.default_rng(seed)
        t = lambda c: mix(c, TEAL, 1 - dark)
        # distance to the nearest stripe drives the infill, so rows flow around them
        m = Art(f.w, f.h); m.c.translate(-f.x, -f.y)
        for p, w in stripes:
            stripe(m, p, w, (255, 255, 255))
        for z in zones:
            m.fill(np.asarray(z[0]), (255, 255, 255))
        occupied = m.px[..., 3] > 100
        d = np.minimum(ndi.distance_transform_edt(~occupied), 400)
        g = ndi.gaussian_filter(d, 3)
        inside = ndi.distance_transform_edt(f.mask > .5)
        lev = [(gap * .80, "line", t(RED), 4.2), (gap * 1.75, "dots", t(CREAM), size), (gap * 2.75, "line", t(MUSTARD), 4.0), (gap * 3.7, "dots", t(RED), size * .85)]
        for v, kind, c, s in lev:
            for q in measure.find_contours(g, v):
                if len(q) < 26: continue
                q = ndi.gaussian_filter1d(q, 3, axis=0, mode="nearest")
                keep = inside[np.clip(q[:, 0].astype(int), 0, f.h - 1), np.clip(q[:, 1].astype(int), 0, f.w - 1)] > 14
                for run in np.split(np.arange(len(q)), np.where(np.diff(keep.astype(int)))[0] + 1):
                    if not keep[run[0]] or len(run) < 16: continue
                    line = np.c_[q[run, 1] + f.x, q[run, 0] + f.y]
                    if kind == "dots": dots_on(l, line, s * 3.3, s, c, rng, .95)
                    else: l.line(line, c, s, .8)
        for p, w in stripes:
            stripe(l, p, w, t(INK))
    return fn


def countershade(poly, amount=.95, blur=26):
    """Pale underside."""
    return lambda l, f: l.fill(np.asarray(poly, float), PALE, amount, blur=blur)


def tint(far):
    return (lambda c: mix(c, TEAL, .44)) if far else (lambda c: c)


TAIL = [(476, 500), (374, 548), (290, 664), (250, 812), (206, 940), (124, 1000), (62, 948)]


def tail(art, pose=None):
    """Six bones. Thick at the root, one slow S, tip just off the ground: weight without tension."""
    S = spline((pose or {}).get("tail", TAIL), False)
    n = normals(S)

    def pat(l, f):
        N = len(S)
        for k, u in enumerate(np.linspace(.10, .82, 8)):
            i = int(u * N); w = 24 - 5 * u
            r = lambda j: np.array([S[j] - n[j] * 62, S[min(j + 2, N - 1)], S[j] + n[j] * 62])
            l.brush(spline(r(i), False), [w * .8, w * 1.2, w * .8], INK)
            if k < 7: dots_on(l, r(int((u + .052) * N))[[0, 2]], 18, 5.6, CREAM if k % 2 else RED, np.random.default_rng(k))
        l.brush(S[int(N * .90):], [80, 80], INK)
    shape(art, capsule(S, [104, 84, 70, 62, 58, 56, 46]), COAT, pat, volume=36, light=.7, ink=6, seed=4, rim=.4)


def edge(art, pts, w=7):
    """An inner contour that fades out at both ends: describes a muscle without cutting it off from the body."""
    if art.mode != "ink": art.brush(spline(pts, False), [1, w * .7, w, w * .8, 1], INK, .9)


def paw(art, x, y, far, toe=0):
    t = tint(far)
    P = spline([(x - 60, y - 58), (x - 74, y - 24), (x - 66, y), (x - 10, y + 5), (x + 70, y + 5), (x + 104, y - 8), (x + 104, y - 38), (x + 72, y - 60), (x + 30, y - 70), (x - 20, y - 72)])
    shape(art, P, t(mix(COAT, PALE, .5)), lambda l, f: l.fill(spline([(x - 90, y + 20), (x + 130, y + 20), (x + 120, y - 20), (x + 20, y - 26), (x - 80, y - 16)]), t(PALE), .9, blur=8), volume=34, light=.5, ink=6, seed=int(x) % 9, rim=.25)
    if art.mode != "ink":
        for k in (24, 54, 82): art.brush(spline([(x + k - 6, y - 46 + k * .14), (x + k + 7, y - 24), (x + k + 1, y + 2)], False), [3, 7, 4], INK)


def seg(art, P, stripes, far, seed, inner=None, gap=17, size=6.2, melt=()):
    t = tint(far)
    def pale(l, f):
        if inner: l.fill(spline(inner), t(PALE), .75, blur=14)
    shape(art, P, t(COAT), many(pale, coat(stripes, gap, size, seed, .56 if far else 1)), volume=62, light=.55, ink=6, seed=seed, rim=.3, melt=melt)


# ---- hind leg: thigh, shank, hock-to-paw, paw
def thigh(art, far):
    P = spline([(470, 560), (500, 470), (590, 430), (700, 474), (762, 590), (752, 720), (704, 822), (640, 872), (560, 850), (492, 770), (458, 664)])
    seg(art, P, [([(520, 548), (604, 520), (690, 562)], 28), ([(494, 640), (596, 610), (706, 664)], 31), ([(510, 736), (606, 706), (704, 756)], 29)], far, 5, gap=20, size=7, melt=(((620, 742), (590, 852)),) if far else (((620, 742), (590, 852)), ((610, 560), (650, 440))))
    edge(art, [(752, 580), (758, 660), (738, 744), (700, 806)], 6)


def shank(art, far):
    P = spline([(612, 724), (696, 740), (722, 800), (680, 868), (612, 922), (562, 980), (524, 1006), (466, 994), (448, 950), (470, 890), (512, 812), (552, 746)])
    seg(art, P, [([(532, 806), (606, 806), (680, 850)], 26), ([(486, 890), (550, 888), (612, 920)], 24)], far, 6, melt=(((548, 910), (506, 992)),))


def hock(art, far):
    """The cat's raised heel. A clear angle here is what separates a tiger's leg from a post."""
    P = spline([(452, 940), (474, 912), (520, 920), (552, 968), (560, 1040), (572, 1120), (588, 1186), (560, 1206), (512, 1206), (496, 1180), (494, 1110), (480, 1040), (460, 990)])
    seg(art, P, [([(474, 1010), (520, 1000), (566, 1018)], 20), ([(486, 1086), (530, 1076), (578, 1090)], 18)], far, 7, gap=15, size=5.4)


# ---- foreleg: shoulder blade, forearm, wrist-to-paw, paw
def shoulder(art, far):
    P = spline([(1196, 560), (1226, 430), (1310, 346), (1400, 350), (1476, 430), (1500, 550), (1480, 680), (1424, 780), (1350, 806), (1272, 776), (1212, 680)])
    seg(art, P, [([(1322, 388), (1272, 490), (1276, 604)], 29), ([(1410, 410), (1354, 516), (1354, 636)], 31), ([(1474, 514), (1428, 590), (1420, 700)], 27)], far, 9, gap=20, size=7, melt=(((1350, 690), (1354, 796)),) if far else (((1350, 690), (1354, 796)), ((1350, 470), (1350, 352))))
    edge(art, [(1204, 520), (1200, 600), (1222, 690), (1262, 750)], 6); edge(art, [(1494, 540), (1490, 620), (1464, 700)], 5)


def forearm(art, far):
    P = spline([(1290, 690), (1360, 676), (1432, 706), (1450, 790), (1438, 890), (1424, 990), (1422, 1050), (1390, 1072), (1346, 1068), (1326, 1040), (1322, 980), (1300, 890), (1274, 790)])
    seg(art, P, [([(1284, 800), (1360, 786), (1440, 820)], 25), ([(1306, 894), (1368, 880), (1432, 908)], 23), ([(1322, 984), (1374, 972), (1424, 994)], 20)], far, 8, melt=(((1376, 1000), (1376, 1066)),))


def wrist(art, far):
    P = spline([(1328, 1010), (1376, 996), (1424, 1014), (1428, 1080), (1424, 1150), (1430, 1196), (1396, 1208), (1346, 1206), (1330, 1180), (1334, 1110), (1322, 1060)])
    seg(art, P, [([(1332, 1076), (1378, 1066), (1424, 1082)], 18), ([(1336, 1142), (1380, 1134), (1424, 1146)], 16)], far, 3, gap=15, size=5.4)


def body(art, pose=None):
    P = spline([(456, 530), (490, 436), (600, 392), (760, 402), (930, 420), (1090, 396), (1220, 336), (1340, 308), (1470, 330), (1560, 420), (1570, 560), (1520, 690), (1420, 766), (1240, 806), (1040, 806), (870, 768), (740, 716), (600, 700), (500, 640)])
    st = [([(640, 398), (672, 500), (640, 600)], 28), ([(752, 402), (792, 530), (760, 670)], 33), ([(858, 414), (898, 560), (862, 724)], 35), ([(964, 420), (1006, 570), (974, 750)], 35), ([(1068, 402), (1104, 560), (1080, 764)], 34), ([(1166, 362), (1190, 540), (1178, 770)], 31)]
    under = spline([(560, 690), (740, 690), (900, 736), (1200, 768), (1430, 740), (1560, 620), (1640, 700), (1500, 870), (900, 870), (640, 820)])
    shape(art, P, COAT, many(countershade(under, 1, 20), coat(st, 21, 7.2, 1)), volume=130, light=.42, ink=6.5, seed=2, rim=.45)


def neck(art, pose=None):
    P = spline([(1316, 330), (1420, 294), (1560, 280), (1690, 330), (1730, 480), (1690, 640), (1590, 716), (1480, 740), (1400, 700), (1350, 560), (1310, 430)])
    ruff = spline([(1500, 760), (1620, 590), (1740, 480), (1780, 640), (1640, 780)])
    shape(art, P, COAT, many(countershade(ruff, 1, 16), coat([([(1418, 300), (1428, 430), (1480, 566)], 29), ([(1514, 288), (1528, 430), (1572, 580)], 31)], 20, 6.6, 3)), volume=110, light=.5, ink=6.5, seed=4, rim=.4, melt=(((1450, 520), (1350, 540)),))


def ear(art, x, y, s, far=False):
    P = spline([(x - 50 * s, y + 44 * s), (x - 56 * s, y - 20 * s), (x - 16 * s, y - 66 * s), (x + 34 * s, y - 50 * s), (x + 54 * s, y + 6 * s), (x + 46 * s, y + 48 * s)])
    shape(art, P, INK if not far else mix(COAT, TEAL, .4), None if far else (lambda l, f: (l.dot(x - 6 * s, y - 14 * s, 21 * s, PALE), l.dot(x - 6 * s, y - 14 * s, 9 * s, OCHRE), [l.dot(x - 6 * s + 31 * s * math.cos(a), y - 14 * s + 31 * s * math.sin(a), 3.4 * s, MUSTARD) for a in np.linspace(0, 6.28, 12, endpoint=False)])),
          volume=26, light=.5, ink=6, seed=3, rim=.4)


HEAD_AT, HEAD_TILT = (1600, 430), 9      # carried low and level: calm, not alert


# eye 0..1 opening, brow (px, + raised), ears (degrees, + back), look (px), mouth corner (px, + down)
EXPRESSIONS = {
    "calm": dict(eye=1, brow=0, ears=0, look=0, mouth=0),
    "watchful": dict(eye=1.14, brow=5, ears=-7, look=5, mouth=0),
    "listening": dict(eye=.92, brow=2, ears=30, look=-7, mouth=0),
    "gentle": dict(eye=.60, brow=6, ears=5, look=3, mouth=-7),
    "stern": dict(eye=.80, brow=-8, ears=-3, look=5, mouth=5),
    "weary": dict(eye=.40, brow=-2, ears=22, look=0, mouth=8),
    "slow blink": dict(eye=0, brow=1, ears=0, look=0, mouth=-3),
}


def head(art, pose=None):
    e = EXPRESSIONS[(pose or {}).get("face", "calm")]
    mode = art.mode
    if mode == "ink":                      # the head is one rigid piece: draw it once, in the fill pass
        art.mode = mode; return
    art.mode = None
    art.c.save()
    art.c.translate(-6, 52)
    art.c.rotate(HEAD_TILT, *HEAD_AT)
    art.c.save(); art.c.rotate(e["ears"], 1700, 306); ear(art, 1700, 266, .86, True); art.c.restore()
    F = spline([(1556, 330), (1600, 278), (1672, 250), (1744, 262), (1798, 304), (1838, 344), (1904, 388), (1958, 418), (1980, 446), (1976, 478), (1984, 516), (1966, 552), (1942, 582), (1900, 606), (1842, 606), (1790, 604),
                (1742, 650, 1), (1724, 616), (1676, 672, 1), (1662, 620), (1604, 662, 1), (1600, 602), (1540, 616, 1), (1552, 540), (1520, 500, 1), (1546, 440)])
    muzzle = spline([(1862, 446), (1916, 432), (1990, 470), (2000, 620), (1850, 624), (1800, 580), (1822, 500)])
    ruff = spline([(1540, 560), (1610, 520), (1690, 530), (1770, 520), (1800, 580), (1780, 640), (1680, 700), (1530, 660)])
    brow = spline([(1742, 342), (1776, 316), (1814, 330), (1836, 356), (1806, 358), (1772, 356)])
    under = spline([(1756, 420), (1800, 424), (1850, 436), (1836, 474), (1784, 486), (1744, 456)])

    def pat(l, f):
        for z in (muzzle, ruff, brow, under):
            l.fill(z, PALE, 1, blur=3)
            l.line(z, OCHRE, 3, .7, closed=True)
        rng = np.random.default_rng(6)
        for p, w in [([(1640, 250), (1664, 306), (1652, 372)], 21), ([(1692, 246), (1712, 300), (1702, 350)], 19), ([(1742, 258), (1756, 292), (1744, 326)], 15), ([(1780, 284), (1786, 302), (1778, 318)], 9),
                     ([(1584, 296), (1614, 352), (1606, 424)], 23), ([(1548, 400), (1600, 452), (1668, 440), (1722, 402)], 22), ([(1530, 486), (1604, 510), (1676, 490), (1726, 448)], 21),
                     ([(1552, 578), (1622, 566), (1690, 540), (1738, 502)], 20), ([(1620, 630), (1690, 596), (1752, 552)], 18), ([(1704, 640), (1752, 606), (1792, 580)], 13)]:
            stripe(l, p, w)
        for p, c, r in [([(1560, 440), (1604, 480), (1672, 466), (1722, 426)], CREAM, 4.6), ([(1548, 536), (1616, 538), (1682, 516), (1732, 476)], RED, 4.6), ([(1584, 604), (1650, 584), (1716, 550), (1752, 520)], RED, 4.2),
                        ([(1664, 254), (1688, 306), (1678, 360)], CREAM, 4), ([(1718, 256), (1734, 300), (1724, 338)], CREAM, 3.6), ([(1612, 268), (1640, 330), (1630, 400)], CREAM, 4.4),
                        ([(1814, 324), (1868, 374), (1942, 416)], CREAM, 4), ([(1838, 362), (1880, 396), (1924, 424)], RED, 3.6), ([(1762, 336), (1786, 328), (1816, 342)], RED, 3)]:
            dots_on(l, spline(p, False), r * 2.9, r, c, rng)
        for k in range(3):
            for j in range(4): l.dot(1876 + j * 19 - k * 4, 492 + k * 16 + j * 3, 3.6, INK)
    shape(art, F, COAT, pat, volume=95, light=.5, ink=6.5, seed=5, rim=.45)
    N = spline([(1930, 412), (1964, 418), (1988, 444), (1982, 474), (1956, 474), (1938, 448)])
    shape(art, N, TERRA, volume=20, light=.6, ink=5.5, seed=2, rim=.4)
    art.brush(spline([(1978, 468), (1978, 450), (1964, 444)], False), [2, 7, 3], INK)
    art.brush(spline([(1968, 476), (1962, 512), (1926, 536), (1874, 540), (1836, 554 + e["mouth"] * .6), (1816, 566 + e["mouth"])], False), [5, 7, 9, 7, 6, 2], INK)
    art.brush(spline([(1938, 560), (1910, 570), (1880, 566)], False), [1, 4, 1], INK, .6)
    o, br = e["eye"], e["brow"]
    if o > 0:
        q = lambda P: [(p[0], 402 + (p[1] - 402) * o, *p[2:]) for p in P]
        E = spline(q([(1760, 384, 1), (1784, 371), (1816, 378), (1846, 408, 1), (1814, 414), (1780, 406)]))
        x = 1808 + e["look"]
        shape(art, E, MUSTARD, lambda l, f: (l.dot(x, 391, 22, GLOW), l.dot(x, 391, 21, TERRA, 1, stroke=4), l.dot(x + 1, 391, 9.5, INK), l.dot(x + 7, 384, 4.5, (255, 250, 235))), volume=14, light=.2, ink=4.5, seed=1, wash=.02)
        art.brush(spline(q([(1764, 392), (1786, 411), (1818, 420), (1852, 412)]), False), [3, 7, 8, 6], INK)
        top = q([(1744, 384), (1778, 364), (1818, 370), (1858, 416)])
    else:
        top = [(1746, 392), (1782, 409), (1820, 414), (1858, 418)]
    art.brush(spline(top, False), [4, 16, 18, 10], INK)
    art.brush(spline([(1754, 352 - br * .6), (1788, 338 - br), (1828, 356 - br * 1.4)], False), [2, 9, 3], INK, .85)
    art.brush(spline([(1846, 408), (1872, 430), (1882, 458)], False), [12, 10, 2], INK)
    art.c.save(); art.c.rotate(e["ears"], 1606, 306); ear(art, 1606, 262, .98); art.c.restore()
    for a, L in ((-5, 120), (6, 140), (18, 124)):
        r = math.radians(a)
        art.brush(spline([(1906, 512 + a), (1906 + L * .5 * math.cos(r), 508 + a + L * .5 * math.sin(r)), (1906 + L * math.cos(r), 520 + a + L * math.sin(r))], False), [4, 3, 1], CREAM, .95)
    art.c.restore()
    art.mode = mode


JOINTS = {
    "root": (None, (960, 560)), "chest": ("root", (1040, 560)),
    "tail_base": ("root", (486, 500)),
    "thigh_near": ("root", (600, 560)), "shank_near": ("thigh_near", (640, 790)), "hock_near": ("shank_near", (506, 958)), "paw_near": ("hock_near", (540, 1190)),
    "thigh_far": ("root", (640, 560)), "shank_far": ("thigh_far", (680, 790)), "hock_far": ("shank_far", (546, 958)), "paw_far": ("hock_far", (580, 1190)),
    "shoulder_near": ("chest", (1330, 420)), "forearm_near": ("shoulder_near", (1356, 740)), "wrist_near": ("forearm_near", (1374, 1034)), "forepaw_near": ("wrist_near", (1384, 1190)),
    "shoulder_far": ("chest", (1370, 430)), "forearm_far": ("shoulder_far", (1396, 750)), "wrist_far": ("forearm_far", (1414, 1034)), "forepaw_far": ("wrist_far", (1424, 1190)),
    "neck": ("chest", (1430, 500)), "head": ("neck", (1590, 440)),
}


def _p(fn, far):
    return lambda a, p: (a.c.save(), a.c.translate(40 if far else 0, 0), fn(a, far), a.c.restore())


hindpaw, forepaw = (lambda a, far: paw(a, 540, 1231, far)), (lambda a, far: paw(a, 1384, 1231, far))
_leg = lambda s, far: ([("wrist_" + s, _p(wrist, far)), ("forearm_" + s, _p(forearm, far)), ("forepaw_" + s, _p(forepaw, far))], [("hock_" + s, _p(hock, far)), ("shank_" + s, _p(shank, far)), ("paw_" + s, _p(hindpaw, far))])
_ff, _hf = _leg("far", True); _fn, _hn = _leg("near", False)
GROUPS = [
    [("tail_base", lambda a, p: tail(a, p.get("cloth", {})))],
    _hf + [("thigh_far", _p(thigh, True))], _ff + [("shoulder_far", _p(shoulder, True))],
    # near legs, body, neck and shoulder share one ink line: the shoulder blade slides under one coat
    _hn[:1] + _hn[2:] + _fn[:1] + _fn[2:] + [("root", body), ("chest", neck), _hn[1], _fn[1], ("thigh_near", _p(thigh, False)), ("shoulder_near", _p(shoulder, False))],
    [("head", head)],
]
SOLES = [("paw_near", (480, 1236)), ("paw_near", (640, 1236)), ("paw_far", (520, 1236)), ("paw_far", (680, 1236)), ("forepaw_near", (1320, 1236)), ("forepaw_near", (1484, 1236)), ("forepaw_far", (1360, 1236)), ("forepaw_far", (1524, 1236))]
RIG = Rig(JOINTS, GROUPS, SOLES, FEET, (2700, 1560), (260, 160))
GROUND = 160 + FEET

POSES = {
    "test": {"thigh_near": -45, "shank_near": 62, "hock_near": -55, "paw_near": 40, "thigh_far": 45, "shank_far": -20, "hock_far": 20, "paw_far": 20, "shoulder_near": (-42, 14, -18), "forearm_near": 70, "wrist_near": 45, "forepaw_near": 20,
             "shoulder_far": (32, -6, 8), "forearm_far": -20, "neck": 14, "head": 14, "face": "slow blink"},
    # far legs offset forward and back: four legs always count as four
    "stand": {"thigh_far": -27, "shank_far": 14, "hock_far": 10, "paw_far": 3, "shoulder_far": 14, "forearm_far": 6, "wrist_far": -10, "forepaw_far": -10},
    "walk": {"thigh_near": 13, "shank_near": 8, "hock_near": -12, "paw_near": 2, "thigh_far": -28, "shank_far": 14, "hock_far": 6, "paw_far": 6,
             "shoulder_near": (-14, 4, -14), "forearm_near": -12, "wrist_near": 14, "forepaw_near": 10, "shoulder_far": (15, -4, 6), "forearm_far": 8, "wrist_far": 4, "forepaw_far": -20,
             "neck": 3, "head": 2, "tail_base": 2, "cloth": {"tail": [(476, 500), (366, 540), (268, 636), (206, 770), (134, 868), (40, 880), (-20, 806)]}},
    "stride": {"root": -3, "thigh_near": 40, "shank_near": -8, "hock_near": 4, "paw_near": 26, "thigh_far": 22, "shank_far": -2, "hock_far": 6, "paw_far": 30,
               "chest": 2, "shoulder_near": (-36, 12, -10), "forearm_near": -20, "wrist_near": 14, "forepaw_near": 24, "shoulder_far": (-56, 14, -4), "forearm_far": -10, "wrist_far": 16, "forepaw_far": 28,
               "air": 46, "neck": -4, "head": 6, "face": "watchful", "cloth": {"tail": [(476, 500), (360, 462), (240, 470), (130, 530), (20, 560), (-90, 522), (-150, 446)]}},
}


# ------------------------------------------------------------------ the other views
# Same landmarks as the profile: ear tip 244, shoulder 308, chin 712, elbow 740, wrist 1034, sole 1236.
VW, VH, CX = 1700, 1400, 850


def _mirror(P, c=CX):
    return [(2 * c - p[0], *p[1:]) for p in P]


def _pair(st, c=CX):
    return st + [(_mirror(p, c), w) for p, w in st]


def _front_paw(a, x, y, w, far=False, turn=0):
    t = tint(far)
    P = spline([(x - w * .46, y - 66), (x - w * .60, y - 24), (x - w * .52, y + 2), (x + turn * .4, y + 8), (x + w * .52 + turn, y + 2), (x + w * .62 + turn, y - 24), (x + w * .46 + turn * .5, y - 66), (x, y - 80)])
    shape(a, P, t(mix(COAT, PALE, .5)), lambda l, f: l.fill(spline([(x - w, y + 20), (x + w + turn, y + 20), (x + w + turn, y - 24), (x, y - 34), (x - w, y - 24)]), t(PALE), .9, blur=8), volume=34, light=.5, ink=6, seed=3, rim=.25)
    for k in (-.26, 0, .26): a.brush(spline([(x + k * w + turn * .7, y - 42), (x + k * w * 1.06 + turn * .9, y - 20), (x + k * w + turn * .8, y + 4)], False), [3, 7, 4], INK)


def _column(a, x, top, w0, w1, far, seed, turn=0, y=1236, n=6, paw_w=134, melt=False):
    """A leg seen end-on: slight swell at the elbow, narrow at the wrist."""
    y1 = y - 40
    P = spline([(x - w0 / 2, top), (x - w0 * .50, top + (y1 - top) * .30), (x - w1 * .52, top + (y1 - top) * .66), (x - w1 * .50, y1), (x + w1 * .50, y1), (x + w1 * .52, top + (y1 - top) * .66), (x + w0 * .50, top + (y1 - top) * .30), (x + w0 / 2, top)])
    st = []
    for k in range(n):
        yy = top + 60 + k * (y1 - top - 90) / max(1, n - 1); ww = w0 + (w1 - w0) * min(1, k / (n - 1) * 1.2)
        st.append(([(x - ww * .52, yy + 14), (x - ww * .10, yy - 8), (x + ww * .20, yy + 6)] if k % 2 else [(x + ww * .52, yy + 14), (x + ww * .10, yy - 8), (x - ww * .20, yy + 6)], 23 - k))
    seg(a, P, st, far, seed, gap=17, size=5.8, melt=(((x, top + 120), (x, top + 20)),) if melt else ())
    _front_paw(a, x, y, paw_w, far, turn)


def _ear_front(a, x, y, s, side, far=False):
    P = spline([(x - 60 * s, y + 52 * s), (x - 66 * s, y - 12 * s), (x - 26 * s, y - 64 * s), (x + 26 * s, y - 64 * s), (x + 66 * s, y - 12 * s), (x + 60 * s, y + 52 * s)])
    shape(a, P, INK, lambda l, f: (l.fill(spline([(x - 38 * s, y + 60 * s), (x - 42 * s, y - 6 * s), (x - 14 * s, y - 40 * s), (x + 16 * s, y - 40 * s), (x + 42 * s, y - 6 * s), (x + 38 * s, y + 60 * s)]), mix(COAT, PALE, .45)),
          [l.brush(np.array([[x + k * s, y + 50 * s], [x + k * 1.1 * s, y + 10 * s], [x + k * .9 * s, y - 14 * s]]), [7 * s, 6 * s, 1], CREAM) for k in (-22, -6, 10, 24)]), volume=26, light=.5, ink=6, seed=3, rim=.4)


def _cat_eye(a, x, y, w, side):
    """side: +1 when the outer corner is on the right. The inner corner sits lower: level, serious, never round."""
    q = lambda P: [(x + p[0] * w * side, y + p[1] * w, *p[2:]) for p in P]
    shape(a, spline(q([(-.52, .20, 1), (-.20, -.16), (.18, -.24), (.54, -.10, 1), (.22, .18), (-.16, .26)])), MUSTARD, lambda l, f: (l.dot(x, y, w * .26, GLOW), l.dot(x, y, w * .25, TERRA, 1, stroke=w * .05), l.dot(x, y, w * .115, INK), l.dot(x + w * .08, y - w * .09, w * .055, (255, 250, 235))), volume=14, light=.2, ink=4.5, seed=1, wash=.02)
    a.brush(spline(q([(-.66, .34), (-.22, -.20), (.18, -.30), (.68, -.10)]), False), [10, 19, 17, 5], INK)
    a.brush(spline(q([(-.52, .22), (-.14, .31), (.24, .23), (.54, -.06)]), False), [6, 8, 7, 3], INK)


def head_front(a):
    c = CX
    for s in (-1, 1): _ear_front(a, c + s * 134, 312, 1.0, s)
    F = [(c, 316), (c + 86, 322), (c + 150, 372), (c + 180, 450), (c + 194, 520), (c + 236, 566, 1), (c + 196, 588), (c + 214, 648, 1), (c + 164, 640), (c + 160, 696, 1), (c + 112, 676), (c + 66, 706), (c, 716)]
    P = spline(F + _mirror(F[1:-1])[::-1])

    def pat(l, f):
        for s in (-1, 1):
            m = lambda Q: spline([(c + s * x, *r) for x, *r in Q])
            for z in ([(6, 566), (62, 560), (104, 602), (98, 654), (50, 684), (6, 672)], [(108, 520), (150, 500), (206, 560), (230, 640), (160, 720), (106, 690)], [(34, 418), (66, 384), (112, 392), (124, 420), (84, 416)], [(42, 500), (84, 494), (112, 506), (92, 532), (56, 534)]):
                l.fill(m(z), PALE, 1, blur=3); l.line(m(z), OCHRE, 3, .7, closed=True)
        l.fill(spline([(c - 58, 672), (c + 58, 672), (c + 48, 724), (c - 48, 724)]), PALE, 1, blur=4)
        st = _pair([([(c + 16, 330), (c + 38, 352), (c + 30, 382)], 17), ([(c + 58, 326), (c + 84, 352), (c + 82, 384)], 19), ([(c + 104, 340), (c + 136, 376), (c + 138, 414)], 19), ([(c + 186, 452), (c + 154, 452), (c + 134, 474)], 20),
                    ([(c + 204, 528), (c + 164, 512), (c + 136, 522)], 20), ([(c + 218, 596), (c + 172, 568), (c + 136, 568)], 19), ([(c + 184, 664), (c + 150, 624), (c + 124, 612)], 17)])
        for p, w in st: stripe(l, p, w)
        rng = np.random.default_rng(6)
        for s in (-1, 1):
            m = lambda Q: spline([(c + s * x, y) for x, y in Q], False)
            for q, k, r in (([(196, 492), (160, 482), (134, 498)], CREAM, 4.6), ([(212, 566), (168, 540), (134, 546)], RED, 4.6), ([(206, 632), (164, 598), (128, 592)], RED, 4.4), ([(38, 330), (62, 354), (58, 388)], CREAM, 4), ([(20, 420), (24, 480), (30, 548)], CREAM, 4), ([(48, 404), (76, 396), (106, 408)], RED, 3.4)): dots_on(l, m(q), r * 2.9, r, k, rng)
            for k in range(3):
                for j in range(3): l.dot(c + s * (40 + j * 20 + k * 3), 612 + k * 17, 3.8, INK)
    shape(a, P, COAT, pat, volume=100, light=.42, ink=6.5, seed=5, rim=.45)
    N = spline([(c - 42, 556), (c, 546), (c + 42, 556), (c + 30, 586), (c, 602), (c - 30, 586)])
    shape(a, N, TERRA, volume=20, light=.6, ink=5.5, seed=2, rim=.4)
    for s in (-1, 1):
        a.brush(spline([(c + s * 32, 566), (c + s * 22, 578), (c + s * 12, 574)], False), [2, 7, 3], INK)
        a.brush(spline([(c, 602), (c + s * 6, 634), (c + s * 44, 656), (c + s * 80, 664)], False), [6, 7, 8, 2], INK)
        _cat_eye(a, c + s * 78, 462, 72, s)
        a.brush(spline([(c + s * 40, 484), (c + s * 32, 512), (c + s * 34, 544)], False), [10, 8, 2], INK)
        for g, L in ((-7, 128), (4, 146), (15, 130)):
            r = math.radians(g); a.brush(spline([(c + s * 66, 624 + g), (c + s * (66 + L * .5), 616 + g + L * .5 * math.sin(r)), (c + s * (66 + L), 630 + g + L * math.sin(r))], False), [4, 3, 1], CREAM, .95)


def view_front():
    a = Art(VW, VH); c = CX
    tail(a, {"tail": [(c + 120, 640), (c + 212, 760), (c + 250, 890), (c + 236, 1010), (c + 268, 1120), (c + 346, 1140), (c + 384, 1070)]})
    for s in (-1, 1): _column(a, c + s * 158, 720, 118, 88, True, 4, y=1206, n=5, paw_w=122)
    F = [(c, 300), (c + 100, 318), (c + 176, 400), (c + 206, 540), (c + 204, 680), (c + 176, 800), (c + 110, 852), (c, 866)]
    st = _pair([([(c + 196, 480), (c + 150, 560), (c + 128, 660)], 28), ([(c + 204, 610), (c + 150, 680), (c + 104, 730)], 28), ([(c + 188, 742), (c + 130, 780), (c + 74, 792)], 25)])
    for a.mode in ("ink", "fill"):
        shape(a, spline(F + _mirror(F[1:-1])[::-1]), COAT, many(countershade(spline([(c - 60, 640), (c + 60, 640), (c + 84, 780), (c + 60, 900), (c - 60, 900), (c - 84, 780)]), 1, 20), coat(st, 20, 6.6, 1)), volume=110, light=.5, ink=6.5, seed=2, rim=.4)
        for s in (-1, 1):
            if a.mode == "ink": _column_ink = capsule(np.array([[c + s * 116, 780], [c + s * 112, 1190]]), [142, 100]); a.fill(_column_ink, INK); a.line(_column_ink, INK, 9, closed=True)
            else: _column(a, c + s * 114, 640, 138, 98, False, 5 + s, melt=True)
    a.mode = None
    head_front(a)
    return a


def view_rear():
    a = Art(VW, VH); c = CX
    for s in (-1, 1): _column(a, c + s * 92, 760, 118, 92, True, 6, y=1206, n=5, paw_w=122)
    for s in (-1, 1):                                                               # the head beyond, ears from behind
        x = c + s * 116; ear(a, x, 316, 1.0)
    H = [(c, 306), (c + 92, 322), (c + 158, 400), (c + 178, 520), (c + 120, 600), (c, 620)]
    shape(a, spline(H + _mirror(H[1:-1])[::-1]), COAT, coat(_pair([([(c + 20, 320), (c + 50, 372), (c + 46, 440)], 24), ([(c + 84, 328), (c + 124, 390), (c + 122, 460)], 25)]), 18, 5.6, 3), volume=90, light=.5, ink=6.5, seed=4, rim=.4)
    B = [(c, 392), (c + 116, 402), (c + 194, 470), (c + 224, 590), (c + 226, 720), (c + 204, 850), (c + 176, 930), (c + 30, 930), (c + 12, 860), (c, 840)]
    st = _pair([([(c + 40, 404), (c + 106, 470), (c + 120, 560)], 29), ([(c + 216, 556), (c + 150, 600), (c + 96, 690)], 31), ([(c + 228, 680), (c + 160, 706), (c + 90, 790)], 30), ([(c + 212, 806), (c + 150, 816), (c + 80, 880)], 27)])
    for a.mode in ("ink", "fill"):
        if a.mode == "fill":
            for s in (-1, 1): _hind_rear(a, c + s * 122, s)
        else:
            for s in (-1, 1): _hind_rear(a, c + s * 122, s)
        shape(a, spline(B + _mirror(B[1:-1])[::-1]), COAT, many(countershade(spline([(c - 40, 700), (c + 40, 700), (c + 56, 860), (c + 40, 990), (c - 40, 990), (c - 56, 860)]), 1, 18), coat(st, 20, 7, 1)), volume=110, light=.55, ink=6.5, seed=2, rim=.4, melt=(((c, 800), (c, 926)),))
    a.mode = None
    edge(a, [(c + 2, 640), (c + 4, 740), (c + 8, 850), (c + 16, 910)], 6)
    tail(a, {"tail": [(c, 452), (c - 8, 580), (c + 14, 740), (c + 26, 900), (c + 6, 1040), (c + 50, 1140), (c + 134, 1120)]})
    return a


def _hind_rear(a, x, s):
    P = spline([(x - s * 86, 800), (x - s * 80, 900), (x - s * 52, 980), (x - s * 46, 1080), (x - s * 46, 1196), (x + s * 46, 1196), (x + s * 48, 1080), (x + s * 62, 980), (x + s * 88, 900), (x + s * 96, 800)])
    st = [([(x + s * 92, 876), (x + s * 40, 880), (x - s * 20, 920)], 25), ([(x + s * 70, 960), (x + s * 10, 954), (x - s * 40, 984)], 22), ([(x + s * 50, 1040), (x, 1030), (x - s * 40, 1052)], 19), ([(x + s * 48, 1114), (x, 1104), (x - s * 40, 1124)], 17)]
    seg(a, P, st, False, 5, gap=17, size=6)
    if a.mode != "ink":
        m, a.mode = a.mode, None; Q = spline([(x - 56, 1168), (x - 66, 1208), (x - 54, 1238), (x, 1242), (x + 54, 1238), (x + 66, 1208), (x + 56, 1168), (x, 1158)])
        shape(a, Q, mix(COAT, PALE, .45), volume=34, light=.5, ink=6, seed=3); a.mode = m


def head_three_quarter(a, x0, y0):
    a.c.save(); a.c.translate(x0, y0)
    _ear_front(a, 118, -170, .84, 1)
    F = spline([(-150, -40), (-138, -112), (-78, -164), (4, -176), (82, -156), (128, -102), (140, -44), (132, 4), (158, 54), (166, 112), (152, 164), (112, 206), (56, 222), (-2, 214), (-28, 250, 1), (-58, 206), (-104, 236, 1), (-110, 176), (-166, 192, 1), (-150, 122), (-190, 104, 1), (-160, 40)])

    def pat(l, f):
        for z in ([(70, 58), (112, 50), (178, 90), (178, 180), (110, 232), (46, 226), (14, 180), (24, 108)], [(-160, 90), (-80, 70), (0, 80), (10, 150), (0, 230), (-120, 250)], [(-14, -82), (22, -116), (62, -100), (66, -72), (24, -76)], [(96, -92), (118, -98), (136, -74), (112, -72)], [(-18, 10), (30, 6), (56, 26), (30, 48), (-10, 40)]):
            l.fill(spline(z), PALE, 1, blur=3); l.line(spline(z), OCHRE, 3, .7, closed=True)
        for p, w in [([(56, -172), (74, -140), (66, -108)], 17), ([(4, -176), (26, -138), (16, -100)], 20), ([(-52, -168), (-22, -126), (-30, -80)], 21), ([(104, -138), (116, -116), (112, -98)], 12), ([(-132, -110), (-92, -70), (-90, -14)], 23),
                     ([(-152, -24), (-100, 6), (-46, -4)], 21), ([(-160, 50), (-104, 60), (-40, 40)], 21), ([(-150, 122), (-90, 112), (-34, 84)], 20), ([(-116, 188), (-64, 162), (-20, 130)], 18), ([(-44, 222), (-14, 194), (8, 168)], 14)]: stripe(l, p, w)
        rng = np.random.default_rng(6)
        for q, k, r in (([(-150, 14), (-100, 32), (-46, 20)], CREAM, 4.6), ([(-152, 88), (-98, 86), (-40, 62)], RED, 4.6), ([(-128, 158), (-78, 138), (-28, 108)], RED, 4.4), ([(32, -168), (52, -132), (44, -98)], CREAM, 4), ([(-24, -172), (2, -132), (-8, -88)], CREAM, 4.2), ([(84, -86), (92, -30), (104, 40)], CREAM, 4), ([(0, -92), (24, -104), (52, -92)], RED, 3.4)): dots_on(l, spline(q, False), r * 2.9, r, k, rng)
        for k in range(3):
            for j in range(4): l.dot(42 + j * 18 - k * 2, 112 + k * 17 + j * 2, 3.8, INK)
    shape(a, F, COAT, pat, volume=100, light=.45, ink=6.5, seed=5, rim=.45)
    shape(a, spline([(80, 52), (116, 42), (150, 50), (146, 78), (122, 94), (94, 80)]), TERRA, volume=20, light=.6, ink=5.5, seed=2, rim=.4)
    a.brush(spline([(92, 62), (102, 72), (110, 68)], False), [2, 7, 3], INK); a.brush(spline([(144, 60), (138, 72), (132, 68)], False), [2, 6, 3], INK)
    a.brush(spline([(122, 94), (120, 128), (84, 154), (30, 148)], False), [6, 7, 9, 2], INK); a.brush(spline([(121, 124), (138, 142), (158, 136)], False), [6, 7, 2], INK)
    _cat_eye(a, 20, -32, 76, -1); _cat_eye(a, 114, -36, 46, 1)
    a.brush(spline([(60, -10), (68, 18), (72, 46)], False), [10, 8, 2], INK); a.brush(spline([(92, -20), (100, 6), (106, 30)], False), [7, 6, 2], INK)
    ear(a, -92, -158, 1.02)
    for g, L, s in ((-7, 118, -1), (6, 134, -1), (18, 118, -1), (-5, 84, 1), (10, 90, 1)):
        r = math.radians(g); x = 46 if s < 0 else 146
        a.brush(spline([(x, 122 + g), (x + s * L * .5, 116 + g + L * .5 * math.sin(r)), (x + s * L, 130 + g + L * math.sin(r))], False), [4, 3, 1], CREAM, .95)
    a.c.restore()


def view_three_quarter():
    a = Art(VW, VH)
    tail(a, {"tail": [(404, 540), (318, 580), (250, 684), (226, 810), (196, 920), (128, 968), (74, 920)]})
    A = lambda dx, sx, dy=0: (a.c.save(), a.c.translate(dx, dy), a.c.scale(sx, 1))
    A(208, .80, -26)
    for m in ("ink", "fill"):
        a.mode = m
        for fn in (hock, hindpaw, shank): fn(a, True)
        a.c.save(); a.c.clipRect(skia.Rect.MakeLTRB(0, 600, 2000, 1400)); thigh(a, True); a.c.restore()
    a.c.restore(); a.mode = None
    _column(a, 1200, 720, 136, 96, True, 7, turn=22, y=1216, n=5)
    B = spline([(384, 560), (418, 460), (520, 410), (660, 420), (800, 424), (930, 372), (1060, 312), (1200, 330), (1296, 440), (1318, 600), (1284, 740), (1190, 830), (1060, 850), (900, 806), (740, 752), (560, 720), (430, 660)])
    st = [([(560, 410), (590, 510), (560, 610)], 28), ([(650, 416), (686, 540), (658, 680)], 32), ([(740, 420), (778, 560), (752, 726)], 33), ([(830, 408), (870, 560), (850, 770)], 33), ([(916, 376), (948, 540), (936, 790)], 31), ([(1290, 560), (1234, 640), (1180, 720)], 27), ([(1280, 700), (1210, 750), (1150, 780)], 25)]
    for a.mode in ("ink", "fill"):
        A(-20, .88)
        for fn in (hock, hindpaw): fn(a, False)
        a.c.restore()
        shape(a, B, COAT, many(countershade(spline([(480, 720), (700, 740), (900, 800), (1060, 700), (1160, 640), (1230, 760), (1160, 900), (800, 880)]), 1, 20), coat(st, 21, 7, 1)), volume=130, light=.45, ink=6.5, seed=2, rim=.45)
        A(-20, .88); shank(a, False); thigh(a, False); a.c.restore()
        if a.mode == "ink": Q = capsule(np.array([[1012, 780], [1016, 1190]]), [146, 104]); a.fill(Q, INK); a.line(Q, INK, 9, closed=True)
        else: _column(a, 1012, 660, 144, 104, False, 4, turn=26, melt=True)
        A(-172, .88); shoulder(a, False); a.c.restore()
    a.mode = None
    head_three_quarter(a, 1200, 488)
    return a


VIEWS = {"front": view_front, "three_quarter": view_three_quarter, "rear": view_rear}


def view(name, outline=6):
    if name == "side": return draw("stand", outline)
    a = VIEWS[name](); a.mode = None
    return keyline(a, outline)


def draw(pose="stand", outline=6):
    return RIG.draw(POSES[pose] if isinstance(pose, str) else pose, outline)


if __name__ == "__main__":
    names = sys.argv[2:] or list(POSES)
    bg = Art(2700 * len(names), 1560); bg.c.drawPaint(paint(mix(TEAL, INK, .3)))
    for i, n in enumerate(names): bg.over(view(n) if n in VIEWS else draw(n), i * 2700, 160 if n in VIEWS else 0)
    bg.save(sys.argv[1], scale=.5 if len(names) < 3 else .25)
