extends Chapter
## The Ridge of Winds, between Chapters 3 and 4. Above the bamboo there is only grass, and one wind. A woven screen lets it go on or sends it up.
## Canes bow in it and are a path; when it lets go they throw her. At the end she lets it into the hollow canes, and they hum.

const EDGE := {near = Color("f0c67c"), away = Color("2c5654"), shade = Color(0.84, 0.82, 0.74), sun = Vector2(0.70, 0.30), zoom = 0.86, lift = 0.0}
const OPEN := {near = Color("f2c47a"), away = Color("3c6c78"), shade = Color(0.86, 0.80, 0.72), sun = Vector2(0.72, 0.36), zoom = 0.72, lift = 30.0}
const OVER := {near = Color("f2c078"), away = Color("3c6c78"), shade = Color(0.86, 0.80, 0.72), sun = Vector2(0.73, 0.38), zoom = 0.60, lift = -40.0}
const HIGH := {near = Color("f0b86c"), away = Color("3e6880"), shade = Color(0.88, 0.80, 0.72), sun = Vector2(0.74, 0.40), zoom = 0.66, lift = 20.0}
const FLIGHT := {near = Color("f0a85c"), away = Color("4a6480"), shade = Color(0.90, 0.78, 0.72), sun = Vector2(0.76, 0.46), zoom = 0.60, lift = -60.0}
const LATE := {near = Color("f08e4c"), away = Color("584c76"), shade = Color(0.92, 0.76, 0.72), sun = Vector2(0.78, 0.50), zoom = 0.72, lift = 20.0}
const EVENING := {near = Color("f07e44"), away = Color("543f76"), shade = Color(0.92, 0.74, 0.72), sun = Vector2(0.80, 0.54), zoom = 0.72, lift = 70.0}
const WAY: Array = [[600, EDGE], [1700, OPEN], [2300, OPEN], [3000, OVER], [4000, OVER], [4500, OPEN], [6300, HIGH], [7300, HIGH], [8200, FLIGHT], [9500, FLIGHT], [10300, LATE], [12500, LATE], [13300, EVENING]]
const PATIENCE := 12.0
const BORNE := {"ScreenB": Vector2(4290, 70), "ScreenE": Vector2(9890, -720)}      # up to this x the wind carries her, and never lower than this y, as long as she holds the scarf open
const GATE_WAITS := 9.0                  # seconds the gate stays open once the wheel has stopped, and
const GATE_FALLS := 4.0                  # seconds it takes to close

var gate := 0.0                          # 0 shut, 1 open
var shown := false                       # she has been shown what the wheel does
var humming := 0.0
var _spin := 0.0
var _speed := 0.0
var _waited := 0.0
var _open_for := 0.0
var _seen := {}
var _saw := false                         # the land from above, for the first time
var _wide := false                        # dark bars above and below while the wind carries her


func _ready() -> void:
	edge.kind = &"open"
	key = "ridge"
	middle = 7000.0
	width = 14900.0
	ceiling = -2500.0
	floor_line = 1500.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/ridge/pieces.json")
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo"]
	_set_the_place()
	begin("The Ridge of Winds", "There is nothing up here to hold on to")
	for s in $Screens.get_children():
		s.world = self
		s.dress($Winds.get_node(NodePath(s.name + "Along")), $Winds.get_node(NodePath(s.name + "Up")))
	for r in $Path/Rows.get_children(): r.world = self


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	scene_air = &"ridge_wind"
	small.butterflies = 2
	small.birds = 5
	place.surfaces = [[-900, 700, &"moss"], [700, 15000, &"grass"]]
	place.zones = [
		{from = -2000.0, to = 1000.0, ease = 1000.0, beds = {&"air_bamboo": 0.70}, details = [place.CLACK, place.BIRDS]},
		{from = 1000.0, to = 16000.0, ease = 1000.0, beds = {&"ridge_wind": 0.46, &"wood_insects": 0.20}, details = []}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--turn": for n: String in arg.get_slice("=", 1).split(","): screen("Screen" + n).set_now(not screen("Screen" + n).up)
		"--gate": gate = 1.0; shown = true
		"--hum": humming = 1.0


func screen(n: String) -> Node2D: return $Screens.get_node(NodePath(n))
func _state() -> Dictionary: return {screens = $Screens.get_children().map(func(s: Node) -> bool: return s.up), shown = shown}
func _restore(from: Dictionary) -> void:
	var all: Array = from.get("screens", [])
	for i in all.size(): ($Screens.get_child(i) as Node2D).set_now(all[i])
	shown = from.get("shown", false)


func _cinematic() -> Node: return Story.new()


# ------------------------------------------------------------------ the wheel, and its gate

func _physics_process(delta: float) -> void:
	if director != null: return
	_bear_her_up()
	var e := screen("ScreenE")
	var blown: float = e.aloft()
	_speed = move_toward(_speed, 7.0 * blown, delta * 5.0)
	_spin += _speed * delta
	($Wheel as Node2D).rotation = _spin
	_open_for = GATE_WAITS if blown > 0.6 else maxf(0.0, _open_for - delta)
	var goal := 1.0 if _open_for > 0.0 and (blown > 0.6 or gate > 0.0) else 0.0
	if gate >= 1.0 and goal < 1.0: Sound.play(&"creak", 0.7, 0.7)
	if goal < gate and absf(traveller.position.x - 9990.0) < 150.0 and traveller.position.y > -1900.0: goal = gate      # never on her
	if goal > gate and gate < 0.05: Sound.play(&"roots_grow", 0.35, 1.3)
	var before := gate
	gate = move_toward(gate, goal, delta * (0.7 if goal > gate else 1.0 / GATE_FALLS))
	if before > 0.0 and gate <= 0.0: Sound.play(&"land", 0.4, 0.6)
	$Gate.position.y = -556.0 + 1330.0 * smoothstep(0.0, 1.0, gate)
	if blown > 0.6 and not shown and not busy and director == null: _show_the_gate()


## She comes up over the edge, and there it all is.
func _first_sight() -> void:
	_saw = true
	if light_index > 1: return
	_moment(Vector2(2250, -120), 0.70)
	page.bars(true)
	_look_slow = 0.9
	await wait(0.7)
	Sound.play(&"gust", 0.45, 0.9)
	focus = Vector2(3150, -330)
	focus_zoom = 0.46
	let_go(Vector2(2300, -40), 3)
	await wait(4.2)
	_look_slow = 1.3
	page.bars(false)
	_moment_over()


## The wind over a gap carries whoever holds the scarf open, however late she opened it.
func _bear_her_up() -> void:
	if not traveller.gliding: return
	for n: String in BORNE:
		var by: Vector2 = BORNE[n]
		if not traveller.gusts.has(screen(n).lane) or traveller.position.x > by.x: continue
		traveller.glide_fall = clampf((by.y - traveller.position.y) * 0.6, 40.0, 260.0)            # high up she sinks, lower down she floats
		if traveller.position.y > by.y: traveller.velocity.y = move_toward(traveller.velocity.y, -300.0, 90.0)


## The first time she sees what the wheel is for, far over there.
func _show_the_gate() -> void:
	shown = true
	_moment($Wheel.position + Vector2(-60, 120), 0.80)
	await wait(1.4)
	_look_slow = 2.6
	focus = Vector2(9890, -760)
	focus_zoom = 0.70
	await wait(2.4)
	_look_slow = 1.5
	_moment_over()


# ------------------------------------------------------------------ every frame

func _picture(delta: float) -> void:
	var c: Vector2 = camera.get_screen_center_position()
	var m := $Air/Fill.material as ShaderMaterial
	m.set_shader_parameter(&"late", smoothstep(7600.0, 12600.0, c.x))
	m.set_shader_parameter(&"shift", Vector2(clampf(c.x / width, 0.0, 1.0), clampf(0.75 + (c.y - 400.0) / 5200.0, 0.0, 1.0)))
	_sun_rays(c, delta)


## The rays lie over the far land and behind the near: earth, canes and she herself stand in front of them. Where something hides the sun they go out.
var _sun_seen := -1.0
var _spot := PhysicsPointQueryParameters2D.new()

func _sun_rays(c: Vector2, delta: float) -> void:
	var beams := $Beams as ColorRect
	var view := get_viewport_rect().size / camera.zoom
	beams.size = view * 1.3
	beams.position = c - beams.size * 0.5
	var sun := c + ((mood(camera.position.x).sun as Vector2) - Vector2(0.5, 0.5)) * view
	var open := 0
	for by: Vector2 in [Vector2.ZERO, Vector2(-0.05, 0), Vector2(0.05, 0), Vector2(0, -0.09), Vector2(0, 0.09)]:
		_spot.position = sun + by * view
		if get_world_2d().direct_space_state.intersect_point(_spot, 1).is_empty(): open += 1
	var goal := smoothstep(0.0, 1.0, open / 5.0)
	_sun_seen = goal if _sun_seen < 0.0 else lerpf(_sun_seen, goal, 1.0 - exp(-2.2 * delta))
	(beams.material as ShaderMaterial).set_shader_parameter(&"strength", 0.17 * _sun_seen)


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	_picture(delta)
	traveller.glide_fall = 230.0 - 10.0 * count("Feathers")
	var here := 0.0
	for a in traveller.gusts + traveller.drafts: here = maxf(here, a.call(&"strength"))
	Sound.bed(&"breath", 0.6 * here)
	Sound.bed(&"canes_sing", 0.9 * humming)
	for l: Node2D in $Path/Organ.get_children(): l.rotation = 0.004 * humming * sin(Time.get_ticks_msec() * 0.021 + l.position.x)
	if not busy and not get_tree().paused: _waited += delta
	if not _saw and not busy and traveller.is_on_floor() and traveller.position.x > 1600.0 and traveller.position.x < 2200.0: _first_sight()
	var flying: bool = traveller.gliding and (traveller.gusts.has(screen("ScreenB").lane) or traveller.gusts.has(screen("ScreenE").lane))
	if flying != _wide and not busy: _wide = flying; page.bars(flying)
	finish_frame(delta)


## Up here she walks on dry grass; on the canes, on hollow wood.
func _step(foot: int, strength: float) -> void:
	for r: Node2D in $Path/Rows.get_children(): if absf(traveller.position.y - r.position.y) < 16.0 and traveller.position.x > r.position.x and traveller.position.x < r.position.x + 1260.0: return Sound.play(&"wood", 0.28 + 0.3 * strength, randf_range(0.98, 1.2), 5, 0)
	super(foot, strength)


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor() or finished: return &""
	for s: Node2D in $Screens.get_children(): if near(s.position, 125.0, 60.0): return StringName(s.name)
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not finished: for s: Node2D in $Screens.get_children(): out[StringName(s.name)] = [s.get_node(^"Mat")]
	return out


func _touch(what: StringName) -> void:
	if what == &"": return
	if what == &"ScreenF": _open_hands(); return
	var s := screen(String(what))
	s.turn()
	_waited = 0.0
	_save()
	if what == &"ScreenC" and not s.up: ($Path/Rows/RowA as Node2D).start_over()
	if _seen.has(what) or what in [&"ScreenE"]: return
	_seen[what] = true
	var to := {&"ScreenA": Vector2(1330, 420), &"ScreenB": Vector2(3300, 60), &"ScreenC": Vector2(5400, 80), &"ScreenD": Vector2(6860, -1010)}
	_moment(to[what], 0.66 if what != &"ScreenA" else 0.74)
	await wait(1.9)
	_moment_over()


## The wind goes into the great hollow canes, and through them over the whole ridge.
func _open_hands() -> void:
	finished = true
	busy = true
	traveller.held = true
	page.bars(true)
	screen("ScreenF").turn()
	Sound.play(&"story_r_end", 0.6)
	_look_slow = 1.0
	focus = Vector2(13330, -1010)
	focus_zoom = 0.66
	await wait(1.6)
	create_tween().tween_property(self, ^"humming", 1.0, 3.0)
	shake(2.0, 3.0)
	bloom.flow = 1.0
	await wait(3.2)
	# all the way back along the ridge the canes bow, and the grass runs
	_look_slow = 1.3
	for at: Vector2 in [Vector2(12000, -700), Vector2(9200, -900), Vector2(7200, -1300), Vector2(5500, 0), Vector2(3300, 60)]:
		focus = at
		focus_zoom = 0.46
		Sound.play(&"gust", 0.35, randf_range(0.8, 1.0))
		let_go(at + Vector2(randf_range(-200, 200), 120), 2)
		await wait(1.25)
	_say("r_4", "You cannot keep the wind.", 3.2)
	await wait(1.4)
	await page.fade(1.0, 0.7)
	_look_slow = 60.0
	traveller.place(Vector2(14060, on_land(14060.0) - 2.0))
	traveller.facing = 1.0
	focus = Vector2(14120, -960)
	focus_zoom = 0.92
	await wait(0.5)
	_look_slow = 0.4
	page.fade(0.0, 1.0)
	# the wind has the petal: out over the brink, and it hangs there. She reaches, and closes her hand
	var petal := Sprite2D.new()
	petal.texture = load("res://assets/environment/golden/petal.webp")
	petal.modulate = Color(1.9, 1.5, 0.95)
	petal.z_index = 3
	add_child(petal)
	var light := spot(Vector2.ZERO, Vector2(170, 170), Color(1.0, 0.64, 0.24, 0.6))
	var her := traveller.position
	var fly := func(from: Vector2, to: Vector2, seconds: float) -> Tween:
		var t := create_tween()
		t.tween_method(func(v: float) -> void:
			petal.position = from.lerp(to, v) + Vector2(sin(v * 9.0) * 14.0, sin(v * 13.0) * 10.0)
			petal.rotation = v * 7.0
			petal.scale = Vector2(0.55 + 0.45 * absf(cos(v * 11.0)), 1.0)
			light.position = petal.position, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
		return t
	await (fly.call(her + Vector2(40, -150), her + Vector2(330, -330), 2.4) as Tween).finished
	_say("r_5", "You can only open your hands.", 3.4)
	_flight_of_seeds(her + Vector2(200, -60))
	await (fly.call(her + Vector2(330, -330), her + Vector2(290, -250), 1.6) as Tween).finished
	traveller.reach()
	await (fly.call(her + Vector2(290, -250), her + Vector2(46, -128), 1.5) as Tween).finished
	var t := create_tween().set_parallel()
	t.tween_property(petal, ^"modulate:a", 0.0, 0.7)
	t.tween_property(light, ^"modulate:a", 0.0, 0.9)
	await wait(2.6)
	petal.queue_free()
	light.queue_free()
	Sound.music_away(3.0)
	page.bars(false)
	_look_slow = 1.5
	_the_end("The Ridge of Winds", "What is held too tightly cannot fly", "chapter4")


## Grass seeds, hundreds of them, going out over the land.
func _flight_of_seeds(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.material = _add
	p.amount = 340
	p.lifetime = 4.5
	p.one_shot = true
	p.explosiveness = 0.55
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(520, 60)
	p.direction = Vector2(1, -0.5)
	p.spread = 26.0
	p.gravity = Vector2(120, -20)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 330.0
	p.scale_amount_min = 0.09
	p.scale_amount_max = 0.30
	p.color = Color(2.0, 1.6, 0.95, 1.0)
	p.position = at
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


func _say(voice: String, words: String, seconds: float) -> void:
	page.say(words, seconds)
	Sound.make_way(0.7)
	get_tree().create_timer(0.45, false, true).timeout.connect(func() -> void: Sound.speak(StringName("voice_" + voice)))


# ------------------------------------------------------------------ falling, help

func _lost() -> bool:
	var p := traveller.position
	if p.x > 2600.0 and p.x < 4300.0: return p.y > 760.0
	if p.x > 4956.0 and p.x < 6146.0: return p.y > 640.0
	if p.x > 7500.0 and p.x < 9900.0: return p.y > 100.0
	if p.x > 10406.0 and p.x < 12594.0: return p.y > -260.0
	return p.y > 1400.0


func _woke(_l: int) -> void: _waited = 0.0
func _own_feeling() -> StringName: return &"wonder" if focus != Vector2.INF else (&"joyful" if traveller.gliding and not traveller.gusts.is_empty() else &"")


func _own_hint() -> StringName:
	if _waited < (6.0 if Journey.early_help else PATIENCE): return &""
	var x := traveller.position.x
	if x < 1510.0: return &"screen" if not screen("ScreenA").up else &"wind_up"
	if x < 2650.0: return &"screen" if screen("ScreenB").up else &"wind_along"
	if x > 4300.0 and x < 6150.0: return &"screen" if screen("ScreenC").up else &"thrown"
	if x > 6150.0 and x < 7095.0: return &"screen" if not screen("ScreenD").up else &"wind_up"
	if x > 7095.0 and x < 7520.0: return &"wheel_first" if gate < 0.5 else &"then_fly"
	if x > 10200.0 and x < 12600.0: return &"wave"
	return &""


func hearing() -> StringName: return &"none" if finished or humming > 0.2 else &""
