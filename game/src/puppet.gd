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
##
## She turns (docs/characters/TURNING.md). A pose is made as if seen from the side; then every joint is carried round her upright axis to where it is seen from
## before, behind or between, and each part that is not round takes the painting made for that side. Yaw, in degrees: 0 facing right, 90 facing us, 180 facing
## left, 270 (or -90) her back to us. Her head goes first, then her chest, then her hips. "near" in the names of parts and poses is her right side, "far" her left.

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
var _stowed: Array[Sprite2D] = []
var _held: Array[Sprite2D] = []
var _edges: Array[Sprite2D] = []
var _rim: ShaderMaterial
var _skirt_material: ShaderMaterial
var _scarf_lines: Array[Line2D] = []
var _weights := {&"idle": 1.0, &"move": 0.0, &"air": 0.0, &"skid": 0.0, &"climb": 0.0, &"interact": 0.0, &"push": 0.0, &"glide": 0.0, &"swim": 0.0, &"ride": 0.0, &"rest": 0.0, &"swing": 0.0}
var _rates := {}                              # speed of change of each weight: states ease in as well as out
var _pose := PackedFloat32Array()
var _time := 0.0
var _facing := 1.0
## Where a scene or the player wants her to look, seen from the way she faces: 0 along it, 90 to us, -90 into the picture. NAN: as she likes.
var glance := NAN
## In a scene she plays for us: whatever she looks at, her face is seen (0.65). Head, shoulders, hips.
var on_stage := false
const STAGE := {&"": Vector3(20, 17, 13), &"wonder": Vector3(14, 10, 8), &"tired": Vector3(36, 26, 20), &"afraid": Vector3(26, 20, 15), &"joyful": Vector3(38, 28, 22), &"cold": Vector3(30, 22, 17)}
const AXIS := 668.0
const TILT := 0.10                            # we look down on her a little: what is nearer to us stands lower
const HEADS: Array[int] = [0, 45, 60, 75, 90, -30, -45, -60, -75, -90]
const FACE_STAYS := 6.0                       # degrees her head turns from the side view without having to turn about
const BODIES: Array[int] = [0, 22, 45, 68, 90, -22, -45, -68, -90]
const FEET: Array[int] = [0, 45, 90, -45, -90]
const ROUND := preload("res://shaders/round.gdshader")
const FORMS := {&"head": Vector2(113.0, -31.0), &"torso": Vector2(84.0, 0.0), &"wrap": Vector2(94.0, 6.0)}      # half its width, and how far its middle stands before her axis
const DUSK := Color(0.66, 0.61, 0.66)         # the limbs on her far side
var _yaw: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]        # head, chest, hips: degrees, and degrees a second
var _goal_was := 0.0
var _since_goal := 9.0                        # how long she has been turning that way
var _foot_yaw: Array[float] = [0.0, 0.0]      # right, left: each foot stands as it was set down until it takes its step
var _foot_from: Array[float] = [0.0, 0.0]
var _foot_to: Array[float] = [0.0, 0.0]
var _foot_step: Array[float] = [1.0, 1.0]     # 0..1 through its step, 1: it stands
var _trail := Vector2.ZERO                    # where the shawl has got to: it comes round after her, and a little too far
var _dip := 0.0                               # the staff lowered, while it passes before her
var _round: ShaderMaterial
var _views := {}                              # part/layer/view/face: [texture, place]
var _seen := {}                               # part: the view it shows
var _order := ""
var _changing := true
var _atlas_image: Image
var _side_h := 1.0                            # does head, chest, hips face right (1) or left (-1)?
var _side_c := 1.0
var _side_p := 1.0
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
var _brace := 0.0                             # 0..1: she sees the ground come, and gets her feet ready for it
const FALL := 4390.0                          # how fast she gains speed, falling: px/s2 (traveller.gd)
var breeze := 0.0                             # the wind of the place she is in, 0..1 (world.gd)
var wind := 0.0                               # the same with its direction, and the light breeze between the gusts: -1 from the right .. 1 from the left
var _blown := Vector2.ZERO                    # what the wind does to her body, on a spring
var _loose := PackedVector2Array()            # head, neck, back and the free arm: each comes a little after the pose, and goes a little past it (0.82)
var _is_loose := 0.0
var heave := {}                               # she has hold of a stone: how far her hands are on it, and where in the action she is (traveller.gd)
var _heaved := {}                             # the last of it, while her hands come away
var empty := 0.0                              # seconds left of looking at an empty hand
var _sail := Vector2.ZERO                     # the open scarf fills: a little too far, and back
var _hangs := Vector2.ZERO                    # and she hangs under it like a weight on a thread: radians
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
const LINKS := 11
const LINK := 534.0 / 10.0 * UNIT
var _whip := 0.0                              # what a landing sends through it
var _folds := Curve.new()                     # how wide it shows along its length: cloth turns its edge to us as it flutters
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
	for i in 7: _folds.add_point(Vector2(i / 6.0, 1.0), 0.0, 0.0, Curve.TANGENT_FREE, Curve.TANGENT_FREE)
	reset_cloth()


# ------------------------------------------------------------------ building

func _build(data: Dictionary) -> void:
	var scale_up: float = 1.0 / float(data.scale)
	for p: Dictionary in data.parts: _add(p, scale_up)
	_atlas_image = null
	_arrange()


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
	var texture: Texture2D
	var at := Vector2(p.at[0], p.at[1])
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
	if p.name == "skirt":                          # room for the hem to swing: the shader reads outside the picture and must not hit a neighbour in the atlas
		texture = _padded(region, 36)
		at -= Vector2(36.0, 36.0) * scale_up
	else:
		texture = AtlasTexture.new()
		texture.atlas = _atlas
		texture.region = region
	var view: int = int(p.get("view", 0))
	var names: Array = ["foot_near", "foot_far"] if p.name == "foot" else [p.name]
	for n: String in names:
		var shift := Vector2(46.0, 0.0) if n == "foot_far" and p.name == "foot" else Vector2.ZERO
		_views["%s/%s/%d/%s" % [n, p.layer, view, p.get("face", "")]] = [texture, at + shift]
		if view != 0: _seen[StringName(n)] = 0
	if view != 0 or p.has("face") and p.face != "neutral": return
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
		s.material = _skirt_material
	elif p.layer == "fill" and FORMS.has(StringName(p.name)):
		if _round == null:
			_round = ShaderMaterial.new()
			_round.shader = ROUND
		s.material = _round
	elif p.layer == "outline":
		if _rim == null:
			_rim = ShaderMaterial.new()
			_rim.shader = RIM
		s.material = _rim
		_edges.append(s)
	_sprites.append({node = s, name = StringName(p.name), layer = p.layer, at = at, scale = scale_up, face = p.has("face"), stowed = stowed, view = 0, shade = -1.0,
		of = 0 if p.name in ["head", "bun"] else (2 if p.name == "skirt" or p.name.begins_with("thigh") or p.name.begins_with("shin") or p.name.begins_with("foot") else 1),          # turns with her head, chest or hips
		limb = 0.0 if p.layer != "fill" or p.name == "staff" or not (p.name.ends_with("_near") or p.name.ends_with("_far")) else (1.0 if p.name.ends_with("_far") else -1.0)})
	if p.name == "staff":
		(_stowed if stowed else _held).append(s)
		if not stowed: _add(p, scale_up, true)


func _strip(region: Rect2) -> Texture2D:
	return _padded(region, 0)


func _padded(region: Rect2, margin: int) -> Texture2D:
	if _atlas_image == null:
		_atlas_image = _atlas.get_image()
		if _atlas_image.is_compressed(): _atlas_image.decompress()
		_atlas_image.convert(Image.FORMAT_RGBA8)
		_atlas_image.clear_mipmaps()
	var source := _atlas_image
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
		var local := s.transform.affine_inverse().basis_xform(way).normalized() * way.length()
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
	var goal := {&"idle": 0.0, &"move": 0.0, &"air": 0.0, &"skid": 0.0, &"climb": 0.0, &"interact": 0.0, &"push": 0.0, &"glide": 0.0, &"swim": 0.0, &"ride": 0.0, &"rest": 0.0, &"swing": 0.0}
	if action == &"climb": goal[&"climb"] = 1.0
	elif action == &"swing": goal[&"swing"] = 1.0
	elif action == &"swim": goal[&"swim"] = 1.0
	elif action == &"ride": goal[&"ride"] = 1.0
	elif action == &"rest": goal[&"rest"] = 1.0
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

	if not heave.is_empty(): _heaved = heave
	elif not _heaved.is_empty():
		_heaved.on = move_toward(float(_heaved.on), 0.0, delta * 5.0)
		if _weights[&"push"] < 0.02: _heaved = {}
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
			&"swing": q = _swing()
			&"push": q = _push(speed) if _heaved.is_empty() else _haul()
			&"glide": q = _glide(velocity)
			&"swim": q = _swim(velocity)
			&"ride": q = _ride(velocity)
			&"rest": q = _rest()
			_: q = _interact()
		for i in SIZE: _pose[i] += q[i] * w

	var look := 0.0
	if interest != Vector2.INF:
		var to := (interest - global_position - Vector2(0, -170)) * Vector2(_facing, 1.0)
		if to.x > 30.0: look = clampf(atan2(to.y, to.x), -0.42, 0.34) * (1.0 - 0.55 * _weights[&"move"]) * (1.0 - _weights[&"air"]) * (1.0 - _weights[&"climb"])
	_gaze = lerpf(_gaze, look, 1.0 - exp(-3.2 * delta))
	_show_feeling(delta, speed, grounded and action == &"")
	_see_the_ground(delta, velocity, grounded or action != &"")
	_since_landing += delta
	if _landing > 0.0 and _since_landing < 0.52:
		var out := _landing * smoothstep(0.0, 0.11, _since_landing) * (1.0 - smoothstep(0.15, 0.52, _since_landing))
		var still_ := 1.0 - 0.6 * smoothstep(120.0, 380.0, speed)            # running on, she takes less of it in her knees
		var deep := _landing * still_ * smoothstep(0.0, 0.07, _since_landing) * (1.0 - smoothstep(0.17, 0.50, _since_landing))
		_pose[DROP] += 74.0 * deep
		_pose[SPINE] += 0.22 * deep
		_pose[NECK] += 0.10 * deep
		_pose[SHIFT] -= 16.0 * deep
		_pose[ARM_F] -= 0.72 * out
		_pose[FORE_F] -= 0.35 * out
		_pose[ARM_N] += 0.30 * out
		_pose[SPINE] += 0.20 * out
		_pose[HEAD] += 0.13 * out

	if empty > 0.0:                                                     # nothing there: her hand comes up open, she looks into it, and lets it fall
		empty -= delta
		var t := 0.85 - empty
		var e := smoothstep(0.0, 0.20, t) * (1.0 - smoothstep(0.55, 0.85, t)) * (1.0 - float(_weights[&"air"]))
		_pose[ARM_F] = lerpf(_pose[ARM_F], -0.42, e)
		_pose[FORE_F] = lerpf(_pose[FORE_F], -1.30 - 0.16 * sin(t * 9.0), e)
		_pose[HEAD] += 0.17 * e
		_pose[NECK] += 0.05 * e
		_pose[SPINE] += 0.03 * e
	_follow_through(delta, action)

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
	if action in [&"climb", &"swing", &"swim", &"ride", &"glide"]: _squash = _spring(_squash, 0.0, 300.0, 30.0, delta)

	# her legs: thrown forward with the swing, dragged behind when it turns
	var legs_to := clampf(forward / 760.0, -0.85, 1.0) if action == &"swing" else 0.0
	_legs = _spring(_legs, legs_to, 34.0, 4.4, delta)
	# springs: heavy things settle, light things whip
	_knees = _spring(_knees, 0.0, 205.0, 16.0, delta)                    # down, and up a little too far, and still
	_lean = _spring(_lean, clampf(_accel * facing * 0.00016, -0.25, 0.27) if action != &"swing" and heave.is_empty() else 0.0, 120.0 if action != &"swing" else 900.0, 12.5 if action != &"swing" else 60.0, delta)          # hanging, the swing itself tilts her
	_blown = _spring(_blown, clampf(wind, -1.2, 1.2), 26.0, 4.6, delta)
	var push := _blown.x * facing                                         # above 0: the wind is at her back
	var gust := 0.03 * sin(_time * 1.3) - 0.17 * push + 0.05 * absf(_blown.x) * sin(_time * 7.3)
	_bun = _spring(_bun, clampf(forward * 0.0005 - velocity.y * 0.0002 + _accel * facing * 0.00006, -0.3, 0.34) + gust, 165.0, 6.6, delta)
	_basket = _spring(_basket, clampf(_accel * facing * 0.00006 + velocity.y * 0.00012, -0.13, 0.15) - 0.030 * push, 120.0, 7.0, delta)
	_sway = _spring(_sway, clampf(-forward * 0.085 - _accel * facing * 0.010, -52.0, 34.0) + sin(phase * TAU * 2.0) * 7.0 * _weights[&"move"] + 30.0 * push + 7.0 * absf(_blown.x) * sin(_time * 5.1), 105.0, 8.4, delta)
	_lift = _spring(_lift, clampf(forward * 0.11 + maxf(0.0, velocity.y) * 0.085 - maxf(0.0, -velocity.y) * 0.03, -16.0, 74.0) + 12.0 * absf(_blown.x), 95.0, 9.0, delta)

	# in water her whole body turns the way she swims, about its middle
	var turn := 0.0
	if action == &"swim":
		turn = angle_difference(0.0, velocity.angle() + PI * 0.5) * smoothstep(40.0, 190.0, velocity.length()) if velocity.length() > 1.0 else 0.0
		turn = clampf(turn, -2.5, 2.5) + 0.10 * facing
	elif action == &"" and not grounded:                                    # in the air she lies into her way: forward as she rises, upright over the top, a little back as she comes down
		turn = facing * clampf(forward / 430.0, 0.0, 1.35) * lerpf(-0.055, 0.15, smoothstep(330.0, -520.0, velocity.y))
	elif action == &"glide":                                                # under the scarf: her feet come after her, and swing through when she turns or stops
		turn = facing * 0.075 * clampf(forward / 470.0, -1.0, 1.2) + _hangs.x
	_hangs = _spring(_hangs, clampf(-_accel * 0.00022 + 0.10 * _blown.x, -0.26, 0.26) + 0.030 * sin(_time * 1.55) if action == &"glide" else 0.0, 15.0, 2.0, delta)
	_sail = _spring(_sail, 1.0 if action == &"glide" else 0.0, 150.0, 8.5, delta)
	_flying = maxf(0.0, _flying - delta)
	if action == &"swing": _roll = _hung.lie                               # exactly: her hands are where it says
	elif _flying > 0.0:                                                     # let go: she turns on a little, and rights herself
		_roll += _spin * delta
		_spin *= exp(-6.0 * delta)
		_roll = lerp_angle(_roll, 0.0, 1.0 - exp(-lerpf(11.0, 2.0, _flying / 0.45) * delta))
	else: _roll = lerp_angle(_roll, turn, 1.0 - exp(-(6.0 if action == &"swim" else (7.0 if not grounded else 14.0)) * delta))
	if grounded: _flying = 0.0
	rotation = _roll
	var shift := Vector2(0, -98) - Vector2(0, -98).rotated(_roll)
	position += shift - _shift
	_shift = shift

	_facing = signf(facing) if facing != 0.0 else _facing
	_look_about(delta, speed, grounded, action)
	_expression(delta, velocity, grounded, action, speed)
	_apply(delta)
	_steps(before, grounded and _weights[&"move"] > 0.5, speed)
	_last_velocity = velocity


## The last fifth of a second of a fall: legs long, toes up, her eyes on the place, her free arm rising for balance.
func _see_the_ground(delta: float, v: Vector2, busy_: bool) -> void:
	var soon := 9.0
	if not busy_ and v.y > 90.0 and ground_height.is_valid():
		var high: float = float(ground_height.call(global_position.x + v.x * 0.10)) - global_position.y
		if high < 600.0: soon = (sqrt(v.y * v.y + 2.0 * FALL * maxf(0.0, high)) - v.y) / FALL
	var want := (1.0 - smoothstep(0.05, 0.21, soon)) * clampf((v.y - 90.0) / 420.0, 0.0, 1.0)
	_brace = move_toward(_brace, want, delta * (6.4 if want > _brace else 14.0))
	if _brace < 0.01 or busy_: return
	var b := smoothstep(0.0, 1.0, _brace) * float(_weights[&"air"])
	for k: Array in [[FOOT_NX, -48.0], [FOOT_NY, -92.0], [FOOT_NA, 0.16], [FOOT_FX, 104.0], [FOOT_FY, -84.0], [FOOT_FA, -0.30], [ARM_F, -0.92], [FORE_F, -0.42], [ARM_N, -0.70]]: _pose[k[0]] = lerpf(_pose[k[0]], k[1], b)
	_pose[SPINE] = lerpf(_pose[SPINE], -0.05, b)
	_pose[HEAD] = lerpf(_pose[HEAD], 0.20, b)


## Called by the character on touchdown. impact: downward speed in world px/s.
func land(impact: float) -> void:
	_squash.y -= clampf(impact, 0.0, 1150.0) * 0.0064
	_brace = 0.0
	_landing = clampf((impact - 300.0) / 700.0, 0.0, 1.0)
	_since_landing = 0.0
	_knees.y += impact * 2.95
	_whip = clampf(impact / 1000.0, 0.0, 1.0)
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
	_reach_out(_pose, maxf(f, maxf(_feel[&"afraid"], _feel[&"cold"])) * calm * float(_weights[&"idle"]))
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


## Bowed, her face comes to where the staff stands: she holds it further off, and it leans away from her.
func _reach_out(q: PackedFloat32Array, much: float) -> void:
	if much <= 0.001: return
	var a := _arm_angles(Vector2(GRIP.x + 100.0, GRIP.y + 6.0 + q[DROP]), true, q[SPINE])
	q[ARM_N] = lerpf(q[ARM_N], a.x, much)
	q[FORE_N] = lerpf(q[FORE_N], a.y, much)


## Nothing of her arrives all at once: her back first, then her neck and her head, and her free arm last of all. Each overshoots a little and comes back.
## Where a hand has to be somewhere (a vine, a stone, a root, the deer) the pose is exact.
const LOOSE := [[SPINE, 36.0, 0.72], [NECK, 30.0, 0.66], [HEAD, 25.0, 0.60], [ARM_F, 24.0, 0.52], [FORE_F, 20.0, 0.48]]
func _follow_through(delta: float, action: StringName) -> void:
	_is_loose = move_toward(_is_loose, 1.0 if action == &"" or action == &"glide" else 0.0, delta * (4.0 if action == &"" else 14.0))
	var fresh := _loose.is_empty()
	if fresh: _loose.resize(LOOSE.size())
	for i in LOOSE.size():
		var k: Array = LOOSE[i]
		var goal := _pose[k[0]]
		if fresh or _is_loose <= 0.0: _loose[i] = Vector2(goal, 0.0); continue
		_loose[i] = _spring(_loose[i], goal, k[1] * k[1], 2.0 * k[2] * k[1], delta)
		_loose[i].x = clampf(_loose[i].x, goal - 0.7, goal + 0.7)
		_pose[k[0]] = lerpf(goal, _loose[i].x, _is_loose)


func _spring(s: Vector2, target: float, stiffness: float, damping: float, delta: float) -> Vector2:
	var steps := ceili(delta / 0.009)
	var h := delta / steps
	for i in steps:
		s.y += ((target - s.x) * stiffness - s.y * damping) * h
		s.x += s.y * h
	return s


# ------------------------------------------------------------------ turning

## Which way her head, chest and hips want to go, and how fast they get there.
func _look_about(delta: float, speed: float, grounded: bool, action: StringName) -> void:
	var calm := grounded and action == &"" and speed < 12.0 and _strike_time > 0.6
	_stood = _stood + delta if calm else 0.0
	var h := 0.0
	var c := 0.0
	var p := 0.0
	if action == &"interact": h = 12.0; c = -14.0; p = -16.0            # what she reaches for stands behind the path: her shoulders go to it, and we still see her face
	elif calm:
		if not is_nan(glance): h = glance; c = glance * 0.95; p = glance * 0.86
		elif on_stage:
			var s: Vector3 = STAGE.get(feeling, STAGE[&""])
			var w := smoothstep(0.15, 0.75, sin(_stood * 0.62 - 1.1))         # now from the side, now a little more to us
			h = s.x + 15.0 * w - (s.x - 2.0) * smoothstep(0.55, 0.95, -sin(_stood * 0.62 - 1.1)); c = s.y; p = s.z
		elif feeling == &"wonder": h = 14.0; c = 10.0; p = 8.0               # (until 0.64 she turned into the picture, and nobody saw her wonder)
		elif feeling != &"afraid" and _stood > 0.9:                       # at ease she stands half turned to us
			h = 32.0 if absf(_gaze) < 0.05 else 14.0
			c = 28.0
			p = 25.0
			var t := fmod(_still - 5.0, 15.0) if _still > 5.0 else -1.0
			if t >= 0.0 and t < 3.0: h = 90.0 if t > 0.5 and t < 1.7 else (-24.0 if t >= 1.7 else h)          # a long look around, as far as her head goes
			elif t > 5.8 and t < 9.0: c = 22.0; p = 20.0                  # she stretches, seen from the side
	# one face (0.78): at rest it is always the painting from the side, the lead's choice. Her shoulders may turn to us, her head stays. Only turning about, or when the player looks up or down, are the others seen
	if is_nan(glance) or not calm: h = clampf(h, -FACE_STAYS, FACE_STAYS)
	var quick := lerpf(12.5, 21.0, smoothstep(30.0, 260.0, speed)) if grounded else 19.0
	if _strike_time < 0.4 or action in [&"climb", &"push", &"ride", &"swing"]: quick = 30.0
	var goals: Array[float] = [h, c, p]
	var aim := goals[0] if _facing > 0.0 else 180.0 - goals[0]
	_since_goal = 0.0 if absf(aim - _goal_was) > 20.0 else _since_goal + delta
	_goal_was = aim
	# her head goes; when it is on its way her shoulders follow; then her hips
	var late := lerpf(1.7, 1.0, smoothstep(30.0, 260.0, speed)) if grounded else 1.0
	if _strike_time < 0.4 or action in [&"climb", &"push", &"ride", &"swing"]: late = 0.3
	var pace: Array[float] = [1.22, lerpf(0.30, 1.22, smoothstep(0.0, 0.060, _since_goal / late)), lerpf(0.12, 1.20, smoothstep(0.015, 0.085, _since_goal / late))]
	var left: Array[float] = [0.0, 0.0, 0.0]
	for i in 3:
		var goal := goals[i] if _facing > 0.0 else 180.0 - goals[i]
		var way := wrapf(goal - _yaw[i].x, -180.0, 180.0)
		if absf(goal - _yaw[i].x) < 250.0 and absf(way) > 150.0: way = goal - _yaw[i].x          # right about: she shows us her face, not her back
		left[i] = way
		var w := quick * pace[i]
		_yaw[i] = _spring(_yaw[i], _yaw[i].x + way, w * w, w * 2.0, delta)
	_yaw[0].x = clampf(_yaw[0].x, _yaw[1].x - 32.0, _yaw[1].x + 32.0)
	_yaw[1].x = clampf(_yaw[1].x, _yaw[2].x - 22.0, _yaw[2].x + 22.0)
	_trail = _spring(_trail, _yaw[1].x, 92.0, 9.6, delta)
	_set_feet(delta, _yaw[2].x + left[2], grounded and speed < 30.0 and action in [&"", &"interact"])
	if _yaw[1].x < -135.0 or _yaw[1].x > 315.0:
		var round_ := 360.0 if _yaw[1].x < 0.0 else -360.0
		for i in 3: _yaw[i].x += round_
		_trail.x += round_
		for i in 2: _foot_yaw[i] += round_; _foot_from[i] += round_; _foot_to[i] += round_
	# the staff goes round low: its head under her chin, not across her face
	var ends := _yaw[1].x + left[1]
	var passes := absf(left[1]) > 34.0 and minf(_yaw[1].x, ends) < 78.0 and maxf(_yaw[1].x, ends) > 48.0
	if _landing > 0.12 and _since_landing < 0.34: passes = true; _dip = maxf(_dip, 0.85)      # and it stays before her until she is up again
	_dip = move_toward(_dip, 1.0 if passes else 0.0, delta * (15.0 if passes else 6.5))
	var held_: float = lerpf(1.02, _pose[STAFF_A], _pose[CARRY])
	_pose[STAFF_A] = lerpf(held_, maxf(held_, 1.02), smoothstep(0.0, 1.0, _dip))
	_pose[CARRY] = maxf(_pose[CARRY], smoothstep(0.0, 1.0, _dip))
	_pose[DROP] += 15.0 * absf(sin(deg_to_rad(_yaw[2].x))) * clampf(absf(_yaw[2].y) / 420.0, 0.0, 1.0)


## Standing, each foot stays where it was set until it has to go: first the one on the side she turns to, then the other. Walking, they go where she goes.
func _set_feet(delta: float, goal: float, standing: bool) -> void:
	for i in 2:
		if not standing:
			_foot_yaw[i] = move_toward(_foot_yaw[i], _yaw[2].x, delta * 1700.0)
			_foot_step[i] = 1.0
		elif _foot_step[i] < 1.0:
			_foot_step[i] = minf(1.0, _foot_step[i] + delta / 0.17)
			_foot_yaw[i] = lerpf(_foot_from[i], _foot_to[i], smoothstep(0.08, 0.92, _foot_step[i]))
	if not standing or minf(_foot_step[0], _foot_step[1]) < 0.62: return
	var off: Array[float] = [goal - _foot_yaw[0], goal - _foot_yaw[1]]
	var i := 0 if absf(off[0]) > absf(off[1]) + 1.0 else (1 if absf(off[1]) > absf(off[0]) + 1.0 else (0 if off[0] > 0.0 else 1))
	if absf(off[i]) < 15.0 or _foot_step[i] < 1.0: return
	_foot_from[i] = _foot_yaw[i]
	_foot_to[i] = _foot_yaw[i] + clampf(off[i], -98.0, 98.0)
	_foot_step[i] = 0.0


var _stood := 0.0


## At once, for a new place: no turning seen.
func _face_now() -> void:
	for i in 3: _yaw[i] = Vector2(0.0 if _facing > 0.0 else 180.0, 0.0)
	_trail = _yaw[1]
	for i in 2: _foot_yaw[i] = _yaw[2].x; _foot_step[i] = 1.0


## A yaw as the paintings know it, -90..90: those who face left are their mirror.
static func _painted(yaw: float) -> float:
	var a := wrapf(yaw, -180.0, 180.0)
	return a if absf(a) <= 90.0 else (180.0 - a if a > 0.0 else -180.0 - a)


static func _nearest(yaw: float, of: Array[int], now: int) -> int:
	var best := now
	var off := absf(yaw - now) - 1.5                                    # it stays with what it shows until another is clearly better
	for v in of: if absf(yaw - v) < off: off = absf(yaw - v); best = v
	return best


## Each part that is not round shows the painting nearest to the side we see, bent the rest of the way.
func _show_sides() -> void:
	var h := _painted(_yaw[0].x)
	var c := _painted(_yaw[1].x)
	var p := _painted(_yaw[2].x)
	var want := {&"head": _nearest(h, HEADS, _seen[&"head"]), &"bun": _nearest(h, HEADS, _seen[&"bun"]), &"torso": _nearest(c, BODIES, _seen[&"torso"]), &"wrap": _nearest(c, BODIES, _seen[&"wrap"]),
		&"skirt": _nearest(p, BODIES, _seen[&"skirt"]), &"basket": 90 if absf(c) > 11.0 else 0, &"foot_near": _nearest(_painted(_foot_yaw[0]), FEET, _seen[&"foot_near"]), &"foot_far": _nearest(_painted(_foot_yaw[1]), FEET, _seen[&"foot_far"])}
	_bent[&"head"] = deg_to_rad(h - want[&"head"])
	_bent[&"torso"] = deg_to_rad(c - want[&"torso"])
	_bent[&"wrap"] = _bent[&"torso"]
	_skirt_material.set_shader_parameter(&"turn", deg_to_rad(p - want[&"skirt"]))
	if want != _seen or _changing:
		_changing = false
		for s: Dictionary in _sprites:
			if not want.has(s.name) or s.view == want[s.name] and not s.has("new_face"): continue
			var picture: Array = _picture(s, want[s.name])
			(s.node as Sprite2D).texture = picture[0]
			s.at = picture[1]
			s.view = want[s.name]
			s.erase("new_face")
			s.erase("bent")
		for k: StringName in want: _seen[k] = want[k]
	for s: Dictionary in _sprites:
		if s.layer != "fill" or not FORMS.has(s.name): continue
		var rest: float = _bent[s.name]
		if s.has("bent") and absf(s.bent - rest) < 0.0015: continue
		var node := s.node as Sprite2D
		if not s.has("bent"):
			var a := (node.texture as AtlasTexture).region
			var form: Vector2 = FORMS[s.name]
			var v := deg_to_rad(float(s.view))
			node.set_instance_shader_parameter(&"part", Vector4(a.position.x, a.position.y, a.end.x, a.end.y))
			node.set_instance_shader_parameter(&"form", Vector3((AXIS + form.y * cos(v) - s.at.x) / s.scale, form.x / s.scale, form.y * sin(v) / s.scale))
		s.bent = rest
		node.set_instance_shader_parameter(&"turn", rest)


var _bent := {}


func _picture(s: Dictionary, view: int) -> Array:
	var face := String(_face) if s.name == &"head" and s.layer == "fill" and view >= 0 else ("neutral" if s.name == &"head" and s.layer == "fill" else "")
	return _views["%s/%s/%d/%s" % [s.name, s.layer, view, face]]


const PARTS := {arm_r = [&"forearm_near", &"arm_near"], arm_l = [&"arm_far", &"forearm_far"], leg_r = [&"thigh_near", &"shin_near", &"foot_near"], leg_l = [&"thigh_far", &"shin_far", &"foot_far"], body = [&"torso"], skirt = [&"skirt"], neck = [&"neck"], wrap = [&"wrap"], bun = [&"bun"], head = [&"head"], basket = [&"basket"]}
const ORDERS := {
	right = ["arm_l", "leg_l", "stow", "basket", "scarf", "leg_r", "body", "skirt", "neck", "wrap", "HEAD", "staff", "arm_r"],
	right_us = ["stow", "basket", "scarf", "arm_l", "leg_l", "leg_r", "body", "skirt", "neck", "wrap", "HEAD", "staff", "arm_r"],
	us = ["stow", "basket", "scarf", "leg_l", "leg_r", "body", "skirt", "neck", "wrap", "HEAD", "arm_l", "staff", "arm_r"],
	left_us = ["staff", "arm_r", "stow", "basket", "scarf", "leg_r", "leg_l", "body", "skirt", "neck", "wrap", "HEAD", "arm_l"],
	left = ["staff", "arm_r", "leg_r", "stow", "basket", "scarf", "leg_l", "body", "skirt", "neck", "wrap", "HEAD", "arm_l"],
	right_away = ["arm_l", "leg_l", "leg_r", "body", "skirt", "neck", "wrap", "HEAD", "stow", "basket", "scarf", "staff", "arm_r"],
	away = ["staff", "arm_r", "arm_l", "leg_r", "leg_l", "body", "skirt", "neck", "wrap", "HEAD", "stow", "basket", "scarf"],
	left_away = ["staff", "arm_r", "leg_r", "leg_l", "body", "skirt", "neck", "wrap", "HEAD", "stow", "basket", "scarf", "arm_l"]}


## What lies over what, from this side.
func _arrange() -> void:
	var a := wrapf(_yaw[1].x, -90.0, 270.0)
	var o := "right"
	if a < -66.0 or a > 246.0: o = "away"
	elif a < -20.0: o = "right_away"
	elif a > 200.0: o = "left_away"
	elif a > 158.0: o = "left"
	elif a > 98.0: o = "left_us"
	elif a > 66.0: o = "us"
	elif a > 20.0: o = "right_us"
	var behind := _painted(_yaw[0].x) < -14.0
	var key := o + str(behind)
	if key == _order: return
	_order = key
	var by := {}
	for s: Dictionary in _sprites: by.get_or_add("%s/%s%s" % [s.name, s.layer, "/stowed" if s.stowed else ""], []).append(s)
	var row: Array[Node] = []
	for s: Dictionary in _sprites: if s.layer == "outline": row.append(s.node)          # every ivory edge first: it goes round the whole figure
	if not _scarf_lines.is_empty(): row.append(_scarf_lines[0])
	for g: String in ORDERS[o]:
		if g == "scarf":
			for i in range(1, _scarf_lines.size()): row.append(_scarf_lines[i])
			continue
		if g == "stow" or g == "staff":
			for s: Dictionary in by["staff/fill" + ("/stowed" if g == "stow" else "")]: row.append(s.node)
			continue
		for part: String in ((["head", "bun"] if behind else ["bun", "head"]) if g == "HEAD" else [g]):
			for layer: String in ["ink", "fill"]:
				for n: StringName in PARTS[part]:
					for s: Dictionary in by.get("%s/%s" % [n, layer], []): row.append(s.node)
	for i in row.size(): move_child(row[i], i)


## A joint made for the side view, carried round her axis. side: -1 on her right, 1 on her left, 0 in the middle. out: how far from the middle.
func _seen_at(p: Vector2, yaw: float, side: float, out: float) -> Vector2:
	var a := deg_to_rad(yaw)
	return Vector2(AXIS + (p.x - AXIS) * cos(a) + side * out * sin(a), p.y + (p.x - AXIS) * sin(a) * TILT)


## Lays a painted limb from a to b. from, to: where its joints are in the painting. It grows shorter as it points at us, never thinner.
static func _laid(from: Vector2, to: Vector2, a: Vector2, b: Vector2, mirrored: float) -> Transform2D:
	var bone := to - from
	var now := b - a
	var long_ := bone.length()
	var share := now.length() / long_
	var turn := now.angle() if share > 0.02 else PI * 0.5
	share = clampf(share, 0.34, 1.25)
	var m := Transform2D(turn, Vector2(share, mirrored), 0.0, Vector2.ZERO) * Transform2D(-bone.angle(), Vector2.ZERO)
	m.origin = a - m.basis_xform(from)
	return m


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
	q[FOOT_NX] = STAND_N if cos(deg_to_rad(_foot_yaw[0])) >= 0.0 else STAND_F
	q[FOOT_FX] = STAND_F if cos(deg_to_rad(_foot_yaw[1])) >= 0.0 else STAND_N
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
	q[FOOT_NX] = near.x + centre - 8.0 * _side_p
	q[FOOT_NY] = near.y
	q[FOOT_NA] = near.z
	q[FOOT_FX] = far.x + centre + 10.0 * _side_p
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
	# her legs do not hang in the air like a picture: they go on a little, one against the other
	var tread := sin(_time * 6.2) * (1.0 - down)
	q[FOOT_NX] += 15.0 * tread
	q[FOOT_FX] -= 13.0 * tread
	q[FOOT_FY] += 9.0 * cos(_time * 6.2) * (1.0 - down)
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


## Hold of a stone (0.84, after the lead's sheet). Push: she draws back and sets her feet, her weight goes forward and low through straight arms, and comes up again over her feet.
## Pull: she takes its edge, sits back into it with her heels in the ground and her head thrown back, and takes a step to be over her feet again. Her hands never leave it.
func _haul() -> PackedFloat32Array:
	var h := _heaved
	var q := _idle()
	var on: float = h.on
	var b: float = h.brace
	var d: float = h.drive
	var pull: float = 1.0 if h.way < 0.0 else 0.0
	var shiver := (4.0 * sin(_time * 41.0) if h.stuck else 1.4 * sin(_time * 33.0)) * d
	var spine := lerpf(0.46 - 0.22 * b + 0.40 * d, 0.12 + 0.24 * b - 0.50 * d, pull)
	var sit := lerpf(74.0 + 34.0 * b + 78.0 * d, 62.0 + 40.0 * b + 122.0 * d, pull)
	var back := lerpf(-104.0 - 40.0 * b + 22.0 * d, -30.0 + 30.0 * b - 62.0 * d, pull)
	q[DROP] = lerpf(q[DROP], sit, on)
	q[SHIFT] = lerpf(q[SHIFT], back + shiver, on)
	q[SPINE] = lerpf(q[SPINE], spine, on)
	q[NECK] = lerpf(-0.05 * on, -0.16 * d, pull)
	q[HEAD] = lerpf(q[HEAD], lerpf(-0.26 + 0.30 * d, 0.02 - 0.20 * d, pull), on)
	# her feet: one step for each action, and what stands stays where it stands
	var way := 74.0 / UNIT
	var p := fposmod(float(h.gone) * UNIT * 6.0 / 74.0, 1.0)
	var near := _foot(fposmod(p + 0.10, 1.0), 0.74, 0.74 * way, 30.0, -0.10, 0.5 * (1.0 - pull))
	var far := _foot(fposmod(p + 0.60, 1.0), 0.74, 0.74 * way, 30.0, -0.10, 0.5 * (1.0 - pull))
	var middle := lerpf(-176.0, 56.0, pull)
	var wide := lerpf(66.0, 52.0, pull)                    # never side by side: one leg holds, the other drives
	q[FOOT_NX] = lerpf(q[FOOT_NX], near.x + middle - wide, on)
	q[FOOT_NY] = lerpf(q[FOOT_NY], near.y, on)
	q[FOOT_NA] = lerpf(0.0, near.z - 0.22 * pull * d, on)
	q[FOOT_FX] = lerpf(q[FOOT_FX], far.x + middle + wide, on)
	q[FOOT_FY] = lerpf(q[FOOT_FY], far.y, on)
	q[FOOT_FA] = lerpf(0.0, far.z - 0.22 * pull * d, on)
	var at := Vector2(FOOT.x + (h.hand as Vector2).x / UNIT - q[SHIFT] + 10.0 * pull, FOOT.y - (h.hand as Vector2).y / UNIT - q[DROP])
	var n := _arm_angles(at + Vector2(0.0, 26.0), true, q[SPINE])
	var f := _arm_angles(at + Vector2(4.0, -34.0), false, q[SPINE])
	q[ARM_N] = lerpf(q[ARM_N], n.x, on)
	q[FORE_N] = lerpf(q[FORE_N], n.y, on)
	q[ARM_F] = lerpf(q[ARM_F], f.x, on)
	q[FORE_F] = lerpf(q[FORE_F], f.y, on)
	q[CARRY] = 1.0
	return q


const CORNER_FRONT := Vector2(176.0, 356.0)   # where her fists hold the open scarf: x from the body line, y in the drawing
const CORNER_BACK := Vector2(-150.0, 340.0)

# ------------------------------------------------------------------ hanging by her hands

var _hung := {up = Vector2.ZERO, low = Vector2.ZERO, lie = 0.0, load = 1.0}
var _legs := Vector2.ZERO                   # where her legs are, forward or back, and how fast: they are heavy and come after
var _spin := 0.0
var _flying := 0.0
var _drawn := Vector2.ZERO                  # how far from her body she is drawn (Traveller.between)


## Where her hands are, seen from her own feet while she stands upright; how she lies; how heavily she hangs. For the next advance(&"swing").
func hang(up: Vector2, low: Vector2, lie: float, load_: float) -> void: _hung = {up = up, low = low, lie = lie, load = load_}


## She has let go, turning so fast.
func let_fly(spin: float) -> void:
	_spin = clampf(spin, -3.0, 3.0)
	_flying = 0.45


## Draws her a little apart from where the physics has her. off: world px.
func apart(off: Vector2) -> void:
	position += off - _drawn
	_drawn = off


func _hand(p: Vector2) -> Vector2: return Vector2(FOOT.x + p.x * _facing / UNIT, FOOT.y + p.y / UNIT)


## Both fists on the root, one over the other, wherever it goes. Her legs swing through late, reach out ahead of her at the top, and hang long at the bottom, where she is heaviest.
func _swing() -> PackedFloat32Array:
	var q := _blank()
	var l := clampf(_legs.x, -1.0, 1.15)
	var heavy := clampf((float(_hung.load) - 0.8) / 1.5, 0.0, 1.0)
	q[AIR] = 1.0
	q[SPINE] = 0.03 - 0.13 * l
	q[NECK] = -0.03
	q[HEAD] = clampf(-0.12 - float(_hung.lie) * _facing * 0.34 + 0.05 * l, -0.42, 0.30)          # she keeps her eyes on where she goes
	var a := _arm_angles(_hand(_hung.low), true, q[SPINE] + _lean.x)
	var b := _arm_angles(_hand(_hung.up), false, q[SPINE] + _lean.x)
	q[ARM_N] = a.x
	q[FORE_N] = a.y
	q[ARM_F] = b.x
	q[FORE_F] = b.y
	var tuck := lerpf(0.75, 0.12, heavy)
	q[FOOT_NX] = -26.0 + 150.0 * l - 40.0 * tuck
	q[FOOT_NY] = -52.0 - 74.0 * absf(l) - 62.0 * tuck
	q[FOOT_NA] = 0.62 - 0.55 * maxf(0.0, l)
	q[FOOT_FX] = 34.0 + 164.0 * l + 34.0 * tuck
	q[FOOT_FY] = -66.0 - 92.0 * maxf(0.0, l) - 48.0 * maxf(0.0, -l) - 96.0 * tuck
	q[FOOT_FA] = 0.50 - 0.50 * maxf(0.0, l)
	q[CARRY] = 1.0
	return q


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


## On the ground beside the tree, as on the title picture: knees up, her hands on them, looking up into it.
func _rest() -> PackedFloat32Array:
	var q := _blank()
	var breath := sin(_time * 1.3)
	q[AIR] = 1.0
	q[DROP] = 480.0 + 3.0 * breath
	q[SPINE] = 0.10 + 0.014 * breath
	q[HEAD] = -0.17 - 0.012 * breath
	q[FOOT_NX] = 210.0
	q[FOOT_NY] = LONG - 480.0
	q[FOOT_FX] = 254.0
	q[FOOT_FY] = LONG - 480.0
	q[ARM_F] = -1.0
	q[FORE_F] = 0.2
	q[ARM_N] = -0.92
	q[FORE_N] = 0.2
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
	_reach_out(q, reach)
	return q


# ------------------------------------------------------------------ solving

static func _about(pivot: Vector2, angle: float) -> Transform2D:
	return Transform2D(angle, pivot - pivot.rotated(angle))


## Angles that bring a hand to a point given in unleaned body space.
func _arm_angles(point: Vector2, near: bool, spine: float) -> Vector2:
	var shoulder: Vector2 = _joints[&"arm_near" if near else &"arm_far"]
	var elbow: Vector2 = _joints[&"forearm_near" if near else &"forearm_far"]
	var hand := GRIP if near else Vector2(738.0, 966.0)
	var local := _about(_joints[&"spine"], spine).affine_inverse() * point - Vector2(_slot(near, _side_c), 0.0)
	var s := _bend(shoulder, elbow, hand, local, 1.0)
	return Vector2(s.x, s.y - s.x)


## Facing left, her right side is the far one: seen from the side it lies where the other lay.
static func _slot(near: bool, side: float) -> float: return 0.0 if side > 0.0 else (48.0 if near else -48.0)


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
	scale = Vector2(UNIT * (1.0 - form * 0.72), UNIT * (1.0 + form))
	_side_h = 1.0 if cos(deg_to_rad(_yaw[0].x)) >= 0.0 else -1.0
	_side_c = 1.0 if cos(deg_to_rad(_yaw[1].x)) >= 0.0 else -1.0
	_side_p = 1.0 if cos(deg_to_rad(_yaw[2].x)) >= 0.0 else -1.0
	_show_sides()
	_arrange()
	var ch := cos(deg_to_rad(_yaw[0].x))                            # how much of the side view is left in each
	var cc := cos(deg_to_rad(_yaw[1].x))
	var cp := cos(deg_to_rad(_yaw[2].x))
	var sc := sin(deg_to_rad(_yaw[1].x))
	var air := q[AIR]
	# slopes: each foot finds its own ground, and the hips come down to the lower one
	var gn := _ground_offset(_seen_at(Vector2(AXIS + q[FOOT_NX], 0), _yaw[2].x, -1.0, 44.0).x - AXIS) * (1.0 - air)
	var gf := _ground_offset(_seen_at(Vector2(AXIS + q[FOOT_FX], 0), _yaw[2].x, 1.0, 44.0).x - AXIS) * (1.0 - air)
	var drop := q[DROP] + clampf(_knees.x, -40.0, 170.0) + maxf(0.0, maxf(gn, gf)) * 0.7
	# the pose, as it is from the side
	var hips := Transform2D(0.0, Vector2(q[SHIFT], drop))
	var bow := q[SPINE] + _lean.x - 0.050 * _blown.x * _facing * (1.0 - float(_weights[&"swing"]) - float(_weights[&"climb"]))          # she leans against the wind
	var m := {}
	var chest: float = 1.0 + (0.010 + 0.010 * _feel[&"tired"]) * sin(_time * (1.9 + 2.5 * _feel[&"tired"])) * (1.0 - _weights[&"move"] * 0.6)
	var swell := Transform2D(0.0, Vector2(1.0, chest), 0.0, Vector2(0.0, _joints[&"spine"].y * (1.0 - chest)))
	m[&"spine"] = hips * _about(_joints[&"spine"], bow) * swell
	for near: bool in [true, false]:
		var tag := "near" if near else "far"
		var up := StringName("arm_" + tag)
		var low := StringName("forearm_" + tag)
		m[up] = m[&"spine"] * Transform2D(0.0, Vector2(_slot(near, _side_c), 0.0)) * _about(_joints[up], q[ARM_N if near else ARM_F])
		m[low] = m[up] * _about(_joints[low], q[FORE_N if near else FORE_F])
	var staff := _staff(m[&"forearm_near"] * GRIP, q)
	# turned to us she holds it further from her: it must not stand before her face
	var before: float = maxf(0.0, sc) * float(_weights[&"idle"])
	var clear := Vector2(118.0 * before * absf(cc) * (1.6 if cc > 0.0 else 0.4), 0.0)
	# and carried round her: her arms and legs from joint to joint,
	var at := {}
	for near: bool in [true, false]:
		var tag := "near" if near else "far"
		var side := -1.0 if near else 1.0
		var up := StringName("arm_" + tag)
		var low := StringName("forearm_" + tag)
		var hand := GRIP if near else Vector2(738.0, 966.0)
		var a := _seen_at(m[up] * (_joints[up] as Vector2), _yaw[1].x, side, 78.0)
		var b := _seen_at(m[low] * (_joints[low] as Vector2), _yaw[1].x, side, 98.0)
		var c := _seen_at(m[low] * hand + (clear if near else Vector2.ZERO), _yaw[1].x, side, 108.0 + 64.0 * before if near else 108.0 * (1.0 - float(_weights[&"interact"])))          # what she reaches for is before her, not beside her
		at[up] = _laid(_joints[up], _joints[low], a, b, _side_c)
		at[low] = _laid(_joints[low], hand, b, c, _side_c)
		_leg(at, hips, near, Vector2(FOOT.x + (q[FOOT_NX] if near else q[FOOT_FX]), FOOT.y + (q[FOOT_NY] + gn if near else q[FOOT_FY] + gf) + air * (drop - LONG)), q[FOOT_NA] if near else q[FOOT_FA], air)
	at[&"staff"] = _laid(GRIP, TIP, _seen_at(staff * GRIP + clear, _yaw[1].x, -1.0, 108.0 + 64.0 * before), _seen_at(staff * TIP + clear * 1.1, _yaw[1].x, -1.0, 122.0 + 64.0 * before), _side_c)
	# her body upright round the axis: a bow to the front is a bow to the side only as far as we see her from the side
	var sink := (1.0 - absf(cc)) * (1.0 - cos(bow)) * 300.0 + sin(bow) * 300.0 * sc * TILT * 1.6
	var trunk := Transform2D(0.0, Vector2(q[SHIFT] * cc, drop)) * _about(Vector2(AXIS, _joints[&"spine"].y), bow * cc) * swell
	var flip_c := _mirror(_side_c)
	at[&"torso"] = trunk * flip_c
	at[&"skirt"] = Transform2D(0.0, Vector2(q[SHIFT] * cp, drop)) * _about(Vector2(AXIS, _joints[&"skirt"].y), bow * 0.35 * cp) * _mirror(_side_p)
	var neck_turn := bow * cc + (q[NECK] - _lean.x * 0.4) * cc
	var throat := trunk * Vector2(AXIS - 6.0 * cc, _joints[&"neck"].y) + Vector2(0.0, sink * 0.6)
	at[&"wrap"] = trunk.translated(Vector2(0.0, sink * 0.5 + clampf(_knees.x * 0.10, -7.0, 14.0))) * _about(Vector2(AXIS, 560.0), _bun.x * 0.10 * cc) * flip_c
	at[&"neck"] = _put(Vector2(AXIS - 6.0, _joints[&"neck"].y), throat, neck_turn, _side_c)
	var nod := q[HEAD] - _lean.x * 0.4 + _gaze
	var skull := throat + Vector2(10.0 * cc, _joints[&"head"].y - _joints[&"neck"].y).rotated(neck_turn) + Vector2(0.0, sink * 0.4 + nod * 74.0 * (1.0 - absf(ch)))
	var tilt := neck_turn + nod * ch
	at[&"head"] = _put(Vector2(AXIS + 4.0, _joints[&"head"].y), skull, tilt, _side_h)
	var knot: Vector2 = _joints[&"bun"] if _seen[&"bun"] == 0 else Vector2(AXIS - 150.0 * absf(ch), 392.0)
	var on := 0.0 if _seen[&"bun"] == 0 else -196.0 * (absf(ch) - cos(deg_to_rad(float(_seen[&"bun"]))))
	at[&"bun"] = (at[&"head"] as Transform2D) * Transform2D(0.0, Vector2(on, 0.0)) * _about(knot, _bun.x * (0.35 + 0.65 * absf(ch)))
	var hang: Transform2D = trunk * flip_c
	var load_ := hang * _about(Vector2(AXIS - 64.0 * absf(cc), 630.0), _basket.x * absf(cc))
	at[&"basket"] = load_ if _seen[&"basket"] == 0 else load_ * Transform2D(0.0, Vector2(-117.0 * absf(cc), -9.0 * (1.0 - absf(cc))))
	# stowed: slung through the straps, head up over the far shoulder
	var slung := lerpf(-0.30, -0.42, absf(cc))
	var stow: Transform2D = load_ * Transform2D(slung, Vector2(AXIS - 148.0 * absf(cc), 720.0) - GRIP.rotated(slung))
	var climbing: bool = _weights[&"climb"] + _weights[&"push"] + _weights[&"glide"] + _weights[&"swim"] + _weights[&"rest"] + _weights[&"swing"] > 0.5 and not _striking      # both hands busy: the staff rides on her back
	for s in _stowed: s.visible = climbing and _weights[&"rest"] < 0.5          # at rest it leans on the tree
	for s in _held: s.visible = not climbing

	var origin := Transform2D(0.0, -FOOT)
	for s: Dictionary in _sprites:
		var node := s.node as Sprite2D
		if not node.visible: continue
		var j: Transform2D = stow if s.stowed else at[s.name]
		node.transform = origin * j * Transform2D(0.0, Vector2(s.scale, s.scale), 0.0, s.at)
		if s.limb != 0:                                                # the far arm and leg lie in her shade, whichever they are just now
			var far := smoothstep(0.15, 0.9, (cc if s.of == 1 else cp) * s.limb)
			if absf(far - s.shade) > 0.004: s.shade = far; node.self_modulate = Color.WHITE.lerp(DUSK, far)
	_skirt_material.set_shader_parameter(&"sway", _sway.x / 3.0 * lerpf(0.4, 1.0, absf(cp)) + clampf(-_yaw[2].y * 0.028, -14.0, 14.0) * _side_p)
	_skirt_material.set_shader_parameter(&"lift", _lift.x / 3.0 * absf(cp))
	var nape := origin * hang * Vector2(AXIS - 48.0 * absf(cc), NAPE.y)
	var ct := cos(deg_to_rad(_trail.x))                             # it leaves her neck where it still hangs, not where she has turned to
	var back := nape + Vector2(-60.0 * ct, 6.0 + 60.0 * (1.0 - absf(ct)))
	_simulate_scarf(delta, global_transform * nape, global_transform * back)


static func _mirror(side: float) -> Transform2D: return Transform2D.IDENTITY if side > 0.0 else Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(2.0 * AXIS, 0))


## A painting by one of its points: that point there, turned so far, mirrored if she faces left.
static func _put(point: Vector2, there: Vector2, turn: float, side: float) -> Transform2D:
	var m := Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO)
	m.origin = there - m.basis_xform(point)
	return m


func _leg(at: Dictionary, hips: Transform2D, near: bool, ankle: Vector2, angle: float, air: float) -> void:
	var slot := Vector2(_slot(near, _side_p), 0.0)
	var hip := HIP_N if near else HIP_F
	var knee := KNEE_N if near else KNEE_F
	var rest := ANKLE_N if near else ANKLE_F
	var side := -1.0 if near else 1.0
	var yaw := _yaw[2].x
	var from := hips * (hip + slot)
	var reach := hip.distance_to(knee) + knee.distance_to(rest) - 1.0
	var i := 0 if near else 1
	var fy := _foot_yaw[i]
	var side_f := 1.0 if cos(deg_to_rad(fy)) >= 0.0 else -1.0
	ankle.y -= 52.0 * sin(PI * _foot_step[i])
	if from.distance_to(ankle) > reach:                              # leg too short: go up on the toes rather than float
		ankle = from + (ankle - from).normalized() * reach
	var s := _bend(from, from + (knee - hip), from + (rest - hip), ankle, -1.0)
	var bent := from + (knee - hip).rotated(s.x)
	var a := _seen_at(from, yaw, side, 36.0)
	var b := _seen_at(bent, yaw, side, 42.0)
	var there := _seen_at(ankle, yaw, side, 44.0)
	var c := _seen_at(ankle + Vector2((_slot(near, side_f) - _slot(near, _side_p)) * (1.0 - float(_weights[&"idle"]) - float(_weights[&"interact"])), 0.0), fy, side, 44.0)
	b += (c - there) * 0.5                                           # the knee goes half way with a foot that stayed behind
	var slope := _ground_slope(c.x - AXIS) * side_f * (1.0 - air) * (1.0 - clampf(absf(angle) * 1.5, 0.0, 1.0))
	var tag := "near" if near else "far"
	at[StringName("thigh_" + tag)] = _laid(hip, knee, a, b, _side_p)
	at[StringName("shin_" + tag)] = _laid(knee, rest, b, c, _side_p)
	# a foot points where it was set: from the side it is long, towards us short
	var along := absf(cos(deg_to_rad(fy)))
	var view: int = _seen[&"foot_near" if near else &"foot_far"]
	var roll := (angle + 0.30 * sin(PI * _foot_step[i])) * maxf(along, 0.15) + slope
	var f := Transform2D(0.0, Vector2(side_f * (along if view == 0 else 1.0), 1.0), 0.0, Vector2.ZERO) * Transform2D(roll, Vector2.ZERO)
	f.origin = c - f.basis_xform(rest)
	at[StringName("foot_" + tag)] = f
	var pivot := Vector2(BALL if angle > 0.0 else -HEEL, SOLE).rotated(angle + slope)
	foot_world[0 if near else 1] = global_transform * (c + Vector2(pivot.x * cos(deg_to_rad(fy)), pivot.y) - FOOT)


func _staff(hand: Vector2, q: PackedFloat32Array) -> Transform2D:
	var tip := Vector2(FOOT.x + q[STAFF_X], FOOT.y - 4.0 + q[STAFF_Y] + _ground_offset(q[STAFF_X] * cos(deg_to_rad(_yaw[1].x))) * (1.0 - q[AIR]))
	var reach := tip - hand
	var rest := TIP - GRIP
	var angle := lerp_angle(angle_difference(rest.angle(), reach.angle()), q[STAFF_A], q[CARRY])
	# the staff slides a little through the fist so its tip can stand exactly on the ground
	var slide := (clampf(reach.length() - rest.length(), -120.0, 90.0)) * (1.0 - q[CARRY])
	return Transform2D(angle, hand - (GRIP - rest.normalized() * slide).rotated(angle))


func _ground_offset(local_x: float) -> float:
	if not ground_height.is_valid(): return 0.0
	var x := global_position.x + local_x * UNIT
	return clampf((float(ground_height.call(x)) - global_position.y) / UNIT, -90.0, 90.0)


func _ground_slope(local_x: float) -> float:
	if not ground_height.is_valid(): return 0.0
	var x := global_position.x + local_x * UNIT
	return atan2(float(ground_height.call(x + 8.0)) - float(ground_height.call(x - 8.0)), 16.0)


# ------------------------------------------------------------------ cloth, face, steps

func reset_cloth() -> void:
	_face_now()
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
	var a_ := deg_to_rad(_trail.x)
	var thrown := sin(a_) * deg_to_rad(_trail.y) * 95.0               # carried round her by its own weight: it sweeps through before it streams the other way
	var calm_ := lerpf(0.30, 1.0, smoothstep(0.0, 0.7, absf(cos(a_))))
	var behind := cos(a_) + 0.45 * sin(a_) * sin(_time * 0.8)         # from the front it hangs at her back and drifts to one side and the other
	var carried := clampf(absf(_blown.x) * 1.15, 0.0, 1.0) * (1.0 - smoothstep(60.0, 330.0, rush))          # standing in the wind it goes where the wind goes, not where her back is
	behind *= 1.0 - carried
	_flutter += delta * (2.3 + rush * 0.022 + 5.0 * breeze)          # faster air, quicker ripples
	# the air is never even: it lets go, and takes hold again
	var gust := (0.62 + 0.38 * sin(_time * 0.83) * sin(_time * 0.37 + 1.1) + 0.24 * sin(_time * 2.3)) * (1.0 + 1.6 * breeze)
	var struck := _whip
	_whip = move_toward(_whip, 0.0, delta * 7.0)
	# what the air does to each link is the same for all the small steps of a frame
	var airs := PackedVector2Array()
	var drags := PackedFloat32Array()
	var weight := 520.0 + 3400.0 * (1.0 - calm_)
	for i in LINKS:
		var u := float(i) / (LINKS - 1)
		airs.append(Vector2(-behind * (128.0 + 60.0 * sin(_time * 1.7 - u * 3.0)) * gust, -84.0 * u * gust + (74.0 + rush * 0.86 + 70.0 * breeze) * sin(_flutter - u * 5.6) + 0.35 * rush * sin(_flutter * 1.9 - u * 9.0) * u) * (0.1 + 1.5 * u * u) * calm_ + Vector2(lerpf(150.0, 560.0, carried) * _blown.x * (0.35 + u) * (0.82 + 0.18 * sin(_time * 3.1 - u * 2.0)), 420.0 * carried * (1.0 - 0.45 * u)) + Vector2(thrown * u * 1.4, -absf(thrown) * 0.25 * u))
		drags.append(lerpf(2.3, 4.6, u))                               # heavy at her neck, light at the ends: they come later, and go further
	for k in steps:
		var a := from.lerp(anchor, float(k + 1) / steps)
		for i in range(1, LINKS):
			var p := _scarf[i]
			var v := (p - _scarf_old[i]) / h
			v += (Vector2(0.0, weight) + (airs[i] - v) * drags[i]) * h
			if struck > 0.0: v.y += struck * h * 5200.0 * sin(PI * clampf(float(i) / (LINKS - 1) * 1.6 - (1.0 - struck) * 0.9, 0.0, 1.0))      # her landing runs down it like a wave
			_scarf_old[i] = p
			_scarf[i] = p + v * h
		_scarf[0] = a
		_scarf_old[0] = a
		var out_ := a + (lead - a).normalized() * LINK
		for n in 6:
			_scarf[1] = _scarf[1].lerp(out_, 0.18)                       # it leaves the neck backwards
			for i in LINKS - 1:
				var here := _scarf[i]
				var d := _scarf[i + 1] - here
				var fix := d * (1.0 - LINK / maxf(0.001, d.length()))
				if i == 0: _scarf[1] -= fix
				else:
					fix *= 0.5
					_scarf[i] = here + fix
					_scarf[i + 1] -= fix
		for i in range(1, LINKS - 1):                                    # cloth has body: resist only sharp folds
			_scarf[i] = _scarf[i].lerp((_scarf[i - 1] + _scarf[i + 1]) * 0.5, 0.035)
	var back := global_transform.affine_inverse()
	var points := PackedVector2Array()
	for i in LINKS - 1:                                             # smooth curve through the chain
		var p0 := _scarf[maxi(0, i - 1)]
		var p3 := _scarf[mini(LINKS - 1, i + 2)]
		for s in 2: points.append(back * _scarf[i].cubic_interpolate(_scarf[i + 1], p0, p3, s / 2.0))
	points.append(back * _scarf[LINKS - 1])
	# gliding: the same scarf, grown, held overhead by its two ends
	var open: float = _weights[&"glide"]
	if open > 0.01:
		var from_hand := CORNER_BACK + Vector2(-26.0, -FOOT.y)
		var to_hand := CORNER_FRONT + Vector2(26.0, -FOOT.y)
		for i in points.size():
			var u := float(i) / (points.size() - 1)
			var t := PI * u
			var arch := from_hand.lerp(to_hand, u) + Vector2(-cos(t) * 150.0 * sin(t) - cos(t) * 90.0, -sin(t) * (430.0 * lerpf(0.55, 1.0, clampf(_sail.x, 0.0, 1.5)) * (1.0 + 0.05 * sin(_time * 2.3)) + 14.0 * sin(_time * 9.0 + u * 5.0)) - 22.0 * sin(2.0 * t) * sin(_time * 3.1))
			arch.x += sin(t) * (46.0 * _blown.x * _facing - 150.0 * _hangs.x * _facing)
			arch.x *= cos(deg_to_rad(_yaw[1].x))
			points[i] = points[i].lerp(arch, smoothstep(0.0, 1.0, open))
	for i in 7:
		var u := i / 6.0
		_folds.set_point_value(i, 1.0 - (0.24 * u * (0.5 + 0.5 * sin(_flutter * 0.8 - u * 6.5))) * (1.0 - open))
	for line in _scarf_lines:
		if not line.has_meta(&"width"):
			line.set_meta(&"width", line.width)
			line.width_curve = _folds
		line.width = float(line.get_meta(&"width")) * (1.0 + 0.9 * open)
		line.points = points


func _expression(delta: float, velocity: Vector2, grounded: bool, action: StringName, speed: float) -> void:
	var want := &"neutral"
	if action == &"climb" or (action == &"swim" and speed > 60.0): want = &"determined"
	elif action == &"push": want = &"effort" if heave.is_empty() or float(heave.drive) > 0.15 or float(heave.brace) > 0.6 else &"determined"
	elif action == &"swing": want = &"joyful" if speed > 520.0 else (&"effort" if float(_hung.load) > 1.9 else &"curious")
	elif action == &"interact": want = &"sad" if feeling == &"tired" else (&"worried" if feeling == &"afraid" else &"curious")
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
	for s: Dictionary in _sprites: if s.face: s.new_face = true; _changing = true          # _show_sides() finds it for the side we see


func _steps(before: float, walking: bool, speed: float) -> void:
	var duty := _duty(speed)
	for i in 2:
		var p := fposmod(phase + 0.5 * i, 1.0)
		var was := fposmod(before + 0.5 * i, 1.0)
		foot_contact[i] = walking and p < duty
		if walking and p < 0.2 and was > 0.8: footstep.emit(i, remap(clampf(speed, 0.0, run_speed), 0.0, run_speed, 0.3, 1.0))
