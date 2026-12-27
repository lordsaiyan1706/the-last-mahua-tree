"""Writes Godot scenes out of painted pieces: textures, materials and nodes, one node per piece."""
import json, os, random
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


class Stage:
    def __init__(self, folders, ground, seed=1):
        """folders: asset folders searched for pieces, later ones first. ground(x): height to stand things on."""
        self.book, self.where = {}, {}
        for f in folders:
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

    def write(self, name, root, script):
        s = self.script(script)
        open(f"{ROOT}/game/scenes/{name}.tscn", "w").write("[gd_scene format=3]\n\n" + "\n".join(self.ext) + "\n\n" + "\n".join(self.sub) + f'\n[node name="{root}" type="Node2D"]\nscript = {s}\n\n' + "\n".join(self.nodes))
        return len(self.nodes)
