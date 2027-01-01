# No class_name on purpose: see bloom.gd.
extends RefCounted
## The one wind of a place (0.75). It has a direction that turns slowly, a strength that comes and goes, calms in which nearly nothing moves,
## and gusts that travel: what stands first in their way bends first. It also knows the winds that stay where they are (behind a screen, across a gap).
## Nothing here moves a plant. It tells the shaders what the air does (gust_a, gust_b, wind_now, draft); every plant answers in its own way
## (flora.gd says how heavy it is, shaders/depth.gdshader works it out). Petals, dust and her scarf ask the same wind.

## Three weathers (0.87). breeze: between what and what it wanders. force: how hard the gusts are. every: seconds between them. swing: how often it turns round.
const WEATHERS := {
	&"calm": {breeze = Vector2(0.05, 0.22), force = Vector2(0.22, 0.45), every = Vector2(13.0, 24.0), swing = 0.10},          # a thread of hair, the end of the scarf
	&"breeze": {breeze = Vector2(0.38, 0.85), force = Vector2(0.45, 0.85), every = Vector2(7.0, 15.0), swing = 0.18},        # cloth flows, grass and flowers bow
	&"strong": {breeze = Vector2(0.95, 1.35), force = Vector2(0.90, 1.20), every = Vector2(4.0, 8.0), swing = 0.05}}         # everything leans, leaves fly
var weather := &"breeze"
const SPEED := 1500.0                    # px per second a gust travels
const FAR := 2600.0                      # px outside the picture where it begins
var level := 0.45                        # the breeze: 0 not a leaf, 1 fresh
var way := 1.0                           # -1 from the right, 1 from the left, and everything between while it turns
var drift := 0.0                         # px the air has gone by: what the breeze is made of travels with it
var shelter := 0.0                       # 0 under the sky, 1 in a cave
var gusts: Array[Dictionary] = [{x = 0.0, way = 1.0, force = 0.0, hold = 1.0, age = 1e3}, {x = 0.0, way = 1.0, force = 0.0, hold = 1.0, age = 1e3}]
var _last := 0                           # which of the two came last
var _wish := 0.45
var _turn := 1.0
var _for := 6.0                          # seconds until the breeze changes its mind
var _draft := Vector4(0, 0, 1, 0)


## It sets out at the edge of the picture. The older of the two before it has long been still by then.
func gust(force: float, eye: float, from_left := true) -> void:
	_last = 1 - _last
	var w := 1.0 if from_left else -1.0
	gusts[_last] = {x = eye - w * FAR, way = w, force = force, hold = randf_range(0.9, 2.2) * (0.6 + 0.4 * force), age = 0.0}
	_turn = w


## The weather turns. It is not there at once: the air takes its time (level follows slowly).
func becomes(what: StringName) -> void:
	if what == weather: return
	weather = what
	_for = minf(_for, 0.5)


func next_gust() -> float: return randf_range(WEATHERS[weather].every.x, WEATHERS[weather].every.y)
func gust_of() -> float: return randf_range(WEATHERS[weather].force.x, WEATHERS[weather].force.y)
func newest() -> Dictionary: return gusts[_last]
## Seconds since the newest gust reached x. Below zero: it is still on its way.
func since(x: float) -> float: return (gusts[_last].x - x) * gusts[_last].way / SPEED if gusts[_last].age < 60.0 else 1e3


## How hard the gusts press at x now, 0..1. It comes quickly and goes slowly, as wind does.
func at(x: float) -> float:
	var sum := 0.0
	for g in gusts:
		if g.force <= 0.0: continue
		var t: float = (g.x - x) * g.way / SPEED
		sum += g.force * smoothstep(-0.15, 0.30, t) * (1.0 - smoothstep(g.hold, g.hold + 1.4, t))
	return minf(1.2, sum) * (1.0 - 0.9 * shelter)


func frame(delta: float, eye: Vector2, calm: float, winds: Array) -> void:
	_for -= delta
	if _for <= 0.0:                                                # now and then it drops altogether: then one sees that it was there
		_for = randf_range(7.0, 16.0)
		var w: Dictionary = WEATHERS[weather]
		_wish = randf_range(0.04, 0.14) if randf() < 0.22 and weather != &"strong" else randf_range(w.breeze.x, w.breeze.y)
		if randf() < float(w.swing): _turn = -_turn
	level = lerpf(level, _wish * calm, 1.0 - exp(-0.35 * delta))
	way = move_toward(way, _turn, delta * 0.22)
	drift += (160.0 + 420.0 * level) * way * delta
	for g in gusts:
		g.age += delta
		g.x += g.way * SPEED * delta
		if g.age > 60.0: g.force = 0.0
	# the one wind of its own that is nearest to the picture
	var best := Vector4(eye.x, eye.y, 1.0, 0.0)
	var near := 3200.0
	for w: Vector4 in winds:
		var d := absf(w.x - eye.x) - w.z
		if d < near: near = d; best = w
	if absf(best.x - _draft.x) > 400.0 and absf(_draft.w) > 0.01: _draft.w = move_toward(_draft.w, 0.0, delta * 1.6)          # it does not jump from one to the other
	else: _draft = Vector4(best.x, best.y, best.z, lerpf(_draft.w, best.w, 1.0 - exp(-3.0 * delta)))
	_tell()


func _tell() -> void:
	var open := 1.0 - 0.9 * shelter
	for i in 2: RenderingServer.global_shader_parameter_set([&"gust_a", &"gust_b"][i], Vector4(gusts[i].x, gusts[i].way, gusts[i].force * open, gusts[i].hold))
	RenderingServer.global_shader_parameter_set(&"wind_now", Vector3(level * open, way, drift))
	RenderingServer.global_shader_parameter_set(&"draft", _draft)


func still() -> void:
	for g in gusts: g.force = 0.0
	_draft.w = 0.0
	level = 0.4
	drift = fmod(drift, 100000.0)
	shelter = 0.0
	_tell()
