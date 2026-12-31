"""
Illustration kit for The Last Mahua Tree.

Everything is drawn as authored shapes (splines), then painted: base colour, pattern that
follows the form, light, grain, ink line. Two ideas carry the look:

  * contour patterns: dots and lines are placed on iso-distance curves inside a shape, so
    they wrap a shoulder or a leaf the way a hand would place them;
  * lanes: trunks and branches are tubes split into long bands that run with the growth.

Light always comes from the upper right. Coordinates are pixels, y down.
"""
import math
import numpy as np
import skia
from scipy import ndimage as ndi
from skimage import measure

FOREST, TEAL, TERRA = (0x24, 0x4C, 0x38), (0x15, 0x3C, 0x3B), (0xB9, 0x51, 0x32)
OCHRE, MUSTARD, IVORY, BARK = (0xC2, 0x8B, 0x38), (0xD6, 0xA2, 0x3C), (0xE9, 0xD9, 0xB8), (0x34, 0x27, 0x1F)
# working mixes of the seven palette colours
INK = (0x1C, 0x13, 0x10)
RED = (0xA6, 0x32, 0x24)
RUST = (0x7C, 0x2C, 0x1E)
LEAF = (0x5E, 0x7E, 0x35)
MOSS = (0x35, 0x5C, 0x33)
GLOW = (0xFF, 0xD9, 0x7A)
CREAM = (0xFB, 0xEE, 0xC4)
SKIN = (0xB8, 0x6E, 0x3A)


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def col(c, a=1.0):
    return skia.Color(*[int(max(0, min(255, round(v)))) for v in c[:3]], int(max(0, min(1, a)) * 255))


def paint(c, a=1.0, stroke=None, blur=0, blend=None):
    p = skia.Paint(AntiAlias=True, Color=col(c, a))
    if stroke:
        p.setStyle(skia.Paint.kStroke_Style)
        p.setStrokeWidth(stroke)
        p.setStrokeCap(skia.Paint.kRound_Cap)
        p.setStrokeJoin(skia.Paint.kRound_Join)
    if blur:
        p.setMaskFilter(skia.MaskFilter.MakeBlur(skia.kNormal_BlurStyle, blur))
    if blend:
        p.setBlendMode(blend)
    return p


# ------------------------------------------------------------------ curves

def spline(pts, closed=True, n=14):
    """Catmull-Rom through pts. A point written (x, y, 1) is a sharp corner. Returns an Nx2 array."""
    P = [np.array(p[:2], float) for p in pts]
    corner = [len(p) > 2 and p[2] for p in pts]
    m, out = len(P), []
    for i in range(m if closed else m - 1):
        p1, p2 = P[i], P[(i + 1) % m]
        p0 = P[i - 1] if (closed or i > 0) else p1
        p3 = P[(i + 2) % m] if (closed or i + 2 < m) else p2
        if corner[i]:
            p0 = p1
        if corner[(i + 1) % m]:
            p3 = p2
        # centripetal-ish tangents: scale by the segment so uneven spacing does not overshoot
        d = np.linalg.norm(p2 - p1)
        t1 = (p2 - p0) * d / max(1e-6, np.linalg.norm(p1 - p0) + d)
        t2 = (p3 - p1) * d / max(1e-6, np.linalg.norm(p3 - p2) + d)
        s = np.linspace(0, 1, n, endpoint=False)[:, None]
        out.append((2 * s**3 - 3 * s**2 + 1) * p1 + (s**3 - 2 * s**2 + s) * t1 + (-2 * s**3 + 3 * s**2) * p2 + (s**3 - s**2) * t2)
    if not closed:
        out.append(P[-1][None])
    return np.concatenate(out)


def resample(pts, step):
    pts = np.asarray(pts, float)
    seg = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))]
    if seg[-1] < step:
        return pts[:1]
    s = np.linspace(0, seg[-1], max(2, int(round(seg[-1] / step)) + 1))
    return np.c_[np.interp(s, seg, pts[:, 0]), np.interp(s, seg, pts[:, 1])]


def to_path(pts, closed=True):
    p = skia.Path()
    p.addPoly([skia.Point(float(x), float(y)) for x, y in pts], closed)
    return p


def normals(pts):
    t = np.gradient(pts, axis=0)
    t /= np.maximum(1e-6, np.linalg.norm(t, axis=1))[:, None]
    return np.c_[-t[:, 1], t[:, 0]]


def stroke_poly(pts, widths):
    """Outline of a brush stroke: widths are full widths at evenly spaced stations."""
    pts = np.asarray(pts, float)
    w = np.interp(np.linspace(0, 1, len(pts)), np.linspace(0, 1, len(widths)), widths)[:, None] / 2
    n = normals(pts)
    return np.r_[pts + n * w, (pts - n * w)[::-1]]


def capsule(pts, widths):
    """stroke_poly with rounded ends: limbs overlap cleanly at joints at any angle."""
    P = stroke_poly(pts, widths)
    n = len(P) // 2
    def arc(a, b):
        c, r = (a + b) / 2, np.linalg.norm(a - b) / 2
        t0 = math.atan2(*(a - c)[::-1])
        return np.array([c + r * np.array([math.cos(t0 - s), math.sin(t0 - s)]) for s in np.linspace(0, math.pi, 12)[1:-1]])
    return np.r_[P[:n], arc(P[n - 1], P[n]), P[n:], arc(P[-1], P[0])]


# ------------------------------------------------------------------ surfaces

class Art:
    """An RGBA picture with a skia canvas; `px` is the premultiplied float-free numpy view."""

    def __init__(self, w, h):
        self.w, self.h = int(w), int(h)
        self.px = np.zeros((self.h, self.w, 4), np.uint8)
        self.surface = skia.Surface.MakeRasterDirect(
            skia.ImageInfo.Make(self.w, self.h, skia.kRGBA_8888_ColorType, skia.kPremul_AlphaType), self.px)
        self.c = self.surface.getCanvas()
        self.mode = None        # None: normal. "ink": silhouettes only, swollen by the ink width. "fill": no ink line.

    # primitives
    def fill(self, pts, c, a=1.0, **k):
        self.c.drawPath(to_path(pts), paint(c, a, **k))

    def line(self, pts, c, w, a=1.0, closed=False, **k):
        self.c.drawPath(to_path(pts, closed), paint(c, a, stroke=w, **k))

    def brush(self, pts, widths, c, a=1.0, **k):
        self.fill(stroke_poly(pts, widths), c, a, **k)

    def dot(self, x, y, r, c, a=1.0, **k):
        self.c.drawCircle(float(x), float(y), float(r), paint(c, a, **k))

    def over(self, other, x=0, y=0, a=1.0, blend=None):
        p = skia.Paint(Alphaf=a)
        if blend:
            p.setBlendMode(blend)
        self.c.drawImage(other.image(), x, y, skia.SamplingOptions(), p)

    def image(self):
        return self.surface.makeImageSnapshot()

    def save(self, path, scale=1.0, trim=False, quality=None):
        from PIL import Image
        f = self.px.astype(np.float32)
        al = f[..., 3:4]
        rgb = np.where(al > 0, f[..., :3] * 255 / np.maximum(al, 1), 0)
        im = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), al]).astype(np.uint8), "RGBA")
        box = im.getbbox() if trim else (0, 0, *im.size)
        im = im.crop(box)
        if scale != 1.0:
            im = im.convert("RGBa").resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS).convert("RGBA")
        im.save(path, **({"quality": quality, "method": 4} if quality else {}))
        return box, im.size


_rng = np.random.default_rng(7)


def _noise(size, cells):
    z = ndi.gaussian_filter(_rng.standard_normal((size, size)), size / cells / 2.2, mode="wrap")     # tiles seamlessly
    return (z - z.mean()) / z.std()


NOISE = 1024
_soft = _noise(NOISE, 9) * 0.6 + _noise(NOISE, 31) * 0.4                 # washes of pigment
_dry = ndi.gaussian_filter(_rng.standard_normal((NOISE, NOISE)), (0.8, 2.6), mode="wrap")   # dry-brush streaks
_dry /= _dry.std()
_grain = _rng.standard_normal((NOISE, NOISE))


def tex(t, h, w, ox=0, oy=0):
    return t[np.ix_((np.arange(h) + oy) % NOISE, (np.arange(w) + ox) % NOISE)]


class Field:
    """Distance-to-edge field of a shape, for contour patterns and light."""

    def __init__(self, pts, pad=6, holes=()):
        lo, hi = pts.min(0), pts.max(0)
        self.x, self.y = int(lo[0]) - pad, int(lo[1]) - pad
        self.w, self.h = int(hi[0]) + pad - self.x, int(hi[1]) + pad - self.y
        m = Art(self.w, self.h)
        m.c.translate(-self.x, -self.y)
        m.fill(pts, (255, 255, 255))
        self.mask = m.px[..., 3] / 255.0
        self.d = ndi.distance_transform_edt(self.mask > 0.5)
        self.max = self.d.max()

    def iso(self, depth):
        """Curves at `depth` px inside the edge, smoothed."""
        out = []
        for c in measure.find_contours(ndi.gaussian_filter(self.d, 1.5), depth):
            if len(c) < 12:
                continue
            closed = np.allclose(c[0], c[-1])
            c = ndi.gaussian_filter1d(c, 4, axis=0, mode="wrap" if closed else "nearest")
            out.append(np.c_[c[:, 1] + self.x, c[:, 0] + self.y])
        return out

    def light(self, volume):
        d = np.minimum(self.d, volume)
        z = np.sqrt(np.maximum(0, volume**2 - (volume - d)**2))      # rounded profile
        z = ndi.gaussian_filter(z, max(1.5, volume * 0.10))
        gy, gx = np.gradient(z)
        n = np.sqrt(gx**2 + gy**2 + 1)
        return (-gx * 0.55 + gy * 0.62 + 0.56) / n                    # light from upper right


UMBER = (48, 23, 15)
GOLD = (255, 200, 104)


def dabs(lay, f, seed, size=1.0, strength=.62, density=1.0, spread=.085, along=None):
    """Opaque flat touches of paint: each takes the colour that lies under it, a little off, and follows the form."""
    r = np.random.default_rng(seed + 11); src = lay.px.copy(); gy, gx = np.gradient(ndi.gaussian_filter(f.d, 3)); ys, xs = np.nonzero(f.d > 1)
    k = int(len(xs) / (150 * size ** 2) * density)
    for i in r.integers(0, len(xs), k) if len(xs) else ():
        y, x = ys[i], xs[i]; q = src[y, x]
        if q[3] < 200: continue
        g = math.radians((math.degrees(math.atan2(gx[y, x], -gy[y, x])) if along is None else along) + r.normal(0, 16)); ln, w = r.uniform(8, 19) * size, r.uniform(4, 8.5) * size; off = r.normal(0, spread)
        c = np.clip(q[:3] * (1 + off) + np.array([9, 4, 0]) * off * 8, 0, 255); d = np.array([math.cos(g), math.sin(g)]) * ln / 2; o = np.array([x + f.x, y + f.y], float)
        lay.fill(stroke_poly(np.array([o - d, o + d]), [w, w * r.uniform(.6, 1)]), tuple(int(v) for v in c), strength)


def shape(art, pts, base, pattern=None, volume=40, light=0.55, wash=0.07, ink=4.0, ink_color=UMBER, seed=0,
          rim=0.0, tone=None, melt=()):
    """One form in gouache: base, pattern (clipped, follows the field), light in clear steps, dabs, gold on the lit edge, a thin brown contour.
    melt: ((x0, y0), (x1, y1)) ramps along which the form dissolves into whatever lies under it (muscle joints)."""
    pts = np.asarray(pts, float); ink = ink * .62
    if art.mode == "ink":
        if ink: art.fill(pts, ink_color); art.line(pts, ink_color, ink * 1.4, closed=True)
        return None
    f = Field(pts)
    if f.w < 3 or f.h < 3: return f
    lay = Art(f.w, f.h); lay.c.translate(-f.x, -f.y); lay.c.clipPath(to_path(pts), skia.ClipOp.kIntersect, True); lay.c.drawPaint(paint(base))
    if tone: tone(lay, f)
    if pattern: pattern(lay, f)
    rgb = lay.px[..., :3].astype(np.float32); al = lay.px[..., 3:4].astype(np.float32) / 255; ox, oy = f.x + seed * 131, f.y + seed * 57
    L = f.light(volume); q = np.clip((L - .08) / .88, 0, 1) + .075 * tex(_soft, f.h, f.w, ox, oy); n = 5; q = q * n; q = (np.floor(q) + np.clip((q - np.floor(q) - .5) * 2.6 + .5, 0, 1)) / n
    q = np.clip(.55 + (q - .55) * (.55 + light * .8), 0, 1)[..., None]; dark, lit = rgb * np.array([.46, .37, .38]), rgb * 1.03 + np.array(GOLD) * al * .13
    out = np.where(q < .55, dark + (rgb - dark) * (q / .55), rgb + (lit - rgb) * ((q - .55) / .45)); out *= 1 + .03 * tex(_dry, f.h, f.w, ox, oy)[..., None] + .02 * tex(_grain, f.h, f.w, ox, oy)[..., None]
    lay.px[..., :3] = np.clip(out, 0, 255 * al); size = float(np.clip(min(f.w, f.h) / 95, .30, 1.25)); dabs(lay, f, seed, size, .30 if pattern else .55, spread=.06 if pattern else .08)
    e = np.clip(1.5 - f.d / max(2.5, min(6.5, volume * .16)), 0, 1) * np.clip((L - .55) * 3.6, 0, 1); e = (e * (.42 + .6 * rim))[..., None]; al = lay.px[..., 3:4] / 255.0
    lay.px[..., :3] = np.clip(lay.px[..., :3] * (1 - e) + np.array(GOLD) * al * e, 0, 255 * al)
    if melt and art.mode == "fill":
        yy, xx = np.mgrid[f.y:f.y + f.h, f.x:f.x + f.w]
        for (x0, y0), (x1, y1) in melt:
            dx, dy = x1 - x0, y1 - y0; u = np.clip(((xx - x0) * dx + (yy - y0) * dy) / (dx * dx + dy * dy), 0, 1); lay.px[:] = (lay.px * (1 - u * u * (3 - 2 * u))[..., None]).astype(np.uint8)
    art.c.drawImage(lay.surface.makeImageSnapshot(), f.x, f.y, skia.SamplingOptions(skia.FilterMode.kLinear))
    if ink and art.mode is None: art.line(pts, ink_color, ink, .86, closed=True)
    return f


# ------------------------------------------------------------------ patterns

def _jit(rng, k):
    return 1 + (rng.random() - 0.5) * k


def dots_on(lay, line, spacing, r, c, rng, a=0.95):
    for x, y in resample(line, spacing)[:-1]:
        rr = r * _jit(rng, 0.45)
        lay.c.save()
        lay.c.translate(float(x + rng.normal(0, r * 0.10)), float(y + rng.normal(0, r * 0.10)))
        lay.c.rotate(float(rng.random() * 180))
        lay.c.drawOval(skia.Rect.MakeLTRB(-rr * 1.08, -rr * 0.9, rr * 1.08, rr * 0.9), paint(c, a))
        lay.c.restore()


def dashes_on(lay, line, spacing, length, w, c, rng, angle=90, a=0.95):
    L = resample(line, spacing)
    if len(L) < 3:
        return
    n = normals(L)
    ca, sa = math.cos(math.radians(angle - 90)), math.sin(math.radians(angle - 90))
    for (x, y), (nx, ny) in zip(L, n):
        dx, dy = nx * ca - ny * sa, nx * sa + ny * ca
        l = length * _jit(rng, 0.25) / 2
        lay.brush(np.array([[x - dx * l, y - dy * l], [x, y], [x + dx * l, y + dy * l]]), [w * .5, w, w * .5], c, a)


def rings(bands, seed=1):
    """Contour bands from the edge inward. Each band: (thickness, fill or None, motif, motif colour, size)."""
    def fn(lay, f):
        rng = np.random.default_rng(seed)
        d = 0.0
        while d < f.max - 2:
            for th, fill, motif, mc, size in bands:
                if d > f.max - 2:
                    break
                mid = d + th / 2
                if fill is not None:
                    for c in f.iso(mid):
                        lay.line(c, fill, th + 1, closed=True)
                for c in f.iso(mid) if motif else ():
                    if motif == "dots":
                        dots_on(lay, c, size * 2.7, size, mc, rng)
                    elif motif == "line":
                        lay.line(c, mc, size, closed=True)
                    elif motif == "dash":
                        dashes_on(lay, c, size * 2.2, th * 0.72, size * 0.8, mc, rng)
                    elif motif == "slant":
                        dashes_on(lay, c, size * 2.6, th * 0.95, size * 0.9, mc, rng, 50)
                d += th
    return fn


# ------------------------------------------------------------------ tubes (trunks, branches, roots)

def tube(art, spine, widths, lanes, seed=0, ink=4.0, light=0.75, rim=0.3, scale=1.0, wash=0.09):
    """A tapering limb split into lanes that run along it. lanes: (weight, colour, motif, motif colour)."""
    S = resample(spine, 7)
    n = normals(S)
    n = ndi.gaussian_filter1d(n, 2, axis=0, mode="nearest")
    w = np.interp(np.linspace(0, 1, len(S)), np.linspace(0, 1, len(widths)), widths)
    W = sum(l[0] for l in lanes)
    edge = lambda u: S + n * ((u - 0.5) * w)[:, None]
    outline = np.r_[edge(0), edge(1)[::-1]]
    rng = np.random.default_rng(seed)

    def pat(lay, f):
        u = 0.0
        for weight, c, motif, mc in lanes:
            u1 = u + weight / W
            a, b = edge(u), edge(u1)
            lay.fill(np.r_[a, b[::-1]], c)
            mid = edge((u + u1) / 2)
            lw = w * (u1 - u)
            step = 0.0
            i, acc = 0, 0.0
            while i < len(S) - 1:
                r = lw[i]
                if r > 3.2 * scale:
                    fr = min(1.0, acc / 7 - i)
                    x, y = mid[i] * (1 - fr) + mid[min(i + 1, len(S) - 1)] * fr
                    ang = math.degrees(math.atan2(*(S[min(i + 1, len(S) - 1)] - S[max(i - 1, 0)])[::-1]))
                    lay.c.save()
                    lay.c.translate(float(x), float(y))
                    lay.c.rotate(float(ang))
                    q = r * _jit(rng, 0.2)
                    if motif == "dots":
                        lay.c.drawOval(skia.Rect.MakeLTRB(-q * .25, -q * .23, q * .25, q * .23), paint(mc))
                        gap = .82
                    elif motif == "blocks":
                        lay.c.drawRoundRect(skia.Rect.MakeLTRB(-q * .24, -q * .33, q * .24, q * .33), q * .1, q * .1, paint(mc))
                        gap = .74
                    elif motif == "leafs":
                        for s in (-1, 1):
                            lay.fill(stroke_poly(np.array([[-q * .3, 0], [0, s * q * .2], [q * .34, s * q * .42]]), [q * .05, q * .24, q * .02]), mc)
                        gap = .62
                    elif motif == "eyes":
                        lay.c.drawOval(skia.Rect.MakeLTRB(-q * .42, -q * .32, q * .42, q * .32), paint(mc))
                        lay.c.drawOval(skia.Rect.MakeLTRB(-q * .2, -q * .16, q * .2, q * .16), paint(c))
                        lay.c.drawCircle(0, 0, float(q * .08), paint(mc))
                        gap = 1.05
                    elif motif == "slant":
                        lay.fill(stroke_poly(np.array([[-q * .22, q * .4], [0, 0], [q * .22, -q * .4]]), [q * .06, q * .2, q * .06]), mc)
                        gap = .42
                    else:
                        gap = 1
                    lay.c.restore()
                    adv = max(1, r * gap)
                else:
                    adv = 7
                acc += adv
                i = int(acc / 7)
            u = u1
        u = 0.0
        for weight, *_ in lanes[:-1]:
            u += weight / W
            lay.brush(edge(u), list(np.clip(w[:: max(1, len(w) // 12)] * 0.035, 1.0 * scale, 6 * scale)), INK, 0.95)

    return shape(art, outline, lanes[0][1], pat, volume=max(8, float(np.mean(w)) * 0.55), light=light, ink=ink, seed=seed, rim=rim, wash=wash)


# ------------------------------------------------------------------ plants

def leaf(art, x, y, length, angle, c1, c2, width=0.42, seed=0, vein=IVORY, ink=2.6, bend=0.12, dots=True, light=0.35):
    """Two-tone leaf in gouache: lit half, shaded half, a pale rib. (x, y) is the stem end; angle in degrees, 0 = right."""
    r = np.random.default_rng(seed); t = np.linspace(0, 1, 20); prof = np.sin(np.pi * t ** .80) ** .9 * length * width / 2; mid = np.c_[t * length, np.sin(t * np.pi) * length * bend]; a = math.radians(angle); R = np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]]); n = normals(mid)
    up, dn, m = [(q @ R) + (x, y) for q in (mid - n * prof[:, None], mid + n * prof[:, None], mid)]
    if up[9, 1] > dn[9, 1]: up, dn = dn, up
    if ink: art.fill(np.r_[up, dn[::-1]] + (0, 1.2), UMBER, .55)
    art.fill(np.r_[up, m[::-1]], mix(c1, GOLD, .10)); art.fill(np.r_[m, dn[::-1]], mix(c2, UMBER, .34))
    for k in range(int(length / 5)):
        i = r.integers(2, 17); s = r.choice([0, 1]); e = (up if s else dn)[min(19, i + 3)]; q = r.uniform(.2, .75); o = m[i] * (1 - q) + e * q; d = (e - m[i]); d = d / (np.linalg.norm(d) + 1e-6) * length * .07
        art.brush(np.array([o - d, o + d]), [length * .035, length * .022], mix(c1 if s else mix(c2, UMBER, .34), GOLD if r.random() < .5 else UMBER, r.uniform(.05, .22)), .75)
    art.brush(m[1:-1], [length * .032, length * .010], mix(vein, c1, .35), .9); art.brush(up[3:15], [length * .008, length * .028, length * .008], mix(c1, GOLD, .6), .8)
    return m[-1]


def blossom(art, x, y, s, angle=90, glow=0.5, faded=False, seed=0, paint=None, ring=(120, 60, 24), aura=(255, 206, 110)):
    """A Mahua flower as in the key picture: an orange cap, and a skirt of cream petals that opens downward."""
    r = np.random.default_rng(seed + 5); a = math.radians(angle); u, v = np.array([math.cos(a), math.sin(a)]), np.array([-math.sin(a), math.cos(a)]); o = np.array([x, y], float); at = lambda p, q: o + u * p * s + v * q * s
    if glow: halo_glow(art, *at(.55, 0), s * .8, aura, .30 * glow)
    C, D, B, E = ((255, 240, 178), (246, 200, 104), (226, 142, 50), (255, 252, 226)) if not faded else ((150, 120, 84), (112, 82, 54), (88, 56, 34), (176, 148, 106))
    if paint: C, D, B, E = paint                            # another flower than the Mahua: light, middle, dark, edge
    for k in (0, 4, 1, 3, 2):
        g = (k - 2) * .38 + r.normal(0, .04); L = s * (.80 if k in (0, 4) else .92 if k in (1, 3) else .98) * r.uniform(.95, 1.05); d = u * math.cos(g) + v * math.sin(g); n = np.array([-d[1], d[0]]); b = at(.20, (k - 2) * .07); w = s * .165
        P = spline([tuple(b - n * w * .35), tuple(b + d * L * .42 - n * w), tuple(b + d * L * .82 - n * w * .62), tuple(b + d * L) + (1,), tuple(b + d * L * .82 + n * w * .62), tuple(b + d * L * .42 + n * w), tuple(b + n * w * .35)]); back = k in (0, 4)
        art.fill(P, mix(C, D, .42 if back else .10)); art.fill(np.r_[P[len(P) // 2:], P[:1]], D, .50); art.brush(np.array([b, b + d * L * .8]), [s * .05, s * .012], B, .55); art.brush(spline([tuple(b + d * L * .4 - n * w * .7), tuple(b + d * L * .7 - n * w * .6), tuple(b + d * L * .92 - n * w * .15)], False), [s * .012, s * .05, s * .01], E, .9)
        art.line(P, B, max(1.0, s * .016), .55, closed=True)
    K = spline([tuple(at(-.04, 0)), tuple(at(.04, -.17)), tuple(at(.24, -.20)), tuple(at(.31, 0)), tuple(at(.24, .20)), tuple(at(.04, .17))]); art.fill(K, B); art.fill(spline([tuple(at(.02, -.12)), tuple(at(.20, -.17)), tuple(at(.22, -.04)), tuple(at(.06, -.02))]), mix(B, E, .45), .8); art.line(K, ring, max(1.0, s * .02), .7, closed=True)


def fog(w, h, top, bottom, c, a0, a1):
    """Vertical mist gradient."""
    art = Art(w, h)
    p = skia.Paint(Shader=skia.GradientShader.MakeLinear([(0, top), (0, bottom)], [col(c, a0), col(c, a1)]))
    art.c.drawPaint(p)
    return art


def halo_glow(art, x, y, r, c, a):
    p = skia.Paint(Shader=skia.GradientShader.MakeRadial((x, y), r, [col(c, a), col(c, a * .35), col(c, 0)], [0, .4, 1]))
    art.c.drawCircle(x, y, r, p)


def keyline(art, w, c=IVORY, a=1.0, inner=0.0):
    """Returns art with a cut-paper outline of width w around its silhouette (the reference's pale edge)."""
    al = art.px[..., 3] / 255.0
    d = ndi.distance_transform_edt(al < 0.5)
    m = np.clip(w + .5 - d, 0, 1) * a
    out = Art(art.w, art.h)
    out.px[..., :3] = (np.array(c)[None, None] * m[..., None]).astype(np.uint8)
    out.px[..., 3] = (m * 255).astype(np.uint8)
    out.over(art)
    return out


def loft(top, bottom, bands, seed=0, n=60):
    """Bands of cloth or weave between two curves. Each band: (t0, t1, fill or None, motif, colour, size)."""
    def fn(lay, f):
        rng = np.random.default_rng(seed)
        A = resample(spline(top, False), 3); B = resample(spline(bottom, False), 3)
        q = np.linspace(0, 1, n)
        A, B = (np.c_[np.interp(q, np.linspace(0, 1, len(c)), c[:, 0]), np.interp(q, np.linspace(0, 1, len(c)), c[:, 1])] for c in (A, B))
        at = lambda t: A * (1 - t) + B * t
        for t0, t1, fill, motif, mc, size in bands:
            if fill is not None:
                lay.fill(np.r_[at(t0), at(t1)[::-1]], fill)
            m = at((t0 + t1) / 2)
            th = float(np.linalg.norm(at(t1)[n // 2] - at(t0)[n // 2]))
            if motif == "dots": dots_on(lay, m, size * 2.7, size, mc, rng)
            elif motif == "line": lay.line(m, mc, size)
            elif motif == "dash": dashes_on(lay, m, size * 2.4, th * .7, size, mc, rng)
            elif motif == "slant": dashes_on(lay, m, size * 2.4, th * .8, size, mc, rng, 55)
            elif motif == "tri":
                P = resample(m, size * 1.5); N = normals(P) if len(P) > 2 else None
                for (x, y), (nx, ny) in zip(P, N if N is not None else []):
                    s = size * .62; h = th * .40; tx, ty = ny, -nx
                    lay.fill(np.array([[x - tx * s + nx * h, y - ty * s + ny * h], [x + tx * s + nx * h, y + ty * s + ny * h], [x - nx * h, y - ny * h]]), mc)
    return fn


def scatter(step, draw, min_d, seed=0):
    """Staggered motifs across a cloth, kept clear of the edge."""
    def fn(lay, f):
        rng = np.random.default_rng(seed)
        for r, y in enumerate(np.arange(f.y, f.y + f.h, step * .86)):
            for x in np.arange(f.x + (step / 2 if r % 2 else 0), f.x + f.w, step):
                i, j = int(y - f.y), int(x - f.x)
                if f.d[i, j] > min_d:
                    draw(lay, x, y, rng)
    return fn


def many(*fns):
    return lambda lay, f: [fn(lay, f) for fn in fns]
