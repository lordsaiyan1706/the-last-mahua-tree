# No class_name on purpose: see bloom.gd.
extends StaticBody2D
## A bough that is only there while light touches it. In the dark a few dots remember where it was. metadata/half: half its width.
## metadata/shy: the other way round. It is there only while NO light touches it.
## metadata/far: too far gone for her own glow; it answers only the light she sends, or the bud that light wakes.

var world: Node2D                        # answers lit(from, to): 0..1
var seen := 0.0                          # 0 gone, 1 wood
var _was := false


func _ready() -> void: _show()


func _physics_process(delta: float) -> void:
	if world == null: return
	var h: float = get_meta(&"half")
	var l: float = world.call(&"lit_by", position - Vector2(h, 0), position + Vector2(h, 0)) if world.has_method(&"lit_by") else world.call(&"lit", position - Vector2(h, 0), position + Vector2(h, 0), has_meta(&"far"))
	var there := (l > 0.15) != has_meta(&"shy")
	seen = move_toward(seen, 1.0 if there else 0.0, delta * (7.0 if there else (2.6 if has_meta(&"shy") else 1.5)))
	_show()


func _show() -> void:
	var there := seen > 0.35
	if there != _was or not has_meta(&"set"):
		set_meta(&"set", true)
		if there and not _was and world != null: Sound.play_at(&"rustle", global_position, 0.18, 1.4, 3, 700.0)
		_was = there
		($Shape as CollisionPolygon2D).set_deferred(&"disabled", not there)
	($Wood as Sprite2D).modulate.a = smoothstep(0.2, 0.9, seen)
	($Dots as Sprite2D).modulate.a = (1.0 - 0.8 * seen if has_meta(&"shy") else 1.0) * 0.26 + 0.10 * sin(Time.get_ticks_msec() * 0.0016 + position.x) + 0.9 * seen * (1.0 - seen) * 2.0
