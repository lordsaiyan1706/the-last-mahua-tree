class_name Updraft
extends Area2D
## Warm air that carries her while she glides.

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).drafts.append(self))
	body_exited.connect(func(b: Node2D) -> void: if b is Traveller: (b as Traveller).drafts.erase(self))
