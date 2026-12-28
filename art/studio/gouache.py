"""
Gouache: opaque paint laid in flat, angular dabs. Used for everything drawn in the style of the app icon.
  light falls from the upper right in a few clear steps, not a smooth ramp; shadows go warm and dark (never black, never blue);
  the lit edge catches gold; dabs follow the form and each is a little off in colour; contours are broken brown brush lines.
"""
from kit import *
from kit import _soft, _dry, _grain
UMBER = (52, 24, 16); GOLD = (255, 204, 112)


def gouache(a, pts, c, vol, pat=None, dabs=1.0, size=1.0, rim=.8, contour=3.2, light=1.0, seed=0, along=None, soft=False, glow=.20):
    """along: None, dabs run round the form; an angle in degrees, they all run that way. soft: skin, with fewer and fainter dabs."""
    pts = np.asarray(pts, float)[:, :2]
    if a.mode == "ink": a.fill(pts, UMBER); a.line(pts, UMBER, contour * .7, closed=True); return
    f = Field(pts); r = np.random.default_rng(seed + 11); path = to_path(pts)
    lay = Art(f.w, f.h); lay.c.translate(-f.x, -f.y); lay.c.clipPath(path, skia.ClipOp.kIntersect, True); lay.c.drawPaint(paint(c))
    if pat: pat(lay, f)
    al = lay.px[..., 3:4].astype(np.float32) / 255; rgb = lay.px[..., :3].astype(np.float32); ox, oy = seed * 131, seed * 57
    L = f.light(vol); t = np.clip((L - .10) / .86, 0, 1) + (.05 if soft else .085) * tex(_soft, f.h, f.w, ox, oy); n = 7 if soft else 5; q = t * n; q = (np.floor(q) + np.clip((q - np.floor(q) - .5) * (1.6 if soft else 3.2) + .5, 0, 1)) / n; q = np.clip(.5 + (q - .5) * light, 0, 1)[..., None]
    dark, lit = rgb * np.array([.44, .33, .34]), rgb * 1.02 + np.array(GOLD) * al * glow
    out = np.where(q < .55, dark + (rgb - dark) * (q / .55), rgb + (lit - rgb) * ((q - .55) / .45)); out *= 1 + (.012 if soft else .035) * tex(_dry, f.h, f.w, ox, oy)[..., None] + .02 * tex(_grain, f.h, f.w, ox, oy)[..., None]
    lay.px[..., :3] = np.clip(out, 0, 255 * al)
    # the dabs: each takes the colour that lies under it, a little off
    src = lay.px.copy(); gy, gx = np.gradient(ndi.gaussian_filter(f.d, 3)); area = float((f.d > 0).sum()); k = int(area / (150 * size ** 2) * dabs * (.55 if soft else 1))
    ys, xs = np.nonzero(f.d > 1)
    for i in r.integers(0, max(1, len(xs)), k) if len(xs) else ():
        y, x = ys[i], xs[i]; p = src[y, x, :3].astype(float); g = math.degrees(math.atan2(gx[y, x], -gy[y, x])) if along is None else along; g = math.radians(g + r.normal(0, 16)); ln, w = r.uniform(8, 19) * size, r.uniform(4, 8.5) * size
        off = r.normal(0, .035 if soft else .085); p = np.clip(p * (1 + off) + np.array([9, 4, 0]) * off * 8, 0, 255); d = np.array([math.cos(g), math.sin(g)]) * ln / 2; o = np.array([x + f.x, y + f.y])
        lay.fill(stroke_poly(np.array([o - d, o + d]), [w, w * r.uniform(.6, 1)]), tuple(int(v) for v in p), .42 if soft else .66)
    if rim:
        e = np.clip(1.6 - f.d / 7.5, 0, 1) * np.clip((L - .52) * 4, 0, 1) * np.clip(.86 + .25 * tex(_dry, f.h, f.w, oy, ox), 0, 1); e = (e * rim)[..., None]; al = lay.px[..., 3:4] / 255.0
        lay.px[..., :3] = np.clip(lay.px[..., :3] * (1 - e) + np.array(GOLD) * al * e, 0, 255 * al)
    a.c.drawImage(lay.surface.makeImageSnapshot(), f.x, f.y, skia.SamplingOptions(skia.FilterMode.kLinear))
    if contour:                                                                        # broken, heavier in the shade
        P = np.r_[pts, pts[:1]]; m = P.mean(0); s = resample(P, 9)
        for i in range(0, len(s) - 5, 5):
            seg = s[i:i + 6]; shade = np.clip(.42 + 1.5 * ((m - seg.mean(0)) @ np.array([.6, -.6])) / (np.ptp(P, 0).max() + 1), 0, 1)
            if shade < .08: continue
            a.brush(seg, [contour * .5, contour * shade * r.uniform(.8, 1.2), contour * .5], UMBER, .82 * shade)


def paint_dabs(a, line, w, c, seed=0, gap=0.0, alpha=.95):
    """A painted stripe: laid down in short strokes that do not quite meet."""
    s = resample(line, 13); r = np.random.default_rng(seed)
    for i in range(len(s) - 1):
        if r.random() < gap: continue
        a.brush(np.array([s[i], s[i + 1]]) + r.normal(0, w * .035, 2), [w * r.uniform(.84, 1.05), w * r.uniform(.84, 1.05)], mix(c, UMBER, abs(r.normal(0, .07))), alpha)


def lozenges(a, line, w, h, c, seed=0, tri=0):
    """Cut-paper diamonds or teeth in a row, none quite like the next."""
    s = resample(line, w); n = normals(s); r = np.random.default_rng(seed)
    for (x, y), (nx, ny) in zip(s, n):
        tx, ty = ny, -nx; q = lambda u, v: (x + tx * u * w * .5 * r.uniform(.8, 1.05) + nx * v * h * .5 * r.uniform(.8, 1.05), y + ty * u * w * .5 * r.uniform(.8, 1.05) + ny * v * h * .5 * r.uniform(.8, 1.05))
        a.fill(np.array([q(-1, 1), q(1, 1), q(0, -1)] if tri else [q(-1, 0), q(0, 1), q(1, 0), q(0, -1)]), mix(c, UMBER, abs(r.normal(0, .06))), .94)
