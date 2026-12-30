extends Node
## Everything that is felt in the hands goes through here. Nobody else touches a motor.
##
##   play(&"stone_answers", 0.8)            something happens: a signature from touch_score.gd, once
##   feel(&"push", 0.1, 0.3, &"grain")      something goes on: say it every frame; it melts away by itself as soon as nobody says it any more
##   still(1.5)                             nothing at all for so long. Only her grandmother's knock passes
##
## Two motors. The weak one is fast and fine: her own hands, cloth, light, living things. The strong one is slow and deep: weight, stone, water,
## and what is greater than she is. A signature is made of layers, [at, weak, strong, seconds, shape]; shapes are in _shape().
## What matters more pushes what matters less aside (rank 0 the place, 1 her body, 2 something happens, 3 a moment). Where several meet the greatest is
## felt and the others only colour it: added up they would be mud. What repeats, and what goes on for long, grows fainter, as skin does with all things.
##
## WHAT is felt, and where nothing is: touch_score.gd. Why: docs/HAPTICS.md. Nothing is ever told by touch alone (Xbox Accessibility Guideline 110).

signal felt(what: StringName, power: float)

const SETTINGS := "user://settings.cfg"
const USUAL := 7                         # the strength everything was composed for; 10 is stronger, 0 is off
const EVERY := 0.032                     # seconds between two messages to the motors
const GUARD := 0.16                      # each message lasts only this long: should the game stall, the controller falls silent by itself
# what a kind of controller needs. least: below this its weights do not turn (weak, strong). tick: the shortest pulse it can make. gain: how strong it is
const KINDS := [
	[["dualsense", "ps5", "edge wireless"], {name = "DualSense", least = Vector2(0.03, 0.03), tick = 0.030, gain = 0.86}],
	[["dualshock", "ps4", "ps3"], {name = "DualShock", least = Vector2(0.12, 0.10), tick = 0.050, gain = 0.92}],
	[["switch", "nintendo", "joy-con", "pro controller"], {name = "Nintendo", least = Vector2(0.05, 0.05), tick = 0.032, gain = 0.95}],
	[["steam"], {name = "Steam", least = Vector2(0.06, 0.06), tick = 0.032, gain = 1.10}],
	[["xbox", "xinput", "x-box", "microsoft"], {name = "Xbox", least = Vector2(0.09, 0.07), tick = 0.050, gain = 0.90}],
]
const ANY := {name = "", least = Vector2(0.10, 0.08), tick = 0.050, gain = 0.92}

var level := USUAL                       # 0..10
var land := true                         # what goes on for long: ground, water, wind, weight. Off: only what happens
var score: Node                          # touch_score.gd
var device := -1                         # the controller that was used last
var now := Vector2.ZERO                  # what the hands feel now (weak, strong), before the controller's own nature: 0..1
var sent := Vector2.ZERO                 # and what its motors were told
var place := {}                          # how this level is felt: touch_score.gd, PLACES
var weight := 1.0                        # share of the strong motor that is let through now: the past has none
var fine := 1.0                          # and of the weak one: under water nothing is fine
var calm := 1.0                          # and of everything below rank 3: near the Watcher her hands grow quiet
var mute := false                        # nothing, not even the knock
var _still := 0.0
var _playing: Array[Dictionary] = []
var _going := {}                         # name -> weak, strong, texture, now, age, said
var _last := {}                          # signature -> [when, how tired]
var _time := 0.0
var _wait := 0.0
var _hurry := false
var _kind: Dictionary = ANY
var _can := false
var _lamp := Color.BLACK                 # the light of a DualSense or DualShock
var _lamp_wait := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100                                        # after the level has said what goes on
	var f := ConfigFile.new()
	if f.load(SETTINGS) == OK:
		level = clampi(f.get_value("haptics", "level", USUAL), 0, 10)
		land = f.get_value("haptics", "land", true)
	Input.joy_connection_changed.connect(func(which: int, there: bool) -> void: if which == device: if there: _meet(which) else: device = -1; _can = false)
	score = (load("res://src/touch_score.gd") as GDScript).new()
	score.set(&"hands", self)
	add_child(score)


# ------------------------------------------------------------------ what can be said

## power: how much of it, 0..1.3.
func play(what: StringName, power := 1.0) -> void:
	var s: Dictionary = score.SIGNATURES[what]
	var rank: int = s.rank
	if mute or level == 0 or power <= 0.02 or get_tree().paused: return
	if _still > 0.0 and not s.get("passes", false): return
	if rank == 0 and not land: return
	var l: Array = _last.get(what, [-99.0, 0.0])
	var since: float = _time - l[0]
	if since < float(s.get("gap", 0.10)): return
	var tired: float = 0.0 if s.get("fresh", false) else clampf(l[1] - since / 6.0, 0.0, 0.6)
	_last[what] = [_time, tired + 0.16]
	power = minf(power, 1.3) * (1.0 - tired) * float(place.get(["land", "body", "events", "moments"][rank], 1.0))
	if _playing.size() >= 10: _playing.pop_front()
	_playing.append({layers = s.layers, rank = rank, age = 0.0, power = power, seconds = _length(s.layers), passes = s.get("passes", false), seed = randf() * 90.0})
	_hurry = true
	felt.emit(what, power)
	if rank >= 3 or s.get("phone", false): _phone(s.layers, power)


## weak, strong: 0..1. texture: steady, roll (water, thunder, something great moving), grain (stone on stone), flutter (cloth, breath). Say it every frame. keen: the hand never gets used to it.
func feel(what: StringName, weak: float, strong: float, texture := &"steady", keen := false) -> void:
	if not land or level == 0: return
	if not _going.has(what):
		if maxf(weak, strong) < 0.01: return
		_going[what] = {now = Vector2.ZERO, age = 0.0, seed = randf() * 90.0}
	var g: Dictionary = _going[what]
	g.goal = Vector2(weak, strong)
	g.texture = texture
	g.keen = keen
	g.said = _time


func still(seconds: float) -> void:
	_still = maxf(_still, seconds)
	_playing.assign(_playing.filter(func(p: Dictionary) -> bool: return p.passes))


func clear() -> void:
	_playing.clear()
	_going.clear()
	_still = 0.0
	calm = 1.0
	weight = 1.0
	fine = 1.0
	mute = false
	place = {}
	if now != Vector2.ZERO: now = Vector2.ZERO; _tell(true)


## Is anything going on under this name?
func feels(what: StringName) -> bool: return _going.has(what)


# ------------------------------------------------------------------ how it is mixed

static func _length(layers: Array) -> float: return layers.reduce(func(m: float, l: Array) -> float: return maxf(m, l[0] + maxf(l[3], 0.06)), 0.0)


## How much of a layer there is, t from 0 to 1.
func _shape(shape: StringName, t: float, seed_of: float) -> float:
	match shape:
		&"tap": return 1.0 if t < 0.45 else 1.0 - smoothstep(0.45, 1.0, t)          # it arrives, and is gone
		&"swell": return pow(sin(t * PI), 1.4)                                      # it comes and goes
		&"rise": return t * t * (1.0 - smoothstep(0.96, 1.0, t))                    # it gathers, and stops
		&"fall": return pow(1.0 - t, 1.6)                                           # it runs out
		&"roll": return smoothstep(0.0, 0.12, t) * pow(1.0 - t, 1.1) * (0.62 + 0.38 * _noise(_time * 5.0 + seed_of))
		&"grain": return smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.75, 1.0, t)) * _grain(seed_of)
		&"flutter": return sin(t * PI) * (0.35 + 0.65 * _grain(seed_of + 7.0))
	return 1.0


func _noise(t: float) -> float: return (sin(t * 1.7) + sin(t * 2.9 + 1.3) + sin(t * 4.3 + 4.1)) / 3.0


## Stone on stone does not hum: it catches and gives, at no even pace.
func _grain(seed_of: float) -> float:
	var step := floorf(_time * 13.0 + seed_of)
	return 0.25 + 0.75 * absf(fposmod(sin(step * 78.233 + seed_of) * 437.585, 1.0))


func _process(delta: float) -> void:
	delta = minf(0.1, delta / maxf(0.05, Engine.time_scale))                         # hands do not slow down when the picture does
	_time += delta
	_still = maxf(0.0, _still - delta)
	if get_tree().paused:
		if not _trying(): _playing.clear(); _going.clear()
	else: score.call(&"frame", delta)
	var least_rank := -1
	for p in _playing: p.age += delta; least_rank = maxi(least_rank, p.rank)
	_playing.assign(_playing.filter(func(p: Dictionary) -> bool: return p.age < p.seconds))
	var weak: Array[float] = []
	var strong: Array[float] = []
	for p in _playing:
		var aside: float = (1.0 if p.rank >= least_rank else 0.35) * (calm if p.rank < 3 else 1.0)
		var both := Vector2.ZERO
		for l: Array in p.layers:
			var t: float = (p.age - l[0]) / maxf(l[3], _kind.tick)
			if t < 0.0 or t >= 1.0: continue
			both = both.max(Vector2(l[1], l[2]) * _shape(l[4], t, p.seed))
		weak.append(both.x * p.power * aside)
		strong.append(both.y * p.power * aside)
	var aside_land := (0.35 if least_rank >= 2 else 1.0) * calm * float(place.get("land", 1.0))
	for k: StringName in _going.keys():
		var g: Dictionary = _going[k]
		var goal: Vector2 = g.goal if _time - g.said < 0.08 and _still <= 0.0 else Vector2.ZERO
		g.age += delta
		g.now = (g.now as Vector2).lerp(goal, 1.0 - exp(-(9.0 if goal > g.now else 6.0) * delta))
		if goal == Vector2.ZERO and (g.now as Vector2).length() < 0.012: _going.erase(k); continue
		var used := 1.0 if g.keen else lerpf(1.0, 0.40, smoothstep(2.0, 10.0, g.age))          # the hand gets used to it
		var texture := 1.0
		match g.texture:
			&"roll": texture = 0.66 + 0.34 * _noise(_time * 3.4 + g.seed)
			&"grain": texture = _grain(g.seed)
			&"flutter": texture = 0.3 + 0.7 * _grain(g.seed)
		weak.append(g.now.x * used * texture * aside_land)
		strong.append(g.now.y * used * texture * aside_land)
	now = Vector2(_together(weak) * fine, _together(strong) * weight).clampf(0.0, 1.0)
	if mute or level == 0: now = Vector2.ZERO
	_wait -= delta
	_tell(_hurry)
	_hurry = false
	_shine(delta)


## The greatest is felt; the others only colour it.
func _together(of: Array[float]) -> float:
	var most := 0.0
	var all := 0.0
	for v in of: most = maxf(most, v); all += v
	return most + minf((all - most) * 0.25, 0.15)


# ------------------------------------------------------------------ the controller

func _input(event: InputEvent) -> void:
	if (event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5) and event.device != device: _meet(event.device)


func _meet(which: int) -> void:
	if device >= 0 and device != which: Input.stop_joy_vibration(device)
	device = which
	sent = Vector2.ZERO
	_can = Input.has_joy_vibration(which)
	_kind = kind_of(Input.get_joy_name(which))
	_lamp = Color.BLACK


static func kind_of(name_of: String) -> Dictionary:
	for k: Array in KINDS: for word: String in k[0]: if name_of.to_lower().contains(word): return k[1]
	return ANY


## What the motors have to be told so that the hand feels this much.
func for_motors(v: Vector2) -> Vector2:
	var out := Vector2.ZERO
	for i in 2:
		var much: float = v[i] * _kind.gain * level / USUAL
		if much > 0.015: out[i] = minf(1.0, lerpf(_kind.least[i], 1.0, minf(1.0, much)))
	return out


func _tell(at_once := false) -> void:
	if _wait > 0.0 and not at_once: return
	var to := for_motors(now) if Controls.pad and _focused else Vector2.ZERO          # who plays with keys has the controller lying on the table
	if to == Vector2.ZERO and sent == Vector2.ZERO: return
	_wait = EVERY
	sent = to
	if device < 0: return
	if to == Vector2.ZERO: Input.stop_joy_vibration(device)
	else: Input.start_joy_vibration(device, to.x, to.y, GUARD)


var _focused := true


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED: _focused = false; _quiet()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED: _focused = true
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE: _quiet()


func _quiet() -> void:
	_playing.clear()
	_going.clear()
	sent = Vector2.ZERO
	if device >= 0: Input.stop_joy_vibration(device)


## A phone has one motor and lies in both hands: only what matters, one short touch of it. The same when a controller is joined to a phone, for Godot cannot
## reach the motors of a controller there.
func _phone(layers: Array, power: float) -> void:
	if not OS.has_feature("mobile"): return
	var most: Array = layers[0]
	for l: Array in layers: if maxf(l[1], l[2]) > maxf(most[1], most[2]): most = l
	var much := clampf(maxf(most[1], most[2]) * power * level / USUAL, 0.05, 0.8)
	Input.vibrate_handheld(int(clampf(most[3] * 420.0, 18.0, 260.0)), much)


## The light on the controller has the colour of where she is. Slowly: it is a lamp, not a signal.
func _shine(delta: float) -> void:
	_lamp_wait -= delta
	if _lamp_wait > 0.0 or device < 0 or not Controls.pad or not Input.has_joy_light(device): return
	_lamp_wait = 0.12
	var to: Color = score.call(&"lamp") if level > 0 else Color(0.10, 0.06, 0.02)
	var next := _lamp.lerp(to, 0.10)
	if maxf(maxf(absf(next.r - _lamp.r), absf(next.g - _lamp.g)), absf(next.b - _lamp.b)) < 0.003: return
	_lamp = next
	Input.set_joy_light(device, _lamp)


# ------------------------------------------------------------------ what the player chooses

var _try_left := 0.0


func _trying() -> bool:
	_try_left = maxf(0.0, _try_left - get_process_delta_time())
	return _try_left > 0.0


func turn(by: int) -> void:
	level = clampi(level + by, 0, 10)
	_keep()
	_try()


func toggle_land() -> void: land = not land; _keep()


## A short piece of the forest, to choose the strength by: her hand on stone, and what answers. Also while the game is paused.
func _try() -> void:
	_quiet()
	if level == 0: return
	_try_left = 0.9
	_playing.append({layers = score.SAMPLE, rank = 3, age = 0.0, power = 1.0, seconds = _length(score.SAMPLE), passes = true, seed = 1.0})
	_phone(score.SAMPLE, 1.0)


func _keep() -> void:
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("haptics", "level", level)
	f.set_value("haptics", "land", land)
	f.save(SETTINGS)


## In words, for the settings: what the game sees.
func said() -> String:
	if OS.has_feature("mobile"): return "the phone itself, and only for what matters"
	for d in Input.get_connected_joypads(): if Input.has_joy_vibration(d): return "found:  %s" % Input.get_joy_name(d).left(34)
	return "no controller that can vibrate was found" if Input.get_connected_joypads().is_empty() else "this controller cannot vibrate here"
