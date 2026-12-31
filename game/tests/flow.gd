extends SceneTree
## How she runs, leaps and is forgiven (docs/characters/MOVING.md). godot --headless --fixed-fps 60 --path . --script res://tests/flow.gd

var fails := 0
var she
var room: Node2D


func check(good: bool, what: String) -> void:
	print("ok   " if good else "FAIL ", what)
	if not good: fails += 1


func _init() -> void: _go.call_deferred()


func box(x: float, y: float, w: float, h: float) -> StaticBody2D:
	var b := StaticBody2D.new()
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(w, h)
	s.shape = r
	b.add_child(s)
	b.position = Vector2(x + w * 0.5, y + h * 0.5)
	room.add_child(b)
	return b


func steps(n: int) -> void: for i in n: await physics_frame


func rest(x: float, y := 0.0) -> void:
	for a: String in ["move_left", "move_right", "jump"]: Input.action_release(a)
	she.place(Vector2(x, y - 3.0))
	await steps(40)


func _go() -> void:
	room = Node2D.new()
	root.add_child(room)
	box(-4000, 0, 12000, 400)
	she = (load("res://scenes/traveller.tscn") as PackedScene).instantiate()
	room.add_child(she)
	she.wisdom.append(&"bamboo")
	await rest(0)
	# starting and stopping
	Input.action_press(&"move_right")
	var last := 0.0
	var jerk := 0.0
	var full := 0
	for i in 40:
		await physics_frame
		jerk = maxf(jerk, absf(she.velocity.x - last))
		last = she.velocity.x
		if full == 0 and last > 0.95 * she.run_speed: full = i
	check(full > 8 and full < 22, "at full speed after %d steps" % full)
	check(jerk < 50.0, "never a jolt in her speed: at most %.0f px/s in a step" % jerk)
	Input.action_release(&"move_right")
	var from: float = she.position.x
	await steps(40)
	check(absf(she.velocity.x) < 1.0 and she.position.x - from < 75.0 and she.position.x - from > 20.0, "rolls out in %.0f px" % (she.position.x - from))
	# the jump the levels were built for
	await rest(0)
	Input.action_press(&"jump")
	var top := 0.0
	var air := 0
	for i in 90:
		await physics_frame
		top = minf(top, she.position.y)
		if not she.is_on_floor(): air += 1
		elif air > 5: break
	check(top < -254.0 and top > -268.0 and air > 44 and air < 51, "a jump is %.0f px high and %d steps long" % [-top, air])
	# the second leap turns her once, and she comes down upright
	await rest(0)
	Input.action_press(&"jump"); await steps(22); Input.action_release(&"jump"); await steps(3); Input.action_press(&"jump")
	var turned := 0.0
	var was: float = she.puppet.rotation
	for i in 80:
		await physics_frame
		turned += angle_difference(was, she.puppet.rotation)
		was = she.puppet.rotation
		if she.is_on_floor() and i > 10: break
	await steps(20)
	check(absf(absf(turned) - TAU) < 0.6, "once round in her second leap (%.2f)" % turned)
	check(absf(she.puppet.rotation) < 0.02 and (she.puppet.position as Vector2).length() < 1.0, "and stands upright where she is")
	# a corner just over her head
	var lid := box(8, -330, 300, 40)
	await rest(0)
	Input.action_press(&"jump")
	top = 0.0
	for i in 60: await physics_frame; top = minf(top, she.position.y)
	check(top < -200.0, "slips by a corner over her head (%.0f)" % top)
	lid.queue_free()
	lid = box(-200, -330, 500, 40)
	await rest(0)
	Input.action_press(&"jump")
	top = 0.0
	for i in 60: await physics_frame; top = minf(top, she.position.y)
	check(top > -150.0, "but not through a roof (%.0f)" % top)
	lid.queue_free()
	# a rim all but reached, and a wall that is too high
	var wall := box(420, -254, 300, 254)
	await rest(100)
	Input.action_press(&"move_right"); await steps(14); Input.action_press(&"jump"); await steps(70)
	check(she.position.y < -240.0, "over a rim her toes had all but reached (%.0f)" % she.position.y)
	wall.queue_free()
	wall = box(420, -300, 300, 300)
	await rest(100)
	Input.action_press(&"move_right"); await steps(14); Input.action_press(&"jump"); await steps(90)
	check(she.position.y > -10.0, "a wall is still a wall (%.0f)" % she.position.y)
	print("FLOW ", "OK" if fails == 0 else "FAILED")
	quit(1 if fails else 0)
