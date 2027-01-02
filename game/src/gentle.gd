extends Sprite2D
## One of the forest's own, painted after Gond art (art/studio/gond.py). Frames: 0 at rest, 1 looking up, 2 busy.
## It lives here (0.84): who comes quietly may come close, who runs or strikes sends it away, each in its own manner. It is back when she has been gone for a while. It never blocks the way. metadata/roam: how far a slow one ambles.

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
## How it goes: in leaps (how far, how high, how long one takes, how many), on wings, or a few quick steps aside. Who is not named here stays: a peacock shivers its fan, a tortoise draws itself in.
const GOES := {"langur": [215.0, 120.0, 0.40, 4], "stag": [300.0, 92.0, 0.46, 5], "fawn": [200.0, 74.0, 0.36, 6], "porcupine": [34.0, 5.0, 0.15, 9]}
const BIRD := "chapter1/birds.webp"
const WINGS := {"finch": Color(1.5, 0.85, 0.45), "parrot": Color(0.75, 1.5, 0.65), "kingfisher": Color(0.6, 0.95, 1.7), "owl": Color(1.35, 1.0, 0.75)}
var _kind := ""
var _away := false
var _still := 0.0                        # how long she has been far away
var _at := Vector2.ZERO
var _as := []                            # how it looked: picture, frames, offset, size
var _alarm := 0.0
var _guest := false


func _ready() -> void:
	_home = position.x
	_tall = scale.y
	_roam = get_meta(&"roam", 0.0)
	if texture != null: _kind = texture.resource_path.get_file().get_basename()
	_at = position
	_as = [texture, hframes, offset, scale]
	if texture != null: _voice = VOICE.get(texture.resource_path.get_file().get_basename(), [])


func _process(delta: float) -> void:
	_t += delta
	var she: Node2D = get_tree().current_scene.get(&"traveller")
	if she == null: return
	var gap := she.position.x - position.x
	if _away:
		_still = _still + delta if absf(she.position.x - _at.x) > 2100.0 else 0.0
		if _still > 6.0 and not visible: _come_back()
		return
	if absf(gap) > 2400.0: return                       # nobody sees it
	scale.y = _tall * (1.0 + 0.008 * sin(_t * 1.9))
	if _guest: return                                    # it eats out of her hand (basket.gd)
	_busy -= delta
	_start = maxf(0.0, _start - delta)
	var place: Node = get_tree().current_scene.get(&"place")
	if place != null and place.wild: _live(place, she, gap)
	_afraid(she, gap, delta)
	if _away: return
	if _kind == "peacock" and absf(gap) < NOTICE: scale.x = signf(scale.x) * absf(_as[3].x) * (1.0 + 0.018 * sin(_t * 46.0) * smoothstep(0.2, 0.8, sin(_t * 1.3)))          # the fan rattles
	if _kind == "tortoise": scale.y = _tall * (1.0 - 0.13 * smoothstep(330.0, 170.0, absf(gap))); if absf(gap) < 300.0: frame = 0; return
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


## Quiet steps are let near. Running, a hard landing or a struck staff is not.
func _afraid(she: Node2D, gap: float, delta: float) -> void:
	if not (_kind in GOES or _kind in WINGS) or absf(she.position.y - position.y) > 380.0: return
	var place: Node = get_tree().current_scene.get(&"place")
	if place == null or get_tree().current_scene.get(&"busy") or not place.wild: return
	var fast := clampf(absf(she.velocity.x) / 430.0, 0.0, 1.3)
	var thump: Vector4 = get_tree().current_scene._thump
	var near := lerpf(125.0, 340.0, fast) + (160.0 if thump.z < 0.1 and thump.w > 0.5 else 0.0)
	var basket: Node = get_tree().current_scene.get(&"basket")          # flowers in her basket: it smells them, and lets her nearer, if she does not run (0.90)
	if basket != null and _kind in basket.EATS and basket.has() >= basket.MEAL and fast < 0.78: near *= 0.42
	if basket != null and basket.guest == self and fast < 0.78: _alarm = 0.0; return
	_alarm = maxf(0.0, _alarm + delta if absf(gap) < near else _alarm - delta * 0.5)
	if _alarm > 0.16: _flee(-signf(gap) if gap != 0.0 else 1.0)


func _flee(way: float) -> void:
	_away = true
	_still = 0.0
	if _kind in WINGS: _fly(way); return
	var g: Array = GOES[_kind]
	var world := get_tree().current_scene
	if _kind == "langur": Sound.play_at(&"langur_flee", position + Vector2(0, -80), 0.62, randf_range(0.95, 1.05), 3)
	elif _kind != "porcupine": Sound.play_at(&"snort", position + Vector2(0, -80), 0.4, 1.0 if _kind == "stag" else 1.25, 3)
	frame = 1
	scale = Vector2(absf(_as[3].x) * way, _tall * 0.86)                     # it gathers itself
	await get_tree().create_timer(0.13, false).timeout
	if not is_inside_tree(): return
	var from := position
	for i in int(g[3]):
		var to := Vector2(from.x + way * g[0], from.y)
		var ground: float = world.on_land(to.x) if world.has_method(&"on_land") else from.y
		var last := i == int(g[3]) - 1
		var open := world.has_method(&"on_land")
		for k in 4:                                                         # a bank may be leapt, a wall not, and no gap
			var here: float = world.on_land(from.x + (to.x - from.x) * (k + 1) * 0.25) if open else from.y
			if absf(here + 5.0 - from.y) > 70.0: open = false
		if open: to.y = ground + 5.0
		else: last = true; to = from + Vector2(way * 46.0, -12.0)          # it goes in among the trees here
		if _kind != "porcupine": Sound.play_at(&"deer_step" if _kind in ["stag", "fawn"] else &"rustle", position, 0.42, randf_range(0.9, 1.1), 5 if _kind in ["stag", "fawn"] else 0)
		if i == 0 and world.has_method(&"_puff"): world._puff(position, -way, 0.5)
		if last and _kind == "langur": to += Vector2(0, -430.0)                # up a trunk, and gone among the leaves
		var t := 0.0
		while t < 1.0:
			await get_tree().process_frame
			if not is_inside_tree(): return
			t = minf(1.0, t + get_process_delta_time() / (float(g[2]) * (1.5 if last and _kind == "langur" else 1.0)))
			var up: float = 4.0 * t * (1.0 - t)
			position = from.lerp(to, t) + Vector2(0, -up * float(g[1]))
			rotation = way * lerpf(-0.24, 0.26, t) * (1.0 if _kind != "porcupine" else 0.15)          # nose up as it rises, down as it comes to earth
			var squash := 1.0 + 0.10 * up - 0.13 * (smoothstep(0.86, 1.0, t) + 1.0 - smoothstep(0.0, 0.14, t)) * 0.5
			scale = Vector2(absf(_as[3].x) * way / squash, _tall * squash)
			if last and _kind != "langur": scale *= 1.0 - 0.22 * t          # away from her, into the forest
			if last: modulate.a = 1.0 - smoothstep(0.35, 1.0, t)
		from = to
		if last: break
	hide()
	rotation = 0.0


func _fly(way: float) -> void:
	Sound.play_at(&"wings", position, 0.55, 0.75 if _kind == "owl" else randf_range(0.95, 1.15))
	var size: float = 0.62 if _kind != "owl" else 0.95
	texture = load("res://assets/environment/%s" % BIRD)
	hframes = 4
	offset = Vector2(-50, -73)
	scale = Vector2(size * way, size)
	modulate = WINGS[_kind]
	var pace := Vector2(way * 230.0, -210.0)
	var t := 0.0
	while t < 4.5:
		await get_tree().process_frame
		if not is_inside_tree(): return
		var d := get_process_delta_time()
		t += d
		frame = [1, 2, 3, 2][int(t * (10.0 if _kind == "owl" else 16.0)) % 4]
		pace.y += (sin(t * 5.0) * 220.0 - 40.0) * d
		pace.x *= 1.0 + 0.35 * d
		position += pace * d
		rotation = clampf(atan2(pace.y, absf(pace.x)), -0.5, 0.5) * 0.6 * way
	hide()
	rotation = 0.0


func _come_back() -> void:
	texture = _as[0]
	hframes = _as[1]
	offset = _as[2]
	scale = _as[3]
	position = _at
	modulate = Color.WHITE
	_alarm = 0.0
	frame = 0
	show()
	_away = false
