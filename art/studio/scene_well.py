"""Places "The Stepped Well" and writes game/scenes/well.tscn.    python3 art/studio/scene_well.py    (discards changes made by hand in Godot)
A centre with three ways out of it, and a climb above. Heights: ground 900, the well's floor 1900, the water-bridge -1000, the top -2020.
She can jump 470 high; walls that must stop her are 700 or more, for she may stand on a stone (152)."""
import json
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, FIVE, ONE = J_("well"), J_("chapter5"), J_("chapter1"); LAND = BOOK["land"]; W, MID = 14000, 7000
OLD = ("gateway_then", "gateway_now", "span_then", "span_now", "slab_then", "slab_now", "pillar_0", "pillar_1", "pillar_2", "cube", "plate", "door", "hut_0", "hut_1")
def ground(x, gap=None):
    for (a, b), (c, d) in zip(LAND[0], LAND[0][1:]):
        if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: 900 if c > 2500 else 500
S = Stage(["golden", "chapter1", "chapter5", "well"], ground, 41); S.where.update({k: "chapter5" for k in OLD}); S.where.update({k: "well" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "platform_0", "platform_1", "platform_2")}); S.where.update({k: "village" for k in ("gatherer", "gatherer_b", "child", "boy", "elder", "painter", "waiting", "carrier", "mural_worn", "mural_tree", "mural_deer", "mural_birds", "mural_people")})
V_ = J_("village"); S.book.update({k: V_[k] for k in ("gatherer", "gatherer_b", "child", "boy", "elder", "painter", "waiting", "carrier")})
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))
S.forest(W, MID, way, bare=lambda c: .25, clear=lambda c: 5600 < c < 9100)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"; D = lambda **k: mat("depth", toned=1.0, **k)
lo, hi = LAND[0][0][0], LAND[0][-1][0]; n = 90; low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 330
node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([(lo + (hi - lo) * i / n, low(lo + (hi - lo) * i / n)) for i in range(n + 1)] + [(hi, 3600), (lo, 3600)]))
# the well's far wall, so that it is a place and not a window
for k in range(2): node("Shaft", "Sprite2D", P, position=f"Vector2({5680 + k * 1646}, 880)", texture=S.tex(f"shaft_{k}"), centered="false", material=mat("depth", haze=.05))
for x, k, s, h, f in ((1300, 0, .8, .12, 0), (3350, 1, .86, .12, 1), (5150, 0, .74, .10, 0), (9350, 1, .8, .12, 1), (12700, 0, .95, .10, 0), (13500, 1, .8, .14, 1)): put(f"hut_{k}", P, x, ground(x) + 8, s, bool(f), mat("depth", haze=h), name="Hut")
for x, k, s in ((250, "c_plain", .9), (3850, "b_plain", .8), (9150, "a", .74), (11700, "b", .8), (13250, "c_plain", .9), (13850, "a_plain", .9)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.10, crest=.35))
for q, v in BOOK.items():
    if q.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(q), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D"); L_ = [tuple(p) for p in LAND[0]]
for part in pieces(L_): S.solid("Land", B, part + [(part[-1][0], 2600), (part[0][0], 2600)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(120, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(13650, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 92; y = ground(q)
    if y is None or max(abs(ground(q + o, y) - y) for o in (-44, 44)) > 30 or y > 1800: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .8), flip(), soft)

# the water-bridge over the well, and the terrace above it. Always there.
for x, y, s in ((5240, -1046, 1.0), (6705, -1046, 1.0), (6130, -2082, 1.36)): node("Arcade", "Sprite2D", ".", position=f"Vector2({x}, {y})", scale=f"Vector2({s}, {s})", texture=S.tex("arcade"), centered="false", material=D())
A = node("Heights", "StaticBody2D")
def ledge(x0, x1, y, h=30): node("Shape", "CollisionShape2D", A, position=f"Vector2({(x0 + x1) / 2:.0f}, {y + h / 2:.0f})", shape=S.box(x1 - x0, h), one_way_collision="true")
ledge(5250, 8192, -1000, 40); ledge(6140, 8160, -2020, 40)
# the island: a great standing pillar in the middle of the well, with earth on its head
put("pillar_0", ".", 7430, 1916, 1.62, False, D(), name="Island"); ledge(7292, 7608, 960, 26)
for x, p_, q in ((7330, "bush_0", .30), (7575, "bush_1", .30), (7390, "tuft_0", .8), (7520, "tuft_1", .8), (7460, "tuft_2", .8), (7300, "tuft_1", .7), (7600, "tuft_0", .7)): put(p_, ".", x, 976, q, flip(), mat("depth", wind=5.0, bend=16.0), name="IslandGreen")
for x, y in ((5080, 236), (9560, 330), (6450, 560)):                                   # nooks, each with a feather
    node("Nook", "Sprite2D", ".", position=f"Vector2({x - 200}, {y - 28})", texture=S.tex("slab_now"), centered="false", material=D()); ledge(x - 176, x + 176, y, 24)
Z = node("Patterns", "Node2D", position="Vector2(6330, -2700)", scale="Vector2(0.72, 0.64)"); node("Stone", "Sprite2D", Z, texture=S.tex("mural_worn"), centered="false", modulate="Color(0.66, 0.66, 0.68, 1)")
node("Well", "Sprite2D", Z, texture=S.tex("well_full", "story"), centered="false", modulate="Color(0.86, 0.82, 0.76, 1)", material=mat("grow", True, grown=0.0))          # what is painted up here is what lies below
for i, x in enumerate(range(6360, 7960, 330)): put(("bough", "canopy_b", "canopy_a")[i % 3], ".", x, -2700 + 60 + 20 * (i % 2), .34, i % 2 == 0, mat("depth", haze=.05, wind=3.0), name="Overgrown")
for x, k, f in ((6320, 0, 0), (7920, 2, 1)): put(f"pillar_{k}", ".", x, -2006, 1.15, bool(f), D(), name="Post")
for x, y, s in ((5000, -1500, .7), (8650, -1250, .8), (8500, -2150, .7), (5650, -2350, .6)): put(R.choice(["canopy_a", "canopy_b"]), "Path", x, y, s, flip(), mat("depth", haze=.22, wind=3.0), name="Crown")

# ------------------------------------------------------------------ what is only there then, or only there now
T = node("Times", "Node2D")
def thing(name, then, x, y, piece, at, size=None, shape_at=(0, 0), s=1.0, one_way=False, frames=0, turned=False, **meta):
    a = node(name, "StaticBody2D", T, position=f"Vector2({x}, {y})", script=S.script("then"), metadata__then="true" if then else "false", **{f"metadata__{k}": v for k, v in meta.items()}); sx, sy = s if isinstance(s, tuple) else (s, s)
    if piece: node("Art", "Sprite2D", a, texture=S.tex(piece), centered="false", offset=f"Vector2({at[0]}, {at[1]})", scale=f"Vector2({-sx if turned else sx}, {sy})", material=D(), **(dict(hframes=frames) if frames else {}))
    if size: node("Shape", "CollisionShape2D", a, position=f"Vector2({shape_at[0]}, {shape_at[1]})", shape=S.box(*size), **(dict(one_way_collision="true") if one_way else {}))
    return a


rubble = lambda name, x, y, **m: (thing(name + "Passage", True, x, y, "gateway_then", (-380, -870), s=(.62, .86)), thing(name, False, x, y, "gateway_now", (-380, -870), (380, 720), (0, -360), s=(.62, .95), **m), thing(name + "Mended", False, x, y, "gateway_then", (-380, -870), s=(.62, .86), after='"mended"') if m else None)
def shut(name, x, y, **m):
    a = thing(name, True, x, y, "gateway_then", (-380, -870), (380, 720), (0, -360), s=(.62, .86), **m); node("Leaf", "Sprite2D", a, texture=S.tex("door"), centered="false", offset="Vector2(-110, -590)", scale="Vector2(0.84, 0.66)", material=D())
def tree(tag, x, y, boughs, s=.86):
    M = {"after": f'"{tag}"'}; thing("Tree" + tag[-1].upper(), False, x, y + 30, "trunk_c_plain", (-420, -1724), (104, 700), (0, -350), s=s, **M); own = next(i for i in range(len(S.nodes) - 1, -1, -1) if S.nodes[i].startswith(f"[node name=\"Tree{tag[-1].upper()}\"")); S.nodes[own] += "collision_layer = 2\n"          # it stops stones, not her
    for dx, dy, q, p in ((40, -1660, .62, "canopy_a"), (-260, -1500, .46, "canopy_b"), (300, -1490, .44, "canopy_a")): thing("Leaves" + tag[-1].upper(), False, x + dx * s, y + dy * s, p, (-850, -300), s=q, **M)
    for i, (bx, by, v) in enumerate(boughs): w = ONE[f"platform_{v}"]["walk"][2]; pw = ONE[f"platform_{v}"]["size"][0]; thing("Bough" + tag[-1].upper(), False, bx, by, f"platform_{v}", (-pw / 2, -62), (w - 30, 22), (0, 14), 1.0, True, **M)
    thing("Seedling" + tag[-1].upper(), True, x, y + 6, "sapling", (-205, -606), s=.22); thing("Grown" + tag[-1].upper(), True, x, y + 6, "sapling", (-205, -606), s=.42, **M); thing("Jar" + tag[-1].upper(), True, x - 92, y + 6, "pots", (-300, -194), s=.42, **M)
tree("bed_a", 2980, 900, ((3170, 640, 1), (2890, 440, 1))); tree("bed_b", 4560, 900, ((4400, 650, 1), (4760, 440, 1))); tree("bed_c", 7450, 960, ((7260, 700, 1), (7640, 490, 1), (7270, 270, 1)), .8)
# the garden's gate, its plate and the fallen stone
d = node("Gate", "StaticBody2D", position="Vector2(1700, 290)"); node("Art", "Sprite2D", d, texture=S.tex("door"), centered="false", offset="Vector2(-110, -590)", scale="Vector2(1.0, 1.35)", material=D()); node("Shape", "CollisionShape2D", d, position="Vector2(0, -400)", shape=S.box(120, 800))
for x in (1600, 1800): put("pillar_1", ".", x, 300, 1.32, x > 1700, D(), name="Post")
def stone(name, x, y, piece, at):
    c = node(name, "CharacterBody2D", position=f"Vector2({x}, {y})", script=S.script("push_stone"), collision_mask=3); node("Art", "Sprite2D", c, texture=S.tex(piece), centered="false", offset="Vector2(-95, -174)", material=D()); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))
stone("Fallen", 2230, 280, "cube", 0); put("plate", ".", 3900, ground(3900) + 8, 1.0, False, D(), name="PlateWest")
# the far side: a stone in both times, rubble, a gate, a plate, a door
stone("KeptEast", 9750, 900, "kept", 0); rubble("Rubble", 10320, 908, after='"east_dark"'); shut("Shut", 11000, 908); put("plate", ".", 11560, ground(11560) + 8, 1.0, False, D(), name="PlateEast"); rubble("Fall", 12150, 908, after='"east_dark"'); shut("Door", 12150, 909, after='"empty_east"')
# above: all of it once more
stone("KeptHigh", 7900, -1000, "kept", 0); rubble("High", 7350, -994); put("plate", ".", 6800, -992, 1.0, False, D(), name="PlateHigh"); rubble("Last", 6200, -994); shut("LastDoor", 6200, -993, after='"empty_high"')
for x, y, then in ((7690, 50, 0), (8090, -160, 1), (8490, -370, 0), (8090, -580, 1), (8490, -790, 0), (5430, -1210, 1), (5040, -1420, 0), (5430, -1630, 1), (5840, -1830, 0)): thing("Slab", bool(then), x, y, "slab_then" if then else "slab_now", (-200, -28), (352, 24), (0, 12), 1.0, True)
# the wheel, on its ledge in the well
thing("WheelNow", False, 8836, 1444, "wheel_now", (-150, -302), s=.8); thing("WheelThen", True, 8836, 1444, "wheel_then", (-150, -302), s=.8)
# who was here. Few while the water stood low; more once it rises
for name, x, p, fr, tag, tn in (("Waits", 5480, "waiting", 1, "low", False), ("Waits", 5560, "elder", 2, "low", False), ("Folk", 5420, "carrier", 4, "high", True), ("Folk", 5580, "child", 4, "high", False), ("Folk", 9120, "boy", 4, "high", True), ("Gardener", 4830, "gatherer", 3, None, True), ("Gardener", 3560, "gatherer_b", 3, None, False), ("Painter", 13210, "painter", 3, None, False), ("Folk", 1180, "elder", 2, None, True)):
    w = V_[p]["size"][0] / fr; thing(name, True, x, ground(x) + 6, p, (-w / 2, -326), s=.90, frames=fr, turned=tn, **({"after": f'"{tag}"'} if tag else {}))
for x, tag in ((9240, "high"), (4180, "high")): thing("Jars", True, x, ground(x) + 6, "pots", (-210, -194), s=.6, after=f'"{tag}"')
# painted walls that show an idea before it is needed
for x, k in ((3420, 0), (9330, 1), (5150, 2)): put(f"told_{k}", ".", x, ground(x) + 6, .72, False, mat("depth"), name="Told")

# three lamps, and their echoes on the island
Q = node("Buds", "Node2D")
for name, x, y, s in (("West", 900, 20, .52), ("Well", 7450, 700, .52), ("East", 12900, 640, .52), ("EchoWest", 7340, 800, .26), ("EchoEast", 7560, 800, .26)): put("seed_lamp", Q, x, y - 474 * s, s, False, D(), name=name)

node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x, y in ((5330, None), (2620, None), (2360, None), (8780, 1440), (9080, None), (11780, None), (7540, 960), (8110, -1000), (5760, -1000)): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {(ground(x) if y is None else y) + 5:.0f})"); put("crook", c, 0, 0, .8, False, D(), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
for x, y in ((4950, 740), (4250, 740), (3650, 740), (3140, 480), (2800, 280), (2050, 120), (1400, 120), (1050, 120), (500, 120), (4400, 490), (4760, 280), (5900, 990), (6300, 1240), (6700, 1490), (7050, 1740), (8000, 1740), (8400, 1600), (8300, 1180), (7900, 1100), (6900, 1100), (6300, 1100), (9450, 740), (10320, 740), (11000, 740), (11560, 740), (12150, 740), (12550, 740), (13200, 740), (7260, 540), (7640, 330), (7270, 110), (7690, -110), (8090, -320), (8490, -530), (8090, -740), (8490, -950), (7350, -1160), (6500, -1160), (5430, -1370), (5040, -1580), (5430, -1790), (5840, -1990), (6700, -2180), (7600, -2180)): put("flower", K, x, y, .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((5080, 110), (9560, 200), (6450, 430)): put("feather", Y, x, y, .66, name="Feather")
O = node("Foes", "Node2D")
for x, reach in ((4100, 90), (12500, 70)): node("Foe", "Node2D", O, position=f"Vector2({x}, {ground(x) + 4:.0f})", script=S.script("foe"), metadata__kind='"husk"', metadata__reach=float(reach))
node("Hints", "Node2D"); node("Waters", "Node2D"); node("Well", "Node2D", "Waters", position="Vector2(5702, 1010)", script=S.script("water"), size="Vector2(3266, 985)", life=.95, mirror=.42, murk=.0007)
M = node("Memory", "Node2D", position="Vector2(8110, 1014)", scale="Vector2(0.56, -0.56)", modulate="Color(1, 1, 1, 0)"); foot_ = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))["mahua_wood"]["foot"]                      # what the still water shows at the end: the great tree, bare, and one bud
node("Wood", "Sprite2D", M, texture=S.tex("mahua_wood", "golden"), centered="false", offset=f"Vector2(-858, {-foot_:.0f})"); node("Bud", "Sprite2D", M, texture=S.tex("sprouts", "bloom"), hframes=8, frame=7, position=f"Vector2(502, {300 - foot_:.0f})", offset="Vector2(0, -92)", scale="Vector2(0.95, 0.95)", modulate="Color(0.4, 0.36, 0.34, 1)")
S.folk([(200, 1500), (4950, 5650), (9100, 9300), (12500, 13600)], ["stag", "tortoise", "peacock", "langur"], ["parrot"], (1, 2, 0), 5, every=1500, avoid=(900, 5330, 5480, 5150, 12900))
node("Traveller", None, instance=S.scene("traveller"), position="Vector2(5080, 896)")
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 70, 10.0, -3, 18, .03, .11, "1.0, 0.95, 0.8, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 10, 11.0, 16, 30, .22, .42, "0.8, 0.75, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(5080, 700)", zoom="Vector2(1.08, 1.08)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("well", "Well", "well"), "nodes")
