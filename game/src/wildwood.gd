# No class_name on purpose: see bloom.gd.
extends Node
## Who lives in the wood of Chapter 1 and when they speak, how the wood answers her, and when there is music (docs/CHAPTER_1_AUDIO.md).
## The voices are real recordings from India (docs/CREDITS.md). Each kind has places where it sits, so a call comes from there, passes by as she walks, and is left behind.
## One speaks at a time. After it there is a pause that is never the same. The same kind does not speak twice running, nor the same recording.
## Towards the grove they go silent one kind after another: loss is heard before it is seen.

## kind: takes, from, to (where it is still heard), how high over the ground, how loud, how far off (0..1), how often it is chosen, answered by another of its kind?
const KINDS := {
	&"magpie_robin": {of = 4, from = -100.0, to = 6900.0, up = 330.0, loud = 0.55, far = 0.25, often = 3.0, pair = 0.25},          # the first singer of the morning
	&"bulbul": {of = 4, from = 100.0, to = 7300.0, up = 240.0, loud = 0.47, far = 0.20, often = 3.0, pair = 0.45},
	&"tailorbird": {of = 1, from = 300.0, to = 4200.0, up = 130.0, loud = 0.25, far = 0.15, often = 1.0, pair = 0.0},               # low, in the bushes
	&"squirrel": {of = 2, from = 500.0, to = 5600.0, up = 300.0, loud = 0.25, far = 0.10, often = 1.2, pair = 0.15},
	&"coppersmith": {of = 2, from = 900.0, to = 6300.0, up = 520.0, loud = 0.48, far = 0.75, often = 1.2, pair = 0.0},
	&"dove": {of = 2, from = 1200.0, to = 27100.0, up = 260.0, loud = 0.52, far = 0.55, often = 1.6, pair = 0.20},                  # the last that is left
	&"oriole": {of = 3, from = 2300.0, to = 6700.0, up = 520.0, loud = 0.52, far = 0.35, often = 1.8, pair = 0.40},
	&"koel": {of = 3, from = 2600.0, to = 7600.0, up = 560.0, loud = 0.55, far = 0.80, often = 1.3, pair = 0.0},
	&"hawkcuckoo": {of = 3, from = 3400.0, to = 8000.0, up = 560.0, loud = 0.53, far = 0.85, often = 1.1, pair = 0.0},
	&"shama": {of = 2, from = 4600.0, to = 7000.0, up = 160.0, loud = 0.39, far = 0.35, often = 1.4, pair = 0.0},                   # deep shade
	&"treepie": {of = 2, from = 4300.0, to = 7500.0, up = 460.0, loud = 0.41, far = 0.45, often = 1.2, pair = 0.30},
	&"drongo": {of = 2, from = 4300.0, to = 7200.0, up = 480.0, loud = 0.42, far = 0.40, often = 1.2, pair = 0.25},
	&"flameback": {of = 2, from = 1500.0, to = 7100.0, up = 420.0, loud = 0.33, far = 0.45, often = 0.7, pair = 0.0},
	&"pecker": {of = 2, from = 1500.0, to = 8300.0, up = 460.0, loud = 0.50, far = 0.60, often = 1.0, pair = 0.0},
	&"cuckoo": {of = 3, from = 4900.0, to = 26800.0, up = 560.0, loud = 0.51, far = 0.90, often = 0.9, pair = 0.0},                 # four notes, a long way off
	&"peafowl_far": {of = 3, from = 800.0, to = 26300.0, up = 120.0, loud = 0.51, far = 0.92, often = 0.7, pair = 0.35}}
const PERCH := 620.0                    # px between two places of one kind, about
## Seconds between two calls, along the way: many at the start, then fewer and fewer.
const PAUSE := [[-100.0, 3.0, 7.5], [2600.0, 3.0, 7.0], [4300.0, 2.8, 6.5], [6300.0, 4.0, 9.0], [7100.0, 9.0, 18.0], [7900.0, 20.0, 36.0], [22700.0, 26.0, 46.0], [26600.0, 40.0, 60.0]]
const TREE := 28700.0

var world: Node2D
var heard: Array[StringName] = []        # who has spoken, for the tests
var tree_near := 0.0                     # 0 far from the Mahua, 1 under it
var _next := 1.5
var _last: StringName = &""
var _take := {}
var _brush := 0.0
var _plants: Array[float] = []
var _was := 0.0
var _floor := 9.0
var _creak := 0.0
var _gust_heard := true
var _rest := 5.0                         # seconds until there may be music
var _region: StringName = &""
var _been := {}
var _still := -1.0                       # the silence under the tree: seconds since it began, -1 not yet
var _sang := false                       # the Mahua's own music has begun
var _done := false


func _ready() -> void:
	for p: Node in world.get_node(^"Path").get_children():
		var n := String(p.name)
		if p is Sprite2D and (n.begins_with("fern") or n.begins_with("sapling") or n.begins_with("bush")): _plants.append((p as Sprite2D).position.x)
	_plants.sort()
	world.hop = {sound = &"jump", loud = 0.50, of = 4}
	world.cloth = &"scarf_air"
	for k: StringName in KINDS: for i: int in KINDS[k].of: Sound._stream(StringName("%s_%d" % [k, i]))          # now, not in the middle of a leap
	for piece: StringName in [&"score_wood", &"score_deep", &"score_tree", &"score_petal", &"found"]: Sound._stream(piece)
	_was = world.traveller.position.x
	world.traveller.landed.connect(_landed)


func frame(delta: float) -> void:
	var x: float = world.traveller.position.x
	_the_tree(delta, x)
	_calls(delta, x)
	_under_foot(delta, x)
	_music(delta, x)
	_was = x


# ------------------------------------------------------------------ the animals

static func along(table: Array, x: float) -> Vector2:
	if x <= table[0][0]: return Vector2(table[0][1], table[0][2])
	for i in table.size() - 1:
		if x < table[i + 1][0]:
			var t: float = (x - table[i][0]) / (table[i + 1][0] - table[i][0])
			return Vector2(lerpf(table[i][1], table[i + 1][1], t), lerpf(table[i][2], table[i + 1][2], t))
	return Vector2(table[-1][1], table[-1][2])


## Danger, a scene, the held breath of the wood: then nobody speaks.
func calm() -> bool: return not world.fade.running and not world.busy and world.place.life > 0.6 and world.place.rest < 0.45 and not world.traveller.head_under


func _calls(delta: float, x: float) -> void:
	if x < -100.0: return                                          # behind the leaves there is another air
	_next -= delta * (1.0 if calm() else 0.0)
	if _next > 0.0: return
	var pause := along(PAUSE, x)
	_next = randf_range(pause.x, pause.y)
	if x > 9400.0 and x < 22500.0 or tree_near > 0.5: return        # where the Fade has been; under the tree
	var who := _who(x)
	if who == &"": return
	_say(who, x)


func _who(x: float) -> StringName:
	var sum := 0.0
	var can := {}
	for k: StringName in KINDS:
		var a: Dictionary = KINDS[k]
		if k == _last or x < a.from or x > a.to: continue
		can[k] = a.often * (1.0 - 0.7 * smoothstep(a.to - 700.0, a.to, x))          # it does not stop at a line: it is heard less, then not at all
		sum += can[k]
	var pick := randf() * sum
	for k: StringName in can:
		pick -= can[k]
		if pick <= 0.0: return k
	return &""


## From one of its places: near ones are fixed, so the same bird is passed, and stays behind.
func _say(who: StringName, x: float) -> void:
	var a: Dictionary = KINDS[who]
	var side: float = [-1.0, 1.0, 1.0].pick_random()               # more often ahead of her: the wood calls her on
	var step := PERCH * (1.0 + 0.3 * (hash(who) % 7) / 7.0)
	var perch := roundf((x + side * lerpf(350.0, 1250.0, randf()) * lerpf(0.8, 1.5, a.far)) / step) * step + float(hash(who) % 400)
	var at := Vector2(clampf(perch, -200.0, 29900.0), world.ground_height(clampf(perch, 0.0, 29900.0)) - a.up)
	if absf(at.y) > 3000.0: at.y = world.traveller.position.y - a.up
	if not Sound.cry(_one_of(who, a.of), at, a.loud * randf_range(0.7, 1.0), randf_range(0.97, 1.03), a.far): return
	_last = who
	heard.append(who)
	if randf() > a.pair: return
	await world.get_tree().create_timer(randf_range(2.6, 5.2), false, true).timeout          # another of its kind answers, farther off, from the other side
	if not is_inside_tree() or not calm(): return
	Sound.cry(_one_of(who, a.of), Vector2(x - side * randf_range(700.0, 1500.0), at.y), a.loud * randf_range(0.35, 0.55), randf_range(0.95, 1.05), minf(1.0, a.far + 0.35))


func _one_of(who: StringName, of: int) -> StringName:
	var n := randi() % of
	if of > 1 and n == _take.get(who, -1): n = (n + 1) % of
	_take[who] = n
	return StringName("%s_%d" % [who, n])


# ------------------------------------------------------------------ what she touches

## A fern brushes her legs, a bough takes her weight, a gust arrives, something small moves in the leaves. Never more than one of these in a breath.
func _under_foot(delta: float, x: float) -> void:
	_brush -= delta
	_creak -= delta
	var she: Traveller = world.traveller
	if _brush <= 0.0 and she.is_on_floor() and absf(she.velocity.x) > 90.0 and not world.fade.running:
		var i := _plants.bsearch(minf(_was, x))
		if i < _plants.size() and _plants[i] <= maxf(_was, x):
			_brush = randf_range(1.5, 3.2)
			Sound.play(StringName("brush_%d" % (randi() % 5)), 0.10 + 0.16 * clampf(absf(she.velocity.x) / 430.0, 0.0, 1.0), randf_range(0.92, 1.10), 0, 0)
	if world.place._front < 1e8 and world.place._front > x - 500.0:
		if not _gust_heard: _gust_heard = true; Sound.play_at(StringName("leaf_gust_%d" % (randi() % 2)), Vector2(x - 300.0, she.position.y - 420.0), 0.42 * world.place._force * world.place.life, randf_range(0.94, 1.06), 0, 1800.0)
	elif world.place._front >= 1e8 or world.place._front < x - 1500.0: _gust_heard = false
	_floor -= delta * (1.0 if calm() else 0.0)
	if _floor < 0.0:
		_floor = randf_range(9.0, 21.0) * (1.0 if x < 7200.0 else 2.2)
		if x > -100.0 and x < 9400.0:
			var at := Vector2(x + [-1.0, 1.0].pick_random() * randf_range(260.0, 900.0), she.position.y)
			if randf() < 0.45: Sound.play_at(&"flower_fall", at, 0.34, randf_range(0.9, 1.12), 5, 1300.0)          # what the chapter is about: a flower comes down
			else: Sound.play_at(&"floor", at, 0.26, randf_range(0.94, 1.06), 4, 1300.0)


func _landed(impact: float) -> void:
	if _creak > 0.0 or impact < 420.0 or world.place.surface() != &"wood": return
	_creak = 5.0
	Sound.play(&"joint", 0.11, randf_range(1.15, 1.35), 4, 0)          # old wood takes her weight


# ------------------------------------------------------------------ the tree

## The way to the Mahua takes the forest away, a little with every step. When she first stands before it: nothing. Then its music, once.
func _the_tree(delta: float, x: float) -> void:
	tree_near = smoothstep(26300.0, 28050.0, x)
	if world.finished: tree_near = maxf(tree_near, 1.0)
	if x > 26300.0 or world.finished: Sound.company = -1.0          # the light ones have their own song; not here. Nothing else may play before the Mahua
	if _still < 0.0 and x > 27750.0 and not world.finished: _still = 0.0
	if _still >= 0.0: _still += delta
	var hold := 1.0 if _still < 0.0 else (1.0 - smoothstep(0.0, 1.6, _still) if _still < 5.0 else smoothstep(5.0, 13.0, _still))
	world.place.thin = lerpf(1.0, 0.30, tree_near) * lerpf(1.0, hold, tree_near)
	Sound.bed(&"tree_low", 0.0 if _done or x < 26300.0 else 0.62 * tree_near * lerpf(0.25, 1.0, hold))


## Her hand on the bark: the music steps aside for what the tree remembers.
func remembers() -> void: Sound.score_away(2.4); _sang = true


## The petal. The same call as in the wood, whole for the first time: it comes home as the petal comes to her.
func petal() -> void:
	_done = true
	Sound.score(&"score_petal", 0.80, 0.4)


# ------------------------------------------------------------------ the music

## Which part of the road she is on, for the ear.
func _where(x: float) -> StringName:
	if world.fade.running or x < -40.0: return &""
	if x > 26900.0: return &"tree"
	if x < 7500.0: return &"wood"
	if x > 7900.0 and x < 9250.0 or x > 22500.0: return &"deep"
	return &""


## A passage, then a long rest. It is never there all the time; danger, a silence and a secret send it away; a spirit and the deer have their own.
func _music(delta: float, x: float) -> void:
	var here := _where(x)
	if here != _region:
		var playing := Sound.scoring()
		if playing != &"" and playing != &"found" and not _done: Sound.score_away(1.2 if world.fade.running else 5.0)
		_rest = {&"wood": 5.0, &"deep": 6.0}.get(here, 0.0) if not _been.has(here) else maxf(_rest, 32.0)          # the second time it does not hurry
		if here != &"": _been[here] = true
		_region = here
	var deer: float = world._shy.near if is_instance_valid(world._shy) and world._shy.visible and world._shy.gentle else 0.0
	if Sound.scoring() == &"found": deer = 0.0                     # a find is heard, whoever is near
	Sound.score_part = (1.0 - smoothstep(0.05, 0.4, deer)) * (0.0 if Sound.company > 0.05 or Sound._loud[&"spirit"] > 0.06 or world.place.life < 0.35 and not _done else 1.0) * (0.6 if world.busy and not _done else 1.0)
	if here == &"tree":
		if not _sang and _still > 6.5 and not world.busy and not world.finished: _sang = Sound.score(&"score_tree", 0.66, 5.0) or not Sound.music_on
		return
	if here == &"" or Sound.scoring() != &"": return
	if world.busy or world.place.life < 0.8 or Sound.score_part < 0.9: return
	_rest -= delta
	if _rest > 0.0: return
	if Sound.score(&"score_wood" if here == &"wood" else &"score_deep", 0.52 if here == &"wood" else 0.56, 6.0): _rest = randf_range(70.0, 110.0)
	else: _rest = 20.0


func _exit_tree() -> void:
	for b: StringName in [&"tree_low", &"scarf_air"]: Sound.bed(b, 0.0)
	if not _done: Sound.score_away(2.0)
	Sound.score_part = 1.0
