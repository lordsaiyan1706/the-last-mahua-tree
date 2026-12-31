extends "res://src/cinema.gd"
## What the opening and the story scenes share: the grandmother's wall with its lamp and people, the petal, and the old woman's two habits.
## She hums while she paints, and she knocks her brush on the bowl always in the same way: two quick, one after a breath. The petal does both.
## Nobody in the game says so (docs/STORY.md).

const WALL := Vector2(80000, 0)          # the sets stand far off the map
const PANEL := 2200.0                    # one length of wall. 0: the tree. -1: left of it. 1 and 2: right
const FLOOR := 1066.0                    # where people stand
const TALL := 1.55
const ART := "res://assets/environment/story/"
const NIGHT := {near = Color("3c4c70"), away = Color("101828"), shade = Color(0.36, 0.44, 0.62), sun = Vector2(0.78, 0.10), zoom = 1.0, lift = 0.0}
const KNOCK := [0.0, 0.17, 0.62]         # seconds

var set_at := WALL
var wall: Node2D
var village: Village
var lamp := Vector4(0, 800, 760, 0.0)    # on the wall: x, y, reach, power
var night := 0.95
var _lamp_art: Sprite2D
var _lit: Array[CanvasItem] = []
var _moving: Array[Sprite2D] = []        # pictures with a beat
var _girl: TravellerPuppet
var _girl_way := -1.0
var _petal: Sprite2D
var _light: Sprite2D
var _trail: CPUParticles2D
var _deer: Sprite2D
var _follow := false
var _dip := 0.0
var _petal_size := 0.9
var _petal_home := Vector2.ZERO
var _by_petal := false                   # the petal is the only light on the wall


func _paint(piece: String, panel: float, grown := 1.0, from := ART) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(from + piece + ".webp")
	s.centered = false
	s.position = Vector2(panel * PANEL, 0)
	wall.add_child(s)
	_lamplit(s)
	_put(s, &"grown", grown)
	return s


func _lamplit(s: CanvasItem) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/lamplit.gdshader")
	m.set_shader_parameter(&"cloud", load("res://assets/environment/cloud.tres"))
	s.material = m
	_lit.append(s)


func _put(s: CanvasItem, what: StringName, value: Variant) -> void: (s.material as ShaderMaterial).set_shader_parameter(what, value)


## Changes one thing about a picture over some seconds.
func _turn(s: CanvasItem, what: StringName, from: float, to: float, seconds: float) -> void:
	create_tween().tween_method(func(v: float) -> void: _put(s, what, v), from, to, seconds).set_trans(Tween.TRANS_SINE)


func _someone(piece: String, x: float, frames: int, beat: float, flip := false) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ART + piece + ".webp")
	s.hframes = frames
	s.centered = false
	var wide := s.texture.get_width() / float(frames)
	s.offset = Vector2(-110.0 if not flip else -(wide - 110.0), -326)
	s.flip_h = flip
	s.position = Vector2(x, FLOOR)
	s.scale = Vector2.ONE * TALL
	s.set_meta(&"beat", beat)
	wall.add_child(s)
	_lamplit(s)
	_moving.append(s)
	return s


func _build_wall() -> void:
	wall = Node2D.new()
	wall.position = WALL
	add_child(wall)
	for i in range(-1, 3):
		var w := _paint("mural_wall", i, 1.0, "res://assets/environment/village/")
		w.flip_h = i % 2 != 0
	for r: Rect2 in [Rect2(-PANEL * 2.0, 1100, PANEL * 6.0, 900), Rect2(-PANEL * 2.0, -900, PANEL * 6.0, 902)]:       # floor, and the dark under the roof
		var c := ColorRect.new()
		c.position = r.position
		c.size = r.size
		c.color = Color(0.06, 0.034, 0.024)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wall.add_child(c)


## The clay lamp on the ground, with its flame.
func _put_lamp(x: float, power: float) -> void:
	lamp = Vector4(x, 830, 640, power)
	_lamp_art = Sprite2D.new()
	_lamp_art.texture = load("res://assets/environment/village/lamp.webp")
	_lamp_art.position = Vector2(x, FLOOR - 26.0)
	_lamp_art.scale = Vector2.ONE * 1.1
	wall.add_child(_lamp_art)


## Where to look so that whoever stands on the floor has feet in the picture.
func _low(x: float, zoom: float) -> Vector2: return Vector2(x, 1092.0 - 338.0 / zoom)


func _lamp_to(power: float, seconds: float) -> void: _tween(self, ^"lamp:w", power, seconds)


## The girl herself, before the wall.
func _place_girl(x: float, way: float) -> void:
	_girl = TravellerPuppet.new()
	var ground := Node2D.new()                # she keeps her own scale for herself: the ground under her is what grows
	ground.position = Vector2(x, FLOOR)
	ground.scale = Vector2.ONE * 2.05
	_girl.ground_height = func(_x: float) -> float: return _girl.global_position.y
	_girl_way = way
	_girl.on_stage = true                     # she looks along the wall, from the side: what she feels has to be seen
	wall.add_child(ground)
	ground.add_child(_girl)
	_girl.light(Color(0.62, 0.62, 0.80), Color(1.0, 0.70, 0.40, 0.9), Color(0.3, 0.36, 0.5, 0.6), Vector2(0.7 * way, -0.4))


func _make_petal() -> void:
	_petal = Sprite2D.new()
	_petal.texture = load("res://assets/environment/golden/petal.webp")
	_petal.modulate = Color(1.7, 1.35, 0.9, 0.0)
	_light = world.spot(Vector2.ZERO, Vector2(150, 150), Color(1.0, 0.66, 0.26, 0.0))
	_light.reparent(self)
	_trail = CPUParticles2D.new()
	_trail.texture = world.dot
	_trail.material = _light.material
	_trail.emitting = false
	_trail.amount = 70
	_trail.lifetime = 1.8
	_trail.local_coords = false
	_trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_trail.emission_sphere_radius = 16.0
	_trail.gravity = Vector2(0, 26)
	_trail.initial_velocity_max = 40.0
	_trail.spread = 180.0
	_trail.scale_amount_min = 0.05
	_trail.scale_amount_max = 0.2
	_trail.color = Color(1.8, 1.1, 0.4, 0.9)
	add_child(_trail)
	add_child(_petal)
	for n: Node2D in [_light, _trail, _petal]: n.z_index = 3


func _show_petal(on: bool, seconds := 1.0) -> void:
	_tween(_petal, ^"modulate:a", 1.0 if on else 0.0, seconds)
	_tween(_light, ^"modulate:a", 0.8 if on else 0.0, seconds)
	_trail.emitting = on


func _petal_at(at: Vector2) -> void:
	at.y += _dip
	_petal.position = at
	_light.position = at
	_trail.position = at
	_petal.rotation = sin(_time * 3.1) * 0.9 + _time * 0.6
	_petal.scale = Vector2(0.55 + 0.45 * absf(cos(_time * 2.3)), 1.0) * _petal_size


## The petal goes from here to there on a set, drifting.
func _drift(from: Vector2, to: Vector2, seconds: float, wide := 60.0) -> void:
	create_tween().tween_method(func(v: float) -> void: _petal_at(set_at + from.lerp(to, v) + Vector2(sin(v * TAU * 1.5) * wide * (1.0 - v * 0.6), -sin(v * PI) * 40.0)), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)



func _bowl_at(x: float) -> Sprite2D:
	var b := Sprite2D.new()
	b.texture = load(ART + "bowl.webp")
	b.position = Vector2(x, FLOOR - 46.0)
	b.scale = Vector2.ONE * 0.8
	wall.add_child(b)
	_lamplit(b)
	return b


## Two quick, one after a breath. who: the painter, whose hand goes down with it; none: the petal. times: how many of the three.
func _knock(who: Sprite2D = null, times := 3, volume := 0.55) -> void:
	for i in times:
		if i > 0: await get_tree().create_timer(float(KNOCK[i]) - float(KNOCK[i - 1])).timeout
		if _over or not is_inside_tree(): return
		Sound.play(&"tap", volume if who != null or volume < 0.5 else 0.34, 1.0 if who != null else 1.32)
		if who != null: who.set_meta(&"hold", true)
		else:
			var t := create_tween()
			t.tween_property(self, ^"_dip", 20.0, 0.06)
			t.tween_property(self, ^"_dip", 0.0, 0.13)
	if who == null: return
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(who): who.remove_meta(&"hold")


## The wall and who stands before it, every frame.
func _light_wall(delta: float) -> void:
	var flicker := 1.0 + 0.045 * sin(_time * 7.0) + 0.03 * sin(_time * 13.0 + 1.0)
	if _by_petal: lamp = Vector4(_petal.position.x - WALL.x, _petal.position.y, 430.0, 0.62 * _petal.modulate.a)
	var l := Vector4(WALL.x + lamp.x, WALL.y + lamp.y, lamp.z, lamp.w * flicker)
	for s in _lit:
		_put(s, &"lamp", l)
		_put(s, &"night", night)
	for s in _moving: s.frame = (s.hframes - 1) if s.has_meta(&"hold") else int(_time * float(s.get_meta(&"beat")) + s.position.x * 0.01) % s.hframes
	if _girl != null:
		var by := clampf(lamp.w * 1.1 * exp(-pow(((_girl.get_parent() as Node2D).position.x - lamp.x) / lamp.z, 2.0) * 1.9) + (1.0 - night) * 0.9 + _light.modulate.a * 0.3, 0.16, 1.0)
		_girl.modulate = Color(by, by, by * 1.04)
		_girl.advance(delta, Vector2.ZERO, true, _girl_way, 0.0, &"interact" if _girl.has_meta(&"reach") else &"")
	for s in wall.get_children(): if s is Sprite2D and s.has_meta(&"beat") and (s as Sprite2D).centered: (s as Sprite2D).scale.x = (s as Sprite2D).scale.y * (0.62 + 0.38 * absf(cos(_time * 3.4)))
