"""The golden petal, large, with its glow: what is seen while a place is loading (game/src/journey.gd).    python3 art/studio/petal.py"""
import os
from PIL import Image
from painterly import *
import kit
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game/assets/environment/golden/petal_gold.webp"); N, K = 640, 2; R = np.random.default_rng(4)

a = Art(N * K, N * K); a.c.scale(K, K); a.c.translate(N / 2, N / 2); a.c.rotate(-34)
edge = lambda s: spline([(-122, 8), (-74, -40 * s), (-6, -55 * s), (66, -40 * s), (128, -6, 1), (72, 34 * s), (0, 50 * s), (-72, 40 * s)])
P = edge(.78); a.fill(P, (226, 146, 40)); a.c.save(); a.c.clipPath(kit.to_path(P), True)
for i in range(520):                                                                       # laid strokes along the petal: deep gold at the foot and the lower side, pale where the light falls
    x, v = R.uniform(-128, 128), R.uniform(-1, 1); w = 54 * (1 - (x / 134) ** 2) ** .7 if abs(x) < 134 else 0; y = v * w; t = np.clip(.50 - .42 * v + .20 * x / 128 + R.normal(0, .08), 0, 1); c = mix((206, 112, 26), (250, 190, 70), min(1, t * 1.7)) if t < .6 else mix((250, 190, 70), (255, 240, 186), (t - .6) / .4)
    L = R.uniform(16, 44); q = -v * x / 134 * .34; a.brush(np.array([(x - L, y + L * q), (x, y - 1.5 * v), (x + L, y - L * q)]), [1.0, R.uniform(3, 7.5), .8], c, R.uniform(.45, .85))
for v in (-.62, -.32, 0, .32, .62):                                                         # its veins
    M = np.array([(x, v * 50 * (1 - (x / 132) ** 2) ** .8 + (2 if v == 0 else 0)) for x in np.linspace(-116, 104 - abs(v) * 26, 26)]); a.brush(M, [2.6 if v == 0 else 1.7, 1.5, .5], (184, 92, 24), .55); a.brush(M + (0, -1.8), [1.2, .8, .3], (255, 236, 170), .55)
a.brush(spline([(-104, -24), (-40, -46), (30, -46), (112, -8)], False), [2, 7, 2], (255, 250, 220), .75, blur=2.2); a.c.restore()
a.brush(np.r_[P, P[:1]], [1.6, 1.8, 1.6], (255, 226, 140), .8)
petal = a.px.astype(float); petal = petal.reshape(N, K, N, K, 4).mean((1, 3))
yy, xx = np.mgrid[0:N, 0:N].astype(float); d = np.hypot(xx - N / 2, yy - N / 2) / (N / 2); g = np.clip(1 - d, 0, 1) ** 3.4 * .62 + np.clip(1 - d * 1.9, 0, 1) ** 2 * .30; g = np.clip(g + (R.random((N, N)) - .5) / 90 * (g > .002), 0, 1)      # grain, so that the glow has no rings
glow = np.dstack([np.full_like(g, 255), 176 + 40 * g, 74 + 60 * g]) * g[..., None]; A = petal[..., 3:] / 255; rgb = petal[..., :3] + glow * (1 - A); al = A[..., 0] + g * (1 - A[..., 0])
Image.fromarray(np.dstack([np.clip(rgb / np.maximum(al, .004)[..., None], 0, 255), al * 255]).astype(np.uint8), "RGBA").save(OUT, quality=95, method=6); print("painted")
