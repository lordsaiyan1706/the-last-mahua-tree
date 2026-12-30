# No class_name on purpose: see bloom.gd.
extends Node2D
## The dark come loose. It drifts toward her when her light is low, and cannot bear to be lit. It cannot be killed, only sent away.

var world: Node2D
var gone := false
var _home := Vector2.ZERO
var _speed := Vector2.ZERO
var _away := 0.0                         # seconds it stays away after a blow
var _t := randf() * 9.0
var _dense := 0.0
var _body: ColorRect


func _ready() -> void:
	add_to_group(&"foe")
	_home = position
	_body = ColorRect.new()
	_body.size = Vector2(460, 416)            # twice as wide as its body: the smoke behind it needs the room
	_body.position = Vector2(-230, -237)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/shade.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	_body.material = m
	add_child(_body)


func heart() -> Vector2: return position


func take(_from: Vector2, power: int, _round: bool) -> bool:
	if _away > 0.0: return false
	_away = 3.0 + power
	Sound.play(&"hit", 0.5, 0.6)
	world.call(&"let_go", position, 0)
	return true


func reset() -> void:
	position = _home
	_away = 0.0
	_speed = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if world == null: return
	_t += delta
	_away = maxf(0.0, _away - delta)
	var her: Vector2 = world.traveller.position + Vector2(0, -95)
	var gap := her - position
	var lit: float = world.call(&"lit", position, position)
	var goal := (_home + Vector2(sin(_t * 0.5) * 130.0, sin(_t * 0.8) * 40.0) - position).limit_length(90.0)
	var kept: bool = world.call(&"guarded", position)
	if kept: goal = Vector2(-signf(gap.x) * 60.0, -130.0)
	elif lit > 0.1: goal = -gap.normalized() * 300.0
	elif _away <= 0.0 and gap.length() < 620.0 and not world.busy: goal = gap.normalized() * 165.0
	_speed = _speed.lerp(goal, 1.0 - exp(-2.4 * delta))
	position += _speed * delta
	var here := clampf(1.0 - _away, 0.0, 1.0) * clampf(1.0 - lit * 0.8, 0.0, 1.0) * (0.0 if kept else 1.0)
	_dense = lerpf(_dense, here, 0.12)
	(_body.material as ShaderMaterial).set_shader_parameter(&"strength", _dense)
	(_body.material as ShaderMaterial).set_shader_parameter(&"drift", _speed / 300.0)
	if _away <= 0.0 and not kept and _dense > 0.5 and lit < 0.1 and gap.length() < 74.0 and not world.busy: world.traveller.hurt(position); _away = 1.6
