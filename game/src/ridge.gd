extends Chapter
## The Ridge of Winds, between Chapters 3 and 4. Above the bamboo there is only grass, and one wind. A woven screen lets it go on or sends it up.
## Canes bow in it and are a path; when it lets go they throw her. At the end she lets it into the hollow canes, and they hum.

const EDGE := {near = Color("ffe6a8"), away = Color("7fae9a"), shade = Color(0.92, 0.92, 0.84), sun = Vector2(0.70, 0.26), zoom = 0.86, lift = 0.0}
const OPEN := {near = Color("ffdf9e"), away = Color("86b7c4"), shade = Color(0.98, 0.95, 0.88), sun = Vector2(0.72, 0.28), zoom = 0.72, lift = 30.0}
const HIGH := {near = Color("ffd38a"), away = Color("7aa9c4"), shade = Color(1.0, 0.95, 0.88), sun = Vector2(0.74, 0.34), zoom = 0.66, lift = 20.0}
const FLIGHT := {near = Color("ffc680"), away = Color("7f9fc0"), shade = Color(1.02, 0.94, 0.88), sun = Vector2(0.76, 0.40), zoom = 0.60, lift = -60.0}
const LATE := {near = Color("ffb06a"), away = Color("8a88b0"), shade = Color(1.02, 0.90, 0.84), sun = Vector2(0.78, 0.48), zoom = 0.72, lift = 20.0}
const EVENING := {near = Color("ff9c5c"), away = Color("8c78a8"), shade = Color(1.02, 0.88, 0.84), sun = Vector2(0.80, 0.54), zoom = 0.72, lift = 70.0}
const WAY: Array = [[600, EDGE], [1700, OPEN], [4400, OPEN], [6300, HIGH], [7300, HIGH], [8200, FLIGHT], [9500, FLIGHT], [10300, LATE], [12500, LATE], [13300, EVENING]]
const PATIENCE := 20.0
const GATE_WAITS := 7.0                  # seconds the gate stays open once the wheel has stopped, and
const GATE_FALLS := 4.0                  # seconds it takes to close

var gate := 0.0                          # 0 shut, 1 open
var shown := false                       # she has been shown what the wheel does
var humming := 0.0
var _spin := 0.0
var _speed := 0.0
var _waited := 0.0
var _open_for := 0.0
var _seen := {}


func _ready() -> void:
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
	begin("The Ridge of Winds", "There is nothing up here to hold on to")
	for s in $Screens.get_children():
		s.world = self
		s.dress($Winds.get_node(NodePath(s.name + "Along")), $Winds.get_node(NodePath(s.name + "Up")))
	for r in $Path/Rows.get_children(): r.world = self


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
	var e := screen("ScreenE")
	var blown: float = e.aloft()
	_speed = move_toward(_speed, 7.0 * blown, delta * 5.0)
	_spin += _speed * delta
	($Wheel as Node2D).rotation = _spin
	_open_for = GATE_WAITS if blown > 0.6 else maxf(0.0, _open_for - delta)
	var goal := 1.0 if _open_for > 0.0 and (blown > 0.6 or gate > 0.0) else 0.0
	if gate >= 1.0 and goal < 1.0: Sound.play(&"creak", 0.7, 0.7)
	if goal < gate and absf(traveller.position.x - 9990.0) < 150.0 and traveller.position.y > -1900.0: goal = gate      # never on her
	if goal > gate and gate < 0.05: Sound.play(&"grow", 0.5, 0.9)
	var before := gate
	gate = move_toward(gate, goal, delta * (0.7 if goal > gate else 1.0 / GATE_FALLS))
	if before > 0.0 and gate <= 0.0: Sound.play(&"land", 0.4, 0.6)
	$Gate.position.y = -556.0 + 1330.0 * smoothstep(0.0, 1.0, gate)
	if blown > 0.6 and not shown and not busy and director == null: _show_the_gate()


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

func _picture(_delta: float) -> void: pass


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	traveller.glide_fall = 320.0 - 16.0 * count("Feathers")                # every feather lets the scarf hold more air
	var here := 0.0
	for a in traveller.gusts + traveller.drafts: here = maxf(here, a.call(&"strength"))
	Sound.bed(&"forest", 0.35 * (1.0 - smoothstep(700.0, 1700.0, traveller.position.x)))
	Sound.bed(&"ridge_wind", 0.34 + 0.30 * smoothstep(900.0, 2000.0, traveller.position.x))
	Sound.bed(&"breath", 0.7 * here)
	Sound.bed(&"canes_sing", 0.9 * humming)
	for l: Node2D in $Path/Organ.get_children(): l.rotation = 0.004 * humming * sin(Time.get_ticks_msec() * 0.021 + l.position.x)
	if not busy and not get_tree().paused: _waited += delta
	finish_frame(delta)


## Up here she walks on dry grass; on the canes, on hollow wood.
func _step(foot: int, strength: float) -> void:
	for r: Node2D in $Path/Rows.get_children(): if absf(traveller.position.y - r.position.y) < 16.0 and traveller.position.x > r.position.x and traveller.position.x < r.position.x + 1260.0: return Sound.play(&"wood", 0.45 + 0.5 * strength, randf_range(0.98, 1.2), 5)
	if traveller.position.x < 700.0: return super(foot, strength)
	Sound.play(&"grass", 0.35 + 0.5 * strength, randf_range(0.92, 1.1), 5)
	if strength >= 0.7: _dust.position = traveller.puppet.foot_world[foot]; _dust.restart()


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor() or finished: return &""
	for s: Node2D in $Screens.get_children(): if near(s.position, 125.0, 60.0): return StringName(s.name)
	return &""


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
