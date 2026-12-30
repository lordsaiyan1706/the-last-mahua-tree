extends "res://src/cinema.gd"
## The morning after the bloom, asked for by the project lead, 29 Dec 2026: those of light come, then Baghdev comes and sees it; then she sits down
## under the tree as on the title picture, and rests for as long as its song lasts. After that the last scene (story.gd).
## Baghdev keeps his rules (docs/characters/BAGHDEV.md, section 11): no sound, no music and no light is his; nobody goes to him; he looks and he leaves.
## So the light animals stand still and their music has gone before he comes, and the song begins only after he has left.

const Baghdev := preload("res://src/baghdev.gd")
const SEAT := 13290.0                    # where she sits: left of the trunk, looking up into it
const HIS := 14630.0                     # where he stands: on the other side of it
const HIS_WAY := 15080.0
const SONG := 76.2                       # seconds of the title song (art/studio/songs.py, "whole")
## Who comes: as light, its size, where it stays, seconds after the start, how it hovers (px), how long it takes, and what it is by day: picture, frames, size, frames at rest
const COME := [
	["bird", 0.40, Vector2(12700, -3489), 1.0, Vector2.ZERO, 5.5, "gond/peacock", 3, 0.62, [0, 0, 0, 1, 1, 0, 2, 2]],
	["butterfly", 0.42, Vector2(13960, -3900), 3.6, Vector2(46, 40), 6.0, "chapter3/bright_moth", 4, 0.42, [0, 1, 2, 3, 2, 1]],
	["fish", 0.52, Vector2(12640, -3840), 6.2, Vector2(90, 20), 6.5, "chapter2/elder", 3, 0.74, [0, 1, 2, 1]],
	["deer", 0.46, Vector2(13050, -3598), 8.8, Vector2.ZERO, 6.0, "gond/stag", 3, 1.06, [0, 0, 0, 0, 1, 1, 1, 0, 0, 2, 2, 2]]]

var baghdev: Baghdev
var _all: Array[Dictionary] = []
var _company := 0.0
var _walks := false


func play(chapter: Node) -> void:
	world = chapter
	z_index = 1
	Engine.time_scale = 1.0
	world.busy = true
	world.ask = &""
	world.traveller.held = true
	world.page.may_pause = false
	world.page.clear_title()
	world.page.bars(true)
	var she: Traveller = world.traveller
	if absf(she.position.x - SEAT) > 1100.0 or she.position.y > world.TOP + 40.0:          # a journey opened again
		she.place(Vector2(14150, world.TOP - 30.0))
		world.settle_camera()
	_look = world.focus if world.focus != Vector2.INF else world.camera.position
	_zoom = world.focus_zoom if world.focus != Vector2.INF else 0.7
	_go()


func _go() -> void:
	_move(Vector2(13400, -3790), 0.56, 6.0)
	_walks = true
	for c: Array in COME: _light_one(c)
	_company = 0.7
	await _until(4.0)
	world.page.may_skip(true)
	await _until(11.0)
	world.page.may_skip(false)
	await _until(17.5)
	if _over: return
	# everything is still, and he is there
	_company = 0.0
	world.silent = true
	world.place.wild = false
	world.place.hush(0.0, 2.5)
	await _until(20.5)
	if _over: return
	baghdev = Baghdev.new()
	world.add_child(baghdev)
	world.move_child(baghdev, world.get_node(^"Buds").get_index() + 1)          # before the bud, not behind it
	baghdev.position = Vector2(HIS_WAY, world.TOP + 1.0)
	baghdev.facing = -1.0
	baghdev.here = true
	baghdev.walking = true
	baghdev.pace = 104.0
	_move(Vector2(14060, -3640), 0.80, 6.5)
	while not _over and baghdev.position.x > HIS: await get_tree().process_frame
	if _over: return
	baghdev.walking = false
	var from := _time
	baghdev.look(&"watchful", 1.8)
	await _until(from + 1.8)
	if _over: return
	baghdev.look(&"gentle", 2.2)
	await _until(from + 4.0)
	if _over: return
	baghdev.look(&"blink", 1.0)
	await _until(from + 5.0)
	if _over: return
	baghdev.look(&"calm", 1.6)
	await _until(from + 6.4)
	if _over: return
	await baghdev.turn(1.0)
	if _over: return
	baghdev.walking = true
	await _until(_time + 3.4)
	if _over: return
	baghdev.here = false                                     # as he came
	_move(Vector2(13430, -3590), 1.0, 5.0)
	await _until(_time + 1.6)
	if _over: return
	# and she sits down
	world.traveller.resting = true
	world.silent = false
	world.place.hush(0.35, 6.0)
	await _until(_time + 1.6)
	if _over: return
	await _the_song()
	if _over: return
	_over = true
	_finish()


## One slow move in, a long rest close to her, and one slow move out until it is the picture the game began with.
func _the_song() -> void:
	var from := _time
	var lasts := SONG if Sound.music_on else 24.0            # without music nobody has to sit through its length
	Sound.play(&"whole", 0.85)
	_move(Vector2(SEAT + 60.0, -3530), 1.62, lasts * 0.24)
	await _until(from + lasts * 0.30)
	if _over: return
	_go_to("butterfly", Vector2(SEAT + 200.0, -3625), 0.5, 6.0)          # one of them comes to look at her
	await _until(from + lasts * 0.44)
	if _over: return
	_move(Vector2(SEAT + 110.0, -3600), 1.30, lasts * 0.16)
	await _until(from + lasts * 0.56)
	if _over: return
	_go_to("butterfly", Vector2(13940, -3930), 1.0, 9.0)
	_move(Vector2(13260, -3760), 0.72, lasts * 0.34)
	await _until(from + lasts * 0.80)
	if _over: return
	for a in _all: _tween(a.day, ^"modulate:a", 0.0, lasts * 0.14)          # they go into the morning
	await _until(from + lasts - 3.0)
	if _over: return
	world.page.fade(1.0, 3.0)
	await _until(from + lasts + 0.5)


## Out of the far land, in a wide bow, to its place.
func _light_one(c: Array) -> void:
	await _until(c[3])
	if _over: return
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/bloom/%s.webp" % c[0])
	s.scale = Vector2.ONE * c[1]
	s.modulate = Color(1.35, 1.15, 0.85, 0.0)
	world.add_child(s)
	world.move_child(s, world.get_node(^"Path").get_index() + 1)
	var day := Sprite2D.new()                                # its own colours, once it is here
	day.texture = load("res://assets/environment/%s.webp" % c[6])
	day.hframes = c[7]
	day.scale = Vector2.ONE * c[8]
	day.modulate.a = 0.0
	world.add_child(day)
	world.move_child(day, s.get_index() + 1)
	var from := Vector2(11300, float(c[2].y) - 420.0)
	var one := {name = c[0], s = s, day = day, size = 1.0, rest = c[9], at = from, sway = c[4], off = randf() * 9.0}
	_all.append(one)
	_tween(s, ^"modulate:a", 0.92, 2.0)
	var bow := (from + (c[2] as Vector2)) * 0.5 + Vector2(120, 330)
	var t := create_tween()
	t.tween_method(func(v: float) -> void: one.at = from.lerp(bow, v).lerp(bow.lerp(c[2], v), v), 0.0, 1.0, c[5]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(day, ^"modulate:a", 1.0, 1.6)
	t.parallel().tween_property(s, ^"modulate:a", 0.0, 2.6)
	Sound.play_at(&"wings", world.camera.position + Vector2(-500, -100), 0.22, randf_range(0.8, 1.0))


func _go_to(who: String, to: Vector2, size: float, seconds: float) -> void:
	for a in _all:
		if a.name != who: continue
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_method(func(v: Vector2) -> void: a.at = v, a.at, to, seconds)
		t.tween_method(func(v: float) -> void: a.size = v, a.size, size, seconds)


func frame(delta: float) -> void:
	_time += delta
	world._time += delta
	world.page.hint = &""
	world.page.petals(0.0, Traveller.PETALS, false)
	world.focus = _look
	world.focus_zoom = _zoom
	world._look_slow = 2.4
	Sound.company = -1.0 if world.silent else 0.0
	_walk_her()
	for a in _all:
		var s: Sprite2D = a.s
		var was := s.position
		var sway: Vector2 = a.sway
		s.position = (a.at as Vector2) + Vector2(sin(_time * 0.55 + a.off) * sway.x, sin(_time * 1.1 + a.off) * sway.y)
		if was != Vector2.ZERO and a.name in ["bird", "fish"] and absf(s.position.x - was.x) > 0.25: s.flip_h = s.position.x < was.x
		var day: Sprite2D = a.day
		if not day.has_meta(&"size"): day.set_meta(&"size", day.scale.y)
		day.scale = Vector2.ONE * float(day.get_meta(&"size")) * a.size
		day.position = s.position
		day.flip_h = s.flip_h
		var rests: Array = a.rest
		day.frame = rests[int(_time * (7.0 if a.name == "butterfly" else (3.0 if a.name == "fish" else 0.8)) + a.off) % rests.size()]
	world._colour(delta)
	world._glow_of_things(delta)
	world._beds()
	Sound.bed(&"spirit", 0.55 * _company)
	world._hour(delta)
	world.finish_frame(delta)


## She goes round to her place by herself, turns to the tree, and stays.
func _walk_her() -> void:
	var she: Traveller = world.traveller
	if not _walks: return
	var gap: float = SEAT - 14.0 - she.position.x
	if absf(gap) > 12.0 and she.lead * gap >= 0.0: she.lead = signf(gap) * clampf(absf(gap) / 160.0, 0.22, 0.42)
	else:
		_walks = false
		she.lead = 0.0
		she.facing = 1.0


func _skip() -> void:
	_over = true
	world.page.quiet()
	await world.page.fade(1.0, 0.35)
	Sound.hush()
	_finish()


func _finish() -> void:
	for a in _all: a.s.queue_free(); a.day.queue_free()
	_all.clear()
	if is_instance_valid(baghdev): baghdev.queue_free()
	world.traveller.lead = 0.0
	Sound.bed(&"spirit", 0.0)
	world.page.skip_gone()
	world.morning_over()
	queue_free()
