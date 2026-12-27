extends Node
## All sound goes through here: short sounds by name, and beds that fade in and out as places change.

const FOLDER := "res://assets/sound/"
const BEDS: Array[StringName] = [&"forest", &"lonely", &"deep", &"chase", &"fade", &"breath", &"cloth", &"rolling", &"river", &"rapids", &"falls", &"under", &"battle", &"storm", &"gallop", &"morning", &"insects", &"leaves", &"dark", &"theme"]
const MUSIC: Array[StringName] = [&"prologue", &"story_2", &"story_3", &"story_4"]      # heard in the cinematics only: in play the forest does the talking
const LEVELS := [0.6, 0.25, 0.0]
const NAMES := ["on", "quiet", "off"]

var level := 0
var under_water := false                 # everything sounds far away with her head under
var alive := 1.0                         # how much of the forest around her has its colour back: grey is wind, colour is birds
var stir := 0.0                          # how well she moves: the leaves answer
var night := 0.0                         # birds sleep, crickets do not
var _muffle: AudioEffectLowPassFilter
var _teller: AudioStreamPlayer            # the storyteller of the opening
var _music: AudioStreamPlayer            # what steps back while he speaks
var _music_level := 1.0
var _aside := 0.0
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _beds := {}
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
	for i in 16:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voices.append(v)
	_teller = AudioStreamPlayer.new()
	add_child(_teller)
	for bed in BEDS:
		var p := AudioStreamPlayer.new()
		p.stream = _loop(bed)
		p.volume_db = -80.0
		add_child(p)
		_beds[bed] = p
		_want[bed] = 0.0
	var f := ConfigFile.new()
	if f.load("user://settings.cfg") == OK: level = clampi(f.get_value("sound", "level", 0), 0, 2)
	_apply()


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
	var v := _voices[_next]
	_next = (_next + 1) % _voices.size()
	v.stream = _stream(sound if of == 0 else StringName("%s_%d" % [sound, randi() % of]))
	v.volume_db = linear_to_db(volume)
	v.pitch_scale = pitch
	v.play()
	if sound in MUSIC:
		_music = v
		_music_level = volume
	elif v == _music: _music = null


## The scene is over: its music goes, and the forest is alone again.
func music_away(seconds: float) -> void:
	if _music == null: return
	var v := _music
	_music = null
	var t := create_tween()
	t.tween_property(v, ^"volume_db", -60.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(v.stop)


## The storyteller. Music steps back for as long as he is speaking.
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
	for b in BEDS: _want[b] = 0.0


## Stops short sounds that are still ringing (a skipped opening).
func hush() -> void:
	_teller.stop()
	for v in _voices: v.stop()


## A place asks for "forest" or "lonely"; what is heard of it depends on how much has come back to life.
func _wish(b: StringName) -> float:
	var place: float = _want[&"forest"] + 0.5 * alive * _want[&"lonely"]
	match b:
		&"forest": return _want[b] * (0.12 + 0.28 * alive)
		&"lonely": return _want[b] * (1.0 - 0.6 * alive) + _want[&"forest"] * (1.0 - alive) * 0.85
		&"morning": return place * alive * (0.62 + 0.38 * stir) * (1.0 - night)
		&"insects": return place * maxf(alive, night) * (0.30 + 0.45 * night)
		&"dark": return place * night * 0.9
		&"leaves": return place * (0.10 + 0.22 * alive + 0.45 * stir)
	return _want[b]


func _process(delta: float) -> void:
	_muffle.cutoff_hz = lerpf(_muffle.cutoff_hz, 700.0 if under_water else 20500.0, 1.0 - exp(-(9.0 if under_water else 4.0) * delta))
	var speaking := _teller.playing and _teller.get_playback_position() < _teller.stream.get_length() - 2.4       # the rest is echo
	_aside = move_toward(_aside, 1.0 if speaking else 0.0, delta * (2.5 if speaking else 0.8))
	if _music != null: _music.volume_db = linear_to_db(_music_level * (1.0 - 0.80 * _aside))
	for b in BEDS:
		var p: AudioStreamPlayer = _beds[b]
		var now := db_to_linear(p.volume_db) if p.playing else 0.0
		var quick := 5.0 if b in [&"cloth", &"rolling", &"breath"] else 1.1
		var goal := _wish(b)
		now = move_toward(now, goal, delta * quick * maxf(0.3, absf(goal - now)))
		if p.stream == null: continue
		if now > 0.002:
			if not p.playing: p.play(0.0)
			p.volume_db = linear_to_db(now)
		elif p.playing: p.stop()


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
