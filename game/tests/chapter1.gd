extends Node
## Plays Chapter 1 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter1.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void:
	time += delta
	if "--listen" in OS.get_cmdline_user_args(): _listen()


## For a look at the whole mix (art/studio/mix_audit.py): what sounds, twice a second.
var _heard_so_far := 0
func _listen() -> void:
	if game == null or she == null or Engine.get_physics_frames() % 30 != 0: return
	var s: Node = get_node(^"/root/Sound")
	var new: Array = game._wood.heard.slice(_heard_so_far)
	_heard_so_far = game._wood.heard.size()
	var beds := []
	for b: StringName in s._loud: if s._loud[b] > 0.01: beds.append("%s=%.2f" % [b, s._loud[b]])
	print("listen|%.1f|%d|%s|%.2f|%s|%s|%s|%.2f" % [time, she.position.x, s.scoring(), maxf(s._score[0].loud, s._score[1].loud) * s._part, ",".join(new), ",".join(beds), "fade" if game.fade.running else ("busy" if game.busy else ""), game.place.life])


func _ready() -> void:
	# the same luck every time, so a failure can be looked at again; -- --luck=5 tries another
	var luck := 1
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--luck="): luck = arg.get_slice("=", 1).to_int()
	seed(luck)
	get_tree().root.size = Vector2i(1280, 720)
	game = (load("res://scenes/chapter1.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--listen" in OS.get_cmdline_user_args(): game.visible = false; get_window().content_scale_size = Vector2i(1920, 1080)          # only the ear: much faster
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
func chase(slow: float, until_x := 1e9) -> void:
	Input.action_press(&"move_right")
	var end := time + 70.0
	var waits: Array = [10080.0, 11700.0, 13100.0, 16700.0] if slow > 0.0 else []
	var jumps: Array = [[10125.0, 10800.0], [11735.0, 11960.0], [12215.0, 12450.0], [12700.0, 12910.0], [13085.0, 13170.0], [13970.0, 14700.0], [14880.0, 15160.0], [15360.0, 15660.0], [15840.0, 16480.0], [16880.0, 17190.0], [17380.0, 17660.0], [17850.0, 18150.0], [18400.0, 22128.0]]
	while not jumps.is_empty() and float(jumps[0][0]) < she.position.x: jumps.pop_front()          # from the bough half way
	while not waits.is_empty() and float(waits[0]) < she.position.x: waits.pop_front()
	while time < end and not game.busy and game.light_index < 4 and she.position.x < until_x:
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
		if "--trace" in OS.get_cmdline_user_args() and Engine.get_physics_frames() % 15 == 0 and she.position.x > 13900.0: print("trace %.1f (%d,%d) fade %d behind, flood %d glide %s floor %s" % [time, she.position.x, she.position.y, she.position.x - game.fade.x, 9999 if game.fade.flood == INF else int(game.fade.flood), she.gliding, she.is_on_floor()])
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


## The hidden place. Nobody gets in alone: not without her scarf, not after a fright. With the deer, over the hollow by air.
func west() -> void:
	if "--watch" in OS.get_cmdline_user_args():                 # only the way in, for a film
		await _watch()
		return
	await frames(40)
	var s: Node = get_node(^"/root/Sound")
	var bold := "--bold" in OS.get_cmdline_user_args()
	print("        west %d, eye %d, half %d" % [game.west, game.camera.position.x, get_viewport().get_visible_rect().size.x * 0.5 / game.camera.zoom.x])
	await check(game.west == 0.0 and game.camera.position.x > 400.0, "at the start the picture ends at the leaves")
	await run(-900, [298, 260, 250], 5.0)
	await check(not game.led and game.west == 0.0 and she.position.x > 0.0, "alone she does not get through them, nor over them")
	await run(2230)
	await touch()
	await check(she.scarf_awake and game._shy != null, "the scarf wakes, and a deer comes")
	await frames(240)
	await check(absf(game._shy.position.x - 1700.0) < 40.0 and game._shy.state == &"wait", "it stands and looks at her")
	await check(s._loud[&"deer_near"] > 0.12, "the music near it has begun (%.2f)" % s._loud[&"deer_near"])
	if bold: await _scare(s)
	await soft(1900)
	await frames(60)
	if not bold:
		print("        near it, softly: %.2f" % s._loud[&"deer_near"])
		await check(s._loud[&"deer_near"] > 0.2 and game._shy.gentle and game._shy.position.x < 1500.0, "softly: it goes on ahead, and the music stays")
	var end := time + 70.0
	while is_instance_valid(game._shy) and not game.led and time < end:             # as a person would: run while it is far, go softly when it is near
		var gap: float = she.position.x - game._shy.position.x
		if gap > 760.0: await run(she.position.x - 120.0, [], 1.0)
		elif gap > 440.0: await soft(she.position.x - 40.0, 1.0)
		else: await frames(10)
	await check(game.led and game._shy.gentle, "it goes through the leaves, and they open for her")
	await run(-330)
	await frames(40)
	await check(game._shy.position.x < -400.0 and game._shy.position.x > -780.0 and game._shy.state == &"wait", "it waits at the edge of the hollow")
	await run(-500)
	end = time + 8.0
	while game._shy.state != &"home" and time < end: await frames(5)
	await check(game._shy.state == &"home" and game._shy.position.x < -2700.0, "one bound, and it is over there, with the others")
	# every way across that is not the breath
	await run(-2215, [-930], 9.0)
	await check(she.position.y > 1500.0, "from the stone, jumping: she lands in the hollow")
	await run(-2215, [-2150], 3.0)
	await frames(60)
	await check(she.position.y > 1500.0, "the far bank is too high")
	await run(-1230, [], 6.0)
	if not game._freed: await run(-925, [-1230], 5.0)
	await run(-1200, [], 6.0)
	await check(game._freed, "the stone is off the mouth: it breathes")
	var stone: float = game.get_node(^"StoneWest").position.x
	if absf(she.position.x - WEST_AIR) > 30.0: await run(WEST_AIR, [she.position.x] if stone > she.position.x and stone < WEST_AIR else [])
	await rise(WEST_AIR, 860.0, -2400)
	await check(she.position.y < 1245.0 and she.is_on_floor() and she.position.x < -2240.0, "its breath lifts her, and she glides to the far bank")
	await run(-3200)
	await check(game.near_wall and not game.old_wall, "there is something on the wall")
	print("        air %.2f, morning %.2f, jars %.2f, thrush %.2f, deer %.2f" % [s._loud[&"air_hidden"], s._loud[&"wood_air"], game._jars.loud, game._thrush.loud, s._loud[&"deer_near"]])
	await check(s._loud[&"air_hidden"] > 0.5 and s._loud[&"wood_air"] < 0.1 and s._places.any(func(p: Dictionary) -> bool: return is_same(p.thing, game._thrush)), "another air behind the leaves, and one bird in it")
	await touch()
	await frames(200)
	await check(game.old_wall and game.page._card != null and not she.held and not game.busy, "it wakes under her hand; a card, and she is free to go")
	await run(-3900)
	await frames(30)
	await check(game.page._card == null, "she walks on, and the card goes")
	await run(-4130)
	await check(game.count("Feathers") == 1, "a feather in the last corner")
	await run(-4700, [], 3.0)
	await check(she.position.x > -4560.0 and she.is_on_floor(), "and there the wood ends")
	await run(700, [-1320], 24.0)
	await frames(90)
	await check(she.position.x > 600.0 and game.west > -900.0, "and back out again")
	await frames(120)
	await check(s._loud[&"wood_air"] > 0.4 and game._thrush.loud < 0.1, "into the morning she knows (%.2f, %.2f)" % [s._loud[&"wood_air"], game._thrush.loud])


## She runs at it. It is gone, she cannot follow, and the leaves are shut. Then it comes again.
func _scare(s: Node) -> void:
	await run(1300)
	await check(game._shy.scares == 1 and not game._shy.gentle, "she runs at it, and it bolts")
	var widest := 0.0
	Input.action_press(&"move_left")
	while she.position.x > 260.0 and game._shy.state != &"out":
		if game._shy.state == &"bolt": widest = maxf(widest, she.position.x - game._shy.position.x)
		await frames(1)
	await frames(60)
	Input.action_release(&"move_left")
	await check(widest > 700.0 and game._shy.state == &"away" and not game._shy.visible, "she runs after it, and it only gets farther: %d px" % widest)
	await check(not game.led and she.position.x > 0.0, "and the leaves are shut")
	await check(s._loud[&"deer_near"] < 0.05, "and the music is gone (%.2f)" % s._loud[&"deer_near"])
	await frames(420)
	await check(game._shy.hint == &"room" and game._shy.state == &"away", "while she stands at the leaves it does not come")
	await run(1000)
	var end := time + 25.0
	while game._shy.state != &"wait" and time < end: await frames(5)
	await check(game._shy.state == &"wait" and game._shy.gentle and she.position.x - game._shy.position.x > 500.0, "she leaves it room, and it looks out again")


func _watch() -> void:
	game._restore_scarf()
	she.place(Vector2(420, 1340))
	await run(200, [], 1.6)
	await frames(20)
	await run(860)
	while not is_instance_valid(game._shy) or game._shy.state != &"wait": await frames(5)
	await check(game._shy.position.x < 400.0 and not game.led, "a journey taken up again: the deer looks out of the leaves by itself")
	await soft(660, 3.0)
	while not game.led: await frames(5)
	await check(game._state().led, "the open leaves are remembered")
	await run(-500)
	while game._shy.state != &"home": await frames(5)
	await frames(30)


## Softly, as with the walking button held.
func soft(to: float, seconds := 12.0) -> void:
	Input.action_press(&"walk")
	await run(to, [], seconds)
	Input.action_release(&"walk")


const WEST_AIR := -1050.0


## The breathing hollow. Two boulders, three mouths, and no order in which she could shut herself in.
func hollow(other: bool) -> void:
	var low: PushStone = game.get_node(^"StoneLow")
	var high: PushStone = game.get_node(^"StoneHigh")
	she.place(Vector2(6680, 480))
	await frames(20)
	await run(6930, [6650])
	await check(she.position.y < 530.0, "over the boulder on the bough")
	await glide(6990, 7185, 6.0)
	await frames(90)
	await check(she.position.y < 660.0 and she.position.x < 7240.0, "roots close the way to the grove")
	await run(7120)
	await frames(90)
	await check(she.position.y > 1000.0, "and she comes down into the hollow")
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
	await rise(7100, 560.0, 7215)
	await frames(60)
	await check(she.position.y < 660.0 and she.is_on_floor(), "and lifts her to the edge of the grove")
	await run(7430)
	await check(game.light_index == 2, "the roots have given way; third light woke")


## Both boulders, pushed whichever way, one or the other first: two mouths are shut, the third breathes, she gets out, and the way is open.
func hollow_any(first: String, low_way: float, high_way: float) -> void:
	var low: PushStone = game.get_node(^"StoneLow")
	var high: PushStone = game.get_node(^"StoneHigh")
	for k in 2:
		var it := first if k == 0 else ("high" if first == "low" else "low")
		var s := low if it == "low" else high
		var way := low_way if it == "low" else high_way
		for turn in 3:                                               # against a mouth that is full it goes no further: then the other way
			if s.stuck: break
			she.place(s.position + Vector2(-way * 125.0, 40.0 if s.position.y < 700.0 else 50.0))
			await frames(14)
			Input.action_press(&"move_right" if way > 0.0 else &"move_left")
			var end := time + 8.0
			var still := 0
			var was := s.position.x
			while not s.stuck and time < end and still < 50:
				_hands(way)
				await frames(1)
				still = still + 1 if absf(s.position.x - was) < 0.2 and s.is_on_floor() else 0
				was = s.position.x
				if s == high and s.position.y > 560.0 and she.position.y < 700.0: Input.action_release(&"move_right"); Input.action_release(&"move_left")
			Input.action_release(&"move_right")
			Input.action_release(&"move_left")
			Input.action_release(&"grip")
			await frames(50)
			if not s.stuck: way = 1.0 if s.position.x > 6530.0 else -1.0
		await check(s.stuck, "%s boulder, pushed to the %s, lies in a mouth %s" % [it, "right" if (low_way if it == "low" else high_way) > 0.0 else "left", game.plugged])
		await check((game.get_node(^"HollowGateBody/Shape") as CollisionShape2D).disabled == (k == 1), "the roots %s" % ("are open" if k == 1 else "still close the way"))
	var now: int = game.blowing()
	await check(game.plugged.count(true) == 2 and now >= 0, "the breath leaves by the third mouth: %d" % (now + 1))
	await frames(60)
	she.place(Vector2(game.MOUTHS[now], 1180.0))
	await frames(10)
	await rise(game.MOUTHS[now], [500.0, 440.0, 560.0][now], [5490.0, 6680.0, 7215.0][now])
	await check(she.position.y < 700.0, "it lifts her out (%d, %d)" % [she.position.x, she.position.y])
	if now == 0:
		await check(she.is_on_floor(), "to the boughs she came by")
		await run(6220, [5530])
		await run(6700, [6300])
	if now < 2: await glide(7030, 7235, 6.0)
	await run(7430)
	await check(game.light_index == 2, "and she walks on, through the roots")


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
	await run(6930, [stone.position.x - 135.0])
	Input.action_press(&"move_left")
	var end := time + 9.0
	while stone.position.y < 480.0 and time < end: _hands(-1.0); await frames(1)
	Input.action_release(&"move_left")
	Input.action_release(&"grip")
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
				await rise(2790, 690.0, 3060)
				await glide(3120, 3950)
			1:
				await run(6675, [6300])
				await run(6450, [6690])
				await run(6290)
			2:
				await run(25588, [25128])
				await run(26068, [25623])
				await run(25968)
				await run(25828, [25948])
				await run(25698)
				await run(26068)
				await run(26648, [26253])
		await frames(10)
		await check(song.done, "song %s: %d of %d seeds, %.1f s left" % [song.key, song._taken, song.seeds.size(), song._left])
		await frames(60)
	await frames(440 if "--only=chasm" in OS.get_cmdline_user_args() else 200)
	print("songs ok")


func _stroll() -> void:
	await frames(40)
	for to: float in [620.0, 1100.0, 1640.0, 2050.0]:
		await run(to)
		await frames(240)
	game._restore_scarf()
	game.led = true
	she.place(Vector2(5150, 560))
	for to: float in [5400.0, 5000.0, 5450.0, 5100.0]:
		await run(to)
		await frames(330)
	she.place(Vector2(7420, game.on_land(7420) - 6.0))
	for to: float in [7700.0, 8050.0, 8250.0]:
		await run(to)
		await frames(300)
	await frames(1300)
	var h: Array = game._wood.heard
	await check(h.size() >= 5, "the wood is alive: %d calls" % h.size())
	var twice := 0
	for i in h.size() - 1: twice += int(h[i] == h[i + 1])
	await check(twice == 0, "nobody speaks twice running")


func _to_the_tree() -> void:
	var s: Node = get_node(^"/root/Sound")
	game._argument("--woken")
	game.light_index = 6
	she.place(Vector2(26750, 560))
	game.settle_camera()
	await frames(60)
	game._creature("deer")                                          # she has just waked a being of light: its song must not come along
	await run(27500)
	await frames(60)
	await run(28150)
	await frames(150)
	await check(game._wood.tree_near > 0.95 and s._loud[&"spirit"] < 0.1 and s.scoring() == &"", "she stands before the Mahua, and there is nothing")
	print("        air %.2f, hum %.2f" % [s._loud[&"air_pale"], s._loud[&"tree_low"]])
	await frames(900)
	await check(s.scoring() == &"score_tree" and s._part > 0.9, "then its music, once")
	await run(28800)
	await frames(500)
	await touch()
	var end := time + 30.0
	while s.scoring() != &"score_petal" and time < end: await frames(5)
	await frames(60)
	await check(s.scoring() == &"score_petal" and s._part > 0.8 and s._loud[&"spirit"] < 0.05, "the petal: its phrase, and nothing else")
	await frames(700)


func _play() -> void:
	if "--songs" in OS.get_cmdline_user_args():
		await frames(30)
		await songs()
		get_tree().quit()
		return
	if "--chaseonly" in OS.get_cmdline_user_args():              # only the chase
		game._restore_scarf()
		game._restore_bridge()
		game.light_index = 3
		she.place(Vector2(9420, 636))
		await frames(30)
		var from := time
		await chase(1.8 if "--slow" in OS.get_cmdline_user_args() else 0.0)
		await check(game.light_index == 4 and not game.fade.running, "outran the Fade in %d s, %d px at the closest" % [time - from, nearest])
		await frames(120)
		get_tree().quit()
		return
	if "--hidden" in OS.get_cmdline_user_args():                   # the hidden place
		await west()
		await frames(150)
		get_tree().quit()
		return
	if "--stroll" in OS.get_cmdline_user_args(): await _stroll(); get_tree().quit(); return          # somebody who looks about, for the ear
	if "--tree" in OS.get_cmdline_user_args(): await _to_the_tree(); get_tree().quit(); return
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--ways="): continue             # --ways=low,-1,1: which boulder first, and which way the low and the high one are pushed
		var q := arg.get_slice("=", 1).split(",")
		game._restore_scarf()
		game.light_index = 1
		await frames(30)
		await hollow_any(q[0], q[1].to_float(), q[2].to_float())
		print("chapter ok   the hollow, %s" % arg)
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
	await run(2900, [2430], 7.0)                                 # past the stone: the first wall lets nobody by without the scarf
	for k in 3: Input.action_press(&"jump"); Input.action_press(&"move_right"); await frames(40); Input.action_release(&"jump"); await frames(30)
	Input.action_release(&"move_right"); await frames(150)
	await check(she.position.x < 2916.0 and she.position.y > 1200.0 and game.page.hint == &"go_back", "without the scarf the first wall holds, and she is told of the stone")
	await run(2240)
	await touch()
	await check(she.scarf_awake, "the stone woke her scarf")
	await run(2420)
	await check(game.light_index == 0, "first light woke")
	await run(2700, [2430])
	await rise(2790, 690.0, 3060)
	await check(she.position.y < 800, "the wind carried her up the first wall")
	await glide(3120, 3950)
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
	await run(6675, [6300])
	await check(she.position.y < 510, "landed on the second bough")
	await run(6450, [6690])
	await check(she.position.y < 350, "found the hidden bough")
	await run(6300)
	await check(game.count("Feathers") == 1, "took its feather")
	await hollow("--other" in OS.get_cmdline_user_args())
	await run(7850, [7660])
	await run(7900)
	await check(game.count("Feathers") == 2, "took the second feather")
	await run(8500)
	await glide(8600, 9300)
	await frames(200)
	await check(absf(she.position.x - 7420) < 30, "could not glide past the chasm, woke at the light")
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
	# caught late: she wakes on the bough half way, and it goes on from there
	game.light_index = 3
	she.place(Vector2(9420, 636))
	game.fade.reset()
	await chase(0.0, 16700.0)
	var end := time + 12.0
	while not game.busy and time < end: await frames(1)
	await check(game.busy, "caught in the trees")
	while game.busy and time < end: await frames(1)
	await check(absf(she.position.x - 16480.0) < 60.0 and she.position.y < -100.0, "and woke on the bough half way")
	await chase(0.0)
	await check(game.light_index == 4 and not game._rested, "from there to the light")
	await run(23436)
	await climb()
	await check(she.position.y < 600 and she.is_on_floor(), "climbed to the first lamp")
	await run(23708)
	await touch()
	await check(game.awake[&"First"] and not game.gate_open, "first lamp woke, gate still closed")
	await run(24128, [], 9)
	await check(game.get_node(^"Stone").position.x > 24168.0 or she.position.x > 23868.0, "met the stone")
	if game.get_node(^"Stone").position.x < 24188.0:            # dropped down beyond it: hop back over, then push
		var stone: float = game.get_node(^"Stone").position.x
		await run(stone - 160.0, [stone + 170.0])
		await run(24133, [], 9)
	await check(game.get_node(^"Stone").position.x > 24183.0, "pushed the stone to the wall")
	await run(23968)
	await run(24178, [24048])
	await check(she.position.y < 1000, "stands on the stone")
	await run(24348, [24180])
	await check(she.position.y < 790, "climbed the ledge")
	await run(24408)
	await check(game.light_index == 5, "sixth light woke")
	await run(24928, [], 3)
	await check(she.position.x < 24908, "the gate holds")
	await run(24608)
	await touch()
	await check(game.gate_open, "both lamps opened the gate")
	await run(25588, [25128])
	await check(she.position.y < 745, "first bough over the great chasm")
	await run(26068, [25623])
	await check(she.position.y < 660, "second bough")
	await run(25968)
	await run(25828, [25948])
	await run(25688)
	await check(game.gathered.has("Feathers/" + game.get_node(^"Feathers").get_child(2).name), "took the third feather (%d in all: what she took before a fall and had not saved hangs there again)" % game.count("Feathers"))
	await run(26068)
	await run(26648, [26253])
	await check(she.position.y < 580 and game.light_index == 6, "last light woke")
	await run(28768)
	await touch()
	await check(game.finished, "touched the Mahua")
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 4" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()
