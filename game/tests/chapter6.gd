extends Node
## Plays Chapter 6 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter6.tscn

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
	game = (load("res://scenes/chapter6.tscn") as PackedScene).instantiate()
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
	if part == "":
		await run(3560)
		await check(game.light_index == 1, "to the edge of the roots' breath")
	if part in ["", "breath"]:
		# into each column as it begins to blow, up it, and across to the next
		await run(3800)
		await until(func() -> bool: return game.draught(0, 0.9) > 0.9 and game.draught(0) < 0.5, 12.0)
		await _glide(3880.0, 4150.0, 0)
		await _glide(-1.0, 4720.0, 1)
		await _glide(-1.0, 5000.0, -1)
		await check(she.is_on_floor() and she.position.y < -230.0, "rode the breath of the roots to the first bud")
		await touch()
		await settle()
		await check(game.lit[&"breath"], "the first vein woke")
		await run(5700)
		await until(func() -> bool: return she.is_on_floor(), 5.0)
		await run(5700)
	if part in ["", "breath", "weight"]:
		await check(game.light_index >= 2, "third light")
		await run(6200, [], 8.0)
		await frames(60)
		await check(absf(game.get_node(^"Cube").position.x - 6300.0) < 150.0 and game.get_node(^"Balance").tilt < -0.9, "the stone holds the left pan down")
		await leap(she.position.x - 40.0, 6620.0, true)
		await run(6640)
		await _hop(6990.0)
		await frames(20)
		await check(she.position.y < 540.0 and she.is_on_floor(), "up on the right pan (%d)" % she.position.y)
		await _up(7000.0, 100.0)
		await touch()
		await settle()
		await check(game.lit[&"weight"], "the second vein woke")
		await run(8080)
	if part in ["", "breath", "weight", "memory"]:
		await run(8200)
		await rested()
		await remember()
		var end := time + 7.0
		while not (she.is_on_floor() and she.position.y < 640.0) and time < end:
			_go_to(8620.0)
			if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 8 == 0: print("trace %d,%d v%d,%d swim %s breath %.2f" % [she.position.x, she.position.y, she.velocity.x, she.velocity.y, she.swimming, game.held_breath])
			if she.swimming and she.position.y - 905.0 < 160.0 and absf(she.position.x - 8620.0) < 60.0: still(); await tap(&"jump", 14); Input.action_press(&"jump"); await frames(26); Input.action_release(&"jump")
			elif she.is_on_floor(): await tap(&"jump", 20)
			if not she.swimming: Input.action_release(&"move_up")
			Input.action_press(&"move_up")
			await frames(1)
		still()
		await until(func() -> bool: return she.is_on_floor(), 3.0)
		await check(she.position.y < 640.0, "out of the drowned hollow, onto what stood there")
		await run(8760)
		await _hop(9090.0, true)
		await check(she.position.y < 230.0, "and onto what stands there now")
		await _up(8860.0, -110.0)
		await touch()
		await settle()
		await check(game.lit[&"memory"], "the third vein woke")
		await rested()
		await run(9400)
		await remember()
		end = time + 9.0
		while (she.position.x < 9500.0 or not she.is_on_floor()) and time < end:
			Input.action_press(&"move_right")
			Input.action_press(&"move_up")
			if she.swimming and she.position.y - 905.0 < 170.0: await tap(&"jump", 14)
			await frames(1)
		still()
		await run(10750)
	if part in ["", "breath", "weight", "memory", "heart"]:
		await _seed("--clumsy" in OS.get_cmdline_user_args())
		await settle()
		await check(game.heart_open, "the heart opened")
		await run(11700)
		await check(game.light_index >= 4, "the light before the climb")
		await rested()
	await _climb_out()
	await check(game.light_index == 6 and not game.climbing_out, "out of the trunk, into the crown")
	await run(14250)
	Input.action_press(&"interact")
	await until(func() -> bool: return game.holding, 3.0)
	await frames(60 * 14)
	await check(game.holding and not game.finished, "however long she holds it, it stays")
	Input.action_release(&"interact")
	await until(func() -> bool: return game.ask == &"hold_it", 20.0)
	await check(game.ask == &"hold_it" and not game.finished, "let go: it flies, and comes back once more")
	for i in 2:                                                      # too short is not letting go
		Input.action_press(&"interact")
		await frames(10)
		Input.action_release(&"interact")
		await frames(20)
	await check(not game.finished, "a tap is not enough")
	Input.action_press(&"interact")
	await frames(80)
	Input.action_release(&"interact")
	await until(func() -> bool: return game.director != null, 60.0)
	await check(game.finished and game.dawn > 0.95 and game.wave < 8300.0, "it blooms, the whole land with it, and it is morning")
	var scene: Node2D = game.director
	await until(func() -> bool: return scene.baghdev != null, 40.0)
	await check(scene._all.size() == 4 and scene._company == 0.0, "those of light have come, and it is quiet")
	await until(func() -> bool: return she.resting, 60.0)
	await check(not scene.baghdev.here and scene.baghdev.position.x - she.position.x > 700.0, "he came, saw it, and has gone; nobody went near him")
	await check(she.is_on_floor() and absf(she.position.x - 13280.0) < 60.0 and she.facing > 0.0, "she sits under the tree and looks up into it")
	var from := time
	await until(func() -> bool: return game.director == null, 100.0)
	await check(time - from > 70.0, "and rests for the whole of its song: %d s" % (time - from))
	await until(func() -> bool: return not game.busy, 25.0)
	print("chapter ok   %d s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


## Leaps (from x, or as she flies) and glides toward a place; in a column she waits for it to lift her high.
func _glide(from: float, to: float, column: int) -> void:
	var end := time + 9.0
	if from > 0.0:
		Input.action_press(&"move_right")
		while she.position.x < from and time < end: await frames(1)
		Input.action_press(&"jump")
		await frames(20)
	Input.action_press(&"jump")
	while time < end and not game.busy:
		_go_to(to)
		if column >= 0:
			if absf(she.position.x - to) < 90.0 and (she.position.y < -330.0 or (she.position.y < 200.0 and game.draught(column) < 0.5)): break
		elif she.is_on_floor(): break
		if not Input.is_action_pressed(&"jump"): Input.action_press(&"jump")
		await frames(1)
	if column < 0: still(); await frames(10)


## The hollow root: the seed's light opens the way, and has to be let through the knot from above.
func _seed(clumsy: bool) -> void:
	await run(9720)
	await touch()
	await settle()
	await check(game.seed_is == 1, "the seed woke")
	var first: Node = game.get_node(^"Boughs/Bough")
	var second: Node = game.get_node(^"Boughs/Bough2")
	var third: Node = game.get_node(^"Boughs/Bough3")
	if clumsy:
		await until(func() -> bool: return game._seed_y > 800.0, 9.0)
		await check(second.seen < 0.2 and first.seen > 0.9, "while it lies low only the first bough is there")
		for i in 6:                                                  # from below: it goes up through the knot, and its light with it
			if game._seed_y < 300.0: break
			await rested()
			await until(func() -> bool: return game._seed_y < 380.0, 9.0)
			await remember()
			await until(func() -> bool: return game._seed_y < 240.0, 1.6)
			await remember(false)
		await until(func() -> bool: return game._seed_y > 230.0, 9.0)
		await check(game._seed_y < 300.0 and first.seen < 0.2, "let through too early: up there, and no way to follow")
		for i in 6:
			if game._seed_y > 300.0: break
			await rested()
			await until(func() -> bool: return game.draught(0) < 0.4 and game.draught(0, 1.4) < 0.4 and game._seed_y > 200.0, 9.0)
			await remember()
			await until(func() -> bool: return game._seed_y > 370.0, 2.5)
			await remember(false)
		await check(game._seed_y > 300.0, "remembered while the tree breathes in, it comes down again")
		await rested()
	for i in 6:
		await run(9990)
		await _up(9990.0, 620.0)
		await until(func() -> bool: return game._seed_y > 600.0, 9.0)
		await until(func() -> bool: return second.seen > 0.9, 9.0)
		await _hop(10180.0)
		await run(10330, [], 0.6)
		await _hop(10540.0)
		if she.position.y < 90.0: break
	await check(she.position.y < 90.0 and she.position.y > 0.0, "up with its light, onto the living wood")
	for i in 6:
		if game._seed_y < 300.0: break
		await rested()
		await until(func() -> bool: return game._seed_y > 500.0, 9.0)
		await until(func() -> bool: return game._seed_y < 380.0, 9.0)
		await remember()
		await until(func() -> bool: return game._seed_y < 240.0, 1.6)
		await remember(false)
	await check(game._seed_y < 300.0, "then the root was thin: it is through the knot")
	for i in 6:
		if game.seed_is == 2 and she.position.y < -440.0: break
		if she.position.y > 100.0:                                   # missed: what she climbed once is still there
			await run(9990)
			await _up(9990.0, 620.0)
			await _hop(10200.0)
			await run(10330, [], 0.6)
			await _hop(10540.0)
		if "--trace" in OS.get_cmdline_user_args(): print("trace try %d at %d,%d seed %d is %d rem %s climbed %s boughs %.1f %.1f %.1f" % [i, she.position.x, she.position.y, game._seed_y, game.seed_is, game.remembering, game.climbed, first.seen, second.seen, third.seen])
		await run(10480, [], 0.6)
		await until(func() -> bool: return game._seed_y > 180.0, 9.0)
		await until(func() -> bool: return third.seen > 0.9, 9.0)
		await _hop(10170.0)
		await run(10080, [], 0.5)
		await _hop(9990.0)
	await check(she.position.y < -440.0, "and up after it")
	await until(func() -> bool: return game.seed_is == 2 and game._touchable() == &"seed", 9.0)
	await touch()
	await check(game.seed_is == 3, "it took fire where the veins pass, and comes with her")
	Input.action_press(&"move_right")
	while she.position.x < 10140.0: await frames(1)
	Input.action_press(&"jump")
	await frames(20)
	var end := time + 12.0
	while time < end and game.seed_is == 3:
		Input.action_press(&"jump")
		_go_to(10840.0)
		await frames(1)
	still()
	await check(game.seed_is == 4, "down on the breath, and into the heart")
	await until(func() -> bool: return game.heart_open, 12.0)


## Up to a shelf: two jumps toward it, holding each, steering all the way until she stands.
func _hop(x: float, turn := false) -> void:
	var end := time + 5.0
	_go_to(x)
	Input.action_press(&"jump")
	await until(func() -> bool: return not she.is_on_floor(), 0.5)
	if turn: await frames(8); await tap(&"bloom", 1); Input.action_press(&"jump")
	var again := true
	while time < end and not game.busy and (she.velocity.y < 0.0 or not she.is_on_floor()):
		_go_to(x)
		if again and she.velocity.y > -60.0:
			again = false
			Input.action_release(&"jump")
			await frames(2)
			Input.action_press(&"jump")
			for i in 26: _go_to(x); await frames(1)
			Input.action_release(&"jump")
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 6 == 0: print("trace hop %d,%d v%d,%d" % [she.position.x, she.position.y, she.velocity.x, she.velocity.y])
		await frames(1)
	still()
	await frames(6)


func _up(x: float, y: float, turn := false) -> void:
	for i in 5:
		if she.is_on_floor() and she.position.y < y + 14.0 and absf(she.position.x - x) < 240.0: return
		await _hop(x, turn and game.remembering)


## A leap that changes time on the way.
func _across(to: float, then: bool) -> void:
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await frames(14)
	await tap(&"bloom", 1)
	await frames(8)
	Input.action_release(&"jump")
	var again := true
	var end := time + 5.0
	while not she.is_on_floor() and time < end and not game.busy:
		_go_to(to)
		if again and she.velocity.y > 60.0: again = false; await tap(&"jump", 12)
		await frames(1)
	still()
	await frames(6)


const LADDER := [[12640, 560, 0], [13240, 240, 0], [12640, -80, 0], [13230, -390, 1], [12680, -700, 2], [13240, -1010, 0], [12800, -1310, 0]]
const LADDER2 := [[13460, -2500, 1], [12960, -2790, 2], [13280, -3070, 0], [13300, -3420, 0]]


func _climb_out() -> void:
	await run(12300)
	var from := 12300.0
	for s: Array in LADDER:
		var edge: float = from + signf(s[0] - from) * 118.0
		from = s[0]
		if not (s[2] != 0 and game.remembering != (s[2] == 1)): await run(edge, [], 0.5)
		await _to_time(s[2])
		await _up(s[0], s[1], s[2] == 2)
		await check(she.position.y < s[1] + 20.0, "shelf at %d (the grey %d below)" % [s[1], game.grey - she.position.y])
	await run(12780)
	Input.action_press(&"move_left")
	await until(func() -> bool: return she.position.x < 12640.0, 3.0)
	Input.action_press(&"jump")
	await frames(16)
	var end := time + 9.0
	while time < end and she.position.y > -2270.0:
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 15 == 0: print("trace draft %d,%d v%d,%d glide %s drafts %d climbing %s" % [she.position.x, she.position.y, she.velocity.x, she.velocity.y, she.gliding, she.drafts.size(), game.climbing_out])
		Input.action_press(&"jump")
		_go_to(12430.0)
		await frames(1)
	while time < end + 3.0 and not she.is_on_floor():
		Input.action_press(&"jump")
		_go_to(12960.0)
		await frames(1)
	still()
	from = 13000.0
	await check(she.is_on_floor() and she.position.y < -2200.0, "carried up by the tree's own breath")
	for s: Array in LADDER2:
		var edge: float = from + signf(s[0] - from) * 118.0
		from = s[0]
		if not (s[2] != 0 and game.remembering != (s[2] == 1)): await run(edge, [], 0.5)
		await _to_time(s[2])
		await _up(s[0], s[1], s[2] == 2)
		await check(she.position.y < s[1] + 20.0, "shelf at %d (the grey %d below)" % [s[1], game.grey - she.position.y])
	await run(12880)
	await settle()


func _to_time(what: int) -> void:
	if what == 1 and not game.remembering: await tap(&"bloom", 12)


func _from(part: String) -> void:
	var at := {"breath": [1, 3560.0], "weight": [2, 5690.0], "memory": [3, 8080.0], "heart": [3, 9640.0], "climb": [4, 11700.0]}[part] as Array
	game.light_index = at[0]
	if part in ["heart", "climb"]: for k: StringName in game.lit: game.lit[k] = true
	if part == "climb": game.heart_open = true; game._settle()
	she.place(Vector2(at[1], 890.0))
	game.settle_camera()
	await frames(40)
