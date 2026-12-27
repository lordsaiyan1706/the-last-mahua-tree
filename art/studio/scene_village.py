"""Places the painted village and writes game/scenes/village.tscn, used by the opening.    python3 art/studio/scene_village.py"""
import json
from stage import *
W, MID, G = 7168, 3500, 1008
S = Stage(["golden", "village"], lambda x: G, 9); R, put, node, B = S.R, S.put, S.node, S.book; flip = lambda: R.random() < .5
V = lambda **k: S.mat("village", **k); CLAY, PAINT, FOLK = dict(keep=.42), dict(keep=.10, thin=.62), dict(keep=.45)
S.forest(W, MID, lambda c: 1000, clear=lambda c: True)
P0, at = S.layer("Behind", .22, MID)
up = lambda c: 1000 - (1000 - 230 - 1080) * .22 * .55
for c, k, s, f in ((300, 1, .62, 0), (1750, 2, .58, 1), (3560, 0, .60, 0), (4550, 1, .56, 1), (6300, 2, .60, 0)):               # the next lane of homes, in morning haze
    for t, q in (("", CLAY), ("_art", PAINT)): put(f"house_{k}{t}", P0, at(c), up(c) - 40, s, bool(f), V(haze=.40, **q), name="FarHouse")
for c in (1050, 2700, 4100, 5450): put(f"trunk_{R.choice('ab')}", P0, at(c), up(c) - 20, .62, flip(), S.mat("depth", haze=.40)); put("canopy_b", P0, at(c), up(c) - 1010, .72, flip(), S.mat("depth", haze=.36, wind=4.0))
S.rect("Mist", P0, -300, 760, W + 900, 420, S.mat("mist", strength=.42, cloud='SubResource("cloud")')); S.rect("Rays", P0, 200, -420, W, 1500, S.mat("rays", strength=.75, count=9.0, seed=3.0))

P = node("Lane", "Node2D", metadata__depth=0.0)
for x, s in ((1960, .80), (6250, .86)): put("trunk_b", P, x, G + 40, s, False, S.mat("depth", haze=.05)); put("canopy_a", P, x - 40, G - 1380 * s, .80 * s / .8, False, S.mat("depth", haze=.04, wind=5.0), name="Crown"); put("canopy_b", P, x + 260, G - 1250 * s, .62, True, S.mat("depth", haze=.04, wind=5.0), name="Crown")
for x, k in ((900, 0), (3020, 1), (5060, 2)):
    put(f"house_{k}", P, x, G + 6, 1.0, False, V(**CLAY), name=f"House{k}"); put(f"house_{k}_art", P, x, G + 6, 1.0, False, V(**PAINT), name=f"Paint{k}")
for x, n, s, f in ((1590, "kothi", .72, 0), (330, "pots", .8, 0), (1470, "pots", .62, 1), (3600, "pots", .8, 0), (4330, "pots", .7, 1), (5860, "kothi", .66, 1), (2560, "fence", .9, 0), (120, "fence", .9, 0), (4560 - 340, "fence", .8, 0), (6600, "fence", .95, 0), (7020, "fence", .95, 1)): put(n, P, x, G + 8, s, bool(f), V(**CLAY))
put("shed", P, 3960, G + 6, .92, False, V(**CLAY), name="Shed"); put("cow", P, 3990, G + 8, .72, False, V(**FOLK), name="Cow"); put("cot", P, 3560 - 90, G + 10, .72, False, V(**CLAY), name="Cot")
for i in range(7):
    for t, q in (("", CLAY), ("_art", PAINT)): x, y = B[f"earth_{i}{t}"]["at"]; node("Earth", "Sprite2D", P, position=f"Vector2({x}, {y})", texture=S.tex(f"earth_{i}{t}"), centered="false", material=V(**q))
node("Deep", "Polygon2D", P, color="Color(0.05, 0.024, 0.016, 1)", polygon=f"PackedVector2Array(-300, {G + 380}, 7600, {G + 380}, 7600, 2600, -300, 2600)")
for x in range(60, W, 210):
    if R.random() < .55: put(R.choice(["tuft_0", "tuft_1", "tuft_2"]), P, x + R.uniform(-60, 60), G + 10, R.uniform(.3, .5), flip(), S.mat("depth", wind=5.0))


def folk(name, piece, parent, x, y=G + 14, s=.92, f=False, frames=None, **meta):
    v = B[piece]; n = frames or v.get("frames", 1); w = v["size"][0] / n; cx = 110 if w == 240 else w / 2
    return node(name, "Sprite2D", parent, position=f"Vector2({x}, {y})", texture=S.tex(piece), hframes=n, centered="false", offset=f"Vector2({-cx if not f else -(w - cx):.0f}, {-v['foot']})", flip_h="true" if f else "false", scale=f"Vector2({s}, {s})", material=V(**FOLK), **{f"metadata__{k}": q for k, q in meta.items()})


# before: everyone at the morning's work. pace: px per second (+ right); beat: frames per second
L = node("Before", "Node2D")
for x, k in ((1720, "mat"), (2170, "mat"), (3300, "mat"), (6060, "mat")): put(k, L, x, G + 22, .78, False, V(**CLAY))
for x, p, f in ((1840, "gatherer", False), (2110, "gatherer_b", True), (2290, "gatherer", True), (6130, "gatherer_b", False), (6380, "gatherer", True)): folk("Gatherer", p, L, x, f=f, beat=1.1 + R.random() * .5)
for i, (x, p) in enumerate(((3260, "carrier"), (3430, "carrier_b"), (3590, "carrier"), (6900, "carrier_b"), (7050, "carrier"))): folk("Carrier", p, L, x, f=True, beat=5.2 + .3 * i, pace=-62.0)
folk("Elder", "elder", L, 3400, beat=.7); folk("Painter", "painter", L, 5240, f=True, beat=1.5); folk("Painter", "painter", L, 1130, f=False, beat=1.3)
folk("Child", "child", L, 3050, beat=9.0, pace=178.0); folk("Child", "boy", L, 2910, beat=9.6, pace=184.0)
for x, f in ((3190, 0), (3240, 1), (560, 0)): folk("Hen", "hen", L, x, s=.52, f=bool(f), beat=3.0, pace=-14.0 if f else 10.0)
# after
A = node("After", "Node2D", visible="false")
for x in (1720, 2170, 3300): put("mat_empty", A, x, G + 22, .78, False, V(**CLAY))
for x, f in ((1880, False), (2060, True), (2230, True)): folk("Waiting", "waiting", A, x, f=f)
for i, (x, p) in enumerate(((3560, "leaving_man"), (3730, "leaving"), (3850, "leaving_child"), (4120, "leaving"), (4270, "leaving_man"), (4400, "leaving_child"))): folk("Leaving", p, A, x, f=True, beat=3.6 + .2 * (i % 3), pace=-44.0)
M = node("Lamps", "Node2D")
for x in (700, 1060, 2690, 2880, 3150, 4560, 4870, 5330, 5700): put("lamp", M, x, G - 34, .62, False, None, name="Lamp")

# the wall the opening starts on, far away from the lane
Z = node("Mural", "Node2D", position="Vector2(12000, 0)")
for n in ("wall", "deer", "people", "tree", "birds"): node(n.capitalize(), "Sprite2D", Z, texture=S.tex(f"mural_{n}"), centered="false", **({} if n == "wall" else dict(material=S.mat("grow", True, grown=0.0))))

L_, at2 = S.layer("Front", -.30, MID)
for c in (700, 2500, 4400, 6300): put("bough_soft", L_, at2(c), -170, 1.0, flip(), S.mat("depth", wind=7.0, anchor=0.0, tint="Color(0.09, 0.07, 0.05, 1)"), R.uniform(-.05, .05))
S.dust("Fall", 3500, 300, 3600, 220, 46, 8.0, 26, 30, .20, .34, "1.2, 1.1, 0.8, 1", S.tex("petal"), 120, False, 14); S.dust("Motes", 3500, 700, 3600, 400, 130, 9.0, -3, 18, .04, .14, "1.6, 1.15, 0.5, 0.7")
print(S.write("village", "Village", "village"), "nodes")
