extends Node
## Plays Chapter 2 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter2.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


const Song := preload("res://src/song.gd")
const Elder := preload("res://src/elder.gd")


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
		if she.swimming and foe.kind == &"husk": Input.action_press(way); await tap(&"jump", 20); Input.action_release(way)          # fallen in beside it: out again, as anyone would
		elif she.swimming: await swim(foe.heart(), 0.15, 120.0)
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


## The showpiece: the gorge, the well, the root, the rising, the grey lake.
func section() -> void:
	var from := time
	# ---- under water, behind the old fish
	await run(3420)
	var elder: Elder = game.get_node(^"Elder")
	var towed := 0
	for p: Vector2 in [Vector2(3800, 1400), Vector2(3900, 1640), Vector2(4320, 1660)]: await swim(p, 14.0)          # on to the right: it comes after her
	var end := time + 40.0
	await check(elder.way == &"east", "she swims on, and the old fish comes to help")
	while time < end and not game.busy and not elder.has_led:
		if she.breath < 0.45 and absf(she.position.x - 4570.0) < 330.0: await swim(Vector2(4570, 1010), 4.0); await frames(40)
		var ahead := elder.position + Vector2(-90.0, 0.0)
		await swim(ahead, 0.12, 60.0)
		if she.wake.x > 0.0: towed += 1
		await frames(1)
	still()
	await check(she.position.x > 5180 and towed > 10, "followed the old fish through the dark (%d looks in its wake), air left %.2f" % [towed, she.breath])
	await swim(Vector2(5480, 1010))
	await leap_out()
	await check(she.position.y < 940 and she.position.x > 5570, "out of the gorge")
	await run(5760)
	await fight(500.0, 10.0)
	await climb_steps(6760.0)
	await check(game.light_index == 3 and she.position.y < 345, "climbed to the well's rim")
	# ---- the well
	Input.action_press(&"move_right")
	while she.position.x < 6930 and time < 900.0: await frames(1)
	Input.action_release(&"move_right")
	Input.action_press(&"jump")
	end = time + 25.0
	while not she.swimming and not (she.is_on_floor() and she.position.y > 1000.0) and time < end: _steer(7250.0); await frames(1)
	still()
	await check(she.position.y > 1800, "floated down into the dark")
	await swim(Vector2(7200, 1935))
	end = time + 15.0
	while not (she.is_on_floor() and not she.swimming) and time < end:
		Input.action_press(&"move_left")
		if she.swimming: await tap(&"jump", 12)
		await frames(1)
	still()
	await run(7020, [], 4.0)
	await touch()
	await frames(150)
	await check(game.awake[&"First"] and absf(game.get_node(^"Waters/Well").position.y - 1600.0) < 6.0, "the stone raised the water, and the bud with it")
	await swim(Vector2(7560, 1600))
	await leap_out()
	await run(7840)
	await check(she.position.y < 1570 and she.position.x > 7700, "climbed to the ledge")
	# ---- bring the bud into the light, by turning the water; watch, and stop it there
	end = time + 60.0
	var turns := 0
	var lotus: Drifter = game.get_node(^"Afloat/Lotus")
	while not game.lotus_open and time < end and not game.busy:
		var off := lotus.position.x - 7332.0
		if (game._stream == 0.0 and absf(off) > 80.0) or (game._stream != 0.0 and absf(off) < 45.0): await tap(&"interact", 50); turns += 1
		await frames(2)
	while game.busy: await frames(1)
	await check(game.lotus_open, "brought the lotus into the sun (%d turns of the water)" % turns)
	await run(7730, [], 4.0)
	await touch()
	while game.busy: await frames(1)
	await check(game.root_awake and not game.still and game.camera.position.x < 9000.0, "laid her hand on the Mahua's root")
	# ---- the rising
	await frames(30)
	end = time + 20.0
	while not game.rising and time < end:
		if she.is_on_floor() and she.position.x > 7640.0: Input.action_press(&"move_left"); await frames(8); Input.action_press(&"jump"); await frames(12); Input.action_release(&"jump")
		_steer(lotus.position.x)
		if she.swimming: await tap(&"jump", 10)
		await frames(1)
	await check(game.rising, "stepped onto the flower")
	var before := she.petals
	end = time + 40.0
	while game.rising and time < end:
		# the next root above: be on the other side
		var goal := 7400.0
		for d: Node2D in game.get_node(^"WellRoots").get_children(): if d.position.y < she.position.y - 40.0 and d.position.y > she.position.y - 420.0: goal = 7640.0 if d.scale.x > 0.0 else 7140.0
		_steer(lotus.position.x + clampf((goal - lotus.position.x) * 0.5, -72.0, 72.0))
		if she.swimming: await tap(&"jump", 8)
		await frames(1)
	still()
	await check(game.awake[&"Second"] and she.position.y < 640.0, "rode the flower up the shaft, %.1f petals lost" % (before - she.petals))
	Input.action_press(&"move_right")
	end = time + 12.0
	while not (she.is_on_floor() and she.position.x > 7900.0) and time < end:
		if she.swimming: await tap(&"jump", 8)
		await frames(1)
	still()
	await frames(20)
	await check(she.position.y < 345 and she.wisdom.has(&"river"), "burst out into the light and learnt the river's way")
	await frames(60)
	she.petals = float(Traveller.PETALS)                       # rested: this player is clumsy, and what is asked here is whether the way is open
	await run(8080)
	await fight(500.0)
	await check(foes_left(8000, 8450) == 0, "got behind the barked husk, %.1f petals left" % she.petals)
	await run(8440)
	await touch()
	await check(she.wisdom.has(&"light"), "the flower stone taught her to bloom")
	# ---- the crossing
	var tries := 0
	while she.position.x < 10880.0 and tries < 8:
		tries += 1
		while game.busy: await frames(1)
		await run(8650)
		await crossing()
		await frames(30)
	await check(she.position.x > 10880.0 and she.position.y < 370, "crossed the grey lake (%d tries)" % tries)
	print("section ok   %.0f s, petals %.1f" % [time - from, she.petals])


## The hidden river. Nobody has told her: she only stays near the old fish.
func hidden() -> void:
	var elder: Elder = game.get_node(^"Elder")
	game.light_index = 1
	she.place(Vector2(3420, 1060))
	game.settle_camera()
	var said := {}
	var cover: CanvasItem = game.get_node(^"Path/HollowCover")
	await frames(2)
	await check(cover.modulate.a > 0.99, "from outside nobody sees the cave")
	var least := 1.0
	var end := time + 60.0
	while time < end and not game.busy and not (game.hollow.inside > 0.5 and she.position.x < 1720.0):
		await swim(elder.position + Vector2(40, -30), 0.12, 60.0)
		if game.page.hint != &"": said[game.page.hint] = true
		least = minf(least, she.breath)
		await frames(1)
	still()
	await check(cover.modulate.a < 0.02, "and the earth has given it free")
	await check(game.hollow.inside > 0.5 and she.position.x < 1720.0 and elder.way == &"home", "it took her through the hidden river, air never under %.2f" % least)
	await check(said.is_empty(), "and nothing was said about it %s" % [said.keys()])
	await ashore()
	await check(she.is_on_floor() and not she.swimming and she.position.y < 1930.0, "out of the water, in the cave")
	await run(980, [], 6.0)
	await check(game.near_wall and game._touchable() == &"wall" and not game.hollow.awake, "there is something on the wall")
	await touch()
	await check(game.hollow.awake and game.page._card == null and not she.held, "the colours come back, and she is free")
	await frames(420)
	await check(game.page._card != null, "then it is told")
	var all := true
	for n: String in ["Black", "Yellow", "Red", "White", "Green"]: all = all and float(((game.get_node(NodePath("Path/FishWall/" + n)) as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"reach")) > 2000.0
	await check(all, "all five of them")
	await run(1360, [], 5.0)
	await swim(Vector2(1560, 2010), 5.0)
	await check(game.page._card == null, "the card has gone")
	# and home again behind it
	end = time + 60.0
	while time < end and not game.busy and she.position.x < 3480.0:
		await swim(elder.position + Vector2(-40, -30), 0.12, 60.0)
		await frames(1)
	still()
	await check(she.position.x > 3400.0 and not game.busy, "it saw her out again, air left %.2f" % she.breath)
	for p: Vector2 in [Vector2(3560, 1400), Vector2(3560, 1010)]: await swim(p, 12.0)
	await check(not she.head_under and not game.busy, "up to the air")
	var kept: Dictionary = game._state()
	game.hollow.awake = false
	game.hollow.show_all()
	game._restore(kept)
	await check(game.hollow.awake, "and the painting stays awake")
	# alone, without it: there and back on her own breath
	elder.traveller = null
	she.wake = Vector2.ZERO
	await frames(60)
	for p: Vector2 in [Vector2(3480, 1900), Vector2(3240, 2110), Vector2(2840, 2150), Vector2(2470, 2100), Vector2(2460, 1930)]: await swim(p, 12.0)
	await check(not she.head_under and not game.busy and game.hollow.inside > 0.5, "alone as far as the air under the roof, %.2f left" % she.breath)
	await frames(60)
	for p: Vector2 in [Vector2(2440, 2120), Vector2(2080, 2170), Vector2(1760, 2100), Vector2(1580, 2010)]: await swim(p, 12.0)
	await ashore()
	await check(she.is_on_floor() and she.position.y < 1930.0, "and into the cave")
	print("hidden ok   %.0f s" % time)


func ashore() -> void:
	var end := time + 15.0
	while not (she.is_on_floor() and not she.swimming and she.position.x < 1330.0) and time < end:
		Input.action_press(&"move_left")
		if she.swimming and she.position.x < 1560.0: await tap(&"jump", 12)
		await frames(1)
	still()
	await frames(20)


## What people do wrong in the showpiece. Each must end with a way on.
func odd(how: String) -> void:
	she.wisdom = [&"wind", &"root"]
	var lotus: Drifter = game.get_node(^"Afloat/Lotus")
	var well: Water = game.get_node(^"Waters/Well")
	if how == "nofish":                                        # she never looks at the fish: along the surface, diving under each rock
		game.get_node(^"Elder").traveller = null              # and it might as well not be there
		game.light_index = 1
		she.place(Vector2(3420, 1010))
		game.settle_camera()
		for p: Vector2 in [Vector2(3800, 1400), Vector2(3880, 1660), Vector2(4500, 1660), Vector2(4570, 1010)]: await swim(p, 14.0)
		await frames(90)
		for p: Vector2 in [Vector2(4640, 1500), Vector2(5270, 1500), Vector2(5400, 1010)]: await swim(p, 14.0)
		await check(she.position.x > 5250.0 and not game.busy and she.petals > 0.0, "through the gorge without the fish")
		return
	# the game as it is when read back from a save, half way
	game._restore({lotus = true, root = how != "noroot", first = true, second = how == "between", third = false})
	game.light_index = 3
	she.place(Vector2(6830, 330))
	game.settle_camera()
	await frames(30)
	if how == "between":
		await check(absf(well.position.y - 382.0) < 6.0, "the well is full after loading")
		she.place(Vector2(7960, 330))
		await frames(120)
		await check(she.wisdom.has(&"river"), "loaded between the rising and the lesson: still learnt")
		return
	await check(absf(well.position.y - 1600.0) < 6.0 and lotus.get_node(^"Picture").frame == 4, "the well as she left it")
	if how == "noroot":
		she.place(Vector2(7332, 1580))
		await frames(120)
		await check(not game.rising, "the river waits for the root")
		return
	she.place(Vector2(lotus.position.x, lotus.position.y - 20.0))
	await frames(40)
	await check(game.rising, "the flower takes her")
	if how == "fall":                                          # steps off at once, and must swim after it
		Input.action_press(&"move_right")
		await frames(50)
		Input.action_release(&"move_right")
	if how == "die":
		await frames(200)
		game._fallen()
		await frames(20)
		while game.busy: await frames(1)
		await frames(20)
		await check(not game.rising and absf(well.position.y - 1600.0) < 6.0 and she.position.y < 340.0, "after a fall the water stands ready again")
		she.place(Vector2(lotus.position.x, lotus.position.y - 20.0))
		await frames(40)
		await check(game.rising, "and takes her again")
	var end := time + 40.0
	while game.rising and time < end:
		if she.swimming: await tap(&"jump", 8)
		await frames(1)
	await check(game.awake[&"Second"], "the water reached the top, petals %.1f" % she.petals)
	end = time + 20.0
	Input.action_press(&"move_right")
	while not she.wisdom.has(&"river") and time < end:
		if she.swimming: await tap(&"jump", 8)
		await frames(1)
	still()
	await check(she.wisdom.has(&"river") and Engine.time_scale == 1.0, "and she came out")


func climb_steps(to: float) -> void:
	var end := time + 20.0
	Input.action_press(&"move_right")
	while she.position.x < to and time < end:
		if she.is_on_floor() and (she.is_on_wall() or absf(she.velocity.x) < 60.0): Input.action_press(&"jump"); await frames(22); Input.action_release(&"jump")
		await frames(2)
	still()
	await frames(14)


## Bank, shy turtle, flower, vine, shy turtle, flower, bank.
func crossing() -> void:
	var rope: Rope = game.get_node(^"Swings/Rope")
	var end := time + 25.0
	var t1: Drifter = game.get_node(^"Afloat/Turtle")
	var t2: Drifter = game.get_node(^"Afloat/Turtle2")
	await run(8735, [], 3.0)
	Input.action_press(&"move_right")
	await hop(func() -> float: return t1.position.x)
	if not she.is_on_floor(): still(); return
	Input.action_press(&"move_right")
	while she.is_on_floor() and she.position.x < t1.position.x + 70.0 and time < end: await frames(1)
	Input.action_press(&"jump")
	await frames(20)
	Input.action_release(&"jump")
	while she.rope == null and time < end and not game.busy: _steer(9440.0 if she.position.x < 9450.0 and she.velocity.y > -200.0 and rope.traveller.position.y > 330.0 else 9880.0); await frames(1)
	while she.rope != null and time < end:
		if she.rope.turn >= 0.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
		else: Input.action_release(&"move_right"); Input.action_press(&"move_left")
		if she.rope.angle > 0.60 and she.rope.turn > 0.5: await tap(&"jump", 2); break
		await frames(1)
	still()
	while not she.is_on_floor() and time < end and not game.busy:
		_steer(t2.position.x)
		if she.velocity.y > 100.0 and absf(t2.position.x - she.position.x) > 150.0: Input.action_press(&"jump")
		else: Input.action_release(&"jump")
		await frames(1)
	still()
	if game.busy: return
	Input.action_press(&"move_right")
	while she.is_on_floor() and she.position.x < t2.position.x + 70.0 and time < end: await frames(1)
	Input.action_press(&"jump")
	await frames(16)
	Input.action_release(&"jump")
	while not (she.is_on_floor() and she.position.x > 10890.0) and time < end and not game.busy:
		_steer(10680.0 if she.position.x < 10640.0 or she.velocity.y > 0.0 and she.position.y > 420.0 else 11000.0)
		await frames(1)
	still()


func hop(to: Callable) -> void:
	Input.action_press(&"jump")
	await frames(18)
	Input.action_release(&"jump")
	var end := time + 3.0
	while not she.is_on_floor() and time < end and not game.busy: _steer(to.call()); await frames(1)
	still()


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
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--odd="):
			await odd(a.get_slice("=", 1))
			get_tree().quit()
			return
	if "--song" in OS.get_cmdline_user_args():
		she.place(Vector2(1250, game.on_land(1250.0) - 10.0))
		game.settle_camera()
		await frames(20)
		var song: Song = game.songs[0]
		Input.action_press(&"move_right")
		await frames(34)
		still()
		for at: Vector2 in song.seeds: await swim(at, 2.0, 60.0) if at.y < 1400.0 and at.x < 2600.0 else await leap_out()
		await check(song.done, "song pool: %d of %d seeds, %.1f s left" % [song._taken, song.seeds.size(), song._left])
		get_tree().quit()
		return
	if "--section" in OS.get_cmdline_user_args():             # only the showpiece
		she.wisdom = [&"wind", &"root"]
		game.light_index = 1
		she.place(Vector2(3200, 918))
		game.settle_camera()
		await section()
		get_tree().quit()
		return
	if "--hidden" in OS.get_cmdline_user_args():
		await hidden()
		get_tree().quit()
		return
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
	await section()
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
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 4" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()
