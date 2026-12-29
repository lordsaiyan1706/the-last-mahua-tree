extends "res://src/remembers.gd"
## Chapter 6: The Heart of the Mahua. Under the great tree in the last of the night. Three trials, breath, weight and memory, each wake
## one vein. Then the heart opens, and she climbs the inside of the trunk with the grey rising under her, out into the crown and the day.

const NIGHT := {near = Color("8fb8e0"), away = Color("16304e"), shade = Color(0.80, 0.86, 0.94), sun = Vector2(0.62, 0.20), zoom = 0.80, lift = 0.0}
const HOLLOW := {near = Color("d8a45c"), away = Color("1c3430"), shade = Color(0.84, 0.82, 0.78), sun = Vector2(0.50, 0.16), zoom = 0.70, lift = -60.0}
const HEART := {near = Color("f09a4c"), away = Color("2c1c24"), shade = Color(0.92, 0.82, 0.70), sun = Vector2(0.50, 0.40), zoom = 0.74, lift = -40.0}
const TRUNK := {near = Color("eca04e"), away = Color("301f1c"), shade = Color(0.96, 0.86, 0.74), sun = Vector2(0.50, 0.04), zoom = 0.74, lift = 0.0}
const CROWN := {near = Color("b4bce8"), away = Color("33406c"), shade = Color(0.86, 0.90, 0.96), sun = Vector2(0.74, 0.52), zoom = 0.70, lift = 0.0}
const DAWN := {near = Color("ffd08a"), away = Color("6a9aa4"), shade = Color(1.08, 0.98, 0.82), sun = Vector2(0.74, 0.46), zoom = 0.60, lift = 0.0}
const WAY: Array = [[2800, NIGHT], [3700, HOLLOW], [9600, HOLLOW], [10300, HEART], [11500, HEART], [12200, TRUNK]]
const BUDS := {&"breath": Vector2(5000, -330), &"weight": Vector2(6960, 20), &"memory": Vector2(8860, -190)}
const HEART_AT := Vector2(10800, 470)
const TOP := -3420.0                     # the great bough in the crown
const WET := 905.0
const DRY := 1560.0
const DRAFTS := [[4150.0, 0.0], [4720.0, 1.9], [5290.0, 3.8], [10560.0, 2.85]]      # warm air: where, and when in the breath of the roots
const LUNG := 5.7

var lit := {&"breath": false, &"weight": false, &"memory": false}
var heart_open := false
var climbing_out := false
var grey := 1e6                          # how high the grey has come
var dawn := 0.0
var _rise := 0.0
var _buds := {}
var _veins := {}
var _smoke: ColorRect
var _threads: Array[ColorRect] = []
var _airs: Array[Dictionary] = []
var _pulses := {}
var _walls: Array[Sprite2D] = []


func _ready() -> void:
	key = "chapter6"
	middle = 7000.0
	width = 15000.0
	ceiling = -4700.0
	floor_line = 1780.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/chapter6/pieces.json")
	($Waters/Pool as Water).cut(land[1], [], WET)
	$Balance.set(&"world", self)
	$Balance.set(&"stone", $Cube)
	for k: StringName in BUDS:
		_buds[k] = add_lamp(BUDS[k], BUDS[k].y + 60.0, 0.0)
		var v := Line2D.new()
		v.width = 9.0
		var at: Vector2 = BUDS[k]
		var way: Array = [at, at + Vector2(180, -210), Vector2(lerpf(at.x, HEART_AT.x, 0.45), -420), Vector2(HEART_AT.x - 420, -120), HEART_AT]
		for i in way.size() - 1: for s in 8: v.add_point((way[i] as Vector2).cubic_interpolate(way[i + 1], way[maxi(0, i - 1)], way[mini(way.size() - 1, i + 2)], s / 8.0))
		v.default_color = Color(0.10, 0.085, 0.07, 0.9)
		add_child(v)
		move_child(v, $Path.get_index() + 1)
		_veins[k] = v
	_smoke = ColorRect.new()
	_smoke.size = Vector2(4600, 3000)
	_smoke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/rise.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	_smoke.material = m
	_smoke.z_index = 2
	_smoke.hide()
	add_child(_smoke)
	for a in $WarmAir.get_children(): _threads.append(a.get_node(^"Threads"))
	MahuaTree.show_life($Path/Mahua, 0.0)
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo", &"night", &"memory"]
	_set_the_place()
	begin("The Heart of the Mahua", "Chapter Six")
	_kept_from = 13400.0
	start_remembering()
	_settle()


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.wild = true
	scene_air = &"air_night"
	small.moths = 3
	small.lights = func() -> Array: return BUDS.keys().filter(func(k: StringName) -> bool: return lit[k]).map(func(k: StringName) -> Vector2: return BUDS[k])
	place.surfaces = [[-900, 3300, &"moss"], [3300, 11900, &"earth"], [11900, 15200, &"wood"]]
	var below := func() -> float: return (1.0 - _aloft()) * (0.5 if climbing_out else 1.0)
	place.zones = [
		{from = -2000.0, to = 3700.0, ease = 800.0, beds = {&"air_night": 0.80}, details = [place.OWL, place.TWIG]},
		{from = 3700.0, to = 17000.0, ease = 800.0, beds = {&"air_cave": 0.85}, room = Vector2(0.32, 0.80), details = [place.CREAK, place.DRIP], when = below},
		{from = 11000.0, to = 17000.0, ease = 100.0, beds = {&"air_high": 0.55}, details = [], when = func() -> float: return _aloft() * (1.0 - dawn)},
		{from = 11000.0, to = 17000.0, ease = 100.0, beds = {&"air_dawn": 0.70}, details = [], when = func() -> float: return dawn}]
	place.frames = [{from = 9560.0, to = 10700.0, ease = 300.0, zoom = 0.80, look = Vector2(140, -150)}, {from = 10750.0, to = 11400.0, ease = 700.0, zoom = 0.94, look = Vector2(0, -30)}]
	place.arrivals = [{at = 3850.0, zoom = 0.86, seconds = 6.0}, {at = 10150.0, zoom = 0.86, seconds = 6.0, look = HEART_AT}]


## Out of the trunk, in the crown: 0..1.
func _aloft() -> float: return smoothstep(-2600.0, -3300.0, traveller.position.y)


func _argument(arg: String) -> void:
	match arg:
		"--sit": _sit()
		"--lit": for k: StringName in lit: lit[k] = true; _settle()
		"--veins": for k: StringName in lit: lit[k] = true; _settle(); seed_is = 1
		"--open": for k: StringName in lit: lit[k] = true; heart_open = true; _settle()
		"--dawn": finished = true; heart_open = true; _settle()
		"--ending": after_all.call_deferred()
		"--then": past = 1.0; remembering = true; held_breath = 1e6


func _cinematic() -> Node: return (load("res://src/story.gd") as GDScript).new()
func _state() -> Dictionary: return {lit = lit, heart = heart_open, cube = $Cube.position, seed = seed_is, climbed = climbed}
func _restore(from: Dictionary) -> void:
	lit = from.get("lit", lit)
	heart_open = from.get("heart", false)
	climbed = from.get("climbed", false)
	seed_is = mini(int(from.get("seed", 0)), 2)                   # carried when she stopped: it hangs in the hollow root again
	$Cube.position = from.get("cube", $Cube.position)


func _settle() -> void:
	for k: StringName in lit: if lit[k]: _buds[k].power = 0.95; (_veins[k] as Line2D).default_color = Color(1.5, 0.95, 0.45, 0.8); ($Buds.get_node(String(k).capitalize()) as Sprite2D).modulate = Color(1.2, 1.1, 0.95)
	$Heart/Awake.modulate.a = 1.0 if heart_open else 0.0
	if finished:                                                 # the day has come: she may still look, and sit down
		dawn = 1.0
		_kept = 1.0
		wave = 8200.0
		looking = true
		MahuaTree.show_life($Path/Mahua, 1.0)
		($Buds/Day as Sprite2D).modulate = Color(1.5, 1.35, 1.1)
		$Petals.emitting = true
	if heart_open:
		$Bark.position.y -= 700.0
		$Bark/Art.modulate.a = 0.0


func mood(x: float) -> Dictionary:
	var m := super(x)
	var high := smoothstep(-2500.0, -3300.0, camera.position.y)
	if high <= 0.0 and dawn <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away", "shade", "sun", "zoom", "lift"]: m[k] = lerp(lerp(m[k], CROWN[k], high), DAWN[k], dawn)
	return m


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_time += delta
	every_frame(delta)
	_colour(delta)
	_motes_round_her(delta)
	_glow_of_things(delta)
	_beds()
	_hour(delta)
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	if director != null: return
	_remember(delta)
	($Waters/Pool as Water).set_level(lerpf(DRY, WET, smoothstep(0.0, 1.0, past)))
	$Waters/Pool.visible = past > 0.01
	_breathe()
	_ride_of_the_seed(delta)
	_from_below(delta)


# ------------------------------------------------------------------ the breath of the roots

## How strongly the warm air at place i blows now, 0..1.
func draught(i: int, ahead := 0.0) -> float: return smoothstep(-0.25, 0.25, sin((_time + ahead - float(DRAFTS[i][1])) / LUNG * TAU) + 0.18)


func _breathe() -> void:
	for i in DRAFTS.size():
		var on := draught(i) > 0.5
		var a := $WarmAir.get_child(i) as Area2D
		if a.monitoring != on:
			a.set_deferred(&"monitoring", on)
			if not on: traveller.drafts.erase(a)
			if absf(traveller.position.x - float(DRAFTS[i][0])) < 1300.0: Sound.play(&"openair", 0.35 if on else 0.16, 0.45)
		_threads[i].modulate.a = draught(i)


# ------------------------------------------------------------------ what glows

func _glow_of_things(delta: float) -> void:
	for k: StringName in lit:
		var v := _veins[k] as Line2D
		if lit[k]: v.default_color = v.default_color.lerp(Color(1.35 + 0.25 * sin(_time * 1.6), 0.86, 0.40, 0.8), 1.0 - exp(-0.8 * delta))
	# light runs along every waking vein to the heart, and the walls breathe with the roots
	for k: StringName in lit:
		if not lit[k]: continue
		var v := _veins[k] as Line2D
		if not _pulses.has(k): _pulses[k] = spot(Vector2.ZERO, Vector2(120, 120), Color(1.7, 1.1, 0.5, 0.0))
		var u := fposmod(_time / 3.1 + BUDS[k].x * 0.001, 1.0)
		var at := u * (v.points.size() - 1)
		_pulses[k].position = v.points[int(at)].lerp(v.points[mini(int(at) + 1, v.points.size() - 1)], fmod(at, 1.0))
		_pulses[k].modulate.a = 0.8 * sin(PI * u)
	if _walls.is_empty(): for n in $Path.get_children(): if n is Sprite2D and (n.name.begins_with("Hall") or n.name.begins_with("Wall") or n.name.begins_with("Side")): n.set_meta(&"wide", n.scale.x); _walls.append(n)
	var lung := sin(_time / LUNG * TAU)
	for n in _walls: if absf(n.position.x - camera.position.x) < 1800.0: n.scale.x = float(n.get_meta(&"wide")) * (1.0 + 0.011 * lung)
	$Heart.scale = Vector2.ONE * (1.0 + 0.010 * sin(_time * (1.2 + 1.4 * float(lit.values().count(true)) / 3.0)))
	$Heart/Awake.modulate.a = move_toward($Heart/Awake.modulate.a, 1.0 if heart_open else 0.22 * lit.values().count(true), delta * 0.5)


func _light_bud(k: StringName) -> void:
	lit[k] = true
	var b := $Buds.get_node(String(k).capitalize()) as Sprite2D
	Sound.play(&"lotus", 1.0, 0.75, 0, 2)
	let_go(BUDS[k], 4)
	create_tween().tween_property(b, ^"modulate", Color(1.2, 1.1, 0.95), 1.2)
	create_tween().tween_method(func(p: float) -> void: _buds[k].power = p, 0.0, 0.95, 1.4)
	_joy = 3.0
	_save()
	_moment(HEART_AT + Vector2(-60, -60), 0.80)
	_look_slow = 1.0
	await wait(2.6)
	Sound.play(&"joint", 0.4, 0.8, 4)                            # far in the wood, something moves
	await wait(2.2)
	_look_slow = 1.5
	_moment_over()


# ------------------------------------------------------------------ the seed in the hollow root
# The heart is awake, but has no light of its own. Beside it, in a hollow root, lies a seed. It rises when the tree breathes out and sinks when it breathes in.
# 1 its light opens a bough. 2 the next one only while it is up. 3 a knot closes the root now, and did not then: she must be above before she lets it through,
# or its light is no longer where she needs it. 4 where the veins pass it takes fire; she takes it, and glides down on the breath to the heart.
# Nothing can go wrong for good: remembered while the tree breathes in, it comes down again.

const HOLLOW_X := 9800.0
const KNOT := 300.0
const SEED_LOW := 830.0
const SEED_TOP := -430.0
const REACH := 330.0
var seed_is := 0                         # 0 asleep, 1 awake, 2 on fire, 3 with her, 4 in the heart
var _seed_y := SEED_LOW
var _seed_light: Sprite2D
var _air_in_root: Dictionary = {}
var _stuck := 0.0
var climbed := false                     # she has been up on the living wood once: what opened on the way there stays awake, so that a missed step costs one step


func _touch_seed() -> void:
	_stuck = 0.0
	if seed_is == 0:
		seed_is = 1
		Sound.play(&"lotus", 0.6, 1.3)
		_moment(Vector2(HOLLOW_X + 330.0, 330.0), 0.66)                # what it does, once: up with the breath, and what opens on its way
		_look_slow = 1.2
		await wait(5.2)
		_moment_over()
	elif seed_is == 2:
		seed_is = 3
		Sound.play(&"feather", 0.5, 0.9)
		_joy = 2.0
		_save()


func _ride_of_the_seed(delta: float) -> void:
	var s := $Hollow/Seed as Sprite2D
	if _seed_light == null:
		_seed_light = spot(Vector2(HOLLOW_X, SEED_LOW), Vector2(620, 620), Color(0.45, 0.66, 1.0, 0.0))
		for b in $Boughs.get_children(): b.set(&"world", self)
		_air_in_root = Sound.thing(&"breath", Vector2(HOLLOW_X, 300.0), 0.0, 900.0)
	var out := draught(0)
	($Hollow/Threads as ColorRect).modulate.a = out * (0.9 if seed_is > 0 else 0.35)
	($Hollow/Knot as Sprite2D).modulate.a = 1.0 - 0.92 * smoothstep(0.15, 0.85, past)
	_air_in_root.at.y = traveller.position.y
	_air_in_root.loud = 0.5 * out if not heart_open else 0.0
	s.visible = seed_is < 4
	_seed_light.visible = seed_is > 0 and seed_is < 4 or seed_is == 4 and not heart_open
	if seed_is in [1, 2] and not heart_open:
		var above := _seed_y < KNOT
		_seed_y += (-330.0 if out > 0.5 else 390.0) * delta          # it must be able to come all the way down in one breath
		if past < 0.5: _seed_y = minf(_seed_y, KNOT - 65.0) if above else maxf(_seed_y, KNOT + 65.0)
		_seed_y = clampf(_seed_y, SEED_TOP, SEED_LOW if seed_is == 1 or not climbed else SEED_TOP + 90.0)          # on fire, and she is on her way: the veins hold it
		if seed_is == 1 and _seed_y < SEED_TOP + 40.0:
			seed_is = 2
			let_go(Vector2(HOLLOW_X, _seed_y), 1)
			Sound.play_at(&"post_light", Vector2(HOLLOW_X, _seed_y), 0.7, 0.9, 0, 2400.0)
		s.position = Vector2(14.0 * sin(_time * 1.7), _seed_y + 560.0)
	elif seed_is == 3:
		var home := traveller.position + Vector2(-46.0 * traveller.facing, -196.0 + 10.0 * sin(_time * 2.1)) - ($Hollow as Node2D).position
		s.position = s.position.lerp(home, 1.0 - exp(-7.0 * delta))
		if not busy and (traveller.position + Vector2(0, -90)).distance_to(HEART_AT) < 340.0: _give_it()
	s.rotation = 0.22 * sin(_time * 1.3) + (0.5 if out < 0.5 else 0.0)
	s.texture = load("res://assets/environment/chapter6/seed_%d.webp" % (1 if seed_is > 1 else 0))
	s.modulate = s.modulate.lerp(Color(1.25, 1.2, 1.1) if seed_is > 0 else Color(0.34, 0.34, 0.38), 1.0 - exp(-4.0 * delta))
	_seed_light.position = ($Hollow as Node2D).position + s.position
	_seed_light.modulate = _seed_light.modulate.lerp(Color(1.0, 0.62, 0.26, 0.62) if seed_is > 1 else Color(0.45, 0.66, 1.0, 0.46), 1.0 - exp(-3.0 * delta))
	if not busy and seed_is in [1, 2]: _stuck += delta
	if not climbed and seed_is > 0 and traveller.is_on_floor() and traveller.position.y < 100.0 and traveller.position.x > 10300.0 and traveller.position.x < 10800.0: climbed = true; _stuck = 0.0; _save()


## What light_bough.gd asks: does the seed's light reach this?
func lit_by(a: Vector2, b: Vector2) -> float:
	if seed_is < 1 or seed_is > 3 or heart_open: return 0.0
	if climbed and a.y > 200.0: return 1.0
	var p := _seed_light.position
	return 1.0 - smoothstep(REACH * 0.86, REACH, p.distance_to(Vector2(clampf(p.x, a.x, b.x), a.y)))


func _give_it() -> void:
	seed_is = 4
	busy = true
	traveller.held = true
	focus = HEART_AT + Vector2(-120, 40)
	focus_zoom = 0.80
	place.hush(0.0, 0.8)
	var s := $Hollow/Seed as Sprite2D
	s.show()
	var t := create_tween().set_parallel()
	t.tween_property(s, ^"position", HEART_AT - ($Hollow as Node2D).position, 1.7).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, ^"modulate:a", 0.0, 0.5).set_delay(1.4)
	await t.finished
	_open_heart()


# ------------------------------------------------------------------ the heart opens; the grey comes

func _open_heart() -> void:
	heart_open = true
	_moment(HEART_AT + Vector2(200, 60), 0.72)
	_look_slow = 0.8
	place.hush(0.0, 0.8)
	await wait(2.4)                                                # silence, one breath of wood, and light up the trunk
	Sound.play(&"heart_open", 0.8, 1.0, 0, 2)
	shake(6.0, 3.0)
	await wait(2.4)
	let_go(HEART_AT, 7)
	create_tween().tween_property($Bark, ^"position:y", $Bark.position.y - 700.0, 3.2).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property($Bark/Art, ^"modulate:a", 0.0, 1.6).set_delay(1.6)          # it goes back into the wall
	await wait(3.4)
	Sound.play(&"roar", 0.5, 0.7)
	place.hush(1.0, 3.0)
	shake(12.0, 1.6)
	await wait(1.0)
	_look_slow = 1.5
	_moment_over()


func _from_below(delta: float) -> void:
	var she := traveller.position
	if heart_open and not climbing_out and not finished and not busy and she.x > 12250.0 and she.y < 760.0 and light_index < TOP_LIGHT:
		climbing_out = true
		grey = minf(1500.0, she.y + 1000.0)
		_rise = 0.0
		_smoke.show()
		Sound.play(&"roar", 0.9)
		shake(12.0, 1.4)
	if climbing_out:
		var gap := grey - she.y
		_rise = move_toward(_rise, clampf(95.0 + maxf(0.0, gap - 420.0) * 0.34, 95.0, 420.0), 160.0 * delta)
		grey -= _rise * (0.82 if Journey.easy else 1.0) * delta
		shake(clampf(1.0 - gap / 900.0, 0.0, 1.0) * 4.0 + 0.6, 0.4)
		if light_index >= TOP_LIGHT:
			climbing_out = false
			Sound.play(&"held", 0.9)
			create_tween().tween_property(self, ^"grey", 2200.0, 5.0)
		elif gap < 26.0: _fallen(true)
	elif _smoke.visible and grey > 1900.0: _smoke.hide()
	_smoke.position = Vector2(camera.position.x - 2300.0, grey - 420.0)


const TOP_LIGHT := 6


func _lost() -> bool: return traveller.position.y > 1660.0
func _calm_down() -> void:
	forget()
	if not lit[&"weight"]: $Cube.position = Vector2(5920, 895)
	climbing_out = false
	grey = 1e6
	_smoke.hide()


func _own_feeling() -> StringName:
	if climbing_out: return &"afraid"
	if dawn > 0.2: return &"joyful"
	return &"wonder" if remembering or focus != Vector2.INF else &""


func _beds() -> void:
	Sound.bed(&"theme", 1.0 * dawn)
	Sound.bed(&"chase", 0.5 if climbing_out else 0.0)
	if _airs.is_empty():
		for d: Array in DRAFTS: _airs.append(Sound.thing(&"breath", Vector2(d[0], 0.0), 0.0, 620.0))
		_airs.append(Sound.thing(&"air_fade", Vector2.ZERO, 0.0, 1200.0))
	for i in DRAFTS.size():
		_airs[i].at.y = traveller.position.y
		_airs[i].loud = 0.75 * draught(i)
	_airs[-1].at = Vector2(traveller.position.x, minf(grey, traveller.position.y + 1500.0))          # the grey, from below
	_airs[-1].loud = 0.8 if climbing_out else 0.0


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	for k: StringName in BUDS: if not lit[k] and near(BUDS[k] + Vector2(0, 70), 150.0, 130.0): return k
	if not heart_open and not lit.values().has(false):
		if seed_is == 0 and near(Vector2(HOLLOW_X, on_land(HOLLOW_X)), 190.0): return &"seed"
		if seed_is == 2 and (traveller.position + Vector2(0, -90)).distance_to(Vector2(HOLLOW_X, _seed_y)) < 320.0: return &"seed"
	if not finished and traveller.position.y < -3000.0 and absf(traveller.position.x - 14250.0) < 170.0: return &"day"
	if looking and traveller.position.y < -3300.0 and traveller.position.x < TIP + 70.0: return &"sit"
	return &""


func _touch(what: StringName) -> void:
	match what:
		&"seed": _touch_seed()
		&"day": _day()
		&"sit": _sit()
		&"": pass
		_: _light_bud(what)


# ------------------------------------------------------------------ the last bud: she lets go
# Nobody lets the petal go but the player. While the button is held it lies in her hand. Let go, and it flies; the first time it comes back to her
# once more. Nothing says so and nothing hurries: if she holds on for long, it leans a little towards the bud.

const BLOOM_AT := Vector2(14250, -3526)
var holding := false                     # her hand is closed on it: touch.gd keeps the button there
var _petal: Sprite2D
var _warmth: Sprite2D


func _day() -> void:
	var hand := traveller.position + Vector2(48.0 * traveller.facing, -128)
	place.hush(0.10, 1.4)                                          # her hum and the knock have the whole tree to themselves
	_moment((BLOOM_AT + traveller.position) * 0.5 + Vector2(0, -90), 1.16)
	_look_slow = 0.8
	traveller.reach()
	holding = true
	_warmth = spot(hand, Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	_petal = Sprite2D.new()
	_petal.texture = load("res://assets/environment/golden/petal.webp")
	_petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	_petal.position = hand
	_petal.z_index = 3
	add_child(_petal)
	create_tween().tween_property(_petal, ^"modulate:a", 1.0, 1.2)
	create_tween().tween_property(_warmth, ^"modulate:a", 0.75, 1.2)
	await _hold(hand, 1.5)
	Sound.play(&"hum", 0.62)
	_fly(hand.lerp(BLOOM_AT, 0.55) + Vector2(0, -40), 2.8)
	await wait(4.0)
	hand = traveller.position + Vector2(48.0 * traveller.facing, -140)
	_fly(hand, 2.6)                                # not yet
	await wait(3.0)
	await _knock(_petal)
	await wait(1.4)
	await _hold(hand, 1.1)
	holding = false
	finished = true
	focus = BLOOM_AT + Vector2(-60, 0)
	_fly(BLOOM_AT, 2.6)
	await wait(2.5)
	var gone := create_tween().set_parallel()
	gone.tween_property(_petal, ^"modulate:a", 0.0, 0.8)
	gone.tween_property(_petal, ^"scale", Vector2.ONE * 0.2, 0.8)
	gone.tween_property(_warmth, ^"scale", _warmth.scale * 3.0, 1.4)
	gone.tween_property(_warmth, ^"modulate:a", 0.0, 1.8)
	create_tween().tween_property($Buds/Day, ^"modulate", Color(1.5, 1.35, 1.1), 1.6)
	await wait(1.8)
	_petal.queue_free()
	await _it_blooms()


func _fly(to: Vector2, seconds: float) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(_petal, ^"position", to, seconds).set_trans(Tween.TRANS_SINE)
	t.tween_property(_warmth, ^"position", to, seconds).set_trans(Tween.TRANS_SINE)
	t.tween_property(_petal, ^"rotation", _petal.rotation + 1.6, seconds)


## Waits until the button has been held for a while, and then let go. Who can only tap taps four times.
func _hold(hand: Vector2, least: float) -> void:
	var held := 0.0
	var taps := 0
	var was := false
	var long := 0.0
	while is_inside_tree():
		await get_tree().physics_frame
		if not is_inside_tree(): return
		var delta := get_physics_process_delta_time()
		var on := Input.is_action_pressed(&"interact")
		ask = &"" if on else &"hold_it"
		if on and not was: taps += 1; traveller.reach()
		if on: held += delta; long += delta
		elif was and (held >= least or taps >= 4): break
		was = on
		var pull := smoothstep(5.0, 12.0, long) * (0.5 + 0.5 * sin(long * 1.4))          # it would like to go
		var warm := smoothstep(0.0, least, held)
		_petal.position = hand + (BLOOM_AT - hand).normalized() * 46.0 * pull + Vector2(sin(_time * 1.6) * 5.0, sin(_time * 2.3) * 4.0)
		_petal.rotation = sin(_time * 1.2) * 0.35
		_petal.scale = Vector2.ONE * (1.0 + 0.12 * warm)
		_warmth.position = _petal.position
		_warmth.modulate.a = 0.55 + 0.35 * warm + 0.10 * sin(_time * 3.0)
		($Buds/Day as Node2D).modulate = Color(0.30, 0.28, 0.27).lerp(Color(0.95, 0.72, 0.52), warm * (0.55 + 0.45 * sin(_time * 1.9)))
	ask = &""


# ------------------------------------------------------------------ the day: the tree blooms, and from it the whole land

const TIP := 12620.0                     # the end of the great branch, the way she came from
const EYE := Vector2(11150, -3560)
const PLACES := [["ViewNear/Well", &"drip_1", 0.55, 1.0], ["ViewNear/Wall", &"dust", 0.7, 1.0], ["ViewMiddle/Night", &"lotus", 0.35, 1.2], ["ViewNear/Bamboo", &"clack_1", 0.45, 0.9], ["ViewMiddle/River", &"wade_2", 0.45, 0.8], ["ViewNear/Lamps", &"post_light", 0.4, 1.0], ["ViewMiddle/Home", &"call_1", 0.35, 1.0]]
var wave := 15400.0                      # how far the blossom has come, from right to left
var looking := false                     # the day is hers: she may walk to the end of the branch, and sit down
var _view: Array[ShaderMaterial] = []
var _inside_top: Array[Node2D] = []
var _seen := 0
var _next := 1.2
var _idle := 0.0


func _it_blooms() -> void:
	focus = Vector2(13500, TOP - 330.0)
	focus_zoom = 0.62
	_look_slow = 0.45
	await wait(1.2)
	place.hush(1.0, 9.0)
	create_tween().tween_property(self, ^"dawn", 1.0, 11.0).set_trans(Tween.TRANS_SINE)
	await wait(1.6)
	create_tween().tween_property(self, ^"_kept", 1.0, 9.0)
	create_tween().tween_method(func(v: float) -> void: MahuaTree.show_life($Path/Mahua, v), 0.0, 1.0, 7.0)
	for i in 3:                                                    # the birds come back, one kind after another
		Sound.play_at(StringName("song_%d" % i), camera.position + Vector2([-620.0, 540.0, -180.0][i], -260.0), 0.34)
		await wait(2.1)
	$Petals.emitting = true
	let_go(traveller.position + Vector2(0, -140), 9)
	# and out over the forest, crown after crown, back along the whole way she came
	place.gust(1.0)
	create_tween().tween_property(self, ^"wave", 8200.0, 8.5).set_trans(Tween.TRANS_SINE)
	await wait(1.2)
	focus = Vector2(12100, -3600)
	focus_zoom = 0.50
	var birds := Node2D.new()                                      # and then all of them, out of the crown and over it
	birds.set_script(load("res://src/flock.gd"))
	birds.z_index = 1
	add_child(birds)
	birds.call(&"rise", Vector2(13300, TOP - 260.0), Vector2(-330, -95), 11, 900.0, 0.22)
	await wait(7.4)
	_look_slow = 0.9
	looking = true
	_moment_over()
	_look_slow = 0.9


func _hour(delta: float) -> void:
	var up := dawn > 0.004
	for n: String in ["ViewFar", "ViewMiddle", "ViewNear"]:
		var v := get_node(n) as Node2D
		v.visible = up
		v.modulate.a = smoothstep(0.0, 0.35, dawn)
	if not up: return
	if _view.is_empty(): for n: String in ["ViewFar", "ViewMiddle", "ViewNear"]: for c in get_node(n).get_children(): _view.append((c as Sprite2D).material)
	for m in _view: m.set_shader_parameter(&"wave", wave)
	if _inside_top.is_empty(): for n in $Path.get_children(): if n is Sprite2D and n.position.y < -2400.0 and (n.name.begins_with("Wall") or n.name.begins_with("Side") or n.name.begins_with("Perch")): _inside_top.append(n)
	if _inside_top.size() < 40: for n in $Times.get_children() + $Flowers.get_children(): if n.position.y < -2400.0 and n.position.y > -3400.0 and n not in _inside_top: _inside_top.append(n)
	for n in _inside_top: n.modulate.a = 1.0 - smoothstep(0.0, 0.35, dawn)          # out here in the light the inside of the trunk is not seen any more
	if not looking or busy: return
	# the nearer the end of the branch, the further she sees
	var far := 1.0 - smoothstep(TIP + 60.0, 13900.0, traveller.position.x)
	if traveller.position.y > TOP + 200.0: focus = Vector2.INF; return
	focus = (traveller.position + Vector2(-120, -230)).lerp(EYE, far)
	focus_zoom = lerpf(0.60, 0.47, far)
	_idle = 0.0 if far > 0.6 else _idle + delta
	if far < 0.75 or _seen >= PLACES.size(): return
	_next -= delta
	if _next > 0.0: return
	_next = 1.7
	var p: Array = PLACES[_seen]                                   # one after another, the last first, with one sound of its own each
	_seen += 1
	var there := get_node(NodePath(p[0])) as Sprite2D
	var m := there.material as ShaderMaterial
	create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter(&"lit", v), 0.0, 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	Sound.play_at(p[1], there.global_position + Vector2(320, 240), p[2], p[3], 0, 5200.0)


## She sits down at the end of the branch, and looks. Then the last scene.
func _sit() -> void:
	busy = true
	traveller.held = true
	traveller.facing = -1.0
	traveller.peaceful = true
	await wait(0.4)
	traveller.seated = true
	create_tween().tween_property(traveller.puppet, ^"position:y", traveller.puppet.position.y + SEAT, 0.7).set_trans(Tween.TRANS_SINE)
	_look_slow = 0.35
	focus = EYE + Vector2(40, 30)
	focus_zoom = 0.52
	await wait(7.5)
	_look_slow = 1.5
	if not _saves:
		await _the_end("The Last Mahua Tree", "It blooms.", "")
		return
	_save()
	await page.fade(1.0, 1.8)
	after_all()


const SEAT := 74.0


## The scene after the last chapter (story.gd), then the title screen.
func after_all() -> void:
	Engine.time_scale = 1.0
	Sound.silence()
	director = (load("res://src/story.gd") as GDScript).new()
	director.set(&"ending", true)
	add_child(director)
	director.play(self)


## Two quick, one after a breath.
func _knock(petal: Sprite2D) -> void:
	for s: float in [0.0, 0.17, 0.45]:
		if s > 0.0: await wait(s)
		Sound.play(&"tap", 0.36, 1.32)
		var t := create_tween()
		t.tween_property(petal, ^"offset:y", 16.0, 0.06)
		t.tween_property(petal, ^"offset:y", 0.0, 0.13)


func _word(what: StringName) -> StringName: return &"sit" if what == &"sit" else super(what)


func _own_hint() -> StringName:
	var x := traveller.position.x
	if looking: return &"look_back" if _idle > 14.0 else &""
	if x > 3620.0 and x < 3900.0: return &"lung"
	if x > 5800.0 and x < 6100.0 and not lit[&"weight"]: return &"weigh"
	if x > 8260.0 and x < 9440.0 and traveller.position.y > 1200.0 and past < 0.3: return &"dry"
	if x > 10500.0 and x < 11100.0 and not heart_open:
		if lit.values().has(false): return &"asleep"
		if seed_is < 3 and traveller.position.y > 700.0: return &"no_light"
	if seed_is in [1, 2] and _stuck > (8.0 if Journey.early_help else 26.0) and x > 9500.0 and x < 10800.0:
		if traveller.position.y < 200.0 and _seed_y > KNOT: return &"knot"
		return &"seed_up" if _seed_y > KNOT else &"seed_down"
	return &"climb_out" if climbing_out and traveller.position.y > -300.0 else &""


## The three trials are read from below: what she must reach stays in the picture.
func _nearness() -> float:
	return minf(super(), sqrt(closer())) if traveller.position.x > 3700.0 and (traveller.position.x < 9500.0 or traveller.position.x < 10700.0 and not heart_open) else super()
