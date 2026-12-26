"""
Render every asset and write it to its home:

    python3 art/studio/build.py            everything (about half a minute on 4 cores)
    python3 art/studio/build.py forest     only jobs whose name contains "forest"

art/concepts/   boards for people          game/assets/   files the game loads
Needs: pip install numpy scipy scikit-image skia-python pillow
"""
import os, sys
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GAME, BOARDS = f"{ROOT}/game/assets", f"{ROOT}/art/concepts"
TREE_SCALE = .6                        # the Mahua stands about six Travellers tall
CHAR_SCALE = 1 / 3                     # 460 px Traveller texture, shown at half size: crisp when the camera pushes in
CAT_SCALE = .6                         # shown at half size too: shoulder a little above the Traveller's head


def put(art, path, scale=1.0, trim=False, q=92):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    box, size = art.save(path, scale, trim, q)
    return f"{os.path.relpath(path, ROOT)}  {size[0]}x{size[1]}  {os.path.getsize(path) // 1024} KB"


def forest(layer):
    import forest as F
    return [put(F.LAYERS[layer](), f"{GAME}/environment/forest/{layer}.webp")]


def mahua(state):
    import mahua as M
    L, out = M.draw(state), []
    if state == "bloom":
        out += [put(L[k], f"{GAME}/environment/mahua/mahua_{n}.webp", TREE_SCALE) for k, n in (("wood", "wood"), ("back", "crown_back"), ("leaves", "leaves_bloom"), ("flowers", "flowers"))]
    if state == "fading":
        out.append(put(L["leaves"], f"{GAME}/environment/mahua/mahua_leaves_fading.webp", TREE_SCALE))
    flat = Art(M.W, M.H)
    for k in ("back", "wood", "leaves", "flowers"): flat.over(L[k])
    flat.save(f"{ROOT}/art/_work/mahua_{state}.png", .5)
    return out


def backdrop(w, h, cx, cy, r):
    a = Art(w, h)
    a.c.drawPaint(paint(mix(TEAL, INK, .42)))
    halo_glow(a, cx, cy, r, mix(TEAL, LEAF, .5), .55)
    return a


def pic(png):
    return skia.Image.open(png)


def character(name):
    mod = __import__(name)
    a = mod.draw()
    out = [put(a, f"{GAME}/characters/{name}/{name}_standing.webp", CHAR_SCALE if name == "traveller" else CAT_SCALE)]
    W, H = (2400, 1700) if name == "traveller" else (3000, 1700)
    b = backdrop(W, H, W * .36, H * .6, H * .9)
    smooth = skia.SamplingOptions(skia.CubicResampler.Mitchell())
    im = a.image()
    base = 1590
    if name == "traveller":
        b.c.drawImage(im, 60, base - mod.FEET)
        shot, dst = skia.Rect.MakeXYWH(300, 150, 640, 560), skia.Rect.MakeXYWH(1330, 90, 960, 840)
        small, sx, sy = .40, 1330, 985
    else:
        b.c.drawImageRect(im, skia.Rect.MakeWH(a.w, a.h), skia.Rect.MakeXYWH(20, base - mod.FEET * .86, a.w * .86, a.h * .86), smooth)
        shot, dst = skia.Rect.MakeXYWH(1450, 200, 640, 560), skia.Rect.MakeXYWH(1990, 90, 960, 840)
        small, sx, sy = .40, 2010, 1050
    rr = skia.RRect.MakeRectXY(dst, 40, 40)
    b.c.save(); b.c.clipRRect(rr, True); b.c.drawPaint(paint(mix(TEAL, FOREST, .5))); b.c.drawImageRect(im, shot, dst, smooth); b.c.restore()
    b.c.drawRRect(rr, paint(MUSTARD, stroke=7))
    # silhouette test: the design has to read as a black shape
    sil = Art(a.w, a.h); sil.px[..., 3] = a.px[..., 3]; sil.px[..., :3] = (np.array(mix(OCHRE, IVORY, .35)) * (a.px[..., 3:4] / 255.0)).astype(np.uint8)
    b.c.drawImageRect(sil.image(), skia.Rect.MakeWH(a.w, a.h), skia.Rect.MakeXYWH(sx, sy, a.w * small, a.h * small), smooth)
    if name == "traveller":
        closed = Art(a.w, a.h)
        for n, fn in mod.PARTS: mod.part(n, (lambda q: mod.head(q, "closed")) if n == "head" else fn, closed)
        closed = keyline(closed, 5)
        b.c.drawImageRect(closed.image(), skia.Rect.MakeWH(a.w, a.h), skia.Rect.MakeXYWH(sx + 480, sy, a.w * small, a.h * small), smooth)
    for i, c in enumerate((TERRA, RED, OCHRE, MUSTARD, IVORY, BARK, FOREST, TEAL)):
        b.dot(70 + i * 74, 70, 28, INK); b.dot(70 + i * 74, 70, 25, c)
    out.append(put(b, f"{BOARDS}/{name}.webp", 1, q=93))
    return out


JOBS = [("character", "traveller"), ("character", "baghdev"), ("mahua", "bloom"), ("mahua", "fading"), ("mahua", "bare")] + [("forest", l) for l in ("mid", "ground", "far", "plants", "sky", "front")]


def run(j):
    return globals()[j[0]](j[1])


def tree_board():
    b = backdrop(3000, 1700, 1000, 900, 1500)
    for s, x, y, w in (("bloom", 40, 60, 1930), ("fading", 2020, 90, 900), ("bare", 2020, 900, 900)):
        im = pic(f"{ROOT}/art/_work/mahua_{s}.png")
        b.c.drawImageRect(im, skia.Rect.MakeWH(im.width(), im.height()), skia.Rect.MakeXYWH(x, y, w, w * im.height() / im.width()), skia.SamplingOptions(skia.CubicResampler.Mitchell()))
    return put(b, f"{BOARDS}/mahua_tree.webp", 1, q=93)


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""
    os.makedirs(f"{ROOT}/art/_work", exist_ok=True)
    with Pool(4) as p:
        for lines in p.imap_unordered(run, [j for j in JOBS if want in "/".join(j)], chunksize=1):
            print("\n".join(lines))
    if want in "mahua/": print(tree_board())
