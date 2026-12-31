"""The pieces of the chapter page (0.54), painted for it after the lead's picture (art/reference/chapters_page.webp): a wide stroke of gold, the four-petalled
emblem, the knot on the thread, a small flower and the ring of what is chosen. Everything is light on nothing: the game darkens it to ink where it lies on gold.
Flowers and diamonds only, and they mean nothing in particular (docs/GOND_ART.md).    python3 art/studio/chapters_page.py"""
import os, sys, math
import numpy as np, skia
from PIL import Image
from scipy import ndimage as nd
import kit
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/ui/chapters"); os.makedirs(OUT, exist_ok=True)
GOLD, PALE, DEEP = (232, 162, 66), (250, 206, 122), (176, 104, 38)


def save(px, n): px = np.clip(px, 0, 255).astype(np.uint8); Image.fromarray(px, "RGBA").save(f"{OUT}/{n}.webp", quality=95, exact=True); print(n, px.shape[1], px.shape[0])
def plain(art): px = art.px.astype(float); a = px[..., 3:4]; return np.dstack([np.where(a > 0, px[..., :3] * 255 / np.maximum(a, 1), GOLD), a])


def stroke(w=1160, h=190, seed=4):
    """A flat brush full of gold, drawn once from left to right: bristles run its whole length, its beginning is round, its end runs dry."""
    r = np.random.default_rng(seed); y, x = np.mgrid[0:h, 0:w].astype(float); v = y / h; u = x / w
    line = lambda s, k: np.interp(np.arange(h), np.arange(0, h + s, s), r.normal(0, k, len(np.arange(0, h + s, s))))
    top = 20 + 5 * np.sin(u * 7 + 1) + 7 * u + nd.gaussian_filter1d(r.normal(0, 30, w), 46) + np.repeat(r.normal(0, 1.5, w // 20 + 1), 20)[:w] + nd.gaussian_filter1d(r.normal(0, 2.2, w), 2); low = h - 20 - 6 * np.sin(u * 5) - 9 * u + nd.gaussian_filter1d(r.normal(0, 30, w), 46) + np.repeat(r.normal(0, 1.5, w // 26 + 1), 26)[:w] + nd.gaussian_filter1d(r.normal(0, 2.2, w), 2)
    start = 34 + 44 * (abs(v[:, 0] - .5) * 2) ** 2.6 + line(3, 7) + line(11, 8); end = w - 70 - 90 * abs(v[:, 0] - .46) + line(3, 34) + line(9, 40)
    soft = lambda d, k: np.clip(d / k + .5, 0, 1)
    a = soft(y - top, 3) * soft(low - y, 3) * soft(x - start[:, None], 7) * soft(end[:, None] - x, 26)
    hair = nd.gaussian_filter(r.normal(0, 1, (h, w)), (.9, 70)); hair /= abs(hair).max(); fine = nd.gaussian_filter(r.normal(0, 1, (h, w)), (.6, 16)); fine /= abs(fine).max()
    dry = np.clip((u - .66) / .34, 0, 1) ** 1.6 + .55 * np.clip((.07 - u) / .07, 0, 1); a *= np.clip(1 - dry * np.clip(.55 + hair * 2.1 + fine * .9, 0, 1.3), 0, 1)
    cloud = nd.gaussian_filter(r.normal(0, 1, (h, w)), (26, 110)); cloud /= abs(cloud).max(); t = np.clip(.60 + .20 * cloud + .34 * hair + .16 * fine - .20 * (v - .4) - .16 * u, 0, 1)[..., None]
    c = np.where(t < .5, np.array((196, 116, 22)) * (1 - 2 * t) + np.array((236, 160, 40)) * 2 * t, np.array((236, 160, 40)) * (2 - 2 * t) + np.array((255, 196, 84)) * (2 * t - 1))
    save(np.dstack([c, a * 255]), "stroke")


def petal(L, W, n=26):
    """A pointed petal from the middle outwards, a little uneven as a hand draws it."""
    s = np.linspace(0, 1, n); w = W * np.sin(s ** .82 * math.pi) ** .9; return np.r_[np.c_[s * L, -w], np.c_[s[::-1] * L, w[::-1]]]


def turned(P, a, o): c, s = math.cos(a), math.sin(a); return P @ np.array([[c, s], [-s, c]]) + o


def emblem(size=176, filled=False):
    a = kit.Art(size, size); o = np.array([size / 2] * 2); k = size / 176; r = np.random.default_rng(2)
    for q in range(4):
        g = q * math.pi / 2 - math.pi / 2; at = o + 9 * k * np.array([math.cos(g), math.sin(g)]); P = turned(petal(66 * k, 25 * k), g + r.normal(0, .02), at)
        if filled: a.fill(P, GOLD); a.brush(np.array([at + 10 * k * (at - o) / 9 / k, at + 44 * k * (at - o) / 9 / k]), [7 * k, 2 * k], (38, 22, 10), .92); a.line(P, PALE, 2.4 * k, .7, closed=True)
        else: a.line(P, GOLD, 7.5 * k, 1, closed=True); a.line(turned(petal(34 * k, 9 * k), g, o + 20 * k * (at - o) / 9 / k), PALE, 3.4 * k, .9, closed=True)
        d = g + math.pi / 4; p = o + 25 * k * np.array([math.cos(d), math.sin(d)]); a.fill(turned(np.array([(-7, 0), (0, -7), (7, 0), (0, 7)]) * k, 0, p), PALE if filled else GOLD)
    a.fill(turned(np.array([(-10, 0), (0, -10), (10, 0), (0, 10)]) * k, 0, o), (38, 22, 10) if filled else PALE); save(plain(a), "knot" if filled else "emblem")


def floret(size=96):
    a = kit.Art(size, size); o = np.array([size / 2] * 2); r = np.random.default_rng(5)
    for q in range(5):
        g = q * math.tau / 5 - math.pi / 2; p = o + 23 * np.array([math.cos(g), math.sin(g)]); t = np.linspace(0, math.tau, 26)[:-1]; P = turned(np.c_[17 * np.cos(t), 13.5 * np.sin(t) * (1 + .12 * np.cos(t))], g + r.normal(0, .04), p); a.fill(P, GOLD); a.brush(np.array([o + (p - o) * .7, o + (p - o) * 1.35]), [2.5, 1], DEEP, .7)
    a.c.drawCircle(*map(float, o), 8.5, skia.Paint(Color=0xFF26160A, AntiAlias=True)); a.c.drawCircle(*map(float, o), 3.4, skia.Paint(Color=0xFFFACE7A, AntiAlias=True)); save(plain(a), "floret")


def ring(size=96):
    a = kit.Art(size, size); c = size / 2; t = np.linspace(0, math.tau, 60)[:-1]; a.line(np.c_[c + (31 + .8 * np.sin(3 * t)) * np.cos(t), c + (31 + .8 * np.cos(2 * t)) * np.sin(t)], GOLD, 5, 1, closed=True)
    a.c.drawCircle(c, c, 15, skia.Paint(Color=0xFFFFF0D0, AntiAlias=True)); save(plain(a), "ring")


if __name__ == "__main__": stroke(); emblem(); emblem(filled=True); floret(); ring()
