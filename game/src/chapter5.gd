extends Chapter
## Chapter 5: The Lost Patterns. An old settlement the forest has taken. She learns to remember: for a few breaths the place is what it was.
## Bridges are whole, the tank is full, a sapling can be tended. What she changes then is different now. And the Watcher walks only now.

const COLD := {near = Color("a9ada0"), away = Color("323c40"), shade = Color(0.78, 0.84, 0.88), sun = Vector2(0.60, 0.24), zoom = 0.84, lift = 0.0}
const TANK := {near = Color("98a49c"), away = Color("26343a"), shade = Color(0.74, 0.82, 0.86), sun = Vector2(0.56, 0.14), zoom = 0.72, lift = -40.0}
const HIGH := {near = Color("bcb8a4"), away = Color("3e484a"), shade = Color(0.82, 0.86, 0.88), sun = Vector2(0.66, 0.30), zoom = 0.68, lift = 0.0}
const WATCHED := {near = Color("8f9a92"), away = Color("20292d"), shade = Color(0.70, 0.78, 0.84), sun = Vector2(0.44, 0.20), zoom = 0.70, lift = 40.0}
const DREAD := {near = Color("a08c78"), away = Color("241f22"), shade = Color(0.80, 0.76, 0.78), sun = Vector2(0.80, 0.34), zoom = 0.72, lift = 20.0}
const THEN := {near = Color("f0c987"), away = Color("5a5a3a"), shade = Color(1.0, 0.92, 0.78)}
const WAY: Array = [[4300, COLD], [5200, TANK], [6000, TANK], [6500, COLD], [7300, HIGH], [10700, HIGH], [11600, WATCHED], [14900, WATCHED], [15700, COLD], [17300, COLD], [18000, DREAD], [21700, DREAD], [22600, COLD], [24800, COLD]]
const BREATH := 6.5                      # seconds she can remember
const REST := 2.4                        # seconds until she can do it again in full
const WET := 730.0
const DRY := 1245.0
const CHASE_FROM := 17650.0
const CHASE_LIGHT := 7
const SAFE_LIGHT := 8
const Watcher := preload("res://src/watcher.gd")

var past := 0.0                          # 0 now, 1 then
var remembering := false
var held_breath := 1.0
var tended := false
var door_open := false
var watcher: Watcher
var fade: Fade
var _ring := 0.0
var _kept := 0.0                         # how far the colours have come back for good
var _motes: Array[Sprite2D] = []
var _stone: Dictionary
var _slow := 0.0
var _time := 0.0
var _was_pressed := false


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
	for t in $Times.get_children(): t.set(&"world", self)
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
	for i in 6: _motes.append(spot(Vector2.ZERO, Vector2(17, 17), Color(1.5, 1.1, 0.55, 0.0)))
	begin("The Lost Patterns", "Chapter Five")
	bloom.hand = true
	bloom._shown = 1.0
	_settle()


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


func _cinematic() -> Node: return null                      # its story is still to be decided


func done(what: StringName) -> bool: return tended if what == &"tended" else true


func mood(x: float) -> Dictionary:
	var m := super(x)
	if director != null: return m
	var p := smoothstep(0.0, 1.0, maxf(past, _kept))
	if p <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away", "shade"]: m[k] = lerp(m[k], THEN[k], p * 0.88)
	return m


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_time += delta
	every_frame(delta)
	_colour(delta)
	_motes_round_her(delta)
	_beds()
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	if director != null: return
	_remember(delta)
	_stone_and_door(delta)
	_chase()


# ------------------------------------------------------------------ remembering

func _remember(delta: float) -> void:
	var pressed := Input.is_action_pressed(&"bloom")
	var now := pressed and not _was_pressed
	_was_pressed = pressed
	if now and not busy and traveller.wisdom.has(&"memory"):
		if remembering: _let_go()
		elif held_breath > 0.16: _go_back()
	if busy and remembering and not finished: remembering = false
	if remembering:
		held_breath -= delta / BREATH
		if held_breath <= 0.0 and not _inside(false): held_breath = 0.0; _let_go()
	else: held_breath = minf(1.0, held_breath + delta / REST)
	past = move_toward(past, 1.0 if remembering else 0.0, delta * 3.6)
	var tank := $Waters/Tank as Water
	tank.set_level(lerpf(DRY, WET, smoothstep(0.0, 1.0, past)))
	tank.visible = past > 0.01
	_slow = maxf(0.0, _slow - delta)
	Engine.time_scale = lerpf(TEMPO, 0.40, smoothstep(0.0, 0.10, _slow))


func _go_back() -> void:
	if _inside(true): Sound.play(&"knock", 0.4); return          # something stood here then
	remembering = true
	_ring = 60.0
	Sound.play(&"wake", 0.34, 1.25)
	Sound.answer(0.34)
	if not traveller.is_on_floor(): _slow = 0.22
	shake(3.0, 0.3)


func _let_go() -> void:
	if _inside(false): return
	remembering = false
	Sound.play(&"openair", 0.45, 0.6)
	if not traveller.is_on_floor(): _slow = 0.22


## Would she be caught inside something, once it is there again?
func _inside(then: bool) -> bool:
	for t in $Times.get_children(): if bool(t.get_meta(&"then")) == then and not (t.has_meta(&"after") and not done(StringName(t.get_meta(&"after")))) and t.call(&"holds", traveller.position - Vector2(0, 6)): return true
	return false


## Colour runs outward from her, and drains when she lets go.
func _colour(delta: float) -> void:
	_ring = _ring + 2700.0 * delta if remembering else maxf(0.0, _ring - 5200.0 * delta)
	var x := bloom._from
	for c in bloom.life.size():
		var goal := 1.0 if remembering and absf(x - traveller.position.x) < _ring else 0.0
		if _kept > 0.0 and absf(x - 23800.0) < _kept * 26000.0: goal = 1.0
		bloom.life[c] = move_toward(bloom.life[c], goal, delta * (4.5 if goal > 0.0 else 2.4))
		x += bloom._cell


## Her breath, as six small lights that go out one after another.
func _motes_round_her(delta: float) -> void:
	for i in 6:
		var s := _motes[i]
		var t := _time * 1.1 + i * TAU / 6.0
		s.position = s.position.lerp(traveller.position + Vector2(cos(t) * 78.0, -112.0 + sin(t) * 30.0 + 8.0 * sin(_time * 2.0 + i)), 1.0 - exp(-9.0 * delta))
		var on := (remembering or held_breath < 0.99) and held_breath * 6.0 > float(i) + 0.05 and traveller.wisdom.has(&"memory") and not busy
		s.modulate.a = move_toward(s.modulate.a, 0.85 if on else 0.0, delta * 3.0)


# ------------------------------------------------------------------ the stone and its door

func _stone_and_door(_delta: float) -> void:
	var cube := $Cube as PushStone
	cube.stuck = past < 0.5
	($Cube/Roots as Sprite2D).modulate.a = 1.0 - past
	cube.position.x = minf(cube.position.x, $Plate.position.x + 6.0)
	if not door_open and absf(cube.position.x - $Plate.position.x) < 60.0: _open_door()


func _open_door() -> void:
	door_open = true
	Sound.play(&"rolling", 0.8, 0.7)
	Sound.answer(0.4)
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
	remembering = false
	past = 0.0
	held_breath = 1.0


func _own_feeling() -> StringName:
	if fade.running or watcher.alarm > 0.15: return &"afraid"
	return &"wonder" if remembering and traveller.is_on_floor() and absf(traveller.velocity.x) < 40.0 else &""


func _beds() -> void:
	var hunted := 1.0 if fade.running else 0.0
	var watched := 1.0 if watcher.visible and watcher.awake and past < 0.5 else 0.0
	Sound.bed(&"forest", 0.60 * (1.0 - 0.75 * watched) * (1.0 - hunted))
	Sound.bed(&"deep", 0.55 * watched)
	Sound.bed(&"chase", 0.8 * hunted)
	Sound.bed(&"fade", (0.75 * hunted * clampf(1.4 - (traveller.position.x - fade.x) / 900.0, 0.2, 1.0)) + 0.5 * watcher.alarm)
	Sound.bed(&"breath", 0.4 if remembering else 0.0)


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
			Sound.play(&"grow", 0.6, 1.1)
			let_go($Times/Sapling.position + Vector2(0, -120), 3)
			_joy = 3.0
			held_breath = maxf(held_breath, 0.35)
			_save()
			await wait(0.8)
			_let_go()
			Sound.play(&"grow", 0.8, 0.7)
			shake(5.0, 1.0)
		&"patterns": _patterns()


## What was lost comes back to the wall, and from there to everything.
func _patterns() -> void:
	finished = true
	_moment(Vector2(23820, -60), 0.86)
	_look_slow = 0.7
	Sound.play(&"wake", 0.7)
	await wait(1.0)
	for k: String in ["Tree", "Deer", "People", "Birds"]:
		var m := ($Patterns.get_node(k) as Sprite2D).material as ShaderMaterial
		create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter(&"grown", v), 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE)
		Sound.answer(0.4)
		await wait(1.1)
	Sound.play(&"sing", 0.7)
	create_tween().tween_property(self, ^"_kept", 1.0, 6.0)
	await wait(6.0)
	_look_slow = 1.5
	_the_end("The Lost Patterns", "End of Chapter Five", "chapter6")


func _own_hint() -> StringName:
	var x := traveller.position.x
	if traveller.wisdom.has(&"memory"):
		if x > 1100.0 and x < 1480.0 and past < 0.3: return &"remember"
		if x > 5060.0 and x < 6000.0 and traveller.position.y > 1000.0 and past < 0.3: return &"dry"
		if x > 6300.0 and x < 7200.0 and not tended and traveller.position.y > 300.0: return &"sapling"
		if x > 15400.0 and x < 15600.0 and past < 0.3 and not door_open: return &"stuck"
	if watcher.awake and x > 11180.0 and x < 11600.0: return &"hide"
	return &"run" if fade.running and x < CHASE_FROM + 600.0 else &""
