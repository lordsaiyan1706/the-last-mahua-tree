"""
The open land round "The Ridge of Winds": painted skies, far ranges, a forest far below, slopes of grass. Every piece has a body right down: nothing floats.
    python3 art/studio/highland.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
from ridge_of_winds import *
W2 = 2400


def sky(k):
    """Late gold (0) and evening (1), in broad strokes. No sun: the light puts it in."""
    w, h = 2200, 1240; a = Art(w, h); r = RG(k + 31); H = [[(24, 74, 104), (46, 112, 132), (112, 156, 146), (222, 190, 128), (250, 206, 124), (246, 176, 96)], [(40, 30, 78), (84, 48, 104), (152, 70, 108), (222, 104, 84), (250, 152, 78), (252, 188, 96)]][k]
    at = lambda v: ramp(np.array(np.clip(v, 0, 1)), *H); a.fill([(0, 0), (w, 0), (w, h), (0, h)], at(.5))
    for i in range(5200):
        y = r.uniform(-20, h + 20); x = r.uniform(-80, w + 80); L = r.uniform(60, 190); c = np.clip(np.array(at(y / h + r.normal(0, .035))) * r.uniform(.95, 1.05), 0, 255); s = r.normal(0, 7); a.brush(np.array([(x - L, y + s), (x, y - 5), (x + L, y - s)]), [6, r.uniform(16, 34), 6], c, .75)
    LIT, MID_, LOW = [((255, 238, 196), (244, 186, 132), (134, 128, 138)), ((255, 206, 142), (226, 110, 96), (92, 54, 104))][k]
    for b in range(15):                                                                    # banks of cloud, wide and flat, bigger the higher they are
        v = r.uniform(.05, .74); y = h * v; x = r.uniform(0, w); R_x = r.uniform(170, 520) * (1.15 - v * .7); R_y = R_x * r.uniform(.10, .17); T = []
        for j in range(int(150 + R_x * .7)): u = r.uniform(-1, 1); T.append((x + u * R_x, y - abs(r.normal(0, .55)) * R_y * math.sqrt(1 - u * u) + r.uniform(0, .25) * R_y))
        for (px, py) in sorted(T, key=lambda q: -q[1]): d = np.clip((y - py) / R_y, 0, 1); c = mix(mix(LOW, MID_, np.clip(d * 2.4, 0, 1)), LIT, np.clip(d * 1.7 - .55, 0, 1)); L = r.uniform(26, 74) * (R_x / 300) ** .5 * (.4 + .6 * (1 - d)); q = r.uniform(9, 22) * (R_x / 340) ** .5; a.brush(np.array([(px - L, py + 2), (px - L * .4, py - 1), (px + L * .4, py - 1), (px + L, py + 2)]), [q * .3, q, q, q * .3], c, .5)
    return a, {}


def body(a, X, Y, top, low, seed, n, size=(30, 90), wid=(8, 20), lean=0.0, sunk=380.0):
    """Fills everything under a line with strokes that follow it, light above, dark below."""
    h, w = a.px.shape[:2] if hasattr(a, "px") else (0, 0); r = RG(seed); y_at = lambda x: np.interp(x, X, Y); a.fill(np.r_[np.c_[X, Y], [(X[-1], a.h), (X[0], a.h)]], low)
    D = np.sort(np.abs(r.normal(0, 1, n)) * sunk * .62)[::-1]
    for d in D: x = r.uniform(X[0], X[-1]); y = y_at(x) + d; g = (y_at(x + 20) - y_at(x - 20)) / 40 * math.exp(-d / 260) + lean; L = r.uniform(*size); c = np.clip(np.array(ramp(np.array(np.clip(1 - d / sunk + r.normal(0, .10), 0, .999)), *top)) * r.uniform(.92, 1.08), 0, 255); a.brush(np.array([(x - L, y - g * L), (x, y + r.normal(0, 3)), (x + L, y + g * L)]), [2, r.uniform(*wid), 2], c, .85)


def edge(w, amp, k, y0, soft=1.0): X = np.linspace(0, w, 160); p = 6.28318 * X / w; r = RG(k); return X, y0 + sum(amp / (j ** 1.15) * np.sin(p * j + r.uniform(0, 6.28)) for j in range(1, 8))          # ends where it began, so that lengths of it join


def range_(k):
    """Mountains, very far."""
    a = Art(W2, 900); X, Y = edge(W2, 58, k + 3, 250); Y = Y + 34 * np.tanh(3 * np.sin(X / W2 * 6.28318 * 2 + k)); body(a, X, Y, [(52, 74, 104), (72, 98, 124), (112, 132, 140), (190, 172, 146)], (50, 70, 100), k, 2600, (30, 80), (9, 22), sunk=420); return a, {}


def forest_(k):
    """The forest she came out of, seen from above: crowns behind crowns, lit from the sun's side."""
    a = Art(W2, 1000); r = RG(k + 12); X, Y = edge(W2, 74, k + 21, 190); a.fill(np.r_[np.c_[X, Y + 40], [(W2, 1000), (0, 1000)]], (18, 48, 50)); PAL = [(16, 44, 46), (28, 74, 62), (58, 112, 70), (128, 150, 74), (226, 196, 98)]
    for row in range(8):
        for x in np.arange(-40, W2 + 60, 92 + row * 10):
            q = x + r.normal(0, 24); y = np.interp(q % W2, X, Y) + 26 + row * (52 + row * 9) + r.normal(0, 14); R = r.uniform(58, 92) * (1 + row * .11); dim = 1 - row * .105
            for off in ((0, -W2, W2) if q < 160 or q > W2 - 160 else (0,)):
                g = RG(int(row * 997 + x * 3 + k + 900)); a.fill([(q + off + R * math.cos(t), y + R * .66 * math.sin(t)) for t in np.linspace(0, 6.28, 22)], PAL[0], .85)
                for i in range(58): t, d = g.uniform(0, 6.28), g.random() ** .6; u, v = d * math.cos(t), d * math.sin(t); l = np.clip(.40 + .34 * (-v) + .22 * u + g.normal(0, .08), 0, .999) * dim; L = R * .20; L *= .55; a.brush(np.array([(q + off + u * R - L, y + v * R * .7 + 2), (q + off + u * R, y + v * R * .7 - 2), (q + off + u * R + L, y + v * R * .7 + 1)]), [R * .05, R * .19, R * .05], ramp(np.array(l), *PAL), .88)
    return a, {}


def knoll(k):
    """One hill with an end on either side: it stands where there is land, and between two of them one sees down."""
    a = Art(W2, 1500); X = np.linspace(20, W2 - 20, 200); t = np.abs(X / W2 - .5) * 2; Y = 330 + 26 * np.sin(X / 210 + k) + 12 * np.sin(X / 83) + 980 * np.clip((t - .36) / .64, 0, 1) ** 2.1; r = RG(k + 70); a.fill(np.r_[np.c_[X, Y], [(X[-1], 1500), (X[0], 1500)]], (50, 30, 34)); y_at = lambda x: float(np.interp(x, X, Y)); PAL = [(56, 34, 36), (92, 54, 42), (146, 90, 48), (206, 148, 68), (246, 206, 116)]
    D = np.sort(np.abs(r.normal(0, 1, 5600)) * 430)[::-1]
    for d in D:
        x = r.uniform(30, W2 - 30); y = y_at(x) + d + 8; g = (y_at(x + 20) - y_at(x - 20)) / 40 * math.exp(-d / 300); L = r.uniform(24, 66) / (1 + abs(g)); a.brush(np.array([(x - L, y - g * L), (x, y), (x + L, y + g * L)]), [2, r.uniform(6, 15), 2], np.clip(np.array(ramp(np.array(np.clip(.95 - d / 700 + r.normal(0, .10), 0, .999)), *PAL)) * r.uniform(.92, 1.08), 0, 255), .85)
    for i in range(3600): d = 230 * i / 3600; x = r.uniform(40, W2 - 60); g = abs(y_at(x + 20) - y_at(x - 20)) / 40; b = y_at(x) + d * r.uniform(.3, 1) + 14; H = r.uniform(60, 175) * (.7 + d / 400) / (1 + g * .8); s = r.uniform(24, 78); c = ramp(np.array(np.clip(r.uniform(.25, .98) - d / 600, 0, .999)), *(STRAW if r.random() < .82 else LEAF_RUST)); a.brush(spline([(x, b), (x + s * .3, b - H * .6), (x + s, b - H)], False), [r.uniform(3, 5.5), 2.8, .6], c, .95)
    return a, {}


def lens(k):
    """Grass so near the eye that it is only a dark, soft shape."""
    a = Art(1500, 460); r = RG(k + 90)
    for i in range(420): x = r.uniform(-20, 1500); e = min(1, min(x + 60, 1500 - x) / 340); H = r.uniform(120, 400) * max(.12, e) ** .8; s = r.uniform(30, 120); a.brush(spline([(x, 470), (x + s * .3, 460 - H * .6), (x + s, 460 - H)], False), [r.uniform(7, 14), 7, 1.5], (255, 255, 255), 1.0, blur=3.2)
    return a, dict(foot=440)


def slope(k):
    """A long back of the ridge in dry grass; under the lit edge it goes down into warm shadow. Two rows of marks lie along it."""
    a = Art(W2, 1300); X, Y = edge(W2, 62, k + 40, 330); r = RG(k + 50); body(a, X, Y, [(66, 40, 40), (106, 62, 46), (160, 100, 52), (214, 156, 72), (246, 206, 116)], (62, 38, 40), k + 6, 5600, (26, 74), (6, 15), sunk=760)
    y_at = lambda x: float(np.interp(x % W2, X, Y))
    for i in range(120): x = r.uniform(0, W2); y = y_at(x) + r.uniform(60, 620); L = r.uniform(50, 180); a.brush(np.array([(x - L, y + 10), (x, y - 4), (x + L, y + 16)]), [3, r.uniform(12, 30), 3], (74, 44, 42), .35)
    for i in range(3400):                                                                  # its grass, back to front
        d = 230 * (1 - i / 3400) ** 1.0; d = 230 - d; x = r.uniform(-20, W2 + 20); b = y_at(x) + d * r.uniform(.3, 1) + 14; H = r.uniform(60, 165) * (.7 + d / 400); s = r.uniform(24, 74); c = ramp(np.array(np.clip(r.uniform(.25, .98) - d / 700, 0, .999)), *(STRAW if r.random() < .82 else LEAF_RUST)); a.brush(spline([(x, b), (x + s * .3, b - H * .6), (x + s, b - H)], False), [r.uniform(3, 5.5), 2.8, .6], c, .95)
    return a, {}


JOBS = {"sky_0": (sky, 0), "sky_1": (sky, 1), "range_0": (range_, 0), "range_1": (range_, 1), "forest_0": (forest_, 0), "forest_1": (forest_, 1), "knoll_0": (knoll, 0), "knoll_1": (knoll, 1), "lens_0": (lens, 0), "lens_1": (lens, 1), "slope_0": (slope, 0), "slope_1": (slope, 1)}


def run_(name): t = __import__("time").time(); fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=86); print(name, round(__import__("time").time() - t), "s", flush=True); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; book = json.load(open(f"{OUT}/pieces.json"))
    with Pool(4) as p:
        for r in p.imap_unordered(run_, [j for j in JOBS if want in j]): book.update(r)
    json.dump(book, open(f"{OUT}/pieces.json", "w"))
