# No class_name on purpose: see bloom.gd.
extends Node2D
## Small lives. They are near the camera or not at all, they never touch her and never stand in her way; where nothing may move or sound they are gone.
## A level says what lives there (its _set_the_place):
##   butterflies, moths, dragonflies, birds   how many at once
##   waters   Callable -> [[from, to, height], ...]      still water: a kingfisher dives, fish leap, drops make rings
##   lights   Callable -> [Vector2, ...]                 what moths go round
##   rain     Callable -> 0..1                           drops burst on whatever is under them

const FOLDER := "res://assets/environment/"
var world: Node2D
var butterflies := 0
var moths := 0
var dragonflies := 0
var birds := 0
var waters: Callable
var lights: Callable
var rain: Callable
var fisher := false
var leaping := false
var _t := 0.0
var _small: Array[Dictionary] = []       # sprite, kind, at, speed, off, perch
var _rings: Array[Vector3] = []          # x, y, age
var _drops: Array[Vector3] = []
var _diver: Sprite2D
var _dive := -1.0
var _dive_at := Vector2.ZERO
var _dive_way := 1.0
var _wet := false
var _next_dive := 9.0
var _fish: Sprite2D
var _leap := -1.0
var _leap_at := Vector2.ZERO
var _leap_way := 1.0
var _next_leap := 7.0
var _next_bird := 12.0
var _pads: Array[Dictionary] = []        # lily leaves: node, home, how far down, how fast, tilt
var _ray := PhysicsRayQueryParameters2D.new()


func _ready() -> void: z_index = 1


## After the level has said what lives here.
func people() -> void:
	for i in butterflies: _add(&"butterfly", "foes/butterfly", 3, randf_range(0.50, 0.72))
	for i in moths: _add(&"moth", "life/night_moth", 3, randf_range(0.34, 0.50))
	if world.has_node(^"Waters"): for n in world.get_node(^"Waters").get_children(): if n is Sprite2D and n.name.begins_with("Lily"): _pads.append({n = n, home = n.position, low = 0.0, fast = 0.0, lean = 0.0, off = randf() * 9.0})
	for i in dragonflies: _add(&"dragonfly", "life/dragonfly", 2, randf_range(0.55, 0.75))


func _picture(path: String, frames: int, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(FOLDER + path + ".webp")
	s.hframes = frames
	s.scale = Vector2.ONE * size
	s.hide()
	add_child(s)
	return s


func _add(kind: StringName, path: String, frames: int, size: float) -> void:
	_small.append({s = _picture(path, frames, size), kind = kind, at = Vector2.INF, speed = Vector2.ZERO, goal = Vector2.ZERO, off = randf() * 50.0, rest = randf_range(0.0, 4.0), size = size})


func ring(at: Vector2) -> void:
	if _rings.size() < 24: _rings.append(Vector3(at.x, at.y, 0.0))
	for w: Water in get_tree().get_nodes_in_group(&"water"): if absf(w.surface() - at.y) < 60.0 and at.x > w.global_position.x and at.x < w.global_position.x + w.size.x: w.press(at.x, 22.0, 85.0)


func _process(delta: float) -> void:
	if world == null: return
	_t += delta
	var gone: bool = world.get(&"silent") == true or Graphics.now.specks == 0
	visible = not gone
	if gone or not world.is_inside_tree(): return
	var camera: Camera2D = world.camera
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	for one in _small: _move(one, camera.position, half, delta)
	if fisher: _fishing(camera.position, half, delta)
	if leaping: _leaping(camera.position, half, delta)
	if birds > 0: _passing(camera.position, half, delta)
	if rain.is_valid(): _raining(camera.position, half, delta)
	for p in _pads: if absf(p.home.x - camera.position.x) < half.x + 300.0: _float(p, delta)
	for i in _rings.size(): _rings[i].z += delta
	_rings = _rings.filter(func(r: Vector3) -> bool: return r.z < 1.5)
	for i in _drops.size(): _drops[i].z += delta
	_drops = _drops.filter(func(d: Vector3) -> bool: return d.z < 0.24)
	queue_redraw()


func _draw() -> void:
	for r in _rings:
		var a := 1.0 - r.z / 1.5
		for k in 2:
			var w := (16.0 + 62.0 * r.z) * (1.0 - 0.38 * k)
			draw_set_transform(Vector2(r.x, r.y), 0.0, Vector2(1.0, 0.16))
			draw_arc(Vector2.ZERO, w, 0.0, TAU, 28, Color(0.94, 1.0, 0.95, 0.50 * a * a), 3.4, true)
	draw_set_transform(Vector2.ZERO)
	for d in _drops:
		var u := d.z / 0.24
		for k: float in [-1.0, -0.3, 0.5, 1.0]: draw_line(Vector2(d.x + k * 12.0 * u, d.y - 20.0 * sin(PI * u) * (1.2 - absf(k))), Vector2(d.x + k * 17.0 * u, d.y - 12.0 * sin(PI * u) * (1.2 - absf(k))), Color(0.84, 0.93, 0.98, 0.8 * (1.0 - u)), 2.6)


# ------------------------------------------------------------------ those that flutter

func _move(one: Dictionary, eye: Vector2, half: Vector2, delta: float) -> void:
	var s: Sprite2D = one.s
	var her: Vector2 = world.traveller.position + Vector2(0, -90)
	if one.at == Vector2.INF or absf(one.at.x - eye.x) > half.x + 420.0 or absf(one.at.y - eye.y) > half.y + 500.0:      # out of sight: it begins again on some side
		if not (one.get("perch", {}) as Dictionary).is_empty(): one.perch.taken = false; one.perch = {}
		one.at = _somewhere(one.kind, eye, half, true)
		one.goal = _somewhere(one.kind, eye, half, false)
		if one.at == Vector2.INF: s.hide(); return
		s.show()
	var t: float = _t + one.off
	if one.kind == &"butterfly" and _sits(one, s, her, t, delta): return
	one.rest -= delta
	if one.rest < -6.0: one.rest = randf_range(1.0, 4.5) if one.kind != &"moth" else 0.0
	if one.rest <= 0.0 and (one.at as Vector2).distance_to(one.goal) < 40.0 or one.kind == &"moth" and fmod(t, 5.0) < delta: one.goal = _somewhere(one.kind, eye, half, false)
	var away: Vector2 = one.at - her
	var quick := 105.0
	var want: Vector2 = one.goal - one.at
	match one.kind:
		&"moth":                                                              # round the light, never quite into it
			var l := _nearest(one.at)
			if l != Vector2.INF: want = l + Vector2(cos(t * 1.9) * (58.0 + 30.0 * sin(t * 0.7)), sin(t * 2.6) * 44.0) - one.at; quick = 170.0
			s.modulate.a = lerpf(s.modulate.a, 1.0 if l != Vector2.INF else 0.0, delta * 2.0)
		&"dragonfly":                                                         # stands in the air, then is somewhere else
			quick = 420.0 if one.rest <= 0.0 else 26.0
		_:
			if away.length() < 130.0: want = away.normalized() * 300.0 + Vector2(0, -160); quick = 240.0; one.rest = 0.0
			elif one.rest > 0.0: quick = 12.0
	one.speed = (one.speed as Vector2).lerp(want.limit_length(quick), 1.0 - exp(-(5.0 if one.kind == &"dragonfly" else 2.2) * delta))
	one.at += (one.speed + Vector2(sin(t * 5.3) * 26.0, sin(t * 7.9) * (34.0 if one.kind != &"dragonfly" else 7.0)) * (0.25 if one.rest > 0.0 and quick < 30.0 else 1.0) + Vector2(260.0 * world.place.breeze * world.place.air.way, 0.0)) * delta
	s.position = one.at
	if one.kind == &"butterfly" and rain.is_valid(): s.modulate.a = move_toward(s.modulate.a, 0.0 if rain.call() > 0.3 else 1.0, delta)      # nobody flies in a storm
	if one.kind != &"moth":                                                   # what flies does not fly under water
		for w: Node2D in get_tree().get_nodes_in_group(&"water"): if w.holds(one.at): one.at.y = w.surface() - 30.0; one.speed.y = -60.0
	if one.kind == &"dragonfly":
		s.frame = int(t * 28.0) % 2
		if absf(one.speed.x) > 20.0: s.flip_h = one.speed.x < 0.0
	else:
		s.frame = [0, 1, 2, 1][int(t * (13.0 if quick > 30.0 else 3.0)) % 4]
		s.rotation = clampf(one.speed.x * 0.004, -0.6, 0.6)


## It has chosen a leaf: it comes down to it, folds its wings, opens them now and then, and the leaf carries it. Someone comes, or the wind: it is off.
func _sits(one: Dictionary, s: Sprite2D, her: Vector2, t: float, delta: float) -> bool:
	var p: Dictionary = one.get("perch", {})
	if p.is_empty():
		one.tired = float(one.get("tired", randf_range(2.0, 9.0))) - delta
		if one.tired > 0.0 or world.place.breeze > 0.3: return false
		one.tired = randf_range(3.0, 8.0)
		p = world.habits.perch(one.at, 420.0, her + Vector2(0, 60))
		if p.is_empty(): return false
		p.taken = true
		one.perch = p
		one.sat = -1.0
	var seat: Vector2 = world.habits.seat(p) + Vector2(0, -7)
	var fled: bool = seat.distance_to(her + Vector2(0, 60)) < 165.0 or one.sat < 0.0 and (one.at as Vector2).distance_to(her) < 120.0 or world.place.breeze > 0.45 or absf(seat.x - one.at.x) > 1400.0 or rain.is_valid() and rain.call() > 0.3
	if fled or one.sat > one.get("stays", 6.0):
		p.taken = false
		one.perch = {}
		one.tired = randf_range(7.0, 18.0)
		if one.sat >= 0.0: world.place.stir.touch(p.at, 0.10 * signf(one.at.x - her.x + 0.1)); one.speed = Vector2(signf(one.at.x - her.x) * 120.0, -210.0)
		return false
	if one.sat < 0.0:
		var to: Vector2 = seat - one.at
		one.speed = (one.speed as Vector2).lerp(to.limit_length(90.0) * 1.3 + Vector2(0, -30.0 * clampf(to.length() / 120.0, 0.0, 1.0)), 1.0 - exp(-3.0 * delta))
		one.at += (one.speed + Vector2(sin(t * 5.3) * 24.0, sin(t * 7.9) * 30.0) * clampf(to.length() / 90.0, 0.0, 1.0)) * delta
		s.frame = [0, 1, 2, 1][int(t * 12.0) % 4]
		s.rotation = clampf(one.speed.x * 0.004, -0.5, 0.5)
		if to.length() < 9.0: one.sat = 0.0; one.stays = randf_range(3.5, 9.0); world.place.stir.touch(p.at, 0.07)
	else:
		one.sat += delta
		one.at = (one.at as Vector2).lerp(seat, 1.0 - exp(-14.0 * delta))
		one.speed = Vector2.ZERO
		s.rotation = lerpf(s.rotation, 0.12, delta * 4.0)
		s.frame = 2 if fmod(t, 3.1) > 1.1 else [2, 1, 0, 1][int(fmod(t, 3.1) * 3.4) % 4]          # shut, and twice slowly open
	s.position = one.at
	return true


func _somewhere(kind: StringName, eye: Vector2, half: Vector2, outside: bool) -> Vector2:
	var x: float = eye.x + ([-1.0, 1.0].pick_random() * (half.x + 90.0) if outside else randf_range(-0.85, 0.85) * half.x)
	if kind == &"dragonfly":
		var w := _water(x)
		if w == Vector3.INF: return Vector2.INF if outside else Vector2(x, eye.y)
		return Vector2(clampf(x, w.x + 40.0, w.y - 40.0), w.z - randf_range(26.0, 150.0))
	if kind == &"moth":
		var l := _nearest(world.traveller.position)
		return Vector2.INF if l == Vector2.INF else l + Vector2(randf_range(-160, 160), randf_range(-140, 60))
	return Vector2(x, clampf(world.on_land(x), eye.y - half.y, eye.y + half.y * 0.8) - randf_range(50.0, 300.0))


func _nearest(at: Vector2) -> Vector2:
	var best := Vector2.INF
	if lights.is_valid(): for l: Vector2 in lights.call(): if l.distance_to(world.camera.position) < 1500.0 and (best == Vector2.INF or l.distance_to(at) < best.distance_to(at)): best = l
	return best


## The water at x, or the nearest one in sight: from, to, height.
func _water(x: float) -> Vector3:
	var best := Vector3.INF
	var far := 700.0
	if waters.is_valid(): for w: Array in waters.call():
		var d := maxf(0.0, maxf(w[0] - x, x - w[1]))
		if d < far: far = d; best = Vector3(w[0], w[1], w[2])
	return best


# ------------------------------------------------------------------ over the water

## It comes from the edge of the picture, folds its wings, is gone, and comes up with drops falling from it.
func _fishing(eye: Vector2, half: Vector2, delta: float) -> void:
	if _dive < 0.0:
		_next_dive -= delta
		if _next_dive > 0.0 or world.busy: return
		_next_dive = randf_range(20.0, 44.0)
		var x := eye.x + randf_range(-0.55, 0.65) * half.x
		var w := _water(x)
		if w == Vector3.INF or x < w.x + 150.0 or x > w.y - 150.0 or absf(w.z - eye.y) > half.y or absf(x - world.traveller.position.x) < 170.0: _next_dive = 3.0; return
		_dive = 0.0
		_wet = false
		_dive_at = Vector2(x, w.z)
		_dive_way = [-1.0, 1.0].pick_random()
		if _diver == null: _diver = _picture("life/kingfisher", 4, 0.42)
		_diver.show()
	_dive += delta
	var from := _dive_at + Vector2(-_dive_way * 640.0, -330.0)
	var over := _dive_at + Vector2(-_dive_way * 120.0, -250.0)
	var away := _dive_at + Vector2(_dive_way * 900.0, -420.0)
	var was := _diver.position
	if _dive < 1.1: _diver.position = from.lerp(over, _dive / 1.1) + Vector2(0, sin(_dive * 9.0) * 9.0); _diver.frame = [0, 1, 2, 1][int(_dive * 17.0) % 4]
	elif _dive < 1.55: _diver.position = over.lerp(_dive_at + Vector2(0, 26), pow((_dive - 1.1) / 0.45, 1.7)); _diver.frame = 3
	elif _dive < 2.15: _diver.position = _dive_at + Vector2(_dive_way * 30.0 * (_dive - 1.55), 60); _diver.frame = 3
	else: _diver.position = (_dive_at + Vector2(_dive_way * 18.0, 20.0)).lerp(away, pow((_dive - 2.15) / 2.0, 1.25)); _diver.frame = [0, 1, 2, 1][int(_dive * 19.0) % 4]
	_diver.visible = _dive < 1.55 or _dive > 2.15
	_diver.flip_h = _dive_way < 0.0
	var go := _diver.position - was
	if go.length() > 0.5 and go.length() < 90.0: _diver.rotation = lerpf(_diver.rotation, clampf(atan2(go.y, absf(go.x)), -0.9, 1.25) * _dive_way, 0.4)
	if _dive >= 1.55 and not _wet: _wet = true; ring(_dive_at); Sound.play_at(&"splash", _dive_at, 0.16, 1.7, 0, 900.0)
	if _dive >= 2.15 and _dive - delta < 2.15: ring(_dive_at + Vector2(_dive_way * 18.0, 0))
	if _dive > 2.2 and _dive < 2.9 and randf() < delta * 14.0: ring(Vector2(_diver.position.x, _dive_at.y))
	if _dive > 4.2: _dive = -1.0; _diver.hide()


func _leaping(eye: Vector2, half: Vector2, delta: float) -> void:
	if _leap < 0.0:
		_next_leap -= delta
		if _next_leap > 0.0 or world.busy: return
		_next_leap = randf_range(9.0, 24.0)
		var x := eye.x + randf_range(-0.8, 0.8) * half.x
		var w := _water(x)
		if w == Vector3.INF or x < w.x + 130.0 or x > w.y - 130.0 or absf(w.z - eye.y) > half.y or absf(x - world.traveller.position.x) < 150.0: _next_leap = 2.0; return
		_leap = 0.0
		_leap_at = Vector2(x, w.z)
		_leap_way = [-1.0, 1.0].pick_random()
		if _fish == null: _fish = _picture("chapter2/fish", 3, 0.30); _fish.vframes = 2
		_fish.frame = randi() % 2 * 3
		_fish.show()
		ring(_leap_at)
	_leap += delta / 0.85
	_fish.position = _leap_at + Vector2(_leap_way * 120.0 * _leap, 24.0 - 128.0 * sin(PI * _leap))
	_fish.flip_h = _leap_way < 0.0
	_fish.rotation = _leap_way * lerpf(-0.95, 1.05, _leap)
	_fish.modulate.a = smoothstep(0.0, 0.10, _leap) * (1.0 - smoothstep(0.92, 1.0, _leap))
	if _leap >= 1.0: _leap = -1.0; _fish.hide(); ring(_leap_at + Vector2(_leap_way * 120.0, 0)); Sound.play_at(&"splash", _leap_at, 0.13, 1.5, 0, 800.0)


## A leaf on the water: every ring that reaches it, and she herself in the water beside it, tips it.
func _float(p: Dictionary, delta: float) -> void:
	var push := 0.0
	for r in _rings:
		var d: float = absf(p.home.x - r.x)
		if absf(r.y - p.home.y) < 120.0 and absf(d - 260.0 * r.z) < 60.0: push += 46.0 * (1.0 - r.z / 1.5)
	var her: Traveller = world.traveller
	var beside: float = her.position.x - p.home.x
	if absf(beside) < 190.0 and absf(her.position.y - p.home.y) < 150.0: push += (absf(her.velocity.x) * 0.28 + maxf(0.0, her.velocity.y) * 0.5) * (1.0 - absf(beside) / 190.0)
	p.fast += (push * 6.0 - p.low * 34.0 - p.fast * 2.6) * delta
	p.low = clampf(p.low + p.fast * delta, -9.0, 16.0)
	p.lean = lerpf(p.lean, clampf(signf(beside) * p.low * 0.006, -0.09, 0.09), 1.0 - exp(-4.0 * delta))
	(p.n as Sprite2D).position.y = p.home.y + p.low + sin(_t * 1.1 + p.off) * 1.6
	(p.n as Sprite2D).rotation = p.lean + sin(_t * 0.8 + p.off) * 0.008


# ------------------------------------------------------------------ over everything

## A few birds, high and small, on their way somewhere. No sound: they are far.
func _passing(eye: Vector2, half: Vector2, delta: float) -> void:
	_next_bird -= delta
	if _next_bird > 0.0 or world.busy: return
	_next_bird = randf_range(26.0, 60.0)
	var way: float = [-1.0, 1.0].pick_random()
	for i in birds:
		var s := _picture("chapter1/birds", 4, randf_range(0.20, 0.28))
		s.modulate = Color(0.30, 0.30, 0.34, 0.75)
		s.flip_h = way < 0.0
		s.show()
		var off := Vector2(-way * (i * 74.0 + randf_range(0, 40)), absf(i - 1.5) * 34.0 + randf_range(-12, 12))
		var beat := randf_range(7.0, 9.0)
		var t := s.create_tween()
		t.tween_method(func(v: float) -> void:
			s.position = world.camera.position + Vector2(way * lerpf(-1.25, 1.3, v) * half.x, -half.y * 0.66) + off + Vector2(0, sin(v * 20.0 + i) * 9.0)
			s.frame = [1, 2, 3, 2][int(v * 13.0 * beat) % 4] if fmod(v * 13.0 + i * 0.4, 3.0) < 1.7 else 2, 0.0, 1.0, 13.0)
		t.tween_callback(s.queue_free)


## Rain is only seen to fall if it also arrives.
func _raining(eye: Vector2, half: Vector2, delta: float) -> void:
	var how: float = rain.call() * (1.0 if Graphics.now.specks == 2 else 0.4)
	if how < 0.05 or _drops.size() > 40: return
	for i in int(how * 60.0 * delta + randf()):
		var x := eye.x + randf_range(-1.0, 1.0) * half.x
		_ray.from = Vector2(x, eye.y - half.y)
		_ray.to = Vector2(x, eye.y + half.y)
		var hit := get_world_2d().direct_space_state.intersect_ray(_ray)
		if not hit.is_empty() and hit.normal.y < -0.6: _drops.append(Vector3(x, hit.position.y, 0.0))
