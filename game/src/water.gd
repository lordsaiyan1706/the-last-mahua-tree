class_name Water
extends Node2D
## A body of water. The node stands at its top left corner; [member size] reaches the bed. Can rise, clear, flow and kill.

@export var size := Vector2(1000, 600)
@export var life := 1.0
@export var flow := 0.0
@export var foul := false                # the grey water: she cannot swim in it
@export var mirror := 0.55
@export var murk := 0.0011               # how fast it swallows light
var _paint := ShaderMaterial.new()
var _sheets := Node2D.new()
var _splash := Vector3(0, 9, 0)


func _ready() -> void:
	add_to_group(&"water")
	_paint.shader = load("res://shaders/water.gdshader")
	_paint.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	_paint.set_shader_parameter(&"mirror", mirror)
	_paint.set_shader_parameter(&"murk", murk)
	_sheets.top_level = true                 # the shape stays with the bed; only the surface moves, in the shader
	_sheets.z_index = 0
	add_child(_sheets)


## Cuts the water to the bed and round the rocks. highest: the highest its surface will ever stand.
func cut(line: Array, rocks: Array, highest: float) -> void:
	var from := global_position.x
	var to := from + size.x
	var shape := PackedVector2Array([Vector2(from, highest - 40.0)])
	for p: Array in line: if p[0] > from and p[0] < to: shape.append(Vector2(p[0], p[1] + 7.0))
	shape.append(Vector2(to, highest - 40.0))
	var pieces: Array[PackedVector2Array] = [shape]
	for r: Array in rocks:
		var hole := PackedVector2Array()
		for p: Array in r: hole.append(Vector2(p[0], p[1]))
		var left: Array[PackedVector2Array] = []
		for piece in pieces: left.append_array(Geometry2D.clip_polygons(piece, hole))
		pieces = left
	for piece in pieces:
		var sheet := Polygon2D.new()
		sheet.polygon = piece
		sheet.material = _paint
		_sheets.add_child(sheet)


## Far from the light: at x it is as dark as so many px deeper, and less and less beyond it (the hidden river of Chapter 2).
func sink(x: float, deeper: float) -> void: _paint.set_shader_parameter(&"sunk", Vector2(x, deeper))


func surface() -> float: return global_position.y


func holds(at: Vector2) -> bool: return at.x > global_position.x and at.x < global_position.x + size.x and at.y > global_position.y and at.y < global_position.y + size.y


## Moves the surface, keeping the bed where it is.
func set_level(y: float) -> void:
	size.y += position.y - y
	position.y = y


func splash(x: float, strength: float) -> void: _splash = Vector3(x, 0, strength)


func _process(delta: float) -> void:
	_splash.y += delta
	var view := get_viewport()
	var zoom := view.get_camera_2d().zoom.y if view.get_camera_2d() != null else 1.0
	for v: Array in [[&"surface", global_position.y], [&"px", zoom / view.get_visible_rect().size.y], [&"life", life], [&"flow", flow], [&"splash", _splash]]: _paint.set_shader_parameter(v[0], v[1])
