class_name TravellerPuppet
extends Node2D
## The Traveller's body: draws her and moves her.
##
## She is not put together from stiff pieces any more (0.87). Each arm and each leg is one painted skin that bends at its joint, her back curves, her dress hangs from her waist and goes over
## her knees, and the scarf and the ends of her belt are chains with a weight of their own (piece.gd, strand.gd). Under the open scarf the same cloth fills above her (_open_sail).
##
## Give it velocity, ground contact and an action every frame through [method advance].
## It never moves the character itself, so gameplay and animation can be tuned separately.
##
## Everything inside is in the drawing's own pixels (6 of them make 1 world pixel), with the
## bind pose, joints and part positions read from maiden.json (art/studio/maiden.py). Angles are radians,
## positive clockwise. Poses are plain arrays, so states blend by weighted average.
##
## She turns (docs/characters/TURNING.md). A pose is made as if seen from the side; then every joint is carried round her upright axis to where it is seen from
## before, behind or between, and each part that is not round takes the painting made for that side. Yaw, in degrees: 0 facing right, 90 facing us, 180 facing
## left, 270 (or -90) her back to us. Her head goes first, then her chest, then her hips. "near" in the names of parts and poses is her right side, "far" her left.

const UNIT := 1.0 / 6.0
const FOOT := Vector2(668.0, 1492.0)          # point of the drawing that sits on the node's origin
const DATA := "res://assets/characters/traveller/maiden.json"
const PICTURE := "res://assets/characters/traveller/maiden.webp"
const Piece := preload("res://src/piece.gd")
const Strand := preload("res://src/strand.gd")
const RIM := preload("res://shaders/rim.gdshader")

## One pose. Legs are stored as ankle targets, not angles: the knees are solved afterwards,
## so a planted foot stays planted whatever the body does.
enum { DROP, SHIFT, SPINE, NECK, HEAD, ARM_N, FORE_N, ARM_F, FORE_F, FOOT_NX, FOOT_NY, FOOT_NA, FOOT_FX, FOOT_FY, FOOT_FA,
	STAFF_A, STAFF_X, STAFF_Y, CARRY, AIR, TURN_C, TURN_P, WRIST_N, WRIST_F, PALMS, SIZE }
## STAFF_X, STAFF_Y: where the staff's tip should stand. CARRY 1 ignores the tip and holds it at STAFF_A instead.
## TURN_C, TURN_P: her shoulders and her hips turn against each other, degrees. WRIST: how far a hand bends. PALMS 1: her hands are open.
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
var _stowed: Array[Piece] = []
var _held: Array[Piece] = []
var _edges: Array[Piece] = []
var _rim: ShaderMaterial
var _lines := {}                              # joints of what is painted laid out straight
var _weights := {&"idle": 1.0, &"move": 0.0, &"air": 0.0, &"skid": 0.0, &"climb": 0.0, &"interact": 0.0, &"push": 0.0, &"glide": 0.0, &"swim": 0.0, &"ride": 0.0, &"rest": 0.0, &"swing": 0.0}
var _rates := {}                              # speed of change of each weight: states ease in as well as out
var _pose := PackedFloat32Array()
var _time := 0.0
var _facing := 1.0
var _action := &""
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
const FORMS := {&"head": Vector2(113.0, -31.0), &"torso": Vector2(84.0, 0.0), &"wrap": Vector2(94.0, 6.0), &"skirt": Vector2(120.0, 0.0)}      # half its width, and how far its middle stands before her axis
const CLOTH := Color(0.90, 0.855, 0.79)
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
var heave := {}                               # she has hold of a stone: how far her hands are on it, which way she goes with it, how far she has gone (traveller.gd)
var _hauls := 0.0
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
var _basket := Vector2.ZERO                  # it swings a little after her, and is heavy when it is full
var furled := false                          # she dives: the sail is drawn in (traveller.gd)
const BASKET := 1.26                         # so much larger than it was painted, from where it leans on her back
const BACK_OF := Vector2(604.0, 690.0)
var fill := 0.0                              # 0 empty, 1 as many flowers as it holds
var rider: Node2D                            # who sits in it (chick.gd). Its place is the rim; it looks back
var _bob := 0.0                               # running: 1 she sinks, -1 she rises
var _sunk := 0.0
var _lean := Vector2.ZERO
# what hangs from her: each a chain of points in world space
const LINKS := 12
var _whip := 0.0                              # what a landing sends through it
var _flutter := 0.0
var _scarf_chain := Strand.new()
var _belt: Array[Strand] = [Strand.new(), Strand.new()]
var _belt_skins: Array[Piece] = []
var _sash := Rect2()
var _scarf: PackedVector2Array:
	get: return _scarf_chain.pts
var _ribbons := {}                            # scarf: [[skin, half its height], ...]
var _sail_skins: Array[Piece] = []             # the far side of the open cloth, seen from below; its near side
var _unfurl := 0.0                            # 0: it trails. 1: it stands open above her
var _fists: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]          # where her hands are: right, left. In the drawing
var _ribs := PackedVector2Array()             # the open cloth on springs: how far each place of it is from where it should be, and how fast
var _hem := [Vector2.ZERO, Vector2.ZERO]      # her dress: how far its back and its front stand out, radians
var _fold := Vector2.ZERO                     # and how it swings as a whole
var _wrists: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _fore_was: Array[float] = [0.0, 0.0]
var _open_hand: Array[bool] = [false, true]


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
	_lines = data.lines
	for p: Dictionary in data.parts: _add(p)
	for s: Dictionary in _sprites: if s.name in [&"hand_near", &"hand_far"]: s.face = false
	_scarf_chain.n = LINKS
	_scarf_chain.link = float(_lines.scarf) * UNIT / (LINKS - 1)
	_scarf_chain.weight = 520.0
	_scarf_chain.drag = Vector2(3.4, 7.6)
	_scarf_chain.body = 0.030
	for b in _belt:
		b.n = 5
		b.link = 7.6
		b.weight = 1100.0
		b.drag = Vector2(3.0, 5.5)
		b.body = 0.05
	_ribs.resize(14)
	for s: Dictionary in _sprites: _named.get_or_add(s.name, []).append(s)
	for i in 2:
		var b := Piece.new()
		b.name = "belt_%d" % i
		b.lay(_atlas, 8, 1, _sash, Vector2.ZERO, 1.0)
		add_child(b)
		_belt_skins.append(b)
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


## How the rows of a net lie along a limb: close together where it bends.
const ARM_AT: Array[float] = [0.0, 110.0, 172.0, 200.0, 222.0, 243.0, 266.0, 296.0, 360.0, 900.0]
const LEG_AT: Array[float] = [0.0, 130.0, 262.0, 304.0, 334.0, 364.0, 396.0, 440.0, 540.0, 900.0]

func _add(p: Dictionary, stowed := false) -> void:
	var rect := Rect2(p.rect[0], p.rect[1], p.rect[2], p.rect[3])
	var at := Vector2(p.at[0], p.at[1])
	var k: float = p.k
	var view: int = int(p.view)
	var part := String(p.name)
	if part == "scarf" and p.layer == "fill": _sash = Rect2(rect.position + rect.size * Vector2(0.72, 0.30), rect.size * Vector2(0.28, 0.40))          # the ends of her belt are of the same cloth
	if part == "scarf":
		var skin := _skin("%s_%s" % [part, p.layer], 18, 2, rect, at, k)
		skin.material = _rim_of(p.layer, skin)
		_ribbons.get_or_add(part, []).append(skin)
		return
	if part == "sail":
		for i in 2:
			var skin := _skin("sail_%d" % i, 18, 4, rect, at, k)
			skin.hide()
			for j in 5: for c in 19: skin.uvs[j * 19 + c].y = (rect.position.y + rect.size.y * (lerpf(0.52, 0.0, j / 4.0) if i == 0 else lerpf(0.30, 1.0, j / 4.0))) / _atlas.get_size().y
			_sail_skins.append(skin)
		return
	var names: Array = {"arm": ["arm_near", "arm_far"], "leg": ["leg_near", "leg_far"], "foot": ["foot_near", "foot_far"], "fist": ["hand_near", "hand_far"], "palm": ["hand_near", "hand_far"]}.get(part, [part])
	for n: String in names:
		var shift := Vector2(46.0, 0.0) if n == "foot_far" else Vector2.ZERO
		var side := 1 if part == "palm" else view                         # a hand has two pictures: closed, open
		_views["%s/%s/%d/%s" % [n, p.layer, side, p.get("face", "")]] = [rect, at + shift, k]
		if side != 0: _seen[StringName(n)] = 0
		if side != 0 or p.has("face") and p.face != "neutral": continue
		var net := Vector2i(1, 1)
		if part == "arm": net = Vector2i(2, ARM_AT.size() - 1)
		elif part == "leg": net = Vector2i(2, LEG_AT.size() - 1)
		elif part == "torso": net = Vector2i(2, 6)
		elif part == "skirt": net = Vector2i(8, 5)
		var lines := PackedFloat32Array()
		if part in ["arm", "leg"]: for y: float in (ARM_AT if part == "arm" else LEG_AT): lines.append(clampf((y - at.y) / (rect.size.y * k), 0.0, 1.0))
		var s := _skin("%s_%s%s" % [n, p.layer, "_stowed" if stowed else ""], net.x, net.y, rect, at + shift, k, lines)
		if p.layer == "fill" and FORMS.has(StringName(part)):
			if _round == null:
				_round = ShaderMaterial.new()
				_round.shader = ROUND
			s.material = _round
		else: s.material = _rim_of(p.layer, s)
		_sprites.append({node = s, name = StringName(n), layer = p.layer, at = at + shift, scale = k, face = p.has("face"), stowed = stowed, view = 0, shade = -1.0,
			of = 0 if part in ["head", "bun"] else (2 if part in ["skirt", "leg", "foot"] else 1),          # turns with her head, chest or hips
			limb = 0.0 if p.layer != "fill" or not (n.ends_with("_near") or n.ends_with("_far")) else (1.0 if n.ends_with("_far") else -1.0)})
		# cream cloth takes more light than red did: it is held back, or a lamp would burn it out
		if p.layer == "fill" and part in ["torso", "skirt"]: s.self_modulate = CLOTH
		elif p.layer == "fill" and part == "arm":
			for q: Vector2 in s.rest: s.tones.append(CLOTH if q.y < 150.0 else Color.WHITE)
		if part == "staff":
			(_stowed if stowed else _held).append(s)
	if part == "staff" and not stowed: _add(p, true)


func _skin(called: String, c: int, r: int, rect: Rect2, at: Vector2, k: float, lines := PackedFloat32Array()) -> Piece:
	var s := Piece.new()
	s.name = called
	s.lay(_atlas, c, r, rect, at, k, lines)
	add_child(s)
	return s


func _rim_of(layer: String, s: Piece) -> ShaderMaterial:
	if layer != "outline": return null
	if _rim == null:
		_rim = ShaderMaterial.new()
		_rim.shader = RIM
	_edges.append(s)
	return _rim


# ------------------------------------------------------------------ light

## How the place she stands in falls on her. colour: overall light. sun, shade: the outline toward and away from the light.
## way: direction to the light. Without a call she keeps her plain ivory outline.
func light(colour: Color, sun: Color, shade: Color, way: Vector2) -> void:
	modulate = Color(colour, 1.0)
	for s in _edges:
		var local := (s.transform.affine_inverse().basis_xform(way).normalized() * way.length()).rotated(-s.turned)
		s.set_instance_shader_parameter(&"sun_edge", sun)
		s.set_instance_shader_parameter(&"shade_edge", shade)
		s.set_instance_shader_parameter(&"sun_way", local)


# ------------------------------------------------------------------ the frame

## action: &"" or &"climb" or &"interact". facing: +1 right, -1 left. wish: the direction being pressed, -1..1.
func advance(delta: float, velocity: Vector2, grounded: bool, facing: float, wish := 0.0, action := &"") -> void:
	if delta <= 0.0: return
	_action = action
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

	_hauls = move_toward(_hauls, float(heave.way) if not heave.is_empty() else 0.0, delta * 5.0)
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
			&"push": q = _haul() if not _heaved.is_empty() else _idle()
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
		_pose[DROP] += 128.0 * deep
		_pose[SPINE] += 0.40 * deep
		_pose[NECK] += 0.06 * deep
		_pose[HEAD] -= 0.10 * deep
		_pose[SHIFT] -= 40.0 * deep
		_pose[FOOT_FX] += 54.0 * deep * (1.0 - smoothstep(60.0, 300.0, speed))
		_pose[FOOT_NX] -= 46.0 * deep * (1.0 - smoothstep(60.0, 300.0, speed))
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
	var blow := smoothstep(0.0, 0.035, _strike_time) * (1.0 - smoothstep(0.27, 0.50, _strike_time))
	if blow > 0.0:
		var q := _blow()
		for i: int in [ARM_N, FORE_N, STAFF_A, CARRY, WRIST_N]: _pose[i] = lerpf(_pose[i], q[i], blow)
		for i: int in [ARM_F, FORE_F]: _pose[i] = lerpf(_pose[i], q[i], blow * 0.85)
		for i: int in [SPINE, HEAD, TURN_C, TURN_P]: _pose[i] += q[i] * blow
		# standing she steps into it; running, her legs go on
		var stands := blow * (1.0 - smoothstep(40.0, 190.0, speed)) * (1.0 if grounded and action == &"" else 0.0)
		_pose[DROP] += q[DROP] * blow * (1.0 if grounded else 0.0) * lerpf(0.35, 1.0, stands)
		_pose[SHIFT] += q[SHIFT] * stands
		for i: int in [FOOT_NX, FOOT_NY, FOOT_NA, FOOT_FX, FOOT_FY, FOOT_FA]: _pose[i] = lerpf(_pose[i], q[i], stands)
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
	_fold = _spring(_fold, clampf(-forward * 0.00034 - _accel * facing * 0.000045, -0.30, 0.20) + 0.16 * push + 0.035 * absf(_blown.x) * sin(_time * 5.1), 92.0, 7.2, delta)          # the cloth stays behind, and swings on
	_bun = _spring(_bun, clampf(forward * 0.0005 - velocity.y * 0.0002 + _accel * facing * 0.00006, -0.3, 0.34) + gust, 165.0, 6.6, delta)

	var sank := (_pose[DROP] - _sunk) / delta                             # every step is felt in what she carries
	_sunk = _pose[DROP]
	_bob = lerpf(_bob, clampf(sank / 1400.0, -1.0, 1.0) * float(_weights[&"move"]), 1.0 - exp(-30.0 * delta))
	_basket = _spring(_basket, clampf(_accel * facing * 0.00006 + velocity.y * 0.00012, -0.13, 0.15) + 0.05 * _bob - 0.030 * push, lerpf(130.0, 82.0, fill), lerpf(7.5, 5.0, fill), delta)          # full, it is slower and swings on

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
	_sail = _spring(_sail, (0.34 if furled else 1.0) if action == &"glide" else 0.0, 150.0, 8.5, delta)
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
	_basket.y += impact * 0.0035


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
	var c := _painted(_yaw[1].x + _pose[TURN_C] * _side_c)
	var p := _painted(_yaw[2].x + _pose[TURN_P] * _side_p)
	var want := {&"head": _nearest(h, HEADS, _seen[&"head"]), &"bun": _nearest(h, HEADS, _seen[&"bun"]), &"basket": 90 if absf(c) > 11.0 else 0, &"torso": _nearest(c, BODIES, _seen[&"torso"]), &"wrap": _nearest(c, BODIES, _seen[&"wrap"]),
		&"skirt": _nearest(p, BODIES, _seen[&"skirt"]), &"foot_near": _nearest(_painted(_foot_yaw[0]), FEET, _seen[&"foot_near"]), &"foot_far": _nearest(_painted(_foot_yaw[1]), FEET, _seen[&"foot_far"])}
	_bent[&"head"] = deg_to_rad(h - want[&"head"])
	_bent[&"torso"] = deg_to_rad(c - want[&"torso"])
	_bent[&"wrap"] = _bent[&"torso"]
	_bent[&"skirt"] = deg_to_rad(p - want[&"skirt"])
	want[&"hand_near"] = int(_open_hand[0])
	want[&"hand_far"] = int(_open_hand[1])
	if want != _seen or _changing:
		_changing = false
		for s: Dictionary in _sprites:
			if not want.has(s.name) or s.view == want[s.name] and not s.has("new_face"): continue
			var picture: Array = _picture(s, want[s.name])
			(s.node as Piece).show_picture(picture[0], picture[1], picture[2])
			s.at = picture[1]
			s.rect = picture[0]
			s.view = want[s.name]
			s.erase("new_face")
			s.erase("bent")
		for k: StringName in want: _seen[k] = want[k]
	for s: Dictionary in _sprites:
		if s.layer != "fill" or not FORMS.has(s.name): continue
		var rest: float = _bent[s.name]
		if s.has("bent") and absf(s.bent - rest) < 0.0015: continue
		var node := s.node as Piece
		if not s.has("bent"):
			var a: Rect2 = _picture(s, s.view)[0]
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


const PARTS := {arm_r = [&"hand_near", &"arm_near"], arm_l = [&"hand_far", &"arm_far"], leg_r = [&"foot_near", &"leg_near"], leg_l = [&"foot_far", &"leg_far"], body = [&"torso"], skirt = [&"skirt"], neck = [&"neck"], wrap = [&"wrap"], bun = [&"bun"], head = [&"head"], basket = [&"basket"], heap = [&"heap_1", &"heap_2"]}
const ORDERS := {
	right = ["sail_far", "arm_l", "leg_l", "stow", "basket", "heap", "rider", "scarf", "leg_r", "body", "skirt", "belt", "neck", "wrap", "bun", "head", "sail", "staff", "arm_r"],
	right_us = ["sail_far", "stow", "basket", "heap", "rider", "scarf", "arm_l", "leg_l", "leg_r", "body", "skirt", "belt", "neck", "wrap", "bun", "head", "sail", "staff", "arm_r"],
	us = ["sail_far", "stow", "basket", "heap", "rider", "scarf", "leg_l", "leg_r", "body", "skirt", "belt", "neck", "wrap", "bun", "head", "sail", "arm_l", "staff", "arm_r"],
	left_us = ["sail_far", "staff", "arm_r", "stow", "basket", "heap", "rider", "scarf", "leg_r", "leg_l", "body", "skirt", "belt", "neck", "wrap", "bun", "head", "sail", "arm_l"],
	left = ["sail_far", "staff", "arm_r", "leg_r", "stow", "basket", "heap", "rider", "scarf", "leg_l", "body", "skirt", "belt", "neck", "wrap", "bun", "head", "sail", "arm_l"],
	right_away = ["sail_far", "arm_l", "leg_l", "leg_r", "body", "skirt", "belt", "neck", "wrap", "head", "bun", "stow", "basket", "heap", "rider", "scarf", "sail", "staff", "arm_r"],
	away = ["sail_far", "staff", "arm_r", "arm_l", "leg_r", "leg_l", "body", "skirt", "belt", "neck", "wrap", "head", "bun", "stow", "basket", "heap", "rider", "scarf", "sail"],
	left_away = ["sail_far", "staff", "arm_r", "leg_r", "leg_l", "body", "skirt", "belt", "neck", "wrap", "head", "bun", "stow", "basket", "heap", "rider", "scarf", "sail", "arm_l"]}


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
	var shuts := _unfurl > 0.0 and _action != &"glide"                     # closing, all of it goes behind her
	var key := o + str(shuts)
	if key == _order: return
	_order = key
	var by := {}
	for s: Dictionary in _sprites: by.get_or_add("%s/%s%s" % [s.name, s.layer, "/stowed" if s.stowed else ""], []).append(s)
	var row: Array[Node] = []
	for s: Dictionary in _sprites: if s.layer == "outline": row.append(s.node)          # every ivory edge first: it goes round the whole figure
	for k: String in _ribbons: row.append(_ribbons[k][0])
	for g: String in ORDERS[o]:
		match g:
			"scarf": row.append(_ribbons[g][1])
			"rider": if is_instance_valid(rider): row.append(rider)
			"belt": row.append_array(_belt_skins)
			"sail_far":
				row.append(_sail_skins[0])
				if shuts: row.append(_sail_skins[1])
			"sail": if not shuts: row.append(_sail_skins[1])
			"stow", "staff": for s: Dictionary in by["staff/fill" + ("/stowed" if g == "stow" else "")]: row.append(s.node)
			_: for n: StringName in PARTS[g]: for s: Dictionary in by.get("%s/fill" % n, []): row.append(s.node)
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
	q[FORE_F] = -0.20 - breath * 0.025
	q[WRIST_F] = 0.10 + 0.05 * sin(_time * 0.9)
	q[TURN_C] = 5.0 + 3.0 * weight
	q[TURN_P] = -3.0 * weight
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
	var lift := lerpf(lerpf(14.0, 30.0, go), 236.0, r)
	var strike := lerpf(-0.32 * go, -0.16, r)
	var push := lerpf(0.80 * go, 1.22, r)
	var centre := lerpf(4.0, -52.0, r)                             # runners land closer under the body, and drive it from behind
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
	var walk_bob := 12.0 * go * cos(step - duty * TAU * 0.10)
	var run_bob := 44.0 * cos(step - duty * TAU)
	q[DROP] = lerpf(6.0 + 12.0 * go, 74.0, r) + 14.0 * sin(PI * r) + lerpf(walk_bob, run_bob, r)
	var swing := cos(phase * TAU)                                  # +1: near leg forward
	# hips and shoulders turn against each other, and her back takes up what is left
	q[TURN_P] = swing * lerpf(5.0 * go, 10.0, r)
	q[TURN_C] = -swing * lerpf(7.0 * go, 13.0, r)
	q[SHIFT] = 10.0 * r * sin(step + 0.5)
	q[SPINE] = lerpf(0.06 * go, 0.43, r) + sin(step + 0.4) * lerpf(0.016, 0.055, r)
	q[NECK] = lerpf(0.0, -0.13, r)
	q[HEAD] = lerpf(-0.03, -0.21, r) - sin(step - 0.2) * lerpf(0.012, 0.045, r)          # her eyes stay on the way: the head gives back what the back does
	q[ARM_N] = lerpf(0.13 * swing * go, -0.20 + 0.30 * swing, r)
	q[FORE_N] = lerpf(0.05 * swing * go, 0.02 + 0.10 * sin(step), r)
	q[ARM_F] = lerpf(0.06 - 0.50 * swing * go, 0.10 - 1.02 * swing, r)
	q[FORE_F] = lerpf(-0.20 - 0.20 * swing * go, -1.32 - 0.34 * swing, r)
	q[WRIST_F] = lerpf(0.10 * swing, -0.22, r)
	# the staff walks too: planted for half the cycle, in step with the far leg
	var sp := fposmod(phase + 0.5, 1.0)
	var reach := stance / duty * 0.52                           # exactly the ground covered while it stands
	if sp < 0.52: q[STAFF_X] = 214.0 + reach * (0.12 - sp / 0.52)
	else:
		var v := (sp - 0.52) / 0.48
		q[STAFF_X] = 220.0 + reach * lerpf(-0.88, 0.12, smoothstep(0.0, 1.0, v))
		q[STAFF_Y] = -52.0 * go * sin(PI * v)
	q[CARRY] = smoothstep(0.05, 0.6, r)
	q[STAFF_A] = 1.42 + 0.10 * sin(step + 0.6)
	return q


func _air(vy: float) -> PackedFloat32Array:
	var q := _blank()
	var rise := smoothstep(120.0, -420.0, vy)                      # 1 going up, 0 coming down
	var down := smoothstep(80.0, 620.0, vy)
	q[AIR] = 1.0
	var top := (1.0 - rise) * (1.0 - down)                          # over the top of it, where she weighs nothing
	q[SPINE] = lerpf(0.16, 0.32, rise) - 0.10 * down
	q[NECK] = lerpf(-0.05, -0.12, rise)
	q[HEAD] = lerpf(0.08, -0.26, rise) + 0.06 * down
	# off the ground one leg stays long behind her and the other knee comes up; over the top both are drawn in; coming down they reach for the ground
	q[FOOT_NX] = lerpf(-150.0, -268.0, rise) + 116.0 * down
	q[FOOT_NY] = lerpf(-196.0, -128.0, rise) + 92.0 * down
	q[FOOT_NA] = lerpf(0.86, 1.32, rise) - 0.55 * down
	q[FOOT_FX] = lerpf(122.0, 150.0, rise) - 26.0 * down
	q[FOOT_FY] = lerpf(-286.0, -322.0, rise) + 176.0 * down
	q[FOOT_FA] = lerpf(0.20, 0.52, rise) - 0.25 * down
	q[ARM_N] = lerpf(-0.50, -0.70, rise) - 0.25 * top
	q[FORE_N] = -0.22
	q[ARM_F] = lerpf(-0.95, -1.72, rise) + 0.55 * top - 0.62 * down
	q[FORE_F] = lerpf(-0.52, -0.30, rise) - 0.25 * down
	q[WRIST_F] = lerpf(0.20, -0.25, rise)
	q[TURN_C] = lerpf(0.0, 13.0, rise)
	q[TURN_P] = lerpf(0.0, -9.0, rise)
	q[CARRY] = 1.0
	q[STAFF_A] = lerpf(1.22, 1.34, rise)
	# her legs do not hang in the air like a picture: they go on a little, one against the other
	var tread := sin(_time * 6.2) * (1.0 - down)
	q[FOOT_NX] += 15.0 * tread
	q[FOOT_FX] -= 13.0 * tread
	q[FOOT_FY] += 9.0 * cos(_time * 6.2) * (1.0 - down)
	return q


func _skid() -> PackedFloat32Array:
	var q := _blank()
	q[DROP] = 112.0
	q[SHIFT] = -74.0
	q[SPINE] = -0.20
	q[NECK] = 0.05
	q[HEAD] = 0.20
	q[FOOT_NX] = -66.0
	q[FOOT_NY] = -SOLE - 12.0
	q[FOOT_NA] = 0.30
	q[FOOT_FX] = 214.0
	q[FOOT_FY] = -SOLE - 10.0
	q[FOOT_FA] = -0.36
	q[ARM_N] = -0.30
	q[ARM_F] = -1.05
	q[FORE_F] = -0.45
	q[WRIST_F] = -0.5
	q[TURN_C] = 12.0
	q[TURN_P] = -8.0
	q[STAFF_A] = 0.70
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
## Hands on a stone. She walks with it, forwards or backwards, with an even step: leaning a little into it when she pushes, a little away from it when she pulls.
func _haul() -> PackedFloat32Array:
	var h := _heaved
	var q := _idle()
	var on: float = h.on
	var lean := _hauls                                     # -1 pulls, 1 pushes, 0 only holds
	q[DROP] = lerpf(q[DROP], 62.0 + 46.0 * absf(lean), on)
	q[SHIFT] = lerpf(q[SHIFT], -46.0 - 84.0 * maxf(0.0, lean) + 22.0 * minf(0.0, lean), on)
	q[SPINE] = lerpf(q[SPINE], 0.30 + 0.36 * maxf(0.0, lean) + 0.52 * minf(0.0, lean), on)
	q[NECK] = lerpf(q[NECK], -0.06 - 0.06 * maxf(0.0, lean), on)
	q[HEAD] = lerpf(q[HEAD], -0.12 - 0.16 * maxf(0.0, lean) - 0.16 * minf(0.0, lean), on)
	q[PALMS] = 1.0 if lean > -0.3 else -1.0                # flat against it; pulling, her fingers close on its edge
	# her legs go by the way she has gone, so no foot ever slides
	var way := 84.0 / UNIT
	var p := fposmod(float(h.gone) / 84.0 * 0.62, 1.0)
	var walks := absf(lean)
	var near := _foot(fposmod(p + 0.10, 1.0), 0.62, way, 44.0, -0.06, 0.55 * maxf(0.0, lean) + 0.12)
	var far := _foot(fposmod(p + 0.60, 1.0), 0.62, way, 44.0, -0.06, 0.55 * maxf(0.0, lean) + 0.12)
	var middle := -40.0 - 150.0 * maxf(0.0, lean) - 66.0 * minf(0.0, lean)          # pushing, her feet are behind her weight; pulling, before it
	q[FOOT_NX] = lerpf(q[FOOT_NX], lerpf(-118.0, near.x + middle, walks), on)
	q[FOOT_NY] = lerpf(q[FOOT_NY], near.y * walks, on)
	q[FOOT_NA] = lerpf(q[FOOT_NA], near.z * walks, on)
	q[FOOT_FX] = lerpf(q[FOOT_FX], lerpf(40.0, far.x + middle, walks), on)
	q[FOOT_FY] = lerpf(q[FOOT_FY], far.y * walks, on)
	q[FOOT_FA] = lerpf(q[FOOT_FA], far.z * walks, on)
	var at := Vector2(FOOT.x + (h.hand as Vector2).x / UNIT - q[SHIFT], FOOT.y - (h.hand as Vector2).y / UNIT - q[DROP])
	var n := _arm_angles(at + Vector2(0.0, 26.0), true, q[SPINE])
	var f := _arm_angles(at + Vector2(4.0, -34.0), false, q[SPINE])
	q[ARM_N] = lerpf(q[ARM_N], n.x, on)
	q[FORE_N] = lerpf(q[FORE_N], n.y, on)
	q[ARM_F] = lerpf(q[ARM_F], f.x, on)
	q[FORE_F] = lerpf(q[FORE_F], f.y, on)
	q[CARRY] = 1.0
	return q


const CORNER_FRONT := Vector2(176.0, 272.0)   # where her fists hold the open scarf: x from the body line, y in the drawing
const CORNER_BACK := Vector2(-96.0, 262.0)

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
	var open := smoothstep(0.0, 0.7, _unfurl)
	var sinks := clampf((v.y - 90.0) / 240.0, 0.0, 1.0)
	swing *= 0.6
	q[SPINE] = 0.06 + 0.20 * lean + 0.020 * swing - 0.06 * sinks
	q[NECK] = -0.06
	q[HEAD] = -0.10 - 0.14 * lean + 0.16 * sinks
	# her hands take the cloth up from behind her shoulders, and hold it; they give a little with every breath of wind
	var tug := 7.0 * sin(_time * 2.9) + 5.0 * sin(_time * 4.7 + 1.0)
	var rise := Vector2(-60.0 * (1.0 - open), 150.0 * (1.0 - open))
	var a := _arm_angles(Vector2(FOOT.x + CORNER_BACK.x, CORNER_BACK.y + tug) + rise, true, q[SPINE])
	var b := _arm_angles(Vector2(FOOT.x + CORNER_FRONT.x, CORNER_FRONT.y - tug) + rise, false, q[SPINE])
	q[ARM_N] = a.x
	q[FORE_N] = a.y
	q[ARM_F] = b.x
	q[FORE_F] = b.y
	q[PALMS] = -1.0
	# one leg drawn up, one long behind: they trail, and change places slowly
	var change := 0.5 + 0.5 * sin(_time * 0.9)
	q[FOOT_NX] = -96.0 - 150.0 * lean + 20.0 * swing + 30.0 * change
	q[FOOT_NY] = -112.0 - 66.0 * lean - 34.0 * change + 40.0 * sinks
	q[FOOT_NA] = 0.95 - 0.25 * sinks
	q[FOOT_FX] = 30.0 - 84.0 * lean - 22.0 * swing - 34.0 * change
	q[FOOT_FY] = -214.0 - 48.0 * lean + 44.0 * change + 90.0 * sinks
	q[FOOT_FA] = 0.70 - 0.30 * sinks
	q[TURN_C] = 8.0 + 3.0 * swing
	q[TURN_P] = -6.0
	q[CARRY] = 1.0
	return q


func strike(kind: int) -> void:
	_strike_kind = kind
	_strike_time = 0.0


## The staff has weight: she draws it back, it goes, it does not stop where it has struck, and she comes up after it. (Struck is at 0.07 s: traveller.gd)
const WOUND := 0.045
const STRUCK := 0.125
const SPENT := 0.25
func _blow() -> PackedFloat32Array:
	var q := _blank()
	var t := _strike_time
	var wind_up := smoothstep(0.0, WOUND, t)
	var go := pow(clampf((t - WOUND) / (STRUCK - WOUND), 0.0, 1.0), 1.5)
	var on := 1.0 - pow(1.0 - clampf((t - STRUCK) / (SPENT - STRUCK), 0.0, 1.0), 2.0)          # and runs out
	var back := smoothstep(SPENT, 0.46, t)
	match _strike_kind:
		0:                                                                # from behind her shoulder, down before her
			q[STAFF_A] = lerpf(-1.25, 1.95, go) + 0.42 * on - 0.5 * back
			q[ARM_N] = lerpf(-2.72, -1.12, go) + 0.34 * on
			q[SPINE] = lerpf(-0.22, 0.38, go) + 0.10 * on
			q[TURN_C] = lerpf(-17.0, 15.0, go)
		1:                                                                # from low, up
			q[STAFF_A] = lerpf(2.62, -0.35, go) - 0.50 * on + 0.5 * back
			q[ARM_N] = lerpf(-0.30, -2.05, go) - 0.30 * on
			q[SPINE] = lerpf(0.42, -0.06, go) - 0.10 * on
			q[TURN_C] = lerpf(16.0, -12.0, go)
		_:                                                                # once all the way round
			q[STAFF_A] = lerpf(-1.25, TAU + 1.2, pow(clampf((t - WOUND) / (SPENT - WOUND), 0.0, 1.0), 1.15)) + 0.3 * back
			q[ARM_N] = lerpf(-2.3, -1.25, go)
			q[SPINE] = lerpf(-0.20, 0.34, go)
			q[TURN_C] = lerpf(-17.0, 17.0, go)
	q[TURN_P] = q[TURN_C] * -0.45
	q[FORE_N] = -0.30 * (1.0 - go) - 0.04
	q[WRIST_N] = lerpf(-0.35, 0.30, go)
	q[ARM_F] = lerpf(-0.9, 0.95, go)                                       # the other arm swings against it
	q[FORE_F] = lerpf(-0.5, -0.85, go)
	q[HEAD] = -q[SPINE] * 0.72
	q[DROP] = lerpf(34.0, 92.0, go) * (1.0 - 0.25 * on) * wind_up
	q[SHIFT] = lerpf(-46.0, 66.0, go)
	q[FOOT_NX] = lerpf(-70.0, -168.0, go)
	q[FOOT_NY] = -SOLE - 16.0 * go
	q[FOOT_NA] = 0.50 * go
	q[FOOT_FX] = lerpf(60.0, 196.0, go)
	q[FOOT_FY] = -SOLE - 46.0 * sin(PI * clampf((t - 0.02) / 0.10, 0.0, 1.0))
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
	q[DROP] += 104.0 * reach + 14.0 * gather
	q[SHIFT] += 30.0 * reach - 18.0 * gather
	q[SPINE] += 0.30 * reach - 0.08 * gather
	q[HEAD] += -0.16 * reach
	q[FOOT_NX] -= 74.0 * reach
	q[FOOT_NA] += 0.34 * reach
	q[FOOT_NY] -= 12.0 * reach
	q[FOOT_FX] += 62.0 * reach
	q[WRIST_F] = -0.20 * reach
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
	return Vector2(s.x, wrapf(s.y - s.x, 1.5 - TAU, 1.5))                 # an elbow bends one way only: blending from one pose into another, it never takes the long way round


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
	q[TURN_C] *= absf(cos(deg_to_rad(_yaw[1].x)))                     # seen from before or behind she stands straight
	q[TURN_P] *= absf(cos(deg_to_rad(_yaw[2].x)))
	_pose = q
	_show_sides()
	_arrange()
	var ch := cos(deg_to_rad(_yaw[0].x))                            # how much of the side view is left in each
	var yaw_c := _yaw[1].x + q[TURN_C] * _side_c                       # her shoulders and her hips turn against each other as she goes
	var cc := cos(deg_to_rad(yaw_c))
	var cp := cos(deg_to_rad(_yaw[2].x + q[TURN_P] * _side_p))
	var sc := sin(deg_to_rad(yaw_c))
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
	# and carried round her: her arms and legs from joint to joint, each in one skin
	var at := {}
	for near: bool in [true, false]:
		var tag := "near" if near else "far"
		var side := -1.0 if near else 1.0
		var up := StringName("arm_" + tag)
		var low := StringName("forearm_" + tag)
		var hand := GRIP if near else Vector2(738.0, 966.0)
		var a := _seen_at(m[up] * (_joints[up] as Vector2), yaw_c, side, 78.0)
		var b := _seen_at(m[low] * (_joints[low] as Vector2), yaw_c, side, 98.0)
		var c := _seen_at(m[low] * hand + (clear if near else Vector2.ZERO), yaw_c, side, 108.0 + 64.0 * before if near else 108.0 * (1.0 - float(_weights[&"interact"])))          # what she reaches for is before her, not beside her
		var i := 0 if near else 1
		_fists[i] = c
		var wrist := b.lerp(c, 0.835)
		_limb(up, a, b, wrist, _lines.arm, _side_c, 46.0)
		# her hand comes after her arm
		var fore := (c - b).angle()
		var turned := clampf(angle_difference(_fore_was[i], fore) / delta * -0.016, -0.55, 0.55)
		_fore_was[i] = fore
		_wrists[i] = _spring(_wrists[i], turned, 260.0, 19.0, delta)
		_open_hand[i] = q[PALMS] > 0.5 or not near and _unfurl < 0.3 and q[PALMS] > -0.5
		at[StringName("hand_" + tag)] = _put(Vector2(120.0, 60.0), wrist, fore - PI * 0.5 + _wrists[i].x + (q[WRIST_N] if near else q[WRIST_F]) * _side_c, _side_c)
		_leg(at, hips, near, Vector2(FOOT.x + (q[FOOT_NX] if near else q[FOOT_FX]), FOOT.y + (q[FOOT_NY] + gn if near else q[FOOT_FY] + gf) + air * (drop - LONG)), q[FOOT_NA] if near else q[FOOT_FA], air)
	at[&"staff"] = _laid(GRIP, TIP, _seen_at(staff * GRIP + clear, yaw_c, -1.0, 108.0 + 64.0 * before), _seen_at(staff * TIP + clear * 1.1, yaw_c, -1.0, 122.0 + 64.0 * before), _side_c)
	# her body upright round the axis: a bow to the front is a bow to the side only as far as we see her from the side
	var sink := (1.0 - absf(cc)) * (1.0 - cos(bow)) * 300.0 + sin(bow) * 300.0 * sc * TILT * 1.6
	var waist := Vector2(AXIS, _joints[&"spine"].y)
	var trunk := Transform2D(0.0, Vector2(q[SHIFT] * cc, drop)) * _about(waist, bow * cc) * swell
	var flip_c := _mirror(_side_c)
	var seat := Transform2D(0.0, Vector2(q[SHIFT] * cp, drop)) * _about(waist, bow * 0.22 * cp)
	_back(trunk * flip_c, seat * flip_c)
	_dress(delta, seat, cp, _side_p)
	var neck_turn := bow * cc + (q[NECK] - _lean.x * 0.4) * cc
	var throat := trunk * Vector2(AXIS - 6.0 * cc, _joints[&"neck"].y) + Vector2(0.0, sink * 0.6)
	at[&"wrap"] = trunk.translated(Vector2(0.0, sink * 0.5 + clampf(_knees.x * 0.10, -7.0, 14.0))) * _about(Vector2(AXIS, 560.0), _bun.x * 0.10 * cc) * flip_c
	at[&"neck"] = _put(Vector2(AXIS - 6.0, _joints[&"neck"].y), throat, neck_turn, _side_c)
	var nod := q[HEAD] - _lean.x * 0.4 + _gaze
	var skull := throat + Vector2(10.0 * cc, _joints[&"head"].y - _joints[&"neck"].y).rotated(neck_turn) + Vector2(0.0, sink * 0.4 + nod * 74.0 * (1.0 - absf(ch)))
	var tilt := neck_turn + nod * ch
	at[&"head"] = _put(Vector2(AXIS + 4.0, _joints[&"head"].y), skull, tilt, _side_h)
	# her bun on its spring: it nods after her as she runs, lands and turns. Where it sits is where it was tied
	var tied: Vector2 = _joints[&"bun"] if _seen[&"bun"] == 0 else Vector2(AXIS - 150.0 * absf(ch), 392.0)
	var on := 0.0 if _seen[&"bun"] == 0 else -196.0 * (absf(ch) - cos(deg_to_rad(float(_seen[&"bun"]))))
	at[&"bun"] = (at[&"head"] as Transform2D) * Transform2D(0.0, Vector2(on, 0.0)) * _about(tied, _bun.x * (0.35 + 0.65 * absf(ch)))
	# her basket on her back, hung from its strap
	var load_ := trunk * flip_c * _about(Vector2(AXIS - 64.0 * absf(cc), 630.0), _basket.x * absf(cc))
	load_ = load_ * Transform2D(0.0, Vector2(-34.0 * absf(cc), 6.0)) * Transform2D(0.0, BACK_OF) * Transform2D(0.0, Vector2(BASKET, BASKET), 0.0, Vector2.ZERO) * Transform2D(0.0, -BACK_OF)          # large enough to be seen past her arm, and to carry something
	var turned_: bool = _seen[&"basket"] != 0
	at[&"basket"] = load_ * Transform2D(0.0, Vector2(-117.0 * absf(cc), -9.0 * (1.0 - absf(cc)))) if turned_ else load_
	var lies := load_ * Transform2D(0.0, Vector2(127.0 * (1.0 - absf(cc)), 12.0 * (1.0 - absf(cc)))) * _about(Vector2(540.0, 656.0), 0.42 * (1.0 - absf(cc)))
	at[&"heap_1"] = lies
	at[&"heap_2"] = lies
	for s: Dictionary in _named[&"heap_1"] + _named[&"heap_2"]: s.node.visible = fill > 0.04 and (fill > 0.55) == (s.name == &"heap_2")
	if is_instance_valid(rider): rider.transform = Transform2D(0.0, -FOOT) * lies * Transform2D(0.0, Vector2(-1.0 / BASKET, 1.0 / BASKET), 0.0, Vector2(474.0, 668.0))          # it looks out backwards: there is its face, past her hair
	# stowed: slung across her back, its head up over the far shoulder
	var slung := lerpf(-0.30, -0.42 - 0.62 * float(_weights[&"glide"]), absf(cc))
	var stow: Transform2D = trunk * flip_c * Transform2D(slung, Vector2(AXIS - 112.0 * absf(cc), 720.0) - GRIP.rotated(slung))
	var climbing: bool = _weights[&"climb"] + _weights[&"push"] + _weights[&"glide"] + _weights[&"swim"] + _weights[&"rest"] + _weights[&"swing"] > 0.5 and not _striking      # both hands busy: the staff rides on her back
	for s in _stowed: s.visible = climbing and _weights[&"rest"] < 0.5          # at rest it leans on the tree
	for s in _held: s.visible = not climbing

	var origin := Transform2D(0.0, -FOOT)
	for s: Dictionary in _sprites:
		var node := s.node as Piece
		if s.limb != 0:                                                # the far arm and leg lie in her shade, whichever they are just now
			var far := smoothstep(0.15, 0.9, (cc if s.of == 1 else cp) * s.limb)
			if absf(far - s.shade) > 0.004: s.shade = far; node.self_modulate = Color.WHITE.lerp(DUSK, far)
		if not node.visible or not (s.stowed or at.has(s.name)): continue
		node.transform = origin * (stow if s.stowed else at[s.name] as Transform2D)
	# what comes after her
	var hang: Transform2D = trunk * flip_c
	var nape := origin * hang * Vector2(AXIS - 48.0 * absf(cc), NAPE.y)
	var ct := cos(deg_to_rad(_trail.x))                             # it leaves her neck where it still hangs, not where she has turned to
	_cloth(delta, global_transform * nape, Vector2(-ct, 0.12 + 1.0 - absf(ct)).normalized(), global_transform * (origin * seat * Vector2(AXIS - 62.0 * cp, 812.0)))
	_open_sail(delta, cc)


# ------------------------------------------------------------------ skins

## An arm or a leg, painted straight, laid along a - b - c. It does not break at the joint: it goes round it. lines: where its three joints are in the painting.
func _limb(name_: StringName, a: Vector2, b: Vector2, c: Vector2, lines: Array, mirrored: float, round_: float) -> void:
	var l0: float = lines[0]
	var l1: float = lines[1]
	var l2: float = lines[2]
	var u1 := (b - a).normalized() if a.distance_to(b) > 1.0 else Vector2.DOWN
	var u2 := (c - b).normalized() if b.distance_to(c) > 1.0 else u1
	var k1 := a.distance_to(b) / (l1 - l0)
	var k2 := b.distance_to(c) / (l2 - l1)
	var bent := absf(u1.angle_to(u2))
	var r := round_ * (1.0 + 0.5 * bent)
	var inner := signf(u1.cross(u2))                                 # on which side the two halves come together
	for s: Dictionary in _named[name_]:
		var skin := s.node as Piece
		for row in skin.rows + 1:
			var y := skin.rest[row * 3].y
			var at: Vector2
			var way: Vector2
			var mid := 0.0
			if y <= l1 - r: at = a + u1 * (y - l0) * k1; way = u1
			elif y >= l1 + r: at = b + u2 * (y - l1) * k2; way = u2
			else:
				var v := (y - l1 + r) / (2.0 * r)
				var p0 := b - u1 * r * k1
				var p2 := b + u2 * r * k2
				at = p0.lerp(b, v).lerp(b.lerp(p2, v), v)
				way = (u1 * k1).lerp(u2 * k2, v).normalized()
				if way == Vector2.ZERO: way = u1
				mid = sin(PI * v)
				at = at.lerp(b, 0.34 * mid)                             # bone: the knee stands out, it is no hose
			at -= FOOT
			var across := Vector2(way.y, -way.x)
			for c_ in 3:
				var out := (skin.rest[row * 3 + c_].x - 120.0) * mirrored
				if mid > 0.0: out *= 1.0 - 0.20 * mid * bent if out * inner < 0.0 else 1.0 + 0.07 * mid * bent          # inside the bend the flesh comes together
				skin.pts[row * 3 + c_] = at + across * out
		skin.turned = u1.angle() - PI * 0.5
		skin.queue_redraw()


## Her back: firm at the hips, carried along at the shoulders, and a curve between.
func _back(chest: Transform2D, hips: Transform2D) -> void:
	for s: Dictionary in _named[&"torso"]:
		var skin := s.node as Piece
		for i in skin.rest.size():
			var p := skin.rest[i]
			skin.pts[i] = (hips * p).lerp(chest * p, smoothstep(846.0, 628.0, p.y)) - FOOT
		skin.turned = chest.get_rotation() * 0.6
		skin.queue_redraw()


## Her dress hangs from her waist. Where a knee comes forward it goes over it, where a leg stays behind it is taken along; the rest is weight, air and a little delay.
func _dress(delta: float, seat: Transform2D, cp: float, side: float) -> void:
	var most := maxf(_thigh[0], _thigh[1])
	var least := minf(_thigh[0], _thigh[1])
	var air: float = _weights[&"air"] + _weights[&"glide"]
	var up := clampf(_last_velocity.y / 900.0, -0.6, 1.0) * air       # falling, it fills from below; rising, it lies close
	_hem[1] = _spring(_hem[1], clampf(most - 0.13, -0.10, 1.9) * 0.96 + 0.34 * maxf(0.0, up), 300.0, 19.0, delta)
	_hem[0] = _spring(_hem[0], clampf(least + 0.16, -1.25, 0.10) * 0.80 - 0.52 * maxf(0.0, up) - 0.16 * float(_weights[&"glide"]), 190.0, 13.0, delta)
	var front: float = _hem[1].x
	var back: float = _hem[0].x
	var floor_ := FOOT.y - 8.0
	for s: Dictionary in _named[&"skirt"]:
		var skin := s.node as Piece
		var n: int = skin.cols + 1
		for i in skin.rest.size():
			var p := skin.rest[i]
			var u := float(i % n) / skin.cols
			var v := clampf((p.y - 806.0) / 268.0, 0.0, 1.1)
			var hold := Vector2(AXIS + (u - 0.5) * 142.0, 806.0)
			var hangs := p - hold
			var w := smoothstep(0.0, 1.0, u)
			var swing := lerpf(back, front, w) + _fold.x * (0.9 - 0.35 * w) * v + 0.030 * sin(_time * 6.0 - u * 5.0 + phase * TAU) * v * (float(_weights[&"move"]) + absf(_blown.x) + air)
			var q := hold + hangs.rotated(-swing * smoothstep(0.0, 0.42, v) * absf(cp))
			if side < 0.0: q.x = 2.0 * AXIS - q.x
			q = seat * q
			if q.y > floor_: q.x += (q.y - floor_) * 0.55 * (u - 0.5); q.y = floor_ + (q.y - floor_) * 0.06          # on the ground it spreads
			skin.pts[i] = q - FOOT
		skin.queue_redraw()


static func _mirror(side: float) -> Transform2D: return Transform2D.IDENTITY if side > 0.0 else Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(2.0 * AXIS, 0))


## A painting by one of its points: that point there, turned so far, mirrored if she faces left.
static func _put(point: Vector2, there: Vector2, turn: float, side: float) -> Transform2D:
	var m := Transform2D(turn, Vector2.ZERO) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2.ZERO)
	m.origin = there - m.basis_xform(point)
	return m


var _thigh: Array[float] = [0.0, 0.0]
var _named := {}                              # the pieces by their name


func _leg(at: Dictionary, hips: Transform2D, near: bool, ankle: Vector2, angle: float, air: float) -> void:
	var slot := Vector2(_slot(near, _side_p), 0.0)
	var hip := HIP_N if near else HIP_F
	var knee := KNEE_N if near else KNEE_F
	var rest := ANKLE_N if near else ANKLE_F
	var side := -1.0 if near else 1.0
	var yaw := _yaw[2].x + _pose[TURN_P] * _side_p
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
	_thigh[i] = (bent - from).angle_to(Vector2.DOWN)                    # above 0: her knee is before her
	_limb(StringName("leg_" + tag), a, b, c, _lines.leg, _side_p, 62.0)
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
	var nape := global_position + Vector2(-12.0 * _facing, -142.0)
	_scarf_chain.reset(nape, Vector2(-0.93 * _facing, 0.36))
	for b in _belt: b.reset(global_position + Vector2(-10.0 * _facing, -112.0), Vector2.DOWN)
	_unfurl = 0.0


## The scarf and the ends of her belt: the same air, and each takes it in its own way.
func _cloth(delta: float, nape: Vector2, away: Vector2, hip: Vector2) -> void:
	if _scarf_chain.pts.size() != LINKS or _scarf_chain.pts[0].distance_to(nape) > 220.0: reset_cloth()        # teleported
	var rush := minf(_last_velocity.length(), 560.0) * (1.0 - 0.45 * float(_weights[&"air"]))
	var a_ := deg_to_rad(_trail.x)
	var thrown := sin(a_) * deg_to_rad(_trail.y) * 95.0               # carried round her by its own weight: it sweeps through before it streams the other way
	var calm_ := lerpf(0.30, 1.0, smoothstep(0.0, 0.7, absf(cos(a_))))
	var behind := cos(a_) + 0.45 * sin(a_) * sin(_time * 0.8)         # from the front it hangs at her back and drifts to one side and the other
	var carried := clampf(absf(_blown.x) * 1.15, 0.0, 1.0) * (1.0 - smoothstep(60.0, 330.0, rush))          # standing in the wind it goes where the wind goes, not where her back is
	behind *= 1.0 - carried
	_flutter += delta * (2.0 + rush * 0.020 + 5.0 * breeze)          # faster air, quicker ripples
	# the air is never even: it lets go, and takes hold again
	var gust := (0.62 + 0.38 * sin(_time * 0.83) * sin(_time * 0.37 + 1.1) + 0.24 * sin(_time * 2.3)) * (1.0 + 1.6 * breeze)
	_whip = move_toward(_whip, 0.0, delta * 7.0)
	var jolt := Vector2(0.0, 5200.0 * _whip)                          # her landing runs down it like a wave
	_scarf_chain.weight = lerpf(1180.0, 620.0, smoothstep(90.0, 380.0, rush)) + 3400.0 * (1.0 - calm_)          # cloth falls as soon as nothing carries it
	# in water nothing of her has weight: her scarf floats over her back and follows her
	var wet: float = _weights[&"swim"]
	if wet > 0.0:
		var flat := wet * clampf(absf(rotation) * 0.9, 0.0, 1.0)        # lying, her back is up
		_scarf_chain.weight = lerpf(_scarf_chain.weight, -420.0, wet)
		away = away.lerp(Vector2(-_side_c * 0.80, -0.60), flat).normalized()
	_scarf_chain.step(delta, nape, away, func(u: float) -> Vector2:
		return Vector2(-behind * (74.0 + 0.20 * rush + 46.0 * sin(_time * 1.3 - u * 3.0)) * gust, -52.0 * u * gust - 0.10 * rush * u + (46.0 + rush * 0.72 + 70.0 * breeze) * sin(_flutter - u * 5.2) + 0.30 * rush * sin(_flutter * 1.9 - u * 8.0) * u) * (0.1 + 1.5 * u * u) * calm_ + Vector2(lerpf(150.0, 560.0, carried) * _blown.x * (0.35 + u) * (0.82 + 0.18 * sin(_time * 3.1 - u * 2.0)), 420.0 * carried * (1.0 - 0.45 * u)) + Vector2(thrown * u * 1.4, -absf(thrown) * 0.25 * u), jolt)
	for i in 2:
		_belt[i].step(delta, hip + Vector2(3.0 * i * _facing, 1.0), Vector2(-0.35 * _facing, 0.94), func(u: float) -> Vector2:
			return Vector2(300.0 * _blown.x * (0.4 + u) - 20.0 * behind, (rush * 0.16 + 30.0 * absf(_blown.x)) * sin(_flutter * 1.3 - u * 4.0 + i * 1.9) * u), jolt * 0.8)
	var back := global_transform.affine_inverse()
	_scarf_line = _scarf_chain.curve(16)
	for i in _scarf_line.size(): _scarf_line[i] = back * _scarf_line[i]
	_ribbon(_ribbons.scarf, _scarf_line, float(_lines.scarf), -_side_c, 0.34)
	for i in 2:
		var line := _belt[i].curve(8)
		var skin := _belt_skins[i]
		for c in 9:
			var way := (line[mini(c + 1, 8)] - line[maxi(c - 1, 0)]).normalized()
			var off := Vector2(way.y, -way.x) / UNIT * (1.35 + 0.5 * c / 8.0)
			var here := back * line[c]
			skin.pts[c] = here - off
			skin.pts[9 + c] = here + off
		skin.queue_redraw()


var _scarf_line := PackedVector2Array()


## A strip painted straight, laid along a line. turns: how much of its edge it shows us where it flutters, and how dark it is there.
func _ribbon(skins: Array, line: PackedVector2Array, long_: float, side: float, turns: float) -> void:
	var last := line.size() - 1
	for s: Piece in skins:
		if turns > 0.0 and s.tones.size() != s.rest.size(): s.tones.resize(s.rest.size())
		var n: int = s.cols + 1
		for c in n:
			var u := (s.rest[c].x - 40.0) / long_
			var x := clampf(u, 0.0, 1.0) * last
			var k := mini(int(x), last - 1)
			var way := (line[mini(k + 2, last)] - line[maxi(k - 1, 0)]).normalized()
			if k + 1 < last: way = way.lerp((line[mini(k + 3, last)] - line[k]).normalized(), x - k).normalized()
			var here := line[k].lerp(line[k + 1], x - k) + way * (u - clampf(u, 0.0, 1.0)) * long_
			var wave := (0.5 + 0.5 * sin(_flutter * 0.8 - u * 6.5)) * clampf(u * 1.6, 0.0, 1.0)
			var across := Vector2(way.y, -way.x) * (1.0 - turns * wave) * -side
			for j in s.rows + 1:
				var i := j * n + c
				s.pts[i] = here + across * (s.rest[i].y - 100.0)
				if turns > 0.0:
					var g := 1.06 - 0.34 * wave * (1.0 if j > 0 else 0.2)
					s.tones[i] = Color(g, g, g)
		s.turned = (line[last / 2] - line[0]).angle() - PI
		s.queue_redraw()


# ------------------------------------------------------------------ the open scarf

## Seven places along it, from its front tip to its tail: px before her hands, px above them (up is less). Flying fast it streams; hanging still it stands over her like a tent.
## Its near edge goes through both her hands; the ridge is its back, arched by the wind; behind it its far edge, so that one looks up into it.
const NEAR_FAST: Array[Vector2] = [Vector2(520, 34), Vector2(178, 0), Vector2(26, -258), Vector2(-150, 0), Vector2(-420, -262), Vector2(-700, -18), Vector2(-1010, 44)]
const RIDGE_FAST: Array[Vector2] = [Vector2(505, -14), Vector2(352, -290), Vector2(110, -438), Vector2(-140, -452), Vector2(-430, -382), Vector2(-720, -196), Vector2(-1000, -34)]
const FAR_FAST: Array[Vector2] = [Vector2(500, 10), Vector2(290, -58), Vector2(60, -62), Vector2(-150, -70), Vector2(-430, -84), Vector2(-700, -6), Vector2(-985, 10)]
const NEAR_SLOW: Array[Vector2] = [Vector2(470, 110), Vector2(178, 0), Vector2(14, -222), Vector2(-150, 0), Vector2(-320, -168), Vector2(-430, 20), Vector2(-492, 132)]
const RIDGE_SLOW: Array[Vector2] = [Vector2(456, 64), Vector2(340, -250), Vector2(116, -410), Vector2(-110, -416), Vector2(-318, -296), Vector2(-430, -86), Vector2(-482, 84)]
const FAR_SLOW: Array[Vector2] = [Vector2(450, 84), Vector2(282, -40), Vector2(40, -66), Vector2(-120, -66), Vector2(-318, -52), Vector2(-418, 6), Vector2(-476, 104)]
const HELD := 7
var _stream := 0.0                            # 1: it streams


static func _along(k: PackedVector2Array, u: float) -> Vector2:
	var x := clampf(u, 0.0, 1.0) * (HELD - 1)
	var i := mini(int(x), HELD - 2)
	return k[i].cubic_interpolate(k[i + 1], k[maxi(0, i - 1)], k[mini(HELD - 1, i + 2)], x - i)


func _open_sail(delta: float, cc: float) -> void:
	var gliding: bool = _action == &"glide"
	_unfurl = move_toward(_unfurl, 1.0 if gliding else 0.0, delta / (0.42 if gliding else 0.40))
	var open := _unfurl > 0.005
	for s in _sail_skins: s.visible = open
	for s: Piece in _ribbons.scarf: s.visible = not open
	if not open: return
	var v := _last_velocity
	var fast := clampf(absf(v.x) / 400.0, 0.0, 1.0)
	_stream = lerpf(_stream, fast, 1.0 - exp(-3.4 * delta))
	var full := clampf(_sail.x, 0.0, 1.35) * lerpf(1.0, 0.86, clampf((v.y - 90.0) / 260.0, 0.0, 1.0)) * (1.0 + 0.10 * clampf(-v.y / 300.0, 0.0, 1.0))          # an upwind fills it, coming down it gives
	var lift := clampf(v.y / 320.0, -0.8, 1.0)
	var lag := clampf(-_accel * _facing * 0.055, -130.0, 130.0)
	var blow := _blown.x * _facing
	# every place of it is on a spring of its own: firm in her hands, loose at its tail
	for i in HELD:
		var u := float(i) / (HELD - 1)
		var loose := 0.15 + 0.85 * smoothstep(0.45, 1.0, u) + 0.25 * smoothstep(0.2, 0.0, u)
		var want := Vector2(lag * (0.25 + loose) + 90.0 * blow * loose + 26.0 * sin(_time * 2.1 - u * 4.0) * loose, (34.0 + 62.0 * _stream + 50.0 * absf(blow)) * sin(_time * (3.3 + 1.4 * _stream) - u * 6.2) * loose - 120.0 * lift * smoothstep(0.5, 1.0, u))
		var firm := lerpf(190.0, 52.0, clampf(loose, 0.0, 1.0))
		_ribs[HELD + i] += ((want - _ribs[i]) * firm - _ribs[HELD + i] * 2.0 * 0.42 * sqrt(firm)) * minf(delta, 0.033)
		_ribs[i] += _ribs[HELD + i] * minf(delta, 0.033)
	var front: Vector2 = _fists[1]
	var rear: Vector2 = _fists[0]
	var middle := (front + rear) * 0.5
	var near := PackedVector2Array()
	var ridge := PackedVector2Array()
	var far := PackedVector2Array()
	var wide := cc if absf(cc) > 0.16 else 0.16 * (1.0 if cc >= 0.0 else -1.0)
	var bank := 0.10 * _hangs.x * _facing + 0.05 * lift
	for i in HELD:
		var d := _ribs[i]
		var n_ := NEAR_SLOW[i].lerp(NEAR_FAST[i], _stream)
		var r_ := RIDGE_SLOW[i].lerp(RIDGE_FAST[i], _stream)
		var f_ := FAR_SLOW[i].lerp(FAR_FAST[i], _stream)
		var held := 1.0 if i == 1 or i == 3 else 0.0
		n_ = n_ + d * (1.0 - held) * (0.55 if i == 2 else 1.0)
		r_ = Vector2(r_.x, r_.y * full) + d * Vector2(1.0, 0.72)
		f_ = Vector2(f_.x, f_.y * lerpf(0.7, 1.0, full)) + d * Vector2(0.9, 0.85)
		near.append(middle + Vector2(n_.rotated(-bank).x * wide, n_.rotated(-bank).y) - FOOT)
		ridge.append(middle + Vector2(r_.rotated(-bank).x * wide, r_.rotated(-bank).y) - FOOT)
		far.append(middle + Vector2(f_.rotated(-bank).x * wide, f_.rotated(-bank).y) - FOOT)
	near[1] = front - FOOT + Vector2(0, -8)
	near[3] = rear - FOOT + Vector2(0, -8)
	for side in 2:
		var s := _sail_skins[side]
		if s.tones.size() != s.rest.size(): s.tones.resize(s.rest.size())
		var edge := far if side == 0 else near
		for j in 5:
			var w := j / 4.0
			for c in 19:
				var u := c / 18.0
				var top := _along(ridge, u)
				var low := _along(edge, u)
				low.y += (7.0 + 9.0 * _stream) * sin(_time * 9.0 - u * 15.0) * (0.25 + u) * (0.0 if absf(u - 0.1667) < 0.03 or absf(u - 0.5) < 0.03 else 1.0)
				var p := top.lerp(low, w)
				var belly := sin(PI * w)                                   # filled, not stretched: it bulges between its edges
				p += Vector2(0.0, -34.0 * belly * full) if side == 1 else Vector2(0.0, -12.0 * belly * full)
				# it does not open at once: her hands take the front of it up, and the wind runs down to its tail
				var e := smoothstep(0.0, 1.0, _unfurl * 1.75 - (u if gliding else 1.0 - u) * 0.75)          # and closing, what was before her goes first
				if e < 1.0:
					var x := u * (_scarf_line.size() - 1)
					var i := mini(int(x), _scarf_line.size() - 2)
					var way := (_scarf_line[i + 1] - _scarf_line[i]).normalized()
					p = (_scarf_line[i].lerp(_scarf_line[i + 1], x - i) + Vector2(way.y, -way.x) * (w - 0.5) * 100.0 * _side_c).lerp(p, e)
				var n := j * 19 + c
				s.pts[n] = p
				# folds: they run from her hands, and travel with the wind
				var fold := 0.5 + 0.5 * sin(u * 21.0 + 3.0 * sin(w * 2.2) - _time * 2.6)
				var grip := exp(-pow((u - 0.1667) * 9.0, 2.0)) + exp(-pow((u - 0.5) * 9.0, 2.0))
				var g: float = (lerpf(1.16, 0.90, w) - 0.13 * fold * (0.4 + 0.6 * w) - 0.16 * grip * w) if side == 1 else (lerpf(0.46, 0.64, w) - 0.07 * fold)
				g = lerpf(1.0, g, e)
				s.tones[n] = Color(g, g * lerpf(1.0, 0.94, e if side == 0 else 0.0), g)
		s.queue_redraw()
	# while it stands the thin end goes with it, so that closing it has somewhere to begin
	if _unfurl > 0.6:
		for i in LINKS:
			var u := float(i) / (LINKS - 1)
			var x := lerpf(0.46, 1.0, u)
			var p := global_transform * (_along(near, x).lerp(_along(ridge, x), 0.35))
			_scarf_chain.pts[i] = _scarf_chain.pts[i].lerp(p, 0.5) if i > 0 else _scarf_chain.pts[i]


func _expression(delta: float, velocity: Vector2, grounded: bool, action: StringName, speed: float) -> void:
	var want := &"neutral"
	if action == &"climb" or (action == &"swim" and speed > 60.0): want = &"determined"
	elif action == &"push": want = &"determined"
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
