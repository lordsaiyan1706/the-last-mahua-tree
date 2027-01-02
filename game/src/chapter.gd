class_name Chapter
extends ForestWorld
## What every chapter does: lights that remember her place, gathering, hints, touching, story moments, falling, the menu, saving.
## A chapter extends this, fills in [member key] and [member pieces], calls [method begin], and overrides what it needs.

const TOUCH := 125.0
const TEMPO := 0.92                       # the whole forest a little slower: every leap keeps its shape and gains weight
## What the forest teaches, in the order it is learned: name, its one line, and how to use it (keyboard, gamepad).
## The lines are written for this game. They are not proverbs of the Gond or of anyone else.
const WISDOM := {
	&"wind": ["The Wind's Wisdom", "What is held too tightly cannot fly.", "Hold [Space] in the air to glide", "Hold [A] in the air to glide"],
	&"root": ["The Root's Wisdom", "Stand still in yourself, and nothing can push you aside.", "[J], or [left mouse], to strike with the staff.  Three in a row strike hardest", "[B] to strike with the staff.  Three in a row strike hardest"],
	&"river": ["The River's Wisdom", "Water does not fight the stone. It goes on.", "[K], or [right mouse], to rush straight through danger", "[RB] to rush straight through danger"],
	&"light": ["The Flower's Wisdom", "Open, and the dark steps back.", "Hold [J] until you shine, then let go", "Hold [B] until you shine, then let go"],
	&"night": ["The Night's Wisdom", "A light held close shows only your own feet.", "[B] to send your light ahead.  Hold [W] or [S] to send it up or down", "[Y] to send your light ahead.  Hold [Up] or [Down] to send it there"],
	&"memory": ["The Memory's Wisdom", "What was, is still under what is.", "[B] to remember, for a few breaths.  [B] again to let go", "[Y] to remember, for a few breaths.  [Y] again to let go"],
	&"bamboo": ["The Bamboo's Wisdom", "Bend, and you will rise higher than what stands stiff.", "Press [Space] again in the air to leap a second time", "Press [A] again in the air to leap a second time"],
}
@onready var page: Page = $Page
var key := ""                            # its name in the save
var director: Node                       # the cinematic, while it plays
var air := {}                            # its air: that of a place that is not on the map
var version := 1                         # saves from another version start over
var land: Array = []
var light_index := -1                    # the last crook she woke; -1 is the beginning
const Lookout := preload("res://src/lookout.gd")
var basket: Node = (load("res://src/basket.gd") as GDScript).new()          # what is in it, and who gets it (0.90)
var gathered := {}                       # names of flowers and feathers she has taken
const Living := preload("res://src/living.gd")
var _living: Node                        # who lives here and speaks, what she brushes against, and the music (Chapter 1 has its own: wildwood.gd)
var busy := false                        # a story moment or a fall is playing
var finished := false
var _start: Vector2
var _saves := false
var _crooks: Array[Dictionary] = []
const WAY_LIGHT := {"water": Color(0.25, 0.75, 0.95), "night": Color(0.62, 0.45, 1.0)}
const SAFE_FLOWER := Color(0.08, 0.80, 0.80)      # the light of a checkpoint: of nothing else in the forest
var _lesson := 0.0                       # seconds left of the word that says what a checkpoint is: once in a journey
var _told := false
var _title_up := false
var _glow: Sprite2D
var _full := false
const Bloom := preload("res://src/bloom.gd")
const Song := preload("res://src/song.gd")
const Story := preload("res://src/story.gd")
var scene_air := &"air_dawn"             # what is heard of the place while a scene plays
var bloom: Bloom
var gold: Node2D = (load("res://src/gold.gd") as GDScript).new()          # the golden edge of what can be used
var songs: Array[Song] = []
var _songs_done: Array = []
var _visitor: Sprite2D                   # the being of light a song has called
var _forced := &""                       # for stills
var _joy := 0.0                          # seconds of gladness left
var _run_of := 0
var _last_chime := -10000


# ------------------------------------------------------------------ for a chapter to override

func _touchable() -> StringName: return &""              ## what her hand would find here
func _touch(_what: StringName) -> void: pass
func _things() -> Dictionary: return {}                  ## what can be touched now, wherever she is: {what: [its picture or null, its place]} (gold.gd)
func _state() -> Dictionary: return {}                   ## what to save beyond the usual
func _restore(_from: Dictionary) -> void: pass
func _woke(_light: int) -> void: pass
func _lost() -> bool: return false                       ## has she fallen out of the world?
func _calm_down() -> void: pass                          ## put dangers back, while the screen is dark
func _own_hint() -> StringName: return &""


# ------------------------------------------------------------------ beginning

func read_land(pieces: String) -> void: land = (load(pieces) as JSON).data.land


func begin(title: String, small: String) -> void:
	_start = traveller.position
	if Lookout.has(key): var l: Node = Lookout.new(); l.world = self; add_child(l); l.build()
	open_world()
	_glow = spot(Vector2.ZERO, Vector2(10, 10), Color(1.0, 0.72, 0.30, 0.7))
	gold.world = self
	add_child(gold)
	move_child(gold, traveller.get_index())
	for c: Node2D in $Lights.get_children():
		if c.has_meta(&"way"):                                       # it leads into another level: a painted ring, with its own colour of light
			var ring := add_lamp(c.position + Vector2(0, -216 * 0.8), c.position.y, 0.0)
			for s: Sprite2D in ring.sprites: s.modulate = Color(WAY_LIGHT[c.get_meta(&"way")], s.modulate.a)
			_crooks.append({node = c, lamp = ring})
			continue
		_crooks.append({node = c, lamp = add_lamp(c.position + Vector2(39 * 0.8, -168 * 0.8), c.position.y, 0.0, SAFE_FLOWER)})
		_crooks[-1].lamp.merge({shine = Color(0.12, 0.74, 0.74), on_her = Color(0.04, 0.17, 0.17)})
	for v: Area2D in $Vines.get_children():
		v.body_entered.connect(func(b: Node2D) -> void: if b == traveller: traveller.climbable = v)
		v.body_exited.connect(func(b: Node2D) -> void: if b == traveller and traveller.climbable == v: traveller.climbable = null)
	traveller.reached.connect(_reached)
	basket.world = self
	add_child(basket)
	traveller.struck.connect(_struck)
	traveller.bloomed.connect(_bloomed)
	traveller.dashed.connect(func() -> void: Sound.play(&"rush", 0.6, randf_range(0.95, 1.08)); _trail())
	traveller.leapt.connect(func() -> void: Sound.play(&"openair", 0.24, 1.3); let_go(traveller.position + Vector2(0, -20), 0))
	traveller.empty_handed.connect(func() -> void:
		if not traveller.peaceful: Sound.play(&"sleeve", 0.34, randf_range(1.05, 1.18), 4)
		gold.point())
	traveller.flung.connect(func() -> void: shake(6.0, 0.3))
	traveller.hurt_by.connect(func(_from: Vector2) -> void: Sound.play(&"hurt", 0.7); shake(9.0, 0.35); page.wince())
	traveller.no_petals.connect(_fallen.bind(true))
	for f in get_tree().get_nodes_in_group(&"foe"): f.set(&"world", self)
	page.begin_again.connect(_begin_again)
	page.return_to_light.connect(_fallen)
	_saves = get_tree().current_scene == self and OS.get_cmdline_user_args().is_empty()
	bloom = Bloom.new()
	add_child(bloom)
	move_child(bloom, traveller.get_index())
	bloom.setup(self, _returns_colour())
	for about: Dictionary in _songs():
		var s := Song.new()
		add_child(s)
		move_child(s, traveller.get_index())
		s.setup(self, about)
		songs.append(s)
	var guide := Node2D.new()                             # the petal, when she is lost
	guide.set_script(load("res://src/guide.gd"))
	guide.set(&"world", self)
	add_child(guide)
	if _saves: _load()
	_as_saved = _everything().duplicate(true)
	for s in songs: if s.key in _songs_done: s.wake_quietly()
	if light_index >= 0: bloom.alive_to(traveller.position.x + 300.0)
	_arguments()
	settle_camera()
	_follow_air()
	var fell := Journey.fell                               # she only woke again at her light: no name of the place, no slow beginning
	Journey.fell = false
	_title_up = light_index < 0 and OS.get_cmdline_user_args().is_empty() and not Journey.play_opening and not fell
	if Journey.play_opening or "--opening" in OS.get_cmdline_user_args():
		Journey.play_opening = false
		director = _cinematic()
		if director != null:
			add_child(director)
			director.play(self)
	if director == null:
		_title_up = light_index < 0 and OS.get_cmdline_user_args().is_empty() and not fell
		if _title_up: page.title(title, small); arrive()
		page.fade(0.0, 0.45 if fell else 2.4)
	Graphics.dress(self)
	Engine.time_scale = TEMPO if director == null else 1.0


## Far off between the trees something is walking. Nothing is said about it.
func _glimpse(from: float, to: float, bank := NAN) -> void:
	var w: Node2D = (load("res://src/watcher.gd") as GDScript).new()
	w.set(&"world", self)
	w.set(&"from", from)
	w.set(&"to", to)
	w.set(&"distant", true)
	w.set(&"bank", bank)
	add_child(w)
	move_child(w, $Far.get_index())          # deep in the forest: two rows of trees stand before it (0.80)
	# only trunks may pass before it: the pale bushes and the thick mist among them would take its body and leave its ears
	var depth: float = $Far.get_meta(&"depth")
	for m: Node in $Far.get_children():
		if m is Sprite2D and (m.name.begins_with("bush") or m.name.begins_with("Bush")):
			var x := ((m as Sprite2D).position.x - middle * depth) / (1.0 - depth)
			if x > from - 900.0 and x < to + 900.0: (m as Sprite2D).hide()
		elif m is Sprite2D and m.name.begins_with("trunk"):          # and one sees that it is a trunk that hides it: it stays darker than the mist
			var x := ((m as Sprite2D).position.x - middle * depth) / (1.0 - depth)
			var wood := (m as Sprite2D).material as ShaderMaterial
			if x < from - 900.0 or x > to + 900.0 or wood == null: continue
			wood = wood.duplicate() as ShaderMaterial
			wood.set_shader_parameter(&"sink", 1.0)
			(m as Sprite2D).position.y += 190.0          # its foot melts away below the feet of the Watcher
			wood.set_shader_parameter(&"haze", minf(0.42, float(wood.get_shader_parameter(&"haze"))))
			(m as Sprite2D).material = wood
		elif m is ColorRect and m.name.begins_with("Mist"):
			var a := ((m as ColorRect).offset_left - middle * depth) / (1.0 - depth)
			var b := ((m as ColorRect).offset_right - middle * depth) / (1.0 - depth)
			if b < from or a > to: continue
			var own := ((m as ColorRect).material as ShaderMaterial).duplicate() as ShaderMaterial
			own.set_shader_parameter(&"strength", float(own.get_shader_parameter(&"strength")) * 0.5)
			(m as ColorRect).material = own


## In which state this place is, for the ear: living.gd.
func hearing() -> StringName: return &"none" if finished else &""


## The scene this chapter begins with.
func _cinematic() -> Node: return Story.new()
func _picture(_delta: float) -> void: pass               ## what must go on moving while it plays
func mood(x: float) -> Dictionary: return super(x) if air.is_empty() else air


func on_land(x: float) -> float:
	for line: Array in land:
		if x < line[0][0] or x > line[-1][0]: continue
		for i in line.size() - 1:
			if line[i + 1][0] >= x: return remap(x, line[i][0], line[i + 1][0], line[i][1], line[i + 1][1]) if line[i + 1][0] > line[i][0] else line[i][1]
	return 1000.0


## For stills and tests: --x= --y= --camera=x,y --zoom= --light= --demo= --shot=file, and what a chapter adds
func _arguments() -> void:
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--x": traveller.place(Vector2(value.to_float(), on_land(value.to_float()) - 2.0))
			"--y": traveller.place(Vector2(traveller.position.x, value.to_float()))
			"--zoom": player_zoom = value.to_float()
			"--feel": traveller.puppet.feeling = StringName(value); _forced = StringName(value)
			"--light": light_index = value.to_int()
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); still = true
			"--demo":
				var demo: Node = (load("res://src/demo.gd") as GDScript).new()
				demo.set(&"plan", demo.get(&"CHAPTER")[StringName(value)])
				add_child(demo)
			"--shot": page.dark.color.a = 0.0; screenshot(value)
			_: _argument(arg)


func _argument(_arg: String) -> void: pass


## Call every frame, before the chapter's own work.
func every_frame(delta: float) -> void:
	if _living == null and director == null and Living.knows(key):
		_living = Living.new()
		add_child(_living)
		_living.call(&"setup", self, key)
	if _living != null: _living.call(&"frame", delta)
	if _saves: Journey.count(key, "seconds", delta / Engine.time_scale)
	player_zoom = clampf(player_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.8, 2.0)
	if _title_up and absf(traveller.position.x - _start.x) > 170.0:
		_title_up = false
		page.clear_title()
	Sound.company = _company()
	_gather()
	_hints()
	if page.hint == &"checkpoint":                                          # read to its end: once in a journey. A scene, or a thing to touch, comes first
		_lesson -= delta
		if _lesson <= 0.0:
			_told = true
			var all := Journey.read("told")
			all.checkpoint = true
			if _saves: Journey.write("told", all)
	for i in _crooks.size():
		var c := _crooks[i]
		# who runs or leaps past it has been there too (0.86). Until then she had to touch the ground beside it: leapt over, it stayed asleep, and with the light before a chase the storm never came
		var over: float = c.node.position.y - traveller.position.y
		if not busy and i > light_index and absf(traveller.position.x - c.node.position.x) < 90.0 and over > -80.0 and over < (80.0 if traveller.is_on_floor() else 330.0) and not traveller.swimming:
			light_index = i
			traveller.petals = Traveller.PETALS
			Sound.play(&"checkpoint", 0.50, 1.0, 0, 2)
			if _lesson <= 0.0 and key == "chapter1" and not _told and not Journey.read("told").get("checkpoint", false): _lesson = 5.0          # only where the journey begins
			_joy = 2.6
			bloom.wave(c.node.position.x, 900.0, 1100.0)
			_woke(i)
			_save()
		var goal := 1.0 if i <= light_index else 0.0
		c.lamp.power = move_toward(c.lamp.power, goal * (0.94 + 0.06 * sin(Time.get_ticks_msec() * 0.003 + i)), delta * 1.4)
		(c.node.get_node(^"Awake") as Sprite2D).modulate.a = c.lamp.power
	if not busy and _lost(): _fallen()
	_joy = maxf(0.0, _joy - delta)
	traveller.puppet.feeling = _feels()
	_notice(delta)
	page.petals(traveller.petals, Traveller.PETALS, traveller.wisdom.has(&"root"))
	_glow.visible = traveller.charge > 0.05
	if _glow.visible:
		_glow.position = traveller.position + Vector2(0, -98)
		_glow.scale = Vector2.ONE * (3.0 + 8.0 * traveller.charge + (0.7 * sin(Time.get_ticks_msec() * 0.03) if traveller.charge >= 1.0 else 0.0))
		if traveller.charge >= 1.0 and not _full: Sound.play(&"flower", 0.4, 1.5)
	_full = traveller.charge >= 1.0


func finish_frame(delta: float) -> void:
	move_camera(delta)
	Sound.bed(&"rolling", (0.32 if traveller._push_pace <= 1.0 else 0.24) if traveller.pushing else 0.0)          # one even sound as long as it moves
	_follow_air()
	update_air()


func _follow_air() -> void:
	$Pollen.position = camera.position
	$FallingLeaves.position = camera.position + Vector2(200, -420)


var _notice_in := 0.0

## Her eyes go to what is near: danger first, then what shines, then whatever lives.
func _notice(delta: float) -> void:
	_notice_in -= delta
	if _notice_in > 0.0: return
	_notice_in = 0.25
	var her := traveller.position
	var best := Vector2.INF
	var near := 560.0
	for f in get_tree().get_nodes_in_group(&"foe"):
		if f.get(&"gone") != true and (f as Node2D).visible and her.distance_to(f.position) < near: near = her.distance_to(f.position); best = f.position + Vector2(0, -60)
	if best == Vector2.INF:
		for kind: Node in [$Feathers, $Lights, get_node_or_null(^"Deer"), get_node_or_null(^"Birds")]:
			if kind == null: continue
			for n in kind.get_children():
				if n is Node2D and n.visible and not gathered.has("Feathers/" + n.name) and her.distance_to(n.position) < near: near = her.distance_to(n.position); best = n.position + (Vector2(0, -120) if kind == $Lights else Vector2.ZERO)
	traveller.puppet.interest = focus if focus != Vector2.INF else best


## What she feels right now. A chapter may answer first with its own.
func _feels() -> StringName:
	if _forced != &"": return _forced
	var own := _own_feeling()
	if own != &"": return own
	for f in get_tree().get_nodes_in_group(&"foe"):
		if f is Foe and not f.gone and f._state in [&"draw", &"leap"] and f.position.distance_to(traveller.position) < 420.0: return &"afraid"
	if _joy > 0.0: return &"joyful"
	if traveller.petals <= 1.4: return &"tired"
	return &""


func _own_feeling() -> StringName: return &""


# ------------------------------------------------------------------ the forest answers (bloom.gd, song.gd)

func _returns_colour() -> bool: return true          ## does colour come back where she goes?
func _songs() -> Array: return []                    ## key, at, seeds, seconds, creature
func _tone(m: Dictionary) -> Dictionary: return m if bloom == null else bloom.tone(m)


## Her hand has arrived: on something that answers, or only on moss.
func _reached() -> void:
	if busy: return
	var what := _touchable()
	if what == &"" and basket.guest != null: basket.call(&"give"); return
	if not traveller.peaceful: _hand_on(what)
	if what != &"" and _word(what) == &"touch": page.met(&"touch")
	_touch(what)


## What her hand is on. Anything not named here is as the ground she stands on.
const HANDS := {&"memory": &"stone", &"root": &"stone", &"light": &"stone", &"night": &"stone", &"bamboo": &"stone", &"pattern": &"stone", &"patterns": &"stone", &"wall": &"stone", &"corner": &"stone", &"wheel": &"bark",
	&"mahua": &"bark", &"great": &"bark", &"lamp": &"bark", &"last": &"bark", &"day": &"bark", &"water": &"water", &"stream": &"water", &"pool": &"water", &"root_hand": &"leaf", &"sapling": &"leaf", &"seed": &"leaf", &"bed": &"leaf", &"flower": &"leaf", &"deer": &"moss", &"scarf": &"leaf"}
const GROUNDS := {&"moss": &"moss", &"leaf": &"leaf", &"grass": &"leaf", &"earth": &"moss", &"stone": &"stone", &"wood": &"bark", &"water": &"water", &"light": &"leaf"}
const TAKES := {&"moss": 3, &"bark": 3, &"leaf": 4, &"stone": 4, &"water": 4}


func _palm(what: StringName) -> StringName:
	if HANDS.has(what): return HANDS[what]
	for k: StringName in HANDS: if what != &"" and String(what).begins_with(k): return HANDS[k]          # pool3, lamp_1, bed_west
	return GROUNDS.get(place.surface(), &"moss")


## Her hand, and where something knows her one hollow note of wood after it. Nothing here rings (docs/SOUND_OF_THE_CHAPTERS.md).
func _hand_on(what: StringName) -> void:
	var palm := _palm(what)
	Sound.play(StringName("hand_%s" % palm), 0.62, randf_range(0.92, 1.08), TAKES[palm])
	if what == &"": return
	await wait(0.16)
	Sound.play(&"answers", 0.42, 1.0, 3)


## Is a being of light near? 0..1; below 0 forbids all music. It brings the only music there is in play (sound.gd).
func _company() -> float: return 1.0 if is_instance_valid(_visitor) else 0.0


## All the seeds of a song: it opens, and a creature of light crosses the forest.
func song_done(s: Song) -> void:
	_songs_done.append(s.key)
	if not place.spare: Sound.play(&"sing", 0.55)
	Sound.play(&"memory", 0.55, 1.12, 0, 2)
	bloom.flow = 1.0
	bloom.wave(traveller.position.x, 3200.0, 1500.0)
	_joy = 5.0
	page.song(_songs_done.size(), songs.size())
	let_go(traveller.position + Vector2(0, -110), 7)
	_creature(s.creature)
	_save()


func _creature(which: String) -> void:
	var c := Sprite2D.new()
	_visitor = c
	c.texture = load("res://assets/environment/bloom/%s.webp" % which)
	c.material = _add
	var way := traveller.facing
	c.flip_h = way < 0.0
	c.modulate = Color(1.5, 1.4, 1.25, 0.0)
	add_child(c)
	move_child(c, $Path.get_index())
	var from := camera.position
	var t := c.create_tween()
	t.tween_method(func(v: float) -> void:
		var view := get_viewport_rect().size / camera.zoom
		c.scale = Vector2.ONE * view.x * 0.46 / c.texture.get_width() * (1.0 + 0.03 * sin(v * 40.0))
		c.position = camera.position + Vector2(way * lerpf(-0.62, 0.66, v) * view.x, -view.y * (0.06 + 0.13 * sin(v * PI)))
		c.rotation = way * (-0.24 * cos(v * PI))
		c.modulate.a = smoothstep(0.0, 0.14, v) * (1.0 - smoothstep(0.80, 1.0, v)), 0.0, 1.0, 6.5)
	t.tween_callback(c.queue_free)


# ------------------------------------------------------------------ gathering and hints

func _gather() -> void:
	var heart := traveller.position + Vector2(0, -105)
	for kind: Node in [$Flowers, $Feathers]:
		for f: Sprite2D in kind.get_children():
			var name_of := kind.name + "/" + f.name
			if gathered.has(name_of): continue
			if not f.has_meta(&"home"): f.set_meta(&"home", f.position.y)
			f.position.y = float(f.get_meta(&"home")) + 7.0 * sin(Time.get_ticks_msec() * 0.0021 + f.position.x)
			f.rotation = 0.08 * sin(Time.get_ticks_msec() * 0.0013 + f.position.x)
			var middle_of := f.position + Vector2(0, 37)
			if absf(middle_of.x - heart.x) > (90.0 if traveller.swimming else 62.0) or absf(middle_of.y - heart.y) > 125.0: continue
			gathered[name_of] = true
			f.set_meta(&"was", [Vector2(f.position.x, f.get_meta(&"home")), f.scale])
			bloom.add(0.07)
			bloom.wave(f.position.x, 1500.0 if gathered.size() == 1 else 560.0, 1250.0)
			if gathered.size() == 1: Sound.play(&"sing", 0.32 if place.spare else 0.60, 1.0, 0, 2)          # the first flower of all: the forest wakes
			if kind == $Flowers: _chime(); traveller.petals = minf(Traveller.PETALS, traveller.petals + 0.34)
			else: Sound.play(&"feather", 0.55); _joy = 3.0
			var t := f.create_tween().set_parallel()
			f.set_meta(&"flies", t)
			t.tween_property(f, ^"position", heart + Vector2(-20, -40), 0.35).set_ease(Tween.EASE_IN)
			t.tween_property(f, ^"scale", f.scale * 0.35, 0.35)
			t.chain().tween_property(f, ^"modulate:a", 0.0, 0.12)
			page.gathered(count("Flowers"), $Flowers.get_child_count(), count("Feathers"), $Feathers.get_child_count())


## A flower let go of its stem: a small soft sound, never twice the same.
func _chime() -> void:
	var now := Time.get_ticks_msec()
	_run_of = _run_of + 1 if now - _last_chime < 2600 else 0
	_last_chime = now
	Sound.play(&"pluck", 0.42, randf_range(0.88, 1.15), 4)
	if not place.spare: Sound.play(StringName("ting_%d" % (mini(_run_of, 5) + randi() % 3)), 0.20)


func count(kind: String) -> int:
	return gathered.keys().filter(func(k: String) -> bool: return k.begins_with(kind)).size()


var ask := &""                           # what a moment asks of her hands while it plays
func _word(_what: StringName) -> StringName: return &"touch"
func _doing(what: StringName) -> String: return "Wake the stone" if what in [&"root", &"light", &"bamboo", &"night"] else "Touch"          ## what her hand will do there, in two or three words


func fled_from() -> bool: return get("fade") != null and (get("fade") as Node).get("running") == true          ## in a chase nobody is taught anything


func _high_above() -> bool:
	_sails_for = _sails_for + get_process_delta_time() if traveller.gliding else 0.0
	return _sails_for > 1.1 and on_land(traveller.position.x) - traveller.position.y > 620.0


var _sails_for := 0.0
func _hints() -> void:
	page.hint = ask
	page.over = Vector2.INF
	if busy: return
	if _touchable() != &"":
		if traveller.interacting <= 0.0 and _touchable() != &"wall": page.hint = _word(_touchable()); page.over = gold.over(_touchable()); page.about = _touchable(); page.does = _doing(_touchable())          # the wall has its own word, over her head
		return
	if basket.guest != null and traveller.interacting <= 0.0:
		page.hint = &"touch"
		page.over = basket.guest.position + Vector2(0, -190)
		page.about = &"guest"
		page.does = "Give it flowers"
		return
	if _lesson > 0.0: page.hint = &"checkpoint"; return
	if traveller.gliding and not fled_from() and _high_above() and page._seen(&"swoop") < 1: page.hint = &"swoop"; return          # once, where there is room for it
	var own := _own_hint()
	if own != &"": page.hint = own; return
	for h: Marker2D in $Hints.get_children():
		if h.get_meta(&"text") == &"glide" and not traveller.scarf_awake: continue
		if absf(h.position.x - traveller.position.x) < float(h.get_meta(&"reach")) and absf(h.position.y - traveller.position.y) < 170.0 and not traveller.climbing: page.hint = h.get_meta(&"text")


# ------------------------------------------------------------------ blows

func _struck(at: Vector2, radius: float, power: int) -> void:
	var round_her := radius > 200.0
	if not round_her: _arc()
	Sound.play(&"swing", 0.45, randf_range(0.9, 1.15) - 0.12 * power)
	if traveller.is_on_floor(): thump(Vector2(at.x, traveller.position.y), 0.22 + 0.10 * power)          # the grass feels the staff
	for f in get_tree().get_nodes_in_group(&"foe"):
		if (f.call(&"heart") as Vector2).distance_to(at) > radius + (60.0 if f is Choked else (95.0 if f is PaleMoth else 34.0)): continue
		if f.call(&"take", traveller.position, power, round_her):
			_hold_still(0.045 + 0.02 * power)
			shake(4.0 + 2.0 * power, 0.2)
			if not traveller.is_on_floor() and not traveller.swimming: traveller.velocity.y = minf(traveller.velocity.y, -260.0)      # a blow in the air holds her up


## Where wood meets something, time stands for a moment: that is how heavy it was.
func _hold_still(seconds: float) -> void:
	if director != null or Engine.time_scale < 0.5: return
	Engine.time_scale = 0.06
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = TEMPO if director == null else 1.0


func _arc() -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/foes/slash.webp")
	s.material = _add
	var turn: int = traveller._combo
	s.position = traveller.position + Vector2(traveller.facing * 26.0, -104.0)
	s.scale = Vector2(traveller.facing, 1.0 if turn != 1 else -1.0) * (0.86 if turn != 2 else 1.06)
	s.rotation = traveller.facing * (-0.5 if turn == 0 else 0.5) + (traveller.velocity.angle() if traveller.swimming and traveller.velocity.length() > 60.0 and traveller.facing > 0.0 else 0.0)
	s.modulate = Color(0.80, 0.56, 0.28, 0.62)          # a breath of light along its way: what hits is the staff, not the light (0.87)
	add_child(s)
	move_child(s, traveller.get_index() + 1)
	var t := s.create_tween().set_parallel()
	t.tween_property(s, ^"rotation", s.rotation + traveller.facing * (0.9 if turn != 1 else -0.9) * (2.4 if turn == 2 else 1.0), 0.20)
	t.tween_property(s, ^"modulate:a", 0.0, 0.16).set_delay(0.08)
	t.chain().tween_callback(s.queue_free)


func _bloomed() -> void:
	Sound.play(&"bloom", 0.85)
	shake(7.0, 0.5)
	thump(traveller.position, 1.0)
	place.gust(0.8)
	var at := traveller.position + Vector2(0, -98)
	for k in 3:
		var s := spot(at, Vector2(80, 80), [Color(1.0, 0.86, 0.5, 0.9), Color(1.0, 0.55, 0.2, 0.7), Color(0.5, 1.0, 0.9, 0.4)][k])
		var t := s.create_tween().set_parallel()
		t.tween_property(s, ^"scale", Vector2.ONE * (17.0 + 5.0 * k), 0.38).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(s, ^"modulate:a", 0.0, 0.5)
		t.chain().tween_callback(s.queue_free)
	let_go(at, 0)


## Afterimages of light behind a rush.
func _trail() -> void:
	for i in 6:
		var s := spot(traveller.position + Vector2(0, -98), Vector2(90, 150), Color(0.45, 0.95, 0.90, 0.55))
		var t := s.create_tween()
		t.tween_property(s, ^"modulate:a", 0.0, 0.34)
		t.tween_callback(s.queue_free)
		await get_tree().create_timer(0.034, false, true).timeout


## A place on the ground where something is about to happen.
func warn(at: Vector2, seconds: float) -> void:
	var s := spot(at + Vector2(0, 6), Vector2(40, 16), Color(1.0, 0.34, 0.16, 0.95))
	var t := s.create_tween()
	t.tween_property(s, ^"scale", Vector2(120, 26) / 32.0, seconds)
	t.tween_property(s, ^"modulate:a", 0.0, 0.12)
	t.tween_callback(s.queue_free)


## What a foe was holding: petals, sparks and butterflies.
func let_go(at: Vector2, butterflies: int) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.material = _add
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 34
	p.lifetime = 0.9
	p.spread = 180.0
	p.gravity = Vector2(0, -60)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 430.0
	p.damping_min = 260.0
	p.damping_max = 420.0
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.26
	p.color = Color(1.6, 1.0, 0.45, 0.9)
	p.position = at
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true
	for i in butterflies:
		var b := Sprite2D.new()
		b.texture = load("res://assets/environment/foes/butterfly.webp")
		b.hframes = 3
		b.scale = Vector2.ONE * randf_range(0.6, 0.95)
		b.position = at
		b.modulate = [Color.WHITE, Color(1.2, 1.1, 0.7), Color(0.8, 1.1, 1.3)][i % 3]
		add_child(b)
		var way := Vector2(randf_range(-260, 260), randf_range(-520, -330))
		var t := b.create_tween()
		t.tween_method(func(v: float) -> void:
			b.position = at + way * v + Vector2(sin(v * 17.0 + i * 2.0) * 34.0, sin(v * 23.0 + i) * 16.0)
			b.frame = [0, 1, 2, 1][int(v * 44.0) % 4], 0.0, 1.0, randf_range(2.4, 3.4))
		t.parallel().tween_property(b, ^"modulate:a", 0.0, 0.6).set_delay(2.2)
		t.tween_callback(b.queue_free)


const ARRIVE := {"lamps": &"arrive_dusk", "nest": &"arrive_night", "chapter2": &"arrive_river", "stairs": &"arrive_river", "chapter3": &"arrive_bamboo", "ridge": &"arrive_ridge", "deep": &"arrive_night", "chapter4": &"arrive_night", "garden": &"arrive_night", "chapter5": &"arrive_ruin", "well": &"arrive_ruin", "chapter6": &"arrive_heart"}


## The first notes of the Mahua's call, on the instrument of this place, while its name is shown. Not over the music of a scene.
func arrive() -> void:
	if ARRIVE.has(key) and Sound._music == null: Sound.score(ARRIVE[key], 0.50, 0.3)


## The forest teaches her something: a pause, a light, one line, and how to use it.
func learn(what: StringName) -> void:
	if traveller.wisdom.has(what): return
	traveller.wisdom.append(what)
	if what == &"wind": traveller.scarf_awake = true
	traveller.petals = Traveller.PETALS
	if page.may_pause == false: return
	Sound.play(&"wake", 0.7, 1.12)
	_bloomed()
	if _company() >= 0.0: Sound.score(&"wonder", 0.42, 0.3)
	page.wisdom(WISDOM[what])
	await wait(3.4)


# ------------------------------------------------------------------ story moments

func near(at: Vector2, wide := TOUCH, high := 60.0) -> bool:
	return absf(traveller.position.x - at.x) < wide and absf(traveller.position.y - at.y) < high


func _moment(look: Vector2, zoom: float) -> void:
	busy = true
	traveller.held = true
	focus = look
	focus_zoom = zoom
	# where she herself is what we are to see, the picture comes nearer to her: her face, not only her figure
	var her := traveller.position + Vector2(0, -140)
	if not calm_eye and zoom > 0.84 and look.distance_to(her) < 300.0:
		focus = look.lerp(her, 0.30)
		focus_zoom = minf(zoom * 1.17, 1.46)


func _moment_over() -> void:
	focus = Vector2.INF
	traveller.held = false
	busy = false
	if _moved_on(): _save()                                 # a moment that only showed something is nothing to save


func wait(seconds: float) -> void: await get_tree().create_timer(seconds, false, true).timeout


## The card at the end of a chapter, then on to the next one (or back to the title).
func _the_end(big: String, small: String, next: String) -> void:
	_save(true)
	page.title(big, small)
	if next != "" and Sound._music == null: Sound.score(&"leave", 0.52, 0.4)
	await wait(4.5)
	page.clear_title()
	if not _saves: return _moment_over()                  # tests and films stay here
	await page.fade(1.0, 1.6)
	if Journey.demo: Journey.thanks = {flowers = [count("Flowers"), $Flowers.get_child_count()], feathers = [count("Feathers"), $Feathers.get_child_count()], songs = [_songs_done.size(), songs.size()]}
	if next == "" or Journey.demo: Journey.title()
	else: Journey.go(next, not key in INSIDE)             # every level begins at its beginning, however far she once was in it (0.92)


# ------------------------------------------------------------------ falling, saving

func _fallen(taken := false) -> void:
	if busy: return
	busy = true
	traveller.held = true
	if _saves: Journey.count(key, "falls")
	if taken: Sound.play(&"caught", 0.9)
	await page.fade(1.0, 0.5 if taken else 0.28)
	traveller.petals = Traveller.PETALS
	bloom.fallen()
	for f in get_tree().get_nodes_in_group(&"foe"): f.call(&"reset")
	_calm_down()
	if _give_back(): return                                     # the level itself has changed since: it opens again as it was saved
	traveller.place(_back_at())
	settle_camera()
	await wait(0.15)
	traveller.held = false
	busy = false
	page.fade(0.0, 0.45)


## Where she wakes after a fall: at the last light.
func _back_at() -> Vector2: return _start if light_index < 0 else (_crooks[light_index].node as Node2D).position + Vector2(-10, -8)


## The one rule (0.92, asked for by the lead): what has happened since "Game saved" stood in the corner is gone when she falls. So every save says so, and holds everything.
const INSIDE: Array[String] = ["stairs", "garden"]          # they lie in the middle of a chapter and lead back into it
var _as_saved := {}                          # everything as it was last saved


func _save(quiet := false) -> void:
	_as_saved = _everything().duplicate(true)
	if not quiet: page.saved()
	if not _saves: return
	Journey.write(key, _as_saved)
	Journey.keep_times()


func _everything() -> Dictionary:
	var all := {version = version, light = light_index, gathered = gathered.keys(), finished = finished, wisdom = traveller.wisdom.map(func(w: StringName) -> String: return String(w)), foes = _gone_foes(), songs = _songs_done, given = basket.given, fed = basket.fed.keys()}
	all.merge(_state())
	return all


const LOOSE: Array[String] = ["gathered", "given", "fed", "foes", "light", "version"]          # what can be given back without opening the level again
func _moved_on() -> bool:
	var now := _everything()
	for k: String in now: if not k in LOOSE and not _same(now[k], _as_saved.get(k)): return true
	return false


## As good as the same: things that float or settle never lie still to the last pixel.
static func _same(a: Variant, b: Variant) -> bool:
	if a is Dictionary and b is Dictionary: return a.size() == b.size() and a.keys().all(func(k: Variant) -> bool: return b.has(k) and _same(a[k], b[k]))
	if a is Array and b is Array: return a.size() == b.size() and range(a.size()).all(func(i: int) -> bool: return _same(a[i], b[i]))
	if a is Vector2 and b is Vector2: return a.distance_to(b) < 12.0
	if a is float and b is float: return absf(a - b) < 12.0
	return typeof(a) == typeof(b) and a == b


## Gives back what she has taken since the last save. True: the whole level has to be opened again, and is.
func _give_back() -> bool:
	if _saves and _moved_on():
		Journey.fell = true
		Journey.write(key, _as_saved)
		get_tree().reload_current_scene()
		return true
	for k: String in gathered.keys():
		if k in _as_saved.gathered: continue
		gathered.erase(k)
		var f := get_node(NodePath(k)) as Sprite2D
		if f == null or not f.has_meta(&"was"): continue
		var t := f.get_meta(&"flies") as Tween
		if t != null: t.kill()
		f.position = f.get_meta(&"was")[0]
		f.scale = f.get_meta(&"was")[1]
		f.modulate.a = 1.0
	basket.empty_to(_as_saved.given, _as_saved.fed)
	for f in get_tree().get_nodes_in_group(&"foe"): if f.get(&"gone") and not String(f.name) in _as_saved.foes and f.has_method(&"come_back"): f.call(&"come_back")
	return false


func _gone_foes() -> Array: return get_tree().get_nodes_in_group(&"foe").filter(func(f: Node) -> bool: return f.get(&"gone")).map(func(f: Node) -> String: return String(f.name))


func _load() -> void:
	var from := Journey.read(key)
	if from.get("version", 0) != version: return
	light_index = clampi(from.get("light", -1), -1, _crooks.size() - 1)
	for k: String in from.get("gathered", []):
		var n := get_node_or_null(NodePath(k)) as Sprite2D
		if n != null: gathered[k] = true; n.hide()
	finished = from.get("finished", false)
	basket.given = from.get("given", 0)
	for k: String in from.get("fed", []): basket.fed[k] = true
	_songs_done = from.get("songs", [])
	for w: String in from.get("wisdom", []): if not traveller.wisdom.has(StringName(w)): traveller.wisdom.append(StringName(w))
	for f: Node2D in get_tree().get_nodes_in_group(&"foe"): if String(f.name) in from.get("foes", []): f.set(&"gone", true); f.hide()
	_restore(from)
	if light_index >= 0: traveller.place((_crooks[light_index].node as Node2D).position + Vector2(-10, -8))


func _begin_again() -> void:
	if _saves: Journey.write(key, {})
	Journey.play_opening = false
	get_tree().paused = false
	get_tree().reload_current_scene()
