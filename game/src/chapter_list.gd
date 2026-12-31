# No class_name on purpose: see bloom.gd.
extends Control
## The chapters: a page of the menu like every other, with one thing more: a chapter opens, and what belongs to it stands under it on a small branch.
## The heading, the words and the stroke of gold are the menu's (menu.gd, menu_brush.gd). The names and what belongs to what come from Journey.told().
##
## Keys and gamepad: up and down go through everything in the order of the journey, and a chapter opens as she comes to it; left closes it or goes from a level
## to its chapter, right opens. Mouse and finger: a closed chapter is opened first, an open one begins; its hook only opens and closes.

const FIRST := 128.0                     # y of the first chapter, under the heading
const LABEL := 27.0                      # room for the small words over a name
const NAME := 61.0                       # and for the name
const LEVEL := 31                        # size of what belongs to a chapter
const BRANCH := 12.0                     # x of the line it hangs on, and
const LEAF := 92.0                       # where its name begins
const ROMAN: Array[String] = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]

var menu: Menu
var take: Callable                       # begins a level
var open := 0                            # which chapter is open, -1 none
var small := 64.0 if Controls.touch else 54.0      # how high a level is: a finger needs more
var _all: Array[Dictionary] = []         # everything that can be chosen, in order: button, kind (chapter, level, back), of (chapter), level (its key), name, number
var _chapters: Array[Dictionary] = []    # y, grown (0..1 how far it is open), levels (how many), hook (x)
var _capitals := FontVariation.new()
var _was: Button
var _moved_at := -100000                 # when the mouse really moved: rows that glide under a resting one choose nothing


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capitals.base_font = menu._font
	_capitals.spacing_glyph = 2
	var head: Control = menu._heading("Chapters")
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(head)
	var told: Array = Journey.told()
	for i in told.size():
		_chapters.append({y = 0.0, grown = 1.0 if i == open else 0.0, levels = told[i][1].size(), hook = menu._font.get_string_size(told[i][0][1], HORIZONTAL_ALIGNMENT_LEFT, -1, Menu.SIZE).x + 34.0})
		_add(&"chapter", i, told[i][0], i)
		for j in told[i][1].size(): _add(&"level", i, told[i][1][j], j)
	_add(&"back", -1, ["", "Back"], 0)
	_place()
	custom_minimum_size = Vector2(620.0, _all[-1].button.position.y + NAME)


func _add(kind: StringName, of: int, what: Array, number: int) -> void:
	var b := menu.word(what[1], LEVEL if kind == &"level" else Menu.SIZE)
	if kind == &"level": b.set_meta(&"tone", Menu.QUIET)
	var it := {button = b, kind = kind, of = of, level = what[0], name = what[1], number = number}
	_all.append(it)
	b.mouse_entered.connect(func() -> void: if Time.get_ticks_msec() - _moved_at < 90: b.grab_focus())
	b.focus_entered.connect(func() -> void: _was = b)
	b.gui_input.connect(_key.bind(it))
	b.pressed.connect(_press.bind(it))
	add_child(b)


## The first time the first chapter is chosen; later, when nothing is, what was.
func choose() -> void:
	if is_inside_tree(): (_was if _was != null and _was.visible else _all[0].button as Button).grab_focus()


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
		if menu._touched.x > global_position.x + _chapters[it.of].hook - 26.0: return _open(-1 if open == it.of else it.of)
		if open != it.of: return _open(it.of)
	menu.took()
	menu._brush.taken()
	take.call(it.level)


func _open(which: int, heard := true) -> void:
	open = which
	if heard: Sound.play(&"rustle_1", 0.22, 1.15)
	for it in _all: if it.kind == &"level" and it.of == which: it.button.show()


# ------------------------------------------------------------------ where everything is

func _place() -> void:
	var y := FIRST
	for c in _chapters:
		c.y = y
		y += LABEL + NAME + (small * c.levels + 10.0) * _ease(c.grown) * float(c.levels > 0)
	for it in _all:
		var b: Button = it.button
		match it.kind:
			&"chapter":
				b.position = Vector2(0.0, _chapters[it.of].y + LABEL)
				b.size = Vector2(_chapters[it.of].hook + 60.0, NAME)
			&"level":
				var g := _ease(_chapters[it.of].grown)
				b.position = Vector2(LEAF, _chapters[it.of].y + LABEL + NAME + small * it.number * g)
				b.size = Vector2(430.0, small)
				b.modulate.a = smoothstep(0.45, 1.0, g)
				b.visible = it.of == open or g > 0.02 and b.has_focus()
				b.mouse_filter = Control.MOUSE_FILTER_STOP if g > 0.8 else Control.MOUSE_FILTER_IGNORE
			&"back":
				b.position = Vector2(0.0, y + 14.0)
				b.size = Vector2(150.0, NAME)


static func _ease(t: float) -> float: return t * t * (3.0 - 2.0 * t)


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var moves := false
	for i in _chapters.size():
		var was: float = _chapters[i].grown
		_chapters[i].grown = move_toward(was, 1.0 if i == open else 0.0, delta * 4.6)
		moves = moves or was != _chapters[i].grown
	if moves: _place()
	queue_redraw()


# ------------------------------------------------------------------ the little that is painted here

func _draw() -> void:
	for it in _all:
		if it.kind == &"back": continue
		var c := _chapters[it.of]
		var g := _ease(c.grown)
		if it.kind == &"chapter":
			draw_string(_capitals, Vector2(1.0, c.y + 22.0), "CHAPTER " + ROMAN[it.number], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Menu.GOLD)
			if c.levels == 0: continue
			var p := PackedVector2Array()                                      # > closed, turning to v as it opens
			for q: Vector2 in [Vector2(-3.5, -7.5), Vector2(4.0, 0.0), Vector2(-3.5, 7.5)]: p.append(Vector2(c.hook, c.y + LABEL + NAME * 0.5 + 3.0) + q.rotated(g * PI * 0.5))
			draw_polyline(p, Menu.GOLD.lerp(Menu.INK, float((it.button as Button).get_meta(&"ink", 0.0))), 2.4, true)
		elif g > 0.02 and it.number == c.levels - 1:
			var top: float = c.y + LABEL + NAME - 4.0
			var foot: float = (it.button as Button).position.y + small * 0.5 + 2.0
			var a := smoothstep(0.3, 1.0, g) * 0.8
			draw_polyline(PackedVector2Array([Vector2(BRANCH, top), Vector2(BRANCH, foot - 9.0), Vector2(BRANCH + 2.6, foot - 2.6), Vector2(BRANCH + 9.0, foot), Vector2(lerpf(LEAF - 16.0, BRANCH + 14.0, float((it.button as Button).get_meta(&"ink", 0.0))), foot)]), Color(Menu.GOLD, a), 1.8, true)
