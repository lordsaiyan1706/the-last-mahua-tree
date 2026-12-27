class_name Opening
extends Node2D
## The opening: one unbroken shot through the real forest. The Mahua in bloom; its fading; and its last petal,
## carried over everything the player is about to cross, to the girl's feet. Any jump, touch or pause skips it.

const TREE := Vector2(21700, 724)
const PATH := [Vector2(21560, 40), Vector2(20900, 330), Vector2(20000, 400), Vector2(19000, 380), Vector2(17900, 470), Vector2(16500, 700), Vector2(15400, 560), Vector2(14450, 360), Vector2(13700, 30), Vector2(12900, 480), Vector2(11500, 540), Vector2(10400, 420), Vector2(9300, 420),
	Vector2(8300, 520), Vector2(7200, 380), Vector2(6200, 260), Vector2(5200, 320), Vector2(4400, 660), Vector2(3500, 780), Vector2(2400, 940), Vector2(1500, 1000), Vector2(780, 1060)]
const FLIGHT := 15.5                     # seconds
var world: Node                          # the first chapter
var _way := Curve2D.new()
var _petal: Sprite2D
var _trail: CPUParticles2D
var _light: Sprite2D
var _deer: Sprite2D
var _look := Vector2.ZERO
var _zoom := 1.0
var _follow := false
var _over := false
var _time := 0.0


func play(chapter: Node) -> void:
	world = chapter
	z_index = 1
	world.busy = true
	world.traveller.held = true
	world.page.may_pause = false
	world.page.dark.color.a = 1.0
	world.bloom_air = 1.0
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
	_look = Vector2(21560, 20)
	_zoom = 1.5
	_script()


func _tween(what: Object, property: NodePath, to: Variant, seconds: float) -> Tween:
	var t := create_tween()
	t.tween_property(what, property, to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return t


func _until(second: float) -> void:
	while _time < second and not _over: await get_tree().process_frame


func _script() -> void:
	var page: Page = world.page
	page.bars(true, 0.01)
	Sound.play(&"opening", 0.95)
	page.fade(0.0, 2.4)
	_tween(self, ^"_look", Vector2(21560, 330), 9.5)
	_tween(self, ^"_zoom", 0.60, 9.5)
	world.get_node(^"Petal").set(&"one_shot", false)
	world.get_node(^"Petal").set(&"emitting", true)
	await _until(2.0)
	if _over: return
	page.say("The great Mahua had bloomed for longer than anyone could remember.", 4.0)
	await _until(9.0)
	if _over: return
	# the fading
	Sound.play(&"roar", 0.45, 0.62)
	world.shake(5.0, 3.0)
	_deer.frame = 3
	world.get_node(^"Petal").set(&"emitting", false)
	var fading := create_tween().set_parallel()
	fading.tween_method(func(v: float) -> void: MahuaTree.show_life(world.get_node(^"Path/Mahua"), v), 1.0, 0.0, 4.6)
	fading.tween_property(world, ^"bloom_air", 0.0, 4.6)
	await _until(10.2)
	if _over: return
	page.say("Then, one morning, it stopped.", 3.0)
	Sound.play(&"hooves", 0.6)
	_tween(_deer, ^"position:x", 19700.0, 2.6)
	_deer.flip_h = true
	_deer.offset.x = -179.0
	await _until(12.4)
	if _over: return
	_tween(self, ^"_look", PATH[0] + Vector2(-10, 40), 3.0)
	_tween(self, ^"_zoom", 1.35, 3.0)
	_tween(_petal, ^"modulate:a", 1.0, 1.4)
	_tween(_light, ^"modulate:a", 0.8, 1.4)
	await _until(16.0)
	if _over: return
	# the flight
	page.say("Its last petal went looking for someone.", 4.0)
	_trail.emitting = true
	_follow = true
	_tween(self, ^"_zoom", 0.72, 3.0)
	var t := create_tween()
	t.tween_method(_fly, 0.0, 1.0, FLIGHT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Sound.bed(&"breath", 0.4)
	await _until(16.0 + FLIGHT - 2.5)
	if _over: return
	_tween(self, ^"_zoom", 1.12, 3.4)
	await _until(16.0 + FLIGHT)
	if _over: return
	# into her hand
	Sound.bed(&"breath", 0.0)
	_follow = false
	var hand: Vector2 = world.traveller.position + Vector2(62, -122)
	_tween(self, ^"_look", world.traveller.position + Vector2(60, -190), 2.2)
	var fall := create_tween()
	fall.tween_method(func(v: float) -> void: _set_petal((PATH[-1] as Vector2).lerp(hand, v) + Vector2(sin(v * TAU * 1.5) * 46.0 * (1.0 - v), -sin(v * PI) * 30.0)), 0.0, 1.0, 2.3).set_trans(Tween.TRANS_SINE)
	await _until(16.0 + FLIGHT + 1.5)
	if _over: return
	world.traveller.reach()
	await _until(16.0 + FLIGHT + 2.3)
	if _over: return
	Sound.play(&"feather", 0.7)
	_trail.emitting = false
	_tween(_light, ^"scale", _light.scale * 2.2, 0.7)
	_tween(_light, ^"modulate:a", 0.0, 1.6)
	_tween(_petal, ^"modulate:a", 0.0, 1.0)
	page.title("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	await _until(16.0 + FLIGHT + 5.0)
	if _over: return
	_finish()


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
	world.page.hint = &"skip" if _time > 1.0 and _time < 5.0 else &""
	if _deer.frame >= 3 and _time > 10.2: _deer.frame = 4 + int(_time * 9.0) % 5
	var goal := _look
	if _follow: _look = _look.lerp(_petal.position + Vector2(-190, 30), 1.0 - exp(-4.0 * delta)); goal = _look
	world.focus = goal
	var camera: Camera2D = world.camera
	camera.zoom = Vector2.ONE * world.player_zoom * _zoom
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	camera.position = Vector2(clampf(goal.x, half.x, world.width - half.x), minf(goal.y, world.floor_line - half.y))
	world._shake = move_toward(world._shake, 0.0, world._shake_fade * delta)
	camera.offset = Vector2(sin(_time * 71.0), sin(_time * 93.0)) * world._shake
	Sound.bed(&"forest", 0.5 if _time < 9.0 or camera.position.x < 7000.0 else 0.0)
	Sound.bed(&"lonely", 0.35 if _time > 10.0 and camera.position.x > 8000.0 else 0.0)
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
	world.focus = Vector2.INF
	world.busy = false
	world.traveller.held = false
	world.page.may_pause = true
	world.page.bars(false)
	world._title_up = true
	world.director = null
	world._save()
	_light.queue_free()
	queue_free()
