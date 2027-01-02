"""Places "The Hidden Sky" and writes game/scenes/deep.tscn.    python3 art/studio/scene_deep.py    (discards changes made by hand in Godot)
Four rooms under the forest, one below the other, and the hall. BANDS: from y to y, where the air is (the rest is earth). Down is where y grows."""
import json, math
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE = J_("deep"), J_("chapter1"); LAND = BOOK["land"]; W, MID = 5200, 2600
def ground(x, gap=None):
    for line in LAND:
        for (a, b), (c, d) in zip(line, line[1:]):
            if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


S = Stage(["golden", "chapter1", "deep"], ground, 58); S.bare = True; S.where.update({k: "deep" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5
poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
V = lambda x, y: f"Vector2({x:.0f}, {y:.0f})"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("two_skies", True, night=S.tex("sky_night", "nest"), dawn=S.tex("sky_dawn", "nest")))
S.forest(W, MID, lambda c: 900, bare=lambda c: .2, dark=lambda c: True, clear=lambda c: 1900 < c < 3100)

BANDS = [(900, 2700, [(2100, 2900)]), (2700, 3150, [(1200, 3600)]), (3150, 3700, [(1200, 2700), (2900, 3600)]), (3700, 5000, [(2900, 3600)]), (5000, 5600, [(1000, 1800), (2000, 4200)]), (5600, 6300, [(1000, 4200)]), (6300, 7600, [(1000, 1500)]),
         (7600, 8300, [(600, 3400), (3600, 4400)]), (8300, 9000, [(600, 2700), (2900, 4400)]), (9000, 10200, [(3900, 4400)]), (10200, 13600, [(-2200, 7200)])]
L0, L1 = -3200, 8200
# ------------------------------------------------------------------ far behind: the other side of every room
def deep_y(y, d): return y - (y - 1080) * d * .55          # where a thing in a far plane has to be, to be seen at y
BK = node("Behind", "Node2D", metadata__depth=.22)
node("Dusk", "Polygon2D", BK, color="Color(0.030, 0.030, 0.052, 1)", polygon=poly([(-4200, deep_y(1500, .22)), (9200, deep_y(1500, .22)), (9200, deep_y(15600, .22)), (-4200, deep_y(15600, .22))]))
for y in range(1700, 10300, 1050):
    for i in range(3): put(f"back_{(i + y // 1050) % 2}", BK, 700 + i * 1560 + R.uniform(-80, 80), deep_y(y, .22), 1.0, flip(), mat("depth", haze=.10), name="Back")
H2 = node("HallBack", "Node2D", metadata__depth=.12)
for i in range(6): put("hang", H2, -1900 + i * 1560, deep_y(10100, .12), R.uniform(1.0, 1.5), flip(), mat("depth", haze=.16), name="Hang")
for i in range(6): put("stand", H2, -1700 + i * 1560, deep_y(13560, .12), R.uniform(.8, 1.2), flip(), mat("depth", haze=.16), name="Stand")

P = node("Path", "Node2D", metadata__depth=0.0)
# the worms and the root: before the far walls, behind everything she walks on
node("Worms", "ColorRect", P, offset_left=-2600.0, offset_top=10150.0, offset_right=7600.0, offset_bottom=13640.0, mouse_filter=2, material=mat("hidden_sky", True))
GR = node("Root", "Node2D", P, position="Vector2(2500, 10120)")
node("Art", "Sprite2D", GR, texture=S.tex("great"), centered="false", offset="Vector2(-1400, 0)", scale="Vector2(1.3, 1.3)", material=mat("depth", haze=.05)); node("Gold", "Sprite2D", GR, texture=S.tex("great_gold"), centered="false", offset="Vector2(-1400, 0)", scale="Vector2(1.3, 1.3)", modulate="Color(1, 1, 1, 0)", material=mat("vein", True))
# ------------------------------------------------------------------ the earth
CA = node("Caps", "Node2D", P)
for x, y in ((2320, 3490), (2560, 3310), (3660, 6090), (3880, 5880), (3640, 5680), (2130, 8790), (2400, 8590), (2590, 8410), (3080, 8790), (3010, 8560), (1480, 8790), (1240, 8580), (1120, 8420)):
    c = node("Cap", "Node2D", CA, position=V(x, y)); node("Shut", "Sprite2D", c, texture=S.tex("cap_shut"), centered="false", offset="Vector2(-220, -60)", material=mat("depth")); node("Open", "Sprite2D", c, texture=S.tex("cap_open"), centered="false", offset="Vector2(-220, -60)", modulate="Color(1, 1, 1, 0)", material=mat("depth")); b = node("Body", "StaticBody2D", c); node("Shape", "CollisionShape2D", b, position="Vector2(0, 12)", shape=S.box(350, 24), one_way_collision="true", disabled="true")
# the other side of the first shaft: from the grass down into the dark
node("Throat", "Polygon2D", P, polygon=poly([(2060, 930), (2940, 930), (2940, 1650), (2060, 1650)]), vertex_colors="PackedColorArray(0.10, 0.075, 0.085, 0.55, 0.10, 0.075, 0.085, 0.55, 0.030, 0.030, 0.052, 1, 0.030, 0.030, 0.052, 1)"); node("Throat", "Polygon2D", P, color="Color(0.030, 0.030, 0.052, 1)", polygon=poly([(2060, 1650), (2940, 1650), (2940, 2760), (2060, 2760)]))
for x, y in ((2320, 940), (2760, 1500), (2400, 1900)): node("ThroatWall", "Sprite2D", P, position=V(x - 400, y), texture=S.tex("back_0" if x > 2390 else "back_1"), centered="false", region_enabled="true", region_rect=f"Rect2({x - 1900}, 0, 800, 1000)", modulate="Color(1, 1, 1, 0.8)", material=mat("depth", haze=.08))
B = node("Bodies", "StaticBody2D"); E_ = node("Earth", "Node2D", P)
for k, line in enumerate(LAND): S.solid(f"Land{k}", B, [tuple(p) for p in line] + ([(2100, 960), (-3200, 960)] if k == 0 else [(8200, 960), (2900, 960)]))
def mass(x0, y0, x1, y1):
    node("Shape", "CollisionShape2D", B, position=V((x0 + x1) / 2, (y0 + y1) / 2), shape=S.box(x1 - x0, y1 - y0)); node("Mass", "Polygon2D", E_, color="Color(0.062, 0.042, 0.050, 1)", polygon=poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)]))
ED = []
for y0, y1, free in BANDS:
    xs = [L0] + [q for f in free for q in f] + [L1]
    for a, b in zip(xs[::2], xs[1::2]): mass(a, y0 + (30 if y0 == 900 else 0), b, y1)
mass(L0, 13600, L1, 14600)
EG = node("Edges", "Node2D", P)
n_ = [0]
def edge(x, y0, y1, right):                                                                        # right: the wall stands to the right of her
    y = y0
    while y < y1 - 40:
        h = min(1400, y1 - y); n_[0] += 1; node("Side", "Sprite2D", EG, position=V(x - 556 if not right else x + 556, y), scale=f"Vector2({-1 if right else 1}, 1)", texture=S.tex(f"side_{n_[0] % 3}"), centered="false", region_enabled="true", region_rect=f"Rect2(0, {0 if h > 1300 else (n_[0] * 90) % max(1, 1400 - int(h))}, 640, {h:.0f})", material=mat("depth", haze=.02)); y += 1250 if h == 1400 else h
verticals = {}
for y0, y1, free in BANDS[:-1]:
    for a, b in free: verticals.setdefault((a, False), []).append([y0, y1]); verticals.setdefault((b, True), []).append([y0, y1])
for (x, right), runs in verticals.items():
    runs.sort(); m = [runs[0]]
    for q in runs[1:]:
        if q[0] == m[-1][1]: m[-1][1] = q[1]
        else: m.append(q)
    for y0, y1 in m: edge(x, y0 + (40 if y0 == 900 else 0), y1, right)
def floor(x0, x1, y):
    x = x0
    while x < x1 - 8: w = min(1000, x1 - x); node("Turf", "Sprite2D", EG, position=V(x, y - 60), texture=S.tex(f"turf_{int(x) // 7 % 2}"), centered="false", region_enabled="true", region_rect=f"Rect2({0 if w > 900 else int(x) % max(1, 1000 - int(w))}, 0, {w:.0f}, 240)", material=mat("depth", haze=.02)); x += w
def ceiling(x0, x1, y):
    x = x0
    while x < x1 - 8: w = min(1000, x1 - x); node("Roots", "Sprite2D", EG, position=V(x, y - 40), texture=S.tex(f"roof_{int(x) // 7 % 2}"), centered="false", region_enabled="true", region_rect=f"Rect2({0 if w > 900 else int(x) % max(1, 1000 - int(w))}, 0, {w:.0f}, 420)", material=mat("depth", haze=.02, wind=1.5)); x += w
# a floor is where there is air above and earth below; a ceiling the other way round
solid_at = lambda x, free: not any(a < x < b for a, b in free)
for (a0, a1, up), (b0, b1, low) in zip(BANDS, BANDS[1:]):
    cuts = sorted({q for f in up + low for q in f})
    for x0, x1 in zip(cuts, cuts[1:]):
        m_ = (x0 + x1) / 2
        if solid_at(m_, low) and (not solid_at(m_, up) or x1 - x0 <= 210): floor(x0, x1, a1)          # the earth goes on under a wall
        if solid_at(m_, up) and not solid_at(m_, low) and x1 - x0 > 20: ceiling(x0, x1, a1)
for k in sorted(k for k in BOOK if k.startswith("ground_")): v = BOOK[k]; node("Ground", "Sprite2D", EG, position=V(*v["at"]), texture=S.tex(k), centered="false", material=mat("depth"))
# ------------------------------------------------------------------ what one stands on
H = node("Heights", "StaticBody2D", P)
def ledge(x, y, k, f=False): v = BOOK[f"ledge_{k}"]; w = v["size"][0]; node("Ledge", "Sprite2D", P, position=V(x, y), scale=f"Vector2({-1 if f else 1}, 1)", texture=S.tex(f"ledge_{k}"), centered="false", offset=f"Vector2({-w / 2:.0f}, {-v['top']})", material=mat("depth")); node("Shape", "CollisionShape2D", H, position=V(x, y + 13), shape=S.box(2 * v["half"], 26), one_way_collision="true")
for x, y, k in ((2230, 1420, 2), (2780, 1760, 2), (2240, 2160, 2), (3040, 4160, 2), (3480, 4560, 2), (1420, 3300, 1), (3960, 5560, 1), (1120, 6900, 2), (900, 8260, 1)): ledge(x, y, k, x % 3 == 0)
# ------------------------------------------------------------------ what answers the light (deep.gd): caps, bells, shy roots, and the swarms themselves
BE = node("Bells", "Node2D", P)
for name, x, y in (("B2", 2860, 6300), ("B3", 2200, 9000), ("B3b", 3180, 9000)): c = node(name, "Node2D", BE, position=V(x, y)); node("Dim", "Sprite2D", c, texture=S.tex("bell"), centered="false", offset="Vector2(-60, -372)", material=mat("depth", wind=3.0)); node("Lit", "Sprite2D", c, texture=S.tex("bell_lit"), centered="false", offset="Vector2(-60, -372)", modulate="Color(1, 1, 1, 0)", material=mat("depth", wind=3.0))
SH = node("Shy", "Node2D", P)
for name, x, y in (("S2", 1900, 5600), ("S3", 3500, 8300)): c = node(name, "Node2D", SH, position=V(x, y)); node("Open", "Sprite2D", c, texture=S.tex("shy_open"), centered="false", offset="Vector2(-230, 0)", scale="Vector2(0.62, 1)", material=mat("depth")); node("Shut", "Sprite2D", c, texture=S.tex("shy"), centered="false", offset="Vector2(-230, 0)", scale="Vector2(0.62, 1)", modulate="Color(1, 1, 1, 0)", material=mat("depth", wind=1.0)); b = node("Body", "StaticBody2D", c); node("Shape", "CollisionShape2D", b, position="Vector2(0, 350)", shape=S.box(170, 700), disabled="true")
SW = node("Swarms", "Node2D", P)
for name, x, y in (("W1", 1480, 3560), ("W3", 1800, 8860), ("W4", 4200, 8860)): node(name, "Node2D", SW, position=V(x, y))
IS = node("Island", "Sprite2D", P, position="Vector2(1650, 13480)", texture=S.tex("island"), centered="false", offset="Vector2(0, -60)", material=mat("depth"))
S.solid("Island", B, [(1700, 13640), (1850, 13570), (2070, 13504), (2500, 13482), (2930, 13502), (3180, 13572), (3320, 13640)])
V_ = node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x, y in ((1500, None), (2320, 3700), (3160, 6300), (1620, 9000), (2120, 13498)): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {(ground(x) if y is None else y) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
FL = [(500, 740), (900, 738), (1250, 745), (1800, 745), (2500, 1000), (2500, 1160), (2460, 1320), (2400, 1480), (2420, 1640), (2500, 1800), (2580, 1960), (2560, 2120), (2480, 2280), (2460, 2440), (2500, 2600), (1700, 3540), (2000, 3540), (2320, 3330), (2560, 3150), (2800, 2990), (1420, 3140),
      (3260, 3900), (3220, 4060), (3280, 4220), (3320, 4380), (3260, 4540), (3200, 4700), (3260, 4860), (3660, 5930), (3880, 5720), (3960, 5400), (2500, 6140), (2250, 6140), (1600, 6140), (1250, 6440), (1230, 6600), (1260, 6760), (1290, 7100), (1240, 7260), (1250, 7420),
      (2130, 8630), (2400, 8430), (2590, 8250), (2800, 8140), (3080, 8630), (900, 8100), (1240, 8420), (4150, 9150), (4130, 9310), (4160, 9470), (4150, 9630), (4150, 9790), (4150, 9950)]
FL += [(4150 - 150 * i, 10500 + 260 * i) for i in range(9)]
for x, y in FL: put("flower", K, x, round(y), .62, name="Flower")
Y = node("Feathers", "Node2D")
for x, y in ((1420, 3080), (4010, 5390), (880, 8090), (-700, 13420)): put("feather", Y, x, y, .66, name="Feather")
node("Foes", "Node2D"); node("Hints", "Node2D")
S.folk([(200, 1400), (3100, 5000)], ["langur", "tortoise"], ["parrot"], (1, 2, 0), 9, every=1500, avoid=(1500,))
node("Lake", "ColorRect", offset_left=-3200.0, offset_top=13560.0, offset_right=8200.0, offset_bottom=14400.0, mouse_filter=2, color="Color(0.03, 0.05, 0.09, 1)", z_index=1)
node("Traveller", None, instance=S.scene("traveller"), position="Vector2(260, 896)")
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 70, 10.0, -3, 18, .03, .11, "1.0, 0.95, 0.8, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 16, 11.0, 16, 30, .22, .42, "0.8, 0.75, 0.6, 1", S.tex("leaf"), 90, False, 14)
node("Dark", "CanvasLayer", layer=3); S.full("Night", "Dark", mat("dark", True))
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(300, 700)", zoom="Vector2(1.08, 1.08)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("deep", "Deep", "deep"), "nodes")
