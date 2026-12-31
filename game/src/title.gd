extends Node2D
## The title screen: the girl at the foot of the Mahua with one of its flowers, behind a few words to choose from. The picture, the lettering and the
## stroke of paint are the lead's (art/reference/title_screen.png, made ready by art/studio/title.py).

const ART := "res://assets/ui/title/"
const SEEN := Vector2(1846, 852)         # the size the picture was drawn in: everything stands where it stands there
const K := 1080.0 / 852.0
var _menu := Menu.new()
var _night := ColorRect.new()
var _name: Node2D
var _dark := ColorRect.new()
var _forest := Sprite2D.new()
var _shine := Sprite2D.new()
var _time := 0.0


func _ready() -> void:
	Engine.time_scale = 1.0
	_forest.texture = load(ART + "forest.webp")
	_forest.centered = false
	add_child(_forest)
	_breathe()
	get_viewport().size_changed.connect(_fit)
	_fit()
	var paper := CanvasLayer.new()
	paper.layer = 10
	add_child(paper)
	_night.color = Color(0.02, 0.03, 0.02, 0.0)
	_night.set_anchors_preset(Control.PRESET_FULL_RECT)
	_night.anchor_right = 0.80
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night.material = _soft_edge()
	paper.add_child(_night)
	_name = Node2D.new()
	paper.add_child(_name)
	for p: Array in [["name", Vector2(112, 130)], ["ornament", Vector2(215, 306)]]:
		var s := Sprite2D.new()
		s.texture = load(ART + p[0] + ".webp")
		s.centered = false
		s.position = (p[1] as Vector2) * K
		s.scale = Vector2.ONE * K
		_name.add_child(s)
	_menu.align = HORIZONTAL_ALIGNMENT_LEFT
	_menu.room = 890.0
	_menu.first_size = 38
	_menu.tight = 12
	_menu.plain = false
	_menu.stroke = load(ART + "stroke.webp")
	_menu.stroke_from = Vector2(-76.0 * K, 0.0)
	_menu.stroke_scale = K
	_menu.position = Vector2(208.0 * K, FIRST)
	_menu.closed.connect(func() -> void: _menu.open(_first))
	_menu.shown.connect(_make_room)
	paper.add_child(_menu)
	_menu.open(_first)
	if not Journey.thanks.is_empty(): _menu.open(_goodbye)
	if Journey.demo:
		var l := Label.new()
		l.text = "Demo"
		_menu._dress(l, 40, Menu.LIT)
		l.position = Vector2(620, 330)
		_name.add_child(l)
	_dark.color = Color(0.02, 0.03, 0.02)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(_dark)
	create_tween().tween_property(_dark, ^"color:a", 0.0, 1.8)
	for n: String in ["FallingLeaves", "Pollen"]:                    # "Leaves and dust in the air" counts here too
		var p := _forest.get_node(n) as CPUParticles2D
		p.amount = maxi(1, int(p.amount * [0.0, 0.45, 1.0][Graphics.now.specks]))
		p.visible = Graphics.now.specks > 0
	Sound.bed(&"theme", 1.25)
	Sound.bed(&"forest", 0.22)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_dark.color.a = 0.0
			await get_tree().create_timer(4.0).timeout
			Snapshot.save(get_viewport(), arg.get_slice("=", 1))
			get_tree().quit()


## The picture covers the whole screen. A narrower one loses some of its right side, and on the left just so much that the leaves stay clear of the title.
func _fit() -> void:
	var view := get_viewport_rect().size
	var k := maxf(view.x / SEEN.x, view.y / SEEN.y)
	_forest.scale = Vector2.ONE * k
	_forest.position = Vector2(-minf(SEEN.x * k - view.x, maxf(0.0, 600.0 * k - 745.0)), (view.y - SEEN.y * k) * 0.5)


## What moves in it: petals coming down through the light, dust in the light, and the light itself, very slowly.
func _breathe() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	_shine.texture = soft
	_shine.material = add
	_shine.position = Vector2(1010, 400)
	_shine.scale = Vector2(15.0, 10.0)
	_shine.rotation = 0.35
	_forest.add_child(_shine)
	var life := Gradient.new()
	life.offsets = PackedFloat32Array([0.0, 0.12, 0.8, 1.0])
	life.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	for i in 2:
		var p := CPUParticles2D.new()
		p.name = ["FallingLeaves", "Pollen"][i]
		p.texture = load("res://assets/environment/golden/petal.webp") if i == 0 else soft
		p.amount = [9, 46][i]
		p.lifetime = [11.0, 8.0][i]
		p.preprocess = p.lifetime
		p.position = [Vector2(1040, 150), Vector2(1010, 430)][i]
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = [Vector2(290, 90), Vector2(330, 260)][i]
		p.direction = Vector2(-0.4, 1.0)
		p.spread = [16.0, 180.0][i]
		p.gravity = Vector2(-1.5, 2.0) if i == 0 else Vector2.ZERO
		p.initial_velocity_min = [22.0, 2.0][i]
		p.initial_velocity_max = [40.0, 9.0][i]
		p.angle_max = 360.0 if i == 0 else 0.0
		p.angular_velocity_min = -50.0 if i == 0 else 0.0
		p.angular_velocity_max = 50.0 if i == 0 else 0.0
		p.scale_amount_min = [0.18, 0.016][i]
		p.scale_amount_max = [0.30, 0.050][i]
		p.color = [Color(1.0, 0.90, 0.66, 0.85), Color(1.0, 0.80, 0.42, 0.55)][i]
		p.color_ramp = life
		if i == 1: p.material = add
		_forest.add_child(p)


func _process(delta: float) -> void:
	_time += delta
	_shine.modulate = Color(1.0, 0.76, 0.36, 0.045 + 0.030 * sin(_time * 0.55) + 0.012 * sin(_time * 1.27))


const FIRST := 418.0 * K - 26.0          # so that the first word stands where it stands in the picture


## The first page stands under the name of the game. Every page behind it has the whole height, on a darker ground: the words have to be read.
func _make_room() -> void:
	var deep := _menu.depth() > 1
	_menu.position = Vector2(208.0 * K, 110.0 if deep else FIRST) if _menu.own == null else Vector2(136.0 if Controls.touch else 70.0, (get_viewport_rect().size.y - 1080.0) * 0.5)          # beside the hole of a camera on a telephone
	_name.visible = not deep
	create_tween().tween_property(_night, ^"color:a", 0.80 if deep else 0.0, 0.25)


func _soft_edge() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item; void fragment() { COLOR.a *= 1.0 - smoothstep(0.35, 1.0, UV.x); }"
	return m


## The end of the demo: thanks, and what is still hidden in the forest.
func _goodbye() -> Array:
	var t: Dictionary = Journey.thanks
	return [["Thank you for walking with her."], ["The journey goes on."],
		["Flowers %d / %d    Songs %d / %d" % (t.flowers + t.songs)],
		["Back to the forest", func() -> void: Journey.thanks = {}; _menu.back()]]


func _first() -> Array:
	var page: Array = []
	if Journey.started(): page.append(["Continue", _leave.bind(func() -> void: Journey.go(Journey.current()))])
	page.append(["New Journey", _menu.open.bind(_menu.sure.bind("This replaces the journey you have begun.", "Begin anew", _leave.bind(Journey.new_journey))) if Journey.started() else _leave.bind(Journey.new_journey)])
	if not Journey.demo: page.append(["Chapters", _menu.open.bind(_chapters)])
	page.append(["Settings", _menu.open.bind(_menu.settings)])
	page.append(["Leave", func() -> void: get_tree().quit()])
	return page


func _chapters() -> Control:
	var list: Control = (load("res://src/chapter_list.gd") as GDScript).new()
	list.set(&"menu", _menu)
	list.set(&"take", func(level: String) -> void: _leave(Journey.go.bind(level, true)))
	return list


func _leave(then: Callable) -> void:
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Sound.silence()
	var t := create_tween()
	t.tween_property(_dark, ^"color:a", 1.0, 0.8)
	await t.finished
	then.call()


func _input(event: InputEvent) -> void:
	if (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")) and _menu.depth() > 1:
		get_viewport().set_input_as_handled()
		_menu.back()
