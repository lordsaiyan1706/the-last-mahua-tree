# No class_name on purpose: see bloom.gd.
extends Node2D
## The father in The Hornbill Tree (0.90). A great bird made of a few painted parts; his wings bend from the shoulder to the tip. He looks to the right; way turns him.
## He does not decide anything: nest.gd says where he flies, when he strikes, and how much of the grey is still on him.

const ART := "res://assets/environment/nest/horn_%s.webp"
const PIECE := preload("res://src/piece.gd")
const SIZE := 0.62
var cloud: Texture2D
var way := 1.0                           # which way he looks
var beat := 1.0                          # how hard his wings beat: 0 held out, 1 flying, 2 frantic
var pitch := 0.0                         # of his whole body, radians: above 0 down
var gape := 0.0                          # his bill: 0 shut, 1 a scream
var nod := 0.0                           # his head against his body
var look := 0.0                          # where it wants to be
var folded := 0.0                        # 1: he sits, wings at his sides
var grey := [1.0, 1.0, 1.0]              # head, wings, body and tail
var asleep := false                      # his eyes
var _phase := 0.0
var _parts := {}
var _wings: Array[Node2D] = []
var _tail := Vector2.ZERO
var _was := Vector2.ZERO
var _speed := Vector2.ZERO
var _burrs: Array[Sprite2D] = []
const AT := {"burr0": Vector2(196, -64), "burr1": Vector2(-20, -66), "burr2": Vector2(-236, -6)}
signal beaten                            # a wing comes down: for the ear


func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/greyed.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	material = m
	_wing("wing_far", m)
	_part("tail", Vector2(452, 112), Vector2(-232, 4))
	_part("body", Vector2(400, 200), Vector2.ZERO)
	_part("jaw", Vector2(26, 32), Vector2.ZERO)
	_part("head", Vector2(78, 262), Vector2(196, -26))
	_wing("wing", m)
	for i in 3:
		var b := Sprite2D.new()
		b.texture = load("res://assets/environment/nest/burr.webp")
		b.position = AT["burr%d" % i]
		b.scale = Vector2.ONE * [0.92, 1.05, 0.86][i]
		b.rotation = i * 1.7
		add_child(b)
		_burrs.append(b)
	_was = position


func _part(called: String, hold: Vector2, at: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load(ART % called)
	s.centered = false
	s.offset = -hold
	s.position = at
	s.use_parent_material = true
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.set_instance_shader_parameter(&"from", at)
	add_child(s)
	_parts[called] = s


func _wing(called: String, m: Material) -> void:
	var w: Node2D = PIECE.new()
	var t := load(ART % called) as Texture2D
	w.call(&"lay", t, 2, 9, Rect2(Vector2.ZERO, t.get_size()), Vector2.ZERO, 1.0)
	w.material = m
	add_child(w)
	_wings.append(w)


func burr(i: int) -> Vector2: return _burrs[i].global_position
func clean(i: int) -> void: _burrs[i].hide()
func stung(i: int) -> bool: return _burrs[i].visible


func head_first(on: bool) -> void:
	for k: String in ["head", "jaw"]: (_parts[k] as Sprite2D).z_index = 1 if on else 0


## Where the top of his bill is, for her feet; and its tip.
func bill() -> Vector2: return (_parts.head as Sprite2D).global_transform * Vector2(300.0 - 78.0, 46.0 - 262.0)
func tip() -> Vector2: return (_parts.head as Sprite2D).global_transform * Vector2(528.0 - 78.0, 236.0 - 262.0)
func back() -> Vector2: return global_transform * Vector2(20.0, -92.0)          ## where one sits on him


func _process(delta: float) -> void:
	_speed = _speed.lerp((position - _was) / maxf(delta, 0.001), 1.0 - exp(-8.0 * delta))
	_was = position
	scale = Vector2(way, 1.0) * SIZE * float(get_meta(&"size", 1.0))
	rotation = pitch * way
	var before := _phase
	_phase += delta * lerpf(1.6, 7.6 if beat <= 1.0 else 7.6 + 9.0 * (beat - 1.0), clampf(beat, 0.0, 1.0)) * (1.0 - folded)
	if fposmod(before, TAU) > fposmod(_phase, TAU) and folded < 0.3 and beat > 0.3: beaten.emit()
	var lift := sin(_phase + 0.9) * clampf(beat, 0.0, 1.3) * (1.0 - folded)
	for i in 2: _bend(_wings[i], i == 1)
	# his body goes up as his wings go down
	var bob := -16.0 * cos(_phase) * minf(1.0, beat) * (1.0 - folded)
	(_parts.body as Sprite2D).position.y = bob
	_tail.y += ((-_speed.y * way * 0.00022 + 0.05 * lift - _tail.x) * 60.0 - _tail.y * 8.0) * minf(delta, 0.03)
	_tail.x += _tail.y * minf(delta, 0.03)
	var t := _parts.tail as Sprite2D
	t.position = Vector2(-232.0, 4.0 + bob)
	t.rotation = _tail.x + 0.05 + 0.25 * folded
	nod = lerp_angle(nod, look, 1.0 - exp(-9.0 * delta))
	var h := _parts.head as Sprite2D
	h.position = Vector2(196.0, -26.0 + bob * 0.6)
	h.rotation = nod - pitch * 0.5 - 0.03 * lift
	h.texture = load(ART % ("head_closed" if asleep else "head"))
	var j := _parts.jaw as Sprite2D
	j.position = h.transform * Vector2(222.0 - 78.0, 196.0 - 262.0)
	j.rotation = h.rotation + 0.02 + 0.50 * gape
	for i in 3: _burrs[i].position = (AT["burr%d" % i] as Vector2) + Vector2(0.0, bob)
	for k: Array in [["head", 0], ["jaw", 0], ["body", 2], ["tail", 2]]: (_parts[k[0]] as Sprite2D).set_instance_shader_parameter(&"grey", grey[k[1]])
	for w in _wings: w.set_instance_shader_parameter(&"grey", grey[1])


## The wing is painted straight up. Up, level and down it is seen longer, shorter and turned over; its tip always comes later than its arm.
func _bend(w: Node2D, near: bool) -> void:
	var rest: PackedVector2Array = w.get(&"rest")
	var pts: PackedVector2Array = w.get(&"pts")
	var shoulder := Vector2(30.0 if near else 64.0, -34.0 if near else -52.0) + Vector2(0.0, (_parts.body as Sprite2D).position.y)
	var held := 1.0 - clampf(beat, 0.0, 1.0)
	for i in rest.size():
		var p := rest[i]
		var u := clampf((850.0 - p.y) / 850.0, -0.08, 1.0)                # 0 shoulder, 1 tip
		var late := sin(_phase - 1.05 * u + (0.0 if near else 0.12))
		var f := lerpf(late * minf(1.15, 0.72 + 0.3 * beat), 0.34 + 0.10 * u + 0.05 * sin(_phase * 0.7 - u), held)          # held out: a little raised, and its tip higher still
		var out := Vector2(-(p.x - 190.0) * (1.0 - 0.16 * absf(f)), -u * 850.0 * f)
		out.x -= 150.0 * u * u * (1.0 - absf(f)) + 46.0 * u * cos(_phase - u) * minf(beat, 1.0)          # on the way down it reaches forward, on the way up it is drawn in
		if folded > 0.0: out = out.lerp(Vector2(-60.0 - u * 330.0 + (p.x - 190.0) * -0.10, 30.0 + (p.x - 190.0) * 0.30 + 46.0 * u), folded)
		pts[i] = shoulder + out
	w.set(&"pts", pts)
	w.queue_redraw()
