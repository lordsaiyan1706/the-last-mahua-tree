# No class_name on purpose: see bloom.gd.
extends Node2D
## What shows which word is chosen (menu.gd, title screen): one stroke of gold paint that glides from word to word, and a Mahua flower that hangs on it and
## swings after it. The words grow dark where the paint is. It follows whatever has the focus, so mouse, finger, keys and gamepad are all the same to it, and
## it never holds anyone up: the choice is made at once, the paint only follows.

const QUICK := 17.0                      # how fast the paint follows: nine tenths of the way in 0.14 s
const CUT := 62.0                        # the round beginning of the stroke keeps its shape, px of the picture
const FLOWER := Vector2(42.0, -12.5)     # where the flower hangs, px of the stroke, from its beginning and its middle

var menu: Menu
var _stroke := Node2D.new()
var _flower := Sprite2D.new()
var _paint := ShaderMaterial.new()
var _of: Button                          # the word it goes to
var _y := 0.0
var _k := 1.0
var _wide := 100.0
var _there := 0.0                        # 0 not to be seen, 1 there
var _laid := 1.0
var _warm := 0.0
var _swing := 0.0                        # how the flower hangs, and how fast it turns
var _turn := 0.0
var _was := 0.0
var _jump := 0                           # frames in which it does not glide but is simply there: a new page
var _time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                        # it goes on moving while the picture grows dark
	_paint.shader = load("res://shaders/brush.gdshader")
	_stroke.material = _paint
	_stroke.draw.connect(_lay)
	add_child(_stroke)
	_flower.texture = load("res://assets/ui/title/flower.webp")
	_flower.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_flower.centered = false
	_flower.offset = Vector2(-116.0, -26.0)                        # it hangs by its cap
	add_child(_flower)
	modulate.a = 0.0


## Another page: the words are somewhere else, and nothing glides across the picture to them.
func new_page() -> void: _jump = 2; _laid = 0.12


## The word has been taken.
func taken() -> void: _warm = 1.0; _turn += 2.2


func _process(delta: float) -> void:
	_time += delta
	delta = minf(delta, 0.05)
	var now := get_viewport().gui_get_focus_owner() as Button
	if now != null and now.get_parent() != menu: now = null
	if now != null and now != _of and _jump == 0: _laid = minf(_laid, 0.80)                 # a new word: the end of the stroke is laid again
	_of = now
	_there = move_toward(_there, 1.0 if now != null and _jump == 0 else 0.0, delta * 9.0)
	if now != null:
		var size := now.get_theme_font_size(&"font_size")
		var k: float = menu.stroke_scale * size / float(menu.first_size)
		var from: float = menu.stroke_from.x * size / float(menu.first_size)
		var wide := maxf(menu.stroke.get_width() * k, menu._font.get_string_size(now.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x - from + 70.0 * k)          # as long as the word needs, never shorter than it was painted
		var goal := now.position.y + now.size.y * 0.5 + menu.stroke_from.y * size / float(menu.first_size)
		var near := 1.0 if _jump > 0 or _there <= 0.0 else 1.0 - exp(-QUICK * delta)
		_y = lerpf(_y, goal, near)
		_k = lerpf(_k, k, near)
		_wide = lerpf(_wide, wide, near)
		if _jump > 0: _jump -= 1; _was = _y
		position = Vector2(menu.stroke_from.x * _k / menu.stroke_scale, _y)
	_laid = minf(1.0, _laid + delta * lerpf(1.6, 5.2, clampf(1.0 - _laid, 0.0, 1.0)))
	_warm = maxf(0.0, _warm - delta * 2.6)
	# the flower: a small weight on a stalk
	var speed := (_y - _was) / maxf(delta, 0.001)
	_was = _y
	_turn += (-_swing * 95.0 - _turn * 8.5 - speed * 0.052) * delta
	_swing = clampf(_swing + _turn * delta, -0.55, 0.55)
	var thin := clampf(absf(speed) / 2600.0, 0.0, 0.10)                                      # a quick stroke is a thin one
	modulate.a = _there
	_stroke.scale = Vector2(1.0, 1.0 - thin)
	_paint.set_shader_parameter(&"size", Vector2(_wide, menu.stroke.get_height() * _k))
	_paint.set_shader_parameter(&"laid", _laid)
	_paint.set_shader_parameter(&"clock", _time)
	_paint.set_shader_parameter(&"warm", _warm * _warm)
	_stroke.queue_redraw()
	_flower.position = FLOWER * _k
	_flower.rotation = _swing + 0.045 * sin(_time * 1.15)
	_flower.scale = Vector2.ONE * _k * 0.168 * (1.0 + 0.05 * _warm)
	_ink()


func _lay() -> void:
	var tall := menu.stroke.get_height()
	var high := tall * _k
	_stroke.draw_texture_rect_region(menu.stroke, Rect2(0.0, -high * 0.5, CUT * _k, high), Rect2(0, 0, CUT, tall))
	_stroke.draw_texture_rect_region(menu.stroke, Rect2(CUT * _k, -high * 0.5, _wide - CUT * _k, high), Rect2(CUT, 0, menu.stroke.get_width() - CUT, tall))


## Dark letters on the gold, light ones beside it.
func _ink() -> void:
	for b in menu.get_children():
		if not b is Button: continue
		var on := 0.0
		if _there > 0.0: on = (1.0 - smoothstep(0.20, 0.44, absf(b.position.y + b.size.y * 0.5 - _y) / maxf(1.0, b.size.y))) * _there
		on = snappedf(on, 0.02)
		if is_equal_approx(b.get_meta(&"ink", -1.0), on): continue
		b.set_meta(&"ink", on)
		var c: Color = menu.LIGHT.lerp(menu.INK, on)
		for state: StringName in menu.STATES: b.add_theme_color_override(state, c)
		b.add_theme_constant_override(&"outline_size", 2 if on > 0.5 else 0)                # dark letters on light look thinner than light ones on dark
		b.add_theme_color_override(&"font_outline_color", Color(menu.INK, 0.75))
		b.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.7 * (1.0 - on)))
