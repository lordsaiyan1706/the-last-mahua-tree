extends Chapter
## The Night Garden, in the middle of Chapter 4. Light again, but now it can be left behind, carried on a stone, and stood in the way of;
## and some boughs are there only while no light touches them. At the end she must cross without any.

const NIGHT := {near = Color("7fa0c8"), away = Color("10203a"), shade = Color(0.94, 0.98, 1.10), sun = Vector2(0.62, 0.16), zoom = 0.78, lift = 10.0}
const HALL := {near = Color("86a0c0"), away = Color("12203c"), shade = Color(0.92, 0.98, 1.10), sun = Vector2(0.50, 0.10), zoom = 0.66, lift = 60.0}
const LAST := {near = Color("5a6ea6"), away = Color("0a1230"), shade = Color(0.98, 0.98, 1.12), sun = Vector2(0.72, 0.30), zoom = 0.66, lift = 60.0}
const WAY: Array = [[6600, NIGHT], [7600, HALL], [10400, HALL], [11000, HALL], [14600, HALL], [15400, LAST]]
const BUSHES := [520.0, 1240.0, 2860.0, 5420.0, 7280.0, 9260.0, 10960.0, 12960.0, 14700.0]
const SHAFTS := [7900.0, 9450.0, 11250.0, 13500.0]                # where the moon comes down
const REACH := 480.0                     # of a light that a flower keeps
const SHINE := 620.0                     # of the flower on the wall
const GREAT := Vector2(17520, 280)
const PATIENCE := 40.0
const Shade := preload("res://src/shade.gd")

var glow := 0.0                          # fireflies with her, 0..1
var kept := -1                           # which flower keeps her light, or -1
var turned := {&"CartA": 0, &"CartB": 0}
const LOOKS := {&"CartA": [0.0, -45.0, 180.0], &"CartB": [0.0, 180.0, -45.0], &"HighA": [45.0], &"HighB": [45.0], &"Low": [0.0]}
var _sent := {}                          # her light on its way: at, to, left, home
var _flash := 0.0
var _flash_at := Vector2.ZERO
var _sources: Array[Vector3] = []
var _far: Array[Vector3] = []
var _bowls: Array[Vector2] = []
var _lamps: Array[Sprite2D] = []
var _swarm: Array[Sprite2D] = []
var _bush_glow: Array[Sprite2D] = []
var _flowers := {}                       # name: {node, head, ray, at, deg, awake}
var _buds := {}                          # name: how much light is on it, 0..1
var _open := {}                          # name of gate: 0..1
var _shine := 0.0                        # the flower on the wall
var _wide := 0.0                         # the great one
var _late := 0.0
var _waited := 0.0
var _bowl: Dictionary = {}
var _night: ShaderMaterial
var _halo_wall: Sprite2D
var _halo_great: Sprite2D


func _ready() -> void:
	key = "garden"
	middle = 9000.0
	width = 18400.0
	ceiling = -1500.0
	floor_line = 1700.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/garden/pieces.json")
	_night = ($Dark/Night as ColorRect).material
	(($Air/Stars as ColorRect).material as ShaderMaterial).set_shader_parameter(&"power", 0.6)
	for b in $Boughs.get_children(): b.set(&"world", self)
	for l in $Lanterns.get_children(): if l.name.begins_with("Lantern"): _bowls.append(l.position); _lamps.append(l.get_node(^"Art"))
	for at: Vector2 in [Vector2(4300, 700), Vector2(8300, 560), Vector2(16400, -300)]:
		var s := Shade.new()
		s.position = at
		s.set(&"world", self)
		add_child(s)
		move_child(s, traveller.get_index())
	for i in 18: _swarm.append(spot(Vector2.ZERO, Vector2(15, 15), Color(1.5, 1.7, 0.6, 0.0)))
	for x: float in BUSHES: _bush_glow.append(spot(Vector2(x, on_land(x) - 70.0), Vector2(300, 220), Color(0.9, 1.0, 0.35, 0.35)))
	for x: float in SHAFTS: _shaft(Vector2(x + 20.0, on_land(x) - 1560.0), Vector2(520, 1580), Vector2(0.68, 0.5), Vector2(0.10, 0.13), Color(0.66, 0.84, 1.0), 1.0)
	for n: StringName in LOOKS:
		var it: Node2D = get_node(NodePath(String(n))) if String(n).begins_with("Cart") else $Fixed.get_node(NodePath(String(n)))
		var r := _shaft(Vector2.ZERO, Vector2(1000, 150), Vector2(0.5, 0.5), Vector2(0.055, 0.085), Color(0.70, 0.88, 1.0), 1.25)
		r.pivot_offset = Vector2.ZERO
		_flowers[n] = {node = it, head = it.get_node(^"Head"), ray = r, at = Vector2.ZERO, deg = 0.0, awake = false, long = 0.0}
	for b: StringName in [&"BudA", &"BudB", &"BudC", &"BudD"]: _buds[b] = 0.0
	for g: StringName in [&"GateA", &"GateB", &"GateC", &"GateD"]: _open[g] = 0.0
	_halo_wall = spot(Vector2(12250, 620), Vector2(1200, 1100), Color(0.62, 0.74, 1.0, 0.0))
	_halo_great = spot(GREAT + Vector2(0, -250), Vector2(3000, 2400), Color(0.80, 0.82, 1.0, 0.0))
	traveller.scarf_awake = true
	traveller.glide_fall = 420.0
	traveller.wisdom = [&"wind", &"root", &"river", &"light", &"bamboo", &"night"]
	traveller.bloomed.connect(func() -> void: _flash = 2.8; _flash_at = traveller.position + Vector2(0, -90))
	_set_the_place()
	begin("The Night Garden", "A light held close shows only your own feet")
	glow = 1.0 if light_index >= 0 else 0.0


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.wild = true
	place.windy = true
	scene_air = &"air_night"
	small.moths = 5
	small.lights = func() -> Array: return [_bowls[kept]] if kept >= 0 else ([traveller.position + Vector2(0, -110)] if glow > 0.4 else [])
	place.surfaces = [[-900, 18600, &"moss"]]
	place.zones = [
		{from = -2000.0, to = 7400.0, ease = 800.0, beds = {&"air_night": 0.50, &"night_insects": 0.55}, details = [place.OWL, place.TWIG]},
		{from = 7400.0, to = 14900.0, ease = 800.0, beds = {&"night_insects": 0.36, &"air_cave": 0.35}, room = Vector2(0.16, 0.80), details = [place.DRIP, place.OWL]},
		{from = 14900.0, to = 20000.0, ease = 800.0, beds = {&"air_high": 0.45}, details = []}]          # she has no light here, and hardly a sound
	place.arrivals = [{at = 7480.0, zoom = 0.88, seconds = 5.0}, {at = 15100.0, zoom = 0.88, seconds = 5.0}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--glow": glow = 1.0
		"--kept": kept = arg.get_slice("=", 1).to_int()
		"--cart": $CartA.position.x = arg.get_slice("=", 1).to_float()
		"--cartb": $CartB.position.x = arg.get_slice("=", 1).to_float(); turned[&"CartB"] = 2
		"--turn": turned[&"CartA"] = arg.get_slice("=", 1).to_int()
		"--stone": $Stone.position.x = arg.get_slice("=", 1).to_float()
		"--wide": _wide = 1.0


func _state() -> Dictionary: return {a = $CartA.position, b = $CartB.position, stone = $Stone.position, turn_a = turned[&"CartA"], turn_b = turned[&"CartB"]}
func _restore(from: Dictionary) -> void:
	$CartA.position = from.get("a", $CartA.position)
	$CartB.position = from.get("b", $CartB.position)
	$Stone.position = from.get("stone", $Stone.position)
	turned = {&"CartA": from.get("turn_a", 0), &"CartB": from.get("turn_b", 0)}


func _cinematic() -> Node: return null
func _shaft(at: Vector2, size: Vector2, across: Vector2, half_wide: Vector2, tint: Color, strength: float) -> ColorRect:
	var r := ColorRect.new()
	r.size = size
	r.position = at - Vector2(size.x * 0.5, 0.0)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sunbeam.gdshader")
	for v: Array in [[&"cloud", load("res://assets/environment/cloud.tres")], [&"across", across], [&"half_wide", half_wide], [&"tint", tint], [&"strength", strength]]: m.set_shader_parameter(v[0], v[1])
	r.material = m
	add_child(r)
	move_child(r, traveller.get_index())
	return r


# ------------------------------------------------------------------ light

func guarded(_at: Vector2) -> bool: return finished


## How much light falls on something that reaches from a to b (asked by the boughs and the shades).
func lit(a: Vector2, b: Vector2, far := false) -> float:
	var most := 0.0
	for s in _far if far else _sources:
		var p := Vector2(s.x, s.y)
		var d := p.distance_to(Vector2(clampf(p.x, a.x, b.x), a.y))
		if d < s.z: most = maxf(most, 1.0 - smoothstep(s.z * 0.86, s.z, d))
	return most


func _heart() -> Vector2: return traveller.position + Vector2(0, -80)


func _shine_all(delta: float) -> void:
	_late += delta
	var her := traveller.position
	var bush := false
	for i in BUSHES.size():
		_bush_glow[i].modulate.a = 0.30 + 0.10 * sin(_late * 1.7 + i)
		if absf(her.x - BUSHES[i]) < 105.0 and absf(her.y - on_land(BUSHES[i])) < 130.0: bush = true
	for i in light_index + 1: if absf(her.x - _crooks[i].node.position.x) < 120.0 and absf(her.y - _crooks[i].node.position.y) < 120.0: bush = true
	if kept < 0 and _sent.is_empty() and not finished:
		if bush:
			if glow < 0.5: Sound.play(&"feather", 0.35, 1.4)
			glow = minf(1.0, glow + delta * 2.4)
		elif not busy: glow = maxf(0.0, glow - delta / (13.0 * (1.5 if Journey.easy else 1.0) + 4.0 * count("Feathers")))          # every feather here keeps them with her longer
	_flash = maxf(0.0, _flash - delta)
	_send(delta)
	_sources.clear()
	_far.clear()
	var with_her := kept < 0 and _sent.is_empty()
	if with_her and glow > 0.02: _sources.append(Vector3(_heart().x, _heart().y, 130.0 + 300.0 * glow))
	if not _sent.is_empty(): _both(_sent.at, 360.0)
	if kept >= 0: _both(_bowls[kept], REACH)
	if _flash > 0.0: _sources.append(Vector3(_flash_at.x, _flash_at.y, 860.0))
	for i in light_index + 1: _sources.append(Vector3(_crooks[i].node.position.x, _crooks[i].node.position.y - 100.0, 210.0))
	_moon(delta)
	if _shine > 0.5: _both(Vector2(12250, 700), SHINE)
	if _wide > 0.1: _both(GREAT + Vector2(0, -200), 9000.0 * _wide)
	_draw_night()
	var middle_of: Vector2 = _sent.at if not _sent.is_empty() else (_bowls[kept] if kept >= 0 else _heart())
	for i in _swarm.size():
		var s := _swarm[i]
		var t := _late * (0.9 + 0.05 * i) + i * 2.4
		var tight := 0.45 if kept >= 0 else 1.0
		s.position = s.position.lerp(middle_of + Vector2(cos(t) * (40.0 + 5.0 * (i % 7)) * 1.35, sin(t * 1.3 + i) * (30.0 + 6.0 * (i % 5)) - 10.0) * tight, 1.0 - exp(-(3.4 - 0.08 * i) * delta))
		s.modulate.a = move_toward(s.modulate.a, 1.0 if float(i) < glow * _swarm.size() else 0.0, delta * 2.0)
		s.scale = Vector2.ONE * (0.42 + 0.14 * sin(t * 5.0))
	for i in _lamps.size(): _lamps[i].frame = 1 if i == kept else 0


func _both(at: Vector2, reach: float) -> void: _sources.append(Vector3(at.x, at.y, reach)); _far.append(Vector3(at.x, at.y, reach))


## B: it flies ahead. If a flower that keeps light is near its way, it stays there. B again: it comes back, from wherever it is.
func _send(delta: float) -> void:
	var press := Input.is_action_just_pressed(&"bloom") and not busy
	if kept >= 0:
		if press: _sent = {at = _bowls[kept], to = _heart(), left = 9.0, home = true}; kept = -1; Sound.play(&"openair", 0.5, 0.9)
		return
	if _sent.is_empty():
		if press and glow > 0.12:
			var up := Input.get_axis(&"move_down", &"move_up")
			_sent = {at = _heart(), to = _heart() + Vector2(traveller.facing * (680.0 - 260.0 * absf(up)), -40.0 - 460.0 * up), left = 4.2, home = false}
			Sound.play(&"openair", 0.6, 1.3)
		return
	if press and not _sent.home: _sent.home = true; return
	_sent.left -= delta
	if _sent.left <= 0.6: _sent.home = true
	if _sent.home:
		_sent.at = (_sent.at as Vector2).move_toward(_heart(), 1500.0 * delta)
		if (_sent.at as Vector2).distance_to(_heart()) < 60.0: _sent = {}; Sound.play(&"feather", 0.3, 1.2)
		return
	_sent.at = (_sent.at as Vector2).lerp(_sent.to, 1.0 - exp(-3.6 * delta))
	for i in _bowls.size():
		if (_sent.at as Vector2).distance_to(_bowls[i]) < 235.0:
			kept = i
			_sent = {}
			_waited = 0.0
			Sound.play(&"flower", 0.6, 1.1)
			Sound.answer(0.4)
			let_go(_bowls[i], 0)
			return


# ------------------------------------------------------------------ the moon: shafts, flowers that pass it on, stones in its way

func _moon(delta: float) -> void:
	var stones: Array[Node2D] = [$CartA, $CartB, $Stone]
	for n: StringName in _flowers:
		var f: Dictionary = _flowers[n]
		f.at = (f.node as Node2D).position + ((f.head as Sprite2D).position)
		f.deg = LOOKS[n][turned.get(n, 0)]
		f.awake = _wide > 0.5
		for x: float in SHAFTS: if absf(f.at.x - x) < 46.0 and not String(n).begins_with("High"): f.awake = true
	var goal := {&"BudA": 0.0, &"BudB": 0.0, &"BudC": 0.0, &"BudD": 0.0}
	var wall := false
	for turn in 2:                                                              # a beam may wake a flower that comes later in the row
		for n: StringName in _flowers:
			var f: Dictionary = _flowers[n]
			if not f.awake: continue
			var way := Vector2.RIGHT.rotated(deg_to_rad(f.deg))
			f.long = 1150.0
			for s in stones:                                                    # what stands in its way
				if s == f.node: continue
				var box := Rect2(s.position + Vector2(-76, -158), Vector2(152, 158))
				var d := 60.0
				while d < f.long:
					if box.has_point(f.at + way * d): f.long = d; break
					d += 24.0
			for m: StringName in _flowers: if m != n and _hits(f, way, _flowers[m].at if _flowers[m].at != Vector2.ZERO else Vector2.INF): _flowers[m].awake = true; f.long = minf(f.long, (_flowers[m].at - f.at).length())
			for b: StringName in goal: if _hits(f, way, (get_node(NodePath(String(b))) as Node2D).position): goal[b] = 1.0; f.long = minf(f.long, ((get_node(NodePath(String(b))) as Node2D).position - f.at).length())
			if _hits(f, way, Vector2(12250, 800)): wall = true; f.long = minf(f.long, 960.0)
	for b: StringName in goal:                                                  # her own light will do as well
		var at: Vector2 = (get_node(NodePath(String(b))) as Node2D).position
		for s in _far: if Vector2(s.x, s.y).distance_to(at) < s.z * (0.92 if s.z < 700.0 else 1.0) and (kept >= 0 or _wide > 0.1): goal[b] = 1.0
		_buds[b] = move_toward(_buds[b], goal[b], delta * 2.2)
		(get_node(NodePath(String(b))) as Sprite2D).modulate = Color(0.34, 0.38, 0.5).lerp(Color(1.5, 1.4, 1.2), _buds[b])
	if wall != (_shine > 0.5) and (_shine <= 0.0 or _shine >= 1.0): Sound.play(&"lotus" if wall else &"openair", 0.8 if wall else 0.3, 0.8)
	_shine = move_toward(_shine, 1.0 if wall else 0.0, delta * 2.4)
	($LampFlower as Sprite2D).frame = 1 if _shine > 0.5 else 0
	_halo_wall.modulate.a = 0.16 * _shine
	for n: StringName in _flowers:
		var f: Dictionary = _flowers[n]
		var h: Sprite2D = f.head
		h.rotation = lerp_angle(h.rotation, deg_to_rad(f.deg), 1.0 - exp(-9.0 * delta))
		h.frame = 1 if f.awake else 0
		var r: ColorRect = f.ray
		r.visible = f.awake
		r.size.y = 150.0
		r.size.x = 1000.0
		if not f.awake: continue
		r.size = Vector2(150.0 * 6.67, maxf(80.0, f.long))
		r.rotation = h.rotation - PI * 0.5
		r.position = f.at + Vector2(-500, 0).rotated(r.rotation)
		var way := Vector2.RIGHT.rotated(deg_to_rad(f.deg))
		var d := 130.0
		while d < f.long: _sources.append(Vector3(f.at.x + way.x * d, f.at.y + way.y * d, 120.0)); d += 130.0


func _hits(f: Dictionary, way: Vector2, at: Vector2) -> bool:
	if at == Vector2.INF: return false
	var d: Vector2 = at - f.at
	var along := d.dot(way)
	return along > 80.0 and along < f.long + 10.0 and absf(d.cross(way)) < 62.0


## What shines at night, besides the lamps: her light, wherever it is, the bushes, the moon, the great flower (light.gd).
func lights() -> Array:
	var mine := Color(0.80, 0.95, 0.30)
	var moon := Color(0.36, 0.56, 1.0)
	var all: Array = []
	if kept >= 0: all.append([_bowls[kept], REACH + 80.0, mine * 0.6])
	elif not _sent.is_empty(): all.append([_sent.at, 460.0, mine * 0.7])
	else: all.append([_heart(), 260.0 + 330.0 * glow, mine * (0.06 + 0.36 * glow)])
	for x: float in BUSHES: all.append([Vector2(x, on_land(x) - 70.0), 300.0, Color(0.65, 0.80, 0.22) * 0.42])
	for x: float in SHAFTS: all.append([Vector2(x, on_land(x) - 200.0), 340.0, moon * 0.45])
	for n: StringName in _flowers: if _flowers[n].awake: all.append([_flowers[n].at, 360.0, moon * 0.6])
	if _shine > 0.02: all.append([Vector2(12250, 640), 760.0, moon * 0.55 * _shine])
	if _wide > 0.02: all.append([GREAT + Vector2(0, -250), 2600.0 * _wide, Color(1.0, 0.80, 0.50) * 0.6])
	return all


func _draw_night() -> void:
	var view := get_viewport_rect().size / camera.zoom
	var corner := camera.get_screen_center_position() - view * 0.5
	var out := PackedVector4Array()
	var give := func(at: Vector2, reach: float, strong: float) -> void:
		var p := (at - corner) / view
		var r := reach / view.y
		if out.size() < 16 and p.x > -r and p.x < 1.0 + r and p.y > -r and p.y < 1.0 + r: out.append(Vector4(p.x, p.y, r, strong))
	var with_her := kept < 0 and _sent.is_empty()
	give.call(_heart(), 270.0 + 330.0 * (glow if with_her else 0.1), 0.44 + 0.48 * (glow if with_her else 0.0))
	if not _sent.is_empty(): give.call(_sent.at, 460.0, 0.95)
	if kept >= 0: give.call(_bowls[kept], REACH + 90.0, 0.95)
	if _flash > 0.0: give.call(_flash_at, 1100.0, minf(1.0, _flash) * 0.9)
	if _wide > 0.0: give.call(GREAT + Vector2(0, -250), 2600.0 * _wide, 0.95)
	if _shine > 0.0: give.call(Vector2(12250, 640), 760.0, 0.9 * _shine)
	for n: StringName in _flowers: if _flowers[n].awake: give.call(_flowers[n].at, 340.0, 0.78); give.call(_flowers[n].at + Vector2.RIGHT.rotated(deg_to_rad(_flowers[n].deg)) * _flowers[n].long * 0.8, 260.0, 0.55)
	for x: float in SHAFTS: give.call(Vector2(x, on_land(x) - 330.0), 380.0, 0.60)
	for i in light_index + 1: give.call(_crooks[i].node.position + Vector2(20, -110), 360.0, 0.80)
	for x: float in BUSHES: give.call(Vector2(x, on_land(x) - 70.0), 250.0, 0.50)
	var n := out.size()
	while out.size() < 16: out.append(Vector4.ZERO)
	_night.set_shader_parameter(&"lights", out)
	_night.set_shader_parameter(&"count", n)
	_night.set_shader_parameter(&"power", 0.90 * (1.0 - 0.75 * _wide))


# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	_shine_all(delta)
	every_frame(delta)
	Sound.night = 1.0
	if _bowl.is_empty(): _bowl = Sound.thing(&"air_high", Vector2.ZERO, 0.0, 1000.0)          # the light she left behind can be heard, very softly
	if kept >= 0: _bowl.at = _bowls[kept]
	_bowl.loud = 0.55 if kept >= 0 else 0.0
	if not busy and not get_tree().paused: _waited += delta
	_halo_great.modulate.a = 0.30 * _wide
	$Awake.modulate.a = _wide
	$Asleep.modulate.a = 1.0 - smoothstep(0.4, 1.0, _wide)
	finish_frame(delta)
	$Fireflies.position = camera.position + Vector2(0, 160)


func _physics_process(delta: float) -> void:
	if director != null: return
	_keep_in($CartA, 7440.0, 10380.0)
	_keep_in($CartB, 12860.0, 14440.0)
	_keep_in($Stone, 11010.0, 11960.0)
	for c: PushStone in [$CartA, $CartB]:                                        # it settles where the moon falls
		if not c.sliding: for x: float in SHAFTS: if absf(c.position.x - x) < 40.0: c.position.x = move_toward(c.position.x, x, 60.0 * delta)
	for i in 4:
		var g: StringName = [&"GateA", &"GateB", &"GateC", &"GateD"][i]
		var body := get_node(NodePath(String(g))) as StaticBody2D
		var on: bool = _buds[[&"BudA", &"BudB", &"BudC", &"BudD"][i]] > 0.5
		if not on and _under(body.position.x): on = true                         # it never closes on anything
		if on and _open[g] <= 0.0: Sound.play_at(&"gate_sink", body.position, 0.6, 1.3); _waited = 0.0
		elif not on and _open[g] >= 1.0: Sound.play(&"creak", 0.5, 0.8)
		_open[g] = move_toward(_open[g], 1.0 if on else 0.0, delta * 1.1)
		var ground := on_land(body.position.x)
		for part: String in ["Art", "Upper"]:
			var a := body.get_node(part) as Sprite2D
			a.position.y = (14.0 if part == "Art" else -420.0) + 960.0 * smoothstep(0.0, 1.0, _open[g])
			a.modulate.a = 1.0 - smoothstep(0.55, 0.95, _open[g])
		body.position.y = ground
		(body.get_node(^"Shape") as CollisionShape2D).disabled = _open[g] > 0.62


func _keep_in(c: Node2D, from: float, to: float) -> void: c.position.x = clampf(c.position.x, from, to)
func _under(x: float) -> bool:
	for c: Node2D in [$CartA, $CartB, traveller]: if absf(c.position.x - x) < (140.0 if c != traveller else 85.0) and _open.values().max() > 0.0 and absf(c.position.y - on_land(x)) < 500.0 and _open[_gate_at(x)] > 0.62: return true
	return false


func _gate_at(x: float) -> StringName: return &"GateA" if x < 9500.0 else (&"GateB" if x < 12000.0 else (&"GateC" if x < 14900.0 else &"GateD"))


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor(): return &""
	for c: StringName in [&"CartA", &"CartB"]: if near((get_node(NodePath(String(c))) as Node2D).position, 150.0, 170.0): return c
	if not finished and near(GREAT, 330.0): return &"great"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	var out := {&"CartA": [$CartA/Head], &"CartB": [$CartB/Head]}
	if not finished: out[&"great"] = [$Asleep]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"CartA", &"CartB":
			turned[what] = (turned[what] + 1) % LOOKS[what].size()
			_waited = 0.0
			Sound.play(&"lotus", 0.75, 1.25)
		&"great": _wake()


## She has come through the dark with nothing, and the garden opens.
func _wake() -> void:
	finished = true
	_moment(GREAT + Vector2(-60, -330), 0.62)
	_look_slow = 0.8
	place.hush(0.0, 1.0)
	await wait(1.8)
	Sound.play(&"lotus", 1.0, 0.62, 0, 2)
	Sound.play(&"sing", 0.45, 1.0, 0, 2)
	place.hush(1.0, 6.0)
	let_go(GREAT + Vector2(0, -260), 7)
	_joy = 6.0
	bloom.flow = 1.0
	create_tween().tween_property(self, ^"_wide", 1.0, 3.4).set_trans(Tween.TRANS_SINE)
	await wait(3.4)
	if kept >= 0: _sent = {at = _bowls[kept], to = _heart(), left = 9.0, home = true}; kept = -1      # and her light comes home
	_creature("butterfly")
	focus = Vector2(15700, 60)                                                # back over the way she came: all of it is there now
	focus_zoom = 0.44
	await wait(1.6)
	page.say("When you cannot see the way, lights will guide you.", 4.2)          # what comes next is a road that only light shows her (0.84)
	Sound.make_way(0.7)
	await wait(0.45)
	Sound.speak(&"voice_g_0")
	for i in 9:                                                                 # and one after the other they go ahead of her
		_light_ahead(i)
		await wait(0.34)
	create_tween().tween_property(self, ^"focus", Vector2(16500, -40), 3.0).set_trans(Tween.TRANS_SINE)
	await wait(3.2)
	_look_slow = 1.5
	_leave()


## Back into Chapter 4, where she left it: at the light before the road across the sky.
func _leave() -> void:
	if _saves:
		var four := Journey.read("chapter4")
		if int(four.get("light", -1)) < 5: Journey.write("chapter4", {version = 1, light = 5, gathered = four.get("gathered", []), finished = false, wisdom = traveller.wisdom.map(func(w: StringName) -> String: return String(w)), foes = four.get("foes", []), songs = [], gate = true, bud = true, crossed = false})
	_the_end("The Night Garden", "Some things wait for the light to go", "chapter4")


# ------------------------------------------------------------------ falling, help

func _woke(_l: int) -> void: _waited = 0.0
func _lost() -> bool: return traveller.position.y > 1350.0 or traveller.position.x > 15300.0 and traveller.position.x < 16900.0 and traveller.position.y > 760.0
func _calm_down() -> void:
	glow = 1.0
	kept = -1
	_sent = {}
	_flash = 0.0


func _own_feeling() -> StringName:
	return &"afraid" if kept >= 0 and lit(traveller.position, traveller.position) < 0.05 and traveller.is_on_floor() and not finished else &""


func _own_hint() -> StringName:
	var x := traveller.position.x
	if x > 1250.0 and x < 1540.0 and kept < 0: return &"leave_light"
	if kept >= 0 and x > 2700.0 and x < 3100.0 and kept == 0: return &"call_light"
	if _waited < (6.0 if Journey.early_help else PATIENCE): return &""
	if x > 3300.0 and x < 4000.0: return &"in_dark"
	if x > 5400.0 and x < 6400.0: return &"in_dark"
	if x > 7100.0 and x < 8950.0: return &"moon_cart" if _flowers[&"CartA"].awake == false and kept < 0 else &"hold_gate"
	if x > 8950.0 and x < 10700.0: return &"turn_flower"
	if x > 10800.0 and x < 12640.0: return &"shadow"
	if x > 12650.0 and x < 14650.0: return &"turn_flower"
	if x > 14650.0 and x < 15300.0: return &"send_up"
	return &""


func _nearness() -> float: return minf(super(), sqrt(closer())) if traveller.position.x > 7400.0 and traveller.position.x < 14600.0 else super()


## A small warm light that rises beside her and goes on ahead, over the gap and out of the picture.
func _light_ahead(i: int) -> void:
	var l := Sprite2D.new()
	l.texture = dot
	l.material = CanvasItemMaterial.new()
	(l.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	l.modulate = Color(2.2, 1.35, 0.55, 0.0)
	l.scale = Vector2.ONE * (0.55 + 0.12 * (i % 3))
	add_child(l)
	var from := traveller.position + Vector2(-40.0 + 26.0 * (i % 4), -70.0)
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		l.position = from + Vector2(2500.0 * k * k + 160.0 * k, -230.0 * sin(k * 2.2) + 26.0 * sin(k * 9.0 + i * 1.7))
		l.modulate.a = smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.86, 1.0, k)) * (0.85 + 0.15 * sin(k * 40.0 + i)), 0.0, 1.0, 5.6)
	t.tween_callback(l.queue_free)
