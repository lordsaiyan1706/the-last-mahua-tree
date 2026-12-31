# No class_name on purpose: see bloom.gd.
extends Control
## The chapters, as a page of its own in the menu (menu.gd): a thread with a knot for each chapter, and under a chapter the levels that belong to it. After the
## lead's picture, art/reference/chapters_page.webp. The names and what belongs to what come from Journey.told(); nothing is written here.
##
## Keys and gamepad: up and down go through everything in the order of the journey, and a chapter opens as she comes to it; left closes it or goes from a level
## to its chapter, right opens. Mouse and finger: a closed chapter is opened first, an open one begins; its hook only opens and closes.

const ART := "res://assets/ui/chapters/"
const CREAM := Color(0.965, 0.890, 0.745)
const IVORY := Color(0.905, 0.860, 0.760)
const GOLD := Color(0.870, 0.585, 0.255)
const INK := Color(0.035, 0.020, 0.008)
const WIDE := 640.0
const THREAD := 36.0                     # x of the thread with the knots,
const EMBLEM := 108.0                    # of the emblem of a chapter,
const TEXT := 160.0                      # of its name,
const HOOK := 541.0                      # of the hook that opens it,
const BRANCH := 116.0                    # of the line its levels hang on, and
const FLOWER := 159.0                    # of their flowers
const FIRST := 172.0                     # y of the first chapter
const ROW := 98.0
const BEFORE := 12.0                     # room above the levels of an open chapter, and below them
const AFTER := 18.0
const ROMAN: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]

var menu: Menu
var take: Callable                       # begins a level
var open := 0                            # which chapter is open, -1 none
var small := 66.0 if Controls.touch else 54.0      # how high a level is: a finger needs more
var _all: Array[Dictionary] = []         # everything that can be chosen, in order: button, kind (chapter, level, back), of (chapter), level (its key), name, number, here (how chosen it is now, 0..1)
var _chapters: Array[Dictionary] = []    # y, grown (0..1 how far it is open), levels (how many)
var _font: Font = load("res://assets/fonts/Alegreya.ttf")
var _capitals := FontVariation.new()
var _slanted := FontVariation.new()
var _art := {}
var _gold := Node2D.new()                # the stroke under the chosen chapter
var _dusk := Node2D.new()                # and the quiet one under the chosen level
var _paint: Array[ShaderMaterial] = [ShaderMaterial.new(), ShaderMaterial.new()]
var _at := [Vector2.ZERO, Vector2.ZERO]  # x where the stroke is, y how much of it there is
var _laid := [0.1, 0.1]
var _under := [-1, -1]
var _time := 0.0
var _moved_at := -100000                 # when the mouse really moved: rows that glide under a resting one choose nothing


func _ready() -> void:
	custom_minimum_size = Vector2(WIDE, 1080.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capitals.base_font = _font
	_capitals.spacing_glyph = 2
	_slanted.base_font = _font
	_slanted.variation_transform = Transform2D(Vector2(1, 0.20), Vector2(0, 1), Vector2.ZERO)
	for n: String in ["stroke", "emblem", "knot", "floret", "ring"]: _art[n] = load(ART + n + ".webp")
	for i in 2:
		var s: Node2D = [_gold, _dusk][i]
		_paint[i].shader = load("res://shaders/brush.gdshader")
		s.material = _paint[i]
		s.show_behind_parent = true
		s.draw.connect(_lay.bind(i))
		add_child(s)
	var told: Array = Journey.told()
	for i in told.size():
		_chapters.append({y = 0.0, grown = 1.0 if i == open else 0.0, levels = told[i][1].size()})
		_add(&"chapter", i, told[i][0], i)
		for j in told[i][1].size(): _add(&"level", i, told[i][1][j], j)
	_add(&"back", -1, ["", "Back"], 0)
	_place()


func _add(kind: StringName, of: int, what: Array, number: int) -> void:
	var b := Button.new()
	b.flat = true
	b.text = what[1]
	b.clip_text = true
	b.tooltip_text = ""
	for state: StringName in Menu.STATES + ([&"font_outline_color", &"font_shadow_color"] as Array[StringName]): b.add_theme_color_override(state, Color(1, 1, 1, 0))          # the words are painted in _draw
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]: b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var it := {button = b, kind = kind, of = of, level = what[0], name = what[1], number = number, here = 0.0, lit = 0.0}
	_all.append(it)
	b.focus_entered.connect(func() -> void: menu._moved())
	b.mouse_entered.connect(func() -> void: if Time.get_ticks_msec() - _moved_at < 90: b.grab_focus())
	b.gui_input.connect(_key.bind(it))
	b.pressed.connect(_press.bind(it))
	add_child(b)


## The first time the first chapter is chosen; later, when nothing is, what was.
func choose() -> void:
	if not is_inside_tree(): return
	for it in _all: if it.button.visible and it.here > 0.5: return it.button.grab_focus()
	_all[0].button.grab_focus()


func chosen() -> Dictionary:
	for it in _all: if it.button.has_focus(): return it
	return {}


# ------------------------------------------------------------------ choosing

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).relative != Vector2.ZERO: _moved_at = Time.get_ticks_msec()


func _key(event: InputEvent, it: Dictionary) -> void:
	for a: StringName in [&"ui_up", &"ui_down", &"ui_left", &"ui_right"]:
		if not event.is_action_pressed(a, true): continue
		(it.button as Button).accept_event()
		if event is InputEventJoypadMotion and not Input.is_action_just_pressed(a): return          # a stick that is held says so again and again
		match a:
			&"ui_up": _go(it, -1)
			&"ui_down": _go(it, 1)
			&"ui_left":
				if it.kind == &"level": _all[_all.find(it) - 1 - int(it.number)].button.grab_focus()
				elif it.kind == &"chapter" and open == it.of: _open(-1)
			&"ui_right": if it.kind == &"chapter" and open != it.of and _chapters[it.of].levels > 0: _open(it.of)
		return


func _go(from: Dictionary, by: int) -> void:
	var at := _all.find(from) + by
	if at < 0 or at >= _all.size(): return
	var to := _all[at]
	if to.kind == &"level" and to.of == from.of and open != from.of:                       # she has closed it: past what is inside
		at += (_chapters[from.of].levels - 1) * by + by if by > 0 else by
		if at < 0 or at >= _all.size(): return
		to = _all[at]
	if to.kind != &"back" and open != to.of: _open(to.of, false)
	to.button.show()
	to.button.grab_focus()


func _press(it: Dictionary) -> void:
	if it.kind == &"back": menu.took(); return menu.back()
	if it.kind == &"chapter" and menu._pointer and _chapters[it.of].levels > 0:
		if menu._touched.x > (it.button as Button).get_global_transform().x.x * (HOOK - 44.0) + global_position.x: return _open(-1 if open == it.of else it.of)
		if open != it.of: return _open(it.of)
	menu.took()
	_under = [-1, -1]
	take.call(it.level)


func _open(which: int, heard := true) -> void:
	open = which
	if heard: Sound.play(&"rustle_1", 0.22, 1.15)
	for it in _all: if it.kind == &"level" and it.of == which: it.button.show()


# ------------------------------------------------------------------ where everything is

func _place() -> void:
	var y := FIRST
	for i in _chapters.size():
		var c := _chapters[i]
		c.y = y
		y += ROW + (BEFORE + small * c.levels + AFTER) * _ease(c.grown) * float(c.levels > 0)
	for it in _all:
		var b: Button = it.button
		match it.kind:
			&"chapter":
				b.position = Vector2(64.0, _chapters[it.of].y - 2.0)
				b.size = Vector2(WIDE - 84.0, ROW - 6.0)
			&"level":
				var g := _ease(_chapters[it.of].grown)
				b.position = Vector2(BRANCH + 10.0, _chapters[it.of].y + ROW - 6.0 + (BEFORE + small * it.number) * g)
				b.size = Vector2(WIDE - BRANCH - 60.0, small * maxf(g, 0.02))
				b.visible = it.of == open or g > 0.02 and b.has_focus()
				b.mouse_filter = Control.MOUSE_FILTER_STOP if g > 0.8 else Control.MOUSE_FILTER_IGNORE
			&"back":
				b.position = Vector2(TEXT - 14.0, y + 14.0)
				b.size = Vector2(150.0, 52.0)


static func _ease(t: float) -> float: return t * t * (3.0 - 2.0 * t)


func _process(delta: float) -> void:
	_time += delta
	delta = minf(delta, 0.05)
	for i in _chapters.size(): _chapters[i].grown = move_toward(_chapters[i].grown, 1.0 if i == open else 0.0, delta * 4.6)
	_place()
	var now := chosen()
	for it in _all:
		var is_it: bool = not now.is_empty() and is_same(it, now)
		it.here = lerpf(it.here, 1.0 if is_it else 0.0, 1.0 - exp(-16.0 * delta))
	var chapter: int = now.get("of", -1)
	var level := _all.find(now) if now.get("kind", &"") in [&"level", &"back"] else -1
	_follow(0, chapter, _chapters[chapter].y + ROW * 0.5 - 4.0 if chapter >= 0 else 0.0, delta)
	var b: Button = _all[level].button if level >= 0 else null
	_follow(1, level, b.position.y + b.size.y * 0.5 if b != null else 0.0, delta)
	for i in _chapters.size(): _all.filter(func(q: Dictionary) -> bool: return q.kind == &"chapter")[i].lit = _cover(0, _chapters[i].y + ROW * 0.5 - 4.0, ROW)
	for i in 2:
		_paint[i].set_shader_parameter(&"laid", _laid[i])
		_paint[i].set_shader_parameter(&"clock", _time + 2.3 * i)
		[_gold, _dusk][i].queue_redraw()
	queue_redraw()


## A stroke goes to what is chosen: a glide to its neighbour, laid anew from the left when it has further to go.
func _follow(i: int, which: int, y: float, delta: float) -> void:
	if which >= 0 and which != _under[i]:
		if _under[i] < 0 or _at[i].y < 0.3: _at[i].x = y; _laid[i] = 0.10
		else: _laid[i] = minf(_laid[i], 0.82)
	_under[i] = which
	var a: Vector2 = _at[i]
	if which >= 0: a.x = lerpf(a.x, y, 1.0 - exp(-17.0 * delta))
	a.y = move_toward(a.y, 1.0 if which >= 0 else 0.0, delta * 8.0)
	_at[i] = a
	_laid[i] = minf(1.0, _laid[i] + delta * lerpf(1.6, 5.0, clampf(1.0 - _laid[i], 0.0, 1.0)))


## How much of the gold lies behind something at this height: it is written in ink then.
func _cover(i: int, y: float, high: float) -> float: return (1.0 - smoothstep(0.22, 0.46, absf(_at[i].x - y) / high)) * _at[i].y


# ------------------------------------------------------------------ how it is painted

func _lay(i: int) -> void:
	var s: Node2D = [_gold, _dusk][i]
	var a: float = _at[i].y
	if a <= 0.01: return
	var back: bool = i == 1 and _under[1] == _all.size() - 1
	var box := Rect2(58.0, -47.0, 548.0, 94.0) if i == 0 else Rect2(BRANCH + 14.0, -small * 0.46, (430.0 if not back else 160.0), small * 0.92)
	s.position.y = _at[i].x
	s.modulate = Color(1, 1, 1, a * (1.0 if _at[1].y < 0.01 else lerpf(1.0, 0.86, _at[1].y))) if i == 0 else Color(1, 1, 1, a * 0.30)          # on a level the chapter steps back a little
	_paint[i].set_shader_parameter(&"size", box.end)
	s.draw_texture_rect(_art.stroke, box, false)


func _draw() -> void:
	_head()
	var ink := func(c: Color, on: float) -> Color: return c.lerp(INK, on)
	# the thread: from above the first knot to below the last, by a hand that is not a ruler
	var last: float = _chapters[-1].y + ROW * 0.5 - 4.0
	_line(Vector2(THREAD, FIRST - 6.0), Vector2(THREAD, last + 62.0), GOLD, 2.6, 0.06, 0.10)
	for it in _all:
		var b: Button = it.button
		match it.kind:
			&"chapter":
				var c := _chapters[it.of]
				var y: float = c.y
				var on: float = it.lit
				var mid := y + ROW * 0.5 - 4.0
				# the knot opens where she is
				_mark(&"knot", Vector2(THREAD, mid), 38.0 * (1.0 - on), Color.WHITE)
				_mark(&"emblem", Vector2(THREAD, mid), 50.0 * on, Color.WHITE)
				var turn := 0.045 * sin(_time * 0.9) * on
				_mark(&"emblem", Vector2(EMBLEM, mid), 36.0 + 3.0 * on, Color(0.92, 0.86, 0.80, 1.0 - on), turn)
				_mark(&"emblem", Vector2(EMBLEM, mid), 36.0 + 3.0 * on, Color(0.07, 0.04, 0.02, on), turn)
				if on > 0.05:                                                             # dark letters on light look thinner than light ones on dark
					draw_string_outline(_capitals, Vector2(TEXT + 1.0, y + 31.0), "CHAPTER " + ROMAN[it.number], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 3, Color(INK, 0.95 * on))
					draw_string_outline(_font, Vector2(TEXT, y + 70.0), it.name, HORIZONTAL_ALIGNMENT_LEFT, HOOK - TEXT - 26.0, 37, 3, Color(INK, 0.90 * on))
				draw_string(_capitals, Vector2(TEXT + 1.0, y + 31.0), "CHAPTER " + ROMAN[it.number], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, ink.call(GOLD, on))
				draw_string(_font, Vector2(TEXT, y + 70.0), it.name, HORIZONTAL_ALIGNMENT_LEFT, HOOK - TEXT - 26.0, 37, ink.call(CREAM, on))
				if c.levels > 0: _hook(Vector2(HOOK, mid + 2.0), _ease(c.grown), ink.call(CREAM, on))
				var under: float = (_chapters[it.of + 1].y if it.of + 1 < _chapters.size() else c.y + ROW) - 4.0
				_line(Vector2(80.0, under), Vector2(556.0, under), GOLD * Color(0.85, 0.85, 0.85), 1.5, 0.12, 0.16, 0.62)
			&"level":
				var g := _ease(_chapters[it.of].grown)
				if g < 0.02: continue
				var a := smoothstep(0.35, 1.0, g)
				var top: float = _chapters[it.of].y + ROW - 8.0
				var mid := b.position.y + b.size.y * 0.5
				var on: float = it.here
				if it.number == 0 or it.number == _chapters[it.of].levels - 1:                 # the branch it hangs on
					var foot := mid - 9.0
					draw_polyline(PackedVector2Array([Vector2(BRANCH, top), Vector2(BRANCH - 0.6, (top + foot) * 0.5), Vector2(BRANCH, foot), Vector2(BRANCH + 2.6, foot + 6.4), Vector2(BRANCH + 9.0, mid), Vector2(BRANCH + 25.0, mid)]), Color(GOLD, a), 2.0, true)
				else: draw_polyline(PackedVector2Array([Vector2(BRANCH, mid), Vector2(BRANCH + 25.0, mid)]), Color(GOLD, a), 2.0, true)
				_mark(&"floret", Vector2(FLOWER, mid), 31.0 * (1.0 - 0.35 * on), Color(1, 1, 1, a * (1.0 - on)), 0.5 * on)
				_mark(&"ring", Vector2(FLOWER, mid), 36.0 * (0.65 + 0.35 * on), Color(1, 1, 1, a * on))
				var base := mid + 9.0
				var c := Color(IVORY.lerp(Color(1.0, 0.965, 0.880), on), a * lerpf(0.86, 1.0, on))
				draw_string(_font, Vector2(196.0, base), "%02d  ·  " % (it.number + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(c, c.a * 0.86))
				draw_string(_font, Vector2(196.0 + _font.get_string_size("%02d  ·  " % (it.number + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x, base), it.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, c)
			&"back":
				var on: float = it.here
				draw_string(_font, Vector2(TEXT, b.position.y + 36.0), it.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 31, CREAM.lerp(Color(1.0, 0.965, 0.880), on) * Color(1, 1, 1, lerpf(0.80, 1.0, on)))
				draw_string(_slanted, Vector2(TEXT + 146.0, b.position.y + 35.0), "each from its beginning", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(GOLD.lerp(CREAM, 0.35), 0.62))


func _head() -> void:
	var mid := 270.0
	var w := _font.get_string_size("Chapters", HORIZONTAL_ALIGNMENT_LEFT, -1, 62).x
	draw_string(_font, Vector2(mid - w * 0.5, 80.0), "Chapters", HORIZONTAL_ALIGNMENT_LEFT, -1, 62, CREAM)
	for side: float in [-1.0, 1.0]:
		var x := mid + side * (w * 0.5 + 58.0)
		_mark(&"emblem", Vector2(x, 63.0), 46.0, Color.WHITE, 0.03 * sin(_time * 0.7 + side))
		draw_polyline(PackedVector2Array([Vector2(x + side * 28.0, 63.0), Vector2(x + side * 42.0, 63.4)]), GOLD, 2.4, true)
		draw_circle(Vector2(x + side * 47.0, 63.0), 3.2, GOLD, true, -1.0, true)
	var words := "The journey, in six chapters"
	var long_ := _slanted.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
	draw_string(_slanted, Vector2(mid - long_ * 0.5, 127.0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(CREAM.lerp(GOLD, 0.35), 0.95))
	_line(Vector2(mid - long_ * 0.5 - 88.0, 119.0), Vector2(mid - long_ * 0.5 - 16.0, 119.0), GOLD, 1.8, 0.7, 0.0)
	_line(Vector2(mid + long_ * 0.5 + 16.0, 119.0), Vector2(mid + long_ * 0.5 + 88.0, 119.0), GOLD, 1.8, 0.0, 0.7)


func _mark(what: StringName, at: Vector2, size_of: float, tint: Color, turn := 0.0) -> void:
	if size_of < 2.0 or tint.a < 0.01: return
	draw_set_transform(at, turn)
	draw_texture_rect(_art[String(what)], Rect2(-size_of * 0.5, -size_of * 0.5, size_of, size_of), false, tint)
	draw_set_transform(Vector2.ZERO)


## A drawn line: it trembles by a hair, is not equally strong everywhere, and runs out at its ends (over this share of its length).
func _line(a: Vector2, b: Vector2, c: Color, thick: float, begins: float, ends: float, strong := 1.0) -> void:
	var n := clampi(int(a.distance_to(b) / 16.0), 4, 60)
	var p := PackedVector2Array()
	var t := PackedColorArray()
	var across := (b - a).normalized().orthogonal()
	for i in n + 1:
		var u := float(i) / n
		p.append(a.lerp(b, u) + across * 0.7 * sin(i * 1.7 + a.y * 0.05) * sin(i * 0.61 + a.x))
		var on := (smoothstep(0.0, begins, u) if begins > 0.0 else 1.0) * (1.0 - smoothstep(1.0 - ends, 1.0, u) if ends > 0.0 else 1.0)
		t.append(Color(c, c.a * on * strong * (0.84 + 0.16 * sin(i * 0.9 + a.y))))
	draw_polyline_colors(p, t, thick, true)


## > closed, turning to v as it opens.
func _hook(at: Vector2, grown: float, c: Color) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in [Vector2(-5.0, -10.0), Vector2(5.0, 0.0), Vector2(-5.0, 10.0)]: p.append(at + q.rotated(grown * PI * 0.5))
	draw_polyline(p, c, 3.0, true)
