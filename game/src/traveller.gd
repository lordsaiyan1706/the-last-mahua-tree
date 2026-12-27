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
@export_group("Scarf")
@export var glide_fall := 130.0
@export var glide_speed := 470.0
@export var warm_air := 430.0
@export_group("Forgiveness")
@export var late_jump := 0.10
@export var early_jump := 0.12
@export_group("Climbing")
@export var climb_speed := 120.0

signal reached                          # her hand has arrived, half a second into a reach
signal jumped
signal landed(impact: float)
signal opened                           # the scarf

var facing := 1.0
var held := false                       # story moments: she stands and ignores input
var pushing := false
var scarf_awake := false                # once woken, holding jump in the air opens the scarf
var gliding := false
var drafts: Array[Area2D] = []
var climbable: Area2D
var climbing := false
var interacting := 0.0
var _late := 0.0
var _early := 0.0
var _regrab := 0.0
var _hop := 0.0                         # carrying her over the top of a vine
var _pushed := 0.0
var _sprung := false                    # thrown up by a mushroom: letting go of jump must not cut it short

@onready var puppet: TravellerPuppet = $Puppet


func _physics_process(delta: float) -> void:
	var wish := 0.0 if held else Input.get_axis(&"move_left", &"move_right")
	var up := 0.0 if held else Input.get_axis(&"move_down", &"move_up")
	_early = early_jump if Input.is_action_just_pressed(&"jump") and not held else maxf(0.0, _early - delta)
	_hop = maxf(0.0, _hop - delta)
	_pushed = maxf(0.0, _pushed - delta)
	pushing = _pushed > 0.0
	if _hop > 0.0: wish = facing
	_regrab = maxf(0.0, _regrab - delta)
	var before := interacting
	interacting = maxf(0.0, interacting - delta)
	if before > 0.68 and interacting <= 0.68: reached.emit()
	if climbing: _climb(delta, up, wish)
	else: _move(delta, wish, up)


func _move(delta: float, wish: float, up: float) -> void:
	var grounded := is_on_floor()
	_late = late_jump if grounded else maxf(0.0, _late - delta)
	if grounded and Input.is_action_just_pressed(&"interact") and absf(velocity.x) < 120.0 and not held: reach()
	if interacting > 0.0: wish = 0.0

	var before := gliding
	gliding = scarf_awake and not grounded and not held and _hop <= 0.0 and Input.is_action_pressed(&"jump") and (velocity.y > 20.0 or not drafts.is_empty() or (gliding and velocity.y > -500.0 and not _sprung))
	if gliding and not before: opened.emit()

	var goal := wish * (walk_speed if Input.is_action_pressed(&"walk") else run_speed)
	if pushing: goal = wish * PUSH_SPEED
	if _hop > 0.0: goal = wish * 190.0
	if gliding: goal = wish * glide_speed
	var rate := braking if absf(goal) < absf(velocity.x) or wish == 0.0 else acceleration
	if goal * velocity.x < 0.0: rate = turning
	velocity.x = move_toward(velocity.x, goal, rate * (1.0 if grounded else air_control) * delta)

	if velocity.y >= 0.0: _sprung = false
	var gravity := 2.0 * jump_height / (time_to_top * time_to_top)
	if velocity.y > 0.0: gravity *= fall_multiplier
	elif velocity.y < 0.0 and not Input.is_action_pressed(&"jump") and _hop <= 0.0 and not _sprung: gravity *= 2.6      # let go early: lower jump
	elif absf(velocity.y) < 90.0 and not grounded: gravity *= 0.6                        # a breath at the top
	if gliding and not drafts.is_empty(): velocity.y = move_toward(velocity.y, -warm_air, 2400.0 * delta)
	elif gliding and velocity.y > 0.0: velocity.y = move_toward(velocity.y, glide_fall, (gravity if velocity.y < glide_fall else 4200.0) * delta)
	else: velocity.y = minf(velocity.y + gravity * delta, max_fall)
	if _early > 0.0 and _late > 0.0 and interacting <= 0.0:
		velocity.y = -2.0 * jump_height / time_to_top
		_early = 0.0
		_late = 0.0
		grounded = false
		jumped.emit()

	# she turns once she has stopped going the other way; until then she skids
	if wish != 0.0 and (velocity.x * wish > 0.0 or absf(velocity.x) < 30.0): facing = signf(wish)
	var falling := velocity.y
	move_and_slide()
	if is_on_floor() and not grounded and falling > 60.0:
		puppet.land(falling)
		landed.emit(falling)
	if is_on_floor() and wish != 0.0:
		for i in get_slide_collision_count():
			var hit := get_slide_collision(i)
			var other := hit.get_collider()
			if other is PushStone and hit.get_normal().x * wish < -0.7:
				(other as PushStone).push(signf(wish) * PUSH_SPEED)
				_pushed = 0.12
				velocity.x = signf(wish) * PUSH_SPEED
	if climbable != null and _regrab <= 0.0 and up > 0.4 and interacting <= 0.0: _grab()
	puppet.advance(delta, velocity, is_on_floor(), facing, wish, &"interact" if interacting > 0.0 else (&"push" if pushing else (&"glide" if gliding else &"")))


const PUSH_SPEED := 105.0


## Thrown upward to a given height.
func bounce(height: float) -> void:
	velocity.y = -sqrt(4.0 * jump_height * height) / time_to_top
	_sprung = true
	gliding = false
	_early = 0.0
	_late = 0.0


func reach() -> void:
	interacting = 1.15


## Put her somewhere at once: checkpoints, returning after a fall.
func place(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	climbing = false
	climbable = null
	gliding = false
	_sprung = false
	interacting = 0.0
	puppet.reset_cloth()


func _grab() -> void:
	facing = climbable.get_meta(&"side", facing)
	climbing = true
	gliding = false
	velocity = Vector2.ZERO
	interacting = 0.0


func _climb(delta: float, up: float, wish: float) -> void:
	if climbable == null: return _let_go(0.0, wish)
	if _early > 0.0: return _let_go(-560.0, wish)
	var shape := climbable.get_node(^"Shape") as CollisionShape2D
	var box := (shape.shape as RectangleShape2D).size * 0.5
	var top := shape.global_position.y - box.y + 190.0
	velocity.y = move_toward(velocity.y, -up * climb_speed, 900.0 * delta)
	if global_position.y + velocity.y * delta < top:
		if up > 0.4 and climbable.has_meta(&"ledge"): return _over_the_top()
		velocity.y = 0.0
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


func _over_the_top() -> void:
	climbing = false
	_regrab = 0.7
	_hop = 0.5
	velocity = Vector2(0.0, -930.0)
