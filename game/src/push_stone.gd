class_name PushStone
extends CharacterBody2D
## A boulder that slides only while she leans on it. Falls, rests, and returns home if it is lost below.

@export var lost_below := 2000.0
var _drive := 0.0
var _home: Vector2
var sliding := false
var stuck := false                       # grown fast: leaning on it does nothing


func _ready() -> void: _home = position


func push(speed: float) -> void: _drive = 0.0 if stuck else speed


func _physics_process(delta: float) -> void:
	velocity.x = _drive if is_on_floor() else 0.0
	velocity.y = minf(velocity.y + 2600.0 * delta, 1100.0)
	var before := position.x
	move_and_slide()
	sliding = absf(position.x - before) > 0.4
	if _drive != 0.0 and not sliding and is_on_floor() and not is_on_wall(): position += Vector2(signf(_drive) * 1.5, -2.0); sliding = true          # over a hair in the ground
	_drive = 0.0
	if position.y > lost_below: position = _home; velocity = Vector2.ZERO
