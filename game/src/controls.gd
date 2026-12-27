extends Node
## Keyboard and gamepad bindings, in one readable place.

const KEYS := {
	&"move_left": [KEY_A, KEY_LEFT], &"move_right": [KEY_D, KEY_RIGHT], &"move_up": [KEY_W, KEY_UP], &"move_down": [KEY_S, KEY_DOWN],
	&"jump": [KEY_SPACE], &"walk": [KEY_SHIFT], &"interact": [KEY_E], &"bloom": [KEY_B], &"zoom_in": [KEY_EQUAL], &"zoom_out": [KEY_MINUS],
}
const BUTTONS := {&"jump": JOY_BUTTON_A, &"interact": JOY_BUTTON_X, &"bloom": JOY_BUTTON_Y}
const STICK := {&"move_left": [JOY_AXIS_LEFT_X, -1.0], &"move_right": [JOY_AXIS_LEFT_X, 1.0], &"move_up": [JOY_AXIS_LEFT_Y, -1.0], &"move_down": [JOY_AXIS_LEFT_Y, 1.0]}


func _enter_tree() -> void:
	for action: StringName in KEYS:
		InputMap.add_action(action, 0.2)
		for key: Key in KEYS[action]:
			var e := InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action, e)
	for action: StringName in BUTTONS:
		var e := InputEventJoypadButton.new()
		e.button_index = BUTTONS[action]
		InputMap.action_add_event(action, e)
	for action: StringName in STICK:
		var e := InputEventJoypadMotion.new()
		e.axis = STICK[action][0]
		e.axis_value = STICK[action][1]
		InputMap.action_add_event(action, e)
