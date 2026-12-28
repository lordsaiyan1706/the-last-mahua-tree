class_name Hurdle
extends Sprite2D
## Fallen bamboo across the deer's way. Leap it, or break it with the staff.

var world: Chapter
var gone := false
var _was := Vector2.ZERO


func _ready() -> void:
	add_to_group(&"foe")
	_was = position


func heart() -> Vector2: return position + Vector2(0, -50)


func reset() -> void:
	gone = false
	position = _was
	rotation = 0.0
	modulate.a = 1.0


func take(_from: Vector2, _power: int, _round := false) -> bool:
	if gone: return false
	gone = true
	Sound.play(&"crack", 0.8, randf_range(0.9, 1.15))
	world.let_go(heart(), 0)
	var t := create_tween().set_parallel()
	t.tween_property(self, ^"position", position + Vector2(260, 60), 0.6)
	t.tween_property(self, ^"rotation", 1.6, 0.6)
	t.tween_property(self, ^"modulate:a", 0.0, 0.6)
	return true


func _physics_process(_delta: float) -> void:
	if gone or world == null: return
	var she := world.traveller
	if absf(she.position.x - position.x) < 78.0 and she.position.y > position.y - 74.0 and she.mounted:
		if she._dash > 0.0 or not she.hurt(position): if she._dash <= 0.0: return
		take(position, 1)
