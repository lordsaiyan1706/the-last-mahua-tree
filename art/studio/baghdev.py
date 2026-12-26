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

W, H, FEET = 2300, 1350, 1236
COAT = (0xD0, 0x76, 0x2A)
PALE = (0xF3, 0xE2, 0xBC)

PIVOT = {"tail": (452, 520), "hind_far": (560, 640), "fore_far": (1420, 660), "body": (960, 560), "hind_near": (590, 640), "fore_near": (1350, 640), "neck": (1500, 480), "head": (1640, 440)}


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
        lev = [(gap * .75, "line", t(RED), 3.6), (gap * 1.55, "dots", t(CREAM), size), (gap * 2.35, "line", t(MUSTARD), 3.2), (gap * 3.1, "dots", t(RED), size * .9),
               (gap * 3.9, "line", t(CREAM), 2.6), (gap * 4.7, "dots", t(MUSTARD), size), (gap * 5.6, "line", t(RED), 3.6), (gap * 6.4, "dots", t(CREAM), size)]
        for v, kind, c, s in lev:
            for q in measure.find_contours(g, v):
                if len(q) < 26: continue
                q = ndi.gaussian_filter1d(q, 3, axis=0, mode="nearest")
                keep = inside[np.clip(q[:, 0].astype(int), 0, f.h - 1), np.clip(q[:, 1].astype(int), 0, f.w - 1)] > 11
                for run in np.split(np.arange(len(q)), np.where(np.diff(keep.astype(int)))[0] + 1):
                    if not keep[run[0]] or len(run) < 16: continue
                    line = np.c_[q[run, 1] + f.x, q[run, 0] + f.y]
                    if kind == "dots": dots_on(l, line, s * 3.1, s, c, rng, .95)
                    else: l.line(line, c, s, .8)
        for p, w in stripes:
            stripe(l, p, w, t(INK))
    return fn


def countershade(poly, amount=.95, blur=26):
    """Pale underside."""
    return lambda l, f: l.fill(np.asarray(poly, float), PALE, amount, blur=blur)


def tail(art, bend=0.0):
    S = spline([(470, 520), (350, 560), (262, 690), (232, 850), (190, 980), (104, 1030), (52, 972)], False)
    P = capsule(S, [92, 78, 66, 60, 56, 54, 44])
    n = normals(S)

    def pat(l, f):
        rng = np.random.default_rng(2)
        k = 0
        i = 6
        while i < len(S) - 4:
            ring = np.array([S[i] - n[i] * 60, S[i] + (S[min(i + 2, len(S) - 1)] - S[i]) * .8, S[i] + n[i] * 60])
            l.brush(spline(ring, False), [18, 25, 18], INK)
            j = min(i + 5, len(S) - 1)
            r2 = np.array([S[j] - n[j] * 60, S[j] + n[j] * 60])
            dots_on(l, r2, 13, 4.2, CREAM if k % 2 else RUST, rng)
            i += 10; k += 1
        l.brush(S[-9:], [70, 70], INK)
    shape(art, P, COAT, pat, volume=34, light=.7, ink=6, seed=4, rim=.4)


def leg(art, pts, widths, paw, stripes, far, seed, tone=None):
    dark = .62 if far else 1.0
    t = lambda c: mix(c, TEAL, 1 - dark)
    x, y = paw
    pw = spline([(x - 56, y - 62), (x - 76, y - 20), (x - 62, y + 4), (x + 78, y + 6), (x + 104, y - 14), (x + 94, y - 42), (x + 48, y - 64), (x - 4, y - 72)])
    P = np.asarray(pts, float) if widths is None else capsule(spline(pts, False), widths)
    if widths is None: P = spline(pts)
    shape(art, P, t(COAT), many(tone or (lambda l, f: None), coat(stripes, 15, 4.2, seed, dark)), volume=70, light=.7, ink=6, seed=seed, rim=.3)
    shape(art, pw, t(mix(COAT, PALE, .35)), lambda l, f: [l.fill(spline([(x - 90, y + 20), (x + 120, y + 20), (x + 110, y - 22), (x + 20, y - 26), (x - 80, y - 16)]), t(PALE), .9, blur=8)], volume=38, light=.6, ink=6, seed=seed, rim=.25)
    for k in (30, 58, 84):
        art.brush(spline([(x + k - 8, y - 40 + k * .12), (x + k + 4, y - 18), (x + k, y + 2)], False), [3, 6, 3], INK)

def hind(art, far):
    o = np.array([-34, 0]) if far else np.array([0, 0])
    dx = 172 if far else 0                                       # the far leg stands a stride ahead
    q = lambda P: [(p[0] + dx * min(1, max(0, (p[1] - 560) / 420)) + (40 if far else 0), p[1], *p[2:]) for p in P]
    pts = q([(470, 520), (560, 440), (700, 470), (770, 600), (748, 740), (670, 850), (612, 920), (600, 1010), (606, 1130), (592, 1190), (510, 1190), (496, 1110), (478, 1010), (440, 930), (470, 830), (440, 700)])
    st = [(q(p), w) for p, w in [([(496, 560), (580, 540), (668, 580)], 26), ([(476, 640), (570, 620), (680, 676)], 28), ([(474, 726), (560, 706), (664, 758)], 27), ([(488, 806), (560, 790), (632, 834)], 24),
                                 ([(462, 900), (530, 880), (594, 908)], 22), ([(484, 980), (540, 968), (596, 984)], 19), ([(496, 1054), (550, 1044), (600, 1056)], 17), ([(504, 1124), (552, 1116), (600, 1126)], 15)]]
    px = q([(545, 1236)])[0]
    leg(art, pts, None, px[:2], st, far, 3 if far else 5)


def fore(art, far):
    dx = -170 if far else 0
    q = lambda P: [(p[0] + dx * min(1, max(0, (p[1] - 620) / 400)) + (56 if far else 0), p[1], *p[2:]) for p in P]
    pts = q([(1190, 520), (1240, 400), (1340, 356), (1440, 400), (1496, 520), (1484, 660), (1444, 780), (1424, 900), (1420, 1020), (1424, 1190), (1326, 1190), (1318, 1030), (1296, 900), (1250, 780), (1206, 660)])
    st = [(q(p), w) for p, w in [([(1330, 372), (1268, 470), (1262, 580)], 27), ([(1408, 408), (1346, 500), (1334, 612)], 28), ([(1476, 500), (1420, 570), (1404, 666)], 25), ([(1232, 660), (1310, 700), (1396, 744)], 24),
                                 ([(1262, 770), (1340, 790), (1428, 820)], 21), ([(1300, 880), (1360, 880), (1420, 900)], 19), ([(1316, 960), (1368, 954), (1420, 966)], 18), ([(1320, 1040), (1370, 1034), (1420, 1044)], 16), ([(1324, 1118), (1374, 1112), (1422, 1120)], 15)]]
    px = q([(1378, 1236)])[0]
    leg(art, pts, None, px[:2], st, far, 7 if far else 9)


def body(art):
    P = spline([(452, 500), (520, 420), (640, 392), (800, 412), (960, 428), (1110, 398), (1240, 330), (1360, 312), (1480, 330), (1560, 420), (1570, 560), (1520, 690), (1420, 770), (1240, 806), (1040, 800), (860, 758), (720, 716), (600, 700), (500, 640)])
    st = [([(612, 398), (640, 500), (600, 610)], 25), ([(706, 398), (742, 520), (716, 640)], 29), ([(800, 412), (836, 540), (800, 690)], 31), ([(888, 424), (930, 560), (900, 716)], 32),
          ([(980, 428), (1022, 570), (1000, 740)], 32), ([(1076, 412), (1112, 560), (1094, 752)], 31), ([(1164, 372), (1184, 540), (1176, 770)], 29), ([(1480, 336), (1470, 470), (1500, 640)], 27)]
    under = spline([(480, 690), (720, 676), (900, 720), (1200, 760), (1430, 740), (1560, 620), (1640, 700), (1500, 860), (900, 860), (600, 800)])
    shape(art, P, COAT, many(countershade(under), coat(st, 18, 5.4, 1)), volume=150, light=.56, ink=6.5, seed=2, rim=.45)


def neck(art):
    P = spline([(1330, 324), (1440, 292), (1560, 286), (1690, 330), (1730, 480), (1690, 640), (1590, 712), (1480, 730), (1400, 640), (1350, 480)])
    st = [([(1420, 300), (1424, 430), (1476, 560)], 27), ([(1500, 292), (1510, 430), (1556, 570)], 28), ([(1580, 296), (1590, 440), (1620, 560)], 25)]
    ruff = spline([(1560, 720), (1640, 560), (1740, 480), (1760, 640), (1620, 760)])
    shape(art, P, COAT, many(countershade(ruff), coat(st, 17, 5, 3)), volume=110, light=.75, ink=0, seed=4, rim=.4)
    art.line(spline([(1372, 311), (1440, 293), (1560, 286), (1650, 300)], False), INK, 6.5)
    art.line(spline([(1690, 640), (1590, 712), (1480, 730), (1430, 700)], False), INK, 6.5)


def ear(art, x, y, s, far=False):
    P = spline([(x - 50 * s, y + 44 * s), (x - 56 * s, y - 20 * s), (x - 16 * s, y - 66 * s), (x + 34 * s, y - 50 * s), (x + 54 * s, y + 6 * s), (x + 46 * s, y + 48 * s)])
    shape(art, P, INK if not far else mix(COAT, TEAL, .4), None if far else (lambda l, f: (l.dot(x - 6 * s, y - 14 * s, 21 * s, PALE), l.dot(x - 6 * s, y - 14 * s, 9 * s, OCHRE), [l.dot(x - 6 * s + 31 * s * math.cos(a), y - 14 * s + 31 * s * math.sin(a), 3.4 * s, MUSTARD) for a in np.linspace(0, 6.28, 12, endpoint=False)])),
          volume=26, light=.5, ink=6, seed=3, rim=.4)


HEAD_AT, HEAD_TILT = (1600, 430), 9      # carried low and level: calm, not alert


def head(art, eye="open"):
    art.c.save()
    art.c.translate(-6, 52)
    art.c.rotate(HEAD_TILT, *HEAD_AT)
    ear(art, 1700, 266, .86, True)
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
    art.brush(spline([(1968, 476), (1962, 512), (1926, 536), (1874, 540), (1836, 556), (1818, 574)], False), [5, 7, 9, 7, 6, 2], INK)
    art.brush(spline([(1938, 560), (1910, 570), (1880, 566)], False), [1, 4, 1], INK, .6)
    if eye == "open":
        E = spline([(1760, 384, 1), (1784, 371), (1816, 378), (1846, 408, 1), (1814, 412), (1780, 404)])
        shape(art, E, MUSTARD, lambda l, f: (l.dot(1808, 390, 22, GLOW), l.dot(1808, 390, 21, TERRA, 1, stroke=4), l.dot(1809, 390, 8.5, INK), l.dot(1815, 383, 4, (255, 250, 235))), volume=14, light=.2, ink=4.5, seed=1, wash=.02)
        art.brush(spline([(1744, 384), (1778, 364), (1818, 370), (1858, 416)], False), [4, 15, 17, 9], INK)
        art.brush(spline([(1764, 392), (1786, 410), (1818, 418), (1852, 412)], False), [3, 7, 8, 6], INK)
        art.brush(spline([(1846, 408), (1872, 430), (1882, 458)], False), [12, 9, 2], INK)
    else:
        art.brush(spline([(1750, 388), (1784, 406), (1820, 412), (1858, 418)], False), [5, 13, 13, 8], INK)
        art.brush(spline([(1846, 412), (1872, 432), (1882, 458)], False), [10, 9, 2], INK)
    ear(art, 1606, 262, .98)
    for a, L in ((-5, 120), (6, 140), (18, 124)):
        r = math.radians(a)
        art.brush(spline([(1906, 512 + a), (1906 + L * .5 * math.cos(r), 508 + a + L * .5 * math.sin(r)), (1906 + L * math.cos(r), 520 + a + L * math.sin(r))], False), [4, 3, 1], CREAM, .95)
    art.c.restore()


PARTS = [("tail", tail), ("hind_far", lambda a: hind(a, True)), ("fore_far", lambda a: fore(a, True)), ("body", body), ("hind_near", lambda a: hind(a, False)),
         ("neck", neck), ("fore_near", lambda a: fore(a, False)), ("head", head)]


def draw(outline=6):
    out = Art(W, H)
    for _, fn in PARTS:
        fn(out)
    return keyline(out, outline) if outline else out


if __name__ == "__main__":
    bg = Art(W, H); bg.c.drawPaint(paint(mix(TEAL, INK, .3))); bg.over(draw()); bg.save(sys.argv[1], scale=.75)
