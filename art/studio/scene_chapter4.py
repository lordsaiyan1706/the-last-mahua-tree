"""Places Chapter 4 and writes game/scenes/chapter4.tscn.    python3 art/studio/scene_chapter4.py    (discards changes made by hand in Godot)"""
import json
from stage import *
BOOK = json.load(open(f"{ROOT}/game/assets/environment/chapter4/pieces.json")); ONE = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json")); LAND = BOOK["land"]; W, MID = 28200, 12000
WAY = [(-900, 640), (1720, 640), (3240, 590), (4700, 420), (6100, 520), (8800, 450), (10300, 640), (13380, 640), (15100, 600), (16800, 480), (18000, 520), (19900, 380), (21200, 600), (30500, 640)]


def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 640)
sky = lambda c: 15500 < c < 20900
Stage.untouched = staticmethod(lambda x: 21000 < x < 28600)          # Baghdev: his forest stays as it was painted
S = Stage(["golden", "chapter1", "chapter2", "front", "chapter4"], ground, 17); S.where.update({k: "chapter4" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "scarf_asleep", "scarf_awake", "gate", "platform_0", "platform_1", "platform_2")}); S.book.update({k: v for k, v in ONE.items() if k in S.where and S.where[k] == "chapter1"})
S.where["sprouts"] = "bloom"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air")); S.full("Stars", "Air", mat("stars", True, cloud=CLOUD))
S.forest(W, MID, way, bare=lambda c: .35, dark=lambda c: c > 2600, clear=lambda c: 9900 < c < 12900 or sky(c))
# over the sky there are no trees at all
import re
def in_sky(n):
    m = re.search(r'parent="(Distance|Far|Near)".*?position = Vector2\((-?\d+)', n, re.S)
    if not m: return False
    d = {"Distance": .80, "Far": .56, "Near": .26}[m[1]]; q = MID + (int(m[2]) - MID) / (1 - d) if d < 1 else int(m[2]); return 15700 < q < 20700
S.nodes[:] = [n for n in S.nodes if not in_sky(n)]

P = node("Path", "Node2D", metadata__depth=0.0)
poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; n = max(6, int((hi - lo) / 20)); lean = lambda y, top: 90 * (y - top) / (2000 - top); l = lambda y: lean(y, line[0][1]) if k else 0; r = lambda y: lean(y, line[-1][1]) if k < len(LAND) - 1 else 0
    top = [(lo + (hi - lo) * i / n, ground(lo + (hi - lo) * i / n) + 440) for i in range(n + 1)]; top = [(lo + l(top[0][1]), top[0][1])] + [p for p in top if lo + l(p[1]) < p[0] < hi - r(p[1])] + [(hi - r(top[-1][1]), top[-1][1])]
    if hi - lo > 700: node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly(top + [(hi - r(3000), 3000), (lo + l(3000), 3000)]))
for x, k, s in ((180, "a", .86), (1000, "b", .8), (2760, "c", .72), (6060, "a", .66), (9780, "b", .82), (10360, "c", .78), (11900, "a", .84), (12620, "b", .80), (15010, "c", .6), (21500, "a", .82), (22120, "b", .9), (23620, "c", 1.0), (25560, "a", 1.0)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.10, crest=.35))
for i, x in enumerate(range(9500, 13500, 430)): put(f"canopy_{'ab'[i % 2]}", P, x, -1240 + (i * 97) % 130, 1.0, i % 3 == 0, mat("depth", haze=.16 if i % 2 else .06, wind=4.0, anchor=0.0), name="Roof")
put("gate", P, 12990, ground(12990) + 14, 1.12, False, mat("depth"), name="Gate")
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0] - 60, 2000), (line[0][0] + 60, 2000)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(27900, 0)", rotation=-1.5707964, shape='SubResource("wall")')
node("GateBody", "StaticBody2D", position=f"Vector2(12990, {ground(12990) - 420:.0f})"); node("Shape", "CollisionShape2D", "GateBody", shape=S.box(120, 900))
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 90; y = ground(q)
    if y is None or abs(ground(q + 40, y) - ground(q - 40, y)) > 60: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .8), flip(), soft)
for x in (1240, 2900, 4700, 6120, 9900, 11960, 13180, 14960): put("fern_1", P, x, ground(x) + 8, .82, flip(), soft, name="Bush"); S.dust("BushFlies", x, ground(x) - 70, 90, 60, 14, 4.0, -4, 26, .07, .17, "1.5, 1.8, 0.6, 1", sway=26)
for x, k, s in ((520, "mushrooms_1", .6), (3080, "mushrooms_1", .5), (10760, "mushrooms_1", .7), (12420, "mushrooms_1", .6), (21700, "mushrooms_1", .7), (22600, "fern_1", .7)): put(k, P, x, None, s, flip(), mat("depth"))

# ------------------------------------------------------------------ what is there only in the light
J = node("Boughs", "Node2D")
for x, y, v in ((2140, 580, 1), (3680, 530, 1), (4180, 450, 1), (5190, 400, 1), (5650, 450, 1), (6760, 490, 1), (7210, 460, 1), (8240, 440, 0), (9260, 460, 1), (10830, 420, 1), (11060, 250, 1), (11240, 90, 1), (13800, 570, 1), (14350, 560, 1)):
    w = ONE[f"platform_{v}"]["walk"][2]; h = w / 2 - 10; pw = ONE[f"platform_{v}"]["size"][0]; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x}, {y})", script=S.script("light_bough"), metadata__half=float(h), **({"metadata__far": "true"} if 13400 < x < 14760 else {}))
    node("Wood", "Sprite2D", a, texture=S.tex(f"platform_{v}"), centered="false", offset=f"Vector2({-pw / 2:.0f}, -62)", material=mat("depth")); node("Dots", "Sprite2D", a, texture=S.tex(f"bough_{v}"), centered="false", offset=f"Vector2({-pw / 2 - 20:.0f}, -82)", material='SubResource("add")')
    S.solid("Shape", a, [(-h, 8), (-h + 40, 0), (0, -8), (h - 40, 2), (h, 12), (h, 28), (-h, 24)], True)
put("platform_0", P, 11360, 20, 1.0, False, mat("depth"), name="Bough"); S.nodes[-1] = re.sub(r"position = Vector2\([^)]*\)", "position = Vector2(11380, 34)", re.sub(r"offset = Vector2\([^)]*\)", "offset = Vector2(-310, -62)", S.nodes[-1])); S.solid("Ledge", B, [(11170, 42), (11210, 34), (11380, 26), (11560, 36), (11590, 46), (11590, 62), (11170, 58)], True)
for n, x, y, t in (("GateBud", 12920, 330, -1.2), ("FarBud", 14060, 380, 3.1416)): node(n, "Sprite2D", position=f"Vector2({x}, {y})", texture=S.tex("sprouts"), hframes=8, frame=7, offset="Vector2(0, 30)", scale="Vector2(0.95, 0.95)", rotation=t, modulate="Color(0.34, 0.38, 0.5, 1)")
node("NightStone", "Node2D", position=f"Vector2(10060, {ground(10060) + 12:.0f})"); put("scarf_asleep", "NightStone", 0, 0, .78, True, mat("depth"), name="Asleep"); put("scarf_awake", "NightStone", 0, 0, .78, True, name="Awake", modulate="Color(1, 1, 1, 0)")

# trees between him and her: he passes behind them, and behind the last ones he is gone
Z_ = node("Screen", "Node2D")
for x, k, s, f in ((24760, "c", .92, 0), (26120, "b", .90, 1), (27130, "c", 1.06, 0), (27310, "a", 1.10, 1), (27490, "b", 1.12, 0), (27660, "c", 1.05, 1)): put(f"trunk_{k}", Z_, x, ground(x) + 8, s, bool(f), mat("depth", haze=.03, crest=.35))
for i in range(60): x = 23700 + i * 72; put(R.choice(["tuft_0", "tuft_1", "tuft_2", "fern_0"]), Z_, x + R.uniform(-20, 20), ground(x) + 14, R.uniform(.35, .6), flip(), soft)
node("Vines", "Node2D"); C = node("Lights", "Node2D")
WAYS = json.load(open(f"{ROOT}/game/assets/environment/ways/pieces.json")); S.book.update(WAYS); S.where.update({k: "ways" for k in WAYS})          # the light that leads into another level looks different (ways.py)
for x in (420, 3120, 6260, 9760, 13280, 14860, 18020, 21420): door = "way_night" if x == 14860 else None; c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})", **(dict(metadata__way=f'"{door[4:]}"') if door else {})); put(door or "crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put(door + "_light" if door else "crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((700, 500), (980, 480), (1860, 420), (2140, 400), (2430, 420), (3380, 400), (3680, 360), (3930, 280), (4180, 280), (4640, 260), (5190, 230), (5420, 200), (5650, 280), (6760, 320), (7210, 290), (7660, 300), (8240, 270), (8810, 270), (9260, 290), (10300, 480), (11060, 80), (11400, -150), (11700, 480), (12500, 480), (13580, 380), (13800, 400), (14070, 480), (14350, 390),
             (15600, 440), (16320, 370), (16960, 310), (17540, 350), (18660, 330), (19370, 250), (19950, 180), (20600, 250), (22300, 480)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((4300, 60), (11240, -330), (19950, -20)): put("feather", Q, x, y, .66, name="Feather")
Z = node("Foes", "Node2D")
for x, y, kind, reach in ((860, None, "husk", 90), (2960, None, "husk", 60), (4980, 200, "moth", 90), (10480, None, "husk", 80), (12620, None, "husk", 90)): node("Foe", "Node2D", Z, position=f"Vector2({x}, {ground(x) + 4 if y is None else y:.0f})", script=S.script("foe"), metadata__kind=f'"{kind}"', metadata__reach=float(reach), metadata__guard="false")
node("Hints", "Node2D")
S.folk([(150, 1650), (2700, 3200), (9100, 13000), (14200, 14900), (21400, 22800)], ["slab_1", "porcupine", "langur"], ["owl"], (0, 0, 1), 28, avoid=(10330, 10560, 10790, 11130, 11360, 11590, 11970, 12200, 12430, 12690, 12920, 13150))                    # none past 22800: that is Baghdev's
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(240, {ground(240):.0f})")

L, at = S.layer("Front", -.32, MID); up = lambda c: way(c) - (way(c) - 1310) * -.32 * .55; c = 100
while c < W:
    q = c + R.uniform(-200, 200); c += 1450
    if 9700 < q < 13300 or 14800 < q < 21300: continue
    put(f"twigs_{R.randrange(2)}", L, at(q), up(q) - 1130 + R.uniform(-60, 0), R.uniform(.95, 1.1), flip(), mat("depth", wind=6.0, anchor=0.0, tint="Color(0.03, 0.05, 0.09, 1)"))
S.dust("Pollen", 0, 0, 1300, 700, 60, 10.0, -3, 20, .04, .14, "0.6, 0.8, 1.4, 0.7"); S.dust("FallingLeaves", 0, -300, 1300, 260, 8, 11.0, 16, 30, .22, .40, "0.6, 0.7, 0.9, 1", S.tex("leaf"), 90, False, 14)
S.dust("Fireflies", 0, 0, 1300, 420, 34, 6.0, -4, 34, .06, .16, "1.3, 1.6, 0.6, 0.8", sway=30)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.80\nglow_bloom = 0.06\nglow_hdr_threshold = 0.80\nadjustment_enabled = true\nadjustment_contrast = 1.05\nadjustment_saturation = 1.10\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 500)", zoom="Vector2(1.25, 1.25)")
node("Dark", "CanvasLayer", layer=3); S.full("Night", "Dark", mat("dark", True))
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("chapter4", "Chapter4", "chapter4"), "nodes")
