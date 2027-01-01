"""
Places Chapter 1 and writes game/scenes/chapter1.tscn.   python3 art/studio/scene_chapter1.py

Everything is an ordinary node: flowers, lights, vines, animals and hints can be moved in the editor and the game follows.
Running this again overwrites such edits.
"""
import json, re, random
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json")); GOLD = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))
PUT, CUT = 7168, 14000                                                                # the treetops of the chase (0.39). Everything is placed as if they were not there; what lies behind CUT is moved along at the end (push_along)
WEST = next(l for l in BOOK["land"] if l[0][0] < -3000); BOOK["land"].remove(WEST)                   # the hidden part (chapter1_west.py), put in at the very end
LAND = [[(x - PUT, y) if x > 14500 else (x, y) for x, y in l] for l in BOOK["land"]]; W, MID, MAHUA_X, LOG_AT = 23000, 11500, 21700, 110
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


S = Stage(["golden", "chapter1", "old_house", "front"], ground, 21); R, mat, put, node = S.R, S.mat, S.put, S.node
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
    if 4750 < c < 7400: return 560
    if 17990 < c < 19320: return 640
    if 9240 < c < 15300: return next(b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WALK, WALK[1:]) if a <= c <= e)
    return backdrop(c)

bare = lambda c: c > 7600
# 0.79: every stretch has its own trees, and one thing that is only there. x as the camera sees it
GROWS = ((3000, "abdha"), (7600, "dcadcab"), (15400, "gbihb"), (18000, "cef"), (19000, "gbh"), (99999, "hhgb"))
LANDMARKS = ((2560, "f", 1.50, 60), (6330, "e", 1.75, 40), (12330, "i", 1.55, 0), (19780, "g", 1.50, 150))        # where, which, how large, how deep its foot
AFAR = ((1000, 1.10, 1.45, 60),)                               # the Mahua far off, where the forest opens like a window: where the camera is then, how large, how much light is left in it, how far right of the middle
MS = 1.7                                                                            # how large the Mahua is


def tree(was, c, far=False):
    """Which tree stands here instead. Nothing else in the chapter moves for it."""
    k = next(s for to, s in GROWS if c < to); k = k[(int(abs(c)) * 2654435761 >> 7) % len(k)]
    return {"i": "b", "f": "c", "e": "d"}.get(k, k) if far else k


def in_sight(c, d, wide=400):
    """Would it stand before the far Mahua?"""
    return any(abs(c - (q + o / (1 - d))) < wide / (1 - d) for q, _, _, o in AFAR)


for name, d, step, kind, haze, size, foot in (("Distance", .80, 900, "_far", .84, (.36, .52), -20), ("Far", .56, 820, "_mid", .60, (.62, .76), 40), ("Near", .26, 900, "", .15, (.92, 1.06), 60)):
    L, at, up = layer(name, d); D = dict(haze=haze, sink=1.0)
    for c in spread(-300, W + 400, step * (.62 if name == "Distance" else 1), step * .26):
        if abs(c - MAHUA_X) < 1500 and name == "Near" or abs(c - MAHUA_X) < (900 if name == "Far" else 420): R.choice("abc"); R.uniform(*size); flip(); continue
        if in_sight(c, d, 400 if name != "Distance" else 300) or name == "Near" and any(abs(c - q) < 620 for q, *_ in LANDMARKS): R.choice("abc"); R.uniform(*size); flip(); continue
        put(f"trunk_{tree(R.choice('abc'), c, bool(kind))}{kind or ('' if c // step % 3 == 1 else '_plain')}", L, at(c), up(c) + foot + (760 if name == "Near" and S.bottomless(c) else 0), R.uniform(*size) * (1.4 if kind and abs(c - MAHUA_X) < 2300 else 1) * (1.55 if name == "Near" and S.bottomless(c) else 1), flip(), mat("depth", crest=1.0 if kind else .35, **D, **({} if kind else dict(figures=.45))))
        if 4700 < c < 7300: put(f"trunk_{tree(R.choice('abc'), c + 99, bool(kind))}{kind or ('' if c // step % 3 == 1 else '_plain')}", L, at(c + step * .4), up(c) - 420, R.uniform(*size), flip(), mat("depth", **D))      # the high boughs: trunks continue upward
    if name == "Distance":                                                          # what she walks towards: there from the first minute, and each time there is less of it
        for q, s, light, o in AFAR: put("mahua_afar", L, at(q + o / (1 - d)), up(q) - 210, s, False, mat("depth", True, haze=.44, tint=f"Color({light:.2f}, {light * .94:.2f}, {light * .82:.2f}, 1)", sink=.6), name="Afar")
    if name == "Near":
        for q, k, s, foot_ in LANDMARKS: put(f"trunk_{k}_plain", L, at(q), (ground(q) if q != 6330 else 1262) * (q != 12330) + (1180 if q == 12330 else 0) - (backdrop(q) - 230 - 1080) * d * .55 + foot_, s, k == "g", mat("depth", haze=.10, quiet=.30, crest=.10 if k == "i" else .35), name="Landmark")
        for dx, dy, s in ((-560, -2560, 1.05), (330, -2620, .95), (-120, -2760, .90)): put("canopy_a", L, at(19780) + dx, ground(19780) - (backdrop(19780) - 1310) * d * .55 + dy, s, dx > 0, mat("depth", haze=.14, wind=4.0, quiet=.30), name="LandmarkCrown")          # its own roof: one sees this tree whole
    leaves = {"_far": "ab", "_mid": "abc", "": "abc"}[kind]
    for c in spread(-300, W + 400, 1000 if name != "Near" else 860, 220):
        if name == "Near" and (abs(c - MAHUA_X) < 1500 or (bare(c) and not vault(c) and R.random() < .45)): continue
        if in_sight(c, d, 560) and name != "Distance": R.random(); R.choice(leaves); R.uniform(-70, 70); R.uniform(.85, 1.08); flip(); continue
        put(f"canopy_{'c' if bare(c) and 'c' in leaves and R.random() < (1.0 if c > 19500 or 9240 < c < 15000 else .7) else (R.choice(leaves) if bare(c) else R.choice(leaves).replace('c', 'a'))}{kind}", L, at(c), up(c) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.85, 1.08), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 5.0}[kind]))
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
M = node("Mahua", "Node2D", P, position=f"Vector2({MAHUA_X - 858 * MS:.0f}, {ground(MAHUA_X) + 26 - GOLD['mahua_wood']['foot'] * MS:.0f})", scale=f"Vector2({MS}, {MS})")
for n, t, m in (("Crown", "mahua_crown", mat("depth", True, haze=.08, wind=5.0)), ("Wood", "mahua_wood", mat("mahua_light", True)), ("DryLeaves", "mahua_leaves_dry", mat("depth", True, wind=5.0)), ("Leaves", "mahua_leaves", mat("depth", True, wind=6.0)), ("Flowers", "mahua_flowers", mat("depth", True, wind=9.0))): node(n, "Sprite2D", M, texture=S.tex(t), centered="false", material=m)
for n, v in BOOK.items():
    if n.startswith("bank_"): node("Bank", "Sprite2D", P, position=f"Vector2({v['at'][0] - PUT}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth", haze=.12, quiet=.34))          # the bank behind the way, before the roots of the Mahua
put("gate", P, 17800, ground(17800) + 14, 1.0, False, mat("depth"), name="Gate")
put("gate", P, 7300, ground(7300) + 14, .94, True, mat("depth"), name="HollowGate")                # roots across the way to the grove; the last breath of the hollow opens them
import math
turn, big = -.276, 1.06; cs, sn = math.cos(turn), math.sin(turn)                     # the bridge climbs to the higher bank; it starts at (8584, 826)
swing = lambda a, b: ((a - 14) * big * cs - (b - 74) * big * sn + 8584, (a - 14) * big * sn + (b - 74) * big * cs + 826)
put("bridge", P, *swing(360, 0), big, False, mat("grow"), turn, name="Bridge")
B = node("Bodies", "StaticBody2D")
for v, x, y in ((2, 5740, 565), (0, 6590, 492), (1, 6190, 334), (1, 7770, 484), (1, 16330, 585), (1, 18170, 730), (0, 18680, 640), (1, 18400, 432)):   # great boughs: x, y is where walking starts
    w = BOOK[f"platform_{v}"]["walk"][2]; put(f"platform_{v}", P, x - 90 + (w + 160) / 2, y - 60, 1.0, False, mat("depth"), name="Bough")
    S.solid("Bough", B, [(x, y + 6), (x + 40, y), (x + w / 2, y - 9), (x + w - 60, y + 4), (x + w - 20, y + 14), (x + w - 20, y + 30), (x, y + 26)], True)
for n, v in BOOK.items():
    if n.startswith("ground_") and "_w" not in n: node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
node("FallenLog", "Sprite2D", P, position=f"Vector2({GOLD['fallen_log']['at'][0] + LOG_AT}, {GOLD['fallen_log']['at'][1]})", texture=S.tex("fallen_log"), centered="false", material=mat("depth"))
log = [(a + LOG_AT, b) for a, b in GOLD["lines"]["log"]]
S.solid("Log", B, log + [(a, b + 24) for a, b in log[::-1]], True)
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0], 2300), (line[0][0], 2300)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(-4340, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position=f"Vector2({W - 500}, 0)", rotation=-1.5707964, shape='SubResource("wall")')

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
for x in (2390, 5130, 7430, 9420, 15400, 17240, 19480):
    c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((640, 1210), (1440, 1100), (2790, 1000), (2800, 800), (3370, 860), (3540, 700), (3720, 860), (4700, 620), (4760, 420), (5420, 440), (5650, 420), (6060, 430), (6480, 360), (6790, 330), (7050, 190), (6300, 1130), (7900, 560), (8930, 600),
             (10310, 400), (10470, 370), (10630, 420), (12080, 700), (12580, 640), (13470, 330), (14250, 90), (14470, 60), (14700, 210),
             (15900, 830), (16480, 450), (16980, 820), (17620, 640), (18085, 590), (18590, 510), (19160, 400), (20300, 590), (5650, 940), (5650, 760), (6530, 860), (6530, 680), (7100, 900), (7100, 640)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((6290, 190), (7900, 330), (18510, 290)): put("feather", Q, x, y, .66, name="Feather")
D = node("Deer", "Node2D")
for x, way in ((2050, "\"steps\""), (8060, "\"leap\"")): node("Deer", "Sprite2D", D, position=f"Vector2({x}, {ground(x) + 3:.0f})", texture=S.tex("deer"), hframes=5, vframes=5, centered="false", offset="Vector2(-180, -272)", script=S.script("deer"), metadata__way=way)
G = node("Birds", "Node2D")
for x, y in ((3080, None), (4300, None), (5900, 556), (6700, 486), (6250, 330), (7840, 480), (18300, 722), (18840, 632), (19000, 640), (20650, None), (9620, None), (9760, None), (9850, None)): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {(ground(x) if y is None else y) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
A = node("Pattern", "Node2D", position=f"Vector2(8330, {ground(8330) + 14:.0f})"); put("pattern_asleep", A, 0, 0, .74, False, mat("depth"), name="Asleep"); put("pattern_awake", A, 0, 0, .74, name="Awake", modulate="Color(1, 1, 1, 0)")
Z = node("SeedLamps", "Node2D")
for n, x, light, s in (("First", 16560, 455, .52), ("Second", 17420, 640, .52), ("FirstEcho", 17722, 420, .30), ("SecondEcho", 17888, 420, .30)): put("seed_lamp", Z, x, light - 474 * s, s, False, mat("depth", True, wind=8.0, anchor=0.0, tint="Color(0.3, 0.34, 0.32, 1)"), name=n)
T = node("Stone", "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2(16700, {ground(16700) - 60:.0f})", floor_snap_length=12.0); put("stone", T, 0, 60, 1.0, False, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", T, shape=S.box(120, 116), position="Vector2(0, 2)")
node("GateBody", "StaticBody2D", position=f"Vector2(17800, {ground(17800) - 260:.0f})"); node("Shape", "CollisionShape2D", "GateBody", shape=S.box(130, 560))
node("HollowGateBody", "StaticBody2D", position=f"Vector2(7300, {ground(7300) - 260:.0f})"); node("Shape", "CollisionShape2D", "HollowGateBody", shape=S.box(130, 560))
node("BridgeBody", "StaticBody2D"); br = [(8520, 852)] + [swing(a, b) for a, b in BOOK["bridge"]["walk"][1:-1]] + [(9330, 672)]; S.solid("Shape", "BridgeBody", br + [(a, b + 24) for a, b in br[::-1]], True); S.nodes[-1] += "disabled = true\n"
H = node("Hints", "Node2D")
for x, t, r in ((330, "move", 330), (2440, "jump", 170), (3040, "glide", 190), (5480, "glide", 120), (16260, "climb", 110), (16560, "push", 130), (6060, "push", 150)): node("Hint", "Marker2D", H, position=f"Vector2({x}, {ground(x):.0f})", metadata__text=f'&"{t}"', metadata__reach=float(r))
U = node("Springs", "Node2D")
for x, h, s in ((3790, 520, .62), (4700, 640, .74), (13480, 610, .72)):       # great mushrooms: where, how high they throw her
    put("spring", U, x, ground(x) + 8, s, flip(), mat("depth"), name="Spring", script=S.script("spring"), metadata__height=float(h))
N = node("Mouths", "Node2D")                                                        # the hollow under the high boughs has one breath and three mouths (chapter1.gd)
for x in (5650, 6530, 7100): put("mouth", N, x, ground(x) + 6, .62 if x == 7100 else .70, False, mat("depth"), name="Mouth")
for n, x, y in (("StoneLow", 6060, ground(6060)), ("StoneHigh", 6785, 484)):
    a = node(n, "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2({x}, {y - 60:.0f})", floor_snap_length=12.0); put("stone", a, 0, 60, 1.0, x == 6785, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", a, shape=S.box(120, 116), position="Vector2(0, 2)")
O = node("WarmAir", "Node2D")
for x, y0, y1, w in ((3480, 640, 1410, 230), (7100, 400, 1300, 150), (10470, 330, 1000, 220), (14450, 60, 980, 260), (19170, 330, 1100, 190), (5650, 400, 1300, 150), (6530, 250, 1300, 170)):
    a = node("Draft", "Area2D", O, position=f"Vector2({x}, {(y0 + y1) / 2:.0f})", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(w, y1 - y0))
    S.rect("Threads", a, -w * .65, (y0 - y1) / 2 - 60, w * 1.3, y1 - y0 + 60, mat("warm_air", cloud='SubResource("cloud")'))
K = node("ScarfStone", "Node2D", position=f"Vector2(2235, {ground(2235) + 12:.0f})"); put("scarf_asleep", K, 0, 0, .72, False, mat("depth"), name="Asleep"); put("scarf_awake", K, 0, 0, .72, name="Awake", modulate="Color(1, 1, 1, 0)")
J = node("Dying", "Node2D")                                                        # what falls in the chase
for x, y in ((11930, 830), (12420, 770)):
    w = BOOK["platform_1"]["walk"][2]; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x + w / 2:.0f}, {y})", script=S.script("crumble"), metadata__half=w / 2.0)
    S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["crumble"]]\n', 1); put("platform_1", a, -10, -60, 1.0, False, mat("depth", tint="Color(0.78, 0.74, 0.70, 1)"), name="Picture")
    h = w / 2; S.solid("Shape", a, [(-h, 6), (-h + 40, 0), (0, -9), (h - 60, 4), (h - 20, 14), (h - 20, 30), (-h, 26)], True)
for x, k, s, way in ((9720, "a", .74, 1), (9960, "c", .66, -1), (11030, "b", .78, 1), (11480, "a", .70, 1), (13070, "c", .62, -1), (13700, "b", .98, 1), (15060, "a", .95, -1)):
    put("trunk_" + k, "Path", x, ground(x) + 40, s, flip(), mat("depth", haze=.12, crest=.35, tint="Color(0.80, 0.76, 0.72, 1)"), name="Dying", metadata__way=float(way), z_index=0)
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
    if deck(c) != "bough": k = deck(c); put(f"{k}_{R.randrange(2)}", L, at(c), walk(c) + (walk(c) - 230 - 1080) * .32 * .55 - (1130 if 9240 < c < 15300 else 960) + (-40 if k == "roots" else -190), R.uniform(.95, 1.15), flip(), dark(1.5, 3.0 if k == "roots" else 5.0, 0.0)); continue
    here = walk(c)                                                                  # leaves hang above where she really walks
    put("bough_soft", L, at(c), here + (here - 230 - 1080) * .32 * .55 - (1130 if 9240 < c < 15300 else 960) + R.uniform(-50, 20), R.uniform(.85, 1.0), flip(), dark(1.5, 7.0, 0.0), R.uniform(-.05, .05))
for c in spread(200, W, 1250, 260):
    if abs(backdrop(c) - ground(c, 0)) > 130 or 8200 < c < 15200 or 17700 < c < 19500 or abs(c - MAHUA_X) < 1500: continue
    if bare(c): put(f"dry_{R.randrange(2)}", L, at(c), up(c) + 560, R.uniform(.9, 1.2), flip(), dark(2.0, 9.0)); continue
    put(R.choice(["bush_0", "fern_0", "tuft_0", "tuft_1"]) + "_soft", L, at(c), up(c) + 545, R.uniform(1.4, 1.9), flip(), dark())

# ------------------------------------------------------------------ light and air
S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -3, 20, .04, .16, "1.6, 1.15, 0.5, 0.75"); S.dust("FallingLeaves", 0, -300, 1300, 260, 14, 11.0, 16, 34, .26, .46, "1, 0.86, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.dust("Embers", 16500, 780, 1200, 420, 70, 8.0, -7, 14, .05, .20, "1.9, 0.95, 0.32, 0.9", sway=10)
S.dust("DryFall", MAHUA_X, -320, 1050, 200, 14, 15.0, 15, 26, .30, .50, "0.86, 0.46, 0.30, 1", S.tex("leaf"), 80, False, 12)         # the bare tree still lets go of a leaf now and then
S.dust("Remembered", MAHUA_X, -520, 1090, 290, 120, 8.0, 40, 26, .60, 1.10, "1.9, 1.5, 0.8, 1", S.tex("petal"), 90, True, 18, emitting="false", one_shot="true", explosiveness=0.25)     # flowers that are only a memory: gone before they reach the ground
S.dust("Petal", MAHUA_X - 160, -480, 60, 10, 3, 9.0, 13, 12, .3, .4, "1.15, 1.05, 0.82, 1", S.tex("petal"), 100, False, 8, emitting="false", one_shot="true")
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.06\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 1100)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette"))
node("Page", "CanvasLayer", layer=10, script=S.script("page"))


# ------------------------------------------------------------------ the treetops of the chase
def push_along():
    """Moves all that was placed behind CUT by PUT; in a plane that follows the camera, by what the eye sees of it."""
    depth, open_, out = {".": 0.0}, {"."}, []
    vec = lambda m, d: f"Vector2({float(m[1]) + PUT * (1 - d):.0f}, {m[2]})" if float(m[1]) > CUT * (1 - d) + MID * d else m[0]
    for n in S.nodes:
        name, parent = re.search(r'name="([^"]+)"', n)[1], (re.search(r' parent="([^"]+)"', n) or [0, "."])[1]; path = name if parent == "." else f"{parent}/{name}"
        if parent in open_ and not name.startswith("Ground"):
            d = float((re.search(r"metadata/depth = ([-.0-9]+)", n) or [0, depth[parent]])[1]); depth[path] = d; edge = CUT * (1 - d) + MID * d
            if "\nposition = " in n: n = re.sub(r"(?<=\nposition = )Vector2\(([-.0-9]+), ([-.0-9]+)\)", lambda m: vec(m, d), n)
            elif "\noffset_left = " in n:
                if float(re.search(r"offset_left = ([-.0-9]+)", n)[1]) > edge: n = re.sub(r"(offset_(?:left|right) = )([-.0-9]+)", lambda m: f"{m[1]}{float(m[2]) + PUT * (1 - d):.1f}", n)
            elif "\npolygon = " in n: n = re.sub(r"(?<=[(\s])([-.0-9]+), ([-.0-9]+)(?=[,)])", lambda m: f"{float(m[1]) + PUT:.1f}, {m[2]}" if float(m[1]) > CUT else m[0], n)
            elif "layer = " not in n: open_.add(path)
        out.append(n)
    S.nodes[:] = out


push_along()
R = S.R = random.Random(39); A0, A1 = CUT + 120, CUT + PUT + 60                       # its own luck: nothing else changes when this does
for name, d, step, kind, haze, size, tall in (("Distance", .80, 860, "_far", .84, (.36, .52), 560), ("Far", .56, 760, "_mid", .60, (.62, .76), 900), ("Near", .26, 900, "", .15, (1.16, 1.28), 1500)):
    at, up = (lambda c: c * (1 - d) + MID * d), 1000 + 310 * d * .55; D = dict(haze=haze, sink=1.0)
    tops = []
    for c in spread(A0, A1, step, step * .24):
        k, f = tree(R.choice("abc"), c - PUT + 6000, bool(kind)), flip(); s = R.uniform(*size)
        for j in range(3 if kind else 2): put(f"trunk_{k if j == 0 else tree(R.choice('abc'), c + 777 * j - PUT + 6000, bool(kind)).replace('i', 'b')}{kind or '_plain'}", name, at(c + 40 * j), up + 60 - tall * j, s, f, mat("depth", **D, **({} if kind else dict(figures=.45))))          # they go on upward, past the top of the picture
        tops += [(at(c + 40 * j), up + 60 - tall * j - 1750 * s * (1 if not kind else .5 if kind == "_mid" else .5)) for j in range(3 if kind else 2)]
    leaf = lambda x, y, s: put(R.choice(["canopy_c", "canopy_c", "canopy_b"] if kind != "_far" else ["canopy_a", "canopy_b"]) + kind, name, x, y, s, flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 4.0}[kind]))
    for x, y in tops: leaf(x + R.uniform(-60, 60), y - 230 + R.uniform(-40, 40), R.uniform(.85, 1.1))                   # a crown over every end of a trunk
    if kind:
        for c in spread(A0, A1, 1000, 240): leaf(at(c), up - {"_far": 1130, "_mid": 1290}[kind] * .75 + R.uniform(-80, 80), R.uniform(.85, 1.08))
    for c in spread(A0, A1, 520 if kind else 330, 110): put(R.choice(["bush_0"] if kind == "_far" else ["bush_0", "bush_1", "fern_0"]) + kind, name, at(c), up + R.uniform(0, 40), R.uniform(1.0, 1.5), flip(), mat("depth", haze=haze, sink=1.0) if kind else mat("depth", haze=haze, wind=5.0))
    for c in range(A0, A1, 2400):
        x0, x1 = at(c - 300), at(min(c + 2700, A1 + 300))
        S.rect("Mist", name, x0 - 400, up - {"_far": 430, "_mid": 370, "": 230}[kind], x1 - x0 + 800, {"_far": 900, "_mid": 800, "": 620}[kind], mat("mist", strength={"_far": .75, "_mid": .70, "": .42}[kind], cloud='SubResource("cloud")'))
        for lift in (0, 1300): S.rect("Rays", name, x0, up - 1420 - lift, x1 - x0, 1560, mat("rays", strength=(.9 if kind else .7) * .6, count=float(5 + c // 2400 % 3), seed=float(c % 97 + lift)))
ALOFT = dict(tint="Color(0.92, 0.90, 0.84, 1)")
def bough(x, y, v):
    """Holds: its colour is still in it."""
    w = BOOK[f"platform_{v}"]["walk"][2]; put(f"platform_{v}", P, x - 90 + (w + 160) / 2, y - 60, 1.0, False, mat("depth"), name="Bough")
    S.solid("Bough", B, [(x, y + 6), (x + 40, y), (x + w / 2, y - 9), (x + w - 60, y + 4), (x + w - 20, y + 14), (x + w - 20, y + 30), (x, y + 26)], True)
def dying(x, y):
    w = BOOK["platform_1"]["walk"][2]; h = w / 2; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x + h:.0f}, {y})", script=S.script("crumble"), metadata__half=h)
    S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["crumble"]]\n', 1); put("platform_1", a, -10, -60, 1.0, False, mat("depth", tint="Color(0.64, 0.62, 0.64, 1)"), name="Picture"); S.solid("Shape", a, [(-h, 6), (-h + 40, 0), (0, -9), (h - 60, 4), (h - 20, 14), (h - 20, 30), (-h, 26)], True)
for name, d in (("Far", .56), ("Near", .26)):                                         # she comes down to the vault from higher than anyone did before: the old trees there get their crowns too
    for n in list(S.nodes):
        if f'name="trunk_' not in n or f'parent="{name}"' not in n: continue
        x, y = map(float, re.search(r"position = Vector2\(([-.0-9]+), ([-.0-9]+)\)", n).groups()); s = float(re.search(r"scale = Vector2\([-.0-9]+, ([.0-9]+)\)", n)[1]); high = 1724 * s if name == "Near" else 905 * s
        if CUT + PUT + 60 < (x - MID * d) / (1 - d) < CUT + PUT + 1900: put("canopy_c" + ("_mid" if name == "Far" else ""), name, x, y - high - 200, 1.0, flip(), mat("depth", haze=.20 if name == "Near" else .53, wind=3.5))
first = next(i for i, n in enumerate(S.nodes) if 'parent="Path"' in n and 'name="Bough' in n); keep = len(S.nodes)
for x, y, k, s, way in ((14900, 1250, "a", 1.22, 1), (15700, 1240, "c", 1.26, -1), (16630, 1330, "b", 1.28, 1), (17700, 1260, "a", 1.22, 1), (18220, 1300, "c", 1.26, -1)):          # the great trees that carry the boughs; they fall when it reaches them
    put("trunk_" + k, P, x, y, s, flip(), mat("depth", haze=.12, crest=.35, tint="Color(0.80, 0.76, 0.72, 1)"), name="Dying", metadata__way=float(way), z_index=0); S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["topple"]]\n', 1); own = "Path/" + re.search(r'name="([^"]+)"', S.nodes[-1])[1]
    for dx, dy, q in ((-150, -1990, .62), (170, -1940, .58)): put("canopy_c", own, dx, dy, q, flip(), mat("depth", haze=.08, wind=4.0), name="Leaves")
S.nodes[first:first] = [S.nodes.pop() for _ in range(len(S.nodes) - keep)][::-1]
for x, y in ((14600, -90), (15080, -230), (15560, -330), (17110, -60), (17560, -190)): dying(x, y)
for x, y, v in ((16330, -150, 2), (17990, -90, 0)): bough(x, y, v)
for x, y0, y1, w in ((14330, -160, 1300, 240), (19150, -260, 1300, 260), (19950, -160, 1300, 260), (20750, -40, 1300, 260)):
    a = node("Draft", "Area2D", O, position=f"Vector2({x}, {(y0 + y1) / 2:.0f})", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(w, y1 - y0)); S.rect("Threads", a, -w * .65, (y0 - y1) / 2 - 60, w * 1.3, y1 - y0 + 60, mat("warm_air", cloud='SubResource("cloud")'))
for x, y in ((14330, 60), (14330, -100), (14990, -300), (15470, -410), (16100, -330), (16640, -240), (17480, -300), (18220, -190), (18700, -260), (19150, -200), (19560, -230), (19950, -160), (20360, -150), (20750, -60), (21180, 0)): put("flower", F, x, y, .62, name="Flower")


# ------------------------------------------------------------------ the hidden place: left of where everything begins (0.40)
LAND.append([tuple(q) for q in WEST]); R = S.R = random.Random(40); A0, A1 = -5320, -260; flip = lambda: R.random() < .5
HOUSE = -3420
for name, d, step, kind, haze, size in (("Distance", .80, 620, "_far", .84, (.36, .52)), ("Far", .56, 820, "_mid", .60, (.62, .76)), ("Near", .26, 900, "", .15, (.92, 1.06))):
    at, up = (lambda c: c * (1 - d) + MID * d), (lambda c: 1330 - (1330 - 1310) * d * .55)
    for c in spread(A0, A1, step, step * .24):
        if name == "Near" and abs(c - HOUSE) < 760: continue                          # light behind the house
        put(f"trunk_{R.choice('abc')}{kind or '_plain'}", name, at(c), up(c) + 50, R.uniform(*size), flip(), mat("depth", haze=haze, sink=1.0, crest=1.0 if kind else .35, **({} if kind else dict(figures=.45))))
    for c in spread(A0, A1, 1000, 220):
        if name == "Near" and abs(c - HOUSE) < 500: continue
        put(f"canopy_{R.choice('ab')}{kind}", name, at(c), up(c) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.9, 1.1), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 4.0}[kind]))
    for c in spread(A0, A1, 520 if kind else 330, 110):
        if name == "Near" and abs(c - HOUSE) < 900: continue
        put((R.choice(["bush_0"]) if kind == "_far" else R.choice(["bush_0", "bush_1", "fern_0"])) + kind, name, at(c), up(c) + R.uniform(10, 50), R.uniform(1.0, 1.45) if kind else R.uniform(.8, 1.15), flip(), mat("depth", haze=haze, sink=1.0) if kind else mat("depth", haze=haze, wind=5.0))
    for c in range(A0, A1, 2400):
        x0, x1 = at(c - 300), at(min(c + 2700, A1 + 200)); S.rect("Mist", name, x0 - 500, up(c) - {"_far": 430, "_mid": 370, "": 230}[kind], x1 - x0 + 900, {"_far": 900, "_mid": 800, "": 620}[kind], mat("mist", strength={"_far": .75, "_mid": .70, "": .42}[kind], cloud='SubResource("cloud")'))
        S.rect("Rays", name, x0, up(c) - 1420, x1 - x0, 1560, mat("rays", strength=1.0 if kind else .8, count=float(5 + abs(c) // 2400 % 3), seed=float(abs(c) % 97)))
pts = [(q, max(b for a, b in WEST if abs(a - q) < 170) + 520) for q in range(-4560, -199, 90) if any(abs(a - q) < 170 for a, b in WEST)]
node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon="PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in [(-4560, pts[0][1])] + pts + [(-200, 3200), (-4560, 3200)]) + ")")
put("old_house", P, HOUSE, 1246, 1.0, False, mat("depth", haze=.03), name="OldHouse"); put("old_mural", P, HOUSE, 1246, 1.0, False, 'ExtResource("mural_mat")', name="OldMural"); S.sub.append('[sub_resource type="ShaderMaterial" id="mural_wakes"]\nshader = ExtResource("mural_sh")\nshader_parameter/hand = Vector2(-3280, 1100)\nshader_parameter/reach = 0.0\n'); S.ext.append('[ext_resource type="Shader" path="res://shaders/mural.gdshader" id="mural_sh"]'); S.nodes[-1] = S.nodes[-1].replace('ExtResource("mural_mat")', 'SubResource("mural_wakes")')
for n, v in BOOK.items():
    if n.startswith("ground_w"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
line = [tuple(p) for p in WEST]; S.solid("Land", B, line + [(line[-1][0], 2300), (line[0][0], 2300)])
soft = mat("depth", wind=6.0, bend=26.0)
for x in spread(-4300, -240, 118, 44):
    if abs(x + 2238) < 60 or abs(x + 1050) < 70: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_0", "fern_0" if not -4000 < x < -2500 else "tuft_1"]), P, x, None, R.uniform(.35, .75), flip(), soft)
for x, k, s in ((-4270, "fern_1", .9), (-4190, "sapling", .62), (-2390, "fern_1", .7), (-2120, "fern_0", .9), (-1960, "fern_1", .8), (-1620, "fern_1", .6), (-930, "fern_1", .62), (-520, "fern_0", .7), (-300, "fern_1", .72)): put(k, P, x, None, s, flip(), soft)
put("pots", P, -4215, None, .80, False, mat("depth"), name="Pots"); put("trunk_b", P, -90, ground(-90) + 44, .84, True, mat("depth", haze=.05), name="OldTree")
for x, y in ((-160, 1230), (-420, 1230), (-700, 1300), (-1050, 1330), (-1050, 1130), (-1050, 930), (-1210, 780), (-1500, 830), (-1790, 910), (-2070, 1000), (-2560, 1120), (-3860, 1120)): put("flower", F, x, y, .62, name="Flower")
put("feather", Q, -4130, 1060, .66, name="Feather")
for k, x, s, f in (("stag", -2620, 1.0, True), ("fawn", -2440, .95, True)): 
    v = S.book[k]; node("Folk", "Sprite2D", "Path", position=f"Vector2({x}, {ground(x) + 4:.0f})", scale=f"Vector2({-s if f else s}, {s})", texture=S.tex(k), hframes=v.get("frames", 3), centered="false", offset=f"Vector2({-v['size'][0] / v.get('frames', 3) / 2:.0f}, {-v['foot']})", material=mat("depth", wind=0.0), script=S.script("gentle"))
for x, y0, y1, w in ((2790, 530, 1224, 200), (-1050, 700, 1500, 190)): a = node("Draft", "Area2D", O, position=f"Vector2({x}, {(y0 + y1) / 2:.0f})", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(w, y1 - y0)); S.rect("Threads", a, -w * .65, (y0 - y1) / 2 - 60, w * 1.3, y1 - y0 + 60, mat("warm_air", cloud='SubResource("cloud")'))
put("mouth", N, -1050, ground(-1050) + 6, .70, False, mat("depth"), name="Mouth")
a = node("StoneWest", "CharacterBody2D", script=S.script("push_stone"), position=f"Vector2(-1050, {ground(-1050) - 62:.0f})", floor_snap_length=12.0); put("stone", a, 0, 60, 1.0, True, mat("depth"), name="Picture"); node("Shape", "CollisionShape2D", a, shape=S.box(120, 116), position="Vector2(0, 2)")
for n, x in (("LeafWall", 190),): a = node(n, "StaticBody2D", position=f"Vector2({x}, 900)"); node("Shape", "CollisionShape2D", a, shape=S.box(60, 1400))
V_ = node("Curtain", "Node2D")                                                       # leaves before the way in; they part when she walks into them
for k, x, y, s in (("canopy_a", -390, 800, .72), ("bush_1", -300, 1250, 1.35), ("bush_0", -250, 1345, 1.35), ("bush_0", -250, 1425, 1.25), ("bush_1", -90, 1420, 1.05), ("canopy_a", -330, 560, .80), ("canopy_b", -430, 700, .74), ("fern_1", 6, 1392, .80)): put(k, V_, x, y, s, flip(), mat("depth", haze=.02, wind=6.0, toned=1.0))
for k, x, y, s in (("hang_0", -20, 940, 1.0), ("hang_2", 52, 905, .85), ("hang_1", -120, 950, 1.05)): put(k, V_, x, y, s, flip(), mat("depth", wind=6.0, anchor=0.0, toned=1.0))
print(S.write("chapter1", "Chapter1", "chapter1"), "nodes")
