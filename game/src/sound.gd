extends Node
## All sound goes through here: short sounds by name, beds that fade in and out as places change, and sounds that have a place.
##
## Buses:  Master  <- Voice (the storyteller)
##         Master  <- World (steps back while he speaks)  <- Music, Forest, Wildlife, Effects  <- one channel for every bed and every place
##         Forest is the ambience; Wildlife are the voices of animals (they follow the same slider). The score of a chapter plays on Music (score, score_away).
##
## NEVER change the volume (volume_db) or the pitch of a player that is playing. Godot's mixer runs beside the game, and if another sound begins or ends at
## that moment it reads memory that is gone and the whole game falls over (godotengine/godot 124217, docs/KNOWN_ISSUES.md). Turn the tap of its channel
## instead (an AudioEffectAmplify): that is safe, and as smooth. tests/sound.gd watches over it, tests/sound_storm.gd tries to break it.

signal began(sound: StringName, volume: float, pitch: float)      # a short sound has begun, as loud as it is heard: the hands follow it (haptics.gd)

const FOLDER := "res://assets/sound/"
const BEDS: Array[StringName] = [&"mist", &"forest", &"lonely", &"deep", &"chase", &"fade", &"breath", &"glide_air", &"glide_fast", &"rolling", &"river", &"rapids", &"falls", &"under", &"battle", &"storm", &"gallop", &"morning", &"insects", &"leaves", &"dark", &"theme", &"spirit", &"dance", &"ride", &"ridge_wind", &"canes_sing", &"air_dawn", &"air_pale", &"air_cave", &"air_chasm", &"air_fade", &"air_bank", &"air_rapids", &"air_falls", &"air_bamboo", &"air_rain", &"air_night", &"air_high", &"air_ruin", &"air_village", &"air_hidden", &"deer_near", &"wood_air", &"wood_insects", &"tree_low", &"night_insects", &"glide"]
const SONGS: Array[StringName] = [&"theme", &"dance", &"ride"]      # the lead's songs (art/studio/songs.py): the title and the last morning, the village remembered, the two great rides. "spirit" comes by itself
const MUSIC: Array[StringName] = [&"prologue", &"story_2", &"story_3", &"story_4", &"story_5", &"story_6", &"story_7", &"story_l", &"story_l_end", &"story_r", &"story_r_end", &"returns", &"wall", &"story_w", &"whole", &"home", &"tower_then"]      # made of the same songs, for the scenes that play by themselves. Walking through the forest she hears the forest
## Where each melody of the lead's track begins in "dance" (art/studio/music_096.py). A memory begins with the next one, from its first note.
const RECALLS: Array[float] = [0.0, 9.5, 18.35, 30.65, 39.25, 49.45, 58.7, 67.6, 76.8, 86.1, 94.55]
var _recall := -1
const LINGER := 13.0                     # seconds
const GROUPS: Array[StringName] = [&"Music", &"Forest", &"Effects", &"Voice"]        # what the player can turn up and down, each by itself
const OF_MUSIC: Array[StringName] = [&"glide", &"theme", &"deer_near", &"spirit", &"dance", &"ride", &"chase", &"battle"]
const OF_EFFECTS: Array[StringName] = [&"glide_air", &"glide_fast", &"rolling", &"breath", &"gallop", &"fade"]      # beds that belong to something that happens. All others are the forest
const QUICK: Array[StringName] = [&"glide_air", &"glide_fast", &"rolling", &"breath", &"chase", &"fade", &"battle", &"gallop"]
const TIMES: Array[StringName] = [&"dance", &"glide", &"air_ruin", &"air_village", &"deer_near"]       # now and then: a memory lasts only a few breaths
const AT_ONCE := {&"step": 3, &"ting": 4, &"far": 1, &"wings": 3, &"rustle": 3, &"drip": 3, &"wade": 3, &"moss": 3, &"leaf": 3, &"grass": 3, &"wood": 3, &"joint": 1, &"deer": 4}        # how many of a kind may sound together; one more would only be noise
const LEVELS := [0.6, 0.25, 0.0]
const NAMES := ["on", "quiet", "off"]

var hush_in := 34.0                      # seconds until the jungle next holds its breath
var _quiet := 0.0                        # 0 as usual, 1 holding it
var _ting_in := 5.0
var _far_in := 14.0
var _last_ting := 3
var level := 0
var hurry := 0.0                         # a place that falls silent falls silent now, however slowly places melt into one another
var shut := false                        # between two levels: whatever still asks for a sound belongs to the one that is over (journey.gd)
var spare := false                       # the place wants few sounds (place.gd): no tings in answer
var music_on := true                     # the player may want no music at all: then none is played, not even in the scenes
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
const ASIDE := {&"Music": -5.0, &"Forest": -9.0, &"Wildlife": -12.0, &"Effects": -11.0}      # dB while he speaks (0.74). It was 21 for all of it: the music seemed to stop with every line
const SOFTLY := {&"voice_3_2": 3.0, &"voice_3_6": 3.0, &"voice_3_7": 2.0, &"voice_4_9": 2.5, &"voice_5_1": 3.0, &"voice_9": 4.0, &"voice_l_1": 3.5, &"voice_r_3": 4.0, &"voice_w_3": 2.0, &"voice_w_4": 3.0, &"voice_4_4": 4.0}      # lines he says very quietly: played a little louder, the recording untouched
var _own := {}                           # what the player has set, in dB
var _even: AudioEffectCompressor         # under his voice the music of a scene is a bed without holes: its soft notes stay, its loud ones do not rise
var _lets_go := 0.0                      # seconds it stays under after his last word, so that it does not jump up between two lines
var _soon := 0.0                         # seconds in which he is about to begin
var _voices: Array[AudioStreamPlayer] = []
var _begun := 0                          # how many short sounds so far; the tests count them
var _busy := {}                          # voice -> [kind, weight, when]
var _spots: Array[Dictionary] = []       # voices that have a place: player, tap, pan, veil
var _places: Array[Dictionary] = []      # channels for things that sound where they are: the same, and which thing
var _throats: Array[Dictionary] = []     # voices of animals: the same, on their own bus
var _score: Array[Dictionary] = []       # two players for the music of a chapter, so that one piece can melt into the next: player, tap, loud, goal, speed, piece
var score_part := 1.0                    # how much of it is let through now (someone is near, a scene): it steps back and comes again without beginning anew
var _part := 1.0
var _things: Array[Dictionary] = []      # everything in this place that sounds: sound, at, loud, reach
var ear := Vector2.ZERO                  # the middle of the picture, and
var ear_wide := 960.0                    # half its width: what is at its edge comes from that side
var volumes := {&"Music": 10, &"Forest": 10, &"Effects": 10, &"Voice": 10}      # 0..10
var _room: AudioEffectReverb
var _room_wish := Vector2(0.0, 0.5)      # how much of the walls is heard, and how large it is
var _last_of := {}
var _song: AudioStreamPlayer             # the music of the scenes
var _song_fade: Tween
var _beds := {}
var _loud := {}                          # how loud each bed is now, 0..1
var _tap := {}                           # bed, or "Song" -> what turns its channel up and down
var _want := {}
var _step_back: AudioEffectAmplify       # the air of the place makes room for what matters
var _room_for := 0.0                     # seconds
var _cache := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = 20500.0
	AudioServer.add_bus_effect(0, _muffle)
	var limit := AudioEffectHardLimiter.new()        # many things at once must never crackle
	limit.ceiling_db = -1.5
	AudioServer.add_bus_effect(0, limit)
	_bus(&"World", &"Master")                        # everything but the storyteller
	for g in GROUPS: _bus(g, &"Master" if g == &"Voice" else &"World")
	_bus(&"Wildlife", &"World")
	var glade := AudioEffectReverb.new()              # open woodland: a little of every call comes back from the trees
	glade.room_size = 0.62
	glade.damping = 0.72
	glade.hipass = 0.30
	glade.wet = 0.13
	glade.dry = 0.95
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Wildlife"), glade)
	_step_back = AudioEffectAmplify.new()
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Forest"), _step_back)
	_room = AudioEffectReverb.new()                  # the walls of the place she is in
	_room.wet = 0.0
	_room.dry = 1.0
	_room.hipass = 0.25
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Effects"), _room)
	for i in 24:
		var v := AudioStreamPlayer.new()
		v.bus = &"Effects"
		add_child(v)
		_voices.append(v)
	for i in 6: _spots.append(_placed(StringName("Spot%d" % i)))
	for i in 4: _throats.append(_placed(StringName("Throat%d" % i), &"Wildlife"))
	for i in 2: _score.append({player = AudioStreamPlayer.new(), tap = null, loud = 0.0, goal = 0.0, speed = 1.0, piece = &""})
	for i in 2:
		_score[i].player.bus = _channel(StringName("Score%d" % i), &"Music")
		_score[i].tap = _tap[StringName("Score%d" % i)]
		add_child(_score[i].player)
	for i in 8: _places.append(_placed(StringName("Place%d" % i)))
	_teller = AudioStreamPlayer.new()
	_teller.bus = &"Voice"
	add_child(_teller)
	_song = AudioStreamPlayer.new()
	_song.bus = _channel(&"Song", &"Music")
	_even = AudioEffectCompressor.new()
	_even.threshold = -40.0
	_even.ratio = 3.0
	_even.attack_us = 2000.0
	_even.release_ms = 1200.0
	_even.gain = 18.0
	_even.mix = 0.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Song"), _even, 0)      # before its fader: a fade stays a fade
	add_child(_song)
	for bed in BEDS:
		var p := AudioStreamPlayer.new()
		p.stream = _loop(bed)
		p.bus = _channel(bed, &"Music" if bed in OF_MUSIC else (&"Effects" if bed in OF_EFFECTS else &"Forest"))
		_loud[bed] = 0.0
		add_child(p)
		_beds[bed] = p
		_want[bed] = 0.0
	var f := ConfigFile.new()
	if f.load("user://settings.cfg") == OK: 
		level = clampi(f.get_value("sound", "level", 0), 0, 2)
		music_on = f.get_value("sound", "music_on", true)
		for g in GROUPS: volumes[g] = clampi(f.get_value("sound", String(g), 10), 0, 10)
	_apply()


func _bus(what: StringName, to: StringName) -> int:
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, what)
	AudioServer.set_bus_send(i, to)
	return i


## A channel of its own, with a tap.
func _channel(what: StringName, to: StringName) -> StringName:
	_tap[what] = AudioEffectAmplify.new()
	AudioServer.add_bus_effect(_bus(what, to), _tap[what])
	return what


## A player whose sound can come from a side, and from far away.
func _placed(what: StringName, to: StringName = &"Effects") -> Dictionary:
	var p := AudioStreamPlayer.new()
	p.bus = _channel(what, to)
	add_child(p)
	var out := {player = p, tap = _tap[what], pan = AudioEffectPanner.new(), veil = AudioEffectLowPassFilter.new(), thing = {}, loud = 0.0}
	AudioServer.add_bus_effect(AudioServer.get_bus_index(what), out.veil)
	AudioServer.add_bus_effect(AudioServer.get_bus_index(what), out.pan)
	return out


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


## One of several takes, never the same twice running.
func _take(sound: StringName, of: int) -> StringName:
	if of <= 1: return sound if of == 0 else StringName("%s_0" % sound)
	var n := randi() % of
	if n == _last_of.get(sound, -1): n = (n + 1 + randi() % (of - 1)) % of
	_last_of[sound] = n
	return StringName("%s_%d" % [sound, n])


## of: how many numbered versions exist (step_0, step_1, ...); one is picked. weight: 0 a detail, 1 as usual, 2 must be heard.
func play(sound: StringName, volume := 1.0, pitch := 1.0, of := 0, weight := 1) -> void:
	if shut: return
	if sound in MUSIC:
		if not music_on: return
		if _song_fade != null: _song_fade.kill()
		_song.stop()
		_tap[&"Song"].volume_db = 0.0
		_music = _song
		return _begin(_song, sound, volume, pitch)
	var v := _free_voice(sound, weight)
	if v == null: return
	_begin(v, _take(sound, of), volume, pitch)
	if weight >= 2 and v.stream != null: _room_for = maxf(_room_for, v.stream.get_length() / pitch * 0.6)


func _begin(v: AudioStreamPlayer, sound: StringName, volume: float, pitch: float) -> void:
	_begun += 1
	v.stream = _stream(sound)                        # this ends what it was playing: only then may its volume be set
	v.volume_db = linear_to_db(volume)
	v.pitch_scale = pitch
	v.play()
	began.emit(sound, volume, pitch)


## A voice that has nothing to say; if all are busy the least of them has to stop, but never for something that matters less.
func _free_voice(kind: StringName, weight: int) -> AudioStreamPlayer:
	var most: int = AT_ONCE.get(StringName(String(kind).get_slice("_", 0)), 99)
	var same := 0
	var least: AudioStreamPlayer = null
	var worth := INF
	var idle: AudioStreamPlayer = null
	for v in _voices:
		if not v.playing: idle = v; continue
		var b: Array = _busy.get(v, [&"", 1, 0])
		if b[0] == kind: same += 1
		var w: float = b[1] * 1e6 + b[2] * 0.001                          # the lightest, and of those the oldest
		if w < worth: worth = w; least = v
	if same >= most: return null
	var chosen := idle if idle != null else least
	if idle == null and _busy.get(least, [&"", 1, 0])[1] > weight: return null
	_busy[chosen] = [kind, weight, Time.get_ticks_msec()]
	return chosen


# ------------------------------------------------------------------ sounds that have a place

## Where something is, seen from the middle of the picture: x how loud 0..1, y from which side -1..1, z how much of its brightness is left 0..1
func _heard(at: Vector2, reach: float) -> Vector3:
	var d := at - ear
	var near := clampf(1.0 - Vector2(maxf(0.0, absf(d.x) - ear_wide * 0.35), d.y * 0.7).length() / reach, 0.0, 1.0)
	return Vector3(near * near, clampf(d.x / (ear_wide * 1.35), -1.0, 1.0) * 0.85, near)


func _put(p: Dictionary, h: Vector3) -> void:
	p.pan.pan = h.y
	p.veil.cutoff_hz = lerpf(1400.0, 20000.0, h.z * h.z)


## A short sound from where it happens. reach: how far beyond the picture it carries, px.
func play_at(sound: StringName, at: Vector2, volume := 1.0, pitch := 1.0, of := 0, reach := 1300.0) -> void:
	if shut: return
	var h := _heard(at, reach)
	if h.x * volume < 0.01: return
	for s in _spots:
		if s.player.playing: continue
		s.tap.volume_db = 0.0
		_put(s, h)
		return _begin(s.player, _take(sound, of), volume * h.x, pitch)


## Where all falls silent, what began before does not go on into it: a gust in the leaves, a last call (0.80).
func still_now(seconds := 1.2) -> void:
	for s: Dictionary in _spots + _throats:
		if not s.player.playing: continue
		var t := create_tween()
		t.tween_property(s.player, ^"volume_db", -60.0, seconds)
		t.tween_callback(s.player.stop)


## An animal, somewhere. far: 0 close by .. 1 deep in the wood: softer, darker, and so more of it is echo. False: too many are speaking.
func cry(sound: StringName, at: Vector2, volume := 1.0, pitch := 1.0, far := 0.0) -> bool:
	if shut: return false
	var h := _heard(at, 2600.0)
	if h.x * volume < 0.004: return false
	for s in _throats:
		if s.player.playing: continue
		s.tap.volume_db = 0.0
		s.pan.pan = h.y
		s.veil.cutoff_hz = lerpf(14000.0, 2600.0, clampf(far, 0.0, 1.0)) * lerpf(0.55, 1.0, h.z)
		_begin(s.player, sound, volume * h.x, pitch)
		return true
	return false


## The music of a chapter: this piece, once, from its beginning. What was playing melts away under it. Only one at a time, whoever asks.
func score(piece: StringName, loud := 0.6, rise := 3.0) -> bool:
	if shut or not music_on or not ResourceLoader.exists(FOLDER + piece + ".ogg"): return false
	score_away(maxf(2.0, rise))
	for s in _score:
		if s.player.playing: continue
		s.tap.volume_db = -80.0
		s.loud = 0.0
		s.goal = loud
		s.speed = loud / maxf(0.05, rise)
		s.piece = piece
		s.player.stream = _stream(piece)
		s.player.play()
		return true
	return false


func score_away(seconds := 3.0) -> void: for s in _score: if s.player.playing: s.goal = 0.0; s.speed = maxf(s.loud, 0.05) / maxf(0.05, seconds)


## What the chapter's music is doing: the piece, or nothing.
func scoring() -> StringName:
	for s in _score: if s.player.playing and s.goal > 0.0: return s.piece
	return &""


func _keep_score(delta: float) -> void:
	_part = move_toward(_part, 0.0 if _music != null or _teller.playing or not music_on else clampf(score_part, 0.0, 1.0), delta * 0.55)
	for s in _score:
		if not s.player.playing: s.loud = 0.0; s.goal = 0.0; continue
		s.loud = move_toward(s.loud, s.goal, delta * s.speed)
		s.tap.volume_db = linear_to_db(maxf(0.0001, s.loud * _part))
		if s.goal <= 0.0 and s.loud <= 0.001 or not music_on: s.player.stop()


## Something that goes on sounding where it is: a fall, a lamp, a drip. Returns it, so that whoever put it there can move it, change its loudness, or end it (loud = 0).
func thing(sound: StringName, at: Vector2, loud := 1.0, reach := 1200.0) -> Dictionary:
	var it := {sound = sound, at = at, loud = loud, reach = reach}
	_things.append(it)
	return it


func forget_things() -> void: _things.clear()


## The eight that are heard best have a channel; the others wait.
func _sound_places(delta: float) -> void:
	var best := _things.filter(func(t: Dictionary) -> bool: return t.loud > 0.01 and _heard(t.at, t.reach).x * t.loud > 0.004)
	if best.size() > _places.size():
		best.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _heard(a.at, a.reach).x * a.loud > _heard(b.at, b.reach).x * b.loud)
		best.resize(_places.size())
	for t: Dictionary in best:
		if _places.any(func(p: Dictionary) -> bool: return is_same(p.thing, t)): continue
		for p in _places:
			if not p.thing.is_empty() or p.player.playing: continue
			p.thing = t
			p.loud = 0.0
			p.tap.volume_db = -80.0
			p.player.stream = _loop(t.sound)
			p.player.play(randf() * maxf(0.1, p.player.stream.get_length() - 0.2))
			break
	for p in _places:
		if p.thing.is_empty(): continue
		var h := _heard(p.thing.at, p.thing.reach)
		var goal: float = h.x * p.thing.loud if best.any(func(t: Dictionary) -> bool: return is_same(p.thing, t)) else 0.0
		p.loud = move_toward(p.loud, goal, delta * 1.6)
		p.tap.volume_db = linear_to_db(maxf(0.0001, p.loud))
		_put(p, h)
		if p.loud <= 0.001 and goal <= 0.0: p.player.stop(); p.thing = {}


## The walls around her. wet: how much of them is heard, 0..0.6. size: 0 a hollow, 1 a great hall.
func room(wet: float, size := 0.5) -> void: _room_wish = Vector2(wet, size)


## The scene is over: its music goes, and the forest is alone again.
func music_away(seconds: float) -> void:
	if _music == null: return
	_music = null
	_song_fade = create_tween()
	_song_fade.tween_property(_tap[&"Song"], ^"volume_db", -60.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_song_fade.tween_callback(_song.stop)


## The storyteller. All else steps back for as long as he is speaking.
func make_way(seconds: float) -> void: _soon = seconds


## Nothing stops for him: the music goes on under his words, a little lower and even, the forest a little further off.
func _give_way() -> void:
	var a := smoothstep(0.0, 1.0, _aside)
	_even.mix = a
	for g: StringName in ASIDE: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(g), _own.get(g, 0.0) + a * (0.0 if g == &"Music" and _music != null else float(ASIDE[g])))


func speak(line: StringName) -> void:
	if shut or not ResourceLoader.exists(FOLDER + line + ".ogg"): return          # not recorded yet: the words are on the screen
	_teller.stream = _stream(line)
	_teller.volume_db = SOFTLY.get(line, 0.0)
	_teller.play()


func bed(sound: StringName, volume: float) -> void: _want[sound] = volume if not shut else 0.0


func silence() -> void:
	under_water = false
	alive = 1.0
	stir = 0.0
	night = 0.0
	company = 0.0
	_stays = 0.0
	_with = 0.0
	for b in BEDS: _want[b] = 0.0
	forget_things()
	score_away(1.6)
	if not coming_home(): music_away(1.6)
	score_part = 1.0
	room(0.0)


## Stops short sounds that are still ringing (a skipped opening).
func hush() -> void:
	_teller.stop()
	_soon = 0.0
	for v in _voices: v.stop()
	for s in _spots + _throats + _score: s.player.stop()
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
		&"wood_insects", &"night_insects", &"air_bank": return _want[b] * (1.0 - maxf(_with, smoothstep(0.1, 0.45, _want[&"battle"] + _want[&"chase"])))          # where there is music, the small voices make room (0.72)
		&"theme": return 0.0 if coming_home() else _want[b]
		&"glide": return 0.0 if company < 0.0 or _music != null or _want[&"battle"] + _want[&"chase"] + _want[&"gallop"] + _singing() > 0.05 else _want[b] * (1.0 - 0.6 * _with)
	return _want[b]


func _process(delta: float) -> void:
	_muffle.cutoff_hz = lerpf(_muffle.cutoff_hz, 700.0 if under_water else 20500.0, 1.0 - exp(-(9.0 if under_water else 4.0) * delta))
	var speaking := _teller.playing and _teller.get_playback_position() < _teller.stream.get_length() - 0.1
	_soon = maxf(0.0, _soon - delta)
	if _music != null and not _music.playing: _music = null                  # it came to its own end
	speaking = speaking or _soon > 0.0
	_lets_go = 0.7 if speaking else maxf(0.0, _lets_go - delta)
	_aside = move_toward(_aside, 1.0 if _lets_go > 0.0 else 0.0, delta / (0.7 if speaking else 2.4))
	_give_way()
	_company(delta)
	_small_hours(delta)
	_sound_places(delta)
	_keep_score(delta)
	_room_for = maxf(0.0, _room_for - delta)
	_step_back.volume_db = move_toward(_step_back.volume_db, -8.0 if _room_for > 0.0 else 0.0, delta * (14.0 if _room_for > 0.0 else 3.0))
	_room.wet = move_toward(_room.wet, _room_wish.x, delta * 0.35)
	_room.room_size = move_toward(_room.room_size, _room_wish.y, delta * 0.5)
	for b in BEDS:
		var p: AudioStreamPlayer = _beds[b]
		var now: float = _loud[b] if p.playing else 0.0
		var quick := 5.0 if b in QUICK else (1.5 if b in TIMES else 0.42)
		if _want[b] < 0.02: quick = maxf(quick, 3.0 if shut else hurry)      # places melt into one another
		var goal := _wish(b) if music_on or b not in OF_MUSIC else 0.0
		if goal > 0.0021 and not p.playing: now = goal * 0.8 if b == &"dance" else 0.0021          # or its first step is too small to count, and on a fast screen it would never begin
		now = move_toward(now, goal, delta * quick * maxf(0.3, absf(goal - now)))
		if p.stream == null: continue
		if now > 0.002:
			_tap[b].volume_db = linear_to_db(now)
			if not p.playing:
				if b == &"dance": _recall = (_recall + 1) % RECALLS.size()
				p.play(RECALLS[_recall] if b == &"dance" else 0.0)
		elif p.playing: p.stop()
		_loud[b] = now


## The only music in play. It comes with a being of light and stays for a phrase after it; danger, a scene and silence send it away.
func _company(delta: float) -> void:
	if company > 0.05: _stays = LINGER
	elif not get_tree().paused: _stays = maxf(0.0, _stays - delta)
	if not music_on or company < 0.0 or _music != null or _teller.playing or _want[&"battle"] + _want[&"chase"] + _want[&"gallop"] + _singing() > 0.05: _stays = 0.0
	_with = maxf(company, 0.75) if _stays > 0.0 else 0.0


## The whole theme at last (home.ogg): after the last scene, and while someone reads who made all this. The title song waits until it is over.
func homecoming(on := true) -> void:
	if on:
		if not coming_home(): play(&"home", 0.62)
	elif coming_home(): music_away(2.5)


func coming_home() -> bool: return _music != null and _music.playing and _music.stream == _stream(&"home")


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
func answer(volume := 0.26) -> void: if not spare: _tings(2, volume)


func next_level() -> String:
	level = (level + 1) % 3
	_apply()
	var f := ConfigFile.new()
	f.load("user://settings.cfg")
	f.set_value("sound", "level", level)
	f.save("user://settings.cfg")
	return NAMES[level]


## No music at all, or music again. What is playing stops; the next scene that has music begins with it.
func turn_music() -> void:
	music_on = not music_on
	if not music_on and _song.playing: _song.stop(); _music = null
	var f := ConfigFile.new()
	f.load("user://settings.cfg")
	f.set_value("sound", "music_on", music_on)
	f.save("user://settings.cfg")


## One of the four, up or down by one.
func turn(group: StringName, by: int) -> void:
	volumes[group] = clampi(volumes[group] + by, 0, 10)
	_apply()
	var f := ConfigFile.new()
	f.load("user://settings.cfg")
	f.set_value("sound", String(group), volumes[group])
	f.save("user://settings.cfg")


func _apply() -> void:
	AudioServer.set_bus_mute(0, level == 2)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, LEVELS[level])))
	for g: StringName in GROUPS + ([&"Wildlife"] as Array[StringName]):
		var i := AudioServer.get_bus_index(g)
		var v: int = volumes[&"Forest" if g == &"Wildlife" else g]
		AudioServer.set_bus_mute(i, v == 0)
		_own[g] = linear_to_db(maxf(0.001, pow(v / 10.0, 1.6)))      # each step sounds alike
		AudioServer.set_bus_volume_db(i, _own[g])
	_give_way()
