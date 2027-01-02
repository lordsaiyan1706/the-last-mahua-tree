# No class_name on purpose: see bloom.gd.
extends Node
## What wildwood.gd does for Chapter 1, for every other level (docs/SOUND_OF_THE_CHAPTERS.md): who lives there and when they speak, how the place answers her, and when there is music.
## The voices are real recordings from India (docs/CREDITS.md), each with places where it sits. One speaks at a time; after it a pause that is never the same.
## A level only says in which state it is: hearing() in the chapter. "" as usual, or &"night" &"rain" &"dawn" &"grey" &"then"; &"none": nobody speaks and there is no music (danger, silence, a scene).

## Everybody. of: recordings. up: height over the ground. loud, far (0 near .. 1 deep in the wood), often, pair (is answered).
const WHO := {
	&"magpie_robin": {of = 4, up = 330.0, loud = 0.52, far = 0.30, often = 2.4, pair = 0.25}, &"bulbul": {of = 4, up = 240.0, loud = 0.45, far = 0.25, often = 2.4, pair = 0.45},
	&"dove": {of = 2, up = 260.0, loud = 0.50, far = 0.55, often = 1.6, pair = 0.20}, &"koel": {of = 3, up = 560.0, loud = 0.50, far = 0.85, often = 1.0, pair = 0.0},
	&"cuckoo": {of = 3, up = 560.0, loud = 0.50, far = 0.90, often = 0.9, pair = 0.0}, &"peafowl_far": {of = 3, up = 120.0, loud = 0.48, far = 0.92, often = 0.6, pair = 0.35},
	&"shama": {of = 2, up = 160.0, loud = 0.38, far = 0.35, often = 1.4, pair = 0.0}, &"drongo": {of = 2, up = 480.0, loud = 0.40, far = 0.40, often = 1.2, pair = 0.25},
	&"treepie": {of = 2, up = 460.0, loud = 0.38, far = 0.45, often = 1.0, pair = 0.30}, &"oriole": {of = 3, up = 520.0, loud = 0.48, far = 0.40, often = 1.4, pair = 0.40},
	&"kingfisher": {of = 3, up = 260.0, loud = 0.36, far = 0.40, often = 2.2, pair = 0.20}, &"waterhen": {of = 2, up = 40.0, loud = 0.40, far = 0.35, often = 1.6, pair = 0.15},
	&"lapwing": {of = 3, up = 420.0, loud = 0.32, far = 0.60, often = 1.5, pair = 0.20}, &"whistlingthrush": {of = 3, up = 180.0, loud = 0.46, far = 0.40, often = 2.2, pair = 0.0},
	&"skitterfrog": {of = 2, up = 10.0, loud = 0.36, far = 0.15, often = 1.6, pair = 0.50}, &"toad": {of = 2, up = 10.0, loud = 0.24, far = 0.50, often = 1.3, pair = 0.30},
	&"babbler": {of = 3, up = 90.0, loud = 0.27, far = 0.35, often = 1.6, pair = 0.55}, &"puffthroat": {of = 2, up = 80.0, loud = 0.42, far = 0.35, often = 2.6, pair = 0.40},
	&"iora": {of = 3, up = 420.0, loud = 0.40, far = 0.40, often = 1.9, pair = 0.25}, &"coucal": {of = 1, up = 120.0, loud = 0.60, far = 0.55, often = 1.1, pair = 0.0},
	&"junglefowl": {of = 1, up = 40.0, loud = 0.36, far = 0.80, often = 0.8, pair = 0.0}, &"francolin": {of = 2, up = 20.0, loud = 0.32, far = 0.65, often = 1.6, pair = 0.35},
	&"serpenteagle": {of = 2, up = 760.0, loud = 0.42, far = 0.75, often = 1.4, pair = 0.0}, &"kite": {of = 2, up = 820.0, loud = 0.36, far = 0.70, often = 1.3, pair = 0.10},
	&"rockchat": {of = 4, up = 300.0, loud = 0.40, far = 0.25, often = 2.6, pair = 0.0}, &"indianrobin": {of = 3, up = 130.0, loud = 0.36, far = 0.25, often = 1.8, pair = 0.20},
	&"hoopoe": {of = 2, up = 200.0, loud = 0.62, far = 0.45, often = 1.5, pair = 0.25}, &"sunbird": {of = 1, up = 170.0, loud = 0.28, far = 0.15, often = 1.1, pair = 0.0},
	&"parakeet": {of = 2, up = 620.0, loud = 0.22, far = 0.70, often = 0.8, pair = 0.30},
	&"owlet": {of = 2, up = 380.0, loud = 0.44, far = 0.60, often = 1.7, pair = 0.35}, &"spotted_owlet": {of = 2, up = 300.0, loud = 0.20, far = 0.75, often = 0.6, pair = 0.0},
	&"scops": {of = 3, up = 360.0, loud = 0.46, far = 0.65, often = 1.7, pair = 0.40}, &"nightjar": {of = 1, up = 30.0, loud = 0.36, far = 0.45, often = 1.9, pair = 0.25},
	&"jungle_nightjar": {of = 2, up = 60.0, loud = 0.40, far = 0.80, often = 1.2, pair = 0.0},
	# deep in the forest, never seen (0.84): a deer that barks at something, a large deer, langurs calling from tree to tree, a pack on the hills. Generated, unlike the birds
	&"farbark": {of = 2, up = 60.0, loud = 0.42, far = 1.0, often = 1.0, pair = 0.25}, &"farhonk": {of = 2, up = 60.0, loud = 0.40, far = 1.0, often = 0.8, pair = 0.0},
	&"farwhoop": {of = 2, up = 420.0, loud = 0.42, far = 1.0, often = 1.0, pair = 0.20}, &"farhowl": {of = 2, up = 200.0, loud = 0.40, far = 1.0, often = 0.9, pair = 0.0}}

const WILD := {&"day": [&"farbark", &"farhonk", &"farwhoop"], &"night": [&"farhowl", &"farbark", &"farhonk"]}
const DARK_PLACES: Array[String] = ["lamps", "nest", "deep", "chapter4", "garden"]

const NIGHT: Array[StringName] = [&"owlet", &"scops", &"nightjar", &"jungle_nightjar"]
const DAWN: Array[StringName] = [&"magpie_robin", &"bulbul", &"dove", &"iora", &"oriole", &"koel"]

## Every level.   live: [from, to, who, state]     pause: [x, shortest, longest] between two calls     music: [from, to, piece, how loud, state]
## brush: what a plant sounds like on her legs     gust: what a gust brings     floor: [sound, of, how loud, from, to] the smallest things     water: do fish break the surface?
## thin: [from, to, how much is left]: the place grows quiet before what matters
const PLACES := {
	# the evening of the first day. Night birds begin one after another
	# one tree from before midnight to sunrise. Whoever lives in it is asleep; high up, and late, the first birds (nest.gd says when it is quiet)
	"nest": {live = [[-200.0, 5200.0, [&"nightjar", &"scops"], &""]], pause = [[0.0, 10.0, 20.0]], music = [[300.0, 5200.0, &"score_tree", 0.44, &""]], brush = &"brush", gust = &"leaf_gust_0", floor = []},
	# night above; below nobody calls. What sounds down there are her steps, and what answers the light (deep.gd)
	"deep": {live = [[-200.0, 1900.0, [&"nightjar", &"scops"], &""]], pause = [[0.0, 12.0, 24.0]], music = [[300.0, 5200.0, &"score_cave", 0.42, &""]], brush = &"brush", gust = &"leaf_gust_0", floor = []},
	"lamps": {live = [[-200.0, 2600.0, [&"dove", &"cuckoo"], &""], [300.0, 14600.0, [&"nightjar", &"scops"], &""], [3600.0, 14600.0, [&"owlet", &"jungle_nightjar", &"spotted_owlet"], &""], [7300.0, 10400.0, [&"skitterfrog"], &""]],
		pause = [[0.0, 8.0, 16.0], [5000.0, 9.0, 18.0], [11000.0, 14.0, 26.0]], music = [[500.0, 13200.0, &"score_lamps", 0.50, &""]], brush = &"brush", gust = &"leaf_gust_0", floor = [[&"floor", 4, 0.22, -500.0, 15000.0]]},
	# a wide river in the morning; where it is grey there is hardly anybody; with the water they come back
	"chapter2": {live = [[-500.0, 6900.0, [&"kingfisher", &"waterhen", &"bulbul", &"lapwing", &"skitterfrog"], &""], [1500.0, 6900.0, [&"coucal", &"oriole", &"dove"], &""], [3300.0, 7850.0, [&"whistlingthrush"], &""], [7850.0, 20300.0, [&"dove", &"lapwing"], &"grey"],
			[7850.0, 20300.0, [&"kingfisher", &"whistlingthrush", &"waterhen", &"lapwing"], &""], [20300.0, 27500.0, [&"kingfisher", &"waterhen", &"magpie_robin", &"coucal", &"skitterfrog", &"cuckoo"], &""]],
		pause = [[0.0, 4.0, 9.0], [7000.0, 9.0, 18.0], [8200.0, 18.0, 34.0], [20300.0, 5.0, 11.0]], music = [[300.0, 6800.0, &"score_river", 0.52, &""], [8000.0, 20200.0, &"score_deep", 0.50, &"grey"], [20400.0, 25200.0, &"score_river", 0.52, &""]],
		brush = &"brush", gust = &"leaf_gust_1", floor = [[&"floor", 4, 0.22, -500.0, 27000.0]], water = true},
	"stairs": {live = [[-500.0, 14600.0, [&"kingfisher", &"whistlingthrush", &"waterhen", &"bulbul", &"skitterfrog"], &""], [5000.0, 14600.0, [&"drongo", &"cuckoo", &"lapwing"], &""]],
		pause = [[0.0, 5.0, 11.0]], music = [[600.0, 13600.0, &"score_stairs", 0.48, &""]], brush = &"brush", gust = &"leaf_gust_0", floor = [[&"floor", 4, 0.20, -500.0, 15000.0]], water = true},
	# babblers in the undergrowth, a whistle that falls. When the rain comes only toads and frogs go on. After the night the whole choir
	"chapter3": {live = [[-500.0, 9800.0, [&"puffthroat", &"babbler", &"iora", &"drongo", &"shama"], &""], [3000.0, 9800.0, [&"junglefowl", &"treepie", &"coucal"], &""], [6000.0, 27000.0, [&"toad", &"skitterfrog"], &"rain"], [21000.0, 27000.0, [&"scops", &"nightjar"], &"night"], [21000.0, 27000.0, DAWN, &"dawn"]],
		pause = [[0.0, 4.0, 9.0], [8800.0, 8.0, 16.0], [21000.0, 7.0, 14.0]], music = [[300.0, 9000.0, &"score_bamboo", 0.54, &""]], brush = &"canes", gust = &"cane_gust", floor = [[&"floor", 4, 0.22, -500.0, 9800.0]]},
	# above the trees: birds of prey, a francolin in the grass. Mostly wind
	"ridge": {live = [[-500.0, 1600.0, [&"puffthroat", &"babbler"], &""], [900.0, 15000.0, [&"serpenteagle", &"kite", &"francolin"], &""], [900.0, 7000.0, [&"lapwing", &"iora"], &""]],
		pause = [[0.0, 7.0, 14.0], [3000.0, 11.0, 22.0]], music = [[1200.0, 13000.0, &"score_ridge", 0.50, &""]], brush = &"hillgrass", gust = &"grass_gust", floor = []},
	"chapter4": {live = [[-500.0, 9700.0, NIGHT, &"night"], [9700.0, 13250.0, [&"scops", &"toad"], &"night"], [13250.0, 15000.0, [&"owlet", &"nightjar"], &"night"], [21200.0, 28400.0, [&"scops", &"jungle_nightjar"], &"night"], [21200.0, 28400.0, DAWN, &"dawn"]],
		pause = [[0.0, 9.0, 18.0], [9700.0, 14.0, 26.0], [21200.0, 14.0, 28.0]], music = [[300.0, 9500.0, &"score_night", 0.54, &"night"], [9900.0, 14600.0, &"score_night", 0.46, &"night"]], brush = &"brush", gust = &"leaf_gust_1", floor = [[&"floor", 4, 0.20, -500.0, 14800.0]]},
	"garden": {live = [[-500.0, 7400.0, NIGHT, &""], [7400.0, 14900.0, [&"toad", &"scops", &"nightjar"], &""]],
		pause = [[0.0, 9.0, 18.0], [7400.0, 13.0, 25.0]], music = [[500.0, 14400.0, &"score_garden", 0.50, &""]], brush = &"brush", gust = &"leaf_gust_0", floor = [[&"floor", 4, 0.20, -500.0, 14900.0], [&"flower_fall", 5, 0.26, 2000.0, 14900.0]]},
	# a small brown bird that really does nest in old walls. Where the Watcher is nobody speaks. In a memory there is the village instead
	"chapter5": {live = [[-500.0, 11050.0, [&"rockchat", &"indianrobin", &"hoopoe", &"dove"], &""], [3600.0, 11050.0, [&"babbler", &"parakeet", &"sunbird", &"peafowl_far"], &""], [20400.0, 22600.0, [&"rockchat", &"dove"], &""], [27400.0, 31000.0, [&"dove", &"hoopoe", &"rockchat"], &""]],
		pause = [[0.0, 5.0, 11.0], [9500.0, 8.0, 16.0], [20400.0, 12.0, 22.0], [27400.0, 14.0, 26.0]], music = [[300.0, 10600.0, &"score_ruin", 0.54, &""], [20500.0, 22500.0, &"score_ruin", 0.46, &""]], brush = &"brush", gust = &"leaf_gust_1",
		floor = [[&"crumbs", 5, 0.40, -500.0, 11000.0], [&"crumbs", 5, 0.40, 15400.0, 30500.0]], thin = [[27600.0, 28800.0, 0.45]]},
	"well": {live = [[-500.0, 14300.0, [&"rockchat", &"indianrobin", &"hoopoe", &"dove", &"parakeet"], &""], [5400.0, 9400.0, [&"kingfisher"], &"water"], [-500.0, 14300.0, [&"bulbul", &"kingfisher", &"dove"], &"water"]],
		pause = [[0.0, 6.0, 13.0]], music = [[400.0, 14000.0, &"score_well", 0.48, &""], [-500.0, 14300.0, &"score_river", 0.44, &"water"]], brush = &"brush", gust = &"leaf_gust_0", floor = [[&"crumbs", 5, 0.38, -500.0, 14300.0]], water = true},
	# outside the last of the night; inside only the tree itself
	"chapter6": {live = [[-500.0, 3500.0, [&"scops", &"jungle_nightjar", &"owlet"], &"night"], [-500.0, 17000.0, DAWN, &"dawn"]],
		pause = [[0.0, 12.0, 24.0]], music = [[4000.0, 9400.0, &"score_heart", 0.54, &"inside"]], brush = &"brush", gust = &"leaf_gust_0", floor = [[&"settle", 4, 0.34, 3800.0, 12500.0], [&"floor", 4, 0.20, -500.0, 3400.0]], thin = [[9300.0, 10100.0, 0.5]]}}
const PERCH := 620.0
const SECOND := {&"score_river": &"score_river_b", &"score_bamboo": &"score_bamboo_b", &"score_night": &"score_night_b", &"score_ruin": &"score_ruin_b"}      # the same place on other instruments: they take turns, so that a long chapter does not repeat itself
const PHRASES: Array[StringName] = [&"found", &"wonder", &"leave", &"rune"]          # these end by themselves
const OTHER_MUSIC: Array[StringName] = [&"theme", &"dance", &"ride", &"chase", &"battle", &"gallop", &"canes_sing"]          # what already is music, or as loud as it

var world: Node2D
var place := {}
var heard: Array[StringName] = []        # who has spoken, for the tests
var played: Array[StringName] = []       # and which music
var _next := 4.0
var _deep := 2                           # so many voices until one from deep in the forest
var _last: StringName = &""
var _take := {}
var _plants: Array[float] = []
var _was := 0.0
var _brush := 0.0
var _floor := 9.0
var _creak := 0.0
var _gust_heard := true
var _rest := 6.0
var _region := -1
var _been := {}


static func knows(level: String) -> bool: return PLACES.has(level)


func setup(w: Node2D, level: String) -> void:
	world = w
	place = PLACES[level]
	for from: String in ["Path", "Cover"]:
		if not world.has_node(from): continue
		for p: Node in world.get_node(from).get_children():
			var n := String(p.name)
			if p is Sprite2D and ["fern", "sapling", "bush", "clump", "cane", "reed", "tuft_2"].any(func(k: String) -> bool: return n.begins_with(k)): _plants.append((p as Sprite2D).position.x)
			elif p is Sprite2D and place.brush == &"hillgrass" and n.begins_with("tuft"): _plants.append((p as Sprite2D).position.x)
	_plants.sort()
	world.set(&"hop", {sound = &"jump", loud = 0.50, of = 4})
	for l: Array in place.live: for k: StringName in l[2]: for i: int in WHO[k].of: Sound._stream(StringName("%s_%d" % [k, i]))          # now, not in the middle of a leap
	for m: Array in place.music: Sound._stream(m[2])
	_was = world.traveller.position.x
	world.traveller.landed.connect(_landed)


func state() -> StringName: return world.hearing()


func frame(delta: float) -> void:
	var x: float = world.traveller.position.x
	var s := state()
	_thin(x)
	_calls(delta, x, s)
	_under_foot(delta, x, s)
	_music(delta, x, s)
	_was = x


static func along(table: Array, x: float) -> Vector2:
	if x <= table[0][0]: return Vector2(table[0][1], table[0][2])
	for i in table.size() - 1:
		if x < table[i + 1][0]:
			var t: float = (x - table[i][0]) / (table[i + 1][0] - table[i][0])
			return Vector2(lerpf(table[i][1], table[i + 1][1], t), lerpf(table[i][2], table[i + 1][2], t))
	return Vector2(table[-1][1], table[-1][2])


func calm(s: StringName) -> bool: return s != &"none" and not world.busy and world.place.life > 0.6 and world.place.rest < 0.45 and not world.traveller.head_under and not world.traveller.mounted


func _thin(x: float) -> void:
	if not place.has("thin"): return
	var left := 1.0
	if not world.finished: for t: Array in place.thin: left = minf(left, lerpf(1.0, t[2], smoothstep(t[0], t[1], x)))
	world.place.thin = move_toward(world.place.thin, left, 0.01)


# ------------------------------------------------------------------ the animals

func _calls(delta: float, x: float, s: StringName) -> void:
	if not calm(s): return
	_next -= delta
	if _next > 0.0: return
	var pause := along(place.pause, x)
	_next = randf_range(pause.x, pause.y) * 0.85
	var who := _who(x, s)
	_deep -= 1
	if _deep <= 0 and s in [&"", &"night", &"dawn"]:                 # every third or fourth voice comes from far behind all the others
		_deep = randi_range(3, 5)
		who = (WILD[&"night" if s == &"night" or world.key in DARK_PLACES else &"day"] as Array).pick_random()
	if who != &"": _say(who, x)


func _who(x: float, s: StringName) -> StringName:
	var sum := 0.0
	var can := {}
	for l: Array in place.live:
		if l[3] != s or x < l[0] or x > l[1]: continue
		for k: StringName in l[2]:
			if k == _last or can.has(k): continue
			can[k] = WHO[k].often * (1.0 - 0.7 * smoothstep(l[1] - 700.0, l[1], x))
			sum += can[k]
	var pick := randf() * sum
	for k: StringName in can:
		pick -= can[k]
		if pick <= 0.0: return k
	return &""


## From one of its places: the same bird is ahead, is passed, and stays behind.
func _say(who: StringName, x: float) -> void:
	var a: Dictionary = WHO[who]
	var side: float = [-1.0, 1.0, 1.0].pick_random()
	var step := PERCH * (1.0 + 0.3 * (hash(who) % 7) / 7.0)
	var perch := roundf((x + side * lerpf(350.0, 1250.0, randf()) * lerpf(0.8, 1.5, a.far)) / step) * step + float(hash(who) % 400)
	var at := Vector2(perch, world.ground_height(perch) - a.up)
	if absf(at.y - world.traveller.position.y) > 1300.0: at.y = world.traveller.position.y - a.up          # over a chasm, or far below her
	if not Sound.cry(_one_of(who, a.of), at, a.loud * randf_range(0.7, 1.0), randf_range(0.97, 1.03), a.far): return
	_last = who
	heard.append(who)
	if randf() > a.pair: return
	await world.get_tree().create_timer(randf_range(2.6, 5.2), false, true).timeout
	if not is_inside_tree() or not calm(state()): return
	Sound.cry(_one_of(who, a.of), Vector2(x - side * randf_range(700.0, 1500.0), at.y), a.loud * randf_range(0.35, 0.55), randf_range(0.95, 1.05), minf(1.0, a.far + 0.35))


func _one_of(who: StringName, of: int) -> StringName:
	var n := randi() % of
	if of > 1 and n == _take.get(who, -1): n = (n + 1) % of
	_take[who] = n
	return StringName("%s_%d" % [who, n])


# ------------------------------------------------------------------ what she touches

func _under_foot(delta: float, x: float, s: StringName) -> void:
	_brush -= delta
	_creak -= delta
	var she: Traveller = world.traveller
	if _brush <= 0.0 and s != &"none" and she.is_on_floor() and not she.mounted and absf(she.velocity.x) > 90.0:
		var i := _plants.bsearch(minf(_was, x))
		if i < _plants.size() and _plants[i] <= maxf(_was, x):
			_brush = randf_range(1.6, 3.4)
			Sound.play(StringName("%s_%d" % [place.brush, randi() % 5]), 0.10 + 0.16 * clampf(absf(she.velocity.x) / 430.0, 0.0, 1.0), randf_range(0.92, 1.10), 0, 0)
	if world.place.gust_near(x):
		if not _gust_heard: _gust_heard = true; if s != &"none": Sound.play_at(place.gust, Vector2(x - 300.0 * world.place.gust_way(), she.position.y - 420.0), 0.42 * world.place.gust_force() * world.place.life, randf_range(0.94, 1.06), 0, 1800.0)
	else: _gust_heard = false
	if not calm(s): return
	_floor -= delta
	if _floor > 0.0: return
	_floor = randf_range(10.0, 23.0)
	if s == &"then": return
	if place.get("water", false) and randf() < 0.55 and _fish(x): return
	var can: Array = place.floor.filter(func(f: Array) -> bool: return x > f[3] and x < f[4])
	if can.is_empty(): return
	var f: Array = can.pick_random()
	Sound.play_at(f[0], Vector2(x + [-1.0, 1.0].pick_random() * randf_range(260.0, 900.0), she.position.y - (420.0 * randf() if f[0] == &"settle" else 0.0)), f[2], randf_range(0.92, 1.08), f[1], 1300.0)


## A fish breaks the surface of the nearest water.
func _fish(x: float) -> bool:
	if not world.small.waters.is_valid(): return false
	for w: Array in world.small.waters.call():
		var at := clampf(x + randf_range(-800.0, 800.0), w[0] + 40.0, w[1] - 40.0)
		if absf(at - x) > 1200.0 or w[1] - w[0] < 200.0: continue
		Sound.play_at(&"plop", Vector2(at, w[2]), 0.42, randf_range(0.88, 1.12), 4, 1300.0)
		return true
	return false


func _landed(impact: float) -> void:
	if _creak > 0.0 or impact < 420.0 or world.place.surface() != &"wood": return
	_creak = 5.0
	Sound.play(&"joint", 0.11, randf_range(1.15, 1.35), 4, 0)


# ------------------------------------------------------------------ the music

func _where(x: float, s: StringName) -> int:
	if _region >= 0 and s == place.music[_region][4] and x > place.music[_region][0] - 600.0 and x < place.music[_region][1] + 600.0: return _region          # a few steps back do not end it
	for i in place.music.size():
		var m: Array = place.music[i]
		if x > m[0] and x < m[1] and s == m[4]: return i
	return -1


## A passage, then a long rest. Where there is other music, in scenes, near a being of light and in a memory it steps back, and comes again without beginning anew.
func _music(delta: float, x: float, s: StringName) -> void:
	var here := _where(x, s)
	if s == &"then" and _region >= 0: here = _region                                  # a memory is short: the music of now waits for her
	if here != _region:
		var next: StringName = place.music[here][2] if here >= 0 else &""
		if Sound.scoring() != &"" and Sound.scoring() != next and Sound.scoring() != SECOND.get(next, &"") and not Sound.scoring() in PHRASES and not String(Sound.scoring()).begins_with("arrive"): Sound.score_away(1.4 if s == &"none" else 5.0)
		_rest = 7.0 if not _been.has(here) else maxf(_rest, 32.0)
		if here >= 0: _been[here] = true
		_region = here
	var other := 0.0
	for b in OTHER_MUSIC: other += Sound._want.get(b, 0.0)
	Sound.score_part = 0.0 if other > 0.05 or s == &"then" or Sound.company > 0.05 or Sound._loud[&"spirit"] > 0.06 or world.place.life < 0.35 or world.traveller.head_under else (0.6 if world.busy else 1.0)
	if here < 0 or Sound.scoring() != &"": return
	if world.busy or world.place.life < 0.8 or Sound.score_part < 0.9: return
	_rest -= delta
	if _rest > 0.0: return
	var piece: StringName = place.music[here][2]
	if SECOND.has(piece) and played.count(piece) > played.count(SECOND[piece]): piece = SECOND[piece]
	if Sound.score(piece, place.music[here][3], 6.0): played.append(piece); _rest = randf_range(75.0, 115.0)
	else: _rest = 20.0


func _exit_tree() -> void:
	for b: StringName in [&"glide_air", &"glide_fast"]: Sound.bed(b, 0.0)
	Sound.score_away(2.0)
	Sound.score_part = 1.0
