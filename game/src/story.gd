extends "res://src/wall_set.gd"
## The story between the chapters (docs/STORY.md). Each scene starts where the last chapter ended and shows something new; then the petal,
## which is already with her, goes a little way ahead into the chapter and waits. What it is, is never said. Clues only.

const VILLAGE := Vector2(40000, 0)
const MORNING := {near = Color("ffd68c"), away = Color("7d7a4a"), shade = Color(0.86, 0.80, 0.70), sun = Vector2(0.74, 0.20), zoom = 1.0, lift = 0.0}
const CARD := {"well": ["The Stepped Well", "What was, is still under what is"], "lamps": ["The Lamp Road", "So that no one had to come home in the dark"], "nest": ["The Hornbill Tree", "Somebody fell out of the sky"], "deep": ["The Hidden Sky", "What is under the forest?"], "ridge": ["The Ridge of Winds", "There is nothing up here to hold on to"], "chapter2": ["The River's Memory", "Chapter Two"], "chapter3": ["The Bamboo Realm", "Chapter Three"], "chapter4": ["The Spirit Woods", "Chapter Four"], "chapter5": ["The Lost Patterns", "Chapter Five"], "chapter6": ["The Heart of the Mahua", "Chapter Six"]}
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
		"well": _well()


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


func _title() -> void:
	if ending: return
	world.page.title(CARD[world.key][0], CARD[world.key][1])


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
	_deer.hframes = 5
	_deer.vframes = 5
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
	Sound.play(&"wings", 0.24, 0.5)
	await _until(49.8)
	if _over: return
	Sound.play(&"wings", 0.27, 0.45)
	await _until(53.2)
	if _over: return
	_tell("3_6", "Sooner or later, something comes to eat it.", 2.8)
	Sound.play(&"wings", 0.32, 0.4)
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
	Sound.play(&"hum", 0.54)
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
	_move(Vector2(-1430, 800), 1.62, 13.0)                       # near her face, all of it: a wide telephone cut her hair off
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
	var chalk := _paint("girl", 0)
	_put(tree, &"drain", WALL.x - 900.0)
	# the bud she has just seen in the water: here it is painted, and shut
	var bud := _paint("bud", 0)
	bud.scale = Vector2.ONE * 0.86
	bud.position = Vector2(1350 - 86, 392 - 203)
	_put_lamp(1000, 0.0)
	_lamp_art.modulate.a = 0.0
	lamp = Vector4(1350, 300, 330, 0.95)
	night = 0.98
	var old := _someone("grandmother", 1130, 3, 1.4)
	var child := _someone("little_girl", 800, 2, 0.8)
	var boy := _someone("boy", 640, 5, 0.0)
	boy.frame = 4
	_moving.erase(boy)
	for s: Sprite2D in [old, child, boy]: s.modulate.a = 0.0
	Sound.play(&"story_6", 0.62)
	_shot(WALL, Vector2(1352, 330), 2.3, NIGHT)
	world.page.fade(0.0, 1.8)
	_turn(bud, &"shine", 0.0, 0.7, 1.8)
	await _until(2.4)
	if _over: return
	# as it used to be, every spring: the lamp, the children, and she, painting up to the last corner
	_turn(bud, &"shine", 0.7, 0.0, 2.6)
	_move(_low(1050, 1.06), 1.06, 3.6)
	_tween(self, ^"lamp", Vector4(1040, 790, 780, 0.88), 2.8)
	_tween(_lamp_art, ^"modulate:a", 1.0, 1.6)
	for s: Sprite2D in [old, child, boy]: _tween(s, ^"modulate:a", 1.0, 2.0)
	await _until(3.6)
	if _over: return
	_tell("11", "Every spring, the old woman told its story. And every spring, she stopped before the end.", 5.8)
	await _until(8.0)
	if _over: return
	_knock(old, 3, 0.5)                                          # and she lays the brush down
	await _until(9.8)
	if _over: return
	_tween(old, ^"modulate:a", 0.0, 2.2)
	_tween(boy, ^"modulate:a", 0.0, 1.8)
	_lamp_to(0.26, 2.4)
	_tween(_lamp_art, ^"modulate", Color(0.3, 0.26, 0.26, 1.0), 2.2)
	await _until(11.6)
	if _over: return
	# the child who sat there, and the girl who stands there now
	_place_girl(800, 1.0)
	_girl.feeling = &"wonder"
	var here := _girl.get_parent() as Node2D
	here.modulate.a = 0.0
	_tween(here, ^"modulate:a", 1.0, 1.6)
	_tween(child, ^"modulate:a", 0.0, 1.4)
	_petal_home = WALL + Vector2(900, 800)
	_petal_size = 0.7
	_show_petal(true, 1.6)
	await _until(13.4)
	if _over: return
	_move(Vector2(1170, 565), 0.94, 4.4)
	_tween(self, ^"_petal_home", WALL + Vector2(1290, 330), 3.6)
	_tween(self, ^"lamp", Vector4(1330, 420, 560, 0.62), 3.4)
	_tell("w_4", "Now she knew why.", 2.6)
	_turn(chalk, &"shine", 0.0, 0.7, 3.0)
	await _until(17.2)
	if _over: return
	# the petal beside the bud. The one brightens, and the other pales
	_turn(bud, &"shine", 0.0, 0.9, 3.0)
	_tween(_petal, ^"modulate:a", 0.45, 3.6)
	_tween(_light, ^"modulate:a", 0.22, 3.6)
	_tween(self, ^"_petal_size", 0.5, 3.6)
	_tell("4_7", "Because when a story ends, the one who told it is gone.", 4.6)
	await _until(21.6)
	if _over: return
	_tween(self, ^"_petal_home", WALL + Vector2(900, 810), 2.4)
	await _wash(Color(0.01, 0.015, 0.03), 24.4)
	if _over: return
	_lead_on(2, 0.4)


# ------------------------------------------------------------------ The Stepped Well: one jar

var _young: Sprite2D                     # a young woman with a jar on her head
var _stair := 0.0                        # 0..8 down the left side, 9..17 up the right; from 20 on, into the forest


func _villager(piece: String, x: float, k: int, frames: int, beat: float, tall := 0.52) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/village/" + piece + ".webp")
	s.hframes = frames
	s.centered = false
	s.offset = Vector2(-110, -326)
	s.flip_h = x > PANEL + 1100.0
	if s.flip_h: s.offset.x = -(s.texture.get_width() / float(frames) - 110.0)
	s.position = Vector2(x, 262.0 + 88.0 * k)
	s.scale = Vector2.ONE * tall
	s.set_meta(&"beat", beat)
	wall.add_child(s)
	_lamplit(s)
	_moving.append(s)
	return s


## Where she is on the painted steps.
func _carry() -> void:
	var c := PANEL
	if _stair < 20.0:
		var down := _stair <= 8.5
		var u := _stair if down else 17.0 - _stair
		var k := floorf(u)
		var y := minf(8.0, k + smoothstep(0.30, 0.75, u - k))
		var x := 250.0 + 84.0 * (u + 0.15)
		if u > 7.6: x = lerpf(250.0 + 84.0 * 7.75, 1100.0, (u - 7.6) / 0.9)
		_young.position = Vector2(c + (x if down else 2200.0 - x), 262.0 + 88.0 * y)
	else: _young.position = Vector2(c * 2.0 + lerpf(120.0, 1500.0, _stair - 20.0), 974.0)
	var walks: bool = _young.get_meta(&"walks", false)
	_young.frame = int(_time * 5.2) % 4 if walks else 3
	if _away and lamp.w > 0.0 and _young.has_meta(&"lit"): lamp.x = _young.position.x; lamp.y = _young.position.y - 130.0


func _well() -> void:
	var c := PANEL
	var hole := Control.new()                                      # the water stands behind the steps, and nowhere else
	hole.position = Vector2(c, 0)
	hole.size = Vector2(PANEL, 966)
	hole.clip_contents = true
	hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall.add_child(hole)
	var pool := _paint("pool", 0)
	pool.reparent(hole, false)
	_paint("steps", 1)
	_paint("into", 2)
	var flower := _paint("one_flower", 2, 0.0)
	flower.position = Vector2(c * 2.0 + 1560 - 110, 520 - 74)
	var people: Array[Sprite2D] = [_villager("carrier", c + 196, 0, 4, 1.3), _villager("gatherer_b", c + 368, 1, 3, 0.9), _villager("child", c + 290, 0, 4, 2.2), _villager("carrier_b", c + 2010, 0, 4, 1.2), _villager("waiting", c + 1832, 1, 1, 0.0), _villager("elder", c + 1918, 0, 2, 0.6)]
	night = 0.26
	lamp = Vector4(c + 1100, 420, 1500, 0.34)
	Sound.play(&"story_w", 0.62)
	_shot(WALL, Vector2(c + 1100, 500), 1.05, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(Vector2(c + 1100, 500), 0.80, 5.0)
	await _until(2.0)
	if _over: return
	_tell("w_0", "There was a year the rain forgot us.", 4.2)
	await _until(3.0)
	if _over: return
	# the water goes, and with it the people
	create_tween().tween_property(pool, ^"position:y", 512.0, 7.0).set_trans(Tween.TRANS_SINE)
	_tween(self, ^"night", 0.86, 7.0)
	_tween(self, ^"lamp:w", 0.10, 6.0)
	for i in people.size():
		await _until(4.6 + 0.85 * i)
		if _over: return
		_tween(people[[2, 4, 1, 3, 5, 0][i]], ^"modulate:a", 0.0, 1.5)
	await _until(10.2)
	if _over: return
	_young = _villager("carrier", 0, 0, 4, 0.0)
	_moving.erase(_young)
	_young.texture = load(ART + "young_jar.webp")
	_young.offset = Vector2(-110, -386)
	_young.flip_h = false
	_young.scale = Vector2.ONE * 0.62
	_young.modulate.a = 0.0
	_young.set_meta(&"walks", true)
	_young.set_meta(&"lit", true)
	_stair = 0.0
	_tween(_young, ^"modulate:a", 1.0, 0.8)
	lamp = Vector4(c + 260, 130, 430, 0.02)
	_lamp_to(0.72, 1.4)
	_move(Vector2(c + 800, 620), 1.10, 5.4)
	_tween(self, ^"_stair", 8.5, 5.2)
	_tell("w_1", "Every evening she climbed down, and came back with one jar.", 5.2)
	await _until(15.4)
	if _over: return
	_young.set_meta(&"walks", false)
	Sound.play(&"wade_1", 0.4, 0.9)
	await _until(16.7)
	if _over: return
	_young.set_meta(&"walks", true)
	_tween(self, ^"_stair", 17.0, 6.0)
	_move(Vector2(c + 1520, 420), 1.02, 6.0)
	await _until(18.6)
	if _over: return
	_tell("w_2", "Half of it she drank. The other half, she carried into the forest.", 5.0)
	await _wash(Color(0.02, 0.025, 0.05), 23.0)
	if _over: return
	_stair = 20.0
	_young.scale = Vector2.ONE * 1.0
	lamp.z = 560.0
	_shot(WALL, Vector2(c * 2.0 + 760, 700), 1.14, NIGHT)
	_move(Vector2(c * 2.0 + 1420, 660), 1.04, 8.6)
	_tween(self, ^"_stair", 21.0, 8.4)
	await _until(25.4)
	if _over: return
	_tell("w_3", "We asked her who it was for. She only laughed.", 4.6)
	await _until(31.4)
	if _over: return
	# she stands before something very large, and that is all we are shown
	_young.set_meta(&"walks", false)
	await _until(32.4)
	if _over: return
	_young.remove_meta(&"lit")
	_tween(_young, ^"modulate:a", 0.0, 1.6)
	_tween(self, ^"lamp", Vector4(c * 2.0 + 1590, 500, 420, 0.80), 2.0)
	_move(Vector2(c * 2.0 + 1600, 560), 1.40, 5.0)
	Sound.play(&"flower", 0.3, 0.9)
	_turn(flower, &"grown", 0.0, 1.0, 1.8)
	_turn(flower, &"shine", 0.0, 0.7, 2.4)
	await _wash(Color(0.01, 0.015, 0.03), 36.6)
	if _over: return
	_young = null
	_lead_on(2, 0.5)


# ------------------------------------------------------------------ The Lamp Road: who lit it

var _ghosts: Array[Node] = []            # what the scene puts into the level itself: gone when it is over, however it ends
var _with_picture: Node2D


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
	# the road, as it was. From the village to the tree, one lamp after the other
	_show_petal(false, 0.05)
	_girl.hide()
	_paint("road", 1)
	_paint("homes", 2)
	for x: float in [PANEL * 2.0 + 230.0, PANEL + 1870.0, PANEL + 1460.0, PANEL + 1050.0, PANEL + 640.0, PANEL + 230.0]: _flame(x)
	var home := PANEL * 2.0 + 230.0
	var old := _someone("grandmother", home + 205.0, 3, 0.0, true)
	old.frame = 0
	night = 0.90
	lamp = Vector4(home, 640, 520, 0.14)
	_put(tree, &"drain", 1e7)
	_shot(WALL, _low(home + 260.0, 1.34), 1.34, NIGHT)
	_move(_low(home + 110.0, 1.22), 1.22, 3.0)
	await _until(13.4)
	if _over: return
	_tell("l_2", "There used to be a road of lamps, from the village to the tree.", 4.4)
	old.set_meta(&"hold", true)
	await _until(14.4)
	if _over: return
	_burn(0, true)
	Sound.play(&"post_light", 0.7)
	_tween(self, ^"lamp", Vector4(home, 660, 760, 0.62), 0.9)
	await _until(15.6)
	if _over: return
	old.remove_meta(&"hold")
	_tween(self, ^"_look", Vector2(1150, 570), 7.0)
	_tween(self, ^"_zoom", 0.92, 7.0)
	_tween(self, ^"lamp", Vector4(1150, 620, 1150, 0.62), 7.0)
	for i in range(1, 6):
		await _until(15.8 + 0.92 * i)
		if _over: return
		_burn(i, true)
		Sound.play(&"post_light", 0.42, 1.0 + 0.05 * i)
		if i == 3: _tell("l_3", "The old woman lit them, every evening, so that no one had to come home in the dark.", 5.6)
	_turn(tree, &"shine", 0.0, 0.55, 2.4)
	await _wash(Color(0.05, 0.03, 0.02), 23.6)
	if _over: return
	# her face, and the light on it
	lamp = Vector4(home, 640, 640, 0.80)
	_shot(WALL, Vector2(home + 150.0, 740), 1.72, NIGHT)
	_move(Vector2(home + 175.0, 730), 1.92, 4.0)
	old.set_meta(&"hold", true)
	await _until(26.2)
	if _over: return
	old.remove_meta(&"hold")
	# and then they go out: the furthest first, and she with the last
	_shot(WALL, Vector2(PANEL + 620.0, 590), 0.98, NIGHT)
	lamp = Vector4(PANEL + 700.0, 620, 1200, 0.50)
	_move(Vector2(home - 40.0, 640), 1.10, 6.0)
	_tween(self, ^"lamp", Vector4(home, 640, 560, 0.44), 5.6)
	_tell("l_4", "One by one, they had gone out. And no one went to look.", 5.0)
	for i in range(5, 0, -1):
		await _until(27.2 + 0.86 * (5 - i))
		if _over: return
		_burn(i, false)
		Sound.play(&"lid_close", 0.18, 0.8)
	_tween(old, ^"modulate:a", 0.0, 2.2)
	await _until(32.2)
	if _over: return
	_burn(0, false)
	Sound.play(&"lid_close", 0.26, 0.66)
	_lamp_to(0.0, 1.0)
	_tween(self, ^"night", 1.0, 1.0)
	await _wash(Color(0.01, 0.015, 0.03), 34.0)
	if _over: return
	_lead_on(3, 0.8)


var _flames: Array[Dictionary] = []


## One flame on the painted road, and what it lights.
func _flame(x: float) -> void:
	var s := Sprite2D.new()
	s.texture = load(ART + "flame.webp")
	s.position = Vector2(x, 562)
	s.offset = Vector2(0, -64)
	s.modulate.a = 0.0
	wall.add_child(s)
	var g: Sprite2D = world.spot(Vector2.ZERO, Vector2(430, 430), Color(1.0, 0.60, 0.24, 0.0))
	g.reparent(wall)
	g.position = Vector2(x, 520)
	_flames.append({art = s, glow = g, on = 0.0, goal = 0.0})


func _burn(i: int, on: bool) -> void: _flames[i].goal = 1.0 if on else 0.0


func _flicker(delta: float) -> void:
	for i in _flames.size():
		var f := _flames[i]
		f.on = move_toward(f.on, f.goal, delta * 2.4)
		var v: float = f.on * (1.0 + 0.08 * sin(_time * 9.0 + i * 2.0) + 0.05 * sin(_time * 17.0 + i))
		f.art.modulate = Color(1.7, 1.45, 1.1, f.on)
		f.art.scale = Vector2(0.50 * f.on, 0.62 * v)
		f.art.rotation = 0.06 * sin(_time * 5.0 + i * 1.7)
		f.glow.modulate.a = 0.42 * v


# ------------------------------------------------------------------ The Ridge of Winds: someone danced here once

const HAND := [Vector2(67, -178), Vector2(58, -219), Vector2(26, -248), Vector2(-6, -242), Vector2(18, -228), Vector2(49, -216), Vector2(68, -188), Vector2(70, -161)]
var _cloth: Line2D
var _cloth_at := PackedVector2Array()
var _cloth_was := PackedVector2Array()
var _cloth_held := true
var _cloth_wind := Vector2(620, -60)
var _dancer: Sprite2D
var _shade: Sprite2D


func _ridge() -> void:
	var canes := _paint("canes", 1)
	_paint("patterns", 1)
	_put(canes, &"soft", 0.0)
	var high := _paint("high", 2, 0.0)
	var wind := _paint("wind_rows", 2, 0.0)
	var c := PANEL * 2.0
	_place_girl(PANEL + 1560.0, 1.0)
	_girl.feeling = &"wonder"
	lamp = Vector4(PANEL + 1500.0, 620, 760, 0.52)
	night = 0.90
	Sound.play(&"story_r", 0.62)
	_petal_home = WALL + Vector2(PANEL + 1690.0, 780)
	_show_petal(true, 0.6)
	_shot(WALL, _low(PANEL + 1480.0, 1.34), 1.34, NIGHT)
	world.page.fade(0.0, 2.0)
	_move(_low(PANEL + 1560.0, 1.18), 1.18, 3.4)
	await _until(1.6)
	if _over: return
	_tell("r_0", "Above the bamboo, the forest ends. There is only grass up there, and the wind.", 7.2)
	await _until(3.2)
	if _over: return
	# the petal goes up along the canes and over the edge of the picture, and the high land paints itself under it
	_tween(self, ^"_petal_home", WALL + Vector2(c + 1080.0, 330), 6.2)
	_move(Vector2(c + 900.0, 560), 0.90, 6.4)
	_tween(self, ^"lamp", Vector4(c + 950.0, 560, 1250, 0.60), 6.0)
	_turn(high, &"grown", 0.0, 1.0, 5.4)
	await _until(5.8)
	if _over: return
	Sound.play(&"gust", 0.45)
	_turn(wind, &"grown", 0.0, 1.0, 3.8)
	await _wash(Color(0.02, 0.025, 0.05), 10.4)
	if _over: return
	# long ago. The lamp stands on the floor before her, and her shadow dances on the hills
	_girl.hide()
	_show_petal(false, 0.05)
	_shot(WALL, _low(c + 1010.0, 1.42), 1.42, NIGHT)
	_put_lamp(c + 690.0, 0.0)
	lamp = Vector4(c + 930.0, 740, 1050, 0.0)
	_lamp_to(1.0, 1.4)
	night = 0.84
	_dancer = _someone("dancer", c + 960.0, 8, 5.4)
	_dancer.offset = Vector2(-130, -366)
	_moving.erase(_dancer)
	_shade = _dancer.duplicate() as Sprite2D
	_shade.material = null
	_shade.modulate = Color(0.05, 0.02, 0.04, 0.0)
	_shade.scale = Vector2.ONE * TALL * 1.75
	wall.add_child(_shade)
	wall.move_child(_shade, _dancer.get_index())
	_dancer.modulate.a = 0.0
	_cloth = Line2D.new()
	_cloth.texture = load(ART + "cloth.webp")
	_cloth.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	_cloth.width = 92.0
	_cloth.width_curve = Curve.new()
	_cloth.gradient = Gradient.new()
	_cloth.end_cap_mode = Line2D.LINE_CAP_NONE
	_cloth.joint_mode = Line2D.LINE_JOINT_ROUND
	_cloth.modulate = Color(1.0, 0.92, 0.84, 0.0)
	wall.add_child(_cloth)
	for i in 32: _cloth_at.append(Vector2(c + 1000.0 + i * 20.0, 700.0))
	_cloth_was = _cloth_at.duplicate()
	_tween(_dancer, ^"modulate:a", 1.0, 1.6)
	_tween(_shade, ^"modulate:a", 0.42, 2.0)
	_tween(_cloth, ^"modulate:a", 1.0, 1.6)
	_move(_low(c + 1080.0, 1.10), 1.10, 6.0)
	Sound.play(&"memory", 0.4, 0.9)
	await _until(11.2)
	if _over: return
	_tell("r_1", "They say the old woman danced on that ridge once, long before she was old.", 5.0)
	await _until(16.6)
	if _over: return
	_tell("r_2", "In a red cloth, that the wind could not get enough of.", 4.0)
	Sound.play(&"gust", 0.5, 1.1)
	_tween(self, ^"_cloth_wind", Vector2(1500, -420), 2.0)
	_turn(wind, &"shine", 0.0, 0.9, 2.6)
	_move(_low(c + 1130.0, 0.94), 0.94, 4.2)
	await _until(20.8)
	if _over: return
	# it takes the cloth. She looks after it, and is gone
	_cloth_held = false
	_tween(self, ^"_cloth_wind", Vector2(2700, -1150), 0.8)
	Sound.play(&"gust", 0.7, 0.86)
	_tween(_dancer, ^"modulate:a", 0.0, 1.8)
	_tween(_shade, ^"modulate:a", 0.0, 1.8)
	_lamp_to(0.10, 2.0)
	await _wash(Color(1.0, 0.88, 0.62), 23.0)
	if _over: return
	_cloth.hide()
	_cloth = null
	# the real ridge. The wind comes over it, from far away, down to a girl with a red scarf
	var her: Vector2 = world.traveller.position
	_shot(Vector2.ZERO, Vector2(6300, -900), 0.44)
	_seeds_with_it()
	_move(her + Vector2(190, -150), 1.30, 4.6)
	Sound.play(&"gust", 0.6, 0.8)
	await _until(25.6)
	if _over: return
	Sound.play(&"gust", 0.6, 1.1)
	await _until(27.4)
	if _over: return
	_tell("r_3", "It knew the red at once.", 2.6)
	await _until(29.6)
	if _over: return
	_lead_on()


## Her turn, frame after frame, and the cloth that hangs on her hand and on the wind.
func _dance(delta: float) -> void:
	var beat := _time * 5.4
	_dancer.frame = int(beat) % 8
	_dancer.flip_h = int(beat / 8.0) % 2 == 1
	_dancer.offset.x = -170.0 if _dancer.flip_h else -130.0
	_shade.frame = _dancer.frame
	_shade.flip_h = _dancer.flip_h
	_shade.offset = _dancer.offset
	_shade.position = _dancer.position + Vector2(210.0 + 6.0 * sin(_time * 7.0), 26.0)
	var h: Vector2 = HAND[_dancer.frame]
	var hand := _dancer.position + Vector2(-h.x if _dancer.flip_h else h.x, h.y) * TALL
	var dt := minf(delta, 0.033)
	for i in _cloth_at.size():
		var p := _cloth_at[i]
		var v := (p - _cloth_was[i]) * 0.965
		var u := float(i) / _cloth_at.size()
		var air := _cloth_wind + Vector2(sin(_time * 3.1 + u * 5.0) * 420.0, sin(_time * 5.7 - u * 8.0) * 1500.0 + 260.0)
		_cloth_was[i] = p
		_cloth_at[i] = p + v + air * dt * dt
	_cloth.modulate = Color(1.0, 0.92, 0.84) * (0.30 + 0.72 * lamp.w) * Color(1, 1, 1, 0) + Color(0, 0, 0, _cloth.modulate.a)
	for k in 6:
		if _cloth_held: _cloth_at[0] = _cloth_at[0].lerp(hand, 0.5)
		for i in _cloth_at.size() - 1:
			var d := _cloth_at[i + 1] - _cloth_at[i]
			var off := d * (0.5 * (1.0 - 21.0 / maxf(1.0, d.length())))
			if i == 0 and _cloth_held: _cloth_at[1] -= off * 2.0
			else: _cloth_at[i] += off; _cloth_at[i + 1] -= off
	_cloth.points = _cloth_at
	# it turns over as it flies: broad where one sees its face, narrow and dark where one sees its edge
	var wide := Curve.new()
	var shades := PackedColorArray()
	var places := PackedFloat32Array()
	for i in 13:
		var u := i / 12.0
		var face := absf(cos(u * 5.2 - _time * 3.4 + 0.8 * sin(_time * 1.3)))
		wide.add_point(Vector2(u, lerpf(0.10, 1.0, smoothstep(0.0, 0.45, u)) * lerpf(0.26, 1.0, face)))
		places.append(u)
		shades.append(Color(0.52, 0.42, 0.46).lerp(Color.WHITE, face))
	_cloth.width_curve = wide
	_cloth.gradient.offsets = places
	_cloth.gradient.colors = shades
	# on the turn it passes behind her
	if _dancer.flip_h != (_cloth.get_index() < _dancer.get_index()): wall.move_child(_cloth, _dancer.get_index() + (0 if _dancer.flip_h else 1))


## Dry grass and light that fly along with the picture.
func _seeds_with_it() -> void:
	var p := CPUParticles2D.new()
	p.texture = world.dot
	p.material = _light.material
	p.amount = 160
	p.lifetime = 1.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(1100, 620)
	p.direction = Vector2(-1, 0.35)
	p.spread = 9.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 700.0
	p.initial_velocity_max = 1500.0
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.20
	p.color = Color(1.8, 1.4, 0.8, 0.8)
	world.add_child(p)
	_ghosts.append(p)
	_with_picture = p
	get_tree().create_timer(4.2).timeout.connect(func() -> void: if is_instance_valid(p): p.emitting = false)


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
	_flicker(delta)
	if _young != null: _carry()
	if is_instance_valid(_with_picture): _with_picture.position = _look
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
	Sound.bed(world.scene_air, (0.14 if _away else 0.36) * (1.0 if Sound.music_on else 1.7))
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
	_young = null
	_cloth = null
	for g in _ghosts: if is_instance_valid(g): g.queue_free()
	if world.key == "lamps": for p: Dictionary in world._road + world._posts: p["on"] = false
	Sound.night = 0.0
	Sound.bed(world.scene_air, 0.0)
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
		Journey.title()
		return Sound.homecoming()                                          # the tree's whole song, over the title
	_hand_over()
