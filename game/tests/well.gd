extends Node
## Plays The Stepped Well from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/well.tscn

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
	game = (load("res://scenes/well.tscn") as PackedScene).instantiate()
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
		_hands(way, left.is_empty())
		await frames(1)
	Input.action_release(act)
	Input.action_release(&"grip")
	await frames(12)

## As a player would: the trigger is held while a stone is in her way.
func _hands(way: float, may := true) -> void:
	for s: Node2D in get_tree().get_nodes_in_group(&"stone"):
		var d: float = (s.position.x - she.position.x) * way
		if may and d > 0.0 and d < float(s.call(&"body").x) + 110.0 and absf(float(s.call(&"foot")) - she.position.y - 12.0) < 62.0: Input.action_press(&"grip"); return
	Input.action_release(&"grip")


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


func still() -> void: for a: StringName in [&"grip", &"move_left", &"move_right", &"move_up", &"move_down", &"jump"]: Input.action_release(a)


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


func settle() -> void:
	while game.busy: await frames(1)
	await frames(20)


## Presses B until the world is what it was (or what it is).
func remember(on := true) -> void:
	var end := time + 6.0
	while game.remembering != on and time < end:
		await tap(&"bloom", 6)
	await frames(18)


func rested() -> void: await until(func() -> bool: return game.held_breath > 0.98, 6.0)


func _play() -> void:
	await frames(40)
	var part := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): part = arg.get_slice("=", 1)
	if part != "": await _from(part)
	if part in [""]: await _short_ways()
	if part in ["", "garden"]: await _garden()
	if part in ["", "garden", "well"]: await _well()
	if part in ["", "garden", "well", "east"]: await _east()
	if part in ["", "garden", "well", "east", "climb"]: await _climb()
	if part in ["", "garden", "well", "east", "climb", "bridge"]: await _bridge()
	print("chapter ok   %d s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


## What must NOT work: the walls that make the puzzles.
func _short_ways() -> void:
	await run(2640.0)
	for i in 3: await leap(-1e6, 2300.0, true)
	await check(she.position.y > 700.0, "cannot jump up to the lamp's ledge")
	await run(5640.0)
	await leap(5660.0, 7450.0, true)
	await check(she.position.y > 1000.0, "cannot leap to the island")
	await _out_of_the_well()
	await _stone_goes_home()


## A stone left in a doorway of the other time goes back to where it lay, and never blocks the way for good.
func _stone_goes_home() -> void:
	var stone := game.get_node(^"KeptEast") as PushStone
	var home := stone.position
	var was := she.position
	await run(she.position.x + 60.0)
	await remember()
	stone.position = Vector2(10320, 900)
	await until(func() -> bool: return not game.remembering, 14.0)
	await frames(10)
	await check(absf(stone.position.x - home.x) < 8.0, "a stone caught between two times goes home")
	await rested()


func _out_of_the_well() -> void:
	for x: float in [6700.0, 6300.0, 5900.0, 5500.0]:
		var end := time + 9.0
		while time < end and not (she.is_on_floor() and she.position.x < x + 60.0):
			_go_to(x)
			if she.is_on_floor() and she.is_on_wall(): Input.action_press(&"jump"); await frames(26); Input.action_release(&"jump")
			await frames(1)
	still()
	await frames(10)
	await check(she.position.y < 930.0 and she.position.x < 5700.0, "climbed out by the steps")


func _tend(k: StringName) -> void:
	await rested()
	await run(game.BEDS[k].x + (20.0 if she.position.x > game.BEDS[k].x else -20.0))
	await remember()
	await touch()
	await until(func() -> bool: return not game.remembering, 4.0)
	await frames(30)
	await check(game.tended == k, "gave the water to seedling %s" % k)


func _up(x: float, y: float) -> void:
	for i in 5:
		if she.is_on_floor() and she.position.y < y + 14.0 and absf(she.position.x - x) < 210.0: return
		await _leap_to(x)
	await check(false, "reached %d, %d" % [x, y])


## A double leap from where she stands.
func _leap_to(x: float, change := false) -> void:
	var end := time + 5.0
	Input.action_press(&"jump")
	await frames(26)
	Input.action_release(&"jump")
	if change: await tap(&"bloom", 2)
	var again := true
	while not she.is_on_floor() and time < end:
		_go_to(x)
		if again and she.velocity.y > -40.0: again = false; Input.action_press(&"jump"); await frames(24); Input.action_release(&"jump")
		await frames(1)
	still()
	await frames(8)


func _climb_a() -> void:
	await run(3180.0)
	await _up(3170.0, 640.0)
	await _up(2890.0, 440.0)
	await run(2780.0, [], 2.0)
	await _up(2400.0, 280.0)
	await check(she.position.y < 300.0, "up the first tree, to the lamp's ledge")


func _garden() -> void:
	await fight(900.0)
	await run(4700.0)
	await fight(700.0)
	await _tend(&"a")
	await _climb_a()
	await run(1960.0, [2340.0])
	await run(2700.0, [], 16.0)
	await until(func() -> bool: return she.is_on_floor(), 3.0)
	await check(game.get_node(^"Fallen").position.y > 700.0, "pushed the fallen stone off the ledge")
	await run(2900.0, [], 5.0)
	await check(game.get_node(^"Fallen").position.x < 2900.0, "her own tree is in the way (%d)" % game.get_node(^"Fallen").position.x)
	await rested()
	await remember()
	await run(3300.0)
	await remember(false)
	await _tend(&"b")
	await run(3080.0)
	await _back_over()
	await run(3990.0, [], 22.0)
	await settle()
	await check(game.gate_open, "with the first tree never grown, the stone reaches the plate")
	await run(4700.0, [3700.0])
	await _up(4400.0, 650.0)
	await _up(4760.0, 440.0)
	await _up(5080.0, 236.0)
	await check(game.count("Feathers") == 1, "the second tree leads to a feather")
	await run(4640.0)
	await until(func() -> bool: return she.is_on_floor() and she.position.y > 880.0, 5.0)
	await _tend(&"a")
	await _climb_a()
	await run(930.0)
	await touch()
	await check(game.lit[&"west"], "the first lamp")


## Past the stone, to its left side.
func _back_over() -> void:
	await run(2980.0)
	await _leap_to(2620.0)
	await run(2600.0)


func _swim_to(at: Vector2, seconds: float) -> void:
	var end := time + seconds
	while time < end and she.swimming and she.position.distance_to(at) > 60.0:
		for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]: Input.action_release(a)
		if at.x > she.position.x + 20.0: Input.action_press(&"move_right")
		elif at.x < she.position.x - 20.0: Input.action_press(&"move_left")
		if at.y < she.position.y - 20.0: Input.action_press(&"move_up")
		if Engine.get_physics_frames() % 34 == 0 and she.position.y - she.water.surface() > 230.0: Input.action_press(&"jump")
		await frames(2)
		Input.action_release(&"jump")
	still()


func _out_of_water(x: float) -> void:
	var end := time + 3.0
	while she.swimming and time < end: await tap(&"jump", 4)
	Input.action_press(&"jump")
	var again := true
	end = time + 3.0
	while not she.is_on_floor() and time < end:
		_go_to(x)
		if again and she.velocity.y > -60.0: again = false; Input.action_release(&"jump"); await frames(1); Input.action_press(&"jump")
		await frames(1)
	still()
	await frames(6)


func _well() -> void:
	await run(8450.0, [3730.0], 40.0)
	await until(func() -> bool: return she.is_on_floor(), 4.0)
	await check(she.position.y > 1850.0, "down on the dry floor (%d)" % she.position.x)
	await rested()
	await remember()
	await until(func() -> bool: return she.swimming, 1.5)
	await _swim_to(Vector2(8600.0, 1725.0), 3.0)
	await _out_of_water(8800.0)
	await check(she.position.y < 1460.0 and she.position.x > 8690.0, "the water of that time lifts her to the wheel (%d, breath %.2f)" % [she.position.y, game.held_breath])
	await remember(false)
	await rested()
	await run(8836.0)
	await remember()
	await touch()
	await check(game.high, "turned the wheel, then")
	await remember(false)
	await rested()
	await remember()
	await until(func() -> bool: return she.swimming, 2.5)
	await _swim_to(Vector2(7690.0, 1140.0), 7.0)
	await _out_of_water(7500.0)
	await check(she.position.y < 980.0 and absf(she.position.x - 7450.0) < 180.0, "swam to the island (breath %.2f)" % game.held_breath)
	await remember(false)
	await run(7450.0)
	await touch()
	await check(game.lit[&"well"], "the second lamp")
	await rested()
	await run(7200.0)
	await until(func() -> bool: return she.is_on_floor(), 4.0)
	await run(6800.0, [], 3.0)
	await rested()
	await remember()
	await until(func() -> bool: return she.swimming, 2.0)
	await _swim_to(Vector2(6560.0, 1138.0), 6.0)
	await _out_of_water(6450.0)
	await remember(false)
	await check(game.gathered.has("Feathers/Feather3"), "the high water leads to a feather (%d, %d)" % [she.position.x, she.position.y])


func _east() -> void:
	# by the wheel's ledge again, and out over the far rim
	await rested()
	await run(8440.0, [], 9.0)
	await until(func() -> bool: return she.is_on_floor(), 4.0)
	await rested()
	await remember()
	await until(func() -> bool: return she.swimming, 1.5)
	await _swim_to(Vector2(8860.0, 1138.0), 7.0)
	await _out_of_water(9080.0)
	await check(she.position.x > 8960.0 and she.position.y < 930.0, "out on the far rim (breath %.2f)" % game.held_breath)
	await remember(false)
	await run(9600.0)
	await _up(9750.0, 750.0)
	await _up(9560.0, 330.0)
	await check(game.gathered.has("Feathers/Feather2"), "the kept stone is also a step")
	await run(9400.0)
	await until(func() -> bool: return she.is_on_floor() and she.position.y > 880.0, 4.0)
	await run(9990.0, [], 6.0)
	var stone := game.get_node(^"KeptEast") as Node2D
	await check(stone.position.x < 10100.0, "rubble stops the stone (%d)" % stone.position.x)
	await rested()
	await remember()
	await run(11250.0, [], 6.6)
	await remember(false)
	await check(stone.position.x > 10570.0, "through, then (%d, breath %.2f)" % [stone.position.x, game.held_breath])
	await run(11700.0, [], 14.0)
	await check(game._on_plate(stone, game.get_node(^"PlateEast")), "through the gate that is open now, onto the plate")
	await run(11780.0, [11440.0])
	await run(11900.0)
	await rested()
	await remember()
	await run(12460.0, [], 4.0)
	await remember(false)
	await check(she.position.x > 12380.0, "its weight holds the door open, then")
	await fight(700.0)
	await run(12900.0)
	await touch()
	await check(game.lit[&"east"] and game.returned, "the third lamp: the water is here again")


func _climb() -> void:
	await run(9000.0, [11680.0], 16.0)
	await run(8900.0)
	await until(func() -> bool: return she.swimming, 3.0)
	await check(she.swimming, "swims in the water of today")
	await _swim_to(Vector2(7690.0, 1140.0), 12.0)
	await _out_of_water(7500.0)
	await _tend(&"c")
	await run(7340.0)
	await _up(7260.0, 700.0)
	await _up(7640.0, 490.0)
	await _up(7270.0, 270.0)
	await _up(7690.0, 50.0)
	await check(she.position.y < 60.0, "up the island's tree")
	await rested()
	for s: Array in [[7690.0, 8090.0, -160.0, true], [8090.0, 8490.0, -370.0, false], [8490.0, 8090.0, -580.0, true], [8090.0, 8490.0, -790.0, false]]: await _over(s[0], s[1], s[2], s[3])
	await run(8375.0, [], 2.0)
	await _up(8060.0, -1000.0)
	await run(8090.0, [], 2.0)
	await check(game.light_index == 7, "the light on the bridge")


func _over(before: float, x: float, y: float, then: bool) -> void:
	for i in 3:
		if game.remembering == then: await remember(not then)
		await run(before + signf(x - before) * 105.0, [], 1.5)
		await _leap_to(x, true)
		if she.position.y < y + 14.0 and absf(she.position.x - x) < 200.0: return check(true, "slab at %d, %s (breath %.2f)" % [y, "then" if then else "now", game.held_breath])
		await check(she.position.y < y + 260.0, "fell from %d" % y)


func _bridge() -> void:
	var stone := game.get_node(^"KeptHigh") as Node2D
	await remember(false)
	await run(8080.0)
	await run(7690.0, [], 6.0)
	await rested()
	await remember()
	await run(6700.0, [], 8.0)
	await remember(false)
	await check(stone.position.x < 7090.0, "the stone went through the rubble above (%d)" % stone.position.x)
	await run(6700.0, [], 9.0)
	await check(game._on_plate(stone, game.get_node(^"PlateHigh")), "and lies on the plate")
	await run(6950.0)
	await run(6470.0, [6930.0])
	await rested()
	await remember()
	if "--talk" in OS.get_cmdline_user_args(): print("door: on plate %s, past %.1f, stone %s, she %s" % [game._on_plate(stone, game.get_node(^"PlateHigh")), game.past, stone.position, she.position])
	await run(5900.0, [], 4.0)
	await remember(false)
	await run(5760.0)
	await check(game.light_index == 8, "past the last door, to the last light")
	await rested()
	await run(5640.0)
	for s: Array in [[5760.0, 5430.0, -1210.0, true], [5430.0, 5040.0, -1420.0, false], [5040.0, 5430.0, -1630.0, true], [5430.0, 5840.0, -1830.0, false]]: await _over(s[0], s[1], s[2], s[3])
	await _up(6300.0, -2020.0)
	await run(7120.0)
	await touch()
	await until(func() -> bool: return not game.busy, 40.0)
	await check(game.finished, "the whole place, from its top to its water")


## Starts a later part directly.
func _from(part: String) -> void:
	var at := {"garden": Vector2(5080, 890), "well": Vector2(930, 270), "east": Vector2(7450, 950), "climb": Vector2(12900, 890), "bridge": Vector2(8060, -1010)}[part] as Vector2
	if part != "garden": game.tended = &"a"; game.gate_open = true; game.lit[&"west"] = true; game.get_node(^"Fallen").position = Vector2(3900, 890)
	if part in ["east", "climb", "bridge"]: game.high = true; game.lit[&"well"] = true
	if part in ["climb", "bridge"]: game.lit[&"east"] = true; game.returned = true; game.get_node(^"KeptEast").position.x = 11560.0
	if part == "bridge": game.light_index = 7
	game._settle()
	she.place(at)
	game.settle_camera()
	await frames(40)
