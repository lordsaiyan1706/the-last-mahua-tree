"""
Colour after Gond painting, in the gouache of this game. References: the lead's two sheets (art/concepts/direction/gond_sheet_*.webp) and docs/GOND_ART.md.

Colours: the earths and plants of the walls (ramraj yellow, geru red, chui white, charcoal, leaf green) and the blue and orange of the painters' acrylics.
Marks: only what belongs to everyone (dots, dashes, fine lines, chains, triangles, diamonds, after digna). Fish scales, water drops, seeds, half circles inside
one another, striped waves and the like are the signatures of living painters, so they are NOT used here. No mark has a stated meaning.

    python3 art/studio/gond.py [name]        writes game/assets/environment/gond
"""
import json, os, sys, math
from multiprocessing import Pool
from skimage import measure
from painterly import *
from kit import _soft
import kit, heroine as Q_

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = f"{ROOT}/game/assets/environment/gond"
RG = np.random.default_rng
WHITE, YELLOW, RED, BLACK, GREEN, BLUE, TEAL, ORANGE, ROSE = (250, 236, 204), (240, 178, 50), (196, 62, 34), (34, 24, 20), (104, 140, 52), (52, 108, 168), (58, 154, 146), (234, 122, 40), (206, 84, 92)
ramp5 = lambda c, hi=(255, 226, 150): [tuple(int(v * k) for v, k in zip(c, (.28, .26, .30))), tuple(int(v * .56) for v in c), tuple(int(v * .86) for v in c), tuple(int(min(255, v * 1.12 + 8)) for v in c), tuple(int(v * .45 + h * .55) for v, h in zip(c, hi))]
C_ = {n: ramp5(c) for n, c in dict(red=(176, 58, 30), yellow=(222, 158, 44), white=(226, 204, 160), black=(56, 42, 36), green=(96, 124, 44), blue=(40, 92, 150), teal=(44, 132, 126), orange=(216, 104, 34), rose=(190, 72, 78), brown=(140, 78, 40), sand=(196, 146, 88), clay=(176, 88, 46)).items()}


# ------------------------------------------------------------------ marks

def row(m, L, kind, c, r=2.6, gap=9.0, seed=0, a=.97):
    """One row of marks along a line, by hand: never quite even."""
    g = RG(seed); L = np.asarray(L, float)[:, :2]
    if len(L) < 2 or kind is None: return
    if kind == "line": m.brush(L, [r * .8, r * 1.1, r * .8], c, a); return
    S = resample(L, gap)
    if len(S) < 2: return
    N = normals(S)
    for i, ((x, y), (nx, ny)) in enumerate(zip(S, N)):
        q = r * g.uniform(.80, 1.18); x, y = x + g.normal(0, r * .13), y + g.normal(0, r * .13); tx, ty = ny, -nx; cc = np.array(c[i % len(c)] if isinstance(c, list) else c, float) * g.uniform(.92, 1.04)
        if kind == "dot": m.dot(x, y, q, np.clip(cc, 0, 255), a)
        elif kind == "dash": m.brush(np.array([[x - tx * gap * .30, y - ty * gap * .30], [x + tx * gap * .30, y + ty * gap * .30]]), [q * 1.1, q * 1.5], np.clip(cc, 0, 255), a)
        elif kind == "bar": m.brush(np.array([[x - nx * q * 1.7, y - ny * q * 1.7], [x + nx * q * 1.7, y + ny * q * 1.7]]), [q * .8, q * 1.0], np.clip(cc, 0, 255), a)
        elif kind == "chain": m.line(np.array([(x + q * 1.35 * math.cos(t), y + q * 1.35 * math.sin(t)) for t in np.linspace(0, 6.283, 9)]), np.clip(cc, 0, 255), q * .62, a)
        else:
            P = {"tooth": [(-.46, -1), (.46, -1), (0, 1.1)], "diamond": [(-.44, 0), (0, 1.1), (.44, 0), (0, -1.1)]}[kind]; m.fill(np.array([(x + tx * u * gap + nx * v * r * 1.7, y + ty * u * gap + ny * v * r * 1.7) for u, v in P]), np.clip(cc, 0, 255), a)


def inside(m, P, rows, start=4.0, gap=7.0, seed=0):
    """Rows of marks that follow the outline inward, ring after ring. rows: (kind, colour, size, spacing); None leaves a ring bare."""
    P = np.asarray(P, float)[:, :2]; x0, y0 = P.min(0) - 3; w, h = (np.ptp(P, 0) + 7).astype(int); f = Art(int(w), int(h)); f.fill(P - (x0, y0), (255, 255, 255)); d = ndi.gaussian_filter(ndi.distance_transform_edt(f.px[..., 3] > 127), 1.6); k = 0
    while start + k * gap < d.max() - 1.2:
        q = rows[k % len(rows)]
        if q:
            for L in measure.find_contours(d, start + k * gap):
                if len(L) > 16: row(m, L[::3, ::-1] + (x0, y0), q[0], q[1], q[2], q[3], seed + k)
        k += 1


def lay(a, m, k=.95, wear=.55, seed=0, relief=5, floor=.42):
    """Marks on something painted already: they take its light, sink into its hollows and are worn away in places."""
    A = m.px[..., 3:4].astype(np.float32) / 255.0
    if A.max() == 0: return a
    base = a.px[..., :3].astype(np.float32); al = a.px[..., 3:4].astype(np.float32); lum = base.max(-1); sh = np.clip(ndi.gaussian_filter(lum, relief) / 118 + .16, floor, 1.12)[..., None] * np.clip(lum / np.maximum(ndi.gaussian_filter(lum, relief), 1), .72, 1.25)[..., None]
    yy, xx = np.mgrid[0:a.h, 0:a.w].astype(np.float32); n = noise(xx / 24 + seed, yy / 17, 3) * .6 + noise(xx / 7, yy / 6 + seed, 1) * .4; A = A * k * np.clip(1 - wear * step(.52, .74, n), 0, 1)[..., None] * (al > 180); c = m.px[..., :3] / np.maximum(m.px[..., 3:4] / 255.0, .01)
    a.px[..., :3] = np.clip(base * (1 - A) + c * sh * A, 0, al).astype(np.uint8); return a


BANDS = [[("dot", WHITE, 3.8, 11), ("line", YELLOW, 4.4, 0), ("dash", BLUE, 3.4, 15), ("line", YELLOW, 4.4, 0), ("dot", WHITE, 3.8, 11)],
         [("line", RED, 7.5, 0), ("dot", WHITE, 3.4, 10), ("tooth", YELLOW, 6.5, 15), ("line", RED, 7.5, 0), ("dot", TEAL, 4.0, 13)],
         [("dot", YELLOW, 4.0, 12), ("bar", WHITE, 3.0, 9), ("line", BLUE, 6, 0), ("dot", WHITE, 3.4, 10), ("dash", ORANGE, 3.6, 15)],
         [("line", GREEN, 6.5, 0), ("dot", WHITE, 3.6, 11), ("diamond", ORANGE, 6.5, 17), ("dot", WHITE, 3.6, 11), ("line", GREEN, 6.5, 0)]]


def bound(m, spine, widths, at, seed=0, lean=.55, gap=13, bands=None, reach=.94, bold=1.0):
    """Bands wound round a limb. at: where along it (0 foot .. 1 top) each group begins."""
    S = resample(spline(spine, False), 4); N = normals(S); W = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(widths)), widths) / 2
    for j, t0 in enumerate(at):
        for k, (kind, c, r, g) in enumerate((bands or BANDS)[(j + seed) % len(bands or BANDS)]):
            P = []
            for u in np.linspace(-reach, reach, 17):
                i = int(np.clip(t0 * len(S) + (k * gap + (u * lean * (-1) ** j + .30 * (1 - u * u)) * W[int(np.clip(t0 * len(S), 0, len(S) - 1))]) / 4, 0, len(S) - 1)); P.append(S[i] + N[i] * u * W[i])
            row(m, spline(P, False, 4), kind, c, r * bold, g * bold, seed * 31 + j * 7 + k)


# ------------------------------------------------------------------ flat figures, as on a wall: colour, a white edge, rows inside

def flat(m, P, c, rows, edge=WHITE, w=2.6, gap=6.5, seed=0): m.fill(P, c, .92); inside(m, P, rows, 5.0, gap, seed); m.brush(np.r_[P, P[:1]], [w, w * 1.15, w], edge, .97)
def at(P, x, y, s, flip=False): P = np.asarray(P, float); return np.c_[x + P[:, 0] * s * (-1 if flip else 1), y + P[:, 1] * s]


def deer_(m, x, y, s, c=ORANGE, c2=WHITE, flip=False, stag=True, seed=0):
    """Feet at (x, y); about 150 high at s = 1, antlers more."""
    f = lambda p: at(spline(p), x, y, s, flip); l = lambda p, w, q=c: m.brush(at(spline(p, False), x, y, s, flip), [w * s, w * s * .7], q, .95); R = [("dot", c2, 2.0 * s, 7 * s), ("dash", YELLOW, 1.7 * s, 9 * s), ("dot", BLACK, 1.6 * s, 7 * s)]
    for p in ([(-52, -66), (-60, -34), (-50, 0)], [(-38, -62), (-34, -32), (-40, 0)], [(38, -62), (44, -32), (36, 0)], [(52, -66), (60, -36), (58, 0)]): l(p, 9)
    flat(m, f([(-66, -84), (-40, -104), (4, -100), (44, -108), (62, -90), (54, -64), (14, -56), (-34, -58), (-60, -62)]), c, R, w=2.4 * s, gap=7 * s, seed=seed); flat(m, f([(40, -100), (56, -130), (62, -160), (78, -172), (104, -160), (112, -150), (92, -144), (80, -118), (64, -84)]), c, [("bar", c2, 1.7 * s, 6 * s), ("dot", YELLOW, 1.6 * s, 7 * s)], w=2.4 * s, gap=7 * s, seed=seed + 1)
    flat(m, f([(62, -164), (46, -176), (42, -166), (58, -156)]), c, [], w=1.8 * s); m.dot(*at([(84, -158)], x, y, s, flip)[0], 3.4 * s, WHITE); m.dot(*at([(85, -158)], x, y, s, flip)[0], 1.7 * s, BLACK); l([(-66, -84), (-80, -78), (-76, -64)], 7)
    if stag:
        for p in ([(68, -168), (54, -200), (30, -222), (22, -250)], [(48, -208), (56, -232), (50, -252)], [(34, -220), (14, -226)], [(78, -170), (84, -204), (106, -226), (112, -254)], [(88, -208), (76, -232), (84, -254)], [(104, -224), (124, -230)]): l(p, 5.5, YELLOW); row(m, at(spline(p, False), x, y, s, flip), "dot", RED, 1.5 * s, 7 * s, seed)


def bird_(m, x, y, s, c=BLUE, c2=YELLOW, flip=False, seed=0, tail=ORANGE):
    f = lambda p: at(spline(p), x, y, s, flip)
    for lx in (2, 14): m.brush(at([(lx, -18), (lx + 2, 0)], x, y, s, flip), [2.6 * s, 2.2 * s], YELLOW)
    for k, q in enumerate((tail, c2, tail)): flat(m, f([(-26, -30 + k * 3), (-62, -34 + k * 11), (-88, -30 + k * 15), (-60, -22 + k * 12)]), q, [("dot", WHITE, 1.5 * s, 7 * s)], w=1.6 * s, seed=k)
    flat(m, f([(-34, -26), (-10, -52), (22, -58), (36, -44), (26, -22), (2, -12), (-20, -14)]), c, [("dot", WHITE, 1.9 * s, 6.5 * s), ("dash", c2, 1.7 * s, 9 * s), ("dot", tail, 1.7 * s, 7 * s)], w=2.2 * s, gap=6.5 * s, seed=seed); flat(m, f([(14, -54), (24, -76), (44, -78), (52, -64), (40, -50), (28, -46)]), c, [("dot", c2, 1.5 * s, 6 * s)], w=2.2 * s, seed=seed + 1)
    m.fill(at([(50, -70), (68, -62), (49, -58)], x, y, s, flip), YELLOW); m.dot(*at([(40, -66)], x, y, s, flip)[0], 3.6 * s, WHITE); m.dot(*at([(41, -66)], x, y, s, flip)[0], 1.8 * s, BLACK)
    flat(m, f([(-20, -34), (4, -46), (22, -38), (2, -24)]), c2, [("bar", RED, 1.5 * s, 6 * s)], w=1.8 * s, seed=seed + 2)


def fish_(m, x, y, s, c=TEAL, c2=ORANGE, flip=False, seed=0):
    f = lambda p: at(spline(p), x, y, s, flip); flat(m, f([(-46, 0), (-76, -20), (-66, 0), (-76, 20)]), c2, [("dot", WHITE, 1.5 * s, 7 * s)], w=2 * s); flat(m, f([(-52, 0), (-18, -22), (24, -20), (54, 0), (24, 18), (-18, 20)]), c, [("dash", WHITE, 1.8 * s, 9 * s), ("dot", c2, 2.0 * s, 7 * s), ("dash", YELLOW, 1.6 * s, 9 * s)], w=2.2 * s, gap=6 * s, seed=seed); m.dot(*at([(38, -4)], x, y, s, flip)[0], 3.4 * s, WHITE); m.dot(*at([(39, -4)], x, y, s, flip)[0], 1.7 * s, BLACK)


def tree_(m, x, y, h, bark=RED, leaf=(GREEN, YELLOW, TEAL), seed=0, spread=1.0, flowers=WHITE):
    """A painted tree: a trunk of rows, boughs that part, leaves in pairs along them."""
    r = RG(seed); W = h * .085; B = [spline([(x + k * W * .25, y - h * .30), (x + k * h * .085 * spread, y - h * .58), (x + k * h * .165 * spread, y - h * (.97 - .050 * k * k))], False) for k in range(-3, 4)]
    for P in B: m.fill(kit.stroke_poly(P, np.linspace(W * .5, h * .008, len(P))), bark, .95); row(m, P, "dot", WHITE, h * .0052, h * .022, 3)
    P = spline([(x - W * 1.7, y), (x - W * .75, y - h * .16), (x - W * .62, y - h * .40), (x, y - h * .46), (x + W * .62, y - h * .40), (x + W * .75, y - h * .16), (x + W * 1.7, y)]); flat(m, P, bark, [("dot", WHITE, h * .0085, h * .028), ("line", YELLOW, h * .009, 0), ("dash", BLACK, h * .008, h * .034)], w=h * .010, gap=h * .026)
    for P in B:
        S = resample(P[len(P) // 4:], h * .044); N = normals(S)
        for j in range(1, len(S)):
            for s in (-1, 1): d = S[j] - S[j - 1]; d = d / (np.linalg.norm(d) + 1e-6); q = S[j] + (N[j] * s * .85 + d * .55) * h * .058; L = kit.stroke_poly(np.array([S[j], (S[j] + q) / 2, q]), [h * .004, h * .031, h * .003]); m.fill(L, leaf[(j + (s > 0)) % len(leaf)], .96); m.line(np.array([S[j], S[j] * .25 + q * .75]), WHITE, h * .0045, .9)
        if flowers:
            for t in np.linspace(0, 6.283, 6)[:-1]: m.dot(S[-1][0] + h * .018 * math.cos(t), S[-1][1] - h * .01 + h * .018 * math.sin(t), h * .011, flowers)
            m.dot(S[-1][0], S[-1][1] - h * .01, h * .009, ORANGE)


def border(m, x0, x1, y, h, kind=0):
    """A band after digna."""
    m.fill(np.array([[x0, y], [x1, y], [x1, y + h], [x0, y + h]]), (RED, BLACK, YELLOW)[kind], .94); L = lambda v: np.array([[x0 + 3, y + h * v], [x1 - 3, y + h * v]]); n = max(2, round((x1 - x0) / (h * .72))); g = (x1 - x0 - 6) / n
    row(m, L(.09), "line", WHITE, h * .06); row(m, L(.91), "line", WHITE, h * .06)
    if kind == 0: row(m, L(.52), "tooth", [WHITE, YELLOW], h * .17, g, 1); 
    elif kind == 1: row(m, L(.5), "diamond", [ORANGE, TEAL, YELLOW], h * .18, g, 1); row(m, L(.5), "dot", WHITE, h * .05, g, 1)
    else: row(m, L(.33), "dot", RED, h * .07, g * .5, 1); row(m, L(.5), "line", BLACK, h * .05); row(m, L(.67), "dot", BLUE, h * .07, g * .5, 2)


# ------------------------------------------------------------------ surfaces the whole game stands on

TRUNKS = {"a": ([(370, 1770), (356, 1420), (406, 960), (376, 480), (426, -20)], [300, 210, 176, 160, 150]), "b": ([(410, 1770), (386, 1380), (320, 940), (360, 470), (290, -20)], [230, 156, 132, 118, 104]), "c": ([(340, 1770), (400, 1360), (450, 1000), (350, 600), (370, 260), (440, -20)], [380, 280, 236, 206, 200, 210])}


def bark(a, kind, figure=True):
    """What is painted on the great trunks: bands wound round them and one creature on each."""
    if not figure: return a                                                                 # ordinary trees are only trees (0.70)
    P, W = TRUNKS[kind]; m = Art(a.w, a.h); bound(m, P, W, {"a": (.13, .66), "b": (.15, .64), "c": (.12, .70)}[kind], "abc".index(kind), gap=21, bold=1.55)
    if kind == "a": deer_(m, 372, 1290, 1.0, WHITE, RED)
    elif kind == "b": bird_(m, 362, 1250, 1.05, BLUE, YELLOW)
    else: bird_(m, 436, 1180, 1.55, TEAL, YELLOW, True, tail=ROSE); fish_(m, 420, 1290, 1.35, BLUE, ORANGE)
    return lay(a, m, .97, .34, ord(kind), floor=.66)


def small_bark(a, spine, widths, ats=(.2, .6), seed=0, gap=11, k=.95): m = Art(a.w, a.h); bound(m, spine, widths, ats, seed, gap=gap); return lay(a, m, k, .40, seed, floor=.58)


EARTH = {"forest": (RED, YELLOW, WHITE, TEAL), "river": (BLUE, YELLOW, WHITE, TEAL), "bamboo": (GREEN, YELLOW, WHITE, RED), "night": (BLUE, ROSE, WHITE, TEAL), "ruin": (RED, YELLOW, WHITE, BLUE), "heart": (ORANGE, YELLOW, WHITE, RED)}


def earth(a, x0, y0, lines, air="forest", seed=0, where=()):
    """Rows of colour in the cut face of the ground, a hand's breadth under the moss. Only in the stretches of where (0.70): ordinary earth is bare, so that paint is seen where it is."""
    c = EARTH[air]; m = Art(a.w, a.h); m.c.translate(-x0, -y0)
    ROWS = [("dot", c[2], 4.8, 17), ("diamond", [c[1], c[2], c[3]], 8.0, 27), ("line", c[0], 7.0, 0), ("dash", c[3], 5.2, 26), ("dot", c[2], 4.2, 17)]; D = [0, 22, 42, 58, 76]
    for q, L in enumerate(lines):
        S = resample(np.asarray(L, float)[:, :2], 22); T = np.gradient(S, axis=0); ok = np.abs(T[:, 1]) < np.abs(T[:, 0]) * 1.1; on = noise(S[:, 0] / 620 + seed * 3.7 + q * 9, np.full(len(S), seed + q * 5.3), 1) + .10 * np.sin(S[:, 0] / 410) > .41; on = np.any([(S[:, 0] > a_) & (S[:, 0] < b_) for a_, b_ in where], axis=0) if len(where) else on & False; good = ok & on; i = 0
        while i < len(S):
            if not good[i]: i += 1; continue
            j = i
            while j + 1 < len(S) and good[j + 1]: j += 1
            if j - i > 8 and S[j, 0] > x0 - 40 and S[i, 0] < x0 + a.w + 40:
                P = S[i:j + 1]; u = np.linspace(0, 1, len(P)); wave = 11 * np.sin(P[:, 0] / 88 + q) + 6 * np.sin(P[:, 0] / 37)
                for k, (kind, col_, r, g) in enumerate(ROWS): cut_ = int(abs(k - 2) * 3) + (int(P[0, 0]) + k * 7) % 4; R = P[cut_:len(P) - cut_]; w_ = wave[cut_:len(P) - cut_]; row(m, R + np.c_[np.zeros(len(R)), 82 + D[k] + w_], kind, col_, r, g, int(abs(S[i, 0])) % 9973 + k)
            i = j + 1
    return lay(a, m, .92, .50, seed, 7, .50)


# ------------------------------------------------------------------ painted things

def slab(k):
    """A standing slab of old wall, painted: deer under a tree; birds in a bough; the river's own."""
    w, h = 560, 400; a = Art(w, h); g = (RED, BLACK, BLUE)[k]; Q_.Study.on(a, seed=k * 5 + 2).form([(20, 384), (12, 250), (24, 120), (60, 86), (180, 78 + 8 * k), (330, 70), (470, 84), (526, 102), (546, 200), (540, 384)], C_[("clay", "brown", "sand")[k]], 60, size=.8, rim=1, contour=1.2); m = Art(w, h)
    P = spline([(56, 116), (170, 108), (400, 110), (504, 118, 1), (508, 250), (502, 350, 1), (280, 354), (58, 350, 1), (52, 230)]); m.fill(P, np.array(g) * (.62, 1.0, .55)[k], .92); border(m, 66, 494, 118, 26, (2, 0, 0)[k]); border(m, 66, 494, 318, 26, (0, 2, 1)[k])
    if k == 0: tree_(m, 280, 316, 170, YELLOW, (GREEN, WHITE, TEAL), 1, 1.15); deer_(m, 150, 314, .62, ORANGE); deer_(m, 412, 314, .62, WHITE, RED, True, seed=4)
    elif k == 1:
        B = spline([(74, 300), (180, 262), (320, 258), (480, 196)], False); m.fill(kit.stroke_poly(B, [16, 12, 9, 4]), RED); row(m, B, "dot", WHITE, 2.2, 9)
        S = resample(B, 26); N = normals(S)
        for j in range(1, len(S)):
            for s in (-1, 1): q = S[j] + (N[j] * s * .9 + (.5, -.1)) * 26; m.fill(kit.stroke_poly(np.array([S[j], (S[j] + q) / 2, q]), [2, 15, 1]), (GREEN, YELLOW, ORANGE)[(j + s) % 3]); m.line(np.array([S[j], q * .8 + S[j] * .2]), WHITE, 1.8)
        bird_(m, 196, 254, .92, BLUE, YELLOW); bird_(m, 352, 246, .82, ROSE, WHITE, True, 5, TEAL)
    else:
        for j in range(4): row(m, np.array([[70 + i * 12, 292 - j * 9 + 7 * math.sin(i * .5 + j * .6)] for i in range(36)]), ("dot", "line", "dash", "dot")[j], (WHITE, TEAL, YELLOW, WHITE)[j], (2.4, 3, 2.2, 2)[j], 9, j)
        fish_(m, 170, 200, .98, ORANGE, YELLOW, seed=1); fish_(m, 388, 186, .9, TEAL, ROSE, True, 2); fish_(m, 292, 238, .66, YELLOW, RED, False, 3)
    lay(a, m, .98, .42, 40 + k)
    for x in range(40, 530, 26): foliage(a, [(x, 90 + 6 * math.sin(x), 20, 8)], 15, LEAF_GREEN if x % 3 else LEAF_GOLD, x, 1, heart=0)
    rooted(a, 372, k + 5); return a, dict(foot=372)


def pots():
    """Three clay jars and a basket."""
    a = Art(420, 210); s = Q_.Study.on(a, seed=3)
    for k, (x, y, q, c) in enumerate(((78, 190, .92, "clay"), (182, 194, 1.12, "red"), (296, 190, .84, "clay"))):
        P = [(x + v[0] * q, y + v[1] * q, *v[2:]) for v in ((-24, 0), (-52, -32), (-54, -66), (-28, -96), (-22, -104, 1), (22, -104, 1), (28, -96), (54, -66), (52, -32), (24, 0))]
        def pat(m, x=x, y=y, q=q, k=k):
            arc = lambda v, d=9: spline([(x - 58 * q, y + v * q), (x, y + (v + d) * q), (x + 58 * q, y + v * q)], False)
            for v, kind, col_, r, g in ((-88, "dot", WHITE, 2.4, 9), (-77, "line", YELLOW, 3, 0), (-60, ("tooth", "diamond", "bar")[k], WHITE, 7, 15), (-60, "dot", (TEAL, BLUE, ORANGE)[k], 2.2, 15), (-42, "line", YELLOW, 3, 0), (-32, "dot", WHITE, 2.4, 9), (-20, "dash", BLACK, 2.2, 12)): row(m, arc(v), kind, col_, r * q, g * q, k)
        s.form(P, C_[c], 46, pat, size=.45, rim=.95, contour=.8); s.form([(x - 25 * q, y - 104 * q), (x, y - 112 * q), (x + 25 * q, y - 104 * q), (x, y - 98 * q)], C_["black"], 6, size=.3, rim=.3, contour=.4)
    s.form([(346, 126), (412, 124), (404, 190, 1), (380, 197), (356, 190, 1)], C_["sand"], 26, lambda m: [row(m, np.array([[344, 138 + j * 12], [380, 143 + j * 12], [416, 138 + j * 12]]), "dash", (BLACK if j % 2 else WHITE), 2, 9, j) for j in range(5)], size=.4, contour=.7); s.form([(340, 126), (378, 118), (416, 125), (378, 134)], C_["sand"], 8, size=.3, contour=.6)
    foliage(a, [(44, 192, 26, 8), (240, 197, 30, 8), (350, 196, 22, 7)], 15, LEAF_GREEN, 2, 1, heart=0); return a, dict(foot=194)


def leafy(k):
    """A plant of colour: broad leaves with a dotted rib. blue, red, gold."""
    a = Art(340, 300); r = RG(k); c = (("blue", "teal"), ("red", "orange"), ("yellow", "green"))[k]; s = Q_.Study.on(a, seed=k * 9); n = 9
    for j in np.argsort(-np.abs(np.arange(n) - 4)):
        g = (j - 4) * .33 + r.normal(0, .05); L = (228 - 19 * abs(j - 4)) * r.uniform(.86, 1.08); M = spline([(170 + g * 14, 288), (170 + g * L * .42, 288 - L * .62), (170 + g * L * .78, 288 - L * (.98 - .22 * abs(g)))], False); W = L * .15
        P = kit.stroke_poly(M, [3, W * .7, W, W * .72, 1.5]); s.form(resample(P, 8), C_[c[j % 2]], 16, lambda m, M=M, j=j: (m.brush(M, [2.6, 1.6], WHITE, .9), row(m, M[:-3] + (W * .22, 0), "dot", (YELLOW, WHITE)[j % 2], 2.2, 9, j), row(m, M[:-3] - (W * .22, 0), "dot", (YELLOW, WHITE)[j % 2], 2.2, 9, j + 1)), size=.36, rim=.8, contour=.55, patch=.7)
    if k == 1:
        for x, y, q in ((120, 70, 17), (214, 52, 19), (172, 34, 15)): a.brush(spline([(170, 280), (170 + (x - 170) * .4, 170), (x, y)], False), [4, 3], (72, 92, 36)); flower_(a, x, y, q, WHITE, ORANGE)
    return a, dict(foot=282)


def flower_(a, x, y, q, c, heart):
    for t in range(5): g = t * 1.2566 + .3; one_leaf(a, x, y, q * 1.7, math.degrees(g), np.array(c) * (.94 if t % 2 else .84), .52, 0, vein=True)
    a.dot(x, y, q * .36, heart); a.dot(x + 1, y - 1, q * .16, YELLOW)


def hang(k):
    """What hangs from the boughs: strings of leaves, one with flowers, one with red berries."""
    a = Art(300, 460); r = RG(k + 4)
    for j in range(5):
        x = 46 + j * 52 + r.normal(0, 8); H = r.uniform(230, 440); P = spline([(x, 0), (x + r.normal(0, 14), H * .5), (x + r.normal(0, 20), H)], False); a.brush(P, [4, 1.5], (52, 34, 20)); S = resample(P, 26); pal = (LEAF_GREEN, LEAF_GOLD, LEAF_RUST)[(j + k) % 3 if j % 2 else 0]
        for i in range(1, len(S)):
            for s in (-1, 1): L = one_leaf(a, *map(float, S[i]), 34 * (1 - .35 * i / len(S)), 90 - s * 48 + r.normal(0, 9), ramp(np.array(np.clip(.42 + .16 * s + r.normal(0, .08), 0, 1)), *pal), .40, vein=True)
            if (j + k) % 2 == 0 and i % 2: (flower_(a, S[i, 0] + r.normal(0, 8), S[i, 1], 11, WHITE, ORANGE) if k != 1 else [a.dot(S[i, 0] + dx, S[i, 1] + dy, 7, (178 + dy, 44, 28)) or a.dot(S[i, 0] + dx + 2, S[i, 1] + dy - 3, 2.2, (255, 190, 130)) for dx, dy in ((-8, 8), (8, 12), (-1, 21))])
    return a, {}


# ------------------------------------------------------------------ the forest's people: three frames each: at rest, looking up, busy

def sheet(n, w, h, f):
    a = Art(w * n, h)
    for k in range(n): b = Art(w, h); f(b, k); a.c.save(); a.c.drawImage(b.image(), k * w, 0); a.c.restore()
    return a, dict(frames=n, foot=h - 8)


def F(s, P, c, vol, rows=None, size=.36, gap=6.5, start=5.0, **k):
    s.form(P, C_[c] if isinstance(c, str) else c, vol, (lambda m: inside(m, spline(P) if not isinstance(P, np.ndarray) else P, rows, start, gap)) if rows else None, size=size, **{**dict(rim=.9, contour=.7, patch=.8, edge=.4), **k})


def eye_(a, x, y, r=4.4, shut=False):
    if shut: a.brush(np.array([[x - r, y], [x, y + r * .5], [x + r, y - r * .2]]), [1, 2, 1], BLACK)
    else: a.dot(x, y, r, BLACK); a.dot(x, y, r * .78, WHITE); a.dot(x + r * .2, y, r * .46, BLACK)


def peacock(a, k):
    a.c.translate(24, 0); s = Q_.Study.on(a, seed=k); cx, cy = 240, 262; up = (0, -10, 12)[k]; ox, oy = cx - 26, cy + 14; sway = (0, 2.5, -2.5)[k]
    a.fill(np.array([(ox, oy)] + [(ox + 196 * math.cos(math.radians(g)), oy + 196 * math.sin(math.radians(g))) for g in np.linspace(186 + sway, 354 + sway, 40)]), (34, 58, 38), .90)
    for ring, (R, n, e) in enumerate(((212, 15, 20), (166, 13, 17), (124, 10, 14), (86, 8, 10))):
        for j in range(n):
            g = math.radians(183 + sway + (j + .5) * 174 / n); x, y = ox + R * math.cos(g), oy + R * math.sin(g); row(a, np.array([[ox + 40 * math.cos(g), oy + 40 * math.sin(g)], [x, y]]), "dot", (YELLOW, WHITE, TEAL)[(j + ring) % 3], 1.8, 8, j)
            for q, c in ((1.0, (24, 50, 34)), (.86, GREEN), (.64, YELLOW), (.46, ORANGE if ring % 2 else RED), (.30, BLUE)): a.fill(np.array([(x + e * q * (math.cos(t) * math.cos(g) * 1.2 - math.sin(t) * math.sin(g)), y + e * q * (math.cos(t) * math.sin(g) * 1.2 + math.sin(t) * math.cos(g))) for t in np.linspace(0, 6.283, 18)[:-1]]), np.array(c) * (.74 + .30 * (j / n)))
            a.dot(x, y, e * .12, WHITE)
    touch(a, 0, 0, a.w, 300, .6, 1.0, k, .30); a.c.translate(52, 0)
    for x in (182, 204): a.brush(np.array([[x, 300], [x + 3, 332], [x + 1, 350]]), [5, 4, 4], (168, 104, 44)); a.brush(np.array([[x - 7, 351], [x + 14, 351]]), [3, 3], (168, 104, 44))
    F(s, [(120, 292), (144, 262), (190, 244), (232, 252), (240, 284), (212, 310), (164, 314), (134, 306)], "blue", 30, [("dot", WHITE, 2.3, 8), ("dash", YELLOW, 2.0, 11), ("dot", TEAL, 2.2, 8)], gap=7); F(s, [(136, 284), (172, 262), (206, 272), (182, 296), (150, 300)], "orange", 12, [("bar", WHITE, 1.8, 7), ("dot", RED, 1.8, 7)])
    N = [(206, 262), (228, 214), (236 + up * .3, 176 + up), (250, 158 + up), (270, 160 + up), (274, 174 + up), (260, 186 + up), (256, 224), (244, 280), (222, 288)]; F(s, N, "blue", 18, [("dot", WHITE, 2.0, 7), ("dot", YELLOW, 1.8, 8)], gap=6.5)
    for g in (-24, -6, 12): t = math.radians(g - 96); p = (258, 160 + up); q = (258 + 26 * math.cos(t), 160 + up + 26 * math.sin(t)); a.line(np.array([p, q]), (40, 60, 66), 1.8); a.dot(*q, 3.4, TEAL)
    a.fill(np.array([[272, 163 + up], [292, 170 + up], [271, 175 + up]]), (196, 140, 62)); eye_(a, 259, 167 + up, 4.2); a.c.translate(-76, 0)


def langur(a, k):
    """Grey langur, sitting; black face, tail hanging in a loop."""
    s = Q_.Study.on(a, seed=k + 20); hx, hy = ((150, 66), (156, 58), (142, 72))[k]
    T = spline([(74, 206), (36, 214), (20, 178), (40, 140), (30, 96), (52, 74)] if k != 2 else [(74, 206), (34, 210), (14, 172), (30, 130), (14, 92), (34, 66)], False); s.form(resample(kit.stroke_poly(T, [15, 13, 11, 9]), 8), C_["sand"], 7, lambda m: row(m, T, "dash", WHITE, 2, 11), size=.3, contour=.6)
    F(s, [(74, 214), (66, 160), (88, 112), (122, 90), (148, 104), (152, 150), (142, 196), (128, 218)], "sand", 32, [("dash", WHITE, 2.1, 10), ("dot", RED, 2.0, 8), ("dash", BLACK, 1.7, 10)], gap=7.5); F(s, [(94, 218), (92, 176), (124, 152), (156, 162), (164, 192), (150, 216), (178, 220), (176, 228), (110, 228)], "sand", 18, [("dot", WHITE, 2.0, 8), ("dash", BLACK, 1.7, 10)])
    arm = {0: [(128, 118), (158, 150), (172, 190)], 1: [(128, 118), (156, 152), (170, 192)], 2: [(128, 118), (172, 124), (164, 90)]}[k]; s.form(resample(kit.stroke_poly(spline(arm, False), [20, 16, 11]), 8), C_["sand"], 8, lambda m: row(m, spline(arm, False), "bar", WHITE, 2, 8), size=.3); a.dot(*arm[-1], 7, (44, 32, 28))
    F(s, [(hx - 34, hy + 4), (hx - 24, hy - 26), (hx + 2, hy - 36), (hx + 24, hy - 22), (hx + 30, hy + 4), (hx + 14, hy + 28), (hx - 16, hy + 28)], "white", 20, [("bar", BLACK, 1.5, 7), None], gap=8); F(s, [(hx - 2, hy - 14), (hx + 20, hy - 16), (hx + 30, hy + 2), (hx + 32, hy + 16), (hx + 16, hy + 24), (hx, hy + 14)], "black", 10, size=.25, rim=.5)
    eye_(a, hx + 14, hy - 3, 4.4, k == 2); a.brush(np.array([[hx + 20, hy + 14], [hx + 28, hy + 13]]), [1, 2], (150, 100, 80)); s.form([(hx - 32, hy - 4), (hx - 40, hy - 12), (hx - 38, hy + 6), (hx - 28, hy + 10)], C_["black"], 5, size=.2, rim=.4, contour=.4)


def owl(a, k):
    s = Q_.Study.on(a, seed=k + 40)
    F(s, [(26, 60), (34, 24), (60, 18), (86, 24), (94, 60), (86, 104), (60, 122), (34, 104)], "brown", 26, [("dash", WHITE, 1.8, 8), ("dot", YELLOW, 1.9, 7), ("bar", BLACK, 1.5, 7)], gap=6); F(s, [(42, 74), (60, 66), (78, 74), (74, 104), (60, 114), (46, 104)], "white", 12, [("tooth", RED, 2.4, 8), ("dot", BLACK, 1.3, 6)], gap=6.5)
    for d in (-1, 1): a.fill(np.array([[60 + d * 18, 26], [60 + d * 30, 8], [60 + d * 32, 34]]), (96, 54, 30)); row(a, np.array([(60 + d * 15 + 14.5 * math.cos(t), 48 + 14.5 * math.sin(t)) for t in np.linspace(0, 6.283, 20)]), "dot", ORANGE, 1.8, 6); a.dot(60 + d * 15, 48, 11.5, WHITE if k != 2 else (150, 100, 58)); a.dot(60 + d * 15 + (4 if k == 1 else 0), 48, 6 if k != 2 else 0.1, BLACK); (a.brush(np.array([[60 + d * 15 - 9, 48], [60 + d * 15, 52], [60 + d * 15 + 9, 48]]), [1, 2.4, 1], BLACK) if k == 2 else a.dot(60 + d * 15 + 2 + (4 if k == 1 else 0), 45, 2, WHITE))
    a.fill(np.array([[55, 56], [65, 56], [60, 68]]), YELLOW); [a.brush(np.array([[x, 118], [x, 128]]), [4, 3], (176, 116, 46)) for x in (50, 56, 64, 70)]


def perched(c, c2, c3, beak, long=1.0, crest=False):
    def f(a, k):
        s = Q_.Study.on(a, seed=k + 60); d = (0, -5, 7)[k]; F(s, [(40, 70), (10, 70 + 30 * long), (2, 78 + 34 * long), (22, 78 + 30 * long), (52, 84)], c3, 7, [("dot", WHITE, 1.4, 6)], size=.25, start=4)
        F(s, [(34, 76), (44, 48), (70, 34), (92, 44), (94, 68), (76, 88), (50, 90)], c2, 18, [("dot", WHITE, 1.8, 6.5), ("dash", RED, 1.5, 8)], gap=6, size=.3); F(s, [(66, 48 + d * .4), (68, 26 + d), (82, 14 + d), (100, 18 + d), (106, 32 + d), (96, 46 + d * .6), (82, 54)], c, 14, [("dot", YELLOW, 1.4, 6)], size=.28)
        F(s, [(30, 80), (42, 58), (66, 52), (80, 62), (66, 78), (44, 84)], c, 10, [("bar", WHITE, 1.5, 6), ("dot", YELLOW, 1.5, 6)], size=.28, start=4, gap=5.5)
        if beak == "long": a.fill(np.array([[104, 24 + d], [138, 32 + d], [104, 36 + d]]), (60, 38, 30))
        elif beak == "hook": a.fill(spline([(103, 20 + d), (118, 26 + d), (114, 40 + d), (103, 36 + d)]), (206, 52, 34)); a.brush(spline([(72, 44 + d * .5), (86, 50 + d * .4), (100, 42 + d * .6)], False), [2.6, 3], ROSE)
        else: a.fill(np.array([[104, 24 + d], [118, 30 + d], [103, 35 + d]]), YELLOW)
        eye_(a, 93, 26 + d, 4.2, False); [a.brush(np.array([[x, 86], [x + 1, 98]]), [2.8, 2.4], (150, 90, 44)) for x in (62, 72)]
    return f


def tortoise(a, k):
    s = Q_.Study.on(a, seed=k + 80); q = (0, 5, -5)[k]
    for x, d in ((52, q), (150, -q)): F(s, [(x - 14, 86), (x + 14, 86), (x + 16 + d, 114), (x - 12 + d, 114)], "yellow", 9, [("dot", BLACK, 1.6, 7)], size=.25)
    hy = (72, 60, 80)[k]; F(s, [(166, 84), (184, hy - 8), (204, hy - 12), (216, hy), (206, hy + 12), (186, hy + 14), (170, 98)], "yellow", 11, [("dot", RED, 1.6, 7)], size=.25); eye_(a, 204, hy - 2, 3.6, k == 2)
    P = [(18, 92), (32, 48), (70, 20), (112, 16), (152, 36), (176, 74), (180, 92, 1), (98, 102)]
    def pat(m):
        inside(m, spline(P), [("dot", WHITE, 2.2, 8)], 6, 400)
        for x, y, r, c in ((66, 62, 23, RED), (106, 52, 25, BLUE), (144, 68, 20, RED), (40, 82, 12, GREEN), (88, 86, 12, GREEN), (124, 88, 12, YELLOW)): D = np.array([(x - r, y), (x, y - r * .9), (x + r, y), (x, y + r * .9)]); m.fill(D, c, .95); m.line(D, WHITE, 2.4, closed=True); m.fill((D - (x, y)) * .5 + (x, y), YELLOW if c != YELLOW else ORANGE); m.dot(x, y, r * .16, WHITE)
    s.form(P, C_["teal"], 36, pat, size=.36, contour=.8)


def porcupine(a, k):
    s = Q_.Study.on(a, seed=k + 90); r = RG(3)
    for j in range(70): t = j / 69; b = np.array([40 + 118 * t, 88 - 50 * math.sin(math.pi * (.10 + .74 * t))]); g = math.radians(200 + 56 * t + r.normal(0, 7) + (6 if k == 1 else 0)); L = r.uniform(40, 66) * (1 - .35 * t); e = b + (math.cos(g) * L, math.sin(g) * L); a.brush(np.array([b, e]), [4.2, 1.0], (52, 32, 26)); [a.brush(np.array([b * (1 - u) + e * u, b * (1 - u - .13) + e * (u + .13)]), [3.2, 2.6], WHITE if j % 3 else ORANGE) for u in (.35, .70)]
    for x in (70, 92, 140, 156): a.brush(np.array([[x, 98], [x + (3 if (x // 10 + k) % 2 else -3), 118]]), [9, 7], (66, 38, 26))
    hy = (84, 74, 96)[k]; F(s, [(34, 92), (56, 62), (100, 46), (146, 54), (172, hy - 16), (196, hy - 2), (206, hy + 8), (188, hy + 16), (160, 108), (100, 112), (52, 108)], "red", 28, [("dot", WHITE, 2.1, 8), ("dash", YELLOW, 1.8, 10), ("dot", BLACK, 1.8, 8)], gap=7); eye_(a, 180, hy - 1, 3.8); a.dot(204, hy + 6, 4, BLACK); a.fill(spline([(156, hy - 18), (150, hy - 32), (166, hy - 28)]), (150, 62, 40))


def deer(a, k, stag=True):
    """Standing, painted all over; looks up, or bends to graze."""
    s = Q_.Study.on(a, seed=k + 100 + stag); y0 = a.h - 8; c = "orange" if stag else "yellow"; q = 1.0 if stag else .62; X = lambda p: [((150 if stag else 100) + (v[0] - 0) * q * 1.12, y0 + v[1] * q * 1.12, *v[2:]) for v in p]; R = [("dot", WHITE, 2.5 * q ** .5, 9 * q ** .5), ("dash", YELLOW if stag else RED, 2.0 * q ** .5, 11 * q ** .5), ("dot", RED if stag else WHITE, 2.1 * q ** .5, 9 * q ** .5), None]
    for p, dk in (([(-46, -70), (-56, -40), (-46, 0)], 1), ([(46, -70), (52, -36), (46, 0)], 1), ([(-58, -72), (-70, -38), (-62, 0)], 0), ([(58, -76), (68, -38), (60, 0)], 0)): M = spline(X(p), False); s.form(resample(kit.stroke_poly(M, [19 * q, 11 * q, 8.5 * q]), 7), C_["brown" if dk else c], 6, None if dk else (lambda m, M=M: row(m, M, "dot", WHITE, 1.8 * q ** .5, 9 * q)), size=.28, contour=.6)
    F(s, X([(-74, -88), (-50, -112), (0, -106), (50, -116), (72, -96), (64, -68), (16, -58), (-36, -60), (-66, -64)]), c, 34 * q, R, gap=8.4 * q ** .5)
    if k == 2: N, E, A = [(46, -106), (74, -98), (96, -60), (104, -34), (122, -18), (112, -6), (94, -14), (84, -36), (64, -64)], (104, -22), None
    else: d = -8 if k else 0; N, E, A = [(42, -108), (60, -142), (66, -176 + d), (84, -190 + d), (112, -176 + d), (122, -164 + d), (100, -156 + d), (88, -128), (70, -88)], (92, -174 + d), d
    if stag and A is not None:
        for p in ([(72, -184), (56, -218), (30, -240), (24, -272)], [(48, -226), (58, -250), (52, -272)], [(36, -236), (12, -244)], [(84, -186), (92, -222), (116, -244), (120, -276)], [(98, -230), (84, -254), (92, -278)], [(112, -240), (134, -250)]): M = spline(X([(u, v + A) for u, v in p]), False); a.brush(M, [9 * q, 6 * q, 3 * q], (122, 74, 36)); a.brush(M + (1, -1), [4 * q, 2 * q], (226, 176, 96)); row(a, M, "dot", WHITE, 1.4, 9)
    elif stag:
        for p in ([(96, -58), (124, -66), (146, -54), (164, -60)], [(126, -66), (134, -84)], [(92, -64), (112, -84), (138, -92), (150, -108)], [(118, -88), (116, -108)]): M = spline(X(p), False); a.brush(M, [8 * q, 6 * q, 3 * q], (122, 74, 36)); a.brush(M + (1, -1), [3.4 * q, 2 * q], (226, 176, 96))
    F(s, X(N), c, 15 * q, [("bar", WHITE, 1.8 * q ** .5, 8 * q ** .5), ("dot", YELLOW if stag else RED, 1.8 * q ** .5, 8 * q ** .5)], gap=7 * q ** .5); h = X([E])[0]; F(s, X([(N[2][0] - 2, N[2][1] + 4), (N[2][0] - 26, N[2][1] - 6), (N[2][0] - 28, N[2][1] + 8), (N[2][0] - 8, N[2][1] + 16)]) if k != 2 else X([(92, -62), (112, -74), (122, -66), (104, -52)]), c, 5, size=.2, contour=.5)
    eye_(a, h[0], h[1], 4.6 * q ** .4); n = X([(N[5][0] - 1, N[5][1] - 2)])[0] if k != 2 else X([(118, -10)])[0]; a.dot(n[0], n[1], 4 * q, BLACK); F(s, X([(-70, -94), (-86, -88), (-84, -66), (-74, -72)]), "white", 5, size=.2, contour=.4)


JOBS = {**{f"slab_{k}": (slab, k) for k in range(3)}, "pots": (pots,), **{f"leafy_{k}": (leafy, k) for k in range(3)}, **{f"hang_{k}": (hang, k) for k in range(3)},
        "peacock": (sheet, 3, 480, 364, peacock), "langur": (sheet, 3, 200, 240, langur), "owl": (sheet, 3, 120, 136, owl), "parrot": (sheet, 3, 150, 150, perched("green", "green", "teal", "hook", 1.35)), "kingfisher": (sheet, 3, 150, 150, perched("blue", "orange", "blue", "long", .4)), "finch": (sheet, 3, 150, 150, perched("red", "yellow", "red", "short", .7)),
        "tortoise": (sheet, 3, 230, 124, tortoise), "porcupine": (sheet, 3, 220, 130, porcupine), "stag": (sheet, 3, 360, 336, deer), "fawn": (sheet, 3, 230, 190, lambda a, k: deer(a, k, False))}


def run(name): fn, *k = JOBS[name]; a, info = fn(*k); a.save(f"{OUT}/{name}.webp", quality=90); return {name: {**info, "size": [a.w, a.h]}}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); want = sys.argv[1] if len(sys.argv) > 1 else ""; f = f"{OUT}/pieces.json"; book = json.load(open(f)) if os.path.exists(f) else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j]): book.update(r)
    json.dump(book, open(f, "w")); print(len(book), "entries")
