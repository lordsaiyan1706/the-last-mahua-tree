# No class_name on purpose: see bloom.gd.
extends Node2D
## A picture of something that stands in both times and only looks different (the tower in Chapter 5). metadata/then: how it looked then. Nothing of the other time shows through.

var world: Node2D


func _ready() -> void: _process(0.0)
func _process(_delta: float) -> void:
	var p: float = smoothstep(0.05, 0.95, world.get(&"past")) if world != null else 0.0
	visible = p > 0.0 if get_meta(&"then") else p < 1.0
	modulate.a = 1.0 if p <= 0.0 or p >= 1.0 else (minf(1.0, p * 1.6) if get_meta(&"then") else minf(1.0, (1.0 - p) * 1.6))
