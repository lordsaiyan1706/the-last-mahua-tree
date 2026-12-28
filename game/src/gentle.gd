extends Sprite2D
## One of the forest's own, painted after Gond art (art/studio/gond.py). Frames: 0 at rest, 1 looking up, 2 busy.
## It lives beside her: looks up when she comes, never runs, never blocks the way. metadata/roam: how far a slow one ambles.

const NOTICE := 430.0
var _t := randf() * 9.0
var _busy := randf_range(1.0, 5.0)
var _home := 0.0
var _way := 1.0
var _tall := 1.0
var _roam := 0.0


func _ready() -> void:
	_home = position.x
	_tall = scale.y
	_roam = get_meta(&"roam", 0.0)


func _process(delta: float) -> void:
	_t += delta
	var she: Node2D = get_tree().current_scene.get(&"traveller")
	if she == null: return
	var gap := she.position.x - position.x
	if absf(gap) > 2400.0: return                       # nobody sees it
	scale.y = _tall * (1.0 + 0.008 * sin(_t * 1.9))
	_busy -= delta
	if _busy < -1.7: _busy = randf_range(2.5, 7.0)
	if absf(gap) < NOTICE and absf(she.position.y - position.y) < 420.0:
		frame = 1 if fmod(_t, 4.6) > 0.16 else 0
		return
	if _roam > 0.0:
		position.x += _way * 11.0 * delta
		if absf(position.x - _home) > _roam: _way = -signf(position.x - _home)
		scale.x = absf(scale.x) * _way
		frame = int(_t * 2.0) % 2
	else: frame = 2 if _busy < 0.0 else 0
