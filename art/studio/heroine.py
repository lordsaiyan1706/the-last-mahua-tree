"""
CONCEPT ART, not used by the game: the Traveller painted at full size in the technique of the lead's reference sheet (art/concepts/heroine).
The design is that of wanderer.py; this file is about how she is painted.

    python3 art/studio/heroine.py full out.png          the whole figure
    python3 art/studio/heroine.py bust out.png          head and shoulders, closer, with finer brushes

How a form is painted: (1) five mixed colours from deep shadow to highlight, chosen by the light on the form, its place in the picture and what
shades it; (2) loaded brush strokes laid along the form, big to small, each with its own bristles and its own mix; (3) a broad cream edge where
the low sun lands; (4) a broken umber contour, only in the shade. Drawing units: the head is about 600 wide; K scales units to pixels.
"""
import sys
from kit import *
from kit import _soft, _dry, _grain
from painterly import noise, step

SKIN = [(80, 34, 15), (154, 71, 25), (220, 119, 38), (242, 152, 57), (255, 204, 120)]
RED = [(60, 15, 9), (112, 28, 15), (166, 45, 23), (204, 74, 37), (246, 148, 84)]
HAIR = [(15, 8, 6), (24, 13, 9), (36, 20, 13), (66, 36, 19), (150, 86, 40)]
STRAP = [(22, 13, 7), (42, 26, 13), (70, 45, 22), (112, 74, 36), (208, 146, 74)]
STRAW = [(62, 34, 15), (118, 70, 29), (182, 118, 50), (226, 162, 78), (255, 212, 130)]
WOOD = [(26, 11, 7), (50, 22, 12), (86, 39, 20), (138, 69, 33), (232, 146, 74)]
GOLDEN = [(96, 56, 16), (162, 104, 26), (216, 154, 46), (242, 192, 82), (255, 236, 168)]
LEAF_ = [(20, 23, 9), (42, 48, 17), (74, 80, 27), (118, 118, 42), (214, 192, 90)]
LEGS = [(24, 14, 10), (44, 27, 18), (68, 43, 28), (100, 64, 40), (170, 112, 64)]
MARK = (255, 210, 150); CREAM_ = (255, 214, 142); UMBER_ = (38, 17, 10)


class Study:
    def __init__(self, x0, y0, x1, y1, K=1.0, fine=1.0):
        self.x0, self.y0, self.K, self.fine = x0, y0, K, fine; self.w, self.h = int((x1 - x0) * K), int((y1 - y0) * K); self.a = Art(self.w, self.h); self.n = 0

    @classmethod
    def on(cls, art, x0=0.0, y0=0.0, K=1.0, fine=1.0, seed=0):
        """Paint with these brushes on a picture that exists already (a part of the puppet)."""
        s = cls.__new__(cls); s.a, s.x0, s.y0, s.K, s.fine, s.n, s.w, s.h = art, x0, y0, K, fine, seed, 1 << 20, 1 << 20; return s

    def T(self, P): return [((p[0] - self.x0) * self.K, (p[1] - self.y0) * self.K, *p[2:]) for p in P]
    def S(self, P, closed=True): return spline(self.T(P), closed)

    # ------------------------------------------------------------ one form
    def form(self, P, mix_, vol=60, pat=None, along=None, soft=False, size=1.0, expose=0.0, shade=(), rim=1.0, rimw=1.0, contour=1.0, patch=.5, way=(.80, -.60), density=1.0, edge=None):
        """expose: lift or drop of the whole form. shade: (polygon, blur, how much) of what throws a shadow on it. patch: how broken the colour is (cloth 1, skin 0)."""
        edge = min(1.2, vol / 40) if edge is None else edge; self.n += 1; K, seed = self.K, self.n; r = np.random.default_rng(seed * 7 + 1); Q = self.S(P) if not isinstance(P, np.ndarray) else (P - [self.x0, self.y0]) * K
        if edge: N = normals(np.r_[Q, Q[:1]])[:-1]; u = np.arange(len(Q)); Q = Q + N * ((noise(u / 3.1, np.full(len(Q), seed * 1.3), 1) - .5) * 2 * edge * K)[:, None]
        if Q[:, 0].max() < 2 or Q[:, 1].max() < 2 or Q[:, 0].min() > self.w - 2 or Q[:, 1].min() > self.h - 2: return
        f = Field(Q); vol = vol * K; h, w = f.h, f.w; yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); ox, oy = seed * 131, seed * 57; C = np.array(mix_, np.float32)
        d = np.minimum(f.d, vol); z = ndi.gaussian_filter(np.sqrt(np.maximum(0, vol ** 2 - (vol - d) ** 2)), max(1.5, vol * .12)); gy, gx = np.gradient(z); inv = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1); face = (-gx * way[0] - gy * way[1]) * inv
        t = .48 + (.20 if soft else .30) * face + .06 * (inv - .5) + expose; t = t + .10 * ((xx - w * .5) / max(w, 200) - (yy - h * .5) / max(h, 200))
        for poly, blur, k in shade:
            m = Art(w, h); m.c.translate(-f.x, -f.y); m.fill(self.S(poly), (255, 255, 255), 1.0, blur=blur * K); t = t - k * m.px[..., 3] / 255.0
        n1 = noise((xx + ox) / (46 * K), (yy + oy) / (34 * K), 1) - .5; n2 = noise((xx + ox) / (15 * K), (yy + oy) / (12 * K), 2) - .5; t = t + n1 * (.10 + .10 * patch) + n2 * .035
        def ramp_(v): v = np.clip(v, 0, .999) * 4; i = v.astype(int); g = np.clip((v - i - .5) * (1.25 if soft else 2.0) + .5, 0, 1)[..., None]; return C[i] * (1 - g) + C[np.minimum(i + 1, 4)] * g
        base = ramp_(t); al = f.mask[..., None].astype(np.float32); lay = Art(w, h); lay.c.translate(-f.x, -f.y); lay.px[..., :3] = np.clip(base * al, 0, 255); lay.px[..., 3] = (al[..., 0] * 255)
        if patch > .45:                                                                 # opaque angular patches, each its own mix: what makes it gouache and not airbrush
            lay.c.save(); lay.c.clipPath(to_path(Q), skia.ClipOp.kIntersect, True); src = lay.px.copy(); ys_, xs_ = np.nonzero(f.d > 2); z_ = 27 * size * K; cnt = int(len(ys_) / z_ ** 2 * 2.2 * patch)
            for i in (r.integers(0, len(ys_), cnt) if len(ys_) else ()):
                y, x = ys_[i], xs_[i]; g = (math.radians(along(x + f.x, y + f.y) if callable(along) else along) if along is not None else r.uniform(0, 3.1)) + r.normal(0, .3); u_, v_ = np.array([math.cos(g), math.sin(g)]) * z_ * r.uniform(.6, 1.5), np.array([-math.sin(g), math.cos(g)]) * z_ * r.uniform(.25, .55); o = np.array([x + f.x, y + f.y], float); q = [o - u_ * r.uniform(.7, 1) - v_ * r.uniform(.2, 1), o + u_ * r.uniform(.5, 1) - v_, o + u_ + v_ * r.uniform(.1, .8), o - u_ * r.uniform(.2, .8) + v_]
                lay.fill(np.array(q), np.clip(src[y, x, :3].astype(float) * r.choice([.80, .90, 1.10, 1.22]) + r.normal(0, 1) * np.array([5, 2, 0]), 0, 255), .50)
            lay.c.restore()
        def marks_():                                                                  # marks take the light of the cloth they are painted on
            m = Art(w, h); m.c.translate(-f.x, -f.y); pat(m); v = np.clip(t, 0, 1)[..., None]; k = (.50 + .60 * v) * np.array([1.06, .92, .74]); wear = np.clip(1.5 - 1.5 * np.clip(noise((xx + oy) / (11 * K), (yy + ox) / (7 * K), 3) - .60, 0, 1), .35, 1)[..., None]; A = m.px[..., 3:4] / 255.0 * wear * al * .96
            under = lay.px[..., :3].astype(np.float32); lum = np.clip(under.max(-1) / np.maximum(ndi.gaussian_filter(under.max(-1), 9 * K), 1), .86, 1.12)[..., None]; lay.px[..., :3] = np.clip(under * (1 - A) + m.px[..., :3] / np.maximum(m.px[..., 3:4] / 255.0, .01) * k * lum * A, 0, 255 * al)
        lay.c.save(); lay.c.clipPath(to_path(Q), skia.ClipOp.kIntersect, True); gy2, gx2 = np.gradient(ndi.gaussian_filter(f.d, 3 * K)); ys, xs = np.nonzero(f.d > 1)
        # loaded brush: big to small. each stroke is a flat of colour with bristles in it
        for q, (Ln, Wd, a_, k_) in enumerate(((44, 17, .50, .8), (27, 10, .56, 1.0), (15, 5.5, .60, 1.0))):
            Ln, Wd = Ln * size * self.fine * K, Wd * size * self.fine * K; src = lay.px.copy(); cnt = int(len(ys) / (Ln * Wd) * 1.7 * k_ * density * (.55 if soft else 1))
            for i in (r.integers(0, len(ys), cnt) if len(ys) else ()):
                y, x = ys[i], xs[i]; c = src[y, x, :3].astype(float); g = (math.atan2(gx2[y, x], -gy2[y, x]) if along is None else math.radians(along(x + f.x, y + f.y) if callable(along) else along)) + r.normal(0, .12 if soft else .24)
                v = r.normal(0, .026 if soft else .055); c = c * (1 + v) + np.array([6, 2, 0]) * r.normal(0, .6); L_, W_ = Ln * r.uniform(.5, 1.25), Wd * r.uniform(.55, 1.2); dx, dy = math.cos(g), math.sin(g); o = np.array([x + f.x, y + f.y], float); e = np.array([dx, dy]) * L_ / 2; m_ = np.array([-dy, dx])
                lay.fill(stroke_poly(np.array([o - e, o, o + e]), [W_ * r.uniform(.5, .9), W_, W_ * r.uniform(.35, .8)]), np.clip(c, 0, 255), a_ * (.7 if soft else 1))
                if W_ > 3.4 * K:
                    for b in range(3): s_ = m_ * W_ * r.uniform(-.42, .42); lay.line(np.array([o - e * r.uniform(.5, 1) + s_, o + e * r.uniform(.4, 1) + s_]), np.clip(c * r.choice([.82, 1.16]), 0, 255), max(.6, .9 * K), .30 if soft else .42)
        lay.c.restore()
        if pat: marks_()
        px = lay.px.astype(np.float32); al = px[..., 3:4] / 255.0
        if rim:                                                                         # the sun's edge: broad, broken, cream then gold
            wob = .55 + .9 * noise((xx + ox) / (26 * K), (yy + oy) / (26 * K), 4); W1 = 5.4 * rimw * K * wob; e1 = np.clip(1.25 - f.d / np.maximum(W1, 1), 0, 1) * step(.46, .80, face * 1.05 + .06); e2 = np.clip(1.2 - f.d / np.maximum(W1 * 2.3, 1), 0, 1) * step(.30, .75, face)
            dry = np.clip(1.0 + .16 * tex(_soft, h, w, oy, ox), .55, 1)
            hard = lambda e, g: np.clip((e - .42) * g + .5, 0, 1); br_ = tex(_dry, h, w, oy, ox) * .10 + n2 * .55; e1, e2 = hard(e1 + br_ * (e1 > .02), 4.5), hard(e2 + br_ * (e2 > .02), 2.6)
            for e, c_, k in ((e2, C[4] * .6 + C[3] * .4, .46), (e1, np.array(CREAM_), .84)): e = (e * dry * k * rim)[..., None]; px[..., :3] = px[..., :3] * (1 - e) + c_ * al * e
        if rim and rim > .5:                                                             # and a few loaded touches along it
            lay.px[..., :3] = np.clip(px[..., :3], 0, 255 * al).astype(np.uint8); yy_, xx_ = np.nonzero((f.d > 2 * K) & (f.d < 7 * rimw * K) & (face > .55)); lay.c.save(); lay.c.clipPath(to_path(Q), skia.ClipOp.kIntersect, True)
            for i in (r.integers(0, len(yy_), int(len(yy_) / (150 * K * K))) if len(yy_) else ()):
                y, x = yy_[i], xx_[i]; g = math.atan2(gx2[y, x], -gy2[y, x]) + r.normal(0, .16); u_ = np.array([math.cos(g), math.sin(g)]) * r.uniform(7, 22) * K * self.fine / 2; o = np.array([x + f.x, y + f.y], float); lay.fill(stroke_poly(np.array([o - u_, o, o + u_]), [2.2 * K, r.uniform(3.5, 7) * K, 1.6 * K]), mix(tuple(C[4]), CREAM_, r.random()), .55 * min(1, rim))
            lay.c.restore(); px = lay.px.astype(np.float32); al = px[..., 3:4] / 255.0
        px[..., :3] = np.clip(px[..., :3] * (1 + .020 * tex(_grain, h, w, ox, oy)[..., None] + .018 * tex(_dry, h, w, ox, oy)[..., None]), 0, 255 * al); lay.px[:] = px.astype(np.uint8)
        self.a.c.drawImage(lay.surface.makeImageSnapshot(), f.x, f.y, skia.SamplingOptions(skia.FilterMode.kLinear))
        if contour:
            s = resample(np.r_[Q, Q[:1]], 9 * K); c0 = Q.mean(0); span = np.ptp(Q, 0).max() + 1
            for i in range(0, len(s) - 4, 4):
                g = s[i:i + 5]; sh = np.clip(.42 + 1.3 * float((c0 - g.mean(0)) @ np.array([.6, -.6])) / span, 0, 1)
                if sh > .10 and r.random() < .93: self.a.brush(g, [1.2 * K, 4.6 * contour * sh * K * r.uniform(.7, 1.25), 1.0 * K], UMBER_, .85)

    # ------------------------------------------------------------ lines
    def brush(self, P, w, c, a=1.0, blur=0): self.a.brush(self.S(P, False), [v * self.K for v in w], c, a, **(dict(blur=blur * self.K) if blur else {}))
    def fill(self, P, c, a=1.0, blur=0): self.a.fill(self.S(P), c, a, **(dict(blur=blur * self.K) if blur else {}))
    def dot(self, x, y, r, c, a=1.0, blur=0): (x, y), = self.T([(x, y)]); self.a.dot(x, y, r * self.K, c, a, **(dict(blur=blur * self.K) if blur else {}))

    def strands(self, flows, n, seed, lo=.25, hi=1.0, width=5.0, clip=None):
        """Hair: strokes thick in the middle and gone at the ends, amber where the light gets in, black between."""
        r = np.random.default_rng(seed); self.a.c.save()
        if clip is not None: self.a.c.clipPath(to_path(self.S(clip)), skia.ClipOp.kIntersect, True)
        F = [np.array(p, float) for p in flows]
        for k in range(n):
            u = r.uniform(0, len(F) - 1.001); i = int(u); P = F[i] * (1 - u + i) + F[i + 1] * (u - i) + r.normal(0, 3.5, 2); s = spline(self.T([tuple(p) for p in P]), False); a0 = r.uniform(0, .55); a1 = a0 + r.uniform(.25, .60); s = s[int(a0 * len(s)):max(int(a0 * len(s)) + 4, int(min(1, a1) * len(s)))]
            v = r.random(); lit = lo + (hi - lo) * r.random() ** 2.2; c = np.array(HAIR[0]) if v < .60 else np.array(HAIR[2]) * (1 - lit) + np.array((136, 70, 30)) * lit; self.a.brush(s, [.4 * self.K, width * r.uniform(.35, 1.1) * self.K, .4 * self.K], c, .92)
        self.a.c.restore()

    def sparks(self, line, seed, w=4.0, gap=.45, c=(236, 160, 76)):
        """Broken light along an edge of hair."""
        r = np.random.default_rng(seed); s = resample(self.S(line, False), 8 * self.K); N = normals(s)
        for i in range(0, len(s) - 9, 4):
            if r.random() > gap: o = N[i] * r.normal(0, 3.4) * self.K; self.a.brush(s[i:i + int(r.integers(5, 10))] + o, [.5 * self.K, w * r.uniform(.4, 1.1) * self.K, .5 * self.K], np.array(c) * r.uniform(.62, 1.06), .9)

    def stripe(self, m, P, w, c=MARK, seed=0, gap=.0):
        s = resample(self.S(P, False), 17 * self.K); r = np.random.default_rng(seed)
        for i in range(len(s) - 1):
            if r.random() >= gap: m.fill(stroke_poly(s[i:i + 2] + r.normal(0, .7 * self.K, 2), [w * self.K * r.uniform(.86, 1.06)] * 2), np.array(c) * r.uniform(.88, 1.03), .97)

    def cut(self, m, P, w, h, c=MARK, seed=0, kind="diamond"):
        s = resample(self.S(P, False), w * self.K); N = normals(s); r = np.random.default_rng(seed)
        for (x, y), (nx, ny) in zip(s, N):
            tx, ty = ny, -nx; j = lambda: r.uniform(.78, 1.08); p = lambda u, v: (x + (tx * u * w * .5 + nx * v * h * .5) * self.K * j(), y + (ty * u * w * .5 + ny * v * h * .5) * self.K * j()); q = {"diamond": [(-1, 0), (0, 1), (1, 0), (0, -1)], "tooth": [(-1, -1), (1, -1), (0, 1)], "brick": [(-.8, -1), (.8, -1), (.62, 1), (-.7, 1)], "seed": [(-.5, -.5), (.4, -.8), (.55, .3), (0, 1), (-.6, .4)]}[kind]
            m.fill(np.array([p(*v) for v in q]), np.array(c) * r.uniform(.86, 1.03), .97)


# ------------------------------------------------------------------ the light she stands in

def ground_and_air(s, plants=True):
    h, w, K = s.h, s.w, s.K; yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); X, Y = xx / K + s.x0, yy / K + s.y0; r = np.random.default_rng(3)
    g = np.exp(-(((X - 520) / 720) ** 2 + ((Y - 560) / 820) ** 2)) + .55 * np.exp(-(((X - 640) / 560) ** 2 + ((Y - 1500) / 760) ** 2)); beam = np.clip(1 - np.abs((X - 980) + (Y + 200) * .62) / 420, 0, 1) * np.clip(1.15 - (Y + 60) / 2300, 0, 1); t = np.clip(g * .74 + beam * .38 + (noise(X / 260, Y / 200, 1) - .5) * .17 + (noise(X / 80, Y / 60, 2) - .5) * .06 + .07, 0, 1)
    C = np.array([(26, 19, 12), (56, 42, 23), (98, 74, 36), (148, 110, 51), (206, 158, 80)], np.float32); v = t * 3.999; i = v.astype(int); f = (v - i)[..., None]; s.a.px[..., :3] = np.clip(C[i] * (1 - f) + C[np.minimum(i + 1, 4)] * f, 0, 255); s.a.px[..., 3] = 255
    for Ln, Wd, al in ((120, 58, .20), (70, 30, .20), (34, 12, .18)):                       # scrubbed in, every way at once
        src = s.a.px.copy(); n = int(w * h / (Ln * Wd * K * K) * 1.5)
        for x, y, q, z in zip(r.uniform(0, w, n), r.uniform(0, h, n), r.uniform(0, 3.14, n), r.normal(1, .10, n)): d = np.array([math.cos(q), math.sin(q)]) * Ln * K * r.uniform(.4, 1) / 2; o = np.array([x, y]); s.a.brush(np.array([o - d, o + d]), [Wd * K * .7, Wd * K * .4], np.clip(src[int(y), int(x), :3] * z, 0, 255), al)
    if not plants: return
    for q, (x, y, L, n, e) in enumerate(((-90, 2230, 330, 9, .02), (240, 2330, 300, 9, .10), (1330, 2330, 330, 9, -.02), (-190, 2390, 260, 7, .16), (1180, 2400, 210, 7, .12))): leaves(s, x, y, L, n, e, q)


def leaves(s, x, y, L, n, expose, seed):
    r = np.random.default_rng(seed + 50); G = np.linspace(-1.15, 1.15, n)
    for k in sorted(range(n), key=lambda k: -abs(G[k]) + r.uniform(0, .5)):
        g = G[k] + r.normal(0, .08); ln = L * r.uniform(.75, 1.05); a = math.radians(-90 + g * 66 + r.normal(0, 7)); u = np.array([math.cos(a), math.sin(a)]); b = np.array([0, abs(g) * .42 * ln]); m = np.array([-u[1], u[0]]); w = ln * .13; o = np.array([x, y], float); c = lambda t: o + u * ln * t + b * t * t
        P = [tuple(c(0)), tuple(c(.32) + m * w), tuple(c(.68) + m * w * .86), (*c(1), 1), tuple(c(.68) - m * w * .86), tuple(c(.32) - m * w)]; s.form(P, [(34, 30, 11), (78, 68, 22), (134, 116, 36), (190, 162, 54), (250, 226, 122)], 26, along=math.degrees(a), expose=expose + r.uniform(-.16, .10), size=.9, rim=.6, contour=.6, patch=.5); s.brush([tuple(c(.04)), tuple(c(.5)), tuple(c(.94))], [5, 3.4, 1], (206, 188, 88), .55)


# ------------------------------------------------------------------ the figure

def figure(s, eyes="up", mouth="smile"):
    f, br = s.form, s.brush; FACE = [(1058, 218), (1106, 262), (1136, 318), (1152, 374), (1178, 412), (1206, 422), (1217, 444), (1200, 466), (1199, 480), (1209, 497), (1201, 514), (1204, 534), (1197, 574), (1166, 604), (1110, 618), (1046, 620), (962, 604), (900, 530), (922, 380), (990, 250)]
    HEM = [(548, 1712), (700, 1748), (860, 1746), (1010, 1728), (1190, 1694)]; hem = lambda d, k=0: [(548 + k * d, 1712 - d), (700 + k * d * .5, 1748 - d), (860, 1746 - d), (1010, 1728 - d), (1190 - .10 * d, 1694 - d)]
    # ---- behind her: far leg, staff, far arm
    for dx, dy, e in ((150, -10, -.20), (0, 0, .02)):
        q = lambda P: [(p[0] + dx, p[1] + dy, *p[2:]) for p in P]
        f(q([(790, 1868), (776, 1960), (784, 2070), (806, 2180), (804, 2282), (872, 2286), (876, 2184), (902, 2070), (914, 1960), (908, 1868)]), SKIN, 60, soft=True, patch=.12, expose=e - .02, shade=[(q([(740, 1840), (940, 1840), (930, 1930), (760, 1950)]), 22, .28)], rimw=.9)
        f(q([(802, 2250), (786, 2310), (780, 2352), (800, 2376), (880, 2377), (960, 2379), (1012, 2374), (1020, 2350), (980, 2325), (918, 2298), (874, 2252)]), SKIN, 36, soft=True, patch=.12, expose=e, rimw=.8)
        for i in range(4): br(q([(1000 - i * 17, 2350 - i * 3), (993 - i * 17, 2369)]), [1.5, 4, 2], UMBER_, .7)
        for i, (y, c) in enumerate(((2068, STRAP), (2092, None), (2118, STRAP), (2198, STRAP), (2222, None), (2246, STRAP))):
            t = (y - 2068) / 180; L, R = 786 + 20 * t, 902 - 27 * t; P = q([(L - 3, y - 11), ((L + R) / 2, y - 2), (R + 3, y - 12), (R + 3, y + 10), ((L + R) / 2, y + 20), (L - 3, y + 11)])
            f(P, c or [(120, 74, 54), (176, 118, 84), (218, 164, 108), (244, 200, 138), (255, 226, 168)], 12, along=4, size=.5, expose=e, rim=.7, contour=.6)
        f(q([(752, 1690), (936, 1690), (930, 1830), (924, 1900, 1), (850, 1912), (772, 1902, 1), (762, 1820)]), LEGS, 66, along=88, expose=e - .10, shade=[(q([(700, 1640), (980, 1640), (980, 1800), (700, 1810)]), 30, .22)], rimw=.8)
        if dx: staff(s)
    f([(1035, 1190), (1160, 1212), (1166, 1300), (1050, 1290)], SKIN, 40, soft=True, patch=.1, expose=-.10)
    f([(1036, 850), (1096, 900), (1130, 1010), (1140, 1100), (1060, 1110), (1010, 960)], RED, 50, expose=-.12)
    # ---- the long shawl, two tails, first the far one
    A = [(900, 662), (640, 700), (450, 670), (250, 640), (90, 682), (-60, 770), (-150, 900), (-196, 1010, 1), (-60, 1064, 1), (20, 960), (170, 880), (330, 916), (520, 878), (700, 806), (900, 742)]
    def tailA(m): s.stripe(m, [(-160, 905), (-90, 935), (-6, 962)], 17, seed=1); s.stripe(m, [(-176, 950), (-100, 982), (-24, 1005)], 15, seed=2)
    f(A, RED, 74, tailA, along=lambda x, y: -14 if x / s.K + s.x0 > 200 else -48, expose=-.06, size=1.15, patch=1, shade=[([(500, 720), (900, 700), (900, 900), (420, 960), (260, 900), (330, 800)], 40, .24)], rimw=1.7, way=(.35, -.94))
    fringe(s, (-196, 1012), (-62, 1066), 7, (-22, 74), 5, -.10)
    basket(s)
    # ---- body
    f([(868, 760), (930, 730), (1010, 736), (1078, 800), (1122, 920), (1158, 1084), (1150, 1172), (1096, 1184), (815, 1176), (822, 980), (842, 850)], RED, 96, lambda m: (s.cut(m, [(1010, 1068), (1080, 1088), (1156, 1082)], 38, 34, seed=3, kind="brick"), s.cut(m, [(1010, 1116), (1080, 1134), (1156, 1126)], 40, 32, seed=4, kind="tooth")), along=78, patch=1, shade=[([(820, 780), (1030, 770), (1080, 1000), (1010, 1200), (800, 1200)], 34, .30)], rimw=2.3)
    dress(s, hem)
    f(stroke_poly(spline([(1000, 742), (1062, 800), (1092, 890), (1084, 990), (1036, 1082), (968, 1150)], False), [44, 44, 42, 42, 40, 36]), STRAP, 20, along=lambda x, y: 70, size=.7, rimw=.9, expose=.02)
    # belt: woven face over leather
    f([(802, 1200), (960, 1216), (1150, 1250), (1150, 1302), (960, 1268), (800, 1250)], STRAP, 24, along=8, size=.7, expose=-.04)
    f([(800, 1160), (960, 1176), (1152, 1212), (1154, 1256), (960, 1222), (800, 1206)], STRAW, 22, lambda m: s.cut(m, [(806, 1184), (960, 1200), (1150, 1234)], 34, 30, (250, 206, 140), 5, "tooth"), along=8, size=.7, rimw=.9)
    hand_on_staff(s)
    # ---- neck and wrap
    f([(918, 580), (1052, 606), (1032, 664), (1052, 720), (900, 716), (902, 640)], SKIN, 60, soft=True, patch=.1, expose=-.12, shade=[([(900, 560), (1100, 590), (1060, 668), (900, 680)], 20, .30)], contour=.6)
    # ---- the near tail falls from the shoulder over everything behind it
    B = [(930, 700), (760, 742), (600, 716), (470, 706), (372, 748), (250, 826), (126, 930), (34, 1066), (-14, 1158, 1), (140, 1206), (298, 1246, 1), (306, 1100), (330, 930), (404, 812), (540, 800), (700, 836), (860, 800), (950, 752)]
    along = lambda x, y: (lambda X: -62 if X < 330 else -28 if X < 430 else 6 if X < 640 else -10)(x / s.K + s.x0)
    def tailB(m):
        s.cut(m, [(118, 934), (210, 972), (324, 994)], 32, 26, seed=6, kind="brick"); s.stripe(m, [(84, 976), (200, 1022), (314, 1046)], 21, seed=7); s.stripe(m, [(54, 1030), (180, 1078), (310, 1102)], 23, seed=8)
    f(B, RED, 82, tailB, along=along, size=1.15, patch=1, expose=.04, shade=[([(560, 800), (880, 770), (940, 860), (700, 880), (420, 900), (400, 800)], 30, .30), ([(300, 880), (420, 800), (380, 1000), (290, 1260), (240, 1260)], 26, .22)], rimw=2.2, way=(.30, -.95))
    for P, w, c, a in (([(900, 690), (740, 728), (590, 706), (470, 694)], [4, 13, 11, 3], (255, 166, 104), .55), ([(420, 760), (300, 850), (200, 980)], [2, 12, 3], (246, 106, 62), .45), ([(880, 758), (720, 786), (560, 762), (440, 770)], [4, 18, 14, 3], (96, 14, 12), .55), ([(360, 820), (290, 960), (250, 1140)], [3, 16, 4], (104, 16, 13), .42)): br(P, w, c, a, 3)
    fringe(s, (-12, 1160), (296, 1248), 13, (6, 86), 9, .02)
    near_arm(s)
    W = [(610, 734), (700, 730), (810, 700), (900, 654), (984, 646), (1056, 676), (1108, 736), (1134, 810), (1124, 872), (1098, 884), (1062, 816), (1000, 768), (920, 764), (830, 790), (720, 772)]
    f(W, RED, 44, along=lambda x, y: 48 if x / s.K + s.x0 > 1040 else 12, patch=1, expose=.08, rimw=1.8, contour=0, shade=[([(900, 640), (1030, 650), (1010, 690), (900, 690)], 14, .30)])
    br([(640, 742), (760, 766), (880, 768)], [1, 9, 4], (84, 14, 10), .6, 2)
    for P, w, c, a in (([(860, 726), (960, 700), (1056, 748), (1112, 846)], [3, 13, 13, 3], (104, 15, 12), .75), ([(872, 700), (970, 676), (1064, 722), (1120, 806)], [2, 9, 9, 2], (255, 150, 92), .70), ([(880, 752), (970, 732), (1044, 780), (1092, 856)], [2, 8, 8, 2], (240, 92, 54), .60)): br(P, w, c, a, 1.6)
    head(s, FACE, eyes, mouth)


def staff(s):
    f = s.form; f([(1240, 770), (1284, 774), (1262, 1000), (1226, 1400), (1182, 1800), (1112, 2374, 1), (1078, 2372, 1), (1142, 1800), (1188, 1400), (1220, 1000)], WOOD, 20, along=lambda x, y: 96, size=.8, patch=1, rimw=1.0, density=1.4)
    r = np.random.default_rng(8)
    for i in range(46): t = r.random(); x, y = 1262 - 168 * t, 790 + 1560 * t; s.brush([(x + r.uniform(-14, 12), y), (x + r.uniform(-14, 12) - 5, y + r.uniform(26, 90))], [1, r.uniform(3, 7), 1], (28, 11, 7) if r.random() < .6 else (214, 126, 62), .7)
    f([(1212, 764), (1250, 748), (1290, 760), (1284, 796), (1246, 806), (1214, 792)], WOOD, 18, size=.6, expose=.06); f([(1222, 742), (1262, 734), (1290, 748), (1280, 770), (1240, 772)], WOOD, 14, size=.6, expose=.08)
    K = [(1260 + 71 * math.cos(q), 676 + 69 * math.sin(q)) for q in np.linspace(0, 2 * math.pi, 14)[:-1]]; f(K, [(38, 15, 9), (80, 33, 17), (130, 58, 27), (190, 98, 45), (255, 180, 98)], 70, size=1.0, patch=.7, rimw=1.4)
    s.a.c.save(); s.a.c.clipPath(to_path(s.S(K)), skia.ClipOp.kIntersect, True)
    for i in range(46): q, d = r.uniform(0, 6.28), 62 * math.sqrt(r.random()); x, y = 1260 + d * math.cos(q), 676 + d * math.sin(q); z = r.uniform(10, 19); lit = float(np.clip(.46 + (x - 1260 - (y - 676)) / 170 + r.normal(0, .10), 0, 1)); s.a.fill(np.array(s.T([(x + z * r.uniform(.7, 1.1) * math.cos(a), y + z * r.uniform(.7, 1.1) * math.sin(a)) for a in np.linspace(q, q + 6.283, 6)[:-1]])), mix(mix((58, 23, 12), (166, 78, 36), min(1, lit * 1.5)), (255, 190, 112), max(0, lit - .6) * 1.8), .72)
    s.a.c.restore(); s.brush([(1270, 610), (1312, 634), (1328, 680)], [2, 9, 3], CREAM_, .75, 2)


def fringe(s, a, b, n, d, seed, expose):
    r = np.random.default_rng(seed)
    for i in range(n): t = (i + .5) / n; x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t; w = 10 * r.uniform(.8, 1.1); e = (x + d[0] + r.normal(0, 7), y + d[1] * r.uniform(.8, 1.1)); s.form([(x - w, y - 8), (x + w, y - 4), (e[0] + w * .8, e[1], 1), (e[0] - w * .7, e[1] - 4, 1)], RED, 9, along=88, size=.5, expose=expose + r.uniform(-.06, .16), rimw=.6, contour=.6)


def basket(s):
    f = s.form
    f([(716, 990), (770, 850), (862, 758), (960, 740), (936, 790), (862, 852), (826, 960), (822, 1236), (770, 1262)], STRAP, 34, along=70, expose=-.12, size=.9)
    for i, (x, y, L, g, e) in enumerate(((560, 1048, 236, 196, -.10), (560, 1010, 250, 157, .02), (640, 1000, 206, 118, .08), (676, 996, 176, 76, .10), (606, 1010, 196, 138, -.06))):
        a = math.radians(-g); u = np.array([math.cos(a), math.sin(a)]); m = np.array([-u[1], u[0]]); o = np.array([x, y], float); f([tuple(o), tuple(o + u * L * .30 + m * L * .13), tuple(o + u * L * .66 + m * L * .12), (*(o + u * L), 1), tuple(o + u * L * .66 - m * L * .12), tuple(o + u * L * .30 - m * L * .13)], LEAF_, 26, along=-g, expose=e, size=.8, contour=.8, patch=.6)
        s.brush([tuple(o + u * L * .05), tuple(o + u * L * .5 + m * 3), tuple(o + u * L * .95)], [5, 4, 1], (196, 186, 90), .7); s.brush([tuple(o + u * L * .1 + m * 6), tuple(o + u * L * .5 + m * 9), tuple(o + u * L * .9 + m * 3)], [2, 5, 1], (28, 32, 12), .5)
    BODY = [(498, 1120), (514, 1212), (548, 1300), (606, 1356), (690, 1350), (780, 1288), (806, 1210), (800, 990), (660, 1014), (560, 1056)]
    f(BODY, [(38, 21, 11), (60, 36, 18), (88, 54, 27), (112, 70, 36), (150, 98, 50)], 80, size=.8, rim=.4)
    r = np.random.default_rng(5); s.a.c.save(); s.a.c.clipPath(to_path(s.S(BODY)), skia.ClipOp.kIntersect, True)
    for i in range(8):                                                                   # each strip of cane its own dab, bent round the belly
        for k in range(9):
            u, v = (k + .5 + .5 * (i % 2)) / 9.2, (i + .5) / 8; lx, rx = 498 + 96 * v ** 1.7, 806 - 60 * v ** 3; x = lx + (rx - lx) * (.5 - .5 * math.cos(u * math.pi)); top = 1112 - 128 * ((x - 498) / 308) ** .9; bot = 1366 - 70 * max(0, (x - 620) / 190) ** 1.4 - 130 * max(0, (600 - x) / 105) ** 1.5; y = top + (bot - top) * v; w = max(7, 19 * math.sin(u * math.pi) + 4); h = 12.5; k_ = -.36 * (1 - v)
            lit = np.clip(.50 + .52 * (u - .30) - .50 * (v - .35) + r.normal(0, .12), 0, .99) * 4; j = int(lit); c = mix(STRAW[j], STRAW[min(4, j + 1)], lit - j); q = lambda a, b: (x + a * w * r.uniform(.84, 1.05), y + b * h * r.uniform(.82, 1.05) + a * w * k_)
            s.a.fill(np.array(s.T([q(-1, -1), q(1, -1), q(1, 1), q(-1, 1)])), c); s.a.fill(np.array(s.T([q(-.9, -.9), q(.5, -.9), q(-.6, .7)])), mix(c, CREAM_, .30), .55); s.a.brush(np.array(s.T([q(-.8, .7), q(.8, .7)])), [2.5 * s.K, 2.5 * s.K], UMBER_, .45)
    s.brush([(500, 1130), (520, 1260), (612, 1360), (760, 1310)], [26, 60, 70, 30], (30, 14, 8), .42, 14); s.a.c.restore()
    RIM = [(490, 1112), (556, 1048), (660, 1000), (806, 976), (810, 1022), (668, 1048), (572, 1096), (504, 1164)]; f(RIM, STRAW, 24, lambda m: s.cut(m, [(500, 1134), (564, 1072), (664, 1024), (806, 998)], 36, 34, (255, 218, 152), 6, "tooth"), along=-24, size=.7, rimw=1.1, expose=.04)
    s.brush([(500, 1168), (574, 1100), (670, 1053), (808, 1026)], [9, 12, 12, 8], (56, 32, 17), .95); s.brush([(494, 1108), (560, 1046), (662, 998), (804, 974)], [4, 7, 7, 4], (255, 226, 160), .8)
    f(stroke_poly(spline([(846, 850), (802, 960), (786, 1080), (786, 1200), (744, 1310)], False), [34, 34, 32, 32, 22]), STRAP, 18, along=88, size=.7, expose=-.02)


def dress(s, hem):
    f = s.form
    f([(548, 1704), (700, 1712), (880, 1716), (1060, 1708), (1190, 1688), (1184, 1706), (1010, 1742), (850, 1758), (690, 1759), (556, 1726)], RED, 20, expose=-.40, along=2, rim=0)       # the inside of the far hem
    f([(812, 1236), (736, 1330), (618, 1496), (478, 1652, 1), (490, 1676), (606, 1652, 1), (720, 1500), (842, 1320)], STRAP, 38, along=126, expose=-.04, size=1.0, rimw=1.0, patch=.8)
    P = [(822, 1222), (960, 1246), (1148, 1286), (1166, 1420), (1180, 1560), (1190, 1692, 1), (1010, 1728), (860, 1746), (700, 1748), (548, 1712, 1), (636, 1556), (740, 1372)]
    def pat(m):
        for x, y in ((850, 1300), (822, 1334), (880, 1346)): s.cut(m, [(x - 16, y + 8), (x + 22, y - 8)], 34, 44, seed=x, kind="seed")
        s.cut(m, [(704, 1452), (860, 1462), (1020, 1470), (1178, 1482)], 50, 48, seed=11); s.stripe(m, [(692, 1488), (860, 1500), (1020, 1506), (1180, 1514)], 8, seed=12, gap=.34)
        s.stripe(m, [(*hem(148, .52)[0],), *hem(148, .52)[1:]], 24, seed=13); s.cut(m, hem(92, .52), 47, 46, seed=14, kind="tooth"); s.stripe(m, hem(48, .52), 21, seed=15)
    f(P, RED, 120, pat, along=lambda x, y: 96 + (900 - (x / s.K + s.x0)) * .06, size=1.25, patch=1, expose=.03, rimw=2.2, shade=[([(880, 1240), (1010, 1260), (1080, 1520), (1000, 1720), (930, 1500)], 26, .26), ([(560, 1700), (700, 1420), (800, 1300), (760, 1560), (690, 1750)], 40, .24)])
    for q, w, c, a in (([(850, 1290), (780, 1480), (690, 1740)], [3, 22, 34], (92, 13, 12), .50), ([(1010, 1300), (1024, 1500), (1014, 1720)], [3, 20, 30], (92, 13, 12), .46), ([(1100, 1310), (1124, 1500), (1130, 1700)], [2, 16, 24], (100, 15, 12), .40), ([(890, 1300), (850, 1500), (800, 1740)], [2, 15, 22], (246, 104, 60), .34), ([(1060, 1310), (1078, 1500), (1080, 1710)], [2, 13, 19], (255, 132, 80), .34)): s.brush(q, w, c, a, 5)


def fingers(s, L, w=3.6):
    for P in L: s.brush(P, [1.4, w, 1.6], UMBER_, .85)


def hand_on_staff(s):
    s.form([(1140, 1216), (1160, 1196), (1200, 1190), (1238, 1200), (1252, 1220), (1240, 1236), (1256, 1254), (1242, 1270), (1254, 1288), (1238, 1303), (1240, 1322), (1216, 1338), (1178, 1338), (1150, 1322), (1138, 1268)], SKIN, 34, soft=True, patch=.12, expose=.08, rimw=1.2, size=.8)
    fingers(s, [[(1164, 1236), (1200, 1230), (1246, 1238)], [(1162, 1270), (1204, 1268), (1249, 1272)], [(1164, 1303), (1204, 1304), (1244, 1306)], [(1164, 1222), (1154, 1264), (1164, 1312)]])
    for y in (1216, 1252, 1287, 1320): s.brush([(1184, y), (1212, y - 4), (1238, y)], [1, 7, 1], (255, 206, 138), .6, 1.5)


def near_arm(s):
    f = s.form
    f([(906, 990), (1024, 990), (1018, 1120), (1008, 1200), (1030, 1330), (1052, 1470), (1056, 1530), (988, 1534), (958, 1420), (912, 1270), (894, 1140)], SKIN, 60, soft=True, patch=.14, expose=.02, along=80, rimw=1.3, shade=[([(870, 980), (1060, 980), (1060, 1066), (880, 1090)], 16, .42), ([(880, 1100), (940, 1100), (960, 1300), (1000, 1520), (930, 1500)], 20, .16)])
    for i, (y, c) in enumerate(((1392, 0), (1420, 1), (1448, 0), (1476, 1), (1506, 0))):
        t = (y - 1392) / 114; L, R = 944 + 36 * t, 1040 + 14 * t; f([(L - 4, y - 8), ((L + R) / 2, y - 4), (R + 5, y - 16), (R + 7, y + 11), ((L + R) / 2, y + 24), (L - 2, y + 19)], STRAP if not c else [(120, 74, 54), (178, 120, 86), (222, 168, 110), (246, 202, 140), (255, 228, 170)], 13, along=-5, size=.5, rimw=.8, contour=.8)
    f([(988, 1530), (1056, 1526), (1080, 1584), (1092, 1640), (1086, 1690), (1066, 1704), (1040, 1694), (1012, 1686), (982, 1676), (974, 1662), (1002, 1640), (998, 1600), (984, 1568)], SKIN, 36, soft=True, patch=.12, expose=.03, rimw=1.1, size=.8)
    fingers(s, [[(1028, 1636), (1030, 1664), (1022, 1688)], [(1050, 1640), (1054, 1670), (1050, 1696)], [(1072, 1640), (1077, 1668), (1074, 1698)], [(1002, 1640), (1014, 1626), (1016, 1606)]], 3.4)
    SL = [(862, 960), (880, 862), (922, 796), (980, 778), (1036, 804), (1072, 880), (1084, 970), (1072, 1052, 1), (1010, 1018), (930, 1012), (852, 1036, 1)]
    def pat(m): s.cut(m, [(862, 952), (930, 926), (1010, 932), (1080, 966)], 34, 30, seed=21, kind="brick"); s.stripe(m, [(854, 1006), (930, 978), (1010, 984), (1076, 1022)], 40, (112, 74, 40), 22); s.cut(m, [(860, 1006), (930, 978), (1010, 984), (1072, 1020)], 31, 32, (255, 224, 156), 23, "seed")
    f([(866, 1018), (930, 996), (1010, 1002), (1064, 1040), (1040, 1062), (980, 1046), (900, 1048)], STRAP, 14, expose=-.30, rim=0, size=.6)
    f(SL, RED, 64, pat, along=74, patch=1, expose=.06, rimw=2.0, size=.95, shade=[([(846, 900), (900, 820), (910, 1040), (840, 1050)], 20, .26)])
    for q, w, c, a in (([(960, 800), (940, 880), (950, 940)], [2, 14, 4], (240, 92, 54), .5), ([(1010, 810), (1030, 880), (1034, 940)], [2, 12, 3], (255, 146, 90), .5), ([(900, 850), (896, 900), (902, 940)], [2, 13, 3], (92, 13, 11), .55)): s.brush(q, w, c, a, 3)


FACE = [(1058, 218), (1106, 262), (1136, 318), (1152, 374), (1178, 412), (1206, 422), (1217, 444), (1200, 466), (1199, 480), (1209, 497), (1201, 514), (1204, 534), (1197, 574), (1166, 604), (1110, 618), (1046, 620), (962, 604), (900, 530), (922, 380), (990, 250)]
CALM = dict(eye=1.0, look=(0, 0), brow=(0, 0))


def head(s, FACE, eyes, mouth): head_bun(s); head_face(s, eyes, mouth); head_tie(s)


def head_bun(s):
    f, br = s.form, s.brush
    BUN = [(618, 372), (520, 344), (436, 280), (404, 190), (432, 96), (520, 40), (626, 30), (706, 62), (742, 124), (706, 240), (656, 318)]
    for P, w in (([(622, 366), (520, 336), (410, 344), (346, 424)], [30, 27, 21, 3]), ([(622, 374), (500, 366), (404, 398), (376, 502)], [30, 28, 22, 3]), ([(626, 380), (548, 410), (482, 468), (506, 550)], [30, 27, 21, 3])):
        q = spline(P, False); f(stroke_poly(q, w), HAIR, 13, along=lambda x, y: 150, size=.6, rim=.5, contour=.4); br([tuple(v + (3, -5)) for v in q[4:-6:6]], [1, 5, 4, 1], (150, 84, 38), .8); br([tuple(v + (-2, 5)) for v in q[4:-8:6]], [1, 4, 3, 1], (96, 52, 26), .7)
    f(BUN, HAIR, 120, size=1.0, rim=0, patch=.4, contour=.6, way=(.15, -.98))
    s.strands([[(640, 330), (520, 322), (440, 262), (412, 186), (444, 98)], [(652, 306), (560, 300), (470, 240), (430, 170), (452, 100)], [(664, 280), (580, 262), (506, 206), (482, 138), (520, 70)], [(676, 250), (612, 220), (560, 170), (552, 108), (590, 52)], [(690, 216), (644, 180), (610, 140), (620, 92), (656, 58)], [(704, 180), (678, 150), (664, 116), (682, 84), (704, 78)]], 230, 31, clip=BUN, width=6.5)
    s.sparks([(414, 250), (406, 180), (440, 96), (520, 46), (626, 36), (704, 66)], 32, 6.0, .12, (255, 196, 112)); s.sparks([(440, 286), (424, 190), (456, 110), (530, 62), (620, 52)], 33, 3.8, .55, (190, 112, 52))


def head_tie(s):
    f, br = s.form, s.brush
    TIE = [(712, 84), (746, 62), (790, 84), (808, 140), (776, 194), (716, 250), (652, 302, 1), (664, 232), (694, 156)]; f(TIE, RED, 34, along=-58, patch=1, size=.7, rimw=1.8, expose=.08); [br(P, w, c, a, 1) for P, w, c, a in (([(660, 286), (712, 200), (742, 96)], [2, 9, 3], (100, 14, 12), .8), ([(690, 262), (756, 186), (782, 104)], [2, 7, 2], (110, 16, 13), .7), ([(676, 268), (734, 184), (764, 92)], [1, 6, 2], (255, 158, 100), .7))]


def head_face(s, eyes="up", mouth="smile", e=CALM):
    """e: how open the eye is, where it looks, what the brow does (EXPRESSIONS in wanderer.py)."""
    f, br, op = s.form, s.brush, min(1.12, e["eye"])
    # face
    f(FACE, SKIN, 150, soft=True, patch=.10, size=1.0, expose=.02, rimw=2.9, contour=.35, density=1.2, shade=[([(900, 330), (1010, 250), (1030, 420), (1010, 560), (900, 560)], 34, .16), ([(920, 580), (1040, 596), (1170, 596), (1190, 640), (920, 660)], 20, .34)])
    s.dot(1112, 494, 46, (236, 84, 40), .30, 20); s.dot(1192, 446, 15, (236, 90, 44), .28, 8); s.a.c.save(); s.a.c.clipPath(to_path(s.S(FACE)), skia.ClipOp.kIntersect, True); br([(1146, 378), (1168, 414), (1198, 430)], [2, 8, 3], CREAM_, .55, 2); s.a.c.restore(); br([(1160, 470), (1184, 478), (1196, 478)], [1, 9, 2], (160, 70, 30), .30, 5); br([(1010, 588), (1090, 606), (1160, 594)], [4, 18, 5], (140, 58, 26), .45, 9)
    
    r = np.random.default_rng(2)
    for x, y in ((1096, 462), (1110, 470), (1124, 460), (1106, 454), (1118, 476)): s.dot(x + r.normal(0, 2), y, 2.3, (164, 74, 34), .45)
    HAIRP = [(1078, 210, 1), (1016, 160), (906, 138), (798, 160), (700, 240), (624, 342), (600, 440), (622, 540), (686, 606), (786, 644), (880, 650), (936, 622), (960, 566, 1), (912, 520), (896, 462), (930, 424), (978, 446), (1014, 512, 1), (1002, 430), (1012, 344), (1040, 268)]
    f(HAIRP, HAIR, 170, size=1.15, rim=0, patch=.4, contour=.5, way=(.10, -.99), density=.9)
    s.strands([[(1072, 208), (990, 158), (880, 146), (770, 196), (672, 316)], [(1066, 214), (960, 176), (840, 190), (726, 262), (660, 330)], [(1060, 226), (950, 214), (830, 238), (730, 300), (668, 344)], [(1046, 250), (930, 262), (820, 290), (736, 332), (674, 356)], [(1030, 284), (910, 320), (810, 340), (740, 356), (680, 366)], [(1014, 330), (900, 380), (806, 386), (742, 378), (682, 374)], [(1004, 390), (890, 430), (800, 432), (736, 404), (680, 382)], [(900, 470), (850, 510), (776, 500), (716, 446), (674, 390)], [(900, 540), (840, 584), (750, 560), (690, 490), (664, 398)], [(930, 600), (850, 632), (740, 612), (656, 530), (640, 410)]], 420, 34, clip=HAIRP, width=7.5)
    br([(900, 548), (892, 592), (916, 632)], [18, 34, 14], HAIR[1], .92, 3)
    for P, w in (([(1070, 222), (1030, 290), (992, 356), (936, 408)], [3, 15, 13, 3]), ([(1058, 230), (1000, 300), (930, 352), (850, 380)], [2, 9, 8, 2])): br(P, w, (24, 12, 8), .85); br([(x - 6, y - 5) for x, y in P], [1, 5, 4, 1], (190, 104, 46), .75)
    br([(1012, 344), (1002, 430), (1014, 512)], [8, 14, 2], HAIR[1]); br([(1004, 380), (1002, 440), (1010, 496)], [1, 4, 1], (130, 70, 32), .8)
    s.sparks([(1074, 212), (1010, 164), (906, 143), (800, 165)], 35, 7, .06, (255, 206, 128)); s.sparks([(1050, 214), (960, 172), (860, 170), (780, 200), (716, 252)], 36, 5, .45); s.sparks([(604, 470), (628, 548), (690, 610), (790, 648), (876, 652)], 37, 4.6, .42, (196, 116, 54))
    for P, w in (([(640, 318), (600, 300), (560, 306)], [4, 3, .6]), ([(1070, 214), (1100, 236), (1116, 268)], [5, 3.4, .6]), ([(880, 646), (912, 668), (930, 700)], [6, 4, .8]), ([(700, 612), (680, 640), (690, 668)], [5, 3, .6])): br(P, w, HAIR[1], .95)
    # ear and hoop
    f([(902, 484), (902, 446), (930, 420), (968, 426), (992, 456), (992, 494), (972, 520), (950, 534), (924, 524)], SKIN, 24, soft=True, patch=.1, size=.7, expose=.02, rim=.5, contour=1.0)
    s.fill([(922, 480), (922, 456), (944, 440), (966, 448), (976, 474), (966, 498), (948, 508), (938, 494), (952, 480), (944, 468), (934, 484)], (116, 46, 22), .82, 1.6); br([(916, 484), (914, 452), (936, 430), (966, 436)], [1, 5, 6, 1], (255, 192, 122), .75, 1); br([(976, 470), (978, 494), (962, 512)], [1, 5, 1], (240, 150, 80), .7, 1)
    o = np.linspace(0, 2 * math.pi, 40)[:-1]; ring = np.r_[[(960 + 41 * math.cos(q), 562 + 41 * math.sin(q)) for q in o], [(960 + 41, 562)]]; f([(960 + 41 * math.cos(q), 562 + 41 * math.sin(q)) for q in o[::3]], GOLDEN, 16, size=.6, expose=.10, rimw=1.0, contour=1.0, patch=.6, edge=.5); s.dot(960, 562, 21, (46, 24, 13)); s.dot(958, 565, 15, (74, 38, 20), .8, 3); s.a.c.drawCircle(*s.T([(960, 562)])[0], 21 * s.K, paint((104, 60, 18), stroke=3 * s.K)); br([(958, 508), (962, 528), (960, 544)], [5, 6, 5], (52, 27, 14))
    if op > .1:
        # eye: tall, wet, looking where the light comes from
        q_ = lambda P: [(p[0], 392 + (p[1] - 392) * op, *p[2:]) for p in P]; o = np.linspace(0, 2 * math.pi, 40)[:-1]
        EYE = q_([(1074, 402, 1), (1083, 352), (1110, 326), (1137, 342), (1149, 398), (1143, 430), (1106, 426)]); s.a.c.save(); s.fill(EYE, (246, 226, 188)); s.a.c.clipPath(to_path(s.S(EYE)), skia.ClipOp.kIntersect, True); br([(1070, 372), (1106, 330), (1146, 344)], [12, 24, 12], (150, 104, 66), .50, 6); br([(1080, 420), (1110, 428), (1146, 428)], [2, 9, 3], (255, 244, 216), .7, 3)
        ix, iy = {"up": (1130, 374), "ahead": (1134, 384)}[eyes]; ix, iy = ix + e["look"][0] * 2, iy + e["look"][1] * 2; oval = lambda rx, ry, c, dx=0, dy=0: s.a.fill(np.array(s.T([(ix + dx + rx * math.cos(q) + ry * .10 * math.sin(q), iy + dy + ry * math.sin(q)) for q in o])), c); oval(20, 43, (34, 15, 9)); oval(16, 37, (92, 44, 20)); br([(ix - 6, iy + 26), (ix + 5, iy + 32), (ix + 13, iy + 20)], [2, 12, 3], (196, 108, 44), .8, 3); oval(11, 27, (16, 7, 5), 1, -3); s.dot(ix - 2, iy - 20, 7.5, (255, 250, 236)); s.dot(ix + 8, iy + 16, 3.4, (255, 220, 160), .85); s.a.c.restore()
        br(q_([(1064, 406), (1072, 354), (1106, 322), (1138, 334), (1148, 356)]), [3, 12, 14, 9, 3], (24, 10, 7)); br(q_([(1066, 404), (1056, 409)]), [5, 1.4], (24, 10, 7)); br(q_([(1078, 410), (1104, 430), (1142, 434)]), [2.4, 4.6, 2.4], (62, 26, 15)); br(q_([(1080, 334), (1108, 306), (1136, 314)]), [1, 5, 1], (140, 60, 28), .55, 1.5)
    elif e.get("glad"): br([(1066, 408), (1090, 366), (1118, 358), (1148, 390)], [4, 14, 13, 4], (24, 10, 7))
    else: br([(1064, 386), (1090, 412), (1120, 416), (1148, 398)], [4, 12, 12, 4], (24, 10, 7)); br([(1070, 402), (1060, 410)], [4, 1.4], (24, 10, 7))
    L_, t_ = e["brow"][0] * 2.4, e["brow"][1] * 2.4; b_ = lambda P: [(x, y - L_ + t_ * (1.3 - (x - 1056) / 24)) for x, y in P]; br(b_([(1056, 324), (1074, 293), (1096, 280), (1118, 284)]), [5, 15, 13, 3], (28, 13, 9)); br(b_([(1064, 308), (1082, 288), (1104, 283)]), [1, 3, 1], (120, 64, 32), .7)
    # nose, mouth
    br([(1206, 464), (1194, 462), (1186, 450)], [1.4, 4.6, 1.6], (110, 40, 20), .9); br([(1182, 430), (1200, 435), (1207, 446)], [2, 6, 2], (255, 226, 168), .75, 1)
    if mouth == "smile": br([(1152, 488), (1160, 506), (1180, 517), (1206, 516)], [3, 5, 5, 2.4], (92, 28, 16)); br([(1148, 486), (1152, 482)], [1.4, 3.4], (120, 44, 22), .8); br([(1172, 530), (1190, 534), (1202, 530)], [1, 7, 1], (255, 186, 116), .6, 2); br([(1168, 527), (1186, 528), (1200, 526)], [1, 5, 1], (150, 54, 30), .45, 2)
    elif mouth == "down": br([(1156, 520), (1178, 508), (1205, 508)], [2.4, 5, 2.4], (92, 28, 16))
    elif mouth == "open": s.fill([(1203, 501), (1186, 499), (1173, 506), (1181, 521), (1200, 520)], (96, 30, 20)); s.fill([(1201, 502), (1187, 501), (1182, 505), (1199, 507)], (244, 214, 170), .85); br([(1160, 500), (1174, 502), (1206, 499)], [1.2, 3.6, 2.2], (92, 28, 16)); br([(1172, 507), (1181, 522), (1202, 521)], [1.6, 3.2, 1.8], (92, 28, 16)); br([(1178, 531), (1190, 533), (1200, 530)], [1, 5, 1], (255, 186, 116), .5, 2)
    elif mouth == "soft": br([(1156, 498), (1178, 512), (1206, 510)], [2.4, 5, 2.4], (92, 28, 16))
    else: br([(1160, 506), (1182, 508), (1205, 503)], [2.4, 5, 2.4], (92, 28, 16))


def finish(s):
    """Varnish: motes in the light, warm lights and quiet corners, the tooth of the paper."""
    r = np.random.default_rng(9); K = s.K
    for _ in range(70): x, y = r.uniform(0, s.w), r.uniform(0, s.h * .8); q = r.uniform(1, 3.6) * K; s.a.dot(x, y, q * 3, (255, 190, 96), .16, blur=q * 2); s.a.dot(x, y, q, (255, 214, 136), r.uniform(.3, .85))
    p = s.a.px[..., :3].astype(np.float32); yy, xx = np.mgrid[0:s.h, 0:s.w].astype(np.float32); d = np.hypot((xx / s.w - .52) * 1.05, (yy / s.h - .46)); p *= (1 - .50 * step(.40, .82, d))[..., None]; b = np.dstack([ndi.gaussian_filter(np.maximum(p[..., c] - 168, 0), 15 * K) for c in range(3)]); p = p + b * .42 * np.array([1, .78, .5])
    v = p / 255; v = v * v * (3 - 2 * v) * .38 + v * .62; p = v * 255 * np.array([1.03, .985, .93]); p *= 1 + .022 * tex(_grain, s.h, s.w)[..., None] + .016 * tex(_soft, s.h, s.w)[..., None] + .012 * tex(_dry, s.h, s.w)[..., None]; s.a.px[..., :3] = np.clip(p, 0, 255)


def full(out):
    s = Study(-270, -90, 1450, 2470, .80); ground_and_air(s)
    r = np.random.default_rng(4)
    for i in range(1100): x = r.uniform(-300, 1480); y = 2384 + r.normal(0, 26) + 30 * abs((x - 640) / 900) ** 2; g = np.exp(-((x - 700) / 620) ** 2); c = mix((40, 34, 14), (176, 150, 58), float(np.clip(g * r.uniform(.2, 1), 0, 1))); s.brush([(x - 60, y), (x - 10, y + r.normal(0, 5)), (x + 60, y + r.normal(0, 7))], [2, r.uniform(9, 20), 2], c, .42)
    s.fill([(690, 2366), (900, 2350), (1200, 2366), (1190, 2398), (900, 2410), (640, 2396)], (22, 12, 7), .62, 16); figure(s)
    for i in range(230):
        x = r.normal(780, 380); h = r.uniform(22, 78) * (1 if abs(x - 900) > 330 else .62); b = r.normal(0, .35) * h; y = 2404 + r.uniform(-8, 26); q = np.array(s.T([(x - 3.4, y), (x + b * .35 - 2.6, y - h * .55), (x + b, y - h), (x + b * .35 + 2.6, y - h * .55), (x + 3.4, y)])); s.a.fill(q, mix((62, 56, 20), (222, 184, 82), float(np.clip(r.beta(1.6, 1.8) * np.exp(-((x - 760) / 700) ** 2) * 1.3, 0, 1))), .94)
    finish(s); s.a.save(out)


def bust(out): s = Study(300, -50, 1390, 1010, 1.5, .80); ground_and_air(s, False); figure(s); finish(s); s.a.save(out)


if __name__ == "__main__": {"full": full, "bust": bust}[sys.argv[1]](sys.argv[2])
