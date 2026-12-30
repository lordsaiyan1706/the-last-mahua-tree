"""
More of the grandmother's wall, for the two levels between the chapters: the road of lamps, the high grass with its wind, and a young woman dancing.
    python3 art/studio/story_more.py [name-filter]
Our own drawing in the manner of story.py: plain dots, dashes and lines in clear shapes; no rite, no deity, nobody's copied picture.
"""
import sys
from story import *
POSTS = [230, 640, 1050, 1460, 1870]                    # where the lamps of the road stand on their length of wall; the bowls are at y 560
OCHRE, CLAY, NIGHT_ = (196, 130, 62), (186, 84, 44), (52, 60, 92)


def tree_(a, x, s, c, leaf, k):
    B = spline([(x, G), (x + 8 * s, G - 150 * s), (x - 6 * s, G - 300 * s)], False); a.fill(kit.stroke_poly(B, np.linspace(40 * s, 14 * s, len(B))), c); kit.dots_on(a, B, 14, 3.4, WHITE, RG(k))
    for j in range(9):
        t = -2.75 + j * .30; e = B[-1] + np.array([math.cos(t), math.sin(t)]) * (150 + 26 * (j % 3)) * s; S_ = spline([B[-6], (B[-1] + e) / 2 + (0, -14), e], False); a.fill(kit.stroke_poly(S_, np.linspace(13 * s, 4, len(S_))), c)
        for u in range(5, len(S_), 5):
            for q_ in (-1, 1): d = S_[min(u + 1, len(S_) - 1)] - S_[u - 1]; d = d / max(1e-6, np.linalg.norm(d)); n = np.array([-d[1], d[0]]); P = kit.stroke_poly(spline([S_[u], S_[u] + (n * q_ + d * .6) * 22 * s, S_[u] + (n * q_ + d) * 44 * s], False, 6), [2, 9 * s, 17 * s, 19 * s, 17 * s, 12 * s, 7, 4, 2, 1, 1, 1][:len(spline([S_[u], S_[u] + (n * q_ + d * .6) * 22 * s, S_[u] + (n * q_ + d) * 44 * s], False, 6))]); figure(a, P, leaf[(u + j) % len(leaf)], WHITE, "slant", u + j, 8, w=2)


def road():
    """A road with five lamps on posts. The flames are separate."""
    a = Art(W, H); X = np.linspace(-20, W + 20, 120); Y = 968 + 10 * np.sin(X / 230); a.fill(np.r_[np.c_[X, Y], [(W + 20, 1070), (-20, 1070)]], OCHRE); L = np.c_[X, Y]
    for q, (c, r_, st) in enumerate(((WHITE, 5, 24), (GERU, 7, 34), (WHITE, 5, 24))): kit.dots_on(a, L + (0, 24 + q * 24), st, r_, c, RG(q))
    a.line(L, WHITE, 4.5)
    for k, (x, s) in enumerate(((430, 1.0), (850, .82), (1260, 1.06), (1670, .86), (2080, .98))): tree_(a, x, s, (GERU, SOOT, CLAY)[k % 3], ((LEAFG, (104, 138, 62)), (TEAL, LEAFG), ((104, 138, 62), RAMRAJ))[k % 3], k)
    for k, x in enumerate(POSTS):
        figure(a, [(x - 17, 972), (x + 17, 972), (x + 11, 600), (x - 11, 600)], (GERU, INDIGO, CLAY)[k % 3], WHITE, ("chain", "dots", "dash")[k % 3], k, 11); figure(a, spline([(x - 62, 568), (x, 580), (x + 62, 568), (x + 40, 604), (x, 616), (x - 40, 604)]), OCHRE, GERU, "dots", k, 10); figure(a, [(x - 30, 972), (x + 30, 972), (x + 24, 946), (x - 24, 946)], SOOT, RAMRAJ, "slant", k, 9)
    for x, y, s, f in ((640, 330, .8, False), (1460, 300, .9, True), (1050, 360, .7, False)): bird(a, x, y, s, INDIGO, RAMRAJ, f, True, int(x))
    deer(a, 1050, 966, .9, CLAY, WHITE, "dots", True, 3); [sprig_(a, x, 966, 44 + 18 * (x % 3), (LEAFG, GERU)[(x // 70) % 2]) for x in range(320, W, 205)]
    rough(a); return {"road": a}, {}


def homes():
    """The end of the road: three houses close together, and the last lamp."""
    a = Art(W, H); X = np.linspace(-20, W + 20, 120); Y = 968 + 10 * np.sin(X / 230 + 2.4); a.fill(np.r_[np.c_[X, Y], [(W + 20, 1070), (-20, 1070)]], OCHRE); L = np.c_[X, Y]
    for q, (c, r_, st) in enumerate(((WHITE, 5, 24), (GERU, 7, 34), (WHITE, 5, 24))): kit.dots_on(a, L + (0, 24 + q * 24), st, r_, c, RG(q))
    a.line(L, WHITE, 4.5); x = 230; figure(a, [(x - 17, 972), (x + 17, 972), (x + 11, 600), (x - 11, 600)], GERU, WHITE, "chain", 5, 11); figure(a, spline([(x - 62, 568), (x, 580), (x + 62, 568), (x + 40, 604), (x, 616), (x - 40, 604)]), OCHRE, GERU, "dots", 6, 10)
    for k, (x, w, h) in enumerate(((860, 460, 250), (1370, 400, 220), (1860, 470, 260))):
        figure(a, [(x - w / 2, 970), (x + w / 2, 970), (x + w / 2, 970 - h), (x - w / 2, 970 - h)], (CLAY, (206, 142, 84), GERU)[k], WHITE, ("dots", "dash", "chain")[k], k, 15); a.fill([(x - 42, 970), (x + 42, 970), (x + 38, 970 - h * .72), (x - 38, 970 - h * .72)], SOOT); a.line([(x - 42, 970), (x - 38, 970 - h * .72), (x + 38, 970 - h * .72), (x + 42, 970)], RAMRAJ, 5)
        figure(a, [(x - w / 2 - 50, 976 - h), (x + w / 2 + 50, 976 - h), (x + w * .30, 800 - h), (x - w * .30, 800 - h)], SOOT, OCHRE, "slant", k + 3, 13); kit.dots_on(a, np.array([(x - w / 2 - 40, 966 - h), (x + w / 2 + 40, 966 - h)]), 18, 4.6, WHITE, RG(k))
    rough(a); return {"homes": a}, {}


def flame():
    a = Art(160, 200)
    for c, s in (((214, 78, 34), 1.0), ((240, 152, 46), .72), ((255, 226, 140), .44)): a.fill(spline([(80 - 44 * s, 150), (80 - 30 * s, 150 - 62 * s), (80 + 4 * s, 150 - 128 * s), (80 + 26 * s, 150 - 66 * s), (80 + 44 * s, 150), (80, 172)]), c)
    return {"flame": a}, {}


def high():
    """High ground: long backs of land one behind the other, each with its own rows of marks, grass on them that all leans one way, and hollow canes. The wind is apart from it."""
    a, b = Art(W, H), Art(W, H); X = np.linspace(-20, W + 20, 160)
    for k, (y0, amp, per, ph, c, m, kind) in enumerate(((560, 44, 520, .3, NIGHT_, (150, 170, 190), "dash"), (650, 52, 610, 2.0, TEAL, WHITE, "dots"), (752, 40, 470, 4.1, GERU, RAMRAJ, "chain"), (858, 30, 560, 1.1, OCHRE, GERU, "dash"))):
        Y = y0 + amp * np.sin(X / per * 2 + ph) + 14 * np.sin(X / 90 + k); figure(a, np.r_[np.c_[X, Y], [(W + 20, 1070), (-20, 1070)]], c, m, kind, k, 17); L = np.c_[X, Y]; kit.dots_on(a, L + (0, 16), 21, 4.8, (WHITE, RAMRAJ)[k % 2], RG(k))
        if k > 1:
            r = RG(k + 40)
            for x in np.arange(10, W, 30 if k == 2 else 21): y = np.interp(x, X, Y) + 5; h = r.uniform(54, 100) * (1 if k == 2 else 1.25); S_ = spline([(x, y), (x + h * .22, y - h * .62), (x + h * .80, y - h)], False); a.fill(kit.stroke_poly(S_, np.linspace(7, 1.5, len(S_))), (RAMRAJ, OCHRE, (232, 200, 120))[int(x) % 3]); [a.dot(*S_[-1 - j * 2], 3.4, WHITE) for j in range(3)]
    for k, (x, h, w) in enumerate(((1700, 560, 66), (1800, 700, 78), (1905, 620, 70), (1996, 480, 60))):
        figure(a, [(x - w / 2, 950), (x + w / 2, 950), (x + w / 2, 930 - h), (x - w / 2, 960 - h)], ((150, 146, 66), (104, 138, 62), (176, 160, 84), LEAFG)[k], WHITE, "dash", k, 16); [figure(a, [(x - w * .56, 950 - h * v), (x + w * .56, 950 - h * v), (x + w * .56, 922 - h * v), (x - w * .56, 922 - h * v)], (GERU, INDIGO, CLAY)[(k + j) % 3], (WHITE, RAMRAJ)[j % 2], "dots", j, 9, w=3) for j, v in enumerate((.16, .42, .68))]
    r = RG(5)
    for i in range(9):                                                                     # the wind: rows of dots and dashes that set out from the left, each on its own way
        y0 = 150 + i * 47; x0 = r.uniform(-20, 260); x1 = r.uniform(1450, 2180); xs = np.arange(x0, x1, 19.0 if i % 2 else 32.0); ys = y0 + 34 * np.sin(xs / 330 + i * .55) + 16 * np.sin(xs / 140 + i)
        c = (WHITE, RAMRAJ, (160, 196, 204))[i % 3]
        for j in range(len(xs) - 1): b.dot(xs[j], ys[j], 5.2, c) if i % 2 else b.line([(xs[j], ys[j]), (xs[j] + 19, ys[j] + (ys[j + 1] - ys[j]) * .6)], c, 6)
    for x, y, s in ((520, 300, 1.0), (1010, 220, 1.25), (1420, 380, .85)): bird(b, x, y, s, GERU if s > 1.1 else INDIGO, RAMRAJ, False, True, int(x))
    rough(a, b); return {"high": a, "wind_rows": b}, {}


def dancer():
    """The old woman, young, and not painting. Eight moments of one turn, the arms like wings."""
    w, h, f = 300, 380, 366; RED, ED, SK = (176, 40, 34), (244, 226, 180), (132, 80, 52)
    LEG = [(16, -10), (26, -22), (12, -2), (-6, 14), (-14, 18), (-24, 28), (-8, 6), (8, -4)]; ARM = [-1.5, -2.0, -2.5, -2.8, -2.4, -1.9, -1.4, -1.2]; BEND = [.02, .10, .06, -.06, -.12, -.08, .02, .05]; UP = [0, 10, 18, 8, 0, 10, 18, 6]
    def one(a, k):
        g = f - UP[k]; hip = np.array([130., g - 104.]); t = BEND[k]; s0 = hip + (-4 + 62 * math.sin(t), -62 * math.cos(t)); q = .9 + .35 * math.sin(k * .785 + 1); el = s0 + (-34 * math.cos(q - .7), -20 * math.sin(q)); ha = el + (-32, -26 * math.sin(q + .2)); A = spline([s0, el, ha], False); a.fill(kit.stroke_poly(A, np.linspace(14, 9, len(A))), mix_(SK, (40, 24, 18), .25)); a.dot(*ha, 6, mix_(SK, (40, 24, 18), .25))
        [a.dot(*(el + (ha - el) * v), 5, c) for v, c in ((.6, RAMRAJ), (.74, WHITE))]
        person(a, 130, g, RED, ED, SK, legs=LEG[k], arm=ARM[k], bend=t)
    return {"dancer": sheet(8, w, h, one)}, {}


def cloth():
    """The red cloth, its length: folds of light and shadow, a pale border at the edges, and a broad worked end."""
    w, h = 768, 192; a = Art(w, h); a.fill([(0, 0), (w, 0), (w, h), (0, h)], (164, 32, 30)); r = RG(2)
    for q, (y, c, d) in enumerate(((26, (206, 58, 42), 26), (62, (118, 18, 26), 22), (98, (224, 82, 52), 26), (132, (126, 20, 26), 20), (164, (198, 50, 40), 22))): a.brush(np.array([(x, y + 13 * math.sin(x / 90 + q * 1.3)) for x in np.linspace(-20, w + 20, 40)]), [d * .4] + [d] * 38 + [d * .6], c, .85, blur=5)
    for i in range(260): x, y = r.uniform(0, w), r.uniform(0, h); a.brush(np.array([(x - 40, y), (x + 40, y + r.normal(0, 4))]), [2, 5], mix_((120, 18, 24), (236, 104, 66), r.random()), .22)
    for y in (8, h - 12): a.fill([(0, y), (w, y), (w, y + 4), (0, y + 4)], (222, 178, 112))
    for x, k in ((690, 12), (716, 5), (738, 12), (758, 5)): a.fill([(x, 0), (x + k, 0), (x + k, h), (x, h)], (240, 218, 168))
    return {"cloth": a}, {}


JOBS2 = dict(road=road, homes=homes, flame=flame, high=high, dancer=dancer, cloth=cloth)


def go(n):
    pics, _ = JOBS2[n]()
    for k, a in pics.items(): a.save(f"{OUT}/{k}.webp", quality=88)
    print(n, list(pics))


if __name__ == "__main__":
    with Pool(4) as p: p.map(go, [n for n in JOBS2 if len(sys.argv) < 2 or sys.argv[1] in n])
