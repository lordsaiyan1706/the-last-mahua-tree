extends "res://src/remembers.gd"
## The Stepped Well, between Chapters 5 and 6. A centre she comes back to, three ways out of it, and a climb above.
## Garden: there was water for one seedling only, so what stands today is a choice. Far side: a stone that time does not touch.
## Well: how high the water stood then. When all three lamps burn, the water is here again, now; and above it she needs all of it at once.

const DAY := {near = Color("b0bc8c"), away = Color("1d3a34"), shade = Color(0.82, 0.86, 0.86), sun = Vector2(0.62, 0.24), zoom = 0.76, lift = 0.0}
const DEEP := {near = Color("80b6a8"), away = Color("123238"), shade = Color(0.76, 0.84, 0.86), sun = Vector2(0.54, 0.14), zoom = 0.66, lift = -20.0}
const SKY := {near = Color("dcc080"), away = Color("2f4a42"), shade = Color(0.92, 0.92, 0.88), sun = Vector2(0.68, 0.34), zoom = 0.66, lift = 10.0}
const WAY: Array = [[4800, DAY], [5900, DEEP], [8800, DEEP], [9600, DAY]]
const BEDS := {&"a": Vector2(2980, 900), &"b": Vector2(4560, 900), &"c": Vector2(7450, 960)}
const BUDS := {&"west": Vector2(900, 20), &"well": Vector2(7450, 700), &"east": Vector2(12900, 640)}
const NAMES := {&"west": "West", &"well": "Well", &"east": "East"}
const DRY := 1990.0
const LOW := 1600.0
const HIGH := 1010.0
const WHEEL := Vector2(8836, 1440)
const END := Vector2(7120, -2020)
const BRIDGE_LIGHT := 7                  # from here on a fall goes back to the bridge, not to the water
const PATIENCE := 40.0                   # seconds without getting anywhere, before a word of help

var tended := &""                        # which seedling was given the water
var high := false                        # did she turn the wheel, then?
var gate_open := false
var lit := {&"west": false, &"well": false, &"east": false}
var returned := false                    # the water, now
var _now := DRY
var _then := LOW
var _lamps := {}
var _echo := {}
var _waited := 0.0
var _water: Dictionary = {}
var _last := ""


func _ready() -> void:
	key = "well"
	middle = 7000.0
	width = 14000.0
	ceiling = -3300.0
	floor_line = 2230.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/well/pieces.json")
	($Waters/Well as Water).cut(land[0], [], HIGH - 34.0)
	for k: StringName in BUDS: _lamps[k] = add_lamp(BUDS[k], 960.0 if k == &"well" else on_land(BUDS[k].x), 0.0)
	for k: StringName in [&"west", &"east"]: _echo[k] = add_lamp(Vector2(7340 if k == &"west" else 7560, 800), 960.0, 0.0)
	traveller.scarf_awake = true
	traveller.glide_fall = 520.0
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo", &"night", &"memory"]
	($KeptHigh as PushStone).lost_below = -820.0
	_set_the_place()
	begin("The Stepped Well", "What was, is still under what is")
	_kept_from = 7100.0
	start_remembering()
	for t in $Times.get_children(): if t.name.begins_with("Folk") or t.name.begins_with("Gardener") or t.name.begins_with("Painter") or t.name.begins_with("Waits"): _people.append(t.get_node(^"Art"))
	_settle()


var _people: Array[Sprite2D] = []


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	scene_air = &"air_ruin"
	place.windy = true
	place.wild = true
	small.butterflies = 3
	small.dragonflies = 3
	small.waters = func() -> Array: return [[6200.0, 8700.0, $Waters/Well.position.y]] if $Waters/Well.visible else []
	place.surfaces = [[-900, 5700, &"earth"], [5700, 9250, &"stone"], [9250, 14300, &"earth"]]
	var high_up := func() -> float: return smoothstep(-200.0, -900.0, traveller.position.y)
	var deep_down := func() -> float: return smoothstep(1050.0, 1500.0, traveller.position.y)
	var now := func() -> float: return (1.0 - past) * (1.0 - high_up.call()) * (1.0 - deep_down.call())
	var echo := func() -> Vector2: return Vector2(0.44 * smoothstep(700.0, 1900.0, traveller.position.y), 0.55 + 0.35 * smoothstep(900.0, 1900.0, traveller.position.y))          # the deeper, the longer
	place.zones = [
		{from = -2000.0, to = 16000.0, ease = 100.0, beds = {&"air_ruin": 0.60, &"wood_insects": 0.34}, details = [place.TWIG, place.BIRDS], when = now},
		{from = -2000.0, to = 16000.0, ease = 100.0, beds = {&"air_high": 0.50}, details = [], when = func() -> float: return (1.0 - past) * high_up.call()},
		{from = 5700.0, to = 9250.0, ease = 300.0, beds = {&"air_cave": 0.80}, details = [place.DRIP], when = func() -> float: return (1.0 - past) * deep_down.call()},
		{from = -2000.0, to = 16000.0, ease = 100.0, beds = {&"air_village": 0.70}, details = [], when = func() -> float: return past},
		{from = 5700.0, to = 9250.0, ease = 300.0, beds = {}, room = echo, details = []}]
	place.arrivals = [{at = 5450.0, zoom = 0.86, seconds = 6.0}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--then": past = 1.0; remembering = true; held_breath = 1e6
		"--high": high = true; _then = HIGH
		"--tend": tended = StringName(arg.get_slice("=", 1))
		"--lit": for k: StringName in lit: lit[k] = true
		"--returned": high = true; returned = true; _then = HIGH; _now = HIGH; for k: StringName in lit: lit[k] = true


func _state() -> Dictionary: return {tended = String(tended), high = high, gate = gate_open, west = lit[&"west"], well = lit[&"well"], east = lit[&"east"], returned = returned, fallen = $Fallen.position, kept_east = $KeptEast.position, kept_high = $KeptHigh.position}
func _restore(from: Dictionary) -> void:
	tended = StringName(from.get("tended", ""))
	high = from.get("high", false)
	gate_open = from.get("gate", false)
	for k: StringName in lit: lit[k] = from.get(String(k), false)
	returned = from.get("returned", false)
	$Fallen.position = from.get("fallen", $Fallen.position)
	$KeptEast.position = from.get("kept_east", $KeptEast.position)
	$KeptHigh.position = from.get("kept_high", $KeptHigh.position)


func _settle() -> void:
	if gate_open: $Gate.position.y -= 820.0
	_then = HIGH if high else LOW
	_now = HIGH if returned else DRY
	for i in 2:                                                               # saved while a stone lay in a doorway of the other time
		var s := _stone_caught(false)
		if s != null: s.position = s._home


func _cinematic() -> Node: return (load("res://src/story.gd") as GDScript).new()
func breath_time() -> float: return super() + 0.7 * lit.values().count(true) + 1.0 * count("Feathers")          # every lamp and every feather here lengthens her memory


## What things in Times wait for (then.gd).
func done(what: StringName) -> bool:
	match what:
		&"bed_a": return tended == &"a"
		&"bed_b": return tended == &"b"
		&"bed_c": return tended == &"c"
		&"low": return not high
		&"high": return high
		&"east_dark": return not lit[&"east"]            # once its lamp burns, the way there stays open
		&"mended": return lit[&"east"]
		&"empty_east": return not lit[&"east"] and not _on_plate($KeptEast, $PlateEast)
		&"empty_high": return not _on_plate($KeptHigh, $PlateHigh)
	return true


func _on_plate(stone: Node2D, plate: Node2D) -> bool: return absf(stone.position.x - plate.position.x) < 60.0 and absf(stone.position.y - plate.position.y) < 60.0


func mood(x: float) -> Dictionary:
	var m := super(x)
	var up := smoothstep(300.0, -500.0, traveller.position.y) if x > 4600.0 and x < 9000.0 else 0.0
	if up <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away", "shade", "zoom", "lift"]: m[k] = lerp(m[k], SKY[k], up * (0.4 if past > 0.5 else 1.0))
	return m


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_time += delta
	every_frame(delta)
	_colour(delta)
	_motes_round_her(delta)
	for k: StringName in lit: _lamps[k].power = move_toward(_lamps[k].power, 1.0 if lit[k] else 0.0, delta * 0.8)
	for k: StringName in _echo: _echo[k].power = move_toward(_echo[k].power, 0.8 if lit[k] else 0.0, delta * 0.5)
	for i in _people.size(): _people[i].frame = int(_time * (2.2 if _people[i].hframes == 4 else 1.1) + i * 0.7) % _people[i].hframes
	if _water.is_empty(): _water = Sound.thing(&"air_bank", Vector2.ZERO, 0.0, 1300.0)
	place.along(_water, 6200.0, 8700.0, $Waters/Well.position.y, 0.75 if $Waters/Well.visible and not traveller.head_under else 0.0)          # and she hears how high it stands
	Sound.bed(&"dance", 0.24 if remembering else 0.0)
	Sound.bed(&"under", 0.75 if traveller.head_under else 0.0)
	_patience(delta)
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	if director != null: return
	_remember(delta)
	_then = move_toward(_then, HIGH if high else LOW, delta * 330.0)
	var level := lerpf(_now, _then, smoothstep(0.0, 1.0, past))
	($Waters/Well as Water).set_level(level)
	$Waters/Well.visible = level < DRY - 6.0
	_stones()


# ------------------------------------------------------------------ the stones

func _stones() -> void:
	# the fallen stone is only here now
	var f := $Fallen as PushStone
	var here := past < 0.5
	f.set_physics_process(here)
	($Fallen/Shape as CollisionShape2D).disabled = not here
	($Fallen/Art as Sprite2D).modulate.a = lerpf(1.0, 0.10, smoothstep(0.15, 0.85, past))
	if f.position.y > 700.0: f.position.x = clampf(f.position.x, 2705.0, $PlateWest.position.x + 6.0)          # always room to get behind it
	else: f.position.x = maxf(f.position.x, 2010.0)
	if not gate_open and _on_plate(f, $PlateWest): _open_gate()
	# the kept stones are the same in both times
	for s: PushStone in [$KeptEast, $KeptHigh]: ($"." as Node).get_node(NodePath(String(s.name) + "/Art")).modulate = Color.WHITE.lerp(Color(0.80, 0.80, 0.80), 0.6 + 0.4 * sin(_time * 2.0))
	$KeptEast.position.x = clampf($KeptEast.position.x, 9420.0, $PlateEast.position.x + 6.0)
	$KeptHigh.position.x = maxf($KeptHigh.position.x, $PlateHigh.position.x - 6.0)


## Would a kept stone be caught inside something of that time?
func _stone_caught(then: bool) -> PushStone:
	for s: PushStone in [$KeptEast, $KeptHigh]:
		for t in $Times.get_children():
			if bool(t.get_meta(&"then")) != then or (t.has_meta(&"after") and not done(StringName(t.get_meta(&"after")))): continue
			for c in t.get_children():
				if c is CollisionShape2D and not c.one_way_collision and Rect2(c.global_position - c.shape.size * 0.5, c.shape.size).intersects(Rect2(s.position + Vector2(-74, -150), Vector2(148, 140))): return s
	return null


func _inside(then: bool) -> bool:
	if super(then): return true
	var s := _stone_caught(then)
	if s == null: return false
	if not then and held_breath <= 0.0: _send_home(s); return false          # the memory is over: the stone goes back to where it lay
	return true


func _send_home(s: PushStone) -> void:
	let_go(s.position + Vector2(0, -80), 0)
	Sound.play(&"crack", 0.5)
	s.position = s._home
	s.velocity = Vector2.ZERO


func _open_gate() -> void:
	gate_open = true
	_progress()
	Sound.play(&"stone_drag", 0.7, 0.85, 0, 2)
	_moment(Vector2(1900, 60), 0.72)
	var t := create_tween()
	t.tween_property($Gate, ^"position:y", $Gate.position.y - 820.0, 2.8).set_trans(Tween.TRANS_SINE)
	shake(5.0, 2.6)
	await t.finished
	await wait(0.5)
	_moment_over()


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	var p := traveller.position
	if not traveller.is_on_floor() and not (traveller.swimming and near(BUDS[&"well"] + Vector2(0, 260), 150.0, 120.0)): return &""
	for k: StringName in BUDS: if not lit[k] and absf(p.x - BUDS[k].x) < 130.0 and p.y > BUDS[k].y and p.y - BUDS[k].y < 330.0: return k
	if past > 0.6:
		for k: StringName in BEDS: if tended != k and near(BEDS[k], 120.0) and (k != &"c" or returned): return StringName("bed_" + k)
		if not high and near(WHEEL, 120.0): return &"wheel"
	if not finished and near(END, 260.0): return &"patterns"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	for k: StringName in BUDS: if not lit[k]: out[k] = [$Buds.get_node(NodePath(String(k).capitalize()))]
	if past > 0.6:
		for k: StringName in BEDS: if tended != k and (k != &"c" or returned): out[StringName("bed_" + k)] = [null, BEDS[k]]
		if not high: out[&"wheel"] = [$Times/WheelThen/Art]
	if not finished: out[&"patterns"] = [null, END]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"west", &"well", &"east": _light(what)
		&"bed_a", &"bed_b", &"bed_c": _tend(StringName(String(what).trim_prefix("bed_")))
		&"wheel": _turn()
		&"patterns": _patterns()


## There was water for one. The others were never trees.
func _tend(k: StringName) -> void:
	tended = k
	_progress()
	var f := $Fallen as PushStone
	if f.position.y > 700.0 and absf(f.position.x - BEDS[k].x) < 135.0: f.position.x = BEDS[k].x + (140.0 if f.position.x > BEDS[k].x else -140.0)
	Sound.play(&"splash", 0.3, 1.4)
	let_go(BEDS[k] + Vector2(0, -90), 3)
	_joy = 3.0
	held_breath = maxf(held_breath, 0.3)
	_save()
	await wait(0.8)
	_let_go()
	Sound.play(&"roots_grow", 0.55, 0.9, 0, 2)
	shake(5.0, 1.0)


func _turn() -> void:
	high = true
	_progress()
	held_breath = 1.0
	Sound.play(&"rolling", 0.5, 0.8)
	Sound.play(&"flood", 0.6, 1.0, 0, 2)
	shake(6.0, 1.6)
	var art: Sprite2D = $Times/WheelThen.get_node(^"Art")
	art.create_tween().tween_property(art, ^"modulate:v", 1.3, 0.4)
	_save()


func _light(k: StringName) -> void:
	lit[k] = true
	_progress()
	Sound.play(&"lotus", 1.0, 0.8, 0, 2)
	_moment(BUDS[k] + Vector2(0, 60), 0.92)
	let_go(BUDS[k], 5)
	_joy = 4.0
	bloom.wave(BUDS[k].x, 2600.0, 1100.0)
	await wait(2.0)
	if k != &"well":                                                          # and, far off, its echo over the well
		focus = Vector2(7450, 760)
		focus_zoom = 0.8
		await wait(2.4)
	if not lit.values().has(false): await _water_returns()
	_moment_over()


## The well remembers with her: the water is here again, today.
func _water_returns() -> void:
	returned = true
	high = true
	focus = Vector2(7420, 1080)
	focus_zoom = 0.52
	place.hush(0.0, 1.0)
	await wait(2.4)
	Sound.play(&"flood", 0.85, 0.9, 0, 2)
	place.hush(1.0, 5.0)
	shake(8.0, 5.0)
	var t := create_tween()
	t.tween_property(self, ^"_now", HIGH, 5.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	for i in 5: let_go(Vector2(6200 + 600 * i, HIGH - 30), 1)
	await wait(1.4)
	focus = Vector2(7450, -400)                                               # and up there is the way on
	await wait(3.0)


## Up here somebody painted the well as it was. Then she looks down: the water has gone still, and shows her what it is for.
func _patterns() -> void:
	finished = true
	_moment(Vector2(7120, -2340), 0.80)
	_look_slow = 0.7
	place.hush(0.0, 1.5)
	Sound.play(&"stone_wakes", 0.5, 0.9, 0, 2)
	await wait(1.8)
	Sound.play(&"wall", 0.75)                                     # she hums while it is painted again; then a girl with her
	var m := ($Patterns/Well as Sprite2D).material as ShaderMaterial
	create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter(&"grown", v), 0.0, 1.0, 5.6).set_trans(Tween.TRANS_SINE)
	for i in 3: Sound.play(&"dust", 0.9, randf_range(0.94, 1.04)); await wait(2.0)
	create_tween().tween_property(self, ^"_kept", 1.0, 5.0)
	await wait(1.6)
	# down, past everything she climbed, to the water
	_look_slow = 0.42
	focus = Vector2(8110, 1270)
	focus_zoom = 0.86
	Sound.music_away(5.0)
	await wait(5.4)
	Sound.play(&"tree_remembers", 0.40, 0.92, 0, 2)
	var dusk := spot(Vector2(8110, 1430), Vector2(1500, 1250), Color(0.01, 0.05, 0.08, 0.0), false)          # the water darkens, so that it can show something
	move_child(dusk, $Memory.get_index())
	create_tween().tween_property(dusk, ^"modulate:a", 0.86, 2.6)
	create_tween().tween_property($Memory, ^"modulate", Color(2.5, 2.2, 1.8, 1.0), 3.2).set_trans(Tween.TRANS_SINE)
	await wait(3.0)
	var bud := $Memory/Bud as Sprite2D
	create_tween().tween_property(bud, ^"modulate", Color(1.7, 1.35, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	await _petal_falls(Vector2(8110 + 502 * 0.56, 1010))
	_look_slow = 1.5
	_the_end("The Stepped Well", "The water is here again", "chapter6")


## The petal comes down to the water over the one bud, and a little of its light goes out.
func _petal_falls(to: Vector2) -> void:
	var glow := spot(to, Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	var petal := Sprite2D.new()
	petal.texture = load("res://assets/environment/golden/petal.webp")
	petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	petal.z_index = 3
	add_child(petal)
	create_tween().tween_property(petal, ^"modulate:a", 1.0, 0.8)
	create_tween().tween_property(glow, ^"modulate:a", 0.75, 0.8)
	var fall := create_tween()
	fall.tween_method(func(v: float) -> void:
		petal.position = to + Vector2(sin(v * 9.0) * 90.0 * (1.0 - v), -560.0 * (1.0 - v))
		petal.rotation = sin(v * 9.0 + 1.2) * 0.8 * (1.0 - v)
		glow.position = petal.position, 0.0, 1.0, 4.2)
	await fall.finished
	small.ring(to)
	Sound.play_at(&"drip_1", to, 0.5, 0.9, 0, 3000.0)
	create_tween().tween_property(petal, ^"modulate", Color(1.15, 0.95, 0.68, 0.75), 2.2)
	create_tween().tween_property(glow, ^"modulate:a", 0.28, 2.2)
	await wait(2.6)


# ------------------------------------------------------------------ falling, help

func _woke(_light_: int) -> void: _progress()
func _calm_down() -> void: forget()
func _lost() -> bool: return light_index >= BRIDGE_LIGHT and traveller.position.y > -620.0 and not finished and traveller.position.y < 700.0 and traveller.velocity.y > 900.0
func _own_feeling() -> StringName: return &"wonder" if remembering and traveller.is_on_floor() and absf(traveller.velocity.x) < 40.0 else &""


func _progress() -> void: _waited = 0.0


## Help comes only to who has got nowhere for a while. Settings can bring it at once.
func _patience(delta: float) -> void:
	if not busy and not get_tree().paused: _waited += delta


func _own_hint() -> StringName:
	var p := traveller.position
	var x := p.x
	if _waited < (6.0 if Journey.early_help else PATIENCE): return &"wood" if tended == &"a" and not gate_open and p.y > 700.0 and _on_way() else &""
	if x < 4900.0 and not lit[&"west"]:
		if tended == &"": return &"one_jar"
		if tended == &"a" and p.y > 700.0 and $Fallen.position.y > 700.0 and not gate_open: return &"wood"
		if gate_open: return &"again"
		return &"one_jar"
	if x > 5600.0 and x < 8980.0 and p.y > 800.0:
		if not high: return &"wheel" if x > 8600.0 else &"deep"
		if not lit[&"well"]: return &"higher"
	if x > 9000.0 and not lit[&"east"]: return &"kept" if not _on_plate($KeptEast, $PlateEast) else &"leave"
	if returned and p.y > 200.0: return &"last_jar"
	if p.y < -900.0 and p.y > -1200.0: return &"kept" if not _on_plate($KeptHigh, $PlateHigh) else &"leave"
	return &""


func _on_way() -> bool: return $Fallen.position.y > 700.0 and absf($Fallen.position.x - 2840.0) < 40.0 and absf(traveller.position.x - $Fallen.position.x) < 130.0


func _nearness() -> float: return minf(super(), sqrt(closer())) if traveller.position.x > 5600.0 and traveller.position.x < 9000.0 else super()


func hearing() -> StringName:
	if finished: return &"none"
	if past > 0.4: return &"then"
	return &"water" if returned else &""
