"""
Places Chapter 1 and writes game/scenes/chapter1.tscn.   python3 art/studio/scene_chapter1.py

Everything is an ordinary node: flowers, lights, vines, animals and hints can be moved in the editor and the game follows.
Running this again overwrites such edits.
"""
import json
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json")); GOLD = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))
LAND = BOOK["land"]; W, MID, MAHUA_X, LOG_AT = 17000, 8500, 15700, 110


def ground(x, gap=1300):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


def backdrop(x):
    """Ground as the background sees it: chasms and walls smoothed away."""
    ys = [ground(x + o, None) for o in range(-700, 701, 100)]; ys = [y for y in ys if y is not None]
    return sum(ys) / len(ys) if ys else 1000


S = Stage(["golden", "chapter1"], ground, 21); R, mat, put, node = S.R, S.mat, S.put, S.node
flip = lambda: R.random() < .5


def spread(a, b, step, wob):
    x = a
    while x < b: yield x + R.uniform(-wob, wob); x += step


node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))


def layer(name, d):
    node(name, "Node2D", metadata__depth=d)
    at = lambda c: c * (1 - d) + MID * d                                            # where to put a thing seen when the camera is at c
    up = lambda c: backdrop(c) - (backdrop(c) - 230 - 1080) * d * .55                # and how high the ground looks there
    return name, at, up


vault = lambda c: 9700 < c < 11950
bare = lambda c: c > 7600
for name, d, step, kind, haze, size, foot in (("Distance", .80, 900, "_far", .84, (.36, .52), -20), ("Far", .56, 820, "_mid", .60, (.62, .76), 40), ("Near", .26, 900, "", .27, (.92, 1.06), 60)):
    L, at, up = layer(name, d); D = dict(haze=haze, sink=1.0)
    for c in spread(-300, W + 400, step * (.62 if name == "Distance" else 1), step * .26):
        if abs(c - MAHUA_X) < 900 and name == "Near": continue
        if abs(c - MAHUA_X) < 420: continue
        put(f"trunk_{R.choice('abc')}{kind}", L, at(c), up(c) + foot, R.uniform(*size) * (1.4 if kind and abs(c - MAHUA_X) < 2300 else 1), flip(), mat("depth", **D))
        if 4700 < c < 7300: put(f"trunk_{R.choice('abc')}{kind}", L, at(c + step * .4), up(c) - 420, R.uniform(*size), flip(), mat("depth", **D))      # the high boughs: trunks continue upward
    leaves = {"_far": "ab", "_mid": "abc", "": "abc"}[kind]
    for c in spread(-300, W + 400, 1000 if name != "Near" else 860, 220):
        if name == "Near" and (abs(c - MAHUA_X) < 1500 or (bare(c) and not vault(c) and R.random() < .45)): continue
        put(f"canopy_{'c' if bare(c) and 'c' in leaves and R.random() < (1.0 if c > 13500 else .7) else R.choice(leaves)}{kind}", L, at(c), up(c) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.85, 1.08), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 5.0}[kind]))
    bush = {"_far": ["bush_0"], "_mid": ["bush_0", "bush_1", "fern_0"], "": ["bush_0", "bush_1", "fern_0", "fern_1", "sapling"]}[kind]
    for c in spread(-300, W + 400, 520 if name != "Near" else 330, 110):
        if name == "Near" and (abs(c - MAHUA_X) < 620 or ground(c, None) is None): continue
        put(R.choice(bush) + kind, L, at(c), (up(c) + foot + R.uniform(-8, 26)) if name != "Near" else up(c) + R.uniform(18, 50), R.uniform(1.0, 1.45) if kind else R.uniform(.8, 1.15), flip(), mat("depth", haze=haze, **(dict(wind=5.0) if not kind else dict(sink=1.0))))
    for c in range(0, W, 2400):
        x0, x1 = at(c - 300), at(c + 2700); y = up(c + 1200)
        S.rect("Mist", L, x0 - 700, y - {"_far": 430, "_mid": 370, "": 230}[kind], x1 - x0 + 1400, {"_far": 900, "_mid": 800, "": 620}[kind], mat("mist", strength={"_far": .75, "_mid": .70, "": .42}[kind], cloud='SubResource("cloud")'))
        if not vault(c + 1200): S.rect("Rays", L, x0, y - 1420, x1 - x0, 1560, mat("rays", strength=(.9 if name != "Near" else .7) * (.6 if bare(c + 1200) else 1), count=float(5 + c // 2400 % 3), seed=float(c % 97)))

# ------------------------------------------------------------------ the plane she walks on
P = node("Path", "Node2D", metadata__depth=0.0)
for k, line in enumerate(LAND):                                                     # dark earth below the painted tiles
    pts = [(a, b + 520) for a, b in line[::4] + line[-1:]] + [(line[-1][0] - (90 if k < 2 else 0), 3200), (line[0][0] + (90 if k else 0), 3200)]
    node("Deep", "Polygon2D", P, color="Color(0.012, 0.02, 0.016, 1)", polygon="PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")")
for x, s, f, y in ((10120, .86, False, 60), (10800, .80, True, 70)): put("root_arch", P, x, ground(x) + y, s, f, mat("depth", haze=.05), name="RootArch")
for x, y, s in ((9560, -330, .95), (10350, -300, 1.05), (11080, -330, 1.0), (11760, -420, .95)): put("canopy_a", P, x, y, s, flip(), mat("depth", haze=.06, wind=5.0, tint="Color(0.62, 0.66, 0.6, 1)"), name="VaultCrown")
M = node("Mahua", "Node2D", P, position=f"Vector2({MAHUA_X - 858:.0f}, {ground(MAHUA_X) + 18 - GOLD['mahua_wood']['foot']:.0f})")
for n, t, m in (("Crown", "mahua_crown", mat("depth", True, haze=.08, wind=5.0)), ("Wood", "mahua_wood", mat("mahua_light", True)), ("DryLeaves", "mahua_leaves_dry", mat("depth", True, wind=5.0)), ("Leaves", "mahua_leaves", mat("depth", True, wind=6.0)), ("Flowers", "mahua_flowers", mat("depth", True, wind=9.0))): node(n, "Sprite2D", M, texture=S.tex(t), centered="false", material=m)
put("gate", P, 11800, ground(11800) + 14, 1.0, False, mat("depth"), name="Gate")
put("bridge", P, 8930, 752, 1.0, False, mat("grow"), name="Bridge")
B = node("Bodies", "StaticBody2D")
for v, x, y in ((2, 5740, 565), (1, 6590, 492), (1, 6190, 334), (1, 7770, 484), (1, 10330, 585), (1, 12170, 730), (0, 12680, 640), (1, 12400, 432)):   # great boughs: x, y is where walking starts
    w = BOOK[f"platform_{v}"]["walk"][2]; put(f"platform_{v}", P, x - 90 + (w + 160) / 2, y - 60, 1.0, False, mat("depth"), name="Bough")
    S.solid("Bough", B, [(x, y + 6), (x + 40, y), (x + w / 2, y - 9), (x + w - 60, y + 4), (x + w - 20, y + 14), (x + w - 20, y + 30), (x, y + 26)], True)
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
node("FallenLog", "Sprite2D", P, position=f"Vector2({GOLD['fallen_log']['at'][0] + LOG_AT}, {GOLD['fallen_log']['at'][1]})", texture=S.tex("fallen_log"), centered="false", material=mat("depth"))
log = [(a + LOG_AT, b) for a, b in GOLD["lines"]["log"]]
S.solid("Log", B, log + [(a, b + 24) for a, b in log[::-1]], True)
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0], 2300), (line[0][0], 2300)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position=f"Vector2({W - 500}, 0)", rotation=-1.5707964, shape='SubResource("wall")')

soft = mat("depth", wind=6.0, bend=26.0)
for x in spread(60, W, 104, 42):
    y = ground(x, None)
    if y is None or abs(ground(x + 40, 0) - ground(x - 40, 0)) > 60 or (920 < x < 1950 and R.random() < .6): continue
    k = R.choice(["tuft_1", "fern_0", "tuft_1"]) if vault(x) else R.choice(["tuft_2", "tuft_1", "tuft_2"] if bare(x) else ["tuft_0", "tuft_1", "tuft_0", "tuft_2"])
    if bare(x) and not vault(x) and R.random() < .4: continue
    put(k, P, x, None, R.uniform(.35, .5) if "fern" in k else R.uniform(.45, .85), flip(), soft)
for x, k, s in ((180, "fern_1", .62), (850, "fern_0", .5), (1500, "fern_0", .7), (2060, "fern_1", .55), (2380, "mushrooms_0", .55), (3150, "fern_0", .55), (3490, "mushrooms_0", .7), (4040, "fern_1", .6), (4560, "sapling", .5), (5720, "fern_0", .7), (6300, "mushrooms_0", .7), (6760, "fern_1", .6), (8100, "sapling", .42), (9700, "mushrooms_1", .55), (10160, "mushrooms_1", .62), (10560, "mushrooms_1", .5), (11330, "mushrooms_1", .5), (13800, "fern_1", .5)): put(k, P, x, None, s, flip(), soft if "mush" not in k else mat("depth"))

# ------------------------------------------------------------------ things that answer her
V = node("Vines", "Node2D")
for t, x, top in ((0, 4880, 506), (1, 7168, 586), (0, 10296, 525)):
    h = BOOK[f"vine_{t}"]["size"][1]
    a = node("Vine", "Area2D", V, position=f"Vector2({x}, {top})", metadata__side=1.0, metadata__ledge="true"); put(f"vine_{t}", a, 0, 0, 1.0, False, mat("depth", wind=3.0, anchor=0.0), name="Picture")
    node("Shape", "CollisionShape2D", a, position=f"Vector2(0, {h / 2:.0f})", shape=S.box(70, h))
C = node("Lights", "Node2D")
for x in (2330, 5130, 7430, 9400, 11240, 13480):
    c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((640, 1210), (1440, 1100), (2690, 1090), (3110, 890), (3640, 980), (4880, 840), (5420, 440), (5650, 420), (6060, 430), (6480, 360), (7070, 480), (6300, 1130), (7900, 560), (8930, 640), (9900, 830), (10480, 450), (10980, 820), (11620, 640), (12085, 590), (12590, 510), (13220, 460), (14300, 590)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((6290, 190), (7900, 330), (12510, 290)): put("feather", Q, x, y, .66, name="Feather")
D = node("Deer", "Node2D")
for x, way in ((2050, "\"steps\""), (8060, "\"leap\"")): node("Deer", "Sprite2D", D, position=f"Vector2({x}, {ground(x) + 3:.0f})", texture=S.tex("deer"), hframes=3, vframes=3, centered="false", offset="Vector2(-180, -272)", script=S.script("deer"), metadata__way=way)
G = node("Birds", "Node2D")
for x, y in ((3390, None), (4300, None), (5900, 556), (6700, 486), (6250, 330), (7840, 480), (12300, 722), (12840, 632), (13000, 640), (14650, None)): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {(ground(x) if y is None else y) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
A = node("Pattern", "Node2D", position=f"Vector2(8330, {ground(8330) + 14:.0f})"); put("pattern_asleep", A, 0, 0, .74, False, mat("depth"), name="Asleep"); put("pattern_awake", A, 0, 0, .74, name="Awake", modulate="Color(1, 1, 1, 0)")
Z = node("SeedLamps", "Node2D")
for n, x, light, s in (("First", 10560, 455, .52), ("Second", 11420, 640, .52), ("FirstEcho", 11722, 420, .30), ("SecondEcho", 11888, 420, .30)): put("seed_lamp", Z, x, light - 474 * s, s, False, mat("depth", True, wind=8.0, anchor=0.0, tint="Color(0.3, 0.34, 0.32, 1)"), name=n)
T = node("Stone", "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2(10700, {ground(10700) - 60:.0f})", floor_snap_length=12.0); put("stone", T, 0, 60, 1.0, False, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", T, shape=S.box(120, 116), position="Vector2(0, 2)")
node("GateBody", "StaticBody2D", position=f"Vector2(11800, {ground(11800) - 260:.0f})"); node("Shape", "CollisionShape2D", "GateBody", shape=S.box(130, 560))
node("BridgeBody", "StaticBody2D"); br = [(8930 - 360 + a, 752 + b) for a, b in BOOK["bridge"]["walk"]]; br = [(8520, 850)] + br[1:-1] + [(9340, 850)]; S.solid("Shape", "BridgeBody", br + [(a, b + 24) for a, b in br[::-1]], True); S.nodes[-1] += "disabled = true\n"
H = node("Hints", "Node2D")
for x, t, r in ((330, "move", 330), (2440, "jump", 170), (4830, "climb", 150), (10260, "climb", 110), (10560, "push", 130)): node("Hint", "Marker2D", H, position=f"Vector2({x}, {ground(x):.0f})", metadata__text=f'&"{t}"', metadata__reach=float(r))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(300, {ground(300):.0f})")

# ------------------------------------------------------------------ in front of her
L, at, up = layer("Front", -.32)
dark = lambda b=2.0, w=6.0, an=1.0: mat("depth", wind=w, anchor=an, tint="Color(0.075, 0.105, 0.075, 1)")
for c in spread(100, W, 1350, 200):
    if abs(c - MAHUA_X) < 1500: continue
    here = 560 if 4750 < c < 7400 else (640 if 11990 < c < 13320 else backdrop(c))      # leaves hang above where she really walks
    put("bough_soft", L, at(c), here + (here - 230 - 1080) * .32 * .55 - 960 + R.uniform(-50, 20), R.uniform(.85, 1.0), flip(), dark(1.5, 7.0, 0.0), R.uniform(-.05, .05))
for c in spread(200, W, 1250, 260):
    if abs(backdrop(c) - ground(c, 0)) > 130 or abs(c - 8900) < 700 or abs(c - 12600) < 900 or abs(c - MAHUA_X) < 1500: continue
    put(R.choice(["bush_0", "fern_0", "tuft_0", "tuft_1"]) + "_soft", L, at(c), up(c) + 545, R.uniform(1.4, 1.9), flip(), dark())

# ------------------------------------------------------------------ light and air
S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -3, 20, .04, .16, "1.6, 1.15, 0.5, 0.75"); S.dust("FallingLeaves", 0, -300, 1300, 260, 14, 11.0, 16, 34, .26, .46, "1, 0.86, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.dust("Embers", 10500, 780, 1200, 420, 70, 8.0, -7, 14, .05, .20, "1.9, 0.95, 0.32, 0.9", sway=10)
S.dust("Petal", MAHUA_X - 160, 60, 60, 10, 3, 9.0, 13, 12, .3, .4, "1.15, 1.05, 0.82, 1", S.tex("petal"), 100, False, 8, emitting="false", one_shot="true")
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.06\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 1100)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette"))
node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter1", "Chapter1", "chapter1"), "nodes")
