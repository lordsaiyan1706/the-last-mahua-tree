extends SceneTree
## Every feather of the two new levels can be had by what she can do there (0.90).      godot --headless --fixed-fps 60 --path game --script res://tests/secrets.gd
var bad := 0
var g: Node2D
var she: CharacterBody2D
func check(ok: bool, what: String) -> void: print("ok   " if ok else "FAIL ", what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await physics_frame
func still() -> void: for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump"]: Input.action_release(a)
func _init() -> void: _go.call_deferred()


func to(x: float) -> void:
	var off := x - she.position.x
	if off > 24.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif off < -24.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_left"); Input.action_release(&"move_right")


## Walks to from_x, leaps, and lands near (at.x, at.y). twice: a second leap. sail: with the scarf open all the way.
func leap(from_x: float, at: Vector2, twice := false, sail := false) -> bool:
	for tries in 6:
		for i in 300:
			if not she.is_on_floor() or absf(she.position.x - from_x) < 28.0: break
			to(from_x); await frames(1)
		still(); await frames(4); Input.action_press(&"jump")
		var again := twice
		for i in 1500:
			await frames(1)
			if i == 26 and not sail: Input.action_release(&"jump")
			if again and i > 26 and she.velocity.y > -60.0: again = false; Input.action_press(&"jump"); await frames(24); if not sail: Input.action_release(&"jump")
			if sail or she.position.y < at.y + 60.0 or absf(at.x - she.position.x) > 330.0: to(at.x)
			if i > 30 and she.is_on_floor(): break
		still(); await frames(8)
		if OS.has_environment("TELL"): print("   try ", tries, " at ", she.position.round(), " for ", at)
		if absf(she.position.y - at.y) < 40.0 and absf(she.position.x - at.x) < 260.0: return true
	return false


func open(level: String) -> void:
	change_scene_to_file("res://scenes/%s.tscn" % level); await frames(8)
	g = current_scene; g._saves = false; g.busy = false; she = g.traveller; she.held = false
	g._seen = {&"tree": true, &"out": true, &"meets": true, &"brink": true, &"hall": true}


func has(i: int) -> bool: return g.gathered.has("Feathers/" + g.get_node(^"Feathers").get_child(i).name)


func _go() -> void:
	await open("nest")
	g._take_up(true); g._rest = 1e9; g._crooks.clear()
	she.place(Vector2(1600, 554)); await frames(20)
	await leap(1440.0, Vector2(1180, 290), true); await leap(1070.0, Vector2(820, 50), true); await leap(980.0, Vector2(1140, -220), true); await leap(1030.0, Vector2(760, -490), true)
	still(); for i in 90: to(760.0); await frames(1)
	still(); if not has(0): Input.action_press(&"jump"); await frames(40); still()
	check(has(0), "the boughs that lead away from the tree")
	g._in = 1.0; she.place(Vector2(2420, -3806)); await frames(20)
	await leap(2240.0, Vector2(2050, -3560)); if not has(1): Input.action_press(&"jump"); await frames(40); still()
	check(has(1), "the small shelf in the hollow")
	she.place(Vector2(1400, -6406)); await frames(20)
	Input.action_press(&"move_left"); await frames(16); Input.action_press(&"jump")
	for i in 900: await frames(1); to(1180.0); if she.is_on_floor() and she.position.y > -6380.0: break
	still(); await frames(10)
	if she.position.y > -5400.0: await leap(1060.0, Vector2(760, -5560)); await leap(900.0, Vector2(1330, -5840), true)
	for i in 90: to(1330.0); await frames(1)
	still(); if not has(2): Input.action_press(&"jump"); await frames(40); still()
	check(has(2), "under the left end of the limb (%d, %d)" % [she.position.x, she.position.y])
	await open("deep")
	she.place(Vector2(2300, 2500)); Input.action_press(&"jump")
	for i in 900: await frames(1); to(1420.0); if she.is_on_floor(): break
	still(); await frames(10); if not has(0): Input.action_press(&"jump"); await frames(40); still()
	check(has(0), "sailing left out of the shaft (%d, %d)" % [she.position.x, she.position.y])
	g.carries = "W1"; she.place(Vector2(3450, 6292)); await frames(40)
	await leap(3500.0, Vector2(3660, 6090)); await leap(3700.0, Vector2(3880, 5880)); await leap(3840.0, Vector2(3640, 5680)); await leap(3700.0, Vector2(3960, 5560))
	for i in 60: to(4000.0); await frames(1)
	still(); if not has(1): Input.action_press(&"jump"); await frames(40); still()
	check(has(1), "over the caps on the right (%d, %d)" % [she.position.x, she.position.y])
	g.carries = "W3"; she.place(Vector2(1700, 8992)); await frames(40)
	await leap(1640.0, Vector2(1480, 8790)); await leap(1420.0, Vector2(1240, 8580)); await leap(1160.0, Vector2(1120, 8420)); await leap(1040.0, Vector2(900, 8260))
	for i in 60: to(880.0); await frames(1)
	still(); if not has(2): Input.action_press(&"jump"); await frames(40); still()
	check(has(2), "up the caps at the far left (%d, %d)" % [she.position.x, she.position.y])
	she.place(Vector2(-400, 13590)); await frames(30); for i in 120: to(-700.0); await frames(1)
	still(); check(has(3), "out in the still water")
	print("SECRETS %s" % ("FAILED %d" % bad if bad else "OK")); quit(1 if bad else 0)
