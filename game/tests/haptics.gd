extends SceneTree
## What the hands feel: the mixer, the controller, the settings, and in the levels both what is felt and what must not be. Real settings are put back.
##   godot --headless --fixed-fps 60 --path game -s res://tests/haptics.gd

const SETTINGS := "user://settings.cfg"
var _kept := PackedByteArray()
var _bad := 0
var h: Node
var heard: Array[StringName] = []


func _init() -> void: _go.call_deferred()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: _bad += 1


func frames(n: int) -> void: for i in n: await process_frame


## The greatest of both motors over so many frames.
func most(n: int) -> Vector2:
	var m := Vector2.ZERO
	for i in n: await process_frame; m = m.max(h.now)
	return m


func pad(pressed: bool, which := 2) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_RIGHT_STICK
	e.device = which
	e.pressed = pressed
	Input.parse_input_event(e)
	await frames(2)


func open(level: String, x := NAN, args: Array = []) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	await frames(8)
	var g := current_scene
	for a: String in args: g._argument(a)
	if not is_nan(x): g.traveller.place(Vector2(x, g.on_land(x) - 2.0))
	await frames(40)
	heard.clear()
	return g


func _go() -> void:
	if FileAccess.file_exists(SETTINGS): _kept = FileAccess.get_file_as_bytes(SETTINGS)
	h = root.get_node(^"Haptics")
	h.felt.connect(func(what: StringName, _p: float) -> void: heard.append(what))
	h.level = 7
	h.land = true
	_score_is_sound()
	await _mixer()
	await _controller()
	await _her_body()
	await _silences()
	await _watcher()
	await _settings()
	if _kept.is_empty(): DirAccess.remove_absolute(SETTINGS)
	else: FileAccess.open(SETTINGS, FileAccess.WRITE).store_buffer(_kept)
	print("haptics ok" if _bad == 0 else "HAPTICS FAILED %d" % _bad)
	quit(_bad)


func _score_is_sound() -> void:
	var s: Dictionary = h.score.SIGNATURES
	var wrong: Array = []
	for k: StringName in s:
		for l: Array in s[k].layers: if l.size() != 5 or l[1] < 0.0 or l[1] > 1.0 or l[2] < 0.0 or l[2] > 1.0 or l[3] <= 0.0: wrong.append(k)
	check(wrong.is_empty(), "every signature is whole %s" % [wrong])
	wrong = h.score.HEARD.keys().filter(func(k: StringName) -> bool: return not s.has(h.score.HEARD[k][0]))
	check(wrong.is_empty(), "every sound leads to a signature %s" % [wrong])
	wrong = h.score.HEARD.keys().filter(func(k: StringName) -> bool: return not (ResourceLoader.exists("res://assets/sound/%s.ogg" % k) or ResourceLoader.exists("res://assets/sound/%s_0.ogg" % k)))
	check(wrong.is_empty(), "every sound that is followed exists %s" % [wrong])
	# only her grandmother's knock may come in quick pairs
	wrong = []
	for k: StringName in s:
		var taps: Array = s[k].layers.filter(func(l: Array) -> bool: return l[4] == &"tap")
		for i in taps.size(): for j in i: if absf(taps[i][0] - taps[j][0]) < 0.6: wrong.append(k)
	check(wrong.is_empty(), "nothing else beats twice like the knock %s" % [wrong])


func _mixer() -> void:
	await open("chapter1", 2000.0)
	h.play(&"stone_falls")
	var m := await most(8)
	check(m.y > 0.4 and m.y < 0.7 and m.y > m.x, "a stone falls: deep first %s" % m)
	await frames(60)
	check(h.now.length() < 0.02, "and is gone after it (%.3f)" % h.now.length())
	h.play(&"scarf")
	m = await most(20)
	check(m.x > 0.05 and m.y < 0.01, "cloth is only fine %s" % m)
	await frames(30)
	for i in 6: h.play(&"near_thunder"); h.play(&"stone_falls"); h.play(&"bloom"); h.play(&"hurt")
	m = await most(20)
	check(m.x <= 1.0 and m.y <= 1.0 and m.y < 0.95, "many at once stay within bounds %s" % m)
	await frames(180)
	# it goes on only while somebody says so
	for i in 40: h.feel(&"push", 0.0, 0.3); await process_frame
	check(h.now.y > 0.2, "what goes on is felt (%.2f)" % h.now.y)
	var before: float = h.now.y
	await frames(12)
	check(h.now.y < before * 0.8 and h.now.y > 0.02, "it melts away, it does not break off (%.2f)" % h.now.y)
	await frames(60)
	check(h.now.length() < 0.01 and not h.feels(&"push"), "nobody says it any more: it is gone")
	# the greater pushes the smaller aside
	for i in 40: h.feel(&"push", 0.0, 0.3); await process_frame
	h.play(&"opens")
	for i in 20: h.feel(&"push", 0.0, 0.3); await process_frame
	check(h.now.y < 0.2, "something happens: the ground steps back (%.2f)" % h.now.y)
	h.clear()
	# repeated, it grows fainter
	h.play(&"hit")
	var first := (await most(12)).y
	for i in 5: h.play(&"hit"); await frames(12)
	h.play(&"hit")
	var last := (await most(12)).y
	check(last < first * 0.75 and last > 0.1, "what repeats grows fainter (%.2f, %.2f)" % [first, last])
	# stillness, and the only thing that passes
	h.still(1.0)
	h.play(&"stone_falls")
	m = await most(10)
	check(m == Vector2.ZERO, "stillness is nothing at all %s" % m)
	h.play(&"knock")
	m = await most(6)
	check(m.x > 0.2, "but her knock is felt %s" % m)
	await frames(80)
	h.play(&"flood")
	await frames(10)
	paused = true
	await frames(3)
	check(h.now == Vector2.ZERO, "pause: nothing")
	h.play(&"flood")
	check(await most(10) == Vector2.ZERO, "nor does anything begin there")
	paused = false


func _controller() -> void:
	check(h.kind_of("DualSense Wireless Controller").name == "DualSense" and h.kind_of("Xbox Series X Controller").name == "Xbox" and h.kind_of("Nintendo Switch Pro Controller").name == "Nintendo" and h.kind_of("PS4 Controller").name == "DualShock" and h.kind_of("Something").name == "", "each kind of controller is known by its name")
	root.get_node(^"Controls").pad = false
	h.play(&"stone_falls")
	await frames(4)
	check(h.sent == Vector2.ZERO, "she is played with keys: the controller on the table is silent")
	h.clear()
	await pad(true)
	await pad(false)
	check(h.device == 2, "the controller that was used last (%d)" % h.device)
	h.play(&"near_thunder", 1.0)
	await frames(2)
	check(h.sent.y > 0.3, "now its motors are told %s" % h.sent)
	h.play(&"flood")
	await frames(20)
	await pad(true, 0)
	check(h.device == 0, "another one is taken up")
	h.clear()
	check(h.sent == Vector2.ZERO, "cleared: silent at once")
	var weak: Vector2 = h.for_motors(Vector2(0.05, 0.05))
	check(weak.x > 0.1 and weak.y > 0.08, "what is faint still turns the weights %s" % weak)
	check(h.for_motors(Vector2.ZERO) == Vector2.ZERO, "and nothing is nothing")
	h.level = 0
	h.play(&"stone_falls")
	h.feel(&"push", 0.5, 0.5)
	check(await most(20) == Vector2.ZERO and h.sent == Vector2.ZERO, "off is off")
	h.level = 7


func _her_body() -> void:
	var g: Node = await open("chapter1", 2000.0)
	heard.clear()
	Input.action_press(&"move_right")
	await frames(120)
	check(heard.filter(func(k: StringName) -> bool: return String(k).begins_with("step")).is_empty(), "known ground is not felt %s" % [heard])
	Input.action_release(&"move_right")
	await frames(40)
	heard.clear()
	Input.action_press(&"jump"); await frames(4); Input.action_release(&"jump"); await frames(60)
	Input.action_press(&"jump"); await frames(40); Input.action_release(&"jump"); await frames(60)
	check(heard.filter(func(k: StringName) -> bool: return String(k).begins_with("land")).is_empty(), "nor are jumps, small or great %s" % [heard])
	g.traveller.place(Vector2(2000.0, g.on_land(2000.0) - 700.0))
	heard.clear()
	var m := await most(80)
	check(heard.any(func(k: StringName) -> bool: return String(k).begins_with("land")) and m.y > 0.12, "a long fall is %s %s" % [heard, m])
	g.traveller.reach()
	heard.clear()
	await frames(60)
	check(heard.size() <= 1 and not heard.has(&"answers"), "her hand where nobody answers: at most her hand %s" % [heard])
	g._hand_on(&"mahua")
	await frames(30)
	check(heard.has(&"hand_bark") and heard.has(&"answers"), "on the Mahua: bark, and an answer")
	heard.clear()
	g._chime()
	await frames(20)
	check(heard.is_empty(), "a flower is only heard")
	# the first ground that is new
	h.score._ground = &"moss"
	h.score._left_ground.clear()
	h.score._set_foot(&"stone")
	var steps := 0
	for i in 8:
		var n: int = h.score._new_steps
		if n > 0: steps += 1; h.score._new_steps -= 1
	check(steps == 4, "new ground: four steps (%d)" % steps)
	h.score._set_foot(&"moss")
	h.score._new_steps = 0
	h.score._set_foot(&"stone")
	check(h.score._new_steps == 0, "back again at once: she knows it")
	# the grey
	g.fade.running = true
	var far := 0.0
	var close := 0.0
	for i in 60: g.fade.x = g.traveller.position.x - 1300.0; await process_frame; far = maxf(far, h.now.y)
	for i in 60: g.fade.x = g.traveller.position.x - 260.0; await process_frame; close = maxf(close, h.now.y)
	g.fade.reset()
	check(close > far + 0.12, "the grey: the nearer the heavier (%.2f, %.2f)" % [far, close])


func _silences() -> void:
	var g: Node = await open("chapter4", 22000.0)
	g.silent = true
	await frames(3)
	heard.clear()
	h.play(&"stone_falls")
	h.play(&"knock")
	root.get_node(^"Sound").play(&"lotus", 1.0)
	g.traveller.place(g.traveller.position - Vector2(0, 600))
	check(await most(90) == Vector2.ZERO and heard.is_empty(), "near Baghdev there is nothing at all %s" % [heard])
	g.silent = false
	await frames(3)
	root.get_node(^"Sound").play(&"hum", 0.5)
	root.get_node(^"Sound").play(&"lotus", 1.0)
	check(await most(20) == Vector2.ZERO, "while she hums there is nothing")
	root.get_node(^"Sound").play(&"tap", 0.36)
	check((await most(5)).x > 0.2, "until she knocks")
	# the past weighs nothing
	var c: Node = await open("chapter5", 3000.0)
	h.play(&"stone_falls")
	var today := (await most(8)).y
	await frames(60)
	c.past = 1.0
	c.remembering = true
	c.held_breath = 1.0
	await frames(20)
	h._last.clear()
	h.play(&"stone_falls")
	var then := (await most(8)).y
	check(then < today * 0.5, "what she remembers has no weight (%.2f, %.2f)" % [today, then])


func _watcher() -> void:
	var g: Node = await open("chapter5", 13000.0, ["--light=5"])
	g.light_index = 5
	g.met = true
	g.watcher.awake = true
	g.watcher.woken = 1.0
	g.watcher.position = Vector2.ZERO
	g.watcher._head.x = 13200.0
	g.watcher._mind = 13200.0
	await frames(20)
	check(h.calm < 0.6, "it is near: her own hands grow quiet (%.2f)" % h.calm)
	heard.clear()
	var paws := 0
	for i in 900:
		await process_frame
		g.watcher.alarm = 0.0
	paws = heard.count(&"its_weight")
	check(paws >= 2 and paws < 28, "and its paws are felt, one by one (%d in 15 s)" % paws)
	g.watcher.alarm = 0.9
	h.score._dread()
	check(h._still > 0.0, "just before it has her: nothing")
	check(not h.score.HEARD.has(&"joint"), "nothing cracks in the hand")


func _settings() -> void:
	h.level = 7
	h.turn(-1)
	check(h.level == 6, "softer by one")
	check((await most(30)).length() > 0.1, "and felt at once")
	for i in 9: h.turn(-1)
	check(h.level == 0, "down to off")
	h.toggle_land()
	h.level = 7
	h.feel(&"wind", 0.4, 0.4)
	await frames(10)
	check(not h.feels(&"wind"), "no ground, water, wind: only what happens")
	var f := ConfigFile.new()
	f.load(SETTINGS)
	check(f.get_value("haptics", "level", -1) == 0 and f.get_value("haptics", "land", true) == false, "and it is kept")
	h.toggle_land()
	var m: Node = (load("res://src/menu.gd") as GDScript).new()
	root.add_child(m)
	var page: Array = m.vibration()
	check(page[1][0].begins_with("Strength") and m.settings().any(func(e: Array) -> bool: return e[0] == "Vibration"), "there is a page for it: %s | %s" % [page[1][0], h.said()])
	m.queue_free()
