# No class_name on purpose: see bloom.gd.
extends Node
## The air of a level as something with a body (0.84): mist between the rows of trees and round her feet, light that falls between the trunks, and leaves that a gust carries
## through the picture. One of these for every level; it finds the rows of trees by itself. Near Baghdev it is not there (wall_on).

const LAYERS := [["Far", 0.66, 0.60, 420.0, 60.0, 0.0], ["Near", 0.40, 0.50, 300.0, 10.0, 0.0], ["", 0.0, 0.46, 110.0, -20.0, 1.0]]          # before which row, depth, how thick, how high, how far above the ground, does it part
## How much there is of it: thick where water or night is, thin on the ridge and in the dry year.
const MUCH := {&"chapter1": 1.0, &"lamps": 1.1, &"chapter2": 1.15, &"stairs": 1.2, &"chapter3": 1.05, &"ridge": 0.55, &"chapter4": 1.0, &"garden": 1.1, &"chapter5": 0.9, &"well": 0.5, &"chapter6": 0.8}
const SHAFTS := {&"chapter1": 0.60, &"lamps": 0.26, &"chapter2": 0.52, &"stairs": 0.55, &"chapter3": 0.62, &"ridge": 0.30, &"chapter4": 0.24, &"garden": 0.34, &"chapter5": 0.44, &"well": 0.34, &"chapter6": 0.30}
static var _cloud: NoiseTexture2D
var world: Node2D
var _rows: Array[ColorRect] = []
var _shafts: ColorRect
var _leaves: Array[CPUParticles2D] = []
var _gust: Dictionary = {}


func _ready() -> void:
	if _cloud == null:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.010
		n.fractal_octaves = 4
		_cloud = NoiseTexture2D.new()
		_cloud.width = 512
		_cloud.height = 512
		_cloud.seamless = true
		_cloud.generate_mipmaps = true
		_cloud.noise = n
	if Graphics.now.air == 0: return
	var much: float = MUCH.get(StringName(str(world.get(&"key"))), 0.8)
	for l: Array in LAYERS:
		var before := world.get_node_or_null(NodePath(l[0])) if l[0] != "" else null
		if l[0] != "" and before == null: continue
		var r := _sheet("res://shaders/veil.gdshader")
		var m := r.material as ShaderMaterial
		m.set_shader_parameter(&"cloud", _cloud)
		m.set_shader_parameter(&"depth", l[1])
		m.set_shader_parameter(&"density", l[2] * much)
		m.set_shader_parameter(&"high", l[3])
		m.set_shader_parameter(&"lift", l[4])
		m.set_shader_parameter(&"parts", l[5])
		m.set_shader_parameter(&"below", 46.0 if l[5] > 0.0 else 340.0)
		world.add_child(r)
		if before != null: world.move_child(r, before.get_index())
		else: world.move_child(r, (world.traveller as Node).get_index() + 1)
		_rows.append(r)
	var near := world.get_node_or_null(^"Near")
	if near != null:
		_shafts = _sheet("res://shaders/through_trees.gdshader")
		(_shafts.material as ShaderMaterial).set_shader_parameter(&"strength", SHAFTS.get(StringName(str(world.get(&"key"))), 0.35))
		world.add_child(_shafts)
		world.move_child(_shafts, near.get_index() + 1)


func _sheet(shader: String) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = ShaderMaterial.new()
	(r.material as ShaderMaterial).shader = load(shader)
	return r


func _process(_delta: float) -> void:
	var view := world.get_viewport_rect().size / (world.camera as Camera2D).zoom
	var eye: Vector2 = (world.camera as Camera2D).get_screen_center_position()
	for r in _rows + ([_shafts] as Array[ColorRect] if _shafts != null else [] as Array[ColorRect]):
		r.size = view * 1.16
		r.position = eye - r.size * 0.5
	for r in _rows: (r.material as ShaderMaterial).set_shader_parameter(&"eye", eye)
	var g: Dictionary = world.place.air.newest()
	if g.force > 0.25 and g.age < 1.0 and not is_same(g, _gust) and not world.place.air.shelter > 0.4 and world.place.life > 0.2: _gust = g; _blow(g, view, eye)


## What a gust takes along: from one side of the picture to the other, tumbling.
func _blow(g: Dictionary, view: Vector2, eye: Vector2) -> void:
	await world.get_tree().create_timer(1.1, false).timeout
	if not is_inside_tree(): return
	var p: CPUParticles2D = null
	for q in _leaves: if not q.emitting: p = q
	if p == null:
		p = CPUParticles2D.new()
		p.texture = (world.get_node(^"FallingLeaves") as CPUParticles2D).texture if world.has_node(^"FallingLeaves") else world.dot
		p.one_shot = true
		p.explosiveness = 0.25
		p.lifetime = 2.6
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.spread = 13.0
		p.damping_min = 20.0
		p.damping_max = 90.0
		p.angular_velocity_min = -420.0
		p.angular_velocity_max = 420.0
		p.angle_max = 360.0
		p.scale_amount_min = 0.35
		p.scale_amount_max = 0.95
		var fade := Gradient.new()
		fade.set_color(0, Color(1, 1, 1, 0.0))
		fade.add_point(0.12, Color(1, 1, 1, 0.9))
		fade.add_point(0.8, Color(1, 1, 1, 0.8))
		fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0.0))
		p.color_ramp = fade
		p.emitting = false
		world.add_child(p)
		world.move_child(p, (world.traveller as Node).get_index() + 1)
		_leaves.append(p)
	p.amount = int(10 + 22 * g.force)
	p.position = Vector2(eye.x - g.way * view.x * 0.56, eye.y - view.y * 0.05)
	p.emission_rect_extents = Vector2(60, view.y * 0.42)
	p.direction = Vector2(g.way, 0.05)
	p.initial_velocity_min = 620.0 + 260.0 * g.force
	p.initial_velocity_max = 1150.0 + 420.0 * g.force
	p.gravity = Vector2(0, 90)
	p.color = Color(0.86, 0.66, 0.34).lerp(world.mood(eye.x).near, 0.35)
	p.restart()
