extends Node
## What is felt, when, and where nothing is. haptics.gd plays it.
##
## 1. SIGNATURES  what each thing feels like
## 2. HEARD       most of them begin with the sound of the same thing (Sound.began), so that ear and hand can never disagree
## 3. frame()     what goes on: read from her and from the level, every frame. Levels need to know nothing about it
## 4. PLACES      how much of each there is in each level
##
## Rules, for whoever adds something (docs/HAPTICS.md):
##   - Nothing is felt that is not also seen or heard.
##   - Only her grandmother's knock beats like a knock (two quick, one after a breath). Nothing else may come in quick pairs: no heartbeat.
##   - Walking on known ground, jumping on level ground, gliding in still air, flowers and menus are not felt. Neither is anything near Baghdev, nor while she hums.
##   - What is greater than she is, is slow. What frightens takes something away: near the Watcher her own hands grow quiet, and only its weight is left.

# [at, weak, strong, seconds, shape]. rank: 0 the place, 1 her body, 2 something happens, 3 a moment. gap: never sooner again (s). fresh: never grows tired
const SIGNATURES := {
	# her body
	&"land_soft": {rank = 1, gap = 0.25, layers = [[0.0, 0.03, 0.30, 0.11, &"tap"]]},
	&"land_stone": {rank = 1, gap = 0.25, layers = [[0.0, 0.42, 0.44, 0.06, &"tap"]]},
	&"land_wood": {rank = 1, gap = 0.25, layers = [[0.0, 0.26, 0.36, 0.06, &"tap"], [0.06, 0.05, 0.16, 0.16, &"fall"]]},
	&"land_leaf": {rank = 1, gap = 0.25, layers = [[0.0, 0.10, 0.24, 0.10, &"tap"], [0.06, 0.14, 0.0, 0.20, &"flutter"]]},
	&"land_water": {rank = 1, gap = 0.25, layers = [[0.0, 0.12, 0.26, 0.24, &"fall"]]},
	&"step_stone": {rank = 0, gap = 0.12, fresh = true, layers = [[0.0, 0.17, 0.05, 0.03, &"tap"]]},
	&"step_wood": {rank = 0, gap = 0.12, fresh = true, layers = [[0.0, 0.08, 0.13, 0.05, &"tap"]]},
	&"step_leaf": {rank = 0, gap = 0.12, fresh = true, layers = [[0.0, 0.10, 0.0, 0.09, &"flutter"]]},
	&"step_soft": {rank = 0, gap = 0.12, fresh = true, layers = [[0.0, 0.0, 0.09, 0.07, &"swell"]]},
	&"step_water": {rank = 0, gap = 0.12, fresh = true, layers = [[0.0, 0.07, 0.09, 0.16, &"swell"]]},
	&"scarf": {rank = 1, gap = 4.0, layers = [[0.0, 0.17, 0.0, 0.26, &"flutter"]]},
	&"rush": {rank = 1, gap = 0.4, layers = [[0.0, 0.18, 0.08, 0.17, &"fall"]]},
	&"splash": {rank = 1, gap = 0.5, layers = [[0.0, 0.16, 0.40, 0.30, &"fall"]]},
	&"surface": {rank = 1, gap = 0.8, layers = [[0.0, 0.14, 0.0, 0.22, &"fall"]]},
	&"stroke": {rank = 1, gap = 0.3, layers = [[0.0, 0.0, 0.16, 0.26, &"swell"]]},
	&"chest": {rank = 2, gap = 0.4, fresh = true, layers = [[0.0, 0.0, 0.40, 0.30, &"swell"]]},
	&"hurt": {rank = 2, gap = 0.4, fresh = true, phone = true, layers = [[0.0, 0.50, 0.66, 0.09, &"tap"], [0.09, 0.0, 0.34, 0.34, &"fall"]]},
	&"hoof": {rank = 1, gap = 0.05, fresh = true, layers = [[0.0, 0.05, 0.38, 0.06, &"tap"]]},
	&"hoof_light": {rank = 1, gap = 0.05, fresh = true, layers = [[0.0, 0.10, 0.22, 0.05, &"tap"]]},
	&"spring": {rank = 1, gap = 0.2, layers = [[0.0, 0.06, 0.36, 0.07, &"tap"], [0.08, 0.16, 0.0, 0.18, &"fall"]]},
	&"flung": {rank = 2, gap = 0.3, layers = [[0.0, 0.52, 0.30, 0.06, &"tap"], [0.06, 0.26, 0.0, 0.42, &"flutter"]]},
	# her hand
	&"hand_stone": {rank = 2, gap = 0.3, layers = [[0.0, 0.20, 0.0, 0.03, &"tap"]]},
	&"hand_bark": {rank = 2, gap = 0.3, layers = [[0.0, 0.13, 0.08, 0.06, &"tap"]]},
	&"hand_leaf": {rank = 2, gap = 0.3, layers = [[0.0, 0.12, 0.0, 0.14, &"flutter"]]},
	&"hand_water": {rank = 2, gap = 0.3, layers = [[0.0, 0.10, 0.05, 0.24, &"swell"]]},
	&"answers": {rank = 2, gap = 0.4, fresh = true, layers = [[0.0, 0.09, 0.24, 0.42, &"swell"]]},
	&"feather": {rank = 2, gap = 0.8, fresh = true, layers = [[0.0, 0.20, 0.0, 0.70, &"flutter"]]},
	&"lid": {rank = 2, gap = 0.3, layers = [[0.0, 0.24, 0.10, 0.04, &"tap"]]},
	&"brush": {rank = 2, gap = 0.6, fresh = true, layers = [[0.0, 0.17, 0.0, 0.95, &"flutter"]]},
	# blows
	&"hit": {rank = 2, gap = 0.08, layers = [[0.0, 0.46, 0.42, 0.06, &"tap"]]},
	&"parried": {rank = 2, gap = 0.12, layers = [[0.0, 0.38, 0.05, 0.04, &"tap"]]},
	&"bloom": {rank = 2, gap = 0.5, layers = [[0.0, 0.20, 0.52, 0.09, &"tap"], [0.07, 0.30, 0.10, 0.60, &"fall"]]},
	&"released": {rank = 2, gap = 0.5, layers = [[0.0, 0.26, 0.30, 0.10, &"tap"], [0.12, 0.26, 0.0, 1.0, &"flutter"]]},
	# light
	&"light_wakes": {rank = 3, gap = 0.8, layers = [[0.0, 0.13, 0.25, 1.15, &"swell"], [0.5, 0.22, 0.0, 0.9, &"swell"]]},
	&"flame": {rank = 2, gap = 0.25, layers = [[0.0, 0.18, 0.05, 0.50, &"swell"]]},
	&"flicker": {rank = 2, gap = 0.05, fresh = true, layers = [[0.0, 0.22, 0.0, 0.04, &"tap"]]},
	&"opens": {rank = 2, gap = 0.4, layers = [[0.0, 0.24, 0.12, 0.95, &"swell"]]},
	&"far_answer": {rank = 2, gap = 1.0, layers = [[0.0, 0.10, 0.18, 1.5, &"swell"]]},
	&"forest_wakes": {rank = 3, gap = 2.0, layers = [[0.0, 0.0, 0.16, 1.4, &"swell"], [0.6, 0.26, 0.0, 1.9, &"swell"]]},
	&"scarf_wakes": {rank = 3, gap = 2.0, layers = [[0.0, 0.34, 0.0, 1.5, &"flutter"], [0.1, 0.0, 0.14, 1.2, &"swell"]]},
	# stone, wood, water
	&"stone_wakes": {rank = 3, gap = 1.0, layers = [[0.0, 0.0, 0.34, 1.7, &"swell"], [0.9, 0.18, 0.0, 1.3, &"swell"]]},
	&"stone_drags": {rank = 2, gap = 1.0, layers = [[0.0, 0.14, 0.42, 2.2, &"grain"], [2.2, 0.10, 0.44, 0.09, &"tap"]]},
	&"stone_falls": {rank = 2, gap = 0.4, layers = [[0.0, 0.26, 0.60, 0.11, &"tap"], [0.11, 0.0, 0.22, 0.5, &"roll"]]},
	&"breaks": {rank = 2, gap = 0.45, layers = [[0.0, 0.48, 0.26, 0.05, &"tap"], [0.06, 0.20, 0.10, 0.26, &"grain"]]},
	&"roots": {rank = 2, gap = 0.6, layers = [[0.0, 0.15, 0.22, 1.3, &"grain"]]},
	&"tree_falls": {rank = 2, gap = 2.2, layers = [[0.0, 0.10, 0.0, 0.7, &"grain"], [0.7, 0.10, 0.44, 0.7, &"roll"]]},
	&"ground": {rank = 1, gap = 1.2, fresh = true, layers = [[0.0, 0.05, 0.50, 1.6, &"roll"]]},
	&"flood": {rank = 2, gap = 1.0, layers = [[0.0, 0.05, 0.20, 1.2, &"swell"], [0.5, 0.10, 0.48, 2.4, &"roll"]]},
	&"near_thunder": {rank = 2, gap = 1.0, layers = [[0.0, 0.46, 0.50, 0.08, &"tap"], [0.08, 0.05, 0.56, 1.9, &"roll"]]},
	&"far_thunder": {rank = 0, gap = 9.0, layers = [[0.0, 0.0, 0.24, 2.2, &"roll"]]},
	&"gust": {rank = 0, gap = 2.5, layers = [[0.0, 0.17, 0.05, 1.5, &"swell"]]},
	# what she remembers
	&"goes_back": {rank = 2, gap = 0.3, layers = [[0.0, 0.30, 0.06, 0.34, &"rise"]]},                # drawn in, and then no weight at all
	&"comes_back": {rank = 2, gap = 0.3, layers = [[0.0, 0.06, 0.36, 0.26, &"fall"]]},               # the weight of today
	&"refused": {rank = 2, gap = 0.3, layers = [[0.0, 0.06, 0.24, 0.06, &"tap"]]},
	# what is greater than she is
	&"grey_wakes": {rank = 3, gap = 1.0, layers = [[0.0, 0.0, 0.40, 0.7, &"rise"], [0.6, 0.12, 0.80, 2.0, &"roll"]]},
	&"grey_held": {rank = 3, gap = 1.0, layers = [[0.0, 0.34, 0.80, 0.12, &"tap"], [0.12, 0.0, 0.26, 0.6, &"fall"]]},
	&"taken": {rank = 3, gap = 1.0, layers = [[0.0, 0.10, 0.60, 0.9, &"fall"]]},
	&"its_weight": {rank = 3, gap = 0.80, fresh = true, layers = [[0.0, 0.0, 0.46, 0.34, &"swell"]]},           # a paw is set down. It does not hurry
	&"it_breathes": {rank = 3, gap = 3.0, layers = [[0.0, 0.0, 0.42, 3.0, &"swell"]]},
	&"old_voice": {rank = 2, gap = 2.0, layers = [[0.0, 0.05, 0.28, 2.2, &"swell"]]},
	&"heart": {rank = 3, gap = 4.0, layers = [[0.0, 0.0, 0.44, 3.4, &"swell"], [1.4, 0.16, 0.0, 2.2, &"swell"]]},
	&"tree_remembers": {rank = 3, gap = 4.0, layers = [[0.0, 0.0, 0.22, 4.2, &"swell"], [2.0, 0.14, 0.0, 3.0, &"swell"]]},
	# her grandmother
	&"knock": {rank = 3, gap = 0.05, fresh = true, passes = true, layers = [[0.0, 0.34, 0.13, 0.04, &"tap"]]},
}

# her hand on stone, and what answers: by this the strength is chosen in the settings
const SAMPLE: Array = [[0.0, 0.20, 0.0, 0.03, &"tap"], [0.16, 0.09, 0.24, 0.42, &"swell"]]

# sound -> [signature, how loud the sound is where it matters most, least: softer than this it is only heard, low: only when it is played deeper than this]
const HEARD := {
	&"tap": [&"knock", 0.36], &"dust": [&"brush", 0.85], &"scarf_open": [&"scarf_wakes", 0.55, 0.5], &"stone_wakes": [&"stone_wakes", 0.55],
	&"hand_stone": [&"hand_stone", 0.62], &"hand_bark": [&"hand_bark", 0.62], &"hand_leaf": [&"hand_leaf", 0.62], &"hand_water": [&"hand_water", 0.62], &"answers": [&"answers", 0.42],
	&"feather": [&"feather", 0.55, 0.45], &"lid_open": [&"lid", 0.9, 0.5], &"lid_close": [&"lid", 0.9, 0.5],
	&"wake": [&"light_wakes", 0.7], &"lamp": [&"light_wakes", 0.8, 0.3], &"checkpoint": [&"light_wakes", 0.8, 0.3], &"post_light": [&"flame", 0.75, 0.38], &"flicker": [&"flicker", 0.30],
	&"lotus": [&"opens", 0.9, 0.5], &"memory": [&"far_answer", 0.55, 0.3], &"sing": [&"forest_wakes", 0.5, 0.3],
	&"hit": [&"hit", 0.85], &"knock": [&"parried", 0.7, 0.5], &"bloom": [&"bloom", 0.85], &"free": [&"released", 0.8],
	&"splash": [&"splash", 0.75, 0.2], &"surface": [&"surface", 0.6], &"stroke": [&"stroke", 0.7], &"rush": [&"rush", 0.6], &"boing": [&"spring", 0.8],
	&"stone_drag": [&"stone_drags", 0.7], &"gate_sink": [&"stone_drags", 0.75, 0.3], &"land": [&"stone_falls", 0.9, 0.35, 0.7], &"land_stone": [&"stone_falls", 0.9, 0.5, 0.75],
	&"crack": [&"breaks", 0.75, 0.3], &"roots_grow": [&"roots", 0.55, 0.25], &"fall": [&"tree_falls", 0.8], &"flood": [&"flood", 0.85, 0.3],
	&"near_thunder": [&"near_thunder", 0.55], &"far_thunder": [&"far_thunder", 0.55, 0.3], &"gust": [&"gust", 0.6, 0.35],
	&"remember_in": [&"goes_back", 0.8], &"remember_out": [&"comes_back", 0.8],
	&"roar": [&"grey_wakes", 0.95, 0.35], &"held": [&"grey_held", 0.95], &"caught": [&"taken", 0.9], &"call": [&"old_voice", 0.7, 0.2], &"breath": [&"it_breathes", 0.4],
	&"heart_open": [&"heart", 0.8], &"tree_remembers": [&"tree_remembers", 0.5],
}

const GROUND := {&"stone": &"stone", &"wood": &"wood", &"leaf": &"leaf", &"grass": &"leaf", &"moss": &"soft", &"earth": &"soft", &"light": &"soft", &"water": &"water"}

# how much of the place, of her body, of what happens and of moments; steps: is new ground felt; wind, water: how much of those
const PLACES := {
	&"chapter1": {land = 0.85, body = 0.90},                                          # it begins in silence, and most of it stays there
	&"stairs": {land = 1.0, body = 0.85, water = 1.2},                                # water does all the work
	&"chapter2": {land = 1.0, body = 1.0, water = 1.25},                              # a river, from a trickle to a flood
	&"ridge": {land = 1.1, body = 0.70, wind = 1.5},                                  # she weighs little up here, and the wind much
	&"chapter3": {land = 1.0, body = 1.05, events = 1.05},                            # storm, bamboo, and the deer under her
	&"nest": {land = 0.8, body = 0.85, events = 1.1},
	&"deep": {land = 0.85, body = 0.9, events = 1.2},
	&"lamps": {land = 0.70, body = 0.75, events = 1.1},                               # night: small flames are the greatest thing there is
	&"garden": {land = 0.60, body = 0.70},
	&"chapter4": {land = 0.60, body = 0.65},
	&"chapter5": {land = 1.0, body = 0.95, events = 0.95},
	&"well": {land = 1.0, body = 0.95},
	&"chapter6": {land = 1.0, body = 0.90, wind = 1.15},                              # the tree breathes
}

var hands: Node                          # haptics.gd
var _world: Node2D                       # the level she is in, or null
var _she: CharacterBody2D
var _names := {}                         # sound with its number -> without
var _ground := &""
var _new_steps := 0
var _left_ground := {}                   # surface -> when she was last on it
var _time := 0.0
var _stride := 0.0
var _beat := 0
var _at := Vector2.INF
var _top := 0.0                          # how high she was, since she last stood or hung in the wind


func _ready() -> void: Sound.began.connect(_heard)


# ------------------------------------------------------------------ what is heard is felt

func _heard(sound: StringName, volume: float, pitch: float) -> void:
	if _world == null: return                                                         # no title screen, no menu
	if not _names.has(sound):
		var s := String(sound)
		_names[sound] = StringName(s.get_slice("_", 0) if s.get_slice_count("_") == 2 and s.get_slice("_", 1).is_valid_int() else (s.left(s.rfind("_")) if s.right(1).is_valid_int() and s.contains("_") else s))
	var about: Array = HEARD.get(_names[sound], [])
	if about.is_empty():
		if sound == &"hum": hands.still(4.5)                       # while she hums there is nothing else
		return
	if about.size() > 2 and volume < about[2] or about.size() > 3 and pitch >= about[3]: return
	var power := clampf(volume / float(about[1]), 0.25, 1.15)
	if _world != null and _world.get(&"director") != null: power *= 0.75              # in a scene the picture speaks
	hands.play(about[0], power)


# ------------------------------------------------------------------ the level she is in

## The scene itself, or what is inside it when tests play it.
func _level(here: Node) -> Node2D:
	if here == null: return null
	if here.get(&"traveller") is CharacterBody2D: return here as Node2D if here.is_node_ready() else null
	for c in here.get_children(): if c.get(&"traveller") is CharacterBody2D and c.has_method(&"ground_height") and c.is_node_ready(): return c as Node2D
	return null


func _enter(world: Node2D) -> void:
	_world = world
	hands.clear()
	_she = null
	if world == null: return
	_she = world.get(&"traveller")
	hands.place = PLACES.get(StringName(str(world.get(&"key"))), {})
	_ground = &""
	_left_ground.clear()
	_new_steps = 0
	_at = _she.position
	_top = _at.y
	_she.connect(&"landed", _landed)
	_she.connect(&"opened", func() -> void: hands.play(&"scarf"))
	_she.connect(&"flung", func() -> void: hands.play(&"flung"))
	_she.connect(&"hurt_by", func(_from: Vector2) -> void: hands.play(&"hurt"))
	(_she.get(&"puppet") as Node).connect(&"footstep", _step)
	if world.has_signal(&"shaken"): world.connect(&"shaken", _shaken)


## She lands. Her own jump on level ground is nothing, however often she jumps: only a fall from higher than that is felt, and it depends on what she falls on.
## (Not by her speed: that is the greatest already after one jump.)
func _landed(_impact: float) -> void:
	var hard := clampf((_she.position.y - _top - 300.0) / 620.0, 0.0, 1.0)
	_top = _she.position.y
	if hard <= 0.0: return
	if _she.get(&"mounted"): return hands.play(&"stone_falls", 0.45 + 0.5 * hard)
	var on := _surface()
	hands.play(StringName("land_" + String(GROUND.get(on, &"soft"))), 0.30 + 0.90 * hard)
	_set_foot(on)


func _surface() -> StringName: return _world.get(&"place").call(&"surface")


## New ground is felt for four steps, each fainter than the one before. Then she knows it.
func _step(_foot: int, strength: float) -> void:
	if _she.get(&"mounted"): return
	var on := _surface()
	_set_foot(on)
	if _new_steps <= 0: return
	hands.play(StringName("step_" + String(GROUND.get(on, &"soft"))), (0.35 + 0.65 * strength) * (0.35 + 0.65 * _new_steps / 4.0))
	_new_steps -= 1


func _set_foot(on: StringName) -> void:
	if on == _ground: _left_ground[on] = _time; return
	_new_steps = 0 if _ground == &"" or _time - float(_left_ground.get(on, -99.0)) < 6.0 else 4
	_ground = on
	_left_ground[on] = _time


## The ground trembles. What trembles for less than half a second is a blow, and has its own signature.
func _shaken(amount: float, seconds: float) -> void:
	if amount < 5.0 or seconds < 0.5: return
	hands.play(&"ground", clampf(amount / 14.0, 0.0, 1.0))


# ------------------------------------------------------------------ what goes on

func frame(delta: float) -> void:
	_time += delta
	var world := _level(get_tree().current_scene)
	if world != _world or (_world != null and not is_instance_valid(_she)): _enter(world)
	if _world == null: return
	var she := _she
	var away: bool = _world.get(&"director") != null
	hands.mute = _world.get(&"silent") == true                                        # Baghdev is near
	hands.weight = 1.0
	hands.fine = 0.45 if she.get(&"head_under") else 1.0
	hands.calm = 1.0
	var moved := (she.position - _at).length() / maxf(0.001, delta) if _at != Vector2.INF else 0.0
	_at = she.position
	_top = she.position.y if she.is_on_floor() or she.get(&"gliding") or she.get(&"swimming") or she.get(&"climbing") or she.get(&"rope") != null else minf(_top, she.position.y)
	if hands.mute: return
	_memory()
	if away: return
	_dread()
	_petal()
	if _world.get(&"busy"): return
	_wind(she)
	_water(she)
	if she.get(&"pushing") and moved > 20.0:
		if float(she.get(&"_push_pace")) > 1.0: hands.feel(&"push", 0.03, 0.12, &"roll")          # what rolls is lighter than what is dragged
		else: hands.feel(&"push", 0.09, 0.26, &"grain")
	var charge: float = she.get(&"charge")
	if charge >= 1.0: hands.feel(&"light", 0.13, 0.0)
	elif charge > 0.25: hands.feel(&"light", 0.05 + 0.20 * charge * charge, 0.0)
	if she.get(&"bend") != null: hands.feel(&"bamboo", 0.05 + 0.24 * clampf((float(she.get(&"_bend_time")) - 0.24) / 0.55, 0.0, 1.0), 0.06, &"steady")          # it is drawn like a bow
	var rope: Node2D = she.get(&"rope")
	if rope != null: hands.feel(&"rope", 0.0, 0.24 * clampf(absf(rope.get(&"turn")) / 2.6, 0.0, 1.0) * exp(-pow(float(rope.get(&"angle")) / 0.34, 2.0)))          # her whole weight, at the lowest point
	if she.get(&"mounted"): _gallop(she, delta)


## Three hooves and a leap: light, light, heavy. In the air there is nothing.
func _gallop(she: CharacterBody2D, delta: float) -> void:
	if not she.is_on_floor() or she.velocity.x < 200.0: return
	_stride += she.velocity.x * delta / 390.0
	var beats := [0.0, 0.27, 0.54]
	while _beat < 3 and _stride >= beats[_beat]:
		hands.play(&"hoof" if _beat == 2 else &"hoof_light")
		_beat += 1
	if _stride >= 1.0: _stride -= 1.0; _beat = 0


func _wind(she: CharacterBody2D) -> void:
	var much: float = hands.place.get("wind", 1.0)
	var open: bool = she.get(&"gliding")
	for g: Node in she.get(&"gusts"): hands.feel(&"wind", 0.19 * absf(g.call(&"strength")) * (1.0 if open else 0.45) * much, 0.0, &"flutter")
	if open and not (she.get(&"drafts") as Array).is_empty(): hands.feel(&"warm_air", 0.13 * much, 0.05 * much, &"roll")


func _water(she: CharacterBody2D) -> void:
	var much: float = hands.place.get("water", 1.0)
	if she.get(&"keep_carry") and she.is_on_floor() and float(she.get(&"carry")) > 150.0: hands.feel(&"river", 0.05 * much, 0.20 * much, &"roll")          # the log under her
	var breath: float = she.get(&"breath")
	if not she.get(&"head_under") or breath > 0.42: _press = 0.0; return
	# her chest, once and once again, sooner every time. Single: only a knock comes in pairs
	_press -= get_process_delta_time() / maxf(0.05, Engine.time_scale)
	if _press > 0.0: return
	_press = lerpf(0.62, 1.35, breath / 0.42)
	hands.play(&"chest", lerpf(1.2, 0.5, breath / 0.42))


var _press := 0.0


## What she remembers has no weight. When her breath runs out it trembles, very finely.
func _memory() -> void:
	var past: Variant = _world.get(&"past")
	if past == null: return
	hands.weight = lerpf(1.0, 0.30, smoothstep(0.2, 0.9, float(past)))
	var left: float = _world.get(&"held_breath")
	if _world.get(&"remembering") and left < 0.30 and not _world.get(&"busy"): hands.feel(&"memory_ends", 0.04 + 0.15 * (1.0 - left / 0.30), 0.0, &"flutter")


## The grey behind her, and the Watcher.
func _dread() -> void:
	var fade: Variant = _world.get(&"fade")
	var gap := INF
	if fade is Node and fade.get(&"running"): gap = _she.position.x - float(fade.get(&"x"))
	if _world.get(&"climbing_out") == true: gap = float(_world.get(&"grey")) - _she.position.y
	if gap < 950.0 and not _she.get(&"_great"):                                       # who is well ahead feels nothing; and over the gorge the whole world is in the air
		var near := 1.0 - clampf(gap, 0.0, 950.0) / 950.0
		hands.feel(&"grey", 0.10 * near * near, 0.04 + 0.50 * pow(near, 1.4), &"roll", true)
	var it: Variant = _world.get(&"watcher")
	if not it is Node2D or not (it as Node2D).visible or it.get(&"distant") or not it.get(&"awake") or _world.get(&"busy"): return
	var close := 1.0 - smoothstep(500.0, 1700.0, absf(_she.position.x - float(it.call(&"head_x"))))
	hands.calm = 1.0 - 0.72 * close                                                   # her own hands grow quiet
	var alarm: float = it.get(&"alarm")
	if alarm > 0.82: hands.still(0.12)                                                # and just before it has her there is nothing
	elif alarm > 0.03: hands.feel(&"its_eye", 0.10 + 0.70 * alarm, 0.0, &"flutter")   # calm lets a third of it through: a thin thread


## The Watcher sets down a paw.
func its_step(at: Vector2) -> void:
	if _world == null: return
	var near := clampf(1.0 - absf(at.x - _she.position.x) / 1500.0, 0.0, 1.0)
	if near > 0.4: hands.play(&"its_weight", near * near)


## The last petal lies in her hand, and would like to go.
func _petal() -> void:
	if _world.get(&"holding") != true or not Input.is_action_pressed(&"interact"): return
	hands.feel(&"petal", 0.05 + 0.05 * sin(_time * 1.9), 0.10 + 0.06 * sin(_time * 1.9))


# ------------------------------------------------------------------ the light of the controller

func lamp() -> Color:
	if _world == null: return Color(0.42, 0.20, 0.04)                                 # a Mahua flower, by lamplight
	if _world.get(&"silent") == true: return Color(0.02, 0.02, 0.04)
	var c := Color(0.42, 0.20, 0.04)
	var fade: Variant = _world.get(&"fade")
	if (fade is Node and fade.get(&"running")) or _world.get(&"climbing_out") == true: c = Color(0.13, 0.13, 0.15)
	if hands.calm < 0.99: c = c.lerp(Color(0.03, 0.07, 0.10), 1.0 - hands.calm)
	var past: Variant = _world.get(&"past")
	if past != null: c = c.lerp(Color(0.62, 0.40, 0.08), float(past))
	if _she.get(&"head_under"): c = Color(0.02, 0.20, 0.24)
	return c
