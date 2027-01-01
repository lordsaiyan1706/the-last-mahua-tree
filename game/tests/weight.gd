extends SceneTree
## What she stands on gives, what stands in the wind sways, and she moves in every picture (0.82). -- fast: with more pictures than steps of the physics (--fixed-fps 120)
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1


func open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	for i in 8: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false
	return g


func _go() -> void:
	var g := await open("chapter1")
	var she: Node2D = g.traveller
	if OS.get_cmdline_user_args().has("fast"):
		she.place(Vector2(700, g.on_land(700) - 4.0)); g.settle_camera()
		for i in 60: await process_frame
		Input.action_press(&"move_right")
		for i in 60: await process_frame
		var still := 0; var most := 0.0; var was: Transform2D = she.puppet.get_child(0).transform; var part: Node2D = null
		for c: Node in she.puppet.get_children(): if c is Sprite2D and (c as Sprite2D).visible and (c.name as String).to_lower().contains("shin"): part = c
		if part == null: part = she.puppet.get_child(3)
		was = part.transform
		for i in 90:
			await process_frame
			if part.transform.is_equal_approx(was): still += 1
			was = part.transform
		Input.action_release(&"move_right")
		check(still <= 3, "on a fast screen her body moves in every picture: it stood still in %d of 90" % still)
		quit(bad); return
	# a bough
	var b: Sprite2D = g.get_node(^"Path/Bough")
	var home := b.position.y
	she.place(Vector2(6230, 380)); g.settle_camera()
	var low := 0.0; var turn := 0.0; var apart := 0.0; var feet := 0.0
	for i in 150:
		await process_frame
		low = maxf(low, b.position.y - home); turn = maxf(turn, b.rotation)
		if she.is_on_floor(): apart = maxf(apart, she.puppet.global_position.y - she.position.y); feet = maxf(feet, absf(she.puppet.global_position.y - she.position.y - g.gives.at(she.position.x)))
	check(low > 7.0 and low < 21.0 and turn > 0.008, "the bough sinks under her (%.0f px) and leans to her side (%.1f degrees)" % [low, rad_to_deg(turn)])
	check(apart > 7.0 and feet < 1.5, "and she goes down with it (%.0f px), her feet on it" % apart)
	var there: float = she.position.y
	check(absf(there - g.ground_height(6230.0)) < 3.0, "the ground of the physics is where it was")
	Input.action_press(&"jump"); for i in 8: await process_frame
	Input.action_release(&"jump"); Input.action_press(&"move_left")
	for i in 8: await process_frame
	check(absf(she.puppet.global_position.y - she.position.y) < 3.0 or not she.is_on_floor(), "in the air she is where she is")
	Input.action_release(&"move_left")
	she.place(Vector2(700, g.on_land(700) - 4.0)); g.settle_camera()
	for i in 240: await process_frame
	check(absf(b.position.y - home) < 4.0, "left alone it comes to rest")
	# the wind
	var sways := 0; var stiff := 0
	for s: Node in g.find_children("*", "Sprite2D", true, false):
		if s.texture == null or not s.texture.resource_path.get_file().begins_with("trunk"): continue
		var o: Variant = s.get_instance_shader_parameter(&"own")
		if o is Vector4 and absf(o.z) > 5.0: sways += 1
		else: stiff += 1
	check(sways > 60 and stiff == 0, "every trunk of the forest sways: %d" % sways)
	she.facing = 1.0
	for i in 90: await process_frame
	g.place.gust(1.0)
	var fore := -999.0
	for i in 220: await process_frame; fore = maxf(fore, she.puppet._scarf[10].x - she.position.x)
	check(fore > 30.0, "a wind from behind carries the scarf before her (%.0f px)" % fore)
	for n: String in ["scarf_up", "scarf_air", "scarf_down"]: check(ResourceLoader.exists("res://assets/sound/%s.ogg" % n), n + " is there")
	# where nothing of this may be
	g = await open("chapter4")
	var calm := 0
	var moves := 0
	for s: Node in g.get_node(^"Path").get_children():
		if not s is Sprite2D or s.texture == null or not s.texture.resource_path.get_file().begins_with("trunk"): continue
		var o: Variant = s.get_instance_shader_parameter(&"own")
		if o is Vector4 and absf(o.z) > 5.0:
			if g.untouched(s.global_position.x): calm = -999
			else: moves += 1
		elif g.untouched(s.global_position.x): calm += 1
	check(g.weighty and moves > 5, "the other levels have it too (0.84): %d trunks in Chapter 4" % moves)
	check(calm >= 4, "but not where Baghdev is: %d stand still" % calm)
	g.silent = true
	for i in 30: await process_frame
	check(g.traveller.puppet.wind == 0.0, "near Baghdev no wind touches her")
	print("weight: " + ("all well" if bad == 0 else "%d FAILED" % bad))
	quit(bad)
