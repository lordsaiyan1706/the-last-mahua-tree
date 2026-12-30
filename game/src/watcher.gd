# No class_name on purpose: see bloom.gd.
extends Node2D
## The Watcher. Dead wood that learned to stand: three long legs and a head that hangs, with one pale light in it. It walks the
## mist behind the way and looks along it. What moves in its light is seen; what stands behind something is not. It lives only now.

const FOUND := 0.85                      # seconds in the light before it has her
var world: Node2D
var from := 0.0
var to := 0.0
var covers: Array[Vector2] = []          # x, half width of what she can stand behind
var alarm := 0.0                         # 0 nothing, 1 found
var awake := false
var beam_x := 0.0
var _head := Vector2.ZERO
var _legs: Array[Line2D] = []
var _feet: Array[Vector2] = []
var _step: Array[float] = [0.0, 0.33, 0.66]
var _old: Array[Vector2] = []
var _time := 0.0
var _body: Line2D
var _neck: Line2D
var _eye: Sprite2D
var _beam: Polygon2D
var _pool: Sprite2D
signal caught
# where it comes back (0.33): it follows light
var post := NAN                          # it stands over this place and stares at it. NAN: it goes to and fro, as in the field
var lure := NAN                          # a light that burns now: it goes there and looks into it
var _heed := 0.0                         # it takes a moment to notice
var _stamp := -1.0                       # one leg comes down in front of everything: 0..1
var _stamp_at := Vector2.ZERO
var distant := false                     # only a glimpse: small, pale, far off between the trees, going its own way


func _ready() -> void:
	for i in 3:
		var l := _limb(34.0, 9.0)
		_legs.append(l)
		_feet.append(Vector2(position.x + (i - 1) * 260.0, 0.0))
		_old.append(_feet[i])
	_body = _limb(96.0, 60.0)
	_neck = _limb(40.0, 26.0)
	_beam = Polygon2D.new()
	_beam.color = Color.WHITE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_beam.material = add
	add_child(_beam)
	_eye = Sprite2D.new()
	_eye.material = add
	_eye.modulate = Color(1.5, 1.45, 1.2, 0.9)
	add_child(_eye)
	_pool = Sprite2D.new()
	_pool.material = add
	add_child(_pool)


func _limb(thick: float, thin: float) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	var c := Curve.new()
	c.add_point(Vector2(0, 1.0))
	c.add_point(Vector2(0.5, 0.62))
	c.add_point(Vector2(1, thin / thick))
	l.width_curve = c
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(l)
	return l


## Is this place out of its sight?
func hidden(x: float) -> bool:
	for c in covers: if absf(x - c.x) < c.y: return true
	return false


func head_x() -> float: return _head.x


func begin() -> void:
	awake = true
	alarm = 0.0


func reset() -> void:
	alarm = 0.0
	_time = 0.0
	_heed = 0.0
	if not is_nan(post): _head.x = post; beam_x = post


func _physics_process(delta: float) -> void:
	if world == null: return
	var she: Traveller = world.traveller
	var gone: Variant = world.get(&"past")
	var there: float = 1.0 - float(gone if gone != null else 0.0)
	if distant: there *= smoothstep(from - 700.0, from + 300.0, she.position.x) * (1.0 - smoothstep(to - 300.0, to + 700.0, she.position.x))
	visible = there > 0.02 and she.position.x > from - 1700.0 and she.position.x < to + 1500.0
	if not visible: return
	modulate.a = there
	_time += delta
	# it keeps a little ahead of her, comes back over her, and passes on: a long slow tide
	var middle := clampf(she.position.x, from, to)
	var goal := middle + 200.0 + 760.0 * sin(_time * 0.36)
	if distant: goal = lerpf(to + 300.0, from - 300.0, fposmod(_time / 60.0, 1.0))        # it crosses once a minute, the other way
	position = Vector2.ZERO
	if distant:                                                    # a point between her and the hills: it moves with them as the camera goes
		scale = Vector2.ONE * 0.52
		position = Vector2(world.camera.position.x * 0.48, (world.on_land(clampf(she.position.x, from, to)) - 40.0) * 0.48)
	var fixed := not (is_nan(post) and is_nan(lure))
	if fixed and there < 0.5: return                               # it lives only now, and while she is elsewhere in time nothing passes here
	_heed = 0.0 if is_nan(lure) else _heed + delta
	if fixed:
		var where := lure if _heed > 0.7 else (post if is_nan(lure) else _head.x)
		if is_nan(where): where = _head.x
		_head.x = move_toward(_head.x if _head.x != 0.0 else where, where, minf(360.0, 60.0 + absf(where - _head.x) * 1.6) * delta)
	else: _head.x = lerpf(_head.x if _head.x != 0.0 else goal, goal, 1.0 - exp(-0.8 * delta))
	var ground: float = world.on_land(clampf(_head.x, from, to))
	_head.y = ground - 700.0 + 16.0 * sin(_time * 1.1)
	var looks := _head.x + 300.0 * sin(_time * 0.61 + 1.0)
	if fixed: looks = (lure if _heed > 0.7 else beam_x) if not is_nan(lure) else post + 46.0 * sin(_time * 0.7)
	beam_x = looks if beam_x == 0.0 or not fixed and absf(looks - beam_x) < 30.0 else move_toward(beam_x, looks, (520.0 if fixed else 900.0) * delta)
	_draw_it(ground, delta)
	if not awake or world.busy: return
	var in_light := absf(she.position.x - beam_x) < (235.0 if fixed else 190.0) and she.position.x > from and she.position.x < to and there > 0.6
	var seen := in_light and not hidden(she.position.x)
	alarm = clampf(alarm + delta * (1.0 / (0.30 if fixed else FOUND) if seen else -0.7), 0.0, 1.0)
	if alarm >= 1.0:
		alarm = 0.0
		caught.emit()


func _soft(p: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in p.size() - 1:
		for s in 5: out.append((p[i] as Vector2).cubic_interpolate(p[i + 1], p[maxi(0, i - 1)], p[mini(p.size() - 1, i + 2)], s / 5.0))
	out.append(p[-1])
	return out


func _draw_it(ground: float, delta: float) -> void:
	var here: Dictionary = world.mood(world.camera.position.x)
	var bark: Color = Color(0.86, 0.82, 0.84).lerp((here.away as Color) * 1.6, 0.30) if not distant else (here.away as Color).lerp(here.near, 0.30) * 1.9
	for l: Line2D in _legs + [_body, _neck]:
		l.default_color = Color(bark, 1.0)
		if l.texture == null: l.texture = load("res://assets/environment/foes/bark.webp"); l.texture_mode = Line2D.LINE_TEXTURE_TILE; l.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var hip := Vector2(_head.x - 150.0, _head.y - 190.0)
	for i in 3:
		var want := hip.x + (i - 1) * 270.0
		if absf(_feet[i].x - want) > 1500.0: _feet[i] = Vector2(want, ground - 60.0); _old[i] = _feet[i]          # it was somewhere else a moment ago
		_step[i] += delta * 0.42
		if _step[i] >= 1.0:
			_step[i] -= 1.0
			_old[i] = _feet[i]
			if absf(want - _feet[i].x) > 60.0: _foot(_old[i], hip)
		var u := smoothstep(0.0, 0.42, _step[i])
		var x := lerpf(_old[i].x, want + 130.0 * signf(want - _old[i].x) * minf(1.0, absf(want - _old[i].x) / 200.0), u)
		_feet[i] = Vector2(x, ground - 60.0 - 150.0 * sin(PI * u))
		if i == 2 and _stamp >= 0.0:
			var v := smoothstep(0.0, 1.0, _stamp)
			_feet[i] = _feet[i].lerp(_stamp_at, v) + Vector2(0, -430.0 * sin(PI * pow(v, 0.62)))
		var knee := (hip + _feet[i]) * 0.5 + Vector2((i - 1) * 150.0 + 40.0, -190.0)
		_legs[i].points = _soft([hip, hip.lerp(knee, 0.55) + Vector2(0, -26), knee, knee.lerp(_feet[i], 0.5) + Vector2(10, 0), _feet[i]])
	_body.points = PackedVector2Array([hip + Vector2(-150, 30), hip + Vector2(-60, -30), hip + Vector2(60, -36), hip + Vector2(150, 20)])
	_neck.points = _soft([hip + Vector2(120, 0), hip + Vector2(230, 40), _head + Vector2(40, -110), _head])
	_eye.texture = world.dot
	_eye.position = _head + Vector2(0, 14)
	_eye.scale = Vector2.ONE * (2.0 + 1.2 * alarm)
	_pool.texture = world.dot
	_pool.position = Vector2(beam_x, ground + 4.0)
	_pool.scale = Vector2(13.0, 1.5)
	var tint := Color(0.80, 0.88, 0.80).lerp(Color(1.3, 0.55, 0.30), alarm)
	_pool.modulate = Color(tint, 0.20 + 0.25 * alarm)
	_beam.polygon = PackedVector2Array([_head + Vector2(-12, 10), _head + Vector2(12, 10), Vector2(beam_x + 215.0, ground + 6.0), Vector2(beam_x - 215.0, ground + 6.0)])
	_beam.vertex_colors = PackedColorArray([Color(tint, 0.34), Color(tint, 0.34), Color(tint, 0.05 + 0.10 * alarm), Color(tint, 0.05 + 0.10 * alarm)])


## One leg goes up, high over everything, and comes down there.
func stamp(at: Vector2) -> void:
	_stamp_at = at
	z_index = 1
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _stamp = v, 0.0, 1.0, 1.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished


## And it takes it back.
func lift() -> void:
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _stamp = v, 1.0, 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	await t.finished
	_stamp = -1.0
	z_index = 0


## One of its legs comes up: old wood, from where the leg is. Far off in the other chapters it is only a sound in the distance.
func _foot(at: Vector2, hip: Vector2) -> void:
	if distant: return Sound.play(&"far", 0.05 + 0.18 * exp(-absf(hip.x - world.traveller.position.x) / 900.0), 0.55, 2)
	Sound.play_at(&"joint", at + Vector2(0, -260), 0.42, randf_range(0.75, 0.9), 4, 1500.0)
