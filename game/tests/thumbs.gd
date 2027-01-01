extends SceneTree
## A stone has a button of its own (0.88). With real thumbs on the glass, beside the lamp of the Lamp Road, which can be touched AND pushed.
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame


func finger(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i; e.position = root.get_final_transform() * at; e.pressed = down
	Input.parse_input_event(e)


func lean(i: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i; e.position = root.get_final_transform() * at
	Input.parse_input_event(e)


func _go() -> void:
	change_scene_to_file("res://scenes/lamps.tscn")
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false; g.page.may_pause = true
	var she: Node2D = g.traveller
	var lamp: Node2D = g.lamp
	var glass: Control = null
	for n: Node in root.find_children("*", "Control", true, false): if n.get_script() != null and (n.get_script() as Script).resource_path.ends_with("/touch.gd"): glass = n
	check(glass != null, "the glass is there")
	if glass == null: quit(1); return
	she.place(Vector2(lamp.position.x - 120.0, g.on_land(lamp.position.x - 120.0) - 4.0)); she.facing = 1.0
	g.settle_camera()
	await frames(50)
	var corner := glass.get_viewport_rect().size
	var of := {}
	for b: Dictionary in glass._buttons: of[b.action] = b
	check(of[&"grip"].there > 0.9 and of[&"interact"].there > 0.9, "beside it there are two buttons: one to touch, one to hold")
	var least := INF
	for a: Dictionary in glass._buttons: for b: Dictionary in glass._buttons: if a != b: least = minf(least, (a.place as Vector2).distance_to(b.place) - a.size - b.size)
	check(least > 20.0, "no two buttons touch each other: %d px between the nearest" % least)
	for b: Dictionary in glass._buttons: if b.place.x - b.size < -corner.x * 0.5: check(false, "%s reaches the left thumb" % b.action)
	# hold it, and lean: it goes along, and its lid is left alone
	var lid: bool = lamp.open
	for way: float in [1.0, -1.0]:
		var was := lamp.position.x
		finger(1, corner + of[&"grip"].place, true); await frames(20)
		check(she.gripped == lamp, "her hands are on it")
		finger(0, Vector2(300, corner.y - 250), true); await frames(2); lean(0, Vector2(300 + way * 90.0, corner.y - 250)); await frames(70)
		check((lamp.position.x - was) * way > 60.0, "%s it: %d px" % ["pushing" if way > 0 else "pulling", lamp.position.x - was])
		finger(0, Vector2(300, 400), false); finger(1, Vector2.ZERO, false); await frames(20)
		check(she.gripped == null, "and lets go")
	check(lamp.open == lid, "its lid was left alone")
	# and X opens or shuts it, and holds nothing
	finger(1, corner + of[&"interact"].place, true); await frames(30)
	check(she.gripped == null, "X does not take hold of it")
	finger(1, Vector2.ZERO, false); await frames(90)
	check(lamp.open != lid, "X moves its lid")
	print("thumbs: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)
