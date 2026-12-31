# No class_name on purpose: see bloom.gd.
extends Node2D
## What shows which word is chosen (menu.gd): one stroke of gold paint, with the small sign the lead painted into it,
## that glides from word to word. The words grow dark where the paint is. It follows whatever has the focus, so mouse, finger, keys and gamepad are all the same to it, and
## it never holds anyone up: the choice is made at once, the paint only follows.

const QUICK := 17.0                      # how fast the paint follows: nine tenths of the way in 0.14 s
const CUT := 62.0                        # the round beginning of the stroke keeps its shape, px of the picture

var menu: Menu
var _stroke := Node2D.new()
var _paint := ShaderMaterial.new()
var _of: Button                          # the word it goes to
var _y := 0.0
var _x := 0.0
var _k := 1.0
var _wide := 100.0
var _there := 0.0                        # 0 not to be seen, 1 there
var _laid := 1.0
var _warm := 0.0
var _was := 0.0
var _jump := 0                           # frames in which it does not glide but is simply there: a new page
var _time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                        # it goes on moving while the picture grows dark
	_paint.shader = load("res://shaders/brush.gdshader")
	_stroke.material = _paint
	_stroke.draw.connect(_lay)
	add_child(_stroke)
	modulate.a = 0.0


## Another page: the words are somewhere else, and nothing glides across the picture to them.
func new_page() -> void: _jump = 2; _laid = 0.12


## The word has been taken.
func taken() -> void: _warm = 1.0


func _process(delta: float) -> void:
	_time += delta
	delta = minf(delta, 0.05)
	var now := get_viewport().gui_get_focus_owner() as Button
	if now != null and now.get_parent() != menu and (menu.own == null or now.get_parent() != menu.own): now = null
	if now != null and now != _of and _jump == 0: _laid = minf(_laid, 0.80)                 # a new word: the end of the stroke is laid again
	_of = now
	_there = move_toward(_there, 1.0 if now != null and _jump == 0 else 0.0, delta * 9.0)
	if now != null:
		var size := now.get_theme_font_size(&"font_size")
		var big := size / float(menu.SIZE)
		var k: float = menu.K * big
		var from: float = menu.STROKE_FROM.x * big
		var at := now.global_position - menu.global_position
		var wide := maxf(menu.stroke.get_width() * k, menu._font.get_string_size(now.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x - from + 70.0 * k)          # as long as the word needs, never shorter than it was painted
		var goal := at.y + now.size.y * 0.5
		var near := 1.0 if _jump > 0 or _there <= 0.0 else 1.0 - exp(-QUICK * delta)
		_y = lerpf(_y, goal, near)
		_k = lerpf(_k, k, near)
		_wide = lerpf(_wide, wide, near)
		_x = lerpf(_x, at.x + from, near)
		if _jump > 0: _jump -= 1; _was = _y
		position = Vector2(_x, _y)
	_laid = minf(1.0, _laid + delta * lerpf(1.6, 5.2, clampf(1.0 - _laid, 0.0, 1.0)))
	_warm = maxf(0.0, _warm - delta * 2.6)
	var speed := (_y - _was) / maxf(delta, 0.001)
	_was = _y
	var thin := clampf(absf(speed) / 2600.0, 0.0, 0.10)                                      # a quick stroke is a thin one
	modulate.a = _there
	_stroke.scale = Vector2(1.0, 1.0 - thin)
	_paint.set_shader_parameter(&"size", Vector2(_wide, menu.stroke.get_height() * _k))
	_paint.set_shader_parameter(&"laid", _laid)
	_paint.set_shader_parameter(&"clock", _time)
	_paint.set_shader_parameter(&"warm", _warm * _warm)
	_stroke.queue_redraw()
	_ink()


func _lay() -> void:
	var tall := menu.stroke.get_height()
	var high := tall * _k
	_stroke.draw_texture_rect_region(menu.stroke, Rect2(0.0, -high * 0.5, CUT * _k, high), Rect2(0, 0, CUT, tall))
	_stroke.draw_texture_rect_region(menu.stroke, Rect2(CUT * _k, -high * 0.5, _wide - CUT * _k, high), Rect2(CUT, 0, menu.stroke.get_width() - CUT, tall))


## Dark letters on the gold, light ones beside it.
func _ink() -> void:
	for b in menu.get_children() if menu.own == null else menu.own.get_children():
		if not b is Button: continue
		var on := 0.0
		if _there > 0.0: on = (1.0 - smoothstep(0.20, 0.44, absf(b.global_position.y - menu.global_position.y + b.size.y * 0.5 - _y) / maxf(1.0, b.size.y))) * _there
		on = snappedf(on, 0.02)
		if is_equal_approx(b.get_meta(&"ink", -1.0), on): continue
		b.set_meta(&"ink", on)
		var c: Color = (b.get_meta(&"tone", menu.LIGHT) as Color).lerp(menu.INK, on)
		for state: StringName in menu.STATES: b.add_theme_color_override(state, c)
		b.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.7 * (1.0 - on)))
