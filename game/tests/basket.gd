extends SceneTree
## Flowers lie in her basket, the basket grows heavy, and who lives in the forest eats from it and shows her what is hidden (src/basket.gd, 0.90).
##   godot --headless --fixed-fps 60 --path game -s res://tests/basket.gd
var bad := 0
func check(ok: bool, what: String) -> void: print("ok   " if ok else "FAIL ", what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await physics_frame
func _init() -> void: _go.call_deferred()


func _go() -> void:
	await process_frame
	var fed := 0
	for level: String in ["chapter1", "lamps", "chapter3", "garden", "chapter5", "well", "chapter6"]:
		change_scene_to_file("res://scenes/%s.tscn" % level)
		await frames(8)
		var g: Node2D = current_scene
		if g.director != null: g.director.skip() if g.director.has_method(&"skip") else g.director.queue_free(); await frames(90)
		g._saves = false
		for f in get_nodes_in_group(&"foe"): f.process_mode = Node.PROCESS_MODE_DISABLED; f.position.y += 6000.0
		var she: Node2D = g.traveller
		var who: Sprite2D = null
		for a in g.get_node(^"Folk").get_children(): if a is Sprite2D and str(a.get(&"_kind")) in g.basket.EATS: who = a; break
		if who == null: print("     nobody eats flowers in ", level); continue
		she.place(who.position + Vector2(-180, -6)); g.busy = false; she.held = false
		await frames(40)
		check(g.basket.guest == null, level + ": an empty basket, nobody comes")
		for i in 9: g.gathered["Flowers/" + g.get_node(^"Flowers").get_child(i).name] = true
		await frames(60)
		check(she.puppet.fill > 0.2, level + ": nine flowers are seen in it (%.2f)" % she.puppet.fill)
		if who._away or not who.visible: who._come_back(); await frames(3)
		she.place(who.position + Vector2(-170, -6)); await frames(30)
		check(g.basket.guest == who, level + ": %s is let near" % who._kind)
		if g.basket.guest == null: continue
		Input.action_press(&"interact"); await frames(3); Input.action_release(&"interact"); await frames(200)
		check(g.basket.has() == 6 and g.basket.fed.size() == 1 and not g.busy, level + ": it has eaten three of them, and she can go on")
		await frames(60)
		check(g.basket.guest != who, level + ": and has had enough")
		fed += 1
	check(fed >= 6, "%d of them were fed" % fed)
	print("BASKET %s" % ("FAILED %d" % bad if bad else "OK"))
	quit(1 if bad else 0)
