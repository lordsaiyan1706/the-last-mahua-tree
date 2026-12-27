"""
Render every asset and write it to its home:

    python3 art/studio/build.py            everything (about half a minute on 4 cores)
    python3 art/studio/build.py forest     only jobs whose name contains "forest"

art/concepts/   boards for people (character boards: boards.py)          game/assets/   files the game loads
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
    """Standing picture for look development. Specification boards are made by boards.py."""
    return [put(__import__(name).draw(), f"{GAME}/characters/{name}/{name}_standing.webp", CHAR_SCALE if name == "traveller" else CAT_SCALE)]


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
