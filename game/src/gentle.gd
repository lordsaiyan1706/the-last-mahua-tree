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
## The voice of the one you see: sound, how many takes, how loud, how high. The others keep still, as they do.
const VOICE := {"langur": [&"langur", 3, 0.42, 1.0], "peacock": [&"peafowl", 2, 0.36, 1.0], "stag": [&"snort", 3, 0.30, 0.9], "fawn": [&"deer_call", 4, 0.34, 1.12], "finch": [&"song", 3, 0.24, 1.0], "parrot": [&"song", 3, 0.22, 1.12]}
static var _spoke := -100000             # they do not talk over each other
var _voice: Array = []
var _met := false
var _start := 0.0                        # it has just been startled


func _ready() -> void:
	_home = position.x
	_tall = scale.y
	_roam = get_meta(&"roam", 0.0)
	if texture != null: _voice = VOICE.get(texture.resource_path.get_file().get_basename(), [])


func _process(delta: float) -> void:
	_t += delta
	var she: Node2D = get_tree().current_scene.get(&"traveller")
	if she == null: return
	var gap := she.position.x - position.x
	if absf(gap) > 2400.0: return                       # nobody sees it
	scale.y = _tall * (1.0 + 0.008 * sin(_t * 1.9))
	_busy -= delta
	_start = maxf(0.0, _start - delta)
	var place: Node = get_tree().current_scene.get(&"place")
	if place != null and place.wild: _live(place, she, gap)
	if _start > 0.0: frame = 1; return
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


## It answers her: a call when she first comes near, a start when she lands hard or strikes close by.
func _live(place: Node, she: Node2D, gap: float) -> void:
	var close := absf(gap) < NOTICE and absf(she.position.y - position.y) < 420.0
	if close and not _met:
		_met = true
		var now := Time.get_ticks_msec()
		if not _voice.is_empty() and place.life > 0.7 and now - _spoke > (26000 if place.spare else 9000) and (not place.spare or place.may_speak(7.0)):
			_spoke = now
			Sound.play_at(_voice[0], position + Vector2(0, -80), _voice[2], _voice[3] * randf_range(0.96, 1.04), _voice[1])
	elif absf(gap) > 1500.0: _met = false
	var thump: Vector4 = get_tree().current_scene._thump
	if close and _start <= 0.0 and thump.z < 0.05 and thump.w > 0.55:
		_start = 0.9
		var t := create_tween()
		t.tween_property(self, ^"offset:y", offset.y - 26.0, 0.09).set_ease(Tween.EASE_OUT)
		t.tween_property(self, ^"offset:y", offset.y, 0.16).set_ease(Tween.EASE_IN)
