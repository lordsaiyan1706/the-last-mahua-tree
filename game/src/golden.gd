extends ForestWorld
## The first piece of the evolved forest: golden woodland, the Mahua's glade, then the old root vaults. A place to try things.
## Press V to compare with the first version (scenes/forest.tscn). The real chapter is scenes/chapter1.tscn.

const POOLS: Array[Vector3] = [Vector3(640, 230, 1.0), Vector3(1240, 210, 0.95), Vector3(1840, 150, 0.7), Vector3(2560, 260, 1.0), Vector3(3240, 340, 1.0), Vector3(3790, 130, 0.5), Vector3(4730, 170, 0.35)]
const GOLD := {near = Color("e6b45c"), away = Color("3a4028"), shade = Color(0.74, 0.74, 0.66), sun = Vector2(0.64, 0.30), zoom = 1.0, lift = 0.0}
const OLD := {near = Color("e08038"), away = Color("122a2a"), shade = Color(0.66, 0.70, 0.68), sun = Vector2(0.52, 0.52), zoom = 0.70, lift = 0.0}

var bloom := 1.0
var showcase := false                    # behind the title screen: no player, no keys, a drifting camera
var _bloom_goal := 1.0
var _wander := 0.0


func _at(x: float, m: Dictionary, zoom := -1.0, lift := 0.0) -> Dictionary:
	var out := m.duplicate()
	out.x = x
	if zoom > 0.0: out.zoom = zoom
	out.lift = lift
	return out


func _ready() -> void:
	var book: Dictionary = (load("res://assets/environment/golden/pieces.json") as JSON).data
	var ground := _points(book.lines.ground)
	var trunk := _points(book.lines.log)
	($Bodies/Ground as CollisionPolygon2D).polygon = _solid(ground, 700.0)
	($LogBody/Shape as CollisionPolygon2D).polygon = _solid(trunk, 24.0)
	moods = [_at(2150, GOLD), _at(2650, GOLD, 0.52, 110.0), _at(3450, GOLD, 0.52, 110.0), _at(3800, GOLD), _at(4400, OLD), _at(5250, OLD), _at(5700, OLD, 1.0)]
	for p in POOLS:
		var line := trunk if p.x > trunk[0].x and p.x < trunk[-1].x else ground
		pools.append({x = p.x, y = _on(line, p.x), half = p.y, power = p.z, warm = smoothstep(3700.0, 4400.0, p.x), slope = atan2(_on(line, p.x + 60.0) - _on(line, p.x - 60.0), 120.0)})
	open_world()
	for n in $Path.get_children():
		if n.name.begins_with("SeedLamp"):
			var at: Vector2 = (n as Node2D).position + Vector2(2.0, 474.0) * (n as Node2D).scale.abs()
			add_lamp(at, _on(ground, at.x))
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--bloom": bloom = value.to_float(); _bloom_goal = bloom
			"--zoom": player_zoom = value.to_float()
			"--x": _place(value.to_float(), ground, trunk)
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); still = true
			"--shot": screenshot(value)
			"--demo":
				var demo: Node = (load("res://src/demo.gd") as GDScript).new()
				if value != "--demo": demo.set(&"plan", demo.get(&"GOLDEN")[StringName(value)])
				add_child(demo)
	if Controls.carry_x >= 0.0: _place(Controls.carry_x * width, ground, trunk)
	settle_camera()
	_tree()


func _points(from: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in from: out.append(Vector2(p[0], p[1]))
	return out


func _solid(line: PackedVector2Array, depth: float) -> PackedVector2Array:
	var body := line.duplicate()
	if depth > 100.0:
		body.append(Vector2(line[-1].x, 2200.0))
		body.append(Vector2(line[0].x, 2200.0))
	else:
		for i in range(line.size() - 1, -1, -1): body.append(line[i] + Vector2(0.0, depth))
	return body


func _on(line: PackedVector2Array, x: float) -> float:
	for i in line.size() - 1:
		if line[i + 1].x >= x: return remap(x, line[i].x, line[i + 1].x, line[i].y, line[i + 1].y)
	return line[-1].y


func _place(x: float, ground: PackedVector2Array, trunk: PackedVector2Array) -> void:
	traveller.position = Vector2(x, _on(trunk if x > trunk[2].x and x < trunk[-3].x else ground, x) - 1.0)
	traveller.puppet.reset_cloth()


func _tree() -> void:
	sunlight = lerpf(0.55, 1.0, bloom)
	MahuaTree.show_life($Path/Mahua, bloom)
	$Petals.emitting = bloom > 0.8


func _process(delta: float) -> void:
	if showcase:
		_wander += delta
		traveller.hide()
		_shadow.hide()
		for f in _feet: f.hide()
		traveller.held = true
		traveller.position.x = 3000.0
		camera.zoom = Vector2.ONE * (0.66 + 0.02 * sin(_wander * 0.13)) * closer()
		camera.position = Vector2(2860.0 + 150.0 * sin(_wander * 0.07), 830.0 + 24.0 * sin(_wander * 0.11))
		_tree()
		return update_air()
	if Input.is_action_just_pressed(&"bloom"): _bloom_goal = 0.0 if _bloom_goal > 0.5 else 1.0
	if Input.is_action_just_pressed(&"compare"): return Controls.compare(self, traveller.position.x / width)
	player_zoom = clampf(player_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.62, 3.0)
	bloom = move_toward(bloom, _bloom_goal, delta * 0.28)
	move_camera(delta)
	_tree()
	update_air()


func mood(x: float) -> Dictionary:
	var m := super(x).duplicate()
	var well := lerpf(0.30, 1.0, bloom)
	m.near = Color("c4bd9c").lerp(m.near, well)
	m.away = Color("56605a").lerp(m.away, well)
	return m
