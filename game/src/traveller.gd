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
@export_group("Water")
@export var swim_speed := 335.0
@export var air_supply := 13.0           # seconds with her head under
@export_group("Forgiveness")
@export var late_jump := 0.10
@export var early_jump := 0.12
@export_group("Climbing")
@export var climb_speed := 120.0

signal reached                          # her hand has arrived, half a second into a reach
signal jumped
signal landed(impact: float)
signal opened                           # the scarf
signal splashed(speed: float)
signal surfaced
signal out_of_air
signal kicked
signal struck(at: Vector2, radius: float, power: int)      # her staff, or the light she lets go, reaches this far
signal bloomed
signal dashed
signal hurt_by(from: Vector2)
signal no_petals

var facing := 1.0
var held := false                       # story moments: she stands and ignores input
var pushing := false
var scarf_awake := false                # once woken, holding jump in the air opens the scarf
var gliding := false
var drafts: Array[Area2D] = []
var water: Water                        # the water her body is in, or null
var swimming := false
var head_under := false
var breath := 1.0                       # 1 full, 0 none left
var currents: Array[Area2D] = []
var carry := 0.0                        # speed of whatever she stands on
var keep_carry := false                 # on the rapids: the log's speed stays with her through a jump
const PETALS := 4
var wisdom: Array[StringName] = []      # what the forest has taught her: wind, root, river, light
var petals := float(PETALS)             # her strength
var safe := 0.0                         # seconds in which nothing can hurt her
var charge := 0.0                       # 0..1 light gathered by holding strike
var _strike := 0.0
var _combo := 0
var _since := 9.0
var _landed := false
var _dash := 0.0
var _dash_rest := 0.0
var _dash_way := Vector2.RIGHT
var _bloom_rest := 0.0
var _stun := 0.0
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


func _ready() -> void:
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	platform_floor_layers = 0                                                  # she is carried by hand, see _move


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
	_feel_water(delta)
	_fight(delta, wish, up)
	if _dash > 0.0: return _rush(delta)
	if _stun > 0.0: wish = 0.0; up = 0.0
	if swimming: _swim(delta, wish, up)
	elif climbing: _climb(delta, up, wish)
	else: _move(delta, wish, up)


func _fight(delta: float, wish: float, up: float) -> void:
	safe = maxf(0.0, safe - delta)
	_stun = maxf(0.0, _stun - delta)
	_dash_rest = maxf(0.0, _dash_rest - delta)
	_bloom_rest = maxf(0.0, _bloom_rest - delta)
	_since += delta
	modulate.a = 1.0 if safe <= 0.0 or _dash > 0.0 or fmod(safe, 0.16) > 0.07 else 0.35
	if _strike > 0.0:
		_strike -= delta
		if not _landed and _strike < 0.21:
			_landed = true
			var way := Vector2(facing, 0.0) if not swimming or velocity.length() < 60.0 else velocity.normalized()
			struck.emit(position + Vector2(0, -98) + way * 78.0, 118.0, 2 if _combo == 2 else 1)
	if held or climbing or interacting > 0.0 or _stun > 0.0: charge = 0.0; return
	if wisdom.has(&"root") and Input.is_action_just_pressed(&"strike") and _strike < 0.10:
		_combo = (_combo + 1) % 3 if _since < 0.62 else 0
		_strike = 0.28
		_since = 0.0
		_landed = false
		gliding = false
		if is_on_floor() and wish != 0.0: facing = signf(wish)
		if is_on_floor(): velocity.x += facing * 90.0
		puppet.strike(_combo)
	# holding gathers light; letting go opens it all round her
	if wisdom.has(&"light") and Input.is_action_pressed(&"strike") and _bloom_rest <= 0.0: charge = minf(1.0, charge + delta / 0.75)
	elif charge >= 1.0:
		charge = 0.0
		_bloom_rest = 2.2
		safe = maxf(safe, 0.5)
		puppet.strike(2)
		bloomed.emit()
		struck.emit(position + Vector2(0, -98), 290.0, 3)
	else: charge = 0.0
	if wisdom.has(&"river") and Input.is_action_just_pressed(&"dash") and _dash_rest <= 0.0:
		_dash_way = Vector2(wish if wish != 0.0 or (swimming and up != 0.0) else facing, -up if swimming else 0.0).normalized()
		if _dash_way == Vector2.ZERO: _dash_way = Vector2(facing, 0)
		_dash = 0.20
		_dash_rest = 0.62
		safe = maxf(safe, 0.32)
		gliding = false
		if _dash_way.x != 0.0: facing = signf(_dash_way.x)
		dashed.emit()


## River's Way: she goes through things, as water does.
func _rush(delta: float) -> void:
	_dash -= delta
	velocity = _dash_way * (1120.0 if not swimming else 900.0) + Vector2(carry, 0.0)
	move_and_slide()
	if _dash <= 0.0: velocity = _dash_way * run_speed * Vector2(1.0, 0.7) + Vector2(carry, 0.0)
	puppet.advance(delta, velocity - Vector2(carry, 0.0), is_on_floor(), facing, facing, &"swim" if swimming else &"")


## Returns whether it touched her.
func hurt(from: Vector2, much := 1.0) -> bool:
	if safe > 0.0 or held or _dash > 0.0: return false
	petals = maxf(0.0, petals - much)
	safe = 1.25
	_stun = 0.26
	charge = 0.0
	gliding = false
	climbing = false
	velocity = Vector2(signf(position.x - from.x) * 380.0 + carry, -330.0 if not swimming else -90.0)
	_sprung = true
	hurt_by.emit(from)
	if petals <= 0.0: no_petals.emit()
	return true


func _feel_water(delta: float) -> void:
	water = null
	for w: Water in get_tree().get_nodes_in_group(&"water"):
		if w.holds(position + Vector2(0, -6)): water = w
	var deep := position.y - water.surface() if water != null else 0.0
	var before := swimming
	swimming = water != null and not climbing and deep > (92.0 if swimming else 120.0)
	if swimming and not before:
		splashed.emit(velocity.y)
		water.splash(position.x, clampf(absf(velocity.y) / 700.0, 0.2, 1.4))
		velocity *= Vector2(0.7, 0.42)
		gliding = false
		_sprung = false
		carry = 0.0
	var under := swimming and deep > 196.0
	if head_under and not under: surfaced.emit(); if water != null: water.splash(position.x, 0.4)
	head_under = under
	breath = clampf(breath - delta / air_supply if under else breath + delta * 1.6, 0.0, 1.0)
	if breath <= 0.0 and not held: out_of_air.emit()


func _swim(delta: float, wish: float, up: float) -> void:
	var deep := position.y - water.surface()
	var drift := Vector2(water.flow, 0.0)
	for c in currents: drift.x += float(c.get_meta(&"push"))
	var goal := Vector2(wish, -up).limit_length(1.0) * swim_speed
	if up == 0.0: goal.y = -46.0 if deep > 130.0 else 0.0                    # she rises slowly by herself
	velocity = velocity.lerp(goal + drift, 1.0 - exp(-4.6 * delta))
	if deep < 128.0 and velocity.y < 0.0 and velocity.y > -500.0: velocity.y = lerpf(velocity.y, (128.0 - deep) * 5.0, 1.0 - exp(-14.0 * delta))
	if _early > 0.0:
		_early = 0.0
		if deep < 165.0:                                                      # out of the water in one leap
			velocity.y = -1120.0
			_sprung = true
			position.y -= 34.0
			swimming = false
			jumped.emit()
			water.splash(position.x, 0.8)
		else:
			var way := goal.normalized() if goal.length() > 60.0 else Vector2(0, -1)
			velocity += way * 330.0
			kicked.emit()
	if wish != 0.0: facing = signf(wish)
	move_and_slide()
	puppet.advance(delta, velocity - drift, false, facing, wish, &"swim")


func _move(delta: float, wish: float, up: float) -> void:
	var grounded := is_on_floor()
	# whatever she stands on takes her along
	velocity.x -= carry
	if grounded or not keep_carry:
		var under := 0.0
		if grounded:
			for d: Drifter in get_tree().get_nodes_in_group(&"drifter"):
				if d.carries(self): under = d.velocity.x
		elif carry != 0.0: velocity.x += carry
		carry = under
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
	if water != null and grounded: velocity.x = move_toward(velocity.x, velocity.x * 0.72, 900.0 * delta)          # wading
	velocity.x += carry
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
	puppet.advance(delta, velocity - Vector2(carry, 0.0), is_on_floor(), facing, wish, &"interact" if interacting > 0.0 else (&"push" if pushing else (&"glide" if gliding else &"")))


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
	swimming = false
	breath = 1.0
	carry = 0.0
	_dash = 0.0
	_stun = 0.0
	charge = 0.0
	safe = 0.8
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
