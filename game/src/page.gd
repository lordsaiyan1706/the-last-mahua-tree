class_name Page
extends CanvasLayer
## Words on screen: title, gentle key hints, what she has gathered, the pause menu, and fading to dark.

signal begin_again
signal return_to_light

const CREAM := Color(0.98, 0.90, 0.74)
const WORDS := {   # keyboard, gamepad
	&"move": ["A   D     to walk          Space     to jump", "Stick   to walk          A   to jump"], &"jump": ["Hold Space longer to jump higher", "Hold A longer to jump higher"],
	&"climb": ["Hold W to climb", "Hold up to climb"], &"push": ["Walk against the stone to push it", "Walk against the stone to push it"],
	&"glide": ["Hold Space in the air to open your scarf", "Hold A in the air to open your scarf"], &"run": ["Run!", "Run!"],
	&"touch": ["E   to touch", "X   to touch"],
}
var dark: ColorRect
var hint := &""
var _title: VBoxContainer
var _hint: Label
var _count: Label
var _menu: Control
var _pad := false
var _sound_button: Button
var _count_left := 0.0
var _font := FontVariation.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font.base_font = load("res://assets/fonts/Alegreya.ttf")
	_title = VBoxContainer.new()
	_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_title.offset_top = 190.0
	add_child(_title)
	_title.modulate.a = 0.0
	_hint = _label("", 34)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.offset_bottom = -70.0
	_hint.modulate.a = 0.0
	add_child(_hint)
	_count = _label("", 32)
	_count.position = Vector2(56, 40)
	_count.modulate.a = 0.0
	add_child(_count)
	dark = ColorRect.new()
	dark.color = Color(0.02, 0.03, 0.02)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	move_child(dark, 0)
	_make_menu()


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override(&"font", _font)
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", CREAM)
	l.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override(&"shadow_outline_size", 12)
	return l


func _make_menu() -> void:
	_menu = ColorRect.new()
	(_menu as ColorRect).color = Color(0.02, 0.04, 0.03, 0.72)
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_menu)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override(&"separation", 18)
	_menu.add_child(box)
	for entry: Array in [["Continue", pause], ["Return to the last light", func() -> void: pause(); return_to_light.emit()], ["Sound: " + Sound.NAMES[Sound.level], func() -> void: _sound_button.text = "Sound: " + Sound.next_level()], ["Begin again", func() -> void: pause(); begin_again.emit()], ["Leave", func() -> void: get_tree().quit()]]:
		var b := Button.new()
		b.text = entry[0]
		b.flat = true
		b.add_theme_font_override(&"font", _font)
		b.add_theme_font_size_override(&"font_size", 46)
		b.add_theme_color_override(&"font_color", CREAM * Color(0.8, 0.8, 0.8))
		for state: StringName in [&"font_hover_color", &"font_focus_color", &"font_pressed_color"]: b.add_theme_color_override(state, Color(1.0, 0.72, 0.30))
		b.pressed.connect(entry[1])
		box.add_child(b)
		if (entry[0] as String).begins_with("Sound"): _sound_button = b
	_menu.hide()


func pause() -> void:
	_menu.visible = not _menu.visible
	get_tree().paused = _menu.visible
	if _menu.visible: (_menu.get_child(0).get_child(0) as Button).grab_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventKey: _pad = false
	elif event is InputEventJoypadButton: _pad = true
	if event.is_action_pressed(&"pause"): pause()


func _process(delta: float) -> void:
	if hint != &"": _hint.text = WORDS[hint][1 if _pad else 0]
	_hint.modulate.a = move_toward(_hint.modulate.a, 0.92 if hint != &"" else 0.0, delta * 2.2)
	_count_left -= delta
	_count.modulate.a = move_toward(_count.modulate.a, 1.0 if _count_left > 0.0 else 0.0, delta * 2.5)


func gathered(flowers: int, of_flowers: int, feathers: int, of_feathers: int) -> void:
	_count.text = "Mahua flowers  %d / %d" % [flowers, of_flowers] + ("        Feathers  %d / %d" % [feathers, of_feathers] if feathers > 0 else "")
	_count_left = 3.0


func title(big: String, small: String) -> void:
	for c in _title.get_children(): c.queue_free()
	_title.add_child(_label(big, 104))
	_title.add_child(_label(small, 42))
	create_tween().tween_property(_title, ^"modulate:a", 1.0, 1.6)


func clear_title() -> void: create_tween().tween_property(_title, ^"modulate:a", 0.0, 1.4)


func fade(to: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(dark, ^"color:a", to, seconds)
	await t.finished
