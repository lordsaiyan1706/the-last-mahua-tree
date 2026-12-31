# No class_name: Godot learns those only when the editor has scanned the project, and a chapter must open right after an update. Use preload.
extends Sprite2D
## The old fish of the gorge. It lives in the dark hole at the left of the river bed, and that is where it swims: into the hidden river, to the cave (hollow.gd).
## Nobody says so. Who stays near it is waited for and pulled along; who swims on to the right is carried through the dark; who turns away is let go. (0.66)

const HOME := [Vector2(3700, 1500), Vector2(3540, 1900), Vector2(3240, 2110), Vector2(2840, 2150), Vector2(2470, 2090), Vector2(2080, 2175), Vector2(1760, 2100), Vector2(1580, 2010)]
const EAST := [Vector2(3960, 1610), Vector2(4300, 1640), Vector2(4570, 1500), Vector2(4860, 1610), Vector2(5160, 1620), Vector2(5380, 1400), Vector2(5330, 1130)]
const PULL := 430.0
var traveller: Traveller
var lamp: Dictionary                     # its glow
var way: StringName = &"home"            # home, east, out
var has_led := false                     # once through the dark to the right
var _at := 0
var _shy := false                        # it has just led her: now it waits until she has been away
var _ashore := false                     # she has been in the cave: it will see her out
var _velocity := Vector2.ZERO
var _time := 0.0


func _ready() -> void: position = HOME[0]


func reset() -> void:
	_lead(&"home")
	_shy = false
	_ashore = false
	position = HOME[0]
	_velocity = Vector2.ZERO


func points() -> Array:
	match way:
		&"east": return EAST
		&"out":
			var back := HOME.duplicate()
			back.reverse()
			return back
	return HOME


func _lead(to: StringName) -> void:
	way = to
	_at = 0


func _process(delta: float) -> void:
	if traveller == null: return
	_time += delta
	var she := traveller.position + Vector2(0, -98)
	var here := traveller.swimming and she.x < 5620.0 and (she.x > 3300.0 or she.y > 1780.0)
	var gap := position.distance_to(she)
	_choose(she, here, gap)
	var path := points()
	if here and gap < 350.0 and _at < path.size() - 1 and position.distance_to(path[_at]) < 100.0 and not _shy: _at += 1; if _at in [1, 2, 4]: Sound.play(&"stroke", 0.7, 0.55)
	var goal: Vector2 = path[_at] + Vector2(sin(_time * 0.8) * 26.0, sin(_time * 1.3) * 16.0)
	var fast := (430.0 if gap < 700.0 else 640.0) if here else 170.0
	_velocity = _velocity.lerp((goal - position).limit_length(fast) * (1.0 if (goal - position).length() > 60.0 else 0.6), 1.0 - exp(-1.9 * delta))
	position += _velocity * delta
	if absf(_velocity.x) > 26.0: flip_h = _velocity.x < 0.0
	rotation = lerpf(rotation, clampf(_velocity.y * 0.0011, -0.4, 0.4) * (-1.0 if flip_h else 1.0), 0.08)
	frame = [0, 1, 2, 1][int(_time * (2.2 + _velocity.length() * 0.014)) % 4]
	if not lamp.is_empty():
		lamp.at = position
		lamp.sprites[0].position = position
		lamp.power = lerpf(lamp.power, 0.75 + 0.15 * sin(_time * 1.7), 0.04)
	# in its wake the water carries her, if that is where she wants to go
	var to := signf(_velocity.x)
	var behind := (position - she).dot(Vector2(to, 0.0)) > -60.0 or absf(_velocity.y) > absf(_velocity.x) * 1.4
	var willing: bool = traveller.facing == to or absf(traveller.velocity.x) < 60.0
	traveller.wake = Vector2(to, clampf(_velocity.y / maxf(1.0, _velocity.length()), -0.5, 0.5)) * PULL if here and _velocity.length() > 90.0 and gap < 440.0 and behind and willing else Vector2.ZERO


## Where it goes is where she seems to want to go.
func _choose(she: Vector2, here: bool, gap: float) -> void:
	if _shy and gap > 720.0: _shy = false
	if she.x < 1450.0 and she.y > 1300.0 and she.y < 2100.0: _ashore = true
	match way:
		&"home":
			if _ashore:
				if here and she.x > 1500.0 and traveller.facing > 0.0: _ashore = false; _shy = false; _lead(&"out")
			elif here and she.x > 4250.0:
				_lead(&"east")
				_shy = false
				while _at < EAST.size() - 1 and EAST[_at].x < she.x + 60.0: _at += 1
			elif _at > 0 and gap > 1300.0: _at = 0                          # she is not coming
		&"out":
			if she.x < 1450.0: _lead(&"home"); _at = HOME.size() - 1; _ashore = true
			elif _at == HOME.size() - 1 and position.distance_to(HOME[0]) < 120.0 or not here and she.x > 3300.0: _lead(&"home"); _shy = true
		&"east":
			if _at == EAST.size() - 1 and (position.distance_to(EAST[-1]) < 110.0 or not traveller.head_under): has_led = true; _shy = true; _lead(&"home")
			elif here and she.x < 3900.0 or not here and gap > 900.0: _lead(&"home")
