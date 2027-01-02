extends Chapter
## Chapter 4: The Spirit Woods. Night. Here a thing is only there while light touches it.
## She carries fireflies, walks with the moonlight, turns moonflowers, sends her light ahead, and at last runs across the sky.
## Then she lets the light go, and Baghdev is there (baghdev.gd).

const DUSK := {near = Color("c07a66"), away = Color("1e2a42"), shade = Color(0.86, 0.84, 0.92), sun = Vector2(0.70, 0.46), zoom = 0.86, lift = 0.0}
const NIGHT := {near = Color("6f90b8"), away = Color("0c1930"), shade = Color(0.94, 0.98, 1.10), sun = Vector2(0.62, 0.16), zoom = 0.78, lift = 20.0}
const HOLLOW := {near = Color("618ca8"), away = Color("0a1828"), shade = Color(0.92, 1.0, 1.10), sun = Vector2(0.46, 0.10), zoom = 0.72, lift = 90.0}
const SKY := {near = Color("40598f"), away = Color("060c22"), shade = Color(1.10, 1.08, 1.16), sun = Vector2(0.72, 0.30), zoom = 0.66, lift = 30.0}
const END := {near = Color("8098b8"), away = Color("101e32"), shade = Color(0.98, 1.0, 1.08), sun = Vector2(0.56, 0.22), zoom = 0.76, lift = 30.0}
const FIRST := {near = Color("d8b48c"), away = Color("2a3c50"), shade = Color(0.96, 0.94, 0.96), sun = Vector2(0.78, 0.44), zoom = 0.76, lift = 20.0}
const WAY: Array = [[700, DUSK], [2700, NIGHT], [9400, NIGHT], [10300, HOLLOW], [12700, HOLLOW], [13400, NIGHT], [15000, NIGHT], [15900, SKY], [20600, SKY], [21900, END], [25900, END], [27300, FIRST]]
const BUSHES := [[1240, 640], [2900, 590], [4700, 417], [6120, 520], [9900, 600], [11960, 645], [13180, 640], [14960, 600]]
const BEAMS := [[6420.0, 7540.0, 0.0], [7700.0, 8700.0, 2.0], [8860.0, 9600.0, 4.0]]       # moonlight that walks: from, to, seconds late
const BEAT := 9.0
# moonflowers: where the head is, and the ways it can look (degrees, 0 right, -90 up)
const FLOWERS := [[Vector2(10560, 520), [-150.0, -90.0, -35.0]], [Vector2(11360, -40), [-90.0, 180.0, 33.7]], [Vector2(12200, 520), [180.0, -90.0, -14.8]]]
const GATE_BUD := Vector2(12920, 330)
const FAR_BUD := Vector2(14060, 400)
const LIT := Color(1.5, 1.4, 1.2)
const ASLEEP := Color(0.34, 0.38, 0.5)
# the steps of light over the sky: left end, right end, height
const STEPS := [[15330, 15890, 590], [16110, 16530, 520], [16750, 17170, 460], [17390, 17690, 500], [18390, 18950, 480], [19160, 19580, 400], [19800, 20100, 330], [20320, 20880, 400]]
const Bough := preload("res://src/light_bough.gd")
const Shade := preload("res://src/shade.gd")

var glow := 0.0                          # how many fireflies are with her, 0..1
var turned := [0, 1, 0]
var gate_open := false
var bud_open := false                    # the bud across the gap has seen her light
var crossed := false
var _sent := {}                          # her light, out ahead: at, to, left
var _flash := 0.0                        # after a bloom
var _flash_at := Vector2.ZERO
var _sources: Array[Vector3] = []        # x, y, reach: every light there is, this frame
var _far: Array[Vector3] = []            # of those, the ones that are not her own
var _walkers: Array[ColorRect] = []
var _swarm: Array[Sprite2D] = []
var _heads: Array[Sprite2D] = []
var _rays: Array[ColorRect] = []
var _steps: Array[Dictionary] = []
var _night: ShaderMaterial
var _stars: ShaderMaterial
var _guide: Sprite2D
var _sky: Array[Sprite2D] = []
var _stone: Dictionary
var _bush_glow: Array[Sprite2D] = []
var _late := 0.0
const Baghdev := preload("res://src/baghdev.gd")
const FIRST_SEEN := 24090.0
const LAST_SEEN := 27330.0               # behind the last trees
var baghdev: Baghdev
var silent := false                      # the forest holds its breath
## The stretch where Baghdev is stays as it was: no sway, no new mist.
func untouched(x: float) -> bool: return x > 21000.0 and x < 28600.0
var met := false                         # he has turned and walked; she may follow
var _still_for := 0.0
var _seen_for := 0.0
var _busy_him := false
var _ending := 0.0


func _ready() -> void:
	key = "chapter4"
	middle = 12000.0
	width = 28200.0                                  # the layers are lined up on x 12000
	ceiling = -1300.0
	floor_line = 1500.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/chapter4/pieces.json")
	_night = ($Dark/Night as ColorRect).material
	_stars = ($Air/Stars as ColorRect).material
	_stone = add_lamp($NightStone.position + Vector2(0, -90), $NightStone.position.y, 0.0)
	for b in $Boughs.get_children(): b.set(&"world", self)
	for at: Vector2 in [Vector2(10900, 520), Vector2(11640, 480), Vector2(12480, 500), Vector2(3900, 200), Vector2(5500, 180)]:
		var s := Shade.new()
		s.position = at
		s.set(&"world", self)
		add_child(s)
		move_child(s, traveller.get_index())
	baghdev = Baghdev.new()
	add_child(baghdev)
	move_child(baghdev, $Screen.get_index())
	baghdev.position = Vector2(FIRST_SEEN, on_land(FIRST_SEEN) + 5.0)
	for x: float in [23250.0, 23900.0, 24700.0, 25350.0, 26000.0, 26600.0]:
		var s := Shade.new()
		s.position = Vector2(x, 470)
		s.set(&"world", self)
		add_child(s)
		move_child(s, traveller.get_index())
	_make_lights()
	traveller.scarf_awake = true
	traveller.glide_fall = 420.0                          # the air is still here: the scarf finds little to hold
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo"]
	traveller.bloomed.connect(func() -> void: _flash = 2.8; _flash_at = traveller.position + Vector2(0, -90))
	_set_the_place()
	begin("The Spirit Woods", "Chapter Four")
	glow = 1.0 if light_index >= 0 else 0.0


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.wild = true
	place.windy = true
	scene_air = &"air_night"
	small.moths = 4
	small.lights = func() -> Array: return [traveller.position + Vector2(0, -110)] if glow > 0.4 and not _running() else []
	place.winds_here = [func() -> Vector4: return Vector4(8020.0, camera.position.y, 1600.0, 0.55 + 0.2 * sin(_t_wind()))]
	place.surfaces = [[-900, 15150, &"moss"], [15150, 21150, &"light"], [21150, 28400, &"moss"]]
	place.zones = [
		{from = -2000.0, to = 9700.0, ease = 900.0, beds = {&"air_night": 0.52, &"night_insects": 0.55}, details = [place.OWL, place.TWIG, place.TWIG]},
		{from = 9700.0, to = 13250.0, ease = 700.0, beds = {&"air_cave": 0.45, &"night_insects": 0.24}, room = Vector2(0.20, 0.75), details = [place.DRIP]},
		{from = 13250.0, to = 15100.0, ease = 700.0, beds = {&"air_night": 0.48, &"night_insects": 0.46}, details = [place.OWL]},
		{from = 15100.0, to = 21200.0, ease = 900.0, beds = {&"air_high": 0.75}, details = []},            # high up there is only wind
		{from = 21200.0, to = 28600.0, ease = 700.0, beds = {&"air_night": 0.48, &"night_insects": 0.42}, details = [place.OWL], when = func() -> float: return 0.0 if silent or _morning > 0.0 else 1.0},
		{from = 21200.0, to = 28600.0, ease = 700.0, beds = {&"wood_air": 0.55, &"air_dawn": 0.40}, details = [place.BIRDS], when = func() -> float: return _morning}]
	place.frames = [{from = 10300.0, to = 12800.0, ease = 800.0, zoom = 0.95}]
	place.arrivals = [{at = 9750.0, zoom = 0.88, seconds = 5.0}, {at = 15120.0, zoom = 0.86, seconds = 5.0}]


func _argument(arg: String) -> void:
	match arg:
		"--wise": _learn_quietly()
		"--lit": glow = 1.0
		"--run": _learn_quietly(); light_index = 5; gate_open = true; bud_open = true; _settle()


func _learn_quietly() -> void:
	if not traveller.wisdom.has(&"night"): traveller.wisdom.append(&"night")
	$NightStone/Awake.modulate.a = 1.0
	_stone.power = 0.8


# ------------------------------------------------------------------ light

func _make_lights() -> void:
	for i in 18:
		var s := spot(Vector2.ZERO, Vector2(15, 15), Color(1.5, 1.7, 0.6, 0.0))
		_swarm.append(s)
	for b: Array in BUSHES: _bush_glow.append(spot(Vector2(b[0], b[1] - 70.0), Vector2(300, 220), Color(0.9, 1.0, 0.35, 0.35)))
	for i in BEAMS.size(): _walkers.append(_shaft(Vector2(BEAMS[i][0], -700), Vector2(620, 1700), Vector2(0.62, 0.5), Vector2(0.14, 0.24), Color(0.62, 0.80, 1.0), 0.95))
	_shaft(Vector2(FLOWERS[0][0].x + 20.0, -900), Vector2(560, 1500), Vector2(0.72, 0.5), Vector2(0.10, 0.12), Color(0.66, 0.84, 1.0), 1.0)
	for i in FLOWERS.size():
		var at: Vector2 = FLOWERS[i][0]
		var stem := Sprite2D.new()
		stem.texture = load("res://assets/environment/chapter4/moonstem.webp")
		stem.centered = false
		stem.offset = Vector2(-100, -30)
		stem.position = at + Vector2(0, 0)
		stem.scale = Vector2.ONE * 0.62
		add_child(stem)
		move_child(stem, traveller.get_index())
		var h := Sprite2D.new()
		h.texture = load("res://assets/environment/chapter4/moonflower.webp")
		h.hframes = 2
		h.centered = false
		h.offset = Vector2(-130, -150)
		h.scale = Vector2.ONE * 0.60
		h.position = at
		add_child(h)
		move_child(h, traveller.get_index())
		_heads.append(h)
		var r := _shaft(at, Vector2(1000, 150), Vector2(0.5, 0.5), Vector2(0.16, 0.30), Color(0.70, 0.88, 1.0), 1.1)
		r.pivot_offset = Vector2.ZERO
		_rays.append(r)
	for i in STEPS.size():
		var st: Array = STEPS[i]
		var wide: float = st[1] - st[0]
		var k := 0 if wide < 360.0 else (1 if wide < 500.0 else 2)
		var body := StaticBody2D.new()
		body.position = Vector2((st[0] + st[1]) * 0.5, st[2])
		var c := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(wide - 16.0, 18.0)
		c.shape = box
		c.position.y = 9.0
		c.one_way_collision = true
		c.disabled = true
		body.add_child(c)
		var art := Sprite2D.new()
		art.texture = load("res://assets/environment/chapter4/step_%d.webp" % k)
		art.offset = Vector2(0, 43 - 16)
		art.material = _add
		art.modulate = Color(1.5, 1.4, 1.25, 0.0)
		body.add_child(art)
		add_child(body)
		move_child(body, traveller.get_index())
		_steps.append({body = body, shape = c, art = art, left = 9.0, up = 0.0, touched = false})
	_guide = _creature_of("deer", 0.42)
	for w: Array in [["fish", 0.95], ["bird", 0.62], ["butterfly", 0.55], ["deer", 1.0], ["bird", 0.8]]: _sky.append(_creature_of(w[0], w[1]))


func _creature_of(which: String, size: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/bloom/%s.webp" % which)
	s.material = _add
	s.scale = Vector2.ONE * size
	s.modulate = Color(1.4, 1.3, 1.2, 0.0)
	add_child(s)
	move_child(s, $Path.get_index() if size > 0.5 else traveller.get_index())
	return s


func _shaft(at: Vector2, size: Vector2, across: Vector2, half_wide: Vector2, tint: Color, strength: float) -> ColorRect:
	var r := ColorRect.new()
	r.size = size
	r.position = at - Vector2(size.x * 0.5, 0.0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sunbeam.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	m.set_shader_parameter(&"across", across)
	m.set_shader_parameter(&"half_wide", half_wide)
	m.set_shader_parameter(&"tint", tint)
	m.set_shader_parameter(&"strength", strength)
	r.material = m
	add_child(r)
	move_child(r, traveller.get_index())
	return r


## Where moonlight number i stands now.
func beam(i: int, ahead := 0.0) -> float:
	var b: Array = BEAMS[i]
	return lerpf(b[0], b[1], 0.5 - 0.5 * cos((_late + ahead - float(b[2])) / BEAT * TAU))


## How much light falls on something that reaches from a to b. 0 none.
## Where he is, the loose dark keeps away.
func guarded(at: Vector2) -> bool: return finished or _morning > 0.0 or baghdev.here and absf(at.x - baghdev.position.x) < 1500.0


func lit(a: Vector2, b: Vector2, far := false) -> float:
	var most := 0.0
	for s in _far if far else _sources:
		var p := Vector2(s.x, s.y)
		var d := p.distance_to(Vector2(clampf(p.x, a.x, b.x), a.y))
		if d < s.z: most = maxf(most, 1.0 - smoothstep(s.z * 0.86, s.z, d))
	for i in BEAMS.size():
		var x := beam(i)
		if x > a.x - 120.0 and x < b.x + 120.0 and a.x > float(BEAMS[i][0]) - 500.0 and b.x < float(BEAMS[i][1]) + 500.0: most = 1.0
	return most


## Where the wind takes her fireflies away: only the moon helps there.
func _t_wind() -> float: return Time.get_ticks_msec() * 0.0009
func _windy(x: float) -> bool: return x > 6420.0 and x < 9620.0


func _shine(delta: float) -> void:
	_late += delta
	var her := traveller.position
	var near_bush := false
	for i in BUSHES.size():
		var b := Vector2(BUSHES[i][0], BUSHES[i][1])
		_bush_glow[i].modulate.a = 0.30 + 0.10 * sin(_late * 1.7 + i)
		if absf(her.x - b.x) < 105.0 and absf(her.y - b.y) < 130.0: near_bush = true
	for i in light_index + 1: if absf(her.x - _crooks[i].node.position.x) < 120.0 and absf(her.y - _crooks[i].node.position.y) < 120.0: near_bush = true
	if silent: glow = 0.0
	elif near_bush and not _windy(her.x):
		if glow < 0.5: Sound.play(&"feather", 0.35, 1.4)
		glow = minf(1.0, glow + delta * 2.4)
	elif _windy(her.x): glow = maxf(0.0, glow - delta * 1.4)
	elif not busy and _ending <= 0.0: glow = maxf(0.0, glow - delta / 13.0)
	_flash = maxf(0.0, _flash - delta)
	_send(delta)
	_sources.clear()
	var heart := her + Vector2(0, -80)
	if glow > 0.02: _sources.append(Vector3(heart.x, heart.y, 130.0 + (300.0 * glow if _sent.is_empty() else 10.0)))
	if not _sent.is_empty(): _sources.append(Vector3(_sent.at.x, _sent.at.y, 360.0))
	if _flash > 0.0: _sources.append(Vector3(_flash_at.x, _flash_at.y, 860.0))
	for i in light_index + 1: _sources.append(Vector3(_crooks[i].node.position.x, _crooks[i].node.position.y - 100.0, 250.0))
	if bud_open: _sources.append(Vector3(FAR_BUD.x, FAR_BUD.y, 820.0))
	_far.clear()
	if not _sent.is_empty(): _far.append(Vector3(_sent.at.x, _sent.at.y, 360.0))
	if bud_open: _far.append(Vector3(FAR_BUD.x, FAR_BUD.y, 820.0))
	_mirrors()
	_draw_night(heart)
	# the fireflies themselves
	var middle_of: Vector2 = _sent.at if not _sent.is_empty() else heart
	for i in _swarm.size():
		var s := _swarm[i]
		var t := _late * (0.9 + 0.05 * i) + i * 2.4
		var goal := middle_of + Vector2(cos(t) * (40.0 + 5.0 * (i % 7)) * 1.35, sin(t * 1.3 + i) * (30.0 + 6.0 * (i % 5)) - 10.0)
		if _ending > 0.0: goal = Vector2(22300.0 + (i * 137) % 1500, 90.0 + (i * 71) % 420) + Vector2(cos(t * 0.4), sin(t * 0.5)) * 30.0
		s.position = s.position.lerp(goal, 1.0 - exp(-(3.4 - 0.08 * i if _ending <= 0.0 else 0.7) * delta))
		s.modulate.a = move_toward(s.modulate.a, 1.0 if float(i) < glow * _swarm.size() or _ending > 0.0 else 0.0, delta * 2.0) * 1.0
		s.scale = Vector2.ONE * (0.42 + 0.14 * sin(t * 5.0))


## What shines at night, besides the lamps: her own light, the glowing bushes, the moon where it comes through (light.gd).
func lights() -> Array:
	var all: Array = [[traveller.position + Vector2(0, -98), 260.0 + 330.0 * glow, Color(0.80, 0.95, 0.30) * (0.42 * glow if _sent.is_empty() else 0.06)]]
	if not _sent.is_empty(): all.append([_sent.at, 460.0, Color(0.80, 0.95, 0.30) * 0.7])
	for b: Array in BUSHES: all.append([Vector2(b[0], b[1] - 70.0), 300.0, Color(0.65, 0.80, 0.22) * 0.42])
	for i in BEAMS.size(): all.append([Vector2(beam(i), 430.0), 330.0, Color(0.36, 0.56, 1.0) * 0.45])
	if bud_open: all.append([FAR_BUD, 700.0, Color(0.95, 0.72, 0.42) * 0.5])
	return all


func _draw_night(heart: Vector2) -> void:
	var view := get_viewport_rect().size / camera.zoom
	var corner := camera.get_screen_center_position() - view * 0.5
	var out := PackedVector4Array()
	var give := func(at: Vector2, reach: float, strong: float) -> void:
		var p := (at - corner) / view
		var r := reach / view.y
		if out.size() < 16 and p.x > -r and p.x < 1.0 + r and p.y > -r and p.y < 1.0 + r: out.append(Vector4(p.x, p.y, r, strong))
	give.call(heart, 260.0 + 330.0 * (glow if _sent.is_empty() else 0.1), 0.42 + 0.50 * (glow if _sent.is_empty() else 0.0))
	if not _sent.is_empty(): give.call(_sent.at, 460.0, 0.95)
	if _flash > 0.0: give.call(_flash_at, 1100.0, minf(1.0, _flash) * 0.9)
	for i in light_index + 1: give.call(_crooks[i].node.position + Vector2(20, -110), 380.0, 0.85)
	for b: Array in BUSHES: give.call(Vector2(b[0], b[1] - 70.0), 250.0, 0.50)
	for i in BEAMS.size(): for y: float in [80.0, 420.0]: give.call(Vector2(beam(i), y), 340.0, 0.60)
	if bud_open: give.call(FAR_BUD, 760.0, 0.7)
	for i in _heads.size(): if _heads[i].frame == 1: give.call(FLOWERS[i][0], 330.0, 0.75)
	if _guide.modulate.a > 0.1: give.call(_guide.position, 560.0, 0.65)
	var n := out.size()
	while out.size() < 16: out.append(Vector4.ZERO)
	_night.set_shader_parameter(&"lights", out)
	_night.set_shader_parameter(&"count", n)
	_night.set_shader_parameter(&"power", smoothstep(200.0, 2500.0, traveller.position.x) * (0.92 - 0.34 * smoothstep(22900.0, 24200.0, traveller.position.x) - 0.24 * smoothstep(26300.0, 27400.0, traveller.position.x)))
	var open_sky := smoothstep(14900.0, 16200.0, camera.position.x) * (1.0 - smoothstep(20900.0, 22000.0, camera.position.x))
	_stars.set_shader_parameter(&"power", 0.25 * smoothstep(1500.0, 4000.0, camera.position.x) + 1.25 * open_sky)
	_stars.set_shader_parameter(&"travel", camera.position * Vector2(0.00006, 0.00004))


# ------------------------------------------------------------------ sending the light ahead

func _send(delta: float) -> void:
	if _sent.is_empty():
		if traveller.wisdom.has(&"night") and Input.is_action_just_pressed(&"bloom") and glow > 0.12 and not busy:
			var up := Input.get_axis(&"move_down", &"move_up")
			_sent = {at = traveller.position + Vector2(0, -80), to = traveller.position + Vector2(traveller.facing * (680.0 - 260.0 * absf(up)), -120.0 - 380.0 * up), left = 4.2}
			Sound.play(&"openair", 0.6, 1.3)
		return
	_sent.left -= delta
	_sent.at = (_sent.at as Vector2).lerp(_sent.to if _sent.left > 0.6 else traveller.position + Vector2(0, -80), 1.0 - exp(-3.6 * delta))
	if not bud_open and (_sent.at as Vector2).distance_to(FAR_BUD) < 250.0: _open_bud()
	if _sent.left <= 0.0: _sent = {}


func _open_bud() -> void:
	bud_open = true
	_settle()
	Sound.play_at(&"lotus", FAR_BUD, 1.0, 0.8, 0, 2200.0)
	let_go(FAR_BUD, 5)
	bloom.wave(FAR_BUD.x, 1500.0, 1100.0)
	_joy = 3.0
	_save()


# ------------------------------------------------------------------ the moonflowers

func _mirrors() -> void:
	var awake := true                                    # the moon always finds the first
	for i in FLOWERS.size():
		var at: Vector2 = FLOWERS[i][0]
		var deg: float = FLOWERS[i][1][turned[i]]
		var h := _heads[i]
		h.rotation = lerp_angle(h.rotation, deg_to_rad(deg), 0.14)
		if awake and h.frame == 0 and i > 0 and not gate_open: Sound.play_at(&"flower", at, 0.4, 0.7 + 0.2 * i)          # the light goes on from flower to flower
		h.frame = 1 if awake or gate_open else 0
		var ray := _rays[i]
		ray.visible = awake
		ray.rotation = h.rotation - PI * 0.5
		ray.position = at + Vector2(-500, 0).rotated(ray.rotation)
		if not awake: continue
		var way := Vector2.RIGHT.rotated(deg_to_rad(deg))
		for k in range(1, 7): _sources.append(Vector3(at.x + way.x * 150.0 * k, at.y + way.y * 150.0 * k, 165.0))
		var next: Vector2 = FLOWERS[i + 1][0] if i + 1 < FLOWERS.size() else GATE_BUD
		var d := next - at
		awake = absf(angle_difference(way.angle(), d.angle())) < 0.09 and d.dot(way) > 0.0 and d.length() < 1060.0
	($GateBud as Sprite2D).modulate = ($GateBud as Sprite2D).modulate.lerp(LIT if awake or gate_open else ASLEEP, 0.08)
	if awake and not gate_open and not busy: _open_gate()


func _open_gate() -> void:
	gate_open = true
	_moment(Vector2(12800, 420), 0.82)
	Sound.play(&"lotus", 1.0, 0.75, 0, 2)
	let_go(GATE_BUD, 4)
	await wait(0.7)
	Sound.play(&"gate_sink", 0.7, 1.05, 0, 2)
	shake(5.0, 2.2)
	var t := create_tween()
	t.tween_property($Path/Gate, ^"position:y", $Path/Gate.position.y + 520.0, 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	($GateBody/Shape as CollisionShape2D).set_deferred(&"disabled", true)
	_moment_over()
	_save()


## Puts everything as it should stand after loading.
func _settle() -> void:
	if gate_open and not ($GateBody/Shape as CollisionShape2D).disabled:
		$Path/Gate.position.y += 520.0
		($GateBody/Shape as CollisionShape2D).set_deferred(&"disabled", true)
		turned = [2, 2, 2]
	($FarBud as Sprite2D).modulate = LIT if bud_open else ASLEEP


# ------------------------------------------------------------------ across the sky

func _running() -> bool: return traveller.position.x > 15060.0 and traveller.position.x < 21260.0 and not crossed


## Steps of light come up before her feet and go out behind them. The deer of light runs ahead.
func _sky_road(delta: float) -> void:
	var her := traveller.position
	var on := _running()
	for i in _steps.size():
		var s := _steps[i]
		var st: Array = STEPS[i]
		if on and her.x > float(st[0]) - 760.0 and s.left > 0.0 and her.x < float(st[1]) + 500.0:
			if s.up <= 0.0: Sound.play(&"openair", 0.16, randf_range(1.2, 1.6), 0, 0); let_go(Vector2(st[0] + 60.0, st[2]), 0)
			s.up = minf(1.0, s.up + delta * 3.4)
		else: s.up = maxf(0.0, s.up - delta * 2.2)
		if traveller.is_on_floor() and her.x > float(st[0]) - 20.0 and her.x < float(st[1]) + 20.0 and absf(her.y - float(st[2])) < 14.0: s.touched = true
		if s.touched: s.left -= delta
		(s.shape as CollisionShape2D).disabled = s.up < 0.4
		(s.art as Sprite2D).modulate.a = s.up * (1.0 if s.left > 0.9 else 0.55 + 0.45 * sin(_late * 26.0))
		(s.art as Sprite2D).scale = Vector2(0.6 + 0.4 * s.up, 1.0)
	if not on and _steps[0].touched and her.x < 15200.0: _new_steps()
	# company
	var x := her.x
	var ahead := x + 560.0
	var y := 560.0
	for st: Array in STEPS: if ahead > float(st[0]) - 130.0: y = st[2]
	if x > 17200.0 and x < 18000.0: y = 520.0
	var goal := Vector2(ahead, y - 175.0 - 60.0 * absf(sin(_late * 2.6)))
	if _guide.modulate.a <= 0.01: _guide.position = goal + Vector2(-300, -200)
	_guide.position = _guide.position.lerp(goal, 1.0 - exp(-3.0 * delta))
	_guide.rotation = 0.16 * sin(_late * 2.6)
	_guide.modulate.a = move_toward(_guide.modulate.a, 0.95 if on else 0.0, delta * 1.2)
	for i in _sky.size():
		var c := _sky[i]
		var u := fposmod(0.21 * i + _late * (0.030 + 0.004 * i), 1.0)
		c.position = Vector2(camera.position.x + lerpf(-1900.0, 1900.0, u) * (1.0 if i % 2 == 0 else -1.0), camera.position.y - 330.0 + 210.0 * sin(i * 2.4 + _late * 0.2) + (560.0 if i == 0 else 0.0))
		c.flip_h = i % 2 == 1
		c.rotation = 0.10 * sin(_late * 0.7 + i)
		c.modulate.a = move_toward(c.modulate.a, 0.30 * smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.88, 1.0, u)) if on else 0.0, delta * 0.6)
	if on: bloom.flow = maxf(bloom.flow, 0.75); look_ahead = 330.0
	else: look_ahead = 170.0
	if her.x > 21260.0 and traveller.is_on_floor() and not crossed: crossed = true; _joy = 5.0; let_go(her + Vector2(0, -100), 7); _save()


func _new_steps() -> void: for s in _steps: s.left = 2.6; s.touched = false; s.up = 0.0


# ------------------------------------------------------------------ every frame

func _picture(delta: float) -> void: _shine(delta)


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_shine(delta)
	_sky_road(delta)
	every_frame(delta)
	_beds()
	finish_frame(delta)
	$Fireflies.position = camera.position + Vector2(0, 160)
	if not busy and traveller.position.x > 13140.0 and not traveller.wisdom.has(&"night"): _learn_quietly(); page.wisdom(WISDOM[&"night"])          # walked past the stone: the way ahead needs it
	if not silent and not finished and not busy and traveller.position.x > 22950.0 and traveller.is_on_floor(): _the_quiet()
	_near_him(delta)


func _beds() -> void:
	var on := _running()
	Sound.night = 1.0 - _morning
	place.wild = not silent
	place.windy = finished or traveller.position.x < 20600.0          # no gust sets out on the way to him: his scene is as it was
	if silent: place.rest = 0.0; place._stood = 0.0
	Sound.bed(&"breath", 0.6 if _windy(traveller.position.x) else (0.35 * clampf(traveller.velocity.length() / 430.0, 0.3, 1.0) if on else 0.0))


## She lets her light go, and the woods keep it. Then every sound stops, and he is there.
func _the_quiet() -> void:
	silent = true
	Sound.still_now()
	_moment(Vector2(22900, 330), 0.72)
	_look_slow = 0.6
	await wait(0.8)
	if _ending <= 0.0:
		_ending = 1.0
		Sound.play(&"memory", 0.45, 1.25)                    # and it is over before he is there
		for i in 26:
			var s := spot(Vector2(22080.0 + (i * 211) % 1720, 40.0 + (i * 97) % 500), Vector2(26, 26), Color(1.4, 1.5, 0.7, 0.0))
			s.create_tween().tween_property(s, ^"modulate:a", 0.75, 0.9)
			if i % 4 == 0: let_go(s.position, 1)
			bloom.wave(s.position.x, 500.0, 500.0)
			await wait(0.17)
		await wait(5.4)
	baghdev.facing = -1.0
	baghdev.here = true
	await wait(1.6)                                      # nothing moves, nothing sounds
	focus = Vector2(23620, 395)
	focus_zoom = 0.86
	await wait(3.8)
	_look_slow = 1.5
	_still_for = 0.0
	_seen_for = 0.0
	_moment_over()


## What passes between them. Nothing is said, and no key does anything to him.
func _near_him(delta: float) -> void:
	traveller.peaceful = silent
	calm_eye = silent                                   # near him nothing is changed: the picture is his
	if not silent or finished or busy: return
	var her := traveller.position
	var gap := baghdev.position.x - her.x
	var speed := traveller.velocity.length()
	_still_for = _still_for + delta if speed < 16.0 else 0.0
	_seen_for += delta
	look_ahead = 300.0
	if her.x > 27640.0 and met: _first_light(); return
	_frame_both(delta, gap)
	if baghdev.position.x > LAST_SEEN:                      # behind the last trees, and not beyond them
		baghdev.here = false
		baghdev.walking = false
		return
	if baghdev.here:
		var rushed := gap < 500.0 or (not met and gap < 1500.0 and speed > 200.0)
		if rushed: _gone(); return
		baghdev.pace = lerpf(baghdev.pace, Baghdev.PACE * lerpf(1.16, 0.66, smoothstep(640.0, 1050.0, gap)), 1.0 - exp(-1.2 * delta))          # slower while she is far: he lets her follow
		if _busy_him: return
		if not met:
			if _still_for > 3.2: _he_turns()
		elif baghdev.walking and gap > 1520.0: baghdev.walking = false; baghdev.look(&"listening", 1.6)          # he waits; he does not look round for her
		elif not baghdev.walking and gap < 1180.0: baghdev.walking = true
	elif _still_for > 2.2 and not _busy_him: _there_again()


## Both of them in the picture, with the dark between. When he looks at her, the picture comes nearer to him.
func _frame_both(delta: float, gap: float) -> void:
	_look_slow = 1.1
	var her := traveller.position.x
	if not baghdev.here and _since_gone > 1.4:
		focus = Vector2.INF
		return
	_since_gone = 0.0 if baghdev.here else _since_gone + delta
	var mid := her + clampf(gap, 300.0, 1500.0) * (0.66 if _busy_him else 0.54)
	focus = Vector2(mid, on_land(clampf(mid, 21300.0, 28000.0)) - 235.0)
	var wide := 0.98 if _busy_him else clampf(1450.0 / (absf(gap) + 900.0), 0.60, 0.90)
	focus_zoom = lerpf(focus_zoom, wide, 1.0 - exp(-0.8 * delta))


var _since_gone := 0.0


func _gone() -> void:
	_since_gone = 0.0
	baghdev.here = false
	baghdev.walking = false
	_still_for = 0.0


func _there_again() -> void:
	baghdev.position.x = clampf(maxf(baghdev.position.x, traveller.position.x + 900.0), FIRST_SEEN, LAST_SEEN - 420.0)
	baghdev.position.y = on_land(baghdev.position.x) + 5.0
	if traveller.position.x + 560.0 > baghdev.position.x: baghdev.position.x = traveller.position.x + 620.0
	baghdev.facing = 1.0 if met else -1.0
	baghdev.look(&"calm", 0.5)
	baghdev.here = true


## A long look, eyes closing once, slowly. Then he turns, and goes.
func _he_turns() -> void:
	_busy_him = true
	baghdev.look(&"watchful", 1.5)
	await wait(1.5)
	if not baghdev.here: _busy_him = false; return
	baghdev.look(&"gentle", 0.9)
	await wait(0.7)
	baghdev.look(&"blink", 1.1)
	await wait(0.9)
	baghdev.look(&"calm", 1.2)
	await wait(1.1)
	if not baghdev.here: _busy_him = false; return
	await baghdev.turn(1.0)
	_busy_him = false
	if not baghdev.here: return
	met = true
	baghdev.walking = true


## Past the last trees: he is not there. One bird, and then the morning.
func _first_light() -> void:
	finished = true
	_moment(Vector2(27760, 330), 0.74)
	_look_slow = 0.7
	await wait(1.6)
	Sound.play(&"feather", 0.4)
	await wait(1.4)
	silent = false
	_morning = 1.0
	bloom.wave(27700.0, 1500.0, 420.0)
	await wait(4.2)
	_look_slow = 1.5
	_the_end("The Spirit Woods", "End of Chapter Four", "chapter5")


var _morning := 0.0


# ------------------------------------------------------------------ touching

## The deer of light on the road across the sky. When Baghdev is near there is no music at all: that is his scene's rule.
func _company() -> float: return -1.0 if silent else maxf(super(), _guide.modulate.a)


func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	if not traveller.wisdom.has(&"night") and near($NightStone.position): return &"night"
	if not gate_open:
		for i in FLOWERS.size(): if _heads[i].frame == 1 and near(FLOWERS[i][0] + Vector2(0, 120), 100.0, 90.0): return StringName("flower%d" % i)
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {}
	if not traveller.wisdom.has(&"night") and not guarded($NightStone.position): out[&"night"] = [$NightStone/Asleep]
	if not gate_open: for i in FLOWERS.size(): if _heads[i].frame == 1 and not guarded(FLOWERS[i][0]): out[StringName("flower%d" % i)] = [_heads[i]]
	return out


func _touch(what: StringName) -> void:
	if what == &"night":
		_moment(traveller.position + Vector2(20, -150), 1.10)
		var t := create_tween()
		t.tween_property($NightStone/Awake, ^"modulate:a", 1.0, 0.9)
		t.parallel().tween_method(func(v: float) -> void: _stone.power = v, 0.0, 0.8, 0.9)
		await t.finished
		await learn(&"night")
		glow = 1.0
		_moment_over()
	elif String(what).begins_with("flower"):
		var i := String(what).trim_prefix("flower").to_int()
		turned[i] = (turned[i] + 1) % 3
		Sound.play(&"lotus", 0.75, 1.25)


func _own_hint() -> StringName:
	var x := traveller.position.x
	if x > 1050.0 and x < 1500.0: return &"fireflies"
	if x > 1500.0 and x < 1800.0: return &"lit"
	if x > 6300.0 and x < 6420.0: return &"moon"
	if x > 13160.0 and x < 13400.0 and not bud_open: return &"send"
	if x > 15000.0 and x < 15180.0: return &"follow_deer"
	if silent and not finished and _seen_for > 7.0 and ((not met and not _busy_him) or not baghdev.here) and _still_for < 1.0 and baghdev.position.x < LAST_SEEN: return &"still"
	return &""


func _own_feeling() -> StringName:
	if silent: return &"wonder"
	if _running() or _ending > 0.0: return &"wonder" if absf(traveller.velocity.x) < 60.0 else &"joyful"
	if glow < 0.12 and not _windy(traveller.position.x) and traveller.position.x > 1800.0: return &"afraid"
	return &""


const DOOR := 5                          # the light before the sky road: here her fireflies slip away between the trees, and she goes after them


## Once, in a real journey: the Night Garden lies here (garden.gd). It brings her back to this light.
func _woke(light: int) -> void:
	if light == DOOR and _saves and not Journey.read("garden").get("finished", false): _after_them()


func _after_them() -> void:
	_moment(traveller.position + Vector2(120, -190), 0.95)
	await wait(0.9)
	Sound.play(&"openair", 0.5, 1.2)
	Sound.answer(0.4)
	_sent = {at = traveller.position + Vector2(0, -80), to = traveller.position + Vector2(420, -420), left = 9.0}
	traveller.puppet.interest = traveller.position + Vector2(420, -420)
	await wait(1.8)
	_save()
	await page.fade(1.0, 1.4)
	Journey.go("garden", true)


func _lost() -> bool: return traveller.position.y > 1050.0


func _calm_down() -> void:
	glow = 1.0
	_sent = {}
	_flash = 0.0
	_new_steps()
	silent = false
	focus = Vector2.INF
	met = false
	_busy_him = false
	baghdev.here = false
	baghdev.walking = false
	baghdev.position.x = FIRST_SEEN


func _state() -> Dictionary: return {gate = gate_open, bud = bud_open, crossed = crossed}


func _restore(from: Dictionary) -> void:
	gate_open = from.get("gate", false)
	bud_open = from.get("bud", false)
	crossed = from.get("crossed", false)
	if traveller.wisdom.has(&"night"): _learn_quietly()
	_settle()


func hearing() -> StringName:
	if silent or _running(): return &"none"
	return &"dawn" if _morning > 0.4 else (&"none" if finished else &"night")
