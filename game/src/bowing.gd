# No class_name on purpose: see bloom.gd.
extends Node2D
## A row of canes over a gap. While the wind is on them they bow as one, and their backs are a path. When it lets go they spring up, and throw whoever stands there.
## The node stands at the left brink, at the height of the path. metadata/count, step (px), deep (px down to their feet), throw (px up).
## metadata/screen: the wind of that screen, in long breaths. Without it: a wave of wind that runs along the row. metadata/beat: seconds, metadata/blow: of which it blows.

const TREMBLE := 0.7
var world: Node2D
var _count := 0
var _step := 125.0
var _deep := 800.0
var _throw := 700.0
var _beat := 7.0
var _blow := 4.6
var _screen := ""
var _time := 0.0
var _bow: Array[float] = []
var _speed: Array[float] = []
var _solid: Array[bool] = []
var _lines: Array[Line2D] = []
var _tips: Array[Sprite2D] = []
var _shapes: Array[CollisionShape2D] = []
var _was := false


func _ready() -> void:
	_count = get_meta(&"count")
	_step = get_meta(&"step", 125.0)
	_deep = get_meta(&"deep", 800.0)
	_throw = get_meta(&"throw", 700.0)
	_beat = get_meta(&"beat", 7.0)
	_blow = get_meta(&"blow", 4.6)
	_screen = get_meta(&"screen", "")
	var image := (load("res://assets/environment/chapter3/pole.webp") as Texture2D).get_image()
	if image.is_compressed(): image.decompress()
	image.rotate_90(CLOCKWISE)
	image.generate_mipmaps()
	var skin := ImageTexture.create_from_image(image)
	var body := StaticBody2D.new()
	for i in _count:
		var l := Line2D.new()
		l.texture = skin
		l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
		l.width = 46.0 - 5.0 * (i % 3)
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		add_child(l)
		_lines.append(l)
		var t := Sprite2D.new()
		t.texture = load("res://assets/environment/chapter3/tip.webp")
		t.scale = Vector2.ONE * (0.56 + 0.05 * (i % 3))
		add_child(t)
		_tips.append(t)
		var c := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(_step + 6.0, 20.0)
		c.shape = box
		c.position = Vector2(_step * (i + 0.5), 10.0)
		c.one_way_collision = true
		c.disabled = true
		body.add_child(c)
		_shapes.append(c)
		_bow.append(0.0)
		_speed.append(0.0)
		_solid.append(false)
	add_child(body)


## Is the wind on cane i now? And how long still?
func _wind_on(i: int) -> Vector2:
	if _screen != "" and world.screen(_screen).along() < 0.6: return Vector2.ZERO
	var t := fposmod(_time - (0.0 if _screen != "" else i * _step / 400.0), _beat)
	return Vector2(1.0, _blow - t) if t < _blow else Vector2.ZERO


func blowing() -> bool: return _wind_on(0).x > 0.0
func start_over() -> void: _time = _beat - 1.4


func _point(i: int, u: float) -> Vector2:
	var tall := _deep * (1.24 + 0.05 * sin(i * 2.3))
	var stood := Vector2(-190.0 + 14.0 * sin(i * 1.7) * u, _deep - tall * u)
	var w := 1.0 - u
	var bowed := Vector2(-190.0, _deep) * w * w * w + Vector2(-190.0, 0.0) * 3.0 * w * w * u + Vector2(-150.0, -6.0) * 3.0 * w * u * u + Vector2(300.0, 12.0) * u * u * u
	return stood.lerp(bowed, _bow[i]) + Vector2(i * _step, 0.0) + Vector2(sin(_time * 1.1 + i + u * 2.0) * 5.0 * u, 0.0)


func _physics_process(delta: float) -> void:
	if world == null: return
	_time += delta
	var she: Traveller = world.traveller
	var near := absf(she.position.x - global_position.x - _count * _step * 0.5) < _count * _step * 0.5 + 900.0
	var any := false
	for i in _count:
		var w := _wind_on(i)
		any = any or w.x > 0.0
		var goal := w.x
		if goal > 0.5: _bow[i] = move_toward(_bow[i], 1.0, delta * 2.6 * (1.25 - _bow[i])); _speed[i] = 0.0
		else:
			_speed[i] += (-_bow[i] * 120.0 - _speed[i] * 5.0) * delta
			_bow[i] += _speed[i] * delta
		var solid := _bow[i] > 0.86
		if solid == _solid[i]: continue
		_solid[i] = solid
		_shapes[i].set_deferred(&"disabled", not solid)
		if solid or goal > 0.5: continue
		if near: Sound.play(&"twang", 0.22, randf_range(0.7, 0.85))
		var x := she.position.x - global_position.x
		if she.is_on_floor() and x > _step * i - 4.0 and x < _step * (i + 1) + 4.0 and absf(she.position.y - global_position.y) < 22.0:
			she.bounce(_throw)
			she._air_jump = true
			Sound.play(&"twang", 0.9, 0.9)
			world.shake(6.0, 0.3)
	if any and not _was and near: Sound.play(&"canes_bow", 0.6, randf_range(0.94, 1.04)); Sound.play(&"gust", 0.4)
	_was = any
	if not near and Engine.get_physics_frames() % 6 != 0: return
	for i in _count:
		var w := _wind_on(i)
		var shiver := sin(_time * 52.0 + i) * 3.0 if w.x > 0.0 and w.y < TREMBLE and _solid[i] else 0.0
		var points := PackedVector2Array()
		for k in 21: points.append(_point(i, k / 20.0) + Vector2(0, shiver * k / 20.0))
		_lines[i].points = points
		_tips[i].position = points[-1]
		_tips[i].rotation = (points[-1] - points[-3]).angle() + PI * 0.5
