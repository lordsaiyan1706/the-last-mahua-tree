extends Node
## Plays The Lamp Road from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/lamps.tscn        -- --from=bridge|thorns|gorge|stream|last  starts at one part
##   --from=clumsy  every lift, used by somebody who does not know how it works        --from=odd  the gorge, by somebody who does everything else first        --from=anywhere  can the lamp always be rolled on?

var game: Node2D
var she: Traveller
var lamp: Node2D
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 30 == 0: print("%.1f she %s lamp %s open %s climbing %s lifts %s" % [time, she.position.round(), lamp.position.round(), lamp.open, she.climbing, ["LiftA", "LiftB", "LiftC", "Great"].map(func(q: String) -> float: return snappedf(lift(q).up, 0.01))])


func _ready() -> void:
	seed(1)
	game = (load("res://scenes/lamps.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	lamp = game.get_node(^"Lamp")
	_play()


func frames(n: int) -> void: for i in roundi(n / Engine.time_scale): await get_tree().physics_frame


func check(ok: bool, what: String) -> void:
	log_.append(what)
	print("ok   " if ok else "FAIL ", what, "   (%d, %d) at %.0f s" % [she.position.x, she.position.y, time])
	if ok or "--all" in OS.get_cmdline_user_args(): return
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


## Goes to the left side of the lamp, and rolls it to x.
func roll(to: float, seconds := 20.0) -> void:
	var end := time + seconds
	while time < end and lamp.position.x < to and not game.busy and not game.afloat:
		Input.action_press(&"move_right")
		_hands(1.0)
		await frames(1)
	still()
	await frames(6)


## To its left side, over it if need be.
func behind() -> void:
	await until(func() -> bool: return she.is_on_floor(), 3.0)
	for i in 4:
		if she.position.x < lamp.position.x - 60.0: break
		if she.position.x > lamp.position.x + 170.0: await run(lamp.position.x + 150.0, [], 4.0)
		if game.gorge == 1 and game.in_the_gorge(she.position) and she.position.y < 2200.0: await run(lamp.position.x - 110.0, [], 3.0); await until(func() -> bool: return she.is_on_floor(), 2.0); continue          # on a root over it: she only walks off
		await hop(lamp.position.x - 130.0)
	await run(lamp.position.x - 100.0, [], 4.0)


func lid(open: bool) -> void:
	if lamp.open == open: return
	await touch()
	if lamp.open != open: await touch()
	if lamp.open != open: await check(false, "the lid %s" % ("opens" if open else "shuts"))


func lift(n: String) -> Node2D: return game.get_node("Path/Lifts/" + n) as Node2D


## Every lift, as somebody uses it who does not know how it works.
func _clumsy() -> void:
	game.taught = true
	for i in 4: game.burning[i] = false
	for n: String in ["LiftA", "LiftB"].filter(func(q: String) -> bool: return not Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a.begins_with("--only=") and a.get_slice("=", 1) != q)):
		var l := lift(n)
		var wall := l.position.x + 180.0
		var upper: float = game.on_land(wall + 60.0)
		var lower: float = game.on_land(wall - 60.0)
		var begin := func() -> void:
			still()
			lamp.open = true
			lamp.put(Vector2(l.position.x - 250.0, lower))
			she.place(Vector2(l.position.x - 350.0, lower - 4.0))
			l.set_now(0.0)
			await frames(40)
			game._waited = 0.0
		# she just keeps pushing
		await begin.call()
		Input.action_press(&"move_right")
		await until(func() -> bool: _hands(1.0); return lamp.position.x > wall + 70.0 and lamp.position.y < upper + 6.0, 12.0)
		still()
		await check(lamp.position.x > wall + 60.0 and she.position.y < upper + 20.0, n + ": only pushing, all the way")
		# she pushes it against the wall and lets go at once
		await begin.call()
		Input.action_press(&"move_right")
		await until(func() -> bool: _hands(1.0); return lamp.position.x > wall - 66.0, 6.0)
		still()
		await frames(420)
		await check(l.up >= 1.0 and lamp.position.y < upper + 6.0, n + ": against the wall, and let go: it still goes up, and stays")
		# with the lamp half on the ledge she stands and looks about
		await roll(wall + 24.0, 4.0)
		await frames(480)
		await check(she.position.y < upper + 20.0, n + ": the lamp half on the ledge, she waits: it does not take her down")
		# she steps off to the left, the root goes down, and the lamp lies right at the edge: up the vine
		Input.action_press(&"move_left")
		await until(func() -> bool: return she.position.y > lower - 20.0 and she.is_on_floor(), 6.0)
		still()
		await until(func() -> bool: return l.up <= 0.0, 14.0)
		await climb(wall)
		await check(she.position.y < upper + 20.0 and she.position.x > wall, n + ": up the vine, although the lamp lay at its top")
		await behind()
		await roll(wall + 330.0, 8.0)
		await check(lamp.position.x > wall + 320.0, n + ": and the lamp goes on")
		# the lamp lies on the lifted root, at the wall; she has gone down and comes up the vine
		await begin.call()
		Input.action_press(&"move_right")
		await until(func() -> bool: _hands(1.0); return lamp.position.x > wall - 66.0 and l.up >= 1.0, 9.0)
		Input.action_release(&"move_right")
		Input.action_press(&"move_left")
		await until(func() -> bool: return she.position.y > lower - 20.0 and she.is_on_floor(), 6.0)
		still()
		await climb(wall)
		await check(she.position.y < upper + 20.0 and she.position.x > wall, n + ": up the vine, although the lamp lay over it on the root")
		await roll_from_anywhere(wall + 200.0)
		await check(lamp.position.x > wall + 190.0, n + ": and the lamp goes on from there")
		# she stands on the lamp when it is lifted
		await begin.call()
		await roll(l.position.x - 90.0, 5.0)
		await hop(lamp.position.x)
		Input.action_press(&"move_right"); await frames(6); still()
		await run(lamp.position.x + 130.0, [], 2.0)
		await behind()
		lamp.open = false
		await roll(wall - 60.0, 6.0)
		await frames(60)
		await check(l.up <= 0.0, n + ": in the dark it lies still")
		await lid(true)
		await hop(lamp.position.x)
		await until(func() -> bool: _hands(1.0); return l.up >= 1.0, 8.0)
		await frames(30)
		await check(she.position.y < upper + 20.0 and lamp.position.y < upper + 6.0, n + ": lid opened at the wall, she on the lamp: both go up")
		await roll_from_anywhere(wall + 200.0)
		await check(lamp.position.x > wall + 190.0, n + ": and on")


func roll_from_anywhere(x: float) -> void:
	await behind()
	if x > 7000.0: await lid(false)
	await roll(x, 8.0)


func climb(wall: float) -> void:
	await run(wall - 46.0, [], 4.0)
	Input.action_press(&"move_up")
	await until(func() -> bool: return she.climbing, 3.0)
	await until(func() -> bool: return not she.climbing and she.is_on_floor(), 9.0)
	still()
	await frames(30)


## The lamp lies anywhere along the road and she stands beyond it: can she always get behind it, and does it roll on?
func _anywhere() -> void:
	game.taught = true
	var which := 0
	var bad := 0
	var of := 0
	for a in OS.get_cmdline_user_args(): if a.begins_with("--third="): which = a.get_slice("=", 1).to_int()
	var places: Array[float] = []
	for r: Vector2 in [Vector2(200, 1440), Vector2(1680, 2230), Vector2(3912, 5230), Vector2(5480, 5920), Vector2(7120, 7440), Vector2(10470, 10830), Vector2(11922, 12330)]:
		var x := r.x
		while x <= r.y: places.append(x); x += 62.0
	for i in places.size():
		if i % 3 != which: continue
		var x := places[i]
		still()
		lamp.open = false
		lamp.put(Vector2(x, game.on_land(x)))
		var beyond := x + 130.0 if absf(game.on_land(x + 130.0) - game.on_land(x)) < 30.0 else x                  # no room beyond: on top of it
		she.place(Vector2(beyond, game.on_land(beyond) - (4.0 if beyond != x else 116.0)))
		await frames(20)
		await behind()
		var wall: bool = absf(game.on_land(x + 150.0) - game.on_land(x)) > 30.0
		var from: float = lamp.position.x
		if not wall: await roll(from + 70.0, 3.0)
		of += 1
		if she.position.x > lamp.position.x - 50.0 or not wall and lamp.position.x < from + 60.0:
			bad += 1
			print("     stuck with the lamp at %d: she %s lamp %s" % [x, she.position.round(), lamp.position.round()])
	await check(bad == 0, "from %d places the lamp can be rolled on" % of)


func _play() -> void:
	await frames(40)
	var part := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): part = arg.get_slice("=", 1)
	var all := ["first", "bridge", "thorns", "gorge", "stream", "last"]
	if part == "clumsy": await _clumsy(); get_tree().quit(); return
	if part == "odd": await _odd(); get_tree().quit(); return
	if part == "anywhere": await _anywhere(); get_tree().quit(); return
	if part != "": _start_at(part); await frames(30)
	for p: String in all.slice(maxi(0, all.find(part))): await call("_" + p)
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


func _start_at(part: String) -> void:
	var i := ["bridge", "thorns", "gorge", "stream", "last"].find(part)
	game.taught = true
	lamp.open = true
	for k in i: game.burning[k] = true
	if i > 2: game.gorge = 2; i += 1; game._settle(); game.light_index = i
	else: game.light_index = i
	game._woke(i)
	var x: float = [1760.0, 3990.0, 5700.0, 7170.0, 10480.0][i if i < 3 else i - 1]
	she.place(Vector2(x, game.on_land(x) - 4.0))
	x += 110.0
	lamp.put(Vector2(x, game.on_land(x)))
	game._home = lamp.position


func _first() -> void:
	await run(690)
	await check(game._touchable() == &"lamp", "her hand finds the lamp")
	await lid(true)
	await settle()
	await check(game.taught and lamp.open, "the lamp is open")
	await roll(1280)
	await until(func() -> bool: return lift("LiftA").up >= 1.0, 6.0)
	await check(lamp.position.y < 560.0 and she.position.y < 560.0, "the root has lifted the lamp, and her with it")
	await roll(1700)
	await check(lamp.position.x > 1690.0 and lamp.position.y < 560.0, "onto the ledge")
	await until(func() -> bool: return lift("LiftA").up <= 0.0, 8.0)
	await check(lift("LiftA").up <= 0.0, "without the lamp the root sinks back")
	await roll(1990)
	await frames(20)
	await check(game.burning[0], "the first post burns")
	# the feather, over the roots the post now holds
	await run(2010)
	await hop(2150)
	await hop(1900)
	await hop(1880)
	await check(game.count("Feathers") == 1, "the feather above the post")
	await run(1660)
	await behind()


func _bridge() -> void:
	await behind()
	await roll(2900)
	var ahead: int = game.get_node(^"Growth").get_children().filter(func(g: Node) -> bool: return g.name.begins_with("Span") and g.up > 0.9 and g.position.x > 2300.0 and g.position.x < 3700.0).size()
	await check(she.position.y < 560.0 and ahead > 4 and ahead < 12, "half-way over: %d lengths of the bridge are there, the rest are not" % ahead)
	await roll(3860, 30.0)
	await frames(20)
	await check(game.burning[1] and she.position.x > 3700.0, "over the bridge, the second post burns")


func _thorns() -> void:
	await run(lamp.position.x - 100.0)
	await roll(4110)
	await frames(50)
	var b := game.get_node(^"Growth/Briar") as Node2D
	await check(b.up > 0.95, "the thorns have closed before the lamp")
	await roll(4400, 3.0)
	await check(lamp.position.x < 4310.0, "and nothing gets through them")
	Input.action_press(&"move_left"); await frames(8); still()
	await run(lamp.position.x - 90.0, [], 3.0)
	await lid(false)
	await frames(50)
	await check(b.up < 0.1, "with the lid shut they sleep")
	await roll(4960)
	await check(lamp.position.x > 4950.0, "past both of them, in the dark")
	await lid(true)
	await roll(5080)
	await until(func() -> bool: return lift("LiftB").up >= 1.0, 6.0)
	await check(she.position.y < 200.0 and lamp.position.y < 200.0, "up the second root")
	await roll(5630)
	await frames(20)
	await check(game.burning[2], "the third post burns")


func _gorge() -> void:
	await behind()
	Input.action_press(&"move_right")
	await until(func() -> bool: _hands(1.0); return game.gorge == 1, 12.0)
	still()
	await check(game.busy and she.position.x < 6000.0, "the roots that should bridge the gorge give way, and the lamp falls. She does not")
	await until(func() -> bool: return not game.busy, 20.0)
	await check(lamp.position.y > 2290.0 and not lamp.open, "it lies at the bottom, dark")
	# down after it, from stone to stone under her scarf
	for a: Array in [[6700.0, 560.0], [6120.0, 940.0], [6720.0, 1330.0], [6420.0, 1700.0]]:
		await down(a[0])
		await check(absf(she.position.y - float(a[1])) < 30.0, "down to %d" % a[1])
	await down(6100.0)
	await check(she.position.y > 2280.0 and game.light_index == 4, "at the bottom, and the old light there wakes")
	await behind()
	await lid(true)
	await settle()
	await check(game.found and lamp.open, "the lamp burns again, and the great root is seen")
	# its light holds the roots above it: up to the feather, while it lies there
	await run(6420, [6180], 3.0)
	await hop(6420)
	await run(6330, [], 2.0)
	await hop(6140)
	await hop(6112)
	await check(game.gathered.has("Feathers/Feather2"), "the feather that needs the lamp to stay below")
	await run(6400.0, [], 3.0)
	await until(func() -> bool: return she.is_on_floor() and she.position.y > 2100.0, 5.0)
	await behind()
	await roll(6720)
	await until(func() -> bool: return lift("LiftC").up >= 1.0, 8.0)
	await check(she.position.y < 1740.0 and lamp.position.y < 1740.0, "the smaller root takes them up beside the head of the great one")
	# now she has to get to its other side, and push it back the way it came
	while lift("Great").up <= 0.0 and time < 900.0:
		if she.position.x < lamp.position.x + 60.0: await hop(lamp.position.x + 125.0)
		Input.action_press(&"move_left")
		await until(func() -> bool: _hands(-1.0); return lift("Great").up > 0.0 or she.position.y > 1800.0, 6.0)
		still()
		await frames(2)
		if she.position.y > 1800.0: break
	await check(lamp.position.y < 1740.0 and she.position.y < 1740.0, "onto the great root")
	var g := lift("Great")
	await until(func() -> bool: return g.held, 14.0)
	await frames(40)
	print("     the music of the ride: %s, %.2f of it" % [Sound.scoring(), Sound._part])
	await check(Sound.scoring() == &"gorge_rise" and Sound._part > 0.3, "the music of the ride is heard")
	await check(g.held and g.pace < 5.0 and g.top > 1000.0, "it carries them up, until the thorns over them close in the light")
	await frames(240)
	await check(g.top > 1000.0, "and there it waits")
	await check(game._touchable() == &"lamp" and game._own_hint() == &"shut_lid", "the lamp is in reach, and the hint knows it")
	await tap(&"interact", 30)
	await until(func() -> bool: return g.top < 600.0, 8.0)
	await check(g.top < 600.0 and not lamp.open, "in the dark the thorns let them through")
	await tap(&"interact", 30)
	await until(func() -> bool: return game.gorge == 2, 12.0)
	await check(she.position.y < -400.0, "out of the gorge and over the wood")
	await until(func() -> bool: return not game.busy, 40.0)
	await check(absf(g.top - 180.0) < 8.0 and game._road.filter(func(p: Dictionary) -> bool: return bool(p.get("on", false))).size() == 7, "the road behind her burns, and the root stands between the banks")
	await behind()
	await roll(6860, 12.0)
	await lid(false)
	await frames(150)
	await check(she.position.y < 200.0, "the lengths to the other bank hold in the dark")
	await roll(6990, 12.0)
	await check(lamp.position.x > 6980.0 and lamp.position.y < 200.0, "over the last lengths to the other bank")
	await roll(7090, 6.0)
	await lid(true)
	await roll(7290)
	await frames(20)
	await check(game.burning[3], "the fourth post burns")


## Steps off towards x and glides down.
func down(x: float) -> void:
	var from := she.position.y
	var end := time + 14.0
	while time < end and (she.is_on_floor() and she.position.y < from + 40.0 or not she.is_on_floor()):
		_go_to(x)
		if she.velocity.y > 260.0: Input.action_press(&"jump")
		elif she.is_on_floor(): Input.action_release(&"jump")
		await frames(1)
	still()
	await frames(10)


## The gorge, and everything one should not do there.
func _odd() -> void:
	game.taught = true
	game.light_index = 3
	var g := lift("Great")
	var bottom := func(lit: bool) -> void:
		still()
		game.gorge = 1; game.found = true; game.light_index = 4; game.busy = false; she.held = false
		g.rest = -1.0; g.set_now(0.0); lift("LiftC").set_now(0.0)
		lamp.open = lit
		lamp.put(Vector2(6420, 1700)); she.place(Vector2(6540, 1696))
	# she jumps in before the lamp has fallen: there is nothing for her down there
	lamp.put(Vector2(5700, game.on_land(5700.0))); game._home = lamp.position; game._save()
	she.place(Vector2(6200, 200))
	await until(func() -> bool: return she.position.x < 5600.0 and she.is_on_floor() and not game.busy, 14.0)
	await check(she.position.x < 5600.0 and she.position.y < 200.0 and game.gorge == 0, "she falls in before the lamp does: back at her light")
	# the lamp shut: the great root sleeps
	await bottom.call(false)
	await frames(90)
	await check(g.up <= 0.0, "with the lid shut it sleeps")
	# on the way up she steps off, and is waited for
	lamp.open = true
	await until(func() -> bool: return g.top < 1380.0, 6.0)
	she.place(Vector2(6784, 1326))
	await frames(200)
	var at: float = g.top
	await frames(60)
	await check(absf(g.top - at) < 3.0 and she.position.y < 1340.0, "she steps off on the way: it waits for her")
	# she goes all the way down: it comes for her
	she.place(Vector2(6760, 2290))
	await until(func() -> bool: return g.up <= 0.0, 12.0)
	await check(g.up <= 0.0 and absf(lamp.position.y - 1700.0) < 8.0, "she has gone down: it comes back, with the lamp")
	await run(6440.0, [], 4.0)
	await hop(6440)
	await run(6380.0, [], 2.0)
	await hop(6180)
	await run(6200.0, [], 2.0)
	await hop(6300)
	await check(absf(she.position.y - 1700.0) < 12.0 or g.up > 0.0, "and its light holds a way up to it")
	await bottom.call(false)
	she.place(Vector2(6760, 2290))
	for y: float in [1300.0, 1450.0, 900.0]:
		lamp.open = true
		lamp.put(Vector2(6110 if y != 1300.0 else 6790, y))
		await until(func() -> bool: return lamp.position.y > 2290.0 or g.bears(), 9.0)
		await check(lamp.position.y > 2290.0 or g.bears(), "whatever it falls on at %d, it does not stay there" % y)
	# the lamp is rolled off its back
	lamp.put(Vector2(6130, 1650))
	await until(func() -> bool: return lamp.position.y > 2290.0, 6.0)
	await check(lamp.position.y < 2310.0 and lamp.position.x > 6050.0, "the lamp falls off it: it lies on the floor, and can be used again")
	await frames(60)
	await behind()
	await roll(6720)
	await until(func() -> bool: return lift("LiftC").up >= 1.0, 9.0)
	await check(lamp.position.y < 1740.0 and she.position.y < 1740.0, "and goes up once more")
	# the lid shut already before the thorns: they never close
	await bottom.call(true)
	await until(func() -> bool: return g.top < 1500.0, 6.0)
	await tap(&"interact", 10)
	var held := [false]
	await until(func() -> bool: held[0] = held[0] or g.held; return game.gorge == 2, 14.0)
	await check(game.gorge == 2 and not held[0], "who shuts the lid in time is not stopped at all")
	await until(func() -> bool: return not game.busy, 40.0)
	# it stands between the banks now. She falls in, and the lamp after her
	lamp.put(Vector2(6800, 400))
	she.place(Vector2(6280, 620))
	await until(func() -> bool: return she.position.y < 200.0 and she.is_on_floor() and not game.busy, 14.0)
	await check(absf(she.position.x - 6300.0) < 80.0 and absf(she.position.y - 180.0) < 12.0, "she falls in beside it: back on its back")
	await until(func() -> bool: return lamp.is_on_floor() and lamp.position.y < 200.0, 6.0)
	await check(absf(lamp.position.x - 6420.0) < 12.0, "and the lamp too")
	await run(6020.0, [6260.0], 5.0)
	await check(she.position.y < 200.0 and she.position.x < 6030.0, "back to the western bank with one leap")
	# a save from before there was a gorge
	game.gorge = 0
	game.light_index = 4
	game._restore({burning = [true, true, true, true, false], taught = true, open = true, home = Vector2(7270, 181)})
	await check(game.light_index == 5 and game.gorge == 2, "an old save from beyond the pit goes on beyond the gorge")
	game.light_index = 3
	game._restore({burning = [true, true, true, false, false], taught = true, open = true, home = Vector2(6300, 640)})
	await check(game.gorge == 0 and game._home.x < 5900.0, "and one from before it has its lamp on the near bank")
	print("odd ok")


func _stream() -> void:
	await run(lamp.position.x - 100.0)
	await roll(7560, 10.0)
	await until(func() -> bool: return game.afloat, 3.0)
	await check(game.afloat, "the lamp floats")
	for q: Vector2 in [Vector2(7790, 330), Vector2(8050, 400), Vector2(8310, 330), Vector2(8560, 410), Vector2(8810, 340), Vector2(9060, 260), Vector2(9340, 400), Vector2(9600, 330), Vector2(9860, 390)]:
		var g: Node2D = game.get_node(^"Growth").get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Bough") and n.position.distance_to(q) < 5.0)[0]
		await until(func() -> bool: return g.up > 0.8, 6.0)
		await run(she.position.x + (10.0 if she.position.x > 7500.0 else 0.0), [], 0.3)
		if she.position.x < 7500.0: await run(7440, [], 2.0)
		else: await run(she.position.x + 60.0, [], 0.2)
		await hop(q.x - 20.0)
		if she.position.y > q.y + 30.0: await check(false, "onto the root at %d" % q.x)
	await check(true, "over the stream, from root to root in the lamp's light")
	await run(9900, [], 1.0)
	await until(func() -> bool: return lamp.position.y < 330.0, 20.0)          # the last root brings the lamp up, and is the step to the bank
	if she.position.x < 10000.0: await hop(10112)
	await hop(10380)
	await check(she.position.x > 9930.0 and she.position.y < 260.0, "the far bank")
	await until(func() -> bool: return lift("LiftD").up >= 1.0, 12.0)
	await check(lamp.position.y < 260.0, "and the root there lifts the lamp out of the water")


func _last() -> void:
	await behind()
	await roll(10660)
	await frames(20)
	await check(game.burning[4], "the last post burns")
	await roll(11050, 12.0)
	var b := game.get_node(^"Growth/Briar4") as Node2D
	await check(she.position.y < 260.0 and b.up < 0.5, "out on the last bridge")
	await lid(false)
	await roll(11440, 8.0)
	await check(she.position.y < 260.0 and lamp.position.x > 11430.0, "through the thorns while the bridge still held")
	await lid(true)
	await check(she.position.y < 260.0, "and the bridge stays")
	await roll(12420, 20.0)
	await run(12420, [], 3.0)
	await check(game._touchable() == &"great", "the last bowl is in reach")
	await touch()
	await until(func() -> bool: return not game.busy, 60.0)
	await check(game.finished and game._all == 1.0 and game._road.all(func(p: Dictionary) -> bool: return p.lamp.power > 0.5), "every lamp on the road is burning")
