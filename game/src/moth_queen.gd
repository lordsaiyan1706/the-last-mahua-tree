class_name PaleMoth
extends Node2D
## The Pale Moth. It has eaten the realm's patterns; they show, faint, in its wings, and come back as she strikes them free.
## It can be struck at any time. It dives low across the clearing: leap it, rush through it, or strike as it comes and knock it down.
## After its attacks it sinks to the ground, tired, where every blow counts double.

const LIFE := 36
const ROUND := 12                        # after losing this much it tears itself free, and is angrier
const LEFT := 22420.0
const RIGHT := 23900.0
var world: Chapter
var life := LIFE
var gone := false
var awake := false
var open := 0.0
var _art := Sprite2D.new()
var _colour := Sprite2D.new()            # the same moth in its own colours, showing through as it is freed
var _met := false                        # she has answered this dive
var _glow: Sprite2D
var _moths: Array[Foe] = []
var _state := &"sleep"
var _left := 0.0
var _time := 0.0
var _dives := 0
var _turn := 0
var _way := 1.0
var _white := 0.0
var _ground := 640.0


func _ready() -> void:
	add_to_group(&"foe")
	_art.texture = load("res://assets/environment/chapter3/pale_moth.webp")
	_art.hframes = 4
	add_child(_art)
	_colour.texture = load("res://assets/environment/chapter3/bright_moth.webp")
	_colour.hframes = 4
	_colour.modulate.a = 0.0
	add_child(_colour)


func heart() -> Vector2: return position + Vector2(0, 10)


func reset() -> void:
	if gone: return
	life = ceili(float(life) / ROUND) * ROUND            # rounds she has already won stay won
	awake = false
	open = 0.0
	_state = &"sleep"
	_turn = 0
	rotation = 0.0
	for m in _moths: if is_instance_valid(m): m.queue_free()
	_moths.clear()


func _go(state: StringName, seconds: float) -> void:
	_state = state
	_left = seconds


func _physics_process(delta: float) -> void:
	if gone or world == null: return
	_time += delta
	_left -= delta
	open = maxf(0.0, open - delta)
	_white = maxf(0.0, _white - delta * 6.0)
	if _glow == null: _glow = world.spot(position, Vector2(420, 420), Color(1.0, 0.72, 0.32, 0.0))
	_glow.position = heart()
	_glow.modulate.a = lerpf(_glow.modulate.a, 0.75 if open > 0.0 else 0.0, 0.1)
	_art.frame = [0, 1, 2, 3, 2, 1][int(_time * (15.0 if _state == &"dive" else (5.0 if open > 0.0 else 9.0))) % 6]
	_art.modulate = Color(1, 1, 1) * (1.0 + _white * 0.45 + (0.18 + 0.1 * sin(_time * 8.0) if open > 0.0 else 0.0))
	_colour.frame = _art.frame
	_colour.modulate = Color(_art.modulate, lerpf(_colour.modulate.a, 0.85 * (1.0 - float(life) / LIFE), 0.08))
	var she := world.traveller
	if not awake:
		position = Vector2(23160, _ground - 640.0 + 20.0 * sin(_time * 1.2))
		if she.position.x > 22380.0 and she.is_on_floor() and not world.busy:
			awake = true
			Sound.play(&"roar", 0.8, 1.35)
			world.shake(9.0, 1.2)
			_go(&"hover", 0.9)
		return
	if world.busy: return
	var angry := life <= LIFE - ROUND
	var furious := life <= ROUND
	match _state:
		&"hover":
			_fly_to(Vector2(clampf(she.position.x, LEFT + 260.0, RIGHT - 260.0) + 170.0 * sin(_time * 0.9), _ground - 415.0 + 30.0 * sin(_time * 2.1)), 1.9, delta)
			if _left <= 0.0:
				_turn += 1
				if _turn % 2 == 0: _go(&"ash", 1.5 if angry else 1.2)
				else: _dives = 3 if furious else (2 if angry else 1); _aside(she)
		&"ash":
			_fly_to(Vector2(position.x, _ground - 450.0), 2.0, delta)
			var n := int((_left + delta) / 0.3) - int(_left / 0.3)
			if n > 0: _spit(she)
			if _left <= 0.0:
				if furious and _moths.filter(func(m: Variant) -> bool: return is_instance_valid(m) and not m.gone).is_empty(): _call_moths()
				_tire()
		&"aside":
			_fly_to(Vector2(LEFT - 120.0 if _way > 0.0 else RIGHT + 120.0, _ground - 150.0), 4.2, delta)
			if _left <= 0.0: _met = false; _go(&"dive", (RIGHT - LEFT + 240.0) / (1020.0 if furious else 900.0)); Sound.play(&"rush", 0.8, 0.6)
		&"dive":
			position.x += _way * (1020.0 if life <= ROUND else 900.0) * delta
			position.y = _ground - 118.0 - 40.0 * absf(sin(_left * 2.4))
			rotation = 0.22 * _way
			if not _met and absf(she.position.x - position.x) < 150.0 and she.position.y > position.y - 40.0:
				# a staff already moving to meet it wins
				if she._strike > 0.0 and signf(position.x - she.position.x) == she.facing: take(she.position, 1)
				elif she.hurt(position): _met = true
			if _left <= 0.0:
				rotation = 0.0
				_dives -= 1
				if _dives > 0: _aside(she)
				else: _tire()
		&"tired":
			_fly_to(Vector2(clampf(position.x, 22640.0, 23680.0), _ground - 168.0 + 6.0 * sin(_time * 2.0)), 5.0, delta)
			if _left <= 0.0: _go(&"hover", 0.7 if angry else 1.0)


func _fly_to(at: Vector2, quick: float, delta: float) -> void: position = position.lerp(at, 1.0 - exp(-quick * delta))


func _aside(she: Traveller) -> void:
	_way = 1.0 if position.x < she.position.x else -1.0
	_go(&"aside", 0.9)
	for i in 7: world.warn(Vector2(LEFT + 100.0 + i * 210.0, _ground), 0.9)


func _tire() -> void:
	open = 3.8
	rotation = 0.0
	_go(&"tired", 3.8)
	Sound.play(&"creak", 0.6, 0.6)


func _spit(she: Traveller) -> void:
	var s := Shard.new()
	s.world = world
	s.position = position + Vector2(0, 60)
	s.velocity = (she.position + Vector2(randf_range(-150, 150), -80) - s.position).normalized() * 430.0
	world.add_child(s)
	Sound.play(&"swing", 0.4, 0.7)


func _call_moths() -> void:
	for i in 1:
		var m := Foe.new()
		m.set_meta(&"kind", "moth")
		m.set_meta(&"reach", 120.0)
		m.position = Vector2(LEFT + 320.0 + i * 820.0, _ground - 380.0)
		world.add_child(m)
		m.world = world
		_moths.append(m)


func take(_from: Vector2, power: int, all_round := false) -> bool:
	if gone or not awake: return false
	if _state == &"dive" or (all_round and open <= 0.0):       # met in its dive, or dazzled: down it goes
		_met = true
		_dives = 0
		world.shake(10.0, 0.4)
		Sound.play(&"crack", 0.6, 1.3)
		_tire()
	elif open > 0.0: power += 1
	var rounds := ceili(float(life) / ROUND)
	life = maxi(life - power, (rounds - 1) * ROUND)      # one round at a time
	_white = 1.0
	world.shake(5.0, 0.25)
	Sound.play(&"hit", 0.9, 0.9)
	if life <= 0:
		gone = true
		for m in _moths: if is_instance_valid(m) and not m.gone: m.take(m.position + Vector2(9, 0), 9, true)
		world.call(&"freed_the_moth")
	elif ceili(float(life) / ROUND) < rounds: _tear_free(3 - rounds)
	return true


## A round won: it bursts upward, and the patterns it lets fall run back into the bamboo.
func _tear_free(won: int) -> void:
	open = 0.0
	_turn = 0
	Sound.play(&"roar", 0.6, 1.5)
	Sound.play(&"free", 0.8, 0.9 + 0.15 * won)
	world.shake(11.0, 0.7)
	world.let_go(position, 5)
	var she := world.traveller
	if absf(she.position.x - position.x) < 260.0: she.velocity = Vector2(signf(she.position.x - position.x) * 420.0, -380.0); she.safe = 1.0
	_go(&"hover", 1.5)
	world.call(&"patterns_back", won)


## Its own colours come back, and it gives back everything it ate.
func restore() -> void:
	_glow.modulate.a = 0.0
	_colour.hide()
	_art.texture = load("res://assets/environment/chapter3/bright_moth.webp")
	_art.modulate = Color(3, 2.4, 1.6)
	create_tween().tween_property(_art, ^"modulate", Color(1.1, 1.05, 1.0), 1.6)


func soar(seconds: float) -> void:
	var from := position
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		_time += 0.016
		_art.frame = [0, 1, 2, 3, 2, 1][int(v * seconds * 7.0) % 6]
		position = from + Vector2(sin(v * TAU * 1.2) * 360.0, -v * v * 1500.0 + sin(v * 9.0) * 40.0), 0.0, 1.0, seconds)
	t.tween_callback(hide)
