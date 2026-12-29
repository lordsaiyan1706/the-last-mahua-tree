"""Places "The Lamp Road" and writes game/scenes/lamps.tscn.    python3 art/studio/scene_lamps.py    (discards changes made by hand in Godot)
Night, one road. She leaps 250 high and has her scarf, nothing else yet. The lamp's light reaches 440; a root lift wants the lamp on its back."""
import json
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE, GOLD, TWO = J_("lamps"), J_("chapter1"), J_("golden"), J_("chapter2"); LAND = BOOK["land"]; W, MID = 14200, 7000


def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


WAY = [(-900, 900), (1200, 900), (1700, 540), (5100, 540), (5500, 180), (7400, 180), (7900, 330), (9900, 330), (10400, 240), (11700, 240), (12700, 150), (20000, 116)]
way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 900)
S = Stage(["golden", "chapter1", "lamps"], ground, 83); S.where.update({k: "lamps" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({"reed_0": "chapter2", "reed_1": "chapter2"}); S.book.update({k: TWO[k] for k in ("reed_0", "reed_1")})
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air")); S.full("Stars", "Air", mat("stars", True))
S.forest(W, MID, way, bare=lambda c: .30, dark=lambda c: True, clear=lambda c: 12400 < c < 14600 or 5900 < c < 7000)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; n = max(6, int((hi - lo) / 60)); low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 380; lean = lambda y, top: 90 * (y - top) / (2300 - top); l = lambda y: lean(y, line[0][1]) if k else 0; r = lambda y: lean(y, line[-1][1]) if k < len(LAND) - 1 else 0
    top = [(lo + (hi - lo) * i / n, low(lo + (hi - lo) * i / n)) for i in range(n + 1)]; top = [(lo + l(top[0][1]), top[0][1])] + [p for p in top if lo + l(p[1]) < p[0] < hi - r(p[1])] + [(hi - r(top[-1][1]), top[-1][1])]
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly(top + [(hi - r(3200), 3200), (lo + l(3200), 3200)]))
for x, k, s in ((160, "a_plain", .95), (640, "b", .8), (1900, "c_plain", .8), (3980, "b_plain", .85), (4520, "a_plain", .85), (4960, "c", .75), (5480, "b_plain", .75), (7080, "a", .8), (10460, "b_plain", .85), (12020, "a_plain", .8)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.12))
# the tree, far up the hill at the road's end, bare as she left it
MAHUA = 13380; M = node("Mahua", "Node2D", P, position=f"Vector2({MAHUA - 858:.0f}, {ground(MAHUA) + 18 - GOLD['mahua_wood']['foot']:.0f})")
for n_, t, m in (("Crown", "mahua_crown", mat("depth", True, haze=.08, wind=5.0, tint="Color(0.62, 0.60, 0.62, 1)")), ("Wood", "mahua_wood", mat("mahua_light", True))): node(n_, "Sprite2D", M, texture=S.tex(t), centered="false", material=m)
# roots that lift: their stems stand behind the ground, their backs lie on it
L = node("Lifts", "Node2D", P); LIFTS = (("LiftA", 1320, None, 360), ("LiftB", 5120, None, 360), ("LiftC", 6762, None, 460), ("LiftD", 10112, 604, 364))
top_of = lambda x, y: ground(x) if y is None else y
for name, x, y, high in LIFTS:
    a = node(name, "StaticBody2D", L, position=f"Vector2({x}, {top_of(x, y):.1f})", script=S.script("grower"), metadata__kind='"lift"', metadata__high=float(high), metadata__hold=3.0 if name == "LiftC" else 1.4)
    node("Picture", "Sprite2D", a, texture=S.tex("lift"), centered="false", offset="Vector2(-210, -26)", material=mat("depth")); S.solid("Shape", a, [(-186, 8), (-160, 0), (186, 0), (188, 20), (-186, 20)], True)
for n_, v in BOOK.items():
    if n_.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n_), centered="false", material=mat("depth"))
CAP = node("Caps", "Node2D")
for name, x, y, high in LIFTS: node(name, "Sprite2D", CAP, position=f"Vector2({x}, {top_of(x, y):.1f})", texture=S.tex("lift"), centered="false", offset="Vector2(-210, -26)", region_enabled="true", region_rect="Rect2(0, 0, 420, 96)", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for line in LAND:
    for part in pieces([tuple(p) for p in line]): S.solid("Land", B, part + [(part[-1][0], 2200), (part[0][0], 2200)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(13900, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=8.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 88; y = ground(q)
    if y is None or 7500 < q < 10300 or max(abs((ground(q + o) or y) - y) for o in (-46, 46)) > 30 or any(abs(q - a) < 200 for _, a, _, _ in LIFTS): continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_0", "fern_0", "tuft_2"]), P, q, None, R.uniform(.45, .85), flip(), soft)
for x in (7440, 10380): put(f"reed_{x // 60 % 2}", P, x, ground(x) + 10, .6, flip(), mat("depth", wind=14.0, bend=36.0), name="Reeds")

# the small lamps along the whole road: dark, until the end
D = node("Road", "Node2D")
for x in (420, 1140, 2220, 3780, 4500, 5380, 5900, 7430, 10360, 10800, 11780, 12120, 12960): a = node("Small", "Node2D", D, position=f"Vector2({x}, {ground(x) + 6:.0f})"); put("post_0", a, 0, 0, .52, False, mat("depth", haze=.06), name="Asleep"); put("post_1", a, 0, 0, .52, name="Awake", modulate="Color(1, 1, 1, 0)")
# the great posts she lights on her way
D = node("Posts", "Node2D")
for x in (1990, 3850, 5620, 7270, 10640): a = node("Post", "Node2D", D, position=f"Vector2({x}, {ground(x) + 6:.0f})"); put("post_0", a, 0, 0, .92, False, mat("depth"), name="Asleep"); put("post_1", a, 0, 0, .92, name="Awake", modulate="Color(1, 1, 1, 0)")
a = node("Great", "Node2D", position=f"Vector2(12560, {ground(12560) + 8:.0f})"); put("great_0", a, 0, 0, .74, False, mat("depth"), name="Asleep"); put("great_1", a, 0, 0, .74, name="Awake", modulate="Color(1, 1, 1, 0)")
for x, k in ((900, 0), (4080, 1)): put(f"road_{k}", ".", x if k else 560, None, .64, False, mat("depth"), name="Told")

# ------------------------------------------------------------------ what grows in the light
G = node("Growth", "Node2D")
def bough(x, y, k=0, hold=1.1, parent=G):
    a = node("Bough", "StaticBody2D", parent, position=f"Vector2({x}, {y})", script=S.script("grower"), metadata__kind='"bough"', metadata__hold=hold, metadata__size=1.0, metadata__way=1.0)
    for n_, c in (("Asleep", "Color(0.42, 0.52, 0.78, 0.34)"), ("Picture", "Color(1, 1, 1, 0)")): node(n_, "Sprite2D", a, texture=S.tex(f"bough_{k % 3}"), centered="false", offset="Vector2(-165, -36)", material=mat("depth", toned=1.0), modulate=c)
    S.solid("Shape", a, [(-128, 7), (-104, 0), (104, 0), (128, 7), (128, 19), (-128, 19)], True)
def span(x, y, k, hold):
    a = node("Span", "StaticBody2D", G, position=f"Vector2({x}, {y})", script=S.script("grower"), metadata__kind='"bough"', metadata__hold=hold, metadata__reach=330.0)
    for n_, c in (("Asleep", "Color(0.42, 0.52, 0.78, 0.34)"), ("Picture", "Color(1, 1, 1, 0)")): node(n_, "Sprite2D", a, texture=S.tex(f"span_{k % 3}"), centered="false", offset="Vector2(-70, -36)", material=mat("depth", toned=1.0), modulate=c)
    S.solid("Shape", a, [(-51, 0), (51, 0), (51, 18), (-51, 18)], True)
def briar(x, reach):
    a = node("Briar", "StaticBody2D", G, position=f"Vector2({x}, {ground(x) + 10 if ground(x) is not None else 250:.0f})", script=S.script("grower"), metadata__kind='"briar"', metadata__reach=reach, metadata__hold=.15, metadata__size=.92)
    put("briar_0", a, 0, 0, .92, False, mat("depth", toned=1.0), name="Asleep"); put("briar_1", a, 0, 0, .92, False, mat("depth", toned=1.0), name="Picture", modulate="Color(1, 1, 1, 0)"); S.solid("Shape", a, [(-40, 0), (-40, -480), (40, -480), (40, 0)])
for i in range(14): span(2350 + i * 100, 540, i, 1.2)
for i in range(8): span(10950 + i * 100, 240, i + 1, 4.6)
for x, y, k in ((2150, 350, 0), (1880, 210, 1), (6330, 430, 0), (6440, 240, 1)): bough(x, y, k)
for i, (x, y) in enumerate(((7790, 330), (8050, 400), (8310, 330), (8560, 410), (8810, 340), (9060, 260), (9340, 400), (9600, 330), (9860, 390))): bough(x, y, i, .9)
for x, r in ((4330, 270.0), (4740, 270.0), (7010, 300.0), (11300, 240.0)): briar(x, r)

c = node("Lamp", "CharacterBody2D", position=f"Vector2(800, {ground(800):.1f})", script=S.script("roll_lamp")); a = node("Art", "Node2D", c, position="Vector2(0, -55)")
node("Shut", "Sprite2D", a, texture=S.tex("lamp_shut"), scale="Vector2(0.72, 0.72)", material=mat("depth")); node("Open", "Sprite2D", a, texture=S.tex("lamp_open"), scale="Vector2(0.72, 0.72)", modulate="Color(1, 1, 1, 0)"); node("Shape", "CollisionShape2D", c, position="Vector2(0, -55)", shape=S.box(108, 108))
V = node("Vines", "Node2D")
for a_, top, f in ((1504, 540, 900), (5304, 180, 540), (5998, 180, 640), (6946, 180, 640)):
    right = a_ == 5998; t = top - 118; h = f - t + 30; v = 0 if h < 560 else 1; s = h / ONE[f"vine_{v}"]["size"][1]; q = node("Vine", "Area2D", V, position=f"Vector2({a_ + (34 if right else -34)}, {t})", metadata__side=-1.0 if right else 1.0, metadata__ledge="true"); put(f"vine_{v}", q, 0, 0, s, False, mat("depth", wind=3.0, anchor=0.0), name="Picture"); node("Shape", "CollisionShape2D", q, position=f"Vector2(0, {h / 2:.0f})", shape=S.box(70, h))
C = node("Lights", "Node2D")
for x in (300, 1720, 3960, 5440, 7140, 10440, 11880): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
for x, y in ((1050, 740), (1300, 300), (1620, 380), (2150, 190), (2500, 380), (2900, 330), (3300, 380), (3640, 380), (4180, 380), (4530, 380), (4920, 380), (5100, -60), (5760, 20), (6240, 480), (6540, 480), (6762, 20), (7400, 20), (7790, 170), (8050, 240), (8310, 170), (8560, 250), (8810, 180), (9340, 240), (9600, 170), (9860, 230), (10112, 60), (10560, 80), (11050, 80), (11550, 80), (11980, 80), (12350, 40)): put("flower", K, x, y, .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((1880, 20), (6480, 60), (9060, 60)): put("feather", Y, x, y, .66, name="Feather")
node("Foes", "Node2D"); node("Hints", "Node2D")
S.folk([(80, 760), (3720, 4280), (5340, 5960), (10320, 10900), (11720, 13800)], ["porcupine", "fawn", "langur"], ["owl"], (0, 2, 1), 17, every=1300, avoid=(560, 4080, 800, 1990, 3850, 5620, 12560))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(200, {ground(200):.0f})")
node("Stream", "Node2D", position="Vector2(7512, 596)", script=S.script("water"), size="Vector2(2776, 170)", life=.7, flow=190.0, mirror=.7, murk=.0016)
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 50, 10.0, -3, 20, .04, .13, "1.2, 0.9, 0.6, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 8, 11.0, 16, 30, .22, .40, "0.7, 0.66, 0.8, 1", S.tex("leaf"), 90, False, 14)
S.dust("Fireflies", 0, 0, 1300, 420, 22, 6.0, -4, 34, .05, .13, "1.6, 1.2, 0.5, 0.8", sway=30)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.80\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.05\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.25, 1.25)")
node("Dark", "CanvasLayer", layer=3); S.full("Night", "Dark", mat("dark", True))
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("lamps", "Lamps", "lamps"), "nodes")
