extends "res://src/cinema.gd"
## The story between the chapters (docs/STORY.md). Each scene starts at the grandmother's unfinished wall, and ends with the
## petal finding the girl where the chapter begins. The drawing on the empty side of the wall is only shown whole in Chapter 4.

const WALL := Vector2(80000, 0)          # both sets stand far off the map
const VILLAGE := Vector2(40000, 0)
const PANEL := 2200.0                    # one length of wall. 0: the tree. -1: left of it. 1 and 2: right
const FLOOR := 1066.0                    # where people stand
const TALL := 1.55
const ART := "res://assets/environment/story/"
const NIGHT := {near = Color("3c4c70"), away = Color("101828"), shade = Color(0.36, 0.44, 0.62), sun = Vector2(0.78, 0.10), zoom = 1.0, lift = 0.0}
const CARD := {"chapter2": ["The River's Memory", "Chapter Two"], "chapter3": ["The Bamboo Realm", "Chapter Three"], "chapter4": ["The Spirit Woods", "Chapter Four"]}

var set_at := WALL
var wall: Node2D
var village: Village
var lamp := Vector4(0, 800, 760, 0.0)    # on the wall: x, y, reach, power
var night := 0.95
var _lamp_art: Sprite2D
var _lit: Array[CanvasItem] = []
var _moving: Array[Sprite2D] = []        # pictures with a beat
var _girl: TravellerPuppet
var _girl_way := -1.0
var _petal: Sprite2D
var _light: Sprite2D
var _trail: CPUParticles2D
var _hidden: Array[Node] = []
var _petal_free := false                 # it is being moved by hand
var _boy: Sprite2D
var _walk := 0.0                         # speed of the boy
var _deer: Sprite2D
var _wander := 0.0
var _way := Curve2D.new()
var _follow := false
var grey := true                         # the forest is shown as it is now, and the petal wakes it in passing (bloom.gd)
var _tint: CanvasModulate


func play(chapter: Node) -> void:
	_curtain_up(chapter)
	for n: String in ["Foes", "PaleMoth", "Choked"]:
		var foe := world.get_node_or_null(n) as Node
		if foe != null: foe.process_mode = Node.PROCESS_MODE_DISABLED
	_build_wall()
	_make_petal()
	world.page.bars(true, 0.01)
	world.page.move_child(_flash, 0)
	world.page.may_skip(true)
	get_tree().create_timer(7.0).timeout.connect(func() -> void: if not _over: world.page.may_skip(false))
	match world.key:
		"chapter2": _river()
		"chapter3": _bamboo()
		"chapter4": _night()


# ------------------------------------------------------------------ the set

func _paint(piece: String, panel: float, grown := 1.0, from := ART) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(from + piece + ".webp")
	s.centered = false
	s.position = Vector2(panel * PANEL, 0)
	wall.add_child(s)
	_lamplit(s)
	_put(s, &"grown", grown)
	return s


func _lamplit(s: CanvasItem) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lamplit.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	s.material = m
	_lit.append(s)


func _put(s: CanvasItem, what: StringName, value: Variant) -> void: (s.material as ShaderMaterial).set_shader_parameter(what, value)


## Changes one thing about a picture over some seconds.
func _turn(s: CanvasItem, what: StringName, from: float, to: float, seconds: float) -> void:
	create_tween().tween_method(func(v: float) -> void: _put(s, what, v), from, to, seconds).set_trans(Tween.TRANS_SINE)


func _someone(piece: String, x: float, frames: int, beat: float, flip := false) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ART + piece + ".webp")
	s.hframes = frames
	s.centered = false
	var wide := s.texture.get_width() / float(frames)
	s.offset = Vector2(-110.0 if not flip else -(wide - 110.0), -326)
	s.flip_h = flip
	s.position = Vector2(x, FLOOR)
	s.scale = Vector2.ONE * TALL
	s.set_meta(&"beat", beat)
	wall.add_child(s)
	_lamplit(s)
	_moving.append(s)
	return s


func _build_wall() -> void:
	wall = Node2D.new()
	wall.position = WALL
	add_child(wall)
	for i in range(-1, 3):
		var w := _paint("mural_wall", i, 1.0, "res://assets/environment/village/")
		w.flip_h = i % 2 != 0
	for r: Rect2 in [Rect2(-PANEL * 2.0, 1100, PANEL * 6.0, 900), Rect2(-PANEL * 2.0, -900, PANEL * 6.0, 902)]:       # floor, and the dark under the roof
		var c := ColorRect.new()
		c.position = r.position
		c.size = r.size
		c.color = Color(0.06, 0.034, 0.024)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wall.add_child(c)


## The clay lamp on the ground, with its flame.
func _put_lamp(x: float, power: float) -> void:
	lamp = Vector4(x, 830, 640, power)
	_lamp_art = Sprite2D.new()
	_lamp_art.texture = load("res://assets/environment/village/lamp.webp")
	_lamp_art.position = Vector2(x, FLOOR - 26.0)
	_lamp_art.scale = Vector2.ONE * 1.1
	wall.add_child(_lamp_art)


## Where to look so that whoever stands on the floor has feet in the picture.
func _low(x: float, zoom: float) -> Vector2: return Vector2(x, 1092.0 - 338.0 / zoom)
func waking() -> float: return _petal.position.x if _follow else -1e6


func _lamp_to(power: float, seconds: float) -> void: _tween(self, ^"lamp:w", power, seconds)


## The girl herself, before the wall.
func _place_girl(x: float, way: float) -> void:
	_girl = TravellerPuppet.new()
	var ground := Node2D.new()                # she keeps her own scale for herself: the ground under her is what grows
	ground.position = Vector2(x, FLOOR)
	ground.scale = Vector2.ONE * 2.05
	_girl.ground_height = func(_x: float) -> float: return _girl.global_position.y
	_girl_way = way
	wall.add_child(ground)
	ground.add_child(_girl)
	_girl.light(Color(0.62, 0.62, 0.80), Color(1.0, 0.70, 0.40, 0.9), Color(0.3, 0.36, 0.5, 0.6), Vector2(0.7 * way, -0.4))


func _make_petal() -> void:
	_petal = Sprite2D.new()
	_petal.texture = load("res://assets/environment/golden/petal.webp")
	_petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	_light = world.spot(Vector2.ZERO, Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	_light.reparent(self)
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
	for n: Node2D in [_light, _trail, _petal]: n.z_index = 3


func _show_petal(on: bool, seconds := 1.0) -> void:
	_tween(_petal, ^"modulate:a", 1.0 if on else 0.0, seconds)
	_tween(_light, ^"modulate:a", 0.8 if on else 0.0, seconds)
	_trail.emitting = on


func _petal_at(at: Vector2) -> void:
	_petal.position = at
	_light.position = at
	_trail.position = at
	_petal.rotation = sin(_time * 3.1) * 0.9 + _time * 0.6
	_petal.scale = Vector2(0.9 * (0.55 + 0.45 * absf(cos(_time * 2.3))), 0.9)


## The petal goes from here to there on a set, drifting.
func _drift(from: Vector2, to: Vector2, seconds: float, wide := 60.0) -> void:
	create_tween().tween_method(func(v: float) -> void: _petal_at(set_at + from.lerp(to, v) + Vector2(sin(v * TAU * 1.5) * wide * (1.0 - v * 0.6), -sin(v * PI) * 40.0)), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)


## A new shot. on: WALL, VILLAGE, or Vector2.ZERO for the chapter itself.
func _shot(on: Vector2, look: Vector2, zoom: float, air := {}) -> void:
	for t in _shots: t.kill()
	_shots.clear()
	set_at = on
	_away = on != Vector2.ZERO
	_look = look
	_zoom = zoom
	wall.visible = on == WALL
	if village != null: village.visible = on == VILLAGE
	world.air = air.duplicate()
	if _away and _hidden.is_empty():
		for n: String in ["Storm", "Dark", "Front", "Pollen", "FallingLeaves", "Fireflies"]:
			var layer := world.get_node_or_null(n) as Node
			if layer != null and layer.get(&"visible"): layer.set(&"visible", false); _hidden.append(layer)
	elif not _away: _reveal()


func _reveal() -> void:
	for n in _hidden: n.set(&"visible", true)
	_hidden.clear()


func _move(look: Vector2, zoom: float, seconds: float) -> void:
	_tween(self, ^"_look", look, seconds)
	_tween(self, ^"_zoom", zoom, seconds)


## The petal flies in over the land the chapter crosses, and finds her. Ends at the time given.
func _come_to_her(from: float, until: float, zoom: float) -> void:
	var her: Vector2 = world.traveller.position
	var x := from
	var points: Array[Vector2] = []
	while x > her.x + 500.0:
		var high: float = 9000.0
		for k in 5: high = minf(high, world.on_land(x - 260.0 + 130.0 * k))
		points.append(Vector2(x, clampf(high, 240.0, her.y + 120.0) - 250.0))
		x -= 620.0
	points.append(her + Vector2(300, -200))
	_way = Curve2D.new()
	for i in points.size():
		var before := points[maxi(0, i - 1)]
		var after := points[mini(points.size() - 1, i + 1)]
		_way.add_point(points[i], (before - after) * 0.18, (after - before) * 0.18)
	_shot(Vector2.ZERO, points[0], zoom)
	_follow = true
	_show_petal(true, 0.4)
	Sound.bed(&"breath", 0.4)
	create_tween().tween_method(func(v: float) -> void: _petal_at(_way.sample_baked(v * _way.get_baked_length(), true) + Vector2(0, sin(_time * 2.6) * 20.0)), 0.0, 1.0, until - _time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _until(until - 2.4)
	if _over: return
	_tween(self, ^"_zoom", 1.0, 3.4)
	await _until(until)
	if _over: return
	Sound.bed(&"breath", 0.0)
	_follow = false
	_tween(self, ^"_look", her + Vector2(60, -170), 2.0)
	var start := _petal.position
	var hand := her + Vector2(62, -122)
	create_tween().tween_method(func(v: float) -> void: _petal_at(start.lerp(hand, v) + Vector2(sin(v * TAU) * 30.0 * (1.0 - v), 0)), 0.0, 1.0, 1.9).set_trans(Tween.TRANS_SINE)
	await _until(until + 1.2)
	if _over: return
	world.traveller.reach()
	await _until(until + 1.9)
	if _over: return
	Sound.play(&"feather", 0.6)
	_show_petal(false, 1.2)
	_title()
	await _until(until + 4.6)
	if _over: return
	_finish()


func _title() -> void: world.page.title(CARD[world.key][0], CARD[world.key][1])


# ------------------------------------------------------------------ Chapter 2: whose wall it was

func _river() -> void:
	var tree := _paint("tree", 0, 0.30)
	var sketch := _paint("sketch", 0)
	var drawing := _paint("girl", 0)
	var water := _paint("river", 1, 0.0)
	_put(water, &"soft", 0.16)
	drawing.modulate.a = 0.03
	sketch.modulate.a = 0.9
	_put_lamp(690, 1.0)
	var old := _someone("grandmother", 420, 3, 1.4)
	var small := _someone("little_girl", 250, 2, 0.8)
	Sound.play(&"story_2", 0.95)
	_shot(WALL, _low(520, 1.42), 1.42, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(_low(660, 1.04), 1.04, 8.0)
	_turn(tree, &"grown", 0.30, 0.62, 9.5)
	await _until(1.6)
	if _over: return
	_tell("2_0", "The old woman with the brush was the girl's grandmother.", 3.6)
	await _until(8.4)
	if _over: return
	_move(_low(470, 1.52), 1.52, 6.0)
	_tell("2_1", "One winter, she put it down, and did not pick it up again.", 4.6)
	await _until(11.0)
	if _over: return
	# the lamp goes out. When there is light again, only the brush is there
	_lamp_to(0.0, 1.1)
	Sound.play(&"rustle_2", 0.3, 0.6)
	await _until(12.5)
	if _over: return
	old.modulate.a = 0.0
	_lamp_art.hide()
	var bowl := Sprite2D.new()
	bowl.texture = load(ART + "bowl.webp")
	bowl.position = Vector2(480, FLOOR - 46.0)
	bowl.scale = Vector2.ONE * 0.8
	wall.add_child(bowl)
	_lamplit(bowl)
	_tween(self, ^"night", 0.60, 2.8)
	await _until(15.6)
	if _over: return
	# along the wall, to where the paint ends
	_tell("2_2", "Her wall was left unfinished.", 2.2)
	_move(Vector2(950, 540), 1.12, 5.2)
	await _until(20.6)
	if _over: return
	_tell("2_3", "And a story that no one tells slowly turns grey.", 3.8)
	Sound.play(&"roar", 0.22, 0.6)
	_move(_low(620, 0.98), 0.98, 6.4)
	create_tween().tween_method(func(v: float) -> void: for s in [tree, small, bowl]: _put(s, &"drain", WALL.x + v), 1500.0, -500.0, 6.0)
	await _wash(Color(0.05, 0.06, 0.09), 27.4)
	if _over: return
	# years later
	small.hide()
	bowl.hide()
	_place_girl(1130, -1.0)
	night = 0.84
	_shot(WALL, _low(960, 1.16), 1.16, NIGHT)
	_move(_low(900, 1.0), 1.0, 8.5)
	await _until(27.8)
	if _over: return
	_tell("2_4", "So the girl went to ask the Mahua how it ends. It gave her one petal, and no answer.", 6.2)
	await _until(31.2)
	if _over: return
	Sound.play(&"feather", 0.5)
	_show_petal(true, 0.8)
	_petal_free = true
	_drift(Vector2(690, 300), Vector2(975, 800), 3.6)
	await _until(33.2)
	if _over: return
	_girl.set_meta(&"reach", true)
	await _until(36.8)
	if _over: return
	# the petal goes on, and the wall becomes the river
	_tell("2_5", "But the rain that falls on a Mahua runs down to the river.", 4.2)
	_rain()
	_drift(Vector2(975, 800), Vector2(3420, 560), 8.4, 110.0)
	_move(Vector2(3330, 560), 0.92, 7.4)
	_turn(water, &"grown", 0.0, 1.0, 5.6)
	_tween(self, ^"night", 0.45, 5.0)
	await _until(43.2)
	if _over: return
	_tell("2_6", "And a river forgets nothing.", 2.8)
	_turn(water, &"shine", 0.0, 0.8, 3.6)
	Sound.play(&"memory", 0.5)
	await _wash(Color(0.40, 0.72, 0.72), 47.8)
	if _over: return
	_come_to_her(5650.0, 57.4, 0.72)


## Rain on the wall: thin pale streaks, for as long as it is on screen.
func _rain() -> void:
	var p := CPUParticles2D.new()
	var streak := GradientTexture2D.new()
	streak.width = 3
	streak.height = 46
	streak.gradient = Gradient.new()
	streak.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.8)])
	streak.fill_to = Vector2(0, 1)
	p.texture = streak
	p.amount = 300
	p.lifetime = 1.1
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(3400, 40)
	p.position = Vector2(2200, -120)
	p.direction = Vector2(0, 1)
	p.spread = 1.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 1000.0
	p.initial_velocity_max = 1300.0
	p.modulate = Color(0.75, 0.88, 1.0, 0.0)
	wall.add_child(p)
	create_tween().tween_property(p, ^"modulate:a", 0.45, 1.0)


# ------------------------------------------------------------------ Chapter 3: who is telling this, and what comes to eat it

func _bamboo() -> void:
	var water := _paint("river", 0)
	var before := _paint("mural_tree", 0, 1.0, "res://assets/environment/village/")
	before.flip_v = true
	before.position.y = 60.0
	before.modulate.a = 0.0
	var canes := _paint("canes", 2, 0.0)
	var patterns := _paint("patterns", 2, 0.0)
	var moth := _paint("moth", 0)
	moth.centered = true
	moth.hide()
	lamp = Vector4(1100, 560, 1000, 0.62)
	night = 0.90
	Sound.play(&"story_3", 0.95)
	_shot(WALL, Vector2(820, 620), 1.16, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(Vector2(1120, 580), 0.94, 9.4)
	create_tween().tween_property(before, ^"modulate:a", 0.92, 2.6).set_delay(1.4)
	await _until(1.4)
	if _over: return
	_tell("3_0", "The river showed her the tree as it used to be. It could not show her the ending.", 5.4)
	Sound.play(&"memory", 0.45)
	await _until(6.2)
	if _over: return
	_tween(before, ^"modulate:a", 0.0, 2.8)
	await _wash(Color(0.02, 0.03, 0.05), 9.8)
	if _over: return
	# the road, the night they left
	village = (load("res://scenes/village.tscn") as PackedScene).instantiate()
	village.position = VILLAGE
	add_child(village)
	village.afterwards()
	village.nobody_waits()
	village.night(0.86)
	village.girl.hide()
	village.wave(-9000.0)
	_boy = Sprite2D.new()
	_boy.texture = load(ART + "boy.webp")
	_boy.hframes = 5
	_boy.centered = false
	_boy.offset = Vector2(-130, -326)
	_boy.flip_h = true
	_boy.scale = Vector2.ONE * 0.92
	_boy.position = Vector2(4960, 1024)
	_boy.modulate = Color(0.62, 0.66, 0.80)
	_boy.z_index = 1
	village.add_child(_boy)
	village.move_child(_boy, village.get_node(^"After").get_index() + 1)
	_walk = -44.0
	_deer = Sprite2D.new()
	_deer.texture = load("res://assets/environment/chapter1/deer.webp")
	_deer.hframes = 3
	_deer.vframes = 3
	_deer.centered = false
	_deer.offset = Vector2(-180, -272)
	_deer.flip_h = true
	_deer.scale = Vector2.ONE * 1.05
	_deer.position = Vector2(6720, 1016)
	_deer.modulate = Color(0.42, 0.44, 0.56)
	village.add_child(_deer)
	village.move_child(_deer, _boy.get_index())
	_tint = CanvasModulate.new()
	_tint.color = Color(0.80, 0.84, 0.98)
	add_child(_tint)
	_shot(VILLAGE, Vector2(4420, 800), 0.96, NIGHT)
	village.wave(-9000.0)
	_move(Vector2(4520, 850), 1.24, 9.0)
	await _until(10.4)
	if _over: return
	_tell("3_1", "I was a small boy, on the road that night. My mother told me, do not look back.", 6.0)
	await _until(19.0)
	if _over: return
	# he stops, and turns
	_walk = 0.0
	_move(_boy.position + Vector2(30, -150), 2.0, 2.4)
	await _until(20.0)
	if _over: return
	_boy.flip_h = false
	_boy.offset.x = -110.0
	Sound.play(&"rustle_1", 0.25, 0.8)
	_tell("3_2", "I looked back.", 1.4)
	await _wash(Color(0.02, 0.03, 0.05), 23.4)
	if _over: return
	# what he saw: one light, going in under the trees
	village.girl.show()
	village.girl.position.x = 5560.0
	village.girl.light(Color(0.50, 0.46, 0.52), Color(1.0, 0.66, 0.30, 1.0), Color(0.3, 0.36, 0.5, 0.6), Vector2(0.8, -0.2))
	village.walk(64.0)
	_petal_free = true
	_show_petal(true, 0.2)
	_shot(VILLAGE, Vector2(5700, 760), 0.78, NIGHT)
	_move(Vector2(6420, 830), 1.18, 11.0)
	await _until(24.2)
	if _over: return
	_tell("3_3", "I saw one light, going in under the trees. And a deer, standing still, as if it had been waiting for her.", 7.2)
	await _until(31.0)
	if _over: return
	village.walk(0.0)
	await _wash(Color(0.30, 0.42, 0.22), 34.0)
	if _over: return
	_petal_free = false
	_show_petal(false, 0.05)
	_tint.queue_free()
	# the bamboo and its patterns
	lamp = Vector4(4900, 540, 1050, 0.80)
	_tween(self, ^"lamp:x", 5600.0, 13.0)
	night = 0.86
	_shot(WALL, Vector2(4800, 560), 1.08, NIGHT)
	_move(Vector2(5700, 560), 0.98, 14.0)
	_turn(canes, &"grown", 0.0, 1.0, 3.6)
	create_tween().tween_method(func(v: float) -> void: _put(patterns, &"grown", v), 0.0, 1.0, 5.2).set_delay(1.4)
	await _until(35.0)
	if _over: return
	_tell("3_4", "Past the river stands the bamboo, that keeps every pattern it has ever worn.", 5.0)
	await _until(42.6)
	if _over: return
	_tell("3_5", "But a story left unfinished is like a cloth left in the dark.", 4.0)
	_lamp_to(0.38, 5.0)
	_tween(self, ^"night", 1.0, 5.0)
	_turn(patterns, &"eaten", 0.0, 0.52, 6.0)
	moth.show()
	moth.position = Vector2(6900, 120)
	moth.scale = Vector2.ONE * 0.5
	moth.set_meta(&"beat", 1.0)
	_tween(moth, ^"position", Vector2(5650, 470), 6.4)
	_tween(moth, ^"scale:y", 1.02, 6.4)
	Sound.play(&"wings", 0.35, 0.5)
	await _until(45.4)
	if _over: return
	Sound.play(&"wings", 0.4, 0.45)
	await _until(48.8)
	if _over: return
	_tell("3_6", "Sooner or later, something comes to eat it.", 2.8)
	Sound.play(&"wings", 0.5, 0.4)
	_turn(patterns, &"eaten", 0.52, 1.0, 3.4)
	_move(Vector2(5650, 470), 1.62, 4.6)
	await _wash(Color(0.02, 0.03, 0.03), 53.8)
	if _over: return
	_come_to_her(7300.0, 63.4, 0.74)


# ------------------------------------------------------------------ Chapter 4: what she has carried all this way

func _night() -> void:
	var said: Array[Sprite2D] = []
	for i in 3:
		var s := _paint(["wind", "water", "bamboo"][i], 1, 0.0)
		s.position = Vector2(PANEL + 90.0 + 690.0 * i, 230)
		said.append(s)
	var tree := _paint("tree", 0)
	var sketch := _paint("sketch", 0)
	var drawing := _paint("girl", 0)
	_put(tree, &"drain", WALL.x - 900.0)
	sketch.modulate.a = 0.8
	drawing.modulate.a = 0.02
	lamp = Vector4(PANEL + 410.0, 540, 560, 0.0)
	night = 1.0
	Sound.play(&"story_4", 0.95)
	_shot(WALL, Vector2(PANEL + 420.0, 540), 1.28, NIGHT)
	world.page.fade(0.0, 1.6)
	_tell("4_0", "The wind told her. The river told her. The bamboo told her.", 5.2)
	for i in 3:
		await _until([1.2, 3.6, 6.0][i])
		if _over: return
		_turn(said[i], &"grown", 0.0, 1.0, 1.7)
		_turn(said[i], &"shine", 0.0, 1.3, 1.2)
		Sound.play(&"wake", 0.22, 0.9 + 0.12 * i)
		_tween(self, ^"lamp", Vector4(PANEL + 410.0 + 690.0 * i, 540, 560, 0.62), 1.0)
		_tween(self, ^"_look:x", PANEL + 420.0 + 690.0 * i, 2.2)
	await _until(8.8)
	if _over: return
	_move(Vector2(PANEL + 1100.0, 540), 0.90, 6.6)
	_tween(self, ^"lamp", Vector4(PANEL + 1100.0, 540, 1500, 0.55), 2.0)
	await _until(9.6)
	if _over: return
	_tell("4_1", "Each in its own way, they had all said the same thing. Let go.", 5.0)
	await _until(15.0)
	if _over: return
	for i in 3:
		_turn(said[i], &"eaten", 0.0, 1.0, 3.0)
		_sparks(Vector2(PANEL + 410.0 + 690.0 * i, 560))
	Sound.play(&"feather", 0.45)
	await _wash(Color(0.03, 0.04, 0.07), 18.4)
	if _over: return
	# she stands with her back to the wall
	_place_girl(1250, 1.0)
	lamp = Vector4(1300, 760, 560, 0.46)
	_girl.feeling = &"tired"
	_shot(WALL, _low(1270, 1.32), 1.32, NIGHT)
	_move(_low(1250, 1.24), 1.24, 6.0)
	await _until(19.4)
	if _over: return
	_tell("4_2", "She did not want to hear it.", 2.0)
	await _until(24.0)
	if _over: return
	_tell("4_3", "We all thought she was looking for the ending.", 3.2)
	_move(_low(960, 0.98), 0.98, 6.4)
	_tween(self, ^"lamp", Vector4(880, 620, 760, 0.55), 5.0)
	await _until(30.6)
	if _over: return
	# and there it is, on the empty side of the wall
	_tell("4_4", "She already knew it.", 2.2)
	_girl_way = -1.0
	_girl.feeling = &"wonder"
	_move(_low(1420, 1.03), 1.03, 4.6)
	_tween(self, ^"lamp", Vector4(1450, 720, 620, 0.62), 3.4)
	_tween(drawing, ^"modulate:a", 1.0, 2.6)
	_turn(drawing, &"shine", 0.0, 2.4, 3.6)
	Sound.play(&"memory", 0.35, 0.8)
	await _wash(Color(0.02, 0.02, 0.03), 37.0)
	if _over: return
	# the last night
	_girl.hide()
	drawing.modulate.a = 0.03
	_put(drawing, &"shine", 0.0)
	_put(tree, &"drain", 1e7)
	_put_lamp(985, 1.0)
	lamp.z = 560.0
	var old := _someone("grandmother_leans", 672, 2, 0.6)
	var small := _someone("little_girl", 830, 2, 0.5, true)
	_shot(WALL, _low(860, 1.10), 1.10, NIGHT)
	_move(_low(760, 1.70), 1.70, 15.0)
	await _until(38.2)
	if _over: return
	_tell("4_5", "On the last night, beside the last lamp, her grandmother had whispered it in her ear.", 5.8)
	await _until(46.6)
	if _over: return
	_tell("4_6", "She had never told a soul.", 2.4)
	await _until(51.4)
	if _over: return
	_tell("4_7", "Because when a story ends, the one who told it is gone.", 4.6)
	await _until(54.8)
	if _over: return
	# the lamp burns down, and she is alone
	_tween(old, ^"modulate:a", 0.0, 2.2)
	_lamp_to(0.10, 2.8)
	_tween(_lamp_art, ^"modulate", Color(0.3, 0.26, 0.26), 2.6)
	Sound.play(&"rustle_2", 0.2, 0.5)
	await _until(57.4)
	if _over: return
	_lamp_to(0.0, 1.2)
	_tween(small, ^"modulate:a", 0.0, 1.4)
	await _wash(Color(0.01, 0.015, 0.03), 59.8)
	if _over: return
	_come_to_her(4300.0, 68.6, 0.80)


## A picture lets go of its colours: they rise as light.
func _sparks(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = world.dot
	p.material = _light.material
	p.amount = 90
	p.lifetime = 2.8
	p.one_shot = true
	p.explosiveness = 0.35
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(230, 190)
	p.gravity = Vector2(26, -70)
	p.initial_velocity_max = 30.0
	p.spread = 180.0
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.16
	p.color = Color(1.7, 1.2, 0.6, 0.9)
	p.position = at
	wall.add_child(p)
	p.emitting = true


# ------------------------------------------------------------------ every frame

func frame(delta: float) -> void:
	_time += delta
	world.page.hint = &""
	world._picture(delta)
	var flicker := 1.0 + 0.045 * sin(_time * 7.0) + 0.03 * sin(_time * 13.0 + 1.0)
	if set_at == WALL and _away:
		var l := Vector4(WALL.x + lamp.x, WALL.y + lamp.y, lamp.z, lamp.w * flicker)
		for s in _lit:
			_put(s, &"lamp", l)
			_put(s, &"night", night)
		for s in _moving: s.frame = int(_time * float(s.get_meta(&"beat")) + s.position.x * 0.01) % s.hframes
		if _girl != null:
			var by := clampf(lamp.w * 1.1 * exp(-pow(((_girl.get_parent() as Node2D).position.x - lamp.x) / lamp.z, 2.0) * 1.9) + (1.0 - night) * 0.8 + _light.modulate.a * 0.3, 0.16, 1.0)
			_girl.modulate = Color(by, by, by * 1.04)
			_girl.advance(delta, Vector2.ZERO, true, _girl_way, 0.0, &"interact" if _girl.has_meta(&"reach") else &"")
		for s in wall.get_children(): if s is Sprite2D and s.has_meta(&"beat") and (s as Sprite2D).centered: (s as Sprite2D).scale.x = (s as Sprite2D).scale.y * (0.62 + 0.38 * absf(cos(_time * 3.4)))
	if set_at == VILLAGE and _away:
		if _walk != 0.0:
			_boy.position.x += _walk * delta
			_boy.frame = int(_time * 3.8) % 4
		else: _boy.frame = 4
		if _petal_free: _petal_at(VILLAGE + village.girl.position + Vector2(78.0, -150.0 + 10.0 * sin(_time * 2.0)))
	if _follow: _look = _look.lerp(_petal.position + Vector2(-170, 40), 1.0 - exp(-4.0 * delta))
	var camera: Camera2D = world.camera
	camera.zoom = Vector2.ONE * 1.25 * _zoom * world.closer()
	world.focus = _look
	if _away:
		camera.position = set_at + _look
		if village != null and set_at == VILLAGE: village.look(_look)
	else:
		var half := get_viewport_rect().size * 0.5 / camera.zoom
		camera.position = Vector2(clampf(_look.x, half.x, world.width - half.x), clampf(_look.y, world.ceiling + half.y, world.floor_line - half.y))
	world._shake = move_toward(world._shake, 0.0, world._shake_fade * delta)
	camera.offset = Vector2(sin(_time * 71.0), sin(_time * 93.0)) * world._shake
	Sound.night = 1.0 if _away else 0.0
	Sound.bed(&"forest", 0.16 if _away else 0.45)
	world._follow_air()
	world.update_air()


func _finish() -> void:
	_reveal()
	Sound.night = 0.0
	for n: String in ["Foes", "PaleMoth", "Choked"]:
		var foe := world.get_node_or_null(n) as Node
		if foe != null: foe.process_mode = Node.PROCESS_MODE_INHERIT
	if village != null:
		village.wave(1e6)
		village.night(0.0)
	_hand_over()
