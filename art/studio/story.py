"""
The grandmother's wall and the people of the story between the chapters.     python3 art/studio/story.py [name-filter]

Everything is this game's own drawing, in the manner of village.py: plain dots, dashes and lines inside clear shapes. It retells no Gond
story, shows no deity and no rite, and imitates no living artist.
"""
import sys
import village as V
from village import *
OUT = f"{ROOT}/game/assets/environment/story"
W, H, G = 2200, 1100, 950
CHALK = (238, 230, 212)


def rough(*layers):
    n = noise(np.arange(W)[None] / 7 + np.zeros((H, 1)), np.arange(H)[:, None] / 7 + np.zeros((1, W)), 1)
    for l in layers: l.px[:] = (l.px * np.clip(.76 + .45 * n, .55, 1)[..., None]).astype(np.uint8)


def chalk(a, P, w=5, seed=0, closed=False):
    """A line drawn once, quickly, to be painted later: it skips over the roughness of the wall."""
    P = np.asarray(P, float)[:, :2]; P = np.r_[P, P[:1]] if closed else P; r = RG(seed)
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; s = np.arange(0, d[-1], 5.0); Q = np.c_[np.interp(s, d, P[:, 0]), np.interp(s, d, P[:, 1])]
    for q in Q:
        if r.random() < .10: continue
        a.dot(q[0] + r.normal(0, .8), q[1] + r.normal(0, .8), w * r.uniform(.34, .58), CHALK, r.uniform(.55, .95))


def wall():
    """The great tree: the left side painted in full, the right side only drawn. And someone drawn beside it."""
    t, s = Art(W, H), Art(W, H); x, y = 860, G; r = RG(4)
    for k in range(-5, 6):
        B = spline([(x + k * 16, y), (x + k * 7, y - 190), (x + k * 26, y - 400), (x + k * 92 + (30 if k > 0 else -30), y - 560 - (5 - abs(k)) * 44)], False); L = kit.stroke_poly(B, np.linspace(30, 9, len(B)))
        if k > 0: chalk(s, L, 4.5, k, True)
        else: t.fill(L, (GERU, SOOT, (186, 84, 44))[k % 3]); kit.dots_on(t, B, 15, 3.6, WHITE if k % 2 else RAMRAJ, RG(k + 9))
        for j in range(12 + (k * 3) % 7, len(B), 6):
            d = B[min(j + 1, len(B) - 1)] - B[j - 1]; d = d / max(1e-6, np.linalg.norm(d)); n = np.array([-d[1], d[0]])
            for q_ in (-1, 1):
                q = B[j] + (n * q_ * .9 + d * .45) * r.uniform(46, 84); S_ = spline([B[j], (B[j] + q) / 2 + d * 7, q], False, 6); P = kit.stroke_poly(S_, [2, 11, 21, 25, 22, 16, 9, 5, 3, 2, 1, 1][:len(S_)])
                if k > 0 and j % 12 < 6: chalk(s, P, 3.6, j + k * 40, True)
                elif k <= 0: figure(t, P, (LEAFG, (104, 138, 62), RAMRAJ)[(j + q_) % 3], WHITE if (j + q_) % 3 else SOOT, "slant", j, 8, w=2)
        if k <= 0:
            for q in range(3): e = B[-1] + (q * 26 - 26, 14 + 12 * (q != 1)); kit.blossom(t, e[0], e[1] - 16, 44, 90, glow=0)
    for q in ((290, 350, 1.3, INDIGO, RAMRAJ, False, True, 1), (560, 640, .8, TEAL, WHITE, False, True, 2)): bird(t, *q)
    deer(t, 330, G, 1.7, GERU, WHITE, "dots", False, 1); [sprig_(t, q, 952, 70 + 60 * ((q // 70) % 3), (LEAFG, (104, 138, 62), GERU)[(q // 70) % 3]) for q in range(40, 730, 70)]
    # the one she only drew: a girl with a staff and a basket, giving a petal back to the tree
    g = Art(W, H); X, Y, k = 1610, G, 2.0; F = lambda l: np.array([(X - a * k, Y + b * k) for a, b in l], float)
    chalk(g, F(spline([(-26, -108), (22, -108), (30, -56), (24, -44), (-32, -44), (-34, -58)])), 6, 1, True); chalk(g, F(spline([(-20, -108), (-18, -150), (-8, -172), (10, -172), (20, -146), (20, -108)], False)), 6, 2)
    chalk(g, F([(-12, -44), (-20, -4), (-2, -2)]), 6, 3); chalk(g, F([(10, -44), (20, -4), (38, -2)]), 6, 4)
    chalk(g, F([(6 + 23 * math.cos(q), -198 + 25 * math.sin(q)) for q in np.linspace(0, 6.283, 40)]), 6, 5, True); chalk(g, F([(-16 + 13 * math.cos(q), -228 + 12 * math.sin(q)) for q in np.linspace(0, 6.283, 26)]), 6, 6, True)
    chalk(g, F(spline([(12, -160), (38, -146), (66, -164)], False)), 6, 7); chalk(g, F([(44, -212), (50, 0)]), 6, 8); chalk(g, F([(44 + 8 * math.cos(q), -218 + 8 * math.sin(q)) for q in np.linspace(0, 6.283, 16)]), 5, 9, True)
    chalk(g, F(spline([(-20, -150), (-48, -146), (-46, -104), (-22, -104)])), 6, 10, True); [chalk(g, F([(-47, -146 + q * 14), (-21, -148 + q * 14)]), 3.4, 11 + q) for q in (1, 2)]
    chalk(g, F(spline([(-10, -168), (-52, -176), (-92, -160), (-128, -170)], False)), 6, 14); chalk(g, F(spline([(-10, -160), (-54, -164), (-94, -148), (-126, -156)], False)), 6, 15)
    chalk(g, F(spline([(70, -168), (82, -182), (97, -184), (92, -170), (80, -162)])), 5, 16, True)
    rough(t, s, g); return {"tree": t, "sketch": s, "girl": g}, {}


def river():
    """The river, painted from left to right, with fish of its own patterns."""
    a = Art(W, H)
    for i, (y0, c, m, w) in enumerate(((455, INDIGO, WHITE, 74), (560, TEAL, RAMRAJ, 62), (650, (52, 104, 128), WHITE, 70), (752, INDIGO, RAMRAJ, 58), (838, TEAL, WHITE, 72))):
        C = np.array([(x, y0 + 36 * math.sin(x * .0052 + i * .9) + 13 * math.sin(x * .013 + i)) for x in np.linspace(-20, W + 20, 150)]); a.fill(kit.stroke_poly(C, np.full(len(C), float(w))), c)
        for o in (-.36, -.12, .12, .36): D = C + (0, o * w); [a.line(D[j:j + 3], m, 3.0, .92) if (j // 3 + i) % 2 else None for j in range(0, len(D) - 3, 3)]
        for o in (-.5, .5): a.line(C + (0, o * w), WHITE, 3.6)
    for j, (x, y, s, f) in enumerate(((300, 470, 1.5, 0), (640, 640, 1.9, 0), (960, 520, 1.3, 1), (1230, 730, 2.1, 0), (1560, 540, 1.6, 0), (1820, 770, 1.4, 1), (2030, 610, 1.8, 0), (420, 830, 1.2, 0))): fish(a, x, y, s, (GERU, (186, 84, 44), RAMRAJ, SOOT)[j % 4], WHITE if j % 4 != 2 else GERU, bool(f), j)
    [sprig_(a, x, 952, 40 + 26 * ((x // 90) % 3), (LEAFG, GERU)[(x // 90) % 2]) for x in range(60, W, 90)]
    rough(a); return {"river": a}, {}


def canes():
    """Bamboo, and apart from it the patterns it wears, so that something can eat them."""
    a, p = Art(W, H), Art(W, H); r = RG(8)
    for i, x in enumerate(range(90, W, 184)):
        w = (58, 44, 66, 50)[i % 4]; lean = r.uniform(-26, 26); top = 40; C = lambda v: x + lean * v
        a.fill([(C(0) - w / 2, G), (C(0) + w / 2, G), (C(1) + w * .42, top), (C(1) - w * .42, top)], ((104, 138, 62), LEAFG, (150, 146, 66))[i % 3])
        q = r.uniform(120, 170); ys = np.arange(G - q * .6, top + 40, -q)
        for y in ys: v = (G - y) / (G - top); a.line([(C(v) - w * .56, y), (C(v) + w * .56, y)], SOOT, 7); a.line([(C(v) - w * .5, y - 6), (C(v) + w * .5, y - 6)], WHITE, 2.6)
        for j, y in enumerate(ys[:-1]):
            v = (G - y + q / 2) / (G - top); X0, X1, Y0 = C(v) - w * .49, C(v) + w * .49, y - q * .80; hh = q * .62; B = [(X0, Y0), (X1, Y0), (X1, Y0 + hh), (X0, Y0 + hh)]
            figure(p, B, (GERU, INDIGO, (186, 84, 44), TEAL)[(i + j) % 4], (WHITE, RAMRAJ)[(i + j) % 2], ("dots", "slant", "chain", "dash")[(i * 3 + j) % 4], i * 9 + j, 10, w=3)
        for j in range(5):
            y = r.uniform(80, 700); s_ = 1 if r.random() < .5 else -1
            for k in range(3): S_ = spline([(C(.5) + s_ * w * .4, y), (C(.5) + s_ * (w * .4 + 40), y - 6 + k * 22), (C(.5) + s_ * (w * .4 + 88), y + 14 + k * 34)], False, 6); figure(a, kit.stroke_poly(S_, [2, 8, 14, 16, 14, 10, 6, 4, 2, 1, 1, 1][:len(S_)]), LEAFG, WHITE, "slant", j, 9, w=2)
    rough(a, p); return {"canes": a, "patterns": p}, {}


def moth():
    """What comes to eat it: pale, dry, with torn edges, and other people's patterns faint in its wings."""
    w, h = 1000, 700; a = Art(w, h); cx, cy = 500, 360; pale = (214, 206, 188)
    for s in (-1, 1):
        for P, c, k in ([(20, -30), (150, -210), (330, -280), (452, -214), (430, -120), (300, -6), (120, 20)], pale, "chain"), ([(16, 6), (150, 26), (292, 70), (330, 180), (230, 268), (120, 204), (30, 90)], (190, 182, 166), "slant"):
            Q = spline([(cx + s * q[0], cy + q[1]) for q in P]); a.fill(Q, c); fillmarks(a, Q, (150, 140, 124), k, 3, 16); a.line(Q, SOOT, 6, closed=True)
        for (ox, oy, q) in ((300, -170, 56), (210, 130, 38)):
            X, Y = cx + s * ox, cy + oy; a.dot(X, Y, q, SOOT); a.dot(X, Y, q * .72, pale); a.dot(X, Y, q * .42, SOOT)
            for j in range(16): a.dot(X + s * (q + 12) * math.cos(j * .3927), Y + (q + 12) * math.sin(j * .3927), 4.4, (166, 70, 48))
        a.line(spline([(cx + s * 6, cy - 86), (cx + s * 40, cy - 170), (cx + s * 96, cy - 206)], False), SOOT, 6)
    B = spline([(cx, cy - 96), (cx + 26, cy - 60), (cx + 24, cy + 60), (cx, cy + 150), (cx - 24, cy + 60), (cx - 26, cy - 60)]); figure(a, B, (92, 80, 70), pale, "dash", 2, 12, SOOT, 6)
    return {"moth": a}, {}


def three():
    """What spoke to her: the wind, the river, the bamboo. One small picture each."""
    out = {}; R_ = lambda: Art(640, 640)
    a = R_(); [[a.dot(320 + (90 + 46 * i) * math.cos(q * .16 + i * .5) * 1.0, 330 + (52 + 30 * i) * math.sin(q * .16 + i * .5), 4.6, (WHITE, RAMRAJ, (150, 190, 196), WHITE)[i]) for q in range(12, 34)] for i in range(4)]; bird(a, 330, 350, 1.9, INDIGO, RAMRAJ, False, True, 1); out["wind"] = a
    a = R_()
    for i in range(3): C = np.array([(x, 210 + i * 110 + 20 * math.sin(x * .016 + i)) for x in np.linspace(70, 570, 60)]); a.fill(kit.stroke_poly(C, np.sin(np.linspace(.12, 3.02, len(C))) * 58), (INDIGO, TEAL, INDIGO)[i]); [a.line(C[j:j + 3], WHITE, 3.4) for j in range(4, 54, 6)]
    fish(a, 320, 330, 2.6, GERU, WHITE, False, 1); out["water"] = a
    a = R_()
    for i, x in enumerate((210, 320, 430)):
        C = spline([(x, 580), (x + 6, 420), (x + 30 + i * 16, 240), (x + 80 + i * 26, 90)], False); a.fill(kit.stroke_poly(C, np.linspace(44, 26, len(C))), (LEAFG, (104, 138, 62), LEAFG)[i]); a.line(kit.stroke_poly(C, np.linspace(44, 26, len(C))), WHITE, 3, closed=True)
        for j in range(4, len(C) - 2, 7): a.line([C[j] - (22, 0), C[j] + (22, 0)], SOOT, 6); kit.dots_on(a, C[j + 1:j + 5], 13, 4.6, (RAMRAJ, WHITE, GERU)[(i + j) % 3], RG(j))
    out["bamboo"] = a
    for l in out.values(): n = noise(np.arange(640)[None] / 7 + np.zeros((640, 1)), np.arange(640)[:, None] / 7 + np.zeros((1, 640)), 1); l.px[:] = (l.px * np.clip(.76 + .45 * n, .55, 1)[..., None]).astype(np.uint8)
    return out, {}


def folk():
    out = {}; w, h = 240, 340; g = h - 14; GREY = (206, 200, 190); SKIN = (132, 80, 52); SARI, ED = (150, 44, 38), (226, 214, 184)
    P = lambda name, n, f: out.__setitem__(name, (sheet(n, w, h, f), dict(frames=n, foot=g)))
    brush_ = lambda a, hd, ha: (a.brush(np.array([ha, ha + (26, -15)]), [5, 3], (120, 80, 44)), a.dot(*(ha + (28, -16)), 5.4, WHITE))
    P("grandmother", 3, lambda a, k: person(a, 100, g, SARI, ED, SKIN, legs=(8, -8), arm=(-1.75, -2.05, -1.45)[k], bend=.10, load=brush_, hair=GREY))
    P("grandmother_leans", 2, lambda a, k: person(a, 90, g, SARI, ED, SKIN, legs=(10, -10), arm=-.92 - .04 * k, bend=.56 + .012 * k, hair=GREY))
    P("little_girl", 2, lambda a, k: person(a, 110, g, (214, 92, 40), RAMRAJ, (150, 88, 52), kind="girl", legs=(6, -6), arm=-.12 - .06 * k, bend=-.05, h=.66))
    P("boy", 5, lambda a, k: person(a, 110, g, (112, 116, 100), (170, 160, 146), (126, 80, 56), "boy", legs=((22, -20), (6, -4), (-18, 22), (0, 8), (6, -6))[k], arm=(.3, 0, -.5, -.1, -.1)[k], h=.68))
    b = Art(260, 170); kit.shape(b, spline([(30, 86), (150, 86), (134, 142), (110, 156), (68, 156), (44, 142)]), (146, 74, 46), lambda l, f: kit.dots_on(l, spline([(44, 118), (90, 126), (138, 118)], False), 13, 4, WHITE, RG(1)), volume=16, light=.5, ink=4, seed=1)
    b.fill(spline([(36, 86), (90, 76), (146, 86), (90, 96)]), WHITE); b.brush(np.array([(118, 84), (228, 34)]), [9, 6], (112, 74, 42)); b.brush(np.array([(94, 94), (120, 83)]), [12, 9], (60, 44, 36)); out["bowl"] = (b, dict(foot=154))
    return {k: v[0] for k, v in out.items()}, {k: v[1] for k, v in out.items()}


def later():
    """What she did not see painted: the other half of the tree, and the girl of the corner in colour, over the same chalk lines. And the old woman, young."""
    t = Art(W, H); x, y = 860, G; r = RG(14)
    for k in range(1, 6):
        B = spline([(x + k * 16, y), (x + k * 7, y - 190), (x + k * 26, y - 400), (x + k * 92 + 30, y - 560 - (5 - k) * 44)], False); t.fill(kit.stroke_poly(B, np.linspace(30, 9, len(B))), (GERU, SOOT, (186, 84, 44))[k % 3]); kit.dots_on(t, B, 15, 3.6, WHITE if k % 2 else RAMRAJ, RG(k + 9))
        for j in range(12 + (k * 3) % 7, len(B), 6):
            d = B[min(j + 1, len(B) - 1)] - B[j - 1]; d = d / max(1e-6, np.linalg.norm(d)); n = np.array([-d[1], d[0]])
            for q_ in (-1, 1):
                q = B[j] + (n * q_ * .9 + d * .45) * r.uniform(46, 84); S_ = spline([B[j], (B[j] + q) / 2 + d * 7, q], False, 6)
                figure(t, kit.stroke_poly(S_, [2, 11, 21, 25, 22, 16, 9, 5, 3, 2, 1, 1][:len(S_)]), (LEAFG, (104, 138, 62), RAMRAJ)[(j + q_) % 3], WHITE if (j + q_) % 3 else SOOT, "slant", j, 8, w=2)
        for q in range(3): e = B[-1] + (q * 26 - 26, 14 + 12 * (q != 1)); kit.blossom(t, e[0], e[1] - 16, 44, 90, glow=0)
    g = Art(W, H); X, Y, k = 1610, G, 2.0; F = lambda l: np.array([(X - a * k, Y + b * k) for a, b in l], float); RED, SK, HAIR = (176, 44, 36), (124, 76, 48), (30, 22, 20)
    for l in ([(-10, -168), (-52, -176), (-92, -160), (-128, -170)], [(-10, -160), (-54, -164), (-94, -148), (-126, -156)]): g.brush(F(spline(l, False)), [16, 14, 10], RED); kit.dots_on(g, F(spline(l, False)), 16, 3.2, WHITE, RG(3))
    g.fill(F(spline([(-20, -150), (-48, -146), (-46, -104), (-22, -104)])), RAMRAJ); [g.brush(F([(-47, -146 + q * 14), (-21, -148 + q * 14)]), [4, 4], (120, 72, 36)) for q in (1, 2)]
    for l in ([(-12, -44), (-20, -4), (-2, -2)], [(10, -44), (20, -4), (38, -2)]): g.brush(F(l), [17, 15, 12], SK)
    g.fill(F(spline([(-26, -108), (22, -108), (30, -56), (24, -44), (-32, -44), (-34, -58)])), RED); g.fill(F(spline([(-20, -108), (-18, -150), (-8, -172), (10, -172), (20, -146), (20, -108)])), RED)
    [kit.dots_on(g, F([(-28, -92 + 15 * q), (25, -92 + 15 * q)]), 15, 3.6, WHITE if q % 2 else RAMRAJ, RG(q)) for q in range(4)]; g.brush(F([(-22, -110), (21, -110)]), [6, 6], RAMRAJ)
    g.fill(F([(6 + 23 * math.cos(q), -198 + 25 * math.sin(q)) for q in np.linspace(0, 6.283, 40)[:-1]]), SK); g.fill(F(spline([(28, -210), (14, -226), (-8, -224), (-19, -204), (-15, -184), (-6, -200), (10, -212)])), HAIR); g.fill(F([(-16 + 13 * math.cos(q), -228 + 12 * math.sin(q)) for q in np.linspace(0, 6.283, 26)[:-1]]), HAIR); g.dot(*F([(17, -199)])[0], 5, WHITE); g.dot(*F([(18, -199)])[0], 2.6, SOOT)
    g.brush(F([(44, -212), (50, 0)]), [9, 9], (112, 74, 42)); g.dot(*F([(44, -218)])[0], 14, GERU); g.brush(F(spline([(12, -160), (38, -146), (66, -164)], False)), [15, 13, 11], SK)
    g.fill(F(spline([(70, -168), (82, -182), (97, -184), (92, -170), (80, -162)])), (250, 226, 150)); chalk(g, F(spline([(70, -168), (82, -182), (97, -184), (92, -170), (80, -162)])), 4, 16, True)
    rough(t, g); w, h = 240, 340; f = h - 14
    brush_ = lambda a, hd, ha: (a.brush(np.array([ha, ha + (26, -15)]), [5, 3], (120, 80, 44)), a.dot(*(ha + (28, -16)), 5.4, WHITE))
    y_ = sheet(3, w, h, lambda a, k: person(a, 100, f, (150, 44, 38), (226, 214, 184), (132, 80, 52), legs=(8, -8), arm=(-1.75, -2.05, -1.45)[k], bend=0, load=brush_))
    return {"tree_rest": t, "girl_painted": g, "young": y_}, {}


JOBS = dict(later=later, wall=wall, river=river, canes=canes, moth=moth, three=three, folk=folk)


def run(name):
    pics, about = JOBS[name](); os.makedirs(OUT, exist_ok=True)
    for k, a in pics.items(): a.save(f"{OUT}/{k}.webp", quality=88)
    print(name, list(pics)); return about


if __name__ == "__main__":
    pick = [n for n in JOBS if len(sys.argv) < 2 or sys.argv[1] in n]
    with Pool(3) as p: p.map(run, pick)
