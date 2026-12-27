"""
Natural surfaces for The Last Mahua Tree: bark, moss, foliage, earth. No ink line, no ornament.

kit.py draws what is *meaningful* (the Mahua, animals, landmarks) with line and pattern.
This file paints everything else, so that the ornament stands out against it.

A form is sculpted as a height field (roundness + bark plates + grain), lit by one low sun from the
upper right, then repainted with thousands of short brush strokes that run along the growth.
"""
import math
import numpy as np
import skia
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from kit import Art, col, mix, normals, paint, resample, spline, stroke_poly

SUN = np.array([.60, -.62, .50]); SUN = SUN / np.linalg.norm(SUN)
WARM, COOL = np.array([1.42, 1.06, .60]), np.array([.40, .42, .36])

_r = np.random.default_rng(11)
_N = []
for _ in range(5):                                   # tiling noise, equalised to a flat 0..1 spread; one feature is 16 px
    g = ndi.gaussian_filter(_r.standard_normal((1024, 1024)), 5.5, mode="wrap")
    _N.append((np.argsort(np.argsort(g.ravel())) / g.size).reshape(g.shape).astype(np.float32))


def noise(u, v, k=0):
    """Smooth noise 0..1. One unit of u or v is about one feature."""
    if np.ndim(u) == 0: return float(noise(np.array([u]), np.array([v]), k)[0])
    return ndi.map_coordinates(_N[k % 5], [np.asarray(v) * 16 % 1024, np.asarray(u) * 16 % 1024], order=1, mode="grid-wrap")


def ridge(u, v, k=0):
    return 1 - np.abs(2 * noise(u, v, k) - 1)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ramp(t, *cols):
    """Colour ramp through evenly spaced colours."""
    t = np.clip(t, 0, 1) * (len(cols) - 1)
    C = np.array(cols, float)
    i = np.minimum(t.astype(int), len(cols) - 2)
    f = (t - i)[..., None]
    return C[i] * (1 - f) + C[i + 1] * f


BARK = [(24, 12, 8), (62, 32, 19), (112, 64, 34), (168, 108, 58)]
BARK_RED = [(30, 12, 8), (84, 34, 18), (148, 66, 30), (204, 120, 58)]
BARK_GREY = [(22, 18, 15), (58, 48, 36), (102, 88, 62), (160, 142, 98)]
MOSS = [(26, 32, 10), (62, 74, 20), (118, 124, 34), (186, 178, 62)]


class Layer:
    """Straight-alpha float picture plus the direction of growth at every pixel."""

    def __init__(self, w, h):
        self.w, self.h = int(w), int(h)
        self.rgb = np.zeros((self.h, self.w, 3), np.float32)
        self.a = np.zeros((self.h, self.w), np.float32)
        self.dir = np.zeros((self.h, self.w), np.float32)

    def put(self, y0, x0, rgb, a, ang):
        H, W = a.shape
        ya, xa = max(0, y0), max(0, x0); yb, xb = min(self.h, y0 + H), min(self.w, x0 + W)
        if yb <= ya or xb <= xa: return
        s = np.s_[ya - y0:yb - y0, xa - x0:xb - x0]; d = np.s_[ya:yb, xa:xb]
        A = a[s][..., None]
        self.rgb[d] = rgb[s] * A + self.rgb[d] * (1 - A)
        self.a[d] = a[s] + self.a[d] * (1 - a[s])
        self.dir[d] = np.where(a[s] > .5, ang[s], self.dir[d])

    def tube(self, pts, widths, palette=BARK, seed=0, relief=15, moss=.35, plates=1.0, ends=True, shade=1.0, wobble=1.0, knots=()):
        """Trunk, branch, root or log along a spline, with bark that follows it."""
        S = resample(spline(pts, False), 5)
        w = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(widths)), widths) / 2
        # uneven outline: swellings and bites, never a clean pipe
        q = np.arange(len(S)) * 5.0
        n = normals(S)
        S = S + n * ((noise(q / 260, np.full(len(S), seed * 3.1), 1) - .5) * w * .30 * wobble)[:, None]
        w = w * (1 + wobble * (.24 * noise(q / 120, np.full(len(S), seed * 7.7), 2) - .10))
        pad = int(w.max() + relief + 8)
        x0, y0 = (S.min(0) - pad).astype(int); x1, y1 = (S.max(0) + pad).astype(int)
        x0, y0 = max(x0, -pad), max(y0, -pad); x1, y1 = min(x1, self.w + pad), min(y1, self.h + pad)
        if x1 <= x0 + 1 or y1 <= y0 + 1: return S, w                                  # wholly outside the picture
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
        P = np.c_[xx.ravel(), yy.ravel()]
        d, i = cKDTree(S).query(P, distance_upper_bound=pad + 4, workers=4)
        ok = i < len(S)
        i = np.where(ok, i, 0)
        t = np.gradient(S, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]
        rel = P - S[i]
        across = rel[:, 0] * -t[i, 1] + rel[:, 1] * t[i, 0]
        along = i * 5.0 + rel[:, 0] * t[i, 0] + rel[:, 1] * t[i, 1]
        W = w[i]
        sh = yy.shape
        dist = np.where(ok, d, 1e4).reshape(sh); W = W.reshape(sh); u = along.reshape(sh); v = across.reshape(sh)
        ang = np.arctan2(t[i, 1], t[i, 0]).reshape(sh)
        o = seed * 13.37
        warp = (noise(u / 210 + o, v / 90 + o, 3) - .5) * 46
        for kx, ky, kr in knots:                                                 # bark flows round a knot
            r = np.hypot(xx - kx, yy - ky); warp += np.exp(-(r / kr) ** 2) * kr * np.sign(v + 1e-3) * .8
        a = ridge(u / (240 * plates) + o, (v + warp) / (34 * plates) + o, 0) ** 1.4
        b = ridge(u / (80 * plates) + o, (v + warp * 1.2) / (13 * plates) + o, 1)
        c = noise(u / 16 + o, v / 6 + o, 2)
        g = a * .58 + b * .30 + c * .12
        edge = W - dist + (g - .45) * relief * .5
        alpha = np.clip(edge + .5, 0, 1)
        x = np.clip(dist / np.maximum(W, 1), 0, 1)
        H = np.sqrt(np.maximum(0, 1 - x ** 2)) * W * .85 + g * relief
        gy, gx = np.gradient(H)
        inv = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
        nx, ny, nz = -gx * inv, -gy * inv, inv
        lit = np.clip(nx * SUN[0] + ny * SUN[1] + nz * SUN[2], 0, 1)
        deep = step(.12, .55, g)
        tone = np.clip(g * .85 + (noise(u / 60 + o, v / 40, 4) - .5) * .55, 0, 1)
        base = ramp(tone, *palette)
        # moss settles on what faces up, in patches
        up = np.clip(np.gradient(ndi.gaussian_filter(H, 5))[0] * .9, -1, 1)
        up = np.where(np.isfinite(up), up, 0)
        m = step(.52, .80, moss * .9 + up * .42 + (noise(xx / 74 + o, yy / 54 + o, 1) - .5) * .85 + (c - .5) * .25 + .10)
        fuzz = noise(xx / 5, yy / 5, 0) * .55 + noise(xx / 13, yy / 13, 2) * .45
        base = base * (1 - m[..., None]) + ramp(fuzz * .9 + .05, *MOSS) * m[..., None]
        deep = deep * (1 - m) + (.5 + .5 * fuzz) * m
        light = (COOL * (.55 + .45 * nz)[..., None] + WARM * (lit ** 1.25)[..., None] * 1.05) * (.30 + .70 * deep)[..., None]
        sunside = np.clip(nx * .74 - ny * .67, 0, 1) * step(.72, .98, x)            # gold catching the edge
        rgb = base * light * shade + np.array([255, 176, 74]) * (sunside * .55 * (.4 + .6 * deep))[..., None]
        self.put(y0, x0, rgb.astype(np.float32), alpha.astype(np.float32), ang.astype(np.float32))
        return S, w

    # -------------------------------------------------------------- strokes

    def brushed(self, density=1.0, length=26, width=6.5, seed=0, keep=.35):
        """Repaint with strokes along the growth: large, then small. Returns an Art."""
        rng = np.random.default_rng(seed)
        out = Art(self.w, self.h)
        rgb8 = np.clip(self.rgb, 0, 255)
        A = np.clip(self.a, 0, 1)
        out.px[..., :3] = (rgb8 * A[..., None]).astype(np.uint8); out.px[..., 3] = (A * 255).astype(np.uint8)
        ys, xs = np.nonzero(A > .6)
        if not len(ys): return out
        detail = ndi.gaussian_gradient_magnitude(rgb8.mean(-1), 2.0)
        for L, Wd, al, k, blur in ((length * 1.5, width * 1.7, .55, .45, 3.0), (length, width, .75, 1.0, 1.6), (length * .5, width * .46, .85, 1.5, .7)):
            soft = np.dstack([ndi.gaussian_filter(rgb8[..., c] * A, blur) for c in range(3)]) / np.maximum(ndi.gaussian_filter(A, blur), .05)[..., None]
            n = int(len(ys) / (L * Wd) * 1.5 * k * density)
            pick = rng.integers(0, len(ys), n)
            px, py = xs[pick], ys[pick]
            C = soft[py, px] * rng.uniform(.86, 1.16, n)[:, None] + rng.normal(0, 4, (n, 3))
            th = self.dir[py, px] + rng.normal(0, .16, n)
            ll = L * rng.uniform(.5, 1.3, n) / (1 + detail[py, px] * .02)
            ww = Wd * rng.uniform(.5, 1.3, n)
            dx, dy = np.cos(th) * ll / 2, np.sin(th) * ll / 2
            p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kRound_Cap)
            for j in range(n):
                p.setColor(col(C[j], al)); p.setStrokeWidth(float(ww[j]))
                out.c.drawLine(float(px[j] - dx[j]), float(py[j] - dy[j]), float(px[j] + dx[j]), float(py[j] + dy[j]), p)
        return out


# ------------------------------------------------------------------ foliage

_LEAF = skia.Path(); _LEAF.moveTo(0, 0); _LEAF.cubicTo(.18, -.36, .74, -.36, 1, 0); _LEAF.cubicTo(.74, .36, .18, .36, 0, 0)
_VEIN = skia.Path(); _VEIN.moveTo(.06, 0); _VEIN.lineTo(.90, 0)
LEAF_GOLD = [(22, 24, 8), (58, 62, 16), (124, 118, 26), (206, 174, 50), (255, 226, 120)]
LEAF_GREEN = [(12, 20, 10), (34, 50, 18), (74, 92, 30), (140, 148, 50), (214, 204, 104)]
LEAF_RUST = [(26, 12, 8), (78, 32, 14), (150, 72, 24), (212, 130, 44), (255, 206, 110)]


def foliage(a, blobs, size=26, palette=LEAF_GREEN, seed=0, density=1.0, droop=.35, bright=1.0, contrast=1.0, heart=1.0):
    """Masses of leaves. blobs: (x, y, rx, ry). Dark inside and below, gold where the sun comes through."""
    rng = np.random.default_rng(seed)
    P = []
    for x, y, rx, ry in blobs:
        t = np.linspace(0, 2 * math.pi, 25)[:-1]
        k = (.74 + .20 * noise(t * 1.3, np.full(24, x * .01), seed)) * heart
        if heart: a.fill(spline(np.c_[x + np.cos(t) * rx * k, y + np.sin(t) * ry * k]), ramp(np.array(.12), *palette))
    for x, y, rx, ry in blobs:
        n = int(rx * ry * 3.1 / (size * size * .22) * density)
        t, q = rng.uniform(0, 2 * math.pi, n), np.sqrt(rng.random(n))
        lump = .80 + .30 * np.sin(t * 5 + x) * .5 + .18 * np.sin(t * 11 + y)
        ux, uy = q * np.cos(t) * lump, q * np.sin(t) * lump
        depth = rng.random(n)
        P.append(np.c_[x + ux * rx, y + uy * ry, ux, uy, depth])
    P = np.concatenate(P); P = P[np.argsort(P[:, 4])]
    clump = noise(P[:, 0] / 70, P[:, 1] / 58, seed) - .5
    tone = .16 + .42 * P[:, 4] + (P[:, 2] * .20 - P[:, 3] * .30) * contrast + clump * .55
    tone = np.clip(tone * bright, 0, 1)
    C = ramp(tone, *palette) * rng.uniform(.88, 1.12, len(P))[:, None]
    ang = 90 * droop + (1 - droop) * np.degrees(np.arctan2(P[:, 3], P[:, 2])) + rng.normal(0, 34, len(P))
    s = size * rng.uniform(.65, 1.25, len(P)) * (.8 + .35 * P[:, 4])
    sq = rng.uniform(.55, 1.15, len(P))
    p = skia.Paint(AntiAlias=True); e = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=.05)
    for j in range(len(P)):
        a.c.save(); a.c.translate(float(P[j, 0]), float(P[j, 1])); a.c.rotate(float(ang[j])); a.c.scale(float(s[j]), float(s[j] * sq[j]))
        p.setColor(col(C[j])); a.c.drawPath(_LEAF, p)
        if P[j, 4] > .55: e.setColor(col(C[j] * 1.28 + 8, .55)); a.c.drawPath(_VEIN, e)
        a.c.restore()


def strands(a, x0, x1, y, length, seed=0, palette=MOSS, n=None, sun=.5):
    """Hanging moss: curtains of fine threads, uneven at the bottom."""
    rng = np.random.default_rng(seed)
    n = n or int((x1 - x0) / 2.6)
    X = np.sort(rng.uniform(x0, x1, n)); rng.shuffle(X)
    prof = noise((X - x0) / 60 + seed, np.zeros(n), 2)
    p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kRound_Cap)
    yy = y(X) if callable(y) else np.full(n, y)
    for j in range(n):
        L = length * (.15 + .95 * prof[j]) * rng.uniform(.6, 1.1)
        t = np.clip(rng.normal(.42 + sun * .35 * (X[j] - x0) / max(1, x1 - x0), .20), .05, 1)
        c = ramp(np.array(t), *palette)
        q = skia.Path(); q.moveTo(float(X[j]), float(yy[j] - 4)); b = rng.normal(0, 5)
        q.cubicTo(float(X[j] + b), float(yy[j] + L * .4), float(X[j] - b), float(yy[j] + L * .7), float(X[j] + b * .4), float(yy[j] + L))
        p.setColor(col(c, .9)); p.setStrokeWidth(float(rng.uniform(1.0, 3.4))); a.c.drawPath(q, p)
        if rng.random() < .16: a.dot(X[j] + b * .4, yy[j] + L, rng.uniform(1.5, 3.2), c)


def blades(a, x, y, h, n, seed=0, palette=LEAF_GOLD, spread=1.0, w=.055):
    """Grass and sedge tufts, back-lit at the tips."""
    rng = np.random.default_rng(seed)
    for k in np.argsort(rng.random(n)):
        g = rng.normal(0, .5) * spread
        L = h * rng.uniform(.45, 1.1)
        S = spline([(x + g * h * .22, y + 3), (x + g * h * .42, y - L * .55), (x + g * h * .95, y - L * (1 - .25 * abs(g)))], False, 8)
        t = rng.uniform(.25, .85) + g * .12
        wd = h * w * rng.uniform(.6, 1.2)
        a.fill(stroke_poly(S, [wd, wd * .8, .4]), ramp(np.array(t * .62), *palette))
        a.fill(stroke_poly(S[len(S) // 2:], [wd * .45, .3]), ramp(np.array(min(1, t + .22)), *palette), .85)


def fern(a, x, y, h, seed=0, palette=LEAF_GREEN, fronds=7):
    rng = np.random.default_rng(seed)
    for k in np.argsort(rng.random(fronds)):
        g = (k - (fronds - 1) / 2) / fronds * 2.1 + rng.normal(0, .08)
        L = h * rng.uniform(.8, 1.15)
        S = spline([(x, y), (x + g * L * .42, y - L * .72), (x + g * L * .95, y - L * (.78 - .36 * abs(g)))], False, 16)
        n = normals(S); t = rng.uniform(.30, .62) + g * .16
        for i in range(3, len(S) - 1):
            q = i / len(S); R = L * .20 * math.sin(math.pi * min(1, q * .92 + .12))
            d = S[i] - S[i - 1]; d = d / (np.linalg.norm(d) + 1e-6)
            for s in (-1, 1):
                e = S[i] + (n[i] * s * .86 + d * .5) * R
                a.fill(stroke_poly(np.array([S[i], (S[i] + e) / 2 + d * R * .08, e]), [R * .10, R * .26, .3]), ramp(np.array(np.clip(t + .16 * q + rng.normal(0, .06) + (.12 if s < 0 else 0), 0, 1)), *palette))
        a.brush(S, [h * .018, h * .006], ramp(np.array(.35), *palette))


def mushrooms(a, x, y, s, n, seed=0, cap=((92, 52, 30), (176, 118, 70), (244, 212, 154)), glow=None):
    rng = np.random.default_rng(seed)
    for k in range(n):
        X, h = x + rng.uniform(-1, 1) * s * n * .30, s * rng.uniform(.5, 1.15)
        w = h * rng.uniform(.65, 1.0)
        lean = rng.normal(0, h * .12)
        a.brush(np.array([[X, y + 4], [X + lean * .4, y - h * .5], [X + lean, y - h * .9]]), [h * .20, h * .13, h * .15], (150, 118, 84)); a.brush(np.array([[X + h * .04, y], [X + lean + h * .03, y - h * .86]]), [h * .07, h * .05], (226, 192, 140), .8)
        C = lambda q: spline([(X + lean - w * .55 * q, y - h * .80), (X + lean - w * .40 * q, y - h * (.80 + .28 * q)), (X + lean, y - h * (.80 + .42 * q)), (X + lean + w * .40 * q, y - h * (.80 + .28 * q)), (X + lean + w * .55 * q, y - h * .80), (X + lean, y - h * .74)])
        a.fill(C(1), cap[0]); a.fill(C(.86) + (w * .05, -h * .015), cap[1]); a.fill(C(.46) + (w * .16, -h * .12), cap[2], .75, blur=h * .05)
        if glow: a.dot(X + lean, y - h * .8, h * .55, glow, .13, blur=h * .34)


def haze_out(a, y0, y1):
    """Fade a picture to nothing between two heights."""
    m = 1 - step(y0, y1, np.arange(a.h, dtype=float))
    a.px[:] = (a.px * m[:, None, None]).astype(np.uint8)
    return a
