extends Node
## Plays Chapter 1 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn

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
	get_tree().root.size = Vector2i(1280, 720)
	game = (load("res://scenes/chapter1.tscn") as PackedScene).instantiate()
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


## The whole chase. slow: seconds wasted, standing still at its hardest places, as a person might.
func chase(slow: float) -> void:
	Input.action_press(&"move_right")
	var end := time + 40.0
	var waits: Array = [10080.0, 11700.0, 13100.0] if slow > 0.0 else []
	var jumps: Array = [[10125.0, 10800.0], [11735.0, 11960.0], [12215.0, 12450.0], [12700.0, 12910.0], [13085.0, 13170.0], [13970.0, 14960.0]]
	while time < end and not game.busy and game.light_index < 4:
		var x := she.position.x
		if not waits.is_empty() and x > waits[0]:
			waits.pop_front()
			Input.action_release(&"move_right")
			await frames(int(slow * 60.0 / 3.0))
			Input.action_press(&"move_right")
		if not jumps.is_empty() and x > jumps[0][0] and she.is_on_floor():
			Input.action_press(&"jump")
			while she.position.x < jumps[0][1] and time < end and not game.busy: await frames(1)
			Input.action_release(&"jump")
			jumps.pop_front()
		nearest = minf(nearest, she.position.x - game.fade.x) if game.fade.running else nearest
		await frames(1)
	Input.action_release(&"move_right")
	Input.action_release(&"jump")
	await frames(60)


var nearest := 1e6


## Into the breath that rises at x, up with it until she is above y, and then off it to to.
func rise(x: float, y: float, to: float) -> void:
	var end := time + 14.0
	if she.is_on_floor(): await run(x)
	Input.action_press(&"jump")
	while she.position.y > y and time < end:
		var gap := x - she.position.x
		Input.action_release(&"move_left"); Input.action_release(&"move_right")
		if absf(gap) > 16.0: Input.action_press(&"move_right" if gap > 0.0 else &"move_left")
		await frames(1)
	var way := &"move_right" if to > she.position.x else &"move_left"
	Input.action_release(&"move_left"); Input.action_release(&"move_right")
	Input.action_press(way)
	while absf(she.position.x - to) > 14.0 and time < end: await frames(1)
	Input.action_release(way)
	Input.action_release(&"jump")
	await frames(40)


## The breathing hollow. Two boulders, three mouths, and no order in which she could shut herself in.
func hollow(other: bool) -> void:
	var low: PushStone = game.get_node(^"StoneLow")
	var high: PushStone = game.get_node(^"StoneHigh")
	she.place(Vector2(6680, 480))
	await frames(20)
	await run(6945, [6715])
	await check(she.position.y < 530.0, "over the boulder on the bough")
	await glide(6990, 7185, 6.0)
	await frames(90)
	await check(she.position.y > 1000.0, "the crest is out of reach: she comes down into the hollow")
	await check(game.blowing() == 0, "the first mouth breathes")
	await run(5880, [6200])
	await rise(5650, 500.0, 5490)
	await check(she.position.y < 590.0, "its breath lifts her out again")
	if other: await _push_high(high)
	else: await _push_low(low)
	if other:
		await check(game.plugged[1] and game.blowing() == 0, "the other way round: the second mouth is shut, the first still breathes")
		await _push_low(low)
	else:
		await check(game.plugged[0] and game.blowing() == 1, "shut, and the breath goes to the second mouth")
		await frames(120)
		await rise(6530, 440.0, 6680)
		await check(she.position.y < 510.0, "it lifts her onto the bough with the boulder")
		await _push_high(high)
	await check(game.plugged == [true, true, false] and game.blowing() == 2, "both shut: the last mouth breathes")
	await frames(90)
	if she.position.y < 700.0: await run(7010)
	else: await run(7010, [6400])
	await rise(7100, 60.0, 7290)
	await frames(60)
	await check(she.position.y < 130.0 and she.is_on_floor(), "and lifts her onto the crest")
	await run(7400)
	await check(game.light_index == 2, "third light woke")
	await frames(120)
	print("        the eye is at %d" % game.camera.position.y)
	await check(game.get_node(^"ViewFar").modulate.a > 0.9 and game.get_node(^"Near").modulate.a < 0.1, "from there she sees the Mahua, far away")


func _push_low(stone: PushStone) -> void:
	if she.position.y < 1000.0:
		she.place(Vector2(5700, 1190))
		await frames(20)
	await run(6250, [5960])
	await run(5700, [], 9.0)
	await frames(60)


func _push_high(stone: PushStone) -> void:
	if she.position.x < 6500.0:
		await run(6220, [5530])
		await run(6700, [6300])
	await run(6945, [stone.position.x - 130.0])
	Input.action_press(&"move_left")
	var end := time + 9.0
	while stone.position.y < 480.0 and time < end: await frames(1)
	Input.action_release(&"move_left")
	await frames(110)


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


const Song := preload("res://src/song.gd")


## The three sleeping songs, by hand.
func songs() -> void:
	game._restore_scarf()
	for which: int in 3:
		if "--only=chasm" in OS.get_cmdline_user_args() and which != 2: continue
		var song: Song = game.songs[which]
		game.light_index = [0, 1, 5][which]
		if which == 2: game._restore_gate()
		she.place(song.position + Vector2(-100 if which < 2 else -130, -12))
		game.settle_camera()
		await frames(20)
		var from := time
		match which:
			0:
				await run(3080, [2790])
				await glide(3150, 3950)
			1:
				await run(6760, [6300])
				await run(6450, [6700])
				await run(6290)
			2:
				await run(18420, [17960])
				await run(18900, [18455])
				await run(18800)
				await run(18660, [18780])
				await run(18530)
				await run(18900)
				await run(19480, [19085])
		await frames(10)
		await check(song.done, "song %s: %d of %d seeds, %.1f s left" % [song.key, song._taken, song.seeds.size(), song._left])
		await frames(60)
	await frames(440 if "--only=chasm" in OS.get_cmdline_user_args() else 200)
	print("songs ok")


func _play() -> void:
	if "--songs" in OS.get_cmdline_user_args():
		await frames(30)
		await songs()
		get_tree().quit()
		return
	if "--hollow" in OS.get_cmdline_user_args():                 # only the breathing hollow, for looking at it
		game._restore_scarf()
		game.light_index = 1
		await frames(30)
		await hollow("--other" in OS.get_cmdline_user_args())
		await frames(200)
		get_tree().quit()
		return
	await frames(50)
	await run(2120)
	await check(she.position.y < 1345, "crossed the log")
	await run(2210)
	await touch()
	await check(she.scarf_awake, "the stone woke her scarf")
	await run(2420)
	await check(game.light_index == 0, "first light woke")
	await run(3080, [2430, 2790])
	await check(she.position.y < 1070, "climbed the stone steps")
	await glide(3150, 3950)
	await check(she.position.y < 1060, "glided over the gully")
	she.place(Vector2(3400, 1390))
	await run(3960)
	await check(she.position.y < 1060, "a mushroom threw her out of the gully")
	await run(4960)
	await check(she.position.y < 575, "a mushroom threw her onto the high ground")
	await run(5130)
	await check(game.light_index == 1, "second light woke")
	await run(6220, [5530])
	await check(she.position.y < 590, "landed on the first bough")
	await run(6760, [6300])
	await check(she.position.y < 510, "landed on the second bough")
	await run(6450, [6700])
	await check(she.position.y < 350, "found the hidden bough")
	await run(6300)
	await check(game.count("Feathers") == 1, "took its feather")
	await hollow("--other" in OS.get_cmdline_user_args())
	await run(7560)
	await run(7850, [7630])
	await run(7900)
	await check(game.count("Feathers") == 2, "took the second feather")
	await run(8500)
	await glide(8600, 9300)
	await frames(200)
	await check(absf(she.position.x - 7335) < 30, "could not glide past the chasm, woke at the light")
	await run(8300)
	await touch()
	await check(game.bridge_grown, "the pattern grew a bridge")
	await run(9440)
	await check(she.position.y < 660 and game.light_index == 3, "crossed the bridge")
	await run(9630)
	await frames(30)
	await check(game.fade.running, "the Fade came")
	await frames(420)
	await check(not game.fade.running and absf(she.position.x - 9410) < 30, "stood still, was caught, woke at the light")
	await chase(0.0)
	await check(game.light_index == 4 and not game.fade.running, "outran the Fade")
	print("        closest it came: %d px" % nearest)
	game.light_index = 3
	she.place(Vector2(9420, 636))
	game.fade.reset()
	nearest = 1e6
	await chase(1.8)
	await check(game.light_index == 4, "outran it again after 1.8 s of hesitating")
	print("        closest it came: %d px" % nearest)
	await run(16268)
	await climb()
	await check(she.position.y < 600 and she.is_on_floor(), "climbed to the first lamp")
	await run(16540)
	await touch()
	await check(game.awake[&"First"] and not game.gate_open, "first lamp woke, gate still closed")
	await run(16960, [], 9)
	await check(game.get_node(^"Stone").position.x > 17000.0 or she.position.x > 16700.0, "met the stone")
	if game.get_node(^"Stone").position.x < 17020.0:            # dropped down beyond it: hop back over, then push
		var stone: float = game.get_node(^"Stone").position.x
		await run(stone - 160.0, [stone + 170.0])
		await run(16965, [], 9)
	await check(game.get_node(^"Stone").position.x > 17015.0, "pushed the stone to the wall")
	await run(16800)
	await run(17010, [16880])
	await check(she.position.y < 1000, "stands on the stone")
	await run(17180, [17012])
	await check(she.position.y < 790, "climbed the ledge")
	await run(17240)
	await check(game.light_index == 5, "sixth light woke")
	await run(17760, [], 3)
	await check(she.position.x < 17740, "the gate holds")
	await run(17440)
	await touch()
	await check(game.gate_open, "both lamps opened the gate")
	await run(18420, [17960])
	await check(she.position.y < 745, "first bough over the great chasm")
	await run(18900, [18455])
	await check(she.position.y < 660, "second bough")
	await run(18800)
	await run(18660, [18780])
	await run(18520)
	await check(game.count("Feathers") == 3, "took the third feather")
	await run(18900)
	await run(19480, [19085])
	await check(she.position.y < 580 and game.light_index == 6, "last light woke")
	await run(21600)
	await touch()
	await check(game.finished, "touched the Mahua")
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()
