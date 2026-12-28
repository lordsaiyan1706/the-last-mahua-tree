extends Sprite2D
## A river fish: wanders round its home, darts away from her, comes back. metadata/kind: 0 or 1. metadata/roam: how far it wanders, px.

var traveller: Traveller
var _home := Vector2.ZERO
var _velocity := Vector2.ZERO
var _time := randf() * 20.0


func _ready() -> void: _home = position


func _process(delta: float) -> void:
	_time += delta
	var want := (_home + Vector2(sin(_time * 0.37) * float(get_meta(&"roam")), sin(_time * 0.61) * 46.0) - position) * 0.7
	if traveller != null:
		var away := position - (traveller.position + Vector2(0, -90))
		if away.length() < 190.0: want = away.normalized() * 460.0
	_velocity = _velocity.lerp(want.limit_length(460.0), 1.0 - exp(-3.0 * delta))
	position += _velocity * delta
	if absf(_velocity.x) > 8.0: flip_h = _velocity.x < 0.0
	rotation = clampf(_velocity.y * 0.003, -0.5, 0.5) * (-1.0 if flip_h else 1.0)
	frame = int(get_meta(&"kind")) * 3 + [0, 1, 2, 1][int(_time * (3.0 + _velocity.length() * 0.035)) % 4]
