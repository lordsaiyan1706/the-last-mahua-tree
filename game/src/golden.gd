extends Node2D
## The evolved forest: golden woodland, the Mahua's glade, then the old root vaults.
## Holds the light together: air colour, sun, light pools, and how all of it falls on the Traveller.
## Press V to compare with the first version of this place (scenes/forest.tscn).

const WIDTH := 6144.0
const MIDDLE := 3000.0                  # layers line up as placed when the camera is here

## Where sun reaches the ground: x, half width, strength.
@export var pools: Array[Vector3] = [Vector3(640, 230, 1.0), Vector3(1240, 210, 0.95), Vector3(1840, 150, 0.7), Vector3(2560, 260, 1.0), Vector3(3240, 340, 1.0), Vector3(3790, 130, 0.5), Vector3(4730, 170, 0.35)]
@export var follow := 5.0
@export var look_ahead := 130.0

const GOLD := {near = Color("ffd27a"), away = Color("6b6230"), shade = Color(0.74, 0.74, 0.66), sun = Vector2(0.64, 0.30)}
const OLD := {near = Color("ea8436"), away = Color("173a37"), shade = Color(0.66, 0.70, 0.68), sun = Vector2(0.52, 0.52)}
const SUNLIT := Color(1.20, 1.06, 0.80)

var bloom := 1.0
var _bloom_goal := 1.0
var _zoom := 1.25                       # the player's own zoom; places widen it (see _framing)
var _ahead := 0.0
var _height := 0.0
var _still := false
var _layers: Array[Node2D] = []
var _ground := PackedVector2Array()
var _log := PackedVector2Array()
var _lamps: Array[Vector2] = []
var _shadow: Sprite2D
var _feet: Array[Sprite2D] = []
var _dust: CPUParticles2D
var _dot: Texture2D

@onready var camera: Camera2D = $Camera
@onready var traveller: Traveller = $Traveller


func _ready() -> void:
	var book: Dictionary = (load("res://assets/environment/golden/pieces.json") as JSON).data
	_ground = _points(book.lines.ground)
	_log = _points(book.lines.log)
	($Bodies/Ground as CollisionPolygon2D).polygon = _solid(_ground, 700.0)
	($LogBody/Shape as CollisionPolygon2D).polygon = _solid(_log, 24.0)
	_dot = ($Pollen as CPUParticles2D).texture
	for child in get_children():
		if child.has_meta(&"depth"): _layers.append(child)
	_light_pools()
	_shadows()
	traveller.puppet.ground_height = ground_height
	traveller.puppet.reset_cloth()
	traveller.puppet.footstep.connect(_step)
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--bloom": bloom = value.to_float(); _bloom_goal = bloom
			"--zoom": _zoom = value.to_float()
			"--x": _place(value.to_float())
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); _still = true
			"--shot": _screenshot(value)
			"--demo":
				var demo: Node = (load("res://src/demo.gd") as GDScript).new()
				if value != "--demo": demo.set(&"plan", demo.get(&"GOLDEN")[StringName(value)])
				add_child(demo)
	if Controls.carry_x >= 0.0: _place(Controls.carry_x * WIDTH)
	_height = traveller.position.y
	camera.zoom = Vector2.ONE * _zoom * _framing()
	if not _still: camera.position = _goal()
	_apply()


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


## Height of whatever surface she is on: the path, the log or the stump.
func ground_height(x: float) -> float:
	var best := _height_on(_ground, x)
	if x > _log[0].x and x < _log[-1].x:
		var over := _height_on(_log, x)
		if absf(over - traveller.position.y) < absf(best - traveller.position.y): best = over
	var cut := ($StumpBody/Shape as CollisionShape2D).global_position
	if absf(x - cut.x) < 122.0 and absf(cut.y - 10.0 - traveller.position.y) < 30.0: best = cut.y - 10.0
	return best


func _height_on(line: PackedVector2Array, x: float) -> float:
	var step := (line[-1].x - line[0].x) / (line.size() - 1)
	var i := clampi(int((x - line[0].x) / step), 0, line.size() - 2)
	while i > 0 and line[i].x > x: i -= 1
	while i < line.size() - 2 and line[i + 1].x < x: i += 1
	return remap(x, line[i].x, line[i + 1].x, line[i].y, line[i + 1].y)


func _place(x: float) -> void:
	traveller.position = Vector2(x, _height_on(_ground, x) - 1.0)
	if x > _log[2].x and x < _log[-3].x: traveller.position.y = _height_on(_log, x) - 1.0
	traveller.puppet.reset_cloth()


# ------------------------------------------------------------------ light

func _spot(at: Vector2, size: Vector2, colour: Color, before: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _dot
	s.position = at
	s.scale = size / 32.0
	s.modulate = colour
	add_child(s)
	move_child(s, before.get_index())
	return s


func _light_pools() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for p in pools:
		var y := _height_on(_ground, p.x)
		if p.x > _log[0].x and p.x < _log[-1].x: y = _height_on(_log, p.x)
		var old := smoothstep(3700.0, 4400.0, p.x)
		var c := Color("ffc868").lerp(Color("ff8a3c"), old)
		c.a = 0.34 * p.z
		var s := _spot(Vector2(p.x, y + 16.0), Vector2(p.y * 1.5, 62.0), c, traveller)
		s.rotation = atan2(_height_on(_ground, p.x + 60.0) - _height_on(_ground, p.x - 60.0), 120.0)
		s.material = add
		c.a = 0.10 * p.z
		_spot(Vector2(p.x + 40.0, y - 150.0), Vector2(p.y * 0.9, 330.0), c, traveller).material = add      # lit air above it
		_shaft(p, y)
	for n in $Path.get_children():
		if n.name.begins_with("SeedLamp"):
			var at: Vector2 = (n as Node2D).position + Vector2(2.0, 474.0) * (n as Node2D).scale.abs()
			_lamps.append(at)
			_spot(at, Vector2(230, 230), Color(1.0, 0.50, 0.16, 0.55), traveller).material = add
			_spot(Vector2(at.x, _height_on(_ground, at.x) + 12.0), Vector2(320, 50), Color(1.0, 0.50, 0.16, 0.42), traveller).material = add


## The shaft that belongs to a pool: falls from the upper right and ends on the lit ground.
func _shaft(p: Vector3, y: float) -> void:
	var beam := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/rays.gdshader")
	m.set_shader_parameter(&"strength", 0.34 * p.z)
	m.set_shader_parameter(&"count", 1.7)
	m.set_shader_parameter(&"slant", 0.62)
	m.set_shader_parameter(&"seed", p.x * 0.01)
	beam.material = m
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beam.size = Vector2(p.y * 3.4, 1250.0)
	beam.position = Vector2(p.x - p.y * 1.25, y - 1180.0)
	add_child(beam)
	move_child(beam, traveller.get_index())


func _shadows() -> void:
	_shadow = _spot(Vector2.ZERO, Vector2(74, 15), Color(0.03, 0.04, 0.02, 0.7), traveller)
	for i in 2: _feet.append(_spot(Vector2.ZERO, Vector2(24, 7), Color(0.02, 0.02, 0.01, 0.8), traveller))
	_dust = CPUParticles2D.new()
	_dust.texture = ($FallingLeaves as CPUParticles2D).texture
	_dust.emitting = false
	_dust.one_shot = true
	_dust.explosiveness = 1.0
	_dust.amount = 4
	_dust.lifetime = 0.7
	_dust.direction = Vector2(0, -1)
	_dust.spread = 65.0
	_dust.gravity = Vector2(0, 260)
	_dust.initial_velocity_min = 40.0
	_dust.initial_velocity_max = 110.0
	_dust.angular_velocity_min = -300.0
	_dust.angular_velocity_max = 300.0
	_dust.scale_amount_min = 0.10
	_dust.scale_amount_max = 0.22
	_dust.color = Color(0.72, 0.56, 0.30)
	add_child(_dust)
	move_child(_dust, traveller.get_index() + 1)


func _step(foot: int, strength: float) -> void:
	if strength < 0.7: return
	_dust.position = traveller.puppet.foot_world[foot]
	_dust.restart()


## 0..1: how much sun falls at a place.
func sun_at(x: float) -> float:
	var s := 0.0
	for p in pools: s = maxf(s, p.z * exp(-pow((x - p.x) / p.y, 2.0)))
	return s


func _light_the_traveller() -> void:
	var x := traveller.position.x
	var old := smoothstep(3700.0, 4400.0, x)
	var sun := sun_at(x) * lerpf(0.55, 1.0, bloom)
	var shade: Color = (GOLD.shade as Color).lerp(OLD.shade, old)
	var c := shade.lerp(SUNLIT, sun * lerpf(1.0, 0.6, old))
	var edge := Color("ffd890").lerp(Color("ff9a4a"), old)
	edge.a = 0.62 + 0.38 * sun
	var way := Vector2(0.55, -0.83)
	for lamp in _lamps:
		var d := lamp - (traveller.position + Vector2(0, -110))
		var near := exp(-d.length_squared() / (230.0 * 230.0))
		c += Color(0.62, 0.30, 0.08) * near
		edge.a = maxf(edge.a, near)
		way = way.lerp(d.normalized(), clampf(near * 1.4, 0.0, 1.0))
	var pale := Color("e9d9b8").lerp((GOLD.away as Color).lerp(OLD.away, old), 0.52)
	pale.a = 0.62
	traveller.puppet.light(c, edge, pale, way)
	# contact: one soft shadow for the body, a darker one under each foot
	var ground := ground_height(x)
	var up := clampf((ground - traveller.position.y) / 240.0, 0.0, 1.0)
	var slope := atan2(ground_height(x + 20.0) - ground_height(x - 20.0), 40.0)
	_shadow.position = Vector2(x - 12.0 - 26.0 * up, ground + 6.0)
	_shadow.rotation = slope
	_shadow.modulate.a = (0.40 + 0.34 * sun) * (1.0 - up * 0.8) * (0.0 if traveller.climbing else 1.0)
	_shadow.scale = Vector2(74, 15) / 32.0 * (1.0 + up * 0.5)
	for i in 2:
		var f := traveller.puppet.foot_world[i]
		var g := ground_height(f.x)
		_feet[i].position = Vector2(f.x - 2.0, g + 4.0)
		_feet[i].rotation = slope
		_feet[i].modulate.a = 0.75 * exp(-maxf(0.0, g - f.y) / 9.0)


func _apply() -> void:
	var old := smoothstep(3500.0, 4500.0, camera.position.x)
	var well := lerpf(0.30, 1.0, bloom)
	var near: Color = Color("c4bd9c").lerp(GOLD.near, well).lerp(OLD.near, old)
	var away: Color = Color("56605a").lerp(GOLD.away, well).lerp(OLD.away, old)
	var drift := (camera.position.x - MIDDLE) * -0.00005
	RenderingServer.global_shader_parameter_set(&"haze_near_sun", near.srgb_to_linear())
	RenderingServer.global_shader_parameter_set(&"haze_away", away.srgb_to_linear())
	RenderingServer.global_shader_parameter_set(&"sun_on_screen", (GOLD.sun as Vector2).lerp(OLD.sun, old) + Vector2(drift, 0.0))
	RenderingServer.global_shader_parameter_set(&"walker", Vector3(traveller.position.x, traveller.position.y, clampf(absf(traveller.velocity.x) / 430.0, 0.0, 1.0)))
	for l in _layers:
		var depth: float = l.get_meta(&"depth")
		l.position = Vector2((camera.position.x - MIDDLE) * depth, (camera.position.y - 1080.0) * depth * 0.55)
	var m := $Path/Mahua
	_uniform(m.get_node(^"Wood"), &"life", smoothstep(0.0, 0.5, bloom))
	_uniform(m.get_node(^"Crown"), &"opacity", smoothstep(0.25, 0.7, bloom))
	_uniform(m.get_node(^"Leaves"), &"opacity", smoothstep(0.3, 0.75, bloom))
	_uniform(m.get_node(^"Flowers"), &"opacity", smoothstep(0.65, 1.0, bloom))
	_uniform(m.get_node(^"DryLeaves"), &"opacity", 1.0 - smoothstep(0.2, 0.55, bloom))
	$Petals.emitting = bloom > 0.8
	_light_the_traveller()


func _uniform(sprite: Node, key: StringName, value: float) -> void:
	((sprite as Sprite2D).material as ShaderMaterial).set_shader_parameter(key, value)


# ------------------------------------------------------------------ camera

func _process(delta: float) -> void:
	if Input.is_action_just_pressed(&"bloom"): _bloom_goal = 0.0 if _bloom_goal > 0.5 else 1.0
	if Input.is_action_just_pressed(&"compare"): return Controls.compare(self, traveller.position.x / WIDTH)
	_zoom = clampf(_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.62, 3.0)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * _zoom * _framing(), 1.0 - exp(-1.6 * delta))
	if not _still:
		_ahead = lerpf(_ahead, traveller.facing * look_ahead * clampf(absf(traveller.velocity.x) / 300.0, 0.25, 1.0), 1.0 - exp(-1.8 * delta))
		# up and down only when she lands, climbs, or is about to leave the comfortable part of the frame
		var y := traveller.position.y
		if traveller.is_on_floor() or traveller.climbing: _height = lerpf(_height, y, 1.0 - exp(-4.0 * delta))
		else: _height = clampf(_height, y - 20.0, y + maxf(60.0, get_viewport_rect().size.y * 0.5 / camera.zoom.y + 170.0 / camera.zoom.x - 210.0))
		camera.position = camera.position.lerp(_goal(), 1.0 - exp(-follow * delta))
	bloom = move_toward(bloom, _bloom_goal, delta * 0.28)
	_apply()


## The camera steps back where there is something great to see: the Mahua, then the root vault.
func _framing() -> float:
	if _still: return 1.0
	var x := traveller.position.x
	var vault := smoothstep(4000.0, 4350.0, x) * (1.0 - smoothstep(5250.0, 5700.0, x))
	return lerpf(lerpf(1.0, 0.52, _near_tree()), 0.70, vault)


func _near_tree() -> float:
	var x := traveller.position.x
	return smoothstep(2150.0, 2650.0, x) * (1.0 - smoothstep(3450.0, 3900.0, x))


func _goal() -> Vector2:
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var p := Vector2(traveller.position.x + _ahead, _height - 190.0 / camera.zoom.x - 60.0 - 110.0 * _near_tree())
	return Vector2(clampf(p.x, half.x, maxf(half.x, WIDTH - half.x)), clampf(p.y, half.y - 200.0, maxf(half.y - 200.0, 1790.0 - half.y)))


func _screenshot(path: String) -> void:
	for i in 40: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("screenshot ", path, " ", error_string(Snapshot.save(get_viewport(), path)))
	get_tree().quit()
