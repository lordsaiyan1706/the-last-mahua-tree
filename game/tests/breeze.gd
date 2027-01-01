extends SceneTree
## The wind and what it moves (air_of.gd, flora.gd, stir.gd, habits.gd).
##   godot --headless --fixed-fps 60 --path game --script res://tests/breeze.gd

var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func _open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false
	g.traveller.held = false
	return g


func _go() -> void:
	seed(5)
	# the wind by itself
	var air = (load("res://src/air_of.gd") as GDScript).new()
	air.gust(1.0, 0.0)
	var first := {}
	for i in 420:
		air.frame(1.0 / 60.0, Vector2.ZERO, 1.0, [])
		for x: float in [-900.0, 0.0, 900.0]: if air.at(x) > 0.5 and not first.has(x): first[x] = i
	check(first.size() == 3 and first[-900.0] < first[0.0] and first[0.0] < first[900.0], "a gust travels: it is here first and there later (%s)" % [first.values()])
	check(air.at(0.0) < 0.02, "and then it is over")
	air.gust(1.0, 0.0, false)
	first = {}
	for i in 420:
		air.frame(1.0 / 60.0, Vector2.ZERO, 1.0, [])
		for x: float in [-900.0, 900.0]: if air.at(x) > 0.5 and not first.has(x): first[x] = i
	check(first[900.0] < first[-900.0] and air.way < 0.0, "it can come from the other side, and the breeze turns with it")
	var least := 9.0
	var most := 0.0
	for i in 60 * 240: air.frame(1.0 / 60.0, Vector2.ZERO, 1.0, []); least = minf(least, air.level); most = maxf(most, air.level)
	check(least < 0.16 and most > 0.45 and most < 1.0, "the breeze comes and goes: %.2f to %.2f" % [least, most])
	air.frame(1.0, Vector2(3000, 0), 1.0, [Vector4(3000, 0, 500, 0.8)])
	check(air._draft.w > 0.5, "a wind that stays where it is, is felt there")
	air.still()
	# the grass remembers
	var stir = (load("res://src/stir.gd") as GDScript).new()
	for i in 40: stir.frame(1.0 / 60.0, Vector2(i * 7.0, 0), Vector2(420, 0), true)
	var pushed: float = stir.lean_at(290.0)
	var low := 9.0
	for i in 260: stir.frame(1.0 / 60.0, Vector2(700, -500), Vector2.ZERO, false); low = minf(low, stir.lean_at(290.0))
	check(pushed > 0.3 and low < -0.03 and absf(stir.lean_at(290.0)) < 0.02, "grass bows before her (%.2f), swings back over the middle (%.2f) and comes to rest" % [pushed, low])
	stir.land(Vector2(700, 0), 1.0)
	var near := 0.0
	var far := 0.0
	for i in 60: stir.frame(1.0 / 60.0, Vector2(700, -500), Vector2.ZERO, false); near = maxf(near, stir.lean_at(770.0)); far = maxf(far, stir.lean_at(1150.0))
	check(near > 0.15 and near > far * 1.5, "a landing runs outward and grows weaker (%.2f, %.2f)" % [near, far])
	# every plant has learnt what it is
	var g := await _open("chapter1")
	var kinds := {}
	var dumb := []
	for s: Node in g.find_children("*", "Sprite2D", true, false):
		var m := (s as Sprite2D).material as ShaderMaterial
		if m == null or not m.shader.resource_path.ends_with("depth.gdshader"): continue
		var own: Variant = s.get_instance_shader_parameter(&"own")
		if own == null and float(m.get_shader_parameter(&"wind") if m.get_shader_parameter(&"wind") != null else 0.0) > 0.0: dumb.append(s.name)
		if own != null and own.x > 0.0: kinds[snappedf(own.x, 0.1)] = true
	check(dumb.is_empty(), "every plant that the wind reaches knows how heavy it is %s" % [dumb.slice(0, 6)])
	check(kinds.size() >= 8, "and they differ: %d ways to swing" % kinds.size())
	var one: Sprite2D = g.get_node(^"Path").get_children().filter(func(n: Node) -> bool: return n is Sprite2D and n.texture != null and n.texture.resource_path.get_file().begins_with("trunk"))[0]
	var sways: Vector4 = one.get_instance_shader_parameter(&"own")
	check(absf(sways.z) * absf(one.scale.x) < 70.0 and sways.x < 1.6, "a trunk sways slowly and little (0.82)")
	# small lives
	var h: Node = g.habits
	g.traveller.place(Vector2(318.0, g.on_land(318.0) - 4.0))
	g.settle_camera()
	var sat := false
	var open := 0.0
	var leaves := 0
	for i in 60 * 50:
		await process_frame
		leaves = maxi(leaves, h._leaves.size())
		for f in h._flowers: if absf(f.s.position.x - 318.0) < 300.0: open = maxf(open, f.open)
		for b in g.small._small: if not (b.get("perch", {}) as Dictionary).is_empty() and b.sat > 0.0: sat = true
		if i == 1500: g.place.gust(1.0)
	check(sat, "a butterfly sits down on a leaf")
	check(open > 0.95, "a flower opens beside her while she stands still")
	check(leaves > 0 and leaves <= 10, "leaves come loose: %d at once at most" % leaves)
	check(h._plants.filter(func(p: Dictionary) -> bool: return p.taken).size() <= 4, "no place stays taken")
	# near Baghdev the air stands
	g = await _open("chapter4")
	g.silent = true
	var was: float = g.place.air.newest().age
	g.place.gust(1.0)
	for i in 60 * 30: await process_frame; if not g.silent: g.silent = true
	check(g.place.air.newest().age > was and g.place.air.level < 0.45 and g.place.breeze < 0.01 and not g.habits.visible, "near Baghdev no gust comes, and nothing new flies or falls")
	quit(bad)
