extends SceneTree
## The moments that live by silence, one per level.
##   godot --headless --fixed-fps 60 --path game --script res://tests/moments.gd -- [chapter2 chapter3 chapter4 chapter5 chapter6]

var bad := 0
var s: Node


func _initialize() -> void: _go()
func wait(n: int) -> void: for i in n: await process_frame


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


## Everything that sounds by itself, added up: beds, and things with a place.
func air() -> float:
	var sum := 0.0
	for b: StringName in s.BEDS: sum += s._loud[b]
	for p: Dictionary in s._places: sum += p.loud
	return sum


func who() -> String: return str(s.BEDS.filter(func(b: StringName) -> bool: return s._loud[b] > 0.02) + s._places.filter(func(p: Dictionary) -> bool: return p.loud > 0.02).map(func(p: Dictionary) -> StringName: return p.thing.sound))


func open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	await wait(12)
	return current_scene


func put(g: Node, x: float) -> void: g.traveller.place(Vector2(x, g.on_land(x) - 4.0)); await wait(30)


func _go() -> void:
	await process_frame
	s = root.get_node(^"Sound")
	var want: Array = Array(OS.get_cmdline_user_args())
	for level: String in ["chapter2", "chapter3", "chapter4", "chapter5", "chapter6"]:
		if want.is_empty() or level in want: await call(level)
	print("moments: ", "all well" if bad == 0 else "%d FAILED" % bad)
	quit(bad)


func chapter2() -> void:
	var g := await open("chapter2")
	g._argument("--woken")
	g.awake[&"Third"] = false
	await put(g, 11180.0)
	await wait(240)
	var before := air()
	g._wake_river()
	await wait(150)
	check(air() < 0.12 and before > 0.4, "before the river comes back there is nothing (%.2f, %.2f before)" % [air(), before])
	await wait(420)
	check(not g.busy and s._loud[&"air_rapids"] > 0.2, "then it is all there (%.2f)" % s._loud[&"air_rapids"])
	await put(g, 23250.0)
	g._remember()
	await wait(300)
	check(air() < 0.1, "the still water shows it in silence (%.2f) %s" % [air(), who()])


func chapter3() -> void:
	var g := await open("chapter3")
	g._argument("--ride")
	await wait(200)
	var hooves: float = s._loud[&"gallop"]
	g.traveller.place(Vector2(19420.0, g.on_land(19420.0) - 2.0))
	var least := 9.0
	for i in 140: await process_frame; least = minf(least, s._loud[&"gallop"])
	check(hooves > 0.5 and least < 0.05, "over the gorge there are no hooves (%.2f, %.2f)" % [hooves, least])
	Engine.time_scale = 1.0


## His rule: when he is near there is no sound at all.
func chapter4() -> void:
	var g := await open("chapter4")
	g._argument("--run")
	g.crossed = true
	g.traveller.place(Vector2(22960.0, g.on_land(22960.0) - 4.0))
	for i in 60 * 14:
		await process_frame
		if g.baghdev.here: break
	check(g.silent and g.baghdev.here, "he is there")
	await wait(60)
	var most := 0.0
	var said: int = s._begun
	var heard := {}
	for i in 60 * 14:
		await process_frame
		most = maxf(most, air())
		for v: AudioStreamPlayer in s._voices: if v.playing: heard[s._busy[v][0]] = true
	check(most < 0.01, "and nothing sounds, for as long as she looks at him (%.3f)" % most)
	check(s._begun == said, "not one sound begins: %d %s" % [s._begun - said, heard.keys()])
	check(not g.place.wild, "the animals keep still too")
	check(not s._spots.any(func(p: Dictionary) -> bool: return p.player.playing), "nor anything from the side")


func chapter5() -> void:
	var g := await open("chapter5")
	g._learn_quietly()
	await put(g, 1500.0)
	await wait(300)
	var now: float = s._loud[&"air_ruin"]
	g._go_back()
	await wait(150)
	check(now > 0.3 and s._loud[&"air_village"] > 0.3 and s._loud[&"air_ruin"] < 0.15, "she remembers, and the wind turns into people (%.2f to %.2f)" % [now, s._loud[&"air_village"]])
	check(g.place.surface() == &"earth", "and the ground is swept")
	g._let_go()
	await wait(200)
	check(s._loud[&"air_village"] < 0.05 and s._loud[&"air_ruin"] > 0.25, "she lets go, and only the wind is there")


func chapter6() -> void:
	var g := await open("chapter6")
	g._argument("--lit")
	await put(g, 10500.0)
	await wait(200)
	var begun: int = s._begun
	g._open_heart()
	await wait(130)
	check(air() < 0.15 and s._begun == begun, "before the heart opens it is still (%.2f) %s, and nothing has begun (%d)" % [air(), who(), s._begun - begun])          # not: is anything still ringing. Without a screen the game runs faster than the sound
	await wait(60 * 12)
	check(g.heart_open and not g.busy, "it opens")
	g.light_index = g.TOP_LIGHT
	g.traveller.place(Vector2(14250.0, g.TOP - 60.0))
	await wait(40)
	g._day()
	await wait(5)
	Input.action_press(&"interact")
	await wait(110)
	Input.action_release(&"interact")
	await wait(90)
	check(air() < 0.12, "her hum has the whole tree to itself (%.2f) %s" % [air(), who()])
	await wait(60 * 9)
	Input.action_press(&"interact")
	await wait(90)
	Input.action_release(&"interact")
	await wait(60 * 25)
	check(g.dawn > 0.9, "then it blooms, and it is morning")
	for i in 60 * 70:
		await wait(1)
		if g.silent and g.director.baghdev != null: check(s._loud[&"spirit"] < 0.05 and s._music == null, "no music when he comes"); break
	for i in 60 * 40:
		await wait(1)
		if g.traveller.resting: break
	await wait(180)
	check(s._music != null and s._song.stream.resource_path.ends_with("whole.ogg"), "she rests, with the whole song")
