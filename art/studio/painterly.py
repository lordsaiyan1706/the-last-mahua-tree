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
WARM, COOL = np.array([1.36, 1.10, .76]), np.array([.40, .38, .38])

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


BARK = [(36, 20, 14), (78, 46, 29), (126, 80, 47), (194, 138, 80)]
BARK_RED = [(42, 20, 14), (92, 47, 31), (144, 80, 48), (208, 142, 84)]
BARK_GREY = [(36, 26, 20), (82, 60, 42), (134, 104, 70), (196, 164, 110)]
MOSS = [(38, 42, 14), (88, 96, 26), (150, 150, 40), (222, 206, 82)]


def blocks(rgb, n=6, k=.75):
    """Pull smooth light together into a few clear values, as opaque paint is mixed."""
    v = np.maximum(rgb.max(-1), 1.0); q = v / 255 * n; s = (np.floor(q) + np.clip((q - np.floor(q) - .5) * 2.4 + .5, 0, 1)) / n * 255; return rgb * ((1 - k) + k * s / v)[..., None]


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
        H = np.sqrt(np.maximum(0, 1 - x ** 2)) * W * .95 + g * relief * .8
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
        sunside = np.clip(nx * .74 - ny * .67, 0, 1) * step(.60, .94, x)            # gold catching the edge
        rgb = blocks(base * light * shade) + np.array([255, 178, 78]) * (sunside * .62 * (.45 + .55 * deep))[..., None]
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
        # flat dabs, large to small, then a few long fibres: dark in the hollows, gold where the light runs
        for L, Wd, al, k, blur, cap in ((length * 1.7, width * 2.5, .70, .9, 4.0, 0), (length * 1.1, width * 1.7, .74, 1.0, 2.4, 0), (length * .62, width * .9, .80, .9, 1.2, 0), (length * 1.9, width * .30, .62, .22, .8, 1)):
            soft = np.dstack([ndi.gaussian_filter(rgb8[..., c] * A, blur) for c in range(3)]) / np.maximum(ndi.gaussian_filter(A, blur), .05)[..., None]
            n = int(len(ys) / (L * Wd) * 1.5 * k * density); pick = rng.integers(0, len(ys), n); px, py = xs[pick], ys[pick]
            tone_ = rng.choice([.62, 1.42], n, p=[.6, .4]) if cap else rng.uniform(.84, 1.17, n)
            C = soft[py, px] * tone_[:, None] + rng.normal(0, 1, n)[:, None] * np.array([7, 4, 1]); th = self.dir[py, px] + rng.normal(0, .08 if cap else .20, n)
            ll, ww = L * rng.uniform(.5, 1.25, n), Wd * rng.uniform(.5, 1.25, n); dx, dy = np.cos(th) * ll / 2, np.sin(th) * ll / 2
            inside = A[np.clip((py + dy).astype(int), 0, self.h - 1), np.clip((px + dx).astype(int), 0, self.w - 1)] * A[np.clip((py - dy).astype(int), 0, self.h - 1), np.clip((px - dx).astype(int), 0, self.w - 1)]
            p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kRound_Cap if cap else skia.Paint.kButt_Cap)
            for j in range(n):
                if inside[j] < .3 and rng.random() < .8: continue
                p.setColor(col(C[j], al)); p.setStrokeWidth(float(ww[j])); out.c.drawLine(float(px[j] - dx[j]), float(py[j] - dy[j]), float(px[j] + dx[j]), float(py[j] + dy[j]), p)
        return out


# ------------------------------------------------------------------ foliage

_LEAF = skia.Path(); _LEAF.moveTo(0, 0); _LEAF.cubicTo(.18, -.36, .74, -.36, 1, 0); _LEAF.cubicTo(.74, .36, .18, .36, 0, 0)
_VEIN = skia.Path(); _VEIN.moveTo(.06, 0); _VEIN.lineTo(.90, 0)
LEAF_GOLD = [(52, 42, 12), (112, 92, 22), (182, 150, 38), (236, 202, 78), (255, 238, 156)]
LEAF_GREEN = [(24, 34, 16), (52, 68, 24), (98, 112, 34), (164, 164, 54), (232, 214, 104)]
LEAF_RUST = [(58, 22, 14), (124, 44, 22), (190, 78, 34), (232, 134, 60), (255, 208, 124)]


def touch(a, x0, y0, x1, y1, size=1.0, n=1.0, seed=0, alpha=.38):
    """The hand in it: small flat touches over what is there, each a little warmer, cooler, lighter or darker than the paint it sits on."""
    M = a.c.getTotalMatrix(); tx, ty = M.getTranslateX(), M.getTranslateY(); X0, Y0, X1, Y1 = max(0, int(x0 + tx)), max(0, int(y0 + ty)), min(a.w, int(x1 + tx)), min(a.h, int(y1 + ty))
    if X1 - X0 < 4 or Y1 - Y0 < 4: return
    src = a.px[Y0:Y1, X0:X1].astype(np.float32); ys, xs = np.nonzero(src[..., 3] > 225)
    if not len(ys): return
    r = np.random.default_rng(seed + 77); g = ndi.gaussian_filter(src[..., :3].mean(-1), 2.0); gy, gx = np.gradient(g); k = int(len(ys) / (95 * size ** 2) * n); i = r.integers(0, len(ys), k); px, py = xs[i], ys[i]
    th = np.arctan2(gx[py, px], -gy[py, px]) + r.normal(0, .30, k); C = src[py, px, :3] * r.normal(1, .13, k)[:, None] + r.normal(0, 1, k)[:, None] * np.array([7, 2, -5]); L, w = r.uniform(5, 15, k) * size, r.uniform(2.2, 5.5, k) * size
    p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeCap=skia.Paint.kButt_Cap); p.setBlendMode(skia.BlendMode.kSrcATop); a.c.save(); a.c.resetMatrix()
    for j in range(k):
        dx, dy = math.cos(th[j]) * L[j] / 2, math.sin(th[j]) * L[j] / 2; p.setColor(col(np.clip(C[j], 0, 255), alpha)); p.setStrokeWidth(float(w[j])); a.c.drawLine(float(X0 + px[j] - dx), float(Y0 + py[j] - dy), float(X0 + px[j] + dx), float(Y0 + py[j] + dy), p)
    a.c.restore()


def one_leaf(a, x, y, L, ang, c, wide=.30, bend=0.0, lit=1.0, vein=True):
    """One leaf laid down in three touches: the whole, its shaded half, a light along the rib."""
    t = np.linspace(0, 1, 9); w = np.sin(np.pi * t ** .80) ** .9 * L * wide / 2; mid = np.c_[t * L, np.sin(np.pi * t * .5) ** 2 * L * bend]; g = math.radians(ang); R = np.array([[math.cos(g), math.sin(g)], [-math.sin(g), math.cos(g)]]); n = normals(mid)
    up, lo, m = [(q @ R) + (x, y) for q in (mid + n * w[:, None], mid - n * w[:, None], mid)]
    if up[4, 1] > lo[4, 1]: up, lo = lo, up                                               # the upper half faces the sun
    c = np.asarray(c, float); a.fill(np.r_[up, lo[::-1]], c); a.fill(np.r_[m, lo[::-1]], c * np.array([.68, .72, .74]))
    if vein: a.brush(m[1:-1], [L * .035, L * .012], np.minimum(255, c * 1.25 + 14) * lit, .75); a.brush(up[2:7], [L * .01, L * .035, L * .01], np.minimum(255, c * 1.32 + 24), .75)


def foliage(a, blobs, size=26, palette=LEAF_GREEN, seed=0, density=1.0, droop=.35, bright=1.0, contrast=1.0, heart=1.0):
    """Masses of leaves, large enough to be read one by one. blobs: (x, y, rx, ry). Dark and quiet inside and below, gold on top."""
    rng = np.random.default_rng(seed); size = size * (1.45 if size >= 18 else 1.2); P = []
    for x, y, rx, ry in blobs:
        t = np.linspace(0, 2 * math.pi, 25)[:-1]; k = (.60 + .20 * noise(t * 1.3, np.full(24, x * .01), seed)) * heart
        if heart: a.fill(spline(np.c_[x + np.cos(t) * rx * k, y + np.sin(t) * ry * k]), ramp(np.array(.06), *palette), .92, blur=7); a.fill(spline(np.c_[x + rx * .10 + np.cos(t) * rx * k * .74, y - ry * .14 + np.sin(t) * ry * k * .70]), ramp(np.array(.24), *palette))
    for x, y, rx, ry in blobs:
        n = max(1, int(rx * ry * 3.1 / (size * size * .22) * density * .92)); t, q = rng.uniform(0, 2 * math.pi, n), np.sqrt(rng.random(n)); lump = .82 + .15 * np.sin(t * 5 + x) + .15 * np.sin(t * 9 + y); ux, uy = q * np.cos(t) * lump, q * np.sin(t) * lump
        P.append(np.c_[x + ux * rx, y + uy * ry, ux, uy, rng.random(n)])
    P = np.concatenate(P); P = P[np.argsort(P[:, 4] - P[:, 3] * .25)]; clump = noise(P[:, 0] / 84, P[:, 1] / 66, seed) - .5
    tone = np.clip((.14 + .40 * P[:, 4] + (P[:, 2] * .20 - P[:, 3] * .34) * contrast + clump * .50) * bright, 0, 1); tone = (np.round(tone * 7) / 7) * .65 + tone * .35
    C = ramp(tone, *palette) * rng.uniform(.92, 1.08, len(P))[:, None]; ang = 90 * droop + (1 - droop) * np.degrees(np.arctan2(P[:, 3], P[:, 2])) + rng.normal(0, 30, len(P)); s = size * rng.uniform(.70, 1.25, len(P)) * (.8 + .35 * P[:, 4])
    for j in range(len(P)):
        L = float(s[j]); g = float(ang[j]); one_leaf(a, P[j, 0] - math.cos(math.radians(g)) * L * .4, P[j, 1] - math.sin(math.radians(g)) * L * .4, L, g, C[j], rng.uniform(.38, .56), rng.normal(0, .10), vein=P[j, 4] > .45)
    if size > 22: touch(a, P[:, 0].min() - size, P[:, 1].min() - size, P[:, 0].max() + size, P[:, 1].max() + size, min(1.0, size / 38), 1.0, seed)


def plant(a, x, y, h, n=11, seed=0, palette=LEAF_GREEN, spread=1.0, wide=.31, bright=1.0):
    """A broad-leaved plant: long leaves that rise from one place and bow outward, light falling through them."""
    r = np.random.default_rng(seed); G = np.linspace(-1, 1, n) + r.normal(0, .07, n)
    for k in sorted(range(n), key=lambda k: (abs(G[k]) < .5, r.random())):
        g = float(np.clip(G[k], -1.1, 1.1)); L = h * r.uniform(.78, 1.08) * (1 - .16 * abs(g)); c = ramp(np.array(np.clip((.34 + .26 * r.random() + .16 * g + (.10 if abs(g) < .5 else -.06)) * bright, 0, 1)), *palette)
        one_leaf(a, x + g * h * .07, y - r.uniform(0, h * .10), L, -90 + g * 52 * spread, c, wide * r.uniform(.80, 1.1), g * .62 + r.normal(0, .05))
    touch(a, x - h * 1.1, y - h * 1.15, x + h * 1.1, y + 6, float(np.clip(h / 190, .5, 1)), 1.0, seed)


def posy(a, x, y, h, n, c, heart_=(236, 176, 62), seed=0, petals=5, s=.17):
    """Small wild flowers on thin stems."""
    r = np.random.default_rng(seed)
    for k in range(n):
        q = x + r.uniform(-.5, .5) * h * 1.1; e = y - h * r.uniform(.55, 1.05); a.brush(spline([(x + (q - x) * .3, y), (q - 3, (y + e) / 2), (q, e)], False), [h * .03, h * .02], (92, 100, 34)); one_leaf(a, x + (q - x) * .5, y - h * .25, h * .34, -90 + r.uniform(-60, 60), ramp(np.array(.5), *LEAF_GREEN), .34)
        z = h * s * r.uniform(.8, 1.15); w = r.uniform(0, 6)
        for i in range(petals): g = w + i * 2 * math.pi / petals; one_leaf(a, q, e, z, math.degrees(g), np.array(c) * r.uniform(.90, 1.04), .72, vein=False)
        a.dot(q, e, z * .24, heart_)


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


def mushrooms(a, x, y, s, n, seed=0, cap=((120, 56, 30), (206, 128, 66), (255, 220, 150)), glow=None):
    rng = np.random.default_rng(seed)
    for k in range(n):
        X, h = x + rng.uniform(-1, 1) * s * n * .30, s * rng.uniform(.5, 1.15)
        w = h * rng.uniform(.65, 1.0)
        lean = rng.normal(0, h * .12)
        a.brush(np.array([[X, y + 4], [X + lean * .4, y - h * .5], [X + lean, y - h * .9]]), [h * .20, h * .13, h * .15], (150, 118, 84)); a.brush(np.array([[X + h * .04, y], [X + lean + h * .03, y - h * .86]]), [h * .07, h * .05], (226, 192, 140), .8)
        C = lambda q: spline([(X + lean - w * .55 * q, y - h * .80), (X + lean - w * .40 * q, y - h * (.80 + .28 * q)), (X + lean, y - h * (.80 + .42 * q)), (X + lean + w * .40 * q, y - h * (.80 + .28 * q)), (X + lean + w * .55 * q, y - h * .80), (X + lean, y - h * .74)])
        a.fill(C(1), cap[0]); a.fill(C(.86) + (w * .05, -h * .015), cap[1]); a.fill(C(.46) + (w * .16, -h * .12), cap[2], .75, blur=h * .05)
        if glow: a.dot(X + lean, y - h * .8, h * .55, glow, .13, blur=h * .34)


def rooted(a, foot, seed=3):
    """The foot of a thing that stands in moss: an uneven edge that sinks into it, with moss climbing up. Never a cut."""
    X = np.arange(a.w, dtype=float); e = foot - 10 + 16 * (noise(X / 26, np.full(a.w, seed * 1.7), 2) - .5); yy = np.arange(a.h, dtype=float)[:, None]; a.px[:] = (a.px * (1 - step(-9, 9, yy - e[None]))[..., None]).astype(np.uint8)
    row = a.px[int(foot) - 30, :, 3] > 120; xs = np.nonzero(row)[0]; r = np.random.default_rng(seed)
    for _ in range(int(len(xs) * .55)):
        x = float(xs[r.integers(len(xs))]); y = float(e[int(x)]) + r.uniform(-5, 5); L = r.uniform(7, 26); a.brush(np.array([[x + r.normal(0, 3), y - L], [x, y - L * .4], [x + r.normal(0, 3), y + 5]]), [1, r.uniform(3, 6), 4], ramp(np.array(np.clip(r.normal(.55, .17), 0, 1)), *MOSS), .92)
    return a


def haze_out(a, y0, y1):
    """Fade a picture to nothing between two heights."""
    m = 1 - step(y0, y1, np.arange(a.h, dtype=float))
    a.px[:] = (a.px * m[:, None, None]).astype(np.uint8)
    return a
