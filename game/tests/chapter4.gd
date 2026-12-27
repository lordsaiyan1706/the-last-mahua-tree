extends Node
## Plays Chapter 4 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter4.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void: time += delta


func _ready() -> void:
	# the same luck every time, so a failure can be looked at again; -- --luck=5 tries another
	var luck := 1
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--luck="): luck = arg.get_slice("=", 1).to_int()
	seed(luck)
	game = (load("res://scenes/chapter4.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--shoot" in OS.get_cmdline_user_args(): return
	_play()


func frames(n: int) -> void: for i in roundi(n / Engine.time_scale): await get_tree().physics_frame


func check(ok: bool, what: String) -> void:
	log_.append(what)
	print("ok   " if ok else "FAIL ", what, "   (%d, %d) at %.0f s" % [she.position.x, she.position.y, time])
	if ok: return
	print("CHAPTER FAILED")
	get_tree().quit(1)
	set_process(false)
	await get_tree().create_timer(100.0).timeout


## Runs to x, jumping (full height) as she passes each x in jumps. Hops when a step stops her.
func run(to: float, jumps: Array = [], seconds := 14.0) -> void:
	var way := signf(to - she.position.x)
	var act := &"move_right" if way > 0.0 else &"move_left"
	var left := jumps.duplicate()
	var end := time + seconds
	Input.action_press(act)
	while (to - she.position.x) * way > 0.0 and time < end:
		if not left.is_empty() and (she.position.x - float(left[0])) * way >= 0.0 and she.is_on_floor():
			left.pop_front()
			Input.action_press(&"jump")
			await frames(27)
			Input.action_release(&"jump")
		await frames(1)
	Input.action_release(act)
	await frames(12)


func fight(reach := 620.0, seconds := 20.0) -> void:
	var end := time + seconds
	while time < end and not game.busy:
		var near: Node2D = null
		for f in get_tree().get_nodes_in_group(&"foe"):
			if not (f is Foe) or f.gone or absf(f.position.x - she.position.x) > reach or absf(f.position.y - she.position.y) > 330.0: continue
			if near == null or absf(f.position.x - she.position.x) < absf(near.position.x - she.position.x): near = f
		if near == null: break
		var d := near.position.x - she.position.x
		if absf(d) > 105.0 and game.on_land(she.position.x + signf(d) * 70.0) != 1000.0: _go_to(near.position.x)
		else:
			_go_to(she.position.x + 0.0)
			if signf(d) != she.facing: _go_to(she.position.x + signf(d) * 40.0); await frames(3)
			await tap(&"strike", 12)
		await frames(1)
	still()
	await frames(8)


func touch() -> void:
	Input.action_press(&"interact")
	await frames(3)
	Input.action_release(&"interact")
	await frames(40)
	var end := time + 14.0
	while game.busy and time < end: await frames(1)


func tap(key: StringName, wait_for: int) -> void:
	Input.action_press(key)
	await frames(2)
	Input.action_release(key)
	await frames(wait_for)


func still() -> void: for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump"]: Input.action_release(a)


func _steer(x: float) -> void:
	if x > she.position.x + 16.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif x < she.position.x - 16.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_right"); Input.action_release(&"move_left")


## Leaps from the edge at x to land around to.
func leap(x: float, to: float, twice := false) -> void:
	var end := time + 8.0
	Input.action_press(&"move_right")
	while she.position.x < x and she.is_on_floor() and time < end: await frames(1)
	Input.action_press(&"jump")
	await frames(24)
	Input.action_release(&"jump")
	var again := twice
	while not she.is_on_floor() and time < end and not game.busy:
		_go_to(to)
		if again and she.velocity.y > 60.0: again = false; await tap(&"jump", 14)
		await frames(1)
	for a: StringName in [&"move_left", &"move_right"]: Input.action_release(a)


func _go_to(x: float) -> void:
	var off := x - she.position.x
	if off > 26.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif off < -26.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_left"); Input.action_release(&"move_right")


func until(what: Callable, seconds: float) -> bool:
	var end := time + seconds
	while not what.call() and time < end: await frames(1)
	return what.call()


func bough(x: float) -> Node:
	for b in game.get_node(^"Boughs").get_children(): if absf(b.position.x - x) < 5.0: return b
	return null


func settle() -> void:
	while game.busy: await frames(1)
	await frames(20)


func _play() -> void:
	await frames(40)
	var only := OS.get_cmdline_user_args()
	for a in only:
		if a.begins_with("--odd="):
			await odd(a.get_slice("=", 1))
			get_tree().quit()
			return
	if "--sky" in only:
		game._learn_quietly()
		game.light_index = 5
		game.gate_open = true
		game.bud_open = true
		game._settle()
		she.place(Vector2(14900, 590))
		game.settle_camera()
		await frames(20)
		await sky()
		return
	await run(560)
	await fight(560.0)
	await run(1240)
	await frames(30)
	await check(game.glow > 0.95, "fireflies came to her")
	# without light the bough is not there
	await run(1600)
	game.glow = 0.0
	await run(1690)
	await frames(40)
	await check(bough(2140).seen < 0.3 and bough(2140).get_node(^"Shape").disabled, "in the dark there is no bough")
	await run(1240)
	await frames(30)
	await run(1600)
	await leap(1700, 2100)
	await check(she.is_on_floor() and she.position.y < 600 and she.position.x > 1980, "it held her while she shone")
	await leap(2280, 2650)
	await check(she.position.x > 2560 and she.position.y < 610, "over the first gap")
	await fight(500.0)
	await run(2900)
	await run(3130)
	await check(game.light_index == 1, "second light")
	await leap(3225, 3640)
	await leap(3820, 4130)
	await leap(4320, 4640)
	await check(she.position.y < 430 and she.position.x > 4560, "the islet, with %.2f of her light left" % game.glow)
	await run(4700)
	await fight(420.0, 9.0)
	await run(4780)
	await leap(4805, 5160)
	await leap(5330, 5620)
	await leap(5790, 6080)
	await check(she.position.y < 530 and she.position.x > 6000, "over the second")
	await run(6260)
	await check(game.light_index == 2, "third light")
	# ---- with the moonlight
	await run(6350)
	await until(func() -> bool: return game.beam(0) < 6640.0 and bough(6760).seen > 0.8 and game.beam(0, 0.3) > game.beam(0), 14.0)
	await leap(6365, 6740)
	await until(func() -> bool: return bough(7210).seen > 0.7, 3.0)
	await leap(6900, 7180)
	await leap(7350, 7640)
	await check(she.position.y < 490 and she.position.x > 7550, "walked with the moonlight to the first rock")
	await run(7730)
	await until(func() -> bool: return game.beam(1) < 8010.0 and bough(8240).seen > 0.8 and game.beam(1, 0.3) > game.beam(1), 14.0)
	await leap(7745, 8090, true)
	await leap(8435, 8790, true)
	await check(she.position.y < 450 and she.position.x > 8710, "the second rock")
	await run(8870)
	await until(func() -> bool: return game.beam(2) < 9090.0 and bough(9260).seen > 0.8 and game.beam(2, 0.3) > game.beam(2), 14.0)
	await leap(8885, 9220)
	await leap(9400, 9700)
	await check(she.position.x > 9620 and she.position.y < 600, "out of the wind")
	await run(9780)
	await check(game.light_index == 3, "fourth light")
	# ---- the hollow
	await run(9900)
	await run(10060)
	await touch()
	await until(func() -> bool: return she.wisdom.has(&"night") and not game.busy, 12.0)
	await check(she.wisdom.has(&"night"), "the night taught her to send her light")
	await fight(620.0, 12.0)
	await run(10560)
	var tries := 0
	while game.turned[0] != 2 and tries < 5: await touch(); await frames(20); tries += 1
	await frames(50)
	await check(game._heads[1].frame == 1 and bough(11060).seen > 0.8, "turned the first flower: its light makes a stair")
	await run(10700)
	await leap(10720, 10830)
	await leap(10880, 11040)
	await leap(11110, 11240)
	await leap(11300, 11360, true)
	await check(she.position.y < 60, "climbed the light")
	await run(11360, [], 4.0)
	tries = 0
	while game.turned[1] != 2 and tries < 5: await touch(); await frames(20); tries += 1
	await frames(40)
	await check(game._heads[2].frame == 1, "the second flower finds the third")
	await run(11700)
	await run(11960)
	await frames(30)
	await run(12200)
	tries = 0
	while game.turned[2] != 2 and not game.gate_open and tries < 5: await touch(); await frames(20); tries += 1
	await until(func() -> bool: return game.gate_open and not game.busy, 12.0)
	await check(game.gate_open, "the moon reached the last bud, and the roots drew back")
	await fight(500.0, 12.0)
	await run(13180)
	await frames(30)
	await run(13290)
	await check(game.light_index == 4, "fifth light")
	# ---- her light goes ahead
	await run(13340)
	await tap(&"bloom", 4)
	await until(func() -> bool: return game.bud_open, 4.0)
	await check(game.bud_open, "her light woke the bud across the gap")
	await frames(40)
	await leap(13365, 13760)
	await leap(13940, 14310)
	await leap(14490, 14840)
	await check(she.position.x > 14760 and she.position.y < 610, "crossed under it")
	await run(14870)
	await check(game.light_index == 5, "sixth light")
	await sky()


## What people do wrong, and coming back to a saved night.
func odd(how: String) -> void:
	match how:
		"dark":                                                  # lets her light run out on a bough
			game.light_index = 0
			she.place(Vector2(1240, 630))
			await frames(60)
			await run(1600)
			await leap(1700, 2100)
			await until(func() -> bool: return game.busy, 20.0)
			await settle()
			await check(she.position.x < 600 and she.is_on_floor(), "her light ran out, the bough let go, she woke at the last lamp")
			await check(game.glow > 0.9, "with her fireflies")
		"nostone":                                               # walks past the stone
			game.gate_open = true
			game._settle()
			game.light_index = 3
			she.place(Vector2(12700, 630))
			game.settle_camera()
			await run(13290)
			await check(she.wisdom.has(&"night"), "taught at the gap if she missed the stone")
			await frames(30)
			await run(13340)
			await check(bough(13800).seen < 0.3, "her own glow is not enough here")
			await tap(&"bloom", 4)
			await until(func() -> bool: return game.bud_open, 4.0)
			await check(game.bud_open, "the sent light is")
		"load":                                                  # each stage as read back from a save
			for st: Array in [[{}, false, false], [{gate = true}, true, false], [{gate = true, bud = true}, true, true], [{gate = true, bud = true, crossed = true}, true, true]]:
				var g: Node2D = (load("res://scenes/chapter4.tscn") as PackedScene).instantiate()
				add_child(g)
				await frames(3)
				g._restore(st[0])
				await frames(30)
				await check((g.get_node(^"GateBody/Shape") as CollisionShape2D).disabled == st[1] and g.bud_open == st[2], "loaded: %s" % str(st[0]))
				g.queue_free()
				await frames(3)
		"rush":                                                  # runs at him, strikes, and learns
			game.light_index = 7
			game.crossed = true
			she.place(Vector2(22800, 630))
			game.settle_camera()
			await run(23000)
			await until(func() -> bool: return game.baghdev.here and not game.busy, 25.0)
			await run(23300)
			await check(not game.baghdev.here and not game.met, "she ran at him: he is gone")
			var petals := she.petals
			await tap(&"strike", 4)
			await check(she._strike <= 0.0 and she.charge <= 0.0, "the staff stays down here")
			await until(func() -> bool: return game.baghdev.here, 8.0)
			await check(game.baghdev.here, "she was still: he is there again, %.1f petals lost meanwhile" % (petals - she.petals))
			await until(func() -> bool: return game.met, 16.0)
			await frames(60)
			await run(game.baghdev.position.x + 500.0, [], 6.0)
			await check(not game.baghdev.here, "ran up behind him: gone")
			await frames(60)
			await until(func() -> bool: return game.baghdev.here, 8.0)
			await check(game.baghdev.here and game.baghdev.facing > 0.0, "and there again, further on")
			game._fallen()
			await settle()
			await check(not game.silent and she.position.x < 21600, "after a fall the night sounds are back")
			await run(23000)
			await until(func() -> bool: return game.baghdev.here and not game.busy, 25.0)
			await him()
		"stand":                                                 # stops on a step of light
			game._learn_quietly()
			game.light_index = 5
			she.place(Vector2(15000, 590))
			game.settle_camera()
			await frames(20)
			await leap(15110, 15500)
			await check(she.position.x > 15330 and she.is_on_floor(), "stands on light")
			await until(func() -> bool: return game.busy, 12.0)
			await settle()
			await check(she.position.x < 15000, "it does not hold those who stand still")
			await sky()


## Stands still, is seen, and follows at a walk.
func him() -> void:
	await until(func() -> bool: return game.met, 16.0)
	await check(game.met and game.baghdev.walking, "she was still; he looked, turned, and walked")
	Input.action_press(&"walk")
	Input.action_press(&"move_right")
	var near := 1e6
	var end := time + 60.0
	while not game.finished and time < end:
		if game.baghdev.here: near = minf(near, game.baghdev.position.x - she.position.x)
		await frames(1)
	Input.action_release(&"walk")
	still()
	await check(game.finished and not game.baghdev.here, "followed him to the last trees, never nearer than %d" % near)
	await until(func() -> bool: return not game.busy, 20.0)
	await check(not game.silent, "the morning came")


## Across the sky. She only runs and leaps; the light must be there in time.
func sky() -> void:
	var from := time
	var falls := 0
	while not game.crossed and falls < 6 and time < from + 90.0:
		var on: Array = [[15105.0, 15330.0]]
		for i in game.STEPS.size(): on.append([float(game.STEPS[i][1]) - 14.0, 0.0])
		on.append([18140.0, 0.0])
		Input.action_press(&"move_right")
		while not game.crossed and not game.busy and time < from + 90.0:
			var edge := false
			for e: Array in on: if she.position.x > e[0] and she.position.x < e[0] + 60.0: edge = true
			if edge and she.is_on_floor(): Input.action_press(&"jump"); await frames(22); Input.action_release(&"jump")
			await frames(1)
		Input.action_release(&"move_right")
		if game.busy: falls += 1; await settle()
	await check(game.crossed, "ran across the sky in %.0f s, %d falls" % [time - from, falls])
	await run(21430)
	await run(23000, [], 8.0)
	await until(func() -> bool: return game.baghdev.here and not game.busy, 25.0)
	await check(game.baghdev.here and game.silent, "let her light go, and he was there")
	await him()
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()
