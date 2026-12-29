"""
Places Chapter 1 and writes game/scenes/chapter1.tscn.   python3 art/studio/scene_chapter1.py

Everything is an ordinary node: flowers, lights, vines, animals and hints can be moved in the editor and the game follows.
Running this again overwrites such edits.
"""
import json, math
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json")); GOLD = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))
LAND = BOOK["land"]; W, MID, MAHUA_X, LOG_AT = 23000, 11500, 21700, 110
Z = lambda x: x + 6000 if x > 9240 else x                                           # the chase was put in at 9240: older places beyond it moved along
WALK = [(9240, 646), (10150, 640), (10790, 660), (11760, 884), (12900, 800), (13330, 700), (13574, 250), (14000, 250), (14950, 800), (15300, 826)]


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


S = Stage(["golden", "chapter1", "front"], ground, 21); R, mat, put, node = S.R, S.mat, S.put, S.node
fallers = []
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


vault = lambda c: 15700 < c < 17950


def walk(c):
    """Height of the way she takes, also across boughs and chasms."""
    if 4750 < c < 7150: return 560
    if 7150 <= c < 7660: return 118
    if 17990 < c < 19320: return 640
    if 9240 < c < 15300: return next(b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WALK, WALK[1:]) if a <= c <= e)
    return backdrop(c)

# ------------------------------------------------------------------ what she sees from the crest: the wood going grey, and far off the bare Mahua. Set out for an eye at LOOK
LOOK = (7420, -90)
for name, d, rows in (("ViewFar", .93, ((190, .30, .66, 1), (290, .36, .52, 0))), ("ViewNear", .80, ((430, .62, .30, 1), (610, .85, .12, 0)))):
    node(name, "Node2D", metadata__depth=d); X = lambda x: x - (LOOK[0] - MID) * d; Y = lambda y: y - (LOOK[1] - 1080) * d * .55; view = lambda haze: mat("view", False, dying="true", wave=7750.0, haze=haze)
    if name == "ViewFar":
        for n in ("mahua_wood", "mahua_leaves_dry"): node("Mahua", "Sprite2D", name, position=f"Vector2({X(8010):.0f}, {Y(215):.0f})", scale="Vector2(0.3, 0.3)", texture=S.tex(n), centered="false", offset="Vector2(-858, -1373)", material=view(.44))
    for y, s, haze, k in rows:
        for i in range(-1, math.ceil(4600 / (2394 * s))): node("Crowns", "Sprite2D", name, position=f"Vector2({X(5000 + i * (2400 * s - 6) + k * 300):.0f}, {Y(y):.0f})", scale=f"Vector2({s}, {s})", texture=S.tex(f"crowns_{k}_0", "view"), centered="false", offset="Vector2(0, -330)", material=view(haze))
bare = lambda c: c > 7600
OPEN = lambda c, name: name != "Distance" and 7050 < c < 8250                       # from the crest she looks out over the wood
for name, d, step, kind, haze, size, foot in (("Distance", .80, 900, "_far", .84, (.36, .52), -20), ("Far", .56, 820, "_mid", .60, (.62, .76), 40), ("Near", .26, 900, "", .27, (.92, 1.06), 60)):
    L, at, up = layer(name, d); D = dict(haze=haze, sink=1.0)
    for c in spread(-300, W + 400, step * (.62 if name == "Distance" else 1), step * .26):
        if abs(c - MAHUA_X) < 900 and name == "Near": continue
        if abs(c - MAHUA_X) < 420: continue
        had = len(S.nodes)
        put(f"trunk_{R.choice('abc')}{kind or ('' if c // step % 3 == 1 else '_plain')}", L, at(c), up(c) + foot, R.uniform(*size) * (1.4 if kind and abs(c - MAHUA_X) < 2300 else 1), flip(), mat("depth", **D, **({} if kind else dict(figures=.45))))
        if 4700 < c < 7300: put(f"trunk_{R.choice('abc')}{kind or ('' if c // step % 3 == 1 else '_plain')}", L, at(c + step * .4), up(c) - 420, R.uniform(*size), flip(), mat("depth", **D))      # the high boughs: trunks continue upward
        if OPEN(c, name): del S.nodes[had:]                                      # drawn and taken away: so the luck of all that follows stays the same
    leaves = {"_far": "ab", "_mid": "abc", "": "abc"}[kind]
    for c in spread(-300, W + 400, 1000 if name != "Near" else 860, 220):
        if name == "Near" and (abs(c - MAHUA_X) < 1500 or (bare(c) and not vault(c) and R.random() < .45)): continue
        put(f"canopy_{'c' if bare(c) and 'c' in leaves and R.random() < (1.0 if c > 19500 or 9240 < c < 15000 else .7) else R.choice(leaves)}{kind}", L, at(c), up(c) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.85, 1.08), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 5.0}[kind]))
        if OPEN(c, name): S.nodes.pop()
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
    lo, hi = line[0][0], line[-1][0]; pts = [(q, max(b for a, b in line if abs(a - q) < 170) + 520) for q in [lo + (hi - lo) * i / max(2, int((hi - lo) / 90)) for i in range(max(2, int((hi - lo) / 90)) + 1)]] ; lean = lambda y, top: 90 * (y - top) / (2300 - top); l0, l1 = (lean(pts[0][1], line[0][1]) if k else 0), (lean(pts[-1][1], line[-1][1]) if k < len(LAND) - 1 else 0)
    pts = [(lo + l0, pts[0][1])] + [p for p in pts if lo + l0 < p[0] < hi - l1] + [(hi - l1, pts[-1][1]), (hi - (lean(3200, line[-1][1]) if k < len(LAND) - 1 else 0), 3200), (lo + (lean(3200, line[0][1]) if k else 0), 3200)]
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon="PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")")
for x, s, f, y in ((16120, .86, False, 60), (16800, .80, True, 70)): put("root_arch", P, x, ground(x) + y, s, f, mat("depth", haze=.05), name="RootArch")
for x, y, s in ((15560, -330, .95), (16350, -300, 1.05), (17080, -330, 1.0), (17760, -420, .95)): put("canopy_a", P, x, y, s, flip(), mat("depth", haze=.06, wind=5.0, tint="Color(0.62, 0.66, 0.6, 1)"), name="VaultCrown")
M = node("Mahua", "Node2D", P, position=f"Vector2({MAHUA_X - 858:.0f}, {ground(MAHUA_X) + 18 - GOLD['mahua_wood']['foot']:.0f})")
for n, t, m in (("Crown", "mahua_crown", mat("depth", True, haze=.08, wind=5.0)), ("Wood", "mahua_wood", mat("mahua_light", True)), ("DryLeaves", "mahua_leaves_dry", mat("depth", True, wind=5.0)), ("Leaves", "mahua_leaves", mat("depth", True, wind=6.0)), ("Flowers", "mahua_flowers", mat("depth", True, wind=9.0))): node(n, "Sprite2D", M, texture=S.tex(t), centered="false", material=m)
put("gate", P, 17800, ground(17800) + 14, 1.0, False, mat("depth"), name="Gate")
import math
turn, big = -.276, 1.06; cs, sn = math.cos(turn), math.sin(turn)                     # the bridge climbs to the higher bank; it starts at (8584, 826)
swing = lambda a, b: ((a - 14) * big * cs - (b - 74) * big * sn + 8584, (a - 14) * big * sn + (b - 74) * big * cs + 826)
put("bridge", P, *swing(360, 0), big, False, mat("grow"), turn, name="Bridge")
B = node("Bodies", "StaticBody2D")
for v, x, y in ((2, 5740, 565), (0, 6590, 492), (1, 6190, 334), (1, 7770, 484), (1, 16330, 585), (1, 18170, 730), (0, 18680, 640), (1, 18400, 432)):   # great boughs: x, y is where walking starts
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
    if (bare(x) and not vault(x) and R.random() < .4) or 3190 < x < 3890: continue
    put(k, P, x, None, R.uniform(.35, .5) if "fern" in k else R.uniform(.45, .85), flip(), soft)
for x, k, s in ((180, "fern_1", .62), (850, "fern_0", .5), (1500, "fern_0", .7), (2060, "fern_1", .55), (2380, "mushrooms_0", .55), (3130, "fern_0", .5), (3300, "mushrooms_0", .7), (3560, "fern_1", .7), (4040, "fern_1", .6), (4560, "sapling", .5), (5720, "fern_0", .7), (6300, "mushrooms_0", .7), (6760, "fern_1", .6), (8100, "sapling", .42), (15700, "mushrooms_1", .55), (16160, "mushrooms_1", .62), (16560, "mushrooms_1", .5), (17330, "mushrooms_1", .5), (19800, "fern_1", .5)): put(k, P, x, None, s, flip(), soft if "mush" not in k else mat("depth"))

# ------------------------------------------------------------------ things that answer her
V = node("Vines", "Node2D")
for t, x, top in ((0, 4880, 506), (0, 16296, 525)):
    h = BOOK[f"vine_{t}"]["size"][1]
    a = node("Vine", "Area2D", V, position=f"Vector2({x}, {top})", metadata__side=1.0, metadata__ledge="true"); put(f"vine_{t}", a, 0, 0, 1.0, False, mat("depth", wind=3.0, anchor=0.0), name="Picture")
    node("Shape", "CollisionShape2D", a, position=f"Vector2(0, {h / 2:.0f})", shape=S.box(70, h))
C = node("Lights", "Node2D")
for x in (2390, 5130, 7345, 9420, 15400, 17240, 19480):
    c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((640, 1210), (1440, 1100), (2690, 1090), (3010, 900), (3370, 860), (3540, 700), (3720, 860), (4700, 620), (4760, 420), (5420, 440), (5650, 420), (6060, 430), (6480, 360), (6790, 330), (7050, 190), (6300, 1130), (7900, 560), (8930, 600),
             (10310, 400), (10470, 370), (10630, 420), (12080, 700), (12580, 640), (13470, 330), (14250, 90), (14470, 60), (14700, 210),
             (15900, 830), (16480, 450), (16980, 820), (17620, 640), (18085, 590), (18590, 510), (19160, 400), (20300, 590), (5650, 940), (5650, 760), (6530, 860), (6530, 680), (7100, 700), (7100, 420)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((6290, 190), (7900, 330), (18510, 290)): put("feather", Q, x, y, .66, name="Feather")
D = node("Deer", "Node2D")
for x, way in ((2050, "\"steps\""), (8060, "\"leap\"")): node("Deer", "Sprite2D", D, position=f"Vector2({x}, {ground(x) + 3:.0f})", texture=S.tex("deer"), hframes=3, vframes=3, centered="false", offset="Vector2(-180, -272)", script=S.script("deer"), metadata__way=way)
G = node("Birds", "Node2D")
for x, y in ((3080, None), (4300, None), (5900, 556), (6700, 486), (6250, 330), (7840, 480), (18300, 722), (18840, 632), (19000, 640), (20650, None), (9620, None), (9760, None), (9850, None)): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {(ground(x) if y is None else y) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
A = node("Pattern", "Node2D", position=f"Vector2(8330, {ground(8330) + 14:.0f})"); put("pattern_asleep", A, 0, 0, .74, False, mat("depth"), name="Asleep"); put("pattern_awake", A, 0, 0, .74, name="Awake", modulate="Color(1, 1, 1, 0)")
Z = node("SeedLamps", "Node2D")
for n, x, light, s in (("First", 16560, 455, .52), ("Second", 17420, 640, .52), ("FirstEcho", 17722, 420, .30), ("SecondEcho", 17888, 420, .30)): put("seed_lamp", Z, x, light - 474 * s, s, False, mat("depth", True, wind=8.0, anchor=0.0, tint="Color(0.3, 0.34, 0.32, 1)"), name=n)
T = node("Stone", "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2(16700, {ground(16700) - 60:.0f})", floor_snap_length=12.0); put("stone", T, 0, 60, 1.0, False, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", T, shape=S.box(120, 116), position="Vector2(0, 2)")
node("GateBody", "StaticBody2D", position=f"Vector2(17800, {ground(17800) - 260:.0f})"); node("Shape", "CollisionShape2D", "GateBody", shape=S.box(130, 560))
node("BridgeBody", "StaticBody2D"); br = [(8520, 852)] + [swing(a, b) for a, b in BOOK["bridge"]["walk"][1:-1]] + [(9330, 672)]; S.solid("Shape", "BridgeBody", br + [(a, b + 24) for a, b in br[::-1]], True); S.nodes[-1] += "disabled = true\n"
H = node("Hints", "Node2D")
for x, t, r in ((330, "move", 330), (2440, "jump", 170), (3040, "glide", 190), (5480, "glide", 120), (16260, "climb", 110), (16560, "push", 130), (6060, "push", 150)): node("Hint", "Marker2D", H, position=f"Vector2({x}, {ground(x):.0f})", metadata__text=f'&"{t}"', metadata__reach=float(r))
U = node("Springs", "Node2D")
for x, h, s in ((3790, 520, .62), (4700, 640, .74), (13480, 610, .72)):       # great mushrooms: where, how high they throw her
    put("spring", U, x, ground(x) + 8, s, flip(), mat("depth"), name="Spring", script=S.script("spring"), metadata__height=float(h))
N = node("Mouths", "Node2D")                                                        # the hollow under the high boughs has one breath and three mouths (chapter1.gd)
for x in (5650, 6530, 7100): put("mouth", N, x, ground(x) + 6, .62 if x == 7100 else .70, False, mat("depth"), name="Mouth")
for n, x, y in (("StoneLow", 6060, ground(6060)), ("StoneHigh", 6850, 486)):
    a = node(n, "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2({x}, {y - 60:.0f})", floor_snap_length=12.0, only=-1.0); put("stone", a, 0, 60, 1.0, x == 6850, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", a, shape=S.box(120, 116), position="Vector2(0, 2)")
O = node("WarmAir", "Node2D")
for x, y0, y1, w in ((3480, 640, 1410, 230), (7100, -40, 1300, 150), (10470, 330, 1000, 220), (14450, 60, 980, 260), (19170, 330, 1100, 190), (5650, 400, 1300, 150), (6530, 250, 1300, 170)):
    a = node("Draft", "Area2D", O, position=f"Vector2({x}, {(y0 + y1) / 2:.0f})", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(w, y1 - y0))
    S.rect("Threads", a, -w * .65, (y0 - y1) / 2 - 60, w * 1.3, y1 - y0 + 60, mat("warm_air", cloud='SubResource("cloud")'))
K = node("ScarfStone", "Node2D", position=f"Vector2(2235, {ground(2235) + 12:.0f})"); put("scarf_asleep", K, 0, 0, .72, False, mat("depth"), name="Asleep"); put("scarf_awake", K, 0, 0, .72, name="Awake", modulate="Color(1, 1, 1, 0)")
J = node("Dying", "Node2D")                                                        # what falls in the chase
for x, y in ((11930, 830), (12420, 770)):
    w = BOOK["platform_1"]["walk"][2]; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x + w / 2:.0f}, {y})", script=S.script("crumble"), metadata__half=w / 2.0)
    S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["crumble"]]\n', 1); put("platform_1", a, -10, -60, 1.0, False, mat("depth", tint="Color(0.78, 0.74, 0.70, 1)"), name="Picture")
    h = w / 2; S.solid("Shape", a, [(-h, 6), (-h + 40, 0), (0, -9), (h - 60, 4), (h - 20, 14), (h - 20, 30), (-h, 26)], True)
for x, k, s, way in ((9720, "a", .74, 1), (10060, "c", .66, -1), (10960, "b", .78, 1), (11480, "a", .70, 1), (13070, "c", .62, -1), (13700, "b", .98, 1), (15060, "a", .95, -1)):
    put("trunk_" + k, "Path", x, ground(x) + 40, s, flip(), mat("depth", haze=.12, tint="Color(0.80, 0.76, 0.72, 1)"), name="Dying", metadata__way=float(way), z_index=0)
    S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["topple"]]\n', 1); fallers.append(S.nodes.pop())
S.folk([(500, 9400), (9500, 12000), (17300, 20900)], ["langur", "slab_0", "tortoise", "peacock", "stag", "slab_1", "fawn"], ["parrot", "finch"], (1, 2, 2, 0), 7, avoid=(2620, 17925, 5650, 5850, 6060, 6530, 6850, 7100))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(300, {ground(300):.0f})")

# ------------------------------------------------------------------ in front of her
first = next(i for i, n in enumerate(S.nodes) if 'parent="Path"' in n and 'type="Sprite2D"' in n); S.nodes[first:first] = fallers
L, at, up = layer("Front", -.32)
dark = lambda b=2.0, w=6.0, an=1.0: mat("depth", wind=w, anchor=an, tint="Color(0.075, 0.105, 0.075, 1)")
deck = lambda c: "roots" if 15500 < c < 17950 else ("twigs" if c > 7500 else "bough")         # leaves over the golden wood, bare twigs over the grove, roots under the vault
for c in spread(100, W, 1350, 200):
    if abs(c - MAHUA_X) < 1500 or 12300 < c < 15300 or 2900 < c < 4300: continue
    had = len(S.nodes)
    if deck(c) != "bough": k = deck(c); put(f"{k}_{R.randrange(2)}", L, at(c), walk(c) + (walk(c) - 230 - 1080) * .32 * .55 - (1130 if 9240 < c < 15300 else 960) + (-40 if k == "roots" else -190), R.uniform(.95, 1.15), flip(), dark(1.5, 3.0 if k == "roots" else 5.0, 0.0)); S.nodes[had:] = [] if 6750 < c < 8000 else S.nodes[had:]; continue
    here = walk(c)                                                                  # leaves hang above where she really walks
    put("bough_soft", L, at(c), here + (here - 230 - 1080) * .32 * .55 - (1130 if 9240 < c < 15300 else 960) + R.uniform(-50, 20), R.uniform(.85, 1.0), flip(), dark(1.5, 7.0, 0.0), R.uniform(-.05, .05))
    if 6750 < c < 8000: S.nodes.pop()
for c in spread(200, W, 1250, 260):
    if abs(backdrop(c) - ground(c, 0)) > 130 or 8200 < c < 15200 or 17700 < c < 19500 or abs(c - MAHUA_X) < 1500: continue
    if bare(c): put(f"dry_{R.randrange(2)}", L, at(c), up(c) + 560, R.uniform(.9, 1.2), flip(), dark(2.0, 9.0)); continue
    put(R.choice(["bush_0", "fern_0", "tuft_0", "tuft_1"]) + "_soft", L, at(c), up(c) + 545, R.uniform(1.4, 1.9), flip(), dark())

# ------------------------------------------------------------------ light and air
S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -3, 20, .04, .16, "1.6, 1.15, 0.5, 0.75"); S.dust("FallingLeaves", 0, -300, 1300, 260, 14, 11.0, 16, 34, .26, .46, "1, 0.86, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.dust("Embers", 16500, 780, 1200, 420, 70, 8.0, -7, 14, .05, .20, "1.9, 0.95, 0.32, 0.9", sway=10)
S.dust("DryFall", MAHUA_X, 160, 620, 120, 12, 9.0, 15, 26, .30, .50, "0.86, 0.46, 0.30, 1", S.tex("leaf"), 80, False, 12)         # the bare tree still lets go of a leaf now and then
S.dust("Remembered", MAHUA_X, 40, 640, 170, 90, 5.5, 34, 22, .42, .78, "1.9, 1.5, 0.8, 1", S.tex("petal"), 90, True, 18, emitting="false", one_shot="true", explosiveness=0.25)     # flowers that are only a memory: gone before they reach the ground
S.dust("Petal", MAHUA_X - 160, 60, 60, 10, 3, 9.0, 13, 12, .3, .4, "1.15, 1.05, 0.82, 1", S.tex("petal"), 100, False, 8, emitting="false", one_shot="true")
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.06\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 1100)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette"))
node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter1", "Chapter1", "chapter1"), "nodes")
