extends Node
## Plays The Ridge of Winds from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/ridge.tscn        -- --from=gap|canes|tower|waves|last  starts at one part

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 20 == 0: print("%.1f she %s v %s floor %s gate %.2f" % [time, she.position.round(), she.velocity.round(), she.is_on_floor(), game.gate])


func _ready() -> void:
	seed(1)
	game = (load("res://scenes/ridge.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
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


func settle() -> void:
	while game.busy: await frames(1)
	await frames(20)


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


## Leaps at x (twice, if wanted), opens the scarf and steers to x2. on: when to let go of the scarf.
func fly(x: float, to: float, twice := true, done := Callable(), seconds := 9.0) -> void:
	var end := time + seconds
	_go_to(x)
	while absf(she.position.x - x) > 24.0 and she.is_on_floor() and time < end: _go_to(x); await frames(1)
	Input.action_press(&"jump")
	for i in 24: _go_to(to); await frames(1)
	Input.action_release(&"jump")
	await frames(2)
	if twice:
		while she.velocity.y < -80.0: _go_to(to); await frames(1)
		Input.action_press(&"jump")
		for i in 24: _go_to(to); await frames(1)
		Input.action_release(&"jump")
		await frames(2)
	Input.action_press(&"jump")
	while time < end and not she.is_on_floor() and not game.busy:
		_go_to(to)
		if done.is_valid() and done.call(): break
		await frames(1)
	still()
	while time < end and not she.is_on_floor(): _go_to(to); await frames(1)
	still()
	await frames(8)


## Into the rising wind at x, up to the height y, and then over to x2, the scarf open all the way.
func rise(x: float, y: float, to: float, seconds := 9.0) -> void:
	var end := time + seconds
	while absf(she.position.x - x) > 24.0 and she.is_on_floor() and time < end: _go_to(x); await frames(1)
	Input.action_press(&"jump")
	await frames(26)
	Input.action_release(&"jump")
	await frames(2)
	Input.action_press(&"jump")
	while she.position.y > y and time < end: _go_to(x); await frames(1)
	while not she.is_on_floor() and time < end and not game.busy: _go_to(to); await frames(1)
	still()
	await frames(8)


## As somebody does who has only read the hint: one leap (or none), the button held, forward. late: seconds until she thinks of holding it.
func simply(x: float, to: float, leap := true, late := 0.0) -> void:
	var end := time + 12.0
	_go_to(to)
	while she.position.x < x and time < end: await frames(1)
	if leap: Input.action_press(&"jump")
	if late > 0.0:
		await frames(4)
		Input.action_release(&"jump")
		await frames(int(late * 60.0))
		Input.action_press(&"jump")
	while she.is_on_floor() and time < end: await frames(1)
	if not leap: Input.action_press(&"jump")
	await frames(6)
	while not she.is_on_floor() and not game.busy and time < end: _go_to(to); await frames(1)
	still()
	await frames(10)


## Every way somebody might try it, each from the same place.
func _simple() -> void:
	game.shown = true
	game.gate = 1.0
	for t: Array in [["ScreenB", 2300.0, 2596.0, 4420.0, 4290.0], ["ScreenE", 7170.0, 7490.0, 10260.0, 9880.0]]:
		for how: Array in [["one leap and hold", -20.0, true, 0.0], ["leaping early", -110.0, true, 0.0], ["only running off the edge", 0.0, false, 0.0], ["holding half a second late", -20.0, true, 0.5], ["holding very late", -20.0, true, 0.85]]:
			game.screen(t[0]).set_now(false)
			if t[0] == "ScreenE": game.screen("ScreenD").set_now(true)
			game._open_for = 9.0
			game.gate = 1.0
			she.place(Vector2(t[1], game.on_land(t[1]) - 4.0))
			await frames(80)
			await simply(t[2] + how[1], t[3], how[2], how[3])
			await check(she.position.x > t[4] and she.is_on_floor(), "%s: %s" % [t[0], how[0]])


func turn(n: String, up: bool) -> void:
	var s: Node2D = game.screen(n)
	await run(s.position.x + (70.0 if she.position.x > s.position.x else -70.0), [], 5.0)
	if s.up != up: await touch()
	if s.up != up: await touch()
	await check(s.up == up, "%s turned: the wind goes %s" % [n, "up" if up else "along"])
	await settle()


func _play() -> void:
	await frames(40)
	var part := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): part = arg.get_slice("=", 1)
	var all := ["first", "gap", "canes", "tower", "waves", "last"]
	if part == "simple": await _simple(); get_tree().quit(); return
	if part != "": _start_at(part); await frames(30)
	for p: String in all.slice(maxi(0, all.find(part))): await call("_" + p)
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


func _start_at(part: String) -> void:
	var i := ["gap", "canes", "tower", "waves", "last"].find(part)
	game.light_index = [1, 2, 3, 5, 7][i]
	var x: float = [1660.0, 4410.0, 6280.0, 10300.0, 12700.0][i]
	she.place(Vector2(x, game.on_land(x) - 4.0))


func _first() -> void:
	# without the wind the ledge is out of reach
	await run(1330)
	await fly(1330, 1560)
	await check(she.position.y > 800.0, "two leaps are not enough for the first ledge")
	await turn("ScreenA", true)
	await rise(1340, 120.0, 1640)
	await check(she.position.y < 210.0 and she.position.x > 1500.0, "up on the rising wind")


func _gap() -> void:
	await run(2340)
	var column: Callable = func() -> bool: return she.position.y < -560.0
	await fly(2480, 2510, false, column)
	await check(game.gathered.has("Feathers/Feather"), "the feather high in the rising wind")
	if she.position.x > 2560.0: await run(2480)
	await turn("ScreenB", false)
	await run(2300)
	await fly(2560, 4500)
	await check(she.position.x > 4290.0 and she.position.y < 260.0, "over the wide gap with the wind behind her")


func _canes() -> void:
	await turn("ScreenC", true)
	await fly(4790, 4800, false, func() -> bool: return she.position.y < -440.0)
	await check(game.gathered.has("Feathers/Feather2"), "the feather above the third screen")
	await run(4800, [], 4.0)
	await turn("ScreenC", false)
	var row: Node2D = game.get_node(^"Path/Rows/RowA")
	await run(4880, [], 3.0)
	await until(func() -> bool: return not row.blowing(), 12.0)
	await until(func() -> bool: return row.blowing() and row._bow[0] > 0.9, 12.0)
	await run(6070, [], 5.0)
	await check(she.is_on_floor() and she.position.x > 5950.0 and she.position.y < 230.0, "over the backs of the canes")
	await until(func() -> bool: return she.velocity.y < -900.0, 7.0)
	await check(she.velocity.y < -600.0, "the wind lets go, and they throw her")
	while she.velocity.y < -120.0: _go_to(6100); await frames(1)
	Input.action_press(&"jump")
	for i in 26: _go_to(6330); await frames(1)
	Input.action_release(&"jump"); await frames(2); Input.action_press(&"jump")
	await until(func() -> bool: _go_to(6330); return she.is_on_floor(), 5.0)
	still()
	await check(she.position.y < -540.0 and she.position.x > 6150.0, "onto the high ridge")


func _tower() -> void:
	await turn("ScreenD", true)
	await rise(6780, -1400.0, 7200)
	await check(she.position.y < -1200.0 and she.position.x > 7095.0, "up on the tower")
	await until(func() -> bool: return game.screen("ScreenE").wind > 0.9, 4.0)
	# without the wheel first, the way over ends at a closed gate
	await turn("ScreenE", true)
	await until(func() -> bool: return game.gate >= 1.0, 6.0)
	await check(game.gate >= 1.0, "the wheel turns, and far over there the gate is open")
	await fly(7340, 7360, false, func() -> bool: return she.position.y < -1790.0)
	await check(game.gathered.has("Feathers/Feather3"), "the feather over the wheel")
	if she.position.x > 7340.0: await run(7330)
	await turn("ScreenE", false)
	await fly(7440, 10260, true)
	await check(she.position.x > 10050.0 and she.position.y < -540.0, "across the great gap and through, before the gate has closed (%.2f)" % game.gate)


func _wave(row: String, from: float, to: float) -> void:
	var r: Node2D = game.get_node("Path/Rows/" + row)
	await run(from, [], 4.0)
	await until(func() -> bool: return not r.blowing(), 7.0)
	await until(func() -> bool: return r.blowing() and r._bow[0] > 0.9, 7.0)
	var end := time + 7.0
	while she.position.x < to and time < end:
		_go_to(to + 80.0)
		if not she.is_on_floor() and she.velocity.y > 60.0: Input.action_press(&"jump")
		else: Input.action_release(&"jump")
		await frames(1)
	still()
	await until(func() -> bool: return she.is_on_floor(), 3.0)


func _waves() -> void:
	await _wave("RowB", 10360, 11430)
	await check(she.position.x > 11395.0 and she.position.y < -540.0, "with the wave over the first row")
	await _wave("RowC", 11560, 12640)
	await check(she.position.x > 12595.0 and she.position.y < -540.0, "and over the second")


func _last() -> void:
	await run(12760, [], 5.0)
	await check(game._touchable() == &"ScreenF", "the last screen")
	await touch()
	await until(func() -> bool: return not game.busy, 60.0)
	await check(game.finished and game.humming >= 1.0, "the great canes hum")
