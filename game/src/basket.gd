# No class_name on purpose: see bloom.gd.
extends Node
## What is in her basket, and what it is good for (0.90). Every mahua flower she takes lies in it: it fills, grows heavy and swings more slowly (puppet.gd).
## The animals of the forest eat them: langurs and deer do so in truth, in the weeks when the trees drop them. Who comes quietly and has three to give is let near.
## And they know the forest better than she does: whoever has eaten shows her, with a handful of leaves on the wind, where something still lies that she has not found.

const HOLDS := 24.0                      # so many flowers and it is full
const MEAL := 3
const EATS: Array[String] = ["langur", "stag", "fawn"]
const REACH := 215.0
var world: Node2D
var given := 0
var fed := {}
var guest: Sprite2D                      # who would take something from her now
var _was := -1


## Back to what was in it, and who had eaten, when it was last saved.
func empty_to(given_: int, fed_: Array) -> void:
	given = given_
	fed.clear()
	for k: String in fed_: fed[k] = true
	_was = has()


func has() -> int: return world.count("Flowers") - given


func _process(delta: float) -> void:
	var n := has()
	if _was >= 0 and n > _was: Sound.play(&"basket", 0.20 + 0.10 * minf(1.0, n / HOLDS), lerpf(1.12, 0.94, minf(1.0, n / HOLDS)), 5); world.traveller.puppet._bob += 1.2
	_was = n
	world.traveller.puppet.fill = move_toward(world.traveller.puppet.fill, clampf(n / HOLDS, 0.0, 1.0), delta * 0.8)
	guest = null
	if n < MEAL or world.busy or not world.traveller.is_on_floor() or absf(world.traveller.velocity.x) > 330.0 or not world.has_node(^"Folk"): return
	for a: Node in world.get_node(^"Folk").get_children():
		if a is Sprite2D and a.visible and not fed.has(String(a.name)) and str(a.get(&"_kind")) in EATS and not a.get(&"_away"):
			var d: Vector2 = a.position - world.traveller.position
			if absf(d.x) < REACH and absf(d.y) < 130.0: guest = a; return


## She holds them out. It takes its time, and then it looks where she should go.
func give() -> void:
	var a := guest
	if a == null: return
	fed[String(a.name)] = true
	given += MEAL
	world.busy = true
	var she: Node2D = world.traveller
	she.held = true
	she.facing = signf(a.position.x - she.position.x)
	a.set(&"_guest", true)
	a.scale.x = absf(a.scale.x) * -she.facing * (1.0 if a.texture.resource_path.contains("langur") else 1.0)
	var floor_at := Vector2(lerpf(she.position.x, a.position.x, 0.55), a.position.y - 8.0)
	for i in MEAL:
		var f := Sprite2D.new()
		f.texture = (world.get_node(^"Flowers").get_child(0) as Sprite2D).texture
		f.scale = Vector2.ONE * 0.34
		f.position = she.position + Vector2(-24.0 * she.facing, -150.0)
		world.add_child(f)
		var at := f.position
		var to := floor_at + Vector2(-26.0 + 26.0 * i, 0.0)
		var t := f.create_tween()
		t.tween_interval(0.16 * i)
		t.tween_method(func(v: float) -> void: f.position = at.lerp(to, v) + Vector2(0.0, -70.0 * sin(v * PI)); f.rotation = v * 2.4, 0.0, 1.0, 0.45)
		t.tween_callback(func() -> void: Sound.play_at(&"flower_fall", to, 0.5, 1.0, 5))
		t.tween_interval(0.8 + 0.5 * i)
		t.tween_property(f, ^"scale", Vector2.ZERO, 0.18)
		t.tween_callback(f.queue_free)
	world._joy = 3.0
	a.frame = 1
	await world.wait(0.9)
	if is_instance_valid(a): a.frame = 2
	world.busy = false
	she.held = false
	await world.wait(1.7)
	if not is_instance_valid(a): return
	a.frame = 1
	world.let_go(a.position + Vector2(0, -90), 1)
	_shows(a)
	await world.wait(4.0)
	if is_instance_valid(a): a.set(&"_guest", false)


## Leaves on the wind, from it to the nearest thing that is still hidden. They go round as leaves do; she has to follow them with her eyes.
func _shows(a: Sprite2D) -> void:
	var best: Node2D = null
	for f: Node2D in world.get_node(^"Feathers").get_children():
		if not world.gathered.has("Feathers/" + f.name) and (best == null or f.position.distance_squared_to(a.position) < best.position.distance_squared_to(a.position)): best = f
	world.place.gust(0.5)
	if best == null:                     # she has found it all: then only thanks
		world.traveller.petals = Traveller.PETALS
		world.bloom.wave(a.position.x, 1600.0, 900.0)
		Sound.play(&"bloom", 0.4)
		return
	var from := a.position + Vector2(0, -110)
	var to := best.position + Vector2(0, 40)
	var far := minf(1.0, from.distance_to(to) / 1500.0)
	world.place.glance(from.lerp(to, 0.5) if far < 1.0 else from + (to - from).limit_length(620.0), lerpf(0.98, 0.78, far), 3.4)
	Sound.play(&"rustle", 0.4, 1.1, 3)
	for i in 9:
		var l := Sprite2D.new()
		l.texture = load("res://assets/environment/golden/leaf.webp")
		l.scale = Vector2.ONE * randf_range(0.14, 0.26)
		l.modulate = Color(1.25, 1.02, 0.52, 0.0)
		l.z_index = 2
		world.add_child(l)
		var way := Vector2(randf_range(-60, 60), randf_range(-50, 50))
		var turn := randf() * TAU
		var t := l.create_tween()
		t.tween_interval(i * 0.11)
		t.tween_method(func(v: float) -> void:
			l.position = from.lerp(to, v) + way * sin(v * PI) + Vector2(cos(v * 15.0 + turn), sin(v * 15.0 + turn)) * 46.0 * sin(v * PI) + Vector2(0.0, -150.0 * sin(v * PI))
			l.rotation = v * 14.0 + turn
			l.modulate.a = smoothstep(0.0, 0.08, v) * (1.0 - smoothstep(0.90, 1.0, v)), 0.0, 1.0, clampf(from.distance_to(to) / 620.0, 1.6, 5.0))
		t.tween_callback(l.queue_free)
