extends Node2D
## The FIRST version of the forest, kept unchanged for comparison. The current one is golden.gd. Press V to switch.

const MIDDLE := 2048.0               # camera x at which the layers line up as painted
const WIDTH := 4096.0

## How far each layer lags behind the camera: 1 = pinned to the sky, 0 = on the path, below 0 = in front of it.
@export var depths := {^"Sky": 0.92, ^"Far": 0.62, ^"Mid": 0.30, ^"Front": -0.28}
@export var follow := 5.0
@export var look_ahead := 120.0

var bloom := 1.0
var _bloom_goal := 1.0
var _zoom := 1.25
var _ahead := 0.0
var _line := PackedVector2Array()
var _height := 0.0                   # the camera's idea of her height: ignores ordinary jumps
var _still := false                  # fixed camera for screenshots

@onready var camera: Camera2D = $Camera
@onready var traveller: Traveller = $Traveller


func _ready() -> void:
	for p: Array in (load("res://assets/environment/forest/ground_line.json") as JSON).data: _line.append(Vector2(p[0], p[1]))
	var body := _line.duplicate()
	body.append(Vector2(WIDTH + 40.0, 2100.0))
	body.append(Vector2(-40.0, 2100.0))
	($Path/Shape as CollisionPolygon2D).polygon = body
	traveller.puppet.ground_height = ground_height
	traveller.puppet.reset_cloth()
	($Vine as Area2D).body_entered.connect(func(b: Node2D) -> void: if b == traveller: traveller.climbable = $Vine)
	($Vine as Area2D).body_exited.connect(func(b: Node2D) -> void: if b == traveller: traveller.climbable = null)
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--bloom": bloom = value.to_float(); _bloom_goal = bloom
			"--zoom": _zoom = value.to_float()
			"--x": traveller.position.x = value.to_float(); _place()
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); _still = true
			"--shot": _screenshot(value)
			"--demo": add_child((load("res://src/demo.gd") as GDScript).new())
	if Controls.carry_x >= 0.0: traveller.position.x = Controls.carry_x * WIDTH; _place()
	camera.zoom = Vector2.ONE * _zoom
	_height = traveller.position.y
	if not _still: camera.position = _goal()
	_apply()


func ground_height(x: float) -> float:
	var step := (_line[-1].x - _line[0].x) / (_line.size() - 1)
	var i := clampi(int((x - _line[0].x) / step), 0, _line.size() - 2)
	while i > 0 and _line[i].x > x: i -= 1
	while i < _line.size() - 2 and _line[i + 1].x < x: i += 1
	return remap(x, _line[i].x, _line[i + 1].x, _line[i].y, _line[i + 1].y)


func _place() -> void:
	traveller.position.y = ground_height(traveller.position.x) - 1.0
	traveller.puppet.reset_cloth()
	_height = traveller.position.y


func _process(delta: float) -> void:
	if Input.is_action_just_pressed(&"compare"): return Controls.compare(self, traveller.position.x / WIDTH)
	if Input.is_action_just_pressed(&"bloom"): _bloom_goal = 0.0 if _bloom_goal > 0.5 else 1.0
	_zoom = clampf(_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.62, 3.0)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * _zoom, 1.0 - exp(-5.0 * delta))
	if not _still:
		_ahead = lerpf(_ahead, traveller.facing * look_ahead * clampf(absf(traveller.velocity.x) / 300.0, 0.25, 1.0), 1.0 - exp(-1.8 * delta))
		# up and down only when she lands, climbs, or is about to leave the comfortable part of the frame
		var y := traveller.position.y
		if traveller.is_on_floor() or traveller.climbing: _height = lerpf(_height, y, 1.0 - exp(-4.0 * delta))
		else: _height = clampf(_height, y - 20.0, y + maxf(60.0, get_viewport_rect().size.y * 0.5 / camera.zoom.y + 170.0 / camera.zoom.x - 210.0))
		camera.position = camera.position.lerp(_goal(), 1.0 - exp(-follow * delta))
	bloom = move_toward(bloom, _bloom_goal, delta * 0.28)
	_apply()


func _goal() -> Vector2:
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var p := Vector2(traveller.position.x + _ahead, _height - 170.0 / camera.zoom.x - 60.0)
	return Vector2(clampf(p.x, half.x, maxf(half.x, WIDTH - half.x)), clampf(p.y, half.y, maxf(half.y, 1800.0 - half.y)))


func _apply() -> void:
	for path: NodePath in depths: (get_node(path) as Node2D).position.x = (camera.position.x - MIDDLE) * depths[path]
	# Colour returns first, then leaves, then flowers.
	($Mahua/Wood.material as ShaderMaterial).set_shader_parameter(&"life", smoothstep(0.0, 0.5, bloom))
	_opacity($Mahua/CrownBack, smoothstep(0.25, 0.7, bloom))
	_opacity($Mahua/Leaves, smoothstep(0.3, 0.75, bloom))
	_opacity($Mahua/Flowers, smoothstep(0.65, 1.0, bloom))
	_opacity($Mahua/DryLeaves, 1.0 - smoothstep(0.2, 0.55, bloom))
	$Petals.emitting = bloom > 0.8


func _opacity(sprite: Sprite2D, value: float) -> void:
	(sprite.material as ShaderMaterial).set_shader_parameter(&"opacity", value)


func _screenshot(path: String) -> void:
	for i in 40: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("screenshot ", path, " ", error_string(Snapshot.save(get_viewport(), path)))
	get_tree().quit()
