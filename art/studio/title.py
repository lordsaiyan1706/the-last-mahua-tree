"""
The title screen, out of the lead's picture (art/reference/title_screen.png) and two edits of it: the girl at the roots with a flower in her hands
(title_pose.png), and the same without words (title_plate.png). Everything but her and the words stays the lead's own pixels.
    python3 art/studio/title.py
"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); REF = f"{ROOT}/art/reference"; OUT = f"{ROOT}/game/assets/ui/title"; os.makedirs(OUT, exist_ok=True)
load = lambda n, size=None: np.asarray((lambda i: i.resize(size, Image.LANCZOS) if size and i.size != size else i)(Image.open(f"{REF}/{n}.png").convert("RGB")), float)
A = load("title_screen"); H, W = A.shape[:2]; POSE, PLATE = load("title_pose", (W, H)), load("title_plate", (W, H)); grey = lambda a: a @ (.3, .55, .15)
save = lambda a, n, **k: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(n, **k)


def shift(a, b, box):
    """By how much b lies beside a, in whole pixels, seen in a part of both."""
    y0, y1, x0, x1 = box; p, q = (nd.gaussian_laplace(grey(i[y0:y1, x0:x1]), 1.5) for i in (a, b)); f = np.fft.ifft2(np.fft.fft2(p) * np.conj(np.fft.fft2(q))).real; y, x = np.unravel_index(f.argmax(), f.shape); return (y if y < f.shape[0] / 2 else y - f.shape[0], x if x < f.shape[1] / 2 else x - f.shape[1])


def blob(boxes, soft): m = np.zeros((H, W)); [m.__setitem__((slice(y0, y1), slice(x0, x1)), 1) for x0, y0, x1, y1 in boxes]; return np.clip(nd.gaussian_filter(m, soft), 0, 1)[..., None]


if __name__ == "__main__":
    for n, i in (("pose", POSE), ("plate", PLATE)): print(n, "lies", [tuple(int(v) for v in shift(A, i, b)) for b in ((380, 640, 1250, 1700), (0, 340, 700, 1200), (640, 850, 500, 1300))], "off")
    her = blob([(925, 500, 1160, 690), (1130, 418, 1345, 690)], 16); new = A * (1 - her) + POSE * her                           # where she sat, and where she sits
    # one of the tree's own flowers in her hands, in place of the daisy: the single one that hangs before the trunk, turned upright
    x0, y0, x1, y1 = 1246, 186, 1296, 236; f = A[y0:y1, x0:x1]; g = grey(f); red = f[..., 0]; m = nd.binary_fill_holes(nd.binary_opening((red > 172) & (g > 105), iterations=1)); lab, n = nd.label(m); m = lab == (1 + np.argmax(nd.sum(m, lab, range(1, n + 1)))); al = nd.gaussian_filter(m.astype(float), .7)
    cut = Image.fromarray(np.dstack([f, al * 255]).clip(0, 255).astype(np.uint8)).rotate(168, Image.BICUBIC, expand=True); cut = cut.crop(cut.getbbox()); k = 23 / cut.width; cut = cut.resize((23, round(cut.height * k)), Image.LANCZOS)
    cx, foot = 1197, 556; daisy = blob([(1187, 536, 1207, 552)], 2.2); clean = nd.gaussian_filter(new, (5, 9, 0)); back = np.median(new[520:532, 1184:1212], axis=(0, 1)); new = new * (1 - daisy) + back * daisy
    pic = Image.fromarray(new.clip(0, 255).astype(np.uint8)); pic.paste(cut, (cx - cut.width // 2, foot - cut.height), cut); new = np.asarray(pic, float)
    save(new, f"{REF}/title_screen_with_flower.png")
    words = blob([(52, 80, 660, 700)], 12); plate = new * (1 - words) + PLATE * words; save(plate, f"{OUT}/forest.webp", quality=93, method=6)
    # the words of the title and the ornament, lifted off the forest: how far each pixel is from the dark behind it towards the colour of the paint
    def lift(box, ink, name, floor=.06):
        x0, y0, x1, y1 = box; a, b = A[y0:y1, x0:x1], PLATE[y0:y1, x0:x1]; b = nd.gaussian_filter(b, (6, 6, 0)); d = np.asarray(ink, float) - b; al = np.clip(((a - b) * d).sum(2) / (d * d).sum(2), 0, 1); al = np.clip((al - floor) / (1 - floor) * 1.04, 0, 1); c = np.where(al[..., None] > .02, np.clip(b + (a - b) / np.maximum(al, .25)[..., None], 0, 255), np.asarray(ink, float)); out = np.dstack([c, al * 255]); save(out, f"{OUT}/{name}.webp", quality=95, exact=True); print(name, box); return out
    lift((112, 130, 600, 308), (247, 222, 178), "name", .14); lift((215, 306, 490, 350), (196, 118, 44), "ornament")
    # the stroke behind the chosen word: the word is painted out of it, and since 0.51 its little sign: a flower hangs there now
    x0, y0, x1, y1 = 132, 388, 412, 446; a = A[y0:y1, x0:x1]; b = nd.gaussian_filter(PLATE[y0:y1, x0:x1], (6, 6, 0)); al = np.clip((a[..., 0] - b[..., 0] - 8) / 95, 0, 1); solid = nd.binary_fill_holes(nd.binary_closing(al > .5, iterations=5)); al = np.maximum(al, nd.gaussian_filter(solid.astype(float), .8) * nd.binary_erosion(solid, iterations=3))
    word = np.zeros(al.shape, bool); word[8:52, 70:190] = True; word[15:46, 30:56] = True; dark = nd.binary_dilation((grey(a) < np.where(np.arange(a.shape[1]) < 60, 104, 88)) & word, iterations=4); keep = (~dark & (al > .8)).astype(float) + 1e-4; w = nd.gaussian_filter(keep, (2, 14)); f = np.dstack([nd.gaussian_filter(a[..., i] * keep, (2, 14)) / w for i in range(3)]); m = nd.gaussian_filter(dark.astype(float), 1.0)[..., None]; c = a * (1 - m) + f * m
    save(np.dstack([np.where(al[..., None] > .3, c, (214, 140, 30)), al * 255]), f"{OUT}/stroke.webp", quality=95, exact=True)
    # the flower that hangs on the chosen word: the game's own Mahua flower (kit.blossom), inked like the lettering, three dots on its cap
    import kit
    art = kit.Art(232, 208); kit.blossom(art, 116, 34, 132, 90, glow=0); ink = kit.keyline(art, 5.0, c=(30, 15, 6))
    for q in (-1, 0, 1): ink.c.drawCircle(116 + q * 13, 52 - abs(q) * 2, 3.4, __import__("skia").Paint(Color=0xFFFFF0C8, AntiAlias=True))
    px = ink.px.astype(float); al = px[..., 3:4]; save(np.dstack([px[..., :3] * 255 / np.maximum(al, 1), al]), f"{OUT}/flower.webp", quality=95, exact=True)
