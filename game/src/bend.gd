class_name Bend
extends Node2D
## A living bamboo she can climb, bow down with her weight and be flung from: a cane with one stiff foot, a spring with a weight at its end. The node stands at its foot. metadata/height: px. (0.68)

const LOADED := 6.4                      # how quickly it answers with her on it, radians per second: slow, for she is heavy
const BOWED := 0.92                      # where her weight and the cane are even: her feet just clear of the ground
const FREE := 10.5                       # and by itself
var traveller: Traveller
var height := 440.0
var _lean := 0.0                         # -1..1 and a little beyond, how far it is bowed and which way
var _speed := 0.0
var _was := 0.0
var _tail := Vector2.ZERO                # its thin end is late, and overshoots: radians, per second
var _side := 0.0                         # to which side she hangs
var _room := Vector2.ZERO
var _load := 0.0                         # how much of her weight it carries
var _held := false
var _line := Line2D.new()
var _tip := Sprite2D.new()
var _sprigs: Array[Sprite2D] = []
var _time := randf() * 6.0
var _creaked := 0.0


func _ready() -> void:
	height = get_meta(&"height", 440.0)
	var image := (load("res://assets/environment/chapter3/pole.webp") as Texture2D).get_image()
	if image.is_compressed(): image.decompress()
	image.rotate_90(CLOCKWISE)
	var full := image.get_used_rect()                                        # only the cane: what is round it would make its line wider than it is
	var share := float(full.size.y) / image.get_height()
	image = image.get_region(Rect2i(0, full.position.y, image.get_width(), full.size.y))
	image.generate_mipmaps()
	_line.texture = ImageTexture.create_from_image(image)
	_line.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	_line.width = 40.0 * share
	var slim := Curve.new()                  # thick at its foot, thin where it bends most
	slim.add_point(Vector2(0.0, 1.0))
	slim.add_point(Vector2(0.55, 0.86))
	slim.add_point(Vector2(1.0, 0.52))
	_line.width_curve = slim
	_line.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(_line)
	for k in 3:
		var s := Sprite2D.new()
		s.texture = load("res://assets/environment/chapter3/tip.webp")
		s.scale = Vector2(-1.0 if k % 2 else 1.0, 1.0) * (0.26 + 0.05 * k)
		s.offset = Vector2(60, 40)
		s.set_meta(&"u", [0.62, 0.76, 0.89][k])
		s.show_behind_parent = true
		_line.add_child(s)
		_sprigs.append(s)
	_tip.texture = load("res://assets/environment/chapter3/tip.webp")
	_tip.scale = Vector2.ONE * 0.62
	add_child(_tip)


## A point on the stalk, 0 foot to 1 tip, bowed.
func _along(u: float) -> Vector2:
	var a := _lean * 1.15 * u * u + _tail.x * u * u * u
	return Vector2(sin(a) * height * u, -cos(a * 0.92) * height * u)


func at(u: float) -> Vector2: return global_position + _along(clampf(u, 0.05, 1.0) * 0.94)
func lean() -> float: return _lean


## She hangs on it. side: -1 or 1, where her weight goes; much: how much of it the cane carries already.
func bow(side: float, much: float) -> void:
	if not _held: Sound.play(&"creak", 0.45, 1.2)
	_held = true
	_side = side
	_load = much


## Rock or earth under her feet: further down it does not go.
func stop() -> void:
	if absf(_lean) > absf(_was): _lean = _was; _speed *= -0.15


func spring() -> void:
	_held = false
	_load = 0.0
	Sound.play(&"twang", 0.45 + 0.4 * minf(1.0, absf(_lean)), randf_range(0.94, 1.06))


## How far it may swing by itself before it meets rock: to the left, to the right.
func _look_round() -> void:
	_room = Vector2(1.12, 1.12)
	for k in 2:
		var way := -1.0 if k == 0 else 1.0
		var from := global_position + Vector2(0, -height * 0.72)
		var ray := PhysicsRayQueryParameters2D.create(from, from + Vector2(way * height, 0), 1)
		var hit := get_world_2d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty(): _room[k] = clampf(asin(clampf((absf((hit.position as Vector2).x - from.x) - 40.0) / height, 0.05, 0.95)) / 1.15, 0.08, 1.12)


## Somebody lands on it, brushes past, or the wind does.
func nudge(much: float) -> void: _speed += much


func _physics_process(delta: float) -> void:
	_time += delta
	_was = _lean
	var quick := lerpf(FREE, LOADED, _load)
	var still_ := lerpf(0.15, 0.46, _load)                                  # alone it swings on for long; her weight calms it
	var push := (_side * _load * BOWED - _lean) * quick * quick - 2.0 * still_ * quick * _speed
	_speed += push * delta
	_lean = clampf(_lean + _speed * delta, -1.12, 1.12)
	if _room == Vector2.ZERO: _look_round()
	if not _held and (_lean > _room.y or _lean < -_room.x): _lean = clampf(_lean, -_room.x, _room.y); _speed *= -0.25          # its leaves strike the rock
	_tail.y += (-push * 0.055 - _tail.x * 210.0 - _tail.y * 6.5) * delta
	_tail.x = clampf(_tail.x + _tail.y * delta, -0.42, 0.42)
	_creaked -= delta
	if _held and absf(_speed) > 1.3 and absf(_lean) > 0.45 and _creaked <= 0.0: _creaked = 1.1; Sound.play(&"creak", 0.55, randf_range(0.82, 0.92))
	if traveller != null and not _held and traveller.bend == null and traveller.rope == null and traveller._regrab <= 0.0 and not traveller.held and not traveller.mounted and traveller._dash <= 0.0:
		var d := traveller.position - global_position
		var wants := Input.is_action_pressed(&"move_up")
		if absf(d.x) < 34.0 and absf(d.y) < 60.0 and absf(traveller.velocity.x) > 140.0: nudge(signf(traveller.velocity.x) * 1.5 * delta)
		if wants and absf(d.x) < 40.0 and d.y < 26.0 and d.y > -height + 60.0: traveller.take_bend(self)
	var points := PackedVector2Array()
	for i in 19: points.append(_along(i / 18.0) + Vector2(sin(_time * 0.9 + i * 0.1) * 3.0 * i / 18.0 * (1.0 - _load), 0.0))
	_line.points = points
	_tip.position = points[-1]
	var hang := (points[-1] - points[-2]).angle() + PI * 0.5
	_tip.rotation = hang * 0.8 - clampf(_speed * 0.05, -0.4, 0.4)
	for s in _sprigs:
		var u: float = s.get_meta(&"u")
		s.position = _along(u)
		s.rotation = _lean * 0.9 * u - clampf(_speed * 0.07, -0.5, 0.5) + 0.05 * sin(_time * 1.7 + u * 9.0)
