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
var _art := {}
var _cap := StyleBoxFlat.new()
static var _held_for := 0.0              # seconds she has held stones by now: then the button needs no word any more
var _tone := Color.WHITE                 # the light of the place, a little of it


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://assets/fonts/Alegreya.ttf")
	for n: String in ["ground", "ring", "jump", "strike", "dash", "bloom", "interact", "grip", "thumb", "pause"]: _art[n] = load("res://assets/ui/touch/%s.webp" % n)
	_cap.set_corner_radius_all(9)
	_cap.border_width_bottom = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# name, letter, place from the lower right corner, radius
	for b: Array in [[&"jump", "A", Vector2(-190, -170), 92.0], [&"strike", "B", Vector2(-390, -130), 68.0], [&"dash", "RB", Vector2(-350, -310), 62.0], [&"bloom", "Y", Vector2(-170, -385), 66.0], [&"interact", "X", Vector2(-560, -210), 66.0], [&"grip", "RT", Vector2(-548, -432), 70.0]]:
		_buttons.append({action = b[0], letter = b[1], place = b[2], size = b[3], there = 0.0, down = false})


## Is there anything to press it for?
func _of_use(action: StringName) -> bool:
	var she := get_tree().current_scene.get_node_or_null(^"Traveller") as Traveller
	if she == null or get_tree().paused or page.may_pause == false: return false
	match action:
		&"strike": return she.wisdom.has(&"root") and not she.peaceful
		&"dash": return she.wisdom.has(&"river")
		&"bloom": return she.wisdom.has(&"memory") or she.wisdom.has(&"night") and get_tree().current_scene.get(&"glow") != null
		&"grip": return she.gripped != null or she.grippable() != null          # a button of its own: what stands before her may be both, something to touch and something to push (0.88)
		&"interact": return page.hint in [&"touch", &"mount", &"stream", &"hold_it"] or get_tree().current_scene.get(&"holding") == true or get_tree().current_scene.get(&"near_wall") == true
	return true


func _process(delta: float) -> void:
	var named: PackedStringArray = page.named()
	for b in _buttons:
		b.there = move_toward(b.there, 1.0 if _of_use(b.action) else 0.0, delta * 3.0)
		if b.action == &"grip" and b.down and b.there > 0.5: _held_for += delta
		b.press = move_toward(b.get("press", 0.0), 1.0 if b.down else 0.0, delta * (16.0 if b.down else 7.0))
		b.used = 0.0 if b.down or b.there < 0.5 else b.get("used", 0.0) + delta
		b.awake = move_toward(b.get("awake", 1.0), 1.0 if b.used < 5.0 else 0.0, delta * (5.0 if b.used < 5.0 else 0.7))
		b.asked = move_toward(b.get("asked", 0.0), 1.0 if named.has(b.letter) else 0.0, delta * 3.0)
	var she := get_tree().current_scene.get_node_or_null(^"Traveller/Puppet") as Node2D if get_tree().current_scene != null else null
	if she != null: _tone = _tone.lerp(Color.WHITE.lerp(Color(she.modulate, 1.0), 0.45), 1.0 - exp(-2.0 * delta))
	_shown = move_toward(_shown, 1.0 if _stick >= 0 else 0.0, delta * 5.0)
	if get_tree().paused and (_stick >= 0 or not _fingers.is_empty()): _let_all_go()
	queue_redraw()


## Painted, in the gold of the menus, and in the light she stands in. Each shows what her hands will do, and carries the letter the hints use. One that is not
## needed for a while steps back; one that the words name is lit.
func _draw() -> void:
	var corner := get_viewport_rect().size
	for b in _buttons:
		if b.there <= 0.0: continue
		var c: Vector2 = corner + b.place
		var asked: float = b.get("asked", 0.0)
		var down: float = b.get("press", 0.0)
		var a: float = b.there * maxf(lerpf(0.72, 1.0, b.get("awake", 1.0)), maxf(asked, down))
		var size_ := Vector2.ONE * float(b.size) * 2.3 * (1.0 - 0.07 * down)
		var box := Rect2(c - size_ * 0.5, size_)
		var gold := _tone.lerp(Color(1.12, 1.04, 0.92), maxf(asked, down) * 0.8)
		draw_texture_rect(_art.ground, box, false, Color(_tone, a * lerpf(0.74, 0.92, maxf(asked, down))))
		if asked > 0.0 or down > 0.0:
			var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0045)
			draw_circle(c, b.size * 0.94, Color(1.0, 0.64, 0.20, b.there * maxf(down * 0.42, asked * (0.20 + 0.16 * beat))))
			if asked > 0.0: draw_arc(c, b.size * 1.04 + 6.0 + 8.0 * beat, 0.0, TAU, 56, Color(1.0, 0.74, 0.32, asked * b.there * (0.95 - 0.5 * beat)), 5.0, true)
		draw_texture_rect(_art.ring, box, false, Color(gold, a))
		draw_texture_rect(_art[String(b.action)], box, false, Color(gold, a))
		# what it does, in small letters over it, for as long as the page says so
		var words: float = page.says_now if page.says.has(b.letter) else 0.0
		if b.action == &"grip" and words <= 0.01 and _held_for < 2.5: words = b.there          # until she has held something for a while, it says so itself
		if words > 0.01:
			var word: String = page.says.get(b.letter, "hold")
			var long := _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
			var from := Vector2(minf(c.x - long * 0.5, corner.x - long - 34.0), c.y - float(b.size) * 1.04 - 30.0)
			for dark: Array in [[10, 0.12], [5, 0.40]]: draw_string_outline(_font, from, word, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, dark[0], Color(0.02, 0.015, 0.01, dark[1] * words * b.there))
			draw_string(_font, from, word, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1.0, 0.94, 0.80, words * b.there))
		# its letter, on a small cap like those in the hints
		var wide := _font.get_string_size(b.letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 19.0
		var at := c + Vector2(0.62, 0.70) * float(b.size) * (1.0 - 0.07 * down)
		_cap.bg_color = Color(Color(1.0, 0.73, 0.30) * _tone, a)
		_cap.border_color = Color(0.60, 0.34, 0.10, a)
		draw_style_box(_cap, Rect2(at - Vector2(wide * 0.5, 19.0), Vector2(wide, 38.0)))
		draw_string(_font, at + Vector2(-wide * 0.5, 9.0), b.letter, HORIZONTAL_ALIGNMENT_CENTER, wide, 27, Color(0.10, 0.055, 0.02, a))
	if page.may_pause and not get_tree().paused: draw_texture_rect(_art.pause, Rect2(corner.x - 112.0, 24.0, 66.0, 66.0), false, Color(_tone, 0.72))
	if _shown > 0.0:
		var at := _from + (_at - _from).limit_length(LEAN)
		draw_texture_rect(_art.ground, Rect2(_from - Vector2.ONE * LEAN * 1.2, Vector2.ONE * LEAN * 2.4), false, Color(_tone, 0.42 * _shown))
		draw_texture_rect(_art.ring, Rect2(_from - Vector2.ONE * LEAN * 1.2, Vector2.ONE * LEAN * 2.4), false, Color(_tone, 0.62 * _shown))
		draw_texture_rect(_art.thumb, Rect2(at - Vector2(58, 58), Vector2(116, 116)), false, Color(_tone, 0.92 * _shown))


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
		if how > (DEAD if q[0] in [&"move_left", &"move_right"] else 0.55): Input.action_press(q[0], 1.0 if how > 0.36 or q[0] in [&"move_up", &"move_down"] else how * 1.3)          # a thumb that leans at all wants to run (0.84)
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


func _press(action: StringName) -> void:
	_send(action, true)
func _release(action: StringName) -> void:
	_send(action, false)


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
