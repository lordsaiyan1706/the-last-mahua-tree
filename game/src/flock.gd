# No class_name on purpose: see bloom.gd.
extends Node2D
## Birds that burst up and are gone: fleeing something, or only startled. They cross the picture once and leave nothing behind.

var _birds: Array[Dictionary] = []
var _t := 0.0


## at: where they rise. way: where to (px/s). wide: over what width they rise.
func rise(at: Vector2, way: Vector2, many: int, wide := 700.0, loud := 0.8) -> void:
	var picture: Texture2D = load("res://assets/environment/chapter1/birds.webp")
	for i in many:
		var s := Sprite2D.new()
		s.texture = picture
		s.hframes = 4
		s.scale = Vector2.ONE * randf_range(0.55, 0.92)
		s.flip_h = way.x < 0.0
		s.position = at + Vector2(randf_range(-wide, wide) * 0.5, randf_range(-30, 60))
		s.modulate = Color(0.7, 0.66, 0.62, 0.0)
		add_child(s)
		_birds.append({s = s, wait = randf_range(0.0, 0.9), speed = way * Vector2(randf_range(0.75, 1.25), randf_range(0.6, 1.4)), beat = randf_range(13.0, 19.0), off = randf() * 9.0})
	Sound.play_at(&"flock", at, loud, randf_range(0.95, 1.05), 3, 2000.0)


func _process(delta: float) -> void:
	_t += delta
	for b in _birds:
		if _t < b.wait: continue
		var s: Sprite2D = b.s
		var t: float = _t - b.wait
		s.modulate.a = minf(1.0, t * 5.0) * (1.0 - smoothstep(3.6, 4.6, t))
		s.frame = [1, 2, 3, 2][int(t * b.beat + b.off) % 4]
		var v: Vector2 = b.speed + Vector2(0.0, sin(t * 4.0 + b.off) * 130.0)
		s.position += v * delta
		s.rotation = clampf(v.y / maxf(1.0, absf(v.x)), -0.6, 0.6) * signf(v.x) * 0.6
	if _t > 6.0: queue_free()
