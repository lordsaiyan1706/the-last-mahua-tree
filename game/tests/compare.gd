extends SceneTree
## Switches new, old, new and checks both versions load.   godot --headless --path game -s res://tests/compare.gd

func _init() -> void:
	_go.call_deferred()


func _go() -> void:
	change_scene_to_file("res://scenes/golden.tscn")
	for expected: String in ["golden", "forest", "golden"]:
		for i in 12: await process_frame
		if current_scene == null or not current_scene.scene_file_path.ends_with(expected + ".tscn"):
			print("COMPARE FAILED at ", expected); quit(1); return
		Input.action_press(&"compare")
		await process_frame
		Input.action_release(&"compare")
	print("compare ok")
	quit()
