class_name Traveller
extends CharacterBody2D
## How she moves. Every force comes on and goes off along a curve, never at a switch (0.70): docs/characters/MOVING.md

@export_group("Ground")
@export var run_speed := 430.0
@export var walk_speed := 130.0
@export var acceleration := 1700.0
@export var braking := 2300.0
@export var turning := 3400.0
@export_group("Air")
@export var jump_height := 250.0
@export var time_to_top := 0.42
@export var fall_multiplier := 1.95     # reached only once she is well over the top: as high, as long and as far as with the 1.55 it had from the top on
@export var air_control := 0.84
@export var air_drag := 0.42             # of the braking: letting go in the air, she keeps most of what she has
@export var max_fall := 1150.0
@export_group("Scarf")
@export var glide_fall := 130.0
@export var glide_speed := 470.0
@export var warm_air := 430.0
@export_group("Water")
@export var swim_speed := 335.0
@export var air_supply := 17.0           # seconds with her head under
@export_group("Forgiveness")
@export var late_jump := 0.10
@export var early_jump := 0.12
@export_group("Climbing")
@export var climb_speed := 120.0

signal reached                          # her hand has arrived, half a second into a reach
signal jumped
signal landed(impact: float)
signal opened                           # the scarf
signal dived
signal swooped(how: float)              # out of a dive, up again: 0..1
signal splashed(speed: float)
signal surfaced
signal out_of_air
signal kicked
signal struck(at: Vector2, radius: float, power: int)      # her staff, or the light she lets go, reaches this far
signal bloomed
signal dashed
signal hurt_by(from: Vector2)
signal no_petals
signal leapt                            # a second jump, in the air
signal flung
signal empty_handed                      # she reached for nothing

var facing := 1.0
var resting := false                    # sits on the ground, at the end
var lead := 0.0                         # while she is held, a scene may walk her: -1..1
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
var wake := Vector2.ZERO                # pulled along behind something great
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
var rope: Rope                          # what she swings on
var bend: Bend                          # the bamboo she is bowing down
var gusts: Array[Area2D] = []
var mounted := false                    # on the deer's back
var _air_jump := false
var _flung := 0.0                       # thrown: the air does not slow her for a moment
var _great := false                     # the leap over the gorge
var _bend_time := 0.0
const RIDE := 760.0
const SADDLE := 104.0                   # how high she sits, px
var lightness := 1.0                    # the forest carries her a little: up to 8 % faster
const GATHER := 0.034                    # she sinks into her knees this long before she leaves the ground
var _gather := 0.0
var _settle := 0.0                      # after a hard landing her legs need a moment
var climbable: Area2D
var climbing := false
var interacting := 0.0
var _late := 0.0
var _early := 0.0
var _regrab := 0.0
var _hop := 0.0                         # carrying her over the top of a vine
var _looks := 0.0                       # how long up or down has been held while she stands
var _push_pace := 1.0
var _sprung := false                    # thrown up by a mushroom: letting go of jump must not cut it short

@onready var puppet: TravellerPuppet = $Puppet


func _ready() -> void:
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	platform_floor_layers = 0                                                  # she is carried by hand, see _move


## Under the open scarf she may lean down: it folds, she falls fast and far; letting go it fills again, and throws her up by part of what she fell (0.90). Never as high as she was.
const DIVE := 660.0                     # how fast she goes down
const GIVES_BACK := 0.44                # so much of it she gets back, and
const LIFTS := 210.0                    # at most so much
var diving := false
var _dived := 0.0
var _swoop := 0.0                       # seconds of lift that are left
var borne := Callable()
var _was := Vector2.ZERO                # where she was one step of the physics ago


## Where to draw her between two steps of the physics: on a screen faster than 60 pictures a second she would otherwise stand still in every other one.
func between() -> Vector2:
	if Engine.get_frames_per_second() < 66.0 or rope != null or bend != null or mounted: return position + eased
	var back := _was + Vector2(carry * get_physics_process_delta_time(), 0.0) - position
	if back.length_squared() > 90.0 * 90.0: return position + eased                    # put somewhere else
	return position + eased + back * (1.0 - Engine.get_physics_interpolation_fraction())


var _pose_of: Array = []                # how she moved in the last step of the physics, for the pictures between two of them

## Her body moves once in every picture, not once in every step of the physics (60 a second): on a faster screen she would be the only thing that moves in steps (0.82).
func _show(delta: float, v: Vector2, grounded: bool, way: float, wish: float, action := &"") -> void:
	if get_process_delta_time() < 1.0 / 66.0 and action in [&"", &"glide", &"push", &"rest", &"swim"]: _pose_of = [v, grounded, way, wish, action]; return
	_pose_of = []
	puppet.advance(delta, v, grounded, way, wish, action)


func _process(delta: float) -> void:
	if not _pose_of.is_empty() and is_physics_processing(): puppet.advance(delta, _pose_of[0], _pose_of[1], _pose_of[2], _pose_of[3], _pose_of[4])


func _physics_process(delta: float) -> void:
	_was = position
	# a thumb that rests a little off the middle, or a worn stick that never comes to its end: from a little over half way she runs (0.84)
	var raw := Input.get_axis(&"move_left", &"move_right")
	var wish := lead if held else signf(raw) * smoothstep(0.10, 0.55, absf(raw))
	eased *= exp(-15.0 * delta)
	var up := 0.0 if held else Input.get_axis(&"move_down", &"move_up")
	_early = early_jump if Input.is_action_just_pressed(&"jump") and not held else maxf(0.0, _early - delta)
	_hop = maxf(0.0, _hop - delta)
	pushing = false
	if _hop > 0.0: wish = facing
	_regrab = maxf(0.0, _regrab - delta)
	var before := interacting
	interacting = maxf(0.0, interacting - delta)
	if before > 0.68 and interacting <= 0.68: reached.emit()
	_flung = maxf(0.0, _flung - delta)
	if not held and not mounted and collision_mask != 0: _not_in_rock(delta)
	if borne.is_valid(): velocity = Vector2.ZERO; borne.call(delta); return          # something carries her: it says where she is and how she sits (nest.gd)
	if rope != null: return _swing(delta, wish)
	if bend != null: return _bow(delta, wish)
	_feel_water(delta)
	_fight(delta, wish, up)
	if _dash > 0.0: return _rush(delta)
	if _stun > 0.0: wish = 0.0; up = 0.0; let_go_of_it()
	if _hold_on(delta, wish): return
	if mounted: _ride(delta)
	elif swimming: _swim(delta, wish, up)
	elif climbing: _climb(delta, up, wish)
	else: _move(delta, wish, up)


var peaceful := false                   # there are places where the staff stays down


func _fight(delta: float, wish: float, up: float) -> void:
	safe = maxf(0.0, safe - delta)
	_stun = maxf(0.0, _stun - delta)
	_dash_rest = maxf(0.0, _dash_rest - delta)
	_bloom_rest = maxf(0.0, _bloom_rest - delta)
	_since += delta
	modulate = Color.WHITE if safe <= 0.0 or _dash > 0.0 or fmod(safe, 0.16) > 0.07 else Color(1.6, 1.45, 1.2)      # a warm flicker, never see-through: she is many pieces
	if _strike > 0.0:
		_strike -= delta
		if not _landed and _strike < 0.21:
			_landed = true
			var way := Vector2(facing, 0.0) if not swimming or velocity.length() < 60.0 else velocity.normalized()
			struck.emit(position + Vector2(0, -98) + way * 78.0, 118.0, 2 if _combo == 2 else 1)
	if held or peaceful or climbing or interacting > 0.0 or _stun > 0.0: charge = 0.0; return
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
	if wisdom.has(&"river") and Input.is_action_just_pressed(&"dash") and _dash_rest <= 0.0 and not _great:
		_dash_way = Vector2(wish if wish != 0.0 or (swimming and up != 0.0) else facing, -up if swimming else 0.0).normalized()
		if _dash_way == Vector2.ZERO: _dash_way = Vector2(facing, 0)
		_dash = 0.20
		_dash_rest = 0.62
		safe = maxf(safe, 0.32)
		gliding = false
		if _dash_way.x != 0.0: facing = signf(_dash_way.x)
		_air_jump = true
		dashed.emit()


## River's Way: she goes through things, as water does.
func _rush(delta: float) -> void:
	_dash -= delta
	velocity = _dash_way * (1120.0 if not swimming else 900.0) + Vector2(carry, 0.0)
	move_and_slide()
	if _dash <= 0.0: velocity = _dash_way * run_speed * Vector2(1.0, 0.7) + Vector2(carry, 0.0)
	_show(delta, velocity - Vector2(carry, 0.0), is_on_floor(), facing, facing, &"swim" if swimming else (&"ride" if mounted else &""))


## Returns whether it touched her.
func hurt(from: Vector2, much := 1.0) -> bool:
	if safe > 0.0 or held or _dash > 0.0: return false
	petals = maxf(0.0, petals - much)
	safe = 1.25
	_stun = 0.26
	charge = 0.0
	gliding = false
	climbing = false
	if mounted:
		if not _great: velocity.x *= 0.62
		_stun = 0.0
		hurt_by.emit(from)
		if petals <= 0.0: no_petals.emit()
		return true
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
		velocity *= Vector2(0.72, 0.60)                                          # she goes down with what she weighs; then it bears her up again (0.89)
		_plunge = clampf(velocity.y / 620.0, 0.0, 1.0)
		_bears = 2.4 * _plunge
		gliding = false
		_sprung = false
		carry = 0.0
	var under := swimming and deep > 196.0
	if head_under and not under: surfaced.emit(); if water != null: water.splash(position.x, 0.4)
	head_under = under
	breath = clampf(breath - delta / (air_supply * (1.5 if Journey.easy else 1.0)) if under else breath + delta * 1.6, 0.0, 1.0)
	if breath <= 0.0 and not held: out_of_air.emit()


var _plunge := 0.0                      # 1 just fallen in from high up, 0 swimming
var _bears := 0.0                       # seconds that the water still throws her up
var _pressed := 0.0
## What she does to the water: a bow before her, a hollow behind her, a stir where she treads or wades.
func _stir_it(delta: float) -> void:
	if water == null: return
	var deep := position.y - water.surface()
	if deep < 4.0 or deep > 250.0: return
	var near := (1.0 - smoothstep(120.0, 250.0, deep)) if swimming else smoothstep(4.0, 60.0, deep) * 0.7
	var fast := velocity.x - water.flow if swimming else velocity.x
	var s := clampf(absf(fast) / 335.0, 0.0, 1.3)
	water.press(position.x + signf(fast) * 46.0, 30.0, -520.0 * s * near * delta)
	water.press(position.x - signf(fast) * 34.0, 38.0, 430.0 * s * near * delta)
	_pressed -= delta * (1.0 + 1.6 * s)
	if _pressed <= 0.0: _pressed = randf_range(0.34, 0.52); water.press(position.x + randf_range(-16.0, 16.0), 26.0, (34.0 + 52.0 * s) * near)


func _swim(delta: float, wish: float, up: float) -> void:
	var deep := position.y - water.surface() + 0.7 * water.height(position.x)          # she rides on the waves she makes
	var drift := Vector2(water.flow, 0.0)
	for c in currents: drift.x += float(c.get_meta(&"push"))
	drift += wake
	var goal := Vector2(wish, -up).limit_length(1.0) * swim_speed
	if up == 0.0: goal.y = -46.0 if deep > 130.0 else 0.0                    # she rises slowly by herself
	# water has to be moved before she moves: she gathers way, and glides on when her arms rest
	_plunge = move_toward(_plunge, 0.0, delta * 1.5)
	_bears = maxf(0.0, _bears - delta) if up == 0.0 else 0.0
	if _bears > 0.0 and deep > 130.0: goal.y = -210.0 * (1.0 - _plunge)           # what went down comes up again, unless she wants to stay below
	var takes := lerpf(4.3, 2.5, _plunge) if wish != 0.0 or up != 0.0 else lerpf(2.5, 2.2, _plunge)
	velocity = velocity.lerp(goal + drift, 1.0 - exp(-takes * delta))
	if deep < 128.0 and velocity.y < 0.0 and velocity.y > -500.0: velocity.y = lerpf(velocity.y, (128.0 - deep) * 5.0, 1.0 - exp(-14.0 * delta))
	if _early > 0.0:
		_early = 0.0
		if deep < 165.0:                                                      # out of the water in one leap
			velocity.y = -1120.0
			_sprung = true
			_air_jump = true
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
	_stir_it(delta)
	_show(delta, velocity - drift, false, facing, wish, &"swim")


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
	if grounded and Input.is_action_just_pressed(&"interact") and absf(velocity.x) < 120.0 and not held:
		if _something_to_touch(): reach()
		elif puppet.empty <= 0.0: puppet.empty = 0.85; empty_handed.emit()          # nothing there: she looks at her hand, and what could be used shows itself
	if interacting > 0.0: wish = 0.0

	var before := gliding
	gliding = scarf_awake and not grounded and not held and _hop <= 0.0 and Input.is_action_pressed(&"jump") and (velocity.y > 20.0 or not drafts.is_empty() or (gliding and velocity.y > -500.0 and not _sprung))
	if gliding and not before: opened.emit()
	var down := gliding and up < -0.55 and drafts.is_empty() and water == null
	if down and not diving: diving = true; _dived = 0.0; _swoop = 0.0; dived.emit()
	elif diving and not down:
		diving = false
		if gliding and _dived > 70.0:
			_swoop = minf(_dived * GIVES_BACK, LIFTS) / 400.0
			swooped.emit(clampf(_dived / 450.0, 0.0, 1.0))
	if diving: _dived += maxf(0.0, velocity.y) * delta
	puppet.furled = diving
	_swoop = maxf(0.0, _swoop - delta) if gliding else 0.0

	var goal := wish * (walk_speed if Input.is_action_pressed(&"walk") else run_speed * lightness)
	if grounded and water != null and absf(wish) > 0.0: goal *= lerpf(1.0, 0.74, smoothstep(14.0, 110.0, position.y - water.surface()))          # wading: the water holds her back
	if _hop > 0.0: goal = wish * 190.0
	if gliding: goal = wish * glide_speed * (1.26 if diving else (1.20 if _swoop > 0.0 else 1.0))
	if not grounded: for w in gusts: goal += (w as Gust).force() * (1.0 if gliding else 0.45)
	# quick off the mark, easing into her stride; letting go she loses most at once and rolls out the rest
	var pace := clampf(absf(velocity.x) / run_speed, 0.0, 1.2)
	var rate := acceleration * lerpf(1.60, 0.72, minf(pace, 1.0))
	if absf(goal) < absf(velocity.x) or wish == 0.0: rate = braking * lerpf(0.55, 1.25, minf(pace, 1.0))
	if goal * velocity.x < 0.0: rate = turning
	var hold := 1.0 if grounded else (air_control if wish != 0.0 else air_drag)
	if _flung > 0.0 and wish * velocity.x >= 0.0: rate = 0.0
	_settle = maxf(0.0, _settle - delta)
	if _settle > 0.0: rate *= 0.45
	velocity.x = move_toward(velocity.x, goal, rate * hold * delta)
	if water != null: _stir_it(delta)

	if velocity.y >= 0.0: _sprung = false
	var gravity := 2.0 * jump_height / (time_to_top * time_to_top)
	if velocity.y > 0.0: gravity *= lerpf(0.62, fall_multiplier, smoothstep(0.0, 250.0, velocity.y)) if not grounded else fall_multiplier          # over the top she goes in a round, not over an edge
	elif velocity.y < 0.0 and not Input.is_action_pressed(&"jump") and _hop <= 0.0 and not _sprung: gravity *= 2.6      # let go early: lower jump
	elif not grounded: gravity *= lerpf(0.62, 1.0, smoothstep(0.0, 190.0, -velocity.y))      # a breath at the top
	if gliding and not drafts.is_empty(): velocity.y = move_toward(velocity.y, -warm_air, 2400.0 * delta)
	elif diving: velocity.y = move_toward(velocity.y, maxf(DIVE, glide_fall), 1900.0 * delta)
	elif gliding and _swoop > 0.0: velocity.y = move_toward(velocity.y, -400.0, 5200.0 * delta)
	elif gliding and velocity.y > 0.0: velocity.y = move_toward(velocity.y, glide_fall, (gravity if velocity.y < glide_fall else 4200.0) * delta)
	else: velocity.y = minf(velocity.y + gravity * delta, max_fall)
	if _gather > 0.0:                                                                     # knees bent: now she goes, wherever the ground is
		_gather -= delta
		if _gather <= 0.0:
			velocity.y = -2.0 * jump_height / time_to_top
			_late = 0.0
			grounded = false
			puppet.leave_ground()
			jumped.emit()
	elif _early > 0.0 and _late > 0.0 and interacting <= 0.0:
		_early = 0.0
		_late = 0.0
		_gather = GATHER
		puppet.gather()

	elif _early > 0.0 and not grounded and _air_jump and _gather <= 0.0 and wisdom.has(&"bamboo") and _hop <= 0.0 and velocity.y > -2.0 * jump_height / time_to_top * 0.94:          # thrown faster than she could leap, she keeps it for later
		velocity.y = -2.0 * jump_height / time_to_top * 0.94
		_early = 0.0
		_air_jump = false
		_sprung = false
		_flung = 0.0
		gliding = false
		puppet.leave_ground()
		leapt.emit()
	if grounded: _air_jump = true

	# she turns once she has stopped going the other way; until then she skids
	if wish != 0.0 and (velocity.x * wish > 0.0 or absf(velocity.x) < 30.0): facing = signf(wish)
	var falling := velocity.y
	if water != null and grounded: velocity.x = move_toward(velocity.x, velocity.x * 0.72, 900.0 * delta)          # wading
	velocity.x += carry
	_forgive(delta, wish, grounded)
	move_and_slide()
	if is_on_floor() and not grounded and falling > 60.0:
		puppet.land(falling)
		if falling > 900.0: _settle = 0.16
		landed.emit(falling)
	if climbable != null and _regrab <= 0.0 and up > 0.4 and interacting <= 0.0: _grab()
	# standing still, up turns her to the forest behind and down to us. It changes nothing but where she looks
	_looks = _looks + delta if is_on_floor() and wish == 0.0 and absf(up) > 0.5 and not held and not resting else 0.0
	puppet.glance = (-90.0 if up > 0.0 else 90.0) if _looks > 0.22 else NAN
	_show(delta, velocity - Vector2(carry, 0.0), is_on_floor(), facing, wish, &"rest" if resting else &"interact" if interacting > 0.0 else (&"glide" if gliding else &""))


const HEAD_ROOM := 30.0                 # so far a corner over her head may be in the way and she still slips by it
const STEP_UP := 26.0                   # so much of a rim may be above her feet and she still gets over it


## What a player would have done if they had seen it in time: past the corner of a ledge instead of against it with her head, and over a rim her toes have all but reached.
func _forgive(delta: float, wish: float, grounded: bool) -> void:
	if grounded or held or _hop > 0.0: return
	if velocity.y < -120.0 and test_move(global_transform, Vector2(0.0, velocity.y * delta)):
		for far in range(6, int(HEAD_ROOM) + 1, 6):
			for way: float in ([signf(velocity.x), -signf(velocity.x)] if absf(velocity.x) > 1.0 else [1.0, -1.0]):
				if way * wish < 0.0: continue                                         # never against where she wants to go
				var aside := global_transform.translated(Vector2(way * far, 0.0))
				if not test_move(global_transform, Vector2(way * far, 0.0)) and not test_move(aside, Vector2(0.0, velocity.y * delta)): position.x += way * far; return
	if velocity.y > 0.0 and not gliding and _toes(delta, wish): return
	if global_position.x > sheer.x and global_position.x < sheer.y: return
	if wish != 0.0 and velocity.y > -160.0 and velocity.y < 420.0 and velocity.x * wish >= 0.0 and test_move(global_transform, Vector2(wish * 8.0, 0.0)):
		for high in range(6, int(STEP_UP) + 1, 5):
			var over := global_transform.translated(Vector2(0.0, -high))
			if test_move(global_transform, Vector2(0.0, -high)): return
			if not test_move(over, Vector2(wish * 14.0, 0.0)):
				position.y -= high
				eased.y += high
				velocity.y = minf(velocity.y, 0.0)
				velocity.x = wish * maxf(absf(velocity.x), 190.0)
				return


## Only when her feet are as high as the edge: what is meant to be too far or too high must stay so (the chasm of Chapter 1, the walls of the Water Stairs).
## Her toes have met an edge: she would have drawn herself onto it. Without this she slid off the round end of her own body, past ground that she had seen herself land on.
func _toes(delta: float, wish: float) -> bool:
	var space := get_world_2d().direct_space_state
	var far := velocity.y * delta + 10.0
	var under := func(dx: float) -> Dictionary:
		var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(dx, -13.0), global_position + Vector2(dx, far), collision_mask, [get_rid()])
		return space.intersect_ray(q)
	if not (under.call(0.0) as Dictionary).is_empty(): return false                       # she comes down on it anyway
	if global_position.x > sheer.x and global_position.x < sheer.y: return false
	if absf(wish) < 0.3 or velocity.x * wish < 0.0: return false                           # only where she wants to go: who steps off a stone is not drawn back onto it
	for way: float in [signf(wish)]:
		for dx: float in [8.0, 16.0, 24.0, 31.0]:
			var hit: Dictionary = under.call(way * dx)
			if hit.is_empty() or (hit.normal as Vector2).y > -0.7: continue
			var high: float = maxf(0.0, global_position.y - (hit.position as Vector2).y + 1.0)
			if high > 0.0 and test_move(global_transform, Vector2(0.0, -high)): return false
			var over := global_transform.translated(Vector2(0.0, -high))
			if test_move(over, Vector2(way * (dx + 6.0), 0.0)): return false
			position += Vector2(way * (dx + 6.0), -high)
			eased += Vector2(-way * (dx + 6.0), high)
			return true
	return false


var sheer := Vector2.ZERO               # from where to where an edge gives her no help: a gap that is meant to be too wide, as long as it is
var eased := Vector2.ZERO               # what she was helped by: it is made good little by little in the picture, not at once


# ------------------------------------------------------------------ hold of a stone

const HOLD := 46.0                      # px between her and what she holds
const TAKE := 0.16                      # seconds till her hands are on it
const PUSH_SPEED := 105.0               # one pace for pushing and pulling, from the first step to the last (0.85)
var gripped: PushStone                  # what she has hold of
var _grip_for := 0.0
var _grip_waits := false                # the key was meant for something else: not before it is let go
var _gone := 0.0                        # px she has walked with it: her legs go by that


func _something_to_touch() -> bool:
	var basket: Node = get_tree().current_scene.get(&"basket") if get_tree().current_scene != null else null
	if basket != null and basket.guest != null: return true
	var w := get_parent()
	return not w.has_method(&"_touchable") or w.call(&"_touchable") != &"" or w.get(&"holding") == true or w.get(&"near_wall") == true


## The stone before her, near enough to take hold of.
func grippable() -> PushStone:
	if not is_on_floor() or held or swimming or climbing or mounted or rope != null or bend != null: return null
	var best: PushStone = null
	var least := INF
	for s: PushStone in get_tree().get_nodes_in_group(&"stone"):
		if not s.is_visible_in_tree(): continue
		var d := s.global_position.x - global_position.x
		var gap := absf(d) - s.body().x
		if gap < 8.0 or gap > 92.0 or s.foot() - global_position.y > 76.0 or s.foot() - global_position.y < -44.0 or d * facing < 0.0 and gap > 60.0: continue
		var worth := gap + (200.0 if d * facing < 0.0 else 0.0) + (400.0 if s.stuck else 0.0)          # what she looks at comes first, and what can move at all
		if worth < least: least = worth; best = s
	return best


func let_go_of_it() -> void:
	gripped = null
	puppet.heave = {}


## Only with the trigger held does a stone move (0.85; until then walking against it was enough). As long as it is held and she leans, they go together, at one pace.
func _hold_on(delta: float, wish: float) -> bool:
	if not Input.is_action_pressed(&"grip"): _grip_waits = false
	elif gripped == null and Input.is_action_just_pressed(&"interact") and _something_to_touch(): _grip_waits = true          # the same key: what can be touched comes first. The trigger always means the stone
	if gripped == null:
		if not Input.is_action_pressed(&"grip") or _grip_waits or interacting > 0.0 or _dash > 0.0 or _early > 0.0: return false
		gripped = grippable()
		if gripped == null: return false
		_grip_for = 0.0
		_gone = 0.0
	var s := gripped
	if not is_instance_valid(s) or not Input.is_action_pressed(&"grip") or not is_on_floor() and _grip_for > 0.1 or _early > 0.0 or s.foot() - global_position.y > 92.0 or s.foot() - global_position.y < -60.0 or absf(absf(s.global_position.x - global_position.x) - s.body().x - HOLD) > 64.0:
		let_go_of_it()
		return false
	_grip_for += delta
	var side := signf(s.global_position.x - global_position.x)
	facing = side
	var way := signf(wish) if absf(wish) > 0.3 and _grip_for > TAKE else 0.0
	var speed := 0.0
	if way != 0.0 and _room_for_it(way * side < 0.0):
		_push_pace = s.pace
		s.push(way * PUSH_SPEED * s.pace)
		pushing = s.sliding
		if pushing: speed = way * PUSH_SPEED * s.pace
	# she stays at arm's length, wherever it goes
	var was := global_position.x
	var to := s.global_position.x - side * (s.body().x + HOLD)
	velocity.x = speed + clampf((to - global_position.x) * 9.0, -240.0, 240.0)
	velocity.y = minf(velocity.y + 4390.0 * delta, max_fall)
	move_and_slide()
	_gone += (global_position.x - was) * side
	puppet.heave = {on = smoothstep(0.0, TAKE, _grip_for), way = way * side, gone = _gone,
		hand = Vector2(absf(s.global_position.x - global_position.x) - s.body().x, clampf(global_position.y - s.foot() + s.body().y * 0.86, 56.0, 118.0))}
	_show(delta, Vector2(speed, 0.0), true, facing, 0.0, &"push")
	return true


## Going backwards she does not pull it over herself, against a wall, or off an edge.
func _room_for_it(back: bool) -> bool:
	if not back: return true
	var way := -facing
	if test_move(global_transform.translated(Vector2(0.0, -12.0)), Vector2(way * 16.0, 0.0)): return false
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(way * 30.0, -20.0), global_position + Vector2(way * 30.0, 46.0), collision_mask, [get_rid()])
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()


const MIDDLE := Vector2(0, -98)         # about this point her body turns (puppet.gd)
const LIFT := 330.0                     # a last pull with her arms as she lets go: px/s, up
var _tilt := Vector2.ZERO               # how her body lies while she hangs: radians, per second
var _toward := Vector2.ZERO             # what is left of the way from where she was when she took hold
var _springing := -1.0                  # seconds in which the bamboo still has her


## Hangs her by both hands from two points of a root or a cane. load: how heavily she hangs, 1 at rest. Returns what stood in the way, or null.
func _hang(delta: float, upper: Vector2, lower: Vector2, lie: float, load_: float, first: bool, held_ := 1.0) -> KinematicCollision2D:
	# her body follows what she hangs from, later than it, and a little too far
	var push := angle_difference(_tilt.x, lie) * 95.0 - _tilt.y * 11.5
	_tilt.y += push * delta
	_tilt.x += _tilt.y * delta
	var arms := Vector2(facing * 30.0, -150.0).lerp(Vector2(facing * 13.0, -178.0 - 9.0 * clampf(load_ - 0.6, 0.0, 1.6)), held_)          # heavy at the bottom: her arms grow long. Light at the top: she draws herself up
	var there := (upper + lower) * 0.5 - MIDDLE - (arms - MIDDLE).rotated(_tilt.x)
	if first: _toward = position - there
	_toward *= exp(-11.0 * delta)
	if is_on_floor(): var keep := position; velocity = Vector2(0, -400); move_and_slide(); position = keep
	var hit := move_and_collide(there + _toward - position)
	var middle := position + MIDDLE
	puppet.hang(MIDDLE + (upper - middle).rotated(-_tilt.x), MIDDLE + (lower - middle).rotated(-_tilt.x), _tilt.x, load_)
	return hit


## Hanging from a root: a pendulum (rope.gd). Leaning feeds the swing, letting go keeps exactly the speed she has, and a last pull of her arms.
func _swing(delta: float, wish: float) -> void:
	var first := _toward == Vector2.INF
	if not first: rope.drive(delta, wish)
	velocity = rope.speed()
	var hit := _hang(delta, rope.at(rope.grip - 11.0), rope.at(rope.grip), -rope.angle * 0.94, rope.pull, first)
	if hit != null:
		var hard := absf(velocity.dot(hit.get_normal()))
		var arms := Vector2(facing * 13.0, -186.0)
		rope.meet(position + MIDDLE + (arms - MIDDLE).rotated(_tilt.x) - _toward)
		if hard > 160.0: Sound.play(&"land", clampf(hard / 1500.0, 0.1, 0.5), 1.2); _tilt.y += clampf(velocity.x * 0.003, -2.0, 2.0)
	rope.show_it()
	_show(delta, velocity, false, facing, wish, &"swing")
	if _early > 0.0:
		_early = 0.0
		velocity = rope.speed() + Vector2(0, -LIFT)
		rope.leave()
		rope = null
		_regrab = 0.35
		_flung = 0.75
		_sprung = true
		_air_jump = true
		if absf(velocity.x) > 150.0: facing = signf(velocity.x)
		elif wish != 0.0: facing = signf(wish)
		puppet.let_fly(_tilt.y)
		_get_out()
		jumped.emit()


func take_rope(r: Rope) -> void:
	rope = r
	gliding = false
	climbing = false
	if absf(velocity.x) > 90.0: facing = signf(velocity.x)
	rope.start(velocity, position + Vector2(0, -180))
	_tilt = Vector2(0.0, 0.0)
	_toward = Vector2.INF


const PULL_UP := 0.40                   # seconds for the climb to its top

## Up a bamboo hand over hand; then her weight bows it (bend.gd). Jump: it straightens, takes her along for a moment, and throws her as far as it was bowed.
func _bow(delta: float, wish: float) -> void:
	_bend_time += delta
	if wish != 0.0 and _springing < 0.0: facing = signf(wish)
	var up := smoothstep(0.0, PULL_UP, _bend_time)
	if _springing < 0.0: bend.bow(-facing, smoothstep(PULL_UP * 0.55, PULL_UP + 0.16, _bend_time))
	var tip := bend.at(up)
	var first := _toward == Vector2.INF
	var went := (tip - _cane_was) / delta if not first else Vector2.ZERO
	_cane_was = tip
	var load_ := lerpf(0.7, 1.15 - clampf(went.y / 900.0, -0.9, 0.7), up)               # going down with it she is light, where it catches her she is heavy
	var hit := _hang(delta, tip, bend.at(up - 0.028), clampf(-went.x * 0.00055, -0.5, 0.5) * up, load_, first, smoothstep(0.55, 1.0, up))
	if hit != null and up > 0.9: bend.stop()
	velocity = Vector2.ZERO
	_show(delta, Vector2(0, -300.0) if up < 0.96 else went.limit_length(700.0), false, facing, 0.0, &"climb" if up < 0.96 else &"swing")
	if _early > 0.0 and _bend_time > PULL_UP * 0.7 and _springing < 0.0:
		_early = 0.0
		_thrown = clampf(-bend.lean() * facing / (Bend.BOWED * 0.96), 0.0, 1.0)
		_springing = 0.075 if _thrown > 0.3 else 0.0
		bend.spring()
	if _springing < 0.0: return
	_springing -= delta
	if _springing > 0.0 and hit == null: return
	velocity = Vector2(facing * (400.0 + 300.0 * _thrown), -(960.0 + 820.0 * _thrown)) if _thrown > 0.12 else Vector2(facing * 260.0, -620.0)
	_springing = -1.0
	_early = 0.0
	bend = null
	_regrab = 0.5
	_flung = 0.8
	_sprung = true
	_air_jump = true
	puppet.let_fly(facing * 2.0)
	_get_out()
	flung.emit()


var _thrown := 0.0
var _cane_was := Vector2.ZERO


func take_bend(b: Bend) -> void:
	bend = b
	_bend_time = 0.0
	_springing = -1.0
	gliding = false
	velocity = Vector2.ZERO
	_tilt = Vector2.ZERO
	_toward = Vector2.INF


# ------------------------------------------------------------------ never inside anything

var _inside := 0.0
var _probe := PhysicsShapeQueryParameters2D.new()

## Is there earth or rock where she would be? (What can be jumped through from below does not count.)
func _in_rock(at: Vector2) -> bool:
	if _probe.shape == null:
		var body := CapsuleShape2D.new()
		body.radius = 13.0
		body.height = 150.0
		_probe.shape = body
		_probe.collision_mask = collision_mask
		_probe.exclude = [get_rid()]
	_probe.transform = Transform2D(0.0, at + MIDDLE)
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(_probe, 8):
		var body := hit.collider as CollisionObject2D
		if body != null and body is StaticBody2D and not body.is_shape_owner_one_way_collision_enabled(body.shape_find_owner(hit.shape)): return true
	return false


## Out to the nearest free place, up before down. Whatever put her there, she does not stay.
func _get_out() -> void:
	if not _in_rock(position): return
	for far in range(20, 900, 20):
		for way: Vector2 in [Vector2.UP, Vector2.LEFT, Vector2.RIGHT, Vector2(-0.7, -0.7), Vector2(0.7, -0.7), Vector2.DOWN]:
			if not _in_rock(position + way * far): position += way * (far + 6.0); return


func _not_in_rock(delta: float) -> void:
	_inside = _inside + delta if _in_rock(position) else 0.0
	if _inside < 0.12: return
	_inside = 0.0
	_get_out()
	velocity.y = minf(velocity.y, 0.0)


## On the deer: it runs by itself. Jump, strike and rush are hers.
func mount() -> void:
	mounted = true
	facing = 1.0
	puppet.position.y -= SADDLE


func dismount() -> void:
	if not mounted: return
	mounted = false
	_great = false
	puppet.position.y += SADDLE


func _ride(delta: float) -> void:
	var grounded := is_on_floor()
	_late = late_jump if grounded else maxf(0.0, _late - delta)
	if held: velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
	elif not _great: velocity.x = move_toward(velocity.x, RIDE, 1100.0 * delta)
	var gravity := 1500.0 if _great else 2.0 * 285.0 / 0.2025
	if velocity.y > 0.0 and not _great: gravity *= 1.4
	elif velocity.y < 0.0 and not _great and not Input.is_action_pressed(&"jump"): gravity *= 2.2
	velocity.y = minf(velocity.y + gravity * delta, max_fall)
	if _early > 0.0 and _late > 0.0 and not held:
		velocity.y = -2.0 * 285.0 / 0.45
		_early = 0.0
		_late = 0.0
		jumped.emit()
	elif _early > 0.0 and not grounded and _air_jump and not _great and not held:         # the deer, too, can leap once more in the air
		velocity.y = -2.0 * 285.0 / 0.45 * 0.9
		_early = 0.0
		_air_jump = false
		leapt.emit()
	if grounded: _air_jump = true
	var falling := velocity.y
	move_and_slide()
	if is_on_floor() and not grounded and falling > 60.0:
		_great = false
		landed.emit(falling)
	_show(delta, velocity, is_on_floor(), 1.0, 1.0, &"ride")


func great_leap() -> void:
	_great = true
	_dash = 0.0
	_stun = 0.0
	velocity = Vector2(1030.0, -1120.0)
	position.y -= 6.0


## Thrown upward to a given height.
func bounce(height: float) -> void:
	velocity.y = -sqrt(4.0 * jump_height * height) / time_to_top
	_sprung = true
	gliding = false
	_gather = 0.0
	_early = 0.0
	_late = 0.0
	puppet.leave_ground()


func reach() -> void:
	if interacting <= 0.0 and not peaceful: Sound.play(&"sleeve", 0.50, randf_range(0.92, 1.08), 4)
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
	_gather = 0.0
	charge = 0.0
	safe = 0.8
	if rope != null: rope.leave(); rope = null
	if bend != null: bend.spring(); bend = null
	_springing = -1.0
	_inside = 0.0
	dismount()
	_flung = 0.0
	interacting = 0.0
	eased = Vector2.ZERO
	let_go_of_it()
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
	_show(delta, Vector2(0.0, velocity.y), false, facing, 0.0, &"climb")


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
