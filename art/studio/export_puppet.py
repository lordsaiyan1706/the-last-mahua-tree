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
import wanderer as T
import angles as V

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = f"{ROOT}/game/assets/characters/traveller"
SCALE, PAD, EDGE = 1 / 3, 60, 3.0
NAMES = [["arm_far", "forearm_far"], ["thigh_far", "shin_far", "foot_far"], ["basket"], ["scarf"], ["thigh_near", "shin_near", "foot_near"], ["torso"], ["skirt"], ["neck"], ["wrap"], ["bun"], ["head"], ["staff"], ["forearm_near", "arm_near"]]


def rendered(fn, pose, modes):
    a = Art(T.W + 2 * PAD, T.H + 2 * PAD); a.c.translate(PAD, PAD)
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

    # the left limbs in full light: which side is the far one, and so the darker, changes as she turns
    T.GROUPS[0] = [("arm_far", lambda a, p: V.left_arm(a, "upper")), ("forearm_far", lambda a, p: V.left_arm(a, "fore"))]
    T.GROUPS[1] = [(n, (lambda fn: lambda a, p: V.left_leg(a, fn))(fn)) for n, fn in (("thigh_far", T.thigh), ("shin_far", T.shin), ("foot_far", T.foot))]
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
    # her from the other sides (angles.py). view: the yaw it is painted for. What has no view is round, or the side view itself
    whole = lambda fn: rendered(lambda a, p: fn(a), {}, ("ink", "fill"))
    for y in V.HEADS:
        for f in (list(T.EXPRESSIONS) if y > 0 else ["neutral"]):
            a = whole(lambda a: V.head_turned(a, y, f))
            if f == "neutral": add("head", "head", "outline", outline_of(a), view=y)
            add("head", "head", "fill", a, face=f, view=y)
        a = whole(lambda a: V.bun_turned(a, y)); add("bun", "bun", "outline", outline_of(a), view=y); add("bun", "bun", "fill", a, view=y)
    for y in V.BODIES:
        for name, fn in (("torso", V.torso_turned), ("skirt", V.skirt_turned), ("wrap", V.wrap_turned)): a = whole(lambda a: fn(a, y)); add(name, name, "outline", outline_of(a), view=y); add(name, name, "fill", a, view=y)
    a = whole(lambda a: V.basket_turned(a, 90)); add("basket", "basket", "outline", outline_of(a), view=90); add("basket", "basket", "fill", a, view=90)
    for y in (90, -90):
        a = whole(lambda a: V.foot_turned(a, y)); add("foot", "foot_near", "outline", outline_of(a), view=y)
        for m in ("ink", "fill"): add("foot", "foot_near", m, rendered(lambda a, p: V.foot_turned(a, y), {}, (m,)), view=y)
    # the scarf, laid out straight, start at x = 0, centre line y = 200: the game bends it along a simulated chain
    strip = Art(620, 400); strip.c.translate(20, 0)
    for m in ("ink", "fill"):
        strip.mode = m; T.scarf_tail(strip, {"scarf": [(x, 200) for x in np.linspace(470, 0, 6)][::-1]})
    strip.mode = None; T.varnish(strip)
    for layer, a in (("outline", outline_of(strip)), ("fill", strip)):
        q = Art(540, 132); q.over(a, -14, -134)
        im = Image.fromarray(q.px, "RGBa").resize((180, 44), Image.BOX).convert("RGBA")
        pics.append(im); parts.append(dict(name="scarf", joint="spine", layer=layer, at=[0, 0]))

    # shelf packing, tallest first; 4 px gutters keep mipmaps from bleeding
    W, x, y, row = 2048, 4, 4, 0
    for i in sorted(range(len(pics)), key=lambda i: -pics[i].height):
        w, h = pics[i].size
        if x + w + 4 > W: x, y, row = 4, y + row + 4, 0
        parts[i]["rect"] = [x, y, w, h]; x += w + 4; row = max(row, h)
    atlas = Image.new("RGBA", (W, -(-(y + row + 4) // 4) * 4))
    for im, p in zip(pics, parts): atlas.paste(im, tuple(p["rect"][:2]))
    atlas.save(f"{OUT}/traveller_parts.webp", lossless=True)
    order = [n for g in NAMES for n in g]
    json.dump(dict(scale=SCALE, atlas=list(atlas.size), groups=NAMES, parts=parts, joints={k: [v[0], *map(float, v[1])] for k, v in T.JOINTS.items()}), open(f"{OUT}/traveller_parts.json", "w"), indent=1)
    print(atlas.size, len(parts), "parts", os.path.getsize(f"{OUT}/traveller_parts.webp") // 1024, "KB")


main()
