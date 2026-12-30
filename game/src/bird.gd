extends Sprite2D
## A small bird that turns its head, hops, and flies off when she comes close.

const REACH := 210.0
var traveller: Traveller
var _flying := false
var _go := false
var _t := 0.0
var _speed := Vector2.ZERO
var _seed := randf() * 10.0


func _process(delta: float) -> void:
	if traveller == null or not visible: return
	_t += delta
	if not _flying:
		if fmod(_t + _seed, 3.7) < 0.03: flip_h = not flip_h; offset.x = -46.0 if flip_h else -50.0
		if not _go and position.distance_to(traveller.position + Vector2(0, -60)) > REACH: return
		_flying = true
		Sound.play_at(&"wings", position, 0.5, randf_range(0.95, 1.15))
		_t = 0.0
		flip_h = position.x < traveller.position.x
		_speed = Vector2(-1.0 if flip_h else 1.0, -0.9) * Vector2(210.0, 270.0) * (0.85 + 0.04 * _seed)
	frame = [1, 2, 3, 2][int(_t * 16.0) % 4]
	_speed.y += (sin(_t * 5.0 + _seed) * 260.0 - 40.0) * delta
	_speed.x *= 1.0 + 0.35 * delta
	position += _speed * delta
	rotation = clampf(_speed.angle() if not flip_h else _speed.angle() - PI * signf(_speed.angle()), -0.5, 0.5) * 0.6
	if _t > 5.0: hide()


## Something is coming that it knows before she does.
func leave() -> void: _go = true
