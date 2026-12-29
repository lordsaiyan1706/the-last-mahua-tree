extends SceneTree
## How much sounds at once, in every level: she is put down in several places, stands, and walks a little. Never a crowd, never a hole.
##   godot --headless --fixed-fps 20 --path game --script res://tests/mix.gd -- [level ...]

const AT := {
	"lamps": [600, 4300, 8900, 12000], "chapter2": [900, 2900, 6100, 8300, 23200], "stairs": [700, 4200, 8200, 9900], "chapter3": [900, 4800, 7800, 9900, 22900], "ridge": [400, 1900, 5000, 11500],
	"chapter4": [700, 6200, 10500, 14900, 22300], "garden": [600, 5300, 9000, 15000, 17600], "chapter5": [900, 8200, 12000, 16500, 21620, 28720], "well": [900, 4300, 9800, 12500], "chapter6": [900, 5800, 7200, 10700, 12400]}
var bad := 0


func _initialize() -> void: _go()


func _go() -> void:
	seed(3)
	await process_frame
	var s := root.get_node(^"Sound")
	var want: Array = Array(OS.get_cmdline_user_args()) if not OS.get_cmdline_user_args().is_empty() else AT.keys()
	for level: String in want:
		change_scene_to_file("res://scenes/%s.tscn" % level)
		for i in 8: await process_frame
		var g: Node = current_scene
		for x: int in AT[level]:
			g.traveller.place(Vector2(x, g.on_land(x) - 4.0))
			for i in 150: await process_frame                             # places melt into one another slowly
			var from: int = s._begun
			var sum := 0.0
			var names := {}
			var n := 0
			for i in 100:
				if i == 40: Input.action_press(&"move_right"); Input.action_press(&"walk")
				if i == 60: Input.action_release(&"move_right"); Input.action_release(&"walk")
				await process_frame
				var on: Array = s.BEDS.filter(func(b: StringName) -> bool: return s._loud[b] > 0.02) + s._places.filter(func(p: Dictionary) -> bool: return p.loud > 0.02).map(func(p: Dictionary) -> StringName: return p.thing.get("sound", &"?"))
				sum += on.size()
				n = maxi(n, on.size())
				for b: StringName in on: names[b] = true
			var ok: bool = n <= 4 and sum / 100.0 <= 3.2 and (sum > 0.0 or g.get(&"silent") == true)
			if not ok: bad += 1
			print("%s %s %d: %.1f layers, %d at most, %d short sounds in 5 s: %s" % ["ok   " if ok else "FAIL ", level, x, sum / 100.0, n, s._begun - from, " ".join(names.keys())])
	print("mix: ", "all well" if bad == 0 else "%d FAILED" % bad)
	quit(0)
