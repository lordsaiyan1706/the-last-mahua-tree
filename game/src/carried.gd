# No class_name on purpose: see bloom.gd.
extends Node
## What a gust takes along: leaves that go through the picture (0.84). Nothing else: the sheets of mist and the light between the trunks that were here in 0.84 are gone
## (0.85). The lead did not want them, and the light read the screen before she was painted, so that the water behind it showed a picture without her.

var world: Node2D
var _leaves: Array[CPUParticles2D] = []
var _gust: Dictionary = {}


func _process(_delta: float) -> void:
	var g: Dictionary = world.place.air.newest()
	if g.force > 0.25 and g.age < 1.0 and not is_same(g, _gust) and not world.place.air.shelter > 0.4 and world.place.life > 0.2:
		_gust = g
		_blow(g, world.get_viewport_rect().size / (world.camera as Camera2D).zoom, (world.camera as Camera2D).get_screen_center_position())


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
