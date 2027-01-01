"""Writes Godot scenes out of painted pieces: textures, materials and nodes, one node per piece."""
import json, os, random
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def pieces(L):
    """The ground, cut only where there is a wall: a seam on the flat would stop a stone."""
    out, cur, was = [], [L[0]], False
    for a, b in zip(L, L[1:]):
        wall = abs(b[1] - a[1]) > 2.5 * abs(b[0] - a[0]) + 1
        if was and not wall: out.append(cur); cur = [a]
        cur.append(b); was = wall
    return out + [cur]


class Stage:
    def __init__(self, folders, ground, seed=1):
        """folders: asset folders searched for pieces, later ones first. ground(x): height to stand things on."""
        self.book, self.where = {}, {}
        for f in ["gond"] + list(folders):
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
        if self.bare and name in ("trunk_a", "trunk_b", "trunk_c"): name += "_plain"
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

    # How much of what grows is really there, 0.70: room round her, so that she and what matters are seen first. By place, never by chance: nothing else moves
    ROOM = {"Path": (("tuft_", .52), ("fern_0", .40)), "Folk": (("leafy_", .34),), "Near": (("hang_", .16), ("sapling", .20), ("fern_", .34), ("bush_", .46), ("canopy_", .80), ("crown_", .80), ("clump_", .62)), "Far": (("bush_", .55), ("fern_", .40), ("clump_", .62), ("tree_c", .5)), "Distance": (("bush_", .60), ("clump_", .60))}
    # and how far the near trees step back into shapes: painted ones stay to be seen, one in six
    QUIET = (("trunk_", .58), ("bush_", .84), ("fern_", .84), ("sapling", .84), ("canopy_", .74), ("hang_", .70), ("clump_", .90), ("crown_", .88))

    def bottomless(self, x):
        """Nothing to stand on here: what grows in such a place comes from far below the picture, its roots are not to be seen (0.80)."""
        y = [self.ground(x + q) for q in (-170, 0, 170)]; return any(v is None or v >= 1290 for v in y)

    bare = False                                          # every trunk of this level without drawings
    untouched = staticmethod(lambda x: False)            # where a level stays as it was (the stretch of Baghdev)

    def composed(self, piece, plane, x, material):
        """What becomes of a piece in its plane: (piece or None, material)."""
        chance = (int(abs(x)) * 2654435761 + sum(map(ord, piece)) * 97) % 4294967296 / 4294967296
        for a, much in self.ROOM.get(plane, ()):
            if piece.startswith(a) and chance > much: return None, None
        if piece.startswith("trunk_") and piece[6] in "defghi" and "_" not in piece[7:]: piece += "_plain"                # the newer six carry no figures (trees.py)
        kept = self.untouched(x)
        if piece in ("trunk_a", "trunk_b", "trunk_c") and not (kept and (plane != "Path" or chance <= .34)): piece += "_plain"                # no drawn deer, birds and fish on the bark any more (0.84): they hung there as ghosts and meant nothing
        if plane != "Near" and not (plane == "Path" and piece.startswith("clump_")): return piece, material
        if piece.startswith("trunk_"): piece = piece[:7] + ("" if kept and chance < .16 and piece[6] in "abc" else "_plain")
        q = next((q for a, q in self.QUIET if piece.startswith(a)), 0)
        if piece[-2] == "_": q = .20 if piece.startswith("trunk_") else q
        if plane == "Path": q = .62
        k = next((k for k, v in self.mats.items() if material == f'SubResource("{v}")'), None)
        return piece, self.mat("depth", **{**dict(k[1]), "quiet": q}) if k and k[0] == "depth" and q else material

    LIMBS = json.load(open(f"{ROOT}/game/assets/environment/chapter1/pieces.json"))

    def limb(self, piece, parent, x):
        """Boughs to stand on come from different trees (0.80): all have the same upper line. Those that give way are always the broken ones, and no other is."""
        import re as re_; here = next((n for n in reversed(self.nodes) if re_.search(rf'^\[node name="{re_.escape(parent.split("/")[-1])}"', n)), "")
        if "crumble" in here or "metadata/half" in here: k = "b"
        else: k = ("", "c", "d")[(int(abs(x)) * 2654435761 >> 9) % 3]
        name = piece + k
        if name not in self.LIMBS: return piece
        self.book[name] = self.LIMBS[name]; self.where[name] = "chapter1"; return name

    def put(self, piece, parent, x, y=None, s=1.0, flip=False, material=None, turn=0.0, name=None, **more):
        """Stands a piece with its foot on y (default: the ground), or hangs it by its top edge if it has no foot."""
        if name is None or name == "Weed": piece, material = self.composed(piece, parent.split("/")[0], x, material)
        if piece is None: return None
        if piece in ("platform_0", "platform_1", "platform_2"): piece = self.limb(piece, parent, x)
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
        amt = max(3, round(amt * {"Pollen": .30, "FallingLeaves": .40, "Fireflies": .34}.get(n, 1)))                     # a few, where they are seen (0.70)
        self.node(n, "CPUParticles2D", position=f"Vector2({x}, {y})", amount=amt, texture=t or 'SubResource("dot")', lifetime=life, preprocess=life, emission_shape=3, emission_rect_extents=f"Vector2({ex}, {ey})", direction="Vector2(-1, 0.25)", spread=50.0, gravity=f"Vector2(0, {g})",
                  initial_velocity_min=v * .4, initial_velocity_max=v, scale_amount_min=s0, scale_amount_max=s1, color=f"Color({c})", color_ramp='SubResource("life")', **(dict(angle_min=-180.0, angle_max=180.0, angular_velocity_min=-spin, angular_velocity_max=spin) if spin else {}),
                  **(dict(tangential_accel_min=-sway, tangential_accel_max=sway) if sway else {}), **(dict(material='SubResource("add")') if add else {}), **more)

    def solid(self, name, parent, points, one_way=False):
        self.node(name, "CollisionPolygon2D", parent, polygon="PackedVector2Array(" + ", ".join(f"{a:.1f}, {b:.1f}" for a, b in points) + ")", **(dict(one_way_collision="true", one_way_collision_margin=6.0) if one_way else {}))

    def folk(self, ranges, big, small, leafy=(0, 1, 2), seed=1, every=880, avoid=()):
        """The painted ones: animals, slabs, jars and plants of colour (gond.py), on flat dry ground away from everything that matters.
        ranges: where. big: pieces that need room, small: what may sit on a slab."""
        import re
        g = random.Random(seed); planes = {re.match(r'\[node name="([^"]+)"', n)[1] for n in self.nodes if "metadata/depth" in n}
        taken = [(float(a), float(b)) for n in self.nodes for q in [re.search(r'parent="([^"]+)"', n)] if q and q[1] not in planes and q[1] not in ("Air", "Flowers", "Vines", "Foes", "Feathers", "Hints", "Leaves", "Bodies") and "Emitter" not in n for a, b in re.findall(r"^position = Vector2\((-?[\d.]+), (-?[\d.]+)\)", n, re.M)]
        taken += [(a, self.ground(a) or 0) for a in avoid]
        for n in self.nodes:
            if re.match(r'\[node name="[Gg]ateway', n): a, b = map(float, re.search(r"^position = Vector2\((-?[\d.]+), (-?[\d.]+)\)", n, re.M).groups()); taken += [(a + q, b) for q in (-330, 0, 330)]
        # where something dangerous stands: nothing big is put before or behind it (0.69)
        foes = [tuple(map(float, re.search(r"^position = Vector2\((-?[\d.]+), (-?[\d.]+)\)", n, re.M).groups())) + ('"stalk"' in n,) for n in self.nodes if 'parent="Foes"' in n and '"moth"' not in n and '"pike"' not in n]
        first = len(self.nodes); G = self.node("Folk", "Node2D"); d = self.mat("depth"); k = g.randrange(len(big)); heights = lambda x, r: [self.ground(x + q * r) for q in (-1, -.5, 0, .5, 1)]; flat = lambda x, r: 999 if None in heights(x, r) else max(heights(x, r)) - min(heights(x, r))
        def free(x, r): return self.ground(x) != 1300 and self.ground(x - r) is not None and all(          # 1300: the bottom of a chasm, where nobody can stand
            abs(a - x) > r or abs(b - self.ground(x)) > 330 for a, b in taken)
        def stand(p, x, y, s, flip, **m):
            v = self.book[p]; w = v["size"][0] / 3; self.node(p.capitalize(), "Sprite2D", G, position=f"Vector2({x:.0f}, {y:.0f})", scale=f"Vector2({-s if flip else s:.3f}, {s:.3f})", texture=self.tex(p), hframes=3, frame=g.randrange(2), centered="false", offset=f"Vector2({-w / 2:.0f}, {-v['foot']})", material=d, script=self.script("gentle"), **m)
        for a, b in ranges:
            x = a + 120
            while x < b - 60:
                p = big[k % len(big)]; room = 210 if p.startswith(("slab", "peacock", "stag")) else 130
                if x + room > b or flat(x, room * .8) > 26 or not free(x, room + 70): x += 45; continue
                y = self.ground(x) + 5; f = g.random() < .5; k += 1; taken.append((x, y))
                near = lambda q: any(abs(fx - q) < ((270 if p.startswith("slab") else 170) if still else (150 if p.startswith("slab") else 60)) and abs(fy - self.ground(q)) < 200 for fx, fy, still in foes)          # one that walks passes before it; one that stands must stand free
                if near(x):                                                      # a little further, if there is room; else it is left out
                    was, x_ = x, next((x + s * k_ for k_ in range(20, 1100, 20) for s in (1, -1) if a + 60 < x + s * k_ < b - room and not near(x + s * k_) and flat(x + s * k_, room * .8) <= 26 and all(abs(tx - x - s * k_) > room + 40 or abs(ty - self.ground(x + s * k_)) > 330 for tx, ty in taken[:-1])), None)
                    if x_ is None: print("   left out:", p, round(x)); (g.random(), g.choice((0, 1, 2))) if p.startswith("slab") else None; x += every * 1.7 * g.uniform(.75, 1.3); continue
                    print("   moved:", p, round(x), "->", round(x_)); x = x_; y = self.ground(x) + 5; taken.append((x, y))
                else: was = x
                if p.startswith("slab"):
                    self.put(p, G, x, y + 4, .74, False, d); q = small[k % len(small)]
                    if g.random() < .75: stand(q, x + g.choice((-105, 70, 120)), y - 199, .62, f)
                elif p == "pots": self.put(p, G, x, y, .62, f, d)
                else: stand(p, x, y, dict(peacock=.62, stag=.70, fawn=.78, langur=.66, tortoise=.62, porcupine=.72, owl=.62).get(p, .55), f, **(dict(metadata__roam=70.0) if p == "tortoise" and flat(x, 90) < 7 else {}))
                x = was + every * 1.7 * g.uniform(.75, 1.3)
            x = a + g.uniform(60, 260)
            while x < b - 60:
                if flat(x, 60) < 30 and free(x, 120): self.put(f"leafy_{g.choice(leafy)}", G, x, self.ground(x) + 7, g.uniform(.34, .56), g.random() < .5, self.mat("depth", wind=1.2)); taken.append((x, self.ground(x)))
                x += g.uniform(260, 620)
        # they are part of the place: whatever moves in it passes before them, never behind (0.69: enemies hid behind painted stones)
        mine = self.nodes[first:]; del self.nodes[first:]
        at = next((i for i, n in enumerate(self.nodes) if n.startswith('[node name="Foes"')), len(self.nodes)); self.nodes[at:at] = mine

    def write(self, name, root, script):
        s = self.script(script)
        open(f"{ROOT}/game/scenes/{name}.tscn", "w").write("[gd_scene format=3]\n\n" + "\n".join(self.ext) + "\n\n" + "\n".join(self.sub) + f'\n[node name="{root}" type="Node2D"]\nscript = {s}\n\n' + "\n".join(self.nodes))
        return len(self.nodes)

    def layer(self, name, d, mid):
        """A plane that follows the camera by d. Returns its name and where to put what is seen when the camera is at c."""
        self.node(name, "Node2D", metadata__depth=d); return name, lambda c: c * (1 - d) + mid * d

    def forest(self, W, mid, line, bare=lambda c: 0.0, dark=lambda c: False, clear=lambda c: False):
        """Three planes of trees, crowns, bushes, mist and light. line(c): height of the way; bare: 0..1 how few leaves; dark: no sunbeams; clear: keep the nearest plane open."""
        R, mat, put = self.R, self.mat, self.put; flip = lambda: R.random() < .5
        turn = [0]
        def plain(): turn[0] += 1; return "" if turn[0] % 3 == 0 else "_plain"               # a figure on one near trunk in three
        L, at = self.layer("Hills", .90, mid); c = -600                                      # far away, air more than paint
        while c < W + 900:
            q = c + R.uniform(-160, 160); c += 1500; put(f"ridge_{R.choice('01')}_far", L, at(q), line(q) - (line(q) - 230 - 1080) * .90 * .55 + 40, R.uniform(1.0, 1.25), flip(), mat("depth", haze=.74, sink=1.0))
        for name, d, step, kind, haze, size, foot in (("Distance", .80, 620, "_far", .60, (.36, .54), -20), ("Far", .56, 760, "_mid", .34, (.62, .78), 40), ("Near", .26, 900, "", .11, (.92, 1.06), 60)):
            L, at = self.layer(name, d, mid); up = lambda c: line(c) - (line(c) - 230 - 1080) * d * .55; D = dict(haze=haze, sink=1.0); near = name == "Near"; c = -300
            while c < W + 400:
                q = c + R.uniform(-.26, .26) * step; c += step
                if near and clear(q): continue
                if kind and R.random() < (.70 if kind == "_far" else .52) * (1 - bare(q) * .5):         # whole trees stand further back, bare stems between them
                    k = "c" if kind == "_mid" and R.random() < .14 + bare(q) * .3 else R.choice("aab"); put(f"tree_{k}{kind}", L, at(q), up(q) + foot, R.uniform(.62, .84) if kind == "_far" else R.uniform(.82, 1.06), flip(), mat("depth", wind=1.5 if kind == "_far" else 2.5, **D))
                else: deep = near and self.bottomless(q); put(f"trunk_{R.choice('abc')}{kind if kind else plain()}", L, at(q), up(q) + foot + (760 if deep else 0), R.uniform(*size) * (1.55 if deep else 1), flip(), mat("depth", **D, crest=1.0 if kind else .35))
            c = -300
            while c < W + 400:
                q = c + R.uniform(-220, 220); c += 940
                if (near and clear(q)) or R.random() < bare(q) * .8: continue
                put(f"canopy_{'c' if R.random() < bare(q) and kind != '_far' else R.choice('ab')}{kind}", L, at(q), up(q) - {"_far": 1130, "_mid": 1290, "": 1430}[kind] + R.uniform(-70, 70), R.uniform(.85, 1.08), flip(), mat("depth", haze=haze - .07, wind={"_far": 2.0, "_mid": 3.0, "": 5.0}[kind]))
            if near:                                                                 # strings of leaves and flowers under the near crowns
                g = random.Random(99)
                for c in range(-200, W + 400, 1150):
                    q = c + g.uniform(-300, 300)
                    if not clear(q) and g.random() > bare(q): put(f"hang_{g.randrange(3)}", L, at(q), up(q) - 860 + g.uniform(-70, 40), g.uniform(.8, 1.05), g.random() < .5, mat("depth", wind=2.0, haze=.08))
            c = -300
            while c < W + 400:
                q = c + R.uniform(-110, 110); c += 330 if near else 520
                if near and clear(q): continue
                put(R.choice({"_far": ["bush_0"], "_mid": ["bush_0", "bush_1", "fern_0"], "": ["bush_0", "bush_1", "fern_0", "fern_1", "sapling"]}[kind]) + kind, L, at(q), up(q) + foot + R.uniform(-30, 0), R.uniform(1.0, 1.45) if kind else R.uniform(.8, 1.15), flip(), mat("depth", haze=haze, sink=1.0, **(dict(wind=5.0) if near else {})))
            for c in range(0, W, 2400):
                x0, x1, y = at(c - 300), at(c + 2700), up(c + 1200)
                self.rect("Mist", L, x0 - 700, y - {"_far": 430, "_mid": 370, "": 230}[kind], x1 - x0 + 1400, {"_far": 900, "_mid": 800, "": 620}[kind], mat("mist", strength={"_far": .52, "_mid": .40, "": .24}[kind], cloud='SubResource("cloud")'))
                if not dark(c + 1200): self.rect("Rays", L, x0, y - 1420, x1 - x0, 1560, mat("rays", strength=.50 if near else .62, count=float(5 + c // 2400 % 3), seed=float(c % 97)))
