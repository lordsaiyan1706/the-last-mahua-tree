# No class_name on purpose: see bloom.gd.
extends RefCounted
## What she stands on gives (0.82). Every bough is held at one end by a tree and has a weight of its own: it sinks when she lands, more at its ends than in
## its middle, leans to the side she stands on, swings back when she leaps off, and comes to rest by itself. Wind moves it too, late and a little.
## Only the pictures move. The ground of the physics stays where it is, so no leap is longer or shorter than it was; she is drawn as much lower as the bough is (world.gd).

const QUICK := 7.6                       # how fast it swings by itself, radians a second
const REST := 0.15                       # how soon it is still again
var under_her := 0.0                     # px she is drawn lower now
var _world: Node2D
var _boughs: Array[Dictionary] = []
var _on := -1


func _init(world: Node2D) -> void:
	_world = world
	for s: Node in world.get_node(^"Path").get_children():
		if s is not Sprite2D or (s as Sprite2D).texture == null: continue
		var n: String = (s as Sprite2D).texture.resource_path.get_file()
		var heavy := 1.0 if n.begins_with("platform") else (3.2 if n.begins_with("fallen_log") else 0.0)
		if heavy == 0.0: continue
		var wide: float = (s as Sprite2D).texture.get_width() * absf((s as Sprite2D).scale.x)
		var mid: float = s.position.x + ((s as Sprite2D).offset.x + (s as Sprite2D).texture.get_width() * 0.5) * (s as Sprite2D).scale.x
		_boughs.append({node = s, mid = mid, half = wide * 0.5 - 50.0, at = Vector2(mid, s.position.y + 62.0), home = s.position, heavy = heavy * sqrt(wide / 620.0), quick = QUICK / sqrt(heavy) * clampf(620.0 / wide, 0.8, 1.25),
			sink = 0.0, falls = 0.0, lean = 0.0, turns = 0.0, off = randf() * TAU, riders = []})
	for b in _boughs: _who_sits(b)


## Birds, a song, a stone: what is on it goes with it. Nothing with a body of its own is touched, only its picture.
func _who_sits(b: Dictionary) -> void:
	for n: Node in _world.find_children("*", "Node2D", true, false):
		if n == b.node or n is CollisionPolygon2D or n is PhysicsBody2D or n is Area2D or n is Marker2D: continue
		var p: Vector2 = (n as Node2D).global_position
		if absf(p.x - b.mid) < b.half and p.y > b.at.y - 34.0 and p.y < b.at.y + 16.0 and n.get_parent() != null and not b.riders.any(func(r: Dictionary) -> bool: return r.node == n.get_parent()): b.riders.append({node = n, was = 0.0})


func _find() -> int:
	var she: Node2D = _world.traveller
	if not she.is_on_floor(): return -1
	for i in _boughs.size():
		var b := _boughs[i]
		if absf(she.position.x - b.mid) < b.half and absf(she.position.y - b.at.y) < (34.0 if b.heavy < 3.0 else 150.0): return i
	return -1


func land(impact: float) -> void:
	var i := _find()
	if i < 0: return
	var b := _boughs[i]
	var hit: float = clampf(impact / 900.0, 0.1, 1.25) / b.heavy
	b.falls += 92.0 * hit
	b.turns += 0.20 * hit * clampf((_world.traveller.position.x - b.mid) / b.half, -1.0, 1.0)


## How much lower a place on the boughs is drawn now.
func at(x: float) -> float:
	if _on < 0: return 0.0
	var b := _boughs[_on]
	return b.sink + b.lean * (x - b.mid) if absf(x - b.mid) < b.half + 60.0 else 0.0


func _draw(b: Dictionary) -> void:
	var n: Sprite2D = b.node
	n.rotation = b.lean
	n.position = b.at + Vector2(0.0, b.sink) + (b.home - b.at).rotated(b.lean)
	for r: Dictionary in b.riders:
		if not is_instance_valid(r.node): continue
		var now: float = b.sink + b.lean * ((r.node as Node2D).global_position.x - b.mid)
		(r.node as Node2D).position.y += now - r.was
		r.was = now


func frame(delta: float) -> void:
	var x: float = _world.traveller.position.x
	var was := _on
	_on = _find()
	if was >= 0 and _on != was and not _world.traveller.is_on_floor(): _boughs[was].falls += 34.0 / _boughs[was].heavy          # her feet push it away from her as she goes
	var air: RefCounted = _world.place.air
	var d := minf(delta, 0.05) / 2.0
	for i in _boughs.size():
		var b := _boughs[i]
		if absf(b.mid - x) > 2300.0 and absf(b.mid - _world.camera.position.x) > 2300.0:          # nobody sees it: it is at rest
			if b.sink != 0.0 or b.lean != 0.0: b.sink = 0.0; b.falls = 0.0; b.lean = 0.0; b.turns = 0.0; _draw(b)
			continue
		var load_: float = (1.0 if i == _on else 0.0) / b.heavy
		var side: float = clampf((x - b.mid) / b.half, -1.0, 1.0)
		b.off += delta
		var blown: float = (air.at(b.mid) + 0.30 * air.level * sin(b.off * 1.1)) * air.way / b.heavy
		var low: float = 5.5 * load_ * (0.75 + 0.5 * absf(side)) + 2.2 * absf(blown)
		var tip: float = 0.0150 * load_ * side + 0.0085 * blown
		for k in 2:
			b.falls += ((low - b.sink) * b.quick * b.quick - b.falls * 2.0 * REST * b.quick) * d
			b.sink += b.falls * d
			b.turns += ((tip - b.lean) * b.quick * b.quick * 0.72 - b.turns * 2.0 * REST * b.quick) * d
			b.lean += b.turns * d
		b.sink = clampf(b.sink, -9.0, 20.0)
		b.lean = clampf(b.lean, -0.045, 0.045)
		_draw(b)
	var goal := at(x)
	if _on >= 0: under_her = goal
	else: under_her = move_toward(under_her, 0.0, delta * 90.0)          # off it, she is where she is
