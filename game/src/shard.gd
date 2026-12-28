class_name Shard
extends Node2D
## A splinter spat by a dead cane. Strike it, and it goes back.

var world: Chapter
var velocity := Vector2.ZERO
var gone := false
var returned := false
var _left := 4.0


func _ready() -> void:
	add_to_group(&"foe")
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/foes/thorn.webp")
	s.scale = Vector2.ONE * 0.36
	s.rotation = -PI / 2.0
	add_child(s)


func heart() -> Vector2: return position
func reset() -> void: queue_free()


func take(_from: Vector2, _power: int, _round := false) -> bool:
	if returned: return false
	returned = true
	velocity = -velocity * 1.7
	_left = 3.0
	modulate = Color(2.4, 1.7, 0.8)
	Sound.play(&"knock", 0.7, 1.3)
	return true


func _physics_process(delta: float) -> void:
	_left -= delta
	position += velocity * delta
	rotation = velocity.angle()
	if _left <= 0.0: queue_free(); return
	if not returned:
		if position.distance_to(world.traveller.position + Vector2(0, -98 - (Traveller.SADDLE if world.traveller.mounted else 0.0))) < 62.0 and world.traveller.hurt(position): queue_free()
		return
	for f in get_tree().get_nodes_in_group(&"foe"):
		if f == self or f is Shard or f.get(&"gone"): continue
		if (f.call(&"heart") as Vector2).distance_to(position) < 90.0 and f.call(&"take", position, 3, true): queue_free(); return
