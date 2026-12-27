# No class_name: Godot learns those only when the editor has scanned the project, and a chapter must open right after an update. Use preload.
extends Node2D
## The forest answers her. Colour returns where she moves, plants spring up behind her, and her running plays the music.
## life: one number per strip of forest, 0 faded, 1 alive; the shaders read it as a picture one pixel high.
## flow: how well she keeps moving, 0..1. Nothing is lost when it falls; it only grows quiet.

const CELLS := 1024
const BEAT := 0.232                      # seconds between two notes of her running
const SCALE := [0, 2, 4, 7, 9]           # five notes that never clash
const PLANT := 62.0                      # px between plants

var world: Chapter
var flow := 0.0
var paints := true                       # this chapter returns its colour to her
var life := PackedFloat32Array()
var around := 1.0                        # how alive the picture is where the camera looks
var _bytes := PackedByteArray()
var _map: Image
var _tex: ImageTexture
var _from := 0.0
var _cell := 1.0
var _shown := 0.0                        # 0: the shaders ignore it all
var _waves: Array[Dictionary] = []
var _plants: Array[Dictionary] = []      # x, node or null, up
var _idle := 0.0
var _aloft := 0.0
var _beat := 0.0
var _count := 0
var _note := 5
var _kind := 0
var _due := 0                            # plants that came up and have not yet sounded
var _petals: CPUParticles2D
var _birds: Array[Sprite2D] = []
var _speeds: Array[Vector2] = []
var _wind: Material
var _was_full := false


func setup(chapter: Chapter, colour: bool) -> void:
	world = chapter
	paints = colour
	name = "Bloom"
	_from = world.middle - world.width * 0.5 - 600.0
	_cell = (world.width + 1200.0) / CELLS
	life.resize(CELLS)
	life.fill(0.0 if paints else 1.0)
	_bytes.resize(CELLS)
	_map = Image.create_empty(CELLS, 1, false, Image.FORMAT_R8)
	_tex = ImageTexture.create_from_image(_map)
	RenderingServer.global_shader_parameter_set(&"life_map", _tex)
	var paint := ShaderMaterial.new()
	paint.shader = load("res://shaders/depth.gdshader")
	paint.set_shader_parameter(&"wind", 7.0)
	paint.set_shader_parameter(&"bend", 34.0)
	_wind = paint
	var x := _from + 700.0
	while x < _from + world.width + 500.0:
		x += PLANT * randf_range(0.7, 1.3)
		var y := world.on_land(x)
		if y == 1000.0 or absf(world.on_land(x - 34.0) - y) > 24.0 or absf(world.on_land(x + 34.0) - y) > 24.0: continue
		_plants.append({x = x, y = y, node = null, up = false})
	_petals = CPUParticles2D.new()
	_petals.texture = load("res://assets/environment/golden/petal.webp")
	_petals.local_coords = false
	_petals.amount = 26
	_petals.lifetime = 1.7
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_petals.emission_sphere_radius = 34.0
	_petals.gravity = Vector2(0, 26)
	_petals.spread = 180.0
	_petals.initial_velocity_max = 60.0
	_petals.orbit_velocity_min = 0.05
	_petals.orbit_velocity_max = 0.22
	_petals.angle_max = 360.0
	_petals.angular_velocity_max = 160.0
	_petals.scale_amount_min = 0.10
	_petals.scale_amount_max = 0.26
	_petals.emitting = false
	world.add_child(_petals)
	world.move_child(_petals, world.traveller.get_index())
	for i in 6:
		var b := Sprite2D.new()
		b.texture = load("res://assets/environment/chapter1/birds.webp")
		b.hframes = 4
		b.scale = Vector2.ONE * randf_range(0.42, 0.62)
		b.modulate.a = 0.0
		world.add_child(b)
		world.move_child(b, world.traveller.get_index())
		_birds.append(b)
		_speeds.append(Vector2.ZERO)
	var she := world.traveller
	she.landed.connect(func(impact: float) -> void: add(0.05 if _aloft > 0.35 else 0.0); wave(she.position.x, 240.0 + impact * 0.35, 1100.0); _aloft = 0.0)
	she.leapt.connect(func() -> void: add(0.05))
	she.dashed.connect(func() -> void: add(0.05))
	she.hurt_by.connect(func(_f: Vector2) -> void: flow *= 0.35)
	_send()


func _exit_tree() -> void: RenderingServer.global_shader_parameter_set(&"life_span", Vector3(0, 1, 0))


## Everything up to x is already alive: a journey taken up again.
func alive_to(x: float) -> void:
	for i in CELLS: if _from + i * _cell < x: life[i] = 1.0
	for p in _plants: if p.x < x - 60.0: _rise(p, true)
	_shown = 1.0


func add(how_much: float) -> void: flow = clampf(flow + how_much, 0.0, 1.0)


## Colour running outward from a place.
func wave(x: float, reach: float, speed := 900.0) -> void:
	if paints: _waves.append({x = x, r = 0.0, reach = reach, speed = speed})


## The fading takes back what lies behind it.
func drain(x: float, delta: float) -> void:
	for i in range(0, clampi(int((x - _from) / _cell), 0, CELLS)): life[i] = move_toward(life[i], 0.0, delta * 2.2) if _from + i * _cell > x - 1500.0 else life[i]


func fallen() -> void: flow = 0.0


func _process(delta: float) -> void:
	var she := world.traveller
	var quiet: bool = world.get("director") != null
	_shown = 0.0 if quiet else minf(1.0, _shown + delta * 0.45)
	if quiet: return _send()
	# ---- flow
	var speed := she.velocity.length()
	var moving := speed > 150.0 and not world.busy
	_idle = 0.0 if moving else _idle + delta
	_aloft = _aloft + delta if not she.is_on_floor() and not she.climbing else _aloft
	if moving: add(delta * (0.030 if she.is_on_floor() else 0.055))
	elif _idle > 1.1 and not world.busy: flow = maxf(0.0, flow - delta * 0.22)
	she.lightness = 1.0 + 0.08 * flow
	if flow >= 1.0 and not _was_full: _full()
	_was_full = flow > 0.8 if _was_full else flow >= 1.0
	# ---- colour
	if paints:
		_reach(she.position.x, 130.0 + 210.0 * flow, delta * 3.0)
		for w in _waves:
			w.r += w.speed * delta
			_reach(w.x, minf(w.r, w.reach), delta * 7.0)
		_waves = _waves.filter(func(w: Dictionary) -> bool: return w.r < w.reach + 200.0)
	for p in _plants:
		if absf(p.x - she.position.x) > 1900.0: continue
		var here: float = life[clampi(int((p.x - _from) / _cell), 0, CELLS - 1)]
		if not paints: here = 1.0 if p.up or absf(p.x - she.position.x) < 60.0 + 230.0 * maxf(0.0, flow - 0.25) and flow > 0.25 and not she.swimming else 0.0
		if here > 0.55 and not p.up: _rise(p)
		elif here < 0.2 and p.up: _sink(p)
	var i := clampi(int((world.camera.position.x - _from) / _cell), 6, CELLS - 7)
	around = lerpf(around, (life[i - 6] + life[i] + life[i + 6]) / 3.0, 1.0 - exp(-2.0 * delta))
	_send()
	_play(delta, moving)
	_escort(delta)


func _reach(x: float, r: float, step: float) -> void:
	var a := clampi(int((x - r - _from) / _cell), 0, CELLS - 1)
	var b := clampi(int((x + r - _from) / _cell), 0, CELLS - 1)
	for i in range(a, b + 1): life[i] = minf(1.0, maxf(life[i], minf(life[i] + step, smoothstep(0.0, 0.45, 1.0 - absf(_from + i * _cell - x) / r))))


func _send() -> void:
	if paints:
		for i in CELLS: _bytes[i] = int(life[i] * 255.0)
		_map.set_data(CELLS, 1, false, Image.FORMAT_R8, _bytes)
		_tex.update(_map)
	RenderingServer.global_shader_parameter_set(&"life_span", Vector3(_from, _cell * CELLS, _shown if paints else 0.0))


## The air pales where the forest is pale.
func tone(m: Dictionary) -> Dictionary:
	var k := (1.0 - around) * _shown * 0.62
	if not paints or k < 0.01: return m
	var out := m.duplicate()
	for c: String in ["near", "away"]:
		var g: float = (m[c] as Color).get_luminance()
		out[c] = (m[c] as Color).lerp(Color(g * 0.90, g * 0.94, g * 0.96), k)
	return out


# ------------------------------------------------------------------ plants

func _rise(p: Dictionary, at_once := false) -> void:
	p.up = true
	if p.node == null:
		var s := Sprite2D.new()
		s.texture = load("res://assets/environment/bloom/sprouts.webp")
		s.hframes = 8
		_kind = (_kind + randi_range(1, 6)) % 7          # never the same twice running
		s.frame = _kind
		s.centered = false
		s.offset = Vector2(-90, -234)
		s.position = Vector2(p.x, p.y + 5.0)
		s.flip_h = randf() < 0.5
		s.material = _wind
		s.set_meta(&"size", randf_range(0.36, 0.72))
		add_child(s)
		p.node = s
	var n := p.node as Sprite2D
	var size: float = n.get_meta(&"size")
	if at_once: n.scale = Vector2.ONE * size; return
	_due += 1
	n.scale = Vector2(size * 0.4, 0.0)
	n.rotation = randf_range(-0.5, 0.5)
	var t := n.create_tween().set_parallel()
	t.tween_property(n, ^"scale", Vector2.ONE * size, 0.95).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_property(n, ^"rotation", randf_range(-0.06, 0.06), 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _sink(p: Dictionary) -> void:
	p.up = false
	if p.node == null: return
	(p.node as Sprite2D).create_tween().tween_property(p.node, ^"scale", Vector2(0.1, 0.0), 0.4).set_ease(Tween.EASE_IN)


# ------------------------------------------------------------------ music

## A melody that walks up and down five notes for as long as she keeps moving. The better she flows, the more voices join.
func _play(delta: float, moving: bool) -> void:
	_beat += delta
	if _beat < BEAT: return
	_beat = fmod(_beat, BEAT)
	_count += 1
	if world.busy or (not moving and _due == 0) or (moving and flow < 0.08 and _due == 0): _due = 0; return
	var loud := 0.16 + 0.20 * flow
	if _due > 0 or _count % 2 == 0 or (flow > 0.55 and randf() < 0.6):
		_note = clampi(_note + [-2, -1, 1, 1, 2, -1][randi() % 6], 1, 13)
		Sound.play(&"note", loud, pitch(_note))
		if flow > 0.45 and _count % 4 == 0: Sound.play(&"note", loud * 0.7, pitch(_note + 2))
	if flow > 0.30 and _count % 8 == 0: Sound.play(&"low", 0.30 * flow + 0.08, pitch([5, 3, 4, 2][(_count / 8) % 4]))
	if flow > 0.62 and _count % 4 == 0: Sound.play(&"skin", 0.30 * flow, 1.0 if _count % 8 == 0 else 1.32)
	if flow > 0.80 and _count % 2 == 1: Sound.play(&"skin", 0.10, 2.1)
	_due = 0


static func pitch(step: int) -> float: return pow(2.0, (SCALE[posmod(step, 5)] + 12.0 * floorf(step / 5.0) - 12.0) / 12.0)


## Once, when it is all there: the forest breathes in.
func _full() -> void:
	Sound.play(&"sing", 0.7)
	wave(world.traveller.position.x, 1500.0, 1500.0)
	world.let_go(world.traveller.position + Vector2(0, -110), 5)


# ------------------------------------------------------------------ company

func _escort(delta: float) -> void:
	var she := world.traveller
	_petals.position = she.position + Vector2(0, -90)
	_petals.emitting = flow > 0.30 and not she.swimming
	_petals.modulate.a = smoothstep(0.30, 0.8, flow)
	var here := flow > 0.72 and not she.swimming and not world.busy
	for i in _birds.size():
		var b := _birds[i]
		if here and b.modulate.a <= 0.0: b.position = she.position + Vector2(-she.facing * randf_range(700, 1000), randf_range(-640, -300))
		b.modulate.a = move_toward(b.modulate.a, 1.0 if here else 0.0, delta * (1.2 if here else 0.7))
		if b.modulate.a <= 0.0: continue
		var t := Time.get_ticks_msec() * 0.001 + i * 1.7
		var goal := she.position + Vector2(she.facing * (90.0 - 95.0 * i) + 60.0 * sin(t * 0.9), -285.0 - 46.0 * (i % 3) + 42.0 * sin(t * 1.6)) if here else b.position + Vector2(900.0 * she.facing, -700.0)
		_speeds[i] = _speeds[i].lerp((goal - b.position) * 2.6, 1.0 - exp(-3.2 * delta)).limit_length(1100.0)
		b.position += _speeds[i] * delta
		if absf(_speeds[i].x) > 40.0: b.flip_h = _speeds[i].x < 0.0
		b.rotation = clampf(_speeds[i].y * 0.0009, -0.4, 0.4) * (-1.0 if b.flip_h else 1.0)
		b.frame = [1, 2, 3, 2][int(t * 13.0) % 4]
