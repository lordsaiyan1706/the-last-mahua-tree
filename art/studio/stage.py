"""Writes Godot scenes out of painted pieces: textures, materials and nodes, one node per piece."""
import json, os, random, re
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


class Stage:
    def __init__(self, folders, ground, seed=1):
        """folders: asset folders searched for pieces, later ones first. ground(x): height to stand things on."""
        self.book, self.where = {}, {}
        for f in ["wild"] + folders:
            for k, v in json.load(open(f"{ROOT}/game/assets/environment/{f}/pieces.json")).items(): self.book[k] = v; self.where[k] = f
        self.ground, self.R = ground, random.Random(seed)
        self.ext, self.sub, self.nodes, self.seen, self.mats = [], [], [], {}, {}
        self.sub += ['[sub_resource type="FastNoiseLite" id="noise"]\nnoise_type = 3\nfrequency = 0.006\nfractal_octaves = 4\n', '[sub_resource type="NoiseTexture2D" id="cloud"]\nwidth = 512\nheight = 512\nseamless = true\nnoise = SubResource("noise")\n',
                     '[sub_resource type="Gradient" id="dotg"]\noffsets = PackedFloat32Array(0, 0.3, 1)\ncolors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 0.4, 1, 1, 1, 0)\n',
                     '[sub_resource type="GradientTexture2D" id="dot"]\ngradient = SubResource("dotg")\nwidth = 64\nheight = 64\nfill = 1\nfill_from = Vector2(0.5, 0.5)\nfill_to = Vector2(1, 0.5)\n',
                     '[sub_resource type="Gradient" id="life"]\noffsets = PackedFloat32Array(0, 0.2, 0.75, 1)\ncolors = PackedColorArray(1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0)\n',
                     '[sub_resource type="CanvasItemMaterial" id="add"]\nblend_mode = 1\n']

    def once(self, key, text, to):
        if key not in self.seen: self.seen[key] = 1; to.append(text)

    def tex(self, name, folder=None):
        self.once("t_" + name, f'[ext_resource type="Texture2D" path="res://assets/environment/{folder or self.where[name]}/{name}.webp" id="{name}"]', self.ext); return f'ExtResource("{name}")'

    def script(self, name): self.once("g_" + name, f'[ext_resource type="Script" path="res://src/{name}.gd" id="g_{name}"]', self.ext); return f'ExtResource("g_{name}")'

    def scene(self, name): self.once("p_" + name, f'[ext_resource type="PackedScene" path="res://scenes/{name}.tscn" id="p_{name}"]', self.ext); return f'ExtResource("p_{name}")'

    def mat(self, sh, unique=False, **k):
        key = (sh, tuple(sorted(k.items())), len(self.mats) if unique else 0)
        if key not in self.mats:
            self.once("s_" + sh, f'[ext_resource type="Shader" path="res://shaders/{sh}.gdshader" id="s_{sh}"]', self.ext)
            self.mats[key] = f"m{len(self.mats)}"
            self.sub.append(f'[sub_resource type="ShaderMaterial" id="{self.mats[key]}"]\nshader = ExtResource("s_{sh}")\n' + "".join(f"shader_parameter/{a} = {b}\n" for a, b in k.items()))
        return f'SubResource("{self.mats[key]}")'

    def box(self, w, h):
        n = f"box_{w:.0f}_{h:.0f}"; self.once(n, f'[sub_resource type="RectangleShape2D" id="{n}"]\nsize = Vector2({w:.0f}, {h:.0f})\n', self.sub); return f'SubResource("{n}")'

    def node(self, name, kind, parent=".", **k):
        """Keys may use __ for / (metadata__depth). Returns the node's path."""
        c = self.seen.get(("n", parent, name), 0); self.seen["n", parent, name] = c + 1
        full = name if c == 0 else f"{name}{c + 1}"
        head = f'[node name="{full}" parent="{parent}" instance={k.pop("instance")}]' if kind is None else f'[node name="{full}" type="{kind}" parent="{parent}"]'
        self.nodes.append(head + "\n" + "".join(f"{a.replace('__', '/')} = {b}\n" for a, b in k.items()))
        return full if parent == "." else f"{parent}/{full}"

    def put(self, piece, parent, x, y=None, s=1.0, flip=False, material=None, turn=0.0, name=None, **more):
        """Stands a piece with its foot on y (default: the ground), or hangs it by its top edge if it has no foot."""
        v = self.book[piece]; k_, m_ = v.get("k", 1), v.get("margin", 0); o_ = self.book[v.get("of", piece)]
        (w, h), foot = o_["size"], o_.get("foot")
        if y is None: y = self.ground(x) + 6
        o = ((-w / 2 - m_) / k_, ((-foot if foot else 0) - m_) / k_); s *= k_
        k = dict(position=f"Vector2({x:.0f}, {y:.0f})", scale=f"Vector2({-s if flip else s:.3f}, {s:.3f})", texture=self.tex(piece), centered="false", offset=f"Vector2({o[0]:.0f}, {o[1]:.0f})")
        if material: k["material"] = material
        if turn: k["rotation"] = f"{turn:.3f}"
        return self.node(name or piece, "Sprite2D", parent, **k, **more)

    def rect(self, name, parent, x, y, w, h, material): self.node(name, "ColorRect", parent, offset_left=float(x), offset_top=float(y), offset_right=float(x + w), offset_bottom=float(y + h), mouse_filter=2, material=material)

    def full(self, name, parent, material): self.node(name, "ColorRect", parent, anchors_preset=15, anchor_right=1.0, anchor_bottom=1.0, mouse_filter=2, material=material)

    def dust(self, n, x, y, ex, ey, amt, life, g, v, s0, s1, c, t=None, spin=0, add=True, sway=0, **more):
        self.node(n, "CPUParticles2D", position=f"Vector2({x}, {y})", amount=amt, texture=t or 'SubResource("dot")', lifetime=life, preprocess=life, emission_shape=3, emission_rect_extents=f"Vector2({ex}, {ey})", direction="Vector2(-1, 0.25)", spread=50.0, gravity=f"Vector2(0, {g})",
                  initial_velocity_min=v * .4, initial_velocity_max=v, scale_amount_min=s0, scale_amount_max=s1, color=f"Color({c})", color_ramp='SubResource("life")', **(dict(angle_min=-180.0, angle_max=180.0, angular_velocity_min=-spin, angular_velocity_max=spin) if spin else {}),
                  **(dict(tangential_accel_min=-sway, tangential_accel_max=sway) if sway else {}), **(dict(material='SubResource("add")') if add else {}), **more)

    def solid(self, name, parent, points, one_way=False):
        self.node(name, "CollisionPolygon2D", parent, polygon="PackedVector2Array(" + ", ".join(f"{a:.1f}, {b:.1f}" for a, b in points) + ")", **(dict(one_way_collision="true", one_way_collision_margin=6.0) if one_way else {}))

    def compose(self, W, mid, line, clear=lambda c: False, trees=1.0, keep=(), seed=5, low=lambda c: 0.0, lens=lambda c: True):
        """The forest behind and before the way, composed: close dark stretches that open on wide misty country, and close again.
        Replaces the evenly spread planes of forest(). trees: how many. clear: no big stems here. low: 0..1, how much is cut down.
        keep: pieces of the old planes that stay (bamboo). It has its own dice, so nothing on the way itself moves."""
        import math
        R, mat = random.Random(seed), self.mat; flip = lambda: R.random() < .5; planes = ("Distance", "Far", "Near", "Front")
        old = re.compile(r'\[node name="[^"]*" type="Sprite2D" parent="(Distance|Far|Near|Front)"\].*?ExtResource\("([a-z]+)', re.S)
        def stays(n): m = old.match(n); return not m or m[2] in keep
        self.nodes[:] = [n for n in self.nodes if stays(n)]
        phase = R.uniform(0, 6); airy = lambda c: min(1, max(0, .60 + .62 * math.sin(c / 1230 + phase) + .28 * math.sin(c / 517 + 2 * phase)))      # 0 close, 1 open
        def plane(name, d):
            if not any(f'name="{name}" type="Node2D"' in n for n in self.nodes): self.node(name, "Node2D", metadata__depth=d)
            return (lambda c: c * (1 - d) + mid * d), (lambda c: line(c) - (line(c) - 230 - 1080) * d * .55)
        # the hills
        first = next(i for i, n in enumerate(self.nodes) if 'name="Distance"' in n); count = len(self.nodes); self.node("Hills", "Node2D", metadata__depth=.92); at, up = plane("Hills", .92)
        for row, (haze, y, s) in enumerate(((.90, -150, 1.5), (.80, -20, 1.25))):
            x = at(-1500) - row * 700
            while x < at(W + 1500) + 1200: c = (x - mid * .92) / .08; self.put(f"ridge_{R.randrange(3)}", "Hills", x, up(min(max(c, 0), W)) + 330 + y, s, flip(), mat("depth", haze=haze, edge=.5)); x += 2350 * s * .84
        moved = self.nodes[count:]; del self.nodes[count:]; self.nodes[first:first] = moved
        # far stands of sal
        at, up = plane("Distance", .80); c = -400
        while c < W + 500:
            o = airy(c + 300); q = c + R.uniform(-160, 160); c += 640 + 700 * o
            if o < .80 and R.random() < trees and low(q) < .9: self.put(f"grove_{R.randrange(4)}", "Distance", at(q), up(q) + 60, R.uniform(.80, 1.0), flip(), mat("depth", haze=.74, sink=1.0))
            self.put(f"thicket_{R.randrange(2)}", "Distance", at(q + 200), up(q) + 90, R.uniform(.7, .95), flip(), mat("depth", haze=.70, sink=1.0))
        at, up = plane("Far", .56); c = -400
        while c < W + 500:
            o = airy(c); q = c + R.uniform(-200, 200); c += 430 + 900 * o
            if clear(q): continue
            if o < .72 and R.random() < trees and low(q) < .6: self.put(R.choice(["trunk_a_mid", "trunk_b_mid", "trunk_b_mid", "trunk_c_mid", "grove_2"]), "Far", at(q), up(q) + 70, R.uniform(.92, 1.15), flip(), mat("depth", haze=.52, sink=1.0))
            if o < .5 and low(q) < .4: self.put(f"canopy_{R.choice('ab')}_mid", "Far", at(q), up(q) - 1230 + R.uniform(-60, 90), R.uniform(1.0, 1.25), flip(), mat("depth", haze=.46, wind=3.0, anchor=0.0))
            self.put(f"thicket_{R.randrange(2)}", "Far", at(q + 120), up(q) + 110, R.uniform(.95, 1.25), flip(), mat("depth", haze=.48, sink=1.0, wind=2.0))
        at, up = plane("Near", .26); c = -300
        while c < W + 500:
            o = airy(c); q = c + R.uniform(-120, 120); c += 520 + 1500 * o
            if clear(q): continue
            if o < .55 and R.random() < trees and low(q) < .3:
                self.put(R.choice(["trunk_a", "trunk_c", "trunk_b"]), "Near", at(q), up(q) + 90, R.uniform(1.12, 1.36), flip(), mat("depth", haze=.17, sink=1.0))
                if o < .3: self.put(R.choice(["trunk_b", "trunk_a"]), "Near", at(q + R.uniform(210, 330)), up(q) + 80, R.uniform(.95, 1.1), flip(), mat("depth", haze=.21, sink=1.0)); self.put(f"canopy_{R.choice('ab')}", "Near", at(q + 100), up(q) - 1420 + R.uniform(-40, 60), 1.15, flip(), mat("depth", haze=.14, wind=5.0, anchor=0.0))
            for j in range(2): self.put(R.choice(["bush_0", "bush_1", "fern_0", "fern_1", "sapling"]), "Near", at(q + R.uniform(-330, 330)), up(q) + R.uniform(36, 70), R.uniform(.95, 1.35), flip(), mat("depth", haze=.24, wind=5.0, sink=1.0))
        # against the lens: a stem that passes, fronds and long grass from below, creepers from above. Never where she must see her feet
        at, up = plane("Front", -.32); black = lambda w=0.0, a=1.0: mat("depth", wind=w, anchor=a, edge=0.0, tint="Color(0.05, 0.07, 0.06, 1)"); c = 2300; k = 0
        while c < W:
            o = airy(c); q = c + R.uniform(-150, 150); c += 1500 + 1100 * o; k += 1
            if not lens(q): continue
            b = up(q) + 690
            if k % 5 == 2 and not clear(q): self.put("lens_2", "Front", at(q), b + 420, 1.25, flip(), black())
            elif k % 5 == 4: self.put("lens_0", "Front", at(q), b, R.uniform(.9, 1.15), flip(), black(5.0))
            else: self.put("lens_3", "Front", at(q), b - 60, R.uniform(1.0, 1.3), flip(), black(7.0))
            if o < .62 and not clear(q): self.put(R.choice(["lens_1", "bough_soft", "bough_soft"]), "Front", at(q + 500), up(q) - 1000 + R.uniform(-50, 10), R.uniform(.9, 1.1), flip(), black(7.0, 0.0))

    def look(self):
        """One look for every place: soft glow, no added colour, the sky with its clouds. The grade itself is in vignette.gdshader."""
        self.sub[:] = [re.sub(r"glow_intensity = [\d.]+", "glow_intensity = 0.42", re.sub(r"glow_hdr_threshold = [\d.]+", "glow_hdr_threshold = 1.0", re.sub(r"glow_bloom = [\d.]+", "glow_bloom = 0.0", re.sub(r"adjustment_enabled = true\n.*", "", s, flags=re.S)))) if 'type="Environment"' in s else s for s in self.sub]
        self.nodes[:] = [re.sub(r"\ncolor = Color\([^)]*\)", "\ncolor = Color(0.100, 0.119, 0.110, 1)", n) if n.startswith('[node name="Deep') else n for n in self.nodes]
        mass = self.mat("depth", mass=1.0); plain = self.mats.get(("depth", (), 0))
        self.nodes[:] = [n.replace(f'SubResource("{plain}")', mass) if n.startswith('[node name="Ground') and plain else n for n in self.nodes]
        i = self.mats.get(("air", (), 0))
        if i: self.sub[:] = [s + "shader_parameter/cloud = SubResource(\"cloud\")\n" if f'type="ShaderMaterial" id="{i}"' in s and "cloud" not in s else s for s in self.sub]

    def write(self, name, root, script):
        self.look()
        s = self.script(script)
        open(f"{ROOT}/game/scenes/{name}.tscn", "w").write("[gd_scene format=3]\n\n" + "\n".join(self.ext) + "\n\n" + "\n".join(self.sub) + f'\n[node name="{root}" type="Node2D"]\nscript = {s}\n\n' + "\n".join(self.nodes))
        return len(self.nodes)

    def layer(self, name, d, mid):
        """A plane that follows the camera by d. Returns its name and where to put what is seen when the camera is at c."""
        self.node(name, "Node2D", metadata__depth=d); return name, lambda c: c * (1 - d) + mid * d

    def forest(self, W, mid, line, bare=lambda c: 0.0, dark=lambda c: False, clear=lambda c: False):
        """Three planes of trees, crowns, bushes, mist and light. line(c): height of the way; bare: 0..1 how few leaves; dark: no sunbeams; clear: keep the nearest plane open."""
        R, mat, put = self.R, self.mat, self.put; flip = lambda: R.random() < .5
        for name, d, step, kind, haze, size, foot in (("Distance", .80, 760, "_far", .84, (.36, .54), -20), ("Far", .56, 820, "_mid", .60, (.62, .78), 40), ("Near", .26, 900, "", .27, (.92, 1.06), 60)):
            L, at = self.layer(name, d, mid); up = lambda c: line(c) - (line(c) - 230 - 1080) * d * .55; D = dict(haze=haze, sink=1.0); near = name == "Near"; c = -300
            while c < W + 400:
                q = c + R.uniform(-.26, .26) * step; c += step
                if near and clear(q): continue
                put(f"trunk_{R.choice('abc')}{kind}", L, at(q), up(q) + foot, R.uniform(*size), flip(), mat("depth", **D))
            c = -300
            while c < W + 400:
                q = c + R.uniform(-220, 220); c += 940
                if (near and clear(q)) or R.random() < bare(q) * .8: continue
                put(f"canopy_{'c' if R.random() < bare(q) and kind != '_far' else R.choice('ab')}{kind}", L, at(q), up(q) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.85, 1.08), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 5.0}[kind]))
            c = -300
            while c < W + 400:
                q = c + R.uniform(-110, 110); c += 330 if near else 520
                if near and clear(q): continue
                put(R.choice({"_far": ["bush_0"], "_mid": ["bush_0", "bush_1", "fern_0"], "": ["bush_0", "bush_1", "fern_0", "fern_1", "sapling"]}[kind]) + kind, L, at(q), up(q) + foot + R.uniform(-30, 0), R.uniform(1.0, 1.45) if kind else R.uniform(.8, 1.15), flip(), mat("depth", haze=haze, **(dict(wind=5.0) if near else dict(sink=1.0))))
            for c in range(0, W, 2400):
                x0, x1, y = at(c - 300), at(c + 2700), up(c + 1200)
                self.rect("Mist", L, x0 - 700, y - {"_far": 430, "_mid": 370, "": 230}[kind], x1 - x0 + 1400, {"_far": 900, "_mid": 800, "": 620}[kind], mat("mist", strength={"_far": .75, "_mid": .70, "": .42}[kind], cloud='SubResource("cloud")'))
                if not dark(c + 1200): self.rect("Rays", L, x0, y - 1420, x1 - x0, 1560, mat("rays", strength=.7 if near else .9, count=float(5 + c // 2400 % 3), seed=float(c % 97)))
