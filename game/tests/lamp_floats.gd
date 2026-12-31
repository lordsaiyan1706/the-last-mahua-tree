extends SceneTree
## The lamp of The Lamp Road cannot be lost in the stream: she jumps on it at every moment of its way up, and it is dropped into the water where the lead saw it lie.
##   godot --headless --fixed-fps 60 --path game -s res://tests/lamp_floats.gd

var _bad := 0
var g: Node


func _init() -> void: _go.call_deferred()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: _bad += 1


func f(n: int) -> void: for i in n: await physics_frame


## Puts the lamp on a root and lets it settle.
func lay(l: Node2D, open: bool) -> void:
	g.afloat = false
	g.lamp.set_physics_process(true)
	g.lamp.open = open
	l.set_now(0.0)
	g.lamp.put(Vector2(l.position.x, l.top - 2.0))
	await f(2)


func _go() -> void:
	change_scene_to_file("res://scenes/lamps.tscn")
	await f(10)
	g = current_scene
	g._title_up = false
	g.taught = true
	var lamp: Node2D = g.lamp
	var she: Node2D = g.traveller
	for name_of: String in ["LiftA", "LiftB", "LiftC", "LiftD"]:
		var l: Node2D = g.get_node("Path/Lifts/" + name_of)
		var n := 0
		var fell := 0
		for open: bool in [true, false]:
			for off: float in [-60.0, 0.0, 45.0]:
				for wait: int in [0, 6, 14, 24, 40, 90]:
					await lay(l, open)
					await f(wait)
					she.place(Vector2(lamp.position.x + off, lamp.position.y - 190.0))
					she.velocity = Vector2(0, 700)
					for i in 40:
						await physics_frame
						if lamp.position.y > l.top + 45.0 and absf(lamp.position.x - l.position.x) < 186.0: fell += 1; break
					n += 1
		check(fell == 0, "%s: she jumps on the lamp %d times, it stays on the root (%d fell)" % [name_of, n, fell])
	# and if it lies in the water all the same: under the root while that is up, open and shut, left and right
	var d: Node2D = g.get_node(^"Path/Lifts/LiftD")
	for open: bool in [true, false]:
		for x: float in [10112.0, 10040.0, 10240.0]:
			await lay(d, open)
			d.set_now(1.0)
			lamp.put(Vector2(x, 760.0))
			she.place(Vector2(10420.0, g.on_land(10420.0) - 2.0))
			await f(20)
			check(g.afloat and absf(lamp.position.y - g.SURFACE) < 12.0, "it lay on the bottom at %d, %s: it comes up" % [x, "open" if open else "shut"])
			var t := 0
			while (g.afloat or (open and d.up < 1.0)) and t < 1500: await physics_frame; t += 1
			check(not g.afloat and lamp.position.y <= d.top + 2.0 and (d.up >= 1.0 or not open), "and the root takes it%s (%.0f, root %.0f)" % [" up to her" if open else ", and waits for its light", lamp.position.y, d.top])
	print("lamp ok" if _bad == 0 else "LAMP FAILED %d" % _bad)
	quit(_bad)
