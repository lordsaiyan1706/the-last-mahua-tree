class_name Opening
extends Node2D
## The opening, played by the game itself and timed to its music (seconds in brackets):
## a painted wall [0], the village at its morning's work [11.5], the great Mahua in bloom [38], its fading [49],
## what that does to the village [56], and its last petal, carried over everything the player is about to cross,
## to the girl's hand [82 to 104]. Any jump, touch or pause skips it.

const HERE := Vector2(40000, 0)          # the village stands far off the map
const DAWN := {near = Color("ffd68c"), away = Color("7d7a4a"), shade = Color(0.86, 0.80, 0.70), sun = Vector2(0.74, 0.20), zoom = 1.0, lift = 0.0}
const DULL := {near = Color("bdb8ac"), away = Color("666b70"), shade = Color(0.72, 0.74, 0.78), sun = Vector2(0.70, 0.20), zoom = 1.0, lift = 0.0}
const NIGHT := {near = Color("3c4c70"), away = Color("101828"), shade = Color(0.36, 0.44, 0.62), sun = Vector2(0.78, 0.10), zoom = 1.0, lift = 0.0}
const TREE_AT := 38.0
const EMPTY_AT := 56.0
const FLIGHT_AT := 82.0
const TREE := Vector2(21700, 724)
const PATH := [Vector2(21560, 40), Vector2(20900, 330), Vector2(20000, 400), Vector2(19000, 380), Vector2(17900, 470), Vector2(16500, 700), Vector2(15400, 560), Vector2(14450, 360), Vector2(13700, 30), Vector2(12900, 480), Vector2(11500, 540), Vector2(10400, 420), Vector2(9300, 420),
	Vector2(8300, 520), Vector2(7200, 380), Vector2(6200, 260), Vector2(5200, 320), Vector2(4400, 660), Vector2(3500, 780), Vector2(2400, 940), Vector2(1500, 1000), Vector2(780, 1060)]
const FLIGHT := 15.6                     # seconds
var world: Node                          # the first chapter
var _way := Curve2D.new()
var _petal: Sprite2D
var _trail: CPUParticles2D
var _light: Sprite2D
var _deer: Sprite2D
var village: Village
var _away := false                       # the camera is in the village
var _flash: ColorRect
var _shots: Array[Tween] = []            # camera moves of the present shot
var _look := Vector2.ZERO
var _zoom := 1.0
var _follow := false
var _over := false
var _running := false
var _time := 0.0


func play(chapter: Node) -> void:
	world = chapter
	z_index = 1
	world.busy = true
	world.traveller.held = true
	world.page.may_pause = false
	world.page.dark.color.a = 1.0
	world.bloom_air = 1.0
	village = (load("res://scenes/village.tscn") as PackedScene).instantiate()
	village.position = HERE
	add_child(village)
	_flash = ColorRect.new()
	_flash.color = Color(1.0, 0.86, 0.58, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.page.add_child(_flash)
	world.page.move_child(_flash, 0)
	MahuaTree.show_life(world.get_node(^"Path/Mahua"), 1.0)
	for i in PATH.size():
		var before: Vector2 = PATH[maxi(0, i - 1)]
		var after: Vector2 = PATH[mini(PATH.size() - 1, i + 1)]
		_way.add_point(PATH[i], (before - after) * 0.18, (after - before) * 0.18)
	_petal = Sprite2D.new()
	_petal.texture = load("res://assets/environment/golden/petal.webp")
	_petal.scale = Vector2.ONE * 0.9
	_petal.position = PATH[0]
	_petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	_light = world.spot(PATH[0], Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	_trail = CPUParticles2D.new()
	_trail.texture = world.dot
	_trail.material = _light.material
	_trail.emitting = false
	_trail.amount = 70
	_trail.lifetime = 1.8
	_trail.local_coords = false
	_trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_trail.emission_sphere_radius = 16.0
	_trail.gravity = Vector2(0, 26)
	_trail.initial_velocity_max = 40.0
	_trail.spread = 180.0
	_trail.scale_amount_min = 0.05
	_trail.scale_amount_max = 0.2
	_trail.color = Color(1.8, 1.1, 0.4, 0.9)
	add_child(_trail)
	add_child(_petal)
	_deer = Sprite2D.new()
	_deer.texture = load("res://assets/environment/chapter1/deer.webp")
	_deer.hframes = 3
	_deer.vframes = 3
	_deer.centered = false
	_deer.offset = Vector2(-180, -272)
	_deer.position = Vector2(21180, world.on_land(21180) + 3.0)
	add_child(_deer)
	_place(true, Vector2(13420, 760), 1.24, DAWN)
	_script()


func _tween(what: Object, property: NodePath, to: Variant, seconds: float) -> Tween:
	var t := create_tween()
	t.tween_property(what, property, to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if what == self: _shots.append(t)
	return t


func _until(second: float) -> void:
	while _time < second and not _over: await get_tree().process_frame


## Cuts to a place. The village has its own air.
func _place(in_village: bool, look: Vector2, zoom: float, air := {}) -> void:
	for t in _shots: t.kill()
	_shots.clear()
	_away = in_village
	_look = look
	_zoom = zoom
	world.air = air.duplicate()


func _air_to(to: Dictionary, seconds: float) -> void:
	var from: Dictionary = world.air.duplicate()
	create_tween().tween_method(func(v: float) -> void:
		if not _away: return
		var m := {}
		for k: String in to: m[k] = lerp(from[k], to[k], v)
		world.air = m, 0.0, 1.0, seconds)


## A wash of light over the cut between two places.
func _wash(colour: Color, at: float) -> void:
	await _until(at - 0.7)
	if _over: return
	_flash.color = Color(colour, 0.0)
	var t := create_tween()
	t.tween_property(_flash, ^"color:a", 1.0, 0.68)
	t.tween_property(_flash, ^"color:a", 0.0, 1.5)
	await _until(at)


func _grow(piece: NodePath, seconds: float) -> void: create_tween().tween_method(func(v: float) -> void: village.wall(piece, v), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)


## A line of the story: written, and spoken by the storyteller a breath later.
func _tell(i: int, words: String, seconds: float) -> void:
	world.page.say(words, seconds)
	await _until(_time + 0.45)
	if not _over: Sound.speak(StringName("voice_%d" % i))


func _script() -> void:
	var page: Page = world.page
	page.bars(true, 0.01)
	page.move_child(_flash, 0)
	Sound.play(&"prologue", 0.95)

	# ---- a wall is being painted
	page.fade(0.0, 1.8)
	page.may_skip(true)
	_grow(^"Deer", 4.2)
	_tween(self, ^"_look", Vector2(13100, 566), 9.4)
	_tween(self, ^"_zoom", 0.80, 9.4)
	await _until(1.4)
	if _over: return
	_tell(0, "In the villages at the forest's edge, every wall told a story.", 4.6)
	_grow(^"Tree", 4.0)
	await _until(3.6)
	if _over: return
	_grow(^"People", 3.0)
	_grow(^"Birds", 3.4)
	await _until(8.6)
	if _over: return
	page.may_skip(false)
	# its birds leave the wall
	Sound.play(&"wings", 0.5)
	create_tween().tween_property(village.get_node(^"Mural/Birds"), ^"modulate:a", 0.0, 0.5)
	for i in 9: _fly_off(Vector2(12330 + (i * 397) % 1650, 300 + (i * 131) % 330), i)
	_tween(self, ^"_look:y", 452.0, 2.6)
	await _wash(Color(1.0, 0.88, 0.62), 11.5)
	if _over: return

	# ---- the lane, in the good days
	_place(true, Vector2(960, 800), 0.86, DAWN)
	_tween(self, ^"_look:x", 3380.0, 16.0)
	await _until(13.2)
	if _over: return
	_tell(1, "Before the sun was up, the women went out for the Mahua's flowers.", 4.4)
	await _until(19.6)
	if _over: return
	_tell(2, "The flowers were food, and sweetness, and seed for the next year.", 4.4)
	await _until(27.4)
	if _over: return
	_tween(self, ^"_look", Vector2(5130, 850), 6.0)
	_tween(self, ^"_zoom", 1.22, 6.0)
	await _until(32.0)
	if _over: return
	_tell(3, "And deep in the forest stood the oldest Mahua of them all.", 4.2)
	await _until(34.6)
	if _over: return
	_tween(self, ^"_look", Vector2(5700, 380), 3.4)
	_tween(self, ^"_zoom", 0.9, 3.4)
	await _wash(Color(1.0, 0.86, 0.56), TREE_AT)
	if _over: return

	# ---- the great tree
	_place(false, Vector2(21560, 20), 1.5)
	_tween(self, ^"_look", Vector2(21560, 330), 10.0)
	_tween(self, ^"_zoom", 0.60, 10.0)
	world.get_node(^"Petal").set(&"one_shot", false)
	world.get_node(^"Petal").set(&"emitting", true)
	await _until(48.4)
	if _over: return
	Sound.play(&"roar", 0.45, 0.62)
	world.shake(5.0, 3.0)
	_deer.frame = 3
	world.get_node(^"Petal").set(&"emitting", false)
	var fading := create_tween().set_parallel()
	fading.tween_method(func(v: float) -> void: MahuaTree.show_life(world.get_node(^"Path/Mahua"), v), 1.0, 0.0, 4.6)
	fading.tween_property(world, ^"bloom_air", 0.0, 4.6)
	await _until(49.8)
	if _over: return
	_tell(4, "Then, one morning, it stopped.", 3.2)
	Sound.play(&"hooves", 0.6)
	_running = true
	_tween(_deer, ^"position:x", 19700.0, 2.6)
	_deer.flip_h = true
	_deer.offset.x = -179.0
	await _wash(Color(0.70, 0.71, 0.74), EMPTY_AT)
	if _over: return

	# ---- what it took with it
	_running = false
	village.afterwards()
	village.girl.position.x = 1330.0
	_place(true, Vector2(5200, 800), 0.86, DULL)
	create_tween().tween_method(village.wave, 5900.0, -400.0, 11.5)
	_tween(self, ^"_look:x", 2060.0, 11.0)
	await _until(57.4)
	if _over: return
	_tell(5, "The colour went out of the walls.", 3.4)
	await _until(63.4)
	if _over: return
	_tell(6, "No flowers fell. The baskets stayed empty.", 3.8)
	_tween(self, ^"_zoom", 1.06, 4.0)
	await _until(68.4)
	if _over: return
	await _wash(Color(0.42, 0.44, 0.50), 69.2)
	if _over: return
	_place(true, Vector2(3420, 820), 0.96, DULL)
	_tween(self, ^"_look:x", 3080.0, 7.0)
	village.lamps(true)
	village.nobody_waits()
	_air_to(NIGHT, 7.0)
	create_tween().tween_method(village.night, 0.0, 1.0, 6.4)
	_tell(7, "One by one, the families left.", 3.6)
	await _until(73.4)
	if _over: return
	village.dim(4.0)
	await _until(74.6)
	if _over: return
	_tween(self, ^"_look", Vector2(1130, 860), 3.6)
	_tween(self, ^"_zoom", 1.30, 3.6)
	village.girl.light(Color(0.62, 0.62, 0.80), Color(0.95, 0.66, 0.36, 0.9), Color(0.3, 0.36, 0.5, 0.6), Vector2(-0.7, -0.4))
	await _until(76.4)
	if _over: return
	village.reach()
	_tell(8, "One girl walked the other way.", 3.4)
	await _until(77.9)
	if _over: return
	village.walk(118.0)
	_tween(self, ^"_look:x", 1530.0, 4.0)
	await _wash(Color(0.05, 0.06, 0.09), FLIGHT_AT - 2.4)
	if _over: return
	_place(false, PATH[0] + Vector2(-10, 40), 1.5)
	_tween(self, ^"_zoom", 1.30, 2.4)
	_tween(_petal, ^"modulate:a", 1.0, 1.0)
	_tween(_light, ^"modulate:a", 0.8, 1.0)
	await _until(FLIGHT_AT)
	if _over: return
	# the flight
	_tell(9, "The tree's last petal went looking for her.", 4.0)
	_trail.emitting = true
	_follow = true
	_tween(self, ^"_zoom", 0.72, 3.0)
	var t := create_tween()
	t.tween_method(_fly, 0.0, 1.0, FLIGHT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Sound.bed(&"breath", 0.4)
	await _until(FLIGHT_AT + FLIGHT - 2.5)
	if _over: return
	_tween(self, ^"_zoom", 1.12, 3.4)
	await _until(FLIGHT_AT + FLIGHT)
	if _over: return
	# into her hand
	Sound.bed(&"breath", 0.0)
	_follow = false
	var hand: Vector2 = world.traveller.position + Vector2(62, -122)
	_tween(self, ^"_look", world.traveller.position + Vector2(60, -190), 2.2)
	var fall := create_tween()
	fall.tween_method(func(v: float) -> void: _set_petal((PATH[-1] as Vector2).lerp(hand, v) + Vector2(sin(v * TAU * 1.5) * 46.0 * (1.0 - v), -sin(v * PI) * 30.0)), 0.0, 1.0, 2.3).set_trans(Tween.TRANS_SINE)
	await _until(FLIGHT_AT + FLIGHT + 1.5)
	if _over: return
	world.traveller.reach()
	await _until(FLIGHT_AT + FLIGHT + 2.3)
	if _over: return
	Sound.play(&"feather", 0.7)
	_trail.emitting = false
	_tween(_light, ^"scale", _light.scale * 2.2, 0.7)
	_tween(_light, ^"modulate:a", 0.0, 1.6)
	_tween(_petal, ^"modulate:a", 0.0, 1.0)
	page.title("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	await _until(FLIGHT_AT + FLIGHT + 5.0)
	if _over: return
	_finish()


## A painted bird turns into a living one.
func _fly_off(at: Vector2, i: int) -> void:
	var b := Sprite2D.new()
	b.texture = load("res://assets/environment/chapter1/birds.webp")
	b.hframes = 4
	b.scale = Vector2.ONE * (1.5 + 0.2 * (i % 3)) * Vector2(1.0 if i % 3 else -1.0, 1.0)
	b.position = at
	b.modulate = Color(1, 1, 1, 0)
	village.add_child(b)
	var way := Vector2((620.0 + 60.0 * (i % 4)) * signf(b.scale.x), -760.0 - 50.0 * (i % 5))
	var t := b.create_tween()
	t.tween_interval(0.10 * i)
	t.tween_property(b, ^"modulate:a", 1.0, 0.25)
	t.parallel().tween_method(func(v: float) -> void:
		b.position = at + way * v * (0.4 + 0.6 * v) + Vector2(0, sin(v * 14.0 + i) * 22.0)
		b.frame = [1, 2, 3, 2][int(v * 46.0) % 4], 0.0, 1.0, 2.7)
	t.tween_callback(b.queue_free)


func _fly(v: float) -> void:
	var at := _way.sample_baked(v * _way.get_baked_length(), true)
	_set_petal(at + Vector2(0, sin(_time * 2.6) * 26.0 + sin(_time * 1.1) * 18.0))


func _set_petal(at: Vector2) -> void:
	_petal.position = at
	_petal.rotation = sin(_time * 3.1) * 0.9 + _time * 0.6
	_petal.scale = Vector2(0.9 * (0.55 + 0.45 * absf(cos(_time * 2.3))), 0.9)
	_light.position = at
	_trail.position = at


## Drives the chapter's picture while the opening plays.
func frame(delta: float) -> void:
	_time += delta
	world.page.hint = &""
	if _running: _deer.frame = 4 + int(_time * 9.0) % 5
	var goal := _look
	if _follow: _look = _look.lerp(_petal.position + Vector2(-190, 30), 1.0 - exp(-4.0 * delta)); goal = _look
	world.focus = goal
	var camera: Camera2D = world.camera
	camera.zoom = Vector2.ONE * world.player_zoom * _zoom
	if _away:
		camera.position = HERE + goal
		village.look(goal)
	else:
		var half := get_viewport_rect().size * 0.5 / camera.zoom
		camera.position = Vector2(clampf(goal.x, half.x, world.width - half.x), minf(goal.y, world.floor_line - half.y))
	world._shake = move_toward(world._shake, 0.0, world._shake_fade * delta)
	camera.offset = Vector2(sin(_time * 71.0), sin(_time * 93.0)) * world._shake
	Sound.bed(&"forest", 0.5 if _time < 48.0 or (not _away and camera.position.x < 7000.0) else 0.0)
	Sound.bed(&"lonely", 0.35 if _time > 50.0 and camera.position.x > 8000.0 else 0.0)
	world._follow_air()
	world.update_air()


func _input(event: InputEvent) -> void:
	if _over or _time < 0.6: return
	if event.is_action_pressed(&"jump") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_skip()


func _skip() -> void:
	_over = true
	world.page.quiet()
	await world.page.fade(1.0, 0.35)
	Sound.hush()
	world.page.title("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	_finish()
	world.settle_camera()
	world.page.fade(0.0, 0.9)


func _finish() -> void:
	_over = true
	Sound.bed(&"breath", 0.0)
	MahuaTree.show_life(world.get_node(^"Path/Mahua"), 0.0)
	world.get_node(^"Petal").set(&"emitting", false)
	world.get_node(^"Petal").set(&"one_shot", true)
	world.bloom_air = 0.0
	world.air = {}
	_flash.queue_free()
	village.wave(1e6)
	village.night(0.0)
	world.focus = Vector2.INF
	world.busy = false
	world.traveller.held = false
	world.page.may_pause = true
	world.page.bars(false)
	world.page.may_skip(false)
	world._title_up = true
	world.director = null
	world._save()
	_light.queue_free()
	queue_free()
