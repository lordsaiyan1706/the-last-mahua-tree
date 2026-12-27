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


def shape(art, pts, base, pattern=None, volume=40, light=0.55, wash=0.07, ink=4.0, ink_color=INK, seed=0,
          rim=0.0, tone=None, melt=()):
    """melt: ((x0, y0), (x1, y1)) ramps along which the form dissolves into whatever lies under it (muscle joints).
    Paint one form: base wash, pattern (clipped, follows the field), light, grain, ink line."""
    pts = np.asarray(pts, float)
    if art.mode == "ink":
        if ink:
            art.fill(pts, ink_color); art.line(pts, ink_color, ink * 1.5, closed=True)
        return None
    f = Field(pts)
    if f.w < 3 or f.h < 3:
        return f
    lay = Art(f.w, f.h)
    lay.c.translate(-f.x, -f.y)
    lay.c.clipPath(to_path(pts), skia.ClipOp.kIntersect, True)
    lay.c.drawPaint(paint(base))
    if tone:
        tone(lay, f)
    if pattern:
        pattern(lay, f)
    rgb = lay.px[..., :3].astype(np.float32)
    al = lay.px[..., 3:4].astype(np.float32) / 255
    ox, oy = f.x + seed * 131, f.y + seed * 57
    L = f.light(volume)[..., None]
    k = 1 + light * (L - 0.62) * 1.25
    k += wash * tex(_soft, f.h, f.w, ox, oy)[..., None] + wash * 0.45 * tex(_dry, f.h, f.w, ox, oy)[..., None]
    k += 0.018 * tex(_grain, f.h, f.w, ox, oy)[..., None]
    k = np.clip(k, 0.18, 1.75)
    # shadows drift to teal, lights to gold: keeps darks alive instead of grey
    warm = np.clip(k - 1, 0, 1) * np.array([70, 46, 4.])
    cool = np.clip(1 - k, 0, 1) * np.array([4, 20, 24.])
    rgb = rgb * k + (warm + cool) * al
    if rim:
        edge = np.clip(1 - f.d / max(3, volume * 0.16), 0, 1)[..., None] * np.clip(L - 0.72, 0, 1) * 3.2
        rgb += np.array(GLOW) * edge * rim * al
    lay.px[..., :3] = np.clip(rgb, 0, 255 * al)
    if melt and art.mode == "fill":
        yy, xx = np.mgrid[f.y:f.y + f.h, f.x:f.x + f.w]
        for (x0, y0), (x1, y1) in melt:
            dx, dy = x1 - x0, y1 - y0
            u = np.clip(((xx - x0) * dx + (yy - y0) * dy) / (dx * dx + dy * dy), 0, 1)
            lay.px[:] = (lay.px * (1 - u * u * (3 - 2 * u))[..., None]).astype(np.uint8)
    art.c.drawImage(lay.surface.makeImageSnapshot(), f.x, f.y, skia.SamplingOptions(skia.FilterMode.kLinear))
    if ink and art.mode is None:
        art.line(pts, ink_color, ink, closed=True)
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
    """Two-tone leaf with pale veins, as in the reference. (x, y) is the stem end; angle in degrees, 0 = right."""
    rng = np.random.default_rng(seed)
    t = np.linspace(0, 1, 26)
    prof = np.sin(np.pi * t**0.82) ** 0.9 * length * width / 2 * (1 - 0.12 * t)
    mid = np.c_[t * length, np.sin(t * np.pi) * length * bend]
    a = math.radians(angle)
    R = np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]])
    n = normals(mid)
    tr = lambda p: p @ R + (x, y)
    up, dn, m = tr(mid - n * prof[:, None]), tr(mid + n * prof[:, None]), tr(mid)
    pts = np.r_[up, dn[::-1]]

    def pat(lay, f):
        lay.fill(np.r_[m, dn[::-1]], c2)
        lay.brush(m, [length * .035, length * .012], vein, .95)
        k = max(3, int(length / 16)) if length < 90 else 6
        for i in range(1, k + 1):
            j = int(2 + (i / (k + 1.2)) * 20)
            for side in (up, dn):
                e = side[min(25, j + 4)] * .9 + m[min(25, j + 4)] * .1
                lay.brush(np.array([m[j], (m[j] + e) / 2 + (m[min(25, j + 3)] - m[j]) * .12, e]), [length * .018, length * .006], vein, .85)
                if dots and length > 60:
                    p = m[min(25, j + 3)] * .52 + side[min(25, j + 3)] * .48
                    lay.dot(*p, length * .013 * _jit(rng, .5), vein, .8)
    shape(art, pts, c1, pat, volume=length * width * .3, light=light, ink=ink, seed=seed, rim=.12)
    return m[-1]


def blossom(art, x, y, s, angle=90, glow=0.5, faded=False, seed=0):
    """A Mahua flower: a fleshy cream corolla hanging mouth-down from a rust calyx. s = length."""
    if glow:
        art.dot(x, y + s * .5, s * .95, GLOW, .20 * glow, blur=s * .42)
    a = math.radians(angle - 90)
    R = np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]])
    T = lambda p: np.asarray(p, float) * s @ R + (x, y)
    body = mix(CREAM, OCHRE, .55) if faded else CREAM
    petals = [(-.27, -.26), (.27, .26), (-.09, -.12), (.10, .13)]
    for i, (ex, tx) in enumerate(petals):
        P = T(spline([(tx * .5 - .12, .3), (ex - .13, .62), (ex * 1.15, .90, 1), (ex + .15, .64), (tx * .5 + .14, .3)], n=8))
        shape(art, P, mix(body, MUSTARD, .30 if i < 2 else .05), lambda l, f, ex=ex, tx=tx: l.brush(T([(tx * .5, .25), (ex * .9, .6), (ex, .84)]), [s * .05, s * .02], OCHRE, .8),
              volume=s * .16, light=.28, ink=max(1.4, s * .035), seed=seed + i)
    P = T(spline([(-.1, .06), (-.29, .26), (-.31, .54), (-.16, .70), (0, .66), (.16, .70), (.31, .54), (.29, .26), (.1, .06)], n=8))
    shape(art, P, body, lambda l, f: [l.brush(T([(k * .4, .14), (k, .52)]), [s * .012, s * .035], OCHRE, .75) for k in (-.15, 0, .15)],
          volume=s * .22, light=.25, ink=max(1.4, s * .035), seed=seed)
    P = T(spline([(-.05, -.06), (-.17, .08), (-.13, .22, 1), (0, .15), (.13, .22, 1), (.17, .08), (.05, -.06)], n=6))
    shape(art, P, RED, volume=s * .1, light=.5, ink=max(1.2, s * .03), seed=seed)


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
