extends SceneTree
## Somebody who presses anything at all. Looks for errors, for places outside the world, and for places she cannot leave.
##   godot --headless --fixed-fps 60 --path game --script res://tests/monkey.gd -- --scene=lamps --luck=3 --minutes=8

func _initialize() -> void: _go()


func _go() -> void:
	var where := "lamps"
	var luck := 1
	var minutes := 8.0
	for a in OS.get_cmdline_user_args():
		match a.get_slice("=", 0):
			"--scene": where = a.get_slice("=", 1)
			"--luck": luck = a.get_slice("=", 1).to_int()
			"--minutes": minutes = a.get_slice("=", 1).to_float()
	seed(luck)
	change_scene_to_file("res://scenes/%s.tscn" % where)
	for i in 40: await process_frame
	var game := current_scene
	var she: Node2D = game.get("traveller")
	var lights: int = game._crooks.size()
	# begin anywhere on the way
	var from := luck % lights
	game.light_index = from
	if where == "lamps":
		game.taught = true
		game.lamp.open = luck % 2 == 0
		for k in 5: game.burning[k] = k < from
		var x: float = game._crooks[from].node.position.x + 130.0
		game.lamp.put(Vector2(x, game.on_land(x)))
		game._home = game.lamp.position
	she.place(game._crooks[from].node.position + Vector2(-10, -8))
	var box := Rect2(she.position, Vector2.ONE)
	var lately := Rect2(she.position, Vector2.ONE)
	var worst := 0.0
	var worst_at := Vector2.ZERO
	var still := 0.0
	var keys: Array = [&"move_left", &"move_right", &"move_up", &"move_down", &"jump", &"interact", &"light", &"dash", &"strike"].filter(func(k: StringName) -> bool: return InputMap.has_action(k))
	var frames := int(minutes * 3600.0)
	for i in frames:
		if i % 9 == 0:
			var k: StringName = keys[randi() % keys.size()]
			if randf() < 0.45: k = [&"move_right", &"move_right", &"move_left", &"jump"][randi() % 4]
			if Input.is_action_pressed(k): Input.action_release(k)
			else: Input.action_press(k)
		await physics_frame
		if not is_instance_valid(game) or game.finished: break
		box = box.expand(she.position)
		lately = lately.expand(she.position)
		still += 1.0 / 60.0
		if lately.size.x > 260.0 or lately.size.y > 200.0 or game.busy: lately = Rect2(she.position, Vector2.ONE); still = 0.0
		if still > worst: worst = still; worst_at = she.position
	var out: bool = box.position.x < 40.0 or box.end.x > game.width + 200.0 or box.position.y < game.ceiling - 1500.0
	print("monkey %s %d: from light %d, walked %s to %s, longest in one place %.0f s at %s%s%s" % [where, luck, from, box.position.round(), box.end.round(), worst, worst_at.round(), "  FAIL outside" if out else "", "  FAIL stuck" if worst > 100.0 else ""])
	quit(1 if out or worst > 100.0 else 0)
