class_name Water
extends Node2D
## A body of water. The node stands at its top left corner; [member size] reaches the bed. Can rise, clear, flow and kill.
## Its surface has weight (0.89): a row of columns of water, each pulled back by its neighbours and by its own weight. What falls in, swims, floats or pours
## into it presses them down; what is pressed down here comes up beside it. They are worked out round the picture only, and not at all when it is at rest.

@export var size := Vector2(1000, 600)
@export var life := 1.0
@export var flow := 0.0
@export var foul := false                # the grey water: she cannot swim in it
@export var mirror := 0.55
@export var murk := 0.0011               # how fast it swallows light
var _paint := ShaderMaterial.new()
var _sheets := Node2D.new()
const CELL := 20.0                       # px between two columns
const MANY := 192                        # so many round the middle of the picture
const PULL := 250.0                      # between neighbours: how fast a wave travels (about 310 px/s)
const BACK := 5.0                        # its own weight
const LOSS := 1.05                       # how soon it comes to rest
const MOST := 58.0                       # px: never higher, never deeper
var _high := PackedFloat32Array()        # how far each column stands above the level, px
var _going := PackedFloat32Array()       # and how fast it rises
var _foam := PackedFloat32Array()
var _from := 0                           # the first column, counted from x = 0 of the world
var _awake := 0.0                        # seconds until it may rest
var _told := PackedFloat32Array()
var _picture: ImageTexture
var _pours: Array = []                   # falls that come down in it: [node, half its width]
var _inside := {}                        # stones that lie in it
var _looked := 0.0
var _time := 0.0


func _ready() -> void:
	add_to_group(&"water")
	_paint.shader = load("res://shaders/water.gdshader")
	_paint.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	_paint.set_shader_parameter(&"mirror", mirror)
	_paint.set_shader_parameter(&"murk", murk)
	_sheets.top_level = true                 # the shape stays with the bed; only the surface moves, in the shader
	_sheets.z_index = 0
	add_child(_sheets)
	_high.resize(MANY)
	_going.resize(MANY)
	_foam.resize(MANY)
	_told.resize(MANY * 2)
	_picture = ImageTexture.create_from_image(Image.create_from_data(MANY, 1, false, Image.FORMAT_RGF, _told.to_byte_array()))
	_paint.set_shader_parameter(&"columns", _picture)
	_listen.call_deferred()


## Which falls come down in it.
func _listen() -> void:
	if not is_inside_tree() or get_tree().current_scene == null: return
	for n: Node in get_tree().current_scene.find_children("*", "ColorRect", true, false):
		var m := (n as ColorRect).material as ShaderMaterial
		if m != null and m.shader != null and m.shader.resource_path.ends_with("falls.gdshader"): _pours.append(n)


## Cuts the water to the bed and round the rocks. highest: the highest its surface will ever stand.
func cut(line: Array, rocks: Array, highest: float) -> void:
	var from := global_position.x
	var to := from + size.x
	var shape := PackedVector2Array([Vector2(from, highest - 40.0)])
	for p: Array in line: if p[0] > from and p[0] < to: shape.append(Vector2(p[0], p[1] + 7.0))
	shape.append(Vector2(to, highest - 40.0))
	var pieces: Array[PackedVector2Array] = [shape]
	for r: Array in rocks:
		var hole := PackedVector2Array()
		for p: Array in r: hole.append(Vector2(p[0], p[1]))
		var left: Array[PackedVector2Array] = []
		for piece in pieces: left.append_array(Geometry2D.clip_polygons(piece, hole))
		pieces = left
	for piece in pieces:
		var sheet := Polygon2D.new()
		sheet.polygon = piece
		sheet.material = _paint
		_sheets.add_child(sheet)


## Far from the light: at x it is as dark as so many px deeper, and less and less beyond it (the hidden river of Chapter 2).
func sink(x: float, deeper: float) -> void: _paint.set_shader_parameter(&"sunk", Vector2(x, deeper))


func surface() -> float: return global_position.y


func holds(at: Vector2) -> bool: return at.x > global_position.x and at.x < global_position.x + size.x and at.y > global_position.y and at.y < global_position.y + size.y


## Moves the surface, keeping the bed where it is.
func set_level(y: float) -> void:
	size.y += position.y - y
	position.y = y


## Something breaks the surface. strength: 0.2 a hand, 1 a girl from a bank, 1.4 a stone.
func splash(x: float, strength: float) -> void:
	press(x, 34.0 + 22.0 * strength, 470.0 * strength)
	_foam_at(x, 70.0 + 50.0 * strength, 0.55 * strength)


## Presses the surface down at x (how: px/s; below 0 it is lifted). What goes down here comes up at both sides: no water is lost.
func press(x: float, half: float, how: float) -> void:
	var middle := x / CELL - _from
	var wide := maxf(1.0, half / CELL)
	var reach := ceili(wide * 3.2)
	var sum := 0.0
	var count := 0
	for i in range(maxi(0, int(middle) - reach), mini(MANY, int(middle) + reach + 2)):
		if not _wet(i): continue
		var d := (i - middle) / wide
		var k := exp(-d * d) - 0.42 * exp(-pow((absf(d) - 1.9) / 0.75, 2.0))
		_going[i] -= how * k
		sum -= how * k
		count += 1
	if count == 0: return
	for i in range(maxi(0, int(middle) - reach), mini(MANY, int(middle) + reach + 2)): if _wet(i): _going[i] -= sum / count
	_awake = maxf(_awake, 5.0)


func _foam_at(x: float, half: float, much: float) -> void:
	for i in range(maxi(0, int((x - half * 2.0) / CELL) - _from), mini(MANY, int((x + half * 2.0) / CELL) - _from + 1)):
		if _wet(i): _foam[i] = minf(0.85, _foam[i] + much * exp(-pow(((i + _from) * CELL - x) / half, 2.0) * 1.6))
	_awake = maxf(_awake, 3.0)


func _wet(i: int) -> bool: return (i + _from) * CELL >= global_position.x - CELL and (i + _from) * CELL <= global_position.x + size.x + CELL


## How far the surface stands above its level at x just now, px: what floats goes up and down with it.
func height(x: float) -> float:
	var u := x / CELL - _from
	var i := int(u)
	if u < 0.0 or i >= MANY - 1: return 0.0
	return lerpf(_high[i], _high[i + 1], u - i) - swell(x)


## The slow swell that is always there. The same lines as in shaders/water.gdshader, below 0 is up.
func swell(x: float) -> float:
	var at := x - flow * _time
	return (sin(at * 0.0062 + _time * 0.80) * 4.6 + sin(at * 0.0148 - _time * 1.15) * 2.1 + sin(at * 0.034 + _time * 1.7) * 0.8) * (1.0 + absf(flow) * 0.0024)


## One step of 1/60 s. A column is pulled by its neighbours and by its own weight.
func _step(h: float) -> void:
	var first := maxi(0, ceili(global_position.x / CELL) - _from)
	var last := mini(MANY - 1, floori((global_position.x + size.x) / CELL) - _from)
	if last - first < 2: return
	var keep := exp(-LOSS * h)
	var left := _high[first]
	var most := 0.0
	for i in range(first, last + 1):
		var here := _high[i]
		var right := _high[i + 1] if i < last else here                # at the bank it runs up and comes back
		_going[i] = (_going[i] + ((left + right - 2.0 * here) * PULL - here * BACK) * h) * keep
		left = here
	for i in range(first, last + 1):
		_high[i] = clampf(_high[i] + _going[i] * h, -MOST, MOST)
		var wild := absf(_going[i])
		most = maxf(most, maxf(absf(_high[i]) * 3.0, wild))
		_foam[i] = clampf(_foam[i] + (maxf(0.0, wild - 190.0) * 0.006 - 0.85 * _foam[i] - 0.05) * h, 0.0, 0.85)
	if most > 1.5: _awake = maxf(_awake, 0.6)


## The columns stand in the world; the picture moves over them.
func _follow(eye: float) -> void:
	var to := floori(eye / CELL) - MANY / 2
	var by := to - _from
	if by == 0: return
	_from = to
	_high = _shifted(_high, by)
	_going = _shifted(_going, by)
	_foam = _shifted(_foam, by)


static func _shifted(a: PackedFloat32Array, by: int) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(MANY)
	for i in range(maxi(0, -by), mini(MANY, MANY - by)): b[i] = a[i + by]
	return b


## What pours into it, and what falls into it.
func _taken(delta: float, eye: float) -> void:
	for n: ColorRect in _pours:
		if not is_instance_valid(n) or not n.is_visible_in_tree(): continue
		var r := n.get_global_rect()
		var x := r.get_center().x
		if absf(x - eye) > 1900.0 or x < global_position.x or x > global_position.x + size.x or r.end.y < global_position.y - 90.0 or r.position.y > global_position.y: continue
		var power: float = ((n.material as ShaderMaterial).get_shader_parameter(&"power") if (n.material as ShaderMaterial).get_shader_parameter(&"power") != null else 1.0) * n.modulate.a
		if power < 0.05: continue
		press(x + randf_range(-0.4, 0.4) * r.size.x, r.size.x * 0.22, randf_range(-500.0, 1300.0) * delta * 6.0 * power)
		_foam_at(x, r.size.x * 0.62, delta * 2.2 * power)
	_looked -= delta
	if _looked > 0.0: return
	_looked = 0.05
	for s: Node2D in get_tree().get_nodes_in_group(&"stone"):
		var foot := s.position + Vector2(0, -8)
		var there := foot.x > global_position.x and foot.x < global_position.x + size.x and s.position.y > global_position.y + 6.0
		if there and not _inside.get(s, true): splash(s.position.x, clampf(absf(float((s as CharacterBody2D).velocity.y)) / 620.0, 0.3, 1.5))
		_inside[s] = there


func _process(delta: float) -> void:
	_time += delta
	var view := get_viewport()
	var eye := view.get_camera_2d()
	var zoom := eye.zoom.y if eye != null else 1.0
	if eye != null:
		var half := view.get_visible_rect().size / zoom * 0.5
		var at := eye.get_screen_center_position()
		if at.x + half.x > global_position.x - 300.0 and at.x - half.x < global_position.x + size.x + 300.0 and absf(global_position.y - at.y) < half.y + 300.0:
			_follow(at.x)
			_taken(delta, at.x)
			if _awake > 0.0:
				_awake -= delta
				for i in clampi(roundi(delta * 60.0), 1, 3): _step(1.0 / 60.0)
				for i in MANY: _told[i * 2] = _high[i]; _told[i * 2 + 1] = _foam[i]
				_picture.update(Image.create_from_data(MANY, 1, false, Image.FORMAT_RGF, _told.to_byte_array()))
		else: _awake = 0.0
	for v: Array in [[&"surface", global_position.y], [&"px", zoom / view.get_visible_rect().size.y], [&"life", life], [&"flow", flow], [&"from", float(_from)], [&"now", _time], [&"rest", clampf(_awake * 2.0, 0.0, 1.0)]]: _paint.set_shader_parameter(v[0], v[1])
