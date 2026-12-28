extends Node
## All sound goes through here: short sounds by name, and beds that fade in and out as places change.

const FOLDER := "res://assets/sound/"
const BEDS: Array[StringName] = [&"mist", &"forest", &"lonely", &"deep", &"chase", &"fade", &"breath", &"cloth", &"rolling", &"river", &"rapids", &"falls", &"under", &"battle", &"storm", &"gallop", &"morning", &"insects", &"leaves", &"dark", &"theme", &"spirit", &"dance", &"ride"]
const SONGS: Array[StringName] = [&"theme", &"dance", &"ride"]      # the lead's songs (art/studio/songs.py): the title and the last morning, the village remembered, the two great rides. "spirit" comes by itself
const MUSIC: Array[StringName] = [&"prologue", &"story_2", &"story_3", &"story_4", &"story_5", &"story_6", &"story_7"]      # made of the same songs, for the scenes that play by themselves. Walking through the forest she hears the forest
const LINGER := 13.0                     # seconds
const LEVELS := [0.6, 0.25, 0.0]
const NAMES := ["on", "quiet", "off"]

var hush_in := 34.0                      # seconds until the jungle next holds its breath
var _quiet := 0.0                        # 0 as usual, 1 holding it
var _ting_in := 5.0
var _far_in := 14.0
var _last_ting := 3
var level := 0
var under_water := false                 # everything sounds far away with her head under
var alive := 1.0                         # how much of the forest around her has its colour back: grey is wind, colour is birds
var stir := 0.0                          # how well she moves: the leaves answer
var company := 0.0                       # a being of light is near: 0..1. Below 0: not even an echo of music
var _stays := 0.0                        # it lingers when they have gone
var _with := 0.0
var night := 0.0                         # birds sleep, crickets do not
var _muffle: AudioEffectLowPassFilter
var _teller: AudioStreamPlayer            # the storyteller of the opening
var _music: AudioStreamPlayer            # what steps back while he speaks
var _aside := 0.0
var _world := 0
var _soon := 0.0                         # seconds in which he is about to begin
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _song: AudioStreamPlayer             # the music of the scenes
var _song_fade: Tween
var _beds := {}
var _loud := {}                          # how loud each bed is now, 0..1
var _tap := {}                           # bed, or "Song" -> what turns its channel up and down
var _want := {}
var _cache := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = 20500.0
	AudioServer.add_bus_effect(0, _muffle)
	var limit := AudioEffectHardLimiter.new()        # many things at once must never crackle
	limit.ceiling_db = -1.5
	AudioServer.add_bus_effect(0, limit)
	AudioServer.add_bus()                            # everything but the storyteller, so that all of it can step back for him
	_world = AudioServer.bus_count - 1
	AudioServer.set_bus_name(_world, &"World")
	AudioServer.set_bus_send(_world, &"Master")
	for i in 24:
		var v := AudioStreamPlayer.new()
		v.bus = &"World"
		add_child(v)
		_voices.append(v)
	_teller = AudioStreamPlayer.new()
	add_child(_teller)
	_song = AudioStreamPlayer.new()
	_song.bus = _new_channel(&"Song")
	add_child(_song)
	for bed in BEDS:
		var p := AudioStreamPlayer.new()
		p.stream = _loop(bed)
		p.bus = _new_channel(bed)
		_loud[bed] = 0.0
		add_child(p)
		_beds[bed] = p
		_want[bed] = 0.0
	var f := ConfigFile.new()
	if f.load("user://settings.cfg") == OK: level = clampi(f.get_value("sound", "level", 0), 0, 2)
	_apply()


## NEVER change the volume of a sound that is playing (its player's volume_db). Godot's mixer runs beside the game, and if another sound begins or ends at
## that moment it reads memory that is gone, and the whole game falls over (docs/KNOWN_ISSUES.md). Turn its tap instead: that is safe, and glides as smoothly.
func _new_channel(what: StringName) -> StringName:
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, what)
	AudioServer.set_bus_send(AudioServer.bus_count - 1, &"World")
	_tap[what] = AudioEffectAmplify.new()
	AudioServer.add_bus_effect(AudioServer.bus_count - 1, _tap[what])
	return what


func _loop(bed: StringName) -> AudioStream:
	var stream := _stream(bed) as AudioStreamOggVorbis
	if stream != null: stream.loop = true
	return stream


## After new sounds have been prepared.
func reload() -> void:
	for sound: StringName in _cache.keys() + BEDS: _cache[sound] = ResourceLoader.load(FOLDER + sound + ".ogg", "", ResourceLoader.CACHE_MODE_REPLACE)
	for bed in BEDS:
		(_beds[bed] as AudioStreamPlayer).stop()
		(_beds[bed] as AudioStreamPlayer).stream = _loop(bed)


func _stream(sound: StringName) -> AudioStream:
	if not _cache.has(sound): _cache[sound] = load(FOLDER + sound + ".ogg")
	return _cache[sound]


## of: how many numbered versions exist (step_0, step_1, ...); one is picked.
func play(sound: StringName, volume := 1.0, pitch := 1.0, of := 0) -> void:
	var v := _song
	if sound in MUSIC:
		if _song_fade != null: _song_fade.kill()
		_song.stop()
		_tap[&"Song"].volume_db = 0.0
		_music = _song
	else:
		v = _voices[_next]
		_next = (_next + 1) % _voices.size()
	v.stream = _stream(sound if of == 0 else StringName("%s_%d" % [sound, randi() % of]))
	v.volume_db = linear_to_db(volume)
	v.pitch_scale = pitch
	v.play()


## The scene is over: its music goes, and the forest is alone again.
func music_away(seconds: float) -> void:
	if _music == null: return
	_music = null
	_song_fade = create_tween()
	_song_fade.tween_property(_tap[&"Song"], ^"volume_db", -60.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_song_fade.tween_callback(_song.stop)


## The storyteller. All else steps back for as long as he is speaking.
func make_way(seconds: float) -> void: _soon = seconds


func speak(line: StringName) -> void:
	if not ResourceLoader.exists(FOLDER + line + ".ogg"): return          # not recorded yet: the words are on the screen
	_teller.stream = _stream(line)
	_teller.play()


func bed(sound: StringName, volume: float) -> void: _want[sound] = volume


func silence() -> void:
	under_water = false
	alive = 1.0
	stir = 0.0
	night = 0.0
	company = 0.0
	_stays = 0.0
	_with = 0.0
	for b in BEDS: _want[b] = 0.0


## Stops short sounds that are still ringing (a skipped opening).
func hush() -> void:
	_teller.stop()
	_soon = 0.0
	for v in _voices: v.stop()
	_song.stop()
	_music = null


## A place asks for "forest" or "lonely"; what is heard of it depends on how much has come back to life.
func _wish(b: StringName) -> float:
	var place: float = _want[&"forest"] + 0.5 * alive * _want[&"lonely"]
	var held := (1.0 - 0.80 * _quiet) * (1.0 - 0.70 * _with)          # the birds listen too
	match b:
		&"mist": return minf(1.0, place * 1.5) * (0.62 + 0.25 * _quiet) * (1.0 - 0.5 * _with)
		&"forest": return _want[b] * (0.07 + 0.16 * alive) * held
		&"lonely": return (_want[b] * (1.0 - 0.6 * alive) + _want[&"forest"] * (1.0 - alive) * 0.85) * 0.55 * held
		&"morning": return place * alive * (0.30 + 0.26 * stir) * (1.0 - night) * held
		&"insects": return place * maxf(alive, night) * (0.15 + 0.30 * night) * held
		&"dark": return place * night * 0.75 * held
		&"leaves": return place * (0.08 + 0.14 * alive + 0.36 * stir) * held
		&"spirit": return 1.15 * _with
	return _want[b]


func _process(delta: float) -> void:
	_muffle.cutoff_hz = lerpf(_muffle.cutoff_hz, 700.0 if under_water else 20500.0, 1.0 - exp(-(9.0 if under_water else 4.0) * delta))
	var speaking := _teller.playing and _teller.get_playback_position() < _teller.stream.get_length() - 0.1
	_soon = maxf(0.0, _soon - delta)
	if _music != null and not _music.playing: _music = null                  # it came to its own end
	speaking = speaking or _soon > 0.0
	_aside = move_toward(_aside, 1.0 if speaking else 0.0, delta * (2.5 if speaking else 0.8))
	AudioServer.set_bus_volume_db(_world, -21.0 * _aside)
	_company(delta)
	_small_hours(delta)
	for b in BEDS:
		var p: AudioStreamPlayer = _beds[b]
		var now: float = _loud[b] if p.playing else 0.0
		var quick := 5.0 if b in [&"cloth", &"rolling", &"breath", &"chase", &"fade", &"battle", &"gallop"] else 0.42      # places melt into one another
		var goal := _wish(b)
		now = move_toward(now, goal, delta * quick * maxf(0.3, absf(goal - now)))
		if p.stream == null: continue
		if now > 0.002:
			_tap[b].volume_db = linear_to_db(now)
			if not p.playing: p.play(0.0)
		elif p.playing: p.stop()
		_loud[b] = now


## The only music in play. It comes with a being of light and stays for a phrase after it; danger, a scene and silence send it away.
func _company(delta: float) -> void:
	if company > 0.05: _stays = LINGER
	elif not get_tree().paused: _stays = maxf(0.0, _stays - delta)
	if company < 0.0 or _music != null or _teller.playing or _want[&"battle"] + _want[&"chase"] + _want[&"gallop"] + _singing() > 0.05: _stays = 0.0
	_with = maxf(company, 0.75) if _stays > 0.0 else 0.0


func _singing() -> float: return _want[&"theme"] + _want[&"dance"] + _want[&"ride"]


## The small things: a ting in the fog now and then, something far away, and the moments when everything holds its breath.
func _small_hours(delta: float) -> void:
	var place := maxf(_want[&"forest"], _want[&"lonely"])
	hush_in -= delta
	_quiet = move_toward(_quiet, 1.0 if hush_in < 0.0 and hush_in > -7.0 else 0.0, delta * 0.45)
	if hush_in < -11.0: hush_in = randf_range(38.0, 75.0)
	if place < 0.05 or _want[&"battle"] + _want[&"chase"] + _want[&"gallop"] + _singing() > 0.05 or (_teller.playing or _music != null) or get_tree().paused: return
	_ting_in -= delta * (1.0 + 0.8 * alive)
	if _ting_in < 0.0:
		_ting_in = randf_range(5.0, 13.0)
		_tings(1 if randf() < 0.55 else randi_range(2, 3), 0.13 + 0.05 * randf())
	_far_in -= delta
	if _far_in < 0.0:
		_far_in = randf_range(19.0, 42.0)
		play(&"far", randf_range(0.10, 0.22), randf_range(0.88, 1.08), 5)


## One to three drops, each near the last, never in time.
func _tings(n: int, volume: float) -> void:
	for i in n:
		_last_ting = clampi(_last_ting + [-2, -1, 1, 2][randi() % 4], 0, 7)
		play(StringName("ting_%d" % _last_ting), volume * (1.0 - 0.22 * i))
		await get_tree().create_timer(randf_range(0.28, 0.95)).timeout


## Something gave way to her: a flower let go, a light took. The fog answers.
func answer(volume := 0.26) -> void: _tings(2, volume)


func next_level() -> String:
	level = (level + 1) % 3
	_apply()
	var f := ConfigFile.new()
	f.load("user://settings.cfg")
	f.set_value("sound", "level", level)
	f.save("user://settings.cfg")
	return NAMES[level]


func _apply() -> void:
	AudioServer.set_bus_mute(0, level == 2)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, LEVELS[level])))
