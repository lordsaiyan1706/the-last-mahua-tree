class_name Rope
extends Node2D
## A hanging vine to swing on. The node is where it hangs from. metadata/length: px.

const PULL := 2700.0
var traveller: Traveller
var length := 430.0
var angle := 0.0
var turn := 0.0
var _held := false
var _line := Line2D.new()
var _time := randf() * 6.0
var _whoosh := 0.0


func _ready() -> void:
	length = get_meta(&"length", 430.0)
	_line.width = 15.0
	_line.joint_mode = Line2D.LINE_JOINT_ROUND
	_line.texture = load("res://assets/environment/chapter3/rope.webp")
	_line.texture_mode = Line2D.LINE_TEXTURE_TILE
	_line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(_line)
	var tuft := Sprite2D.new()
	tuft.name = "Tuft"
	tuft.texture = load("res://assets/environment/chapter3/tip.webp")
	tuft.scale = Vector2.ONE * 0.34
	add_child(tuft)


func hands() -> Vector2: return global_position + Vector2(sin(angle), cos(angle)) * length * 0.92
func speed() -> Vector2: return Vector2(cos(angle), -sin(angle)) * turn * length * 0.92


func start(v: Vector2) -> void:
	_held = true
	turn = clampf(v.dot(Vector2(cos(angle), -sin(angle))) / length, -3.0, 3.0)
	Sound.play(&"rustle_1", 0.6)


func leave() -> void:
	_held = false
	Sound.play(&"rustle_2", 0.6, 1.2)


func drive(delta: float, wish: float) -> void:
	turn += (-PULL / length * sin(angle) + wish * 3.4 * cos(angle)) * delta
	turn *= 1.0 - 0.10 * delta
	angle += turn * delta
	if absf(angle) > 1.28: angle = clampf(angle, -1.28, 1.28); turn *= -0.1
	_whoosh -= delta
	if absf(turn) > 1.9 and absf(angle) < 0.2 and _whoosh <= 0.0: _whoosh = 0.5; Sound.play(&"openair", 0.35, 0.8)


func _physics_process(delta: float) -> void:
	_time += delta
	if not _held:
		turn += (-PULL / length * (angle - 0.05 * sin(_time * 0.9))) * delta
		turn *= exp(-0.9 * delta)
		angle += turn * delta
		if traveller != null and traveller.rope == null and traveller.bend == null and traveller._regrab <= 0.0 and not traveller.is_on_floor() and not traveller.held and not traveller.mounted:
			var h := traveller.position + Vector2(traveller.facing * 20.0, -140.0)
			var along := (h - global_position).dot(Vector2(sin(angle), cos(angle)))
			var off := absf((h - global_position).dot(Vector2(cos(angle), -sin(angle))))
			if along > length * 0.55 and along < length * 1.2 and off < 62.0: traveller.take_rope(self)
	var points := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		points.append(Vector2(sin(angle), cos(angle)) * length * u + Vector2(cos(angle), 0.0) * sin(u * PI) * (-turn * 9.0 + 5.0 * sin(_time * 1.3 + u * 3.0)))
	_line.points = points
	var t := get_node(^"Tuft") as Sprite2D
	t.position = points[-1]
	t.rotation = -angle
