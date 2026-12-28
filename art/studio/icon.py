"""
The app icon, cut from the two pictures the project lead supplied (art/concepts/icon):   python3 art/studio/icon.py
  icon.png               desktop: the square picture, its black corners made transparent
  icon_android.png       Android 8 and newer: the wide picture. The phone cuts its own shape; only the middle two thirds are sure to show
  icon_android_mono.png  Android 13 "themed icons": her outline in one colour
"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); IN, OUT = ROOT + "/art/concepts/icon/", ROOT + "/game/assets/"

# the rounded edge is measured from the picture itself: the hull of everything that is not black, a few pixels in
im = Image.open(IN + "icon_square.png").convert("RGB"); n = im.width; lit = np.asarray(im).astype(int).sum(2) > 60; P = []
for y in range(0, n, 3):
    r = np.nonzero(lit[y])[0]
    if len(r): P += [(r[0], y), (r[-1], y)]
P = np.array(P, float); P = np.r_[P, [n - 1, 0] + P * [-1, 1], [0, n - 1] + P * [1, -1], [n - 1, n - 1] - P]      # the same on all four corners
hull = P[ConvexHull(P).vertices]; c = (n - 1) / 2; hull = (hull - c) * (1 - 7 / c) + c
m = Image.new("L", (n * 4, n * 4), 0); ImageDraw.Draw(m).polygon([tuple((p + .5) * 4) for p in hull], fill=255); im.putalpha(m.resize((n, n), Image.LANCZOS))
im.resize((1024, 1024), Image.LANCZOS).save(OUT + "icon.png", optimize=True)

w = np.asarray(Image.open(IN + "icon_wide.png").convert("RGB")); x0, y0, side = 235, -100, 1140                              # the middle 760 px hold her and the flowers; above and below the picture is mirrored
w = np.pad(w, ((-y0, side + y0 - w.shape[0]), (0, 0), (0, 0)), mode="reflect")[:, x0:x0 + side]; Image.fromarray(w).resize((432, 432), Image.LANCZOS).save(OUT + "icon_android.png", optimize=True)

import wanderer
a = Image.fromarray(wanderer.draw("curious").px[..., 3]).crop((330, 130, 1030, 830)).resize((270, 270), Image.LANCZOS); mono = Image.new("RGBA", (432, 432), (255, 255, 255, 0)); mask = Image.new("L", (432, 432), 0); mask.paste(a, (86, 80)); mono.putalpha(mask); mono.save(OUT + "icon_android_mono.png")
