extends Node
## Keyboard and gamepad bindings, in one readable place.

const KEYS := {
	&"move_left": [KEY_A, KEY_LEFT], &"move_right": [KEY_D, KEY_RIGHT], &"move_up": [KEY_W, KEY_UP], &"move_down": [KEY_S, KEY_DOWN],
	&"jump": [KEY_SPACE], &"walk": [KEY_SHIFT], &"interact": [KEY_E], &"strike": [KEY_J], &"dash": [KEY_K], &"bloom": [KEY_B], &"compare": [KEY_V], &"pause": [KEY_ESCAPE], &"zoom_in": [KEY_EQUAL], &"zoom_out": [KEY_MINUS],
}
const BUTTONS := {&"jump": JOY_BUTTON_A, &"interact": JOY_BUTTON_X, &"strike": JOY_BUTTON_B, &"dash": JOY_BUTTON_RIGHT_SHOULDER, &"bloom": JOY_BUTTON_Y, &"pause": JOY_BUTTON_START}
const STICK := {&"move_left": [JOY_AXIS_LEFT_X, -1.0], &"move_right": [JOY_AXIS_LEFT_X, 1.0], &"move_up": [JOY_AXIS_LEFT_Y, -1.0], &"move_down": [JOY_AXIS_LEFT_Y, 1.0]}


var touch := OS.has_feature("mobile") or OS.get_environment("MAHUA_TOUCH") == "1"      # played with thumbs
var carry_x := -1.0                    # her place, as a share of the world's width, when switching versions


## Swaps between the evolved forest and the first version, keeping her in the same part of it.
func compare(from: Node, share: float) -> void:
	carry_x = share
	var old := from.scene_file_path.ends_with("golden.tscn")
	get_tree().change_scene_to_file.call_deferred("res://scenes/forest.tscn" if old else "res://scenes/golden.tscn")


func _enter_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"fine", 0.0 if touch else 1.0)
	for action: StringName in KEYS:
		InputMap.add_action(action, 0.2)
		for key: Key in KEYS[action]:
			var e := InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action, e)
	if touch: Input.emulate_mouse_from_touch = true
	for click: Array in [] if touch else [[&"strike", MOUSE_BUTTON_LEFT], [&"dash", MOUSE_BUTTON_RIGHT]]:
		var e := InputEventMouseButton.new()
		e.button_index = click[1]
		InputMap.action_add_event(click[0], e)
	for action: StringName in BUTTONS:
		var e := InputEventJoypadButton.new()
		e.button_index = BUTTONS[action]
		InputMap.action_add_event(action, e)
	for action: StringName in STICK:
		var e := InputEventJoypadMotion.new()
		e.axis = STICK[action][0]
		e.axis_value = STICK[action][1]
		InputMap.action_add_event(action, e)
