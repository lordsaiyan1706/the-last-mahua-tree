class_name Gust
extends Area2D
## Storm wind across a gap. It carries her when she glides with it. metadata/push: px per second at its strongest; metadata/beat: seconds.

var _time := 0.0


func _ready() -> void:
	add_to_group(&"wind_of_its_own")
	body_entered.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).gusts.append(self))
	body_exited.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).gusts.erase(self))


func strength() -> float: return 0.55 + 0.45 * sin(_time * TAU / float(get_meta(&"beat", 5.0)))
func force() -> float: return float(get_meta(&"push")) * strength()
## For the plants that stand in it (air_of.gd): where, how wide, how strong and which way.
func draft() -> Vector4:
	var box := find_children("*", "CollisionShape2D", false, false)
	var half := 400.0
	var at := global_position
	if not box.is_empty() and (box[0] as CollisionShape2D).shape is RectangleShape2D:
		half = ((box[0] as CollisionShape2D).shape as RectangleShape2D).size.x * 0.5
		at = (box[0] as Node2D).global_position
	return Vector4(at.x, at.y, half, strength() * signf(float(get_meta(&"push", 1.0))))


func _process(delta: float) -> void:
	_time += delta
	($Threads as CanvasItem).modulate.a = 0.25 + 0.75 * strength()
