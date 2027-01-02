"""Places Chapter 5 and writes game/scenes/chapter5.tscn.    python3 art/studio/scene_chapter5.py    (discards changes made by hand in Godot)"""
import json, re
from stage import *
J_ = lambda f: json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json"))
BOOK, ONE = J_("chapter5"), J_("chapter1"); LAND = BOOK["land"]; W, MID = 25600, 12000
WAY = [(-900, 700), (5000, 690), (6100, 440), (7000, 420), (7500, -200), (8300, -240), (11000, 220), (21300, 244), (22000, 310), (27500, 320)]


# 0.33: from CUT on, the way is LONGER by this much. Everything is still placed by the old numbers and moved at the end (see "the Watcher comes back"), so that nothing older looks different
CUT, LONGER = 15350, 5120


def ground(x, gap=None): return land_(x + LONGER if x > CUT else x, gap)


def land_(x, gap=None):
    for line in LAND:
        if line[0][0] <= x <= line[-1][0]:
            for (a, b), (c, d) in zip(line, line[1:]):
                if a <= x <= c and c > a: return b + (d - b) * (x - a) / (c - a)
    return gap


way = lambda c: next((b + (d - b) * (c - a) / (e - a) for (a, b), (e, d) in zip(WAY, WAY[1:]) if a <= c <= e), 320)
Stage.bare = True
S = Stage(["golden", "chapter1", "chapter5"], ground, 23); S.where.update({k: "chapter5" for k in BOOK if k != "land"}); R, mat, put, node = S.R, S.mat, S.put, S.node; flip = lambda: R.random() < .5; CLOUD = 'SubResource("cloud")'
S.where.update({k: "chapter1" for k in ("flower", "feather", "crook", "crook_light", "scarf_asleep", "scarf_awake", "platform_0", "platform_1", "platform_2", "vine_0", "vine_1")}); S.book.update({k: v for k, v in ONE.items() if k in S.where and S.where[k] == "chapter1"})
for k in ("mural_worn", "mural_tree", "mural_deer", "mural_birds", "mural_people"): S.where[k] = "village"
node("Air", "CanvasLayer", layer=-10); S.full("Fill", "Air", mat("air"))
S.forest(W, MID, way, bare=lambda c: .3, dark=lambda c: 8400 < c < 11000, clear=lambda c: 5000 < c < 6100 or 8400 < c < 11000 or 23000 < c < 24700)
P = node("Path", "Node2D", metadata__depth=0.0); poly = lambda pts: "PackedVector2Array(" + ", ".join(f"{a:.0f}, {b:.0f}" for a, b in pts) + ")"
for k, line in enumerate(LAND):
    lo, hi = line[0][0], line[-1][0]; q = max(6, int((hi - lo) / 20)); low = lambda x: max(land_(min(hi, max(lo, x + o))) for o in (-60, 0, 60)) + 330; top = [(lo + (hi - lo) * i / q, low(lo + (hi - lo) * i / q)) for i in range(q + 1)]
    node("Deep", "Polygon2D", P, color="Color(0.118, 0.067, 0.047, 1)", polygon=poly([p for p in top] + [(hi - (90 if k < len(LAND) - 1 else 0), 3000), (lo + (90 if k else 0), 3000)]))
# what is left of the place, standing behind the way
for x, k, s, h, f in ((700, 0, .92, .10, 0), (4350, 1, .86, .10, 0), (13400, 1, .9, .18, 0), (14700, 0, .84, .16, 0), (16100, 1, .92, .12, 1), (22700, 0, .95, .10, 0)): put(f"hut_{k}", P, x, ground(x) + 8, s, bool(f), mat("depth", haze=h), name="Hut")
for x, k, s in ((180, "a", .9), (1240, "b", .85), (4950, "c", .72), (7050, "a", .78), (7700, "b", .76), (11420, "b", .8), (15480, "a", .84), (17050, "c", .8), (19980, "b", .7), (22200, "a", .9), (25000, "c", 1.0)):
    if ground(x) is not None: put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.08, crest=1.0 if 6500 < x < 7300 or 11300 < x < 11500 else .35))
for n, v in BOOK.items():
    if n.startswith("ground_"): node("Ground", "Sprite2D", P, position=f"Vector2({v['at'][0]}, {v['at'][1]})", texture=S.tex(n), centered="false", material=mat("depth"))
B = node("Bodies", "StaticBody2D")
for line in LAND: S.solid("Land", B, [tuple(p) for p in line] + [(line[-1][0] - 60, 2000), (line[0][0] + 60, 2000)])
S.sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n'); E = node("Ends", "StaticBody2D")
node("Left", "CollisionShape2D", E, position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", E, position="Vector2(25250, 0)", rotation=-1.5707964, shape='SubResource("wall")')
soft = mat("depth", wind=9.0, bend=26.0); x = 60
while x < W:
    q = x + R.uniform(-44, 44); x += 84; y = ground(q)
    if y is None or abs(ground(q + 40, y) - ground(q - 40, y)) > 60: continue
    put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, q, None, R.uniform(.4, .85), flip(), soft)

# the wall of patterns, at the end
Z = node("Patterns", "Node2D", position=f"Vector2(22980, {ground(23800) - 700:.0f})", scale="Vector2(0.76, 0.76)")
node("Stone", "Sprite2D", Z, texture=S.tex("mural_worn"), centered="false", modulate="Color(0.66, 0.66, 0.68, 1)")
for n in ("deer", "people", "tree", "birds"): node(n.capitalize(), "Sprite2D", Z, texture=S.tex(f"mural_{n}"), centered="false", modulate="Color(0.72, 0.68, 0.62, 1)", material=mat("grow", True, grown=0.0))

# it stands between two old pillars, and the forest has grown over its top
for x, k, f in ((22980, 0, False), (24652, 2, True)): put(f"pillar_{k}", ".", x, ground(x) + 16, 1.24, f, mat("depth"), name="Post")
for i, x in enumerate(range(23060, 24652, 330)): put(("bough", "canopy_b", "canopy_a")[i % 3], ".", x, ground(23800) - 700 + 90 + 30 * (i % 2), .34, i % 2 == 0, mat("depth", haze=.05, wind=3.0), name="Overgrown")
for x in (23010, 23190, 24652 - 190, 24652 + 40): put(("bush_0", "bush_1")[x % 2], ".", x, None, .5, flip(), mat("depth", haze=.04, wind=3.0, bend=14.0), name="Overgrown")

# ------------------------------------------------------------------ what is only there then, or only there now
T = node("Times", "Node2D"); D = lambda: mat("depth", toned=1.0)


def thing(name, then, x, y, piece, at, size=None, shape_at=(0, 0), s=1.0, one_way=False, **meta):
    a = node(name, "StaticBody2D", T, position=f"Vector2({x}, {y})", script=S.script("then"), metadata__then="true" if then else "false", **{f"metadata__{k}": v for k, v in meta.items()})
    if piece: v = S.book[piece]; node("Art", "Sprite2D", a, texture=S.tex(piece), centered="false", offset=f"Vector2({at[0]}, {at[1]})", scale=f"Vector2({s}, {s})", material=D())
    if size: node("Shape", "CollisionShape2D", a, position=f"Vector2({shape_at[0]}, {shape_at[1]})", shape=S.box(*size), **(dict(one_way_collision="true") if one_way else {}))
    return a


def gate_(x): y = ground(x) + 8; thing("Passage", True, x, y, "gateway_then", (-380, -870)); thing("Rubble", False, x, y, "gateway_now", (-380, -870), (620, 640), (0, -320))
gate_(1750); gate_(18330)
for x in (2300, 18700): y = ground(x - 6); w = 1350 if x == 2300 else 1340; thing("Bridge", True, x, y, "span_then", (-32, -60), (w + 40, 22), (w / 2, 11)); thing("Broken", False, x, y, "span_now", (-32, -60))
for x, y, then in ((8620, -230, 0), (9260, -190, 1), (9900, -120, 0), (10540, -20, 1)): thing("Slab", bool(then), x, y, "slab_then" if then else "slab_now", (-200, -28), (352, 24), (0, 12), 1.0, True)
# the sapling, and the tree it became
thing("Sapling", True, 6700, ground(6700) + 6, "sapling", (-205, -606), s=.42)
A = thing("Tree", False, 6700, ground(6700) + 30, "trunk_c", (-380, -1724), s=.92, after='"tended"')
for x, y, v, f in ((6560, 150, 1, 1), (6930, -60, 1, 0)):
    w = ONE[f"platform_{v}"]["walk"][2]; pw = ONE[f"platform_{v}"]["size"][0]; thing("Bough", False, x, y, f"platform_{v}", (-pw / 2, -62), (w - 30, 22), (0, 14), 1.0, True, after='"tended"')
# in the past this gate was shut, and only there: in the chase she must let go in time
thing("Shut", True, 20640, ground(20640) + 8, "gateway_then", (-380, -870), (620, 880), (0, -440)); node("Leaf", "Sprite2D", "Times/Shut", texture=S.tex("door"), centered="false", offset="Vector2(-110, -590)", scale="Vector2(1.3, 0.66)", material=D())

# the stone, its plate and the door
c = node("Cube", "CharacterBody2D", position=f"Vector2(15650, {ground(15650):.0f})", script=S.script("push_stone")); node("Art", "Sprite2D", c, texture=S.tex("cube"), centered="false", offset="Vector2(-95, -174)", material=D()); node("Roots", "Sprite2D", c, texture=S.tex("roots_on"), centered="false", offset="Vector2(-150, -226)", material=D()); node("Shape", "CollisionShape2D", c, position="Vector2(0, -80)", shape=S.box(152, 156))
put("plate", ".", 16520, ground(16520) + 8, 1.0, False, D(), name="Plate"); d = node("Door", "StaticBody2D", position=f"Vector2(17240, {ground(17240) + 6:.0f})"); node("Art", "Sprite2D", d, texture=S.tex("door"), centered="false", offset="Vector2(-110, -590)", material=D()); node("Shape", "CollisionShape2D", d, position="Vector2(0, -290)", shape=S.box(130, 580))
for x in (17130, 17350): put("pillar_0", ".", x, ground(17240) + 12, 1.12, x > 17240, D(), name="Post")

node("Memory", "Node2D", position=f"Vector2(960, {ground(960) + 12:.0f})"); put("scarf_asleep", "Memory", 0, 0, .8, False, D(), name="Asleep"); put("scarf_awake", "Memory", 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
node("Vines", "Node2D"); C = node("Lights", "Node2D")
for x in (420, 2190, 3780, 6120, 8200, 11180, 15180, 17480, 22250): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, D(), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")
F = node("Flowers", "Node2D")
for x, y in ((640, 560), (1180, 540), (1750, 560), (2560, 560), (2960, 540), (3360, 560), (4100, 540), (4600, 540), (5300, 1040), (5700, 1040), (5520, 800), (6300, 280), (6560, 30), (6930, -180), (7500, -380), (7950, -380), (8620, -380), (9260, -350), (9900, -280), (10540, -190), (11600, 90), (12250, 90), (12900, 90), (13550, 90), (14200, 90), (15000, 90), (16100, 90), (16900, 90), (18330, 90), (19000, 100), (19500, 100), (20300, 90), (21000, 90), (21400, 60), (22700, 160), (24400, 160)): put("flower", F, x, y, .62, name="Flower")
Q = node("Feathers", "Node2D")
for x, y in ((5530, 1080), (6700, -330), (14650, -120)): put("feather", Q, x, y, .66, name="Feather")
Y = node("Foes", "Node2D")
for x, reach in ((4500, 100), (7750, 90), (16850, 80)): node("Foe", "Node2D", Y, position=f"Vector2({x}, {ground(x) + 4:.0f})", script=S.script("foe"), metadata__kind='"husk"', metadata__reach=float(reach), groups_="foe")
S.nodes[:] = [n.replace("groups_ = foe\n", "") for n in S.nodes]
node("Hints", "Node2D")
node("Waters", "Node2D"); node("Tank", "Node2D", "Waters", position="Vector2(5058, 730)", script=S.script("water"), size="Vector2(946, 480)", life=.9, mirror=.4, murk=.0009)
S.folk([(150, 2200), (2700, 9000), (10500, 23000)], ["pots", "peacock", "langur", "slab_2", "tortoise", "stag"], ["parrot", "kingfisher", "finch"], (1, 0, 2), 35, avoid=(1420, 1750, 2080, 18000, 18330, 18660, 20310, 20640, 20970))
node("Traveller", None, instance=S.scene("traveller"), position=f"Vector2(240, {ground(240):.0f})")
# what she can stand behind
K = node("Cover", "Node2D")
for i, x in enumerate((11750, 12400, 13050, 13700, 14350)): put(f"pillar_{i % 3}", K, x, ground(x) + 14, 1.0, bool(i % 2), mat("depth"), name="Pillar")
for i in range(70): x = 11300 + i * 55; put(R.choice(["tuft_0", "tuft_1", "fern_0"]), K, x + R.uniform(-20, 20), ground(x) + 18, R.uniform(.35, .6), flip(), soft)
node("Front", "Node2D", metadata__depth=-.32)
S.dust("Pollen", 0, 0, 1300, 700, 70, 10.0, -3, 18, .03, .11, "1.0, 0.95, 0.8, 0.6"); S.dust("FallingLeaves", 0, -300, 1300, 260, 10, 11.0, 16, 30, .22, .42, "0.8, 0.75, 0.6, 1", S.tex("leaf"), 90, False, 14)
S.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.0\nglow_hdr_threshold = 1.0\n')
node("Environment", "WorldEnvironment", environment='SubResource("env")'); node("Camera", "Camera2D", position="Vector2(900, 500)", zoom="Vector2(1.08, 1.08)")
node("Lens", "CanvasLayer", layer=5); S.full("Vignette", "Lens", mat("vignette")); node("Page", "CanvasLayer", layer=10, script=S.script("page"))

# ------------------------------------------------------------------ the Watcher comes back: 15350 to 20470
DEPTHS = {re.match(r'\[node name="([^"]+)"', n)[1]: float(re.search(r"metadata/depth = (-?[\d.]+)", n)[1]) for n in S.nodes if "metadata/depth" in n}
HEAD = re.compile(r'\[node name="([^"]+)"[^\]]*parent="([^"]+)"'); AT = re.compile(r"^position = Vector2\((-?[\d.]+), ", re.M); SIDE = re.compile(r"^offset_(left|right) = (-?[\d.]+)", re.M)
moved, more = [], []
for n in S.nodes:
    name, parent = HEAD.search(n).groups(); d = DEPTHS.get(parent, 0.0); by = LONGER * (1 - d); from_c = lambda x: (x - MID * d) / (1 - d); q, side = AT.search(n), SIDE.findall(n)
    if parent == "Path" and name.startswith("Ground"): moved.append(n); continue                       # painted for the longer land already
    if q:
        x = float(q[1]); c = from_c(x); put_ = lambda v: AT.sub(f"position = Vector2({v:.0f}, ", n)
        if d > 0 and CUT + 850 < c <= CUT + 850 + LONGER: more.append(re.sub(r'name="([^"]+)"', r'name="\1_b"', put_(x - 850 * (1 - d)), count=1))          # the forest behind it: trees from further on
        moved.append(put_(x + by) if c > CUT else n)
    elif side and name.startswith(("Mist", "Rays")):
        x = float(side[0][1]); c = from_c(x); go = lambda v: SIDE.sub(lambda m: f"offset_{m[1]} = {float(m[2]) + v}", n)
        if CUT < c <= CUT + LONGER: more.append(re.sub(r'name="([^"]+)"', r'name="\1_b"', n, count=1))
        moved.append(go(by) if c > CUT else n)
    else: moved.append(n)
S.nodes[:] = moved; ground = S.ground = land_
for n in more:                                                                                         # each into its own plane, right after its like
    parent = HEAD.search(n)[2]; k = max(i for i, m in enumerate(S.nodes) if HEAD.search(m)[2] == parent); S.nodes.insert(k + 1, n)
R.seed(330); inside = lambda parent, kind=None: max(i for i, m in enumerate(S.nodes) if HEAD.search(m)[2] == parent) + 1


def among(parent, build):
    """Nodes that build() makes are put among the children of parent, where they are drawn in their turn."""
    k = len(S.nodes); build(); new = S.nodes[k:]; del S.nodes[k:]; i = inside(parent); S.nodes[i:i] = new


def behind():
    for x, k, s, h, f in ((15980, 1, .86, .15, 0), (17560, 0, .90, .16, 1), (18800, 1, .88, .17, 1)): put(f"hut_{k}", P, x, None, s, bool(f), mat("depth", haze=h), name="Hut")
    for x, k, s in ((15420, "c", .78), (16840, "a", .80), (18330, "b", .76)): put(f"trunk_{k}", P, x, ground(x) + 26, s, flip(), mat("depth", haze=.08, crest=.35))
    x = 15390
    while x < 20450: put(R.choice(["tuft_0", "tuft_1", "tuft_1", "fern_0", "tuft_2"]), P, x + R.uniform(-44, 44), None, R.uniform(.4, .85), flip(), soft); x += 84


among("Path", behind)


def hall():
    """Where the Watcher lies until it wakes: in front of the trees and behind the way, in low mist, with a little warm sun falling in."""
    node("Hall", "Node2D", metadata__depth=0.0); put("hall", "Hall", 12530, ground(12530) + 10, 1.0, False, mat("depth", haze=.05), name="Stones")
    S.rect("Sun", "Hall", 11830, ground(12530) - 1250, 1500, 1350, mat("shafts")); S.rect("Mist", "Hall", 11630, ground(12530) - 330, 1800, 420, mat("mist", strength=.42, cloud=CLOUD))


among("Near", hall)
S.folk([(20230, 20440)], ["pots"], ["finch"], (1, 0, 2), 41); F2 = [n for n in S.nodes if 'name="Folk2"' in n or 'parent="Folk2"' in n]; S.nodes[:] = [n for n in S.nodes if n not in F2]                      # nobody lives where it walks
def times():
    y = ground(17200) + 8; thing("Barred", True, 17200, y, "gateway_then", (-380, -870), (620, 880), (0, -440)); node("Leaf", "Sprite2D", "Times/Barred", texture=S.tex("door"), centered="false", offset="Vector2(-110, -590)", scale="Vector2(1.3, 0.66)", material=D())
    thing("Trodden", False, 17200, y, "keep_2", (-310, -900), s=1.32)                                    # it has been here before
    y = ground(19700) + 10; thing("KeepThen", True, 19700, y, "keep_0", (-310, -900), (420, 880), (0, -440)); thing("KeepNow", False, 19700, y, "keep_1", (-310, -900), (420, 880), (0, -440), until='"wall"'); thing("KeepBroken", False, 19700, y, "keep_2", (-310, -900), after='"wall"')


among("Times", times)
for x, k in ((15740, 0), (17900, 1)): put(f"seen_{k}", ".", x, None, .74, False, D(), name="Told")
Y = node("Lamps", "Node2D"); S.where.update({"post_0": "lamps", "post_1": "lamps"}); S.book.update({k: v for k, v in J_("lamps").items() if k in ("post_0", "post_1")})
for x in (16100, 18130, 19440): a = node("Lamp", "Node2D", Y, position=f"Vector2({x}, {ground(x) + 6:.0f})"); put("post_0", a, 0, 0, .74, False, D(), name="Asleep"); put("post_1", a, 0, 0, .74, name="Awake", modulate="Color(1, 1, 1, 0)")
# the painting at the way in, and a lamp somebody left burning beside it (0.46)
S.nodes[:] = [n for n in S.nodes if not re.search(r'name="slab_2"[^\n]*parent="Folk"[^\n]*\]\nposition = Vector2\(11475,', n)]; S.nodes[:] = [re.sub(r"(?<=position = )Vector2\(11595, [-\d]+\)", "Vector2(11560, -163)", n) if 'name="Finch"' in n else n for n in S.nodes]          # the finch sits on the painted wall
hides = lambda n: (q := re.search(r'name="fern_[^\n]*parent="(?:Cover|Path)"[^\n]*\]\nposition = Vector2\((\d+),', n)) and 11220 < int(q[1]) < 11745          # no big ferns before it: the people in it are small
S.nodes[:] = [n for n in S.nodes if not hides(n)]
T_ = node("Together", "Node2D", position=f"Vector2(11480, {ground(11480) + 8:.0f})"); put("together", T_, 0, 0, .52, False, D(), name="Wall"); put("together_art", T_, 0, 0, .52, name="Art", modulate="Color(0.82, 0.78, 0.72, 0)")
a = node("Left", "Node2D", position=f"Vector2(11862, {ground(11862) + 6:.0f})"); put("post_0", a, 0, 0, .74, False, D(), name="Asleep"); put("post_1", a, 0, 0, .74, name="Awake")


def lights():
    for x in (17640, 20160): c = node("Crook", "Node2D", C, position=f"Vector2({x}, {ground(x) + 5:.0f})"); put("crook", c, 0, 0, .8, False, D(), name="Asleep"); put("crook_light", c, 0, 0, .8, name="Awake", modulate="Color(1, 1, 1, 0)")


k_ = len(S.nodes); lights(); new_ = S.nodes[k_:]; del S.nodes[k_:]; i = next(k for k, n in enumerate(S.nodes) if HEAD.search(n)[1] == "Crook8" and HEAD.search(n)[2] == "Lights"); S.nodes[i:i] = new_          # in the order she meets them
def flowers():
    for x, y in ((15560, 100), (16330, 100), (17200, 70), (18360, 100), (18780, 60), (19220, 100), (19700, 70), (20040, 100)): put("flower", F, x, y, .62, name="Flower")


among("Flowers", flowers)
def cover():
    for i, x in enumerate((16580, 18560, 19000)): put(f"pillar_{(i + 1) % 3}", K, x, ground(x) + 14, 1.0, bool(i % 2), mat("depth"), name="Pillar")
    for x in range(15520, 19990, 72):
        if min(abs(x - 15740), abs(x - 17900)) > 190: put(R.choice(["tuft_0", "tuft_1", "fern_0"]), K, x + R.uniform(-20, 20), ground(x) + 18, R.uniform(.35, .6), flip(), soft)


among("Cover", cover)
Z = node("Corner", "Node2D", position=f"Vector2(29862, {land_(30090) + 10 - 797 * .74:.0f})", scale="Vector2(0.74, 0.74)"); node("Stone", "Sprite2D", Z, texture=S.tex("corner", "story"), centered="false", modulate="Color(0.78, 0.78, 0.80, 1)"); node("Well", "Sprite2D", Z, texture=S.tex("corner_well", "story"), centered="false", modulate="Color(0.92, 0.88, 0.82, 1)", material=mat("grow", True, grown=0.0))      # one more piece of the wall, by itself
i = next(k for k, n in enumerate(S.nodes) if HEAD.search(n)[1] == "Traveller"); late = [n for n in S.nodes if HEAD.search(n)[1] in ("Told", "Told2", "Lamps", "Corner", "Together", "Left") or HEAD.search(n)[2].startswith(("Lamps", "Corner", "Together", "Left"))]; rest = [n for n in S.nodes if n not in late]; i = rest.index(next(n for n in rest if HEAD.search(n)[1] == "Traveller")); S.nodes[:] = rest[:i] + late + rest[i:]          # drawn behind her

# ------------------------------------------------------------------ the tower (0.95): 4060 to 4860, in the flat stretch between the bridge and the tank. What she stands on in it: docs/CHAPTER_5.md
TW = J_("tower"); S.where.update({k: "tower" for k in TW}); S.book.update(TW); LEFT, RIGHT, GROUND_, ONE_UP, TWO_UP, TOP = 4060, 4860, 694, 20, -860, -1640
S.where["bough_1"] = "lamps"; S.book["bough_1"] = J_("lamps")["bough_1"]
inside_it = lambda n: (q := AT.search(n)) and 3985 < float(q[1]) < 4985
S.nodes[:] = [n for n in S.nodes if not (inside_it(n) and (HEAD.search(n)[2].startswith("Folk") or HEAD.search(n)[2] == "Path" and HEAD.search(n)[1].startswith(("Hut", "Trunk", "trunk")) or HEAD.search(n)[2] == "Path" and "trunk_" in n.split("material")[0]))]
S.nodes[:] = [AT.sub("position = Vector2(3955, ", n) if HEAD.search(n)[2] == "Foes" and inside_it(n) else n for n in S.nodes]


def strip(parent, piece, x, y0, y1, w, then=None, sx=1.0, name="Strip"):
    """A piece cut to the height y0..y1 (its lower end at y1), stacked if it is too short. then: None it stands in both times, and only looks different."""
    h_ = TW[piece + "_then"]["size"][1]; y = y1
    while y > y0 + 1:
        h = min(h_, y - y0)
        for t in ((True, False) if then is None else (then,)): a = node(name, "Node2D", parent, position=f"Vector2({x}, {y - h})", script=S.script("then_art"), metadata__then="true" if t else "false"); node("Art", "Sprite2D", a, texture=S.tex(f"{piece}_{'then' if t else 'now'}"), centered="false", region_enabled="true", region_rect=f"Rect2(0, {h_ - h}, {w}, {h})", scale=f"Vector2({sx}, 1)", material=D())
        y -= h


def plank(parent, x0, x1, y, name="Floor"):
    for t in (True, False): a = node(name, "Node2D", parent, position=f"Vector2({x0}, {y - 16})", script=S.script("then_art"), metadata__then="true" if t else "false"); node("Art", "Sprite2D", a, texture=S.tex(f"tw_boards_{'then' if t else 'now'}"), centered="false", region_enabled="true", region_rect=f"Rect2({0 if x0 < 4300 else 680 - (x1 - x0)}, 0, {x1 - x0}, 90)", material=D())


k_ = len(S.nodes); U = node("Tower", "Node2D")
for k, (a, b) in enumerate(((ONE_UP, GROUND_), (TWO_UP, ONE_UP), (TOP, TWO_UP))): strip(U, f"tw_room_{k}", 4120, a, b + 6, 680, name="Room")
strip(U, "tw_side", LEFT - 25, TOP + 10, 394, 130); strip(U, "tw_side", RIGHT - 105, TOP + 10, GROUND_ + 14, 130)
for x0, x1, y in ((4140, 4600, ONE_UP), (4140, 4500, TWO_UP), (4660, 4780, TWO_UP), (4040, 4560, TOP), (4755, 4880, TOP)): plank(U, x0, x1, y)
for t in (True, False): a = node("Edge", "Node2D", U, position=f"Vector2(4040, {TOP})", script=S.script("then_art"), metadata__then="true" if t else "false"); node("Art", "Sprite2D", a, texture=S.tex(f"tw_edge_{'then' if t else 'now'}"), centered="false", offset="Vector2(0, -178)", region_enabled="true", region_rect="Rect2(0, 0, 540, 190)", material=D())
b = node("Walls", "StaticBody2D", U); S.solid("West", b, [(LEFT, TOP), (LEFT + 80, TOP), (LEFT + 80, 394), (LEFT, 394)]); S.solid("East", b, [(RIGHT - 80, TOP), (RIGHT, TOP), (RIGHT, GROUND_ + 40), (RIGHT - 80, GROUND_ + 40)])
for x0, x1, y in ((4140, 4600, ONE_UP), (4140, 4500, TWO_UP), (4660, 4780, TWO_UP), (4140, 4560, TOP)): S.solid("Floor", b, [(x0, y), (x1, y), (x1, y + 30), (x0, y + 30)])
for x, y in ((4225, -500), (4650, -1372)): put("tw_stone", U, x, y, 1.0, x > 4500, mat("depth"), name="Stone") if False else node("Stone", "Sprite2D", U, position=f"Vector2({x}, {y})", texture=S.tex("tw_stone"), centered="false", offset="Vector2(-115, -20)", flip_h="true" if x > 4500 else "false", material=mat("depth")); S.solid("Ledge", b, [(x - 88, y), (x + 88, y), (x + 88, y + 24), (x - 88, y + 24)], True)
h_ = node("Hoist", "StaticBody2D", U, position=f"Vector2(4250, {TWO_UP - 1})"); S.solid("Shape", h_, [(-104, 0), (104, 0), (104, 24), (-104, 24)], True)
for n_, t in (("Then", "then"), ("Now", "now")): node(n_, "Sprite2D", h_, texture=S.tex(f"tw_hoist_{t}"), centered="false", offset="Vector2(-130, -300)", material=D())
new_ = S.nodes[k_:]; del S.nodes[k_:]; i = next(k for k, n in enumerate(S.nodes) if HEAD.search(n)[1] == "Times"); S.nodes[i:i] = new_


def steps():
    for x, y in ((4240, 520), (4440, 390), (4665, 268), (4235, -160), (4440, -330), (4185, -1850)): thing("Step", True, x, y, "tw_step", (-115, -15), (198, 22), (0, 11), 1.0, True)
    thing("Root", False, 4612, -620, "bough_1", (-165, -36), (212, 20), (0, 10), 1.0, True)
    thing("Hatch", True, 4580, TWO_UP, None, None, (160, 30), (0, 15)); node("Art", "Sprite2D", "Times/Hatch", position="Vector2(-82, -16)", texture=S.tex("tw_boards_then"), centered="false", region_enabled="true", region_rect="Rect2(300, 0, 164, 90)", material=D())
    thing("Partition", True, 4385, -1365, None, None, (36, 550)); node("Art", "Sprite2D", "Times/Partition", position="Vector2(-26, -275)", scale="Vector2(0.4, 0.611)", texture=S.tex("tw_side_then"), centered="false", material=D())
    thing("Mast", True, 4185, TOP, None, None); node("Art", "Sprite2D", "Times/Mast", position="Vector2(-13, -206)", scale="Vector2(0.2, 0.24)", texture=S.tex("tw_side_then"), centered="false", material=D())


among("Times", steps)
def up_there():
    for x, y in ((4240, 390), (4440, 260), (4225, -630), (4612, -750), (4250, -1060), (4250, -1380), (4650, -1500), (4980, -1560), (5130, -1180), (5250, -760), (5350, -330), (5430, 120), (5500, 520)): put("flower", F, x, y, .62, name="Flower")


among("Flowers", up_there); among("Feathers", lambda: put("feather", Q, 4185, -2270, .66, name="Feather"))
# the whole place from above, and the people in it (then)
VS = 2.15; VX, VY = 4500 * (1 - .35) + MID * .35 - 1300 * VS, -1230 - 600 * VS
k_ = len(S.nodes); w_ = node("View", "Node2D", metadata__depth=.35, modulate="Color(1, 1, 1, 0)", visible="false"); VV = J_("village")
for n_, t in (("Now", "now"), ("Then", "then")): node(n_, "Sprite2D", w_, position=f"Vector2({VX:.0f}, {VY:.0f})", scale=f"Vector2({VS}, {VS})", texture=S.tex(f"tw_view_{t}"), centered="false")
node("People", "Node2D", w_, position=f"Vector2({VX:.0f}, {VY:.0f})", scale=f"Vector2({VS}, {VS})")
S.where.update({k: "village" for k in ("carrier", "carrier_b", "child", "boy", "elder", "gatherer", "gatherer_b", "cow", "painter")})
for i, (piece, x, y, s, pace, f) in enumerate((("carrier", 1180, 905, .30, 15, 0), ("carrier_b", 1085, 842, .26, 14, 0), ("child", 760, 838, .27, 46, 0), ("boy", 700, 836, .27, 46, 0), ("elder", 900, 1000, .33, 0, 0), ("gatherer", 1420, 880, .29, 0, 0), ("gatherer_b", 1500, 894, .30, 0, 1), ("carrier", 1900, 846, .27, -14, 1), ("carrier_b", 1990, 850, .27, -14, 1),
    ("child", 2160, 872, .27, -44, 1), ("painter", 2050, 720, .20, 0, 1), ("carrier", 1100, 690, .17, -8, 1), ("carrier", 1560, 740, .21, 9, 0), ("boy", 1620, 712, .19, 27, 0), ("cow", 930, 900, .22, 0, 0), ("cow", 1380, 770, .15, 0, 1), ("elder", 1480, 700, .18, 0, 1), ("gatherer", 1180, 740, .19, 0, 1), ("painter", 300, 1046, .36, 0, 1), ("carrier_b", 620, 1050, .36, 17, 0), ("child", 1000, 985, .33, -50, 1))):
    v = VV[piece]; n = v.get("frames", 1); w = v["size"][0] / n; node("Someone", "Sprite2D", "View/People", position=f"Vector2({x}, {y})", scale=f"Vector2({s}, {s})", texture=S.tex(piece), hframes=n, centered="false", offset=f"Vector2({-w / 2:.0f}, {-v['foot']})", flip_h="true" if f else "false", modulate="Color(1.05, 0.96, 0.84, 1)", metadata__pace=float(pace))
new_ = S.nodes[k_:]; del S.nodes[k_:]; i = next(k for k, n in enumerate(S.nodes) if HEAD.search(n)[1] == "Path"); S.nodes[i:i] = new_
print(S.write("chapter5", "Chapter5", "chapter5"), "nodes")
