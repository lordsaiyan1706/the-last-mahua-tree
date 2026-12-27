"""
Cut the Traveller into game parts:   python3 art/studio/export_puppet.py

One atlas plus a parts list. Each part comes in up to three layers:
  outline  ivory silhouette   (all outlines are drawn first, so the pale edge surrounds the whole figure)
  ink      dark silhouette    (drawn before the fills of its group, so joints have no line across them)
  fill     the painting       (single-part groups carry their ink inside the fill)
Positions are in source pixels, the same coordinates the drawings and joints use.
"""
import json, os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
import traveller as T

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = f"{ROOT}/game/assets/characters/traveller"
SCALE, PAD, EDGE = 1 / 3, 60, 5.5
NAMES = [["arm_far", "forearm_far"], ["thigh_far", "shin_far", "foot_far"], ["basket"], ["scarf"], ["thigh_near", "shin_near", "foot_near"], ["torso"], ["skirt"], ["neck"], ["wrap"], ["bun"], ["head"], ["staff"], ["forearm_near", "arm_near"]]


def rendered(fn, pose, modes):
    a = Art(T.W + 2 * PAD, T.H + 2 * PAD); a.c.translate(PAD, PAD)
    for m in modes:
        a.mode = m; a.c.save(); fn(a, pose); a.c.restore()
    a.mode = None
    return a


def outline_of(a):
    d = ndi.distance_transform_edt(a.px[..., 3] < 128)
    m = np.clip(EDGE + .5 - d, 0, 1)
    o = Art(a.w, a.h)
    o.px[..., :3] = (np.array(IVORY)[None, None] * m[..., None]).astype(np.uint8); o.px[..., 3] = (m * 255).astype(np.uint8)
    return o


def cut(a):
    """Trim, shrink with premultiplied alpha, and remember where the top-left corner sat."""
    ys, xs = np.nonzero(a.px[..., 3] > 2)
    g = 6; k = round(1 / SCALE)
    x0, y0 = (xs.min() - g) // k * k, (ys.min() - g) // k * k
    x1, y1 = -(-(xs.max() + g) // k) * k, -(-(ys.max() + g) // k) * k
    im = Image.fromarray(a.px[y0:y1, x0:x1], "RGBa").resize(((x1 - x0) // k, (y1 - y0) // k), Image.BOX).convert("RGBA")
    return im, [int(x0) - PAD, int(y0) - PAD]


def main():
    pics, parts = [], []

    def add(name, joint, layer, art, **extra):
        im, at = cut(art); pics.append(im); parts.append(dict(name=name, joint=joint, layer=layer, at=at, **extra))

    for names, group in zip(NAMES, T.GROUPS):
        for name, (joint, fn) in zip(names, group):
            if name == "scarf": continue
            faces = list(T.EXPRESSIONS) if name == "head" else [None]
            both = rendered(fn, {}, ("ink", "fill"))
            add(name, joint, "outline", outline_of(both))
            if len(group) > 1:
                add(name, joint, "ink", rendered(fn, {}, ("ink",))); add(name, joint, "fill", rendered(fn, {}, ("fill",)))
            else:
                for f in faces:
                    a = both if f is None else rendered(fn, {"face": f}, ("ink", "fill"))
                    add(name, joint, "fill", a, **({"face": f} if f else {}))
    # the scarf, laid out straight, start at x = 0, centre line y = 200: the game bends it along a simulated chain
    strip = Art(620, 400); strip.c.translate(20, 0)
    for m in ("ink", "fill"):
        strip.mode = m; T.scarf_tail(strip, {"scarf": [(x, 200) for x in np.linspace(470, 0, 6)][::-1]})
    strip.mode = None
    for layer, a in (("outline", outline_of(strip)), ("fill", strip)):
        q = Art(540, 132); q.over(a, -14, -134)
        im = Image.fromarray(q.px, "RGBa").resize((180, 44), Image.BOX).convert("RGBA")
        pics.append(im); parts.append(dict(name="scarf", joint="spine", layer=layer, at=[0, 0]))

    # shelf packing, tallest first; 4 px gutters keep mipmaps from bleeding
    W, x, y, row = 1024, 4, 4, 0
    for i in sorted(range(len(pics)), key=lambda i: -pics[i].height):
        w, h = pics[i].size
        if x + w + 4 > W: x, y, row = 4, y + row + 4, 0
        parts[i]["rect"] = [x, y, w, h]; x += w + 4; row = max(row, h)
    atlas = Image.new("RGBA", (W, -(-(y + row + 4) // 4) * 4))
    for im, p in zip(pics, parts): atlas.paste(im, tuple(p["rect"][:2]))
    atlas.save(f"{OUT}/traveller_parts.webp", lossless=True)
    order = [n for g in NAMES for n in g]
    json.dump(dict(scale=SCALE, groups=NAMES, parts=parts, joints={k: [v[0], *map(float, v[1])] for k, v in T.JOINTS.items()}), open(f"{OUT}/traveller_parts.json", "w"), indent=1)
    print(atlas.size, len(parts), "parts", os.path.getsize(f"{OUT}/traveller_parts.webp") // 1024, "KB")
    # the walkable line of the forest, for collision and foot placement
    import forest as F
    S = resample(F.profile(), 24)
    json.dump([[round(float(a), 1), round(float(b), 1)] for a, b in S], open(f"{ROOT}/game/assets/environment/forest/ground_line.json", "w"))
    # a vine to climb: tiles are unnecessary, one length fits the test
    v = Art(150, 900)
    tube(v, spline([(75, 0), (86, 150), (64, 320), (88, 500), (66, 690), (78, 850)], False), [24, 26, 26, 24, 20, 8], [(1, MOSS, "dots", CREAM), (1, OCHRE, "blocks", RUST), (1, LEAF, "leafs", CREAM)], seed=4, ink=4, rim=.4)
    for i, yy in enumerate(range(60, 860, 95)):
        leaf(v, 76, yy, 62, 25 if i % 2 else 155, LEAF if i % 3 else OCHRE, MUSTARD, seed=i, ink=3)
    v.save(f"{ROOT}/game/assets/environment/forest/vine.webp", quality=92)


main()
