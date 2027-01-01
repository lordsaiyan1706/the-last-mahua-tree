"""
Chapter 1, "The Fading Bloom": terrain, props and animals.

    python3 art/studio/chapter1.py            everything (parallel)
    python3 art/studio/chapter1.py ground     only pieces whose name contains "ground"

The walkable line below is the single source for the painting AND the collision, so they cannot disagree.
"""
import os, sys, json
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gond as G_
HONOURED = None                                         # where the earth is painted: great trees, thresholds, places of the story. None: only where a road begins and ends
AIR = "forest"                                         # which colours lie in the earth (gond.EARTH)
from painterly import *
import kit
from rig import Rig

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = f"{ROOT}/game/assets/environment/chapter1"
PUT = 7168                                       # px of treetops put into the chase at x 14000 (0.39): all that lies behind them moved along
WORLD, TILE, MAHUA_X = 23000 + PUT, 1024, 21700 + PUT

# Stretches of ground, separated by chasms. (x, y) along the top; a third value 1 marks a hard corner (ledges).
_OLD = [(15240, 826), (15600, 850), (15880, 950), (16160, 1060), (16460, 1098), (16800, 1100), (17084, 1096, 1), (17100, 778, 1), (17400, 764), (17700, 770), (17990, 776, 1)]
LAND = [
    # woodland, a wall that only the scarf gets over (0.83), a gully, the next wall, the high ground, the hollow, the fading grove
    [(-300, 1350), (120, 1348), (360, 1306), (580, 1316), (820, 1362), (1010, 1400), (1190, 1530), (1390, 1566), (1570, 1536), (1760, 1420), (1930, 1352), (2200, 1334), (2470, 1330, 1), (2484, 1234, 1), (2700, 1222), (2900, 1220, 1), (2916, 764, 1), (3040, 766), (3180, 790, 1), (3200, 1330, 1), (3330, 1396), (3520, 1408), (3740, 1398), (3880, 1370, 1), (3900, 1056, 1), (4100, 1052), (4500, 1078), (4896, 1084, 1),
     (4912, 566, 1), (5150, 552), (5400, 560), (5560, 574, 1), (5580, 1210, 1), (5900, 1262), (6400, 1270), (6900, 1246), (7184, 1242, 1), (7200, 646, 1), (7520, 650), (7880, 716), (8200, 800), (8480, 832), (8620, 832, 1)],
    # the chase
    [(9240, 646, 1), (9500, 640), (9900, 636), (10150, 640, 1)],
    [(10790, 660, 1), (11000, 666), (11300, 760), (11620, 880), (11760, 884, 1)],
    [(12900, 800, 1), (13140, 800, 1), (13154, 704, 1), (13330, 700), (13560, 704, 1), (13574, 250, 1), (13780, 244), (14000, 250, 1)],
    # the vault, then the tree
    [(14950, 800, 1), (15100, 812)] + _OLD,
    # down into a hollow, and up the hill on which the Mahua stands (0.79)
    [(19320, 566, 1), (19560, 570), (19860, 648), (20180, 768), (20480, 842), (20760, 848), (21020, 792), (21280, 706), (21500, 652), (21700, 640), (21960, 648), (22240, 690), (22600, 752), (23300, 760)],
]
LAND = [[(q[0] + PUT, *q[1:]) if q[0] > 14500 else q for q in line] for line in LAND]
HONOURED = ((900, 1750), (6900, 7650), (17350 + PUT, 18250 + PUT), (MAHUA_X - 900, MAHUA_X + 700)) if __name__ == "__main__" else None
# Settings another chapter may change before painting its own ground
ROCKS = []                                       # free-standing rock: (top edge left to right, underside right to left)
BOTTOM, DEEPEST = 2300, 2140
SOIL = BARK_RED
DEEP_EARTH = (30, 17, 12)                        # what the ground sinks into; the scenes' Deep polygons carry the same colour
VAULT = (15500 + PUT, 16200 + PUT, 17700 + PUT, 18300 + PUT)              # where the ground is dark and damp: fades in, in, out, out
HANG, FADE = 640, (330, 600)                     # how far down the ground is painted, and where it sinks into the dark
if __name__ == "__main__": HANG, FADE, DEEPEST = 1500, (900, 1500), 1910          # here the earth is painted as far down as the camera ever looks (floor_line 1900); other chapters set their own
LOG_AT = 110                                     # the golden forest's log, moved along


def top_line(k):
    return spline(LAND[k], False, 30)


def deep(k):
    S = top_line(k)
    return np.r_[S, [[S[-1, 0] - (90 if k < len(LAND) - 1 else 0), BOTTOM], [S[0, 0] + (90 if k > 0 else 0), BOTTOM]]]


def rock(k):
    return spline(ROCKS[k][0] + ROCKS[k][1], True, 30)


def edges():
    """Every edge where things grow: the lands, then the tops of the rocks."""
    return [top_line(k) for k in range(len(LAND))] + [spline(r[0], False, 30) for r in ROCKS]


def _hash(ix, iy, k):
    h = (ix * 73856093 ^ iy * 19349663 ^ (k * 83492791 + 1013)) & 0x7fffffff
    h = (h ^ (h >> 13)) * 1274126177 & 0x7fffffff
    return ((h ^ (h >> 16)) & 0xffffff) / float(0x1000000)


STRATA = False                       # for lands of narrow pillars (ridge_of_winds.py)


class Earth:
    """Paints a window of the world. Every random choice is a function of world position, so windows join invisibly."""

    def __init__(self, x0, y0, w, h):
        self.x0, self.y0, self.w, self.h = x0, y0, w, h
        self.L = Layer(w, h)

    def soil(self, k, seed=7):
        if k >= len(LAND): poly = rock(k - len(LAND)); return self._soil(poly, resample(np.r_[poly, poly[:1]], 5), seed, True)
        poly, S = deep(k), resample(top_line(k), 5)
        side = [resample(np.array([S[-1], poly[-2]]), 5)[1:], resample(np.array([poly[-1], S[0]]), 5)[:-1]]
        R = np.r_[side[1], S, side[0]]                                              # the whole visible rim: left wall, top, right wall
        self._soil(poly, R, seed)

    def _soil(self, poly, R, seed, strata=None):
        strata = STRATA if strata is None else strata
        keep = (R[:, 0] > self.x0 - 700) & (R[:, 0] < self.x0 + self.w + 700)
        if not keep.any(): return
        m = Art(self.w, self.h); m.c.translate(-self.x0, -self.y0); m.fill(poly, (255, 255, 255))
        yy, xx = np.mgrid[self.y0:self.y0 + self.h, self.x0:self.x0 + self.w].astype(np.float32)
        d, i = cKDTree(R).query(np.c_[xx.ravel(), yy.ravel()], workers=2)
        t = np.gradient(R, axis=0); t /= np.maximum(1e-6, np.linalg.norm(t, axis=1))[:, None]
        t = ndi.gaussian_filter1d(t, 6, axis=0); ang = np.arctan2(t[i, 1], t[i, 0]).reshape(xx.shape)
        arc = np.r_[0, np.cumsum(np.linalg.norm(np.diff(R, axis=0), axis=1))]
        u, v = arc[i].reshape(xx.shape) + R[0, 0] * .37, d.reshape(xx.shape)
        if strata:                                                                   # deep inside a pillar the strokes run downward: following the nearest rim they met in the middle like a tunnel
            top = np.interp(xx[0], R[:, 0], R[:, 1]) if len(R) < 2 else np.array([R[np.abs(R[:, 0] - q) < 14, 1].min() if (np.abs(R[:, 0] - q) < 14).any() else yy[0, 0] for q in xx[0]])
            under = yy - top[None, :]; k_ = step(26, 95, np.minimum(v, under)) * step(40, 150, under)
            lean = np.pi / 2 + (noise(xx / 260 + 5, yy / 420 + 5, 3) - .5) * .55
            ang = np.where(np.abs(np.cos(ang)) > .5, ang, ang)
            two = np.exp(2j * ang) * (1 - k_) + np.exp(2j * lean) * k_; ang = (np.angle(two) / 2).astype(np.float32)          # strokes have no direction, only a slant
            u = u * (1 - k_) + (yy * .62 + 137) * k_; v0 = v; v = v * (1 - k_) + (np.abs(noise(xx / 170 + 9, yy / 900 + 9, 3) - .5) * 520 + xx * .55 % 1000) * k_
        o = seed * 3.7
        warp = (noise(xx / 230 + o, yy / 120 + o, 3) - .5) * 70
        a = ridge(u / 330 + o, (v + warp) / 52 + o, 0) ** 1.3
        b = ridge(u / 100 + o, (v + warp * 1.2) / 19 + o, 1)
        c = noise(xx / 15, yy / 8, 2)
        g = a * .56 + b * .30 + c * .14
        inside = m.px[..., 3] / 255.0
        H = 74 * (1 - np.exp(-v / 40)) + g * 26
        gy, gx = np.gradient(H); inv = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
        nx, ny, nz = -gx * inv, -gy * inv, inv
        lit = np.clip(nx * SUN[0] + ny * SUN[1] + nz * SUN[2], 0, 1)
        tone = np.clip(g * .85 + (noise(xx / 70 + o, yy / 50, 4) - .5) * .6, 0, 1)
        base = ramp(tone, *SOIL)
        up = -np.cos(ang) * 0 + np.abs(np.cos(ang))                                   # 1 on level ground, 0 on walls
        moss = step(.50, .72, .26 + .62 * up * np.exp(-v / 62) + (noise(xx / 84 + o, yy / 60 + o, 1) - .5) * .95 + (c - .5) * .22)
        fuzz = noise(xx / 5, yy / 5, 0) * .55 + noise(xx / 13, yy / 13, 2) * .45
        base = base * (1 - moss[..., None]) + ramp(fuzz * .9 + .05, *MOSS) * moss[..., None]
        occ = step(.12, .55, g) * (1 - moss) + (.5 + .5 * fuzz) * moss
        light = (COOL * (.55 + .45 * nz)[..., None] + WARM * (lit ** 1.25)[..., None] * 1.05) * (.36 + .64 * occ)[..., None]
        sink = 1 - (.50 * step(120, 900, under) if strata else .66 * step(80, 560, v))
        self.L.put(0, 0, (blocks(base * light) * sink[..., None]).astype(np.float32), inside.astype(np.float32), ang.astype(np.float32))
        self.v = v

    def root(self, pts, widths, seed, palette=BARK):
        self.L.tube([(x - self.x0, y - self.y0) for x, y in pts], widths, palette, seed, 9, .7, plates=.7)

    def brushed(self, length=30, width=7):
        L = self.L
        out = Art(self.w, self.h); rgb = np.clip(L.rgb, 0, 255); A = np.clip(L.a, 0, 1)
        out.px[..., :3] = (rgb * A[..., None]).astype(np.uint8); out.px[..., 3] = (A * 255).astype(np.uint8)
        detail = ndi.gaussian_gradient_magnitude(rgb.mean(-1), 2.0)
        for q, (Ln, Wd, al, kk, blur) in enumerate(((length * 1.6, width * 2.6, .72, .85, 4.0), (length * 1.05, width * 1.7, .76, 1.0, 2.4), (length * .6, width * .85, .82, .9, 1.1))):
            soft = np.dstack([ndi.gaussian_filter(rgb[..., c] * A, blur) for c in range(3)]) / np.maximum(ndi.gaussian_filter(A, blur), .05)[..., None]
            s = math.sqrt(Ln * Wd / (1.5 * kk))
            ix, iy = np.meshgrid(np.arange(math.floor(self.x0 / s) - 1, math.ceil((self.x0 + self.w) / s) + 1), np.arange(math.floor(self.y0 / s) - 1, math.ceil((self.y0 + self.h) / s) + 1))
            ix, iy = ix.ravel().astype(np.int64), iy.ravel().astype(np.int64)
            r = [_hash(ix, iy, q * 10 + j) for j in range(8)]
            px, py = ((ix + r[0] * 1.6 - .3) * s - self.x0), ((iy + r[1] * 1.6 - .3) * s - self.y0)
            ok = (px >= 0) & (px < self.w) & (py >= 0) & (py < self.h)
            px, py = px[ok], py[ok]; r = [z[ok] for z in r]
            jx, jy = px.astype(int), py.astype(int); ok = A[jy, jx] > .6
            px, py, jx, jy = px[ok], py[ok], jx[ok], jy[ok]; r = [z[ok] for z in r]
            C = soft[jy, jx] * (.86 + .30 * r[2])[:, None]
            dim = C.max(1) > 3
            th = L.dir[jy, jx] + (r[3] - .5) * .55
            ll = Ln * (.5 + .8 * r[4]) / (1 + detail[jy, jx] * .02); ww = Wd * (.5 + .8 * r[5])
            dx, dy = np.cos(th) * ll / 2, np.sin(th) * ll / 2
            p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kButt_Cap)
            for j in np.argsort(r[6]):
                if not dim[j]: continue
                p.setColor(col(C[j], al)); p.setStrokeWidth(float(ww[j])); out.c.drawLine(float(px[j] - dx[j]), float(py[j] - dy[j]), float(px[j] + dx[j]), float(py[j] + dy[j]), p)
        return out


def life_at(x):
    """How much life the forest has along the journey. Paint and air both follow it."""
    return float(np.interp(x, [0, 5200, 7200, 8300, 14900 + PUT, 15300 + PUT, 18000 + PUT, 20000 + PUT, 23000 + PUT], [1, 1, .8, .38, .34, .5, .5, .42, .36]))


def tiles():
    out = []
    lines = [top_line(k) for k in range(len(LAND))]
    for i in range(math.ceil(WORLD / TILE)):
        ys = np.concatenate([S[(S[:, 0] > i * TILE - 30) & (S[:, 0] < (i + 1) * TILE + 30), 1] for S in lines + [rock(k) for k in range(len(ROCKS))]])
        if len(ys): out.append((i, int(ys.min()) - 70, int(min(ys.max() + HANG, DEEPEST))))
    return out


def ground(i, y0, y1):
    M = 60                                                                         # painted margin, cut off afterwards
    x0 = i * TILE - M; w = TILE + 2 * M; h = y1 - y0
    E = Earth(x0, y0, w, h)
    for k in range(len(LAND) + len(ROCKS)): E.soil(k)
    for k in range(len(LAND)):                                                      # roots that break the surface
        S = top_line(k); span = S[-1, 0] - S[0, 0]
        rng = np.random.default_rng(40 + k); at = lambda x: float(np.interp(x, S[:, 0], S[:, 1]))
        for j in range(int(span / 170) if span > 700 else 0):
            x = rng.uniform(S[0, 0] + 40, S[-1, 0] - 620); n = rng.uniform(220, 520); dep = rng.uniform(30, 180); q = rng.uniform(.7, 1.3); z = rng.integers(9)
            ys = [at(x + n * f) for f in (0, .3, .65, 1)]
            if max(ys) - min(ys) > 170 or x > x0 + w + 200 or x + n < x0 - 200: continue
            E.root([(x, ys[0] + 26), (x + n * .3, ys[1] + dep * .4 + 14), (x + n * .65, ys[2] + dep), (x + n, ys[3] + dep * 1.5 + 60)], [24 * q, 52 * q, 44 * q, 12], 60 + int(z), BARK if z % 3 else BARK_GREY)
    a = E.brushed()
    if abs((i + .5) * TILE - MAHUA_X) < 1900: a = ornament(a, x0, y0)
    else: G_.earth(a, x0, y0, [top_line(k) for k in range(len(LAND))], AIR, sum(map(ord, AIR)), HONOURED if HONOURED is not None else ((LAND[0][0][0] + 260, LAND[0][0][0] + 860), (LAND[-1][-1][0] - 1000, LAND[-1][-1][0] - 300)))
    X = np.arange(w) + x0
    life = np.array([life_at(x) for x in X[::16]]).repeat(16)[:w]
    px = a.px[..., :3].astype(np.float32); grey = px @ np.array([.3, .55, .15]); dry = np.dstack([grey * 1.10, grey * .98, grey * .74])
    k = (.62 + .38 * life)[None, :, None]; px = px * k + dry * (1 - k)
    old = (step(VAULT[0], VAULT[1], X.astype(float)) * (1 - step(VAULT[2], VAULT[3], X.astype(float))))[None, :, None]
    a.px[..., :3] = np.clip(px * (1 - old * np.array([.36, .26, .18])), 0, 255)
    # everything sinks into the dark the engine continues below the picture
    level = np.full(w, 1e9)
    for k_ in range(len(LAND)):
        S_ = top_line(k_); near = np.interp(X, S_[:, 0], S_[:, 1]); near[(X < S_[0, 0] - 120) | (X > S_[-1, 0] + 120)] = 1e9; level = np.minimum(level, near)
    dark = step(*FADE, (np.arange(h) + y0)[:, None] - level[None])[..., None]
    a.px[..., :3] = (a.px[..., :3] * (1 - dark) + np.array(DEEP_EARTH) * (a.px[..., 3:4] / 255.0) * dark).astype(np.uint8)
    for kk, line in enumerate(edges()):                                             # the living edge
        S = resample(line, 13)
        T = np.gradient(S, axis=0)
        for j, (x, y) in enumerate(S):
            if x < x0 - 60 or x > x0 + w + 60: continue
            rng = np.random.default_rng(kk * 100000 + j)
            wall = abs(T[j, 1]) > abs(T[j, 0]) * 1.4
            X_, Y_ = x - x0, y - y0 + 3
            t = (.30 + .5 * noise(x / 130, 3.3, 1)) * (.55 + .45 * life_at(x)) - (.12 if VAULT[0] + 300 < x < VAULT[3] - 400 else 0)
            G, Gg = (LEAF_GOLD, LEAF_GREEN) if life_at(x) > .6 else (LEAF_RUST, LEAF_GOLD)
            if wall:
                if rng.random() < .22:
                    n = rng.uniform(50, 190); q = rng.normal(0, 8)
                    a.brush(spline([(X_ + q, Y_), (X_ + q + rng.normal(0, 9), Y_ + n * .5), (X_ + q + rng.normal(0, 14), Y_ + n)], False), [rng.uniform(4, 9), 5, .8], ramp(np.array(np.clip(t * .7, 0, 1)), *MOSS), .9)
                continue
            for _ in range(11):
                xx_, q = X_ + rng.normal(0, 11), rng.uniform(.5, 1.35); hang = rng.uniform(8, 34) * q * (1.7 if rng.random() < .12 else 1)
                a.brush(np.array([[xx_, Y_ - 9 * q], [xx_ + rng.normal(0, 3), Y_ + 5 * q], [xx_ + rng.normal(0, 7), Y_ + hang]]), [4, rng.uniform(5, 10), 1.2], ramp(np.array(np.clip(t + .10 + rng.normal(0, .15) - .010 * hang, 0, 1)), *MOSS), .94)
            for _ in range(3): q = rng.uniform(.6, 1.2); xx_ = X_ + rng.normal(0, 9); a.brush(np.array([[xx_ - 6 * q, Y_ - 5], [xx_ + 7 * q, Y_ - 7 + rng.normal(0, 2)]]), [5 * q, 3 * q], ramp(np.array(np.clip(t + .42 + rng.normal(0, .1), 0, 1)), *MOSS), .9)
            if rng.random() < .62: blades(a, X_, Y_ - 2, rng.uniform(15, 34), 6, j, G if rng.random() < .5 else Gg, w=.085)
            if rng.random() < .10: plant(a, X_, Y_, rng.uniform(26, 44), 7, j, Gg if rng.random() < .7 else LEAF_GOLD)
            if rng.random() < .045 * (.4 + life_at(x)): posy(a, X_, Y_, rng.uniform(26, 40), int(rng.integers(2, 5)), ((250, 240, 214), (250, 240, 214), (240, 196, 84), (206, 74, 44))[rng.integers(4)], seed=j)
            if rng.random() < .16: foliage(a, [(X_ + rng.normal(0, 10), Y_ + rng.uniform(-3, 10), 8, 4)], rng.uniform(13, 19), LEAF_RUST if rng.random() < .6 else LEAF_GOLD, j, 2, droop=0, heart=0)
    t = Art(TILE, h); t.px[:] = a.px[:, M:M + TILE]
    return t, dict(at=[i * TILE, y0])


def ornament(a, x0, y0):
    """The patterned earth, only where the Mahua's roots reach."""
    import forest as F
    S = top_line(-1); S = S[(S[:, 0] > MAHUA_X - 1300)]
    b = Art(a.w, a.h); b.c.translate(-x0, -y0)
    d = 62; n_ = lambda seed: np.random.default_rng(seed)
    for z, (th, c, motif, mc) in enumerate(F.STRATA[1:11]):
        t, u = S + (0, d), S + (0, d + th); b.fill(np.r_[t, u[::-1]], c); m = (t + u) / 2
        if motif == "dots": kit.dots_on(b, m, th * .78, th * .24, mc, n_(z))
        elif motif == "slant": kit.dashes_on(b, m, 17, th * .72, 6, mc, n_(z), 55)
        elif motif == "tri":
            for x, y in resample(m, 34): b.fill(np.array([[x - 14, y + 10], [x + 14, y + 10], [x, y - 11]]), mc)
        d += th
    yy, xx = np.mgrid[y0:y0 + a.h, x0:x0 + a.w].astype(np.float32)
    n = noise(xx / 90, yy / 46, 1) * .6 + noise(xx / 26, yy / 20, 2) * .4
    m = step(.36, .80, np.exp(-((xx - MAHUA_X) / 640) ** 2) * 1.5 + .05 - n * .70)
    base = a.px[..., :3].astype(np.float32); relief = np.clip(ndi.gaussian_filter(base.mean(-1), 1.2) / 62, .42, 1.55)[..., None]
    k = (m * (b.px[..., 3] / 255.0) * .88)[..., None]
    a.px[..., :3] = np.clip(base * (1 - k) + b.px[..., :3] * relief * np.array([1.06, .98, .84]) * k, 0, a.px[..., 3:4])
    return a


# ------------------------------------------------------------------ props

def bough_platform(n):
    """A great limb to run along. Top line is nearly level; n picks the length."""
    w = [460, 330, 620][n]
    L = Layer(w + 160, 300)
    L.tube([(24, 140), (120, 92), (w * .5 + 80, 84), (w + 40, 96), (w + 140, 130)], [22, 62, 74, 60, 18], BARK_RED, 80 + n, 12, .85, plates=.8)
    L.tube([(w * .62 + 60, 100), (w * .72 + 70, 160), (w * .76 + 70, 220)], [34, 22, 6], BARK, 85 + n, 6, .5, plates=.6)
    a = G_.small_bark(L.brushed(length=26, width=6), [(24, 140), (120, 92), (w * .5 + 80, 84), (w + 40, 96), (w + 140, 130)], [22, 62, 74, 60, 18], (.26, .56), n, 9)
    strands(a, 130, w * .5, 116, 90, n); strands(a, w * .56 + 60, w, 118, 120, n + 4)
    foliage(a, [(w + 60, 104, 70, 30), (90, 118, 54, 26)], 22, LEAF_GREEN, n, .9, heart=.5)
    for k in range(5): blades(a, 130 + (w - 90) * k / 4.5, 62, 24, 7, k + n)
    return a, dict(walk=[80, 58, w], size=[w + 160, 300])


def bough_kind(n, kind):
    """The same limb to stand on, another tree (0.80). Its upper line is that of bough_platform, so the ground under her feet is the same.
    b  broken: only where a bough gives way under her      c  two thin ones grown round each other      d  an old root, thick and hooked, with ferns on it"""
    w = [460, 330, 620][n]; L = Layer(w + 160, 300); m = w * .5 + 80
    if kind == "b":
        P, Q = [(30, 132), (120, 92), (m, 86), (w + 20, 94), (w + 76, 100)], [26, 62, 72, 64, 58]; L.tube(P, Q, [(40, 32, 27), (92, 76, 60), (140, 116, 88), (200, 172, 128)], 180 + n, 11, .20, plates=.7)
        for k, (y, x, q) in enumerate(((76, 128, 20), (92, 146, 24), (108, 118, 20), (120, 104, 14))): L.tube([(w + 62, y), (w + 90, y + 1), (w + x, y + (k - 1) * 5)], [q, q * .6, 2], [(70, 48, 30), (138, 100, 62), (196, 154, 100), (236, 204, 150)], 184 + k, 3, 0, plates=.5, wobble=.3)
        L.tube([(w * .36 + 60, 104), (w * .33 + 60, 150), (w * .36 + 56, 184)], [24, 14, 3], BARK, 188 + n, 5, .1, plates=.6); a = L.brushed(length=22, width=6)
        for x, y, q in ((w - 34, 106, 1.0), (w - 12, 98, .8), (w - 2, 110, .9), (168, 112, .8)):                          # a few brackets of fungus: the wood is dead
            a.fill(spline([(x - 15 * q, y), (x, y - 5 * q), (x + 15 * q, y), (x + 9 * q, y + 7 * q), (x - 9 * q, y + 7 * q)]), (112, 78, 50)); a.brush(np.array([(x - 13 * q, y), (x, y - 4 * q), (x + 13 * q, y)]), [1, 2.6, 1], (190, 150, 102), .8)
        for k in range(3): blades(a, 150 + (w - 130) * k / 2.6, 62, 15, 4, k + n + 40, LEAF_RUST)
        return a, dict(walk=[80, 58, w], size=[w + 160, 300])
    if kind == "c":
        X = np.linspace(20, w + 144, 9); top = lambda x: 74 + 54 * max(0, (90 - x) / 90) ** 1.4 + 40 * max(0, (x - w - 60) / 90) ** 1.4
        A = [(x, top(x) + (5 if i % 2 else 0)) for i, x in enumerate(X)]; B = [(x, top(x) + (34 if i % 2 else 20)) for i, x in enumerate(X)]; W_ = lambda q: [12] + [q] * 7 + [8]
        L.tube(B, W_(40), BARK_GREY, 190 + n, 7, .4, plates=.6, wobble=.5); L.tube(A, W_(46), BARK_RED, 193 + n, 8, .8, plates=.7, wobble=.4)
        for i in range(1, 7, 2): L.tube([B[i], ((B[i][0] + A[i + 1][0]) / 2, 84), A[i + 1]], [34, 36, 30], BARK_GREY, 196 + i, 6, .5, plates=.6, wobble=.3)
        a = L.brushed(length=22, width=6); strands(a, 110, w * .42, 122, 140, n + 7); strands(a, w * .52 + 60, w + 30, 120, 96, n + 9)
        foliage(a, [(m, 120, 60, 24), (w + 84, 98, 46, 24)], 20, LEAF_GOLD, n + 3, .9, heart=.5); [blades(a, 130 + (w - 90) * k / 4.5, 62, 20, 6, k + n + 9) for k in range(4)]
        return a, dict(walk=[80, 58, w], size=[w + 160, 300])
    P, Q = [(34, 214), (22, 150), (72, 100), (150, 90), (m, 88), (w + 20, 92), (w + 104, 112), (w + 128, 168)], [10, 40, 74, 82, 80, 78, 54, 10]
    L.tube(P, Q, BARK, 200 + n, 14, 1.0, plates=1.1); L.tube([(m - 60, 112), (m - 20, 150), (m + 50, 170), (m + 120, 150)], [30, 30, 20, 4], BARK, 204 + n, 6, .6, plates=.7); a = G_.small_bark(L.brushed(length=28, width=7), P[2:7], Q[2:7], (.40, .68), n + 5, 9)
    strands(a, 96, 190, 124, 70, n + 12); strands(a, w - 10, w + 90, 120, 110, n + 14)
    foliage(a, [(w * .62 + 60, 126, 34, 18)], 18, LEAF_GREEN, n + 8, .8, heart=.4)
    for x in (122, 148, w + 6, w + 30): blades(a, x, 66, 46, 7, x + n)
    for k in range(5): blades(a, 150 + (w - 130) * k / 4.5, 60, 26, 8, k + n + 20)
    return a, dict(walk=[80, 58, w], size=[w + 160, 300])


def bank(i):
    """What lies behind the way: a grassy bank on which the great trees stand, so that no root ends in the air (0.80). Painted as the ground is, only without figures."""
    x0, x1, y0, h = BANK[0][0] + i * 1024, BANK[0][0] + (i + 1) * 1024, 560, 560; M = 60; E = Earth(x0 - M, y0, 1024 + 2 * M, h); S_ = spline(BANK, False, 30)
    poly = np.r_[S_, [[S_[-1, 0], BOTTOM], [S_[0, 0], BOTTOM]]]; E._soil(poly, resample(S_, 5), 23); a = E.brushed(); r = np.random.default_rng(i)
    for x, y in resample(S_, 11):
        if not x0 - M - 20 < x < x0 + 1024 + M + 20: continue
        g = np.random.default_rng(int(x)); X_, Y_ = x - x0 + M, y - y0
        hi = .45 + 1.1 * float(noise(x / 95, 7.7, 1)) ** 1.5
        for _ in range(7): q = g.uniform(.6, 1.5) * hi; xx = X_ + g.normal(0, 12); a.brush(np.array([[xx, Y_ - 12 * q], [xx + g.normal(0, 4), Y_ + 6 * q], [xx + g.normal(0, 8), Y_ + g.uniform(12, 40) * q]]), [3, g.uniform(5, 9), 1], ramp(np.array(np.clip(.42 + g.normal(0, .14), 0, 1)), *(LEAF_GOLD if g.random() < .5 else LEAF_GREEN)))
        if g.random() < .30: blades(a, X_, Y_ + 2, g.uniform(22, 44), 6, int(x))
    b = Art(1024, h); b.px[:] = a.px[:, M:M + 1024]; return b, dict(at=[x0, y0], size=[1024, h])


BANK = [(26700, 652), (27050, 662), (27400, 672), (27900, 668), (28400, 656), (28900, 650), (29500, 662), (30100, 700), (30796, 744)]


def vine(n):
    h = [560, 640][n]
    L = Layer(180, h); rng = np.random.default_rng(n)
    for k, dx in enumerate((-7, 8)): L.tube([(90 + dx, 0), (90 - dx * 1.4, h * .25), (90 + dx * 1.4, h * .5), (90 - dx * 1.3, h * .75), (90 + dx * .6, h - 12)], [3, 16, 15, 13, 5], BARK if k else BARK_GREY, 90 + k + n, 4, .8, plates=.4)
    a = L.brushed(length=16, width=4)
    foliage(a, [(90, 34, 52, 26), (112, 58, 40, 22)], 26, LEAF_GREEN, 7, 1.0, heart=.4)
    for k in range(int(h / 62)): foliage(a, [(90 + rng.choice([-1, 1]) * rng.uniform(14, 34), 40 + k * 62 + rng.normal(0, 10), 24, 14)], 24, LEAF_GREEN if k % 3 else LEAF_GOLD, k, 1.6, heart=0)
    return a, {}


def spring():
    """The great mushroom she bounces on. Ornamented, because it does something: a red cap means spring."""
    L = Layer(300, 230)
    L.tube([(150, 236), (146, 170), (150, 92)], [92, 58, 66], BARK_GREY, 51, 5, .25, plates=.4)
    a = L.brushed(length=14, width=5)
    G = spline([(40, 108), (90, 124), (150, 128), (210, 124), (260, 108), (212, 100), (150, 98), (88, 100)])
    kit.shape(a, G, (232, 200, 150), lambda l, f: [l.brush(np.array([[150 + (x - 150) * .55, 98], [x, 126]]), [2, 2], (150, 104, 70), .8) for x in range(48, 256, 12)], volume=10, light=.5, ink=4, seed=1)
    C = spline([(26, 108), (34, 72), (84, 34), (150, 22), (216, 34), (266, 72), (274, 108), (212, 100), (150, 97), (88, 100)])
    def dots(l, f):
        for y, n, r, c in ((84, 9, 9, kit.CREAM), (60, 6, 8, kit.MUSTARD), (40, 3, 7, kit.CREAM)):
            w = 104 - (84 - y) * 1.3
            for k in range(n): x = 150 + w * (2 * (k + .5) / n - 1); yy = y + ((x - 150) / 118) ** 2 * 13; l.dot(x, yy, r, kit.INK, .5); l.dot(x, yy, r * .8, c)
    kit.shape(a, C, (196, 52, 32), dots, volume=46, light=.7, ink=5, seed=2, rim=.5)
    for x in (110, 128, 176, 192): blades(a, x, 226, 34, 5, x, LEAF_GREEN)
    return a, dict(foot=222, top=26)


def scarf_stone():
    """The first standing stone, low and round: a scarf-like wave asleep, and awake."""
    L = Layer(260, 300)
    L.tube([(130, 320), (126, 200), (134, 96)], [170, 158, 104], BARK_GREY, 27, 10, .5, plates=1.2)
    a = L.brushed(length=22, width=6)
    def motif(b, c1, c2, al):
        rng = np.random.default_rng(3)
        for k in range(3):
            W = spline([(74, 178 + k * 30), (104, 154 + k * 30), (134, 172 + k * 30), (164, 188 + k * 30), (192, 164 + k * 30)], False)
            b.line(W, c1, 5, al); kit.dots_on(b, W + (0, 13), 13, 3.8, c2, rng) if al == 1 else b.line(W + (0, 13), c2, 3, al)
    asleep = Art(260, 300); asleep.over(a); motif(asleep, (92, 84, 68), (104, 94, 76), .62)
    awake = Art(260, 300); motif(awake, (255, 150, 60), (255, 240, 204), 1.0)
    return {"scarf_asleep": asleep, "scarf_awake": awake}, dict(foot=284)


def stone():
    """The boulder she pushes: natural rock, worn flat on top, 116 px square."""
    L = Layer(200, 180)
    L.tube([(34, 100), (52, 95), (76, 92), (100, 91), (124, 92), (148, 95), (166, 100)], [34, 92, 122, 128, 122, 94, 30], BARK_GREY, 12, 10, .40, plates=1.4, wobble=.4)
    a = L.brushed(length=20, width=6)
    return a, dict(foot=154)


def pattern_stone():
    """Standing stone with a faded pattern: two pictures, asleep and awake. The motif is a plain sun of dots and leaves: decoration, not a symbol."""
    L = Layer(300, 420)
    L.tube([(150, 440), (146, 300), (156, 170), (150, 84)], [196, 178, 164, 120], BARK_GREY, 21, 10, .50, plates=1.2)
    a = L.brushed(length=22, width=6)
    def motif(b, c1, c2, c3, al):
        rng = np.random.default_rng(3); cx, cy = 150, 196
        for r, n, s, c in ((22, 0, 13, c1), (38, 12, 4.4, c2), (52, 18, 4.6, c3), (66, 22, 4.8, c1)):
            if n == 0: b.dot(cx, cy, s, c, al); b.line(np.array([(cx + 24 * math.cos(t), cy + 24 * math.sin(t)) for t in np.linspace(0, 6.283, 30)]), c, 4, al); continue
            for k in range(n): b.dot(cx + r * math.cos(k * 6.283 / n) + rng.normal(0, .7), cy + r * math.sin(k * 6.283 / n) * 1.02 + rng.normal(0, .7), s * rng.uniform(.8, 1.15), c, al)
        for k in range(5):
            for s in (-1, 1):
                y = 296 + k * 22; b.fill(stroke_poly(spline([(150, y + 12), (150 + s * 20, y + 2), (150 + s * 38, y - 10)], False, 6), [2, 12, 2]), c2 if k % 2 else c1, al)
        b.brush(np.array([[150, 280], [150, 400]]), [3, 5], c3, al)
    asleep = Art(300, 420); asleep.over(a); motif(asleep, (92, 84, 68), (104, 94, 76), (86, 78, 62), .62)
    awake = Art(300, 420); motif(awake, (255, 196, 84), (255, 240, 204), (226, 92, 52), 1.0)
    return {"pattern_asleep": asleep, "pattern_awake": awake}, dict(foot=404)


def bridge():
    """The root bridge, whole. It is revealed from left to right as it grows."""
    w = 720; L = Layer(w, 260)
    for k, (dy, q) in enumerate(((44, 40), (26, 46), (6, 40))): L.tube([(14, 96 + dy), (180, 62 + dy + 10 * math.sin(k)), (360, 50 + dy * .8 - 8 * math.sin(k * 2)), (540, 60 + dy + 8 * math.cos(k)), (w - 14, 92 + dy)], [q * .9, q, q * .86, q, q * .9], BARK if k else BARK_RED, 30 + k, 8, .55, plates=.7)
    a = L.brushed(length=24, width=6)
    # what she woke runs through it: one thread of the old pattern
    S = spline([(20, 104), (180, 76), (360, 66), (540, 76), (w - 20, 102)], False)
    kit.dots_on(a, S, 21, 5.4, (255, 226, 150), np.random.default_rng(2)); kit.dots_on(a, S + (0, 17), 27, 4.4, (214, 96, 54), np.random.default_rng(3))
    strands(a, 120, 330, 118, 70, 3); strands(a, 400, 600, 118, 90, 5)
    top = spline([(14, 74), (180, 40), (360, 30), (540, 40), (w - 14, 72)], False)
    return a, dict(walk=np.round(top[::6], 1).tolist())


def mouth():
    """Where the hollow breathes: a ring of old root and stone round a dark hole. A boulder fits it."""
    L = Layer(300, 120)
    L.tube([(34, 74), (90, 44), (150, 36), (210, 44), (266, 74)], [18, 26, 24, 26, 18], BARK_GREY, 61, 6, .5, plates=1.0)
    back = L.brushed(length=14, width=5)
    a = Art(300, 120); a.over(back)
    a.fill(spline([(64, 76), (100, 56), (150, 50), (200, 56), (236, 76), (200, 96), (150, 102), (100, 96)]), (20, 11, 8))
    F = Layer(300, 120)
    F.tube([(20, 78), (64, 98), (120, 108)], [16, 26, 18], BARK, 63, 6, .5, plates=.7); F.tube([(280, 78), (236, 98), (176, 108)], [16, 26, 18], BARK, 64, 6, .5, plates=.7)
    a.over(F.brushed(length=14, width=5))
    for x in (30, 58, 244, 270): blades(a, x, 100, 26, 5, x, LEAF_GREEN)
    return a, dict(foot=98)


def gate():
    """Woven living roots that close the way. The game draws them down into the earth when they open."""
    L = Layer(260, 460)
    for k, (x0, x1) in enumerate(((60, 104), (118, 66), (150, 170), (196, 140), (96, 190))): L.tube([(x0, 480), ((x0 + x1) / 2 + 26 * (-1) ** k, 330), ((x0 + x1) / 2 - 30 * (-1) ** k, 180), (x1, 14)], [50, 42, 34, 12], BARK if k % 2 else BARK_GREY, 40 + k, 7, .5, plates=.7)
    a = L.brushed(length=22, width=5)
    foliage(a, [(100, 60, 50, 26), (170, 40, 44, 24)], 20, LEAF_RUST, 3, 1, heart=0)
    return a, dict(foot=440)


def crook():
    """A living root bent like a shepherd's crook, with a turquoise flower in it. Marks a safe place (a checkpoint). Asleep; its light is a separate picture.
    Nothing else in the forest is of this colour: it was gold until 0.62, as the seed lamps, the flowers she gathers and the sun are, and could not be told from them."""
    L = Layer(240, 330)
    L.tube([(84, 340), (78, 230), (92, 130), (142, 66), (186, 84), (190, 128)], [46, 32, 26, 20, 13, 5], BARK, 31, 6, .7, plates=.5)
    L.tube([(70, 300), (40, 322), (10, 336)], [28, 18, 6], BARK, 32, 5, .8, plates=.5); L.tube([(98, 300), (128, 322), (160, 336)], [28, 18, 6], BARK, 33, 5, .8, plates=.5)
    a = L.brushed(length=16, width=4)
    foliage(a, [(184, 122, 24, 13)], 20, LEAF_GREEN, 2, 1.6, heart=0)
    kit.blossom(a, 189, 126, 60, 90, glow=0, paint=((96, 150, 150), (52, 104, 110), (30, 62, 74), (136, 184, 180)), ring=(20, 40, 50))
    a.px[126:190, 150:230, :3] = (a.px[126:190, 150:230, :3] * .74).astype(np.uint8)
    b = Art(240, 330); kit.halo_glow(b, 189, 156, 50, (40, 200, 205), .9); kit.blossom(b, 189, 126, 60, 90, glow=1.0, paint=((150, 246, 236), (44, 190, 196), (14, 112, 134), (236, 255, 250)), ring=(8, 62, 84), aura=(70, 220, 220)); b.dot(190, 154, 14, (226, 255, 250), .80, blur=8)
    return {"crook": a, "crook_light": b}, dict(foot=322, light=[189, 154])


def flower():
    a = Art(110, 120); kit.halo_glow(a, 55, 62, 30, (255, 206, 110), .5); kit.blossom(a, 55, 26, 58, 90, glow=.5)
    yy, xx = np.mgrid[0:120, 0:110]; a.px[:] = (a.px * (1 - step(44, 55, np.hypot(xx - 55, yy - 60)))[..., None]).astype(np.uint8); return a, {}


def feather():
    a = Art(150, 150); kit.halo_glow(a, 75, 75, 42, (120, 220, 190), .4)
    S = spline([(34, 122), (66, 86), (100, 52), (124, 22)], False); n = kit.normals(S)
    for s, c in ((-1, (38, 104, 92)), (1, (66, 150, 124))):
        w = np.sin(np.linspace(.15, 3.05, len(S)))[:, None] * 24 * s
        a.fill(np.r_[S, (S + n * w)[::-1]], c); a.line(S + n * w, (20, 40, 36), 2.4)
        for k in range(6, len(S) - 4, 5): a.brush(np.array([S[k], S[k] + n[k] * w[k] * .9 + (S[k] - S[k - 4]) * .4]), [2, 1], (220, 236, 200), .7)
    kit.dots_on(a, S + n * -9, 15, 3, (255, 214, 120), np.random.default_rng(1)); a.brush(S, [5, 3, 1], (240, 224, 180))
    return a, {}


# ------------------------------------------------------------------ animals: ornamented, as in the concept sheets

DEER = (0xC4, 0x5A, 0x2E)


from deer import deer                             # its own file since 0.42: real joints, gallop and trot


def birds():
    a = Art(96 * 4, 96)
    for k, wing in enumerate((None, -30, -4, 22)):
        a.c.save(); a.c.translate(k * 96, 0)
        if wing is not None: a.fill(spline([(44, 46), (34, 46 + wing * .8), (22, 46 + wing * 1.1), (58, 50)]), kit.RUST); a.line(spline([(44, 46), (34, 46 + wing * .8), (22, 46 + wing * 1.1), (58, 50)]), kit.INK, 2.4, closed=True)
        kit.shape(a, spline([(30, 56), (8, 62), (12, 52), (34, 42), (56, 36), (72, 38), (76, 48), (62, 60), (44, 62)]), kit.OCHRE, lambda l, f: (l.fill(spline([(44, 64), (70, 58), (76, 44), (60, 56)]), kit.CREAM, .9), kit.dots_on(l, spline([(26, 54), (42, 48), (60, 44)], False), 8, 2.2, kit.CREAM, np.random.default_rng(1))), volume=14, light=.5, ink=2.8, seed=1, rim=.3)
        kit.shape(a, np.array([(72 + 9.5 * math.cos(t), 36 + 9 * math.sin(t)) for t in np.linspace(0, 6.283, 20)[:-1]]), kit.TERRA, volume=8, light=.5, ink=2.6, seed=2)
        a.dot(75, 34, 2.2, kit.INK); a.fill(np.array([[80, 34], [91, 37], [80, 40]]), kit.MUSTARD); 
        if wing is None:
            kit.shape(a, spline([(28, 52), (48, 42), (62, 46), (50, 56)]), kit.RED, lambda l, f: kit.dots_on(l, spline([(34, 51), (54, 48)], False), 7, 1.9, kit.CREAM, np.random.default_rng(1)), volume=8, light=.5, ink=2.4, seed=3)
            for x in (48, 55): a.brush(np.array([[x, 61], [x + 1, 72]]), [2.4, 2], kit.INK)
        else: kit.shape(a, spline([(40, 46), (46, 46 + wing), (36, 46 + wing * 1.5), (64, 46)]), kit.RED, volume=8, light=.5, ink=2.4, seed=3)
        a.c.restore()
    return a, dict(frames=["perch", "up", "mid", "down"])


JOBS = {**{f"ground_{i:02d}": (ground, i, a, b) for i, a, b in tiles()}, "platform_0": (bough_platform, 0), "platform_1": (bough_platform, 1), "platform_2": (bough_platform, 2), **{f"platform_{n}{k}": (bough_kind, n, k) for n in range(3) for k in "bcd"}, **{f"bank_{i}": (bank, i) for i in range(4)}, "vine_0": (vine, 0), "vine_1": (vine, 1), "stone": (stone,), "mouth": (mouth,), "spring": (spring,), "scarf": (scarf_stone,), "pattern": (pattern_stone,),
        "bridge": (bridge,), "gate": (gate,), "crook": (crook,), "flower": (flower,), "feather": (feather,), "deer": (deer,), "birds": (birds,)}


def run(name):
    fn, *k = JOBS[name]; art, info = fn(*k); res = {}
    for n, a in (art.items() if isinstance(art, dict) else {name: art}.items()):
        if n in ("scarf_asleep", "pattern_asleep", "crook"): rooted(a, info["foot"], len(n))
        a.save(f"{OUT}/{n}.webp", quality=88); res[n] = {**info, "size": [a.w, a.h]}
    return res


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""
    os.makedirs(OUT, exist_ok=True)
    book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    west = [l for l in book.get("land", []) if l[0][0] < -3000]          # the hidden part, painted by chapter1_west.py
    book["land"] = [np.round(resample(top_line(k), 20), 1).tolist() if k == 9 else np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(LAND))] + west
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
