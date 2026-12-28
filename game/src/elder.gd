# No class_name: Godot learns those only when the editor has scanned the project, and a chapter must open right after an update. Use preload.
extends Sprite2D
## The old fish of the gorge. It goes ahead through the dark, its scales glowing, waits for her, and lets her swim in its wake.

const WAY := [Vector2(3640, 1430), Vector2(3960, 1610), Vector2(4300, 1640), Vector2(4570, 1500), Vector2(4860, 1610), Vector2(5160, 1620), Vector2(5380, 1400), Vector2(5330, 1130)]
const PULL := 430.0
var traveller: Traveller
var lamp: Dictionary                     # its glow
var _at := 0
var _velocity := Vector2.ZERO
var _time := 0.0
var _done := false


func _ready() -> void: position = WAY[0]


func reset() -> void:
	if _done: return
	_at = 0
	position = WAY[0]
	_velocity = Vector2.ZERO


func _process(delta: float) -> void:
	if traveller == null: return
	_time += delta
	var she := traveller.position + Vector2(0, -98)
	var here := traveller.swimming and she.x > 3300.0 and she.x < 5620.0
	var gap := position.distance_to(she)
	if here and not _done and gap < 330.0 and _at < WAY.size() - 1 and position.distance_to(WAY[_at]) < 90.0: _at += 1; if _at in [2, 4]: Sound.play(&"stroke", 0.7, 0.55)
	if _at == WAY.size() - 1 and (position.distance_to(WAY[-1]) < 110.0 or not traveller.head_under): _done = true
	var goal: Vector2 = WAY[_at] + Vector2(sin(_time * 0.8) * 26.0, sin(_time * 1.3) * 16.0)
	if _done: goal = Vector2(4400, 1720)                     # its work done, it sinks back into the deep
	var fast := 430.0 if here else 160.0
	_velocity = _velocity.lerp((goal - position).limit_length(fast) * (1.0 if (goal - position).length() > 60.0 else 0.6), 1.0 - exp(-1.9 * delta))
	position += _velocity * delta
	if absf(_velocity.x) > 26.0: flip_h = _velocity.x < 0.0
	rotation = lerpf(rotation, clampf(_velocity.y * 0.0011, -0.4, 0.4) * (-1.0 if flip_h else 1.0), 0.08)
	frame = [0, 1, 2, 1][int(_time * (2.2 + _velocity.length() * 0.014)) % 4]
	if not lamp.is_empty():
		lamp.at = position
		lamp.sprites[0].position = position
		lamp.power = lerpf(lamp.power, 0.0 if _done and position.y > 1690.0 else 0.75 + 0.15 * sin(_time * 1.7), 0.04)
	# in its wake the water carries her
	var behind := (position - she).dot(Vector2(signf(_velocity.x), 0.0))
	traveller.wake = Vector2(PULL, 0.0) * signf(_velocity.x) if here and not _done and _velocity.length() > 90.0 and gap < 440.0 and behind > -60.0 else Vector2.ZERO
