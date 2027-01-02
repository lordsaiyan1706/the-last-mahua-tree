extends Chapter
## The Hidden Sky, between The Ridge of Winds and Chapter 4 (0.90). The highest place is behind her; now she lets herself fall, four rooms down, under everything that grows.
## It is dark there. Fireflies come into her basket, and then she is the light: caps open where she comes, and roots that are afraid of it close.
## The one rule: what you carry opens some things and shuts others. Three thoughts: bring the light; leave the light behind; and it matters where you leave it.
## At the very bottom there is only her and what is in the basket. She opens her hands.

const NIGHT := {near = Color("7c8fc8"), away = Color("121a38"), shade = Color(0.70, 0.76, 0.98), sun = Vector2(0.70, 0.22), zoom = 0.84, lift = 10.0}
const EARTH := {near = Color("a98a78"), away = Color("0c0b14"), shade = Color(0.92, 0.86, 0.86), sun = Vector2(0.5, 0.2), zoom = 0.80, lift = 20.0}
const HALL := {near = Color("a48c6a"), away = Color("070a16"), shade = Color(0.90, 0.88, 0.92), sun = Vector2(0.5, 0.4), zoom = 0.44, lift = 0.0}
const REACH := 520.0                     # so far the light of a swarm opens and shuts
const ROOT := Vector2(2500, 13480)       # the place under the root
const FLOOR := 13600.0
var carries := ""                        # the swarm in her basket
var left_in := {}                        # bell -> swarm
var awake := 0.0                         # how far the hall is awake
var opened_hands := false
var _caps: Array[Dictionary] = []
var _bells: Dictionary = {}
var _shy: Array[Dictionary] = []
var _swarm := {}                         # name -> {node, dots, home}
var _night: ShaderMaterial
var _jar: Sprite2D
var _lit := 0.0
var _seen := {}
var _up := 0.0
var _v := Vector2.ZERO
var _rising := false
var _rings: Array[Vector4] = [Vector4(0, 9, 0, 0), Vector4(0, 9, 0, 0), Vector4(0, 9, 0, 0), Vector4(0, 9, 0, 0)]
var _ring_at := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _wades := 0.0
var _hall := 0.0


func _ready() -> void:
	key = "deep"
	middle = 2600.0
	width = 5200.0
	floor_line = 14300.0
	moods = [NIGHT.duplicate()]
	moods[0].x = 0.0
	read_land("res://assets/environment/deep/pieces.json")
	traveller.scarf_awake = true
	traveller.peaceful = true
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo"]
	_night = ($Dark/Night as ColorRect).material
	_night.set_shader_parameter(&"night", Vector3(0.10, 0.12, 0.20))
	_set_the_place()
	_jar = spot(Vector2.ZERO, Vector2(980, 980), Color(1.0, 0.68, 0.26, 0.0))
	for c: Node2D in $Path/Caps.get_children(): _caps.append({node = c, at = c.position + Vector2(0, -20), open = 0.0, on = false})
	for b: Node2D in $Path/Bells.get_children(): _bells[String(b.name)] = {node = b, at = b.position + Vector2(108, -212), lit = 0.0, lamp = spot(b.position + Vector2(108, -212), Vector2(560, 560), Color(1.0, 0.66, 0.26, 0.0))}
	for s: Node2D in $Path/Shy.get_children(): _shy.append({node = s, at = s.position + Vector2(0, 350), shut = 0.0, on = false})
	for w: Node2D in $Path/Swarms.get_children(): _swarm[String(w.name)] = {node = w, home = w.position, dots = _dots(w), lamp = spot(w.position, Vector2(420, 420), Color(1.0, 0.70, 0.30, 0.34))}
	var lake := ShaderMaterial.new()
	lake.shader = load("res://shaders/still_water.gdshader")
	($Lake as ColorRect).material = lake
	traveller.landed.connect(func(impact: float) -> void: if traveller.position.y > FLOOR - 30.0: _ring(1.0 + impact / 900.0); Sound.play(&"splash", clampf(impact / 1500.0, 0.15, 0.6), 1.15))
	begin("The Hidden Sky", "What is under the forest?")
	for b: String in left_in: _bells[b].lit = 1.0


func _cinematic() -> Node: return null


func _set_the_place() -> void:
	place.spare = true
	scene_air = &"air_night"
	place.surfaces = [[-3300, 8300, &"moss"]]
	var above := func() -> float: return 1.0 - _under()
	var below := func() -> float: return _under() * (1.0 - _hall)
	var hall := func() -> float: return _hall
	place.zones = [
		{from = -4000.0, to = 9000.0, ease = 100.0, beds = {&"air_night": 0.55, &"night_insects": 0.4}, details = [place.OWL, place.TWIG], when = above},
		{from = -4000.0, to = 9000.0, ease = 100.0, beds = {&"air_cave": 0.60}, details = [], when = below},
		{from = -4000.0, to = 9000.0, ease = 100.0, beds = {&"air_cave": 0.30, &"air_chasm": 0.34}, details = [], when = hall},
		{from = -4000.0, to = 9000.0, ease = 100.0, beds = {}, room = func() -> Vector2: return Vector2(0.45 * _under() + 0.35 * _hall, lerpf(0.6, 0.9, _hall)), details = []}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--light": carries = arg.get_slice("=", 1)


func _state() -> Dictionary: return {carries = carries, bells = left_in, hands = opened_hands, seen = _seen.keys()}
func _restore(from: Dictionary) -> void:
	carries = from.get("carries", "")
	for b: String in from.get("bells", {}): left_in[b] = from.bells[b]
	for k: String in from.get("seen", []): _seen[StringName(k)] = true


func _under() -> float: return smoothstep(900.0, 1700.0, traveller.position.y)


func mood(_x: float) -> Dictionary:
	var m: Dictionary = NIGHT.duplicate()
	var u := _under()
	for k: String in EARTH: m[k] = lerp(lerp(m[k], EARTH[k], u), HALL[k], _hall)
	if _rising: m.zoom = 0.50
	m.x = 0.0
	return m


func _lost() -> bool: return false          ## Nobody is lost here: every way down ends on soft earth


# ------------------------------------------------------------------ light

func _dots(w: Node2D) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.material = _add
	p.amount = 26
	p.lifetime = 2.4
	p.preprocess = 2.4
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 62.0
	p.gravity = Vector2.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 52.0
	p.orbit_velocity_min = 0.10
	p.orbit_velocity_max = 0.34
	p.scale_amount_min = 0.10
	p.scale_amount_max = 0.26
	p.color = Color(1.0, 0.76, 0.34)
	p.color_ramp = (get_node(^"Pollen") as CPUParticles2D).color_ramp
	w.add_child(p)
	w.z_index = 1
	return p


## Where there is light now.
func _lights() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if carries != "": out.append(traveller.position + Vector2(0, -95))
	for b: String in left_in: out.append(_bells[b].at)
	for w: String in _swarm: if w != carries and not w in left_in.values(): out.append(_swarm[w].home)
	return out


func _bright(at: Vector2, tall := 0.0) -> bool:
	for l in _lights(): if Vector2(l.x - at.x, maxf(0.0, absf(l.y - at.y) - tall)).length() < REACH: return true
	return opened_hands


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	_hall = smoothstep(9900.0, 10700.0, traveller.position.y)
	edge.much = 1.0 - _under()
	_swarms(delta)
	_answers(delta)
	_water(delta)
	_draw_night()
	_first_times()
	finish_frame(delta)


func _picture(_delta: float) -> void: _draw_night()


func _swarms(delta: float) -> void:
	var heart := traveller.position + Vector2(-16.0 * traveller.facing, -128)
	for w: String in _swarm:
		var s: Dictionary = _swarm[w]
		var goal: Vector2 = s.home + Vector2(18.0 * sin(Time.get_ticks_msec() * 0.0007), 14.0 * sin(Time.get_ticks_msec() * 0.0011))
		if w == carries: goal = heart
		for b: String in left_in: if left_in[b] == w: goal = _bells[b].at
		if opened_hands and w == carries: goal = s.node.position          # they have gone up (_open)
		s.node.position = s.node.position.lerp(goal, 1.0 - exp(-(7.0 if w == carries else 3.2) * delta))
		s.dots.emission_sphere_radius = move_toward(s.dots.emission_sphere_radius, 62.0 if goal == s.home or w != carries and not w in left_in.values() else 24.0, 60.0 * delta)
		s.lamp.position = s.node.position
		s.lamp.modulate.a = 0.34 * (0.9 + 0.1 * sin(Time.get_ticks_msec() * 0.004))
		if carries == "" and not busy and not opened_hands and not w in left_in.values() and heart.distance_to(s.home) < 230.0: _join(w)
	_lit = move_toward(_lit, 1.0 if carries != "" and not opened_hands else 0.0, delta * 1.6)
	_jar.position = heart
	_jar.modulate.a = 0.17 * _lit * (0.94 + 0.06 * sin(Time.get_ticks_msec() * 0.005))


func _join(w: String) -> void:
	carries = w
	Sound.play(&"swarm", 0.5, randf_range(0.96, 1.04))
	_joy = 2.0
	traveller.puppet._bob += 1.0
	_save()


## Caps open, roots close, bells glow: each in its own time, never at once.
func _answers(delta: float) -> void:
	for c in _caps:
		var on := _bright(c.at)
		if on != c.on and absf(c.at.x - traveller.position.x) < 1500.0 and absf(c.at.y - traveller.position.y) < 1000.0: Sound.play_at(&"cap_open" if on else &"cap_shut", c.at, 0.40, randf_range(0.90, 1.12), 0, 1500.0)
		c.on = on
		c.open = move_toward(c.open, 1.0 if on else 0.0, delta * (2.3 if on else 0.9))          # quickly open, slowly shut: one can still get off it
		var v: float = c.open
		var wide := v + 0.16 * sin(v * PI) * (1.0 if on else 0.4)
		var open := c.node.get_node(^"Open") as Sprite2D
		open.modulate.a = smoothstep(0.10, 0.45, v)
		open.scale = Vector2(lerpf(0.30, 1.0, wide), lerpf(1.08, 1.0, v))
		(c.node.get_node(^"Shut") as Sprite2D).modulate.a = 1.0 - smoothstep(0.25, 0.6, v)
		(c.node.get_node(^"Body/Shape") as CollisionShape2D).disabled = v < 0.45
	for s in _shy:
		var on := _bright(s.at, 300.0)
		if on != s.on and absf(s.at.x - traveller.position.x) < 1700.0 and absf(s.at.y - traveller.position.y) < 900.0: Sound.play_at(&"shy_shut" if on else &"shy_open", s.at, 0.62, randf_range(0.94, 1.06), 0, 1700.0)
		s.on = on
		if on and absf(traveller.position.x - s.at.x) < 135.0 and traveller.position.y > s.at.y - 400.0 and traveller.position.y < s.at.y + 400.0: on = false          # never upon her
		s.shut = move_toward(s.shut, 1.0 if on else 0.0, delta * 1.5)
		(s.node.get_node(^"Shut") as Sprite2D).modulate.a = smoothstep(0.15, 0.8, s.shut)
		(s.node.get_node(^"Shut") as Sprite2D).scale.x = lerpf(0.30, 0.62, s.shut)
		(s.node.get_node(^"Open") as Sprite2D).modulate.a = 1.0 - smoothstep(0.5, 1.0, s.shut)
		(s.node.get_node(^"Body/Shape") as CollisionShape2D).disabled = s.shut < 0.35
	for b: String in _bells:
		var e: Dictionary = _bells[b]
		e.lit = move_toward(e.lit, 1.0 if left_in.has(b) else 0.0, delta * 1.4)
		(e.node.get_node(^"Lit") as Sprite2D).modulate.a = e.lit
		e.lamp.modulate.a = 0.40 * e.lit * (0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.0031 + e.at.x))


func _draw_night() -> void:
	var out: Array[Vector4] = []
	var view := get_viewport().get_canvas_transform()
	var size := get_viewport_rect().size
	var add := func(at: Vector2, reach: float, power: float) -> void:
		if out.size() >= 16 or power <= 0.01: return
		var p := view * at / size
		if p.x > -0.6 and p.x < 1.6 and p.y > -1.0 and p.y < 2.0: out.append(Vector4(p.x, p.y, reach * view.get_scale().y / size.y, power))
	add.call(traveller.position + Vector2(0, -100), lerpf(330.0, 760.0, _lit), lerpf(0.55, 1.0, _lit))
	for b: String in _bells: add.call(_bells[b].at, 680.0, _bells[b].lit)
	for w: String in _swarm: if w != carries: add.call(_swarm[w].node.position, 470.0, 0.85)
	for c: Dictionary in _crooks: add.call(c.node.position + Vector2(31, -134), 420.0, 0.9 * float(c.lamp.power))
	if awake > 0.0: add.call(Vector2(2500, 11900), 5200.0 * awake, 0.9 * smoothstep(0.0, 0.3, awake))
	add.call(Vector2(2500, 1000), 1500.0, 0.8 * (1.0 - smoothstep(1500.0, 3000.0, camera.position.y)))          # the night above looks in
	var n := out.size()
	while out.size() < 16: out.append(Vector4.ZERO)
	_night.set_shader_parameter(&"lights", out)
	_night.set_shader_parameter(&"count", n)
	_night.set_shader_parameter(&"power", lerpf(0.55, 0.97, smoothstep(900.0, 2600.0, camera.position.y)) * (1.0 - 0.72 * awake))
	($Path/Worms as CanvasItem).visible = _hall > 0.0
	(($Path/Worms as ColorRect).material as ShaderMaterial).set_shader_parameter(&"wake", awake)
	(($Path/Root/Gold as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"up", awake * 1.5)
	($Path/Root/Gold as Sprite2D).modulate = Color(1.35, 1.25, 1.05, smoothstep(0.0, 0.04, awake) * (0.86 + 0.14 * sin(Time.get_ticks_msec() * 0.0016)))


func _ring(strong: float) -> void:
	for i in range(3, 0, -1): _rings[i] = _rings[i - 1]; _ring_at[i] = _ring_at[i - 1]
	_rings[0] = Vector4(0, 0, strong, 0)
	_ring_at[0] = traveller.position


func _water(delta: float) -> void:
	var lake := $Lake as ColorRect
	lake.visible = _hall > 0.0
	if not lake.visible: return
	var view := get_viewport().get_canvas_transform()
	var size := get_viewport_rect().size
	var m := lake.material as ShaderMaterial
	m.set_shader_parameter(&"line", (view * Vector2(0, lake.offset_top)).y / size.y)
	for i in 4: _rings[i].y += delta; _rings[i].x = (view * (_ring_at[i] as Vector2)).x / size.x
	m.set_shader_parameter(&"rings", _rings)
	if traveller.position.y > FLOOR - 30.0 and traveller.is_on_floor():
		_wades += absf(traveller.velocity.x) * delta
		if _wades > 118.0: _wades = 0.0; _ring(0.6); Sound.play(&"wade", 0.3, randf_range(0.9, 1.1), 3)


# ------------------------------------------------------------------ her hands

func _touchable() -> StringName:
	if not traveller.is_on_floor() or opened_hands: return &""
	for b: String in _bells:
		if absf(traveller.position.x - _bells[b].node.position.x - 60.0) < TOUCH and absf(traveller.position.y - _bells[b].node.position.y) < 60.0:
			if carries != "" and not left_in.has(b): return StringName("give_" + b)
			if carries == "" and left_in.has(b): return StringName("take_" + b)
	if carries != "" and traveller.position.distance_to(ROOT) < 330.0: return &"open"
	return &""


func _things() -> Dictionary:
	var out := {}
	if opened_hands: return out
	if carries != "" and traveller.position.y > 13000.0: out[&"open"] = [null, ROOT + Vector2(0, -60)]
	for b: String in _bells:
		if carries != "" and not left_in.has(b): out[StringName("give_" + b)] = [_bells[b].node.get_node(^"Dim")]
		if carries == "" and left_in.has(b): out[StringName("take_" + b)] = [_bells[b].node.get_node(^"Lit")]
	return out


func _doing(what: StringName) -> String:
	if what == &"open": return "Open your hands"
	return "Leave the light here" if what.begins_with("give") else "Take the light"


func _touch(what: StringName) -> void:
	if what == &"open": call(&"_open"); return
	var b := String(what).get_slice("_", 1)
	if what.begins_with("give"):
		left_in[b] = carries
		carries = ""
		Sound.play(&"bell_takes", 0.55)
	else:
		carries = left_in[b]
		left_in.erase(b)
		Sound.play(&"swarm", 0.5)
	_save()


func _own_hint() -> StringName:
	if traveller.position.y > 1100.0 and traveller.position.y < 2500.0 and not traveller.gliding and not traveller.is_on_floor(): return &"glide"
	return &""


# ------------------------------------------------------------------ moments

func _first_times() -> void:
	var p := traveller.position
	if not _seen.has(&"brink") and p.x > 1760.0 and p.y < 930.0 and traveller.is_on_floor(): _seen[&"brink"] = true; _brink()
	elif not _seen.has(&"hall") and p.y > 10260.0: _seen[&"hall"] = true; _into_the_hall()


## She stands at the edge. The picture goes down, and down, and there is no floor.
func _brink() -> void:
	_moment(Vector2(2420, 1500), 0.62)
	page.bars(true)
	_look_slow = 0.7
	await wait(1.6)
	focus = Vector2(2500, 2500)
	focus_zoom = 0.48
	await wait(2.8)
	_look_slow = 1.3
	page.bars(false)
	_moment_over()


## Out of the narrow into something that has no walls. She is the only light in it.
func _into_the_hall() -> void:
	place.hush(0.15, 2.0)
	Sound.score(&"hidden", 0.5, 1.5)
	place.glance(Vector2.INF, 0.80, 5.0)


func hearing() -> StringName: return &"none" if _hall > 0.1 else &""


## What is held too tightly cannot fly. She opens her hands.
func _open() -> void:
	_moment(ROOT + Vector2(0, -330), 0.86)
	page.bars(true)
	traveller.facing = 1.0
	var w := carries
	var s: Dictionary = _swarm[w]
	await wait(1.3)
	opened_hands = true
	Sound.play(&"swarm", 0.5, 0.9)
	# they stay a moment about her face; then one goes up, and then all
	var from: Vector2 = s.node.position
	var t := create_tween()
	t.tween_method(func(v: float) -> void: s.node.position = from + Vector2(70.0 * sin(v * 7.0) * (1.0 - v), -60.0 * v); s.dots.emission_sphere_radius = 30.0 + 40.0 * v, 0.0, 1.0, 1.8)
	focus = ROOT + Vector2(0, -420)
	await t.finished
	from = s.node.position
	t = create_tween()
	t.tween_method(func(v: float) -> void: s.node.position = from.lerp(Vector2(2560, 13060), v * v * (3.0 - 2.0 * v)) + Vector2(90.0 * sin(v * 9.0) * (1.0 - v), 0), 0.0, 1.0, 2.6)
	_look_slow = 0.8
	focus = Vector2(2500, 12900)
	focus_zoom = 0.62
	await t.finished
	# the tip of the finest root. Light goes into it, and up
	Sound.play(&"root_wakes", 0.9)
	Sound.score(&"hidden_wakes", 0.66, 1.0)
	shake(3.0, 2.0)
	create_tween().tween_property(self, ^"awake", 1.0, 11.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_look_slow = 0.42
	focus = Vector2(2500, 12050)
	focus_zoom = 0.27
	_joy = 12.0
	await wait(11.5)
	page.bars(false)
	s.dots.amount = 90
	s.dots.emission_sphere_radius = 130.0
	_look_slow = 1.2
	_moment_over()
	traveller.held = false
	_way_up()


## The fireflies go home, along the root and through the roof. Whoever stands in them is carried.
func _way_up() -> void:
	var col := CPUParticles2D.new()
	col.texture = dot
	col.material = _add
	col.amount = 150
	col.lifetime = 5.0
	col.preprocess = 2.0
	col.position = ROOT + Vector2(0, -20)
	col.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	col.emission_rect_extents = Vector2(130, 14)
	col.direction = Vector2(0, -1)
	col.spread = 5.0
	col.gravity = Vector2(0, -130)
	col.initial_velocity_min = 130.0
	col.initial_velocity_max = 330.0
	col.scale_amount_min = 0.10
	col.scale_amount_max = 0.30
	col.color = Color(1.0, 0.78, 0.36)
	col.color_ramp = (get_node(^"Pollen") as CPUParticles2D).color_ramp
	col.z_index = 1
	add_child(col)
	await wait(2.5)
	while is_inside_tree() and not _rising:
		await get_tree().physics_frame
		if absf(traveller.position.x - ROOT.x) < 150.0 and traveller.position.y > 13000.0 and not traveller.held: _carried()


func _carried() -> void:
	_rising = true
	Sound.play(&"glide_open", 0.5, 1.0, 3)
	traveller.puppet.leave_ground()
	_v = Vector2(0, -80)
	traveller.borne = func(d: float) -> void:
		_v.y = maxf(_v.y - 300.0 * d, -760.0)
		var wish := Input.get_axis(&"move_left", &"move_right")
		_v.x = lerpf(_v.x, wish * 300.0 + (ROOT.x - traveller.position.x) * (0.9 if wish == 0.0 else 0.25), 1.0 - exp(-2.4 * d))
		traveller.position += _v * d
		if wish != 0.0: traveller.facing = signf(wish)
		traveller.gliding = true
		traveller.puppet.advance(d, Vector2(_v.x, 60.0), false, traveller.facing, wish, &"glide")
		if traveller.position.y < 10650.0 and not finished: _out()


func _out() -> void:
	finished = true
	_save()
	page.may_pause = false
	var wash := ColorRect.new()
	wash.color = Color(1.0, 0.86, 0.56, 0.0)
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(wash)
	page.move_child(wash, 0)
	var t := wash.create_tween()
	t.tween_property(wash, ^"color:a", 1.0, 1.6)
	await t.finished
	page.may_pause = true
	_the_end("The Hidden Sky", "It holds on, where nobody looks", "chapter4")
	await wait(1.6)
	if is_instance_valid(wash): wash.create_tween().tween_property(wash, ^"color", Color(0.01, 0.02, 0.05, 1.0), 2.0)
