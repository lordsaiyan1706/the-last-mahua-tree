extends "res://src/remembers.gd"
## Chapter 5: The Lost Patterns. An old settlement the forest has taken. She learns to remember: for a few breaths the place is what it was.
## Bridges are whole, the tank is full, a sapling can be tended. What she changes then is different now. And the Watcher walks only now.

const COLD := {near = Color("b9d8b4"), away = Color("2c5a58"), shade = Color(0.78, 0.84, 0.88), sun = Vector2(0.60, 0.24), zoom = 0.84, lift = 0.0}
const TANK := {near = Color("8fd0c0"), away = Color("1c4c58"), shade = Color(0.74, 0.82, 0.86), sun = Vector2(0.56, 0.14), zoom = 0.72, lift = -40.0}
const HIGH := {near = Color("e8d79c"), away = Color("4c6e5c"), shade = Color(0.82, 0.86, 0.88), sun = Vector2(0.66, 0.30), zoom = 0.68, lift = 0.0}
const WATCHED := {near = Color("8cc4b4"), away = Color("173c4c"), shade = Color(0.70, 0.78, 0.84), sun = Vector2(0.44, 0.20), zoom = 0.70, lift = 40.0}
const DREAD := {near = Color("d88a62"), away = Color("2e2438"), shade = Color(0.80, 0.76, 0.78), sun = Vector2(0.80, 0.34), zoom = 0.72, lift = 20.0}
const WAY: Array = [[4300, COLD], [5200, TANK], [6000, TANK], [6500, COLD], [7300, HIGH], [10700, HIGH], [11600, WATCHED], [14900, WATCHED], [15700, COLD], [17300, COLD], [18000, DREAD], [21700, DREAD], [22600, COLD], [24800, COLD]]
const WET := 730.0
const DRY := 1245.0
const CHASE_FROM := 17650.0
const CHASE_LIGHT := 7
const SAFE_LIGHT := 8
const Watcher := preload("res://src/watcher.gd")

var tended := false
var door_open := false
var watcher: Watcher
var fade: Fade
var _stone: Dictionary
var _dread: Dictionary = {}
const NOW: Array = [[-900, 4300, &"leaf"], [4300, 6300, &"earth"], [6300, 27000, &"leaf"]]
const THEN_GROUND: Array = [[-900, 27000, &"earth"]]                 # then it was swept


func _ready() -> void:
	key = "chapter5"
	middle = 12000.0
	width = 25600.0
	ceiling = -1500.0
	floor_line = 1560.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/chapter5/pieces.json")
	_stone = add_lamp($Memory.position + Vector2(0, -90), $Memory.position.y, 0.0)
	($Waters/Tank as Water).cut(land[1], [], WET)
	watcher = Watcher.new()
	watcher.world = self
	watcher.from = 11250.0
	watcher.to = 15050.0
	for p: Node2D in $Cover.get_children(): if p.name.begins_with("Pillar"): watcher.covers.append(Vector2(p.position.x, 92.0))
	add_child(watcher)
	move_child(watcher, $Path.get_index())
	watcher.caught.connect(_fallen.bind(true))
	fade = Fade.new()
	add_child(fade)
	fade.setup(self, load("res://assets/environment/cloud.tres"))
	fade.caught.connect(_fallen.bind(true))
	traveller.scarf_awake = true
	traveller.glide_fall = 520.0                          # the air in the ruins hardly holds her
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo", &"night"]
	_set_the_place()
	begin("The Lost Patterns", "Chapter Five")
	_kept_from = 23800.0
	_make_her()
	start_remembering()
	_settle()


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	scene_air = &"air_ruin"
	small.butterflies = 4
	small.birds = 3
	place.surfaces = NOW
	var now := func() -> float: return 1.0 - past
	place.zones = [
		{from = -2000.0, to = 11200.0, ease = 700.0, beds = {&"air_ruin": 0.80}, details = [place.TWIG, place.BIRDS], when = now},
		{from = 11200.0, to = 15100.0, ease = 700.0, beds = {&"air_ruin": 0.38}, details = [], when = now},             # where the Watcher walks, little else is heard
		{from = 15100.0, to = 27000.0, ease = 700.0, beds = {&"air_ruin": 0.75}, details = [place.TWIG], when = func() -> float: return (1.0 - past) * (0.4 if fade.running else 1.0)},
		{from = -2000.0, to = 27000.0, ease = 100.0, beds = {&"air_village": 0.75}, details = [], when = func() -> float: return past * (0.4 if fade.running else 1.0)},
		{from = 4350.0, to = 6250.0, ease = 400.0, beds = {}, room = Vector2(0.30, 0.70), details = [place.DRIP], when = now}]
	place.frames = [{from = 4800.0, to = 6200.0, ease = 700.0, zoom = 0.95}]
	place.arrivals = [{at = 4450.0, zoom = 0.88, seconds = 5.0}, {at = 11150.0, zoom = 0.90, seconds = 5.0}, {at = 22700.0, zoom = 0.88, seconds = 6.0, look = Vector2(23800, 60)}]


func _argument(arg: String) -> void:
	match arg:
		"--wise": _learn_quietly()
		"--then": _learn_quietly(); past = 1.0; remembering = true; held_breath = 1e6


func _learn_quietly() -> void:
	if not traveller.wisdom.has(&"memory"): traveller.wisdom.append(&"memory")
	$Memory/Awake.modulate.a = 1.0
	_stone.power = 0.8


func _state() -> Dictionary: return {tended = tended, door = door_open, cube = $Cube.position.x}
func _restore(from: Dictionary) -> void:
	tended = from.get("tended", false)
	door_open = from.get("door", false)
	$Cube.position.x = from.get("cube", $Cube.position.x)
	if traveller.wisdom.has(&"memory"): _learn_quietly()


func _settle() -> void: if door_open: $Door.position.y -= 520.0


func _cinematic() -> Node: return (load("res://src/story.gd") as GDScript).new()


func done(what: StringName) -> bool: return tended if what == &"tended" else true


# A woman paints the end of the last wall. She is only there then, nobody mentions her, and only who remembers here will meet her.
const HER_AT := 23290.0
var _her: Sprite2D
var _met := 0.0                          # seconds since she noticed the girl. 0: she has not


func _make_her() -> void:
	_her = Sprite2D.new()
	_her.texture = load("res://assets/environment/story/grandmother.webp")
	_her.hframes = 3
	_her.offset = Vector2(20, -156)
	_her.scale = Vector2.ONE * 0.74
	_her.position = Vector2(HER_AT, on_land(HER_AT) + 6.0)
	_her.modulate.a = 0.0
	add_child(_her)
	move_child(_her, traveller.get_index())


func _paints(delta: float) -> void:
	var here := smoothstep(0.15, 0.85, past)
	_her.modulate.a = maxf(here, 0.09 * (1.0 - _kept)) * (1.0 - smoothstep(0.0, 0.4, _kept))
	var close := absf(traveller.position.x - HER_AT) < 360.0
	if _met == 0.0 and here > 0.9 and close and not finished: _met = 0.001; _knock_brush()
	if _met > 0.0: _met += delta
	if _met > 9.0 and past < 0.05: _met = 0.0
	var looks := _met > 1.2 and _met < 6.0             # she stops, and turns, as if she had heard someone
	_her.frame = 2 if _met > 0.0 and _met < 6.0 else int(_time * 1.4) % 3
	_her.flip_h = looks and traveller.position.x < HER_AT
	_her.offset.x = -20.0 if _her.flip_h else 20.0


func _knock_brush() -> void:
	Sound.play(&"hum", 0.42)
	for s: float in [0.0, 0.17, 0.45]:
		if s > 0.0: await wait(s)
		Sound.play(&"tap", 0.45)


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_time += delta
	_paints(delta)
	every_frame(delta)
	_colour(delta)
	_motes_round_her(delta)
	_beds()
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	if director != null: return
	_remember(delta)
	($Waters/Tank as Water).set_level(lerpf(DRY, WET, smoothstep(0.0, 1.0, past)))
	$Waters/Tank.visible = past > 0.01
	_stone_and_door(delta)
	_chase()


# ------------------------------------------------------------------ the stone and its door

func _stone_and_door(_delta: float) -> void:
	var cube := $Cube as PushStone
	cube.stuck = past < 0.5
	($Cube/Roots as Sprite2D).modulate.a = 1.0 - past
	cube.position.x = minf(cube.position.x, $Plate.position.x + 6.0)
	if not door_open and absf(cube.position.x - $Plate.position.x) < 60.0: _open_door()


func _open_door() -> void:
	door_open = true
	Sound.play(&"stone_drag", 0.7, 0.9, 0, 2)
	_moment(Vector2(17000, 0), 0.80)
	var t := create_tween()
	t.tween_property($Door, ^"position:y", $Door.position.y - 520.0, 2.6).set_trans(Tween.TRANS_SINE)
	shake(5.0, 2.4)
	await t.finished
	Sound.play(&"land", 0.7)
	await wait(0.5)
	_moment_over()


# ------------------------------------------------------------------ the chase through both times

func _chase() -> void:
	if fade.running:
		look_ahead = 330.0
		shake(clampf(1.0 - (traveller.position.x - fade.x) / 900.0, 0.0, 1.0) * 5.0 + 1.0, 0.4)
	else:
		look_ahead = 130.0
		if light_index == CHASE_LIGHT and not busy and traveller.position.x > CHASE_FROM and traveller.position.x < 21800.0: fade.start(); shake(14.0, 1.4)


func _woke(light: int) -> void:
	if light == SAFE_LIGHT: fade.hold_back(); shake(9.0, 1.2)
	watcher.awake = light == 5


func _lost() -> bool: return traveller.position.y > (1500.0 if traveller.position.x < 7000.0 else 1150.0)
func _calm_down() -> void:
	fade.reset()
	watcher.reset()
	forget()


func _own_feeling() -> StringName:
	if fade.running or watcher.alarm > 0.15: return &"afraid"
	return &"wonder" if remembering and traveller.is_on_floor() and absf(traveller.velocity.x) < 40.0 else &""


func _beds() -> void:
	var hunted := 1.0 if fade.running else 0.0
	var watched := 1.0 if watcher.visible and watcher.awake and past < 0.5 else 0.0
	place.surfaces = THEN_GROUND if past > 0.5 else NOW
	if _dread.is_empty(): _dread = Sound.thing(&"air_fade", Vector2.ZERO, 0.0, 1600.0)
	_dread.at = Vector2(fade.x, traveller.position.y)
	_dread.loud = 0.7 * fade.power
	Sound.bed(&"chase", 0.55 * hunted)
	Sound.bed(&"fade", 0.5 * watcher.alarm * watched)
	Sound.bed(&"dance", 0.26 if remembering and hunted < 0.05 else 0.0)          # somewhere behind it, they dance


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	if not traveller.wisdom.has(&"memory") and near($Memory.position): return &"memory"
	if not tended and past > 0.6 and near($Times/Sapling.position): return &"sapling"
	if not finished and near(Vector2(23800, on_land(23800)), 240.0): return &"patterns"
	return &""


func _touch(what: StringName) -> void:
	match what:
		&"memory":
			_moment(traveller.position + Vector2(20, -150), 1.10)
			var t := create_tween()
			t.tween_property($Memory/Awake, ^"modulate:a", 1.0, 0.9)
			t.parallel().tween_method(func(v: float) -> void: _stone.power = v, 0.0, 0.8, 0.9)
			await t.finished
			await learn(&"memory")
			_moment_over()
		&"sapling":
			tended = true
			Sound.play(&"roots_grow", 0.28, 1.5)
			let_go($Times/Sapling.position + Vector2(0, -120), 3)
			_joy = 3.0
			held_breath = maxf(held_breath, 0.35)
			_save()
			await wait(0.8)
			_let_go()
			Sound.play(&"roots_grow", 0.55, 0.9, 0, 2)
			shake(5.0, 1.0)
		&"patterns": _patterns()


## What was lost comes back to the wall, and from there to everything.
func _patterns() -> void:
	finished = true
	_moment(Vector2(23820, -60), 0.86)
	_look_slow = 0.7
	place.hush(0.0, 1.5)
	Sound.play(&"stone_wakes", 0.5, 0.9, 0, 2)
	await wait(1.8)
	Sound.play(&"wall", 0.75)                                     # she hums while it is painted again; then a girl with her
	for k: String in ["Tree", "Deer", "People", "Birds"]:
		var m := ($Patterns.get_node(k) as Sprite2D).material as ShaderMaterial
		create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter(&"grown", v), 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE)
		Sound.play(&"dust", 0.9, randf_range(0.94, 1.04))             # the brush, on the wall again
		await wait(2.6)
	place.hush(1.0, 6.0)
	create_tween().tween_property(self, ^"_kept", 1.0, 6.0)
	await wait(6.0)
	_look_slow = 1.5
	_the_end("The Lost Patterns", "End of Chapter Five", "well")


func _own_hint() -> StringName:
	var x := traveller.position.x
	if traveller.wisdom.has(&"memory"):
		if x > 1100.0 and x < 1480.0 and past < 0.3: return &"remember"
		if x > 5060.0 and x < 6000.0 and traveller.position.y > 1000.0 and past < 0.3: return &"dry"
		if x > 6300.0 and x < 7200.0 and not tended and traveller.position.y > 300.0: return &"sapling"
		if x > 15400.0 and x < 15600.0 and past < 0.3 and not door_open: return &"stuck"
	if watcher.awake and x > 11180.0 and x < 11600.0: return &"hide"
	return &"run" if fade.running and x < CHASE_FROM + 600.0 else &""


## Where the Watcher walks its whole height must be seen, light and all.
func _nearness() -> float:
	return minf(super(), sqrt(closer())) if traveller.position.x > 11000.0 and traveller.position.x < 15200.0 else super()
