extends SceneTree
## Nothing that can hurt her is hidden by the painted stones, jars, animals and plants of the place: those are drawn before it, and none that is big stands where it stands.
##   godot --headless --path game --script res://tests/seen.gd

func _init() -> void: _go.call_deferred()


func _go() -> void:
	var failed := 0
	var foes_seen := 0
	for level: String in ["chapter1", "lamps", "nest", "chapter2", "stairs", "chapter3", "ridge", "deep", "chapter4", "garden", "chapter5", "well", "chapter6"]:
		var w: Node = (load("res://scenes/%s.tscn" % level) as PackedScene).instantiate()
		var foes := w.get_node_or_null(^"Foes")
		var behind := []
		var near := []
		if foes != null:
			for c in w.get_children():
				if String(c.name).begins_with("Folk") and c.get_index() > foes.get_index() and not foes.get_children().is_empty(): behind.append(c.name)
			for f: Node2D in foes.get_children():
				foes_seen += 1
				for c in w.get_children():
					if not String(c.name).begins_with("Folk"): continue
					for o: Node2D in c.get_children():
						if String(o.name).to_lower().begins_with("slab") and f.get_meta(&"kind", "") == "stalk" and absf(o.position.x - f.position.x) < 260.0 and absf(o.position.y - f.position.y) < 200.0: near.append([f.name, o.name])
		var ok := behind.is_empty() and near.is_empty()
		if not ok: failed += 1
		print("ok   " if ok else "FAIL ", level, ": every enemy stands in front of what is painted there", "" if ok else " %s %s" % [behind, near])
		w.free()
	print("seen ok, %d enemies" % foes_seen if failed == 0 else "SEEN FAILED %d" % failed)
	quit(1 if failed > 0 else 0)
