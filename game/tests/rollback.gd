extends SceneTree
## "Game saved" means what it says (0.92): what came after it is gone when she falls; and the next level begins at its beginning, however far she once was in it.
##   godot --headless --fixed-fps 60 --path game --script res://tests/rollback.gd        (puts any real save back afterwards)
const SAVE := "user://journey.cfg"
var _keep := PackedByteArray()
var bad := 0
var j: Node
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await process_frame
func _initialize() -> void: _go()


func there(at: String) -> Node:
	var end := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < end and (current_scene == null or current_scene.name != at or j._loading != ""): await process_frame
	await frames(40)
	return current_scene


func open(level: String, at: String, save: Dictionary) -> Node:
	j.write(level, save)
	j.go(level)
	return await there(at)


## She falls, and wakes.
func fall(g: Node) -> Node:
	var at: String = g.name
	for i in 900: if g.busy: await process_frame          # in the middle of a moment nobody falls
	g._fallen()
	await frames(150)
	return await there(at)


func take(g: Node, from: int, to: int) -> void:
	var she: Node2D = g.traveller
	for i in range(from, to):
		var f: Node2D = g.get_node(^"Flowers").get_child(i)
		g.traveller.held = true; she.position = f.position + Vector2(0, 140); g._gather()
	she.held = false


func _go() -> void:
	j = root.get_node(^"Journey")
	if FileAccess.file_exists(SAVE): _keep = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	change_scene_to_file("res://scenes/title.tscn"); await frames(20)
	# ---- flowers, feathers, the small grey ones
	var g := await open("chapter3", "Chapter3", {version = 1, light = 1, wisdom = ["wind", "root", "river", "light", "bamboo"]})
	check(g._saves and g.director == null and g.light_index == 1, "Chapter 3, at its second light")
	var flowers: Node = g.get_node(^"Flowers")
	var foe: Node = null
	for f in get_nodes_in_group(&"foe"): if f.has_method(&"come_back") and foe == null: foe = f
	take(g, 0, 3); g._save()
	check(g.count("Flowers") == 3, "three flowers, and saved")
	var was: Vector2 = flowers.get_child(4).position; var size: Vector2 = flowers.get_child(4).scale
	take(g, 3, 8); foe._come_apart(); await frames(60)
	check(g.count("Flowers") == 8 and foe.gone and flowers.get_child(4).modulate.a < 0.05, "five more, and one of the grey is free")
	g = await fall(g)
	flowers = g.get_node(^"Flowers")
	check(g.count("Flowers") == 3, "she falls: %d flowers, as it was saved" % g.count("Flowers"))
	check(flowers.get_child(4).modulate.a > 0.95 and flowers.get_child(4).visible and flowers.get_child(4).position.distance_to(was) < 12.0 and flowers.get_child(4).scale.is_equal_approx(size), "the others hang where they hung")
	check(is_instance_valid(foe) and not foe.gone and foe.visible, "and the grey one is there again")
	check(absf(g.traveller.position.x - g._crooks[1].node.position.x) < 130.0 and not g.busy, "she stands at her light (%s, light %d)" % [g.traveller.position, g.light_index])
	take(g, 3, 5); check(g.count("Flowers") == 5, "and they can be taken again")
	# ---- what was done to the level
	g = await open("ridge", "Ridge", {version = 1, light = 2, shown = true, gathered = [], wisdom = ["wind", "root", "river", "light", "bamboo"]})
	var s: Node = g.get_node(^"Screens").get_child(0)
	var up: bool = s.up
	g._seen[StringName(s.name)] = true; take(g, 0, 2); g._touch(StringName(s.name)); await frames(30)
	check(s.up != up, "a screen is turned")
	var from := Time.get_ticks_msec()
	g = await fall(g)
	check(g.get_node(^"Screens").get_child(0).up == up and g.count("Flowers") == 0, "she falls: it stands as it stood, and the flowers hang (%d)" % g.count("Flowers"))
	check(not g._title_up and not g.busy and g.director == null and absf(g.traveller.position.x - g._crooks[2].node.position.x) < 130.0, "and she is at her light (%s, light %d, title %s, busy %s, scene %s), without the name of the place and without its scene" % [g.traveller.position, g.light_index, g._title_up, g.busy, g.director])
	# ---- a fall before the first light
	g = await open("lamps", "Lamps", {version = 1, light = -1, taught = true})
	take(g, 0, 2); g = await fall(g)
	check(g.count("Flowers") == 0 and g.light_index == -1 and absf(g.traveller.position.x - g._start.x) < 80.0, "before the first light: everything as at the beginning")
	# ---- the next level begins at its beginning
	j.write("chapter2", {version = 3, light = 3, gathered = ["Flowers/Flower", "Flowers/Flower2"], wisdom = ["wind", "root"], first = true})
	j.write("stairs", {version = 1, light = 2, finished = true})
	g._the_end("The Lamp Road", "", "chapter2")
	g = await there("Chapter2")
	check(g.light_index == -1 and g.count("Flowers") == 0 and not g.awake[&"First"] and g.director != null, "from The Lamp Road into Chapter 2: from the beginning, with its scene, though she had been further")
	check(j.read("stairs").is_empty(), "and what lies inside it is new too")
	# ---- but a level inside a chapter gives her back where she left it
	g = await open("stairs", "Stairs", {version = 1, light = 1})
	j.write("chapter2", {version = 3, light = 4, gathered = ["Flowers/Flower"], finished = false, wisdom = ["wind", "root", "river", "light"], foes = [], songs = [], lotus = true, root = true, first = true, second = true, third = false})
	g._leave()
	g = await there("Chapter2")
	check(g.light_index == 4 and g.count("Flowers") == 1, "from The Water Stairs back to the same light of Chapter 2")
	# ---- and Continue goes on where she was
	j.go(j.current()); g = await there("Chapter2")
	check(g.light_index == 4, "Continue goes on where she was")
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _keep.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_keep)
	print("rollback: ", "all well" if bad == 0 else "%d FAILED" % bad); quit(bad)
