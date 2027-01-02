"""Places "The Hornbill Tree" and writes game/scenes/nest.tscn.    python3 art/studio/scene_nest.py    (discards changes made by hand in Godot)
One tree, 7900 px high, and then the sky. Outside (ground 900 to -1640), inside (to -4300), outside again in the crown (to -7000), and a flight to x 25600.
She leaps 250 high; with the chick in her basket twice, 450 (used: 380 at most). y goes up into the negative."""
import json, math
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE, SIX, RID = J_("nest"), J_("chapter1"), J_("chapter6"), J_("ridge"); LAND = BOOK["land"]; W, MID = 5200, 2600
def ground(x, gap=None):
    for (a, b), (c, d) in zip(LAND[0], LAND[0][1:]):
        if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


S = Stage(["golden", "chapter1", "nest"], ground, 57); S.bare = True; S.where.update({k: "nest" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5
for k in ("limb", "cloud_0", "cloud_1", "cloud_2"): S.book[k] = SIX[k]; S.where[k] = "chapter6"
for k in ("forest_0", "forest_1", "range_0"): S.book[k] = RID[k]; S.where[k] = "ridge"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("two_skies", True, night=S.tex("sky_night"), dawn=S.tex("sky_dawn")))
# ------------------------------------------------------------------ the forest from above: planes that nest.gd lets sink as she climbs
SEA = node("Sea", "Node2D")
for k, (piece, n, s, step, haze) in enumerate((("range_0", 9, 1.0, 2380, .62), ("forest_0", 11, 1.0, 2380, .48), ("forest_1", 15, 1.3, 3090, .30), ("over", 34, 1.25, 1480, .16))):
    P_ = node(f"Plane{k}", "Node2D", SEA)
    for i in range(n):
        q = piece if piece != "over" else f"over_{i % 3}"; x = (i - 1) * step + (R.uniform(-90, 90) if piece == "over" else 0)
        put(q, P_, x, R.uniform(-60, 60) if piece == "over" else 0, s * (R.uniform(.9, 1.15) if piece == "over" else 1), piece == "over" and flip(), mat("depth", haze=haze, **({"wind": 2.0} if piece == "over" else {})), name="Top")
L_ = node("LampRoad", "Node2D", SEA)                                                                # far below: the road she came by, and every lamp on it burns
for i in range(13): node("Lamp", "Sprite2D", L_, position=f"Vector2({-1500 + i * 190 + R.uniform(-30, 30):.0f}, {60 * math.sin(i * .8) + R.uniform(-14, 14):.0f})" if False else f"Vector2({-1500 + i * 190}, {(i * 37) % 60 - 30})", scale=f"Vector2({.62 - .02 * i:.2f}, {.62 - .02 * i:.2f})", texture='SubResource("dot")', modulate="Color(1.6, 0.86, 0.36, 0.95)", material='SubResource("add")')
S.forest(W, MID, lambda c: 900, bare=lambda c: .1, dark=lambda c: True, clear=lambda c: 1000 < c < 4300)

P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"; lo, hi = LAND[0][0][0], LAND[0][-1][0]
# the tree
TR = node("Tree", "Node2D", P)
for n_, q in (("Behind", [(1560, 1000), (1560, -1500), (3560, -1500), (3560, 1000)]), ("BehindHeart", [(1760, -1400), (1760, -4700), (3440, -4700), (3440, -1400)]), ("BehindCrown", [(1540, -4640), (1540, -6900), (3560, -6900), (3560, -4640)])): node(n_, "Polygon2D", TR, color="Color(0.055, 0.032, 0.026, 1)", polygon=poly(q))
def column(piece, x, y0, y1, h, s=1.0, turn=False, name=None, **m):
    y, k = y1, 0
    while y > y0:
        y -= h * s - (0 if k == 0 else 205); k += 1; q = f"{piece}_{k % (3 if piece == 'giant' else 2)}"; w = BOOK[q]["size"][0] * s
        node(name or "Bark", "Sprite2D", TR, position=f"Vector2({x if not turn else x + w:.0f}, {y:.0f})", scale=f"Vector2({-s if turn else s}, {s})", texture=S.tex(q), centered="false", material=mat("depth", **m))
column("giant", 1400, -1500, 1120, 1400, haze=.04)
column("hollow", 1760, -4680, -1500, 1400, name="Heart", toned=1.0)
for x, t_ in ((1594, False), (3370 - 84, True)):                                                       # what stands before her when she is inside: the cut shell
    y, k = -1480, 0
    while y > -4620: y -= 1400 - (0 if k == 0 else 155); k += 1; node("Rim", "Sprite2D", TR, position=f"Vector2({x if not t_ else x + 320}, {y})", scale=f"Vector2({-1 if t_ else 1}, 1)", texture=S.tex(f"rim_{k % 2}"), centered="false", material=mat("depth", haze=.02))
column("giant", 1400, -7000, -4560, 1400, haze=.03)
# its roots, and the ground
node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([(lo, 1230), (hi, 1230), (hi, 3000), (lo, 3000)]))
for x, k, s, f in ((1350, "root_arch", .62, 0), (3950, "root_arch", .70, 1)): put(k, P, x, ground(x) + 30, s, bool(f), mat("depth", haze=.03), name="Root")
for q, v in BOOK.items():
    if q.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(q), centered="false", material=mat("depth"))
x = 40
while x < W:
    q = x + R.uniform(-44, 44); x += 92; put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .8), flip(), mat("depth", wind=9.0, bend=26.0))
B = node("Bodies", "StaticBody2D"); S.solid("Land", B, [tuple(p) for p in LAND[0]] + [(hi, 2600), (lo, 2600)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(120, 0)", rotation=1.5707964, shape='SubResource("wall")')
block = lambda x0, x1, y0, y1, par=B, n="Shape": node(n, "CollisionShape2D", par, position=f"Vector2({(x0 + x1) / 2:.0f}, {(y0 + y1) / 2:.0f})", shape=S.box(x1 - x0, y1 - y0))
# the shell of the hollow part: a floor, two walls with a door in each, a roof with no way through
block(1830, 3370, -1640, -1560); block(1640, 1830, -4720, -1930); block(3370, 3560, -4290, -1560); block(3370, 3560, -4720, -4590); block(1640, 3560, -4720, -4640)
block(1640, 1830, -1600, -1560)
for x0, x1, y in ((1640, 3560, -1640),): node("Sill", "Polygon2D", TR, color="Color(0.16, 0.095, 0.062, 1)", polygon=poly([(x0, y), (x1, y), (x1, y + 90), (x0, y + 110)]))

H = node("Heights", "StaticBody2D", P)
def ledge(x0, x1, y, h=26): node("Shape", "CollisionShape2D", H, position=f"Vector2({(x0 + x1) / 2:.0f}, {y + h / 2:.0f})", shape=S.box(x1 - x0, h), one_way_collision="true")
def shelf(x, y, k=0, f=False, **m): v = BOOK[f"shelf_{k}"]; w = v["size"][0]; node("Shelf", "Sprite2D", P, position=f"Vector2({x}, {y})", scale=f"Vector2({-1 if f else 1}, 1)", texture=S.tex(f"shelf_{k}"), centered="false", offset=f"Vector2({-w / 2:.0f}, -46)", material=mat("depth", haze=.0, **m)); ledge(x - v["half"], x + v["half"], y)
def bough(x, y, k, f=False): piece = f"platform_{k}"; w = ONE[piece]["walk"][2]; pw = ONE[piece]["size"][0]; q = S.limb(piece, P, x); node("Bough", "Sprite2D", P, position=f"Vector2({x}, {y})", scale=f"Vector2({-1 if f else 1}, 1)", texture=S.tex(q), centered="false", offset=f"Vector2({-pw / 2:.0f}, -62)", material=mat("depth", wind=1.0)); ledge(x - w / 2 + 12, x + w / 2 - 12, y)
# ------------------------------------------------------------------ outside, low: each height has its thought
OUT = [(1600, 560, 0), (2010, 330, 1), (2420, 70, 1), (2890, -180, 0), (3330, -480, 1), (2960, -780, 2), (2520, -1000, 0), (2110, -1160, 1), (1690, -1340, 1)]
for i, (x, y, k) in enumerate(OUT): shelf(x, y, k, i % 2 == 1)
bough(1500, -1640, 2); ledge(1640, 1840, -1640)
# a way for who looks the other way: boughs on the left, and what he keeps there
bough(1180, 290, 1); bough(820, 50, 0, True); bough(1140, -220, 1); bough(760, -490, 1, True)
# ------------------------------------------------------------------ inside: shelves that end too low. The missing step is his bill (nest.gd, CRACKS)
IND = [(3180, -1880, 1), (2720, -2100, 1), (2150, -2290, 0), (2420, -2900, 0), (2980, -3090, 0), (2860, -3640, 1), (2400, -3800, 0), (2860, -4030, 1), (3180, -4220, 0)]
for i, (x, y, k) in enumerate(IND): shelf(x, y, k, i % 2 == 0)
shelf(2050, -3560, 2)                                                                              # a shelf nobody needs; there is a feather on it
ledge(3340, 3700, -4290)
# ------------------------------------------------------------------ the crown
bough(3820, -4290, 2, True)
for x, y, k, f in ((4330, -4520, 0, 0), (4640, -4970, 1, 1), (4180, -5210, 0, 0), (1180, -5330, 0, 1), (760, -5560, 1, 0), (1330, -5840, 0, 0)): bough(x, y, k, bool(f))
for x, y, k in ((3600, -5420, 0), (3110, -5620, 1), (2620, -5890, 1), (2080, -6060, 0)): shelf(x, y, k, x % 3 == 0)
# the nest, and the great limb before it
node("Limb", "Sprite2D", P, position="Vector2(1180, -6462)", scale="Vector2(1.12, 1.12)", texture=S.tex("limb"), centered="false", material=mat("depth", wind=1.0)); ledge(1330, 3960, -6400, 30)
node("Nest", "Sprite2D", P, position="Vector2(2330, -7010)", texture=S.tex("crust_worn"), centered="false", material=mat("depth"))
H_ = node("Hen", "Sprite2D", P, position="Vector2(2510, -6840)", scale="Vector2(0.80, 0.80)", texture=S.tex("hen"), hframes=2, centered="false", material=mat("depth"))
node("Clay", "Sprite2D", P, position="Vector2(2330, -7010)", texture=S.tex("crust_worn"), centered="false", region_enabled="true", region_rect="Rect2(0, 0, 250, 620)", material=mat("depth"))          # the wall of clay stands before her: she looks out from behind it
for x, y, s, k in ((1000, -6900, 1.0, "canopy_a"), (4330, -7230, 1.05, "canopy_b"), (2600, -7560, 1.3, "canopy_a"), (1700, -7420, 1.0, "canopy_b"), (3550, -7480, 1.0, "canopy_a"), (400, -5900, .8, "canopy_b"), (4900, -5700, .8, "canopy_a"), (4700, -4700, .6, "canopy_b"), (700, -5100, .7, "canopy_a")): put(k, P, x, y, s, flip(), mat("depth", haze=.05, wind=4.0), name="Crown")
# three stumps of broken limbs: old, hard, and as high as she is. What he strikes, holds him
for i, (x, f) in enumerate(((1560, 0), (2980, 1), (3760, 0))): node("Stump", "Sprite2D", P, position=f"Vector2({x}, -6388)", scale=f"Vector2({-.46 if f else .46}, 0.52)", texture=S.tex("stump"), centered="false", offset=f"Vector2(-280, {-BOOK.get('stump', S.book['stump'])['foot'] if False else -S.book['stump']['foot']})", material=mat("depth"))
# the bark over the hollow: from outside there is only a tree. It goes when she goes in (nest.gd)
CV = node("Cover", "Node2D", P); y, k = -1400, 0
while y > -4500: y -= 1400 - (0 if k == 0 else 205); k += 1; node("Bark", "Sprite2D", CV, position=f"Vector2(1400, {y})", texture=S.tex(f"giant_{(k + 1) % 3}"), centered="false", material=mat("depth", haze=.04))
# thin places in the shell
C_ = node("Cracks", "Node2D")
for name, x, y, t in (("Door", 1735, -1790, 0), ("C1", 1735, -2500, 0), ("C2", 3465, -3290, 1), ("Out", 3465, -4440, 1)):
    c = node(name, "Node2D", C_, position=f"Vector2({x}, {y})"); node("Whole", "Sprite2D", c, texture=S.tex("plug"), scale=f"Vector2({-.46 if t else .46}, 0.70)", material=mat("depth")); node("Gone", "Sprite2D", c, texture=S.tex("plug_gone"), scale=f"Vector2({-.46 if t else .46}, 0.70)", visible="false", material=mat("depth"))
    if name in ("Door", "Out"): b = node("Body", "StaticBody2D", c); node("Shape", "CollisionShape2D", b, position="Vector2(0, 0)", shape=S.box(190, 300))
# what climbs on it
V = node("Vines", "Node2D")
for x, y, n in ((4470, -5085, 1), (1290, -5800, 0)): v = ONE[f"vine_{n}"]; a = node("Vine", "Area2D", V, metadata__side=1.0, metadata__ledge="true", position=f"Vector2({x}, {y})"); node("Art", "Sprite2D", a, texture=S.tex(f"vine_{n}"), centered="false", offset=f"Vector2({-v['size'][0] / 2:.0f}, -10)", scale="Vector2(0.9, 0.9)", material=mat("depth", wind=3.0)); node("Shape", "CollisionShape2D", a, position=f"Vector2(0, {v['size'][1] * .45:.0f})", shape=S.box(70, v["size"][1] * .86))
C = node("Lights", "Node2D")
for x, y in ((620, None), (2990, -180), (2640, -1000), (1380, -1640), (2230, -2290), (2860, -3090), (3900, -4290), (3520, -5420), (1980, -6060), (2250, -6400)): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {(ground(x) if y is None else y) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D"); FL = [(420, 740), (800, 740), (980, 740), (1600, 400), (1810, 250), (2010, 170), (2420, -90), (2660, -260), (3120, -500), (3330, -640), (2960, -940), (2740, -1060), (2310, -1200), (2110, -1320), (1690, -1500), (1180, 130), (820, -110), (1140, -380), (820, -650), (700, -650),
      (2100, -1790), (2600, -1790), (3180, -2040), (2720, -2260), (2150, -2460), (2420, -2760), (2700, -3100), (2980, -3250), (2860, -3800), (2620, -3900), (2400, -3960), (2860, -4190), (3040, -4330), (3700, -4450), (3900, -4450), (4110, -4560), (4330, -4680), (4440, -4860), (4640, -5150), (4180, -5370), (3880, -5500), (3350, -5640), (3110, -5780), (2860, -5920), (2620, -6050), (2340, -6130), (1330, -6000), (760, -5720), (1180, -5490)]
x, k = 5400, 0                                                                                     # and in the sky: long lines that rise and sink
while x < 23800:
    for i in range(7): FL.append((x + i * 130, -7250 + 330 * math.sin((x + i * 130) / 900.0) - (110 if k % 3 == 1 else 0)))
    x += 7 * 130 + 620; k += 1
for x, y in FL: put("flower", K, x, round(y), .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((760, -660), (2050, -3700), (1330, -6010), (12400, -7900)): put("feather", Y, x, y, .66, name="Feather")
node("Foes", "Node2D"); node("Hints", "Node2D")
S.folk([(150, 900), (4200, 5000)], ["tortoise", "peacock"], ["parrot"], (1, 2, 0), 5, every=1500, avoid=(620,))
node("Traveller", None, instance=S.scene("traveller"), position="Vector2(300, 896)")
# the wall of the high land: columns of black rock, and the river comes down over them in one leap
CL = node("Cliff", "Node2D", P)
put("cliff_1", CL, 26150, -6820, 1.55, False, mat("depth", haze=.36), name="Foot"); put("cliff_0", CL, 26150, -8760, 1.55, False, mat("depth", haze=.36), name="Edge")
for k, (x, y, s) in enumerate(((25700, -9160, .8), (26900, -9190, .9), (28000, -9190, .9))): put(f"over_{k % 3}", CL, x, y, s, bool(k % 2), mat("depth", haze=.14, wind=3.0), name="Top")
node("Falls", "ColorRect", offset_left=25020.0, offset_top=-8700.0, offset_right=26950.0, offset_bottom=-5000.0, mouse_filter=2, material=mat("falls", True, cloud='SubResource("cloud")'), z_index=2)
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 70, 10.0, -3, 18, .03, .11, "1.0, 0.95, 0.8, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 16, 11.0, 16, 30, .22, .42, "0.8, 0.75, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(300, 700)", zoom="Vector2(1.08, 1.08)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("nest", "Nest", "nest"), "nodes")
