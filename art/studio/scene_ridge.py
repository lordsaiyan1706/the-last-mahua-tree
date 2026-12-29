"""Places "The Ridge of Winds" and writes game/scenes/ridge.tscn.    python3 art/studio/scene_ridge.py    (discards changes made by hand in Godot)
She leaps twice (470 high) and glides, but up here she sinks 320 a second: a gap of 1700 needs the wind behind her, a wall of 700 the wind below her."""
import json
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE, THREE = J_("ridge"), J_("chapter1"), J_("chapter3"); LAND = BOOK["land"]; W, MID = 14900, 7000


def ground(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


WAY = [(-900, 900), (1200, 860), (1800, 260), (4900, 200), (6200, -480), (6900, -600), (7300, -900), (7700, -800), (9900, -560), (12600, -560), (13300, -650), (20000, -650)]
way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 900)
S = Stage(["golden", "chapter1", "chapter3", "ridge"], ground, 29); S.where.update({k: "ridge" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({k: "chapter3" for k in THREE if k.startswith(("clump_", "crown_"))}); S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "gate", "birds")}); S.book.update({k: ONE[k] for k in ("flower", "feather", "crook", "crook_light", "gate", "birds")})
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("open_sky", True, day=S.tex("sky_0"), evening=S.tex("sky_1")))
# ------------------------------------------------------------------ the open land, in planes. All of it stands on something: ranges, the forest far below, slopes of grass, hills that end where the land ends
def plane(name, d): L, at = S.layer(name, d, MID); return L, at, (lambda c: way(c) - (way(c) - 230 - 1080) * d * .55)
def lengths(piece, L, at, up, d, s, line, low, **m):                                           # one long picture after the other; each ends where the next begins
    v = S.book[piece + "_0"]["size"]; step = v[0] * s - 4; x = at(0) - 2600; k = 0
    while x < at(W) + 1800: c = (x + step / 2 - MID * d) / (1 - d); put(f"{piece}_{0}", L, x + step / 2, low(c, up) - line * s, s, False, mat("depth", **m)); x += step; k += 1
LEVEL = lambda y: (lambda c, up: y)
L, at, up = plane("Hills", .93); lengths("range", L, at, up, .93, 1.0, 250, LEVEL(330), haze=.50)
for k_ in range(3): put(f"mesa_{k_ % 2}", L, at(2600) + k_ * 1900 - 700, 640, (.62, .46, .56)[k_], k_ == 2, mat("depth", haze=.52, sink=1.0))
L, at, up = plane("Distance", .84); lengths("forest", L, at, up, .84, 1.0, 190, LEVEL(560), haze=.40)
S.rect("Mist", L, at(0) - 2600, 420, W * .16 + 5000, 420, mat("mist", strength=.80, cloud=CLOUD))
L, at, up = plane("Middle", .68); lengths("forest", L, at, up, .68, 1.25, 190, LEVEL(800), haze=.20)
for c in range(-3800, W + 2000, 4200): S.rect("Mist", L, at(c), 640, 4300 * .32 + 500, 460, mat("mist", strength=.60, cloud=CLOUD))
L, at, up = plane("Far", .46); lengths("slope", L, at, up, .46, .86, 330, LEVEL(790), haze=.24, wind=5.0)
for c in range(600, W, 1700):
    if R.random() < .5: put(f"bent_{R.randrange(2)}", L, at(c), 850, R.uniform(.5, .7), False, mat("depth", haze=.26, wind=5.0))
for c in range(-2600, W + 1000, 3400): S.rect("Mist", L, at(c), 830, 3400 * .54 + 400, 520, mat("mist", strength=.50, cloud=CLOUD))
S.rect("Beams", ".", -2000, -2000, 6000, 5000, mat("sun_rays"))          # over the far land, behind everything near: ridge.gd keeps it in the picture and dims it when something hides the sun
L, at, up = plane("Near", .22)
for c, s, dy in ((250, 1.15, 90), (1750, .95, 330), (6500, 1.0, 420), (13500, 1.15, 130), (15300, 1.1, 90)): put(f"knoll_{int(c) % 2}", L, at(c), up(c) - 330 * s + dy, s, False, mat("depth", haze=.07, wind=6.0))
for c, k, s, dy in ((760, 1, .95, 70), (2060, 0, .72, 90), (6900, 0, .72, 370), (12950, 1, .95, 100), (14600, 0, 1.0, 90)): put(f"bent_{k}", L, at(c), up(c) + dy, s, False, mat("depth", haze=.08, wind=5.0))
for q in (-200, 160, 480, 900): put(f"clump_{R.randrange(3)}", L, at(q), up(q) + 120, R.uniform(.74, .92), flip(), mat("depth", haze=.09, wind=4.0, sink=1.0))

P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; n = max(6, int((hi - lo) / 60)); low = lambda x: max(ground(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 1200; lean = lambda y, top: 90 * (y - top) / (2300 - top); l = lambda y: lean(y, line[0][1]) if k else 0; r = lambda y: lean(y, line[-1][1]) if k < len(LAND) - 1 else 0
    top = [(lo + (hi - lo) * i / n, low(lo + (hi - lo) * i / n)) for i in range(n + 1)]; top = [(lo + l(top[0][1]), top[0][1])] + [p for p in top if lo + l(p[1]) < p[0] < hi - r(p[1])] + [(hi - r(top[-1][1]), top[-1][1])]
    node("Deep", "Polygon2D", P, color="Color(0.329, 0.165, 0.118, 1)", polygon=poly(top + [(hi - r(3200), 3200), (lo + l(3200), 3200)]))
for x, s in ((120, .8), (520, .72)): put(f"clump_{R.randrange(3)}", P, x, ground(x) + 60, s, flip(), mat("depth", haze=.06, wind=5.0))
for x, k, s in ((1760, 0, .8), (4570, 1, .7), (6420, 1, .75), (13900, 0, .95)): put(f"bent_{k}", P, x, ground(x) + 14, s, False, mat("depth", haze=.06, wind=5.0))
# the great hollow canes at the end of the ridge
O = node("Organ", "Node2D", P)
for x, k in ((13240, 0), (13380, 2), (13130, 3), (13520, 4), (13650, 1)): put(f"organ_{k}", O, x, ground(x) + 26, .86, k == 2, mat("depth", haze=.03))
Y = node("Rows", "Node2D", P)                                                                 # canes that bow stand behind the brink they lean over
for name, x, y, n_, deep, throw, scr, beat, blow in (("RowA", 4950, 212, 10, 920, 760, "ScreenC", 7.2, 4.6), ("RowB", 10404, -548, 8, 860, 520, "", 5.6, 2.9), ("RowC", 11604, -548, 8, 860, 520, "", 5.6, 2.7)):
    node(name, "Node2D", Y, position=f"Vector2({x}, {y})", script=S.script("bowing"), metadata__count=n_, metadata__deep=float(deep), metadata__throw=float(throw), metadata__screen=f'"{scr}"', metadata__beat=beat, metadata__blow=blow)
for n_, v in BOOK.items():
    if n_.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n_), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for line in LAND:
    for part in pieces([tuple(p) for p in line]): S.solid("Land", B, part + [(part[-1][0], 2200), (part[0][0], 2200)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(14500, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=14.0, bend=30.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 84; y = ground(q)
    if y is None or 4950 < q < 6160 or 10400 < q < 11400 or 11600 < q < 12600 or max(abs((ground(q + o) or y) - y) for o in (-46, 46)) > 40: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_0", "tuft_2"]), P, q, None, R.uniform(.5, .95), False, soft)
for x, s in ((900, .34), (2060, .34), (4640, .32), (6460, .34), (7300, .20), (10160, .24), (12960, .34), (13780, .34), (14200, .34)): put(f"field_{x % 2}", P, x, ground(x) + 22, s, False, mat("depth", wind=18.0, bend=20.0), name="Grass")

# ------------------------------------------------------------------ the screens, and what the wind does behind them
V = node("Winds", "Node2D"); Z = node("Screens", "Node2D"); rect = lambda r: "Rect2({}, {}, {}, {})".format(*r)
SCREENS = (("ScreenA", 1190, 0, "", (1240, 560, 260, 320), 300, (1140, 60, 340, 840)), ("ScreenB", 2420, 1, "", (2470, -520, 2050, 960), 430, (2360, -640, 300, 830)), ("ScreenC", 4720, 1, "", (4780, -60, 1330, 240), 200, (4660, -520, 280, 710)),
           ("ScreenD", 6560, 0, "", (6620, -900, 470, 330), 260, (6500, -1460, 400, 900)), ("ScreenE", 7270, 0, "ScreenD", (7330, -2050, 2520, 1560), 470, (7210, -1760, 280, 520)), ("ScreenF", 12830, 1, "", (12900, -1100, 1100, 520), 0, (12770, -1160, 290, 540)))
for name, x, up_, fed, lane, push, column in SCREENS:
    a = node(name, "Node2D", Z, position=f"Vector2({x}, {ground(x) + 6:.0f})", script=S.script("windscreen"), metadata__up="true" if up_ else "false", metadata__fed=f'"{fed}"', metadata__lane=rect(lane), metadata__push=float(push), metadata__column=rect(column))
    node("Mat", "Sprite2D", a, position="Vector2(0, -302)", texture=S.tex("screen"), centered="false", offset="Vector2(-165, -18)", scale="Vector2(0.80, 0.80)", material=mat("depth")); put("stand", a, 0, 0, .84, False, mat("depth"), name="Stand")
    S.rect(name + "Along", V, *lane, mat("wind", cloud=CLOUD)); S.rect(name + "Up", V, *column, mat("wind", cloud=CLOUD, upward="true", speed=560.0))
node("Wheel", "Sprite2D", position="Vector2(7360, -1690)", texture=S.tex("wheel"), scale="Vector2(0.72, 0.72)", material=mat("depth"))
node("WheelPost", "Line2D", P, points="PackedVector2Array(7452, -1226, 7446, -1420, 7424, -1600, 7362, -1690)", width=15.0, default_color="Color(0.42, 0.27, 0.16, 1)", joint_mode=2)
a = node("Gate", "StaticBody2D", position=f"Vector2(9990, {ground(9990):.0f})"); put("gate", a, 0, 14, 1.12, False, mat("depth"), name="Art"); put("gate", a, 0, -388, 1.0, True, mat("depth"), name="Upper"); node("Shape", "CollisionShape2D", a, position="Vector2(0, -620)", shape=S.box(110, 1300))
for x, k in ((880, 0), (4540, 1)): put(f"wind_{k}", ".", x, ground(x) + 6, .64, False, mat("depth"), name="Told")

node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x in (300, 1640, 4390, 6260, 7150, 10230, 11500, 12690): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, mat("depth"), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
K = node("Flowers", "Node2D")
for x, y in ((620, 740), (1310, 620), (1310, 380), (1320, 160), (1900, 40), (2510, -100), (2900, -120), (3300, -80), (3700, 0), (4050, 60), (4800, 20), (5150, 60), (5500, 60), (5850, 60), (6080, -160), (6120, -420), (6420, -720), (6700, -900), (6720, -1200), (6980, -1380), (7600, -1420), (8100, -1300), (8600, -1160), (9100, -980), (9600, -780), (10340, -720), (10650, -700), (11000, -700), (11500, -720), (11850, -700), (12200, -700), (13000, -780)): put("flower", K, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((2510, -640), (4800, -500), (7360, -1880)): put("feather", Q, x, y, .66, name="Feather")
G = node("Birds", "Node2D")
for x in (1860, 1930, 6400, 13760, 13840): node("Bird", "Sprite2D", G, position=f"Vector2({x}, {ground(x) + 2:.0f})", texture=S.tex("birds"), hframes=4, centered="false", offset="Vector2(-50, -73)", scale="Vector2(0.62, 0.62)", script=S.script("bird"))
node("Foes", "Node2D"); node("Hints", "Node2D")
S.folk([(120, 1000), (1560, 2360), (6180, 6480), (13760, 13960)], ["stag", "peacock", "porcupine"], ["parrot"], (1, 2, 1), 5, every=1200, avoid=(880, 1190, 4540, 12830))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(200, {ground(200):.0f})")
L, at = S.layer("Front", -.32, MID); up = lambda c: way(c) - (way(c) - 1310) * -.32 * .55                       # close to the eye: grass below, leaves above, only where she has ground under her
for c, k, s in ((150, 0, 1.2), (1300, 1, 1.0), (13300, 0, 1.1), (14350, 1, 1.2)): put(f"lens_{k}", L, at(c), up(c) + 560, s, False, mat("depth", wind=16.0, tint="Color(0.16, 0.085, 0.07, 1)"))
for c, k in ((60, 0), (1750, 1), (14150, 1)): put("bough_soft", L, at(c), up(c) - 985 + (way(c) - 1310) * .10, 1.0, k == 1, mat("depth", wind=8.0, anchor=0.0, tint="Color(0.12, 0.075, 0.06, 1)"))
S.dust("Pollen", 0, 0, 1300, 700, 70, 7.0, -3, 60, .04, .13, "1.4, 1.1, 0.6, 0.7"); S.dust("FallingLeaves", 0, -300, 1300, 260, 14, 7.0, 10, 150, .16, .34, "1, 0.84, 0.5, 1", S.tex("leaf"), 160, False, 20)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.03\nglow_hdr_threshold = 0.95\nadjustment_enabled = true\nadjustment_contrast = 1.10\nadjustment_saturation = 1.12\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 700)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))
print(S.write("ridge", "Ridge", "ridge"), "nodes")
