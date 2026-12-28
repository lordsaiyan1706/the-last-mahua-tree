"""
Places the painted pieces and writes game/scenes/golden.tscn.   python3 art/studio/scene_golden.py

The result is an ordinary Godot scene: every tree, log and fern is its own node and can be moved in the editor.
Running this again overwrites such edits, so once the level is being dressed by hand, stop using it.
"""
import json, os, random
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BOOK = json.load(open(f"{ROOT}/game/assets/environment/golden/pieces.json"))
G = BOOK["lines"]["ground"]
R = random.Random(12)
W = 6144
SUN_X = 3000                                    # layers line up as placed when the camera stands here


def ground(x):
    for (a, b), (c, d) in zip(G, G[1:]):
        if a <= x <= c: return b + (d - b) * (x - a) / (c - a)
    return G[-1][1]


ext, sub, nodes, seen = [], [], [], {}


def tex(name, folder="environment/golden"):
    if name not in seen:
        seen[name] = 1; ext.append(f'[ext_resource type="Texture2D" path="res://assets/{folder}/{name}.webp" id="{name}"]')
    return f'ExtResource("{name}")'


def shader(name):
    if "s_" + name not in seen:
        seen["s_" + name] = 1; ext.append(f'[ext_resource type="Shader" path="res://shaders/{name}.gdshader" id="s_{name}"]')
    return f'ExtResource("s_{name}")'


mats = {}


def mat(sh, **k):
    key = (sh, tuple(sorted(k.items())))
    if key not in mats:
        mats[key] = f"m{len(mats)}"
        sub.append(f'[sub_resource type="ShaderMaterial" id="{mats[key]}"]\nshader = {shader(sh)}\n' + "".join(f"shader_parameter/{a} = {b}\n" for a, b in k.items()))
    return f'SubResource("{mats[key]}")'


def node(name, kind, parent, **k):
    n = seen.get("n_" + name, 0); seen["n_" + name] = n + 1
    full = name if n == 0 else f"{name}{n + 1}"
    nodes.append(f'[node name="{full}" type="{kind}" parent="{parent}"]\n' + "".join(f"{a} = {b}\n" for a, b in k.items()))
    return full


def put(piece, parent, x, y=None, s=1.0, flip=False, material=None, turn=0.0, name=None, mod=None):
    """Stands a piece with its foot on y (default: the ground), or hangs it by its top edge if it has no foot."""
    v = BOOK[piece]; k_, m_ = v.get("k", 1), v.get("margin", 0); o_ = BOOK[v.get("of", piece)]
    (w, h), foot = o_["size"], o_.get("foot")
    if y is None: y = ground(x) + 6
    o = ((-w / 2 - m_) / k_, ((-foot if foot else 0) - m_) / k_)
    s *= k_
    k = dict(position=f"Vector2({x:.0f}, {y:.0f})", scale=f"Vector2({-s if flip else s:.3f}, {s:.3f})", texture=tex(piece), centered="false", offset=f"Vector2({o[0]:.0f}, {o[1]:.0f})", material=material)
    if turn: k["rotation"] = f"{turn:.3f}"
    if mod: k["modulate"] = f"Color({mod})"
    node(name or piece, "Sprite2D", parent, **k)


def layer(name, depth):
    node(name, "Node2D", ".", metadata__depth=depth)
    nodes[-1] = nodes[-1].replace("metadata__depth", "metadata/depth")
    return name


def rays(parent, x, y, w, h, **k): node("Rays", "ColorRect", parent, offset_left=float(x), offset_top=float(y), offset_right=float(x + w), offset_bottom=float(y + h), mouse_filter=2, material=mat("rays", **k))


def mist(parent, x, y, w, h, strength): node("Mist", "ColorRect", parent, offset_left=float(x), offset_top=float(y), offset_right=float(x + w), offset_bottom=float(y + h), mouse_filter=2, material=mat("mist", strength=strength, cloud='SubResource("cloud")'))


sub.append('[sub_resource type="FastNoiseLite" id="noise"]\nnoise_type = 3\nfrequency = 0.006\nfractal_octaves = 4\n')
sub.append('[sub_resource type="NoiseTexture2D" id="cloud"]\nwidth = 512\nheight = 512\nseamless = true\nnoise = SubResource("noise")\n')

# ------------------------------------------------------------------ back to front
node("Air", "CanvasLayer", ".", layer=-10)
node("Fill", "ColorRect", "Air", anchors_preset=15, anchor_right=1.0, anchor_bottom=1.0, mouse_filter=2, material=mat("air"))

L = layer("Distance", .80)                      # barely there: pale trunks in the light
D = dict(haze=.84, sink=1.0)
for i in range(26):
    x = 300 + i * 218 + R.uniform(-110, 110); s = R.uniform(.36, .52)
    put(f"trunk_{R.choice('abc')}_far", L, x, 1330 + R.uniform(-20, 30), s, R.random() < .5, mat("depth", **D))
for i in range(12): put(R.choice(["canopy_a_far", "canopy_b_far"]), L, 300 + i * 500 + R.uniform(-120, 120), 210 + R.uniform(-60, 90), R.uniform(.7, .95), R.random() < .5, mat("depth", haze=.80, wind=2.0))
for i in range(16): put("bush_0_far", L, 350 + i * 360 + R.uniform(-90, 90), 1340 + R.uniform(-6, 40), R.uniform(1.0, 1.5), R.random() < .5, mat("depth", **D))
mist(L, -600, 900, 7600, 620, .75)
rays(L, 700, -100, 2900, 1500, strength=.95, count=9.0, seed=1.0); rays(L, 3300, -100, 2400, 1500, strength=.7, count=7.0, seed=4.0)

L = layer("Far", .56)
D = dict(haze=.60, sink=1.0)
for x, k, s, f in ((900, "a", .82, 0), (1330, "b", .78, 1), (1790, "c", .86, 1), (2290, "b", .80, 0), (2690, "a", .74, 1), (3480, "b", .80, 1), (3900, "c", .88, 0), (4340, "a", .84, 1), (4800, "b", .86, 0), (5230, "c", .90, 1)):
    put(f"trunk_{k}_mid", L, x, 1390, s * .82, f, mat("depth", **D))
for x, k, y, s in ((760, "a", 120, 1.05), (1420, "b", 60, 1.0), (2010, "a", 150, .95), (3700, "a", 100, 1.05), (4250, "c", 60, 1.0), (4850, "a", 130, 1.1), (5400, "c", 90, 1.0)):
    put(f"canopy_{k}_mid", L, x, y, s, R.random() < .5, mat("depth", haze=.52, wind=3.0))
for i in range(15): put(R.choice(["bush_0_mid", "bush_1_mid", "fern_0_mid"]), L, 700 + i * 340 + R.uniform(-90, 90), 1400 + R.uniform(0, 36), R.uniform(1.0, 1.45), R.random() < .5, mat("depth", haze=.58, sink=1.0))
mist(L, -200, 1020, 6600, 520, .70)
rays(L, 900, -60, 2300, 1560, strength=1.0, count=6.0, seed=2.2); rays(L, 2300, -60, 1700, 1560, strength=.9, count=5.0, seed=7.0)

L = layer("Near", .26)
D = dict(haze=.26, sink=1.0)
for x, k, s, f in ((330, "c", .98, 0), (1010, "b", .95, 0), (1960, "a", 1.0, 1), (4060, "c", 1.02, 1), (4640, "b", .98, 1), (5480, "a", 1.0, 0), (5990, "c", 1.05, 0)):
    put("trunk_" + k + ("_plain" if k == "a" else ""), L, x, ground(x) + 50, s, f, mat("depth", **D))
for x, k, y, s in ((300, "a", -40, 1.05), (980, "a", -120, 1.0), (1750, "b", -60, .95), (2280, "a", -170, .9), (3950, "a", -110, 1.05), (4700, "a", -60, 1.05), (5450, "c", -100, 1.0), (6000, "a", -40, 1.0)):
    put("canopy_" + k, L, x, y, s, R.random() < .5, mat("depth", haze=.20, wind=5.0))
for i in range(24):
    x = 80 + i * 262 + R.uniform(-70, 70)
    if abs(x - SUN_X) < 520: continue
    put(R.choice(["bush_0", "bush_1", "fern_0", "fern_1", "sapling"]), L, x, ground(x) + R.uniform(18, 46), R.uniform(.8, 1.2), R.random() < .5, mat("depth", haze=.24, wind=5.0))
mist(L, 0, 1120, 6144, 460, .42)
rays(L, 1500, -80, 1900, 1560, strength=.8, count=5.0, seed=5.5)

# ---- the plane she walks on
L = layer("Path", 0.0)
MX, MY = SUN_X - 1430 * .6, ground(SUN_X) + 18 - BOOK["mahua_wood"]["foot"]
for x in (4720,): put("root_arch", L, x, ground(x) + 60, .86, False, mat("depth", haze=.05), name="RootArch")
for x, y, s in ((4150, -150, .9), (4900, -190, 1.0), (5560, -130, .9)): put("canopy_a", L, x, y, s, R.random() < .5, mat("depth", haze=.06, wind=5.0, tint="Color(0.62, 0.66, 0.6, 1)"), name="VaultCrown")
put("root_arch", L, 5900, ground(5900) + 90, .74, True, mat("depth", haze=.12), name="RootArchFar")
node("Mahua", "Node2D", L, position=f"Vector2({MX:.0f}, {MY:.0f})")
M = L + "/Mahua"
for n, t, m in (("Crown", "mahua_crown", mat("depth", haze=.08, wind=5.0)), ("Wood", "mahua_wood", mat("mahua_light")), ("DryLeaves", "mahua_leaves_dry", mat("depth", wind=5.0, opacity=0.0)), ("Leaves", "mahua_leaves", mat("depth", wind=6.0)), ("Flowers", "mahua_flowers", mat("depth", wind=9.0))):
    node(n, "Sprite2D", M, texture=tex(t), centered="false", material=m)
put("stump", L, 2090, ground(2090) + 92, .92, False, mat("depth"), name="Stump")
for i in range(3): node(f"Ground{i}", "Sprite2D", L, position=f"Vector2({i * 2048}, 1180)", texture=tex(f"ground_{i}"), centered="false", material=mat("depth"))
lx, ly = BOOK["fallen_log"]["at"]
node("FallenLog", "Sprite2D", L, position=f"Vector2({lx}, {ly})", texture=tex("fallen_log"), centered="false", material=mat("depth"))
for x, y, k, s in (): put(f"moss_{k}", L, x, y, s, R.random() < .5, mat("depth", wind=7.0, anchor=0.0))
for x, y, s in ((4440, 760, .62), (4760, 690, .74), (5010, 800, .55), (5500, 830, .58)): put("seed_lamp", L, x, y, s, R.random() < .5, mat("depth", wind=10.0, anchor=0.0), name="SeedLamp")
soft = lambda b: mat("depth", wind=6.0, bend=b)
for i in range(64):
    x = 70 + i * 96 + R.uniform(-40, 40)
    if 960 < x < 1800 and R.random() < .5: continue
    myst = x > 3900
    k = R.choice(["tuft_0", "tuft_1", "tuft_0", "tuft_2"]) if not myst else R.choice(["tuft_1", "fern_0", "tuft_1", "tuft_0"])
    put(k, L, x, None, R.uniform(.45, .85) if "fern" not in k else R.uniform(.35, .5), R.random() < .5, soft(26.0) if "mush" not in k else mat("depth"))
for x, k, s in ((170, "fern_1", .62), (742, "fern_0", .5), (1985, "fern_1", .55), (610, "mushrooms_0", .6), (1330, "fern_0", .7), (1470, "mushrooms_0", .7), (1660, "fern_1", .55), (2240, "fern_0", .6), (3700, "fern_1", .6), (3840, "sapling", .5), (4210, "mushrooms_1", .62), (4930, "mushrooms_1", .5), (5330, "mushrooms_1", .7), (5700, "fern_0", .7)):
    put(k, L, x, None, s, R.random() < .5, soft(30.0) if "mush" not in k else mat("depth"))

# ---- in front of her
L = layer("Front", -.32)
dark = lambda b=2.0, w=6.0, an=1.0: mat("depth", haze=0.0, wind=w, anchor=an, tint="Color(0.075, 0.105, 0.075, 1)")
for x, y, s, f, t in ((-560, 400, .95, 0, .05), (340, 440, .85, 1, -.04), (1130, 360, .9, 0, .06), (4560, 330, .95, 0, .05), (5380, 360, .9, 1, -.05), (6250, 420, .95, 0, .04), (7000, 440, .95, 1, 0)):
    put("bough_soft", L, x, y, s, f, dark(1.5, 7.0, 0.0), t)
for x, k, s in ((-420, "bush_0", 1.5), (60, "fern_0", 1.7), (820, "tuft_0", 2.6), (1500, "fern_0", 1.6), (4420, "tuft_1", 2.8), (5100, "bush_0", 1.3), (5800, "fern_0", 1.8), (6500, "bush_0", 1.5), (7200, "fern_0", 1.8)):
    put(k + "_soft", L, x, 1890, s, R.random() < .5, dark())
put("trunk_b_soft", L, -760, 1950, 1.15, True, dark(2.0, 0.0)); put("trunk_c_soft", L, 7250, 1950, 1.1, False, dark(2.0, 0.0))

# ------------------------------------------------------------------ light, particles, bodies
world = "\n".join(nodes); nodes = []
sub.append('[sub_resource type="Gradient" id="dotg"]\noffsets = PackedFloat32Array(0, 0.3, 1)\ncolors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 0.4, 1, 1, 1, 0)\n')
sub.append('[sub_resource type="GradientTexture2D" id="dot"]\ngradient = SubResource("dotg")\nwidth = 64\nheight = 64\nfill = 1\nfill_from = Vector2(0.5, 0.5)\nfill_to = Vector2(1, 0.5)\n')
sub.append('[sub_resource type="Gradient" id="life"]\noffsets = PackedFloat32Array(0, 0.2, 0.75, 1)\ncolors = PackedColorArray(1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0)\n')
sub.append('[sub_resource type="CanvasItemMaterial" id="add"]\nblend_mode = 1\n')


def dust(n, x, y, ex, ey, amt, life, g, v, s0, s1, c, t='SubResource("dot")', spin=0, add=True, sway=0):
    node(n, "CPUParticles2D", ".", position=f"Vector2({x}, {y})", amount=amt, texture=t, lifetime=life, preprocess=life, emission_shape=3, emission_rect_extents=f"Vector2({ex}, {ey})", direction="Vector2(-1, 0.25)", spread=50.0, gravity=f"Vector2(0, {g})",
         initial_velocity_min=v * .4, initial_velocity_max=v, scale_amount_min=s0, scale_amount_max=s1, color=f"Color({c})", color_ramp='SubResource("life")', **(dict(angle_min=-180.0, angle_max=180.0, angular_velocity_min=-spin, angular_velocity_max=spin) if spin else {}),
         **(dict(tangential_accel_min=-sway, tangential_accel_max=sway) if sway else {}), **(dict(material='SubResource("add")') if add else {}))


dust("Pollen", 1900, 900, 2100, 520, 190, 10.0, -3, 20, .04, .16, "1.6, 1.15, 0.5, 0.75")
dust("FallingLeaves", 1500, 300, 1700, 260, 22, 11.0, 16, 34, .26, .46, "1, 0.86, 0.6, 1", tex("leaf"), 90, False, 14)
dust("Petals", 3000, 620, 740, 240, 20, 9.0, 15, 26, .22, .38, "1.15, 1.05, 0.82, 1", tex("petal"), 120, False, 12)
dust("Embers", 4900, 1080, 1100, 420, 70, 8.0, -7, 14, .05, .20, "1.9, 0.95, 0.32, 0.9", sway=10)
nodes.append('''[node name="Traveller" parent="." instance=ExtResource("traveller")]
position = Vector2(420, 1346)
''')
node("Bodies", "StaticBody2D", "."); node("Ground", "CollisionPolygon2D", "Bodies")
node("LogBody", "StaticBody2D", "."); node("Shape", "CollisionPolygon2D", "LogBody", one_way_collision="true", one_way_collision_margin=6.0)
sy = ground(2090) + 92 - 496 * .92 + 190 * .92
sub.append('[sub_resource type="RectangleShape2D" id="cut"]\nsize = Vector2(196, 20)\n')
node("StumpBody", "StaticBody2D", "."); node("Shape", "CollisionShape2D", "StumpBody", position=f"Vector2({2090 - 4}, {sy + 6:.0f})", shape='SubResource("cut")', one_way_collision="true"); nodes[-1] = nodes[-1].replace('name="Shape2"', 'name="Shape"')
sub.append('[sub_resource type="WorldBoundaryShape2D" id="wall"]\n')
node("Ends", "StaticBody2D", "."); node("Left", "CollisionShape2D", "Ends", position="Vector2(70, 0)", rotation=1.5707964, shape='SubResource("wall")'); node("Right", "CollisionShape2D", "Ends", position=f"Vector2({W - 70}, 0)", rotation=-1.5707964, shape='SubResource("wall")')
sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 3\nglow_enabled = true\nglow_levels/3 = 0.7\nglow_levels/5 = 0.8\nglow_intensity = 0.7\nglow_bloom = 0.06\nglow_hdr_threshold = 0.82\nadjustment_enabled = true\nadjustment_contrast = 1.06\nadjustment_saturation = 1.08\n')
node("Environment", "WorldEnvironment", ".", environment='SubResource("env")')
node("Camera", "Camera2D", ".", position="Vector2(900, 1100)", zoom="Vector2(1.25, 1.25)")
node("Lens", "CanvasLayer", ".", layer=5); node("Vignette", "ColorRect", "Lens", anchors_preset=15, anchor_right=1.0, anchor_bottom=1.0, mouse_filter=2, material=mat("vignette"))
i = world.index('[node name="Front"')
walker = [n for n in nodes if n.startswith('[node name="Traveller"')][0]; nodes.remove(walker)
body = world[:i] + walker + "\n" + world[i:] + "\n" + "\n".join(nodes)
body = body.replace('name="Shape2"', 'name="Shape"')
ext.append('[ext_resource type="Script" path="res://src/golden.gd" id="script"]'); ext.append('[ext_resource type="PackedScene" path="res://scenes/traveller.tscn" id="traveller"]')
open(f"{ROOT}/game/scenes/golden.tscn", "w").write("[gd_scene format=3]\n\n" + "\n".join(ext) + "\n\n" + "\n".join(sub) + '\n[node name="Golden" type="Node2D"]\nscript = ExtResource("script")\n\n' + body)
print(body.count("[node"), "nodes; stump top", round(sy))
