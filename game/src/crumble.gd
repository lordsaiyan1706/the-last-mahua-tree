class_name Crumble
extends StaticBody2D
## A dying bough in the chase: gives way a moment after she lands on it, or when the Fade arrives. Comes back when the chase starts over.

var traveller: Traveller
var _home: Vector2
var _left := INF
var _falling := false
var _speed := 0.0


func _ready() -> void: _home = position


func _physics_process(delta: float) -> void:
	if traveller == null: return
	if _falling:
		_speed += 1500.0 * delta
		position.y += _speed * delta
		rotation += 0.35 * delta
		if position.y > _home.y + 1600.0: hide(); set_physics_process(false)
		return
	var half: float = get_meta(&"half")
	if _left == INF and traveller.is_on_floor() and absf(traveller.position.x - _home.x) < half and absf(traveller.position.y - _home.y) < 40.0:
		_left = 0.75
		Sound.play(&"crack", 0.6)
	if _left < INF:
		_left -= delta
		position = _home + Vector2(sin(_left * 70.0) * 2.5, 6.0)
		if _left <= 0.0: drop()


func drop() -> void:
	if _falling: return
	_falling = true
	Sound.play(&"crack", 0.8, 0.85)
	($Shape as CollisionPolygon2D).set_deferred(&"disabled", true)


func reset() -> void:
	_falling = false
	_left = INF
	_speed = 0.0
	position = _home
	rotation = 0.0
	show()
	set_physics_process(true)
	($Shape as CollisionPolygon2D).set_deferred(&"disabled", false)
