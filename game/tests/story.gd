extends SceneTree
## The story from scene to scene: every chapter that is begun opens with its own scene and can be skipped; the last bud leads to the last
## scene and that to the title; the woman of Chapter 5 is met only by remembering; the petal guides her when she is lost.
##   godot --headless --fixed-fps 60 --path game -s res://tests/story.gd        (puts any real save back afterwards)

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()
var _bad := 0


func _init() -> void: _go.call_deferred()
func _say(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: _bad += 1


func _frames(n: int) -> void: for i in n: await process_frame


## Loading takes real time, however fast the frames go.
func _until(what: String, seconds := 25.0) -> Node:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
		if current_scene != null and current_scene.name == what: await _frames(20); return current_scene
	return null


func _go() -> void:
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	var j := root.get_node(^"Journey")
	for k in 6:
		j.write("chapter%d" % (k + 1), {})
		j.go("chapter%d" % (k + 1))
		var c := await _until("Chapter%d" % (k + 1))
		var began: bool = c != null and c.director != null
		if began:
			await _frames(200)
			c.director._skip()
			for i in 400:
				await process_frame
				if c.director == null and not c.busy: break
		_say(began and c.director == null and not c.busy, "Chapter %d opens with its scene, and it can be skipped" % (k + 1))
	j.write("well", {})
	j.go("well")
	var well := await _until("Well")
	var tells: bool = well != null and well.director != null
	var lasted := 0
	while tells and well.director != null and lasted < 4200: await process_frame; lasted += 1
	await _frames(20)
	_say(tells and well.director == null and not well.busy, "The Stepped Well opens with the dry year, and hands over by itself after %d s" % (lasted / 60))
	j.go("chapter6")
	await _until("Chapter6")
	for i in 5: await process_frame
	if current_scene.director != null: await _frames(200); current_scene.director._skip(); await _frames(120)
	var six := current_scene
	six.light_index = 6
	six.heart_open = true
	six.traveller.place(Vector2(14170, -3420))
	await _frames(60)
	six._day()
	await _frames(10)
	for i in 6000:                                               # holds it, lets it go, and again
		await process_frame
		if six.director != null: Input.action_release(&"interact"); break
		if i % 200 == 0: Input.action_press(&"interact")
		if i % 200 == 130: Input.action_release(&"interact")
	_say(six.director != null and six.finished, "she lets it go herself, and it is morning")
	var rest: Node = six.director
	for i in 9000:
		await process_frame
		if six.director != rest: break
	_say(six.traveller.resting, "she rests under the tree")
	for i in 4000:
		await process_frame
		if six.director != null and six.director != rest: break
	_say(six.director != null and six.director.ending, "she lets the petal go, the tree blooms, and the last scene begins")
	var title := await _until("Title", 90.0)
	_say(title != null, "after the last words, the title")
	change_scene_to_file("res://scenes/chapter5.tscn")
	var five := await _until("Chapter5")
	five._learn_quietly()
	five.traveller.place(Vector2(28180, five.on_land(28180) - 4.0))
	await _frames(120)
	_say(five._met == 0.0 and five._her.modulate.a < 0.12, "now there is only a trace of her")
	five._go_back()
	await _frames(150)
	_say(five._met > 0.0 and five._her.modulate.a > 0.9 and five._her.flip_h, "then she is there, stops painting, and turns round")
	change_scene_to_file("res://scenes/chapter1.tscn")
	var one := await _until("Chapter1")
	one.light_index = 1
	one.traveller.place((one._crooks[1].node as Node2D).position + Vector2(-10, -8))
	await _frames(40)
	var guide: Node = one.get_children().filter(func(n: Node) -> bool: return n.get_script() != null and n.get_script().resource_path.ends_with("guide.gd"))[0]
	_say(guide._age < 0.0, "no petal while she gets on")
	guide._still = 47.0
	await _frames(260)
	_say(guide._age > 0.0 and guide._goal.x > one.traveller.position.x + 200.0, "lost for long, the petal shows the way to the next light")
	await _frames(500)
	_say(guide._age < 0.0, "and is gone again")
	DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("story ok" if _bad == 0 else "STORY FAILED %d" % _bad)
	quit(_bad)
