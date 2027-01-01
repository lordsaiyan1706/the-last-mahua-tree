# No class_name: see elder.gd.
extends Node
## The hidden river under the first bank of Chapter 2, and the painted cave at its end (0.66). The old fish lives there (elder.gd). Nothing in the game says that it exists.
## The painting wakes one colour after another, each out of the heap it was made from: black, yellow, red, white, green. That is the fact, shown before it is told.

const FACT := ["GOND HERITAGE", "Gond painters made colours from what was around them: black from charcoal; yellow, red and white from earth; green from leaves."]      # source and check: docs/CHAPTER_2.md
const AIR := {near = Color("7fb3a2"), away = Color("0e262b"), shade = Color(0.70, 0.82, 0.82), sun = Vector2(0.46, 0.06), zoom = 1.0, lift = -40.0}
const COLOURS := [&"Black", &"Yellow", &"Red", &"White", &"Green"]
const TINTS := [Color(0.36, 0.32, 0.34), Color(1.0, 0.72, 0.22), Color(1.0, 0.34, 0.18), Color(1.0, 0.95, 0.82), Color(0.48, 0.85, 0.30)]
const EACH := 1.05                       # seconds between two colours
var world: Chapter
var inside := 0.0                        # 0 outside, 1 in the hidden river
var awake := false
var card_up := false
var _wall: Node2D
var _heaps: Array = []
var _aside := 0.0
var _busy := false


func setup(chapter: Chapter) -> void:
	world = chapter
	_wall = world.get_node(^"Path/FishWall")
	for x: float in _wall.get_meta(&"heaps"): _heaps.append(Vector2(x, 1880.0))
	show_all()


func show_all() -> void: for i in COLOURS.size(): _reach(i, 3000.0 if awake else 0.0)


func _reach(i: int, r: float) -> void:
	var m := (_wall.get_node(NodePath(String(COLOURS[i]))) as Sprite2D).material as ShaderMaterial
	m.set_shader_parameter(&"hand", _heaps[i])
	m.set_shader_parameter(&"reach", r)


func holds(p: Vector2) -> bool: return p.x < 3330.0 and p.x > 560.0 and p.y > 1700.0 and p.y < 2500.0


func middle() -> Vector2: return _wall.position


func near() -> bool:
	var p := world.traveller.position
	return holds(p) and absf(p.x - middle().x + 20.0) < 330.0 and world.traveller.is_on_floor()


func frame(delta: float) -> void:
	inside = move_toward(inside, 1.0 if holds(world.traveller.position) else 0.0, delta * 0.9)
	(world.get_node(^"Path/HollowCover") as CanvasItem).modulate.a = 1.0 - smoothstep(0.0, 0.8, inside)          # from above it is earth like any other
	var p := world.traveller.position
	var here := near() and not card_up
	world.near_wall = here
	if inside > 0.0 or _aside > 0.0: world.page.bubble(p + Vector2(-20, -226) if here and world.traveller.interacting <= 0.0 else Vector2.INF)
	_aside = move_toward(_aside, 1.0 if card_up else 0.0, delta * 0.7)          # room for the card beside the painting
	var s := smoothstep(0.0, 1.0, _aside)
	world.place.lean += Vector2(middle().x - p.x + (430.0 if Controls.touch else 330.0), -70.0) * s
	world.place.tight *= lerpf(1.0, 0.82 if Controls.touch else 0.92, s)
	if card_up and (absf(p.x - middle().x) > 480.0 or not holds(p)): card_up = false; world.page.card_gone()


## Her hand on the wall. The first time the colours come back; after that it only tells again. She is never held.
func look() -> void:
	card_up = true
	if awake:
		if not _busy: world.page.card(FACT[0], FACT[1])
		return
	awake = true
	_busy = true
	Sound.play(&"hand_stone", 0.7, 1.0, 4)
	Sound.score(&"rune", 0.66, 0.3)
	world._save()
	for i in COLOURS.size():
		Sound.play_at(&"answers", _heaps[i], 0.34, [0.75, 1.0, 0.75, 1.0, 1.0][i], 3)
		_wisp(i)
		var t := create_tween()
		t.tween_method(func(r: float) -> void: _reach(i, r), 0.0, 1150.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_callback(_reach.bind(i, 3000.0))
		await world.wait(EACH)
	await world.wait(0.9)
	_busy = false
	if card_up: world.page.card(FACT[0], FACT[1])
	while Sound.scoring() == &"rune": await world.wait(0.5)             # what was lost is found: that is heard to its end (0.84)
	if holds(world.traveller.position): Sound.score(&"score_cave", 0.50, 5.0)                              # the old wall has something to say, for as long as she stays or longer


## Dust of the colour, out of its heap and up the wall.
func _wisp(i: int) -> void:
	var c := CPUParticles2D.new()
	c.texture = world.dot
	c.position = _heaps[i]
	c.one_shot = true
	c.amount = 26
	c.lifetime = 1.9
	c.explosiveness = 0.55
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	c.emission_sphere_radius = 15.0
	c.direction = Vector2(0, -1)
	c.spread = 26.0
	c.gravity = Vector2(0, -36)
	c.initial_velocity_min = 40.0
	c.initial_velocity_max = 150.0
	c.scale_amount_min = 0.05
	c.scale_amount_max = 0.17
	c.color = TINTS[i]
	world.add_child(c)
	world.move_child(c, world.traveller.get_index())
	c.emitting = true
	c.finished.connect(c.queue_free)


## What shines down here: the crack in the roof, and a little of it on the water under the dome.
func lights() -> Array:
	if inside <= 0.02: return []
	return [[Vector2(1120, 1640), 640.0, Color(0.95, 0.86, 0.60) * 0.62 * inside], [Vector2(1000, 1850), 520.0, Color(0.80, 0.72, 0.50) * 0.40 * inside], [Vector2(2460, 1950), 420.0, Color(0.30, 0.62, 0.56) * 0.42 * inside], [Vector2(1560, 2060), 420.0, Color(0.24, 0.55, 0.50) * 0.40 * inside]]
