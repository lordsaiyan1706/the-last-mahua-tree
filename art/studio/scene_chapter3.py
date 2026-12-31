"""Places Chapter 3 and writes game/scenes/chapter3.tscn.    python3 art/studio/scene_chapter3.py    (discards changes made by hand in Godot)"""
import json
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter3/pieces.json")); LAND = BOOK["land"]; W, MID = 26000, 13000
WAY = [(-900, 900), (1500, 900), (1900, 470), (2620, 466), (4480, 480), (6000, 470), (7600, 520), (8250, 400), (8560, -560), (9700, -560), (10500, -540), (11600, -380), (12500, -130), (14000, 60), (14900, 210), (16500, 330), (17300, 460), (18800, 520), (19600, 520), (20300, 300), (21000, 640), (27500, 640)]


def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 900)
S = Stage(["golden", "chapter1", "chapter2", "front", "chapter3"], ground, 13); S.where.update({k: "chapter3" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({"deer": "chapter1", "birds": "chapter1", "flower": "chapter1", "feather": "chapter1", "crook": "chapter1", "crook_light": "chapter1", "scarf_asleep": "chapter1", "scarf_awake": "chapter1"})
S.book.update({k: v for k, v in json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json")).items() if k in ("deer", "birds", "crook", "crook_light", "flower", "feather", "scarf_asleep", "scarf_awake")})
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))

# ------------------------------------------------------------------ the grove, in three planes
for name, d, step, kind, haze, size, drop in (("Distance", .80, 250, "_far", .82, (.42, .60), 120), ("Far", .56, 330, "_mid", .56, (.66, .84), 170), ("Near", .26, 560, "", .24, (.92, 1.08), 150)):
    L, at = S.layer(name, d, MID); up = lambda c: way(c) - (way(c) - 230 - 1080) * d * .55; D = dict(haze=haze, sink=1.0); near = name == "Near"; c = -400
    while c < W + 500:
        q = c + R.uniform(-.3, .3) * step; c += step
        if near and (22200 < q < 24100 or R.random() < .15): continue
        put(f"clump_{R.randrange(3)}{kind}", L, at(q), up(q) + drop + R.uniform(0, 60), R.uniform(*size), flip(), mat("depth", wind={"_far": 1.0, "_mid": 2.0, "": 4.0}[kind], **D))
        if kind != "_far" and R.random() < .8: put(f"clump_{R.randrange(3)}{kind}", L, at(q + step * .3), up(q) - 1050, R.uniform(*size), flip(), mat("depth", wind=3.0, haze=haze))
    c = -400
    while c < W + 500:
        q = c + R.uniform(-160, 160); c += 760
        if near and 22200 < q < 24100: continue
        put(f"crown_{R.randrange(2)}{kind}", L, at(q), up(q) - {"_far": 900, "_mid": 1010, "": 1090}[kind] + R.uniform(-60, 60), R.uniform(.9, 1.15), flip(), mat("depth", haze=haze - .05, wind={"_far": 3.0, "_mid": 5.0, "": 8.0}[kind], anchor=0.0))
    for c in range(0, W, 2400):
        x0, x1, y = at(c - 300), at(c + 2700), up(c + 1200); S.rect("Mist", L, x0 - 700, y - 330, x1 - x0 + 1400, 760, mat("mist", strength={"_far": .8, "_mid": .7, "": .4}[kind], cloud=CLOUD))
        if c < 8000 or c > 20000: S.rect("Rays", L, x0, y - 1420, x1 - x0, 1560, mat("rays", strength=.65 if near else .85, count=float(6 + c // 2400 % 3), seed=float(c % 97)))

P = node("Path", "Node2D", metadata__depth=0.0)
poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; n = max(6, int((hi - lo) / 20)); lean = lambda y, top: 90 * (y - top) / (2300 - top); l = lambda y: lean(y, line[0][1]) if k else 0; r = lambda y: lean(y, line[-1][1]) if k < len(LAND) - 1 else 0
    top = [(lo + (hi - lo) * i / n, ground(lo + (hi - lo) * i / n) + 470) for i in range(n + 1)]; top = [(lo + l(top[0][1]), top[0][1])] + [p for p in top if lo + l(p[1]) < p[0] < hi - r(p[1])] + [(hi - r(top[-1][1]), top[-1][1])]
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly(top + [(hi - r(3200), 3200), (lo + l(3200), 3200)]))
# bamboo standing on the path itself; the storm fells some of it behind the rider
for x, s in ((150, .8), (1010, .72), (2330, .7), (5300, .74), (7850, .7), (9080, .72), (22120, .8), (24250, .82), (25100, .85)): put(f"clump_{R.randrange(3)}", P, x, ground(x) + 60, s, flip(), mat("depth", haze=.08, wind=4.0))
for x in (10500, 11050, 11650, 12250, 13200, 13720, 14450, 15650, 16250, 16950, 18050, 18500, 19150):
    put(f"clump_{R.randrange(3)}", P, x, ground(x) + 80, .66, flip(), mat("depth", haze=.14, wind=6.0, tint="Color(0.72, 0.80, 0.80, 1)"), name="Felled", metadata__way=1.0); S.nodes[-1] = S.nodes[-1].replace("]\n", ' groups=["topple"]]\n', 1)
for x in (22260, 22620, 23060, 23420, 23800, 24080): put("painted_cane", P, x, ground(x) - 1440, .96, False, None, name="Painted", modulate="Color(0.34, 0.36, 0.38, 1)")
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0], 2300), (line[0][0], 2300)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(25650, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 96; y = ground(q)
    if y is None or abs(ground(q + 40, y) - ground(q - 40, y)) > 60: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .8), flip(), soft)
for q, k, s in ((330, "fern_1", .6), (1350, "mushrooms_1", .6), (2200, "mushrooms_1", .5), (5000, "fern_1", .6), (5750, "mushrooms_1", .6), (7720, "fern_1", .5), (9420, "mushrooms_1", .6), (21800, "fern_1", .6), (24700, "mushrooms_1", .7)): put(k, P, q, None, s, flip(), soft if "mush" not in k else mat("depth"))

# ------------------------------------------------------------------ things that answer her
node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x in (1020, 2230, 4760, 7760, 9260, 21700, 25000): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("BambooStone", "Node2D", position=f"Vector2(1220, {ground(1220) + 12:.0f})"); put("scarf_asleep", K, 0, 0, .78, True, mat("depth"), name="Asleep"); put("scarf_awake", K, 0, 0, .78, True, name="Awake", modulate="Color(1, 1, 1, 0)")
Y = node("Swings", "Node2D")
for x, y, h in ((2960, -90, 450), (3500, -110, 450), (4040, -100, 450)): node("Rope", "Node2D", Y, position=f"Vector2({x}, {y})", script=S.script("rope"), metadata__length=float(h))
B_ = json.load(open(f"{ROOT}/game/assets/environment/banyan/pieces.json")); S.book.update(B_); S.where.update({k: "banyan" for k in B_})          # what the roots hang from (banyan.py)
LB = node("Limb", "Node2D", position="Vector2(2640, -612)")
for i in range(2): node("Piece", "Sprite2D", LB, position=f"Vector2({i * 990}, 0)", texture=S.tex(f"limb_{i}"), centered="false", material=mat("depth"))
for x, h, y in ((1560, 440, None), (8390, 420, 60)): node("Bend", "Node2D", Y, position=f"Vector2({x}, {(ground(x) if y is None else y) + 8:.0f})", script=S.script("bend"), metadata__height=float(h))
D = node("Lifts", "Node2D")
def deck(name, x, y, n=0, **meta):
    w = BOOK[f"deck_{n}"]["size"][0]; h = (w - 60) / 2; a = node(name, "StaticBody2D", D, position=f"Vector2({x}, {y})", script=S.script("drifter"), metadata__half=float(h), metadata__pace=meta.get("pace", 5.0), metadata__rise=meta.get("rise", 0.0))
    node("Picture", "Sprite2D", a, texture=S.tex(f"deck_{n}"), centered="false", offset=f"Vector2({-w / 2:.0f}, -33)", material=mat("depth")); S.solid("Shape", a, [(-h, 2), (h, 2), (h, 20), (-h, 20)], True)
deck("Deck", 6820, 430, 1); deck("Lift", 8120, 300, 0, rise=160.0, pace=6.4); deck("Deck", 8380, 66, 0); deck("Lift", 8080, -330, 0, rise=150.0, pace=6.0)
F = node("Flowers", "Node2D")
for x, y in ((520, 760), (1560, 330), (1700, 130), (1850, 250), (2960, 240), (3230, 170), (3500, 240), (3770, 170), (4040, 240), (4300, 260), (5400, 330), (6250, 300), (6500, 260), (7150, 260), (7400, 330), (8120, 30), (8390, -300), (8260, -560), (8470, -720), (9500, -700),
             (10700, -760), (10950, -740), (11500, -590), (11900, -470), (12710, -420), (13350, -190), (13900, -120), (15120, -80), (15750, 90), (16400, 150), (17510, 170), (18250, 300), (18900, 330), (20000, 60), (20250, 10), (20500, 60), (20750, 190), (21900, 500), (24500, 490), (25300, 480)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((3500, 480), (6820, 130), (8560, -960)): put("feather", Q, x, y, .66, name="Feather")
G = node("Birds", "Node2D")
for x in (420, 2100, 5100, 9450, 24800, 25200): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {ground(x) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
node("Steed", "Sprite2D", position=f"Vector2(10060, {ground(10060) + 4:.0f})", texture=S.tex("deer"), hframes=5, vframes=5, centered="false", offset="Vector2(-180, -272)", scale="Vector2(1.12, 1.12)")
Z = node("Foes", "Node2D")
for x, y, kind, reach, guard in ((640, None, "husk", 90, 0), (860, 660, "moth", 90, 0), (2450, None, "stalk", 0, 0), (4950, None, "husk", 90, 0), (5250, None, "stalk", 0, 0), (5650, None, "husk", 80, 1), (7980, None, "stalk", 0, 0), (8700, None, "husk", 60, 0), (8960, -800, "moth", 90, 0), (9560, None, "husk", 70, 0), (9800, None, "husk", 60, 0), (12150, None, "husk", 40, 0), (16700, None, "husk", 40, 0), (18950, None, "stalk", 0, 0)):
    node("Foe", "Node2D", Z, position=f"Vector2({x}, {ground(x) + 4 if y is None else y:.0f})", script=S.script("foe"), metadata__kind=f'"{kind}"', metadata__reach=float(reach), metadata__guard="true" if guard else "false")
for x in (10900, 11400, 13400, 13950, 14480, 15800, 16250, 18150, 18600): put("fallen", Z, x, ground(x) + 12, .78, flip(), mat("depth"), name="Hurdle", script=S.script("hurdle"))
node("PaleMoth", "Node2D", position="Vector2(23160, -120)", script=S.script("moth_queen"))
U = node("Wind", "Node2D")
for x0, x1, y0, y1, push, beat in ((6020, 7580, -60, 900, 250.0, 5.2),):
    a = node("Gust", "Area2D", U, position=f"Vector2({(x0 + x1) / 2}, {(y0 + y1) / 2})", script=S.script("gust"), metadata__push=push, metadata__beat=beat); node("Shape", "CollisionShape2D", a, shape=S.box(x1 - x0, y1 - y0)); S.rect("Threads", a, (x0 - x1) / 2, (y0 - y1) / 2, x1 - x0, y1 - y0, mat("stream", speed=520.0, cloud=CLOUD))
H = node("Hints", "Node2D")
for x, t, r in ((1500, "bend", 130), (2520, "swing", 130), (5900, "glide", 130), (1330, "double", 80)): node("Hint", "Marker2D", H, position=f"Vector2({x}, {ground(x):.0f})", metadata__text=f'&"{t}"', metadata__reach=float(r))
S.folk([(150, 1700), (1800, 2560), (4300, 9300), (20600, 26000)], ["porcupine", "peacock", "slab_1", "fawn", "langur", "stag"], ["parrot", "owl"], (2, 1, 0), 21)
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(260, {ground(260):.0f})")

near = mat("depth", wind=3.0, anchor=0.0, tint="Color(0.09, 0.15, 0.085, 1)", opacity=.72)
L, at = S.layer("Front", -.32, MID); up = lambda c: way(c) - (way(c) - 1310) * -.32 * .55; dark = lambda w=8.0, an=0.0: mat("depth", wind=w, anchor=an, tint="Color(0.05, 0.085, 0.06, 1)"); c = 100
while c < W:
    q = c + R.uniform(-200, 200); c += 1500
    if 2500 < q < 4600 or 6200 < q < 9300 or 10000 < q < 21300 or 22000 < q < 24300: continue
    if n_ := (int(q // 1500) % 2): continue
    put(f"canes_{R.randrange(2)}", L, at(q), up(q) - 1010, 1.0, flip(), near)
for q in range(11900, 19000, 2700): put("canes_1", L, at(q), way(q) - (way(q) - 1310) * -.32 * .55 - 1010, 1.0, q // 2700 % 2 == 0, near)          # on the ride they whip past, one at a time
S.dust("Pollen", 0, 0, 1300, 700, 90, 10.0, -3, 20, .05, .18, "0.9, 1.5, 0.5, 0.8"); S.dust("FallingLeaves", 0, -300, 1300, 260, 22, 9.0, 26, 90, .24, .44, "0.8, 1, 0.5, 1", S.tex("leaf"), 160, False, 20)
S.dust("Fireflies", 0, 0, 1300, 420, 46, 6.0, -4, 34, .10, .24, "1.4, 1.8, 0.6, 0.9", sway=30)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.75\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.07\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.25, 1.25)")
S.sub.append('[sub_resource type="CanvasItemMaterial" id="mul"]\nblend_mode = 3\n'); node("Storm", "CanvasLayer", layer=3); S.full("Gloom", "Storm", 'SubResource("mul")'); S.full("Rain", "Storm", mat("rain", True, power=0.0)); node("Flash", "ColorRect", "Storm", anchors_preset=15, anchor_right=1.0, anchor_bottom=1.0, mouse_filter=2, color="Color(0.78, 0.86, 1, 0)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter3", "Chapter3", "chapter3"), "nodes")
