"""The app icon: the deer of light over the forest's green. Decoration, no stated meaning. Needs bloom.py to have run."""
import os
import numpy as np
from PIL import Image, ImageDraw
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
N = 1024; yy, xx = np.mgrid[0:N, 0:N]; d = np.hypot(xx - 512, yy - 540) / 620
im = Image.fromarray(np.clip(np.array([176, 92, 34]) * np.exp(-(d * 1.7) ** 2)[..., None] + np.array([14, 36, 32]), 0, 255).astype(np.uint8)).convert("RGBA")
f = Image.open(ROOT + "/game/assets/environment/bloom/deer.webp").convert("RGBA"); f = f.crop(f.getbbox()); f = f.resize((790, int(f.height * 790 / f.width)), Image.LANCZOS)
im.alpha_composite(f, (512 - f.width // 2, 512 - f.height // 2)); im.alpha_composite(f, (512 - f.width // 2, 512 - f.height // 2))
m = Image.new("L", (N * 2, N * 2), 0); ImageDraw.Draw(m).rounded_rectangle((60, 60, 2 * N - 60, 2 * N - 60), 420, fill=255); im.putalpha(m.resize((N, N), Image.LANCZOS)); im.save(ROOT + "/game/assets/icon.png")
