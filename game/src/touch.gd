# No class_name on purpose: see bloom.gd.
extends Control
## Playing with thumbs. The left thumb rests anywhere on the left half and leans; the right one has a few faint buttons, which appear
## only once she can do what they do. The letters are those of a gamepad, so every hint in the game fits.

const LEAN := 92.0                       # px the thumb moves for full speed
const DEAD := 0.24
var page: Page
var _skipping := -1                      # finger held down while a scene plays
var _stick := -1                         # finger on the left
var _from := Vector2.ZERO
var _at := Vector2.ZERO
var _fingers := {}                       # finger: button
var _buttons: Array[Dictionary] = []
var _shown := 0.0
var _font: Font


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://assets/fonts/Alegreya.ttf")
	# name, letter, place from the lower right corner, radius
	for b: Array in [[&"jump", "A", Vector2(-190, -170), 92.0], [&"strike", "B", Vector2(-390, -130), 68.0], [&"dash", "RB", Vector2(-350, -310), 62.0], [&"bloom", "Y", Vector2(-170, -385), 66.0], [&"interact", "X", Vector2(-560, -210), 66.0]]:
		_buttons.append({action = b[0], letter = b[1], place = b[2], size = b[3], there = 0.0, down = false})


## Is there anything to press it for?
func _of_use(action: StringName) -> bool:
	var she := get_tree().current_scene.get_node_or_null(^"Traveller") as Traveller
	if she == null or get_tree().paused or page.may_pause == false: return false
	match action:
		&"strike": return she.wisdom.has(&"root") and not she.peaceful
		&"dash": return she.wisdom.has(&"river")
		&"bloom": return she.wisdom.has(&"memory") or she.wisdom.has(&"night") and get_tree().current_scene.get(&"glow") != null
		&"interact": return page.hint in [&"touch", &"mount", &"stream", &"hold_it"] or get_tree().current_scene.get(&"holding") == true or get_tree().current_scene.get(&"near_wall") == true
	return true


func _process(delta: float) -> void:
	var named: PackedStringArray = page.named()
	for b in _buttons:
		b.there = move_toward(b.there, 1.0 if _of_use(b.action) else 0.0, delta * 3.0)
		b.asked = move_toward(b.get("asked", 0.0), 1.0 if named.has(b.letter) else 0.0, delta * 3.0)
	_shown = move_toward(_shown, 1.0 if _stick >= 0 else 0.0, delta * 5.0)
	if get_tree().paused and (_stick >= 0 or not _fingers.is_empty()): _let_all_go()
	queue_redraw()


func _draw() -> void:
	var corner := get_viewport_rect().size
	for b in _buttons:
		if b.there <= 0.0: continue
		var c: Vector2 = corner + b.place
		var a: float = b.there * (0.46 if b.down else 0.26)
		var asked: float = b.get("asked", 0.0)                    # the words on the screen name this one: it is gold
		if asked > 0.0:
			var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0045)
			draw_circle(c, b.size, Color(1.0, 0.70, 0.26, asked * b.there * (0.34 + 0.16 * beat)))
			draw_arc(c, b.size + 7.0 + 7.0 * beat, 0.0, TAU, 56, Color(1.0, 0.74, 0.32, asked * b.there * (0.95 - 0.45 * beat)), 5.0, true)
		draw_circle(c, b.size, Color(0.96, 0.90, 0.76, a * 0.55))
		draw_arc(c, b.size, 0.0, TAU, 48, Color(0.96, 0.90, 0.76, a + 0.10 * b.there), 2.5, true)
		draw_string_outline(_font, c + Vector2(-60, 16), b.letter, HORIZONTAL_ALIGNMENT_CENTER, 120, 46, 8, Color(0.05, 0.03, 0.02, 0.55 * b.there))
		draw_string(_font, c + Vector2(-60, 16), b.letter, HORIZONTAL_ALIGNMENT_CENTER, 120, 46, Color(1.0, 0.94, 0.80, lerpf(0.82, 1.0, asked) * b.there))
	if page.may_pause and not get_tree().paused:
		for i in 2: draw_rect(Rect2(corner.x - 86.0 + i * 17.0, 40.0, 7.0, 30.0), Color(0.96, 0.90, 0.76, 0.32))
	if _shown > 0.0:
		draw_arc(_from, LEAN, 0.0, TAU, 48, Color(0.96, 0.90, 0.76, 0.16 * _shown), 2.5, true)
		draw_circle(_from + (_at - _from).limit_length(LEAN), 34.0, Color(0.96, 0.90, 0.76, 0.20 * _shown))


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if not t.pressed:
			if t.index == _skipping: _skipping = -1; _release(&"jump")
			_lift(t.index)
			return
		if get_tree().paused: return
		var corner := get_viewport_rect().size
		if t.position.x > corner.x - 130.0 and t.position.y < 110.0:
			_tap(&"pause")
			return
		if page.may_pause == false:                                # a scene is playing: a finger held anywhere skips it (cinema.gd)
			if _skipping < 0: _skipping = t.index; _press(&"jump")
			return
		var best := -1
		var near := 1e9
		for i in _buttons.size():
			var d: float = t.position.distance_to(corner + _buttons[i].place) - _buttons[i].size
			if _buttons[i].there > 0.3 and d < 46.0 and d < near: near = d; best = i
		if best >= 0:
			_fingers[t.index] = best
			_buttons[best].down = true
			_press(_buttons[best].action)
		elif t.position.x < corner.x * 0.5 and _stick < 0:
			_stick = t.index
			_from = t.position
			_at = t.position
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _stick:
		_at = event.position
		if _at.distance_to(_from) > LEAN * 1.6: _from = _at + (_from - _at).limit_length(LEAN * 1.6)       # the rest follows the thumb
		_lean()


func _lean() -> void:
	var v := (_at - _from) / LEAN
	for q: Array in [[&"move_left", -v.x], [&"move_right", v.x], [&"move_up", -v.y], [&"move_down", v.y]]:
		var how := clampf(q[1], 0.0, 1.0)
		if how > (DEAD if q[0] in [&"move_left", &"move_right"] else 0.55): Input.action_press(q[0], 1.0 if how > 0.5 or q[0] in [&"move_up", &"move_down"] else how * 0.9)
		else: Input.action_release(q[0])


func _lift(finger: int) -> void:
	if finger == _stick:
		_stick = -1
		for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]: Input.action_release(a)
	elif _fingers.has(finger):
		var b: Dictionary = _buttons[_fingers[finger]]
		b.down = false
		_release(b.action)
		_fingers.erase(finger)


func _let_all_go() -> void:
	for f in _fingers.keys(): _lift(f)
	if _stick >= 0: _lift(_stick)


func _press(action: StringName) -> void: _send(action, true)
func _release(action: StringName) -> void: _send(action, false)


## As a real event, so that menus and scenes that listen for keys hear it too.
func _send(action: StringName, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


func _tap(action: StringName) -> void:
	_press(action)
	await get_tree().create_timer(0.06).timeout
	_release(action)
