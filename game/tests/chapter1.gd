extends Node
## Plays Chapter 1 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void: time += delta


func _ready() -> void:
	game = (load("res://scenes/chapter1.tscn") as PackedScene).instantiate()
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


func _play() -> void:
	await frames(50)
	await run(2330)
	await check(she.position.y < 1345, "crossed the log")
	await check(game.light_index == 0, "first light woke")
	await run(3200, [2380, 2790])
	await check(she.position.y < 1070, "climbed the stone steps")
	await run(4850)
	await check(she.position.y > 1050, "reached the wall")
	await climb()
	await check(she.position.y < 575 and she.is_on_floor(), "climbed the vine onto the high ground")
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
	# whatever happened up there, falling must cost only height
	she.place(Vector2(6400, 1200))
	await frames(40)
	await run(7140)
	await check(she.position.y > 1200, "is in the hollow below the boughs")
	await climb()
	await check(she.position.y < 660 and she.is_on_floor(), "climbed out of the hollow")
	await run(7430)
	await check(game.light_index == 2, "third light woke")
	await run(7850, [7660])
	await run(7900)
	await check(game.count("Feathers") == 2, "took the second feather")
	await run(8560, [], 6)
	await run(8700)
	await frames(200)
	await check(absf(she.position.x - 7420) < 30, "fell into the chasm and woke at the light")
	await run(8300)
	await touch()
	await check(game.bridge_grown, "the pattern grew a bridge")
	await run(9400)
	await check(she.position.y < 860 and game.light_index == 3, "crossed the bridge")
	await run(10268)
	await climb()
	await check(she.position.y < 600 and she.is_on_floor(), "climbed to the first lamp")
	await run(10540)
	await touch()
	await check(game.awake[&"First"] and not game.gate_open, "first lamp woke, gate still closed")
	await run(10960, [], 9)
	await check(game.get_node(^"Stone").position.x > 11000.0 or she.position.x > 10700.0, "met the stone")
	if game.get_node(^"Stone").position.x < 11020.0:            # dropped down beyond it: hop back over, then push
		var stone: float = game.get_node(^"Stone").position.x
		await run(stone - 160.0, [stone + 170.0])
		await run(10965, [], 9)
	await check(game.get_node(^"Stone").position.x > 11015.0, "pushed the stone to the wall")
	await run(10800)
	await run(11010, [10880])
	await check(she.position.y < 1000, "stands on the stone")
	await run(11180, [11012])
	await check(she.position.y < 790, "climbed the ledge")
	await run(11240)
	await check(game.light_index == 4, "fifth light woke")
	await run(11760, [], 3)
	await check(she.position.x < 11740, "the gate holds")
	await run(11440)
	await touch()
	await check(game.gate_open, "both lamps opened the gate")
	await run(12420, [11960])
	await check(she.position.y < 745, "first bough over the great chasm")
	await run(12900, [12455])
	await check(she.position.y < 660, "second bough")
	await run(12800)
	await run(12660, [12780])
	await run(12520)
	await check(game.count("Feathers") == 3, "took the third feather")
	await run(12900)
	await run(13480, [13085])
	await check(she.position.y < 580 and game.light_index == 5, "last light woke")
	await run(15600)
	await touch()
	await check(game.finished, "touched the Mahua")
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()
