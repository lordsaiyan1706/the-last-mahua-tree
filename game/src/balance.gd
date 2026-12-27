# No class_name on purpose: see bloom.gd.
extends Node2D
## Two pans on one beam. The heavier goes down. She weighs one, the stone three, and the left pan is a little heavier by itself.
## metadata/reach: how far a pan travels. The node stands at the pivot; both pans level are at metadata/level below it.

var world: Node2D
var stone: PushStone
var tilt := -1.0                         # -1 left pan down, 1 right pan down
var _speed := 0.0
@onready var left: AnimatableBody2D = $Left
@onready var right: AnimatableBody2D = $Right


func _on(pan: Node2D, body: Node2D, high: float) -> bool: return absf(body.global_position.x - pan.global_position.x) < 168.0 and absf(body.global_position.y - pan.global_position.y) < high


func _physics_process(delta: float) -> void:
	if world == null: return
	var she: Traveller = world.traveller
	var weight := -0.4
	if she.is_on_floor() and _on(left, she, 26.0): weight -= 1.0
	if she.is_on_floor() and _on(right, she, 26.0): weight += 1.0
	if stone != null and _on(left, stone, 60.0): weight -= 3.0
	if stone != null and _on(right, stone, 60.0): weight += 3.0
	var goal := clampf(weight * 4.0, -1.0, 1.0)
	_speed = move_toward(_speed, clampf((goal - tilt) * 2.2, -0.75, 0.75), delta * 1.3)
	var before := tilt
	tilt = clampf(tilt + _speed * delta, -1.0, 1.0)
	if absf(tilt - before) > 0.002 and Engine.get_physics_frames() % 40 == 0: Sound.play(&"creak", 0.30, 0.6)
	var reach: float = get_meta(&"reach")
	var level: float = get_meta(&"level")
	left.position.y = level - tilt * reach
	right.position.y = level + tilt * reach
	$Beam.rotation = tilt * 0.20
	var arm := 350.0
	for q: Array in [[$RopeL, left, -1.0], [$RopeR, right, 1.0]]:
		var tip := Vector2(q[2] * arm, 0).rotated($Beam.rotation) + Vector2(0, 6)
		(q[0] as Line2D).points = PackedVector2Array([tip, (q[1] as Node2D).position + Vector2(-140, 6), tip, (q[1] as Node2D).position + Vector2(140, 6)])
