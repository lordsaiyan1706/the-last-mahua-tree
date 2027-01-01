class_name PushStone
extends CharacterBody2D
## A boulder that moves only while she has hold of it (traveller.gd). Falls, rests, and returns home if it is lost below.

@export var lost_below := 2000.0
var _drive := 0.0
var _home: Vector2
var sliding := false
var leaned := 0.0                       # which way she last leaned on it; whoever asks, clears it
var pace := 1.0                          # what rolls goes faster than what slides
@export var only := 0.0                 # -1 or 1: it goes only this way (a root lies behind it). 0: both ways
var stuck := false                       # grown fast: leaning on it does nothing
var _size := Vector2.ZERO


func _ready() -> void:
	_home = position
	add_to_group(&"stone")


func push(speed: float) -> void: _drive = 0.0 if stuck or only * speed < 0.0 else speed; leaned = signf(speed)
func gives(way: float) -> bool: return not stuck and only * way >= 0.0


## Half its width, and how high it is from where it stands.
func body() -> Vector2:
	if _size == Vector2.ZERO:
		_size = Vector2(60.0, 116.0)
		for c: Node in get_children():
			if c is CollisionShape2D and (c as CollisionShape2D).shape != null:
				var r: Rect2 = (c as CollisionShape2D).shape.get_rect()
				_size = Vector2(r.size.x * 0.5, r.size.y) * (c as CollisionShape2D).scale.abs(); break
			elif c is CollisionPolygon2D:
				var box := Rect2((c as CollisionPolygon2D).polygon[0], Vector2.ZERO)
				for p: Vector2 in (c as CollisionPolygon2D).polygon: box = box.expand(p)
				_size = Vector2(box.size.x * 0.5, box.size.y); break
	return _size


func foot() -> float:
	for c: Node in get_children():
		if c is CollisionShape2D and (c as CollisionShape2D).shape != null: return position.y + (c as CollisionShape2D).position.y + body().y * 0.5
		if c is CollisionPolygon2D:
			var low := -1e6
			for p: Vector2 in (c as CollisionPolygon2D).polygon: low = maxf(low, p.y)
			return position.y + (c as CollisionPolygon2D).position.y + low
	return position.y + 58.0


func _physics_process(delta: float) -> void:
	velocity.x = _drive if is_on_floor() else 0.0
	velocity.y = minf(velocity.y + 2600.0 * delta, 1100.0)
	var before := position.x
	move_and_slide()
	sliding = absf(position.x - before) > 0.4
	if _drive != 0.0 and not sliding and is_on_floor(): sliding = _over_a_lip(signf(_drive) * 1.5)
	_drive = 0.0
	if position.y > lost_below: position = _home; velocity = Vector2.ZERO


## A hair in the ground, or the edge of a leaf: it goes over what is no higher than 9 px. A wall still stops it.
func _over_a_lip(step: float) -> bool:
	for up: float in [2.0, 5.0, 9.0]:
		if test_move(global_transform.translated(Vector2(0, -up)), Vector2(step, 0)): continue
		position += Vector2(step, -up)
		return true
	return false
