extends CanvasLayer
## Leaves so close to the eye that they are only soft dark shapes: from below and from above, at the edges of the picture and never before her (0.70).
## They hang in the glass, not in the land: their place on the screen follows the camera sideways, faster than the ground does, and their height is the edge of the picture itself.
## So every screen, long or short, is framed, and no level has to know of it. World.gd makes one.

const NEARER := 1.55                    # how much faster than the ground they pass
const STEP := 1240.0                    # one place for a leaf in so many px of its own way
const SETS := {
	wood = {low = [&"fronds_0", &"fronds_1"], high = [&"boughs_0", &"boughs_1"]},
	bamboo = {low = [&"fronds_1", &"fronds_0"], high = [&"sprays_0", &"sprays_1"]},
	open = {low = [&"dry_0", &"dry_1"], high = []},
	bare = {low = [&"dry_0", &"fronds_1"], high = [&"twigs_0", &"twigs_1"]},
}
const SIZE := {&"fronds_0": Vector2(1300, 760), &"fronds_1": Vector2(1300, 760), &"boughs_0": Vector2(1400, 700), &"boughs_1": Vector2(1400, 700), &"sprays_0": Vector2(1300, 640), &"sprays_1": Vector2(1300, 640), &"dry_0": Vector2(1100, 620), &"dry_1": Vector2(1100, 620), &"twigs_0": Vector2(1700, 980), &"twigs_1": Vector2(1700, 980)}

var world: Node2D
var kind := &"wood"
var much := 1.0                         # 0: none. A chapter may take them away
var _shown := 1.0
var _leaves := {}                       # "row/number": Sprite2D
var _time := 0.0


## Nothing dark is ever before her: what she comes behind grows thin until she is out again. 0.10..1
func _clear(s: Sprite2D, delta: float) -> float:
	var at: Vector2 = s.get_global_transform_with_canvas().affine_inverse() * (world.traveller.get_global_transform_with_canvas() * Vector2(0, -100))
	var box := s.get_rect()
	var out := Vector2(maxf(maxf(box.position.x - at.x, at.x - box.end.x), 0.0), maxf(maxf(box.position.y - at.y, at.y - box.end.y), 0.0)) * s.get_global_transform_with_canvas().get_scale().abs()
	var want := lerpf(0.10, 1.0, smoothstep(10.0, 150.0, out.length()))
	var is_: float = s.get_meta(&"clear", want)
	is_ = lerpf(is_, want, 1.0 - exp(-(9.0 if want < is_ else 2.5) * delta))
	s.set_meta(&"clear", is_)
	return is_


func _ready() -> void:
	layer = 4


func _process(delta: float) -> void:
	_time += delta
	if world.get("director") != null: _shown = 0.0; visible = false; return          # a story is told on the wall: nothing stands before it
	var camera: Camera2D = world.camera
	var view := get_viewport().get_visible_rect().size
	var goal := much * (0.0 if world.traveller.head_under else 1.0)
	_shown = lerpf(_shown, goal, 1.0 - exp(-2.2 * delta))
	visible = _shown > 0.01
	if not visible: return
	var u := view.y / 1080.0
	var slide: float = camera.position.x * NEARER * camera.zoom.x * u
	var ink := (world.mood(camera.position.x).away as Color) * 0.16
	ink.a = 0.96 * _shown
	var used := {}
	for row in 2:
		var names: Array = SETS[kind].high if row == 0 else SETS[kind].low
		if names.is_empty(): continue
		var step := STEP * u * (1.35 if row == 0 else 1.0)
		var from := int(floor((slide - view.x * 0.5) / step)) - 1
		for i in range(from, from + int(view.x / step) + 4):
			var r := fposmod(sin(float(i) * 12.9898 + row * 78.233) * 43758.5453, 1.0)
			if r < (0.50 if row == 0 else 0.24): continue                                              # sometimes there is none
			var x := (float(i) + 0.5 + (r - 0.62) * 0.7) * step - slide + view.x * 0.5
			# before the middle they sink out of the picture: she is there
			var middle := 1.0 - smoothstep(0.12, 0.36, absf(x / view.x - 0.5))
			var key := "%d/%d" % [row, i]
			used[key] = true
			var s: Sprite2D = _leaves.get(key)
			var which: StringName = names[i & 1]
			if s == null:
				s = Sprite2D.new()
				s.texture = load("res://assets/environment/front/%s.webp" % which)
				s.flip_h = r > 0.62
				add_child(s)
				_leaves[key] = s
			var size: Vector2 = SIZE[which] * u * (0.66 + 0.26 * r)
			s.scale = Vector2.ONE * (SIZE[which].x + 144.0) / s.texture.get_width() * u * (0.66 + 0.26 * r)
			s.modulate = Color(ink, ink.a * _clear(s, delta))
			s.rotation = sin(_time * 0.5 + i * 1.7) * 0.012 + sin(_time * 1.3 + i) * 0.005
			if row == 1: s.position = Vector2(x, view.y + size.y * (-0.17 + 0.66 * middle))
			else: s.position = Vector2(x, size.y * (0.27 - 0.70 * middle))
	# the boughs that hang in the land before her step aside for her in the same way
	for l: Node2D in world._layers:
		if float(l.get_meta(&"depth")) >= 0.0: continue
		for s: Node in l.get_children():
			if not s is Sprite2D: continue
			var paint := (s as Sprite2D).material as ShaderMaterial
			if paint != null and paint.get_shader_parameter(&"toned") != 1.0: paint.set_shader_parameter(&"toned", 1.0)          # or it would not take the fading
			(s as Sprite2D).self_modulate.a = _clear(s, delta)
	for key: String in _leaves.keys():
		if not used.has(key):
			(_leaves[key] as Sprite2D).queue_free()
			_leaves.erase(key)
