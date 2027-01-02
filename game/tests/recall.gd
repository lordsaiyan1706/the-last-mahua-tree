extends SceneTree
## The lead's track in the memories (0.96): each time she remembers the next melody begins at its first note; it goes with the memory; "Music: off" silences it; over the tower nothing else plays.
##   godot --headless --fixed-fps 60 --path game --script res://tests/recall.gd
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await process_frame


func _go() -> void:
	var s: Node = root.get_node(^"Sound")
	var was: bool = s.music_on
	s.music_on = true
	var p: AudioStreamPlayer = s._beds[&"dance"]
	check(p.stream.get_length() > s.RECALLS[-1] + 6.0, "%d melodies in %d s" % [s.RECALLS.size(), p.stream.get_length()])
	for l: Array in [["chapter5", "Chapter 5"], ["well", "the Stepped Well"], ["chapter6", "Chapter 6"]]:
		change_scene_to_file("res://scenes/%s.tscn" % l[0]); await frames(5)
		var g: Node = current_scene
		for i in 3000: if g.busy or g.director != null: await process_frame
		if not g.traveller.wisdom.has(&"memory"): g.traveller.wisdom.append(&"memory")
		for go in 2:
			g.held_breath = 1.0
			var before: int = s._recall
			g._go_back()
			await frames(30)
			check(p.playing and s._recall == (before + 1) % s.RECALLS.size() and s._loud[&"dance"] > 0.3, "%s: melody %d begins with the memory" % [l[1], s._recall + 1])
			g._let_go(); g.remembering = false
			await frames(150)
			check(not p.playing, "and goes with it")
	s.music_on = false
	current_scene.held_breath = 1.0; current_scene._go_back(); await frames(30)
	check(not p.playing, "music off: silence")
	s.music_on = was
	for f: String in ["prologue", "whole", "story_7", "story_w", "tower_then"]: check((load("res://assets/sound/%s.ogg" % f) as AudioStream).get_length() > 26.0, f + " is there")
	check(absf((load("res://assets/sound/whole.ogg") as AudioStream).get_length() - (load("res://src/morning.gd") as GDScript).get_script_constant_map().SONG) < 0.2, "she rests exactly as long as it lasts")
	print("recall: ", "all well" if bad == 0 else "%d FAILED" % bad); quit(bad)
