extends Node
## Walks and jumps through the whole golden forest without a picture, and checks she never sinks, floats or gets stuck.
##   godot --headless --fixed-fps 60 --path game res://tests/walkthrough.tscn

var forest: Node2D
var she: Traveller
var time := 0.0
var worst := 0.0
var where := 0.0
var on_log := 0
var on_stump := false
var stuck := 0.0
var back := false


func _ready() -> void:
	forest = (load("res://scenes/golden.tscn") as PackedScene).instantiate()
	add_child(forest)
	she = forest.get_node(^"Traveller")
	Input.action_press(&"move_right")


func _physics_process(delta: float) -> void:
	time += delta
	if time < 0.5: return
	var x := she.position.x
	if she.is_on_floor():
		var gap := absf(forest.ground_height(x) - she.position.y)
		if gap > worst: worst = gap; where = x
		if x > 900.0 and x < 1800.0 and she.position.y < 1340.0: on_log += 1
		if absf(x - 2086.0) < 90.0 and she.position.y < 1200.0: on_stump = true
	stuck = stuck + delta if absf(she.velocity.x) < 20.0 else 0.0
	if x > 1900.0 and x < 1960.0 and not back: Input.action_press(&"jump")
	elif x > 2100.0: Input.action_release(&"jump")
	if x > 6000.0 and not back:
		back = true
		Input.action_release(&"move_right")
		Input.action_press(&"move_left")
	if stuck > 1.0 or time > 60.0 or (back and x < 200.0): _report(x)


func _report(x: float) -> void:
	var ok := back and x < 200.0 and worst < 9.0 and on_log > 60 and on_stump
	print("%s  reached %d, %.1f s, worst gap to ground %.1f px at %d, frames on log %d, stood on stump %s" % ["walk ok" if ok else "WALK FAILED", x, time, worst, where, on_log, on_stump])
	get_tree().quit(0 if ok else 1)
