extends Chapter
## Chapter 2: The River's Memory. The same fading has reached the river. She learns to swim, wakes its stones,
## rides the flood they set free, and finds water that still remembers the Mahua in bloom.

const MORNING := {near = Color("e6b868"), away = Color("21423f"), shade = Color(0.76, 0.80, 0.76), sun = Vector2(0.64, 0.28), zoom = 0.90, lift = 0.0}
const GORGE := {near = Color("b9b377"), away = Color("1a3e40"), shade = Color(0.70, 0.80, 0.78), sun = Vector2(0.56, 0.16), zoom = 0.86, lift = 0.0}
const WELL := {near = Color("6fa58f"), away = Color("0b2226"), shade = Color(0.66, 0.78, 0.78), sun = Vector2(0.50, 0.04), zoom = 0.90, lift = -40.0}
const ASHEN := {near = Color("9a978c"), away = Color("2a3336"), shade = Color(0.76, 0.78, 0.80), sun = Vector2(0.60, 0.30), zoom = 0.78, lift = 0.0}
const FLOOD := {near = Color("e6bd74"), away = Color("20484a"), shade = Color(0.82, 0.88, 0.82), sun = Vector2(0.74, 0.28), zoom = 0.74, lift = -30.0}
const EVENING := {near = Color("e8a55e"), away = Color("1d3442"), shade = Color(0.80, 0.78, 0.78), sun = Vector2(0.66, 0.40), zoom = 0.80, lift = 0.0}
const WAY: Array = [[2900, MORNING], [3700, GORGE], [5500, GORGE], [6100, MORNING], [6800, MORNING], [7100, WELL], [7750, WELL], [8200, ASHEN], [11600, ASHEN], [12300, FLOOD], [18800, FLOOD], [20200, EVENING], [23100, EVENING]]
const POOLS := [[420, 220, 1.0], [980, 180, 0.8], [2900, 200, 0.9], [5900, 220, 0.9], [6480, 170, 0.7], [8240, 200, 0.5], [11180, 200, 0.5], [23200, 260, 0.9]]
const LOW_WELL := 1930.0
const MID_WELL := 1600.0
const HIGH_WELL := 382.0
const LOW_RIVER := 878.0
const HIGH_RIVER := 470.0
const PACE := 540.0                      # speed of the flood
const LOG_BREAKS := {&"LogA": 14060.0, &"LogB": 16980.0}      # where the river takes a log from under her
const LIP := 19400.0

var awake := {&"First": false, &"Second": false, &"Third": false}
const Elder := preload("res://src/elder.gd")
const BEAM := 7332.0                     # where the sun touches the water in the well, x
const SHAFT := Vector2(7050.0, 7735.0)   # how far the flower can go to either side

var riding := false
var lotus_open := false                  # it has seen the sun
var root_awake := false                  # she has laid her hand on the Mahua's root
var rising := false                      # the river is carrying the flower up the shaft
var _stream := 0.0                       # which way the water in the well turns: -1, 0, 1
var _stream_way := -1.0
var _sun := 0.0                          # seconds of sunlight the lotus has had
var _rise_speed := 0.0
var _elder_lamp: Dictionary
var guardian: Choked
var _stones := {}
var _rings := {}
var _snag_homes := {}
var _in_river := 0.0
var _gone := {}
var _warned := {}
var _waters := {}
var _met_fish := false
const Hollow := preload("res://src/hollow.gd")
var hollow := Hollow.new()               # the hidden river, and what is painted at its end
var near_wall := false                   # touch.gd asks: there is something to look at


func _ready() -> void:
	key = "chapter2"
	version = 3
	middle = 13000.0
	width = 26000.0
	ceiling = -900.0
	floor_line = 2640.0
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
		if w is Water and w.name == "Hollow": _cut_hollow(w)
		elif w is Water: (w as Water).cut(land[0], rocks, {&"Well": HIGH_WELL, &"River": HIGH_RIVER}.get(w.name, (w as Water).position.y))
	for n in $Birds.get_children() + $Fish.get_children() + $Afloat.get_children(): n.set(&"traveller", traveller)
	for l: Drifter in _logs(): l.driven = true; _float_log(l)
	for s: Sprite2D in $Snags.get_children(): _snag_homes[s] = [s.position, s.rotation]; s.modulate.a = 0.0
	for k: StringName in awake: _rings[k] = add_lamp((get_node(NodePath(k)) as Node2D).position + Vector2(0, -96), (get_node(NodePath(k)) as Node2D).position.y, 0.0)
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind"]
	_stones[&"root"] = add_lamp($RootStone.position + Vector2(0, -90), $RootStone.position.y, 0.0)
	_stones[&"light"] = add_lamp($FlowerStone.position + Vector2(0, -90), $FlowerStone.position.y, 0.0)
	guardian = $Choked
	($Elder as Elder).traveller = traveller
	_elder_lamp = add_lamp($Elder.position, 5000.0, 0.0)
	(_elder_lamp.sprites[0] as Sprite2D).scale *= 2.6
	(_elder_lamp.sprites[0] as Sprite2D).modulate = Color(0.35, 0.95, 0.80, 0.5)
	(_elder_lamp.sprites[0] as Sprite2D).set_meta(&"full", 0.5)
	($Elder as Elder).lamp = _elder_lamp
	for n in $Swings.get_children() + $Springs.get_children(): n.set(&"traveller", traveller)
	($Afloat/Lotus as Drifter).driven = true
	add_child(hollow)
	hollow.setup(self)
	_settle_well()
	traveller.out_of_air.connect(_fallen.bind(true))
	_show_stones()
	_set_the_place()
	begin("The River's Memory", "Chapter Two")
	_glimpse(8800.0, 10900.0, on_land(8660.0))


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	small.butterflies = 3
	small.dragonflies = 4
	small.birds = 3
	small.fisher = true
	small.leaping = true
	small.waters = func() -> Array:
		var out: Array = []
		for w in $Waters.get_children(): if w is Water and w.name != "Well" and w.name != "Hollow" and w.life > 0.3 and not riding: out.append([w.position.x, w.position.x + w.size.x, w.position.y])
		return out
	place.surfaces = [[-900, 6850, &"moss"], [6850, 7900, &"stone"], [7900, 12300, &"leaf"], [12300, 27000, &"moss"]]
	_open = place.surfaces
	place.zones = [
		{from = -2000.0, to = 3350.0, ease = 700.0, beds = {&"wood_air": 0.52, &"wood_insects": 0.42}, details = [place.BIRDS, place.BIRDS, place.TWIG], when = func() -> float: return 1.0 - hollow.inside},
		{from = -2000.0, to = 3500.0, ease = 300.0, beds = {&"air_cave": 0.70}, room = Vector2(0.42, 0.72), details = [place.DRIP], when = func() -> float: return hollow.inside},
		{from = 3350.0, to = 5650.0, ease = 700.0, beds = {&"air_chasm": 0.42}, room = Vector2(0.20, 0.85), details = [place.DRIP]},
		{from = 5650.0, to = 6900.0, ease = 500.0, beds = {&"wood_air": 0.46, &"wood_insects": 0.40}, details = [place.BIRDS]},
		{from = 6900.0, to = 7850.0, ease = 300.0, beds = {&"air_cave": 0.75}, room = Vector2(0.42, 0.72), details = [place.DRIP]},
		{from = 7850.0, to = 20300.0, ease = 700.0, beds = {&"air_pale": 0.55}, details = [place.TWIG], when = func() -> float: return 0.0 if awake[&"Third"] else 1.0},
		{from = 10600.0, to = 20300.0, ease = 1100.0, beds = {&"air_rapids": 0.62}, when = func() -> float: return 1.0 if awake[&"Third"] else 0.0},
		{from = 20300.0, to = 28000.0, ease = 1500.0, beds = {&"wood_air": 0.50, &"wood_insects": 0.45}, details = [place.BIRDS]}]
	place.frames = [
		{from = 3500.0, to = 5400.0, ease = 700.0, zoom = 0.94},                                    # room for the old fish
		{from = 6950.0, to = 7750.0, ease = 300.0, zoom = 0.93, look = Vector2(0, -60)}]
	place.arrivals = [{at = 8300.0, zoom = 0.84, seconds = 6.0}, {at = 23000.0, zoom = 0.86, seconds = 6.0, look = Vector2(24330, 1700)}]


const DEEP_STONE: Array = [[-900, 3400, &"stone"]]
var _open: Array = []


## The lower river ends at its own roof and floor, and is as dark at its mouth as the gorge is there.
func _cut_hollow(w: Water) -> void:
	var it: Dictionary = (load("res://assets/environment/chapter2/pieces.json") as JSON).data.hollow
	var shape: Array = (it.floor as Array).duplicate()
	shape.reverse()
	w.cut(shape, [(it.roof as Array) + [[3400.0, 1400.0], [400.0, 1400.0], [400.0, 1760.0]]], w.position.y)
	w.sink(3320.0, 940.0)


func mood(x: float) -> Dictionary:
	if hollow.inside <= 0.0: return super(x)
	var m := super(x).duplicate()
	for k: String in m: if hollow.AIR.has(k): m[k] = lerp(m[k], hollow.AIR[k], smoothstep(0.0, 1.0, hollow.inside))
	return m


func lights() -> Array: return hollow.lights()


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
	if director != null: return director.frame(delta)
	every_frame(delta)
	_beds()
	hollow.frame(delta)
	for n: CanvasItem in [$Pollen, $FallingLeaves, small]: n.modulate.a = 1.0 - hollow.inside
	place.surfaces = DEEP_STONE if hollow.inside > 0.5 else _open
	page.breath(traveller.breath if traveller.head_under or traveller.breath < 0.98 else -1.0)
	finish_frame(delta)


func _physics_process(delta: float) -> void:
	_ride(delta)
	_well(delta)




# ------------------------------------------------------------------ the well: a sleeping lotus, a beam of sun, a root

func _settle_well() -> void:
	var lotus := $Afloat/Lotus as Drifter
	lotus.top = $Waters/Well.position.y + 4.0
	(lotus.get_node(^"Picture") as Sprite2D).frame = 4 if lotus_open else 0
	(lotus.get_node(^"Shape") as CollisionPolygon2D).set_deferred(&"disabled", not lotus_open)
	(($Path/MahuaRoot as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", 1.0 if root_awake else 0.0)


func _well(delta: float) -> void:
	var lotus := $Afloat/Lotus as Drifter
	var water := $Waters/Well as Water
	lotus.top = water.position.y + 4.0
	if rising: return _rise(delta, lotus, water)
	if lotus_open or not awake[&"First"]: return
	# the stream the stones make, and her own hands, both move it
	var push := _stream * 82.0
	var d := lotus.position.x - traveller.position.x
	if traveller.swimming and absf(d) < 150.0 and absf(traveller.position.y - water.position.y) < 260.0 and traveller.velocity.x * d > 0.0: push += signf(d) * minf(150.0, absf(traveller.velocity.x))
	lotus.velocity.x = lerpf(lotus.velocity.x, push, 1.0 - exp(-2.2 * delta))
	if (lotus.position.x < 7050.0 and lotus.velocity.x < 0.0) or (lotus.position.x > 7600.0 and lotus.velocity.x > 0.0):
		lotus.velocity.x = 0.0
		if _stream != 0.0 and signf(_stream) == (-1.0 if lotus.position.x < 7300.0 else 1.0): _stream = 0.0; Sound.play(&"rustle_1", 0.4)
	var sunlit := absf(lotus.position.x - BEAM) < 105.0 and busy == false
	_sun = clampf(_sun + (delta if sunlit else -delta * 0.35), 0.0, 2.6)
	var art := lotus.get_node(^"Picture") as Sprite2D
	var now := mini(3, int(_sun / 2.6 * 4.0))
	if now > art.frame: Sound.play(&"lotus", 0.7, 0.9 + 0.06 * now); let_go(lotus.position + Vector2(0, -60), 0)
	art.frame = now
	if _sun >= 2.6: _wake_lotus()


func _wake_lotus() -> void:
	lotus_open = true
	_stream = 0.0
	var lotus := $Afloat/Lotus as Drifter
	lotus.velocity.x = 0.0
	_moment(lotus.position + Vector2(120, -210), 0.92)
	Sound.play(&"lotus", 1.0, 0.8, 0, 2)
	(lotus.get_node(^"Picture") as Sprite2D).frame = 4
	(lotus.get_node(^"Shape") as CollisionPolygon2D).set_deferred(&"disabled", false)
	for i in 3: let_go(lotus.position + Vector2(randf_range(-70, 70), -70), 2); await wait(0.3)
	var glow := add_lamp(lotus.position + Vector2(0, -60), lotus.position.y, 0.9)
	_flower_lamp = glow
	# its light finds something on the wall
	focus = Vector2(7560, 1330)
	create_tween().tween_method(_root_grown, 0.0, 0.17, 1.4)
	Sound.play(&"flower", 0.5, 0.5)
	await wait(1.7)
	_joy = 3.0
	_moment_over()


var _flower_lamp := {}


func _root_grown(v: float) -> void: (($Path/MahuaRoot as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", v)


## Her hand on the root: its pattern wakes upward, and far away the tree remembers one flower.
func _the_root() -> void:
	root_awake = true
	_moment(Vector2(7560, 1330), 1.05)
	Sound.play(&"memory", 0.9)
	create_tween().tween_method(_root_grown, 0.17, 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_look_slow = 0.75
	await wait(0.9)
	focus = Vector2(7290, 900)
	await wait(2.7)
	await page.fade(1.0, 0.7)
	# ---- the tree
	$Elsewhere.show()
	air = {near = Color("d9cfae"), away = Color("5c6862"), shade = Color(0.8, 0.8, 0.8), sun = Vector2(0.62, 0.26), zoom = 1.0, lift = 0.0}
	still = true
	var home := camera.position
	camera.position = Vector2(40760, -20)
	camera.zoom = Vector2.ONE * 1.18
	page.bars(true, 0.01)
	var wood := ($Elsewhere/Wood as Sprite2D).material as ShaderMaterial
	create_tween().tween_property(camera, ^"position", Vector2(40722, -14), 7.4).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(self, ^"player_zoom", 1.55, 7.0).set_trans(Tween.TRANS_SINE)
	page.fade(0.0, 0.9)
	await wait(0.8)
	create_tween().tween_method(func(v: float) -> void: wood.set_shader_parameter(&"life", v), 0.0, 0.62, 2.8).set_trans(Tween.TRANS_SINE)
	page.say("Far away, the Mahua remembered one flower.", 3.4)
	await wait(1.9)
	Sound.play(&"feather", 0.5, 0.8)
	create_tween().tween_property($Elsewhere/Blossom, ^"scale", Vector2(0.95, 0.95), 1.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	let_go(Vector2(40716, -40), 0)
	await wait(3.6)
	await page.fade(1.0, 0.8)
	# ---- the well again
	page.quiet()
	page.bars(false, 0.01)
	$Elsewhere.hide()
	air = {}
	still = false
	player_zoom = 1.08
	camera.position = home
	_look_slow = 1.5
	_moment_over()
	settle_camera()
	await page.fade(0.0, 0.8)
	shake(3.0, 1.6)
	Sound.play(&"flood", 0.5, 0.7)


## The river answers. It takes the flower, with her on it, up the whole shaft; where she leans, it goes.
func _rise(delta: float, lotus: Drifter, water: Water) -> void:
	_rise_speed = move_toward(_rise_speed, 232.0, 46.0 * delta)
	water.set_level(maxf(HIGH_WELL, water.position.y - _rise_speed * delta))
	var on := lotus.carries(traveller)
	var lean := clampf((traveller.position.x - lotus.position.x) / 70.0, -1.0, 1.0) if on else 0.0
	lotus.velocity.x = lerpf(lotus.velocity.x, lean * 330.0, 1.0 - exp(-3.6 * delta))
	if (lotus.position.x < SHAFT.x and lotus.velocity.x < 0.0) or (lotus.position.x > SHAFT.y and lotus.velocity.x > 0.0): lotus.velocity.x *= -0.35
	lotus.rotation = lerpf(lotus.rotation, lean * 0.10 + lotus.velocity.x * 0.00012, 0.1)
	if on: traveller.position.y = minf(traveller.position.y, lotus.position.y)
	if not _flower_lamp.is_empty(): _flower_lamp.at = lotus.position + Vector2(0, -60); _flower_lamp.sprites[0].position = _flower_lamp.at
	shake(2.0 + _rise_speed * 0.008, 0.2)
	for d: Sprite2D in $WellRoots.get_children():
		if d.modulate.a < 1.0 or absf(d.position.y - (traveller.position.y - 90.0)) > 78.0: continue
		var reach := d.position.x + 470.0 * signf(d.scale.x)
		if (d.scale.x > 0.0 and traveller.position.x < reach) or (d.scale.x < 0.0 and traveller.position.x > reach):
			traveller.hurt(Vector2(traveller.position.x - signf(d.scale.x) * 60.0, traveller.position.y))
			lotus.velocity.x = signf(d.scale.x) * 300.0
			_snap(d)
	if water.position.y > HIGH_WELL + 1.0: return
	# out into the light
	rising = false
	awake[&"Second"] = true
	water.life = 1.0
	lotus.velocity.x = 0.0
	if on or traveller.position.y < 640.0: _burst()
	else: _after_burst()


func _snap(d: Sprite2D) -> void:
	Sound.play(&"crack", 0.8)
	let_go(d.position + Vector2(320.0 * signf(d.scale.x), 0), 0)
	var t := d.create_tween().set_parallel()
	t.tween_property(d, ^"modulate:a", 0.0, 0.5)
	t.tween_property(d, ^"rotation", 0.7 * signf(d.scale.x), 0.5)


func _burst() -> void:
	shake(14.0, 0.9)
	Sound.play(&"splash", 1.0, 0.7)
	Sound.play(&"feather", 0.7)
	for i in 5: _fountain(Vector2(7180.0 + i * 130.0, HIGH_WELL), 1.0 + 0.4 * (2 - absi(i - 2)))
	traveller.bounce(620.0)
	traveller.velocity.x = 330.0
	traveller._flung = 1.3
	_joy = 4.0
	Engine.time_scale = 0.6
	await get_tree().create_timer(1.1, false, true, true).timeout
	Engine.time_scale = 1.0
	_after_burst()


func _after_burst() -> void:
	while is_inside_tree() and not (traveller.is_on_floor() and traveller.position.x > 7890.0 and not busy): await get_tree().physics_frame
	if not is_inside_tree() or traveller.wisdom.has(&"river"): return
	_show_stones()
	learn(&"river")
	_save()


func _exit_tree() -> void: Engine.time_scale = 1.0


## Water thrown high.
func _fountain(at: Vector2, power: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.one_shot = true
	p.explosiveness = 0.7
	p.amount = 46
	p.lifetime = 1.6
	p.direction = Vector2(0, -1)
	p.spread = 17.0
	p.gravity = Vector2(0, 900)
	p.initial_velocity_min = 380.0 * power
	p.initial_velocity_max = 900.0 * power
	p.scale_amount_min = 0.12
	p.scale_amount_max = 0.55
	p.color = Color(0.86, 1.0, 0.97, 0.75)
	p.position = at
	p.z_index = 1
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


# ------------------------------------------------------------------ the flood

func _ride(delta: float) -> void:
	if root_awake and not rising and not awake[&"Second"] and not busy and ($Afloat/Lotus as Drifter).carries(traveller): rising = true; _rise_speed = 0.0; Sound.play(&"flood", 0.9, 0.9); $Waters/Well.flow = 0.0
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
		look_ahead = 170.0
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
	Engine.time_scale = 1.0
	($Elder as Elder).reset()
	if rising or (root_awake and not awake[&"Second"]):
		rising = false
		$Waters/Well.set_level(MID_WELL)
		$Afloat/Lotus.position.x = BEAM
		$Afloat/Lotus.velocity.x = 0.0
		for d: Sprite2D in $WellRoots.get_children(): d.modulate.a = 1.0; d.rotation = 0.0
		_settle_well()
	riding = false
	look_ahead = 170.0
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


func _songs() -> Array: return [
	{key = "pool", at = Vector2(1345, on_land(1345.0) + 4.0), seconds = 7.0, creature = "fish", seeds = [Vector2(1490, 900), Vector2(1632, 1068), Vector2(1840, 1150), Vector2(2028, 1330), Vector2(2200, 1322), Vector2(2378, 1182), Vector2(2540, 960), Vector2(2690, 760)]}]


const DOOR := 4                          # the light on the high bank: water runs somewhere above her, and she goes to look


## Once, in a real journey: the Water Stairs lie here (stairs.gd). They bring her back to this light.
func _woke(light: int) -> void:
	if light == DOOR and _saves and not Journey.read("stairs").get("finished", false): _toward_the_water()


func _toward_the_water() -> void:
	_moment(traveller.position + Vector2(60, -260), 0.95)
	await wait(0.8)
	Sound.play(&"rolling", 0.5, 0.8)
	Sound.play(&"splash", 0.35, 0.8)
	traveller.puppet.interest = traveller.position + Vector2(200, -700)
	let_go(traveller.position + Vector2(170, -330), 3)
	await wait(2.0)
	_save()
	await page.fade(1.0, 1.4)
	Journey.go("stairs", true)


func _own_feeling() -> StringName:
	if rising: return &"joyful"
	if traveller.position.x > 6890.0 and traveller.position.x < 7890.0 and root_awake: return &"wonder"
	if guardian.awake and not guardian.gone: return &"afraid" if absf(traveller.velocity.x) < 60.0 else &""
	return &"wonder" if focus != Vector2.INF else &""


func _own_hint() -> StringName:
	if traveller.breath < 0.36: return &"air"
	var p := traveller.position
	if p.x > 6890.0 and p.x < 7900.0 and p.y > 1000.0:
		if rising: return &"lean" if p.y > 1250.0 else &""
		if root_awake and not awake[&"Second"]: return &"aboard"
		if awake[&"First"] and not lotus_open and traveller.is_on_floor(): return &"beam"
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
	if _waters.is_empty():
		_waters = {bank = Sound.thing(&"air_bank", Vector2.ZERO, 0.0, 1100.0), falls = Sound.thing(&"air_falls", Vector2(19450, 900), 0.0, 2300.0), well = Sound.thing(&"air_falls", Vector2(6990, 1100), 0.0, 900.0)}
	var bank := Vector2(1560, 6850) if p.x < 7400.0 else (Vector2(8000, 11700) if p.x < 20000.0 else Vector2(20600, 24900))          # still water: from its nearest point
	place.along(_waters.bank, bank.x, bank.y, minf(p.y + 120.0, 1200.0), 0.0 if riding or traveller.head_under else 0.70)
	_waters.falls.loud = 1.0 if awake[&"Third"] else 0.0
	_waters.falls.at.y = p.y
	_waters.well.loud = 0.45 if awake[&"First"] else 0.0
	_waters.well.at.y = p.y
	_old_fish()
	var battle := 1.0 if guardian.awake and not guardian.gone else 0.0
	Sound.bed(&"battle", 0.8 * battle)
	Sound.bed(&"ride", 0.9 * flood)
	Sound.bed(&"under", 0.75 if traveller.head_under else 0.0)
	var air := 0.0
	for d: Node2D in $WarmAir.get_children(): air = maxf(air, 1.0 - p.distance_to(Vector2(d.position.x, p.y)) / 420.0)
	Sound.bed(&"breath", maxf(0.0, air) * 0.6)


## The first time it comes out of the dark: the water goes quiet, it calls once, and its light passes. She swims on, as she likes.
func _old_fish() -> void:
	if _met_fish or not traveller.swimming or traveller.position.x < 3300.0 or traveller.position.x > 5000.0: return
	if $Elder.position.distance_to(traveller.position) > 760.0: return
	_met_fish = true
	place.glance($Elder.position, 0.84, 7.0)
	place.hush(0.0, 1.2)
	await wait(1.5)
	Sound.play_at(&"call", $Elder.position, 0.9, 1.0, 2, 2200.0)
	await wait(5.5)
	place.hush(1.0, 6.0)


# ------------------------------------------------------------------ stones

## The old glowing fish of the gorge.
func _company() -> float: return maxf(super(), 1.0 - smoothstep(700.0, 1100.0, ($Elder as Node2D).position.distance_to(traveller.position)) if traveller.position.x > 3000.0 and traveller.position.x < 6200.0 else 0.0)


func _touchable() -> StringName:
	if hollow.near(): return &"wall" if not hollow.card_up else &""
	if not traveller.is_on_floor(): return &""
	if not traveller.wisdom.has(&"root") and near($RootStone.position): return &"root"
	if not traveller.wisdom.has(&"light") and near($FlowerStone.position): return &"light"
	if awake[&"First"] and not lotus_open and near($Second.position, 95.0): return &"stream"
	if lotus_open and not root_awake and near(Vector2(7728, 1560), 130.0): return &"root_hand"
	for k: StringName in awake: if k != &"Second" and not awake[k] and (k != &"Third" or guardian.gone) and near((get_node(NodePath(k)) as Node2D).position): return k
	if not finished and near(Vector2(23990, 1432), 190.0): return &"water"
	return &""


func _word(what: StringName) -> StringName: return &"stream" if what == &"stream" else &"touch"


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not traveller.wisdom.has(&"root"): out[&"root"] = [$RootStone/Asleep]
	if not traveller.wisdom.has(&"light"): out[&"light"] = [$FlowerStone/Asleep]
	if awake[&"First"] and not lotus_open: out[&"stream"] = [$Second/Asleep]
	if lotus_open and not root_awake: out[&"root_hand"] = [null, Vector2(7728, 1560)]
	for k: StringName in awake: if k != &"Second" and not awake[k] and (k != &"Third" or guardian.gone): out[k] = [get_node(NodePath(String(k) + "/Asleep"))]
	if not finished: out[&"water"] = [null, Vector2(23990, 1432)]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"root", &"light": _teach(what)
		&"wall": hollow.look()
		&"First": _wake(what, Vector2(7400, 1640), 0.72, func(t: Tween) -> void: _raise(t, $Waters/Well, MID_WELL, 0.75, 3.4))
		&"stream": _turn_stream()
		&"root_hand": _the_root()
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


## The stone on the ledge: turns the water one way, holds it still, turns it the other way.
func _turn_stream() -> void:
	if _stream != 0.0: _stream = 0.0
	else:
		_stream = _stream_way
		_stream_way = -_stream_way
		if $Afloat/Lotus.position.x < 7080.0: _stream = 1.0
		elif $Afloat/Lotus.position.x > 7570.0: _stream = -1.0
	Sound.play(&"stroke", 0.8, 0.8)
	Sound.play(&"flower", 0.3, 0.7)
	_ring_light(1.0 if _stream != 0.0 else 0.35, &"Second")
	$Waters/Well.flow = _stream * 120.0
	$Waters/Well.splash($Second.position.x - 180.0, 0.7)


func _wake(k: StringName, look: Vector2, zoom: float, then: Callable) -> void:
	awake[k] = true
	_moment(look, zoom)
	Sound.play(&"stone_wakes", 0.5, 1.0 if k != &"Second" else 1.12, 0, 2)
	var t := create_tween()
	t.tween_method(_ring_light.bind(k), 0.0, 1.0, 1.0)
	then.call(t)
	await get_tree().create_timer(2.6, false, true).timeout
	# the water keeps rising while she can already swim with it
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
	place.hush(0.0, 0.8)
	Sound.play(&"stone_wakes", 0.55, 0.84, 0, 2)
	var t := create_tween()
	t.tween_method(_ring_light.bind(&"Third"), 0.0, 1.0, 1.4)
	t.tween_interval(1.6)                                          # nothing at all, and then
	t.tween_callback(func() -> void: Sound.play(&"flood", 0.9, 0.8, 0, 2); shake(12.0, 3.4); place.hush(1.0, 2.5))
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
	if awake[&"Second"] and not busy: $Waters/Well.set_level(HIGH_WELL); $Waters/Well.life = 1.0; lotus_open = true; root_awake = true; $Waters/Well.flow = 0.0
	_settle_well()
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
	place.hush(0.0, 1.8)                                           # the water shows it in silence
	Sound.play(&"bubble", 0.35)
	get_tree().create_timer(1.6, false, true).timeout.connect(func() -> void: Sound.play(&"tree_remembers", 0.45, 1.0, 0, 2))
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

func _state() -> Dictionary: return {lotus = lotus_open, root = root_awake, first = awake[&"First"], second = awake[&"Second"], third = awake[&"Third"], fish_wall = hollow.awake}


func _restore(from: Dictionary) -> void:
	for k: StringName in awake: awake[k] = from.get(String(k).to_lower(), false)
	lotus_open = from.get("lotus", false)
	root_awake = from.get("root", false)
	hollow.awake = from.get("fish_wall", false)
	hollow.show_all()
	if lotus_open: $Afloat/Lotus.position.x = BEAM
	if awake[&"Second"]: _after_burst.call_deferred()          # left between the rising and the lesson
	_show_stones()


func hearing() -> StringName:
	if hollow.inside > 0.4: return &"inside"
	if finished or riding or guardian.awake and not guardian.gone: return &"none"
	return &"grey" if traveller.position.x > 7850.0 and traveller.position.x < 20300.0 and not awake[&"Third"] else &""
