extends SceneTree
## Saves half-way through Chapter 1, starts again, and checks everything came back; then begins again from nothing.
##   godot --headless --path game -s res://tests/saving.gd        (puts any real save back afterwards)

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()


func _init() -> void: _go.call_deferred()


func _go() -> void:
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	var a: Node = await _open()
	var fresh: bool = a.light_index == -1 and a.gathered.is_empty()
	a.light_index = 3
	a.gathered = {"Flowers/Flower2": true, "Feathers/Feather": true}
	a.bridge_grown = true
	a.traveller.scarf_awake = true
	a.awake[&"First"] = true
	a.call(&"_save")
	var b: Node = await _open()
	var back: bool = b.light_index == 3 and b.count("Flowers") == 1 and b.count("Feathers") == 1 and b.bridge_grown and b.awake[&"First"] and not b.awake[&"Second"] and not b.gate_open and b.traveller.scarf_awake and absf(b.traveller.position.x - 9410.0) < 30.0 and not b.get_node(^"BridgeBody/Shape").disabled
	b.call(&"_begin_again")
	for i in 20: await process_frame
	var again: bool = current_scene.light_index == -1 and current_scene.traveller.position.x < 400.0
	# the Night Garden lies in the middle of Chapter 4, and gives her back to the same light
	var j := root.get_node(^"Journey")
	j.write("chapter4", {version = 1, light = 4, gate = true, bud = true, wisdom = ["night"]})
	j.go("chapter4")
	await _arrive("Chapter4")
	var four := current_scene
	four.light_index = 4
	four.gate_open = true
	four.bud_open = true
	four._settle()
	four.traveller.place(four._crooks[5].node.position + Vector2(-10, -8))
	var there: bool = await _arrive("Garden")
	var g := current_scene
	if there: g.finished = true; g._leave()
	var home: bool = there and await _arrive("Chapter4")
	four = current_scene
	home = home and four.light_index == 5 and four.traveller.position.x > 14700.0
	for i in 200: await process_frame
	home = home and current_scene.name == "Chapter4"                     # and only once
	print("into the garden %s, and back to the same light %s" % [there, home])
	back = back and home
	# Chapter 5 grew in the middle (0.33): a journey saved before goes on at the same light, with its stone where it was
	j.write("chapter5", {version = 1, light = 7, wisdom = ["memory"], tended = true, door = true, cube = 16520.0})
	j.go("chapter5")
	await _arrive("Chapter5")
	var five := current_scene
	var older: bool = five.light_index == 9 and five.broken and five.door_open and absf(five.traveller.position.x - 22590.0) < 60.0 and absf(five.get_node(^"Cube").position.x - 21640.0) < 30.0
	j.write("chapter5", {version = 1, light = 5, wisdom = ["memory"], tended = true, door = false, cube = 15650.0})
	j.go("chapter5")
	while j._loading != "": await process_frame          # the level left behind stands still now, so pictures go by faster than loading
	for i in 90: await process_frame
	five = current_scene
	older = older and five.light_index == 5 and not five.broken and absf(five.get_node(^"Cube").position.x - 20770.0) < 30.0
	five.shown = true
	five.light_index = 10
	five.call(&"_save")
	j.go("chapter5")
	while j._loading != "": await process_frame          # the level left behind stands still now, so pictures go by faster than loading
	for i in 90: await process_frame
	five = current_scene
	older = older and five.shown and not five.finished and five._kept > 0.99 and (five.get_node(^"Corner/Well").material as ShaderMaterial).get_shader_parameter(&"grown") > 0.99
	print("older journeys in chapter 5 go on where they were %s" % older)
	back = back and older
	# the Water Stairs lie in the middle of Chapter 2 in the same way
	j.write("chapter2", {version = 3, light = 3, wisdom = ["wind", "root", "river", "light"], first = true, second = true, root = true, lotus = true})
	j.write("stairs", {})
	j.go("chapter2")
	await _arrive("Chapter2")
	var two := current_scene
	two.traveller.place(two._crooks[4].node.position + Vector2(-10, -8))
	var up: bool = await _arrive("Stairs")
	var s := current_scene
	if up:
		s.at = 4                                                        # half-way over with the stone on its leaf: saved and opened again
		s.light_index = 4
		s.gate_open = true
		s._leaf(&"Leaf5").position.x = 9000.0
		s._settle()
		s.get_node(^"StoneB").position = Vector2(9004, 687)
		for i in 5: await process_frame
		s.call(&"_save")
		change_scene_to_file("res://scenes/stairs.tscn")
		for i in 60: await process_frame
		s = current_scene
		up = s.at == 4 and absf(s._leaf(&"Leaf5").position.x - 9000.0) < 30.0 and s.get_node(^"StoneB").position.y < 700.0 and absf(s.get_node(^"StoneB").position.x - s._leaf(&"Leaf5").position.x) < 30.0
		s.finished = true
		s._leave()
	var down: bool = up and await _arrive("Chapter2")
	two = current_scene
	down = down and two.light_index == 4 and absf(two.traveller.position.x - 8640.0) < 120.0
	for i in 200: await process_frame
	down = down and current_scene.name == "Chapter2"
	print("up the water stairs, saved half-way %s, and back to the same light %s" % [up, down])
	back = back and down
	change_scene_to_file("res://scenes/well.tscn")
	for i in 30: await process_frame
	var w := current_scene
	w.light_index = 5
	w.tended = &"b"
	w.high = true
	w.gate_open = true
	w.lit[&"west"] = true
	w.get_node(^"KeptEast").position = Vector2(10320, 900)            # in a doorway that is rubble now
	w.get_node(^"KeptHigh").position.x = 6900.0
	w.call(&"_save")
	change_scene_to_file("res://scenes/well.tscn")
	for i in 40: await process_frame
	w = current_scene
	var well: bool = w.light_index == 5 and w.tended == &"b" and w.high and w.gate_open and w.lit[&"west"] and not w.lit[&"east"] and absf(w.get_node(^"KeptEast").position.x - 9750.0) < 6.0 and absf(w.get_node(^"KeptHigh").position.x - 6900.0) < 6.0
	print("the well comes back as it was left: ", well)
	back = back and well
	# the breathing hollow of Chapter 1: half done, and a journey saved before there was one
	j = root.get_node(^"Journey")
	j.write("chapter1", {version = 2, light = 1, scarf = true, wisdom = ["wind"], hollow = [true, false]})
	j.go("chapter1")
	await _arrive("Chapter1")
	var one := current_scene
	var half: bool = one.blowing() == 1 and one.get_node(^"StoneLow").stuck and not one.get_node(^"StoneHigh").stuck
	j.write("chapter1", {version = 2, light = 1, scarf = true, wisdom = ["wind"], hollow = [false, true], hollow_stones = [1, 2]})
	j.go("lamps")
	await _arrive("Lamps")
	j.go("chapter1")
	await _arrive("Chapter1")
	one = current_scene
	half = half and one.plugged == [false, true, true] and one.blowing() == 0 and absf(one.get_node(^"StoneLow").position.x - 6530.0) < 2.0 and absf(one.get_node(^"StoneHigh").position.x - 7100.0) < 2.0
	j.write("chapter1", {version = 2, light = 3, scarf = true, bridge = true, wisdom = ["wind"]})
	j.go("lamps")
	await _arrive("Lamps")
	j.go("chapter1")
	await _arrive("Chapter1")
	one = current_scene
	var old: bool = one.light_index == 3 and one.blowing() == 2
	j.write("chapter1", {version = 2, light = 0, scarf = true, wisdom = ["wind"], old_wall = true, old_stone = -1160.0})
	j.go("lamps")
	await _arrive("Lamps")
	j.go("chapter1")
	await _arrive("Chapter1")
	one = current_scene
	var wall: bool = one.old_wall and one.traveller.scarf_awake and absf(one.get_node(^"StoneWest").position.x + 1160.0) < 8.0 and absf(one.get_node(^"StoneWest").position.y - one.on_land(-1160.0) + 66.0) < 12.0 and one.on_land(-1160.0) > 1200.0 and (one.get_node(^"Path/OldMural").material as ShaderMaterial).get_shader_parameter(&"reach") > 3000.0
	print("the old wall stays awake: ", wall)
	back = back and wall
	print("the hollow comes back half done: ", half, ", and an older journey is past it: ", old)
	back = back and half and old
	# the first checkpoint of a journey says what it is, and no other
	j.write("chapter1", {version = 2, light = -1, scarf = true, wisdom = ["wind"]})
	j.go("lamps")
	await _arrive("Lamps")
	j.write("told", {})
	j.go("chapter1")
	await _arrive("Chapter1")
	one = current_scene
	var said: Array = []
	for k in 2:
		one.traveller.place(one._crooks[k].node.position + Vector2(-10, -8))
		for i in 40: await process_frame
		said.append(one.light_index == k and one.page.hint == &"checkpoint")
		one._lesson = minf(one._lesson, 0.02)                         # read to its end
		for i in 10: await process_frame
	var told: bool = said == [true, false] and j.read("told").get("checkpoint", false)
	print("the first checkpoint says what it is, the second does not: ", told, " ", said)
	back = back and told
	# in another chapter no checkpoint explains itself, whatever is remembered
	j.write("told", {})
	j.write("chapter2", {version = 3, light = -1, wisdom = ["wind"]})
	j.go("chapter2")
	await _arrive("Chapter2")
	one = current_scene
	one.traveller.place(one._crooks[0].node.position + Vector2(-10, -8))
	for i in 40: await process_frame
	var quiet: bool = one.light_index == 0 and one.page.hint != &"checkpoint"
	print("in Chapter 2 the checkpoint says nothing: ", quiet)
	# a word below goes by itself; seen twice, it waits until she seems not to know
	var p: CanvasLayer = (load("res://src/page.gd") as GDScript).new()
	var holder := Node.new()
	holder.add_child(p)
	var first: Array = []
	for visit in 3:
		p.hint = &"climb"
		var shown := 0.0
		var began := -1.0
		for i in 200:                                                 # twenty seconds beside the vine
			if p._speaks(0.1): shown += 0.1; began = i * 0.1 if began < 0.0 else began
		first.append([snappedf(shown, 0.1), snappedf(began, 0.1)])
		p.hint = &""
		for i in 60: p._speaks(0.1)
	var brief: bool = first[0][0] < 5.0 and first[0][1] < 0.3 and first[1][1] < 0.3 and first[2][1] > 6.0
	print("a word stays for a moment, and the third time it waits: ", brief, " ", first)
	holder.free()
	back = back and quiet and brief
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("saving ok" if fresh and back and again else "SAVING FAILED fresh %s back %s again %s" % [fresh, back, again])
	quit(0 if fresh and back and again else 1)


func _arrive(at: String) -> bool:
	var from := Time.get_ticks_msec()                            # loading takes real time, not frames: a busy machine needs longer
	for i in 200000:
		await process_frame
		if current_scene != null and current_scene.name == at and i > 30 or Time.get_ticks_msec() - from > 40000: break
	for i in 40: await process_frame
	return current_scene.name == at


func _open() -> Node:
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 30: await process_frame
	return current_scene
