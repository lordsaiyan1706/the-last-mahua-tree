extends Node2D
## Look-development scene: every painted layer, in the engine, at game scale.
## Left/Right or A/D: walk the camera. Up/Down or mouse wheel: zoom. Space: let the Mahua fade or bloom.

const REFERENCE_X := 2048.0          # camera x at which the layers line up as painted
const PATH_RANGE := Vector2(1560, 2536)

## How far each layer lags behind the camera: 1 = pinned to the sky, 0 = on the path, below 0 = in front of it.
@export var depths := {^"Sky": 0.92, ^"Far": 0.62, ^"Mid": 0.30, ^"Front": -0.28}

var bloom := 1.0
var _bloom_goal := 1.0
var _zoom_goal := 0.62
var _drift := true

@onready var camera: Camera2D = $Camera


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--bloom="):
			bloom = arg.get_slice("=", 1).to_float()
			_bloom_goal = bloom
		elif arg.begins_with("--x="):
			camera.position.x = arg.get_slice("=", 1).to_float()
			_drift = false
		elif arg.begins_with("--y="):
			camera.position.y = arg.get_slice("=", 1).to_float()
		elif arg.begins_with("--zoom="):
			_zoom_goal = arg.get_slice("=", 1).to_float()
			camera.zoom = Vector2.ONE * _zoom_goal
		elif arg.begins_with("--shot="):
			_screenshot(arg.get_slice("=", 1))
	_apply()


func _process(delta: float) -> void:
	var move := Input.get_axis(&"ui_left", &"ui_right")
	if move != 0.0:
		_drift = false
		camera.position.x += move * 620.0 * delta
	elif _drift:
		camera.position.x = REFERENCE_X + sin(Time.get_ticks_msec() * 0.00012) * 420.0
	_zoom_goal = clampf(_zoom_goal + Input.get_axis(&"ui_down", &"ui_up") * 0.5 * delta, 0.62, 1.4)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * _zoom_goal, 1.0 - exp(-5.0 * delta))
	var half := get_viewport_rect().size.x * 0.5 / camera.zoom.x
	camera.position.x = clampf(camera.position.x, minf(PATH_RANGE.x, half), maxf(PATH_RANGE.y, 4096.0 - half))
	bloom = move_toward(bloom, _bloom_goal, delta * 0.28)
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		_bloom_goal = 0.0 if _bloom_goal > 0.5 else 1.0
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: _zoom_goal += 0.06
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN: _zoom_goal -= 0.06


func _apply() -> void:
	for path: NodePath in depths:
		(get_node(path) as Node2D).position.x = (camera.position.x - REFERENCE_X) * depths[path]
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
	for i in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	# The HDR 2D viewport is linear. The window converts for display; a saved file has to be converted here.
	image.convert(Image.FORMAT_RGBF)
	var values := image.get_data().to_float32_array()
	for i in values.size():
		var v := clampf(values[i], 0.0, 1.0)
		values[i] = v * 12.92 if v < 0.0031308 else 1.055 * pow(v, 1.0 / 2.4) - 0.055
	image = Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_RGBF, values.to_byte_array())
	image.convert(Image.FORMAT_RGB8)
	var error := image.save_png(path)
	print("screenshot ", path, " ", error_string(error))
	get_tree().quit()
