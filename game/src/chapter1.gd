extends Chapter
## Chapter 1: The Fading Bloom. From golden woodland, through the high boughs, to a grove losing its colour,
## under the old roots, and up to the tree that has stopped flowering.
## Placement lives in the scene; this script only says what happens.

const GOLD := {near = Color("e8b25c"), away = Color("22403a"), shade = Color(0.76, 0.76, 0.68), sun = Vector2(0.64, 0.30), zoom = 0.92, lift = 0.0}
const HIGH := {near = Color("ecbd6a"), away = Color("284a40"), shade = Color(0.80, 0.82, 0.72), sun = Vector2(0.60, 0.26), zoom = 0.80, lift = -60.0}
const PALE := {near = Color("d9ab62"), away = Color("23403c"), shade = Color(0.74, 0.76, 0.76), sun = Vector2(0.62, 0.28), zoom = 0.86, lift = 0.0}
const DREAD := {near = Color("c8824a"), away = Color("1b2c30"), shade = Color(0.76, 0.76, 0.78), sun = Vector2(0.80, 0.34), zoom = 0.80, lift = 20.0}
const OLD := {near = Color("e08038"), away = Color("1c2c2c"), shade = Color(0.68, 0.72, 0.70), sun = Vector2(0.52, 0.50), zoom = 0.78, lift = 0.0}
const PALL := {near = Color("7f8c7c"), away = Color("1a2a2b"), shade = Color(0.60, 0.64, 0.66)}      # the first silence: the sun goes out of the grove
const WAY: Array = [[2900, GOLD], [3300, HIGH], [3800, HIGH], [4300, GOLD], [5300, HIGH], [6900, HIGH], [7900, PALE], [9250, PALE], [9700, DREAD], [22068, DREAD], [23168, OLD], [24668, OLD], [25368, PALE], [27468, PALE]]
const POOLS := [[520, 210, 1.0], [1450, 260, 1.0], [2660, 190, 0.9], [4300, 240, 1.0], [5240, 190, 1.0], [6060, 200, 0.8], [6900, 160, 0.6], [7560, 170, 0.6], [8330, 130, 0.4], [9500, 170, 0.5], [22728, 160, 0.4], [26788, 180, 0.6], [27768, 210, 0.6], [28808, 340, 0.8]]
const CHASE_FROM := 9600.0               # the Fade comes when she passes here
const CHASE_LIGHT := 3                   # the light before the chase, and
const ALOFT := 14000.0                   # here the road leaves the ground and goes up into the trees
const REST := Vector2(16480, -158)       # the bough half way: who has reached it wakes there again
const LEAP := 18400.0                    # from here on there is only air
const LANDS := 22118.0
const SAFE_LIGHT := 4                    # the one that holds the Fade back

var bridge_grown := false
var fade: Fade
var awake := {&"First": false, &"Second": false}
var gate_open := false
var bloom_air := 0.0                     # the opening: the glade as it was before the fading
var pall := 0.0                          # 0..1 of it
var lies := [-1, -1]                     # in which mouth the low and the high boulder lie, -1: in none
var plugged := [false, false, false]     # the mouths of the breathing hollow, from left to right. Two of them, whichever, and the way is open
var _breath: Array[Area2D] = []          # what blows out of each
var _fluff: Array[CPUParticles2D] = []
var old_wall := false                    # the painting on the hidden house is awake
var near_wall := false                   # touch.gd asks: there is something to look at
var _shy: Node2D
var led := false                          # the deer has let her come with it: the leaves are open
var _leaned := 0.0
var _heard_it := false
var _after := 0.0
var _freed := false                      # the stone is off the mouth out there
var _card_up := false
var _seeds := {}
var _dread: Dictionary = {}              # the voice of the Fade: it comes from where the Fade is
var _dread_leaves: Dictionary = {}
var _calls := 0.0                        # until the storm calls again
var _drafts: Array[Dictionary] = []
var _flew := false                       # the scarf has carried her over the gully
var _rested := false                     # she has reached the bough half way
var _silenced := false                   # the first silence has passed
var _fled := false                       # the birds have gone before the Fade
var _wood: Node                          # wildwood.gd: who lives here and speaks, what she brushes against, and the music
var _pattern: Dictionary
var _scarf: Dictionary
var _at_the_wall := 0.0                  # seconds she has stood before the first wall without her scarf


func _ready() -> void:
	key = "chapter1"
	version = 2
	middle = 11500.0
	width = 30368.0
	begins = -3500.0
	ceiling = -900.0
	floor_line = 1900.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	for at: Array in [[28168.0, 0.50, 330.0], [29468.0, 0.50, 330.0]]:
		var m := PALE.duplicate()
		m.x = at[0]
		m.zoom = at[1]
		m.lift = at[2]
		moods.append(m)
	read_land("res://assets/environment/chapter1/pieces.json")
	for p: Array in POOLS: pools.append({x = float(p[0]), y = 1228.0 if p[0] == 1450 else (558.0 if p[0] == 6060 else on_land(p[0])), half = float(p[1]), power = float(p[2]), warm = 0.0})
	for s: Node2D in $SeedLamps.get_children():
		var at := s.position + Vector2(2.0, 474.0) * s.scale
		_seeds[s.name] = add_lamp(at, on_land(at.x) if s.name != &"First" else 582.0, 0.0)
	_scarf = add_lamp($ScarfStone.position + Vector2(0, -90), $ScarfStone.position.y, 0.0)
	_pattern = add_lamp($Pattern.position + Vector2(0, -154), $Pattern.position.y, 0.0)
	fade = Fade.new()
	add_child(fade)
	fade.setup(self, load("res://assets/environment/cloud.tres"))
	fade.caught.connect(_fallen.bind(true))
	for n in $Deer.get_children() + $Birds.get_children() + $Springs.get_children() + get_tree().get_nodes_in_group(&"crumble"): n.set(&"traveller", traveller)
	MahuaTree.show_life($Path/Mahua, 0.0)
	_make_the_hollow()
	_make_the_hidden_place()
	_set_the_place()
	_wood = (load("res://src/wildwood.gd") as GDScript).new()
	_wood.world = self
	add_child(_wood)
	begin("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	traveller.opened.connect(_first_flight)
	_glimpse(7100.0, 9000.0)


## What this road sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.windy = true
	place.wild = true
	place.spare = true
	small.butterflies = 4
	small.birds = 4
	place.surfaces = [[-4000, 7180, &"moss"], [7180, 22408, &"leaf"], [22408, 25268, &"earth"], [25268, 32000, &"leaf"]]
	# the single voices are in wildwood.gd: birds with their perches, small things on the floor, gusts, the music
	place.zones = [
		{from = -6000.0, to = -260.0, ease = 760.0, beds = {&"air_hidden": 0.90}, room = Vector2(0.24, 0.58), details = []},          # behind the leaves: another air, close and warm
		{from = -260.0, to = 2700.0, ease = 760.0, beds = {&"wood_air": 0.50, &"wood_insects": 0.62}, details = [place.TWIG]},          # welcoming: warm, close, full of small life
		{from = 2700.0, to = 4300.0, ease = 700.0, beds = {&"wood_air": 0.78, &"wood_insects": 0.40}, details = [place.TWIG, place.CREAK]},          # the gully: open to the wind
		{from = 4300.0, to = 7300.0, ease = 900.0, beds = {&"wood_air": 0.64, &"wood_insects": 0.50}, details = [place.CREAK, place.TWIG]},          # up among the leaves
		{from = 7300.0, to = 22668.0, ease = 1500.0, beds = {&"air_pale": 0.58, &"wood_air": 0.12}, details = [place.TWIG, place.CREAK]},          # dry: the insects have stopped
		{from = 22618.0, to = 25168.0, ease = 700.0, beds = {&"air_cave": 0.90}, room = Vector2(0.34, 0.78), details = [place.DRIP]},
		{from = 25118.0, to = 26518.0, ease = 700.0, beds = {&"air_chasm": 0.60}, room = Vector2(0.14, 0.95), details = []},
		{from = 26518.0, to = 34000.0, ease = 1100.0, beds = {&"air_pale": 0.42}, details = [{sound = &"joint", of = 4, every = Vector2(17, 34), loud = 0.30, up = -300.0, reach = 2600.0}]}]
	place.frames = [
		{from = -2500.0, to = -330.0, ease = 480.0, zoom = 0.72, look = Vector2(-300, -110)},      # the hollow behind the leaves: both banks, and the air between
		{from = 2600.0, to = 2950.0, ease = 420.0, zoom = 0.80, look = Vector2(60, -150)},          # the first wall, and what rises before it
		{from = 2950.0, to = 3850.0, ease = 700.0, zoom = 0.94, look = Vector2(60, -30)},          # the gully: both banks and the light in it
		{from = 5700.0, to = 7050.0, ease = 500.0, zoom = 0.86},                                    # the hollow, and all its mouths
		{from = 8420.0, to = 9200.0, ease = 700.0, zoom = 0.92, look = Vector2(90, 0)},            # the bridge
		{from = 14100.0, to = 18300.0, ease = 700.0, zoom = 0.96, look = Vector2(60, 40)},          # up in the trees
		{from = 18700.0, to = 21700.0, ease = 900.0, zoom = 0.76, look = Vector2(200, 130)},       # the great glide: small in all that air
		{from = 24118.0, to = 25018.0, ease = 700.0, zoom = 0.95, look = Vector2(110, -30)},       # the gate
		{from = 25118.0, to = 26468.0, ease = 600.0, zoom = 0.90, look = Vector2(40, 30)}]         # the chasm, with its depth
	place.arrivals = [
		{at = 7380.0, zoom = 0.88, seconds = 5.0},                                                  # out of the high boughs: the colour thins
		{at = 23148.0, zoom = 0.84, seconds = 5.5},                                                 # under the old roots
		{at = 27068.0, zoom = 0.62, seconds = 7.5, look = Vector2(28640, 60)}]                     # the tree, for the first time


func _cinematic() -> Node: return Opening.new()


func _argument(arg: String) -> void:
	match arg:
		"--scarf": _restore_scarf()
		"--west": _restore_scarf(); open_the_leaves(); west = -4480.0; $Curtain.modulate.a = 0.0
		"--painted": old_wall = true; _wall_awake(4000.0)
		"--card": page.card(FACT[0], FACT[1])
		"--chase": _restore_scarf(); _restore_bridge(); light_index = CHASE_LIGHT
		"--woken": _restore_scarf(); _restore_bridge(); awake[&"First"] = true; awake[&"Second"] = true; _restore_lamps(); _restore_gate()


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	ceiling = -900.0 if traveller.position.x < 26400.0 else -2200.0          # the Mahua is higher than anything before it
	_far_off()
	traveller.sheer = Vector2.ZERO if bridge_grown else Vector2(8500, 9420)          # without the bridge the chasm is too wide
	every_frame(delta)
	_chase()
	_hollow(delta)
	_hidden_place(delta)
	_quiet_places()
	if fade.running: bloom.drain(fade.x + 80.0, delta)
	_beds()
	_wood.frame(delta)
	finish_frame(delta)


## In her first minute the forest opens and she sees it, a long way off: the tree she is going to (0.79). Then the trees close again.
func _far_off() -> void:
	var x: float = camera.position.x
	_before_the_wall(get_process_delta_time())
	_show_far($Distance/Afar, 1.0 - smoothstep(1900.0, 3100.0, x))


func _show_far(s: Sprite2D, much: float) -> void:
	s.visible = much > 0.01
	if s.visible: (s.material as ShaderMaterial).set_shader_parameter(&"opacity", much)


func mood(x: float) -> Dictionary:
	if not air.is_empty(): return air
	if bloom_air <= 0.0 and pall <= 0.0: return super(x)
	var m := super(x).duplicate()
	for k: String in PALL: m[k] = lerp(m[k], PALL[k], pall)
	for k: String in ["near", "away", "shade", "sun"]: m[k] = lerp(m[k], GOLD[k], bloom_air)
	return m


func _back_at() -> Vector2: return REST if _rested else super()


func _woke(light: int) -> void:
	if light == SAFE_LIGHT: _rested = false; fade.hold_back(); shake(9.0, 1.2); _after_the_fade(); create_tween().tween_property(self, ^"pall", 0.0, 3.0)


func _lost() -> bool: return traveller.position.y > (1640.0 if traveller.position.x < 8600.0 else 1400.0)
func _calm_down() -> void: fade.reset(); place.hush(1.0, 2.0)


## Three sleeping songs, each harder than the last. The seeds hang where her leaps really go (tests/chapter1.tscn -- --songs).
func _songs() -> Array: return [
	{key = "wind", at = Vector2(2620, 1234), seconds = 8.5, creature = "bird", seeds = [Vector2(2790, 1090), Vector2(2786, 850), Vector2(2800, 580), Vector2(2985, 430), Vector2(3330, 455), Vector2(3590, 500), Vector2(3800, 560), Vector2(3960, 610)]},
	{key = "boughs", at = Vector2(6085, 564), seconds = 4.8, creature = "butterfly", seeds = [Vector2(6310, 465), Vector2(6448, 272), Vector2(6541, 228), Vector2(6700, 385), Vector2(6560, 205), Vector2(6440, 145), Vector2(6290, 228)]},
	{key = "chasm", at = Vector2(25093, 780), seconds = 8.6, creature = "deer", seeds = [Vector2(25259, 480), Vector2(25358, 425), Vector2(25522, 622), Vector2(25761, 385), Vector2(25958, 537), Vector2(25795, 284), Vector2(25698, 325), Vector2(25958, 410), Vector2(26208, 540), Vector2(26390, 361), Vector2(26498, 265), Vector2(26638, 455)]}]


func _own_feeling() -> StringName:
	if fade.running: return &"afraid"
	return &"wonder" if focus != Vector2.INF or (traveller.position.x > 27968.0 and not finished) else &""
func _own_hint() -> StringName:
	if fade.running and traveller.position.x < CHASE_FROM + 700.0: return &"run"
	# the wall that only the scarf gets over (0.83): she who walked past the stone is told of it, once she has stood here for a while
	var p := traveller.position
	if p.x > 2660.0 and p.x < 2915.0 and p.y > 1180.0:
		if traveller.scarf_awake: return &"wind_up"
		if _at_the_wall > 2.0: return &"go_back"
	return _shy.hint if is_instance_valid(_shy) else &""


func _chase() -> void:
	if fade.running:
		look_ahead = 330.0
		_through_the_trees()
		_calls -= get_process_delta_time()
		if _calls < 0.0: _calls = randf_range(7.0, 11.0); Sound.play_at(&"storm_call", Vector2(fade.x - 500.0, traveller.position.y), 0.75, randf_range(0.92, 1.04), 3, 3600.0)          # it is heard where it is: behind her
		shake(clampf(1.0 - (traveller.position.x - fade.x) / 900.0, 0.0, 1.0) * 5.0 + 1.0, 0.4)
	else:
		look_ahead = 170.0
		if light_index <= CHASE_LIGHT and not busy and bridge_grown and traveller.position.x > CHASE_FROM and traveller.position.x < 22168.0:
			light_index = CHASE_LIGHT                                 # however she came here: the storm always comes (0.86)
			fade.start()
			Sound.play(&"storm_wakes", 0.8)
			_calls = 6.5
			shake(14.0, 1.4)
			place.gust(1.0)
			place.glance(Vector2.INF, 0.86, 3.4)
			place.hush(0.3, 1.5)


## The middle and the end of the chase. Up in the trees she climbs more than she runs, so it comes on more slowly from behind; but the ground is lost.
func _through_the_trees() -> void:
	var she := traveller.position
	var up := smoothstep(ALOFT - 200.0, ALOFT + 300.0, she.x)
	fade.swift = lerpf(1.0, 0.86, up) if she.x < REST.x else lerpf(0.88, 1.0, smoothstep(REST.x + 300.0, LEAP, she.x))
	var goal := INF
	if she.x > ALOFT - 100.0 and she.x < LANDS - 700.0: goal = 640.0 if she.x < LEAP else 760.0
	if goal == INF: fade.flood = INF if fade.flood > 1700.0 else fade.flood + 900.0 * get_process_delta_time()
	else: fade.flood = move_toward(minf(fade.flood, 1500.0), goal, 170.0 * get_process_delta_time())
	if not _rested and she.x > REST.x - 100.0 and traveller.is_on_floor() and she.y < 0.0:
		_rested = true                                       # one bough that still has its colour
		let_go(she + Vector2(0, -120), 5)
		Sound.play(&"lamp", 0.35, 1.2)
		bloom.wave(she.x, 700.0, 1000.0)


## The first silence, and the birds that know before she does. She walks on through both.
func _quiet_places() -> void:
	var x := traveller.position.x
	if busy or fade.running: return
	if not _silenced and x > 7900.0 and x < 8600.0 and traveller.is_on_floor():
		_silenced = true
		for b in $Birds.get_children(): if absf(b.position.x - x) < 900.0: b.leave()
		place.hush(0.0, 4.5)
		dim_pool(_pool(7560.0), 0.0, 3.0)
		create_tween().tween_property(self, ^"pall", 0.85, 5.0).set_trans(Tween.TRANS_SINE)
		await wait(3.4)
		dim_pool(_pool(8330.0), 0.35, 3.0)
		await wait(7.0)
		if not fade.running: place.hush(1.0, 7.0)
		create_tween().tween_property(self, ^"pall", 0.30, 6.0).set_trans(Tween.TRANS_SINE)          # some of it stays, until a light holds the Fade back
	elif not _fled and light_index <= CHASE_LIGHT and x > CHASE_FROM - 330.0 and x < CHASE_FROM:
		_fled = true
		for b in $Birds.get_children(): if b.position.x > CHASE_FROM - 400.0 and b.position.x < 10400.0: b.leave()
		var birds := Node2D.new()
		birds.set_script(load("res://src/flock.gd"))
		add_child(birds)
		move_child(birds, traveller.get_index())
		birds.rise(traveller.position + Vector2(-620, -70), Vector2(680, -170), 17, 620.0, 0.6)
		place.hush(0.0, 0.8)


func _pool(x: float) -> Dictionary: return pools.filter(func(p: Dictionary) -> bool: return p.x == x)[0]


## She stands before the first wall without her scarf. After a while the stone behind her begins to glow.
func _before_the_wall(delta: float) -> void:
	var here := not traveller.scarf_awake and traveller.position.x > 2660.0 and traveller.position.x < 2915.0
	_at_the_wall = _at_the_wall + delta if here else 0.0
	if not traveller.scarf_awake: _scarf.power = move_toward(_scarf.power, 0.55 + 0.25 * sin(Time.get_ticks_msec() * 0.003) if _at_the_wall > 1.0 else 0.0, delta * 0.7)


## It is over. For a while there is nothing at all: her light, and the ash coming down.
func _after_the_fade() -> void:
	place.hush(0.0, 1.5)
	await wait(1.6)
	place.glance(Vector2.INF, 0.86, 13.0)
	await wait(9.0)
	place.hush(1.0, 8.0)


## The scarf fills for the first time over the gully: the wind comes, and the picture opens with it.
func _first_flight() -> void:
	if _flew or traveller.position.x < 2950.0 or traveller.position.x > 3900.0: return
	_flew = true
	Sound.play(&"scarf_open", 0.30, 1.0, 0, 2)
	place.gust(1.0)
	place.glance(Vector2.INF, 0.82, 4.2)
	let_go(traveller.position + Vector2(0, -150), 0)


## What sounds because of what happens. Where she is does the rest (_set_the_place).
func _beds() -> void:
	if _dread.is_empty():
		_dread = Sound.thing(&"fade", Vector2.ZERO, 0.0, 1500.0)
		_dread_leaves = Sound.thing(&"air_fade", Vector2.ZERO, 0.0, 1500.0)
		for d: Node2D in $WarmAir.get_children(): _drafts.append(Sound.thing(&"breath", d.position, 0.7, 520.0))
	for it: Dictionary in [_dread, _dread_leaves]:
		it.at = Vector2(fade.x, traveller.position.y)
		it.loud = fade.power * (0.8 if it == _dread else 0.45)
	for i in _drafts.size(): if $WarmAir.get_child(i) in _breath: _drafts[i].loud = 0.7 if _breath.find($WarmAir.get_child(i)) == blowing() else 0.0
	for i in _drafts.size(): _drafts[i].at.y = clampf(traveller.position.y, $WarmAir.get_child(i).position.y - 500.0, $WarmAir.get_child(i).position.y + 500.0)
	Sound.bed(&"breath", 0.0 if traveller.drafts.is_empty() else 0.6)
	Sound.bed(&"chase", 0.55 if fade.running else 0.0)


# ------------------------------------------------------------------ the hidden place, left of where everything begins

const MURAL := Vector2(-3280, 860)
const WEST_MOUTH := -1050.0
const FACT := ["GOND HERITAGE", "Animals, plants and trees are painted on the walls of Gond homes. These wall pictures are called bhittichitra."]          # source and check: docs/CHAPTER_1.md
var _aside := 0.0
var _jars: Dictionary = {}               # the old jars by the door: the air blows over them
var _thrush: Dictionary = {}             # one bird, somewhere behind the house
var _behind := false                     # she is behind the leaves
var _west_air: Area2D
var _west_fluff: CPUParticles2D


func _make_the_hidden_place() -> void:
	for d: Area2D in $WarmAir.get_children(): if absf(d.position.x - WEST_MOUTH) < 5.0: _west_air = d
	_west_fluff = _fluff[0].duplicate()
	_west_fluff.position = Vector2(WEST_MOUTH, on_land(WEST_MOUTH) - 8.0)
	add_child(_west_fluff)
	move_child(_west_fluff, traveller.get_index())
	_west_blows(false)
	_wall_awake(0.0)


func _wall_awake(reach: float) -> void: (($Path/OldMural as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"reach", reach)


func _west_blows(on: bool) -> void:
	_west_air.set_deferred(&"monitoring", on)
	if not on: traveller.drafts.erase(_west_air)
	_west_fluff.amount = 54 if on else 5
	_west_fluff.lifetime = 3.4 if on else 0.8


func _hidden_place(delta: float) -> void:
	var x := traveller.position.x
	# the leaves are the edge of the world until she walks into them
	var goal := -4480.0 if x < 190.0 and led else 0.0
	if x < 190.0 or x > 260.0: west = move_toward(west, goal, delta * (1400.0 if x > 260.0 else 2600.0))
	var veil := $Curtain as Node2D
	veil.modulate.a = move_toward(veil.modulate.a, 0.10 if led and x < 210.0 and x > -620.0 else 1.0, delta * 1.7)
	_shut_leaves(delta, x)
	near_wall = false
	if _jars.is_empty():
		_jars = Sound.thing(&"jars", Vector2(-4215, 1170), 0.0, 2300.0)
		_thrush = Sound.thing(&"thrush", Vector2(-4000, 520), 0.0, 3300.0)
	# another air behind the leaves: for a breath there is nothing, then it opens
	var inside := x < -40.0
	if inside != _behind and (x < -40.0 or x > 60.0):
		_behind = inside
		if inside and director == null:
			Sound.play_at(&"deer_leaves", traveller.position, 0.7, 0.9, 3)
			place.wake()
			place.hush(0.10, 0.5)
			get_tree().create_timer(0.9, false, true).timeout.connect(func() -> void: place.hush(1.0, 3.2))
	var wake := 1.0 if old_wall else 0.62                       # the painting wakes, and the place with it
	_jars.loud = move_toward(_jars.loud, 0.80 * wake * place.life if _behind else 0.0, delta * 0.35)
	_thrush.loud = move_toward(_thrush.loud, 0.48 * wake * place.life * lerpf(1.0, 0.45, place.rest) if _behind else 0.0, delta * 0.35)
	# the picture leans after the deer while it is in the air, and comes back
	_after = move_toward(_after, 1.0 if is_instance_valid(_shy) and _shy.position.x < -730.0 and _shy.position.x > -2770.0 and x > -1300.0 else 0.0, delta * (1.9 if _after < 1.0 and is_instance_valid(_shy) and _shy.position.x > -2770.0 else 0.7))
	place.lean.x -= 640.0 * smoothstep(0.0, 1.0, _after)
	if x > 900.0: page.bubble(Vector2.INF); return
	var stone := $StoneWest as PushStone
	var free := absf(stone.position.x - WEST_MOUTH) > 78.0
	if absf(stone.position.x - WEST_MOUTH) > 135.0: stone.stuck = true          # far enough: it is not rolled all through the wood
	if free != _freed:
		_freed = free
		_west_blows(free)
		if free:
			Sound.play_at(&"openair", Vector2(WEST_MOUTH, 1450.0), 0.9, 0.62, 0, 1800.0)
			_puff(Vector2(WEST_MOUTH, on_land(WEST_MOUTH) - 6.0), 1.0, 1.0)
			_save()
	var threads := _west_air.get_node(^"Threads") as CanvasItem
	threads.modulate.a = move_toward(threads.modulate.a, 1.0 if free else 0.0, delta * 1.2)
	var near := absf(x - MURAL.x) < 330.0 and traveller.position.y < 1300.0
	near_wall = near and not _card_up
	page.bubble(traveller.position + Vector2(-20, -226) if near and not _card_up and traveller.is_on_floor() and traveller.interacting <= 0.0 else Vector2.INF)
	_aside = move_toward(_aside, 1.0 if _card_up else 0.0, delta * 0.7)          # room for the card beside the painting
	var s := smoothstep(0.0, 1.0, _aside)
	place.lean += Vector2(MURAL.x - x + 330.0, -60.0) * s
	place.tight *= lerpf(1.0, 0.84, s)
	if _card_up and (absf(x - MURAL.x) > 470.0 or traveller.position.y > 1320.0): _card_up = false; page.card_gone()


## Her hand on the old wall. The first time its colours come back; after that it only tells again. She is never held.
func _look_at_the_wall() -> void:
	_card_up = true
	if old_wall: page.card(FACT[0], FACT[1]); return
	old_wall = true
	Sound.play(&"hand_stone", 0.7, 1.0, 4)
	var stuff := ($Path/OldMural as Sprite2D).material as ShaderMaterial
	stuff.set_shader_parameter(&"hand", traveller.position + Vector2(traveller.facing * 34.0, -120.0))
	Sound.play(&"grow", 0.30, 0.8)
	Sound.score(&"rune", 0.66, 0.3)
	var t := create_tween()
	t.tween_method(_wall_awake, 0.0, 1500.0, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bloom.wave(MURAL.x, 1800.0, 900.0)
	let_go(MURAL + Vector2(0, -260), 5)
	_save()
	await wait(1.5)
	if _card_up: page.card(FACT[0], FACT[1])


## After the scarf: the deer.
func _deer_comes(first := true) -> void:
	if led or is_instance_valid(_shy): return
	_shy = (load("res://src/shy_deer.gd") as GDScript).new()
	_shy.world = self
	add_child(_shy)
	move_child(_shy, traveller.get_index())
	if first: _shy.come()
	else: _shy.hide_away()


## The leaves at the left edge of the wood. Nobody gets through alone: they give a little, rustle, and stay shut. They open for the deer, once it trusts her, and stay open.
func _shut_leaves(delta: float, x: float) -> void:
	if led: return
	if traveller.scarf_awake and not is_instance_valid(_shy) and x < 2500.0 and not busy: _deer_comes(false)          # a journey taken up again, or she was far away
	_leaned = maxf(0.0, _leaned - delta)
	var pressed := x < 270.0 and Input.get_axis(&"move_left", &"move_right") < -0.2
	if pressed and _leaned <= 0.0:
		_leaned = 2.4
		Sound.play_at(&"deer_leaves", Vector2(150, traveller.position.y - 80.0), 0.6, 0.85, 3)
		if not traveller.scarf_awake and not _heard_it: _heard_it = true; Sound.play_at(&"deer_call", Vector2(-330, 1180), 0.45, 1.0, 4, 2400.0)          # something lives behind them
	$Curtain.position.x = -9.0 * sin(minf(1.0, (2.4 - _leaned) * 2.2) * PI) * exp(-(2.4 - _leaned) * 1.4) if _leaned > 0.0 else 0.0


func open_the_leaves() -> void:
	if led: return
	led = true
	$Curtain.position.x = 0.0
	if director == null and is_instance_valid(_shy): Sound.score(&"found", 0.42, 0.3)          # something hidden: the call, far off, once
	($LeafWall/Shape as CollisionShape2D).set_deferred(&"disabled", true)
	if traveller.scarf_awake and director == null: _save()


# ------------------------------------------------------------------ the breathing hollow

const MOUTHS := [5650.0, 6530.0, 7100.0]
const HOLLOW_LIGHT := 2                  # the light beyond the gate of roots: who has woken it has been through


## The hollow has one breath. It leaves by the first mouth that is open. There are two boulders and three mouths, so one of them always lifts her: nobody is
## ever shut in. With two mouths shut the breath is strong enough for the roots across the way. Which two does not matter: a boulder may be pushed either way.
func blowing() -> int: return plugged.find(false)


func _make_the_hollow() -> void:
	for i in MOUTHS.size():
		for d: Area2D in $WarmAir.get_children(): if absf(d.position.x - MOUTHS[i]) < 5.0: _breath.append(d)
		var f := CPUParticles2D.new()                        # seed fluff: thick where the breath is, a shiver at the others
		f.texture = load("res://assets/environment/golden/petal.webp")
		f.amount = 26
		f.lifetime = 3.4
		f.position = Vector2(MOUTHS[i], on_land(MOUTHS[i]) - 8.0)
		f.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		f.emission_rect_extents = Vector2(44, 4)
		f.direction = Vector2(0, -1)
		f.spread = 9.0
		f.gravity = Vector2.ZERO
		f.initial_velocity_min = 170.0
		f.initial_velocity_max = 330.0
		f.angle_max = 360.0
		f.angular_velocity_max = 90.0
		f.scale_amount_min = 0.16
		f.scale_amount_max = 0.40
		f.color = Color(1.7, 1.55, 1.15, 0.95)
		f.color_ramp = $Pollen.color_ramp
		add_child(f)
		move_child(f, traveller.get_index())
		_fluff.append(f)
	_blow()


## Sets everything to where the breath is now.
func _blow() -> void:
	for i in MOUTHS.size():
		var on := i == blowing()
		_breath[i].set_deferred(&"monitoring", on)
		if not on: traveller.drafts.erase(_breath[i])
		_fluff[i].speed_scale = 1.0 if on else 0.35
		_fluff[i].lifetime = 3.4 if on else 0.8
		_fluff[i].amount = 54 if on else 4
		_fluff[i].emitting = not plugged[i]


func _hollow(delta: float) -> void:
	for i in MOUTHS.size():
		var threads := _breath[i].get_node(^"Threads") as CanvasItem
		threads.modulate.a = move_toward(threads.modulate.a, 1.0 if i == blowing() else 0.0, delta * 1.2)
	if absf(traveller.position.x - 6400.0) > 2400.0: return
	place.lean.y -= 150.0 * smoothstep(900.0, 1150.0, traveller.position.y) * smoothstep(5500.0, 5800.0, traveller.position.x) * (1.0 - smoothstep(7100.0, 7250.0, traveller.position.x))          # down there the way out is above her
	for s: PushStone in [$StoneLow, $StoneHigh]:
		if s.stuck: continue
		if s == $StoneHigh and s.position.y > 520.0 and not s.is_on_floor():          # a mouth lies under each end of the bough: it falls straight in. If that one is full, beside it
			var under := 1 if s.position.x < 6810.0 else 2
			s.position.x = move_toward(s.position.x, MOUTHS[under] if not plugged[under] else MOUTHS[under] + 200.0, (160.0 if not plugged[under] else 420.0) * delta)
		if not s.is_on_floor() or s.position.y < 1000.0: continue
		for i in 3: if not plugged[i] and absf(s.position.x - MOUTHS[i]) < 18.0: _plug(s, i); break


## A boulder sinks into a mouth. The breath finds another way, and the picture goes to see which.
func _plug(s: PushStone, i: int) -> void:
	var before := blowing()
	plugged[i] = true
	lies[0 if s == $StoneLow else 1] = i
	s.stuck = true
	_no_more_word()
	_sink(s, i, 0.5)
	Sound.play(&"land_stone", 0.9, 0.7, 3, 2)
	shake(6.0, 0.5)
	for k: float in [-1.0, 1.0]: _puff(Vector2(MOUTHS[i] + 50.0 * k, on_land(MOUTHS[i]) - 4.0), k, 1.0)
	_blow()
	_save()
	await wait(0.7)
	var now := blowing()
	Sound.play_at(&"openair", Vector2(MOUTHS[now], 1200.0), 0.9, 0.55, 0, 2600.0)
	var both: bool = plugged.count(true) == 2
	if not both:                                             # the roots feel it: they give a little, and one sees that there is more to come
		_roots_to(ROOTS_HALF, 1.6)
		if now == before: place.glance(Vector2(7160, 560), 0.86, 3.4)
	if now == before and not both:                                        # that one was not breathing: the other only sighs harder
		_sigh(now, 14)
		return
	if both: place.glance(Vector2(7230, 560), 0.92, 4.0)
	else: place.glance(Vector2(MOUTHS[now], 900.0), 0.80, 4.0)
	_sigh(now, 34)
	if not both: return
	_open_hollow(2.4)
	place.gust(1.0)
	shake(4.0, 1.4)
	bloom.wave(MOUTHS[now], 2600.0, 1500.0)
	bloom.flow = 1.0
	Sound.play(&"memory", 0.40, 0.9, 0, 2)
	for k in 3: if plugged[k]: _sigh(k, 24)


## The breath goes through the roots across the way, and they give way to it.
func _open_hollow(seconds: float) -> void:
	($HollowGateBody/Shape as CollisionShape2D).set_deferred(&"disabled", true)
	if seconds <= 0.0: return _roots_to(470.0, 0.0)
	Sound.play_at(&"gate_sink", Vector2(7300, 500), 0.8, 1.05, 0, 2600.0)
	for i in 6: get_tree().create_timer(0.3 + 0.3 * i, false, true).timeout.connect(func() -> void: _puff(Vector2(7300 + randf_range(-60, 60), on_land(7300) - 6.0), [-1.0, 1.0][i % 2], 0.7))
	_roots_to(470.0, seconds)


const ROOTS_HALF := 72.0                # how far one closed mouth lets them down. They still stand higher than she can leap
var _roots_home := INF
var _roots_tween: Tween

func _roots_to(down: float, seconds: float) -> void:
	var shut: Node2D = $Path/HollowGate
	if _roots_home == INF: _roots_home = shut.position.y
	if _roots_tween != null: _roots_tween.kill()
	if seconds <= 0.0: shut.position.y = _roots_home + down; return
	if down < 400.0:
		Sound.play_at(&"gate_sink", Vector2(7300, 500), 0.4, 1.25, 0, 2600.0)
		for i in 3: get_tree().create_timer(0.2 + 0.35 * i, false, true).timeout.connect(func() -> void: _puff(Vector2(7300 + randf_range(-60, 60), on_land(7300) - 6.0), [-1.0, 1.0][i % 2], 0.5))
	_roots_tween = create_tween()
	_roots_tween.tween_property(shut, ^"position:y", _roots_home + down, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func _no_more_word() -> void:
	for h: Marker2D in $Hints.get_children(): if h.position.y > 1100.0 and absf(h.position.x - 6060.0) < 5.0: h.queue_free()


func _sink(s: PushStone, i: int, seconds: float) -> void:
	s.set_physics_process(false)
	var to := Vector2(MOUTHS[i], on_land(MOUTHS[i]) - 6.0)
	if seconds <= 0.0: s.position = to
	else: create_tween().tween_property(s, ^"position", to, seconds).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


## All the seed that lay in a mouth goes up at once.
func _sigh(i: int, many: int) -> void:
	var f := _fluff[i].duplicate() as CPUParticles2D
	f.amount = many
	f.lifetime = 4.2
	f.speed_scale = 1.0
	f.one_shot = true
	f.explosiveness = 0.75
	f.emission_rect_extents = Vector2(70, 30)
	f.initial_velocity_max = 420.0
	f.scale_amount_max = 0.46
	add_child(f)
	move_child(f, traveller.get_index())
	f.restart()
	get_tree().create_timer(5.0, false, true).timeout.connect(f.queue_free)


## Where the boulders lay when she left. Who has the light on the crest has solved it, whatever an older save knows; older journeys only know which of the
## first two mouths were shut, and then it was always the low one in the first and the high one in the second.
func _restore_hollow(from: Array, where: Array) -> void:
	for k in 2:
		var i := int(where[k]) if where.size() == 2 else (k if k < from.size() and from[k] else -1)
		if i < 0 and light_index >= HOLLOW_LIGHT: i = k if not plugged[k] else plugged.find(false)
		if i < 0 or i > 2 or plugged[i]: continue
		var s: PushStone = $StoneLow if k == 0 else $StoneHigh
		plugged[i] = true
		lies[k] = i
		s.stuck = true
		_sink(s, i, 0.0)
		_no_more_word()
	if plugged.count(true) == 2: _open_hollow(0.0)
	elif plugged.has(true): _roots_to(ROOTS_HALF, 0.0)
	_blow()


# ------------------------------------------------------------------ touching

func _doing(what: StringName) -> String: return {&"scarf": "Wake the stone", &"pattern": "Wake the stone", &"mahua": "Touch the tree", &"First": "Wake the lamp", &"Second": "Wake the lamp"}.get(what, "Touch")


func _touchable() -> StringName:
	var p := traveller.position
	if not traveller.is_on_floor(): return &""
	if absf(p.x - MURAL.x) < 330.0 and not _card_up and p.y < 1300.0: return &"wall"
	if not traveller.scarf_awake and absf(p.x - $ScarfStone.position.x) < TOUCH and absf(p.y - $ScarfStone.position.y) < 60.0: return &"scarf"
	if not bridge_grown and absf(p.x - $Pattern.position.x) < TOUCH and absf(p.y - $Pattern.position.y) < 60.0: return &"pattern"
	for k: StringName in awake:
		var at: Vector2 = _seeds[k].at
		if not awake[k] and absf(p.x - at.x) < TOUCH and p.y > at.y and p.y - at.y < 200.0: return k
	if not finished and absf(p.x - 28788.0) < 150.0: return &"mahua"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not traveller.scarf_awake: out[&"scarf"] = [$ScarfStone/Asleep]
	if not bridge_grown: out[&"pattern"] = [$Pattern/Asleep]
	for k: StringName in awake: if not awake[k]: out[k] = [$SeedLamps.get_node(NodePath(k))]
	if not finished: out[&"mahua"] = [null, Vector2(28788, on_land(28788))]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"scarf": _wake_scarf()
		&"wall": _look_at_the_wall()
		&"pattern": _wake_pattern()
		&"First": _wake_lamp(&"First")
		&"Second": _wake_lamp(&"Second")
		&"mahua": _the_mahua()


# ------------------------------------------------------------------ story moments

## The pattern on the stone runs into her scarf: from now on it can carry her.
func _wake_scarf() -> void:
	_moment(traveller.position + Vector2(30, -150), 1.25)
	Sound.play(&"dust", 0.8)
	Sound.play(&"stone_wakes", 0.55, 1.0, 0, 2)
	var glow := spot(Vector2.ZERO, Vector2(10, 10), Color(1.0, 0.62, 0.22, 0.75))
	glow.position = $ScarfStone.position + Vector2(0, -90)
	var t := create_tween()
	t.tween_property($ScarfStone/Awake, ^"modulate:a", 1.0, 0.8)
	t.parallel().tween_method(func(v: float) -> void: _scarf.power = v, 0.0, 0.8, 0.8)
	t.parallel().tween_property(glow, ^"scale", Vector2.ONE * 5.0, 0.8)
	t.tween_property(glow, ^"position", traveller.position + Vector2(-6, -140), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: Sound.play(&"scarf_open", 0.24, 1.12))
	t.tween_property(glow, ^"scale", Vector2.ONE * 13.0, 0.35)
	t.tween_property(glow, ^"modulate:a", 0.0, 0.6)
	await t.finished
	glow.queue_free()
	_restore_scarf()
	page.wisdom(WISDOM[&"wind"])
	_moment_over()
	_deer_comes()
	place.hush(0.15, 2.0)                                          # the words have the forest to themselves
	await wait(8.0)
	place.hush(1.0, 7.0)


func _restore_scarf() -> void:
	traveller.scarf_awake = true
	if not traveller.wisdom.has(&"wind"): traveller.wisdom.append(&"wind")
	$ScarfStone/Awake.modulate.a = 1.0
	_scarf.power = 0.8


func _wake_pattern() -> void:
	_restore_scarf()                     # in case she walked past the first stone: the way ahead needs it
	_moment(Vector2(8860, 580), 0.80)
	Sound.play(&"dust", 0.8, 0.9)
	Sound.play(&"stone_wakes", 0.6, 0.84, 0, 2)
	get_tree().create_timer(1.3, false, true).timeout.connect(func() -> void: Sound.play(&"roots_grow", 0.5, 1.35, 0, 2))
	var t := create_tween()
	t.tween_property($Pattern/Awake, ^"modulate:a", 1.0, 1.3)
	t.parallel().tween_method(func(v: float) -> void: _pattern.power = v, 0.0, 0.8, 1.3)
	t.tween_method(_bridge_length, 0.0, 1.0, 2.8).set_trans(Tween.TRANS_SINE)
	# far behind her, something answers
	t.tween_callback(func() -> void: Sound.play(&"roar", 0.4, 0.7); shake(7.0, 1.8))
	t.tween_interval(1.4)
	await t.finished
	_restore_bridge()
	_moment_over()


func _bridge_length(v: float) -> void: (($Path/Bridge as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", v)


func _restore_bridge() -> void:
	bridge_grown = true
	$Pattern/Awake.modulate.a = 1.0
	_pattern.power = 0.8
	_bridge_length(1.0)
	($BridgeBody/Shape as CollisionPolygon2D).set_deferred(&"disabled", false)


func _lamp_glow(v: float, k: StringName) -> void:
	for n: StringName in [k, StringName(k + "Echo")]:
		_seeds[n].power = v * (1.0 if n == k else 0.7)
		(($SeedLamps.get_node(NodePath(n)) as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"tint", Color(0.3, 0.34, 0.32).lerp(Color.WHITE, v))


func _wake_lamp(k: StringName) -> void:
	awake[k] = true
	Sound.play(&"lamp", 0.8, 0.94 if k == &"First" else 1.06)
	_moment(_seeds[k].at + Vector2(0, 90), 0.9)
	var t := create_tween()
	t.tween_method(_lamp_glow.bind(k), 0.0, 1.0, 1.1)
	await t.finished
	# then look at the gate, so she (and the player) learn what the lamps are for
	focus = Vector2(24948, 590)
	focus_zoom = 0.86
	await get_tree().create_timer(1.8, false, true).timeout
	if awake[&"First"] and awake[&"Second"]:
		var g := create_tween()
		Sound.play(&"gate_sink", 0.75, 1.0, 0, 2)
		shake(5.0, 2.4)
		for i in 7: get_tree().create_timer(0.25 + 0.3 * i, false, true).timeout.connect(func() -> void: _puff(Vector2(24968 + randf_range(-70, 70), on_land(24968) - 6.0), [-1.0, 1.0][i % 2], 0.8))
		var light := spot(Vector2(25028, 520), Vector2(300, 620), Color(1.0, 0.62, 0.26, 0.0))              # what lies behind lets its light in
		g.set_parallel()
		g.tween_property(light, ^"modulate:a", 0.42, 2.4)
		g.tween_property(light, ^"scale", light.scale * 1.8, 3.0)
		g.tween_property($Path/Gate, ^"position:y", $Path/Gate.position.y + 470.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await g.finished
		_restore_gate(false)
	_moment_over()


func _restore_lamps() -> void:
	for k: StringName in awake: if awake[k]: _lamp_glow(1.0, k)


func _restore_gate(move := true) -> void:
	if gate_open: return
	gate_open = true
	if move: $Path/Gate.position.y += 470.0
	($GateBody/Shape as CollisionShape2D).set_deferred(&"disabled", true)


## The tree remembers for a breath, then forgets again. No cause is given: that belongs to later chapters.
func _the_mahua() -> void:
	finished = true
	place.hush(0.0, 1.6)
	_wood.remembers()
	_moment(Vector2(28850, -300), 0.37)
	await wait(1.2)
	# the colour, the light and the one held tone come and go together (tree_remembers in art/studio/sound.py)
	Sound.play(&"tree_remembers", 0.55, 1.0, 0, 2)
	var t := create_tween()
	t.tween_method(_tree_life, 0.0, 0.42, 3.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, ^"bloom_air", 0.75, 3.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_callback(func() -> void: $Remembered.restart()).set_delay(1.8)
	t.tween_interval(0.8)
	t.tween_method(_tree_life, 0.42, 0.0, 3.6).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(self, ^"bloom_air", 0.0, 3.6).set_trans(Tween.TRANS_SINE)
	await t.finished
	await wait(1.1)
	await _petal_falls()
	_the_end("The Fading Bloom", "End of Chapter One", "lamps")


## All is still. One petal comes down out of the empty crown, to her. Nothing is said about it.
func _petal_falls() -> void:
	get_tree().create_timer(1.0, false, true).timeout.connect(_wood.petal)          # its last note comes as the petal reaches her
	place.hush(0.35, 5.0)                                          # a breath of air comes back with it: silence, not a broken loudspeaker
	var petal := Sprite2D.new()
	petal.texture = load("res://assets/environment/golden/petal.webp")
	petal.modulate = Color(1.7, 1.4, 0.95, 0.0)
	add_child(petal)
	move_child(petal, traveller.get_index() + 1)
	var glow := spot(Vector2.ZERO, Vector2(150, 150), Color(1.0, 0.66, 0.28, 0.0))
	var from := Vector2(traveller.position.x + 210.0, traveller.position.y - 640.0)
	var to := traveller.position + Vector2(traveller.facing * 34.0, -104.0)
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		var loose := 1.0 - smoothstep(0.75, 1.0, v)
		petal.position = from.lerp(to, v) + Vector2(sin(v * 15.0) * 74.0, sin(v * 30.0) * 12.0) * loose
		petal.rotation = sin(v * 15.0 + 0.8) * 0.9 * loose
		petal.scale = Vector2(0.6 + 0.4 * absf(cos(v * 11.0)), 1.0) * 0.85
		petal.modulate.a = smoothstep(0.0, 0.08, v)
		glow.position = petal.position
		glow.modulate.a = 0.5 * petal.modulate.a
		focus = Vector2(28850, -300).lerp(to + Vector2(60, -110), smoothstep(0.05, 0.9, v))
		focus_zoom = lerpf(0.37, 0.98, smoothstep(0.05, 0.9, v)), 0.0, 1.0, 5.6)
	await t.finished
	await wait(1.8)


func _tree_life(v: float) -> void:
	# only the colour in the wood returns; leaves and flowers stay lost
	(($Path/Mahua/Wood as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"life", v * 1.9)


# ------------------------------------------------------------------ saving

func _state() -> Dictionary: return {scarf = traveller.scarf_awake, bridge = bridge_grown, first = awake[&"First"], second = awake[&"Second"], hollow = [plugged[0], plugged[1]], hollow_stones = lies.duplicate(), old_wall = old_wall, led = led, old_stone = $StoneWest.position.x if _freed else 0.0}


func _restore(from: Dictionary) -> void:
	if from.get("scarf", false): _restore_scarf()
	_restore_hollow(from.get("hollow", []), from.get("hollow_stones", []))
	if from.get("led", false) or from.get("old_wall", false) or float(from.get("old_stone", 0.0)) != 0.0: open_the_leaves()
	if from.get("old_wall", false): old_wall = true; _wall_awake(4000.0)
	if float(from.get("old_stone", 0.0)) != 0.0: $StoneWest.position.x = from.old_stone; $StoneWest.position.y = on_land(from.old_stone) - 62.0
	if from.get("bridge", false): _restore_bridge()
	awake[&"First"] = from.get("first", false)
	awake[&"Second"] = from.get("second", false)
	_restore_lamps()
	if awake[&"First"] and awake[&"Second"]: _restore_gate()
