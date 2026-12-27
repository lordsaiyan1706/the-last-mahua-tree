class_name Spring
extends Sprite2D
## A great mushroom. Touch its cap from above and it throws her up. metadata/height: how high, in px.

var traveller: Traveller
var _squash := 0.0
var _speed := 0.0
var _rest := 0.0
var _size: Vector2


func _ready() -> void: _size = scale


func _physics_process(delta: float) -> void:
	_rest -= delta
	if traveller == null or _rest > 0.0 or traveller.climbing: return
	var d := traveller.position - position
	if absf(d.x) > 84.0 or d.y < -150.0 or d.y > 14.0 or traveller.velocity.y < 0.0: return
	_rest = 0.25
	_speed = 14.0
	traveller.bounce(float(get_meta(&"height")))
	Sound.play(&"boing", 0.8, randf_range(0.95, 1.06))


func _process(delta: float) -> void:
	_speed += (-_squash * 420.0 - _speed * 9.0) * delta
	_squash += _speed * delta
	scale = _size * Vector2(1.0 + _squash * 0.30, 1.0 - _squash * 0.45)
