# No class_name on purpose: see bloom.gd.
extends CanvasLayer
## From one place to the next (0.86): the picture goes behind the dark near trees of the forest, and comes out from behind them somewhere else. While the next place is made ready the
## golden petal drifts there, as it always did. journey.gd builds one for every change; covered() is true as soon as nothing can be seen any more.

const INK := Color(0.012, 0.018, 0.016)
const COVER := 1.45                      # seconds
const LEAVE := 2.1
## What stands at the edge of the dark: picture, px of its middle before that edge, px from the top, size, how much faster it passes, turned over. For a picture 1080 high.
## The first ones stand on the edge itself and hide it: nowhere may one see where the dark begins as a line.
const EDGE := [
	["golden/trunk_g_plain", -210.0, -300.0, 1.06, 1.0, true], ["golden/trunk_e_plain", 10.0, -300.0, 1.08, 1.0, false], ["golden/canopy_a", 60.0, -380.0, 0.86, 1.0, false], ["golden/bush_0", 20.0, 745.0, 1.5, 1.0, false],
	["golden/trunk_d_plain", 480.0, -330.0, 0.90, 1.10, true], ["golden/fern_0", 420.0, 850.0, 1.3, 1.14, true], ["golden/canopy_b", 760.0, -430.0, 0.80, 1.16, true],
	["golden/trunk_i_plain", 980.0, -420.0, 0.92, 1.24, false], ["golden/bush_1", 930.0, 900.0, 1.0, 1.28, true], ["golden/bush_0", 1380.0, 960.0, 0.8, 1.4, false]]

var bud: Sprite2D
var _all := Control.new()
var _slab := ColorRect.new()
var _near: Array = []                    # [sprite, its place, how much faster, -1 before or 1 behind the dark]
var _age := 0.0
var _gone := -1.0                        # seconds since it began to leave
var _plain := false
var _petal := Control.new()


func _init() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_all.set_anchors_preset(Control.PRESET_FULL_RECT)
	_all.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_all)
	_slab.color = INK
	_slab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_all.add_child(_slab)
	var ink := ShaderMaterial.new()
	ink.shader = load("res://shaders/passing.gdshader")
	for side: float in [-1.0, 1.0]:
		for e: Array in EDGE:
			var art := load("res://assets/environment/%s.webp" % e[0]) as Texture2D
			if art == null: continue
			var s := Sprite2D.new()
			s.texture = art
			s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			s.material = ink
			s.centered = false
			s.flip_h = e[5] != (side > 0.0)
			s.scale = Vector2.ONE * e[3]
			_all.add_child(s)
			_near.append([s, Vector2(e[1], e[2]), e[4], side, art.get_width() * float(e[3])])
	_petal.set_anchors_preset(Control.PRESET_CENTER)
	_petal.modulate.a = 0.0
	_all.add_child(_petal)
	var gold := load("res://assets/environment/golden/petal_gold.webp") as Texture2D
	if gold != null:
		bud = Sprite2D.new()
		bud.texture = gold
		bud.scale = Vector2.ONE * 0.35
		_petal.add_child(bud)


func _ready() -> void: _lay()


func covered() -> bool: return _age >= COVER


func at_once() -> void:
	_age = maxf(_age, COVER)
	_lay()


## The new place stands behind it. plain: that one opens out of the dark by itself.
func go_on(plain: bool) -> void:
	_gone = 0.0
	_plain = plain


func _process(delta: float) -> void:
	delta = minf(delta, 0.05) / maxf(Engine.time_scale, 0.1)          # the long picture in which a level is made must not swallow the way
	if _gone < 0.0: _age += delta
	else: _gone += delta
	_petal.modulate.a = move_toward(_petal.modulate.a, 1.0 if covered() and _gone < 0.0 and _age > COVER + 0.25 else 0.0, delta * (1.6 if _gone < 0.0 else 3.2))
	_petal.position += Vector2(9.0 * sin(_age * 1.1), 5.0 * sin(_age * 1.7)) * delta * 3.0
	_lay()
	if _gone > (0.6 if _plain else LEAVE) and _gone > 0.0: queue_free()


func _lay() -> void:
	var view := Vector2(1920, 1080) if not is_inside_tree() else get_viewport().get_visible_rect().size
	var k := view.y / 1080.0
	if _plain: _all.modulate.a = 1.0 - smoothstep(0.0, 0.55, _gone)
	var edge := 1900.0 * k                                                # how far the trees reach beyond the dark
	# 1: to the right of the picture, 0: over it, -1: to the left of it
	var at := 1.0 - ease(clampf(_age / COVER, 0.0, 1.0), -1.55) if _gone < 0.0 or _plain else -ease(clampf(_gone / LEAVE, 0.0, 1.0), -1.55)
	var x := at * (view.x + edge)
	_slab.position = Vector2(x, -40.0)
	_slab.size = Vector2(view.x, view.y + 80.0)
	for n: Array in _near:
		var s: Sprite2D = n[0]
		var away: float = x * (1.0 + (n[2] - 1.0) * 0.9)                                       # the nearer, the faster
		var p: Vector2 = n[1] * k
		s.scale = Vector2.ONE * (float(n[4]) / s.texture.get_width()) * k
		s.position = Vector2((away - p.x if n[3] < 0.0 else view.x + away + p.x) - n[4] * k * 0.5, p.y)
		s.visible = s.position.x < view.x + 60.0 and s.position.x + n[4] * k > -60.0
