extends Sprite2D
## A grazing deer. Lifts its head when she comes near, runs when she comes nearer, and leaves the story.
## metadata/way: "steps" keeps to the ground ahead; "leap" clears the chasm she cannot.

const GRAZE := [0, 1]
const ALERT := 3
const RUN := 4                              # twelve pictures, one stride
const STRIDE := 440.0                       # px of land under it
const SPEED := 640.0
const LIFT := {&"steps": [], &"leap": [8560.0, 9300.0, 210.0, 646.0]}     # where a great leap starts, ends, and its height, and the ground beyond

var traveller: Traveller
var _way: StringName
var _phase := 0.0
var _speed := 0.0
var _wary := 0.0
var _fled := false
var _height := 0.0


func _ready() -> void:
	_way = StringName(get_meta(&"way"))
	_height = position.y


func _process(delta: float) -> void:
	if traveller == null: return
	var gap := position.x - traveller.position.x
	if not _fled:
		if gap < -60.0: return queue_free()          # she is already past (a loaded journey): it left long ago
		_wary = move_toward(_wary, 1.0 if gap < 560.0 else 0.0, delta * 2.5)
		_phase += delta
		frame = ALERT if _wary > 0.5 else GRAZE[int(_phase * 0.7) % 2]
		if gap < 330.0 or (gap < 460.0 and absf(traveller.velocity.x) > 300.0): _fled = true; _phase = 0.0; Sound.play_at(&"snort", position, 0.5, 1.0, 3); Sound.play_at(&"hooves", position, 0.75)
		return
	_speed = move_toward(_speed, SPEED, 1500.0 * delta)
	position.x += _speed * delta
	if _way == &"steps" and position.x > 2440.0:                    # into the shade of the hollow tree, before the wall (0.83)
		modulate = Color(0.25, 0.25, 0.25, 1.0).lerp(Color.WHITE, clampf((2560.0 - position.x) / 120.0, 0.0, 1.0)); modulate.a = clampf((2700.0 - position.x) / 130.0, 0.0, 1.0)
		if position.x > 2700.0: return queue_free()
	_phase += _speed * delta / STRIDE
	frame = RUN + int(_phase * 12.0) % 12
	var leap: Array = LIFT[_way]
	if not leap.is_empty() and position.x > leap[0] and position.x < leap[1]:
		var t: float = (position.x - leap[0]) / (leap[1] - leap[0])
		position.y = lerpf(_height, leap[3], t) - leap[2] * 4.0 * t * (1.0 - t)
		if t > 0.97: _height = leap[3]
		frame = RUN + (3 if t < 0.07 else (4 if t < 0.60 else (5 if t < 0.90 else 6)))
	else:
		var ground := _ground_ahead()
		_height = lerpf(_height, ground, 1.0 - exp(-13.0 * delta))
		position.y = _height
	if gap > 1100.0: queue_free()


## The highest ground just ahead, so it rises before a step instead of running into it.
func _ground_ahead() -> float:
	var best := 1e9
	for ahead: float in [0.0, 60.0, 130.0]:
		var q := PhysicsRayQueryParameters2D.create(Vector2(position.x + ahead, position.y - 420.0), Vector2(position.x + ahead, position.y + 420.0))
		q.exclude = [traveller.get_rid()]
		var hit := get_world_2d().direct_space_state.intersect_ray(q)
		if not hit.is_empty(): best = minf(best, (hit.position as Vector2).y)
	return _height if best > 1e8 else best + 3.0
