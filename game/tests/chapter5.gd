extends Node
## Plays Chapter 5 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter5.tscn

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
	game = (load("res://scenes/chapter5.tscn") as PackedScene).instantiate()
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
	if part == "towerodd": await _tower_odd(); get_tree().quit(); return
	if part != "": await _from(part)
	else:
		await run(960)
		await touch()
		await check(she.wisdom.has(&"memory"), "the stone taught her to remember")
		await run(1500)
		await check(she.position.x < 1470.0, "rubble fills the passage now")
		await remember()
		await run(2200)
		await check(she.position.x > 2150.0 and game.light_index == 1, "walked through it as it was")
		await remember(false)
		await rested()
		await run(2230)
		await remember()
		await run(3760)
		await check(she.position.x > 3700.0 and she.position.y < 720.0, "crossed the bridge that is no longer there")
		await remember(false)
		await fight(900.0)
	if part in ["", "tower"]:
		await _tower()
		await run(5030)
		Input.action_press(&"move_right")
		await until(func() -> bool: return she.position.y > 1100.0 and she.is_on_floor(), 5.0)
		still()
		await check(she.position.y > 1100.0, "down in the dry tank")
	if part in ["", "tower", "tank"]:
		await run(5820)
		await rested()
		await remember()
		var end := time + 7.0
		while she.position.x < 6040.0 and time < end:
			Input.action_press(&"move_right")
			Input.action_press(&"move_up")
			if she.swimming and she.position.y - 730.0 < 160.0: await tap(&"jump", 14); Input.action_press(&"jump"); await frames(26); Input.action_release(&"jump")
			await frames(1)
		still()
		await frames(20)
		await check(she.position.x > 5990.0 and she.position.y < 440.0, "swam up in water that is long gone")
	if part in ["", "tower", "tank", "tree"]:
		await run(6120)
		await rested()
		await run(6690)
		await remember()
		await touch()
		await check(game.tended, "tended the sapling")
		await until(func() -> bool: return not game.remembering, 3.0)
		await frames(20)
		await run(6400)
		await _up(6560.0, 150.0)
		await _up(6900.0, -60.0)
		await _up(7360.0, -240.0)
		await check(she.position.y < -200.0 and she.position.x > 7290.0, "climbed the tree it became")
	if part in ["", "tower", "tank", "tree", "slabs"]:
		await fight(700.0)
		await run(8230)
		await rested()
		await leap(8290.0, 8620.0)
		await check(absf(she.position.x - 8620.0) < 190.0 and she.position.y < -200.0, "first slab, now")
		await run(8760)
		await _across(9260.0, true)
		await check(absf(she.position.x - 9260.0) < 190.0 and she.position.y < -150.0, "second slab, then")
		await run(9400)
		await _across(9900.0, false)
		await check(absf(she.position.x - 9900.0) < 190.0 and she.position.y < -80.0, "third slab, now")
		await rested()
		await run(10040)
		await _across(10540.0, true)
		await run(10680)
		await leap(10690.0, 11140.0, true)
		await check(she.position.x > 11080.0 and she.position.y < 270.0, "over the chasm through both times")
		await remember(false)
	if part in ["", "tower", "tank", "tree", "slabs", "watcher"]:
		await run(11180)
		await check(game.light_index == 5, "the light before the field")
		await check(not game.watcher.awake and game.watcher.woken == 0.0, "the Watcher is asleep in the dark")
		await run(11470.0, [], 4.0)
		await until(func() -> bool: return game.met and not game.busy, 25.0)
		await check(game.met and game.watcher.awake and game.watcher.stirs > 0.99, "the painting, the lamp, the eye: and it is awake")
		if "--cheat" in OS.get_cmdline_user_args(): await _spam()
		var seen := 0.0
		for x: float in [11750.0, 12400.0, 13050.0, 13700.0, 14350.0, 15180.0]:
			await until(func() -> bool: return absf(game.watcher.beam_x - she.position.x) > 420.0 and (game.watcher.beam_x < she.position.x or game.watcher.beam_x > x + 380.0), 25.0)
			await run(x, [], 6.0)
			seen = maxf(seen, game.watcher.alarm)
		await check(game.light_index == 6, "crossed the field unseen (alarm at most %.2f)" % seen)
	if part in ["", "tower", "tank", "tree", "slabs", "watcher", "lamps"]:
		await _lamps(part == "lamps" and "--cheat" in OS.get_cmdline_user_args())
	if part in ["", "tower", "tank", "tree", "slabs", "watcher", "lamps", "stone"]:
		await run(20620)
		for i in 3:
			await rested()
			await remember()
			await run(22220.0, [], 5.4)
			if game.door_open: break
			await remember(false)
			await run(she.position.x - 60.0)
		await check(game.door_open, "pushed the stone while nothing held it, in %d goes" % game.get_node(^"Cube").position.x)
		await settle()
		await remember(false)
		await leap(she.position.x + 10.0, 21920.0, true)
		await fight(700.0)
		await run(22600)
		await check(game.light_index == 9, "through the door, to the light before the chase")
	await rested()
	await _run_for_it()
	await check(game.light_index == 10 and not game.fade.running, "outran the Fade through both times")
	await run(28920)
	await touch()
	await until(func() -> bool: return game.shown and not game.busy, 40.0)
	await check(game.shown and not game.finished, "the patterns came back, and one more by itself")
	await run(30060)
	await touch()
	await until(func() -> bool: return game.finished and not game.busy, 25.0)
	await check(game.finished, "she laid her hand on the last corner")
	print("chapter ok   %d s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()


## Runs through its light, going back and forth in time all the way (the lead got past it like this in 0.44), or stays in the memory as long as it lasts.
func _spam() -> void:
	for how: String in ["back and forth in time", "inside one memory"]:
		for go in 3:
			she.place(Vector2(11180.0, game.on_land(11180.0) - 4.0))
			await rested()
			await until(func() -> bool: return game.watcher.woken >= 1.0 and game.watcher.beam_x > 12000.0 + 250.0 * go and game.watcher.beam_x < 12900.0, 40.0)
			var caught := [false]
			var saw := func() -> void: caught[0] = true
			game.watcher.caught.connect(saw)
			var end := time + 12.0
			var most := 0.0
			Input.action_press(&"move_right")
			while time < end and not caught[0] and game.light_index == 5 and she.position.x < 14900.0:
				if how.begins_with("back"): await tap(&"bloom", 6)
				elif not game.remembering and game.held_breath > 0.9: await tap(&"bloom", 2)
				most = maxf(most, she.position.x)
				await frames(1)
			still()
			game.watcher.caught.disconnect(saw)
			await check(caught[0], "seen %s, go %d (as far as %d)" % [how, go + 1, most])
			await settle()


## Keeps the lamp at x burning, and hides at cover until the light has passed over her to it.
func _light(x: float, cover: float) -> void:
	await rested()
	await run(x - 260.0 if she.position.x < x else x + 260.0)
	await remember()
	await run(x)
	await touch()
	await run(cover)
	await remember(false)


func _lamps(cheat: bool) -> void:
	var w: Node = game.watcher
	await run(15700.0)
	await until(func() -> bool: return absf(w.beam_x - 17200.0) < 90.0, 15.0)
	await check(absf(w.beam_x - 17200.0) < 90.0, "it stands over the open gate and stares")
	if cheat:
		for how: String in ["on foot", "with a rush", "from the past, at the gate"]:
			she.place(Vector2(16580.0, game.on_land(16580.0) - 4.0))
			await frames(80)
			if how.begins_with("from"): await rested(); await remember()
			Input.action_press(&"move_right")
			var end := time + 5.0
			var most := 0.0
			while time < end and not game.busy:
				if how == "with a rush" and she.position.x > 16900.0: await tap(&"dash", 1)
				if how.begins_with("from") and she.position.x > 16800.0 and game.remembering: await tap(&"bloom", 1)
				most = maxf(most, she.position.x)
				await frames(1)
			still()
			await check(game.light_index == 6 and most < 17440.0, "nobody gets through the gate %s (as far as %d)" % [how, most])
			await settle()
			await until(func() -> bool: return absf(w.beam_x - 17200.0) < 90.0, 15.0)
		# clumsy: she lights the lamp and stays beside it
		await run(16100.0)
		await rested()
		await remember()
		await touch()
		await remember(false)
		var caught := [false]
		w.caught.connect(func() -> void: caught[0] = true, CONNECT_ONE_SHOT)
		await until(func() -> bool: return caught[0], 9.0)
		await check(caught[0], "who stays by the lamp is seen")
		await settle()
		await until(func() -> bool: return absf(w.beam_x - 17200.0) < 90.0, 15.0)
	await _light(16100.0, 16580.0)
	await until(func() -> bool: return w.beam_x < 16200.0, 9.0)
	await check(w.beam_x < 16200.0 and game.light_index == 6, "it goes to the light, over her head")
	await run(17640.0, [], 6.0)
	await check(game.light_index == 7, "through the gate, behind its back")
	await rested()
	await run(18560.0)
	await until(func() -> bool: return w.beam_x > 19000.0 or w.beam_x < 18000.0, 20.0)
	await rested()
	await remember()
	await run(19440.0)
	await check(she.position.x < 19480.0, "the wall is there then")
	await touch()
	await run(19000.0)
	await remember(false)
	await until(func() -> bool: return game.broken, 14.0)
	await check(game.broken and game.light_index == 7, "it comes to the lamp, and its foot goes through the wall")
	await settle()
	if cheat:
		she.place(Vector2(18560.0, game.on_land(18560.0) - 4.0))
		await until(func() -> bool: return absf(w.beam_x - 19700.0) < 80.0, 20.0)
		await run(20160.0, [], 4.0)
		await check(game.light_index == 7, "nobody walks through the hole while it stares at it")
		await settle()
	await until(func() -> bool: return absf(w.beam_x - 19700.0) < 80.0, 20.0)
	await run(18560.0)
	await _light(18130.0, 18560.0)
	await until(func() -> bool: return w.beam_x < 18200.0, 9.0)
	await run(20160.0, [], 8.0)
	await check(game.light_index == 8, "it goes back to the other light, and she is through the wall")


## One leap from where she stands, a second one at its top if need be, to land on what lies at x.
func hop(x: float, twice := false) -> void:
	var end := time + 5.0
	Input.action_press(&"jump")
	for i in 27: _go_to(x); await frames(1)
	Input.action_release(&"jump")
	var again := twice
	while not she.is_on_floor() and time < end:
		_go_to(x)
		if again and she.velocity.y > -20.0: again = false; Input.action_press(&"jump"); for i in 24: _go_to(x); await frames(1)
		Input.action_release(&"jump")
		await frames(1)
	still()
	await frames(8)
	if "--trace" in OS.get_cmdline_user_args(): print("     hop to %d: %s past %.1f breath %.2f at %.1f" % [x, she.position.round(), game.past, game.held_breath, time])


## Straight up through a hole at x, and only then aside to where the floor is.
func over(x: float, to: float) -> void:
	var y := she.position.y
	var end := time + 5.0
	var again := true
	Input.action_press(&"jump")
	await until(func() -> bool: return not she.is_on_floor(), 0.5)
	while not she.is_on_floor() and time < end:
		_go_to(x if she.position.y > y - 255.0 else to)
		if again and she.velocity.y > -60.0: again = false; Input.action_release(&"jump"); await frames(2); Input.action_press(&"jump")
		await frames(1)
	still()
	await frames(8)


func stands(x: float, y: float) -> bool: return absf(she.position.y - y) < 14.0 and absf(she.position.x - x) < 130.0


func _tower() -> void:
	var t: Node = game.tower
	await run(4300)
	await check(she.position.x > 4250.0, "through the doorway of the tower")
	await run(4700)
	await hop(4690, true)
	await check(she.position.y > 680.0, "now nothing leads up in it")
	await run(4250)
	await rested()
	await remember()
	await hop(4240); await hop(4440); await hop(4665)
	await check(stands(4665, 268), "up the steps of then")
	await hop(4640, true)
	if she.position.y > 40.0: await hop(4560, true)
	await run(4540, [], 2.0)
	await check(she.position.y < 30.0 and she.position.x < 4610.0, "the first floor")
	await remember(false)
	await rested()
	await run(4240)
	await hop(4240, true)
	await check(she.position.y > 10.0, "now the stone in the wall is too high")
	await remember()
	await hop(4235); await hop(4440); await hop(4225)
	await check(stands(4225, -500), "half the way then, to a stone that stands in both times")
	await remember(false)
	await frames(20)
	await check(stands(4225, -500), "it holds her now too")
	await rested()
	await run(4285, [], 1.0)
	await hop(4600, true)
	await check(stands(4612, -620), "the other half now, on a root")
	await remember()
	await check(she.position.y > -700.0, "(then there was no root: she falls, or stays)") if false else null
	await remember(false)
	if not stands(4612, -620): print("     the root is gone in a memory, as it should"); await _second_again()
	await over(4590.0, 4440.0)
	await run(4470, [], 2.0)
	await check(she.position.y < -850.0, "through the hole the years have made: the second floor")
	await rested()
	await run(4250)
	await frames(30)
	await check(t.hoist.position.y > -870.0, "now the hoist hangs still")
	await remember()
	await until(func() -> bool: return t.hoist.position.y < -1220.0, 6.0)
	await check(she.position.y < -1210.0, "then somebody pulls her up")
	await hop(4690, true)
	await check(she.position.x < 4400.0, "but a wall stands beside it then")
	await until(func() -> bool: return t.hoist.position.y < -1200.0 and she.is_on_floor(), 4.0)
	await remember(false)
	await frames(40)
	await check(stands(4250, t.hoist.position.y) and t.hoist.position.y < -1150.0, "now it hangs where she let it go")
	await run(4330, [], 1.0)
	await hop(4640, true)
	await check(stands(4650, -1372), "and the wall is gone")
	await over(4650.0, 4500.0)
	await until(func() -> bool: return game.busy or she.position.y < -1630.0, 3.0)
	await check(she.position.y < -1560.0, "out on the top")
	await frames(170)
	await check(not t.seen and game.past < 0.01 and t._up > 0.9 and game._own_hint() == &"remember", "first she sees what is left of it")
	await remember()
	await until(func() -> bool: return t.seen, 3.0)
	await frames(400)
	await check(Sound._song.playing and Sound._song.stream.resource_path.ends_with("tower_then.ogg") and Sound._tap[&"Song"].volume_db > -3.0, "and its music is heard")
	await check(game.past > 0.99 and game.busy and t._life > 0.9 and t._up > 0.9, "all of it is there again, and everybody in it")
	await until(func() -> bool: return not game.busy, 30.0)
	await check(game.past < 0.01 and t.seen, "and gone")
	await rested()
	await remember()
	await run(4185)
	await hop(4185)
	await hop(4185, true)
	await check(game.gathered.has("Feathers/Feather4"), "the feather over the mast")
	await remember(false)
	await run(4520)
	await hop(4820, true)
	Input.action_press(&"move_right")
	await until(func() -> bool: return she.position.x > 4930.0, 4.0)
	while not she.is_on_floor(): _go_to(4985.0); await frames(1)
	still()
	await frames(20)
	await check(she.position.x > 4880.0 and she.position.y < 1200.0, "down on the other side")


## The tower, by somebody who does everything else.
func _tower_odd() -> void:
	game._learn_quietly()
	game.light_index = 2
	var t: Node = game.tower
	she.place(Vector2(4700, 690))
	await frames(30)
	Input.action_press(&"move_right")
	await hop(4990, true); await hop(4990, true)
	await check(she.position.x < 4785.0, "nobody gets past it along the ground")
	# then the way through the second ceiling is shut
	she.place(Vector2(4225, -504)); await rested(); await remember()
	await hop(4580, true)
	await check(she.position.y > -840.0, "then the ceiling is whole: no way through in a memory")
	await remember(false)
	# the hoist let go half-way: it hangs there, and comes down again in the next memory
	she.place(Vector2(4250, -865)); await rested(); await remember()
	await until(func() -> bool: return t.hoist.position.y < -1000.0, 4.0)
	await remember(false); await frames(60)
	var at: float = t.hoist.position.y
	await frames(60)
	await check(absf(t.hoist.position.y - at) < 1.0 and absf(she.position.y - at) < 6.0, "let go half-way: it hangs at %d with her on it" % at)
	await run(4450, [], 2.0); await rested(); await remember()
	await until(func() -> bool: return t.hoist.position.y > -865.0, 4.0)
	await check(t.hoist.position.y > -865.0, "she is off it: then it comes down again for her")
	await remember(false)
	# on top without remembering: it comes by itself when she goes on
	she.place(Vector2(4300, -1650)); await frames(60)
	await check(not t.seen, "she may look first")
	await hop(4820, true)
	await until(func() -> bool: return t.seen, 2.0)
	await check(t.seen and game.remembering, "and nobody leaves without having seen it")
	await until(func() -> bool: return not game.busy, 30.0)
	await check(game.past < 0.01 and game.held_breath > 0.5 and not game.holds_on, "afterwards her breath is her own again")
	await check(game._back_at().y < -1600.0 and game._state().tower, "who falls now wakes up there")
	game.light_index = 3
	await check(game._back_at().y > 300.0, "and later at the next light")
	game.light_index = 4
	game._restore({tended = true})
	await check(t.seen, "a save from before there was a tower is past it")
	print("towerodd ok")


func _second_again() -> void:
	await until(func() -> bool: return she.is_on_floor(), 4.0)
	await rested()
	await run(4240)
	await remember()
	await hop(4235); await hop(4440); await hop(4225)
	await remember(false)
	await run(4285, [], 1.0)
	await hop(4600, true)


func _up(x: float, y: float) -> void:
	for i in 4:
		if she.is_on_floor() and she.position.y < y + 12.0 and absf(she.position.x - x) < 190.0: return
		await leap(she.position.x + 6.0 if x > she.position.x else -1e6, x, true)
		await frames(10)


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


func _run_for_it() -> void:
	var end := time + 30.0
	Input.action_press(&"move_right")
	while game.light_index < 10 and time < end and not game.busy:
		var x := she.position.x
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 20 == 0: print("trace %d,%d v%d fade %d past %.1f breath %.2f light %d held %s" % [x, she.position.y, she.velocity.x, game.fade.x, game.past, game.held_breath, game.light_index, she.held])
		if x > 23070.0 and x < 23220.0 and not game.remembering: await tap(&"bloom", 4)
		if x > 25210.0 and x < 25370.0 and game.remembering: await tap(&"bloom", 4)
		if x > 26230.0 and x < 26280.0 and she.is_on_floor(): Input.action_press(&"jump"); await frames(26); Input.action_release(&"jump"); await frames(3); Input.action_press(&"jump"); await frames(24); Input.action_release(&"jump")
		await frames(1)
	still()
	await settle()


## Starts a later part directly, for looking at one thing.
func _from(part: String) -> void:
	game._learn_quietly()
	var at := {"tower": [2, 3900.0, 690.0], "tank": [2, 5500.0, 1170.0], "tree": [3, 6120.0, 410.0], "slabs": [4, 8000.0, -250.0], "watcher": [4, 11130.0, 230.0], "lamps": [6, 15180.0, 240.0], "stone": [8, 20300.0, 240.0], "chase": [9, 22600.0, 230.0]}[part] as Array
	game.light_index = at[0]
	if part not in ["tower", "tank", "tree"]: game.tended = true
	if part in ["stone", "chase"]: game.broken = true
	if part == "chase": game.door_open = true; game._settle()
	she.place(Vector2(at[1], at[2]))
	game.settle_camera()
	await frames(40)
