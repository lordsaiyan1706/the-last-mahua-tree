class_name Traveller
extends CharacterBody2D
## A first pass at movement, enough to judge the animation. Tuning is Milestone 4.

@export_group("Ground")
@export var run_speed := 430.0
@export var walk_speed := 130.0
@export var acceleration := 1700.0
@export var braking := 2300.0
@export var turning := 3400.0
@export_group("Air")
@export var jump_height := 250.0
@export var time_to_top := 0.42
@export var fall_multiplier := 1.55
@export var air_control := 0.62
@export var max_fall := 1150.0
@export_group("Forgiveness")
@export var late_jump := 0.10
@export var early_jump := 0.12
@export_group("Climbing")
@export var climb_speed := 120.0

var facing := 1.0
var climbable: Area2D
var climbing := false
var interacting := 0.0
var _late := 0.0
var _early := 0.0
var _regrab := 0.0

@onready var puppet: TravellerPuppet = $Puppet


func _physics_process(delta: float) -> void:
	var wish := Input.get_axis(&"move_left", &"move_right")
	var up := Input.get_axis(&"move_down", &"move_up")
	_early = early_jump if Input.is_action_just_pressed(&"jump") else maxf(0.0, _early - delta)
	_regrab = maxf(0.0, _regrab - delta)
	interacting = maxf(0.0, interacting - delta)
	if climbing: _climb(delta, up, wish)
	else: _move(delta, wish, up)


func _move(delta: float, wish: float, up: float) -> void:
	var grounded := is_on_floor()
	_late = late_jump if grounded else maxf(0.0, _late - delta)
	if grounded and Input.is_action_just_pressed(&"interact") and absf(velocity.x) < 40.0: interacting = 1.15
	if interacting > 0.0: wish = 0.0

	var goal := wish * (walk_speed if Input.is_action_pressed(&"walk") else run_speed)
	var rate := braking if absf(goal) < absf(velocity.x) or wish == 0.0 else acceleration
	if goal * velocity.x < 0.0: rate = turning
	velocity.x = move_toward(velocity.x, goal, rate * (1.0 if grounded else air_control) * delta)

	var gravity := 2.0 * jump_height / (time_to_top * time_to_top)
	if velocity.y > 0.0: gravity *= fall_multiplier
	elif velocity.y < 0.0 and not Input.is_action_pressed(&"jump"): gravity *= 2.6      # let go early: lower jump
	elif absf(velocity.y) < 90.0 and not grounded: gravity *= 0.6                        # a breath at the top
	velocity.y = minf(velocity.y + gravity * delta, max_fall)
	if _early > 0.0 and _late > 0.0 and interacting <= 0.0:
		velocity.y = -2.0 * jump_height / time_to_top
		_early = 0.0
		_late = 0.0
		grounded = false

	# she turns once she has stopped going the other way; until then she skids
	if wish != 0.0 and (velocity.x * wish > 0.0 or absf(velocity.x) < 30.0): facing = signf(wish)
	var falling := velocity.y
	move_and_slide()
	if is_on_floor() and not grounded and falling > 60.0: puppet.land(falling)
	if climbable != null and _regrab <= 0.0 and up > 0.4 and interacting <= 0.0: _grab()
	puppet.advance(delta, velocity, is_on_floor(), facing, wish, &"interact" if interacting > 0.0 else &"")


func _grab() -> void:
	climbing = true
	velocity = Vector2.ZERO
	interacting = 0.0


func _climb(delta: float, up: float, wish: float) -> void:
	if climbable == null: return _let_go(0.0, wish)
	if _early > 0.0: return _let_go(-560.0, wish)
	var shape := climbable.get_node(^"Shape") as CollisionShape2D
	var box := (shape.shape as RectangleShape2D).size * 0.5
	var top := shape.global_position.y - box.y + 190.0
	velocity.y = move_toward(velocity.y, -up * climb_speed, 900.0 * delta)
	if global_position.y + velocity.y * delta < top: velocity.y = 0.0
	var beside := shape.global_position.x - facing * TravellerPuppet.VINE_AHEAD * TravellerPuppet.UNIT
	velocity.x = (beside - global_position.x) * 14.0
	move_and_slide()
	if is_on_floor() and up < 0.0: return _let_go(0.0, 0.0)
	puppet.advance(delta, Vector2(0.0, velocity.y), false, facing, 0.0, &"climb")


func _let_go(hop: float, wish: float) -> void:
	climbing = false
	_regrab = 0.35
	_early = 0.0
	velocity = Vector2(wish * run_speed * 0.8, hop)
	if wish != 0.0: facing = signf(wish)
