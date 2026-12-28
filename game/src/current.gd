class_name Current
extends Area2D
## A stream inside the water that pushes her. metadata/push: px per second.

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).currents.append(self))
	body_exited.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).currents.erase(self))
