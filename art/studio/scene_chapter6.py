"""Places Chapter 6 and writes game/scenes/chapter6.tscn.    python3 art/studio/scene_chapter6.py    (discards changes made by hand in Godot)"""
import json, re
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE, FIVE, GOLD = J_("chapter6"), J_("chapter1"), J_("chapter5"), J_("golden"); LAND = BOOK["land"]; W, MID = 15000, 7000


def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: 900
S = Stage(["golden", "chapter1", "chapter6"], ground, 31); S.where.update({k: "chapter6" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'; D = lambda **k: mat("depth", toned=1.0, **k)
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "platform_0", "platform_1")}); S.book.update({k: v for k, v in ONE.items() if k in S.where and S.where[k] == "chapter1"})
S.where.update({k: "chapter5" for k in ("cube", "slab_then", "slab_now")}); S.book.update({k: FIVE[k] for k in ("cube", "slab_then", "slab_now")}); S.where["sprouts"] = "bloom"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))
S.forest(W, MID, way, bare=lambda c: .5, dark=lambda c: True, clear=lambda c: c > 3500)
# the forest ends at the great tree: from there on only its own walls stand behind her, however high she climbs
S.nodes[:] = [n for n in S.nodes if not (re.search(r'parent="(Distance|Far|Near)"', n) and (m := re.search(r"^position = Vector2\(([-\d.]+)", n, re.M)) and float(m.group(1)) > dict(Distance=2300, Far=2900, Near=3500)[re.search(r'parent="(\w+)"', n).group(1)])]
# the sky over the crown: banks of cloud in dry brush. The hour colours them: blue-grey before the sun, gold after
S.where.update({f"cloud_{i}": "chapter6" for i in range(3)}); S.book.update({f"cloud_{i}": BOOK[f"cloud_{i}"] for i in range(3)}); L, at = S.layer("Clouds", .94, MID); lift = lambda y: y - (y - 1080) * .94 * .55
for i, (cx, y, s, h_) in enumerate(((13300, -3060, 1.5, .36), (14100, -3330, 1.2, .32), (13000, -3560, 1.3, .30), (14300, -3880, 1.5, .34), (13450, -4130, 1.1, .38), (12900, -4350, 1.3, .42))): put(f"cloud_{i % 3}", L, at(cx) + (cx - 13700) * 1.4, lift(y), s, i % 2 == 1, mat("depth", haze=h_, opacity=.85))
# the land seen from the crown, when the day comes: mountains, three rows of forest, and between them every place she came through. Set out for an eye at LOOK
LOOK = (11150, -3560); FAR = json.load(open(f"{ROOT}/game/assets/environment/ridge/pieces.json")); VW = lambda **k: mat("view", True, **k)
def plane(name, d): L, at = S.layer(name, d, MID); return L, (lambda x: x - (LOOK[0] - MID) * d), (lambda y: y - (LOOK[1] - 1080) * d * .55)
def row(L, X, Y, k, y, s, haze):
    for f in (0, 1):
        for i in range(int(12500 / (2400 * s)) + 1): node("Flowering" if f else "Crowns", "Sprite2D", L, position=f"Vector2({X(7600 + i * (2400 * s - 6) + k * 700 - 900):.0f}, {Y(y):.0f})", scale=f"Vector2({s}, {s})", texture=S.tex(f"crowns_{k}_{f}", "view"), centered="false", material=VW(haze=haze, blossom="true" if f else "false"))
def spot_(L, X, Y, n, x, y, s): node(n.capitalize(), "Sprite2D", L, position=f"Vector2({X(x) - 320 * s:.0f}, {Y(y) - 420 * s:.0f})", scale=f"Vector2({s}, {s})", texture=S.tex(n, "view"), centered="false", material=VW(haze=.06))
L, X, Y = plane("ViewFar", .60)
for i in range(5): node("Range", "Sprite2D", L, position=f"Vector2({X(7300 + i * 2394):.0f}, {Y(-4010):.0f})", texture=S.tex("range_0", "ridge"), centered="false", material=VW(haze=.55))
row(L, X, Y, 1, -3660, .62, .42)
L, X, Y = plane("ViewMiddle", .42)
for n, x, y, s in (("river", 10400, -3330, 1.05), ("night", 11390, -3370, .86), ("home", 9640, -3390, .98)): spot_(L, X, Y, n, x, y, s)
row(L, X, Y, 0, -3500, .80, .24)
L, X, Y = plane("ViewNear", .26)
for n, x, y, s in (("lamps", 9960, -3080, 1.0), ("bamboo", 10930, -3110, 1.0), ("wall", 11760, -3090, .86), ("well", 12270, -2985, .84)): spot_(L, X, Y, n, x, y, s)
row(L, X, Y, 1, -3270, 1.0, .10)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
# the inside of the great tree: its living walls, near and far, from the hall of the heart up to the crown
for x, top in [(x, top) for top in (-820, -2560) for x in range(3700, 12000, 640)]: put(f"inner_{x // 640 % 2}", P, x, top + (x * 7) % 160, 1.62, flip(), D(haze=.46, sink=1.0, crest=1.0), name="Hall")
for x, big in ((3560, .86), (7560, .86), (10210, .70), (11350, .86)): put("root_arch", P, x, ground(x) + 80, big, flip(), D(haze=.20, crest=1.0), name="Arch")
# each stretch of wall melts into the one above it: tops and feet fade over the same 420 pixels
RISE = (-470, -1550, -2630, -3270)
for i, top in enumerate(RISE):
    for x in (12380, 13090, 13800): put(f"inner_{(i + x // 700) % 2}", P, x, top + (x % 90), 1.0, (i + x // 700) % 2 == 0, D(haze=.30, crest=1.0, sink=float(i > 0)), name="Wall")
for i, top in enumerate(RISE):
    for x, f in ((11780, False), (14420, True)): put(f"inner_{i % 2}", P, x, top - 20, 1.0, f, D(haze=.05, tint="Color(0.55, 0.55, 0.55, 1)", crest=1.0, sink=float(i > 0)), name="Side")
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; q = max(6, int((hi - lo) / 20)); low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 330; top = [(lo + (hi - lo) * i / q, low(lo + (hi - lo) * i / q)) for i in range(q + 1)]
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly(top + [(hi - (90 if k < len(LAND) - 1 else 0), 3000), (lo + (90 if k else 0), 3000)]))
for x, k, s in ((260, "a", 1.0), (900, "c", .9), (1700, "b", 1.0), (2500, "c", 1.15), (3300, "a", 1.1)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), D(haze=.07))
M = node("Mahua", "Node2D", P, position=f"Vector2({13560 - 858 * 1.35:.0f}, {-3330 - GOLD['mahua_wood']['foot'] * 1.35:.0f})", scale="Vector2(1.35, 1.35)")
for n, t, m in (("Crown", "mahua_crown", mat("depth", True, haze=.08, wind=5.0)), ("Wood", "mahua_wood", mat("mahua_light", True)), ("DryLeaves", "mahua_leaves_dry", mat("depth", True, wind=5.0)), ("Leaves", "mahua_leaves", mat("depth", True, wind=6.0)), ("Flowers", "mahua_flowers", mat("depth", True, wind=9.0))): node(n, "Sprite2D", M, texture=S.tex(t), centered="false", material=m)
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
put("limb", P, 13760, -3420, 1.0, False, D(), name="Limb"); S.nodes[-1] = re.sub(r"offset = Vector2\([^)]*\)", "offset = Vector2(-1300, -62)", S.nodes[-1])
B = node("Bodies", "StaticBody2D")
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0] - 60, 2300), (line[0][0] + 60, 2300)])
S.solid("Limb", B, [(12490, -3312), (12560, -3340), (12640, -3372), (12740, -3400), (13000, -3420), (14900, -3426), (14900, -3396), (13000, -3390), (12740, -3370), (12490, -3286)], True)
S.solid("LeftWall", B, [(12000, 190), (12110, 190), (12110, -3150), (12000, -3150)]); S.solid("RightWall", B, [(14080, 1200), (14200, 1200), (14200, -3390), (14080, -3390)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(14820, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < 12000:
    q = x + R.uniform(-44, 44); x += 84 if x < 3800 else 170; y = ground(q)
    if y is None or abs(ground(q + 40, y) - ground(q - 40, y)) > 60: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .85), flip(), soft)


# ------------------------------------------------------------------ shelves of living wood, and what is there only then or only now
def perch(x, y, k, right):
    v = BOOK[f"perch_{k}"]; h = v["half"]; put(f"perch_{k}", P, x, y, 1.0, right, D(), name="Perch"); S.nodes[-1] = re.sub(r"offset = Vector2\([^)]*\)", f"offset = Vector2({-v['size'][0] / 2:.0f}, -{v['top']})", S.nodes[-1]); S.solid("Perch", B, [(x - h, y + 6), (x - h * .4, y), (x + h * .5, y), (x + h, y + 6), (x + h, y + 24), (x - h, y + 24)], True)


T = node("Times", "Node2D")
def slab(x, y, then): a = node("Slab", "StaticBody2D", T, position=f"Vector2({x}, {y})", script=S.script("then"), metadata__then="true" if then else "false"); node("Art", "Sprite2D", a, texture=S.tex("slab_then" if then else "slab_now"), centered="false", offset="Vector2(-200, -28)", material=D()); node("Shape", "CollisionShape2D", a, position="Vector2(0, 12)", shape=S.box(352, 24), one_way_collision="true")
perch(5000, -250, 0, False); perch(7000, 100, 0, True); perch(8860, -110, 0, False)
slab(8620, 625, 1); slab(9090, 210, 0)
for x, y, k, r in ((12640, 560, 0, 0), (13240, 240, 0, 1), (12640, -80, 0, 0), (13240, -1010, 0, 1), (12800, -1310, 1, 0), (13000, -2230, 1, 0), (13330, -3070, 1, 1)): perch(x, y, k, bool(r))
for x, y, t in ((13230, -390, 1), (12680, -700, 0), (13460, -2500, 1), (12960, -2790, 0)): slab(x, y, t)

# the hollow root before the heart: a seed of light rides the tree's breath inside it. Boughs that are only there in its light; two that always are; and the knot
perch(10560, 60, 0, True); perch(9990, -470, 0, False)
Z = node("Hollow", "Node2D", position="Vector2(9800, -560)"); S.where["seed_0"] = S.where["seed_1"] = "chapter6"
node("Back", "Sprite2D", Z, texture=S.tex("pipe_0"), centered="false", offset="Vector2(-160, 0)", material=D(crest=1.0)); S.rect("Threads", Z, -90, 40, 180, 1400, mat("warm_air", cloud=CLOUD)); node("Seed", "Sprite2D", Z, position="Vector2(0, 1390)", texture=S.tex("seed_0"), modulate="Color(0.34, 0.34, 0.38, 1)"); node("Front", "Sprite2D", Z, texture=S.tex("pipe_1"), centered="false", offset="Vector2(-160, 0)", material=D(crest=1.0)); node("Knot", "Sprite2D", Z, position="Vector2(0, 860)", texture=S.tex("knot"), material=D())
J = node("Boughs", "Node2D")
for x, y in ((9990, 620), (10230, 330), (10100, -210)):
    v = 1; w = ONE["platform_1"]["walk"][2]; h = w / 2 - 10; pw = ONE["platform_1"]["size"][0]; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x}, {y})", script=S.script("light_bough"), metadata__half=float(h))
    node("Wood", "Sprite2D", a, texture=S.tex("platform_1"), centered="false", offset=f"Vector2({-pw / 2:.0f}, -62)", material=D()); node("Dots", "Sprite2D", a, texture=S.tex("bough_1", "chapter4"), centered="false", offset=f"Vector2({-pw / 2 - 20:.0f}, -82)", material='SubResource("add")')
    S.solid("Shape", a, [(-h, 8), (-h + 40, 0), (0, -8), (h - 40, 2), (h, 12), (h, 28), (-h, 24)], True)

# the balance
Q = node("Balance", "Node2D", position="Vector2(6650, 200)", script=S.script("balance"), metadata__reach=190.0, metadata__level=510.0)
for n in ("RopeL", "RopeR"): node(n, "Line2D", Q, width=5.0, default_color="Color(0.30, 0.25, 0.20, 1)")
for n, x in (("Left", -350), ("Right", 350)): a = node(n, "AnimatableBody2D", Q, position=f"Vector2({x}, 490)", sync_to_physics="false"); node("Art", "Sprite2D", a, texture=S.tex("pan"), centered="false", offset="Vector2(-180, -22)", material=D()); node("Shape", "CollisionShape2D", a, position="Vector2(0, 14)", shape=S.box(300, 28), one_way_collision="true")
node("Beam", "Sprite2D", Q, texture=S.tex("beam"), offset="Vector2(0, 14)", scale="Vector2(0.78, 0.9)", material=D())
c = node("Cube", "CharacterBody2D", position="Vector2(5920, 895)", script=S.script("push_stone"), lost_below=1500.0); node("Art", "Sprite2D", c, texture=S.tex("cube"), centered="false", offset="Vector2(-95, -174)", material=D()); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))

A = node("WarmAir", "Node2D")
for x in (4150, 4720, 5290, 10560): a = node("Draft", "Area2D", A, position=f"Vector2({x}, 320)", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(230, 1500)); S.rect("Threads", a, -150, -810, 300, 1560, mat("warm_air", cloud=CLOUD))
H = node("Heart", "Node2D", position="Vector2(10800, 470)"); node("Asleep", "Sprite2D", H, texture=S.tex("heart_asleep"), material=D()); node("Awake", "Sprite2D", H, texture=S.tex("heart_awake"), modulate="Color(1, 1, 1, 0)")
K = node("Bark", "StaticBody2D", position="Vector2(12060, 900)"); node("Art", "Sprite2D", K, texture=S.tex("inner_1"), centered="false", offset="Vector2(-350, -1480)", scale="Vector2(0.42, 0.80)", material=D(crest=1.0)); node("Shape", "CollisionShape2D", K, position="Vector2(0, -360)", shape=S.box(110, 740))
U = node("Buds", "Node2D")
for n, x, y in (("Breath", 5000, -330), ("Weight", 6960, 20), ("Memory", 8860, -190), ("Day", 14250, -3500)): node(n, "Sprite2D", U, position=f"Vector2({x}, {y})", texture=S.tex("sprouts"), hframes=8, frame=7, offset="Vector2(0, -10)", scale="Vector2(0.9, 0.9)", modulate="Color(0.30, 0.28, 0.27, 1)")

node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x, y in ((420, None), (3560, None), (5700, None), (8080, None), (11700, None), (12800, -1306), (12860, -3416)): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {(ground(x) if y is None else y) + 5:.0f})"); put("crook", c, 0, 0, .8, False, D(), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((800, 760), (1400, 740), (2000, 740), (2700, 750), (3200, 750), (4150, 500), (4150, 100), (4720, 300), (4720, -100), (5290, 400), (5290, 0), (6300, 700), (7000, 330), (7500, 750), (8500, 1300), (8860, 1200), (9200, 1300), (8620, 470), (9090, 60), (10230, 190), (10100, -350), (11400, 750), (12640, 420), (13240, 100), (12640, -220), (13230, -530), (12680, -840), (13240, -1150), (12420, -1700), (12420, -2050), (13460, -2640), (12960, -2930), (13280, -3210), (13300, -3560), (13800, -3560)): put("flower", F, x, y, .62, name="Flower")
V = node("Feathers", "Node2D")
for x, y in ((4150, -620), (8860, 1380), (13950, -1500)): put("feather", V, x, y, .66, name="Feather")
node("Foes", "Node2D"); node("Hints", "Node2D")
a = node("Draft", "Area2D", ".", position="Vector2(12430, -1800)", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(250, 960)); S.rect("Threads", a, -160, -520, 320, 1040, mat("warm_air", cloud=CLOUD))
node("Waters", "Node2D"); node("Pool", "Node2D", "Waters", position="Vector2(8258, 905)", script=S.script("water"), size="Vector2(1186, 600)", life=.9, mirror=.4, murk=.0009)
S.folk([(150, 3700), (8300, 8800), (9800, 12000)], ["slab_0", "fawn", "pots", "langur"], ["owl", "finch"], (1, 2), 42)
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(240, {ground(240):.0f})")
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Petals", 13700, -4100, 1500, 60, 110, 9.0, 13, 26, .3, .5, "1.15, 1.05, 0.82, 1", S.tex("petal"), 100, False, 10, emitting="false")
S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -5, 18, .03, .12, "1.3, 0.95, 0.55, 0.7"); S.dust("FallingLeaves", 0, -300, 1300, 260, 6, 11.0, 16, 30, .22, .42, "0.8, 0.75, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 500)", zoom="Vector2(1.08, 1.08)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter6", "Chapter6", "chapter6"), "nodes")
