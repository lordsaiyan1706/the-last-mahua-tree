class_name TravellerPuppet
extends Node2D
## The Traveller's body: draws the cut-out parts and moves them.
##
## Give it velocity, ground contact and an action every frame through [method advance].
## It never moves the character itself, so gameplay and animation can be tuned separately.
##
## Everything inside is in the drawing's own pixels (6 of them make 1 world pixel), with the
## bind pose, joints and part positions read from traveller_parts.json. Angles are radians,
## positive clockwise. Poses are plain arrays, so states blend by weighted average.

const UNIT := 1.0 / 6.0
const FOOT := Vector2(668.0, 1492.0)          # point of the drawing that sits on the node's origin
const DATA := "res://assets/characters/traveller/traveller_parts.json"
const PICTURE := "res://assets/characters/traveller/traveller_parts.webp"
const CLOTH := preload("res://shaders/skirt.gdshader")
const RIM := preload("res://shaders/rim.gdshader")

## One pose. Legs are stored as ankle targets, not angles: the knees are solved afterwards,
## so a planted foot stays planted whatever the body does.
enum { DROP, SHIFT, SPINE, NECK, HEAD, ARM_N, FORE_N, ARM_F, FORE_F, FOOT_NX, FOOT_NY, FOOT_NA, FOOT_FX, FOOT_FY, FOOT_FA,
	STAFF_A, STAFF_X, STAFF_Y, CARRY, AIR, SIZE }
## STAFF_X, STAFF_Y: where the staff's tip should stand. CARRY 1 ignores the tip and holds it at STAFF_A instead.
## AIR 1: feet hang from the hips; 0: feet stand on the ground.

const HIP_N := Vector2(646, 856)
const HIP_F := Vector2(692, 856)
const KNEE_N := Vector2(654, 1146)
const KNEE_F := Vector2(700, 1146)
const ANKLE_N := Vector2(642, 1424)
const ANKLE_F := Vector2(688, 1424)
const GRIP := Vector2(836, 848)
const TIP := Vector2(816, 1488)
const NAPE := Vector2(620, 560)
const SOLE := 68.0                            # ankle height above the sole
const BALL := 60.0                            # ankle to ball of foot
const HEEL := 26.0                            # ankle to heel
const LONG := 34.0                            # her legs are longer than the ones the poses in the air were made for
const STAND_N := -30.0
const STAND_F := 34.0

## Speeds in world pixels per second that the walk and the run are drawn for.
@export var walk_speed := 130.0
@export var run_speed := 430.0

## Returns the height (world px, y down) of the ground at a world x. Optional: feet then follow slopes.
var ground_height := Callable()
var phase := 0.0
var foot_contact: Array[bool] = [false, false]    # near, far: for footstep sounds, dust and tests
var foot_world: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]

signal footstep(foot: int, strength: float)

var _atlas: Texture2D
var _joints := {}
var _sprites: Array[Dictionary] = []
var _faces := {}
var _stowed: Array[Sprite2D] = []
var _held: Array[Sprite2D] = []
var _edges: Array[Sprite2D] = []
var _rim: ShaderMaterial
var _skirt_material: ShaderMaterial
var _scarf_lines: Array[Line2D] = []
var _weights := {&"idle": 1.0, &"move": 0.0, &"air": 0.0, &"skid": 0.0, &"climb": 0.0, &"interact": 0.0, &"push": 0.0, &"glide": 0.0, &"swim": 0.0, &"ride": 0.0, &"sit": 0.0}
var _rates := {}                              # speed of change of each weight: states ease in as well as out
var _pose := PackedFloat32Array()
var _time := 0.0
var _facing := 1.0
var _turn := 1.0
var _accel := 0.0
var _last_velocity := Vector2.ZERO
var _climb_phase := 0.0
var _interact_time := 0.0
var _blink := 2.0
var _face := &"neutral"
## What she feels. It shows in her face, her back, her head and how she stands. &"" is calm.
var feeling := &""
var _feel := {&"afraid": 0.0, &"tired": 0.0, &"joyful": 0.0, &"wonder": 0.0, &"cold": 0.0}
var _squash := Vector2.ZERO                   # spring: above 0 drawn out tall, below 0 pressed flat
var _press := 0.0                             # gathering for a jump
var _landing := 0.0                           # how hard she last came down, 0..1: arms go out for balance
var _since_landing := 9.0
## Something worth looking at, in the world. Her head follows it when it is before her. Vector2.INF: nothing.
var interest := Vector2.INF
var _gaze := 0.0
var _still := 0.0                             # seconds she has stood about
var _roll := 0.0
var _strike_time := 9.0
var _strike_kind := 0
var _striking := false
var _shift := Vector2.ZERO
var _stroke := 0.0
# springs: value, speed
var _knees := Vector2.ZERO
var _bun := Vector2.ZERO
var _basket := Vector2.ZERO
var _sway := Vector2.ZERO
var _lift := Vector2.ZERO
var _lean := Vector2.ZERO
# scarf: a chain of points in world space
const LINKS := 9
const LINK := 534.0 / 8.0 * UNIT
var _flutter := 0.0
var _scarf := PackedVector2Array()
var _scarf_old := PackedVector2Array()


func _ready() -> void:
	_pose.resize(SIZE)
	var data: Dictionary = (load(DATA) as JSON).data
	_atlas = _matching(data)
	for key: String in data.joints:
		var j: Array = data.joints[key]
		_joints[StringName(key)] = Vector2(j[1], j[2])
	_build(data)
	reset_cloth()


# ------------------------------------------------------------------ building

func _build(data: Dictionary) -> void:
	var scale_up: float = 1.0 / float(data.scale)
	var by_layer := {}
	for p: Dictionary in data.parts:
		by_layer.get_or_add(p.layer, []).append(p)
	for p: Dictionary in by_layer.outline:                         # every ivory edge first
		_add(p, scale_up)
		if p.name == "staff": _add(p, scale_up, true)
	for group: Array in data.groups:
		if group[0] == "basket":                                   # the stowed staff rides between back and basket
			for p: Dictionary in by_layer.fill:
				if p.name == "staff": _add(p, scale_up, true)
		for layer: String in ["ink", "fill"]:
			for part_name: String in group:
				for p: Dictionary in by_layer[layer]:
					if p.name == part_name: _add(p, scale_up)


## Her picture, and only the one these parts were cut from. After an update Godot may still hold an older copy of it:
## she would be sewn together from the wrong places. Then the file itself is read instead.
static func _matching(data: Dictionary) -> Texture2D:
	var size := Vector2i(data.atlas[0], data.atlas[1])
	var known := ResourceLoader.load(PICTURE) as Texture2D
	if known != null and Vector2i(known.get_size()) == size: return known
	var image := Image.load_from_file(ProjectSettings.globalize_path(PICTURE)) if OS.has_feature("editor") else null
	if image == null or image.is_empty(): return known
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _add(p: Dictionary, scale_up: float, stowed := false) -> void:
	var region := Rect2(p.rect[0], p.rect[1], p.rect[2], p.rect[3])
	var texture := AtlasTexture.new()
	texture.atlas = _atlas
	texture.region = region
	if p.name == "scarf":
		var line := Line2D.new()
		line.texture = _strip(region)
		line.texture_mode = Line2D.LINE_TEXTURE_STRETCH
		line.width = region.size.y * scale_up
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(line)
		_scarf_lines.append(line)
		return
	if p.has("face"):
		_faces[StringName(p.face)] = texture
		if p.face != "neutral": return
	var s := Sprite2D.new()
	s.name = "%s_%s%s" % [p.name, p.layer, "_stowed" if stowed else ""]
	s.texture = texture
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(s)
	if p.name == "skirt":
		if _skirt_material == null:
			_skirt_material = ShaderMaterial.new()
			_skirt_material.shader = CLOTH
		# room for the hem to swing: the shader reads outside the picture and must not hit a neighbour in the atlas
		s.texture = _padded(region, 36)
		s.material = _skirt_material
		p = p.duplicate()
		p.at = [p.at[0] - 36.0 * scale_up, p.at[1] - 36.0 * scale_up]
	elif p.layer == "outline":
		if _rim == null:
			_rim = ShaderMaterial.new()
			_rim.shader = RIM
		s.material = _rim
		_edges.append(s)
	_sprites.append({node = s, name = StringName(p.name), at = Vector2(p.at[0], p.at[1]), scale = scale_up, face = p.has("face"), stowed = stowed})
	if p.name == "staff": (_stowed if stowed else _held).append(s)


func _strip(region: Rect2) -> Texture2D:
	return _padded(region, 0)


func _padded(region: Rect2, margin: int) -> Texture2D:
	var source := _atlas.get_image()
	if source.is_compressed(): source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	source.clear_mipmaps()
	var image := Image.create_empty(int(region.size.x) + margin * 2, int(region.size.y) + margin * 2, false, Image.FORMAT_RGBA8)
	image.blit_rect(source, Rect2i(region), Vector2i(margin, margin))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


# ------------------------------------------------------------------ light

## How the place she stands in falls on her. colour: overall light. sun, shade: the outline toward and away from the light.
## way: direction to the light. Without a call she keeps her plain ivory outline.
func light(colour: Color, sun: Color, shade: Color, way: Vector2) -> void:
	modulate = Color(colour, 1.0)
	for s in _edges:
		var local := way.rotated(-s.rotation) if _turn > 0.0 else (way * Vector2(-1, 1)).rotated(-s.rotation)
		s.set_instance_shader_parameter(&"sun_edge", sun)
		s.set_instance_shader_parameter(&"shade_edge", shade)
		s.set_instance_shader_parameter(&"sun_way", local)
	if not _scarf_lines.is_empty(): _scarf_lines[0].default_color = Color(shade.lerp(sun, 0.4), lerpf(shade.a, sun.a, 0.5)) / Color(0.91, 0.85, 0.72)


# ------------------------------------------------------------------ the frame

## action: &"" or &"climb" or &"interact". facing: +1 right, -1 left. wish: the direction being pressed, -1..1.
func advance(delta: float, velocity: Vector2, grounded: bool, facing: float, wish := 0.0, action := &"") -> void:
	if delta <= 0.0: return
	_time += delta
	_accel = lerpf(_accel, (velocity.x - _last_velocity.x) / delta, 1.0 - exp(-14.0 * delta))
	var forward := velocity.x * facing
	var speed := absf(velocity.x)

	# which states are wanted, and how quickly each may take over
	var skidding := grounded and speed > 60.0 and wish * velocity.x < 0.0
	var moving := smoothstep(4.0, 46.0, speed)
	var goal := {&"idle": 0.0, &"move": 0.0, &"air": 0.0, &"skid": 0.0, &"climb": 0.0, &"interact": 0.0, &"push": 0.0, &"glide": 0.0, &"swim": 0.0, &"ride": 0.0, &"sit": 0.0}
	if action == &"climb": goal[&"climb"] = 1.0
	elif action == &"swim": goal[&"swim"] = 1.0
	elif action == &"ride": goal[&"ride"] = 1.0
	elif action == &"sit": goal[&"sit"] = 1.0
	elif not grounded: goal[&"glide" if action == &"glide" else &"air"] = 1.0
	elif action == &"interact": goal[&"interact"] = 1.0
	elif action == &"push": goal[&"push"] = 1.0
	elif skidding: goal[&"skid"] = 1.0
	else:
		goal[&"move"] = moving
		goal[&"idle"] = 1.0 - moving
	var quick := 30.0 if not grounded else (28.0 if skidding else 24.0)
	if action == &"glide": quick = 20.0
	if action == &"swim" or _weights[&"swim"] > 0.05: quick = 13.0
	if action == &"climb" or _weights[&"climb"] > 0.05: quick = 15.0      # arms travel far here: give them time
	var total := 0.0
	for k: StringName in _weights:
		var w := _spring(Vector2(_weights[k], _rates.get(k, 0.0)), goal[k], quick * quick, quick * 2.0, delta)
		_weights[k] = clampf(w.x, 0.0, 1.0)
		_rates[k] = w.y
		total += _weights[k]

	# distance drives the walk, so feet cannot slip at any speed
	var before := phase
	if grounded: phase = fposmod(phase + forward * delta / _cycle_length(speed), 1.0)
	_climb_phase = fposmod(_climb_phase - velocity.y * delta / (CLIMB_REACH / CLIMB_DUTY * UNIT), 1.0) if action == &"climb" else _climb_phase
	# keep the reach where it was while it fades out; start again only from rest
	if action == &"interact": _interact_time += delta
	elif _weights[&"interact"] < 0.02: _interact_time = 0.0

	_pose.fill(0.0)
	for k: StringName in _weights:
		var w: float = _weights[k] / total
		if w < 0.002: continue
		var q: PackedFloat32Array
		match k:
			&"idle": q = _idle()
			&"move": q = _gait(speed)
			&"air": q = _air(velocity.y)
			&"skid": q = _skid()
			&"climb": q = _climb()
			&"push": q = _push(speed)
			&"glide": q = _glide(velocity)
			&"swim": q = _swim(velocity)
			&"ride": q = _ride(velocity)
			&"sit": q = _sit()
			_: q = _interact()
		for i in SIZE: _pose[i] += q[i] * w

	var look := 0.0
	if interest != Vector2.INF:
		var to := (interest - global_position - Vector2(0, -170)) * Vector2(_facing, 1.0)
		if to.x > 30.0: look = clampf(atan2(to.y, to.x), -0.42, 0.34) * (1.0 - 0.55 * _weights[&"move"]) * (1.0 - _weights[&"air"]) * (1.0 - _weights[&"climb"])
	_gaze = lerpf(_gaze, look, 1.0 - exp(-3.2 * delta))
	_show_feeling(delta, speed, grounded and action == &"")
	_since_landing += delta
	if _landing > 0.0 and _since_landing < 0.52:
		var out := _landing * smoothstep(0.0, 0.11, _since_landing) * (1.0 - smoothstep(0.15, 0.52, _since_landing))
		_pose[ARM_F] -= 0.95 * out
		_pose[FORE_F] -= 0.35 * out
		_pose[ARM_N] += 0.30 * out
		_pose[SPINE] += 0.20 * out
		_pose[HEAD] += 0.13 * out

	# a strike lies over whatever her legs are doing
	_strike_time += delta
	var blow := smoothstep(0.0, 0.04, _strike_time) * (1.0 - smoothstep(0.24, 0.40, _strike_time))
	if blow > 0.0:
		var q := _blow()
		for i: int in [ARM_N, FORE_N, STAFF_A, CARRY]: _pose[i] = lerpf(_pose[i], q[i], blow)
		_pose[SPINE] += q[SPINE] * blow
		_pose[HEAD] += q[HEAD] * blow
	_striking = blow > 0.2

	# weight: she is drawn out by speed through the air, hangs a little round at the top, and is pressed flat by the ground
	_press = maxf(0.0, _press - delta)
	var form := 0.0
	if _press > 0.0: form = -0.17
	elif not grounded and action == &"": form = clampf(absf(velocity.y) / 1150.0, 0.0, 1.0) * 0.105 - 0.028
	_squash = _spring(_squash, form, 520.0 if _press <= 0.0 else 3200.0, 21.0 if _press <= 0.0 else 90.0, delta)
	if action in [&"climb", &"swim", &"ride", &"glide"]: _squash = _spring(_squash, 0.0, 300.0, 30.0, delta)

	# springs: heavy things settle, light things whip
	_knees = _spring(_knees, 0.0, 260.0, 24.0, delta)
	_lean = _spring(_lean, clampf(_accel * facing * 0.00011, -0.20, 0.20), 120.0, 18.0, delta)
	var gust := 0.03 * sin(_time * 1.3)
	_bun = _spring(_bun, clampf(forward * 0.0005 - velocity.y * 0.0002 + _accel * facing * 0.00006, -0.3, 0.34) + gust, 190.0, 9.0, delta)
	_basket = _spring(_basket, clampf(_accel * facing * 0.00005 + velocity.y * 0.00010, -0.11, 0.13), 150.0, 11.0, delta)
	_sway = _spring(_sway, clampf(-forward * 0.085 - _accel * facing * 0.010, -52.0, 34.0) + sin(phase * TAU * 2.0) * 7.0 * _weights[&"move"], 130.0, 12.0, delta)
	_lift = _spring(_lift, clampf(forward * 0.11 + maxf(0.0, velocity.y) * 0.085 - maxf(0.0, -velocity.y) * 0.03, -16.0, 74.0), 110.0, 13.0, delta)

	# in water her whole body turns the way she swims, about its middle
	var turn := 0.0
	if action == &"swim":
		turn = angle_difference(0.0, velocity.angle() + PI * 0.5) * smoothstep(40.0, 190.0, velocity.length()) if velocity.length() > 1.0 else 0.0
		turn = clampf(turn, -2.5, 2.5) + 0.10 * facing
	_roll = lerp_angle(_roll, turn, 1.0 - exp(-(6.0 if action == &"swim" else 11.0) * delta))
	rotation = _roll
	var shift := Vector2(0, -98) - Vector2(0, -98).rotated(_roll)
	position += shift - _shift
	_shift = shift

	_facing = signf(facing) if facing != 0.0 else _facing
	_turn = move_toward(_turn, _facing, delta / 0.11)           # a paper turn: narrows, flips, opens
	_expression(delta, velocity, grounded, action, speed)
	_apply(delta)
	_steps(before, grounded and _weights[&"move"] > 0.5, speed)
	_last_velocity = velocity


## Called by the character on touchdown. impact: downward speed in world px/s.
func land(impact: float) -> void:
	_squash.y -= clampf(impact, 0.0, 1150.0) * 0.0052
	_landing = clampf((impact - 380.0) / 700.0, 0.0, 1.0)
	_since_landing = 0.0
	_knees.y += impact * 2.7
	phase = 0.52                                                   # come down on the leading (far) foot, then run on
	_bun.y -= impact * 0.006
	_basket.y += impact * 0.003


## Called as she decides to jump: a quick sink into the knees.
func gather() -> void:
	_press = 0.05
	_knees.y += 900.0


## Called as her feet leave the ground: she shoots up long.
func leave_ground() -> void:
	_press = 0.0
	_squash.y += 3.6
	_knees.y -= 700.0
	_bun.y += 3.0


## Feelings lie over every pose, stronger when she stands still.
func _show_feeling(delta: float, speed: float, on_foot: bool) -> void:
	for k: StringName in _feel: _feel[k] = move_toward(_feel[k], 1.0 if k == feeling else 0.0, delta * 3.0)
	var calm := 1.0 - smoothstep(20.0, 200.0, speed)
	_still = _still + delta if on_foot and speed < 6.0 and feeling == &"" else 0.0
	if not on_foot: return
	var f: float = _feel[&"afraid"]
	if f > 0.0:                                                     # shoulders up, back rounded, glancing over her shoulder
		_pose[DROP] += (30.0 + 3.0 * sin(_time * 17.0)) * f
		_pose[SPINE] += (0.21 - 0.09 * (1.0 - calm)) * f
		_pose[HEAD] += (-0.10 - 0.26 * smoothstep(0.55, 0.9, sin(_time * 2.1))) * f
		_pose[ARM_F] = lerpf(_pose[ARM_F], 0.62, 0.7 * f * calm)
		_pose[FORE_F] = lerpf(_pose[FORE_F], -1.35, 0.7 * f * calm)
	f = _feel[&"tired"]
	if f > 0.0:                                                     # heavy breath, hanging head
		var breath := sin(_time * 4.4)
		_pose[DROP] += (15.0 + 6.0 * breath) * f
		_pose[SPINE] += (0.29 + 0.055 * breath) * f
		_pose[HEAD] += (0.24 - 0.05 * breath) * f * (0.4 + 0.6 * calm)
		_pose[ARM_F] += 0.12 * f
	f = _feel[&"joyful"]
	if f > 0.0:                                                     # up on her toes, chin high
		var hop := absf(sin(_time * 6.2))
		_pose[DROP] -= 17.0 * hop * f * calm
		_pose[SPINE] -= 0.09 * f
		_pose[HEAD] -= (0.13 + 0.05 * sin(_time * 6.2)) * f
		_pose[ARM_F] -= (0.35 + 0.35 * hop) * f * calm
	f = _feel[&"wonder"]
	if f > 0.0:                                                     # leaning back to look up
		_pose[SPINE] -= 0.10 * f * calm
		_pose[HEAD] -= (0.27 + 0.03 * sin(_time * 0.9)) * f
		_pose[ARM_F] += 0.10 * f
	f = _feel[&"cold"]
	if f > 0.0:                                                     # hugging herself, shivering
		_pose[SPINE] += (0.20 + 0.010 * sin(_time * 46.0)) * f
		_pose[ARM_F] = lerpf(_pose[ARM_F], 0.75, f * calm)
		_pose[FORE_F] = lerpf(_pose[FORE_F], -1.75 + 0.03 * sin(_time * 46.0), f * calm)
		_pose[HEAD] += 0.07 * f
	# left alone, she finds something to do
	if _still < 5.0: return
	var t := fmod(_still - 5.0, 15.0)
	if t < 3.2:                                                     # a long look around
		var w := smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(2.6, 3.2, t))
		_pose[HEAD] += sin(t * 2.4) * 0.24 * w
		_pose[NECK] -= 0.05 * w
	elif t > 6.0 and t < 8.8:                                       # a stretch, both arms, up on her toes
		var w := smoothstep(6.0, 6.7, t) * (1.0 - smoothstep(8.0, 8.8, t))
		_pose[SPINE] -= 0.15 * w
		_pose[HEAD] -= 0.20 * w
		_pose[DROP] -= 9.0 * w
		_pose[ARM_F] = lerpf(_pose[ARM_F], -2.75, w)
		_pose[FORE_F] = lerpf(_pose[FORE_F], -0.35, w)
	elif t > 11.0 and t < 12.4:                                     # the staff goes once round in her hand
		var w := smoothstep(11.0, 11.2, t) * (1.0 - smoothstep(12.2, 12.4, t))
		_pose[CARRY] = maxf(_pose[CARRY], w)
		_pose[STAFF_A] = lerpf(_pose[STAFF_A], smoothstep(11.1, 12.3, t) * TAU, w)
		_pose[ARM_N] = lerpf(_pose[ARM_N], -0.55, w)


func _spring(s: Vector2, target: float, stiffness: float, damping: float, delta: float) -> Vector2:
	var steps := ceili(delta / 0.009)
	var h := delta / steps
	for i in steps:
		s.y += ((target - s.x) * stiffness - s.y * damping) * h
		s.x += s.y * h
	return s


# ------------------------------------------------------------------ states

func _run_amount(speed: float) -> float:
	return smoothstep(walk_speed * 1.2, run_speed * 0.74, speed)


func _duty(speed: float) -> float:
	return lerpf(0.62, 0.34, _run_amount(speed))


## Ground covered by one planted foot (drawing px). Short steps when slow, long when fast.
func _stance(speed: float) -> float:
	return lerpf(lerpf(120.0, 300.0, smoothstep(0.0, walk_speed, speed)), 400.0, _run_amount(speed))


func _cycle_length(speed: float) -> float:
	return _stance(speed) / _duty(speed) * UNIT


## Ankle (relative to the pelvis line and the ground) and foot angle for one foot at phase p.
func _foot(p: float, duty: float, stance: float, lift: float, strike: float, push: float) -> Vector3:
	if p < duty: return _planted(p / duty, stance, strike, push)
	var v := (p - duty) / (1.0 - duty)
	var a := _planted(1.0, stance, strike, push)
	var b := _planted(0.0, stance, strike, push)
	# leave and arrive at the speed of the ground, so contact is soft
	var m := -stance * (1.0 - duty) / duty * 0.55
	var v2 := v * v
	var v3 := v2 * v
	var x := (2.0 * v3 - 3.0 * v2 + 1.0) * a.x + (v3 - 2.0 * v2 + v) * m + (3.0 * v2 - 2.0 * v3) * b.x + (v3 - v2) * m
	var y := lerpf(a.y, b.y, smoothstep(0.0, 1.0, v)) - lift * sin(PI * pow(v, 0.78))
	return Vector3(x, y, lerpf(push + 0.25 * sin(PI * minf(1.0, v * 2.2)), strike, smoothstep(0.15, 0.95, v)))


func _planted(u: float, stance: float, strike: float, push: float) -> Vector3:
	var x := stance * (0.5 - u)
	var angle := strike * (1.0 - smoothstep(0.0, 0.22, u)) + push * pow(clampf((u - 0.52) / 0.48, 0.0, 1.0), 1.7)
	# toes up: roll over the heel. heel up: roll over the ball of the foot.
	if angle < 0.0:
		var h := Vector2(x - HEEL, 0.0) + Vector2(HEEL, -SOLE).rotated(angle)
		return Vector3(h.x, h.y, angle)
	var b := Vector2(x + BALL, 0.0) + Vector2(-BALL, -SOLE).rotated(angle)
	return Vector3(b.x, b.y, angle)


func _blank() -> PackedFloat32Array:
	var q := PackedFloat32Array()
	q.resize(SIZE)
	return q


func _idle() -> PackedFloat32Array:
	var q := _blank()
	var breath := sin(_time * 1.9)
	var weight := sin(_time * 0.41)
	q[DROP] = 5.0 + breath * 2.5 + weight * 1.5
	q[SHIFT] = weight * 7.0
	q[SPINE] = 0.014 + breath * 0.011 + weight * 0.012
	q[NECK] = -breath * 0.007
	q[HEAD] = -0.02 + sin(_time * 0.63) * 0.035 + maxf(0.0, sin(_time * 0.27)) * -0.05
	q[ARM_N] = 0.02 - breath * 0.012
	q[ARM_F] = 0.05 + breath * 0.02
	q[FORE_F] = -0.05 - breath * 0.02
	q[FOOT_NX] = STAND_N
	q[FOOT_FX] = STAND_F
	q[FOOT_NY] = -SOLE
	q[FOOT_FY] = -SOLE
	q[STAFF_X] = TIP.x - FOOT.x - 34.0          # leaning a little forward: the knob stays clear of her face
	return q


func _gait(speed: float) -> PackedFloat32Array:
	var q := _blank()
	var r := _run_amount(speed)
	var go := smoothstep(0.0, walk_speed, speed)
	var duty := _duty(speed)
	var stance := _stance(speed)
	var lift := lerpf(lerpf(14.0, 26.0, go), 190.0, r)
	var strike := lerpf(-0.30 * go, -0.10, r)
	var push := lerpf(0.75 * go, 1.05, r)
	var centre := lerpf(4.0, -34.0, r)                             # runners land closer under the body
	var near := _foot(phase, duty, stance, lift, strike, push)
	var far := _foot(fposmod(phase + 0.5, 1.0), duty, stance, lift, strike, push)
	q[FOOT_NX] = near.x + centre - 8.0
	q[FOOT_NY] = near.y
	q[FOOT_NA] = near.z
	q[FOOT_FX] = far.x + centre + 10.0
	q[FOOT_FY] = far.y
	q[FOOT_FA] = far.z
	# body height: a walk vaults over the standing leg; a run sinks into it, then flies
	var step := phase * TAU * 2.0
	var walk_bob := 11.0 * go * cos(step - duty * TAU * 0.10)
	var run_bob := 31.0 * cos(step - duty * TAU)
	q[DROP] = lerpf(6.0 + 11.0 * go, 52.0, r) + 14.0 * sin(PI * r) + lerpf(walk_bob, run_bob, r)
	var swing := cos(phase * TAU)                                  # +1: near leg forward
	q[SPINE] = lerpf(0.045 * go, 0.25, r) + sin(step) * lerpf(0.012, 0.03, r)
	q[NECK] = lerpf(0.0, -0.07, r)
	q[HEAD] = lerpf(-0.03, -0.14, r) - sin(step) * lerpf(0.010, 0.026, r)
	q[ARM_N] = lerpf(0.10 * swing * go, -0.06 + 0.13 * swing, r)
	q[FORE_N] = lerpf(0.05 * swing * go, 0.04 + 0.05 * sin(step), r)
	q[ARM_F] = lerpf(0.06 - 0.42 * swing * go, -0.02 - 0.68 * swing, r)
	q[FORE_F] = lerpf(-0.16 - 0.12 * swing * go, -1.10 + 0.16 * swing, r)
	# the staff walks too: planted for half the cycle, in step with the far leg
	var sp := fposmod(phase + 0.5, 1.0)
	var reach := stance / duty * 0.52                           # exactly the ground covered while it stands
	if sp < 0.52: q[STAFF_X] = 214.0 + reach * (0.12 - sp / 0.52)
	else:
		var v := (sp - 0.52) / 0.48
		q[STAFF_X] = 220.0 + reach * lerpf(-0.88, 0.12, smoothstep(0.0, 1.0, v))
		q[STAFF_Y] = -52.0 * go * sin(PI * v)
	q[CARRY] = smoothstep(0.05, 0.6, r)
	q[STAFF_A] = 1.30 + 0.05 * sin(step + 0.6)
	return q


func _air(vy: float) -> PackedFloat32Array:
	var q := _blank()
	var rise := smoothstep(120.0, -420.0, vy)                      # 1 going up, 0 coming down
	var down := smoothstep(80.0, 620.0, vy)
	q[AIR] = 1.0
	q[SPINE] = lerpf(0.05, 0.12, rise) + 0.05 * down
	q[NECK] = -0.05
	q[HEAD] = lerpf(0.06, -0.17, rise)
	q[FOOT_NX] = lerpf(-120.0, -196.0, rise) + 90.0 * down
	q[FOOT_NY] = lerpf(-150.0, -150.0, rise) + 66.0 * down
	q[FOOT_NA] = lerpf(0.60, 1.05, rise) - 0.35 * down
	q[FOOT_FX] = lerpf(120.0, 118.0, rise) - 20.0 * down
	q[FOOT_FY] = lerpf(-215.0, -292.0, rise) + 120.0 * down
	q[FOOT_FA] = lerpf(0.10, 0.42, rise) - 0.15 * down
	q[ARM_N] = lerpf(-0.45, -0.82, rise)
	q[FORE_N] = -0.18
	q[ARM_F] = lerpf(0.75, 1.02, rise) + 0.5 * down
	q[FORE_F] = -0.55
	q[CARRY] = 1.0
	q[STAFF_A] = lerpf(1.18, 0.98, rise)
	return q


func _skid() -> PackedFloat32Array:
	var q := _blank()
	q[DROP] = 74.0
	q[SHIFT] = -46.0
	q[SPINE] = -0.24
	q[HEAD] = 0.16
	q[FOOT_NX] = -20.0
	q[FOOT_NY] = -SOLE - 12.0
	q[FOOT_NA] = 0.25
	q[FOOT_FX] = 178.0
	q[FOOT_FY] = -SOLE - 10.0
	q[FOOT_FA] = -0.34
	q[ARM_N] = -0.18
	q[ARM_F] = 0.9
	q[FORE_F] = -0.5
	q[STAFF_A] = 0.55
	q[CARRY] = 1.0
	return q


const CLIMB_REACH := 250.0
const CLIMB_DUTY := 0.56
const VINE_AHEAD := 178.0                     # the vine hangs this far in front of the body line (drawing px)

func _climb() -> PackedFloat32Array:
	var q := _blank()
	q[AIR] = 1.0
	q[DROP] = 0.0
	q[SPINE] = -0.03 + 0.03 * sin(_climb_phase * TAU * 2.0)
	q[HEAD] = -0.16
	# each hand holds one place on the vine while the body rises past it, then reaches up
	var n := _hold(_climb_phase)
	var f := _hold(fposmod(_climb_phase + 0.5, 1.0))
	var a := _arm_angles(Vector2(FOOT.x + VINE_AHEAD - n.x * 46.0, 450.0 + n.y), true, q[SPINE])
	var b := _arm_angles(Vector2(FOOT.x + VINE_AHEAD - f.x * 46.0, 450.0 + f.y), false, q[SPINE])
	q[ARM_N] = a.x
	q[FORE_N] = a.y
	q[ARM_F] = b.x
	q[FORE_F] = b.y
	# feet grip opposite the hands
	q[FOOT_NX] = VINE_AHEAD - 72.0 - f.x * 40.0
	q[FOOT_NY] = -190.0 + f.y * 0.62
	q[FOOT_NA] = 0.10
	q[FOOT_FX] = VINE_AHEAD - 52.0 - n.x * 40.0
	q[FOOT_FY] = -190.0 + n.y * 0.62
	q[FOOT_FA] = 0.05
	q[CARRY] = 1.0
	return q


## x: how far the hand is off the vine (0 gripping). y: height, sliding down past the body while it holds.
func _hold(p: float) -> Vector2:
	if p < CLIMB_DUTY: return Vector2(0.0, CLIMB_REACH * (p / CLIMB_DUTY - 0.5))
	var v := (p - CLIMB_DUTY) / (1.0 - CLIMB_DUTY)
	return Vector2(sin(PI * v), CLIMB_REACH * lerpf(0.5, -0.5, smoothstep(0.0, 1.0, v)))


## Leaning into something heavy: short driving steps, both palms flat ahead, head down.
func _push(speed: float) -> PackedFloat32Array:
	var q := _gait(speed)
	q[DROP] += 30.0
	q[SHIFT] = -64.0
	q[SPINE] = 0.42 + 0.03 * sin(phase * TAU * 2.0)
	q[NECK] = -0.06
	q[HEAD] = -0.16
	q[FOOT_NX] -= 78.0
	q[FOOT_FX] -= 78.0
	var a := _arm_angles(Vector2(FOOT.x + 168.0, 720.0), true, q[SPINE])
	var b := _arm_angles(Vector2(FOOT.x + 176.0, 660.0), false, q[SPINE])
	q[ARM_N] = a.x
	q[FORE_N] = a.y
	q[ARM_F] = b.x
	q[FORE_F] = b.y
	q[CARRY] = 1.0
	return q


const CORNER_FRONT := Vector2(176.0, 356.0)   # where her fists hold the open scarf: x from the body line, y in the drawing
const CORNER_BACK := Vector2(-150.0, 340.0)

## Hanging under the open scarf: both arms up, legs trailing and swinging with the speed.
func _glide(v: Vector2) -> PackedFloat32Array:
	var q := _blank()
	var lean := clampf(absf(v.x) / 470.0, 0.0, 1.0)
	var swing := sin(_time * 3.1)
	q[AIR] = 1.0
	q[SPINE] = 0.05 + 0.12 * lean + 0.025 * swing
	q[NECK] = -0.04
	q[HEAD] = -0.10 - 0.06 * lean
	var a := _arm_angles(Vector2(FOOT.x + CORNER_BACK.x, CORNER_BACK.y + 6.0 * swing), true, q[SPINE])
	var b := _arm_angles(Vector2(FOOT.x + CORNER_FRONT.x, CORNER_FRONT.y - 6.0 * swing), false, q[SPINE])
	q[ARM_N] = a.x
	q[FORE_N] = a.y
	q[ARM_F] = b.x
	q[FORE_F] = b.y
	q[FOOT_NX] = -70.0 - 130.0 * lean + 22.0 * swing
	q[FOOT_NY] = -92.0 - 34.0 * lean
	q[FOOT_NA] = 0.75
	q[FOOT_FX] = 20.0 - 96.0 * lean - 26.0 * swing
	q[FOOT_FY] = -140.0 - 30.0 * lean
	q[FOOT_FA] = 0.55
	q[CARRY] = 1.0
	return q


func strike(kind: int) -> void:
	_strike_kind = kind
	_strike_time = 0.0


## The staff's head: down and forward, back up again, then once all the way round.
func _blow() -> PackedFloat32Array:
	var q := _blank()
	var t := smoothstep(0.03, 0.17, _strike_time)
	match _strike_kind:
		0:
			q[STAFF_A] = lerpf(-0.9, 2.05, t)
			q[ARM_N] = lerpf(-2.5, -0.95, t)
			q[SPINE] = lerpf(-0.16, 0.24, t)
		1:
			q[STAFF_A] = lerpf(2.2, -0.55, t)
			q[ARM_N] = lerpf(-0.7, -2.1, t)
			q[SPINE] = lerpf(0.22, -0.10, t)
		_:
			q[STAFF_A] = lerpf(-0.9, TAU + 1.5, smoothstep(0.0, 0.24, _strike_time))
			q[ARM_N] = lerpf(-1.9, -1.4, t)
			q[SPINE] = lerpf(-0.12, 0.20, t)
	q[FORE_N] = -0.12
	q[HEAD] = -q[SPINE] * 0.6
	q[CARRY] = 1.0
	return q


## On the deer's back: knees gripping, leaning into the wind, staff ready, one hand at its neck.
func _ride(v: Vector2) -> PackedFloat32Array:
	var q := _blank()
	var beat := sin(_time * 14.5)
	var air := clampf(v.y / 900.0, -1.0, 1.0)
	q[AIR] = 1.0
	q[DROP] = 150.0 + 13.0 * beat
	q[SPINE] = 0.30 + 0.05 * beat - 0.16 * air
	q[NECK] = -0.12
	q[HEAD] = -0.16 - 0.04 * beat
	q[FOOT_NX] = 92.0
	q[FOOT_NY] = -178.0
	q[FOOT_NA] = 0.25
	q[FOOT_FX] = 128.0
	q[FOOT_FY] = -196.0
	q[FOOT_FA] = 0.20
	var a := _arm_angles(Vector2(FOOT.x + 236.0, 846.0 + 10.0 * beat), false, q[SPINE])
	q[ARM_F] = a.x
	q[FORE_F] = a.y
	q[ARM_N] = -0.35 + 0.05 * beat
	q[FORE_N] = -0.25
	q[CARRY] = 1.0
	q[STAFF_A] = 1.12 + 0.05 * beat
	return q


## On the edge of something high: legs hanging, one swinging a little, the staff across her knees, looking out.
func _sit() -> PackedFloat32Array:
	var q := _blank()
	var breath := sin(_time * 1.5)
	var swing := sin(_time * 1.1)
	q[AIR] = 1.0
	q[DROP] = 150.0 + 3.0 * breath
	q[SPINE] = 0.05 + 0.012 * breath
	q[NECK] = -0.03
	q[HEAD] = -0.05 - 0.01 * breath
	q[FOOT_NX] = 118.0 + 22.0 * swing
	q[FOOT_NY] = -96.0
	q[FOOT_NA] = 0.30 + 0.10 * swing
	q[FOOT_FX] = 140.0 - 14.0 * swing
	q[FOOT_FY] = -112.0
	q[FOOT_FA] = 0.26
	q[ARM_F] = -0.42
	q[FORE_F] = -0.62
	q[ARM_N] = -0.30
	q[FORE_N] = -0.75
	return q


## Swimming: long pulls of the arms, a loose flutter of the legs; treading water when she is still.
func _swim(v: Vector2) -> PackedFloat32Array:
	var q := _blank()
	var go := smoothstep(30.0, 230.0, v.length())
	_stroke += get_physics_process_delta_time() * lerpf(0.55, 1.35, go)
	var pull := _stroke * TAU
	q[AIR] = 1.0
	q[SPINE] = 0.06 + 0.05 * sin(pull)
	q[NECK] = lerpf(0.0, -0.12, go)
	q[HEAD] = lerpf(-0.04, -0.34, go)
	for near: bool in [true, false]:
		var shoulder: Vector2 = _joints[&"arm_near" if near else &"arm_far"]
		var a := pull + (0.0 if near else PI)
		var crawl := shoulder + Vector2(95.0 + 120.0 * sin(a), -60.0 - 215.0 * cos(a))
		var tread := shoulder + Vector2(150.0 + 60.0 * sin(a), 150.0 + 46.0 * cos(a))
		var s := _arm_angles(tread.lerp(crawl, go), near, q[SPINE])
		q[ARM_N if near else ARM_F] = s.x
		q[FORE_N if near else FORE_F] = s.y
	var kick := sin(pull * lerpf(1.0, 2.6, go))
	q[FOOT_NX] = -34.0 + 72.0 * kick
	q[FOOT_FX] = -10.0 - 72.0 * kick
	q[FOOT_NY] = -92.0 - 26.0 * absf(kick)
	q[FOOT_FY] = -104.0 - 20.0 * absf(kick)
	q[FOOT_NA] = 0.85
	q[FOOT_FA] = 0.85
	q[CARRY] = 1.0
	return q


func _interact() -> PackedFloat32Array:
	var q := _idle()
	var t := _interact_time
	var gather := smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(0.16, 0.36, t))      # a small draw back before reaching
	var reach := smoothstep(0.14, 0.44, t)
	q[DROP] += 46.0 * reach + 10.0 * gather
	q[SHIFT] += 34.0 * reach - 14.0 * gather
	q[SPINE] += 0.21 * reach - 0.06 * gather
	q[HEAD] += -0.10 * reach
	var touch := sin(_time * 5.0) * 5.0 * reach
	var spot := Vector2(FOOT.x + 330.0 + touch, 690.0 + touch)
	var a := _arm_angles(spot, false, q[SPINE])
	q[ARM_F] = lerpf(q[ARM_F] + 0.35 * gather, a.x, reach)
	q[FORE_F] = lerpf(q[FORE_F] - 0.3 * gather, a.y, reach)
	return q


# ------------------------------------------------------------------ solving

static func _about(pivot: Vector2, angle: float) -> Transform2D:
	return Transform2D(angle, pivot - pivot.rotated(angle))


## Angles that bring a hand to a point given in unleaned body space.
func _arm_angles(point: Vector2, near: bool, spine: float) -> Vector2:
	var shoulder: Vector2 = _joints[&"arm_near" if near else &"arm_far"]
	var elbow: Vector2 = _joints[&"forearm_near" if near else &"forearm_far"]
	var hand := GRIP if near else Vector2(738.0, 966.0)
	var local := _about(_joints[&"spine"], spine).affine_inverse() * point
	var s := _bend(shoulder, elbow, hand, local, 1.0)
	return Vector2(s.x, s.y - s.x)


## Two-bone reach. Returns the turn of the upper and lower bone from the bind pose. side: which way the middle joint bends.
func _bend(root: Vector2, mid: Vector2, end: Vector2, target: Vector2, side: float) -> Vector2:
	var a := root.distance_to(mid)
	var b := mid.distance_to(end)
	var to := target - root
	var d := clampf(to.length(), absf(a - b) + 1.0, a + b - 0.5)
	var spread := acos(clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)) * side
	var upper := to.angle() + spread
	var knee := root + Vector2(a, 0.0).rotated(upper)
	var tip := root + to.normalized() * d
	return Vector2(angle_difference((mid - root).angle(), upper), angle_difference((end - mid).angle(), (tip - knee).angle()))


func _apply(delta: float) -> void:
	var q := _pose
	var form := clampf(_squash.x, -0.27, 0.22)
	scale = Vector2(UNIT * (_turn if absf(_turn) > 0.12 else 0.12 * _facing) * (1.0 - form * 0.72), UNIT * (1.0 + form))
	var air := q[AIR]
	# slopes: each foot finds its own ground, and the hips come down to the lower one
	var gn := _ground_offset(q[FOOT_NX]) * (1.0 - air)
	var gf := _ground_offset(q[FOOT_FX]) * (1.0 - air)
	var drop := q[DROP] + clampf(_knees.x, -40.0, 170.0) + maxf(0.0, maxf(gn, gf)) * 0.7
	var hips := Transform2D(0.0, Vector2(q[SHIFT], drop))
	var m := {}
	m[&"root"] = hips
	var chest: float = 1.0 + (0.010 + 0.010 * _feel[&"tired"]) * sin(_time * (1.9 + 2.5 * _feel[&"tired"])) * (1.0 - _weights[&"move"] * 0.6)
	m[&"spine"] = hips * _about(_joints[&"spine"], q[SPINE] + _lean.x) * Transform2D(0.0, Vector2(1.0, chest), 0.0, Vector2(0.0, _joints[&"spine"].y * (1.0 - chest)))
	m[&"skirt"] = hips * _about(_joints[&"skirt"], (q[SPINE] + _lean.x) * 0.35)
	m[&"neck"] = m[&"spine"] * _about(_joints[&"neck"], q[NECK] - _lean.x * 0.4)
	m[&"head"] = m[&"neck"] * _about(_joints[&"head"], q[HEAD] - _lean.x * 0.4 + _gaze)
	m[&"bun"] = m[&"head"] * _about(_joints[&"bun"], _bun.x)
	m[&"basket"] = m[&"spine"] * _about(_joints[&"basket"], _basket.x)
	m[&"arm_near"] = m[&"spine"] * _about(_joints[&"arm_near"], q[ARM_N])
	m[&"forearm_near"] = m[&"arm_near"] * _about(_joints[&"forearm_near"], q[FORE_N])
	m[&"arm_far"] = m[&"spine"] * _about(_joints[&"arm_far"], q[ARM_F])
	m[&"forearm_far"] = m[&"arm_far"] * _about(_joints[&"forearm_far"], q[FORE_F])
	_leg(m, hips, true, Vector2(FOOT.x + q[FOOT_NX], FOOT.y + q[FOOT_NY] + gn + air * (drop - LONG)), q[FOOT_NA], q[FOOT_NX], air)
	_leg(m, hips, false, Vector2(FOOT.x + q[FOOT_FX], FOOT.y + q[FOOT_FY] + gf + air * (drop - LONG)), q[FOOT_FA], q[FOOT_FX], air)
	m[&"staff"] = _staff(m[&"forearm_near"] * GRIP, q)
	# stowed: slung through the straps, head up over the far shoulder
	var stow: Transform2D = m[&"basket"] * Transform2D(-0.42, Vector2(520.0, 720.0) - GRIP.rotated(-0.42))
	var climbing: bool = _weights[&"climb"] + _weights[&"push"] + _weights[&"glide"] + _weights[&"swim"] > 0.5 and not _striking      # both hands busy: the staff rides on her back
	for s in _stowed: s.visible = climbing
	for s in _held: s.visible = not climbing

	var origin := Transform2D(0.0, -FOOT)
	for s: Dictionary in _sprites:
		var j: Transform2D = stow if s.stowed else m[_PART_JOINT.get(s.name, s.name)]
		(s.node as Sprite2D).transform = origin * j * Transform2D(0.0, Vector2(s.scale, s.scale), 0.0, s.at)
	_skirt_material.set_shader_parameter(&"sway", _sway.x / 3.0)
	_skirt_material.set_shader_parameter(&"lift", _lift.x / 3.0)
	_simulate_scarf(delta, global_transform * origin * (m[&"spine"] * NAPE), global_transform * origin * (m[&"spine"] * (NAPE + Vector2(-60.0, 6.0))))


const _PART_JOINT := {&"torso": &"spine", &"wrap": &"spine"}


func _leg(m: Dictionary, hips: Transform2D, near: bool, ankle: Vector2, angle: float, foot_x: float, air: float) -> void:
	var hip := HIP_N if near else HIP_F
	var knee := KNEE_N if near else KNEE_F
	var rest := ANKLE_N if near else ANKLE_F
	var at := hips * hip
	var reach := hip.distance_to(knee) + knee.distance_to(rest) - 1.0
	if at.distance_to(ankle) > reach:                              # leg too short: go up on the toes rather than float
		ankle = at + (ankle - at).normalized() * reach
	var s := _bend(at, at + (knee - hip), at + (rest - hip), ankle, -1.0)
	var knee_now := at + (knee - hip).rotated(s.x)
	var slope := _ground_slope(foot_x) * (1.0 - air) * (1.0 - clampf(absf(angle) * 1.5, 0.0, 1.0))
	var tag := "near" if near else "far"
	m[StringName("thigh_" + tag)] = Transform2D(s.x, at - hip.rotated(s.x))
	m[StringName("shin_" + tag)] = Transform2D(s.y, knee_now - knee.rotated(s.y))
	m[StringName("foot_" + tag)] = Transform2D(angle + slope, ankle - rest.rotated(angle + slope))
	var pivot := Vector2(BALL if angle > 0.0 else -HEEL, SOLE).rotated(angle + slope)
	foot_world[0 if near else 1] = global_transform * (ankle + pivot - FOOT)


func _staff(hand: Vector2, q: PackedFloat32Array) -> Transform2D:
	var tip := Vector2(FOOT.x + q[STAFF_X], FOOT.y - 4.0 + q[STAFF_Y] + _ground_offset(q[STAFF_X]) * (1.0 - q[AIR]))
	var reach := tip - hand
	var rest := TIP - GRIP
	var angle := lerp_angle(angle_difference(rest.angle(), reach.angle()), q[STAFF_A], q[CARRY])
	# the staff slides a little through the fist so its tip can stand exactly on the ground
	var slide := (clampf(reach.length() - rest.length(), -120.0, 90.0)) * (1.0 - q[CARRY])
	return Transform2D(angle, hand - (GRIP - rest.normalized() * slide).rotated(angle))


func _ground_offset(local_x: float) -> float:
	if not ground_height.is_valid(): return 0.0
	var x := global_position.x + local_x * UNIT * _facing
	return clampf((float(ground_height.call(x)) - global_position.y) / UNIT, -90.0, 90.0)


func _ground_slope(local_x: float) -> float:
	if not ground_height.is_valid(): return 0.0
	var x := global_position.x + local_x * UNIT * _facing
	return atan2(float(ground_height.call(x + 8.0)) - float(ground_height.call(x - 8.0)), 16.0) * _facing


# ------------------------------------------------------------------ cloth, face, steps

func reset_cloth() -> void:
	_scarf.resize(LINKS)
	_scarf_old.resize(LINKS)
	var nape := global_position + Vector2(-12.0 * _facing, -142.0)
	for i in LINKS:
		_scarf[i] = nape + Vector2(-LINK * i * 0.9 * _facing, LINK * i * 0.35)
		_scarf_old[i] = _scarf[i]


func _simulate_scarf(delta: float, anchor: Vector2, lead: Vector2) -> void:
	if _scarf[0].distance_to(anchor) > 220.0: reset_cloth()        # teleported
	var steps := maxi(1, roundi(delta * 120.0))
	var h := delta / steps
	var from := _scarf[0]
	var rush := _last_velocity.length()
	_flutter += delta * (2.3 + rush * 0.022)                        # faster air, quicker ripples
	for k in steps:
		var a := from.lerp(anchor, float(k + 1) / steps)
		for i in range(1, LINKS):
			var p := _scarf[i]
			var v := (p - _scarf_old[i]) / h
			var u := float(i) / (LINKS - 1)
			# a light breeze keeps it alive; thicker air at speed makes it stream behind her
			var wind := Vector2(-_facing * (120.0 + 60.0 * sin(_time * 1.7 - u * 3.0)), -90.0 * u + (80.0 + rush * 0.8) * sin(_flutter - u * 5.0)) * (0.1 + 1.5 * u * u)
			v += (Vector2(0.0, 520.0) + (wind - v) * 3.6) * h
			_scarf_old[i] = p
			_scarf[i] = p + v * h
		_scarf[0] = a
		_scarf_old[0] = a
		for n in 10:
			_scarf[1] = _scarf[1].lerp(a + (lead - a).normalized() * LINK, 0.12)       # it leaves the neck backwards
			for i in LINKS - 1:
				var d := _scarf[i + 1] - _scarf[i]
				var length := maxf(0.001, d.length())
				var fix := d * (1.0 - LINK / length)
				if i == 0: _scarf[1] -= fix
				else:
					_scarf[i] += fix * 0.5
					_scarf[i + 1] -= fix * 0.5
		for i in range(1, LINKS - 1):                                    # cloth has body: resist only sharp folds
			_scarf[i] = _scarf[i].lerp((_scarf[i - 1] + _scarf[i + 1]) * 0.5, 0.05)
	var back := global_transform.affine_inverse()
	var points := PackedVector2Array()
	for i in LINKS - 1:                                             # smooth curve through the chain
		var p0 := _scarf[maxi(0, i - 1)]
		var p3 := _scarf[mini(LINKS - 1, i + 2)]
		for s in 3: points.append(back * _scarf[i].cubic_interpolate(_scarf[i + 1], p0, p3, s / 3.0))
	points.append(back * _scarf[LINKS - 1])
	# gliding: the same scarf, grown, held overhead by its two ends
	var open: float = _weights[&"glide"]
	if open > 0.01:
		var from_hand := CORNER_BACK + Vector2(-26.0, -FOOT.y)
		var to_hand := CORNER_FRONT + Vector2(26.0, -FOOT.y)
		for i in points.size():
			var u := float(i) / (points.size() - 1)
			var t := PI * u
			var arch := from_hand.lerp(to_hand, u) + Vector2(-cos(t) * 150.0 * sin(t) - cos(t) * 90.0, -sin(t) * (430.0 + 14.0 * sin(_time * 9.0 + u * 5.0)))
			points[i] = points[i].lerp(arch, smoothstep(0.0, 1.0, open))
	for line in _scarf_lines:
		if not line.has_meta(&"width"): line.set_meta(&"width", line.width)
		line.width = float(line.get_meta(&"width")) * (1.0 + 0.9 * open)
		line.points = points


func _expression(delta: float, velocity: Vector2, grounded: bool, action: StringName, speed: float) -> void:
	var want := &"neutral"
	if action == &"climb" or (action == &"swim" and speed > 60.0): want = &"determined"
	elif action == &"push": want = &"effort"
	elif action == &"interact": want = &"curious"
	elif not grounded: want = &"worried" if velocity.y > 620.0 or feeling == &"afraid" else (&"joyful" if velocity.y < -500.0 or feeling == &"joyful" else &"curious")
	elif _knees.x > 60.0: want = &"effort"
	elif feeling == &"afraid": want = &"worried"
	elif feeling == &"joyful": want = &"joyful"
	elif feeling == &"tired": want = &"sad" if speed < 60.0 else &"effort"
	elif feeling == &"cold": want = &"worried"
	elif feeling == &"wonder": want = &"curious"
	elif speed > run_speed * 0.7: want = &"determined"
	_blink -= delta
	if _blink < 0.0:
		want = &"resting"
		if _blink < -0.11: _blink = randf_range(1.8, 5.0)
	if want == _face: return
	_face = want
	for s: Dictionary in _sprites:
		if s.face: (s.node as Sprite2D).texture = _faces[want]


func _steps(before: float, walking: bool, speed: float) -> void:
	var duty := _duty(speed)
	for i in 2:
		var p := fposmod(phase + 0.5 * i, 1.0)
		var was := fposmod(before + 0.5 * i, 1.0)
		foot_contact[i] = walking and p < duty
		if walking and p < 0.2 and was > 0.8: footstep.emit(i, remap(clampf(speed, 0.0, run_speed), 0.0, run_speed, 0.3, 1.0))
