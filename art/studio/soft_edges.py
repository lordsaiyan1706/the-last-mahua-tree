"""Leaves that were painted up to the edge of their picture ended there in a straight cut. This lets them end in strokes (0.84).
    python3 art/studio/soft_edges.py        run after the painters (wild.py, chapter3.py); doing it twice changes nothing"""
import glob, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/environment")
KINDS = ("bush_", "canopy_", "crown_", "fern_", "sapling", "canes")
for f in sorted(glob.glob(GAME + "/*/*.webp")):
    n = os.path.basename(f)
    if not n.startswith(KINDS) or "/view/" in f: continue
    i = Image.open(f).convert("RGBA"); a = np.array(i); h, w = a.shape[:2]; al = a[:, :, 3].astype(float)
    sides = [s for s, c in (("l", al[:, 0]), ("r", al[:, -1])) if (c > 60).sum() > h * .012]
    if not sides: continue
    g = np.random.default_rng(7); rough = gaussian_filter(g.normal(size=(h, w)), (max(2, h / 140), max(3, w / 60))); rough /= np.abs(rough).max()
    deep = w * .085; x = np.arange(w)[None, :].repeat(h, 0); m = np.ones((h, w))
    for s in sides: d = x if s == "l" else w - 1 - x; m *= np.clip((d / deep + .75 * rough * (d < deep * 1.6) - .12) * 2.6, 0, 1) * np.clip(d / (w * .012), 0, 1)
    a[:, :, 3] = np.round(al * m).astype(np.uint8); Image.fromarray(a).save(f, quality=90); print(f[len(GAME) + 1:], sides)
