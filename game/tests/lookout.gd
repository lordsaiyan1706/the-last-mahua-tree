extends Node
## Plays A level from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/lookout.tscn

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
	game = (load("res://scenes/%s.tscn" % OS.get_cmdline_user_args()[0].get_slice("=", 1)) as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--shoot" in OS.get_cmdline_user_args(): return
	_play()


func frames(n: int) -> void:
	var end := time + (n - 0.5) / 60.0          # by the clock of the game: it stands almost still for a blink when his bill meets wood
	while time < end: await get_tree().physics_frame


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


var _top := 0.0


## Stands at x on this height, leaps to (x, y) and lands there. twice: with the chick's wings, when she begins to fall or is still too low.
func up_to(from_x: float, to: Vector2, twice := false, seconds := 9.0) -> bool:
	var end := time + seconds
	while time < end:
		await settle()
		if absf(she.position.y - to.y) < 14.0 and absf(she.position.x - to.x) < 230.0 and she.is_on_floor(): still(); await frames(6); return true
		while she.is_on_floor() and absf(she.position.x - from_x) > 30.0 and time < end and not game.busy: _go_to(from_x); await frames(1)
		still(); await frames(4)
		if not she.is_on_floor(): await until(she.is_on_floor, 4.0)
		var y := she.position.y
		Input.action_press(&"jump")
		var n := 0
		var again := twice
		_top = 1e9
		while time < end and not game.busy and not (n > 12 and she.is_on_floor()):
			_top = minf(_top, she.position.y)
			n += 1
			if n == 26: Input.action_release(&"jump")
			if again and n > 26 and she.velocity.y > -60.0: again = false; Input.action_press(&"jump"); await frames(24); n += 24; Input.action_release(&"jump")
			if she.position.y < to.y + 60.0 or absf(to.x - she.position.x) > 330.0: _go_to(to.x)
			elif absf(to.x - she.position.x) < 190.0: _go_to(she.position.x)
			else: _go_to(to.x)
			await frames(1)
		still(); await frames(5)
	return false


func climb(way: Array) -> void:
	for w: Array in way:
		var ok: bool = await up_to(w[0], w[1], w[2], 16.0)
		await check(ok, "reached (%d, %d)" % [w[1].x, w[1].y])


func _play() -> void:
	await frames(20)
	if game.director != null: game.director.queue_free(); await frames(60)
	game._saves = false; game.busy = false; she.held = false; she.scarf_awake = true
	for f in get_tree().get_nodes_in_group(&"foe"): f.process_mode = Node.PROCESS_MODE_DISABLED; f.position.y += 9000.0
	var spec: Dictionary = game.Lookout.TREES[game.key]
	var ground: float = game.on_land(spec.x)
	she.place(Vector2(spec.x + 190.0, game.on_land(spec.x + 190.0) - 6.0)); game.settle_camera(); await frames(50)
	await check(absf(she.position.y - ground) < 60.0, "at its foot")
	var way := []
	for i in 6: var s := 1.0 if i % 2 == 0 else -1.0; way.append([spec.x + (185.0 if i == 0 else -40.0 * s), Vector2(spec.x + 185.0 * s, ground + 8.0 - 205.0 * (i + 1)), false])
	way.append([spec.x - 60.0, Vector2(spec.x, ground + 8.0 - 1435.0), false])
	await climb(way)
	await run(spec.x); still(); await frames(60)
	await check(game.get_node(^"Sight").modulate.a > 0.9, "and she sees far")
	await check(game.gathered.has("Feathers/High"), "a feather in the crown")
	await frames(240)
	var x := she.position.x
	Input.action_press(&"move_right"); await frames(3)
	await until(func() -> bool: return not she.is_on_floor(), 4.0); Input.action_press(&"jump")
	await until(func() -> bool: return she.is_on_floor() or she.swimming, 20.0)
	await check(she.position.x - x > 900.0, "and sails %.0f px" % (she.position.x - x)); still()
	print("CHAPTER COMPLETE in %.0f s" % time)
	get_tree().quit(0)
