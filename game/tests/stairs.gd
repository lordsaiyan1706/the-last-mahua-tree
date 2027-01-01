extends Node
## Plays The Water Stairs from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/stairs.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	if "--stones" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 30 == 0: print("%.1f she %s B %s A %s" % [time, she.position.round(), game.get_node(^"StoneB").position.round(), game.get_node(^"StoneA").position.round()])


func _ready() -> void:
	# the same luck every time, so a failure can be looked at again; -- --luck=5 tries another
	var luck := 1
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--luck="): luck = arg.get_slice("=", 1).to_int()
	seed(luck)
	game = (load("res://scenes/stairs.tscn") as PackedScene).instantiate()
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


func leaf(n: StringName) -> Node2D: return game.get_node("Afloat/" + String(n)) as Node2D


## A single leap from where she stands: she has no other yet.
func hop(x: float) -> void:
	var end := time + 5.0
	Input.action_press(&"jump")
	for i in 27: _go_to(x); await frames(1)
	Input.action_release(&"jump")
	while not she.is_on_floor() and not she.swimming and time < end:
		_go_to(x)
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 4 == 0: print("hop %d,%d v%d,%d" % [she.position.x, she.position.y, she.velocity.x, she.velocity.y])
		await frames(1)
	still()
	await frames(8)


func call_water(x: float) -> void:
	await until(func() -> bool: return game._still(), 8.0)
	await run(x, [], 8.0)
	var before: int = game.at
	await touch()
	if game.at == before: await touch()
	if game.at == before: await check(false, "the wheel turns")
	await until(func() -> bool: return game._still(), 8.0)
	await frames(20)


func swim(x: float, y: float, seconds := 12.0) -> void:
	var end := time + seconds
	while time < end and she.swimming and (absf(she.position.x - x) > 26.0 or absf(she.position.y - y) > 40.0):
		_steer(x)
		if she.position.y > y + 24.0: Input.action_release(&"move_down"); Input.action_press(&"move_up")
		elif she.position.y < y - 24.0: Input.action_release(&"move_up"); Input.action_press(&"move_down")
		else: Input.action_release(&"move_up"); Input.action_release(&"move_down")
		await frames(1)
	still()


## Out of the water onto what lies at x.
func out(x: float, seconds := 9.0) -> void:
	var end := time + seconds
	while time < end:
		_go_to(x)
		if she.swimming:
			if she.position.y - she.water.surface() > 150.0: Input.action_press(&"move_up")
			else: Input.action_release(&"move_up"); await tap(&"jump", 6)
		elif she.is_on_floor() and absf(she.position.x - x) < 60.0: break
		await frames(1)
	still()
	await frames(10)


## Swims beneath a leaf and pushes it to the right as far as x.
func float_to(n: Node2D, x: float, depth := 165.0, seconds := 22.0) -> void:
	var end := time + seconds
	var y: float = she.water.surface() + depth
	await swim(she.position.x, y + 140.0, 2.0)
	await swim(n.position.x - 110.0, y + 140.0)
	await swim(n.position.x - 110.0, y, 3.0)
	while n.position.x < x and time < end and she.swimming:
		if she.position.x > n.position.x + 90.0: await swim(she.position.x, y + 140.0, 2.0); await swim(n.position.x - 110.0, y + 140.0, 3.0); await swim(n.position.x - 110.0, y, 2.0)
		_steer(she.position.x + 60.0)
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 40 == 0: print("float she %d,%d v%d leaf %d v%d" % [she.position.x, she.position.y, she.velocity.x, n.position.x, n.get("velocity").x if n is Drifter else 0.0])
		if she.position.y > y + 24.0: Input.action_release(&"move_down"); Input.action_press(&"move_up")
		elif she.position.y < y - 24.0: Input.action_release(&"move_up"); Input.action_press(&"move_down")
		await frames(1)
	still()


## As anyone would try first: she just goes on pushing the stone, with her feet on the leaf.
func glide(n: StringName, x: float, seconds := 16.0) -> void:
	var end := time + seconds
	Input.action_press(&"move_right")
	while time < end and leaf(n).position.x < x: _hands(1.0); await frames(1)
	still()
	await frames(40)


func shove(n: StringName, to: float, seconds := 20.0) -> void:
	var c := game.get_node(NodePath(String(n))) as Node2D
	var end := time + seconds
	while c.position.x < to - 4.0 and time < end: Input.action_press(&"move_right"); _hands(1.0); await frames(1)
	still()
	await frames(16)


func _play() -> void:
	await frames(40)
	var part := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): part = arg.get_slice("=", 1)
	if part not in ["", "first"]: await _from(part)
	var parts := ["first", "ferry", "empty", "taller", "lotus"]
	var begin := maxi(0, parts.find(part))
	for i in range(begin, parts.size()): await call("_" + parts[i])
	print("chapter ok   %d s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


func _first() -> void:
	await call_water(720.0)
	await check(game.at == 0 and game._brimming(0) and not game._brimming(1), "the water came, and left where it was")
	await run(840.0)
	await hop(1160.0)
	await out(1650.0)
	await check(absf(she.position.x - leaf(&"Leaf1").position.x) < 170.0 and she.position.y < 910.0, "on the floating leaf")
	await run(1600.0, [], 2.0)
	await hop(1600.0)
	await check(game.gathered.has("Feathers/Feather"), "a feather above the leaf")
	await run(1790.0, [], 3.0)
	await hop(1990.0)
	await run(2020.0, [], 2.0)
	await hop(2140.0)
	await check(she.position.y < 700.0 and she.position.x > 1890.0, "from the leaf up to the second step")
	await call_water(2330.0)
	await check(game.at == 1, "brought the water along")
	await run(2470.0)
	await hop(2700.0)
	await swim(3380.0, 850.0)
	await out(3620.0)
	await check(she.position.y < 700.0 and she.position.x > 3500.0, "swam over")


func _ferry() -> void:
	await run(3700.0)
	if she.position.x > 3830.0: await run(3700.0)
	await shove(&"StoneA", 4040.0)
	await run(3960.0, [], 1.0)
	# she leaves the stone, wakes the wheel, comes back to push
	if game.at != 2: await hop(4190.0); await call_water(4190.0)
	await check(game.at == 2, "called the water to the third pool")
	await run(4170.0, [], 1.0)
	await hop(3880.0)
	if she.position.x > 3950.0: await run(3860.0, [], 3.0)
	await glide(&"Leaf3", 5310.0)
	await check( game._on_leaf(game.get_node(^"StoneA"), leaf(&"Leaf3")) and she.position.y < 700.0, "glided over, standing on the leaf")
	await shove(&"StoneA", 5830.0)
	await settle()
	await check(game.gate_open, "it holds the plate down")
	await hop(6100.0)
	await fight(700.0)
	await run(6480.0, [], 8.0)
	await check(game.light_index == 3, "through the gate")


func _empty() -> void:
	await run(6880.0, [], 4.0)
	await run(7010.0, [], 3.0)
	await until(func() -> bool: return she.is_on_floor(), 4.0)
	await check(she.position.y > 1080.0, "down in the empty pool")
	await shove(&"StoneB", leaf(&"Leaf4").position.x)
	await check(game._on_leaf(game.get_node(^"StoneB"), leaf(&"Leaf4")), "the stone lies on the sleeping leaf")
	await run(6960.0, [], 5.0)
	await climb(6946.0, 690.0)
	await check(she.position.y < 700.0, "up the vine")
	await call_water(6740.0)
	await check(game.at == 3 and game.get_node(^"StoneB").position.y < 700.0, "the water lifts both (at %d, stone %s, leaf %d)" % [game.at, game.get_node(^"StoneB").position, leaf(&"Leaf4").position.y])
	await run(6880.0, [], 3.0)
	await hop(7050.0)
	await float_to(leaf(&"Leaf4"), 7690.0)
	await frames(90)
	await swim(leaf(&"Leaf4").position.x - 200.0, 990.0)
	await out(leaf(&"Leaf4").position.x - 135.0)
	await shove(&"StoneB", 8060.0)
	await check(game.get_node(^"StoneB").position.y < 700.0 and game.get_node(^"StoneB").position.x > 7980.0, "the stone is up on the bank")


func climb(x: float, y: float) -> void:
	var end := time + 12.0
	while she.position.y > y + 6.0 and time < end:
		if not she.climbing: _go_to(x)
		else: Input.action_release(&"move_left"); Input.action_release(&"move_right")
		Input.action_press(&"move_up")
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 60 == 0: print("vine she %s climbing %s able %s regrab %.2f interacting %.2f busy %s held %s up %.1f" % [she.position.round(), she.climbing, she.climbable, she._regrab, she.interacting, game.busy, she.held, Input.get_axis(&"move_down", &"move_up")])
		await frames(1)
	still()
	await run(x - 90.0, [], 2.0)
	await until(func() -> bool: return she.is_on_floor(), 3.0)


func _taller() -> void:
	await shove(&"StoneB", 8190.0)
	await hop(8330.0)
	await call_water(8330.0)
	await check(game.at == 4, "called the water to the fifth pool")
	await run(8310.0, [], 1.0)
	await hop(8060.0)
	if she.position.x > 8110.0: await run(8070.0, [], 3.0)
	await glide(&"Leaf5", 8930.0)
	await check(game._on_leaf(game.get_node(^"StoneB"), leaf(&"Leaf5")) and she.position.y < 700.0, "half-way over, with the stone")
	await hop(game.get_node(^"StoneB").position.x)
	await hop(9010.0)
	await check(game.gathered.has("Feathers/Feather2"), "a feather high above the stone")
	if she.position.x > game.get_node(^"StoneB").position.x - 90.0: await hop(game.get_node(^"StoneB").position.x - 118.0)
	await glide(&"Leaf5", 9318.0)
	await hop(game.get_node(^"StoneB").position.x)
	await check(she.position.y < 545.0, "on the stone on the leaf")
	await hop(9620.0)
	await check(she.position.y < 350.0 and she.position.x > 9490.0, "high enough")


func _lotus() -> void:
	await run(9740.0)
	await fight(700.0)
	await call_water(10160.0)
	await check(game.at == 5, "the water is at the top")
	await run(10260.0, [], 3.0)
	await hop(10480.0)
	await float_to(game.get_node(^"Afloat/Lotus"), 11300.0, 165.0, 30.0)
	await until(func() -> bool: return game.bloomed, 5.0)
	await check(game.bloomed, "the sun wakes the lotus")
	await float_to(game.get_node(^"Afloat/Lotus"), 11640.0, 165.0, 30.0)
	await frames(40)
	var flower := game.get_node(^"Afloat/Lotus") as Node2D
	var stop := time + 20.0
	while not game.gathered.has("Feathers/Feather3") and time < stop:
		if she.swimming:
			if she.position.x > flower.position.x - 180.0: await swim(she.position.x, 660.0, 2.0); await swim(flower.position.x - 210.0, 660.0, 3.0)
			await out(flower.position.x, 1.6)
		else: _go_to(11700.0 if she.position.y < 200.0 else flower.position.x)
		await frames(1)
	still()
	await check(game.gathered.has("Feathers/Feather3"), "the lotus throws her up to the last feather")
	var off := time + 8.0
	while not she.swimming and time < off: _go_to(flower.position.x - 300.0); await frames(1)
	still()
	await float_to(flower, 12380.0, 165.0, 30.0)
	await frames(40)
	var l := game.get_node(^"Afloat/Lotus") as Node2D
	var end := time + 26.0
	while she.position.y > -80.0 and time < end:
		if she.swimming:
			if she.position.x > l.position.x - 180.0: await swim(she.position.x, 660.0, 2.0); await swim(l.position.x - 210.0, 660.0, 3.0)
			await out(l.position.x, 1.6)
		else: _go_to(12720.0 if she.position.y < 60.0 else l.position.x)
		await frames(1)
	await run(12760.0, [], 5.0)
	await check(she.position.y < -80.0, "thrown up to the top")
	await run(13560.0)
	await touch()
	await until(func() -> bool: return game.finished and game.everywhere, 30.0)
	await check(game.everywhere, "she lets the water go")
	await frames(400)
	var full := true
	for i in 6: full = full and game._brimming(i)
	await check(full, "every pool is full")


func _from(part: String) -> void:
	var at := {"ferry": [1, 3640.0, 680.0, 1], "empty": [3, 6480.0, 680.0, 2], "taller": [4, 7960.0, 680.0, 3], "lotus": [5, 9740.0, 330.0, 4]}[part] as Array
	game.light_index = at[0]
	game.at = at[3]
	game._shown = true
	game.gate_open = at[3] >= 2 and part != "ferry"
	if part != "ferry": game.get_node(^"StoneA").position = Vector2(5866, 690)
	if part == "taller": game.get_node(^"StoneB").position = Vector2(8070, 690)
	game._settle()
	she.place(Vector2(at[1], at[2]))
	game.settle_camera()
	await frames(40)
