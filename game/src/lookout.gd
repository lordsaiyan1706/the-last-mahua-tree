# No class_name on purpose: see bloom.gd.
extends Node
## Lookout trees (0.90): in four levels stands one tree that is higher than all others. Nobody has to climb it. Who does, sees from its crown what is waiting:
## the ridge she will stand on, and then, each time nearer, the last Mahua. And from up there she can sail a long way.

## Where one stands she can skip nothing that has to be learnt: what she flies over is only way (checked with a sail as far as it goes).
## x: where it stands. sees: what there is to see, where it stands in the picture (from her, px), how large, how much air is before it. facing: which way she looks.
const TREES := {
	"chapter3": {x = 5150.0, sees = &"ridge", at = Vector2(700, -30), size = 0.90, haze = 0.36, facing = 1.0},
	"chapter4": {x = 1050.0, sees = &"mahua", at = Vector2(560, 90), size = 0.24, haze = 0.56, facing = 1.0},
	"garden": {x = 950.0, sees = &"mahua", at = Vector2(1000, 60), size = 0.30, haze = 0.50, facing = 1.0},
	"chapter6": {x = 980.0, sees = &"mahua", at = Vector2(860, 400), size = 0.62, haze = 0.34, facing = 1.0}}
const FAR := 0.90
var world: Node2D
var _spec: Dictionary
var _top := Vector2.ZERO
var _sight: Node2D
var _seen := false
var _at_rest := 0.0


static func has(key: String) -> bool: return TREES.has(key)


## Before the level looks for its layers, its flowers and what she has already taken.
func build() -> void:
	_spec = TREES[world.key]
	var book: Dictionary = (load("res://assets/environment/lookout/pieces.json") as JSON).data.lookout
	var foot := Vector2(_spec.x, world.on_land(_spec.x) + 8.0)
	var tree := Node2D.new()
	tree.name = "Lookout"
	tree.position = foot
	var path := world.get_node(^"Path") as Node2D
	path.add_child(tree)
	path.move_child(tree, 0)
	var art := Sprite2D.new()
	art.texture = load("res://assets/environment/lookout/lookout.webp")
	art.centered = false
	art.offset = Vector2(-book.size[0] * 0.5, -book.foot)
	art.material = _depth(0.05, 2.0)
	tree.add_child(art)
	var bodies := StaticBody2D.new()
	tree.add_child(bodies)
	for s: Array in book.steps:
		var c := CollisionShape2D.new()
		c.shape = RectangleShape2D.new()
		(c.shape as RectangleShape2D).size = Vector2(2.0 * float(book.half) * (1.45 if s[0] == 0 else 1.0), 24)
		c.position = Vector2(s[0], -float(s[1]) + 12.0)
		c.one_way_collision = true
		bodies.add_child(c)
	_top = foot + Vector2(0, -float(book.steps[-1][1]))
	world.ceiling = minf(world.ceiling, _top.y - 900.0)
	# what hangs in it
	for i in book.steps.size() - 1: _hang("Flowers", "High%d" % i, foot + Vector2(float(book.steps[i][0]) * 1.1, -float(book.steps[i][1]) - 160.0))
	_hang("Feathers", "High", _top + Vector2(0, -190))
	# and what there is to see
	_sight = Node2D.new()
	_sight.name = "Sight"
	_sight.set_meta(&"depth", FAR)
	world.add_child(_sight)
	world.move_child(_sight, _behind())
	var cam := _top + Vector2(0, -60)
	_sight.set_meta(&"home", cam + (_spec.at as Vector2) - Vector2((cam.x - world.middle) * FAR, (cam.y - 1080.0) * FAR * 0.55))
	match _spec.sees:
		&"mahua": for n: String in ["mahua_crown_back", "mahua_wood", "mahua_leaves_fading"]: _far("res://assets/environment/mahua/%s.webp" % n, _spec.size)
		&"ridge": for k in 2: _far("res://assets/environment/ridge/mesa_%d.webp" % k, _spec.size).position += Vector2(-300.0 + 760.0 * k, 40.0 * k)
	_sight.modulate.a = 0.0


## Behind the nearest plane of trees, before those further back: they would hide it.
func _behind() -> int:
	var far: Array[int] = []
	for i in world.get_child_count(): if world.get_child(i) is Node2D and world.get_child(i).has_meta(&"depth") and float(world.get_child(i).get_meta(&"depth")) > 0.0: far.append(i)
	return far[mini(far.size() - 1, maxi(0, far.size() - 2))] if not far.is_empty() else 0


func _depth(haze: float, wind := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/depth.gdshader")
	m.set_shader_parameter(&"haze", haze)
	m.set_shader_parameter(&"wind", wind)
	return m


func _far(file: String, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(file)
	s.centered = false
	s.offset = Vector2(-s.texture.get_width() * 0.5, -s.texture.get_height())
	s.scale = Vector2.ONE * size
	s.position = _sight.get_meta(&"home")
	s.material = _depth(_spec.haze)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sight.add_child(s)
	return s


func _hang(kind: String, called: String, at: Vector2) -> void:
	var of := world.get_node(NodePath(kind)).get_child(0) as Sprite2D
	var s := of.duplicate() as Sprite2D
	s.name = called
	s.position = at
	s.show()
	s.modulate = Color.WHITE
	world.get_node(NodePath(kind)).add_child(s)


func _process(delta: float) -> void:
	var she: Vector2 = world.traveller.position
	if absf(she.x - _spec.x) > 3200.0: _sight.visible = false; return
	var high := smoothstep(_top.y + 900.0, _top.y + 150.0, she.y) * (1.0 - smoothstep(1500.0, 3000.0, absf(she.x - _spec.x)))
	_sight.visible = high > 0.01
	_sight.modulate.a = high
	if _seen or world.busy or not world.traveller.is_on_floor() or she.distance_to(_top) > 190.0: return
	_at_rest += delta
	if _at_rest > 0.25: _look()


func _look() -> void:
	_seen = true
	world.traveller.facing = _spec.facing
	world.place.gust(0.9)
	world.place.glance(_top + Vector2(signf(_spec.at.x) * 420.0, -40.0), 0.56, 6.5)
	world.bloom.wave(_top.x, 2600.0, 900.0)
	world._joy = 4.0
	if world._company() >= 0.0 and world.hearing() == &"" and Sound.scoring() == &"": Sound.score(&"wonder", 0.40, 1.2)
	elif world.get("silent") != true: Sound.play(&"answers", 0.4, 0.9, 3)
