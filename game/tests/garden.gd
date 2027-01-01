extends Node
## Plays The Night Garden from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/garden.tscn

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
	game = (load("res://scenes/garden.tscn") as PackedScene).instantiate()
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
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 8 == 0: print("leap %d,%d v%d shine %.1f kept %d glow %.1f" % [she.position.x, she.position.y, she.velocity.y, game._shine, game.kept, game.glow])
		_go_to(x)
		if again and she.velocity.y > -40.0: again = false; Input.action_press(&"jump"); await frames(24); Input.action_release(&"jump")
		await frames(1)
	still()
	await frames(8)


## Sends her light: up 1 high, 0 straight.
func send(up := 0) -> void:
	if up > 0: Input.action_press(&"move_up")
	await tap(&"bloom", 4)
	Input.action_release(&"move_up")
	await frames(40)


func call_back() -> void:
	if game.kept < 0: return
	await tap(&"bloom", 4)
	await until(func() -> bool: return game._sent.is_empty(), 5.0)
	await frames(10)


## Waits at a bush until the fireflies are with her.
func gather(x: float) -> void:
	await run(x)
	await until(func() -> bool: return game.glow > 0.97, 4.0)


func face(right: bool) -> void:
	await run(she.position.x + (24.0 if right else -24.0), [], 1.0)


func bough(x: float, y := -9999.0) -> Node2D:
	for b: Node2D in game.get_node(^"Boughs").get_children(): if absf(b.position.x - x) < 5.0 and (y == -9999.0 or absf(b.position.y - y) < 5.0): return b
	return null


func _play() -> void:
	await frames(40)
	var part := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): part = arg.get_slice("=", 1)
	if part != "": await _from(part)
	if part in [""]: await _first()
	if part in ["", "dark"]: await _dark()
	if part in ["", "dark", "moon"]: await _moon()
	if part in ["", "dark", "moon", "shadow"]: await _shadow()
	if part in ["", "dark", "moon", "shadow", "last"]: await _last()
	print("chapter ok   %d s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


func _first() -> void:
	await gather(1240.0)
	await run(1440.0)
	await check(bough(1860.0).seen < 0.3, "her own light does not show the first bough")
	await send()
	await check(game.kept == 0, "the flower keeps her light")
	await frames(40)
	await run(1490.0)
	await leap(1505.0, 1860.0, true)
	await leap(1950.0, 2350.0, true)
	await leap(2440.0, 2760.0, true)
	await check(she.position.x > 2690.0 and she.position.y < 910.0, "crossed by the light she left behind")
	await call_back()
	await run(2960.0)
	await check(game.light_index == 1, "second light")


func _dark() -> void:
	await gather(2860.0)
	await run(3650.0)
	await frames(30)
	await check(bough(4060.0).seen < 0.3, "what hides from the light is not there while she shines")
	await run(3120.0)
	await gather(2860.0)
	await run(3000.0)
	await send()
	await check(game.kept == 1, "left her light in the second flower")
	await run(3650.0)
	await frames(60)
	await check(bough(4060.0).seen > 0.8, "in the dark it is there")
	await leap(3705.0, 4060.0, true)
	await run(4130.0)
	await _up(4300.0, 570.0)
	await check(game.gathered.has("Feathers/Feather"), "a feather, high in the dark")
	await _leap_to(4520.0)
	await run(4610.0)
	await leap(4625.0, 4930.0, true)
	await check(she.position.x > 4850.0 and she.position.y < 910.0, "over in the dark")
	await run(5000.0)
	await call_back()
	await check(game.kept < 0 and game.glow > 0.3, "called her light over the gap")
	await fight(700.0)
	await gather(5420.0)
	await run(5560.0)
	await send()
	await check(game.kept == 2, "a light in the third flower")
	await run(5650.0)
	await frames(50)
	await check(bough(6060.0).seen > 0.8 and bough(6700.0).seen > 0.8, "one bough in the light, one in the dark")
	await leap(5705.0, 6060.0, true)
	await run(6170.0)
	await leap(6180.0, 6700.0, true)
	await run(6800.0)
	await leap(6810.0, 7120.0, true)
	await check(she.position.x > 7040.0 and she.position.y < 910.0, "over both")
	await call_back()
	await run(7180.0)


func _push(cart: StringName, to: float, seconds := 24.0) -> void:
	var c := game.get_node(NodePath(String(cart))) as Node2D
	if she.position.x > c.position.x - 80.0:
		await run(c.position.x + 130.0, [], 3.0)
		await _leap_to(c.position.x - 150.0)
	var end := time + seconds
	while c.position.x < to - 6.0 and time < end: Input.action_press(&"move_right"); _hands(1.0); await frames(1)
	still()
	await frames(50)


func _moon() -> void:
	await gather(7280.0)
	await _push(&"CartA", 7900.0)
	await until(func() -> bool: return game._open[&"GateA"] > 0.9, 4.0)
	await check(game._open[&"GateA"] > 0.9, "the moon on the flower opens the first gate")
	await _push(&"CartA", 8200.0)
	await until(func() -> bool: return game._open[&"GateA"] < 0.1, 4.0)
	await check(game._open[&"GateA"] < 0.1, "out of the moonlight it shuts again")
	await gather(7280.0)
	await run(8040.0)
	await send(1)
	await check(game.kept == 3, "her own light holds the gate (%d)" % game.kept)
	await _push(&"CartA", 9450.0, 30.0)
	await check(absf(game.get_node(^"CartA").position.x - 9450.0) < 30.0, "pushed the flower through")
	await run(game.get_node(^"CartA").position.x - 100.0)
	await call_back()
	var tries := 0
	while game.turned[&"CartA"] != 1 and tries < 4: await touch(); tries += 1
	await until(func() -> bool: return game._open[&"GateB"] > 0.9, 5.0)
	await check(game._open[&"GateB"] > 0.9, "the moonlight goes up, and down again to the second gate")
	await fight(700.0)
	await _leap_to(9640.0)
	var end := time + 12.0                                               # if the flower was pushed out of the light in the fight, it can be brought back from this side
	while game.get_node(^"CartA").position.x > 9454.0 and time < end: Input.action_press(&"move_left"); await frames(1)
	still()
	await until(func() -> bool: return game._open[&"GateB"] > 0.9, 5.0)
	await run(10850.0, [], 8.0)
	await check(game.light_index == 4, "through to the fifth light")


func _shadow() -> void:
	await gather(10960.0)
	await check(game._shine > 0.9 and bough(12080.0).seen < 0.2, "the flower on the wall shines, and hides the stairs")
	await _leap_to(11290.0)
	await run(11560.0)
	await frames(30)
	await _up(11760.0, 610.0)
	await frames(10)
	await check(game.gathered.has("Feathers/Feather2"), "but shows a feather")
	await run(11600.0)
	await until(func() -> bool: return she.is_on_floor() and she.position.y > 880.0, 3.0)
	await run(11260.0)
	await _leap_to(10900.0)
	await gather(10960.0)
	await run(10850.0)
	await face(true)
	await send()
	await check(game.kept == 4, "left her light behind")
	await run(10870.0)
	var s := game.get_node(^"Stone") as Node2D
	if she.position.x > s.position.x - 80.0: await _leap_to(s.position.x - 150.0)
	var end := time + 14.0
	while s.position.x < 11560.0 and time < end: Input.action_press(&"move_right"); _hands(1.0); await frames(1)
	still()
	await frames(70)
	await check(game._shine < 0.1 and bough(12080.0).seen > 0.8 and bough(12330.0).seen > 0.8, "the stone's shadow: the stairs are there")
	await _leap_to(11760.0)
	await run(11960.0)
	await _up(12080.0, 690.0)
	await _up(12380.0, 500.0)
	await _up(12330.0, 330.0)
	await run(12420.0, [], 2.0)
	await _up(12720.0, 280.0)
	await check(she.position.x > 12640.0 and she.position.y < 290.0, "up the wall in the dark")
	await run(12800.0)
	await call_back()


func _last() -> void:
	await gather(12960.0)
	await _push(&"CartB", 13500.0)
	var tries := 0
	await run(game.get_node(^"CartB").position.x - 100.0)
	while game.turned[&"CartB"] != 2 and tries < 4: await touch(); tries += 1
	await until(func() -> bool: return game._open[&"GateC"] > 0.9, 5.0)
	await check(game._open[&"GateC"] > 0.9, "the moon crosses the last hall")
	await _leap_to(13700.0)
	await gather(14700.0)
	await run(14830.0)
	await send(1)
	await check(game.kept == 5, "sent her light up to the last flower (%d)" % game.kept)
	await until(func() -> bool: return game._open[&"GateD"] > 0.9, 5.0)
	await run(15240.0)
	await frames(60)
	await check(bough(15640.0).seen > 0.8 and bough(16600.0).seen > 0.8, "beyond the gate there is only the dark, and a way in it")
	await leap(15305.0, 15640.0, true)
	await _up(15640.0, 250.0)
	await _leap_to(15640.0)
	await run(15740.0)
	await leap(15750.0, 16120.0, true)
	await run(16210.0)
	await leap(16220.0, 16600.0, true)
	await run(16690.0)
	await leap(16700.0, 16990.0, true)
	await check(she.position.x > 16880.0 and she.position.y < 300.0, "crossed with no light at all")
	await run(17400.0)
	await touch()
	await until(func() -> bool: return not game.busy, 40.0)
	await check(game.finished, "the garden opens")


func _from(part: String) -> void:
	var at := {"dark": [1, 2960.0, 890.0], "moon": [3, 7180.0, 890.0], "shadow": [4, 10850.0, 890.0], "last": [5, 12800.0, 270.0]}[part] as Array
	game.light_index = at[0]
	she.place(Vector2(at[1], at[2]))
	game.settle_camera()
	await frames(40)
