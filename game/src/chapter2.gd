extends Chapter
## Chapter 2: The River's Memory. The same fading has reached the river. She learns to swim, wakes its stones,
## rides the flood they set free, and finds water that still remembers the Mahua in bloom.

const MORNING := {near = Color("ffe0a0"), away = Color("4d6f62"), shade = Color(0.76, 0.80, 0.76), sun = Vector2(0.64, 0.28), zoom = 0.90, lift = 0.0}
const GORGE := {near = Color("d9dca6"), away = Color("2f5a56"), shade = Color(0.70, 0.80, 0.78), sun = Vector2(0.56, 0.16), zoom = 0.86, lift = 0.0}
const WELL := {near = Color("86b8a0"), away = Color("0f2c30"), shade = Color(0.66, 0.78, 0.78), sun = Vector2(0.50, 0.04), zoom = 0.72, lift = -40.0}
const ASHEN := {near = Color("c9c2ac"), away = Color("4c5658"), shade = Color(0.76, 0.78, 0.80), sun = Vector2(0.60, 0.30), zoom = 0.78, lift = 0.0}
const FLOOD := {near = Color("ffe6ae"), away = Color("3f7a70"), shade = Color(0.82, 0.88, 0.82), sun = Vector2(0.74, 0.28), zoom = 0.74, lift = -30.0}
const EVENING := {near = Color("ffc47e"), away = Color("3b5a68"), shade = Color(0.80, 0.78, 0.78), sun = Vector2(0.66, 0.40), zoom = 0.80, lift = 0.0}
const WAY: Array = [[2900, MORNING], [3700, GORGE], [5500, GORGE], [6100, MORNING], [6800, MORNING], [7100, WELL], [7750, WELL], [8200, ASHEN], [11600, ASHEN], [12300, FLOOD], [18800, FLOOD], [20200, EVENING], [23100, EVENING]]
const POOLS := [[420, 220, 1.0], [980, 180, 0.8], [2900, 200, 0.9], [5900, 220, 0.9], [6480, 170, 0.7], [8240, 200, 0.5], [11180, 200, 0.5], [23200, 260, 0.9]]
const LOW_WELL := 1452.0
const MID_WELL := 1000.0
const HIGH_WELL := 382.0
const LOW_RIVER := 878.0
const HIGH_RIVER := 470.0
const PACE := 540.0                      # speed of the flood
const LOG_BREAKS := {&"LogA": 14060.0, &"LogB": 16980.0}      # where the river takes a log from under her
const LIP := 19400.0

var awake := {&"First": false, &"Second": false, &"Third": false}
var riding := false
var guardian: Choked
var _stones := {}
var _rings := {}
var _snag_homes := {}
var _in_river := 0.0
var _gone := {}
var _warned := {}


func _ready() -> void:
	key = "chapter2"
	version = 2
	middle = 13000.0
	width = 26000.0
	ceiling = -900.0
	floor_line = 2560.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	for at: Array in [[23900.0, 0.62, -230.0], [25000.0, 0.62, -230.0]]:
		var m := EVENING.duplicate()
		m.x = at[0]
		m.zoom = at[1]
		m.lift = at[2]
		moods.append(m)
	read_land("res://assets/environment/chapter2/pieces.json")
	for p: Array in POOLS: pools.append({x = float(p[0]), y = on_land(p[0]), half = float(p[1]), power = float(p[2]), warm = 0.0})
	var rocks: Array = (load("res://assets/environment/chapter2/pieces.json") as JSON).data.rocks
	for w: Node in $Waters.get_children():
		if w is Water: (w as Water).cut(land[0], rocks, {&"Well": HIGH_WELL, &"River": HIGH_RIVER}.get(w.name, (w as Water).position.y))
	for n in $Birds.get_children() + $Fish.get_children() + $Afloat.get_children(): n.set(&"traveller", traveller)
	for l: Drifter in _logs(): l.driven = true; _float_log(l)
	for s: Sprite2D in $Snags.get_children(): _snag_homes[s] = [s.position, s.rotation]; s.modulate.a = 0.0
	for k: StringName in awake: _rings[k] = add_lamp((get_node(NodePath(k)) as Node2D).position + Vector2(0, -96), (get_node(NodePath(k)) as Node2D).position.y, 0.0)
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind"]
	_stones[&"root"] = add_lamp($RootStone.position + Vector2(0, -90), $RootStone.position.y, 0.0)
	_stones[&"light"] = add_lamp($FlowerStone.position + Vector2(0, -90), $FlowerStone.position.y, 0.0)
	guardian = $Choked
	traveller.out_of_air.connect(_fallen.bind(true))
	_show_stones()
	begin("The River's Memory", "Chapter Two")


func _logs() -> Array: return [$Afloat/LogA, $Afloat/LogB, $Afloat/LogC]
func _float_log(l: Drifter) -> void: l.top = $Waters/River.position.y - 22.0


func _argument(arg: String) -> void:
	if arg == "--wise": traveller.wisdom = [&"wind", &"root", &"river", &"light"]; _show_stones()
	if arg != "--woken": return
	traveller.wisdom = [&"wind", &"root", &"river", &"light"]
	guardian.gone = true
	guardian.hide()
	for k: StringName in awake: awake[k] = true
	_show_stones()


func _process(delta: float) -> void:
	every_frame(delta)
	_beds()
	page.breath(traveller.breath if traveller.head_under or traveller.breath < 0.98 else -1.0)
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	_ride(delta)


# ------------------------------------------------------------------ the flood

func _ride(delta: float) -> void:
	traveller.keep_carry = riding
	if not awake[&"Third"] or busy: return
	var first: Drifter = $Afloat/LogA
	if not riding:
		if not first.carries(traveller): return
		riding = true
		look_ahead = 300.0
		Sound.play(&"flood", 0.8)
		shake(8.0, 1.2)
	for l: Drifter in _logs():
		if _gone.has(l.name): continue
		# the next log joins just ahead of the one before it: an easy jump, if it is made in time
		var ahead: bool = l == first or l.velocity.x > 0.0 or l.position.x - (_logs()[_logs().find(l) - 1] as Drifter).position.x < 735.0
		l.velocity.x = move_toward(l.velocity.x, PACE if ahead else 0.0, 640.0 * delta)
		var ends: float = LOG_BREAKS.get(l.name, LIP + 40.0)
		if l.position.x > ends - PACE * 1.5 and not _warned.has(l.name) and l.position.x < LIP - 900.0:
			_warned[l.name] = true
			Sound.play(&"crack", 0.8)
			shake(6.0, 1.4)
		if l.position.x > ends: _lose(l)
	for s: Sprite2D in $Snags.get_children():
		if s.modulate.a < 1.0 or s.has_meta(&"down"): continue
		for l: Drifter in _logs():
			if not _gone.has(l.name) and l.velocity.x > 100.0 and s.position.x - l.position.x < 236.0 and s.position.x > l.position.x - 100.0: _break(s)
		if absf(traveller.position.x - s.position.x) < 42.0 and traveller.position.y > s.position.y - 150.0 and not traveller.swimming: return _swept()
	# a swimmer can climb back on, but the river does not wait for ever
	_in_river = _in_river + delta if traveller.swimming and traveller.water == $Waters/River else maxf(0.0, _in_river - delta)
	if _in_river > 5.0: return _swept()
	if traveller.position.x > LIP + 30.0 and riding:
		riding = false
		look_ahead = 130.0
		traveller.velocity.x = minf(traveller.velocity.x, 470.0)


func _swept() -> void:
	Sound.play(&"splash", 0.9, 0.8)
	_fallen(true)


## The log runs into a dead branch: the branch goes under, if she did not meet it first.
func _break(s: Sprite2D) -> void:
	s.set_meta(&"down", true)
	Sound.play(&"crack", 0.7, randf_range(0.9, 1.15))
	shake(5.0, 0.5)
	var t := s.create_tween().set_parallel()
	t.tween_property(s, ^"rotation", 1.5, 0.9).set_delay(0.38)
	t.tween_property(s, ^"position", s.position + Vector2(260, 190), 0.9).set_delay(0.38)


func _lose(l: Drifter) -> void:
	_gone[l.name] = true
	(l.get_node(^"Shape") as CollisionPolygon2D).set_deferred(&"disabled", true)
	Sound.play(&"fall" if l.position.x < LIP else &"splash", 0.7)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, ^"rotation", 0.9, 1.2)
	t.tween_property(l, ^"top", l.top + (260.0 if l.position.x < LIP else 1100.0), 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _calm_down() -> void:
	riding = false
	look_ahead = 130.0
	_in_river = 0.0
	_gone.clear()
	_warned.clear()
	for l: Drifter in _logs():
		l.home()
		_float_log(l)
	for s: Sprite2D in _snag_homes:
		s.position = _snag_homes[s][0]
		s.rotation = _snag_homes[s][1]
		s.remove_meta(&"down")


func _lost() -> bool:
	if traveller.position.y > 2700.0: return true
	# the grey water: nothing can swim in it
	return traveller.water != null and traveller.water.foul and traveller.position.y > traveller.water.surface() + 70.0


func _own_hint() -> StringName:
	if traveller.breath < 0.36: return &"air"
	if riding and traveller.position.x < 12600.0: return &"ride"
	if guardian.awake and not guardian.gone and guardian.open > 0.0: return &"heart"
	for f in get_tree().get_nodes_in_group(&"foe"):
		if f is Foe and not f.gone and absf(f.position.x - traveller.position.x) < 420.0 and absf(f.position.y - traveller.position.y) < 200.0:
			if f.guard and traveller.wisdom.has(&"river"): return &"behind"
			if traveller.wisdom.has(&"root") and traveller.position.x < 1400.0: return &"strike"
	for l: Drifter in _logs(): if riding and _warned.has(l.name) and not _gone.has(l.name) and l.carries(traveller): return &"log"
	return &""


func _beds() -> void:
	var p := traveller.position
	var flood := 1.0 if riding else 0.0
	var clear := 1.0 if awake[&"Third"] else 0.0
	Sound.bed(&"forest", 0.5 * (1.0 - smoothstep(6700.0, 7100.0, p.x)) + 0.55 * smoothstep(21000.0, 22600.0, p.x))
	Sound.bed(&"lonely", 0.5 * smoothstep(7900.0, 8500.0, p.x) * (1.0 - clear))
	Sound.bed(&"deep", 0.6 * smoothstep(6850.0, 7050.0, p.x) * (1.0 - smoothstep(7800.0, 8100.0, p.x)))
	Sound.bed(&"river", 0.45 * (1.0 - flood) * (1.0 - 0.6 * smoothstep(8000.0, 8800.0, p.x) * (1.0 - smoothstep(22000.0, 22800.0, p.x))))
	Sound.bed(&"rapids", 0.9 * flood + (0.5 * clear * smoothstep(10600.0, 11600.0, p.x) if p.x < 12000.0 and not riding else 0.0))
	Sound.bed(&"ride", 0.95 * flood)
	Sound.bed(&"falls", clear * clampf(1.25 - absf(p.x - 19500.0) / 1900.0, 0.0, 1.0) * 0.95 + (0.4 * clampf(1.0 - absf(p.x - 7600.0) / 900.0, 0.0, 1.0) if awake[&"First"] else 0.0))
	var battle := 1.0 if guardian.awake and not guardian.gone else 0.0
	Sound.bed(&"battle", 0.95 * battle)
	Sound.bed(&"calm", 0.0 if riding or battle > 0.0 else 0.5)
	Sound.bed(&"under", 0.9 if traveller.head_under else 0.0)
	var air := 0.0
	for d: Node2D in $WarmAir.get_children(): air = maxf(air, 1.0 - p.distance_to(Vector2(d.position.x, p.y)) / 420.0)
	Sound.bed(&"breath", maxf(0.0, air) * 0.6)


# ------------------------------------------------------------------ stones

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	if not traveller.wisdom.has(&"root") and near($RootStone.position): return &"root"
	if not traveller.wisdom.has(&"light") and near($FlowerStone.position): return &"light"
	for k: StringName in awake: if not awake[k] and (k != &"Third" or guardian.gone) and near((get_node(NodePath(k)) as Node2D).position): return k
	if not finished and near(Vector2(23990, 1432), 190.0): return &"water"
	return &""


func _touch(what: StringName) -> void:
	match what:
		&"root", &"light": _teach(what)
		&"First": _wake(what, Vector2(7400, 1150), 0.78, func(t: Tween) -> void: _raise(t, $Waters/Well, MID_WELL, 0.75, 3.4))
		&"Second": _wake(what, Vector2(7400, 700), 0.62, func(t: Tween) -> void: _raise(t, $Waters/Well, HIGH_WELL, 1.0, 4.2))
		&"Third": _wake_river()
		&"water": _remember()


func _teach(what: StringName) -> void:
	_moment(traveller.position + Vector2(20, -150), 1.15)
	var t := create_tween()
	t.tween_method(_stone_light.bind(what), 0.0, 1.0, 0.9)
	await t.finished
	await learn(what)
	_moment_over()


func _stone_light(v: float, what: StringName) -> void:
	((get_node(^"RootStone/Awake") if what == &"root" else get_node(^"FlowerStone/Awake")) as Sprite2D).modulate.a = v
	_stones[what].power = 0.8 * v


## The Choked Root has come apart: the stone it had grown over stands free.
func freed_the_stone() -> void:
	_moment(Vector2(11380, 200), 0.80)
	Sound.play(&"free", 1.0, 0.7)
	Sound.play(&"roar", 0.5, 1.3)
	shake(14.0, 2.2)
	guardian.let_go()
	for i in 5:
		let_go(guardian.position + Vector2(randf_range(-150, 150), randf_range(-330, -60)), 4)
		await wait(0.34)
	var t := create_tween()
	t.tween_property($Third, ^"position:y", on_land($Third.position.x) + 12.0, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property($Third, ^"modulate:a", 1.0, 0.8)
	await t.finished
	_moment_over()


func _wake(k: StringName, look: Vector2, zoom: float, then: Callable) -> void:
	awake[k] = true
	_moment(look, zoom)
	Sound.play(&"wake", 0.8, 1.0 if k != &"Second" else 1.12)
	var t := create_tween()
	t.tween_method(_ring_light.bind(k), 0.0, 1.0, 1.0)
	then.call(t)
	await get_tree().create_timer(2.6, false, true).timeout
	# the water keeps rising while she can already swim with it
	if k == &"Second": learn(&"river")
	_moment_over()


func _ring_light(v: float, k: StringName) -> void:
	(get_node(NodePath(String(k) + "/Awake")) as Sprite2D).modulate.a = v
	_rings[k].power = 0.8 * v


func _raise(t: Tween, water: Water, to: float, life: float, seconds: float) -> void:
	t.tween_callback(func() -> void: Sound.play(&"flood", 0.6, 0.9); shake(4.0, seconds); _show_falls())
	t.tween_method(water.set_level, water.position.y, to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_property(water, ^"life", life, seconds)


## The river comes back: three breaths of silence, then all of it at once.
func _wake_river() -> void:
	awake[&"Third"] = true
	_moment(Vector2(12050, 560), 0.62)
	Sound.play(&"wake", 0.85, 0.9)
	var t := create_tween()
	t.tween_method(_ring_light.bind(&"Third"), 0.0, 1.0, 1.4)
	t.tween_callback(func() -> void: Sound.play(&"flood", 1.0, 0.8); shake(12.0, 3.4))
	t.tween_method(func(y: float) -> void:
		$Waters/River.set_level(y)
		for l: Drifter in _logs(): _float_log(l), LOW_RIVER, HIGH_RIVER, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property($Waters/River, ^"life", 1.0, 3.0)
	t.parallel().tween_property($Waters/River, ^"flow", PACE, 3.0)
	t.parallel().tween_property($Waters/Lake, ^"life", 1.0, 3.0)
	t.tween_interval(0.9)
	await t.finished
	_show_stones()
	_moment_over()


func _show_stones() -> void:
	for k: StringName in [&"root", &"light"]: if traveller.wisdom.has(k): _stone_light(1.0, k)
	if guardian.gone: guardian.hide(); $Third.position.y = on_land($Third.position.x) + 12.0; $Third.modulate.a = 1.0
	else: $Third.position.y = on_land($Third.position.x) + 190.0; $Third.modulate.a = 0.0
	for k: StringName in awake: if awake[k]: _ring_light(1.0, k)
	if awake[&"First"] and $Waters/Well.position.y > MID_WELL and not busy: $Waters/Well.set_level(MID_WELL); $Waters/Well.life = 0.75
	if awake[&"Second"] and not busy: $Waters/Well.set_level(HIGH_WELL); $Waters/Well.life = 1.0
	if awake[&"Third"]:
		$Waters/River.set_level(HIGH_RIVER)
		$Waters/River.life = 1.0
		$Waters/River.flow = PACE
		$Waters/Lake.life = 1.0
		$Waters/Still.life = 0.9
		for l: Drifter in _logs(): _float_log(l)
		for s: Sprite2D in $Snags.get_children(): s.modulate.a = 1.0
	for f: Node2D in $Fish.get_children(): if f.position.x > 11700.0 and f.position.x < LIP: f.visible = awake[&"Third"]
	_show_falls()


func _show_falls() -> void:
	(($Path/WellFall as ColorRect).material as ShaderMaterial).set_shader_parameter(&"power", 0.85 if awake[&"First"] else 0.0)
	(($Path/Falls as ColorRect).material as ShaderMaterial).set_shader_parameter(&"power", 1.0 if awake[&"Third"] else 0.12)
	$Spray.emitting = awake[&"Third"]


## She touches the still water, and it shows her the tree as it was.
func _remember() -> void:
	finished = true
	_moment(Vector2(24330, 1700), 0.62)
	$Waters/Still.splash(traveller.position.x + 60.0, 1.0)
	Sound.play(&"bubble", 0.5)
	Sound.play(&"wake", 0.9, 0.84)
	var t := create_tween()
	t.tween_interval(1.0)
	t.parallel().tween_property($Waters/Still, ^"life", 1.0, 2.0)
	t.tween_property($Memory, ^"modulate", Color(2.5, 2.1, 1.5, 1.0), 3.4).set_trans(Tween.TRANS_SINE)
	t.tween_interval(3.6)
	t.tween_callback(func() -> void: $Waters/Still.splash(24360.0, 1.4); Sound.play(&"splash", 0.35, 0.7))
	t.tween_property($Memory, ^"modulate:a", 0.0, 2.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.6)
	await t.finished
	_the_end("The River's Memory", "End of Chapter Two", "chapter3")


# ------------------------------------------------------------------ saving

func _state() -> Dictionary: return {first = awake[&"First"], second = awake[&"Second"], third = awake[&"Third"]}


func _restore(from: Dictionary) -> void:
	for k: StringName in awake: awake[k] = from.get(String(k).to_lower(), false)
	_show_stones()
