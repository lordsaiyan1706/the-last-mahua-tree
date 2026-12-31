extends Chapter
## Chapter 3: The Bamboo Realm. Bamboo that throws her, vines to swing on, a tower to climb as the storm comes,
## the deer from the first morning to ride before the Fade, and the Pale Moth that ate the realm's patterns.

const GREEN := {near = Color("e4c274"), away = Color("1b3a38"), shade = Color(0.78, 0.84, 0.68), sun = Vector2(0.64, 0.24), zoom = 0.88, lift = 0.0}
const DEEP := {near = Color("b4b474"), away = Color("122c2e"), shade = Color(0.70, 0.80, 0.68), sun = Vector2(0.58, 0.20), zoom = 0.72, lift = 40.0}
const DUSK := {near = Color("e0935a"), away = Color("1d2e38"), shade = Color(0.72, 0.70, 0.74), sun = Vector2(0.72, 0.42), zoom = 0.76, lift = 0.0}
const NIGHT := {near = Color("7390a2"), away = Color("101e2c"), shade = Color(0.98, 1.0, 1.08), sun = Vector2(0.70, 0.18), zoom = 0.70, lift = 30.0}
const RIDE := {near = Color("8298a4"), away = Color("0f1a24"), shade = Color(1.42, 1.40, 1.44), sun = Vector2(0.80, 0.24), zoom = 0.80, lift = 10.0}
const CLEARING := {near = Color("8ba4a9"), away = Color("182a32"), shade = Color(0.98, 1.02, 1.08), sun = Vector2(0.5, 0.12), zoom = 0.74, lift = 60.0}
const DAWN := {near = Color("f0c67c"), away = Color("2c4c3c"), shade = Color(0.90, 0.88, 0.76), sun = Vector2(0.62, 0.30), zoom = 0.72, lift = 60.0}
const WAY: Array = [[1500, GREEN], [2300, GREEN], [3200, DEEP], [5600, DEEP], [6800, DUSK], [7900, DUSK], [8900, NIGHT], [9700, NIGHT], [10800, RIDE], [20400, RIDE], [21800, NIGHT], [22600, CLEARING], [24400, CLEARING]]
const POOLS := [[420, 220, 1.0], [1080, 190, 0.8], [2180, 180, 0.9], [4800, 220, 0.8], [5600, 180, 0.6], [7800, 160, 0.5]]
const DEER := 10060.0
const BEFORE_RIDE := 4                   # the light before the deer, and
const AFTER_RIDE := 5                    # the one that holds the Fade back

var fade: Fade
var storm := 0.0                         # 0 clear, 1 the full storm
var dawn := 0.0
var moth: PaleMoth
var ridden := false
var _joined := 0
var _stone: Dictionary
var _thunder := 5.0
var _gait := 0.0
var _leaping := false
var _dread: Dictionary = {}


func _ready() -> void:
	edge.kind = &"bamboo"
	key = "chapter3"
	middle = 13000.0
	width = 26000.0
	ceiling = -1900.0
	floor_line = 1500.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/chapter3/pieces.json")
	for p: Array in POOLS: pools.append({x = float(p[0]), y = on_land(p[0]), half = float(p[1]), power = float(p[2]), warm = 0.0})
	for n in $Birds.get_children() + $Swings.get_children() + $Lifts.get_children(): n.set(&"traveller", traveller)
	_stone = add_lamp($BambooStone.position + Vector2(0, -90), $BambooStone.position.y, 0.0)
	moth = $PaleMoth
	fade = Fade.new()
	add_child(fade)
	fade.setup(self, load("res://assets/environment/cloud.tres"))
	fade.swift = 1.74
	fade.caught.connect(_fallen.bind(true))
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind", &"root", &"river", &"light"]
	_set_the_place()
	begin("The Bamboo Realm", "Chapter Three")


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	scene_air = &"air_bamboo"
	small.butterflies = 4
	small.rain = func() -> float: return storm
	place.surfaces = [[-900, 9800, &"moss"], [9800, 21500, &"earth"], [21500, 26600, &"moss"]]
	var dry := func() -> float: return 1.0 - storm
	place.zones = [
		{from = -2000.0, to = 9800.0, ease = 1200.0, beds = {&"air_bamboo": 0.88, &"wood_insects": 0.34}, details = [place.CLACK, place.CLACK, place.BIRDS, place.TWIG], when = dry},
		{from = 6000.0, to = 28000.0, ease = 800.0, beds = {&"air_rain": 0.50}, when = func() -> float: return storm * (0.6 if traveller.mounted else 1.0)},
		{from = 21400.0, to = 28000.0, ease = 800.0, beds = {&"air_bamboo": 0.60}, details = [place.CLACK], when = func() -> float: return (1.0 - storm) * (1.0 - dawn)},
		{from = 21400.0, to = 28000.0, ease = 800.0, beds = {&"air_dawn": 0.80}, details = [], when = func() -> float: return dawn}]
	place.frames = [{from = 3000.0, to = 5500.0, ease = 800.0, zoom = 0.95, look = Vector2(50, 0)}]
	place.arrivals = [{at = 2950.0, zoom = 0.86, seconds = 5.0}, {at = 22000.0, zoom = 0.88, seconds = 5.0}]


func _argument(arg: String) -> void:
	match arg:
		"--wise": _learn_quietly()
		"--ride": _learn_quietly(); light_index = BEFORE_RIDE; _mount()
		"--clearing": _learn_quietly(); ridden = true; light_index = AFTER_RIDE; storm = 0.6
		"--dawn": _learn_quietly(); ridden = true; moth.gone = true; dawn = 1.0


func _learn_quietly() -> void:
	if not traveller.wisdom.has(&"bamboo"): traveller.wisdom.append(&"bamboo")
	$BambooStone/Awake.modulate.a = 1.0
	_stone.power = 0.8


func mood(x: float) -> Dictionary:
	var m := super(x)
	if dawn <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away", "shade", "sun", "zoom", "lift"]: m[k] = lerp(m[k], DAWN[k], dawn)
	return m


func _picture(delta: float) -> void: _weather(delta)


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	_steed(delta)
	_weather(delta)
	_beds()
	finish_frame(delta)
	$Fireflies.position = camera.position + Vector2(0, 200)


# ------------------------------------------------------------------ the storm

func _weather(delta: float) -> void:
	var x := traveller.position.x
	var goal := smoothstep(7000.0, 9300.0, x) * 0.55 + smoothstep(9900.0, 10900.0, x) * 0.45 - smoothstep(21000.0, 22300.0, x) * 0.45
	storm = move_toward(storm, clampf(goal, 0.0, 1.0) * (1.0 - dawn), delta * 0.5)
	var rain := ($Storm/Rain as ColorRect).material as ShaderMaterial
	rain.set_shader_parameter(&"power", storm)
	rain.set_shader_parameter(&"travel", camera.position * camera.zoom.x / 1080.0)
	($Storm/Gloom as ColorRect).color = Color.WHITE.lerp(Color(0.44, 0.54, 0.76), storm * 0.9)
	$Fireflies.emitting = storm < 0.3 or dawn > 0.5
	_thunder -= delta * storm
	var flash := $Storm/Flash as ColorRect
	flash.color.a = maxf(0.0, flash.color.a - delta * 2.6)
	if _thunder > 0.0: return
	_thunder = randf_range(2.6, 6.0) if traveller.mounted else randf_range(5.0, 10.0)
	flash.color.a = 0.0 if Journey.soft_light else 0.13      # never a full white screen; settings can turn it off
	get_tree().create_timer(0.12, false, true).timeout.connect(func() -> void: if is_instance_valid(flash) and not Journey.soft_light: flash.color.a = maxf(flash.color.a, 0.08))
	get_tree().create_timer(randf_range(0.15, 0.9), false, true).timeout.connect(func() -> void: if is_inside_tree(): Sound.play(&"near_thunder" if storm > 0.7 and randf() < 0.4 else &"far_thunder", 0.38 + 0.22 * storm, randf_range(0.88, 1.1), 2, 2); shake(4.0, 0.8))


func _beds() -> void:
	var x := traveller.position.x
	var riding := 1.0 if traveller.mounted else 0.0
	var battle := 1.0 if moth.awake and not moth.gone else 0.0
	var down := 0.0 if _leaping and not traveller.is_on_floor() else 1.0          # over the gorge there are no hooves, only air
	Sound.bed(&"gallop", 0.62 * riding * down)
	Sound.bed(&"ride", 0.9 * riding)
	Sound.bed(&"battle", 0.8 * battle)
	if _dread.is_empty(): _dread = Sound.thing(&"air_fade", Vector2.ZERO, 0.0, 2000.0)
	_dread.at = Vector2(fade.x, traveller.position.y)
	_dread.loud = fade.power * 0.7 * down
	Sound.bed(&"breath", 0.0 if traveller.gusts.is_empty() else 0.8 * (traveller.gusts[0] as Gust).strength())


# ------------------------------------------------------------------ the deer

func _steed(delta: float) -> void:
	var deer := $Steed as Sprite2D
	if not traveller.mounted:
		_gait += delta
		if not ridden or deer.position.x < 21000.0: deer.frame = [0, 1][int(_gait * 0.7) % 2] if absf(traveller.position.x - deer.position.x) > 520.0 else 2
		return
	look_ahead = 380.0
	follow = 8.0
	_gait += delta * traveller.velocity.x / (440.0 * deer.scale.x)          # one stride; no hoof slides
	var up := traveller.velocity.y
	deer.position = traveller.position + Vector2(-26.0, 4.0)
	deer.frame = 4 + int(_gait * 12.0) % 12 if traveller.is_on_floor() else (8 if up < 120.0 else 9)
	deer.rotation = lerpf(deer.rotation, clampf(up * 0.00034, -0.34, 0.30) if not traveller.is_on_floor() else atan2(ground_height(traveller.position.x + 60.0) - ground_height(traveller.position.x - 60.0), 120.0) * 0.8, 0.2)
	deer.modulate = traveller.puppet.modulate
	if fade.running: shake(clampf(1.0 - (traveller.position.x - fade.x) / 1300.0, 0.0, 1.0) * 5.0 + 1.0, 0.3)
	# the deer takes the gorge by itself, whether its hooves are down or she has already jumped, rushed or stumbled at the edge
	if traveller.position.x > 19470.0 and traveller.position.x < 20600.0 and not _leaping: _the_leap()
	if traveller.position.x > 21450.0 and traveller.is_on_floor(): _arrive()


func _mount() -> void:
	var deer := $Steed as Sprite2D
	traveller.place(Vector2(deer.position.x + 26.0, on_land(deer.position.x) - 2.0))
	traveller.mount()
	Sound.play(&"hooves", 0.8)
	fade.start()
	shake(12.0, 1.4)
	flash_now()


func flash_now() -> void: _thunder = 0.0


## The gorge: everything slows, and they are in the air.
func _the_leap() -> void:
	_leaping = true
	traveller.great_leap()
	Sound.play(&"openair", 0.8, 0.6, 0, 2)
	place.hush(0.0, 0.25)
	get_tree().create_timer(1.9, true, false, true).timeout.connect(func() -> void: if is_instance_valid(place): place.hush(1.0, 1.0))
	let_go(traveller.position, 0)
	Engine.time_scale = 0.55
	focus_zoom = 0.50
	await get_tree().create_timer(1.25, false, true, true).timeout
	Engine.time_scale = 1.0


func _exit_tree() -> void: Engine.time_scale = 1.0


func _arrive() -> void:
	ridden = true
	_leaping = false
	look_ahead = 170.0
	follow = 5.0
	traveller.held = true
	busy = true
	fade.hold_back()
	while traveller.velocity.x > 20.0: await get_tree().physics_frame
	traveller.dismount()
	traveller.velocity = Vector2.ZERO
	var deer := $Steed as Sprite2D
	deer.rotation = 0.0
	deer.frame = 2
	light_index = maxi(light_index, AFTER_RIDE)
	Sound.play(&"lamp", 0.7)
	_moment_over()
	await wait(1.2)
	# it goes back into the bamboo; it has done enough
	Sound.play(&"hooves", 0.5)
	var t := create_tween()
	deer.flip_h = true
	deer.offset.x = -179.0
	t.tween_property(deer, ^"modulate:a", 0.0, 1.6)
	t.parallel().tween_property(deer, ^"position:x", deer.position.x - 340.0, 1.6)
	t.parallel().tween_method(func(v: float) -> void: deer.frame = 16 + int(v * 1.7 * 8.0) % 8, 0.0, 1.0, 1.6)


# ------------------------------------------------------------------ touching

## The deer that waits for her. Once she rides, there are only hooves and wind.
func _company() -> float: return maxf(super(), 0.0 if ridden or traveller.mounted else 1.0 - smoothstep(620.0, 1000.0, absf(traveller.position.x - DEER)))


func _touchable() -> StringName:
	if not traveller.is_on_floor() or traveller.mounted: return &""
	if not traveller.wisdom.has(&"bamboo") and near($BambooStone.position): return &"bamboo"
	if not ridden and near(Vector2(DEER, on_land(DEER)), 170.0): return &"deer"
	return &""


func _word(what: StringName) -> StringName: return &"mount" if what == &"deer" else &"touch"


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not traveller.wisdom.has(&"bamboo"): out[&"bamboo"] = [$BambooStone/Asleep]
	if not ridden and not traveller.mounted: out[&"deer"] = [$Steed]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"bamboo":
			_moment(traveller.position + Vector2(20, -150), 1.15)
			var t := create_tween()
			t.tween_property($BambooStone/Awake, ^"modulate:a", 1.0, 0.9)
			t.parallel().tween_method(func(v: float) -> void: _stone.power = v, 0.0, 0.8, 0.9)
			await t.finished
			await learn(&"bamboo")
			_moment_over()
		&"deer":
			_moment(Vector2(DEER, on_land(DEER) - 190.0), 1.05)
			Sound.play(&"flower", 0.5, 0.6)
			await wait(1.3)
			_moment_over()
			_mount()


## Its colour returns when the moth is free, not before: here she only wakes plants and music.
func _returns_colour() -> bool: return false


func _own_feeling() -> StringName:
	if fade.running: return &"afraid"
	if focus != Vector2.INF or dawn > 0.3: return &"wonder"
	return &"cold" if storm > 0.5 and absf(traveller.velocity.x) < 30.0 else &""


func _own_hint() -> StringName:
	if traveller.mounted: return &"gallop" if traveller.position.x < 11400.0 else (&"hold" if traveller.position.x > 18750.0 and traveller.position.x < 20900.0 else &"")
	if moth.awake and not moth.gone:
		if moth.open > 0.0: return &"tired"
		if moth._state in [&"aside", &"dive"]: return &"dive"
	for f in get_tree().get_nodes_in_group(&"foe"): if f is Foe and f.guard and not f.gone and absf(f.position.x - traveller.position.x) < 420.0 and absf(f.position.y - traveller.position.y) < 200.0: return &"behind"
	return &""


func _lost() -> bool:
	var p := traveller.position
	var x := p.x
	return p.y > (1500.0 if x < 2700.0 else (1050.0 if x < 7600.0 else (1000.0 if x < 8500.0 else (480.0 if x < 12950.0 else (850.0 if x < 15400.0 else (1100.0 if x < 17800.0 else 1350.0))))))


func _calm_down() -> void:
	Engine.time_scale = 1.0
	fade.reset()
	_leaping = false
	look_ahead = 170.0
	follow = 5.0
	if not ridden:
		var deer := $Steed as Sprite2D
		deer.position = Vector2(DEER, on_land(DEER) + 4.0)
		deer.rotation = 0.0
		deer.modulate = Color.WHITE
	for s in get_tree().get_nodes_in_group(&"foe"): if s is Shard: s.queue_free()


# ------------------------------------------------------------------ the moth

## Two of the great bamboos have their patterns again. won: 0 or 1, the round just won.
func patterns_back(won: int) -> void:
	var canes := $Path.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Painted"))
	for i: int in [won, 5 - won]:
		var c := canes[i] as Sprite2D
		create_tween().tween_property(c, ^"modulate", Color(1.25, 1.2, 1.05), 1.2)
		let_go(Vector2(c.position.x, 240.0), 1)
		Sound.play(&"flower", 0.5, 0.8 + 0.12 * i)


## It gives back what it ate: its colours first, then the bamboo's, then the sky's.
func freed_the_moth() -> void:
	_moment(moth.position + Vector2(0, 40), 0.86)
	Sound.play(&"free", 0.85, 0.7, 0, 2)
	place.hush(0.0, 2.0)
	shake(12.0, 1.6)
	moth.restore()
	for i in 4:
		let_go(moth.position + Vector2(randf_range(-190, 190), randf_range(-120, 140)), 4)
		await wait(0.34)
	focus = Vector2(23160, 120)
	focus_zoom = 0.60
	moth.soar(6.5)
	Sound.play(&"returns", 0.75)
	place.hush(1.0, 6.0)
	create_tween().tween_property(self, ^"dawn", 1.0, 5.0).set_trans(Tween.TRANS_SINE)
	for c: Sprite2D in $Path.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Painted")):
		create_tween().tween_property(c, ^"modulate", Color(1.25, 1.2, 1.05), 1.4)
		let_go(Vector2(c.position.x, 300.0), 2)
		if _joined < 3: Sound.play_at(StringName("song_%d" % _joined), Vector2(c.position.x, -200.0), 0.34); _joined += 1            # cane by cane, and with each a bird
		await wait(0.42 if _joined > 2 else 1.3)
	await wait(3.6)
	finished = true
	_the_end("The Bamboo Realm", "End of Chapter Three", "ridge")


# ------------------------------------------------------------------ saving

func _state() -> Dictionary: return {ridden = ridden}


func _restore(from: Dictionary) -> void:
	ridden = from.get("ridden", false)
	if ridden: $Steed.hide()
	if traveller.wisdom.has(&"bamboo"): _learn_quietly()
	if moth.gone:
		dawn = 1.0
		for c: Node in $Path.get_children(): if c.name.begins_with("Painted"): (c as Sprite2D).modulate = Color(1.25, 1.2, 1.05)


func hearing() -> StringName:
	if traveller.mounted or fade.running or moth.awake and not moth.gone: return &"none"
	if dawn > 0.3: return &"dawn"
	if storm > 0.35: return &"rain"
	return &"none" if finished else (&"night" if traveller.position.x > 21000.0 else &"")
