"""Places "The Night Garden" and writes game/scenes/garden.tscn.    python3 art/studio/scene_garden.py    (discards changes made by hand in Godot)
It is always night here. Kept light reaches 480; boughs of the dark must stand further than that from the flower that keeps it."""
import json, re
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, FOUR, ONE = J_("garden"), J_("chapter4"), J_("chapter1"); LAND = BOOK["land"]; W, MID = 18400, 9000
def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: 900 if c < 12300 else (900 - 620 * min(1, (c - 12300) / 700))
S = Stage(["golden", "chapter1", "chapter4", "garden"], ground, 53); S.where.update({k: "chapter4" for k in ("moonstem", "moonflower", "bough_0", "bough_1")}); S.where.update({k: "garden" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "platform_0", "platform_1", "platform_2")}); S.book.update({k: v for k, v in ONE.items() if k in S.where and S.where[k] == "chapter1"}); S.where["sprouts"] = "bloom"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air")); S.full("Stars", "Air", mat("stars", True, cloud=CLOUD))
S.forest(W, MID, way, bare=lambda c: .35, dark=lambda c: True, clear=lambda c: 11900 < c < 12900 or 15000 < c < 18000)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; n = max(6, int((hi - lo) / 60)); low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 330
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([(lo + (hi - lo) * i / n, low(lo + (hi - lo) * i / n)) for i in range(n + 1)] + [(hi - (90 if k < len(LAND) - 1 else 0), 3000), (lo + (90 if k else 0), 3000)]))
for x, k, s in ((180, "a_plain", .86), (1050, "b", .8), (3000, "c_plain", .8), (5050, "a", .8), (5560, "b_plain", .7), (7300, "c_plain", .8), (8400, "a_plain", .8), (9200, "b", .8), (10350, "c_plain", .8), (11600, "a_plain", .85), (13000, "b_plain", .82), (14300, "c_plain", .9), (17150, "a_plain", .9), (18150, "b", .9)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.10, crest=.35))
for q, v in BOOK.items():
    if q.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(q), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for k, line in enumerate(LAND):
    if k == 3:                                                                             # a wall in it: in pieces, so that the shape stays whole
        L_ = [tuple(p) for p in line]
        for part in pieces(L_): S.solid("Land", B, part + [(part[-1][0], 2200), (part[0][0], 2200)])
    else: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0] - 60, 2200), (line[0][0] + 60, 2200)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(18200, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 90; y = ground(q)
    if y is None or max(abs((ground(q + o) or y) - y) for o in (-44, 44)) > 30: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .8), flip(), soft)
BUSH = (520, 1240, 2860, 5420, 7280, 9260, 10960, 12960, 14700)
for x in BUSH: put("fern_1", P, x, ground(x) + 8, .82, flip(), soft, name="Bush"); S.dust("BushFlies", x, ground(x) - 70, 90, 60, 14, 4.0, -4, 26, .07, .17, "1.5, 1.8, 0.6, 1", sway=26)
for x, k in ((860, 0), (3080, 1), (11420, 2)): put(f"night_{k}", ".", x, ground(x) + 6, .72, False, mat("depth"), name="Told")

# ------------------------------------------------------------------ what is there only in the light, and what is there only in the dark
J = node("Boughs", "Node2D")
def bough(x, y, v, shy=False, far=True):
    w = ONE[f"platform_{v}"]["walk"][2]; h = w / 2 - 10; pw = ONE[f"platform_{v}"]["size"][0]; a = node("Bough", "StaticBody2D", J, position=f"Vector2({x}, {y})", script=S.script("light_bough"), metadata__half=float(h), **({"metadata__shy": "true"} if shy else {"metadata__far": "true"} if far else {}))
    node("Wood", "Sprite2D", a, texture=S.tex(f"shy_{v}" if shy else f"platform_{v}"), centered="false", offset=f"Vector2({-pw / 2:.0f}, -62)", material=mat("depth")); node("Dots", "Sprite2D", a, texture=S.tex(f"rose_{v}" if shy else f"bough_{v}"), centered="false", offset=f"Vector2({-pw / 2 - 20:.0f}, -82)", material='SubResource("add")')
    S.solid("Shape", a, [(-h, 8), (-h + 40, 0), (0, -8), (h - 40, 2), (h, 12), (h, 28), (-h, 24)], True)
for x, y in ((1860, 860), (2350, 840)): bough(x, y, 1)                                      # shown by the first flower
for x, y in ((4060, 870), (4520, 850), (4300, 570)): bough(x, y, 1, True)                   # there in the dark; the high one leads to a feather
bough(6060, 860, 1); bough(6700, 850, 1, True)                                              # one of each
bough(11760, 610, 1)                                                                         # shown by the flower on the wall ...
for x, y in ((12080, 690), (12380, 500), (12330, 330)): bough(x, y, 1, True)                # ... which hides these
for x, y in ((15640, 250), (16120, 210), (16600, 250)): bough(x, y, 1, True)                # the last crossing

# flowers that keep a light: name, where the bowl is, how tall the stem
G = node("Lanterns", "Node2D")
for x, y in ((2100, 640), (3350, 640), (5900, 640), (8560, 440), (11000, 640), (15080, -330)):
    a = node("Lantern", "Node2D", G, position=f"Vector2({x}, {y})"); node("Art", "Sprite2D", a, texture=S.tex("lantern"), hframes=2, centered="false", offset="Vector2(-130, -104)", scale="Vector2(0.62, 0.62)", material=mat("depth", wind=1.6))
    g_ = ground(x); base = y + 194                                                             # what holds it up: a long stem to the ground, or a root hanging from above
    if g_ and g_ > base: node("Stem", "Line2D", G, points=f"PackedVector2Array({x + 12}, {base - 6}, {x + 26}, {(base + g_) / 2:.0f}, {x + 8}, {g_ + 10:.0f})", width=9.0, default_color="Color(0.16, 0.26, 0.27, 1)", joint_mode=2)
    else: node("Stem", "Line2D", G, points=f"PackedVector2Array({x + 12}, {base - 6}, {x + 40}, {base + 180}, {x + 6}, {base + 420}, {x + 30}, 2100)", width=10.0, default_color="Color(0.13, 0.22, 0.24, 1)", joint_mode=2)
# moonflowers: two that can be pushed, two that hang high, one rooted low
def flower_on(parent, y): node("Stem", "Sprite2D", parent, texture=S.tex("moonstem"), centered="false", offset="Vector2(-100, -30)", scale="Vector2(0.62, 0.62)", position=f"Vector2(0, {y})", material=mat("depth")); node("Head", "Sprite2D", parent, texture=S.tex("moonflower"), hframes=2, centered="false", offset="Vector2(-130, -150)", scale="Vector2(0.60, 0.60)", position=f"Vector2(0, {y})")
for name, x in (("CartA", 7520), ("CartB", 13150)):
    c = node(name, "CharacterBody2D", position=f"Vector2({x}, {ground(x):.0f})", script=S.script("push_stone")); flower_on(c, -290); node("Art", "Sprite2D", c, texture=S.tex("planter"), centered="false", offset="Vector2(-95, -174)", material=mat("depth")); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))
c = node("Stone", "CharacterBody2D", position=f"Vector2(11090, {ground(11090):.0f})", script=S.script("push_stone")); node("Art", "Sprite2D", c, texture=S.tex("planter"), centered="false", offset="Vector2(-95, -174)", material=mat("depth"), modulate="Color(1.1, 0.95, 0.85, 1)"); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))
H = node("Fixed", "Node2D")
for name, x, y in (("HighA", 10000, 60), ("Low", 11250, 800), ("HighB", 14000, -510)):
    a = node(name, "Node2D", H, position=f"Vector2({x}, {y})")
    if name == "Low": flower_on(a, 0)
    else: node("Stem", "Line2D", a, points=f"PackedVector2Array(-10, -10, -60, -160, -20, -420, -70, -900)", width=12.0, default_color="Color(0.14, 0.24, 0.25, 1)", joint_mode=2); node("Head", "Sprite2D", a, texture=S.tex("moonflower"), hframes=2, centered="false", offset="Vector2(-130, -150)", scale="Vector2(0.60, 0.60)")
# buds that open a gate for as long as light is on them
for n, x, y, t in (("BudA", 8800, 610, -1.35), ("BudB", 10550, 610, -1.35), ("BudC", 14500, -10, -1.35), ("BudD", 15040, 20, -1.2)): node(n, "Sprite2D", position=f"Vector2({x}, {y})", texture=S.tex("sprouts"), hframes=8, frame=7, offset="Vector2(0, 30)", scale="Vector2(0.95, 0.95)", rotation=t, modulate="Color(0.34, 0.38, 0.5, 1)")
for n, x in (("GateA", 8950), ("GateB", 10700), ("GateC", 14650), ("GateD", 15200)):
    a = node(n, "StaticBody2D", position=f"Vector2({x}, {ground(x):.0f})"); put("gate", a, 0, 14, 1.12, False, mat("depth"), name="Art"); put("gate", a, 0, -420, 1.0, True, mat("depth"), name="Upper"); node("Shape", "CollisionShape2D", a, position="Vector2(0, -430)", shape=S.box(110, 900))
put("lamp_flower", ".", 12250, 900, .9, False, None, name="LampFlower"); S.nodes[-1] = S.nodes[-1].replace("texture =", "hframes = 2\ntexture =").replace("offset = Vector2(-420,", "offset = Vector2(-210,")
for n in ("great_asleep", "great_awake"): put(n, ".", 17520, 300, .86, False, None, name="Asleep" if n.endswith("asleep") else "Awake", **({"modulate": "Color(1, 1, 1, 0)"} if n.endswith("awake") else {}))

node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x in (420, 2960, 5000, 7180, 10850, 12800, 14820, 16990): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
for x, y in ((700, 740), (1300, 740), (1860, 690), (2100, 640), (2350, 670), (3400, 740), (4060, 700), (4290, 690), (4520, 680), (5200, 740), (5600, 740), (6060, 690), (6380, 680), (6700, 680), (7400, 740), (8200, 740), (9100, 740), (9700, 740), (10200, 740), (11150, 740), (11600, 740), (12080, 520), (12380, 330), (12330, 160), (12750, 120), (13400, 120), (14200, 120), (14900, 110), (15640, 80), (16120, 40), (16600, 80), (17100, 110)): put("flower", K, x, y, .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((4300, 430), (11760, 470), (15640, -60)): put("feather", Y, x, y, .66, name="Feather")
O = node("Foes", "Node2D")
for x, reach in ((5300, 80), (9750, 90)): node("Foe", "Node2D", O, position=f"Vector2({x}, {ground(x) + 4:.0f})", script=S.script("foe"), metadata__kind='"husk"', metadata__reach=float(reach))
node("Hints", "Node2D")
S.folk([(150, 1400), (4900, 5700), (9000, 10400), (17800, 18100)], ["porcupine", "langur", "fawn"], ["owl"], (0, 0, 1), 9, every=1300, avoid=(860, 3080, 9450, 10000, 10550, 5420, 9260))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(240, {ground(240):.0f})")
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 60, 10.0, -3, 20, .04, .14, "0.6, 0.8, 1.4, 0.7"); S.dust("FallingLeaves", 0, -300, 1300, 260, 8, 11.0, 16, 30, .22, .40, "0.6, 0.7, 0.9, 1", S.tex("leaf"), 90, False, 14)
S.dust("Fireflies", 0, 0, 1300, 420, 26, 6.0, -4, 34, .06, .16, "1.3, 1.6, 0.6, 0.8", sway=30)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.80\nglow_bloom = 0.06\nglow_hdr_threshold = 0.80\nadjustment_enabled = true\nadjustment_contrast = 1.05\nadjustment_saturation = 1.10\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.25, 1.25)")
node("Dark", "CanvasLayer", layer=3); S.full("Night", "Dark", mat("dark", True))
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("garden", "Garden", "garden"), "nodes")
