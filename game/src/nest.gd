extends Chapter
## The Hornbill Tree, between Chapter 3 and The Ridge of Winds (0.90; until 0.91 it stood before Chapter 2). One tree, and it is 7900 px high.
## A chick has fallen out of its nest. She carries it up in her basket. The second leap it takes to get up here she has learnt in the Bamboo Realm; the chick flaps along, and thinks it is flying.
## The Fade has been on its father: he knows nobody any more and strikes at whatever moves on his tree. His bill is the only thing that opens it, and where it sticks there is a step.
## Up in the crown she lets him strike old wood and pulls the grey out of him. Then the limb breaks, and he catches her.

const NIGHT := {near = Color("7f8fc4"), away = Color("141c3c"), shade = Color(0.70, 0.74, 0.96), sun = Vector2(0.74, 0.20), zoom = 0.80, lift = 10.0}
const HEART := {near = Color("b87a48"), away = Color("1c110e"), shade = Color(0.86, 0.76, 0.70), sun = Vector2(0.50, 0.10), zoom = 0.84, lift = 20.0}
const CROWN := {near = Color("a9a0c8"), away = Color("27345c"), shade = Color(0.80, 0.80, 0.96), sun = Vector2(0.72, 0.62), zoom = 0.64, lift = 20.0}
const DAWN := {near = Color("ffc98a"), away = Color("7f6a94"), shade = Color(1.02, 0.90, 0.80), sun = Vector2(0.72, 0.58), zoom = 0.60, lift = 0.0}
const FALLEN_AT := Vector2(1190, 900)
const NEST_AT := Vector2(2560, -6400)
const TOP := -6400.0
## Thin places in the shell. at: where his bill goes in; way: which way he flies; zone: where she must stand so that he sees her (x, y, half width, half height); stays: how long it holds him.
const CRACKS := {
	"Door": {at = Vector2(1735, -1790), way = 1.0, zone = Vector4(1500, -1640, 260, 60), stays = 0.7, door = true, tip = 60.0},
	"C1": {at = Vector2(1735, -2500), way = 1.0, zone = Vector4(2150, -2290, 260, 90), stays = 3.6, door = false, tip = 270.0},
	"C2": {at = Vector2(3465, -3290), way = -1.0, zone = Vector4(2980, -3090, 260, 90), stays = 3.6, door = false, tip = 270.0},
	"Out": {at = Vector2(3465, -4440), way = -1.0, zone = Vector4(3160, -4220, 230, 60), stays = 0.7, door = true, tip = 60.0}}
const STUMPS: Array[float] = [1560.0, 2980.0, 3760.0]
const SKY_TO := 24900.0                  # where the flight ends
const PLANES: Array = [[0.985, 40.0, 0.97], [0.96, 210.0, 0.93], [0.90, 470.0, 0.84], [0.72, 930.0, 0.66]]          # how much of the camera's rise each plane of the forest takes up; where it lies; the same sideways

var bird: Node2D = (load("res://src/hornbill.gd") as GDScript).new()
var chick: Node2D = (load("res://src/chick.gd") as GDScript).new()
var carried_up := false                  # the chick is in her basket
var at_home := false                     # and now in the nest
var opened := {}
var freed := 0                           # how much of the grey she has pulled out
var late := 0.0                          # how far the sun is up
var _asked := 0.0                        # until it calls after her again
var _mode := &"away"                     # away, comes, stuck, goes, sits, flies
var _rest := 2.5
var _waited := 0.0
var _hit := false
var _perch := StaticBody2D.new()
var _perch_shape := CollisionShape2D.new()
var _seen := {}
var _far := 0.0
var _flying := false
var _v := Vector2.ZERO
var _bank := 0.0
var _flight := 0.0
var _hen: Sprite2D
var _rays: Array[Control] = []
var _clock := 0.0
var _passed := 0
var _inner: Array[Node2D] = []           # what is in the hollow: nobody can see it from outside
var _in := 0.0
var _flock: Array[Node2D] = []
var _leaves_rise := 0.0                       # how far the sea of leaves comes up to meet them in the flight


func _ready() -> void:
	key = "nest"
	middle = 2600.0
	width = 5200.0
	ceiling = -9600.0
	floor_line = 1560.0
	moods = [NIGHT.duplicate()]
	moods[0].x = 0.0
	read_land("res://assets/environment/nest/pieces.json")
	traveller.scarf_awake = true
	traveller.peaceful = true
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo"]
	_set_the_place()
	add_child(bird)
	move_child(bird, traveller.get_index())
	bird.hide()
	bird.connect(&"beaten", func() -> void: if bird.visible: Sound.play_at(&"wing_beat", bird.position, 0.55 if _mode != &"flies" else 0.20, randf_range(0.92, 1.06), 3, 2200.0))
	_perch_shape.shape = RectangleShape2D.new()
	(_perch_shape.shape as RectangleShape2D).size = Vector2(230, 24)
	_perch_shape.one_way_collision = true
	_perch_shape.disabled = true
	_perch.add_child(_perch_shape)
	add_child(_perch)
	$Path.add_child(chick)
	chick.position = FALLEN_AT
	chick.connect(&"peeped", func(loud: float) -> void: Sound.play_at(&"chick_peep", chick.global_position, 0.50 * loud, randf_range(0.94, 1.10), 5, 1800.0))
	traveller.leapt.connect(func() -> void:
		if not carried_up or at_home: return
		chick.flutter()
		chick.call_out(0.4, 0.8)
		Sound.play(&"chick_wings", 0.5, randf_range(0.95, 1.08))
		_feathers(traveller.position + Vector2(-20 * traveller.facing, -130), 5))
	traveller.landed.connect(func(impact: float) -> void: chick.jolt(clampf(impact / 900.0, 0.1, 1.0)))
	_hen = $Path/Hen
	_hen.hide()
	begin("The Hornbill Tree", "Somebody fell out of the sky")
	_settle()
	for group: String in ["Flowers", "Feathers", "Lights"]:
		for n: Node2D in get_node(group).get_children(): if n.position.x > 1830.0 and n.position.x < 3370.0 and n.position.y < -1660.0 and n.position.y > -4600.0: _inner.append(n)


func _cinematic() -> Node: return null


func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	scene_air = &"air_night"
	small.moths = 3
	place.surfaces = [[-900, 6000, &"wood"]]
	var inside := func() -> float: return _inside()
	var out := func() -> float: return (1.0 - _inside()) * (1.0 - smoothstep(-3800.0, -5200.0, traveller.position.y))
	var high := func() -> float: return smoothstep(-3800.0, -5200.0, traveller.position.y) * (1.0 - _inside())
	place.zones = [
		{from = -2000.0, to = 30000.0, ease = 100.0, beds = {&"air_night": 0.55}, details = [], when = out},
		{from = -2000.0, to = 30000.0, ease = 100.0, beds = {&"air_cave": 0.45, &"tree_low": 0.5}, details = [], when = inside},
		{from = -2000.0, to = 30000.0, ease = 100.0, beds = {&"air_high": 0.55}, details = [], when = high},
		{from = -2000.0, to = 30000.0, ease = 100.0, beds = {}, room = func() -> Vector2: return Vector2(0.5 * _inside(), 0.55), details = []}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--carry": _take_up(true)
		"--open": for k: String in CRACKS: _break_open(k, true)
		"--freed": freed = arg.get_slice("=", 1).to_int()


func _state() -> Dictionary: return {carried = carried_up, home = at_home, opened = opened.keys(), freed = freed, seen = _seen.keys()}
func _restore(from: Dictionary) -> void:
	for k: String in from.get("opened", []): opened[k] = true
	for k: String in from.get("seen", []): _seen[StringName(k)] = true
	freed = mini(2, from.get("freed", 0))
	carried_up = from.get("carried", false)
	at_home = from.get("home", false)


## As it was left.
func _settle() -> void:
	for k: String in opened: _break_open(k, true)
	if carried_up and not at_home: _take_up(true)
	elif at_home: _lay_down(true)
	for i in freed: bird.clean(i); bird.grey[i] = 0.0


func _inside() -> float: return smoothstep(0.0, 1.0, clampf(minf((-1560.0 - traveller.position.y) / 160.0, (traveller.position.y + 4620.0) / 160.0), 0.0, 1.0)) * smoothstep(1740.0, 1900.0, traveller.position.x) * (1.0 - smoothstep(3300.0, 3460.0, traveller.position.x))


## Where she is on the tree decides everything: how the air is, how far the picture opens.
func mood(_x: float) -> Dictionary:
	var y := traveller.position.y
	var m: Dictionary = NIGHT.duplicate()
	var up := smoothstep(-3000.0, -4600.0, y)
	var day := late
	var into := _inside()
	for k: String in ["near", "away", "shade", "sun", "zoom", "lift"]:
		m[k] = lerp(m[k], CROWN[k], up)
		m[k] = lerp(m[k], DAWN[k], day)
		m[k] = lerp(m[k], HEART[k], into)
	if _flying: m.zoom = lerpf(m.zoom, 0.50, smoothstep(0.0, 4.0, _flight)); m.lift = -60.0
	m.x = 0.0
	return m


func _lost() -> bool:
	if _flying or traveller.borne.is_valid() or light_index < 1 or traveller.velocity.y < 700.0: return false
	return traveller.position.y > float(_crooks[light_index].node.position.y) + (760.0 if light_index != 4 and light_index != 5 else 1300.0)


func _calm_down() -> void:
	_mode = &"away"
	_rest = 2.5
	_waited = 0.0
	bird.hide()
	if bird.get_parent() != self: _behind_the_shell(false)
	_perch_shape.disabled = true


# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_clock += delta
	every_frame(delta)
	_leaves_rise = move_toward(_leaves_rise, 1.0 if _flying and _flight > 4.0 else 0.0, delta * 0.12)
	if _flying or freed >= 3: late = move_toward(late, 1.0, delta * (0.085 if _flying else 0.12))
	else: late = move_toward(late, 0.20 * smoothstep(-4300.0, -6400.0, traveller.position.y) + 0.10 * freed, delta * 0.10)
	edge.much = (1.0 - _inside()) * (1.0 - smoothstep(2.0, 4.0, _flight))
	_chick(delta)
	_sky()
	_in = move_toward(_in, 1.0 if _inside() > 0.35 and not (_mode == &"none") else 0.0, delta * 1.8)
	($Path/Cover as Node2D).modulate.a = 1.0 - smoothstep(0.0, 1.0, _in)
	($Path/Cover as Node2D).visible = _in < 1.0
	for n in _inner: if is_instance_valid(n): n.modulate.a = _in
	for b in _rays: b.modulate.a = _in
	finish_frame(delta)


func _chick(delta: float) -> void:
	chick.gaze = bird.position if bird.visible else Vector2.INF
	if carried_up and not at_home:
		_far -= delta
		if _far <= 0.0: _far = randf_range(5.0, 11.0); chick.call_out(0.35, 0.5)
	elif not carried_up:
		var d := traveller.position.x - chick.position.x
		chick.hops = move_toward(chick.hops, 1.0 if absf(d) < 620.0 and absf(d) > 90.0 else 0.0, delta * 4.0)
		if absf(d) < 620.0 and absf(d) > 90.0: chick.position.x = clampf(chick.position.x + signf(d) * 46.0 * delta, FALLEN_AT.x - 160.0, FALLEN_AT.x + 40.0)          # it comes to meet her, as fast as that goes
		chick.scale.x = signf(d) if d != 0.0 else 1.0
		_far -= delta
		if _far <= 0.0 and absf(d) < 1100.0: _far = randf_range(1.6, 3.4); chick.call_out(0.55)
	elif at_home:
		_far -= delta
		if _far <= 0.0: _far = randf_range(2.5, 5.0); chick.call_out(0.5); _hen.frame = 1; get_tree().create_timer(0.5).timeout.connect(func() -> void: if is_instance_valid(_hen): _hen.frame = 0)


## The sky, and the forest far below: planes that sink as she rises.
func _sky() -> void:
	var sky := ($Air/Fill as ColorRect).material as ShaderMaterial
	sky.set_shader_parameter(&"late", late)
	sky.set_shader_parameter(&"shift", Vector2(clampf(camera.position.x / 26000.0, 0.0, 1.0), clampf(0.95 + (camera.position.y + 4200.0) / 9000.0, 0.25, 1.0)))
	var sea := $Sea as Node2D
	var seen := smoothstep(-450.0, -1250.0, camera.position.y)          # first a wall of leaves she climbs through, then a sea under her
	sea.visible = seen > 0.01
	sea.modulate.a = seen
	for k in PLANES.size():
		var p: Array = PLANES[k]
		(sea.get_child(k) as Node2D).position = Vector2(camera.position.x * p[2], -6800.0 + p[1] - _leaves_rise * [0.0, 90.0, 230.0, 640.0][k] + (camera.position.y + 6800.0) * p[0])
	var road := $Sea/LampRoad as Node2D
	road.position = Vector2(camera.position.x * 0.93 + 200.0, -6800.0 + 330.0 + (camera.position.y + 6800.0) * 0.96)
	road.modulate.a = 1.0 - smoothstep(0.35, 0.8, late)
	for l: String in ["Hills", "Distance", "Far", "Near"]: if has_node(NodePath(l)): (get_node(NodePath(l)) as Node2D).modulate.a = 1.0 - smoothstep(-1500.0, -2600.0, camera.position.y)


func _physics_process(delta: float) -> void:
	if director != null or busy or _flying: return
	_first_times()
	if not carried_up:
		# she can climb without it, but nothing would open up there: it calls after her, and the picture looks back at it
		_asked -= delta
		if _asked < 0.0 and traveller.position.y < 400.0 and traveller.is_on_floor():
			_asked = 12.0
			chick.call_out(1.1)
			place.glance(traveller.position.lerp(chick.position, 0.55), 0.74, 3.2)
		return
	_rest -= delta
	if _mode != &"away" or _rest > 0.0: return
	if at_home:
		if freed < 3: _dive()
		return
	for k: String in CRACKS:
		if opened.has(k) and CRACKS[k].door: continue
		var z: Vector4 = CRACKS[k].zone
		if absf(traveller.position.x - z.x) < z.z and absf(traveller.position.y - z.y) < z.w and traveller.is_on_floor():
			_waited += delta
			if _waited > 0.45: _waited = 0.0; _strike(k)
			return
	_waited = 0.0
	# and on the open bark he comes across, wherever she is: first on the way up, then in the crown
	if not traveller.is_on_floor(): return          # never while she hangs in the air: she must have been able to see him coming
	var y := traveller.position.y
	if y < -380.0 and y > -1400.0 and not _inside() > 0.1 and _passed < 2 or y < -4700.0 and y > -6150.0 and not at_home: _sweep()


# ------------------------------------------------------------------ the chick

func _take_up(now := false) -> void:
	carried_up = true
	chick.reparent(traveller.puppet, false)
	chick.size = 0.36 * 6.0          # her body is drawn six times as large as it is shown (puppet.gd, UNIT)
	chick.hops = 0.0
	chick.scale = Vector2.ONE
	traveller.puppet.rider = chick
	traveller.puppet._order = ""
	if now: return
	chick.jolt(1.0)
	chick.call_out(0.9)
	Sound.play(&"chick_happy", 0.6)
	_feathers(chick.global_position, 6)
	_save()


func _lay_down(now := false) -> void:
	at_home = true
	traveller.puppet.rider = null
	chick.reparent($Path, false)
	chick.size = 0.70
	chick.position = Vector2(2700, -6440)
	chick.rotation = 0.0
	chick.scale = Vector2.ONE
	_hen.show()
	if not now: chick.jolt(1.0); chick.call_out(1.2); _save()


func _feathers(at: Vector2, many: int) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/environment/golden/leaf.webp")
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = many
	p.lifetime = 1.3
	p.spread = 80.0
	p.direction = Vector2(0, -1)
	p.gravity = Vector2(0, 90)
	p.damping_min = 60.0
	p.damping_max = 120.0
	p.initial_velocity_min = 50.0
	p.initial_velocity_max = 170.0
	p.angular_velocity_min = -200.0
	p.angular_velocity_max = 200.0
	p.scale_amount_min = 0.10
	p.scale_amount_max = 0.22
	p.color = Color(0.86, 0.80, 0.74, 0.9)
	p.position = at
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


# ------------------------------------------------------------------ what she can touch

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	if not carried_up and absf(traveller.position.x - chick.position.x) < TOUCH and traveller.position.y > 700.0: return &"chick"
	if carried_up and not at_home and near(NEST_AT, 190.0, 70.0): return &"nest"
	if _mode == &"stuck" and at_home and freed < 3 and bird.stung(freed) and absf(bird.burr(freed).x - traveller.position.x) < 150.0 and absf(bird.burr(freed).y - traveller.position.y + 90.0) < 190.0: return &"burr"
	return &""


func _things() -> Dictionary:
	if not carried_up: return {&"chick": [null, chick.position + Vector2(0, -50)]}
	if not at_home: return {&"nest": [$Path/Nest]}
	if _mode == &"stuck" and freed < 3: return {&"burr": [null, bird.burr(freed)]}
	return {}


func _doing(what: StringName) -> String: return {&"chick": "Lift it up", &"nest": "Bring it home", &"burr": "Pull it out"}.get(what, "Touch")


func _touch(what: StringName) -> void:
	match what:
		&"chick": _lifted()
		&"nest": _home()
		&"burr": _pull()


# ------------------------------------------------------------------ moments

func _first_times() -> void:
	var p := traveller.position
	if not _seen.has(&"tree") and p.x > 760.0 and light_index <= 0: _seen[&"tree"] = true; _look_up()
	elif not _seen.has(&"out") and p.y < -4200.0 and p.x > 3640.0: _seen[&"out"] = true; _look_out()
	elif carried_up and not at_home and not _seen.has(&"meets") and light_index >= 7 and traveller.is_on_floor() and p.y < -5400.0 and p.y > -5480.0 and _mode == &"away": _seen[&"meets"] = true; _meets()


## The whole tree, from its roots to where it is lost in the night. Something circles up there.
func _look_up() -> void:
	_moment(Vector2(1900, 300), 0.66)
	page.bars(true)
	_look_slow = 0.55
	await wait(1.2)
	bird.show()
	bird.set_meta(&"size", 0.5)
	bird.grey = [1.0, 1.0, 1.0]
	bird.beat = 0.25
	var t := create_tween().set_parallel()
	t.tween_method(func(v: float) -> void: bird.position = Vector2(2600.0 + cos(v) * 1150.0, -2300.0 + sin(v) * 180.0 - v * 130.0); bird.way = -signf(sin(v)) if absf(sin(v)) > 0.05 else bird.way, 0.3, 6.6, 8.5)
	focus = Vector2(2500, -2300)
	focus_zoom = 0.36
	await wait(3.2)
	Sound.play(&"horn_cry_far", 0.55)
	await wait(4.2)
	_look_slow = 1.3
	focus = chick.position + Vector2(-60, -130)
	focus_zoom = 0.95
	chick.call_out(0.9)
	await wait(2.0)
	page.bars(false)
	bird.hide()
	bird.set_meta(&"size", 1.0)
	_look_slow = 1.5
	_moment_over()


func _lifted() -> void:
	busy = true
	traveller.held = true
	await wait(0.25)
	_take_up()
	await wait(0.9)
	Sound.play(&"horn_cry", 0.5, 0.9)
	_moment(traveller.position + Vector2(120, -420), 0.80)
	chick.call_out(0.5)
	# he goes over them, close: wings and nothing else
	bird.show()
	bird.beat = 0.9
	bird.way = 1.0
	var t := create_tween()
	t.tween_method(func(v: float) -> void: bird.position = traveller.position + Vector2(lerpf(-1700.0, 1900.0, v), -560.0 - 300.0 * v * v), 0.0, 1.0, 1.9)
	await wait(0.9)
	shake(4.0, 0.6)
	place.gust(0.9)
	await t.finished
	bird.hide()
	_moment_over()


## Out of the dark of the heart into the open: the forest is a sea, and there, in a line, burn all the lamps she lit.
func _look_out() -> void:
	_moment(Vector2(4000, -4480), 0.60)
	page.bars(true)
	_look_slow = 0.8
	await wait(1.0)
	focus = Vector2(4500, -4560)
	focus_zoom = 0.36
	if _company() >= 0.0: Sound.score(&"wonder", 0.46, 1.2)
	await wait(5.6)
	page.bars(false)
	_look_slow = 1.4
	_moment_over()


## He sits before her. For one moment there is something in his eyes.
func _meets() -> void:
	_mode = &"sits"
	busy = true
	traveller.held = true
	traveller.facing = -1.0
	_moment(Vector2(3330, -5600), 0.92)
	page.bars(true)
	bird.show()
	bird.beat = 1.0
	bird.way = 1.0
	var t := create_tween()
	t.tween_method(func(v: float) -> void: bird.position = Vector2(lerpf(2000.0, 3010.0, v), lerpf(-6700.0, -5762.0, 1.0 - pow(1.0 - v, 2.0))), 0.0, 1.0, 1.5)
	await t.finished
	Sound.play(&"horn_land", 0.6)
	shake(4.0, 0.3)
	create_tween().tween_property(bird, ^"folded", 1.0, 0.5)
	await wait(1.1)
	chick.call_out(0.7)
	await wait(0.8)
	bird.look = 0.30
	await wait(0.9)
	chick.call_out(0.5, 0.8)
	bird.look = -0.16
	var back := create_tween()
	back.tween_method(func(v: float) -> void: bird.grey[0] = v, 1.0, 0.66, 1.4)          # a little colour, about his eye
	await wait(2.0)
	bird.look = 0.0
	back = create_tween()
	back.tween_method(func(v: float) -> void: bird.grey[0] = v, 0.66, 1.0, 0.5)
	await wait(0.6)
	bird.gape = 1.0
	bird.look = -0.4
	Sound.play(&"horn_scream", 0.8)
	shake(9.0, 0.9)
	await wait(0.8)
	bird.gape = 0.0
	create_tween().tween_property(bird, ^"folded", 0.0, 0.2)
	page.bars(false)
	await _leaves(1.0)
	_mode = &"away"
	_rest = 1.6
	_moment_over()


func _home() -> void:
	_moment(NEST_AT + Vector2(-20, -260), 1.02)
	page.bars(true)
	_hen.show()
	_hen.modulate.a = 0.0
	create_tween().tween_property(_hen, ^"modulate:a", 1.0, 0.8)
	await wait(1.0)
	_lay_down()
	_hen.frame = 1
	Sound.play(&"hen_call", 0.6)
	await wait(0.6)
	_hen.frame = 0
	await wait(1.6)
	focus = Vector2(2560, -6900)
	focus_zoom = 0.52
	Sound.play(&"horn_scream", 0.9, 0.94)
	shake(8.0, 1.2)
	place.gust(1.0)
	bird.show()
	bird.beat = 0.6
	bird.way = -1.0
	var t := create_tween()
	t.tween_method(func(v: float) -> void: bird.position = Vector2(lerpf(4600.0, 900.0, v), -7350.0 - 260.0 * sin(v * PI)), 0.0, 1.0, 2.4)
	await t.finished
	bird.hide()
	page.bars(false)
	_mode = &"away"
	_rest = 0.9
	_moment_over()


# ------------------------------------------------------------------ how he attacks

## His bill is there where tip is, when he himself is here.
func _so_that(tip: Vector2, way: float) -> Vector2: return tip - Vector2(way * (196.0 + 450.0), -26.0 - 26.0) * bird.SIZE


func _comes(from: Vector2, to: Vector2, way: float, seconds: float) -> void:
	_mode = &"comes"
	_hit = false
	bird.show()
	bird.way = way
	bird.beat = 1.0
	bird.gape = 0.5
	bird.folded = 0.0
	bird.position = from
	bird.pitch = clampf((to - from).angle_to(Vector2(way, 0.0)) * -way, -0.5, 0.7)
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		bird.position = from.lerp(to, v * v * (0.55 + 0.45 * v)) + Vector2(0.0, -90.0 * sin(v * PI))
		bird.beat = lerpf(1.0, 0.0, smoothstep(0.55, 0.85, v))          # the last stretch he holds his wings back
		bird.pitch = lerpf(bird.pitch, 0.0, 0.10)
		if v > 0.35: _touches_her(), 0.0, 1.0, seconds)
	await t.finished


func _touches_her() -> void:
	if _hit or traveller.borne.is_valid(): return
	var her := traveller.position + Vector2(0, -95)
	for p: Vector2 in [bird.tip(), bird.bill(), bird.position + Vector2(bird.way * 90.0, -20.0)]:
		if absf(p.x - her.x) < 74.0 and absf(p.y - her.y) < 112.0:
			if traveller.hurt(bird.position): _hit = true; chick.call_out(0.6); traveller.velocity.x *= 0.45          # a blow of his wing, but not a throw: there is not much to stand on up here
			return


func _leaves(way: float) -> void:
	_mode = &"goes"
	bird.beat = 1.25
	bird.gape = 0.0
	var from := bird.position
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		bird.position = from + Vector2(way * 1500.0 * v * v, -250.0 * v - 1250.0 * v * v)
		bird.pitch = -0.5 * sin(v * PI), 0.0, 1.0, 1.35)
	await t.finished
	bird.hide()
	bird.pitch = 0.0


## She stands where the shell is thin. He hears her.
func _strike(k: String) -> void:
	var c: Dictionary = CRACKS[k]
	_mode = &"comes"
	var mark := $Cracks.get_node(NodePath(k)) as Node2D
	var whole := mark.get_node(^"Whole") as Sprite2D
	chick.call_out(0.5)
	# what one hears first: him, outside, and then the wood
	for i in 2:
		Sound.play_at(&"horn_knock", c.at, 0.8, 0.94 + 0.08 * i, 0, 2400.0)
		_chips(c.at + Vector2(c.way * 70.0, 0), 4, c.way)
		shake(2.5, 0.15)
		whole.create_tween().tween_property(whole, ^"modulate", Color(1.7, 1.3, 1.0), 0.06)
		whole.create_tween().tween_property(whole, ^"modulate", Color.WHITE, 0.3).set_delay(0.08)
		await get_tree().create_timer(0.30, false).timeout
	if busy: _mode = &"away"; return
	Sound.play_at(&"horn_scream", c.at, 0.6, 1.0, 0, 3000.0)
	var to := _so_that(c.at + Vector2(c.way * c.tip, 0), c.way)
	_behind_the_shell(true)
	await _comes(to - Vector2(c.way * 1500.0, 520.0), to, c.way, 0.80)
	if _mode != &"comes": return
	# wood on bone
	Sound.play_at(&"horn_hit", c.at, 1.0, randf_range(0.94, 1.04), 0, 3000.0)
	shake(13.0, 0.5)
	_hold_still(0.06)
	_chips(c.at + Vector2(c.way * 60.0, 0), 22, c.way)
	_break_open(k)
	_mode = &"stuck"
	bird.beat = 0.0
	bird.gape = 0.0
	if not c.door:
		_perch.position = bird.bill() + Vector2(c.way * 34.0, 12.0)
		_perch_shape.disabled = false
	var left: float = c.stays
	while left > 0.0 and _mode == &"stuck":                            # he pulls and pulls
		await get_tree().process_frame
		var d := get_process_delta_time()
		left -= d
		bird.beat = 1.5 if left < float(c.stays) - 0.5 else 0.0
		var pull := sin(_clock * 17.0) * (3.0 if left > 0.9 else 7.0)
		bird.position = to + Vector2(pull, 2.0 * sin(_clock * 23.0))
		if not c.door and left < 0.9 and fmod(left, 0.3) < d: Sound.play_at(&"creak", c.at, 0.5, 1.2, 0, 2000.0)          # soon he is free: get off
	_perch_shape.disabled = true
	if _mode != &"stuck": return
	_chips(c.at, 6, c.way)
	await _leaves(-c.way)
	_behind_the_shell(false)
	_mode = &"away"
	_rest = 2.0
	_save()


## He is outside, and his head is in here: so the cut shell stands before his body, and his head before all.
func _behind_the_shell(on: bool) -> void:
	var tree := $Path/Tree
	if on: bird.reparent(tree); tree.move_child(bird, tree.get_node(^"Rim").get_index())
	else: bird.reparent(self); move_child(bird, traveller.get_index())
	bird.head_first(on)


func _break_open(k: String, now := false) -> void:
	var fresh := not opened.has(k)
	opened[k] = true
	var mark := $Cracks.get_node(NodePath(k)) as Node2D
	(mark.get_node(^"Whole") as Sprite2D).hide()
	(mark.get_node(^"Gone") as Sprite2D).show()
	if mark.has_node(^"Body"): (mark.get_node(^"Body/Shape") as CollisionShape2D).set_deferred(&"disabled", true)
	if fresh or now: _let_light_in(mark.position, CRACKS[k].way)


## Through every hole he makes the night comes in, blue, and lies across the dark.
func _let_light_in(at: Vector2, way: float) -> void:
	var beam := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hole_light.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	m.set_shader_parameter(&"way", way)
	beam.material = m
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beam.size = Vector2(1500, 1050)
	beam.position = at + Vector2(40.0 if way > 0.0 else -1540.0, -215.0)
	add_child(beam)
	move_child(beam, traveller.get_index())
	_rays.append(beam)
	lamps.append({at = at + Vector2(way * 200.0, 40.0), power = 0.6, sprites = [], on_her = Color(0.10, 0.14, 0.24)})


func _chips(at: Vector2, many: int, way: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/environment/nest/chip_%d.webp" % (randi() % 3))
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = many
	p.lifetime = 1.5
	p.direction = Vector2(way, -0.5)
	p.spread = 48.0
	p.gravity = Vector2(0, 1300)
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 760.0
	p.angular_velocity_min = -500.0
	p.angular_velocity_max = 500.0
	p.scale_amount_min = 0.10
	p.scale_amount_max = 0.46
	p.position = at
	p.z_index = 2
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


## Across the open bark. First one sees him far off, turning; then he comes at the height she had.
func _sweep() -> void:
	_mode = &"comes"
	_passed += 1
	var side := 1.0 if traveller.position.x < 2600.0 else -1.0
	bird.show()
	bird.set_meta(&"size", 0.30)
	bird.modulate = Color(0.45, 0.48, 0.62)
	move_child(bird, $Path.get_index())
	bird.way = side
	bird.beat = 0.8
	Sound.play(&"horn_cry", 0.55, randf_range(0.94, 1.04))
	chick.call_out(0.6)
	var far := create_tween()
	var here := traveller.position
	far.tween_method(func(v: float) -> void: bird.position = here + Vector2(side * lerpf(-900.0, 1300.0, v), -330.0 - 160.0 * sin(v * PI)), 0.0, 1.0, 1.25)
	await far.finished
	bird.set_meta(&"size", 1.0)
	bird.modulate = Color.WHITE
	move_child(bird, traveller.get_index())
	if busy or _mode != &"comes": _mode = &"away"; bird.hide(); return
	var y := traveller.position.y - 60.0
	var x := traveller.position.x
	var from := Vector2(x + side * 1650.0, y - 240.0)
	var to := Vector2(x - side * 1750.0, y - 330.0)
	_hit = false
	bird.way = -side
	bird.gape = 0.7
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		bird.position = from.lerp(to, v) + Vector2(0.0, 270.0 * sin(v * PI))
		bird.pitch = 0.34 * cos(v * PI)
		bird.beat = 0.15
		_touches_her(), 0.0, 1.0, 2.1)
	get_tree().create_timer(0.7, false).timeout.connect(func() -> void: place.gust(0.7); Sound.play(&"wing_pass", 0.7))
	await t.finished
	bird.gape = 0.0
	bird.pitch = 0.0
	bird.hide()
	_mode = &"away"
	_rest = 5.0


## In the crown: he comes low over the limb at where she stands. Old wood behind her, and he cannot stop.
func _dive() -> void:
	_mode = &"comes"
	var x := traveller.position.x
	var way := 1.0 if x > 2700.0 else -1.0                              # from the far side, towards the near end of the limb
	if freed == 2: way = [-1.0, 1.0].pick_random() if absf(x - 2980.0) < 420.0 else way
	Sound.play(&"horn_scream", 0.7, randf_range(0.94, 1.06))
	bird.show()
	bird.way = way
	bird.beat = 1.0
	bird.position = Vector2(x - way * 1500.0, TOP - 900.0)
	var hang := create_tween()
	var at := bird.position
	hang.tween_method(func(v: float) -> void: bird.position = at + Vector2(way * 130.0 * v, 60.0 * sin(v * PI)), 0.0, 1.0, lerpf(0.95, 0.65, freed / 2.0))
	await hang.finished
	if busy or _mode != &"comes": return
	x = traveller.position.x
	var wood := INF
	for s: float in STUMPS: if (s - x) * way > 20.0 and (s - x) * way < 430.0: wood = s
	if wood == INF:
		var low := Vector2(x + way * 200.0, TOP - 130.0)
		await _comes(bird.position, _so_that(low, way), way, 0.95)
		if _mode != &"comes": return
		await _leaves(way)
		_mode = &"away"
		_rest = lerpf(1.3, 0.8, freed / 2.0)
		return
	var to := _so_that(Vector2(wood + way * 26.0, TOP - 138.0), way)
	await _comes(bird.position, to, way, 0.90)
	if _mode != &"comes": return
	Sound.play(&"horn_hit", 1.0)
	shake(14.0, 0.5)
	_hold_still(0.07)
	_chips(Vector2(wood, TOP - 130.0), 18, -way)
	_mode = &"stuck"
	bird.gape = 0.0
	var left := lerpf(4.4, 3.4, freed / 2.0)
	var was := freed
	while left > 0.0 and _mode == &"stuck" and freed == was:
		await get_tree().process_frame
		left -= get_process_delta_time()
		bird.beat = 1.4
		bird.position = to + Vector2(sin(_clock * 17.0) * 5.0, 2.0 * sin(_clock * 23.0))
	if freed >= 3: return
	if _mode != &"stuck": return
	await _leaves(-way)
	_mode = &"away"
	_rest = 1.2


func _pull() -> void:
	var i := freed
	freed += 1
	bird.clean(i)
	Sound.play(&"burr_out", 0.8)
	Sound.play(&"bloom", 0.5, 1.1)
	let_go(bird.burr(i), 3)
	_hold_still(0.08)
	shake(6.0, 0.4)
	_chips(bird.burr(i), 8, 1.0)
	create_tween().tween_method(func(v: float) -> void: bird.grey[i] = v, 1.0, 0.0, 2.2)
	_joy = 2.0
	_save()
	if freed >= 3: _remembers()


# ------------------------------------------------------------------ he knows them; the limb breaks; the sky

func _remembers() -> void:
	_moment(bird.position + Vector2(0, -120), 0.86)
	page.bars(true)
	place.hush(0.0, 1.0)
	var way: float = bird.way
	_mode = &"sits"
	var stand := Vector2(1630.0, TOP - 118.0)
	bird.beat = 0.6
	var from := bird.position
	await wait(0.8)
	bird.way = 1.0
	var t := create_tween()
	t.tween_method(func(v: float) -> void: bird.position = from.lerp(stand, smoothstep(0.0, 1.0, v)) + Vector2(0, -260.0 * sin(v * PI)), 0.0, 1.0, 1.7)
	focus = Vector2(2250, TOP - 300.0)
	await t.finished
	create_tween().tween_property(bird, ^"folded", 1.0, 0.6)
	Sound.play(&"horn_land", 0.5)
	if traveller.position.x < 2500.0: traveller.facing = 1.0
	await wait(1.2)
	chick.call_out(0.8)
	await wait(0.9)
	bird.look = -0.10
	_hen.frame = 1
	Sound.play(&"hen_call", 0.5)
	await wait(0.8)
	_hen.frame = 0
	await wait(0.7)
	bird.look = 0.22
	bird.gape = 0.35
	Sound.play(&"horn_soft", 0.7)                                # the first sound he makes that is not a scream
	await wait(0.7)
	bird.gape = 0.0
	bloom.wave(2560.0, 4000.0, 1400.0)
	place.hush(1.0, 4.0)
	_joy = 5.0
	await wait(1.8)
	page.bars(false)
	# three times he struck this wood
	Sound.play(&"crack", 0.9, 0.8)
	shake(6.0, 0.5)
	focus = traveller.position + Vector2(0, -160)
	focus_zoom = 0.8
	await wait(0.9)
	_breaks()


func _breaks() -> void:
	busy = true
	Sound.play(&"fall", 0.9, 0.9)
	Sound.play(&"crack", 1.0, 0.7)
	shake(14.0, 0.9)
	_chips(traveller.position, 24, 0.3)
	focus = Vector2.INF
	traveller.held = true
	var limb := $Path/Limb as Sprite2D
	limb.create_tween().tween_property(limb, ^"rotation", 0.05, 0.5).set_trans(Tween.TRANS_BOUNCE)
	Sound.score(&"flight", 0.62, 0.4)
	_v = Vector2(0, -160.0)
	var x := traveller.position.x
	_flying = true
	_flight = 0.0
	width = 27000.0
	floor_line = 2600.0
	look_ahead = 60.0
	follow = 7.0
	bird.look = 0.5
	get_tree().create_timer(0.9, false).timeout.connect(func() -> void:
		create_tween().tween_property(bird, ^"folded", 0.0, 0.15)
		Sound.play(&"horn_cry", 0.9))
	var fell := [0.0]
	traveller.borne = func(d: float) -> void:
		fell[0] += d
		_v.y = minf(_v.y + 1900.0 * d, 1560.0)
		_v.x = lerpf(_v.x, (4050.0 - traveller.position.x) * 0.9, 1.0 - exp(-2.0 * d))
		traveller.position += _v * d
		traveller.puppet.advance(d, Vector2(_v.x * 0.2, _v.y), false, traveller.facing, 0.0, &"")
		# he comes down after her with his wings shut, and then he is under her
		if fell[0] > 1.0:
			var u := clampf((fell[0] - 1.0) / 2.5, 0.0, 1.0)
			bird.way = 1.0
			bird.beat = 0.0
			bird.pitch = lerpf(1.15, 0.5, smoothstep(0.6, 1.0, u))
			var goal := traveller.position + Vector2(-60.0, 60.0)
			bird.position = bird.position.lerp(goal + Vector2(-260.0, -900.0) * (1.0 - u), 1.0 - exp(-7.0 * d))
		if fell[0] > 3.5: _caught()


func _caught() -> void:
	shake(7.0, 0.5)
	Sound.play(&"wing_open", 0.9)
	place.gust(1.0)
	bird.look = 0.0
	_v = Vector2(520.0, 900.0)
	_mode = &"flies"
	traveller.facing = 1.0
	traveller.borne = _fly
	busy = false
	_hen.frame = 1


## On his back. She leans, and he goes there: up, down, faster, slower. He does the rest.
func _fly(delta: float) -> void:
	_flight += delta
	var wish := Vector2(Input.get_axis(&"move_left", &"move_right"), Input.get_axis(&"move_up", &"move_down"))
	if Input.is_action_pressed(&"jump"): wish.y -= 1.0
	wish.y = clampf(wish.y, -1.0, 1.0)
	var goal := Vector2(620.0 + 190.0 * wish.x, 400.0 * wish.y)
	var held := smoothstep(3.6, 5.6, _flight)                           # first he carries her up, out of the trees, into the light
	if held < 1.0:
		var rise := Vector2(640.0, -2150.0 * smoothstep(0.35, 1.3, _flight) * (1.0 - smoothstep(3.3, 4.6, _flight)))
		goal = rise.lerp(goal, held)
	# the sea of leaves bears him, and above there is only air
	var y := bird.position.y
	if held > 0.9: goal.y += clampf((-6350.0 - y) * -1.6, -700.0, 0.0) * (1.0 if y > -6350.0 else 0.0) * 2.0 + maxf(0.0, (-8300.0 - y) * 1.4)
	_v = _v.lerp(goal, 1.0 - exp(-(1.9 if held > 0.5 else 3.0) * delta))
	bird.position += _v * delta
	_bank = lerpf(_bank, clampf(_v.y / 900.0, -0.62, 0.62), 1.0 - exp(-4.0 * delta))
	bird.pitch = _bank
	bird.beat = clampf(0.55 - _v.y / 520.0 + 0.25 * wish.x, 0.0, 1.25)
	traveller.position = bird.back() + Vector2(6.0, 96.0)
	traveller.velocity = Vector2.ZERO
	traveller.puppet.advance(delta, Vector2(_v.x, _v.y * 0.5), true, 1.0, 1.0, &"ride")
	traveller.puppet.rotation = _bank * 0.6
	focus = bird.position + Vector2(330.0, 40.0) + _v * Vector2(0.20, 0.34)
	focus_zoom = float(mood(0.0).zoom)
	_look_slow = 4.0
	_join(delta)
	if y > -6420.0 and held > 0.9 and randf() < delta * 16.0: _leaves_up(bird.position + Vector2(-80.0, 150.0))
	if bird.position.x > SKY_TO and not finished: _through()


## He calls, and they come: out of the mist under her, one after the other, until she flies in the middle of them.
func _join(delta: float) -> void:
	if _flight > 9.0 and _flock.size() < 5 and _flight > 9.0 + _flock.size() * 2.1:
		var b: Node2D = (load("res://src/hornbill.gd") as GDScript).new()
		var i := _flock.size()
		b.set_meta(&"size", [0.62, 0.46, 0.70, 0.40, 0.54][i])
		b.grey = [0.0, 0.0, 0.0]
		b.position = bird.position + Vector2([-1500.0, 300.0, -1700.0, 900.0, -1300.0][i], 1100.0)
		b.set(&"_phase", i * 1.7)
		add_child(b)
		move_child(b, bird.get_index() if i != 2 else traveller.get_index() + 1)
		for k in 3: b.clean(k)
		b.modulate = [Color(0.86, 0.84, 0.94), Color(0.72, 0.70, 0.86), Color.WHITE, Color(0.66, 0.64, 0.84), Color(0.80, 0.78, 0.92)][i]
		_flock.append(b)
		Sound.play(&"horn_cry", 0.34, [1.08, 1.16, 0.96, 1.2, 1.02][i])
		if i == 0: bird.gape = 0.8; get_tree().create_timer(0.7).timeout.connect(func() -> void: bird.gape = 0.0)
	for i in _flock.size():
		var b: Node2D = _flock[i]
		var at := bird.position + Vector2([-420.0, 360.0, -560.0, 690.0, 60.0][i], [-250.0, -330.0, 300.0, 90.0, -520.0][i]) + Vector2(70.0 * sin(_flight * 0.5 + i * 2.0), 60.0 * sin(_flight * 0.8 + i * 1.3))
		b.position = b.position.lerp(at, 1.0 - exp(-1.1 * delta)) + _v * delta * 0.55
		b.beat = bird.beat * 0.7 + 0.3 + 0.2 * sin(_flight + i * 2.1)
		b.pitch = lerpf(b.pitch, _bank * 0.9, 1.0 - exp(-2.2 * delta))


func _leaves_up(at: Vector2) -> void:
	_feathers(at, 4)
	Sound.play(&"rustle", 0.35, randf_range(0.9, 1.1), 3)


## Through the falling water, and up over the edge of the high land.
func _through() -> void:
	finished = true
	_save()
	Sound.play(&"flood", 0.7, 1.1)
	page.may_pause = false
	var wash := ColorRect.new()
	wash.color = Color(0.86, 0.97, 0.94, 0.0)
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(wash)
	page.move_child(wash, 0)
	var t := wash.create_tween()
	t.tween_property(wash, ^"color:a", 1.0, 1.5)
	await t.finished
	Sound.play(&"splash", 0.7, 0.8)
	page.may_pause = true
	_the_end("The Hornbill Tree", "And they sang all the way up to the ridge", "ridge")
	await wait(2.0)
	if is_instance_valid(wash): wash.create_tween().tween_property(wash, ^"color", Color(0.01, 0.03, 0.04, 1.0), 2.0)


func hearing() -> StringName:
	return &"none" if _flying or at_home or finished else &""
