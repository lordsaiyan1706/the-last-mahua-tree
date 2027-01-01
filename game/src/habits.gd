# No class_name on purpose: see bloom.gd.
extends Node2D
## What the forest does by itself while she looks (0.75): a flower opens when it is calm, a gust takes a few leaves from a crown, mushrooms let their dust go
## when the ground shakes or the wind comes, and butterflies sit down on real leaves (life.gd asks for a perch).
## Few things, and hardly ever two at once. It makes no sound, and near Baghdev and the Watcher it does nothing.

const LEAVES := 10
const DUST := 40
var world: Node2D
var _plants: Array[Dictionary] = []      # where one can sit: at, taken. Sorted by x
var _crowns: Array[Dictionary] = []      # node, half width, how deep, when it last lost a leaf
var _caps: Array[Dictionary] = []        # mushrooms: at, seconds until they have dust again
var _flowers: Array[Dictionary] = []     # s, open 0..1, goal, left
var _leaves: Array[Dictionary] = []
var _dust: Array[Dictionary] = []
var _leaf: Texture2D = load("res://assets/environment/golden/leaf.webp")
var _was_since := 99.0
var _next_leaf := 8.0
var _still := 0.0
var _struck := 9.0
var _shown := 0


func _ready() -> void: z_index = 1


func settle() -> void:
	var path := world.get_node_or_null(^"Path")
	if path == null: return
	var seeds: Array[Dictionary] = []
	for s: Node in path.get_children():
		if s is not Sprite2D or (s as Sprite2D).texture == null or not (s as Sprite2D).visible: continue
		var p := s as Sprite2D
		var n := p.texture.resource_path.get_file()
		var spot: Vector2 = {"tuft": Vector2(0.5, 0.10), "fern": Vector2(0.28, 0.10), "bush": Vector2(0.45, 0.08)}.get(n.get_slice("_", 0), Vector2.INF)
		if n.begins_with("mushrooms"): _caps.append({at = p.to_global(p.get_rect().get_center() + Vector2(0, -p.get_rect().size.y * 0.12)), wait = randf_range(2.0, 9.0), wide = p.get_rect().size.x * absf(p.scale.x) * 0.34})
		if spot == Vector2.INF: continue
		var r := p.get_rect()
		var at := p.to_global(r.position + r.size * spot)
		_plants.append({at = at, taken = false})
		if n.begins_with("tuft") and p.material != null: seeds.append({at = p.to_global(Vector2(r.get_center().x, r.end.y)), material = p.material, i = p.get_index()})
	_plants.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.x < b.at.x)
	for l: String in ["Near", "Path", "Behind", "Curtain", "Far"]:
		var layer := world.get_node_or_null(l)
		if layer == null: continue
		for s: Node in layer.get_children():
			if s is Sprite2D and (s as Sprite2D).texture != null:
				var n := (s as Sprite2D).texture.resource_path.get_file()
				if n.begins_with("canopy") or n.begins_with("tree") or n.begins_with("crown") or n.begins_with("mahua_crown"): _crowns.append({n = s, half = s.get_rect().size.x * absf(s.scale.x) * 0.36, deep = s.get_rect().size.y * absf(s.scale.y) * (0.0 if n.begins_with("tree") else 0.2), far = l == "Far", size = 0.24 if l == "Far" else 0.40})
	if not _dark(): _sow(seeds, path)


func _dark() -> bool: return world.get(&"glow") != null or world.get(&"key") in ["chapter6", "ridge"]


## A handful in a whole level, each beside grass that is there already, and never two in one picture's middle.
func _sow(seeds: Array[Dictionary], path: Node) -> void:
	seeds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.x < b.at.x)
	var last := -1e9
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for s in seeds:
		if s.at.x - last < 1500.0 or _flowers.size() >= 14: continue
		if absf(world.on_land(s.at.x + 38.0) - s.at.y) > 26.0: continue
		last = s.at.x + rng.randf_range(0.0, 500.0)
		for k in [1, 2, 1, 2][rng.randi() % 4]:
			var x: float = s.at.x + 38.0 + 40.0 * k
			if absf(world.on_land(x) - s.at.y) > 26.0: continue
			var f := Sprite2D.new()
			f.texture = load("res://assets/environment/life/ground_flower.webp")
			f.hframes = 6
			f.material = s.material
			f.scale = Vector2.ONE * rng.randf_range(0.50, 0.66) * (1.0 - 0.18 * k)
			f.flip_h = k == 1
			f.position = Vector2(x, minf(world.on_land(x), s.at.y + 20.0) + 5.0 - 65.0 * f.scale.y)
			path.add_child(f)
			path.move_child(f, mini(s.i + 1, path.get_child_count() - 1))
			_flowers.append({s = f, open = 0.0, goal = 0.0, left = rng.randf_range(2.0, 14.0) + k * 1.6})


# ------------------------------------------------------------------ for those who sit down

## A free place on a leaf near here. {} if there is none.
func perch(near: Vector2, reach: float, not_near: Vector2) -> Dictionary:
	var lo := _plants.bsearch_custom({at = Vector2(near.x - reach, 0)}, func(a: Dictionary, b: Dictionary) -> bool: return a.at.x < b.at.x)
	var can: Array[Dictionary] = []
	for i in range(lo, mini(lo + 40, _plants.size())):
		var p := _plants[i]
		if p.at.x > near.x + reach: break
		if not p.taken and absf(p.at.y - near.y) < 460.0 and (p.at as Vector2).distance_to(not_near) > 210.0: can.append(p)
	return can.pick_random() if not can.is_empty() else {}


## Where the leaf is now: it moves, and whoever sits on it with it.
func seat(p: Dictionary) -> Vector2: return p.at + Vector2(world.place.stir.lean_at(p.at.x) * 12.0 + world.place.breeze * world.place.air.way * 12.0, 0.0)


# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	if world == null or not world.is_inside_tree(): return
	var hushed: bool = world.get(&"silent") == true or world.get(&"calm_eye") == true
	visible = not hushed and Graphics.now.specks > 0
	if not visible: _leaves.clear(); _dust.clear(); return
	var eye: Vector2 = world.camera.position
	var half: Vector2 = get_viewport_rect().size * 0.5 / world.camera.zoom
	var she: Traveller = world.traveller
	_still = _still + delta if she.velocity.length() < 12.0 else 0.0
	_struck += delta
	if world._thump.z < 0.05 and world._thump.w > 0.5: _struck = 0.0
	_flowering(delta, eye, half, she)
	_mushrooms(delta, eye, half, she)
	_falling(delta, eye, half)
	for d in _dust:
		d.age += delta
		d.speed = (d.speed as Vector2).lerp(Vector2((world.place.breeze * 210.0 + 16.0 * world.place.air.level) * world.place.air.way, -11.0 + 9.0 * sin(d.age * 2.1 + d.off)), 1.0 - exp(-1.5 * delta))
		d.at += d.speed * delta
	_dust = _dust.filter(func(d: Dictionary) -> bool: return d.age < d.life)
	var now := _leaves.size() + _dust.size()
	if now + _shown > 0: queue_redraw()
	_shown = now


## It opens when the air is calm, sooner when she stands still beside it, and shuts again in its own time.
func _flowering(delta: float, eye: Vector2, half: Vector2, she: Traveller) -> void:
	for f in _flowers:
		var s: Sprite2D = f.s
		if absf(s.position.x - eye.x) > half.x + 200.0: continue
		var near := absf(s.position.x - she.position.x) < 260.0 and absf(s.position.y - she.position.y) < 200.0
		f.left -= delta * (4.0 if near and _still > 0.8 and f.goal < 0.5 else 1.0)
		if f.left <= 0.0 and world.place.breeze < 0.15:
			f.goal = 1.0 - roundf(f.goal)
			f.left = randf_range(26.0, 50.0) if f.goal > 0.5 else randf_range(9.0, 20.0)
		var was: float = f.open
		f.open = move_toward(f.open, f.goal, delta / 4.2)
		s.frame = int(roundf(smoothstep(0.0, 1.0, f.open) * 5.0))
		if was < 0.9 and f.open >= 0.9 and f.goal > 0.5: _puff(s.position + Vector2(0, -12.0), 4, 9.0, Color(1.0, 0.90, 0.55), 5.0)


func _mushrooms(delta: float, eye: Vector2, half: Vector2, she: Traveller) -> void:
	for c in _caps:
		if absf(c.at.x - eye.x) > half.x or absf(c.at.y - eye.y) > half.y: continue
		c.wait -= delta
		if c.wait > 0.0: continue
		var shaken := _struck < 0.1 and (c.at as Vector2).distance_to(she.position) < 330.0
		if shaken or world.place.air.at(c.at.x) > 0.5:
			c.wait = randf_range(16.0, 30.0)
			_puff(c.at, 12, c.wide, Color(1.0, 0.82, 0.58), 4.2)


func _puff(at: Vector2, n: int, wide: float, colour: Color, life: float) -> void:
	for i in (n if Graphics.now.specks == 2 else n / 2):
		if _dust.size() >= DUST: return
		_dust.append({at = at + Vector2(randf_range(-wide, wide), randf_range(-5.0, 5.0)), speed = Vector2(randf_range(-22, 22), randf_range(-46, -14)), age = randf_range(-0.5, 0.0), life = life * randf_range(0.7, 1.1), off = randf() * TAU, colour = colour, size = randf_range(1.3, 2.8)})


## Leaves come loose where a gust arrives, one or two from a crown, and once in a while from nothing but age.
func _falling(delta: float, eye: Vector2, half: Vector2) -> void:
	var since: float = world.place.air.since(eye.x)
	var force: float = world.place.gust_force()
	_next_leaf -= delta
	var arrives: bool = since > 0.35 and _was_since <= 0.35 and force > 0.3
	_was_since = since
	if (arrives or _next_leaf <= 0.0) and not _crowns.is_empty():
		if _next_leaf <= 0.0: _next_leaf = randf_range(9.0, 19.0)
		var seen := _crowns.filter(func(c: Dictionary) -> bool: return absf((c.n as Node2D).global_position.x - eye.x) < half.x + c.half * 0.6 and (c.n as Node2D).global_position.y + c.deep > eye.y - half.y * 1.5 and (c.n as Node2D).global_position.y < eye.y + half.y * 0.3)
		seen.shuffle()
		for c: Dictionary in seen.slice(0, 3 if arrives else 1):
			for i in (1 + randi() % 2 if arrives else 1):
				if _leaves.size() >= LEAVES: break
				var at: Vector2 = (c.n as Node2D).global_position + Vector2(randf_range(-1, 1) * c.half, c.deep)
				at.x = clampf(at.x, eye.x - half.x * 1.1, eye.x + half.x * 1.1)
				at.y = maxf(at.y, eye.y - half.y * 1.05)
				_leaves.append({at = at, speed = Vector2.ZERO, turn = randf() * TAU, off = randf() * TAU, age = -randf() * 0.7, down = 0.0, size = c.size * randf_range(0.85, 1.25), far = c.far, slow = randf_range(0.8, 1.2)})
	for l in _leaves:
		l.age += delta
		if l.age < 0.0: continue
		var wind: float = (world.place.air.at(l.at.x) * 330.0 + 46.0 * world.place.air.level) * world.place.air.way
		if l.down > 0.0:                                          # it lies there, until the next wind or until nobody remembers it
			l.down += delta
			if absf(wind) > 190.0 and not l.far: l.down = 0.0; l.speed = Vector2(wind * 0.5, -70.0)
			continue
		# a leaf does not fall, it rocks: to and fro, and it sinks most where it turns
		var rock := sin(l.age * 2.3 * l.slow + l.off)
		var want := Vector2(wind + rock * 88.0, 46.0 + 52.0 * absf(cos(l.age * 2.3 * l.slow + l.off)))
		l.speed = (l.speed as Vector2).lerp(want, 1.0 - exp(-2.6 * delta))
		l.at += l.speed * (0.7 if l.far else 1.0) * delta
		l.turn = lerp_angle(l.turn, rock * 0.9 + (l.speed.x * 0.004), 1.0 - exp(-3.0 * delta))
		if not l.far:
			var ground: float = world.on_land(l.at.x)
			if l.at.y > ground - 3.0 and l.at.y < ground + 46.0: l.at.y = ground - 2.0; l.turn = randf_range(-0.25, 0.25); l.down = 0.01
	_leaves = _leaves.filter(func(l: Dictionary) -> bool: return l.down < 5.0 and l.age < 16.0 and l.at.y < eye.y + half.y + 60.0 and absf(l.at.x - eye.x) < half.x * 1.6)


func _draw() -> void:
	var size := _leaf.get_size()
	for l in _leaves:
		if l.age < 0.0: continue
		var a: float = minf(1.0, l.age * 2.0) * (1.0 - smoothstep(3.6, 5.0, l.down)) * (1.0 - smoothstep(14.0, 16.0, l.age))
		var thin := 1.0 if l.down > 0.0 else 0.35 + 0.65 * absf(cos(l.age * 3.1 * l.slow + l.off))          # one sees its face, then its edge
		draw_set_transform(l.at, l.turn, Vector2(l.size, l.size * (thin if l.down <= 0.0 else 0.55)))
		draw_texture(_leaf, -size * 0.5, Color(0.42, 0.44, 0.34, a * 0.7) if l.far else Color(0.94, 0.80, 0.55, a))
	draw_set_transform(Vector2.ZERO)
	for d in _dust:
		if d.age < 0.0: continue
		var a: float = smoothstep(0.0, 0.5, d.age) * (1.0 - smoothstep(d.life * 0.5, d.life, d.age))
		draw_circle(d.at, d.size * 2.3, Color(d.colour, 0.10 * a), true, -1.0, true)
		draw_circle(d.at, d.size, Color(d.colour, 0.62 * a), true, -1.0, true)
