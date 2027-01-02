extends SceneTree
## Under the scarf: leaning down she dives, letting go she swoops up again, and never comes higher than she was (src/traveller.gd, 0.90).
var bad := 0
func check(ok: bool, what: String) -> void: print("ok   " if ok else "FAIL ", what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await physics_frame
func _init() -> void: _go.call_deferred()


func _go() -> void:
	change_scene_to_file("res://scenes/lamps.tscn"); await frames(8)
	var g := current_scene
	if g.director != null: g.director.queue_free(); await frames(60)
	g._saves = false; g.busy = false; var she: CharacterBody2D = g.traveller; she.held = false; she.scarf_awake = true
	g._crooks.clear(); g.set_process(false)
	for long: int in [10, 30, 70, 130]:
		she.place(Vector2(3000, -9000)); Input.action_press(&"move_right"); await frames(20)
		Input.action_press(&"jump"); await frames(60)
		check(she.gliding and absf(she.velocity.y - she.glide_fall) < 2.0, "she sails: %d px/s down" % she.velocity.y)
		var from: float = she.position.y
		Input.action_press(&"move_down"); await frames(long)
		check(she.diving, "she dives: %d px/s" % she.velocity.y)
		Input.action_release(&"move_down")
		var low: float = -INF; var high := INF
		for i in 90: await physics_frame; if she.position.y > low and high == INF: low = she.position.y
		high = INF
		she.place(Vector2(3000, -9000)); Input.action_press(&"jump"); await frames(70); from = she.position.y
		Input.action_press(&"move_down"); await frames(long); Input.action_release(&"move_down"); low = she.position.y
		for i in 70: await physics_frame; low = maxf(low, she.position.y) if high == INF and she.velocity.y > 0.0 else low; if she.velocity.y < 0.0: high = minf(high, she.position.y)
		if long > 15: check(high < low - 25.0 and high > from + 20.0, "%d frames: %d down, and %d up again" % [long, low - from, low - high])
		check(she.gliding, "and sails on")
		for a: StringName in [&"jump", &"move_right", &"move_down"]: Input.action_release(a)
	print("DIVE %s" % ("FAILED %d" % bad if bad else "OK")); quit(1 if bad else 0)
