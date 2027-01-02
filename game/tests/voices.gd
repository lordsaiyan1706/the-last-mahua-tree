extends SceneTree
## The sound of every level but the first (living.gd): who speaks where, when nobody does, and when there is music.
##   godot --headless --fixed-fps 60 --path game --script res://tests/voices.gd [-- chapter2 ridge ...]

var bad := 0
var c: Node
var s: Node
var l: Node


func _initialize() -> void: _go()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


## So many seconds at x, in one go: only the ear is asked, nothing else moves.
func stay(x: float, seconds: float, as_if: StringName) -> void:
	c.traveller.position = Vector2(x, minf(c.ground_height(x), 1500.0))
	for i in int(seconds * 10.0):
		c.place.rest = 0.0
		c.place.life = 1.0
		s.ear = c.traveller.position
		s.company = 0.0
		s._loud[&"spirit"] = 0.0
		for t in s._throats: t.player.stop()
		if l.calm(as_if): l._calls(0.1, x, as_if)
		l._music(0.1, x, as_if)
		s._keep_score(0.1)
	await process_frame


func _go() -> void:
	await process_frame
	s = root.get_node(^"Sound")
	s.music_on = true
	seed(4)
	var only := OS.get_cmdline_user_args()
	var tables: Dictionary = (load("res://src/living.gd") as GDScript).get_script_constant_map()
	var who: Dictionary = tables.WHO
	for level: String in tables.PLACES:
		if not only.is_empty() and level not in only: continue
		c = (load("res://scenes/%s.tscn" % level) as PackedScene).instantiate()
		root.add_child(c)
		current_scene = c
		for i in 20: await process_frame
		if c.director != null: c.director.queue_free(); c.director = null
		c.busy = false
		for i in 5: await process_frame
		l = c._living
		check(l != null and l.world == c, level + ": somebody lives here")
		if l == null: continue
		var p: Dictionary = l.place
		var missing := []
		for a: Array in p.live: for k: StringName in a[2]: for i: int in who[k].of: if not ResourceLoader.exists("res://assets/sound/%s_%d.ogg" % [k, i]): missing.append(k)
		for m: Array in p.music: if not ResourceLoader.exists("res://assets/sound/%s.ogg" % m[2]): missing.append(m[2])
		for f: Array in p.floor: if not ResourceLoader.exists("res://assets/sound/%s_%d.ogg" % [f[0], f[1] - 1]): missing.append(f[0])
		for n: String in [p.gust, String(p.brush) + "_4"]: if not ResourceLoader.exists("res://assets/sound/%s.ogg" % n): missing.append(n)
		check(missing.is_empty(), "%s: every sound is there %s" % [level, missing])
		c.set_process(false)
		c.set_physics_process(false)
		c.traveller.set_physics_process(false)
		c.traveller.swimming = false
		var here := c.hearing() as StringName
		check(p.live.any(func(a: Array) -> bool: return a[3] == here), "%s: it begins as '%s', and somebody is there then" % [level, here])
		var wrong := []
		var said := {}
		for a: Array in p.live:
			var x: float = lerpf(a[0], a[1], 0.5)
			l.heard.clear()
			await stay(x, 150.0, a[3])
			for k: StringName in l.heard:
				said[k] = true
				if String(k).begins_with("far"): continue          # from deep in the forest: anywhere (0.84)
				if not p.live.any(func(b: Array) -> bool: return b[3] == a[3] and x >= b[0] and x <= b[1] and k in b[2]): wrong.append(k)
			for i in range(1, l.heard.size()): if l.heard[i] == l.heard[i - 1] and a[2].size() > 1 and not String(l.heard[i]).begins_with("far"): wrong.append("twice " + l.heard[i])
			if l.heard.size() < 3 or l.heard.size() > 45: wrong.append("%d calls at %d" % [l.heard.size(), x])
		check(wrong.is_empty(), "%s: who speaks belongs there, %d kinds heard %s" % [level, said.size(), wrong])
		l.heard.clear()
		await stay(lerpf(p.live[0][0], p.live[0][1], 0.5), 90.0, &"none")
		check(l.heard.is_empty() and s.scoring() == &"", level + ": in danger, in scenes and in silence nobody speaks and nothing plays")
		for m: Array in p.music:
			l._been.clear(); l._region = -1; l._rest = 0.0; l.played.clear()
			for q in s._score: q.player.stop()
			await stay(lerpf(m[0], m[1], 0.5), 6.0, m[4])
			var early: bool = l.played.is_empty()
			await stay(lerpf(m[0], m[1], 0.5), 6.0, m[4])
			check(early and l.played == ([m[2]] as Array[StringName]), "%s: first peace, then %s, once" % [level, m[2]])
			s.company = 1.0
			l._music(0.1, lerpf(m[0], m[1], 0.5), m[4])
			check(s.score_part == 0.0 and s.scoring() == m[2], level + ": it steps back for a being of light, and is not lost")
		check(s._want.get(&"glide_air", 0.0) == 0.0, level + ": her scarf is quiet while she stands")
		c.queue_free()
		await process_frame
		await process_frame
		check(s.scoring() == &"", level + ": its music leaves with it")
		for q in s._score: q.player.stop()
	print("voices ok" if bad == 0 else "voices FAILED: %d" % bad)
	quit(mini(bad, 1))
