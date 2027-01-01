extends SceneTree
## The words: small, where they belong, and gone again (0.83). MAHUA_TOUCH=1 for the phone.
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1


func _go() -> void:
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false
	var she: Node2D = g.traveller
	var thumbs: bool = root.get_node(^"Controls").touch
	she.place(Vector2(2190, g.on_land(2190) - 4.0)); g.settle_camera()
	for i in 50: await process_frame
	var line: Control = g.page._bubble
	if thumbs:
		check(line.modulate.a == 0.0 and g.page._hint.modulate.a == 0.0, "on the glass nothing is written over the forest")
		check(g.page.says == {"X": "wake the stone"} and g.page.says_now > 0.9 and g.page.named().has("X"), "the button itself is lit and says what it does: %s" % g.page.says)
	else:
		check(line.modulate.a > 0.9 and line.text.contains("Wake the stone"), "it says what to press and what that does: " + line.text)
		var spot: Vector2 = g.page._spot
		for i in 12: she.position.x += 2.0; await process_frame
		check(g.page._spot == spot, "it stays where it came, whatever she does")
	for i in 60 * 4: await process_frame
	check((g.page.says_now if thumbs else line.modulate.a) < 0.02, "and then it goes, though she stays")
	check(g.gold.marks[&"scarf"].on > 0.9, "the golden edge does not")
	# one word after the other: what is written changes only while it cannot be seen
	var bare: bool = true
	var was: String = g.page._hint.text
	for at: float in [2440.0, 2800.0, 330.0]:
		she.place(Vector2(at, g.on_land(at) - 4.0)); g.settle_camera()
		for i in 200:
			var seen: float = g.page._hint.modulate.a
			await process_frame
			if g.page._hint.text != was: bare = bare and seen < 0.1; was = g.page._hint.text
	check(bare, "no word changes before one's eyes")
	she.place(Vector2(2800, g.on_land(2800) - 4.0)); g.settle_camera()
	for i in 60 * 3: await process_frame
	check(g.page.hint == &"go_back" and g._scarf.power > 0.1, "before the wall without her scarf: she is told, and the stone glows")
	g._restore_scarf()
	for i in 5: await process_frame
	check(g.page.hint == &"wind_up", "with it: the wind")
	print("hints: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)
