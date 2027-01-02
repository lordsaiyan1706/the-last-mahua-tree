"""
Cuts the girl into what the game moves:   python3 art/studio/export_maiden.py        -> game/assets/characters/traveller/maiden.{webp,json}

One picture and a list of its parts, in the pixels of the drawing (the same the joints use). Each part: outline (an ivory edge, all of them drawn first, so that it goes round the whole
figure) and fill. What bends (arm, leg, scarf, sail) is laid out straight; its joints and ends are in "lines". The old cut (export_puppet.py) is the red dress until 0.86.
"""
import json, multiprocessing, os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
import maiden as M
import wanderer as T
import angles as V

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = f"{ROOT}/game/assets/characters/traveller"
PAD, EDGE = 60, 3.0


def rendered(fn, pose, modes, w=M.W, h=M.H):
    a = Art(w + 2 * PAD, h + 2 * PAD); a.c.translate(PAD, PAD)
    for m in modes:
        a.mode = m; a.c.save(); fn(a, pose); a.c.restore()
    a.mode = None
    return T.varnish(a)


def outline_of(a):
    d = ndi.distance_transform_edt(a.px[..., 3] < 128)
    m = np.clip(EDGE + .5 - d, 0, 1)
    o = Art(a.w, a.h)
    o.px[..., :3] = (np.array(IVORY)[None, None] * m[..., None]).astype(np.uint8); o.px[..., 3] = (m * 255).astype(np.uint8)
    return o


def cut(a, k=3):
    """Trim, shrink with premultiplied alpha, and remember where the top-left corner sat."""
    ys, xs = np.nonzero(a.px[..., 3] > 2)
    g = 6
    x0, y0 = (xs.min() - g) // k * k, (ys.min() - g) // k * k
    x1, y1 = -(-(xs.max() + g) // k) * k, -(-(ys.max() + g) // k) * k
    im = Image.fromarray(a.px[y0:y1, x0:x1], "RGBa").resize(((x1 - x0) // k, (y1 - y0) // k), Image.BOX).convert("RGBA")
    return im, [int(x0) - PAD, int(y0) - PAD]


def one(job):
    """A part: [(layer, picture, place, px of the drawing for one of the picture)]."""
    n, y, f = job; w, h, k = M.W, M.H, 3
    fn = {"head": lambda a, p: T.head(a, p) if y == 0 else V.head_turned(a, y, f or "neutral"), "torso": lambda a, p: M.torso(a, y), "skirt": lambda a, p: M.skirt(a, y), "wrap": lambda a, p: M.wrap(a, y), "neck": lambda a, p: T.neck(a), "foot": lambda a, p: M.foot(a, y), "staff": lambda a, p: T.staff(a),
          "fist": lambda a, p: M.hand(a, "fist"), "palm": lambda a, p: M.hand(a, "open"), "arm": lambda a, p: M.arm(a), "leg": lambda a, p: M.leg(a), "basket": lambda a, p: T.basket(a) if y == 0 else V.basket_turned(a, y), "heap_1": lambda a, p: M.heap(a, False), "heap_2": lambda a, p: M.heap(a, True), "bun": lambda a, p: T.bun(a) if y == 0 else V.bun_turned(a, y), "scarf": lambda a, p: M.scarf(a), "sail": lambda a, p: M.sail(a)}[n]
    if n in ("fist", "palm", "arm", "leg"): w, h = 240, 720
    if n == "scarf": w, h, k = 900, 200, 2
    if n == "sail": w, h, k = *M.SAIL, 2
    a = rendered(fn, {"face": f} if f else {}, ("ink", "fill"), w, h); out = []
    if n != "sail" and (f in (None, "neutral")): out.append(("outline", *cut(outline_of(a), k), k))
    return out + [("fill", *cut(a, k), k)]


def main():
    F = list(T.EXPRESSIONS); jobs = [("basket", 0, None), ("basket", 90, None), ("heap_1", 0, None), ("heap_2", 0, None), ("staff", 0, None), ("arm", 0, None), ("leg", 0, None), ("fist", 0, None), ("palm", 0, None), ("neck", 0, None), ("scarf", 0, None), ("sail", 0, None)]
    jobs += [("head", y, f) for y in (0, *V.HEADS) for f in (F if y >= 0 else ["neutral"])] + [(n, y, None) for y in (0, *V.BODIES) for n in ("torso", "skirt", "wrap")] + [("bun", y, None) for y in (0, *V.HEADS)] + [("foot", y, None) for y in (0, 45, 90, -45, -90)]
    with multiprocessing.get_context("fork").Pool(4) as pool: done = pool.map(one, jobs, 1)
    pics, parts = [], []
    for (n, y, f), layers in zip(jobs, done):
        for layer, im, at, k in layers: pics.append(im); parts.append(dict(name=n, layer=layer, view=y, at=at, k=k, **({"face": f} if f and layer == "fill" else {})))
    W, x, y, row = 2048, 6, 6, 0
    for i in sorted(range(len(pics)), key=lambda i: -pics[i].height):
        w, h = pics[i].size
        if x + w + 6 > W: x, y, row = 6, y + row + 6, 0
        parts[i]["rect"] = [x, y, w, h]; x += w + 6; row = max(row, h)
    atlas = Image.new("RGBA", (W, -(-(y + row + 6) // 4) * 4))
    for im, p in zip(pics, parts): atlas.paste(im, tuple(p["rect"][:2]))
    atlas.save(f"{OUT}/maiden.webp", lossless=True)
    json.dump(dict(atlas=list(atlas.size), parts=parts, joints={k: [v[0], *map(float, v[1])] for k, v in T.JOINTS.items()}, lines=dict(arm=M.ARM, leg=M.LEG, scarf=M.SCARF_L, sail=M.SAIL)), open(f"{OUT}/maiden.json", "w"), indent=1)
    print(atlas.size, len(parts), "parts", os.path.getsize(f"{OUT}/maiden.webp") // 1024, "KB")


main()
