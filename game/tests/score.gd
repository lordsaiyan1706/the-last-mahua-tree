extends SceneTree
## The music of 0.72 (docs/SOUND_OF_THE_CHAPTERS.md): it is there, it takes turns, it steps back. godot --headless --fixed-fps 60 --path . --script res://tests/score.gd

var fails := 0


func check(good: bool, what: String) -> void:
	print("ok   " if good else "FAIL ", what)
	if not good: fails += 1


func frames(n: int) -> void: for i in n: await process_frame
func _init() -> void: _go.call_deferred()


func _go() -> void:
	var s := root.get_node(^"Sound")
	var living := load("res://src/living.gd") as GDScript
	var chapter := load("res://src/chapter.gd") as GDScript
	var want: Array = living.get_script_constant_map().SECOND.keys() + living.get_script_constant_map().SECOND.values() + living.get_script_constant_map().PHRASES + chapter.get_script_constant_map().ARRIVE.values() + [&"home", &"glide", &"score_cave", &"score_lamps", &"score_stairs", &"score_ridge", &"score_garden", &"score_well"]
	var lost := want.filter(func(n: StringName) -> bool: return not ResourceLoader.exists("res://assets/sound/%s.ogg" % n))
	check(lost.is_empty(), "every piece is there %s" % [lost])
	check(not ResourceLoader.exists("res://assets/sound/opening.ogg"), "what nothing used is gone")
	# a level begins with its own notes, and they are not cut off by the region she stands in
	change_scene_to_file("res://scenes/stairs.tscn")
	await frames(6)
	var g := current_scene
	g.arrive()
	await frames(150)
	check(s.scoring() == &"arrive_river", "the first notes of the Water Stairs play on (%s)" % s.scoring())
	s.score_away(0.1)
	await frames(30)
	# the glide
	g.traveller.scarf_awake = true
	g.traveller.place(Vector2(g.traveller.position.x, g.traveller.position.y - 900.0))
	Input.action_press(&"jump")
	await frames(95)
	check(g.traveller.gliding and s._want[&"glide"] > 0.10, "under the open scarf the air sounds")
	Input.action_release(&"jump")
	await frames(10)
	check(s._want[&"glide"] == 0.0, "and no longer when she lets go")
	# the way home: over the title, and the title song waits
	s.bed(&"theme", 1.25)
	s.homecoming()
	await frames(20)
	check(s.coming_home() and s._wish(&"theme") == 0.0, "the whole theme plays and the title song waits")
	s.homecoming(false)
	await frames(3)
	check(not s.coming_home() and s._wish(&"theme") > 1.0, "and comes when it has gone")
	s.music_on = false
	check(not s.score(&"leave", 0.6) and not s.coming_home(), "no music means no music")
	s.homecoming()
	await frames(3)
	check(not s.coming_home(), "not even this")
	s.music_on = true
	s.silence()
	print("SCORE ", "OK" if fails == 0 else "FAILED")
	quit(1 if fails else 0)
