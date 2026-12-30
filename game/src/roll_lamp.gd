# No class_name on purpose: see bloom.gd.
extends PushStone
## The lamp of The Lamp Road: a round jar that rolls before her. Open, it gives light; with its lid shut it is only a jar.

const ROUND := 55.0                      # half its height
var open := false
var glow := 0.0                          # 0..1, follows open
var _was := 0.0


func _ready() -> void:
	super()
	pace = 1.7
	lost_below = 1500.0
	_was = position.x


func heart() -> Vector2: return position + Vector2(0, -ROUND)


func put(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	_was = at.x


func _process(delta: float) -> void:
	glow = move_toward(glow, 1.0 if open else 0.0, delta * 3.2)
	var art := $Art as Node2D
	art.rotation += (position.x - _was) / ROUND
	_was = position.x
	(art.get_node(^"Open") as Sprite2D).modulate.a = glow
