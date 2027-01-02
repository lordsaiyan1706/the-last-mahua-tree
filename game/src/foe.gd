class_name Foe
extends Node2D
## Dead roots and ash that the Fade has set moving. Struck often enough, one comes apart and lets go what it was holding.
## metadata/kind: husk, moth or pike. metadata/reach: how far it wanders. metadata/guard: a husk with bark in front,
## that only a blow from behind or her Bloom can reach.

const LIFE := {&"husk": 3, &"moth": 2, &"pike": 2, &"stalk": 3}
const ART := {&"husk": ["husk", 5, 206.0, 0.80], &"moth": ["moth", 3, 85.0, 0.62], &"pike": ["pike", 3, 65.0, 0.72], &"stalk": ["../chapter3/stalk", 3, 318.0, 0.78]}
var world: Chapter
var kind: StringName
var guard := false
var life := 3
var gone := false
var facing := -1.0
var _home: Vector2
var _art: Sprite2D
var _state := &"wander"
var _left := 0.0
var _time := randf() * 9.0
var _aim := Vector2.ZERO
var _velocity := Vector2.ZERO
var _white := 0.0


func _ready() -> void:
	add_to_group(&"foe")
	kind = StringName(get_meta(&"kind", "husk"))
	guard = get_meta(&"guard", false)
	life = LIFE[kind]
	_home = position
	var a: Array = ART[kind]
	_art = Sprite2D.new()
	_art.texture = load("res://assets/environment/foes/%s.webp" % a[0])
	_art.hframes = a[1]
	_art.centered = false
	_art.offset = Vector2(-_art.texture.get_width() / float(a[1]) * 0.5, -a[2])
	_art.scale = Vector2.ONE * a[3] * (1.18 if guard else 1.0)
	add_child(_art)
	# a breath of mist behind it, as she has: black before a black stone it could not be seen (0.69)
	var mist := Sprite2D.new()
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.set_color(0, Color.WHITE)
	soft.gradient.set_color(1, Color(1, 1, 1, 0))
	soft.gradient.add_point(0.55, Color(1, 1, 1, 0.42))
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	mist.texture = soft
	mist.show_behind_parent = true
	mist.position = heart() - position + Vector2(0, 0 if kind != &"stalk" else 50)
	mist.scale = (Vector2(230, 170) if kind == &"husk" else (Vector2(190, 300) if kind == &"stalk" else Vector2(170, 130))) / 64.0
	mist.modulate = Color(0.80, 0.90, 0.86, 0.34)
	add_child(mist)


func heart() -> Vector2: return position + (Vector2(0, -62) if kind == &"husk" else (Vector2(0, -170) if kind == &"stalk" else Vector2.ZERO))


## She fell after she had freed it, and nothing had been saved since: here it is again.
func come_back() -> void:
	gone = false
	if _parting != null: _parting.kill()
	_art.scale = _shape
	_art.modulate = Color.WHITE
	show()
	reset()


var _parting: Tween
var _shape := Vector2.ONE
func reset() -> void:
	if gone: return
	position = _home
	life = LIFE[kind]
	_state = &"wander"
	_velocity = Vector2.ZERO


func _go(state: StringName, seconds: float) -> void:
	_state = state
	_left = seconds


func _physics_process(delta: float) -> void:
	if gone or world == null: return
	_time += delta
	_left -= delta
	_white = maxf(0.0, _white - delta * 6.0)
	_art.modulate = (Color(0.74, 0.82, 1.0) if guard else Color.WHITE) * (1.0 + _white * 3.0)
	var she := world.traveller
	var to := she.position + Vector2(0, -80) - heart()
	if absf(to.x) > 1700.0: return
	if not she.wisdom.has(&"root"): to = Vector2(1500, 1500)           # nothing hunts her before she has learned to answer
	match kind:
		&"husk": _husk(delta, to)
		&"moth": _moth(delta, to)
		&"pike": _pike(delta, to, she)
		&"stalk": _stalk(to)
	_art.scale.x = absf(_art.scale.x) * facing
	if _state == &"leap" and to.length() < 74.0 and she.hurt(heart()): _go(&"rest", 0.9)


func _husk(delta: float, to: Vector2) -> void:
	match _state:
		&"wander":
			var reach: float = get_meta(&"reach", 160.0)
			if position.x > _home.x + reach: facing = -1.0
			elif position.x < _home.x - reach: facing = 1.0
			position.x += facing * 62.0 * delta
			_art.frame = [0, 1, 2, 1][int(_time * 6.0) % 4]
			if absf(to.x) < 400.0 and absf(to.y) < 170.0 and not world.busy: facing = signf(to.x); _go(&"draw", 0.50); Sound.play(&"creak", 0.5, randf_range(0.9, 1.1))
		&"draw":
			_art.frame = 3
			_art.position.x = sin(_time * 60.0) * 2.0
			if _left <= 0.0: _art.position.x = 0.0; _velocity.x = facing * 600.0; _go(&"leap", 0.42)
		&"leap":
			_art.frame = 4
			position.x += _velocity.x * delta
			_velocity.x *= 1.0 - 1.1 * delta
			if _left <= 0.0: _go(&"rest", 0.85)
		_:
			_art.frame = 0
			position.x += _velocity.x * delta
			_velocity.x = move_toward(_velocity.x, 0.0, 1500.0 * delta)
			if _left <= 0.0: _go(&"wander", 0.0)
	position.x = clampf(position.x, _home.x - 420.0, _home.x + 420.0)
	var ground := world.on_land(position.x)
	if absf(ground - position.y) < 90.0: position.y = ground + 4.0 - (absf(sin((0.42 - _left) / 0.42 * PI)) * 40.0 if _state == &"leap" else 0.0)
	else: position.x = clampf(position.x, _home.x - 100.0, _home.x + 100.0)


## A dead cane: swells, then spits a splinter at her.
func _stalk(to: Vector2) -> void:
	facing = signf(to.x) if to.x != 0.0 else 1.0
	match _state:
		&"wander":
			_art.frame = 0
			if to.length() < 760.0 and absf(to.y) < 210.0 and _left <= 0.0 and not world.busy: _go(&"draw", 0.6); Sound.play(&"creak", 0.4, 1.5)
		&"draw":
			_art.frame = 1
			_art.rotation = sin(_time * 50.0) * 0.02
			if _left > 0.0: return
			_art.rotation = 0.0
			var s := Shard.new()
			s.world = world
			s.position = position + Vector2(facing * 50.0, -196.0)
			s.velocity = (world.traveller.position + Vector2(0, -90 - (Traveller.SADDLE if world.traveller.mounted else 0.0)) - s.position).normalized() * 470.0
			world.add_child(s)
			Sound.play(&"swing", 0.5, 1.4)
			_go(&"shoot", 0.3)
		&"shoot": _art.frame = 2; if _left <= 0.0: _go(&"wander", 1.5)
		_: _art.frame = 0; if _left <= 0.0: _go(&"wander", 0.6)


func _moth(delta: float, to: Vector2) -> void:
	_art.frame = [0, 1, 2, 1][int(_time * (18.0 if _state == &"leap" else 11.0)) % 4]
	if absf(to.x) > 8.0 and _state != &"leap": facing = signf(to.x)
	match _state:
		&"wander":
			var spot := _home + Vector2(sin(_time * 0.7) * float(get_meta(&"reach", 120.0)), sin(_time * 1.7) * 26.0)
			position = position.lerp(spot, 1.0 - exp(-2.4 * delta))
			if to.length() < 520.0 and not world.busy: _go(&"draw", 0.55); Sound.play(&"wings", 0.35, 0.6)
		&"draw":
			position += Vector2(-signf(to.x) * 40.0, -90.0) * delta
			if _left <= 0.0: _aim = to.normalized(); _go(&"leap", 0.85)
		&"leap": position += _aim * 560.0 * delta; _aim.y -= 0.7 * delta
		_: position = position.lerp(_home, 1.0 - exp(-1.6 * delta)); position += _velocity * delta; _velocity *= exp(-4.0 * delta)
	if _left <= 0.0 and _state in [&"leap"]: _go(&"rest", 1.1)
	elif _left <= 0.0 and _state == &"rest": _go(&"wander", 0.0)


func _pike(delta: float, to: Vector2, she: Traveller) -> void:
	_art.frame = [0, 1, 2, 1][int(_time * (15.0 if _state == &"leap" else 6.0)) % 4]
	match _state:
		&"wander":
			var spot := _home + Vector2(sin(_time * 0.45), sin(_time * 0.8) * 0.2) * float(get_meta(&"reach", 200.0))
			_velocity = _velocity.lerp((spot - position) * 1.2, 1.0 - exp(-2.0 * delta))
			if absf(_velocity.x) > 6.0: facing = signf(_velocity.x)
			if she.swimming and to.length() < 430.0 and not world.busy: _go(&"draw", 0.55); Sound.play(&"bubble", 0.4, 0.6)
		&"draw":
			facing = signf(to.x)
			_velocity = -to.normalized() * 70.0
			if _left <= 0.0: _velocity = to.normalized() * 660.0; _go(&"leap", 0.62)
		&"leap": if _left <= 0.0: _go(&"rest", 1.1)
		_: _velocity *= exp(-3.0 * delta); if _left <= 0.0: _go(&"wander", 0.0)
	position += _velocity * delta
	_art.rotation = clampf(_velocity.y * 0.0012, -0.6, 0.6) * facing


## A blow. Returns true if it was felt.
func take(from: Vector2, power: int, all_round := false) -> bool:
	if gone: return false
	if guard and not all_round and signf(from.x - position.x) == facing and _state != &"rest":
		Sound.play(&"knock", 0.7, randf_range(0.95, 1.1))
		_white = 0.3
		return false
	life -= power
	_white = 1.0
	_velocity = Vector2(signf(position.x - from.x) * 260.0, -60.0 if kind != &"husk" else 0.0)
	Sound.play(&"hit", 0.75, randf_range(0.92, 1.12))
	if life <= 0: _come_apart()
	else: _go(&"rest", 0.42)
	return true


func _come_apart() -> void:
	gone = true
	world.let_go(heart(), 3)
	Sound.play(&"free", 0.6, randf_range(0.95, 1.1))
	_shape = _art.scale
	var t := create_tween().set_parallel()
	_parting = t
	t.tween_property(_art, ^"modulate", Color(4, 3, 1.6, 0), 0.34)
	t.tween_property(_art, ^"scale", _art.scale * 1.25, 0.34)
	t.chain().tween_callback(hide)
