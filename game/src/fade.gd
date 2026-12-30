class_name Fade
extends CanvasLayer
## The chase. A front of grey that follows her through the forest; trees die and fall as it arrives.
## What it is and where it comes from is not said: that belongs to the story still to be decided.

signal caught

const FAR := 1050.0                      # where it appears, behind her
const NEAR := 410.0                      # where it settles while she runs well: well inside the picture
var x := -1e6
var running := false
var power := 0.0                         # 0 unseen, 1 fully there
var world: ForestWorld
var _speed := 0.0
var flood := INF                         # world height of what rises from below, where a chapter lets it
var swift := 1.0                         # how much faster it comes when she rides
var _front: ColorRect
var _paint: ShaderMaterial
var _ash: CPUParticles2D
var _fallen := {}


func setup(forest: ForestWorld, cloud: Texture2D) -> void:
	world = forest
	layer = 4
	_paint = ShaderMaterial.new()
	_paint.shader = load("res://shaders/fade.gdshader")
	_paint.set_shader_parameter(&"cloud", cloud)
	_front = ColorRect.new()
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.material = _paint
	_front.hide()
	add_child(_front)
	_ash = CPUParticles2D.new()
	_ash.texture = forest.dot
	_ash.emitting = false
	_ash.amount = 90
	_ash.lifetime = 2.2
	_ash.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ash.emission_rect_extents = Vector2(90, 620)
	_ash.direction = Vector2(1, -0.15)
	_ash.spread = 24.0
	_ash.gravity = Vector2(0, 40)
	_ash.initial_velocity_min = 380.0
	_ash.initial_velocity_max = 760.0
	_ash.scale_amount_min = 0.05
	_ash.scale_amount_max = 0.22
	_ash.color = Color(0.75, 0.73, 0.70, 0.8)
	forest.add_child(_ash)


func start() -> void:
	running = true
	x = world.traveller.position.x - FAR
	_speed = 0.0
	_ash.emitting = true
	Sound.play(&"roar", 0.95)


## A light holds it: it draws back and is gone.
func hold_back() -> void:
	if not running: return
	running = false
	_ash.emitting = false
	Sound.play(&"held", 0.95)


func reset() -> void:
	running = false
	power = 0.0
	x = -1e6
	flood = INF
	_ash.emitting = false
	_front.hide()
	for t: Node2D in _fallen: t.rotation = _fallen[t]
	_fallen.clear()
	for c in get_tree().get_nodes_in_group(&"crumble"): (c as Crumble).reset()


func _physics_process(delta: float) -> void:
	if not running: return
	var gap := world.traveller.position.x - x
	# far behind it hurries, close behind it hesitates a little: always felt, seldom unfair. Standing still is always fatal.
	_speed = move_toward(_speed, 300.0 + maxf(0.0, gap - 100.0) * 130.0 / (NEAR - 100.0), 420.0 * delta)
	x += _speed * swift * (0.82 if Journey.easy else 1.0) * delta
	for c: Crumble in get_tree().get_nodes_in_group(&"crumble"): if c.position.x < x - 60.0: c.drop()
	for t: Node2D in get_tree().get_nodes_in_group(&"topple"):
		if t.position.x > x + 130.0 or _fallen.has(t): continue
		_fallen[t] = t.rotation
		var fall := t.create_tween()
		fall.tween_property(t, ^"rotation", t.rotation + float(t.get_meta(&"way")) * 1.25, 1.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		Sound.play(&"fall", 0.8, randf_range(0.9, 1.1))
	if gap < 34.0 or world.traveller.position.y > flood + 60.0:
		running = false
		caught.emit()


func _process(delta: float) -> void:
	power = move_toward(power, 1.0 if running else 0.0, delta * (0.9 if running else 0.5))
	if not running and power > 0.0: x -= 520.0 * delta
	_front.visible = power > 0.0
	if not _front.visible: return
	var wide := world.get_viewport_rect().size.x
	_ash.position = Vector2(x + 40.0, world.camera.position.y)
	_paint.set_shader_parameter(&"edge", (x - world.camera.get_screen_center_position().x) * world.camera.zoom.x / wide + 0.5)
	_paint.set_shader_parameter(&"power", power)
	_paint.set_shader_parameter(&"flood", 9.0 if flood == INF else (flood - world.camera.get_screen_center_position().y) * world.camera.zoom.y / world.get_viewport_rect().size.y + 0.5)
	_paint.set_shader_parameter(&"scroll", world.camera.position.x / 1080.0)
