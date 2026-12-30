# No class_name on purpose: see bloom.gd.
extends CanvasLayer
## Before the first picture of all: black, a small sign, two lines, and black again. A press ends it early; nothing on the screen says so.

const IVORY := Color("f1e4ca")
const IN := 1.4                          # seconds
const HOLD := 3.0
const OUT := 1.3
const DARK := 0.7                        # black before the story begins
var _sheet := Control.new()
var _seen := false
var _early := false


func _init() -> void:
	layer = 80                           # under the golden petal of the loading (90), which melts into this black
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	_sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sheet.modulate.a = 0.0
	add_child(_sheet)
	var sign := Control.new()
	sign.set_anchors_preset(Control.PRESET_CENTER)
	sign.draw.connect(_draw_sign.bind(sign))
	_sheet.add_child(sign)
	_line("USE HEADPHONES", 40, 9, 34.0, 1.0)
	_line("For the best experience.", 27, 1, 98.0, 0.62)


func _line(words: String, size: int, wide: int, down: float, clear: float) -> void:
	var font := FontVariation.new()
	font.base_font = load("res://assets/fonts/Alegreya.ttf")
	font.spacing_glyph = wide
	var l := Label.new()
	l.text = words
	l.add_theme_font_override(&"font", font)
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", Color(IVORY, clear))
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.offset_top = down
	_sheet.add_child(l)


## A thin bow and two cushions.
func _draw_sign(on: Control) -> void:
	var at := Vector2(0, -52)
	on.draw_arc(at, 40.0, PI * 1.02, PI * 1.98, 64, IVORY, 3.0, true)
	for way: float in [-1.0, 1.0]:
		on.draw_line(at + Vector2(way * 40.0, -2), at + Vector2(way * 40.0, 12), IVORY, 3.0, true)
		var cup := StyleBoxFlat.new()
		cup.bg_color = IVORY
		cup.set_corner_radius_all(7)
		cup.corner_detail = 12
		on.draw_style_box(cup, Rect2(at + Vector2(way * 38.0 - 8.0, 8), Vector2(16, 34)))


func _input(event: InputEvent) -> void:
	var pressed := (event is InputEventKey and not event.is_echo()) or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch
	if pressed and event.is_pressed() and _seen: _early = true
	if pressed: get_viewport().set_input_as_handled()


func show_it() -> void:
	await _wait(0.8)                                               # the loading has melted away
	if not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(_sheet, ^"modulate:a", 1.0, IN).set_trans(Tween.TRANS_SINE)
	await t.finished
	_seen = true
	await _wait(HOLD)
	if not is_inside_tree(): return
	t = create_tween()
	t.tween_property(_sheet, ^"modulate:a", 0.0, OUT).set_trans(Tween.TRANS_SINE)
	await t.finished
	_seen = false
	_early = false
	await _wait(DARK)


func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not _early and is_inside_tree():
		await get_tree().process_frame
		left -= get_process_delta_time()
