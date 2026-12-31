"""Places "The Water Stairs" and writes game/scenes/stairs.tscn.    python3 art/studio/scene_stairs.py    (discards changes made by hand in Godot)
Here she leaps 250 high from the ground or a leaf, and only 127 above the water when she is in it. Each pool has a vine on its left side: nobody is ever stuck."""
import json
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, FIVE, ONE, TWO = J_("stairs"), J_("chapter5"), J_("chapter1"), J_("chapter2"); LAND = BOOK["land"]; W, MID = 14400, 7000
POOLS = [(902, 1898, 1300), (2502, 3498, 1060), (4402, 5498, 1060), (6902, 7898, 1090), (8502, 9498, 1090), (10302, 12598, 780)]
def ground(x, gap=None):
    for (a, b), (c, d) in zip(LAND[0], LAND[0][1:]):
        if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


WAY = [(-900, 900), (900, 900), (2000, 690), (9000, 690), (9900, 340), (12200, 340), (13000, -90), (20000, -90)]
way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 900)
wet = lambda x, m=0: any(a - m < x < b + m for a, b, _ in POOLS)
S = Stage(["golden", "chapter1", "chapter2", "chapter5", "stairs"], ground, 67); S.where.update({k: "chapter5" for k in ("cube", "plate", "pillar_0", "pillar_1", "pillar_2")}); S.where.update({k: "chapter2" for k in ("lotus", "fish", "reed_0", "reed_1", "lily_0", "lily_1")}); S.where.update({k: "stairs" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "gate", "vine_0", "vine_1", "platform_1")}); S.book.update({k: v for k, v in ONE.items() if k in S.where and S.where[k] == "chapter1"})
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))
S.forest(W, MID, way, bare=lambda c: .15, clear=lambda c: 10100 < c < 12800)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
lo, hi = LAND[0][0][0], LAND[0][-1][0]; n = 170; low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 330
node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([(lo + (hi - lo) * i / n, low(lo + (hi - lo) * i / n)) for i in range(n + 1)] + [(hi, 3000), (lo, 3000)]))
for i, (a, b, f) in enumerate(POOLS):                                                  # each pool's far wall
    top = max(ground(a - 12), ground(b + 12)) - 30; q = 1160 * ((b - a) / 1130 if b - a < 1400 else 1.0) / 1160; sy = (f - top + 30) / 500
    for k in range(1 if b - a < 1400 else 2): node("Basin", "Sprite2D", P, position=f"Vector2({a - 16 + k * 1150}, {top:.0f})", scale=f"Vector2({q:.3f}, {sy:.3f})", texture=S.tex(f"basin_{i % 2}"), centered="false", material=mat("depth", haze=.04))
for x, k, s in ((160, "a_plain", .9), (760, "b_plain", .7), (2160, "b", .75), (3900, "a_plain", .85), (5760, "c_plain", .85), (6480, "b_plain", .8), (8200, "a", .8), (9700, "c_plain", .8), (10120, "b_plain", .8), (12950, "a_plain", .9), (13900, "c", 1.0)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.10, crest=.35))
for q, v in BOOK.items():
    if q.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(q), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for part in pieces([tuple(p) for p in LAND[0]]): S.solid("Land", B, part + [(part[-1][0], 2200), (part[0][0], 2200)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(14150, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=8.0, bend=26.0); weed = mat("depth", wind=14.0, bend=36.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 88; y = ground(q)
    if y is None or max(abs((ground(q + o) or y) - y) for o in (-46, 46)) > 30: continue
    if wet(q):
        if R.random() < .4 and not 6900 < q < 7900: put(R.choice(["fern_0", "tuft_1", "tuft_2"]), P, q, None, R.uniform(.3, .55), flip(), weed, name="Weed")
    else: put(R.choice(["tuft_0", "tuft_1", "tuft_0", "fern_0", "tuft_2"]), P, q, None, R.uniform(.45, .85), flip(), soft)
for x in (860, 1935, 2465, 3535, 4365, 6865, 7935, 8465, 9535, 10265): put(f"reed_{x // 5 % 2}", P, x, ground(x) + 10, R.uniform(.45, .7), flip(), weed, name="Reeds")
for x, k in ((480, 0), (3740, 1), (8100, 2)): put(f"water_{k}", ".", x, ground(x) + 6, .64, False, mat("depth"), name="Told")

# water that pours in while a pool fills
for i, (a, b, f) in enumerate(POOLS): y = ground(a - 14) - 6; S.rect(f"Pour{i + 1}", ".", a - 6, y, 150, f - y + 10, mat("falls", True, cloud=CLOUD))
# the wheels, one on the left bank of each pool, and the last
U = node("Wheels", "Node2D")
for i, x in enumerate((720, 2330, 4190, 6740, 8330, 10160, 13560)): a = node("Wheel", "Node2D", U, position=f"Vector2({x}, {ground(x) + 6:.0f})"); put("sluice_rest", a, 0, 0, .66, False, mat("depth"), name="Rest"); put("sluice_here", a, 0, 0, .66, name="Here", modulate="Color(1, 1, 1, 0)")
# a vine up the left side of every pool
V = node("Vines", "Node2D")
for a, b, f in POOLS:
    top = ground(a - 14) - 118; h = min(680, f - top + 30)          # high enough to step off with ease
    v = 0 if h < 560 else 1; s = h / ONE[f"vine_{v}"]["size"][1]; q = node("Vine", "Area2D", V, position=f"Vector2({a + 38}, {top:.0f})", metadata__side=-1.0, metadata__ledge="true"); put(f"vine_{v}", q, 0, 0, s, False, mat("depth", wind=3.0, anchor=0.0), name="Picture"); node("Shape", "CollisionShape2D", q, position=f"Vector2(0, {h / 2:.0f})", shape=S.box(70, h))

# what floats
G = node("Afloat", "Node2D")
for name, x, f in (("Leaf1", 1700, 1300), ("Leaf3", 4562, 1060), ("Leaf4", 7480, 1090), ("Leaf5", 8662, 1090)):
    a = node(name, "StaticBody2D", G, position=f"Vector2({x}, {f})", script=S.script("drifter"), metadata__half=172.0, metadata__calm="true", metadata__reach=0.0, metadata__pace=9.0)
    node("Picture", "Sprite2D", a, texture=S.tex("leaf_raft"), centered="false", offset="Vector2(-210, -26)", material=mat("depth")); S.solid("Shape", a, [(-172, 8), (-146, 0), (146, 0), (172, 8), (172, 20), (-172, 20)], True)
node("Lotus", "Sprite2D", G, position="Vector2(10780, 780)", texture=S.tex("lotus"), hframes=5, offset="Vector2(0, -31)", scale="Vector2(0.92, 0.92)", material=mat("depth"))
S.rect("Beam", P, 11020, -760, 700, 1560, mat("sunbeam", cloud=CLOUD))
def stone(name, x): c = node(name, "CharacterBody2D", position=f"Vector2({x}, {ground(x):.0f})", script=S.script("push_stone")); node("Art", "Sprite2D", c, texture=S.tex("cube"), centered="false", offset="Vector2(-95, -174)", material=mat("depth")); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))
stone("StoneA", 3960); stone("StoneB", 7190)
put("plate", ".", 5860, ground(5860) + 8, 1.0, False, mat("depth"), name="Plate"); a = node("Gate", "StaticBody2D", position=f"Vector2(6260, {ground(6260):.0f})"); put("gate", a, 0, 14, 1.12, False, mat("depth"), name="Art"); put("gate", a, 0, -420, 1.0, True, mat("depth"), name="Upper"); node("Shape", "CollisionShape2D", a, position="Vector2(0, -430)", shape=S.box(110, 900))

C = node("Lights", "Node2D")
for x in (230, 2190, 3555, 6480, 7945, 9740, 12760): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
for x, y in ((600, 740), (1180, 1140), (1420, 1140), (1720, 740), (1760, 560), (2200, 530), (2760, 900), (3000, 900), (3250, 900), (3600, 530), (4300, 530), (4720, 900), (5200, 900), (5620, 530), (6100, 530), (6640, 530), (7080, 930), (7350, 930), (7700, 930), (8240, 530), (8750, 930), (9250, 930), (9420, 420), (9850, 180), (10500, 600), (10950, 600), (11360, 210), (11800, 600), (12250, 600), (12420, 130), (12480, -60), (13100, -250), (13400, -250)): put("flower", K, x, y, .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((1600, 470), (9020, 140), (11700, -220)): put("feather", Y, x, y, .66, name="Feather")
O = node("Foes", "Node2D")
for x, reach in ((6620, 70), (9960, 90)): node("Foe", "Node2D", O, position=f"Vector2({x}, {ground(x) + 4:.0f})", script=S.script("foe"), metadata__kind='"husk"', metadata__reach=float(reach))
node("Hints", "Node2D")
S.folk([(150, 700), (3560, 3900), (5560, 6900), (12700, 13900)], ["tortoise", "stag", "pots", "langur"], ["kingfisher"], (0, 2, 1), 11, every=1500, avoid=(480, 720, 3740, 5860, 6260, 13560))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(200, {ground(200):.0f})")
Q = node("Waters", "Node2D")
for i, (a, b, f) in enumerate(POOLS): node(f"Pool{i + 1}", "Node2D", Q, position=f"Vector2({a}, {f + 8})", script=S.script("water"), size=f"Vector2({b - a}, 20)", life=.95, mirror=.5, murk=.0008)
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 70, 10.0, -3, 18, .03, .11, "1.0, 0.95, 0.8, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 10, 11.0, 16, 30, .22, .42, "0.9, 0.85, 0.7, 1", S.tex("leaf"), 90, False, 14)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.1, 1.1)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("stairs", "Stairs", "stairs"), "nodes")
