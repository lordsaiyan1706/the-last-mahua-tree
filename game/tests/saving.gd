extends SceneTree
## Saves half-way through Chapter 1, starts again, and checks everything came back; then begins again from nothing.
##   godot --headless --path game -s res://tests/saving.gd        (puts any real save back afterwards)

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()


func _init() -> void: _go.call_deferred()


func _go() -> void:
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	var a: Node = await _open()
	var fresh: bool = a.light_index == -1 and a.gathered.is_empty()
	a.light_index = 3
	a.gathered = {"Flowers/Flower2": true, "Feathers/Feather": true}
	a.bridge_grown = true
	a.traveller.scarf_awake = true
	a.awake[&"First"] = true
	a.call(&"_save")
	var b: Node = await _open()
	var back: bool = b.light_index == 3 and b.count("Flowers") == 1 and b.count("Feathers") == 1 and b.bridge_grown and b.awake[&"First"] and not b.awake[&"Second"] and not b.gate_open and b.traveller.scarf_awake and absf(b.traveller.position.x - 9410.0) < 30.0 and not b.get_node(^"BridgeBody/Shape").disabled
	b.call(&"_begin_again")
	for i in 20: await process_frame
	var again: bool = current_scene.light_index == -1 and current_scene.traveller.position.x < 400.0
	change_scene_to_file("res://scenes/well.tscn")
	for i in 30: await process_frame
	var w := current_scene
	w.light_index = 5
	w.tended = &"b"
	w.high = true
	w.gate_open = true
	w.lit[&"west"] = true
	w.get_node(^"KeptEast").position = Vector2(10320, 900)            # in a doorway that is rubble now
	w.get_node(^"KeptHigh").position.x = 6900.0
	w.call(&"_save")
	change_scene_to_file("res://scenes/well.tscn")
	for i in 40: await process_frame
	w = current_scene
	var well: bool = w.light_index == 5 and w.tended == &"b" and w.high and w.gate_open and w.lit[&"west"] and not w.lit[&"east"] and absf(w.get_node(^"KeptEast").position.x - 9750.0) < 6.0 and absf(w.get_node(^"KeptHigh").position.x - 6900.0) < 6.0
	print("the well comes back as it was left: ", well)
	back = back and well
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("saving ok" if fresh and back and again else "SAVING FAILED fresh %s back %s again %s" % [fresh, back, again])
	quit(0 if fresh and back and again else 1)


func _open() -> Node:
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 30: await process_frame
	return current_scene
