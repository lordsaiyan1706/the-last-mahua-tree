extends "res://src/remembers.gd"
## Chapter 5: The Lost Patterns. An old settlement the forest has taken. She learns to remember: for a few breaths the place is what it was.
## Bridges are whole, the tank is full, a sapling can be tended. What she changes then is different now. And the Watcher walks in both, now with light in its eye and then with darkness.

const COLD := {near = Color("9cc0a0"), away = Color("1b3c3e"), shade = Color(0.78, 0.84, 0.88), sun = Vector2(0.60, 0.24), zoom = 0.84, lift = 0.0}
const TANK := {near = Color("7cbcae"), away = Color("143840"), shade = Color(0.74, 0.82, 0.86), sun = Vector2(0.56, 0.14), zoom = 0.72, lift = -40.0}
const HIGH := {near = Color("d4bf84"), away = Color("2c463e"), shade = Color(0.82, 0.86, 0.88), sun = Vector2(0.66, 0.30), zoom = 0.68, lift = 0.0}
const WATCHED := {near = Color("78b0a0"), away = Color("102c38"), shade = Color(0.70, 0.78, 0.84), sun = Vector2(0.44, 0.20), zoom = 0.70, lift = 40.0}
const DREAD := {near = Color("c87c56"), away = Color("221c2c"), shade = Color(0.80, 0.76, 0.78), sun = Vector2(0.80, 0.34), zoom = 0.72, lift = 20.0}
const WAY: Array = [[4300, COLD], [5200, TANK], [6000, TANK], [6500, COLD], [7300, HIGH], [10700, HIGH], [11600, WATCHED], [19900, WATCHED], [20800, COLD], [22420, COLD], [23120, DREAD], [26820, DREAD], [27720, COLD], [29920, COLD]]
const WET := 730.0
const DRY := 1245.0
const CHASE_FROM := 22770.0
const CHASE_LIGHT := 9
const SAFE_LIGHT := 10
const Watcher := preload("res://src/watcher.gd")
const Tower := preload("res://src/tower.gd")

var tended := false
var door_open := false
var watcher: Watcher
var tower: Tower
var fade: Fade
var _stone: Dictionary
var _dread: Dictionary = {}
const NOW: Array = [[-900, 4300, &"leaf"], [4300, 6300, &"earth"], [6300, 32000, &"leaf"]]
const THEN_GROUND: Array = [[-900, 32000, &"earth"]]                 # then it was swept


func _ready() -> void:
	key = "chapter5"
	middle = 12000.0
	width = 30720.0
	version = 2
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
	watcher.sleeper = true
	watcher.from = 11250.0
	watcher.to = FIELD
	for p: Node2D in $Cover.get_children(): if p.name.begins_with("Pillar"): watcher.covers.append(Vector2(p.position.x, 92.0))
	add_child(watcher)
	move_child(watcher, $Path.get_index())
	watcher.caught.connect(_fallen.bind(true))
	tower = Tower.new()
	tower.world = self
	add_child(tower)
	fade = Fade.new()
	add_child(fade)
	fade.setup(self, load("res://assets/environment/cloud.tres"))
	fade.caught.connect(_fallen.bind(true))
	traveller.scarf_awake = true
	traveller.glide_fall = 520.0                          # the air in the ruins hardly holds her
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo", &"night"]
	_set_the_place()
	for p: Node2D in $Lamps.get_children(): _lamps.append({node = p, x = p.position.x, lamp = add_lamp(p.position + Vector2(0, -284), p.position.y, 0.0), left = 0.0})
	_older_save()
	begin("The Lost Patterns", "Chapter Five")
	_kept_from = 28920.0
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
		{from = -2000.0, to = 11200.0, ease = 700.0, beds = {&"air_ruin": 0.66, &"wood_insects": 0.36}, details = [place.TWIG, place.BIRDS], when = now},
		{from = 11200.0, to = 20050.0, ease = 700.0, beds = {&"air_ruin": 0.38}, details = [], when = now},             # where the Watcher walks, little else is heard
		{from = 20050.0, to = 32000.0, ease = 700.0, beds = {&"air_ruin": 0.75}, details = [place.TWIG], when = func() -> float: return (1.0 - past) * (0.4 if fade.running else 1.0)},
		{from = -2000.0, to = 32000.0, ease = 100.0, beds = {&"air_village": 0.75}, details = [], when = func() -> float: return past * (0.4 if fade.running else 1.0)},
		{from = 4350.0, to = 6250.0, ease = 400.0, beds = {}, room = Vector2(0.30, 0.70), details = [place.DRIP], when = now}]
	place.frames = [{from = 4800.0, to = 6200.0, ease = 700.0, zoom = 0.95}]
	place.arrivals = [{at = 4450.0, zoom = 0.88, seconds = 5.0}, {at = 11150.0, zoom = 0.90, seconds = 5.0}, {at = 15560.0, zoom = 0.90, seconds = 5.0}, {at = 27820.0, zoom = 0.88, seconds = 6.0, look = Vector2(28920, 60)}]


func _argument(arg: String) -> void:
	match arg:
		"--wise": _learn_quietly()
		"--broken": _learn_quietly(); broken = true; light_index = 7
		"--field": _learn_quietly(); light_index = 6
		"--met": met = true; _flame = 0.0
		"--then": _learn_quietly(); past = 1.0; remembering = true; held_breath = 1e6


func _learn_quietly() -> void:
	if not traveller.wisdom.has(&"memory"): traveller.wisdom.append(&"memory")
	$Memory/Awake.modulate.a = 1.0
	_stone.power = 0.8


func _state() -> Dictionary: return {tended = tended, door = door_open, cube = $Cube.position.x, wall = broken, shown = shown, met = met, tower = tower.seen, hoist = tower.hoist.position.y}
func _restore(from: Dictionary) -> void:
	tended = from.get("tended", false)
	door_open = from.get("door", false)
	broken = from.get("wall", false)
	shown = from.get("shown", false)
	met = from.get("met", false)
	tower.seen = from.get("tower", light_index > 2)          # who is past it has been past it
	tower.place_hoist(from.get("hoist", Tower.LOW))
	$Cube.position.x = from.get("cube", $Cube.position.x)
	if traveller.wisdom.has(&"memory"): _learn_quietly()


func _settle() -> void:
	if met or light_index > 5: met = true; _flame = 0.0
	if door_open: $Door.position.y -= 520.0
	if light_index == 2 and tower.seen: traveller.place(tower.woke_at())
	if not shown and not finished: return
	_kept = 1.0
	for k: String in ["Patterns/Tree", "Patterns/Deer", "Patterns/People", "Patterns/Birds", "Corner/Well"]: ((get_node(k) as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", 1.0)
	if shown and not finished: _petal_comes(CORNER + Vector2(-20, -330))


func _cinematic() -> Node: return (load("res://src/story.gd") as GDScript).new()


func done(what: StringName) -> bool: return tended if what == &"tended" else (broken if what == &"wall" else true)


# A woman paints the end of the last wall. She is only there then, nobody mentions her, and only who remembers here will meet her.
const HER_AT := 28410.0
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
	_watch(delta)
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
	_moment(Vector2(22120, 0), 0.80)
	var t := create_tween()
	t.tween_property($Door, ^"position:y", $Door.position.y - 520.0, 2.6).set_trans(Tween.TRANS_SINE)
	shake(5.0, 2.4)
	await t.finished
	Sound.play(&"land", 0.7)
	await wait(0.5)
	_moment_over()


# ------------------------------------------------------------------ the Watcher comes back: it follows light
# Somebody kept these lamps burning once. What she keeps alight then burns now, for a while, and it goes to look.
# 1 it stares through an open gate that was barred then: a lamp draws it off. 2 a wall that was never open: the lamp at its foot brings the Watcher, and its leg.
# 3 now it stares at the hole it made: the other lamp draws it off again.

const FIELD := 15050.0
const GATE := 17200.0
const WALL := 19700.0
const BURNS := 12.0
var broken := false
var _breaking := false
var _lamps: Array[Dictionary] = []


## A journey from before this stretch was here goes on where it was.
func _older_save() -> void:
	if get_tree().current_scene != self or not OS.get_cmdline_user_args().is_empty(): return                  # tests and films save nothing (begin() decides it the same way)
	var from := Journey.read(key)
	if int(from.get("version", 0)) != 1: return
	from.version = 2
	from.wall = int(from.get("light", -1)) > 6
	if from.wall: from.light = int(from.light) + 2
	if from.has("cube"): from.cube = float(from.cube) + 5120.0
	Journey.write(key, from)


func _keep(i: int) -> void:
	for l in _lamps: l.left = 0.0                                # one hand, one flame
	_lamps[i].left = BURNS * (1.5 if Journey.easy else 1.0)
	Sound.play(&"post_light", 0.7)
	_joy = 1.6
	held_breath = maxf(held_breath, 0.3)


func _watch(delta: float) -> void:
	var lure := NAN
	for l in _lamps:
		if past < 0.5 and not busy: l.left = maxf(0.0, l.left - delta)
		if l.left > 0.0: lure = l.x
		var burns: float = clampf(l.left / 3.0, 0.0, 1.0)
		var t: float = _time * 6.3 + l.x
		var shines := maxf(past, burns) * (0.92 + 0.06 * sin(t) + 0.04 * sin(t * 2.1) - (0.25 * absf(sin(t * 1.7)) if past < 0.5 and l.left < 3.0 else 0.0))
		l.lamp.power = shines if delta == 0.0 else move_toward(l.lamp.power, shines, delta * 3.0)
		(l.node.get_node(^"Awake") as Sprite2D).modulate.a = l.lamp.power
	watcher.awake = light_index in [5, 6, 7] and (met or light_index > 5)
	_beside(delta)
	watcher.from = 11250.0 if light_index < 6 else (15300.0 if light_index == 6 else 17400.0)
	watcher.to = FIELD if light_index < 6 else (17600.0 if light_index == 6 else 19950.0)
	watcher.lure = lure if light_index in [6, 7] else NAN
	watcher.post = GATE if light_index == 6 else (WALL if light_index == 7 and broken else (17000.0 if light_index > 7 else NAN))
	if light_index == 7 and not broken: watcher.to = 19200.0 if is_nan(lure) or past > 0.5 else 19950.0          # it has not turned to the lamp before she is back
	if light_index == 7 and not broken and not _breaking and not busy and lure == _lamps[2].x and absf(watcher.beam_x - lure) < 20.0 and absf(watcher.head_x() - lure) < 40.0: _break_through()


# ------------------------------------------------------------------ how she meets it (0.46)
# An old painting: the people of the place, and it among them. She comes close, the lamp beside it dies, and in the dark an eye opens.

const PAINTING := 11480.0
var met := false
var _meets := false
var _left: Dictionary = {}               # the lamp somebody left burning there
var _flame := 1.0
var _night: CanvasModulate
var _dusk := 0.0                         # 0..1: how dark it has become round them


## The lamp and the painting, every frame. The nearer she is the more of its colour the lamp brings out; in a memory all of it is there.
func _beside(delta: float) -> void:
	if _night != null: _night.color = Color.WHITE.lerp(Color(0.34, 0.38, 0.50), _dusk)
	if _left.is_empty(): _left = add_lamp($Left.position + Vector2(0, -284), $Left.position.y, 0.0)
	var t := _time * 5.7
	_left.power = _flame * (0.90 + 0.06 * sin(t) + 0.04 * sin(t * 2.3)) * 0.9
	($Left/Awake as Sprite2D).modulate.a = clampf(_flame * 1.2, 0.0, 1.0)
	var close := 1.0 - smoothstep(160.0, 460.0, absf(traveller.position.x - PAINTING))
	var there := maxf(smoothstep(0.1, 0.9, past), (0.22 + 0.74 * close) * _flame + (0.50 if met else 0.0) * (1.0 - _flame))
	var art := $Together/Art as Sprite2D
	art.modulate.a = there if delta == 0.0 else move_toward(art.modulate.a, there, delta * 1.4)
	if light_index != 5 or met or _meets or busy: return
	if traveller.position.x > PAINTING - 165.0 and traveller.position.x < FIELD and traveller.is_on_floor(): _meet()


func mood(x: float) -> Dictionary:
	var m := super(x)
	if _dusk <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away"]: m[k] = (m[k] as Color).lerp(Color(0.03, 0.045, 0.06), _dusk * 0.80)
	return m


func _flame_to(to: float, seconds: float) -> void: create_tween().tween_property(self, ^"_flame", to, seconds)


func _meet() -> void:
	_meets = true
	_night = CanvasModulate.new()
	add_child(_night)
	_moment(Vector2(PAINTING + 30.0, 30.0), 1.26)                 # first only the painting
	traveller.velocity.x = 0.0
	await wait(2.3)
	place.hush(0.0, 0.8)                                          # the birds stop before the lamp does
	for f: Array in [[0.35, 0.07, 0.10], [0.95, 0.12, 0.34], [0.22, 0.06, 0.09], [0.70, 0.10, 0.20], [0.12, 0.08, 0.16], [0.55, 0.10, 0.26]]:
		_flame_to(f[0], f[1])
		if f[0] < 0.4: Sound.play(&"flicker", 0.30, randf_range(1.1, 1.3))
		await wait(f[1] + f[2])
	_flame_to(0.0, 0.5)
	create_tween().tween_property(self, ^"_dusk", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	focus = Vector2(11830, -10)                                   # and the dark behind it comes into the picture
	focus_zoom = 0.94
	await wait(1.7)
	Sound.play_at(&"breath", watcher._head, 0.5, 0.55, 0, 2600.0)
	create_tween().tween_property(watcher, ^"stirs", 1.0, 2.6).set_trans(Tween.TRANS_SINE)
	await wait(3.2)
	met = true                                                    # it gets up: its colours are those of the painting
	focus = Vector2(12130, -130)
	focus_zoom = 0.66
	create_tween().tween_property(self, ^"_dusk", 0.0, 2.8).set_trans(Tween.TRANS_SINE)
	place.hush(1.0, 3.5)
	while watcher.woken < 0.96: await get_tree().physics_frame
	_night.queue_free()
	_night = null
	_meets = false
	_moment_over()


func _break_through() -> void:
	_breaking = true
	_moment(Vector2(19300, -80), 0.66)
	place.hush(0.0, 0.6)
	await wait(0.9)
	Sound.play_at(&"joint", Vector2(WALL, -300), 0.7, 0.7, 4, 2400.0)
	await watcher.stamp(Vector2(WALL + 10.0, on_land(WALL) - 20.0))
	broken = true
	Sound.play(&"land", 0.9, 0.6, 0, 2)
	Sound.play(&"stone_drag", 0.6, 0.75)
	shake(17.0, 1.5)
	place.gust(1.0)
	_lamps[2].left = minf(_lamps[2].left, 2.6)                  # and the wind of it blows out the lamp
	_rubble()
	await wait(1.5)
	await watcher.lift()
	place.hush(1.0, 3.0)
	_breaking = false
	_moment_over()


## Stones and dust, away from the foot.
func _rubble() -> void:
	for k in 2:
		var p := CPUParticles2D.new()
		p.texture = dot
		p.one_shot = true
		p.explosiveness = 0.95
		p.amount = (30 if k == 0 else 26) if Graphics.now.specks == 2 else 12
		p.lifetime = 1.3 if k == 0 else 2.6
		p.position = Vector2(WALL, on_land(WALL) - 300.0)
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(150, 280)
		p.direction = Vector2(0, -1)
		p.spread = 100.0
		p.gravity = Vector2(0, 1500 if k == 0 else -20)
		p.initial_velocity_min = 90.0 if k == 0 else 30.0
		p.initial_velocity_max = 520.0 if k == 0 else 160.0
		p.scale_amount_min = 0.35 if k == 0 else 2.4
		p.scale_amount_max = 1.1 if k == 0 else 5.5
		p.color = Color(0.50, 0.36, 0.24, 1.0) if k == 0 else Color(0.62, 0.50, 0.38, 0.30)
		p.color_ramp = ($Pollen as CPUParticles2D).color_ramp
		add_child(p)
		p.finished.connect(p.queue_free)
		p.emitting = true


# ------------------------------------------------------------------ the chase through both times

func _chase() -> void:
	if fade.running:
		look_ahead = 330.0
		shake(clampf(1.0 - (traveller.position.x - fade.x) / 900.0, 0.0, 1.0) * 5.0 + 1.0, 0.4)
	else:
		look_ahead = 170.0
		if light_index <= CHASE_LIGHT and not busy and traveller.position.x > CHASE_FROM and traveller.position.x < 26920.0: light_index = CHASE_LIGHT; fade.start(); shake(14.0, 1.4)          # however she came here (0.86)


func _woke(light: int) -> void:
	if light == SAFE_LIGHT: fade.hold_back(); shake(9.0, 1.2)


func _back_at() -> Vector2: return tower.woke_at() if light_index == 2 and tower.seen else super()
func _lost() -> bool: return traveller.position.y > (1500.0 if traveller.position.x < 7000.0 else 1150.0)
func _calm_down() -> void:
	fade.reset()
	for l in _lamps: l.left = 0.0
	_watch(0.0)
	watcher.reset()
	forget()


func _own_feeling() -> StringName:
	if fade.running or watcher.alarm > 0.15: return &"afraid"
	return &"wonder" if remembering and traveller.is_on_floor() and absf(traveller.velocity.x) < 40.0 else &""


func _beds() -> void:
	var hunted := 1.0 if fade.running else 0.0
	var watched := 1.0 if watcher.visible and watcher.awake else 0.0
	place.surfaces = THEN_GROUND if past > 0.5 else NOW
	if _dread.is_empty(): _dread = Sound.thing(&"air_fade", Vector2.ZERO, 0.0, 1600.0)
	_dread.at = Vector2(fade.x, traveller.position.y)
	_dread.loud = 0.7 * fade.power
	Sound.bed(&"chase", 0.55 * hunted)
	Sound.bed(&"fade", 0.5 * watcher.alarm * watched)
	Sound.bed(&"dance", 0.55 if remembering and hunted < 0.05 and not tower._shows else 0.0)          # a melody that was here then


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	if not traveller.wisdom.has(&"memory") and near($Memory.position): return &"memory"
	if not tended and past > 0.6 and near($Times/Sapling.position): return &"sapling"
	if past > 0.6: for i in _lamps.size(): if _lamps[i].left < 1.0 and near((_lamps[i].node as Node2D).position): return StringName("lamp_%d" % i)
	if not finished and not shown and near(Vector2(28920, on_land(28920)), 240.0): return &"patterns"
	if not finished and shown and near(CORNER, 190.0, 120.0): return &"corner"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not traveller.wisdom.has(&"memory"): out[&"memory"] = [$Memory/Asleep]
	if past > 0.6:
		if not tended: out[&"sapling"] = [$Times/Sapling/Art]
		for i in _lamps.size(): if _lamps[i].left < 1.0: out[StringName("lamp_%d" % i)] = [(_lamps[i].node as Node2D).get_node(^"Asleep")]
	if not finished: out[&"corner" if shown else &"patterns"] = [null, CORNER if shown else Vector2(28920, on_land(28920))]
	return out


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
		&"corner": _corner()
		_: if String(what).begins_with("lamp_"): _keep(String(what).to_int())


## What was lost comes back to the wall, and from there to everything.
func _patterns() -> void:
	_moment(Vector2(28940, -60), 0.86)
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
	await wait(3.4)
	# a last piece of the wall. Nobody stands there, and a brush is heard
	place.hush(0.15, 1.2)
	focus = CORNER + Vector2(-60, -250)
	focus_zoom = 1.0
	await wait(1.9)
	var last := ($Corner/Well as Sprite2D).material as ShaderMaterial
	create_tween().tween_method(func(v: float) -> void: last.set_shader_parameter(&"grown", v), 0.0, 1.0, 5.2).set_trans(Tween.TRANS_SINE)
	for i in 3:
		Sound.play(&"dust", 0.9, 1.06 - 0.05 * i)
		await wait(1.7)
	await _petal_comes(CORNER + Vector2(-20, -330))
	shown = true
	place.hush(1.0, 4.0)
	_look_slow = 1.5
	_moment_over()


# ------------------------------------------------------------------ the last corner: where to go now
# Four paintings came back because she touched the wall. The fifth comes by itself: steps, going down to water. The petal waits beside it until she
# lays her hand on it. Nothing is said.

const CORNER := Vector2(30090, 326)
var shown := false
var _guide: Array[Node2D] = []


func _petal_comes(to: Vector2) -> void:
	var from := traveller.position + Vector2(60, -190)
	var glow := spot(from, Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	var petal := Sprite2D.new()
	petal.texture = load("res://assets/environment/golden/petal.webp")
	petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	petal.scale = Vector2.ONE * 0.8
	petal.z_index = 3
	add_child(petal)
	_guide = [petal, glow]
	var t := create_tween().set_parallel()
	for n in _guide: n.position = from; t.tween_property(n, ^"position", to, 2.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(petal, ^"modulate:a", 0.9, 0.8)
	t.tween_property(glow, ^"modulate:a", 0.6, 0.8)
	t.tween_property(petal, ^"rotation", 2.4, 2.6)
	await t.finished


## She lays her hand on it. The petal knocks twice; the third does not come.
func _corner() -> void:
	finished = true
	_moment(CORNER + Vector2(-90, -230), 1.24)
	_look_slow = 1.0
	place.hush(0.0, 1.2)
	traveller.reach()
	await wait(1.0)
	var last := $Corner/Well as Sprite2D
	Sound.play(&"memory", 0.4, 0.9)
	create_tween().tween_property(last, ^"modulate", Color(1.5, 1.4, 1.2), 2.4)
	await wait(1.6)
	for i in 2:
		if i > 0: await wait(0.17)
		Sound.play(&"tap", 0.34, 1.32)
		if not _guide.is_empty():
			var t := create_tween()
			t.tween_property(_guide[0], ^"offset:y", 16.0, 0.06)
			t.tween_property(_guide[0], ^"offset:y", 0.0, 0.13)
	await wait(1.7)
	Sound.play(&"drip_1", 0.5)                                   # far down behind the picture, water
	await wait(1.2)
	for n in _guide: create_tween().tween_property(n, ^"modulate:a", 0.0, 1.4)
	_look_slow = 1.5
	_the_end("The Lost Patterns", "End of Chapter Five", "well")


func _own_hint() -> StringName:
	var x := traveller.position.x
	if traveller.wisdom.has(&"memory"):
		if tower.hint() != &"" and past < 0.3: return tower.hint()
		if x > 1100.0 and x < 1480.0 and past < 0.3: return &"remember"
		if x > 5060.0 and x < 6000.0 and traveller.position.y > 1000.0 and past < 0.3: return &"dry"
		if x > 6300.0 and x < 7200.0 and not tended and traveller.position.y > 300.0: return &"sapling"
		if x > 20520.0 and x < 20720.0 and past < 0.3 and not door_open: return &"stuck"
	if watcher.awake and past > 0.5 and light_index == 5 and x > 11180.0 and x < 13600.0: return &"dark"
	if watcher.awake and watcher.woken > 0.9 and x > 11180.0 and x < 11640.0: return &"hide"
	if light_index == 6 and past < 0.3 and _lamps[0].left <= 0.0 and x > 15900.0 and x < 16800.0: return &"kept_lamp"
	if light_index == 7 and past < 0.3 and not broken and _lamps[2].left <= 0.0 and x > 19150.0 and x < 19560.0: return &"heavy"
	if shown and not finished and x < 29700.0: return &"corner"
	return &"run" if fade.running and x < CHASE_FROM + 600.0 else &""


## Where the Watcher walks its whole height must be seen, light and all.
func _nearness() -> float:
	if tower != null and tower._up > 0.0: return super() * tower.opens()
	return minf(super(), sqrt(closer())) if traveller.position.x > 11000.0 and traveller.position.x < 20000.0 else super()


func hearing() -> StringName:
	if fade.running or finished: return &"none"
	return &"then" if past > 0.4 else &""
