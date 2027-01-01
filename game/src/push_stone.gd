class_name PushStone
extends CharacterBody2D
## A boulder that moves only while she leans on it or has hold of it. Falls, rests, and returns home if it is lost below.
## It has weight (0.84): it rocks on its edge before it gives, and settles when it stops. That is only its picture; its body slides as it always did.

@export var lost_below := 2000.0
var _drive := 0.0
var _home: Vector2
var sliding := false
var leaned := 0.0                       # which way she last leaned on it; whoever asks, clears it
var pace := 1.0                          # what rolls goes faster than what slides
@export var only := 0.0                 # -1 or 1: it goes only this way (a root lies behind it). 0: both ways
var stuck := false                       # grown fast: leaning on it does nothing
var _rock := Vector2.ZERO                # how far it is tipped, and how fast: radians
var _tip := 0.0                          # where she tips it
var _art: Sprite2D
var _art_turn := 0.0
var _size := Vector2.ZERO


func _ready() -> void:
	_home = position
	add_to_group(&"stone")
	_art = get_node_or_null(^"Picture") as Sprite2D
	if _art != null: _art_turn = _art.rotation


func push(speed: float) -> void: _drive = 0.0 if stuck or only * speed < 0.0 else speed; leaned = signf(speed)
func gives(way: float) -> bool: return not stuck and only * way >= 0.0
## She sets her weight against it: it tips a hair the way she wants it, before it goes.
func lean(way: float) -> void: _tip = way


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
	if _art != null:
		for k in 2:
			_rock.y += ((_tip * 0.030 - _rock.x) * 420.0 - _rock.y * 13.0) * delta * 0.5
			_rock.x += _rock.y * delta * 0.5
		_art.rotation = _art_turn + _rock.x
	_tip = 0.0


## A hair in the ground, or the edge of a leaf: it goes over what is no higher than 9 px. A wall still stops it.
func _over_a_lip(step: float) -> bool:
	for up: float in [2.0, 5.0, 9.0]:
		if test_move(global_transform.translated(Vector2(0, -up)), Vector2(step, 0)): continue
		position += Vector2(step, -up)
		return true
	return false
