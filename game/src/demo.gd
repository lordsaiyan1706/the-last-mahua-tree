extends Node
## Plays a fixed list of inputs, so movement can be filmed and compared between versions.
## godot --path game --write-movie out.avi --fixed-fps 60 -- --demo

const SCRIPT := [  # seconds, actions held, and optionally: stop when she passes this x
	[1.2, []], [2.6, ["move_right", "walk"]], [0.6, []], [1.7, ["move_right"]], [0.40, ["move_right", "jump"]], [0.75, ["move_right"]],
	[3.0, ["move_left"], 2150.0], [0.42, ["move_left", "jump"]], [3.0, ["move_left"], 1640.0], [1.5, ["move_left", "walk"], 1492.0], [2.4, ["move_up"]], [0.5, []], [0.8, ["move_down"]],
	[0.1, ["jump", "move_left"]], [0.9, ["move_left"]], [0.5, []], [1.2, ["interact"]], [0.5, []],
]
var _at := 0
var _left := 0.0
var _held: Array = []


## Short walks for the golden forest: --demo=log, tree or vault.
const GOLDEN := {
	&"log": [[0.5, []], [1.3, ["move_right", "walk"]], [2.0, ["move_right"]], [0.35, ["move_right", "jump"]], [0.9, ["move_right"]]],
	&"tree": [[0.3, []], [2.6, ["move_right", "walk"]], [1.9, []]],
	&"vault": [[0.3, []], [3.6, ["move_right", "walk"]], [0.6, []]],
}
## Moments of Chapter 1, for filming.
const CHAPTER := {
	&"deer": [[0.4, []], [3.0, ["move_right"]], [1.6, []]],
	&"boughs": [[0.3, []], [3.0, ["move_right"], 5525.0], [0.45, ["move_right", "jump"]], [2.0, ["move_right"], 6300.0], [0.45, ["move_right", "jump"]], [0.4, ["move_right"]], [0.8, []]],
	&"bridge": [[0.3, []], [0.1, ["interact"]], [5.8, []], [2.2, ["move_right"]]],
	&"swim": [[3.0, ["move_right"], 1620.0], [1.2, ["move_right", "move_down"]], [0.1, ["jump", "move_right", "move_down"]], [1.0, ["move_right", "move_down"]], [1.1, ["move_right"]], [1.4, ["move_right", "move_up"]], [0.6, []]],
	&"well": [[0.3, []], [0.1, ["interact"]], [6.5, []]],
	&"flood": [[0.3, []], [0.1, ["interact"]], [6.6, []], [2.0, ["move_right"], 11650.0], [0.35, ["move_right", "jump"]], [0.35, ["move_right"]], [0.55, []], [0.3, ["jump"]], [1.2, []], [0.3, ["jump"]], [1.2, []]],
	&"falls": [[0.35, ["move_right"]], [3.2, ["move_right", "jump"]], [1.0, ["move_right", "jump"]], [1.6, ["move_right"]], [0.8, []]],
	&"memory": [[0.4, []], [0.1, ["interact"]], [11.0, []]],
	&"fling": [[0.5, []], [0.9, ["move_up"]], [0.9, ["move_right"]], [0.1, ["jump", "move_right"]], [1.0, ["move_right"]], [0.6, []]],
	&"swings": [[0.3, []], [3.0, ["move_right"], 2575.0], [0.45, ["move_right", "jump"]], [0.75, ["move_right"]], [0.62, ["move_right"]], [0.1, ["jump", "move_right"]], [0.95, ["move_right"]], [0.55, ["move_right"]], [0.1, ["jump", "move_right"]], [1.6, ["move_right", "jump"]]],
	&"moves": [[0.5, []], [0.55, ["move_right"]], [0.4, ["move_right", "jump"]], [0.75, ["move_right"]], [0.45, ["move_left"]], [0.5, []], [0.42, ["jump"]], [1.5, []]],
	&"wake": [[4.6, []], [7.0, ["move_right"]]],                 # the trailer's first shot
	&"none": [[106.5, []]],
	&"fight": [[0.6, []], [0.1, ["interact"]], [5.6, []], [0.9, ["move_right"]], [0.1, ["strike"]], [0.2, []], [0.1, ["strike"]], [0.2, []], [0.1, ["strike"]], [0.35, []], [0.55, ["move_right"]], [0.1, ["strike"]], [0.22, []], [0.1, ["strike"]], [0.22, []], [0.1, ["strike"]], [1.0, []]],
	&"arts": [[0.5, []], [0.1, ["dash", "move_right"]], [0.35, []], [0.1, ["move_left"]], [0.1, ["strike"]], [0.2, []], [0.1, ["strike"]], [0.2, []], [0.1, ["strike"]], [0.6, []], [1.1, ["strike"]], [1.2, []]],
	&"scarf": [[0.4, []], [0.1, ["interact"]], [3.6, []], [3.0, ["move_right"], 2430.0], [0.4, ["move_right", "jump"]], [3.0, ["move_right"], 2790.0], [0.45, ["move_right", "jump"]], [3.0, ["move_right"], 3155.0], [3.0, ["move_right", "jump"], 3960.0], [2.0, ["move_right"], 4980.0], [0.8, []]],
	&"chase": [[4.0, ["move_right"], 10125.0], [3.0, ["move_right", "jump"], 10800.0], [4.0, ["move_right"], 11735.0], [2.0, ["move_right", "jump"], 11960.0], [2.0, ["move_right"], 12215.0], [2.0, ["move_right", "jump"], 12450.0], [2.0, ["move_right"], 12700.0], [2.0, ["move_right", "jump"], 12910.0], [2.0, ["move_right"], 13085.0], [1.0, ["move_right", "jump"], 13170.0], [3.0, ["move_right"], 13970.0], [4.0, ["move_right", "jump"], 14960.0], [2.0, ["move_right"], 15390.0], [3.0, []]],
	&"grove": [[0.5, []], [1.6, ["move_right"]], [9.0, ["move_right", "walk"]], [3.0, []]],
	&"flight": [[0.6, []], [0.35, ["move_right"]], [2.6, ["move_right", "jump"]], [2.0, []]],
	&"stone": [[0.3, []], [3.4, ["move_right", "grip"]], [0.3, []]],
	&"mahua": [[0.2, []], [1.0, ["move_right", "walk"]], [0.4, []], [0.1, ["interact"]], [21.0, []]],
}
var plan: Array = SCRIPT


func _physics_process(delta: float) -> void:
	_left -= delta
	var step: Array = plan[_at - 1] if _at > 0 else []
	if step.size() > 2:
		var x: float = (get_parent().get_node(^"Traveller") as Node2D).position.x
		if (x - float(step[2])) * (-1.0 if step[1].has("move_left") else 1.0) > 0.0: _left = 0.0
	if _left > 0.0: return
	for a: String in _held: Input.action_release(a)
	if _at >= plan.size(): get_tree().quit(); return
	_left = plan[_at][0]
	_held = plan[_at][1]
	for a: String in _held: Input.action_press(a)
	_at += 1
