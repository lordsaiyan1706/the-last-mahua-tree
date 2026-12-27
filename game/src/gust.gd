class_name Gust
extends Area2D
## Storm wind across a gap. It carries her when she glides with it. metadata/push: px per second at its strongest; metadata/beat: seconds.

var _time := 0.0


func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).gusts.append(self))
	body_exited.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).gusts.erase(self))


func strength() -> float: return 0.55 + 0.45 * sin(_time * TAU / float(get_meta(&"beat", 5.0)))
func force() -> float: return float(get_meta(&"push")) * strength()


func _process(delta: float) -> void:
	_time += delta
	($Threads as CanvasItem).modulate.a = 0.25 + 0.75 * strength()
