"""
What comes to life around her: plants that spring up where she has been, and creatures made only of light and dots.
The dots follow each creature's own outline inward, row by row. Decoration made for this game: no stated meaning.
"""
import sys, json, os
import numpy as np, scipy.ndimage as ndi
from PIL import Image
import kit
from kit import *

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
ENV = ROOT + "/game/assets/environment/"
FW, FH = 180, 240


def stem(a, pts, w=9, c=(LEAF, "dots", CREAM), seed=0): tube(a, spline(pts, False), [w, w * .8, w * .45], [(1, c[0], c[1], c[2])], seed=seed, ink=3, light=.6)


def sprout(k):
    a = Art(FW, FH); cx, by = 90, 236; g = np.random.default_rng(k)
    if k == 0:                                            # fern with dotted ribs
        for s, t in ((-1, .9), (1, .8), (-1, .35), (1, .3), (1, .02)):
            tip = (cx + s * 74 * t, by - 90 - 95 * (1 - t)); stem(a, [(cx, by), (cx + s * 22 * t, by - 70), tip], 7, seed=k)
            for q in (.35, .52, .68, .84):
                x, y = cx + (tip[0] - cx) * q, by + (tip[1] - by) * q
                for d in (-1, 1): leaf(a, x, y, 32 * (1.15 - q), -90 + s * 40 * t + d * 58, LEAF, MOSS, seed=k, ink=2.2, dots=False)
    elif k == 1:                                          # three red flowers
        for x, y, r in ((44, 118, 24), (92, 62, 31), (140, 104, 25)):
            stem(a, [(cx, by), ((cx + x) / 2, by - 55), (x, y)], 8, seed=k)
            for t in np.linspace(0, 6.283, 9)[:-1]: shape(a, spline([(x + 6 * math.cos(t + d), y + 6 * math.sin(t + d)) if d else (x + r * math.cos(t), y + r * math.sin(t)) for d in (-.5, 0, .5)]), RED, volume=8, light=.5, ink=2.6)
            for t in np.linspace(0, 6.283, 11)[:-1]: a.dot(x + r * .62 * math.cos(t), y + r * .62 * math.sin(t), 2.4, CREAM)
            a.dot(x, y, r * .34, MUSTARD); a.dot(x, y, r * .16, RUST)
        for d in (-1, 1): leaf(a, cx, by - 30, 62, -90 + d * 58, LEAF, MOSS, seed=k)
    elif k == 2:                                          # tall seed head
        for x, y in ((62, 70), (96, 34), (126, 84)):
            stem(a, [(cx, by), (cx + (x - cx) * .4, by - 90), (x, y + 30)], 7, (OCHRE, "dots", CREAM), k)
            shape(a, spline([(x, y - 30), (x + 13, y), (x, y + 34), (x - 13, y)]), OCHRE, lambda l, f, x=x, y=y: [l.dot(x + q, y + p, 3, CREAM if (p // 11) % 2 else RUST) for p in range(-20, 28, 11) for q in (-6, 0, 6)], volume=10, light=.6, ink=3)
        for d in (-1, 1): leaf(a, cx, by - 14, 88, -90 + d * 38, MOSS, LEAF, seed=k)
    elif k == 3:                                          # broad leaves
        for d, L in ((-62, 92), (60, 96), (-28, 138), (30, 132), (2, 168)): leaf(a, cx, by, L, -90 + d, LEAF if abs(d) > 40 else MOSS, OCHRE, width=.36, seed=k + abs(d), ink=3)
    elif k == 4:                                          # curl
        for s, h, r in ((1, 88, 26), (-1, 134, 20), (1, 172, 16)):
            c = (cx + s * r * 1.2, by - h); P = [(cx, by), (cx - s * 6, by - h * .55)] + [(c[0] - s * r * (1 - t / 9) * math.cos(t), c[1] - r * (1 - t / 9) * math.sin(t)) for t in np.linspace(0, 6.6, 12)]
            tube(a, spline(P, False), [11, 9, 6, 3], [(1, TERRA, "dots", CREAM)], seed=k, ink=3, light=.6)
    elif k == 5:                                          # little mushrooms
        for x, h, r in ((52, 54, 26), (98, 98, 37), (142, 44, 22)):
            tube(a, spline([(x + (cx - x) * .2, by), (x, by - h)], False), [15, 11], [(1, CREAM, "dots", OCHRE)], seed=k, ink=3)
            shape(a, spline([(x - r, by - h + 5), (x - r * .72, by - h - r * .62), (x, by - h - r * .95), (x + r * .72, by - h - r * .62), (x + r, by - h + 5), (x, by - h + 10)]), RED, lambda l, f, x=x, h=h, r=r: [l.dot(x + r * .7 * math.cos(t) * q, by - h - r * .4 + r * .35 * math.sin(t) * q, r * .1, CREAM) for q in (.5, 1) for t in np.linspace(0, 6.283, 9)[:-1]], volume=14, light=.6, ink=3)
    elif k == 6:                                          # blue bells
        for s in (-1, 1):
            stem(a, [(cx, by), (cx + s * 14, by - 110), (cx + s * 62, by - 122 - 20 * s)], 7, seed=k)
            for q in (.35, .68, 1.0):
                x, y = cx + s * (12 + 50 * q), by - 112 - 12 * q - 14 * s * q + 8
                shape(a, spline([(x - 4, y), (x + 4, y), (x + 13, y + 26, 1), (x, y + 21), (x - 13, y + 26, 1)]), TEAL, lambda l, f, x=x, y=y: [l.dot(x + d, y + 17, 2.2, CREAM) for d in (-6, 0, 6)], volume=8, light=.6, ink=2.6)
        for d in (-1, 1): leaf(a, cx, by - 8, 76, -90 + d * 50, LEAF, TEAL, seed=k)
    else:                                                 # the singing bud
        halo_glow(a, cx, 104, 84, (255, 200, 110), .55); stem(a, [(cx, by), (cx - 8, by - 50), (cx, 150)], 13, seed=k)
        for d in (-1, 1): leaf(a, cx, by - 22, 74, -90 + d * 56, LEAF, MOSS, seed=k)
        for q, w, c in ((-1, 40, TERRA), (1, 40, TERRA), (0, 46, RED)):
            P = spline([(cx, 158), (cx + q * 26 - w * .55, 116), (cx + q * 17, 46, 1), (cx + q * 26 + w * .55, 116)])
            shape(a, P, c, lambda l, f, q=q: [l.dot(cx + q * 22 + e, y, 3.2, CREAM) for y in range(76, 150, 13) for e in ((-9, 0, 9) if y > 95 else (0,))], volume=16, light=.65, ink=3.6, rim=.4)
    return a


def light_creature(src, frames, k, width, rows, seed):
    """A silhouette taken from our own drawing, filled with rows of glowing dots that follow its outline inward."""
    im = Image.open(ENV + src).convert("RGBA"); cols, lines = frames; w, h = im.width // cols, im.height // lines
    im = im.crop(((k % cols) * w, (k // cols) * h, (k % cols + 1) * w, (k // cols + 1) * h)); im = im.crop(im.getbbox()); s = (width - 60) / im.width
    im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS); H = im.height + 60; m = np.zeros((H, width), bool); m[30:30 + im.height, 30:30 + im.width] = np.asarray(im)[..., 3] > 120
    return dots_in(m, rows, seed)


def dots_in(m, rows, seed):
    H, width = m.shape
    m = ndi.binary_opening(ndi.binary_closing(m, iterations=3), iterations=1); d = ndi.gaussian_filter(ndi.distance_transform_edt(m), 1.4)
    out = np.zeros((H, width, 4), np.float32); yy, xx = np.mgrid[0:H, 0:width]; taken = np.zeros((H, width), bool); g = np.random.default_rng(seed); cols_ = [(255, 236, 190), (255, 176, 84), (255, 112, 72), (126, 240, 214), (255, 214, 110)]
    def dot(x, y, r, c, a=1.0):
        R = int(r * 3.2) + 1; ys, xs = slice(max(0, y - R), y + R + 1), slice(max(0, x - R), x + R + 1); q = np.hypot(yy[ys, xs] - y, xx[ys, xs] - x); al = np.clip(np.clip(r + .5 - q, 0, 1) + .33 * np.exp(-(q / (r * 1.5)) ** 2), 0, 1) * a; o = out[ys, xs]; o[..., :3] = o[..., :3] * (1 - al[..., None]) + np.array(c) * al[..., None]; o[..., 3] = np.maximum(o[..., 3], al)
    out[..., :3] = (255, 200, 120); out[..., 3] = np.where(m, .13, 0)
    for j in range(60):
        lvl = 3 + j * rows; band_ = np.argwhere(m & (np.abs(d - lvl) < 1.1)); r = 4.3 if j % 2 == 0 else 3.0
        if len(band_) == 0: break
        g.shuffle(band_)
        # walk along each row so that the dots keep an even distance
        gap = r * 2 + (3.2 if j % 2 == 0 else 5.5); free = np.ones((H, width), bool)
        order = band_[np.argsort(np.arctan2(band_[:, 0] - H / 2, band_[:, 1] - width / 2), kind="stable")]
        for y, x in order:
            if not free[y, x]: continue
            free[max(0, int(y - gap)):int(y + gap) + 1, max(0, int(x - gap)):int(x + gap) + 1] &= np.hypot(yy[max(0, int(y - gap)):int(y + gap) + 1, max(0, int(x - gap)):int(x + gap) + 1] - y, xx[max(0, int(y - gap)):int(y + gap) + 1, max(0, int(x - gap)):int(x + gap) + 1] - x) >= gap
            dot(x, y, r, cols_[(j + seed) % 5])
    a = out.copy(); a[..., 3] *= 255; return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    O = ENV + "bloom/"; os.makedirs(O, exist_ok=True)
    sh = Art(FW * 8, FH)
    for k in range(8): sh.over(sprout(k), k * FW, 0)
    sh.save(O + "sprouts.webp")
    for n, src, fr, k, w, rows in (("deer", "chapter1/deer.webp", (3, 3), 5, 900, 13), ("bird", "chapter1/birds.webp", (4, 1), 1, 760, 13), ("butterfly", "foes/butterfly.webp", (3, 1), 0, 720, 13), ("fish", "chapter2/elder.webp", (3, 1), 1, 980, 13)): light_creature(src, fr, k, w, rows, len(n)).save(O + n + ".webp", quality=90)
