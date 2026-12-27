extends Node
## Plays Chapter 2 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter2.tscn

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
	game = (load("res://scenes/chapter2.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--shoot" in OS.get_cmdline_user_args(): return
	_play()


func frames(n: int) -> void: for i in n: await get_tree().physics_frame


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


## Jumps at from and keeps the scarf open until to.
func glide(from: float, to: float, seconds := 9.0) -> void:
	var end := time + seconds
	Input.action_press(&"move_right")
	while she.position.x < from and time < end: await frames(1)
	Input.action_press(&"jump")
	while she.position.x < to and time < end and not game.busy: await frames(1)
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await frames(20)


func climb() -> void:
	Input.action_press(&"move_up")
	var end := time + 9.0
	while not she.climbing and time < end: await frames(1)
	while she.climbing and time < end: await frames(1)
	Input.action_release(&"move_up")
	Input.action_press(&"move_right")
	await frames(24)
	Input.action_release(&"move_right")
	await frames(30)


func touch() -> void:
	Input.action_press(&"interact")
	await frames(3)
	Input.action_release(&"interact")
	await frames(40)
	var end := time + 14.0
	while game.busy and time < end: await frames(1)


## Swims to a point, kicking now and then, until within 40 px (or time runs out).
func swim(to: Vector2, seconds := 12.0, near := 46.0) -> void:
	var end := time + seconds
	while time < end and not game.busy:
		var d := to - (she.position + Vector2(0, -98))
		if d.length() < near: break
		for a: Array in [[&"move_left", d.x < -14.0], [&"move_right", d.x > 14.0], [&"move_up", d.y < -14.0], [&"move_down", d.y > 14.0]]:
			if a[1]: Input.action_press(a[0])
			else: Input.action_release(a[0])
		await frames(1)
	still()


## Fights whatever is near until nothing within reach is left. Turns to face, keeps its distance, strikes, rushes past bark.
func fight(reach := 620.0, seconds := 30.0) -> void:
	var end := time + seconds
	while time < end:
		while game.busy and time < end: await frames(1)
		var foe: Foe = null
		for f in get_tree().get_nodes_in_group(&"foe"):
			if f is Foe and not f.gone and f.heart().distance_to(she.position + Vector2(0, -90)) < reach and (f.kind != &"pike" or she.swimming):
				if foe == null or absf(f.position.x - she.position.x) < absf(foe.position.x - she.position.x): foe = f
		if foe == null: break
		var d := foe.heart() - (she.position + Vector2(0, -98))
		var way := &"move_right" if d.x > 0.0 else &"move_left"
		if she.swimming: await swim(foe.heart(), 0.15, 120.0)
		elif absf(d.x) > 135.0 and (foe.kind == &"husk" or absf(d.x) > 420.0): Input.action_press(way); await frames(3); Input.action_release(way)
		else: Input.action_press(way); await frames(1); Input.action_release(way)
		if d.length() < 190.0 or foe._state == &"leap":
			if foe.guard and foe._state == &"wander" and she.wisdom.has(&"river") and signf(she.position.x - foe.position.x) == foe.facing: await tap(&"dash", 14); continue
			await tap(&"strike", 9)
		await frames(1)
	still()
	await frames(8)


func tap(key: StringName, wait_for: int) -> void:
	Input.action_press(key)
	await frames(2)
	Input.action_release(key)
	await frames(wait_for)


func foes_left(from: float, to: float) -> int: return get_tree().get_nodes_in_group(&"foe").filter(func(f: Node) -> bool: return f is Foe and not f.gone and f.position.x > from and f.position.x < to).size()


## The guardian: step aside from what is marked on the ground, go in when its heart opens.
func guardian() -> void:
	var boss: Choked = game.guardian
	var end := time + 120.0
	while not boss.gone and time < end:
		var x := she.position.x
		var goal := 11190.0
		if boss.open > 0.25: goal = 11374.0
		else:
			for s: Dictionary in boss._spears: if s.age > 0.0 and s.age < 1.2 and absf(goal - s.x) < 95.0: goal = s.x - 120.0 if s.x > 11060.0 else s.x + 125.0
			for t: Dictionary in boss._thorns: if absf(goal - t.x) < 46.0: goal = t.x + 41.0
		_steer(goal)
		if absf(x - goal) < 40.0 and boss.open > 0.25: Input.action_press(&"move_right"); await frames(1); Input.action_release(&"move_right"); await tap(&"strike", 13)
		else:
			for m in boss._moths: if is_instance_valid(m) and not m.gone and m.position.distance_to(she.position + Vector2(0, -98)) < 180.0: await tap(&"strike", 6)
		if game.busy and not boss.gone: deaths += 1; still(); while game.busy: await frames(1)
		await frames(1)
	still()
	while game.busy and time < end + 20.0: await frames(1)


var deaths := 0


func still() -> void: for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump"]: Input.action_release(a)


## From the surface, out onto land on the right.
func leap_out(seconds := 5.0) -> void:
	var end := time + seconds
	Input.action_press(&"move_right")
	while time < end and not (she.is_on_floor() and not she.swimming):
		Input.action_press(&"move_up")
		if she.swimming and she.position.y - she.water.surface() < 150.0:
			Input.action_press(&"jump")
			await frames(2)
			Input.action_release(&"jump")
		await frames(8)
	still()
	await frames(20)


## Rides the flood: jumps branches, changes logs, and glides from the falls.
func ride() -> void:
	var end := time + 40.0
	var snags: Array = game.get_node(^"Snags").get_children().map(func(n: Node2D) -> float: return n.position.x)
	while time < end and not game.busy and she.position.x < 19380.0:
		var log_now: Drifter = null
		var log_next: Drifter = null
		for l: Drifter in game._logs():
			if l.carries(she): log_now = l
			elif not game._gone.has(l.name) and l.position.x > she.position.x and (log_next == null or l.position.x < log_next.position.x): log_next = l
		if log_now != null:
			var spot: float = log_now.position.x + (40.0 if not game._warned.has(log_now.name) or log_next == null else 200.0)
			_steer(spot)
			var ahead := false
			for x: float in snags: ahead = ahead or (x - she.position.x > 20.0 and x - she.position.x < 175.0)
			var leave: bool = game._warned.has(log_now.name) and log_next != null and she.position.x > log_now.position.x + 170.0
			if ahead or leave:
				Input.action_release(&"jump")
				await frames(1)
				Input.action_press(&"jump")
				await frames(5)
				if leave: rides += 1
				while not she.is_on_floor() and time < end and not game.busy and not she.swimming:
					if leave and log_next != null: _steer(log_next.position.x - 60.0)
					else: _steer(log_now.position.x + 40.0)
					if she.velocity.y > 0.0 and not (leave and log_next.position.x - she.position.x > 170.0): Input.action_release(&"jump")
					await frames(1)
				Input.action_release(&"jump")
		await frames(1)
	still()


var rides := 0


func _steer(x: float) -> void:
	if x > she.position.x + 16.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif x < she.position.x - 16.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_right"); Input.action_release(&"move_left")


func _play() -> void:
	await frames(50)
	if "--guardian" in OS.get_cmdline_user_args():           # only the great fight, for filming and tuning
		she.wisdom = [&"wind", &"root", &"river", &"light"]
		game.light_index = 5
		she.place(Vector2(10940, 350))
		game.settle_camera()
		await guardian()
		print("guardian ok   %.0f s, falls %d, petals %.1f" % [time, deaths, she.petals])
		get_tree().quit()
		return
	await run(560)
	await touch()
	await check(she.wisdom.has(&"root"), "the first stone taught her to strike")
	await fight()
	await run(1010)
	await fight()
	await check(foes_left(700, 1500) == 0, "struck down the husks on the bank, %.1f petals left" % she.petals)
	await run(1080)
	await check(game.light_index == 0, "first light woke")
	await run(1700)
	await check(she.swimming, "she swims")
	await swim(Vector2(2220, 1330))
	await check(game.count("Feathers") == 1, "dived for the first feather")
	await check(she.breath < 0.96, "uses up her breath")
	await swim(Vector2(2560, 990))
	await leap_out()
	await check(she.position.y < 940 and she.position.x > 2650, "leapt out on the far bank")
	await run(2860)
	await fight(760.0)
	await check(foes_left(2700, 3300) == 0, "cleared the second bank, %.1f petals left" % she.petals)
	await run(3420)
	await fight(700.0)
	await swim(Vector2(3800, 1500))
	await swim(Vector2(4180, 1600))
	await swim(Vector2(4560, 1420))
	await swim(Vector2(4570, 1010))
	await check(not she.head_under, "under the first rock and up for air")
	await frames(50)
	# lying in the stream gets her nowhere: it pushes back
	she.place(Vector2(4900, 1780))
	Input.action_press(&"move_right")
	Input.action_press(&"move_down")
	await frames(110)
	still()
	await check(she.position.x < 4960, "the deep current holds her back")
	she.place(Vector2(4600, 1240))
	await fight(300.0, 1.6)
	await swim(Vector2(4640, 1330))
	await swim(Vector2(4800, 1420))
	await swim(Vector2(5230, 1420))
	await fight(300.0, 1.6)
	await check(she.position.x > 5100, "past it, close under the rock")
	await swim(Vector2(5480, 1010))
	await leap_out()
	await check(she.position.y < 940 and she.position.x > 5570, "out of the gorge")
	await run(5760)
	await fight(900.0)
	await check(foes_left(3300, 6700) <= 2, "fought in the water and out of it, %.1f petals left" % she.petals)
	she.place(Vector2(4180, 1700))
	Input.action_press(&"move_down")
	await frames(1080)
	still()
	await frames(60)
	await check(absf(she.position.x - 5750) < 40 and she.is_on_floor(), "ran out of air, woke at the light")
	await run(6620)
	await check(game.light_index == 3, "fourth light woke")
	await run(7170)
	await check(she.position.y > 1480, "dropped into the well")
	await touch()
	await frames(150)
	await check(game.awake[&"First"] and game.get_node(^"Waters/Well").position.y < 1005.0, "the first stone raised the water")
	await fight(700.0, 12.0)
	await swim(Vector2(7560, 990))
	await leap_out()
	await check(she.position.y < 970 and she.position.x > 7650, "climbed to the ledge")
	await run(7790)
	await touch()
	await swim(Vector2(7300, 800), 4.0)
	await swim(Vector2(7800, 375), 14.0)
	await leap_out()
	await check(she.position.y < 345 and she.position.x > 7890, "rose out of the well with the water")
	await check(she.wisdom.has(&"river"), "the well taught her River's Way")
	await run(8080)
	await fight(500.0)
	await check(foes_left(8000, 8450) == 0, "got behind the barked husk, %.1f petals left" % she.petals)
	await run(8400)
	await fight(620.0, 14.0)
	await run(8440)
	await touch()
	await fight(620.0, 8.0)
	await check(she.wisdom.has(&"light"), "the flower stone taught her to bloom")
	Input.action_press(&"strike")
	await frames(60)
	Input.action_release(&"strike")
	await frames(4)
	await check(she._bloom_rest > 0.0, "she bloomed")
	await run(8730)
	await run(8900)
	await frames(90)
	await check(absf(she.position.x - 8070) < 40, "the grey water let nothing swim, woke at the light")
	await run(8560)
	await fight(600.0, 14.0)
	await run(8700)
	await glide_to_turtles()
	await check(she.position.x > 10890 and she.position.y < 370, "crossed on the turtles")
	await run(11000)
	await guardian()
	await check(game.guardian.gone, "freed the Choked Root, falling %d times" % deaths)
	await run(11330)
	await touch()
	await check(game.awake[&"Third"] and game.get_node(^"Waters/River").position.y < 475.0, "the river came back")
	await run(11690)
	await run(11930, [11695])
	await check(game.riding, "the log took her")
	# first do nothing at all
	while game.riding and time < 400.0: await frames(1)
	await frames(90)
	await check(absf(she.position.x - 10990) < 40 and game.light_index == 5, "a branch swept her off, woke at the light")
	await run(11690)
	await run(11930, [11695])
	await ride()
	await check(she.position.x > 19300 and rides == 2, "rode the flood over three logs")
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	while not she.swimming and she.position.x < 22400.0 and time < 400.0:
		if she.position.x > 20000.0: Input.action_release(&"jump")
		await frames(1)
	still()
	await check(she.swimming and she.position.x > 19700, "glided from the falls into the lake")
	await swim(Vector2(20600, 1990), 9.0)
	await check(game.count("Feathers") >= 2, "dived for the third feather")
	await swim(Vector2(21300, 1520))
	await swim(Vector2(22500, 1510))
	await run(22960)
	await fight(700.0)
	await check(game.light_index == 6, "last light woke")
	await run(23950, [23570])
	await check(she.position.y < 1445, "stands over the still water")
	await touch()
	while game.busy and time < 400.0: await frames(1)
	await check(game.finished, "the water remembered")
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


## Turtle to turtle, choosing the moment.
func glide_to_turtles() -> void:
	var end := time + 60.0
	var goals: Array = game.get_node(^"Afloat").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Turtle"))
	for i in goals.size() + 1:
		var next_x := func() -> float: return (goals[i] as Node2D).position.x if i < goals.size() else 11000.0
		while time < end and float(next_x.call()) - she.position.x > (430.0 if i < goals.size() else 640.0): 
			if i > 0: _steer((goals[i - 1] as Node2D).position.x + 60.0)
			await frames(1)
		Input.action_press(&"jump")
		Input.action_press(&"move_right")
		await frames(4)
		while not she.is_on_floor() and time < end and not game.busy:
			_steer(next_x.call())
			if absf(float(next_x.call()) - she.position.x) < 40.0: Input.action_release(&"jump")
			await frames(1)
		still()
		await frames(4)
