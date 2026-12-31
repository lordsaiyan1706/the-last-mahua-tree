"""
Places Chapter 2 and writes game/scenes/chapter2.tscn.   python3 art/studio/scene_chapter2.py

Everything is an ordinary node and can be moved in the editor. Running this again overwrites such edits.
"""
import json
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter2/pieces.json")); BOOK1 = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json"))
LINE = BOOK["land"][0]; W, MID = 26000, 13000
# where she goes, for everything that frames the way
WALK = [(-900, 900), (3300, 920), (5600, 930), (6100, 905), (6660, 338), (7895, 335), (8760, 340), (10900, 360), (11700, 400), (19400, 430), (20300, 1000), (21300, 1400), (22700, 1430), (27500, 1430)]


def ground(x, gap=None):
    for (a, b), (c, d) in zip(LINE, LINE[1:]):
        if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return LINE[-1][1]


def was(x):                                                # the bed of the gorge before the hole was dug (0.66)
    return float(ground(x)) if not 3322 < x < 4400 else (1480 + (x - 3320) * 260 / 380 if x < 3700 else 1740 + (x - 3700) * 40 / 700)


def way(c): return next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WALK, WALK[1:]) if a <= c <= e), 900)


S = Stage(["golden", "chapter1", "front", "chapter2"], ground, 5); R, mat, put, node = S.R, S.mat, S.put, S.node
flip = lambda: R.random() < .5
CLOUD = 'SubResource("cloud")'
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))
S.forest(W, MID, way, bare=lambda c: .5 if c < 12000 else (.15 if c < 19500 else 0), dark=lambda c: 6800 < c < 7900, clear=lambda c: 23300 < c < 25500 or 19300 < c < 21600)

P = node("Path", "Node2D", metadata__depth=0.0)
poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
# rock faces behind the water, so that deep places are places and not windows
for x0, x1, y0, c in ((3300, 5600, 1010, "0.030, 0.052, 0.052"), (6860, 7920, 330, "0.020, 0.034, 0.038"), (8760, 10920, 470, "0.040, 0.044, 0.048"), (11690, 19420, 560, "0.030, 0.062, 0.058"), (1420, 2680, 1010, "0.036, 0.060, 0.056"), (23600, 25220, 1560, "0.010, 0.040, 0.044")):
    n = max(3, int((x1 - x0) / 120)); top = [(x0 + (x1 - x0) * i / n, y0 + (0 if i in (0, n) else R.uniform(-26, 60))) for i in range(n + 1)]
    bed = [(x0 + (x1 - x0) * i / n, ground(x0 + (x1 - x0) * i / n) + 120) for i in range(n, -1, -1)]
    if x0 == 6860: top = [(x0, 372), (x1, 372)]; bed = [(x1, 2230), (x0, 2230)]
    if x0 == 3300: bed[-1] = (3300, 2380)                                          # the wall falls straight down: behind it there is rock too
    node("BackRock", "Polygon2D", P, color=f"Color({c}, 1)", polygon=poly(top + bed))
B = node("Bodies", "StaticBody2D")
lo, hi = LINE[0][0], LINE[-1][0]; xs = [lo + (hi - lo) * i / 1400 for i in range(1401)]
node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([(q, ground(q) + 500) for q in xs] + [(hi, 3600), (lo, 3600)]))
node("WellWall", "Sprite2D", P, position="Vector2(6850, 336)", texture=S.tex("wellwall"), centered="false", scale="Vector2(1.588, 1.61)")
for x, y, w, h, n in ((19400, 470, 330, 1080, "Falls"), (6930, 330, 120, 1600, "WellFall")): S.rect(n, P, x - 20, y, w, h, mat("falls", True, cloud=CLOUD))
# the Mahua's root, come through the rock; and the light that falls into the well at this hour
node("MahuaRoot", "Sprite2D", P, position="Vector2(7728, 1476)", texture=S.tex("mahua_root"), centered="false", offset="Vector2(-900, -1452)", scale="Vector2(0.9, 0.9)", rotation=-0.5, material=mat("root_life", True))
S.rect("Beam", P, 7060, 300, 900, 1800, mat("sunbeam", cloud=CLOUD))
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
# the hidden river (hollow.py): cut out of the land at the wall of the gorge, and painted over it
HOL = BOOK["hollow"]; k_ = next(i for i, (a, b) in enumerate(LINE) if a > 3295 and b > 1936); CUT = [tuple(p) for p in HOL["roof"][::-1]] + [tuple(p) for p in HOL["floor"][::-1]]
rim = [tuple(p) for p in LINE[:k_]] + CUT + [tuple(p) for p in LINE if p[0] > 3321]
S.solid("Land", B, [p for i, p in enumerate(rim) if i == 0 or p != rim[i - 1]] + [(hi, 2900), (lo, 2900)])
for n, v in BOOK.items():
    if n.startswith("hollow_"): node("Hollow", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
S.where["hollow_cover"] = "chapter2"; node("HollowCover", "Sprite2D", P, position=f"Vector2({BOOK['cover']['at'][0]}, {BOOK['cover']['at'][1]})", scale="Vector2(4, 4)", texture=S.tex("hollow_cover"), centered="false", z_index=1, material=mat("depth"))
WX, WY = HOL["wall"]; ws = HOL["scale"]; HS = .62; HX = WX - 40; FW = node("FishWall", "Node2D", P, position=f"Vector2({WX}, {WY})", metadata__heaps="[" + ", ".join(f"{HX + (q - 390) * HS:.1f}" for q in BOOK["heaps"]["at"]) + "]")
wall_ = lambda n, t, m: node(n, "Sprite2D", FW, texture=S.tex(t), scale=f"Vector2({ws}, {ws})", material=m)
wall_("Ghost", "fish_ghost", mat("depth"))
for n in ("red", "yellow", "green", "black", "white"): wall_(n.capitalize(), "fish_" + n, mat("mural", True))
S.rect("CaveBeam", P, 820, 1366, 560, 560, mat("sunbeam", cloud=CLOUD, across="Vector2(0.66, 0.42)", half_wide="Vector2(0.03, 0.17)", strength=.55))
put("heaps", P, HX, 1897, HS, False, mat("depth"), name="Heaps")
for r_ in BOOK["rocks"]: S.solid("Rock", B, [tuple(p) for p in r_])
for x, y, v in ((23990, 1432, 2), (24760, 1436, 1)):                               # boughs over the still pool
    w = BOOK1[f"platform_{v}"]["walk"][2]; x -= w / 2; put(f"platform_{v}", P, x - 90 + (w + 160) / 2, y - 60, 1.0, False, mat("depth"), name="Bough")
    S.solid("Bough", B, [(x, y + 6), (x + 40, y), (x + w / 2, y - 9), (x + w - 60, y + 4), (x + w - 20, y + 14), (x + w - 20, y + 30), (x, y + 26)], True)
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(25650, 0)", rotation=-1.5707964, shape='SubResource("wall")')

soft = mat("depth", wind=6.0, bend=26.0); weed = mat("depth", wind=16.0, bend=40.0)
wet = lambda x: 1500 < x < 2640 or 3320 < x < 5570 or 8790 < x < 10880 or 11720 < x < 19400 or 19440 < x < 22600 or 23620 < x < 25180
x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 108
    if abs(was(q + 40) - was(q - 40)) > 70: continue
    lost = 4000 if 3300 < q < 4100 and abs(ground(q + 40) - ground(q - 40)) > 70 else None          # steep now; all that stands behind it stays where it was
    if wet(q):
        if R.random() < .62: put(R.choice(["reed_1", "reed_1", "fern_0", "tuft_1"]), P, q, lost, R.uniform(.45, .95) if not 11720 < q < 19400 else R.uniform(.35, .6), flip(), weed, name="Weed")
    elif not 6890 < q < 7890: put(R.choice(["tuft_0", "tuft_1", "tuft_0", "fern_0", "reed_0"]), P, q, None, R.uniform(.45, .8), flip(), soft)
for q, k, s in ((300, "fern_1", .6), (820, "mushrooms_0", .6), (2900, "sapling", .5), (5900, "mushrooms_1", .6), (6300, "fern_0", .6), (7030, "mushrooms_1", .6), (7500, "mushrooms_1", .7), (8200, "fern_1", .6), (11200, "fern_0", .6), (22900, "mushrooms_0", .6), (25300, "sapling", .5)): put(k, P, q, None, s, flip(), soft if "mush" not in k else mat("depth"))
for q in (1330, 1430, 2690, 5660, 22560, 22640, 23540, 25260): put("reed_0", P, q, ground(q) + 14, R.uniform(.55, .85), flip(), weed, name="Reeds")

# ------------------------------------------------------------------ things that answer her
node("Vines", "Node2D")
C = node("Lights", "Node2D")
WAYS = json.load(open(f"{ROOT}/game/assets/environment/ways/pieces.json")); S.book.update(WAYS); S.where.update({k: "ways" for k in WAYS})          # the light that leads into another level looks different (ways.py)
for x in (1080, 2860, 5760, 6760, 8640, 11000, 22960): door = "way_water" if x == 8640 else None; c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})", **(dict(metadata__way=f'"{door[4:]}"') if door else {})); put(door or "crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put(door + "_light" if door else "crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((700, 760), (1650, 1090), (1840, 1210), (2080, 1260), (2330, 1170), (3480, 1200), (3700, 1420), (3950, 1570), (4180, 1600), (4420, 1500), (4570, 1220), (4800, 1430), (5080, 1430), (5350, 1300), (6210, 610), (6390, 460), (7100, 1240), (7680, 1010), (7100, 760), (7680, 520), (7990, 120), (8140, 60), (8300, 90),
             (9080, 250), (9430, 90), (9880, 330), (10120, 60), (10330, 230), (10640, 90), (12420, 220), (12700, 170), (12960, 220), (13620, 200), (14330, 210), (15140, 180), (15700, 200), (16380, 190), (17120, 200), (17720, 190), (18420, 190), (19050, 200),
             (19700, 520), (19950, 700), (20250, 640), (20600, 860), (20950, 1040), (21300, 1220), (21700, 1640), (22200, 1500), (23300, 1290), (3070, 2090), (2740, 2150), (2130, 2130), (1790, 2060)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((2220, 1300), (4960, 1590), (20600, 1960), (690, 1700)): put("feather", Q, x, y, .66, name="Feather")
G = node("Birds", "Node2D")
for x, y in ((460, None), (900, None), (3150, None), (6000, None), (8300, None), (11480, None), (23150, None), (23330, None)): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {ground(x) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
I = node("Fish", "Node2D")
for i, (x, y) in enumerate(((1900, 1240), (2150, 1330), (2350, 1200), (3600, 1400), (3800, 1600), (4550, 1100), (4600, 1500), (5350, 1500), (5450, 1250), (13000, 760), (15000, 780), (17400, 760), (20100, 1800), (20500, 1720), (20900, 1900), (21300, 1700), (21700, 1850), (24000, 1900), (24400, 2100), (24800, 1800))): node("Fish", "Sprite2D", I, position=f"Vector2({x}, {y})", texture=S.tex("fish"), hframes=3, vframes=2, scale=f"Vector2({R.uniform(.45, .8):.2f}, {R.uniform(.45, .75):.2f})", script=S.script("fish"), metadata__kind=i % 2, metadata__roam=60.0 if 3300 < x < 5600 else 210.0, material=mat("depth"))
for n, x, y in (("First", 7020, 1916), ("Second", 7866, 1570), ("Third", 11360, ground(11360) + 12)):
    a = node(n, "Node2D", position=f"Vector2({x}, {y:.0f})"); s = .60 if n != "Third" else .8; put("river_asleep", a, 0, 0, s, False, mat("depth"), name="Asleep"); put("river_awake", a, 0, 0, s, name="Awake", modulate="Color(1, 1, 1, 0)")
D = node("Afloat", "Node2D")
def afloat(name, piece, x, y, half, s, top, frames=1, **meta):
    a = node(name, "StaticBody2D", D, position=f"Vector2({x}, {y})", script=S.script("drifter"), metadata__half=float(half), **meta); w, h = BOOK[piece]["size"]; w /= frames
    node("Picture", "Sprite2D", a, texture=S.tex(piece), scale=f"Vector2({s}, {s})", offset=f"Vector2({-(w / 2):.0f}, {-top})" if frames == 1 else f"Vector2(0, {h / 2 - top:.0f})", centered="false" if frames == 1 else "true", material=mat("depth"), **(dict(hframes=frames) if frames > 1 else {}))
    S.solid("Shape", a, [(-half, 8), (-half * .6, 1), (0, -2), (half * .6, 1), (half, 8), (half, 24), (-half, 24)], True)
for x, reach, pace, dive in ((9070, 26.0, 9.0, 1.7), (10330, 60.0, 8.0, 1.5)): afloat("Turtle", "turtle", x, 398, 122, .72, 46, 3, metadata__reach=reach, metadata__pace=pace, metadata__dive=dive)
afloat("Lotus", "lotus", 7560, 1920, 118, .92, 196, 5, metadata__reach=0.0, metadata__pace=9.0)
Y_ = node("Swings", "Node2D"); node("Rope", "Node2D", Y_, position="Vector2(9890, -170)", script=S.script("rope"), metadata__length=430.0)
B_ = json.load(open(f"{ROOT}/game/assets/environment/banyan/pieces.json")); S.book.update(B_); S.where.update({k: "banyan" for k in B_})
node("Limb", "Sprite2D", position="Vector2(9434, -682)", texture=S.tex("bough"), centered="false", material=mat("depth"))          # what the root hangs from (banyan.py)
X_ = node("Springs", "Node2D")
for x, h in ((9440, 340), (10680, 330)): node("Lotus", "Sprite2D", X_, position=f"Vector2({x}, 558)", texture=S.tex("lotus"), hframes=5, frame=4, centered="false", offset="Vector2(-230, -386)", scale="Vector2(0.8, 0.8)", material=mat("depth"), script=S.script("spring"), metadata__height=float(h))
T_ = node("WellRoots", "Node2D")
for y, right in ((1330, 0), (1090, 1), (850, 0), (620, 1)): node("Dead", "Sprite2D", T_, position=f"Vector2({7892 if right else 6886}, {y})", texture=S.tex("wellroot"), centered="false", offset="Vector2(0, -88)", scale=f"Vector2({-.82 if right else .82}, 0.82)", material=mat("depth", haze=.02))
node("Elder", "Sprite2D", position="Vector2(3700, 1500)", texture=S.tex("elder"), hframes=3, scale="Vector2(1.2, 1.2)", script=S.script("elder"))
for n, x in (("LogA", 11900), ("LogB", 14560), ("LogC", 17180)): afloat(n, "raft", x, 862, 232, .92, 52)
K = node("Snags", "Node2D")
for x in (12680, 13420, 15240, 16060, 17940, 18620): put("snag", K, x, 474, .86, flip(), mat("depth"), name="Snag")
U = node("WarmAir", "Node2D")
for x, y0, y1, w in ((20260, 620, 1480, 230), (8560, -60, 330, 200)):
    a = node("Draft", "Area2D", U, position=f"Vector2({x}, {(y0 + y1) / 2:.0f})", script=S.script("updraft")); node("Shape", "CollisionShape2D", a, shape=S.box(w, y1 - y0)); S.rect("Threads", a, -w * .65, (y0 - y1) / 2 - 60, w * 1.3, y1 - y0 + 60, mat("warm_air", cloud=CLOUD))
N = node("Currents", "Node2D")
for x0, x1, y0, y1, push in ((3900, 4420, 1520, 1790, 150.0), (4640, 5330, 1580, 1800, -215.0)):
    a = node("Current", "Area2D", N, position=f"Vector2({(x0 + x1) / 2}, {(y0 + y1) / 2})", script=S.script("current"), metadata__push=push); node("Shape", "CollisionShape2D", a, shape=S.box(x1 - x0, y1 - y0)); S.rect("Threads", a, (x0 - x1) / 2, (y0 - y1) / 2, x1 - x0, y1 - y0, mat("stream", speed=push, cloud=CLOUD))
for n, x in (("RootStone", 560), ("FlowerStone", 8440)): a = node(n, "Node2D", position=f"Vector2({x}, {ground(x) + 12:.0f})"); put("scarf_asleep", a, 0, 0, .72, n == "FlowerStone", mat("depth"), name="Asleep"); put("scarf_awake", a, 0, 0, .72, n == "FlowerStone", name="Awake", modulate="Color(1, 1, 1, 0)")
W_ = node("Foes", "Node2D")
for x, y, kind, reach, guard in ((960, None, "husk", 90, 0), (1290, None, "husk", 60, 0), (3080, None, "husk", 110, 0), (3140, 700, "moth", 90, 0), (5960, None, "husk", 80, 0),
                              (8230, None, "husk", 60, 1), (20900, 1800, "pike", 200, 0), (21500, 1700, "pike", 160, 0), (21000, 1980, "pike", 180, 0), (23180, None, "husk", 90, 1), (23420, 1200, "moth", 80, 0)):
    node("Foe", "Node2D", W_, position=f"Vector2({x}, {ground(x) + 4 if y is None else y:.0f})", script=S.script("foe"), metadata__kind=f'"{kind}"', metadata__reach=float(reach), metadata__guard="true" if guard else "false")
node("Choked", "Node2D", position=f"Vector2(11482, {ground(11482) + 6:.0f})", script=S.script("choked"))
H = node("Hints", "Node2D")
for x, y, t, r in ((1560, 1130, "swim", 330), (8640, 340, "glide", 130)): node("Hint", "Marker2D", H, position=f"Vector2({x}, {y})", metadata__text=f'&"{t}"', metadata__reach=float(r))
# the tree as the water remembers it: hangs upside down below the still pool
M = node("Memory", "Node2D", position="Vector2(24360, 1470)", scale="Vector2(0.62, -0.62)", modulate="Color(1, 1, 1, 0)"); f = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))["mahua_wood"]["foot"]
for n, t in (("Crown", "mahua_crown"), ("Wood", "mahua_wood"), ("Leaves", "mahua_leaves"), ("Flowers", "mahua_flowers")): node(n, "Sprite2D", M, texture=S.tex(t), centered="false", offset=f"Vector2(-858, {-f:.0f})")

S.folk([(150, 1350), (2720, 3250), (5650, 6560), (8020, 8720), (10960, 11600), (22750, 26000)], ["tortoise", "slab_2", "langur", "pots"], ["kingfisher", "finch"], (0, 0, 2), 14, avoid=(1345,))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(300, {ground(300):.0f})")
Y = node("Waters", "Node2D")
for n, x, y, w, h, life, more in (("Pool", 1400, 985, 1270, 560, .42, {}), ("Gorge", 3300, 990, 2300, 1300, .40, dict(murk=0.0017)), ("Hollow", 560, 1930, 2764, 440, .46, dict(murk=0.0017)), ("Well", 6880, 1930, 1030, 185, .40, {}), ("Grey", 8762, 430, 2140, 720, .0, dict(foul="true")), ("River", 11702, 878, 7700, 240, .12, {}), ("Lake", 19404, 1500, 3300, 760, .20, {}), ("Still", 23602, 1470, 1600, 1060, .25, dict(mirror=.35))):
    node(n, "Node2D", Y, position=f"Vector2({x}, {y})", script=S.script("water"), size=f"Vector2({w}, {h})", life=life, **more)
for x, k, y in ((1950, 1, 985), (2380, 0, 985), (4540, 1, 990), (5400, 0, 990), (20800, 1, 1500), (21500, 0, 1500), (22000, 1, 1500), (25000, 1, 1470)): put(f"lily_{k}", Y, x, y - 58, .74, flip(), name="Lily")

# far away: the great tree, for one breath
E_ = node("Elsewhere", "Node2D", position="Vector2(40000, -700)", visible="false")
for x, k, s in ((-420, "a", 1.25), (120, "b", 1.15), (1420, "c", 1.2), (1980, "a", 1.3)): put(f"trunk_{k}_mid", E_, x, 1500, s, flip(), mat("depth", haze=.66))
S.rect("Rays", E_, -500, -500, 2900, 2000, mat("rays", strength=.8, count=6.0, seed=9.0)); S.rect("Mist", E_, -700, 500, 3300, 900, mat("mist", strength=.6, cloud=CLOUD))
for n, t, m in (("Wood", "mahua_wood", mat("mahua_light", True, life=0.0)), ("DryLeaves", "mahua_leaves_dry", mat("depth", wind=5.0))): node(n, "Sprite2D", E_, texture=S.tex(t), centered="false", material=m)
S.where["flower"] = "chapter1"; node("Blossom", "Sprite2D", E_, position="Vector2(716, 636)", texture=S.tex("flower"), offset="Vector2(0, 40)", scale="Vector2(0, 0)")

# ------------------------------------------------------------------ in front of her
L, at = S.layer("Front", -.32, MID); up = lambda c: way(c) - (way(c) - 1310) * -.32 * .55
dark = lambda b=2.0, w=6.0, an=1.0: mat("depth", wind=w, anchor=an, tint="Color(0.06, 0.10, 0.085, 1)")
c = 100
while c < W:
    q = c + R.uniform(-200, 200); c += 1350
    if 6700 < q < 8900 or 18900 < q < 22600 or 23300 < q < 25500: continue
    put(f"strands_{R.randrange(2)}", L, at(q), up(q) - 960 + R.uniform(-60, 0), R.uniform(.9, 1.1), flip(), dark(1.5, 7.0, 0.0))
for q in (500, 2900, 6000, 8300, 11200, 23000): put(R.choice(["fern_0", "tuft_0", "tuft_1"]) + "_soft", L, at(q), up(q) + 545, R.uniform(1.4, 1.8), flip(), dark())

S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -3, 20, .04, .16, "1.3, 1.35, 0.8, 0.7"); S.dust("FallingLeaves", 0, -300, 1300, 260, 12, 11.0, 16, 34, .26, .46, "1, 0.9, 0.62, 1", S.tex("leaf"), 90, False, 14)
S.dust("WellMotes", 7390, 1300, 420, 700, 60, 8.0, -4, 16, .05, .18, "1.5, 1.35, 0.7, 0.8", sway=12); S.dust("Spray", 19600, 1450, 130, 40, 90, 2.4, 260, 240, .10, .5, "0.8, 0.95, 0.9, 0.35", direction_="0"); S.nodes[-1] = S.nodes[-1].replace("direction_ = 0\n", "").replace("direction = Vector2(-1, 0.25)", "direction = Vector2(0.3, -1)")
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.06\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette"))
node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter2", "Chapter2", "chapter2"), "nodes")
