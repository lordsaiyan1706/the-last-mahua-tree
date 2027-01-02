# No class_name on purpose: see bloom.gd.
extends Node
## What shines, as light that falls on things. Every lamp, every pool of sun and the eye of the Watcher is painted into one small picture of what the camera
## sees (320 by 180); the paint of the world (shaders/depth.gdshader) and the mist look it up there. One look for a hundred lights: that is why it is cheap.
## It also gives each place the colour of its shadows, and lets the earth under her feet sink into them.
##
## A level needs to do nothing: its lamps (world.gd) are found. More: a function lights() -> [[where, reach, Color], ...]

const SIZE := Vector2i(320, 180)
const FLAME := Color(1.0, 0.50, 0.17)
const HERS := Color(1.0, 0.93, 0.76)
const SUN := Color(1.0, 0.80, 0.42)
# the colour of its shadows (as it is multiplied into them), how deep they are, how dark the earth below her becomes
const PLACES := {
	&"chapter1": [Color(0.50, 0.33, 0.24), 0.80, 0.80],                      # umber: late gold, and what lies behind it
	&"stairs": [Color(0.32, 0.40, 0.32), 0.74, 0.74],                        # wet moss
	&"chapter2": [Color(0.27, 0.41, 0.40), 0.78, 0.76],                      # river
	&"ridge": [Color(0.52, 0.32, 0.36), 0.62, 0.60],                         # warm stone against the sky: the lightest of all
	&"chapter3": [Color(0.24, 0.40, 0.30), 0.84, 0.80],                      # under bamboo
	&"lamps": [Color(0.34, 0.27, 0.50), 0.80, 0.66],                         # violet: a flame has to have something to shine against
	&"nest": [Color(0.30, 0.30, 0.46), 0.82, 0.74],                          # night blue, and warm bark in it
	&"deep": [Color(0.24, 0.20, 0.26), 0.86, 0.80],                          # dark earth
	&"garden": [Color(0.24, 0.32, 0.56), 0.74, 0.62],
	&"chapter4": [Color(0.24, 0.32, 0.56), 0.74, 0.62],
	&"chapter5": [Color(0.24, 0.40, 0.44), 0.84, 0.80],                      # cold stone
	&"well": [Color(0.26, 0.42, 0.40), 0.80, 0.76],
	&"chapter6": [Color(0.42, 0.22, 0.16), 0.86, 0.82],                      # the inside of a living thing
}

var world: Node2D
var on_her := Color.BLACK                # what falls on her from what is not a lamp
var _view: SubViewport
var _spots: Array[Sprite2D] = []
var _cone: Polygon2D
var _behind: Array[Polygon2D] = []       # what a pillar keeps from the light
var _soft: GradientTexture2D
var _used := 0
var _lens: ShaderMaterial
var _floor := 2.0
var _place: Array = [Color.WHITE, 0.0, 0.0]
var _time := 0.0


func _ready() -> void:
	_view = SubViewport.new()
	_view.size = SIZE
	_view.use_hdr_2d = true
	_view.disable_3d = true
	_view.transparent_bg = false
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.world_2d = World2D.new()
	add_child(_view)
	var black := ColorRect.new()                                          # the ground colour of a viewport is that of the forest
	black.color = Color.BLACK
	black.size = Vector2(1e6, 1e6)
	black.position = -black.size * 0.5
	_view.add_child(black)
	var g := Gradient.new()                                               # as light falls off: quickly at first, then for a long way
	g.offsets = PackedFloat32Array([0.0, 0.10, 0.24, 0.45, 0.70, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.80), Color(1, 1, 1, 0.46), Color(1, 1, 1, 0.19), Color(1, 1, 1, 0.055), Color(1, 1, 1, 0.0)])
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.width = 128
	_soft.height = 128
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	_cone = Polygon2D.new()
	_cone.material = _add()
	_view.add_child(_cone)
	RenderingServer.global_shader_parameter_set(&"light_map", _view.get_texture())
	RenderingServer.global_shader_parameter_set(&"light_on", 1.0)
	_place = PLACES.get(StringName(str(world.get(&"key"))), _place)
	var v := world.get_node_or_null(^"Lens/Vignette") as ColorRect
	if v != null: _lens = v.material


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"light_on", 0.0)
	RenderingServer.global_shader_parameter_set(&"wall_on", 0.0)
	RenderingServer.global_shader_parameter_set(&"dusk", Color(1, 1, 1, 0))


static func _add() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


## A light, this frame only.
func shine(at: Vector2, reach: float, colour: Color, squeeze := 1.0) -> void:
	if colour.r + colour.g + colour.b < 0.01: return
	var on_screen := _view.canvas_transform * at
	var r := reach * _view.canvas_transform.x.x
	if on_screen.x < -r or on_screen.y < -r or on_screen.x > SIZE.x + r or on_screen.y > SIZE.y + r: return
	if _used == _spots.size():
		var s := Sprite2D.new()
		s.texture = _soft
		s.material = _spots[0].material if not _spots.is_empty() else _add()
		_view.add_child(s)
		_view.move_child(s, 1 + _used)                                    # under what keeps light away
		_spots.append(s)
	var q := _spots[_used]
	_used += 1
	q.show()
	q.position = at
	q.scale = Vector2(reach, reach * squeeze) / 64.0
	q.modulate = colour


func frame(delta: float, here: Dictionary) -> void:
	_time += delta
	_used = 0
	var seen := world.get_viewport_rect().size
	_view.canvas_transform = Transform2D().scaled(Vector2(SIZE) / seen) * world.get_viewport().canvas_transform
	for p: Dictionary in world.pools:
		if p.power > 0.02: shine(Vector2(p.x + 20.0, p.y - 40.0), p.half * 1.5, SUN * (0.52 * p.power * world.sunlight), 0.72)
	for i in world.lamps.size():
		var l: Dictionary = world.lamps[i]
		if l.power <= 0.02: continue
		var t: float = _time * 5.0 + i * 1.9                                    # a flame is never still, and never nervous
		shine(l.at, 620.0, (l.shine if l.has("shine") else FLAME) * (float(l.power) * (0.95 + 0.05 * sin(t) + 0.03 * sin(t * 2.3))))
	if world.has_method(&"lights"): for l: Array in world.lights(): shine(l[0], l[1], l[2])
	# she herself: a pale light, so that what is next to her is seen, and she before all of it (0.76)
	var calm: bool = world.get(&"silent") == true or world.get(&"director") != null
	if not calm: shine(world.traveller.between() + Vector2(0, -95), 330.0, HERS * (0.34 + 0.10 * clampf(world.traveller.velocity.length() / 430.0, 0.0, 1.0)))
	_wall = move_toward(_wall, 0.0 if world.get(&"silent") == true or world._land == null else 1.0, delta * 0.35) if _wall >= 0.0 else float(world._land != null)          # his scene is as it was
	RenderingServer.global_shader_parameter_set(&"wall_on", smoothstep(0.0, 1.0, _wall))
	_watcher()
	for i in range(_used, _spots.size()): _spots[i].hide()
	# shadows have the colour of the air that is away from the sun, over that of the place
	var air: Color = here.away
	var most := maxf(0.05, maxf(air.r, maxf(air.g, air.b)))
	var hue: Color = (_place[0] as Color).lerp(Color(air.r / most, air.g / most, air.b / most) * 0.55, 0.22)
	# where there is little light already the shadows stay open: a storm on a telephone in the sun has to be seen
	var day := smoothstep(0.26, 0.62, (here.near as Color).get_luminance())
	RenderingServer.global_shader_parameter_set(&"dusk", Color(hue.r, hue.g, hue.b, float(_place[1]) * lerpf(0.56, 1.0, day)))
	if _lens == null: return
	var y: float = (world.get_viewport().canvas_transform * Vector2(0.0, maxf(world._height, world.traveller.position.y - 240.0))).y / seen.y
	y = maxf(y, 0.40)
	_floor = lerpf(_floor, y, 1.0 - exp(-5.0 * delta)) if delta > 0.0 and _floor < 1.9 else y
	var free: bool = world.get(&"director") != null or world.still or world.focus != Vector2.INF or world.traveller.swimming                # a look at something else, and deep water, are not earth
	_deep = move_toward(_deep, 0.0 if free else 1.0, maxf(delta, 0.0) * 0.8) if delta > 0.0 else (0.0 if free else 1.0)
	_lens.set_shader_parameter(&"floor_at", _floor)
	_lens.set_shader_parameter(&"deep", float(_place[2]) * _deep * lerpf(0.72, 1.0, day))
	_lens.set_shader_parameter(&"shade", Color(hue.r, hue.g, hue.b) * 0.30)


var _deep := 1.0
var _wall := -1.0


# ------------------------------------------------------------------ the eye

## Its light comes out of its eye and falls on what stands there. What she can hide behind throws a shadow away from it.
func _watcher() -> void:
	on_her = Color.BLACK
	_cone.hide()
	for b in _behind: b.hide()
	var it: Variant = world.get(&"watcher")
	if not it is Node2D or not (it as Node2D).visible or it.distant: return
	var open: float = smoothstep(0.7, 1.0, it.woken) * (1.0 - it._shut * 0.8) * (1.0 - it.dark)
	var wakes: float = clampf(it.stirs * 1.6 * (1.0 - smoothstep(0.0, 1.0, it.woken)), 0.0, 1.0)
	if maxf(open, wakes) < 0.02: return
	var tint := Color(0.86, 0.80, 0.52).lerp(Color(1.25, 0.42, 0.18), it.alarm)
	shine(it._head, 520.0, tint * (0.62 * maxf(open, wakes * 0.8)))
	if open < 0.02: return
	var ground: float = world.on_land(clampf(it.beam_x, it.from, it.to))
	var a: Vector2 = it._head
	_cone.polygon = PackedVector2Array([a + Vector2(-16, 0), a + Vector2(16, 0), Vector2(it.beam_x + 270.0, ground + 60.0), Vector2(it.beam_x + 120.0, ground + 90.0), Vector2(it.beam_x - 120.0, ground + 90.0), Vector2(it.beam_x - 270.0, ground + 60.0)])
	var c := tint * (0.52 * open)
	_cone.vertex_colors = PackedColorArray([c, c, c * 0.10, c * 0.95, c * 0.95, c * 0.10])
	_cone.show()
	shine(Vector2(it.beam_x, ground - 10.0), 430.0, tint * (0.80 * open), 0.62)
	var i := -1
	for p: Vector2 in it.covers:
		if absf(p.x - it.beam_x) > 560.0: continue
		i += 1
		if i >= _behind.size():
			var b := Polygon2D.new()
			_view.add_child(b)
			_behind.append(b)
		var foot: float = world.on_land(p.x)
		var top := Vector2(p.x - signf(p.x - a.x) * p.y * 0.55, foot - 590.0)
		var way := signf(p.x - a.x) if absf(p.x - a.x) > 30.0 else 1.0
		var far := top + (top - a) / maxf(60.0, top.y - a.y) * 420.0                      # where the light that just passes over it comes down
		far.x = clampf(far.x, p.x - 900.0, p.x + 900.0)
		_behind[i].polygon = PackedVector2Array([top, Vector2(p.x + way * p.y * 0.6, foot - 590.0), far, Vector2(p.x + way * p.y * 0.4, foot + 90.0)])
		_behind[i].color = Color(0.0, 0.0, 0.0, 0.82)
		_behind[i].show()
	var she: Vector2 = world.traveller.position
	if absf(she.x - it.beam_x) < 300.0 and not it.hidden(she.x): on_her = tint * (0.34 * open * (1.0 - smoothstep(120.0, 300.0, absf(she.x - it.beam_x))))
