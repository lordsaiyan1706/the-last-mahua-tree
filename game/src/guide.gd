# No class_name on purpose: see bloom.gd.
extends Node2D
## The petal in play. When she has been in one place for long, it is there: it goes a little way towards the next light, waits, knocks
## (two quick, one after a breath), and is gone. It never comes near danger, into deep water, or where all is silent (Baghdev).

const LONG := 48.0                       # seconds without getting anywhere
const FAR := 520.0                       # px that count as getting somewhere
var world: Node2D
var _still := 0.0
var _from := Vector2.INF
var _light: Sprite2D
var _petal: Sprite2D
var _age := -1.0
var _start := Vector2.ZERO
var _goal := Vector2.ZERO
var _dip := 0.0
var _time := 0.0


func _ready() -> void:
	z_index = 2
	_petal = Sprite2D.new()
	_petal.texture = load("res://assets/environment/golden/petal.webp")
	_petal.modulate = Color(2.0, 1.6, 1.0, 0.0)
	add_child(_petal)
	_light = world.spot(Vector2.ZERO, Vector2(210, 210), Color(1.0, 0.62, 0.22, 0.0))


func _allowed() -> bool:
	var she: Traveller = world.traveller
	if world.busy or world.finished or not she.is_on_floor() or she.swimming or she.mounted or absf(she.velocity.x) > 60.0: return false
	if world.get("silent") == true or world.light_index + 1 >= world._crooks.size(): return false
	for f in get_tree().get_nodes_in_group(&"foe"): if f is Node2D and f.get("gone") != true and (f as Node2D).global_position.distance_to(she.position) < 900.0: return false
	return true


func _process(delta: float) -> void:
	_time += delta
	var she: Traveller = world.traveller
	if _age >= 0.0: return _go(delta)
	if _from == Vector2.INF or she.position.distance_to(_from) > FAR: _from = she.position; _still = 0.0
	if not world.busy: _still += delta
	if _still < (20.0 if Journey.early_help else LONG) or not _allowed(): return
	_still = 0.0
	_age = 0.0
	var next: Vector2 = world._crooks[world.light_index + 1].node.position
	var way := signf(next.x - she.position.x)
	_start = she.position + Vector2(way * 70.0, -150)
	_goal = she.position + Vector2(way * 380.0, -235)
	_knock()


func _go(delta: float) -> void:
	_age += delta
	var at := _start.lerp(_goal, smoothstep(0.8, 3.0, _age)) + Vector2(sin(_time * 1.3) * 12.0, sin(_time * 2.1) * 9.0 + _dip)
	var a := smoothstep(0.0, 1.2, _age) * (1.0 - smoothstep(6.0, 8.0, _age))
	if world.busy: _age = maxf(_age, 6.5)
	_petal.position = at
	_petal.rotation = sin(_time * 3.1) * 0.9 + _time * 0.6
	_petal.scale = Vector2(0.55 + 0.45 * absf(cos(_time * 2.3)), 1.0) * 1.25
	_petal.modulate.a = a
	_light.position = at
	_light.modulate.a = 0.95 * a
	if _age > 8.0: _age = -1.0; _still = 0.0


func _knock() -> void:
	for s: float in [3.6, 0.17, 0.45]:
		await get_tree().create_timer(s, false).timeout
		if not is_inside_tree() or world.busy: return
		Sound.play(&"tap", 0.30, 1.32)
		var t := create_tween()
		t.tween_property(self, ^"_dip", 18.0, 0.06)
		t.tween_property(self, ^"_dip", 0.0, 0.13)
