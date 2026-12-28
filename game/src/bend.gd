class_name Bend
extends Node2D
## A living bamboo she can climb in one pull, bow down and be flung from. The node stands at its foot. metadata/height: px.

var traveller: Traveller
var height := 440.0
var _lean := 0.0                         # -1..1, how far it is bowed and which way
var _speed := 0.0
var _goal := 0.0
var _held := false
var _line := Line2D.new()
var _tip := Sprite2D.new()
var _time := randf() * 6.0


func _ready() -> void:
	height = get_meta(&"height", 440.0)
	var image := (load("res://assets/environment/chapter3/pole.webp") as Texture2D).get_image()
	if image.is_compressed(): image.decompress()
	image.rotate_90(CLOCKWISE)
	image.generate_mipmaps()
	_line.texture = ImageTexture.create_from_image(image)
	_line.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	_line.width = 40.0
	_line.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(_line)
	_tip.texture = load("res://assets/environment/chapter3/tip.webp")
	_tip.scale = Vector2.ONE * 0.62
	add_child(_tip)


## A point on the stalk, 0 foot to 1 tip, bowed.
func _along(u: float) -> Vector2:
	var a := _lean * 1.15 * u * u
	return Vector2(sin(a) * height * u, -cos(a * 0.92) * height * u)


func at(u: float) -> Vector2: return global_position + _along(clampf(u, 0.05, 1.0) * 0.94)


func bow(lean: float, _up: float) -> void:
	if not _held: Sound.play(&"creak", 0.6, 1.2)
	_held = true
	_goal = lean


func spring() -> void:
	_held = false
	_goal = 0.0
	_speed = -_lean * 16.0
	Sound.play(&"twang", 0.85, randf_range(0.94, 1.06))


func _physics_process(delta: float) -> void:
	_time += delta
	if _held: _lean = lerpf(_lean, _goal, 1.0 - exp(-9.0 * delta)); _speed = 0.0
	else:
		_speed += (-_lean * 230.0 - _speed * 4.2) * delta
		_lean += _speed * delta
	if traveller != null and not _held and traveller.bend == null and traveller.rope == null and traveller._regrab <= 0.0 and not traveller.held and not traveller.mounted and traveller._dash <= 0.0:
		var d := traveller.position - global_position
		var wants := Input.is_action_pressed(&"move_up")
		if wants and absf(d.x) < 40.0 and d.y < 26.0 and d.y > -height + 60.0: traveller.take_bend(self)
	var points := PackedVector2Array()
	for i in 19: points.append(_along(i / 18.0) + Vector2(sin(_time * 0.9 + i * 0.1) * 3.0 * i / 18.0, 0.0))
	_line.points = points
	_tip.position = points[-1]
	_tip.rotation = _lean * 1.1
