extends Chapter
## The Water Stairs, in the middle of Chapter 2. There is only one water: called into one pool, it leaves the one it was in.
## She brings it along with her, and uses what floats on it. At the top she lets it go, and it is everywhere.

const LOW := {near = Color("e6bd74"), away = Color("1e3e38"), shade = Color(0.80, 0.85, 0.78), sun = Vector2(0.64, 0.26), zoom = 0.78, lift = 0.0}
const MIDDLE := {near = Color("d4bd7e"), away = Color("1b3e38"), shade = Color(0.80, 0.86, 0.80), sun = Vector2(0.60, 0.24), zoom = 0.72, lift = 0.0}
const TOP := {near = Color("e8bc74"), away = Color("284a40"), shade = Color(0.88, 0.90, 0.82), sun = Vector2(0.70, 0.30), zoom = 0.68, lift = 30.0}
const WAY: Array = [[1800, LOW], [2400, MIDDLE], [9300, MIDDLE], [10200, TOP]]
# each pool: left, right, its floor, and how high the water stands in it
const POOLS := [[902.0, 1898.0, 1300.0, 908.0], [2502.0, 3498.0, 1060.0, 722.0], [4402.0, 5498.0, 1060.0, 694.0], [6902.0, 7898.0, 1090.0, 694.0], [8502.0, 9498.0, 1090.0, 694.0], [10302.0, 12598.0, 780.0, 372.0]]
const LEAVES := {&"Leaf1": 0, &"Leaf3": 2, &"Leaf4": 3, &"Leaf5": 4}
const HALF := 172.0
const FILL := 3.2                        # seconds for a pool to fill
const SUN := 11370.0
const PATIENCE := 20.0

var at := 1                              # the pool the water is in
var _last := 0                           # and where it was before: the same wheel again sends it back
var gate_open := false
var bloomed := false                     # the lotus has seen the sun
var everywhere := false                        # she has let the water go
var _level: Array[float] = []
var _pour: Array[float] = []
var _shown := false                      # has she been shown where the water goes?
var _sun := 0.0
var _lotus_speed := 0.0
var _lotus_rest := 0.0
var _sunk := {}
var _waited := 0.0
var _pool: Dictionary = {}                # the one water, heard from where it is
var _fall: Dictionary = {}


func _ready() -> void:
	key = "stairs"
	middle = 7000.0
	width = 14400.0
	ceiling = -1500.0
	floor_line = 1700.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/stairs/pieces.json")
	for i in POOLS.size():
		_level.append(_dry(i))
		_pour.append(0.0)
		(get_node("Waters/Pool%d" % (i + 1)) as Water).cut(land[0].filter(func(p: Array) -> bool: return p[1] > POOLS[i][3] - 44.0), [], POOLS[i][3] - 10.0)          # a wall above the water is no part of it
	for n: StringName in LEAVES: _leaf(n).traveller = traveller; _leaf(n).driven = true
	traveller.scarf_awake = true
	traveller.glide_fall = 420.0                          # wet with spray, the scarf holds little air
	traveller.wisdom = [&"wind", &"root", &"river", &"light"]
	traveller.out_of_air.connect(_fallen.bind(true))
	_set_the_place()
	begin("The Water Stairs", "There is only one water")
	_settle()


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	small.butterflies = 3
	small.dragonflies = 4
	small.fisher = true
	small.leaping = true
	small.waters = func() -> Array:
		var out: Array = []
		for i in POOLS.size(): if _brimming(i): out.append([POOLS[i][0], POOLS[i][1], _level[i]])
		return out
	place.surfaces = [[-900, 14600, &"moss"]]
	place.zones = [{from = -2000.0, to = 16000.0, ease = 800.0, beds = {&"wood_air": 0.50, &"wood_insects": 0.40}, details = [place.BIRDS, place.BIRDS, place.TWIG, place.DRIP]}]
	place.arrivals = [{at = 2150.0, zoom = 0.88, seconds = 5.0}, {at = 10150.0, zoom = 0.88, seconds = 6.0}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--at": at = arg.get_slice("=", 1).to_int() - 1; _shown = true
		"--gate": gate_open = true
		"--bloomed": bloomed = true
		"--everywhere": everywhere = true


func _state() -> Dictionary: return {at = at, last = _last, gate = gate_open, bloomed = bloomed, everywhere = everywhere, shown = _shown, a = $StoneA.position, b = $StoneB.position, leaves = LEAVES.keys().map(func(n: StringName) -> float: return _leaf(n).position.x), lotus = $Afloat/Lotus.position.x}
func _restore(from: Dictionary) -> void:
	at = from.get("at", 1)
	_last = from.get("last", 0)
	gate_open = from.get("gate", false)
	bloomed = from.get("bloomed", false)
	everywhere = from.get("everywhere", false)
	_shown = from.get("shown", false)
	var xs: Array = from.get("leaves", [])
	for i in xs.size(): _leaf(LEAVES.keys()[i]).position.x = xs[i]
	$Afloat/Lotus.position.x = from.get("lotus", $Afloat/Lotus.position.x)
	$StoneA.position = from.get("a", $StoneA.position)
	$StoneB.position = from.get("b", $StoneB.position)


func _settle() -> void:
	if gate_open: $Gate.position.y += 960.0; $Gate.modulate.a = 0.0
	for i in POOLS.size(): _level[i] = POOLS[i][3] if _wants(i) else _dry(i)
	_waters()
	for n: StringName in LEAVES: _leaf(n).top = _rest_of(n); _leaf(n).position.y = _leaf(n).top


func _cinematic() -> Node: return null
func _leaf(n: StringName) -> Drifter: return get_node("Afloat/" + String(n)) as Drifter
func _middle(i: int) -> float: return (float(POOLS[i][0]) + float(POOLS[i][1])) * 0.5
func _dry(i: int) -> float: return float(POOLS[i][2]) + 8.0
func _wants(i: int) -> bool: return everywhere or at == i
func _brimming(i: int) -> bool: return _level[i] < float(POOLS[i][3]) + 4.0
func _still() -> bool: return range(POOLS.size()).all(func(i: int) -> bool: return absf(_level[i] - (float(POOLS[i][3]) if _wants(i) else _dry(i))) < 1.0)
func _rest_of(n: StringName) -> float: return minf(_level[LEAVES[n]] - 6.0, on_land(_leaf(n).position.x))


# ------------------------------------------------------------------ the one water

func _waters() -> void:
	for i in POOLS.size():
		var w := get_node("Waters/Pool%d" % (i + 1)) as Water
		w.set_level(_level[i])
		w.visible = _level[i] < _dry(i) - 10.0


func _flow(delta: float) -> void:
	for i in POOLS.size():
		var goal: float = POOLS[i][3] if _wants(i) else _dry(i)
		var before := _level[i]
		_level[i] = move_toward(_level[i], goal, (_dry(i) - float(POOLS[i][3])) / FILL * delta)
		var rising := _level[i] < before - 0.01
		_pour[i] = move_toward(_pour[i], 1.0 if rising and not everywhere else (0.8 if everywhere else 0.0), delta * 2.4)
		var r := get_node("Pour%d" % (i + 1)) as ColorRect
		r.visible = _pour[i] > 0.01
		(r.material as ShaderMaterial).set_shader_parameter(&"power", _pour[i])
		(r.material as ShaderMaterial).set_shader_parameter(&"life", 1.0)
	_waters()
	var wheels := $Wheels.get_children()
	for i in wheels.size():
		var here := wheels[i].get_node(^"Here") as Sprite2D
		here.modulate.a = move_toward(here.modulate.a, 1.0 if (everywhere or at == i) else 0.0, delta * 1.6)
		if i < POOLS.size() and not _still() and at == i and not everywhere: (wheels[i].get_node(^"Rest") as Sprite2D).rotation = 0.05 * sin(Time.get_ticks_msec() * 0.03)
		else: (wheels[i].get_node(^"Rest") as Sprite2D).rotation = 0.0


func _physics_process(delta: float) -> void:
	if director != null: return
	_flow(delta)
	for s: PushStone in [$StoneA, $StoneB]: s.stuck = false
	for n: StringName in LEAVES: _float(n, delta)
	_float_lotus(delta)
	_stones(delta)


## A leaf lies on the water, or on the floor of a dry pool. It takes with it whatever stands on it. She moves it from on top:
## where she stands on it, there it leans and goes; and with a stone on it, it goes where she pushes the stone. Swimming against it works too.
const GLIDE := 230.0
var _leaned := {}                        # leaf: [which way, seconds left]


func _float(n: StringName, delta: float) -> void:
	var l := _leaf(n)
	var i: int = LEAVES[n]
	var was := Vector2(l.position.x, l.top)
	var her := l.carries(traveller)
	var riders: Array[Node2D] = []
	for s: PushStone in [$StoneA, $StoneB]: if _on_leaf(s, l): riders.append(s)
	var afloat := _level[i] < _dry(i) - 40.0
	var push := 0.0
	var d := l.position.x - traveller.position.x
	var a := float(POOLS[i][0]) + HALF + 2.0
	var b := float(POOLS[i][1]) - HALF - 2.0
	if afloat: push = _shoved(d, HALF + 60.0, _level[i])
	if afloat and her and riders.is_empty() and absf(d) > 40.0: push = -signf(d) * GLIDE * smoothstep(40.0, 130.0, absf(d))
	for r: PushStone in riders:
		if her and r.leaned != 0.0: _leaned[n] = [r.leaned, 0.2]
		r.leaned = 0.0
		if not afloat or not her or absf(d) > HALF - 42.0: continue          # first she stands on it with both feet
		var way: float = _leaned[n][0] if _leaned.has(n) else 0.0
		r.stuck = (way > 0.0 and l.position.x < b - 2.0) or (way < 0.0 and l.position.x > a + 2.0)          # the leaf goes, not the stone, until it lies at the bank
		if r.stuck: push = way * GLIDE
	if _leaned.has(n):
		_leaned[n][1] -= delta
		if _leaned[n][1] <= 0.0: _leaned.erase(n)
	if push < 0.0 and not riders.is_empty() and l.position.x > float(POOLS[i][1]) - HALF - 40.0: push = 0.0          # it has brought its stone over
	l.velocity.x = lerpf(l.velocity.x, push, 1.0 - exp(-2.4 * delta)) if afloat else 0.0
	if push == 0.0 and afloat: for dock: float in [a, b]: if absf(l.position.x - dock) < 80.0: l.velocity.x = (dock - l.position.x) * 3.0       # the bank holds it
	var to := clampf(l.position.x + l.velocity.x * delta, a, b)
	l.velocity.x = (to - l.position.x) / delta
	l.top = _rest_of(n)
	var dy := l.top - was.y
	var dx := to - was.x
	if her: traveller.position.y += dy
	for r in riders:
		r.position.x += dx
		if absf(dy) > 0.01: r.position.y = l.top - 0.5; (r as PushStone).velocity.y = 0.0
	(l.get_node(^"Picture") as Sprite2D).position.y = (2.5 * sin(Time.get_ticks_msec() * 0.0017 + l.position.x) + (3.0 if her else 0.0)) if afloat else 0.0


## What floats goes along with her while she swims against it near the surface; deeper down she passes beneath it. It goes just fast enough that she does not leave it behind. d: from her to it.
func _shoved(d: float, reach: float, surface: float) -> float:
	var speed := traveller.velocity.x
	if not traveller.swimming or absf(d) > reach or traveller.position.y - surface > 215.0 or traveller.position.y < surface or absf(speed) < 40.0: return 0.0
	return speed * 1.07 if d * signf(speed) > -110.0 else 0.0


func _on_leaf(s: Node2D, l: Drifter) -> bool: return absf(s.position.x - l.position.x) < HALF - 10.0 and absf(s.position.y - l.top) < 16.0


func _stones(delta: float) -> void:
	var a := $StoneA as PushStone
	var b := $StoneB as PushStone
	if a.position.x < 4300.0: a.position.x = maxf(a.position.x, 3620.0)
	a.position.x = minf(a.position.x, $Plate.position.x + 6.0)
	if b.position.y > 760.0 and b.position.x < 7900.0: b.position.x = clampf(b.position.x, 7076.0, 7724.0)          # always room to get behind it
	elif b.position.x > 7930.0 and b.position.x < 8500.0: b.position.x = maxf(b.position.x, 8010.0)
	if not gate_open and absf(a.position.x - $Plate.position.x) < 60.0 and a.position.y < 760.0: _open_gate()
	# a stone that slid into the water comes back to the bank it left
	_sink(a, 2, a._home, delta)
	_sink(b, 4, Vector2(8200, on_land(8200.0)), delta)


func _sink(s: PushStone, pool: int, back: Vector2, delta: float) -> void:
	var lost: bool = s.position.x > POOLS[pool][0] and s.position.x < POOLS[pool][1] and s.position.y > POOLS[pool][3] + 120.0
	for n: StringName in LEAVES: if LEAVES[n] == pool and _on_leaf(s, _leaf(n)): lost = false
	_sunk[s] = _sunk.get(s, 0.0) + delta if lost else 0.0
	if _sunk[s] < 1.4: return
	let_go(s.position + Vector2(0, -80), 0)
	Sound.play(&"bubble", 0.7, 0.7)
	s.position = back
	s.velocity = Vector2.ZERO
	_sunk[s] = 0.0


func _open_gate() -> void:
	gate_open = true
	_waited = 0.0
	_moment(Vector2(6100, 430), 0.82)
	Sound.play(&"gate_sink", 0.7, 1.05, 0, 2)
	Sound.answer(0.4)
	shake(5.0, 2.0)
	var t := create_tween()
	t.tween_property($Gate, ^"position:y", $Gate.position.y + 960.0, 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property($Gate, ^"modulate:a", 0.0, 0.5).set_delay(1.7)
	await t.finished
	_moment_over()


## The sleeping lotus: she pushes it into the sun, and then to where she needs it. Open, it throws her up.
func _float_lotus(delta: float) -> void:
	var l := $Afloat/Lotus as Sprite2D
	var afloat := _level[5] < _dry(5) - 60.0
	var push := 0.0
	var d := l.position.x - traveller.position.x
	if afloat: push = _shoved(d, 190.0, _level[5])
	_lotus_speed = lerpf(_lotus_speed, push, 1.0 - exp(-2.4 * delta)) if afloat else 0.0
	l.position.x = clampf(l.position.x + _lotus_speed * delta, 10470.0, 12490.0)
	l.position.y = minf(_level[5] + 4.0, on_land(l.position.x) - 10.0) + 2.5 * sin(Time.get_ticks_msec() * 0.0016)
	if not bloomed:
		var before := _sun
		_sun = clampf(_sun + (delta if afloat and absf(l.position.x - SUN) < 180.0 else -delta * 0.3), 0.0, 2.4)
		if int(_sun / 2.4 * 4.0) > int(before / 2.4 * 4.0): Sound.play(&"lotus", 0.7, 0.9 + 0.08 * _sun); let_go(l.position + Vector2(0, -60), 0)
		l.frame = mini(3, int(_sun / 2.4 * 4.0))
		if _sun >= 2.4: bloomed = true; _waited = 0.0; Sound.play(&"lotus", 1.0, 0.8, 0, 2); Sound.answer(0.4); let_go(l.position + Vector2(0, -70), 4); _joy = 3.0; _save()
		return
	l.frame = 4
	_lotus_rest -= delta
	if not afloat or _lotus_rest > 0.0 or traveller.velocity.y < 0.0 or traveller.swimming: return
	var on := traveller.position - l.position
	if absf(on.x) < 108.0 and on.y > -46.0 and on.y < 30.0:
		_lotus_rest = 0.3
		traveller.bounce(640.0)
		Sound.play(&"boing", 0.6, 1.1)
		($Waters/Pool6 as Water).splash(l.position.x, 0.8)


# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	traveller.swim_speed = 335.0 + 30.0 * count("Feathers")                        # every feather here makes her surer in the water
	traveller.air_supply = 17.0 + 4.0 * count("Feathers")
	page.breath(traveller.breath if traveller.head_under or traveller.breath < 0.98 else -1.0)
	if _pool.is_empty(): _pool = Sound.thing(&"air_bank", Vector2.ZERO, 0.0, 1300.0); _fall = Sound.thing(&"air_falls", Vector2.ZERO, 0.0, 1700.0)
	var nearest := at
	if everywhere: for i in POOLS.size(): if absf(_middle(i) - traveller.position.x) < absf(_middle(nearest) - traveller.position.x): nearest = i
	place.along(_pool, POOLS[nearest][0], POOLS[nearest][1], _level[nearest], 0.0 if traveller.head_under else 0.36)          # 0.80 until 0.83: it drowned everything
	var pours := 0
	for i in POOLS.size(): if _pour[i] > _pour[pours]: pours = i
	if everywhere: pours = nearest
	_fall.at = Vector2(float(POOLS[pours][0]) + 70.0, float(POOLS[pours][3]))
	_fall.loud = _pour[pours] * (0.20 if everywhere else 0.36)
	Sound.bed(&"under", 0.50 if traveller.head_under else 0.0)
	if not busy and not get_tree().paused: _waited += delta
	finish_frame(delta)


# ------------------------------------------------------------------ touching

func _wheel(i: int) -> Vector2: return ($Wheels.get_child(i) as Node2D).position


func _touchable() -> StringName:
	if not traveller.is_on_floor() or everywhere: return &""
	for i in POOLS.size(): if _still() and near(_wheel(i), 110.0, 80.0): return StringName("pool%d" % i)
	if near(_wheel(6), 130.0, 80.0): return &"last"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	if everywhere: return {}
	var out := {&"last": [$Wheels.get_child(6).get_node(^"Rest")]}
	if _still(): for i in POOLS.size(): out[StringName("pool%d" % i)] = [$Wheels.get_child(i).get_node(^"Rest")]
	return out


func _touch(what: StringName) -> void:
	if what == &"last": _let_it_go()
	elif String(what).begins_with("pool"): _call_or_send(String(what).trim_prefix("pool").to_int())


func _call_or_send(i: int) -> void: _call(i if at != i else _last)


## The water comes, and leaves where it was.
func _call(i: int) -> void:
	var from := at
	_last = at
	at = i
	_waited = 0.0
	Sound.play(&"rolling", 0.45, 0.9)
	Sound.play(&"flood", 0.18, 1.1)
	shake(3.0, 1.2)
	if _shown: return _save()
	# the first time she sees both ends of it
	_shown = true
	_moment(Vector2((float(POOLS[from][0]) + float(POOLS[from][1])) * 0.5, float(POOLS[from][3]) + 40.0), 0.74)
	await wait(2.2)
	focus = Vector2((float(POOLS[i][0]) + float(POOLS[i][1])) * 0.5, float(POOLS[i][3]) + 60.0)
	await wait(1.9)
	_moment_over()


## It was never hers to keep.
func _let_it_go() -> void:
	finished = true
	_moment(Vector2(13300, -330), 0.72)
	_look_slow = 0.9
	place.hush(0.0, 0.9)
	Sound.play(&"stone_wakes", 0.5, 0.9, 0, 2)
	await wait(2.6)                                                # she waits, and so does the water
	place.hush(1.0, 4.0)
	everywhere = true
	Sound.play(&"flood", 0.50, 0.8, 0, 2)
	Sound.play(&"returns", 0.75)
	shake(10.0, 5.0)
	bloom.flow = 1.0
	_joy = 6.0
	for x: float in [11400.0, 9000.0, 7400.0, 4950.0, 3000.0, 1400.0]:              # down the whole way she came: every pool is full
		focus = Vector2(x, lerpf(80.0, 640.0, smoothstep(12000.0, 1400.0, x)))
		focus_zoom = 0.50
		let_go(Vector2(x, on_land(x) - 420.0), 2)
		await wait(1.5)
	await wait(1.6)
	_look_slow = 1.5
	_leave()


## Back into Chapter 2, to the light on the high bank.
func _leave() -> void:
	if _saves:
		var two := Journey.read("chapter2")
		if int(two.get("light", -1)) < 4 or int(two.get("version", 0)) != 3: Journey.write("chapter2", {version = 3, light = 4, gathered = two.get("gathered", []), finished = false, wisdom = ["wind", "root", "river", "light"], foes = two.get("foes", []), songs = two.get("songs", []), lotus = true, root = true, first = true, second = true, third = false})
	_the_end("The Water Stairs", "Let go, it is everywhere", "chapter2")


# ------------------------------------------------------------------ help

func _woke(_l: int) -> void: _waited = 0.0
func _own_feeling() -> StringName: return &"wonder" if focus != Vector2.INF else &""


func _own_hint() -> StringName:
	if traveller.breath < 0.36: return &"air"
	if _waited < (6.0 if Journey.early_help else PATIENCE): return &""
	var x := traveller.position.x
	for i in POOLS.size(): if x > POOLS[i][0] and x < POOLS[i][1] and at != i and traveller.position.y > float(POOLS[i][3]) + 100.0 and i != 3: return &"dry_pool"
	if x < 1900.0: return &"on_leaf" if at == 0 else &"one_water"
	if x < 3600.0: return &"one_water"
	if x < 6200.0 and not gate_open: return &"ferry"
	if x > 6300.0 and x < 8000.0 and $StoneB.position.x < 7900.0: return &"empty_it"
	if x > 7900.0 and x < 9500.0: return &"taller"
	if x > 9900.0 and x < 12600.0: return &"one_water" if at != 5 else (&"to_sun" if not bloomed else &"aboard")
	return &""
