# No class_name: Godot learns those only when the editor has scanned the project, and a chapter must open right after an update. Use preload.
extends Node2D
## A sleeping song. Touch the bud and its seeds hang in the air along a path she must find the way through, before the light in them goes out.
## Take them all, and a creature of light crosses the forest. Never needed to go on: it is for those who want more.

const Bloom := preload("res://src/bloom.gd")

var world: Chapter
var key := ""
var creature := ""
var seconds := 9.0
var seeds := PackedVector2Array()
var done := false
var running := false
var tries := 0
var _left := 0.0
var _taken := 0
var _lights: Array[Sprite2D] = []
var _bud: Sprite2D
var _glow: Sprite2D
var _away := true                        # she must step back before trying again
var _tick := 0.0


func setup(chapter: Chapter, about: Dictionary) -> void:
	world = chapter
	key = about.key
	creature = about.creature
	seconds = about.seconds
	seeds = PackedVector2Array(about.seeds)
	position = about.at
	name = "Song_" + key
	_bud = Sprite2D.new()
	_bud.texture = load("res://assets/environment/bloom/sprouts.webp")
	_bud.hframes = 8
	_bud.frame = 7
	_bud.centered = false
	_bud.offset = Vector2(-90, -234)
	add_child(_bud)
	_glow = world.spot(Vector2.ZERO, Vector2(110, 110), Color(1.0, 0.72, 0.32, 0.55))
	_glow.get_parent().remove_child(_glow)
	add_child(_glow)
	_glow.position = Vector2(0, -100)


func wake_quietly() -> void:
	done = true
	_glow.modulate.a = 0.9


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var her := world.traveller.position
	var gap := her.distance_to(position)
	var beat := 0.5 + 0.5 * sin(t * (2.2 if not running else 7.0))
	_bud.scale = Vector2.ONE * (0.80 + (0.05 * beat if not done else 0.0))
	_bud.rotation = 0.05 * sin(t * 1.1)
	_glow.scale = Vector2.ONE * (3.6 + 1.2 * beat)
	if done: return
	if not running:
		if gap > 150.0: _away = true
		elif gap < 76.0 and _away and not world.busy and world.traveller.is_on_floor(): _begin()
		return
	_left -= delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = maxf(0.22, _left / seconds * 0.9)
		Sound.play(&"skin", 0.22, 1.5)
	var heart := her + Vector2(0, -100)
	for i in _lights.size():
		var s := _lights[i]
		if not is_instance_valid(s) or s.has_meta(&"taken"): continue
		s.scale = Vector2.ONE * (1.05 + 0.30 * sin(t * 6.0 + i)) * (0.45 + 0.55 * clampf(_left / seconds, 0.0, 1.0))
		if absf(s.position.x - heart.x) < 66.0 and absf(s.position.y - heart.y) < 104.0: _take(s)
	if running and (_left <= 0.0 or world.busy): _fail()


func _begin() -> void:
	running = true
	_away = false
	tries += 1
	_left = seconds
	_taken = 0
	_tick = 0.6
	Sound.play(&"sing", 0.5, 1.2)
	for i in seeds.size():
		var s := world.spot(seeds[i], Vector2(46, 46), Color(1.6, 1.15, 0.5, 0.0))
		_lights.append(s)
		s.create_tween().tween_property(s, ^"modulate:a", 1.0, 0.25).set_delay(i * 0.07)


func _take(s: Sprite2D) -> void:
	s.set_meta(&"taken", true)
	Sound.play(&"note", 0.65, Bloom.pitch(4 + _taken))
	Sound.play(&"note", 0.30, Bloom.pitch(9 + _taken))
	_taken += 1
	world.bloom.add(0.10)
	world.bloom.wave(s.position.x, 420.0, 1300.0)
	var t := s.create_tween().set_parallel()
	t.tween_property(s, ^"scale", Vector2.ONE * 6.0, 0.3)
	t.tween_property(s, ^"modulate:a", 0.0, 0.3)
	t.chain().tween_callback(s.queue_free)
	if _taken == seeds.size(): _complete()


func _clear() -> void:
	running = false
	for s in _lights: if is_instance_valid(s) and not s.has_meta(&"taken"):
		var t := s.create_tween()
		t.tween_property(s, ^"modulate:a", 0.0, 0.5)
		t.tween_callback(s.queue_free)
	_lights.clear()


func _fail() -> void:
	Sound.play(&"note", 0.4, Bloom.pitch(3))
	Sound.play(&"note", 0.4, Bloom.pitch(1))
	_clear()


func _complete() -> void:
	done = true
	_clear()
	world.song_done(self)
