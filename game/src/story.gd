extends "res://src/wall_set.gd"
## The story between the chapters (docs/STORY.md). Each scene starts where the last chapter ended and shows something new; then the petal,
## which is already with her, goes a little way ahead into the chapter and waits. What it is, is never said. Clues only.

const VILLAGE := Vector2(40000, 0)
const MORNING := {near = Color("ffd68c"), away = Color("7d7a4a"), shade = Color(0.86, 0.80, 0.70), sun = Vector2(0.74, 0.20), zoom = 1.0, lift = 0.0}
const CARD := {"lamps": ["The Lamp Road", "So that no one had to come home in the dark"], "ridge": ["The Ridge of Winds", "There is nothing up here to hold on to"], "chapter2": ["The River's Memory", "Chapter Two"], "chapter3": ["The Bamboo Realm", "Chapter Three"], "chapter4": ["The Spirit Woods", "Chapter Four"], "chapter5": ["The Lost Patterns", "Chapter Five"], "chapter6": ["The Heart of the Mahua", "Chapter Six"]}
const MURAL := "res://assets/environment/village/"

var ending := false                      # after the last chapter
var _hidden: Array[Node] = []
var _petal_free := false                 # beside the girl of the village
var _boy: Sprite2D
var _walk := 0.0                         # speed of the boy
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
	if ending:
		_ending()
		return
	match world.key:
		"chapter2": _river()
		"chapter3": _bamboo()
		"chapter4": _night()
		"chapter5": _smaller()
		"chapter6": _why()
		"lamps": _lamps()
		"ridge": _ridge()


func waking() -> float: return _petal.position.x if not _away and _trail.emitting else -1e6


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


## The end of every scene: the chapter, the girl, and the light beside her. It goes ahead, waits, calls her on. knocks: how strong it still is.
func _lead_on(knocks := 3, power := 1.0) -> void:
	var her: Vector2 = world.traveller.position
	var from := _time
	_petal_free = false
	_by_petal = false
	_follow = false
	_shot(Vector2.ZERO, her + Vector2(150, -190), 1.12)
	_move(her + Vector2(250, -200), 0.98, 6.0)
	_petal_home = her + Vector2(84, -150)
	_petal_size = lerpf(0.5, 0.9, power)
	_show_petal(true, 0.4)
	_petal.modulate.a = 0.0
	_tween(_petal, ^"modulate:a", power, 0.5)
	_tween(_light, ^"modulate:a", 0.8 * power, 0.5)
	await _until(from + 1.0)
	if _over: return
	_tween(self, ^"_petal_home", her + Vector2(450, -225), 1.9)
	await _until(from + 3.2)
	if _over: return
	_knock(null, knocks)
	_title()
	await _until(from + 5.2)
	if _over: return
	_tween(self, ^"_petal_home", her + Vector2(1050, -330), 2.4)
	_show_petal(false, 2.0)
	await _until(from + 7.0)
	if _over: return
	_finish()


func _title() -> void: if not ending: world.page.title(CARD[world.key][0], CARD[world.key][1])


# ------------------------------------------------------------------ Chapter 2: the river remembers someone

func _river() -> void:
	var tree := _paint("mural_tree", 0, 1.0, MURAL)
	_put(tree, &"drain", WALL.x - 900.0)
	var water := _paint("river", 1, 0.0)
	_put(water, &"soft", 0.16)
	var further := _paint("river", 2)
	further.flip_h = true                                       # its left edge meets the right edge of the first
	further.modulate.a = 0.0
	# in the water, upside down: the tree as it was, and a young woman painting. Her red and white are the old woman's
	var then_tree := _paint("mural_tree", 2, 1.0, MURAL)
	then_tree.flip_v = true
	then_tree.position.y = 60.0
	then_tree.modulate.a = 0.0
	var young := _someone("young", PANEL * 2.0 + 610.0, 3, 1.4)
	young.flip_v = true
	young.offset.y = -14.0
	young.position.y = 205.0
	young.modulate.a = 0.0
	_place_girl(780, 1.0)
	lamp = Vector4(960, 620, 700, 0.42)
	night = 0.86
	Sound.play(&"story_2", 0.62)
	_petal_home = WALL + Vector2(905, 780)
	_show_petal(true, 0.6)
	_shot(WALL, _low(900, 1.30), 1.30, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(_low(960, 1.02), 1.02, 9.0)
	await _until(1.6)
	if _over: return
	_girl.feeling = &"wonder"
	_tell("2_7", "The girl asked the tree what was wrong. But the tree had no answer.", 5.4)
	await _until(3.0)
	if _over: return
	_girl.set_meta(&"reach", true)
	await _until(8.2)
	if _over: return
	_girl.remove_meta(&"reach")
	# it is not here that she should look
	_knock()
	await _until(9.6)
	if _over: return
	_tell("2_5", "But the rain that falls on a Mahua runs down to the river.", 4.2)
	_rain()
	_tween(self, ^"_petal_home", WALL + Vector2(3420, 560), 8.4)
	_move(Vector2(3330, 560), 0.92, 7.8)
	_turn(water, &"grown", 0.0, 1.0, 5.6)
	create_tween().tween_property(further, ^"modulate:a", 1.0, 1.6).set_delay(5.4)
	_tween(self, ^"night", 0.45, 5.0)
	await _until(16.6)
	if _over: return
	_tell("2_6", "And a river forgets nothing.", 2.8)
	_turn(water, &"shine", 0.0, 0.5, 3.6)
	await _until(20.0)
	if _over: return
	_move(Vector2(PANEL * 2.0 + 900.0, 520), 0.98, 5.4)
	_tween(self, ^"_petal_home", WALL + Vector2(PANEL * 2.0 + 830.0, 730), 5.6)
	lamp = Vector4(PANEL * 2.0 + 860.0, 560, 1100, 0.0)
	_lamp_to(0.55, 3.0)
	Sound.play(&"memory", 0.5)
	_tween(then_tree, ^"modulate:a", 0.92, 3.6)
	_tween(young, ^"modulate:a", 0.95, 4.2)
	await _until(24.6)
	if _over: return
	_tell("2_8", "It still held the old woman, from when she was young.", 4.0)
	await _until(28.6)
	if _over: return
	# the petal knocks; and she, in the water, in the same way
	Sound.play(&"hum", 0.5)
	_knock()
	await _until(30.4)
	if _over: return
	_knock(young, 3, 0.40)
	await _until(33.0)
	if _over: return
	# the picture wants to go on. The petal does not
	_move(Vector2(PANEL * 2.0 + 1500.0, 540), 0.98, 5.0)
	await _until(35.4)
	if _over: return
	_tween(self, ^"_petal_home", WALL + Vector2(PANEL * 2.0 + 1700.0, 600), 2.6)
	await _wash(Color(0.40, 0.72, 0.72), 38.0)
	if _over: return
	_lead_on()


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


# ------------------------------------------------------------------ Chapter 3: who is telling this, and what he saw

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
	Sound.play(&"story_3", 0.62)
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
	await _until(31.6)
	if _over: return
	# she stops, and turns to the light. It dips: two quick, one after a breath. He was too far off to hear anything
	village.walk(0.0)
	await _until(32.9)
	if _over: return
	_tell("3_7", "And she was talking to someone.", 3.0)
	_knock(null, 3, 0.0)
	await _wash(Color(0.30, 0.42, 0.22), 38.4)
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
	await _until(39.4)
	if _over: return
	_tell("3_4", "Past the river stands the bamboo, that keeps every pattern it has ever worn.", 5.0)
	await _until(47.0)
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
	await _until(49.8)
	if _over: return
	Sound.play(&"wings", 0.4, 0.45)
	await _until(53.2)
	if _over: return
	_tell("3_6", "Sooner or later, something comes to eat it.", 2.8)
	Sound.play(&"wings", 0.5, 0.4)
	_turn(patterns, &"eaten", 0.52, 1.0, 3.4)
	_move(Vector2(5650, 470), 1.62, 4.6)
	await _wash(Color(0.02, 0.03, 0.03), 58.2)
	if _over: return
	_lead_on()


# ------------------------------------------------------------------ Chapter 4: someone hums in the dark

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
	sketch.modulate.a = 0.0
	drawing.modulate.a = 0.0
	lamp = Vector4(PANEL + 410.0, 540, 560, 0.0)
	night = 1.0
	Sound.play(&"story_4", 0.62)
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
	# home, as it is now: she sits it out with her back to the wall, and the petal is the only light there is
	_place_girl(1130, 1.0)
	_girl.feeling = &"tired"
	_by_petal = true
	_petal_home = WALL + Vector2(1235, 800)
	_show_petal(true, 0.8)
	_shot(WALL, _low(1190, 1.36), 1.36, NIGHT)
	_move(_low(1170, 1.26), 1.26, 7.0)
	await _until(19.4)
	if _over: return
	_tell("4_2", "She did not want to hear it.", 2.0)
	await _until(23.6)
	if _over: return
	Sound.play(&"hum", 0.62)
	_girl.feeling = &"wonder"
	await _until(27.6)
	if _over: return
	_tell("4_8", "In the dark, someone was humming.", 3.2)
	await _until(32.4)
	if _over: return
	_tell("4_9", "She knew the tune.", 2.2)
	# it goes along the empty corner, close to the wall. Where its light falls there are lines, very faint
	_tween(sketch, ^"modulate:a", 0.55, 2.0)
	_tween(drawing, ^"modulate:a", 0.75, 4.0)
	_tween(self, ^"_petal_home", WALL + Vector2(1470, 640), 3.0)
	_move(_low(1400, 1.04), 1.04, 4.4)
	await _until(36.2)
	if _over: return
	_tween(self, ^"_petal_home", WALL + Vector2(1640, 560), 2.4)
	Sound.play(&"memory", 0.35, 0.8)
	await _until(38.8)
	if _over: return
	_tell("4_10", "And the empty corner had never been empty.", 3.8)
	_tween(self, ^"_petal_home", WALL + Vector2(1500, 610), 2.4)
	_turn(drawing, &"shine", 0.0, 0.8, 2.6)
	await _until(43.0)
	if _over: return
	_knock()
	await _wash(Color(0.01, 0.015, 0.03), 46.0)
	if _over: return
	_lead_on()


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


# ------------------------------------------------------------------ Chapter 5: smaller

func _smaller() -> void:
	_place_girl(-1500, 1.0)
	_girl.feeling = &"tired"
	night = 0.52
	lamp = Vector4(-1400, 700, 600, 0.0)
	Sound.play(&"story_5", 0.62)
	_petal_home = WALL + Vector2(-1392, 760)
	_shot(WALL, _low(-1420, 1.30), 1.30, NIGHT)
	_tween(_petal, ^"modulate:a", 0.75, 0.8)
	_tween(_light, ^"modulate:a", 0.40, 0.8)
	world.page.fade(0.0, 2.0)
	_move(_low(-1430, 1.62), 1.62, 13.0)
	await _until(1.8)
	if _over: return
	_tell("5_0", "By morning, the light was smaller.", 3.4)
	_tween(self, ^"_petal_home", WALL + Vector2(-1378, 850), 5.0)
	_tween(_petal, ^"modulate:a", 0.5, 4.0)
	_tween(_light, ^"modulate:a", 0.2, 4.0)
	_tween(self, ^"_petal_size", 0.55, 4.0)
	await _until(6.6)
	if _over: return
	# two quick, and then the breath, and then nothing
	_knock(null, 2)
	await _until(9.2)
	if _over: return
	_girl.set_meta(&"reach", true)
	_tell("5_1", "So she held it tighter.", 2.4)
	_tween(_petal, ^"modulate:a", 0.0, 1.6)
	_tween(_light, ^"modulate:a", 0.0, 2.6)
	await _wash(Color(0.02, 0.03, 0.04), 14.0)
	if _over: return
	_lead_on(2, 0.55)


# ------------------------------------------------------------------ Chapter 6: why she stopped

func _why() -> void:
	var tree := _paint("tree", 0)
	_paint("sketch", 0).modulate.a = 0.6
	_paint("girl", 0)
	_put(tree, &"drain", WALL.x - 900.0)
	_place_girl(1260, 1.0)
	_put_lamp(1015, 0.0)
	_lamp_art.modulate.a = 0.0
	lamp = Vector4(1340, 720, 520, 0.42)
	var old := _someone("grandmother", 860, 3, 1.4)
	old.modulate.a = 0.0
	night = 0.90
	Sound.play(&"story_6", 0.62)
	_shot(WALL, _low(1440, 1.18), 1.18, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(_low(1400, 1.08), 1.08, 6.0)
	await _until(1.8)
	if _over: return
	_tell("6_0", "Now she knew why the old woman always stopped.", 4.2)
	await _until(6.6)
	if _over: return
	# as it used to be, every evening
	_girl_way = -1.0
	_move(_low(1080, 1.08), 1.08, 4.4)
	_tween(self, ^"lamp", Vector4(985, 800, 620, 0.85), 2.4)
	_tween(_lamp_art, ^"modulate:a", 1.0, 1.6)
	_tween(old, ^"modulate:a", 1.0, 2.2)
	await _until(9.4)
	if _over: return
	_knock(old, 3, 0.5)
	await _until(11.6)
	if _over: return
	_tell("4_7", "Because when a story ends, the one who told it is gone.", 4.6)
	await _until(15.0)
	if _over: return
	_tween(old, ^"modulate:a", 0.0, 2.4)
	_lamp_to(0.12, 2.6)
	_tween(_lamp_art, ^"modulate", Color(0.3, 0.26, 0.26, 1.0), 2.4)
	await _wash(Color(0.01, 0.015, 0.03), 19.6)
	if _over: return
	_lead_on(2, 0.4)


# ------------------------------------------------------------------ The Lamp Road: who lit it

## Someone of long ago, standing in the place itself: she is there and not there.
func _remembered(piece: String, at: Vector2, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ART + piece + ".webp")
	s.hframes = 3
	s.centered = false
	s.offset = Vector2(-110, -326)
	s.position = at
	s.scale = Vector2.ONE * size
	s.modulate = Color(1.25, 1.05, 0.82, 0.0)
	world.add_child(s)
	world.move_child(s, world.traveller.get_index())
	_ghosts.append(s)
	return s


func _lamps() -> void:
	var tree := _paint("mural_tree", 0, 1.0, MURAL)
	_put(tree, &"drain", WALL.x - 900.0)
	_place_girl(780, 1.0)
	lamp = Vector4(960, 620, 700, 0.30)
	night = 0.90
	Sound.play(&"story_l", 0.62)
	_petal_home = WALL + Vector2(900, 790)
	_show_petal(true, 0.6)
	_shot(WALL, _low(940, 0.98), 0.98, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(_low(900, 1.34), 1.34, 11.0)
	_girl.feeling = &"wonder"
	await _until(1.4)
	if _over: return
	_tell("l_0", "The tree had woken for one breath. Then it slept again.", 5.0)
	_turn(tree, &"shine", 0.0, 0.8, 1.9)
	_lamp_to(0.72, 1.9)
	await _until(4.3)
	if _over: return
	_turn(tree, &"shine", 0.8, 0.0, 2.6)
	_lamp_to(0.20, 2.8)
	_girl.feeling = &"tired"
	await _until(8.0)
	if _over: return
	_tell("l_1", "Perhaps it is only the dark, the girl thought.", 3.4)
	await _wash(Color(0.02, 0.025, 0.05), 12.8)
	if _over: return
	# the road, as it was: every lamp burning, and the one who lit them
	_show_petal(false, 0.05)
	var her: Vector2 = world._posts[0].node.position
	var old := _remembered("grandmother", Vector2(her.x - 150.0, her.y - 2.0), 0.94)
	_moving.append(old)
	old.set_meta(&"beat", 0.0)
	var all: Array = world._road + world._posts.slice(1)
	_shot(Vector2.ZERO, Vector2(900, 620), 0.74)
	_move(Vector2(1720, 420), 0.86, 9.6)
	for p: Dictionary in all: p["on"] = p.node.position.x < 700.0
	await _until(13.4)
	if _over: return
	_tell("l_2", "There used to be a road of lamps, from the village to the tree.", 4.4)
	for i in 5:
		await _until(13.6 + 0.62 * i)
		if _over: return
		for p: Dictionary in all: if p.node.position.x < 1100.0 + 900.0 * i: p["on"] = true
		Sound.play(&"post_light", 0.34, 1.1 + 0.04 * i)
	_tween(old, ^"modulate:a", 0.92, 2.2)
	await _until(18.6)
	if _over: return
	_tell("l_3", "The old woman lit them, every evening, so that no one had to come home in the dark.", 5.6)
	await _until(20.0)
	if _over: return
	old.frame = 1                                              # her hand goes up
	await _until(20.7)
	if _over: return
	world._posts[0]["on"] = true
	Sound.play(&"post_light", 0.7)
	await _until(22.4)
	if _over: return
	old.frame = 2
	_move(Vector2(2500, 380), 0.62, 6.0)
	await _until(24.8)
	if _over: return
	# and then they go out: the furthest first, and she with them
	_tell("l_4", "One by one, they had gone out. And no one went to look.", 5.0)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.node.position.x > b.node.position.x)
	_tween(old, ^"modulate:a", 0.0, 3.6)
	_move(Vector2(980, 640), 0.92, 6.6)
	for i in all.size():
		await _until(25.0 + 4.6 * i / all.size())
		if _over: return
		all[i]["on"] = false
		if i % 3 == 0: Sound.play(&"lid_close", 0.16, 0.8)
	world._posts[0]["on"] = false
	await _until(32.4)
	if _over: return
	_lead_on(3, 0.8)


# ------------------------------------------------------------------ The Ridge of Winds: someone danced here once

var _ghosts: Array[Node] = []            # who is only remembered: gone when the scene is over, however it ends
var _cloth: Line2D
var _cloth_edge: Line2D
var _cloth_from := Vector2.ZERO
var _cloth_wild := 1.0
var _dancer: Sprite2D


func _ridge() -> void:
	Sound.play(&"story_r", 0.62)
	for s: Node2D in world.get_node(^"Screens").get_children(): s.world = world
	_shot(Vector2.ZERO, Vector2(560, 700), 0.94)
	world.page.fade(0.0, 2.2)
	_move(Vector2(2300, -40), 0.60, 11.0)
	await _until(1.6)
	if _over: return
	_tell("r_0", "Above the bamboo, the forest ends. There is only grass up there, and the wind.", 7.2)
	await _until(5.0)
	if _over: return
	Sound.play(&"gust", 0.4)
	await _until(9.4)
	if _over: return
	# long ago, and only for a moment
	_dancer = _remembered("young", Vector2(1930, 206), 0.96)
	_cloth_edge = Line2D.new()
	_cloth = Line2D.new()
	for l: Line2D in [_cloth_edge, _cloth]:
		l.width = 40.0 if l == _cloth_edge else 31.0
		l.default_color = Color(0.98, 0.90, 0.74, 0.0) if l == _cloth_edge else Color(0.80, 0.16, 0.10, 0.0)
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		var c := Curve.new()
		c.add_point(Vector2(0, 0.55))
		c.add_point(Vector2(0.35, 1.0))
		c.add_point(Vector2(1, 0.75))
		l.width_curve = c
		world.add_child(l)
		world.move_child(l, _dancer.get_index())
		_ghosts.append(l)
		_tween(l, ^"default_color:a", 0.95, 2.4)
	_tween(_dancer, ^"modulate:a", 0.95, 2.4)
	_move(Vector2(2010, 40), 1.06, 5.4)
	await _until(11.0)
	if _over: return
	_tell("r_1", "They say the old woman danced on that ridge once, long before she was old.", 5.0)
	Sound.play(&"memory", 0.35, 0.9)
	await _until(16.4)
	if _over: return
	_tell("r_2", "In a red cloth, that the wind could not get enough of.", 4.0)
	_tween(self, ^"_cloth_wild", 2.3, 2.6)
	_move(Vector2(2120, -10), 0.86, 5.0)
	Sound.play(&"gust", 0.5, 1.1)
	await _until(20.6)
	if _over: return
	# she is gone, and the cloth goes on with the wind
	_tween(_dancer, ^"modulate:a", 0.0, 1.2)
	_tween(self, ^"_cloth_from", Vector2(3300, -420), 2.4)
	for l: Line2D in [_cloth_edge, _cloth]: _tween(l, ^"default_color:a", 0.0, 2.2)
	await _wash(Color(1.0, 0.90, 0.66), 22.8)
	if _over: return
	_cloth.queue_free()
	_cloth_edge.queue_free()
	_cloth = null
	Sound.play(&"gust", 0.6)
	_lead_on()
	await _until(23.6)
	if not _over: _tell("r_3", "It knew the red at once.", 2.6)


## The dancer turns, and the cloth from her raised hand lies on the wind.
func _dance(_delta: float) -> void:
	var turn := int(_time / 1.35) % 2 == 0
	_dancer.flip_h = turn
	_dancer.offset.x = -130.0 if turn else -110.0
	_dancer.frame = 1 if fmod(_time, 1.35) > 0.35 else 0
	_dancer.position.y = 206.0 - 9.0 * absf(sin(_time * TAU / 1.35))
	_dancer.rotation = 0.05 * sin(_time * TAU / 2.7)
	if _dancer.modulate.a > 0.5 and _time < 20.6: _cloth_from = _dancer.position + Vector2(-74.0 if turn else 66.0, -206.0)
	var points := PackedVector2Array()
	for i in 22:
		var u := i / 21.0
		points.append(_cloth_from + Vector2(u * 330.0 * (0.8 + 0.2 * _cloth_wild), u * (60.0 - 50.0 * _cloth_wild) + sin(_time * 5.2 - u * 7.0) * 44.0 * u * _cloth_wild + sin(_time * 8.3 - u * 13.0) * 13.0 * u))
	_cloth.points = points
	_cloth_edge.points = points


# ------------------------------------------------------------------ after the last chapter

func _ending() -> void:
	village = (load("res://scenes/village.tscn") as PackedScene).instantiate()
	village.position = VILLAGE
	add_child(village)
	village.girl.hide()
	_paint("tree", 0)
	_paint("tree_rest", 0)
	var chalk := _paint("girl", 0)
	var painted := _paint("girl_painted", 0, 0.0)
	var bowl := _bowl_at(1300)
	_place_girl(1395, 1.0)
	lamp.w = 0.0
	night = 0.06
	Sound.play(&"story_7", 0.72)
	_shot(VILLAGE, Vector2(4700, 800), 0.92, MORNING)
	world.page.fade(0.0, 2.4)
	_tween(self, ^"_look:x", 3500.0, 9.0)
	await _until(2.4)
	if _over: return
	_tell("6_1", "The families came home.", 2.6)
	await _wash(Color(1.0, 0.88, 0.62), 9.0)
	if _over: return
	# the corner
	_shot(WALL, _low(1500, 1.24), 1.24, MORNING)
	_move(_low(1180, 0.92), 0.92, 11.0)
	_girl.set_meta(&"reach", true)
	_turn(painted, &"grown", 0.62, 1.0, 5.4)
	await _until(10.6)
	if _over: return
	_tell("6_2", "And the last corner was painted.", 3.4)
	await _until(15.4)
	if _over: return
	chalk.modulate.a = 0.5
	_girl.remove_meta(&"reach")
	_knock(bowl, 3, 0.55)                                     # it is her hand now
	await _wash(Color(1.0, 0.86, 0.56), 20.4)
	if _over: return
	# years later: the one who tells it
	_shot(VILLAGE, Vector2(3520, 860), 1.18, MORNING)
	_move(Vector2(3420, 880), 1.46, 9.0)
	await _until(21.8)
	if _over: return
	_tell("6_3", "I was a small boy, then. I have told it every spring since.", 5.0)
	await _until(29.0)
	if _over: return
	world.page.fade(1.0, 2.2)
	await _until(32.0)
	if _over: return
	_tell("6_4", "And now you tell it.", 2.6)
	await _until(36.4)
	if _over: return
	_knock(null, 3, 0.45)
	await _until(38.6)
	if _over: return
	world.page.title("The Last Mahua Tree", "It blooms.")
	await _until(44.0)
	if _over: return
	_finish()


# ------------------------------------------------------------------ every frame

func frame(delta: float) -> void:
	_time += delta
	world.page.hint = &""
	world._picture(delta)
	if _cloth != null: _dance(delta)
	if _petal_free: _petal_at(VILLAGE + village.girl.position + Vector2(78.0, -150.0 + 10.0 * sin(_time * 2.0)))
	elif _petal_home != Vector2.ZERO: _petal_at(_petal_home + Vector2(sin(_time * 1.3) * 12.0, sin(_time * 2.1) * 9.0))
	if set_at == WALL and _away: _light_wall(delta)
	if set_at == VILLAGE and _away and _boy != null:
		if _walk != 0.0:
			_boy.position.x += _walk * delta
			_boy.frame = int(_time * 3.8) % 4
		else: _boy.frame = 4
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
	Sound.night = 1.0 if _away and not ending else 0.0
	Sound.bed(&"forest", 0.16 if _away else 0.45)
	world._follow_air()
	world.update_air()


func _skip() -> void:
	if not ending: return super()
	_over = true
	world.page.quiet()
	Sound.hush()
	_finish()


func _finish() -> void:
	_reveal()
	_cloth = null
	for g in _ghosts: if is_instance_valid(g): g.queue_free()
	if world.key == "lamps": for p: Dictionary in world._road + world._posts: p["on"] = false
	Sound.night = 0.0
	for n: String in ["Foes", "PaleMoth", "Choked"]:
		var foe := world.get_node_or_null(n) as Node
		if foe != null: foe.process_mode = Node.PROCESS_MODE_INHERIT
	if village != null:
		village.wave(1e6)
		village.night(0.0)
	if ending:
		_over = true
		Sound.music_away(3.0)
		await world.page.fade(1.0, 1.2)
		return Journey.title()
	_hand_over()
