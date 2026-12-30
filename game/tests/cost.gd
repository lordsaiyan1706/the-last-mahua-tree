extends SceneTree
## What a chapter costs, place by place: time per frame (picture and scripts together), things drawn, picture memory. Numbers from one machine only compare with others from the same machine.
##   godot --path game --resolution 1280x720 --script res://tests/cost.gd -- chapter1 3130 8480 16420 21000

func _initialize() -> void: _go()


func _go() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args()
	change_scene_to_file("res://scenes/%s.tscn" % a[0])
	for i in 10: await process_frame
	var g: Node = current_scene
	for at in a.slice(1):
		g.traveller.place(Vector2(at.to_float(), g.on_land(at.to_float()) - 2.0))
		g.settle_camera()
		for i in 15: await process_frame
		var from := Time.get_ticks_usec()
		for i in 40: await process_frame
		print("cost %s x %s: %.1f ms a frame, %d drawn, %.0f MB of pictures, %d nodes" % [a[0], at, (Time.get_ticks_usec() - from) / 40000.0, Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	quit()
