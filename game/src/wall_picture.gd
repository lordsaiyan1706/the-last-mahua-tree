# No class_name on purpose: see bloom.gd.
extends ColorRect
## What is seen while a place is loading: a wall in lamplight, and somebody we do not see paints a picture on it. How far the picture is, is how far
## the loading is. Pictures: art/studio/wall_pictures.py.

const FOLDER := "res://assets/ui/walls/"
var goal := 0.0                          # how much should be painted by now
var pace := 0.9                          # at most this much a second
var shown := 0.0
var name_of_place: Label
var _paint := ShaderMaterial.new()
var leaving := false                     # the place is there: the name goes first, so that it never stands over the words of the forest
var _lit := 0.0
var _name_lit := 0.0
var _time := 0.0


## there: tells whether a file can be opened at all (just after an update it may not have been prepared yet).
func set_up(place: String, words: String, there: Callable) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	color = Color(0.03, 0.022, 0.018)
	for f: String in ["wall.webp", place + ".webp", place + "_order.png"]: if not there.call(FOLDER + f): return
	_paint.shader = load("res://shaders/wall_picture.gdshader")
	_paint.set_shader_parameter(&"wall", load(FOLDER + "wall.webp"))
	_paint.set_shader_parameter(&"picture", load(FOLDER + place + ".webp"))
	_paint.set_shader_parameter(&"order", load(FOLDER + place + "_order.png"))
	_paint.set_shader_parameter(&"light", 0.0)
	_paint.set_shader_parameter(&"linear", Graphics.linear())
	material = _paint
	if words == "": return
	name_of_place = Label.new()
	name_of_place.text = words
	name_of_place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_of_place.add_theme_font_override(&"font", load("res://assets/fonts/Alegreya.ttf"))
	name_of_place.add_theme_font_size_override(&"font_size", 62)
	name_of_place.add_theme_color_override(&"font_color", Color(0.98, 0.90, 0.74))
	name_of_place.add_theme_color_override(&"font_outline_color", Color(0.05, 0.03, 0.02, 0.75))
	name_of_place.add_theme_constant_override(&"outline_size", 14)
	name_of_place.modulate.a = 0.0
	add_child(name_of_place)


func finished() -> bool: return shown >= 1.0 or material == null


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)                              # a hitch in the loading must not make the picture jump
	_time += delta
	_lit = move_toward(_lit, 1.0, delta * 2.6)
	shown = move_toward(shown, goal, delta * pace)
	if material == null: return
	_paint.set_shader_parameter(&"view", size)
	_paint.set_shader_parameter(&"shown", shown)
	_paint.set_shader_parameter(&"light", _lit)
	_paint.set_shader_parameter(&"flicker", 1.0 + 0.030 * sin(_time * 7.3) * sin(_time * 3.1) + 0.022 * sin(_time * 12.7))
	if name_of_place != null:
		_name_lit = move_toward(_name_lit, 0.0 if leaving else 1.0, delta * (6.0 if leaving else 2.6))
		name_of_place.modulate.a = _name_lit
		name_of_place.size.x = size.x
		name_of_place.position = Vector2(0.0, size.y * 0.5 + 338.0)
