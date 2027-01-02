# No class_name on purpose: see bloom.gd.
extends Node2D
## The hornbill chick: on the ground, in her basket, or in the nest. It is mostly bill. In the basket her body carries it (puppet.gd, rider).

enum { CALM, UP, CALLS, BLINK, WINGS_UP, WINGS_OUT, WINGS_DOWN, SLEEPS }
var size := 0.62
var gaze := Vector2.INF                  # what it looks at, in the world
var calling := 0.0
var hops := 0.0
var flaps := 0.0
var _art := Sprite2D.new()
var _time := 0.0
var _blink := 2.0
var _lag := Vector2.ZERO
signal peeped(loud: float)


func _ready() -> void:
	_art.texture = load("res://assets/environment/nest/chick.webp")
	_art.hframes = 8
	_art.centered = false
	_art.offset = Vector2(-82, -168)
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_art)


func call_out(seconds := 0.5, loud := 1.0) -> void:
	calling = seconds
	peeped.emit(loud)


## Its wings bear them both for a moment.
func flutter() -> void: flaps = 0.52


func _process(delta: float) -> void:
	_time += delta
	calling = maxf(0.0, calling - delta)
	flaps = maxf(0.0, flaps - delta)
	_blink -= delta
	if _blink < -0.12: _blink = randf_range(1.2, 4.2)
	var f := CALM
	if flaps > 0.0: f = [WINGS_UP, WINGS_OUT, WINGS_DOWN, WINGS_OUT][int(flaps * 26.0) % 4]
	elif calling > 0.0: f = CALLS if fmod(calling, 0.22) > 0.08 else UP
	elif _blink < 0.0: f = BLINK
	elif gaze != Vector2.INF and global_position.y - gaze.y > 130.0: f = UP
	_art.frame = f
	# it is never quite still, and answers every jolt
	_lag.y += (-_lag.x * 190.0 - _lag.y * 11.0) * minf(delta, 0.03)
	_lag.x += _lag.y * minf(delta, 0.03)
	var hop := absf(sin(_time * 9.0)) * hops
	_art.position.y = (-26.0 * hop + _lag.x * 10.0) * size
	_art.scale = Vector2(1.0 + 0.10 * _lag.x, 1.0 - 0.14 * _lag.x + 0.05 * hop + 0.018 * sin(_time * 3.1)) * size
	_art.rotation = 0.05 * sin(_time * 1.7) + 0.16 * hop * sin(_time * 9.0)


func jolt(how: float) -> void: _lag.y += 9.0 * how
