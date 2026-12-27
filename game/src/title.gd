extends Node2D
## The title screen: the Mahua in bloom behind a few words to choose from.

var _menu := Menu.new()
var _name: VBoxContainer
var _dark := ColorRect.new()


func _ready() -> void:
	var glade: Node = (load("res://scenes/golden.tscn") as PackedScene).instantiate()
	glade.set(&"showcase", true)
	add_child(glade)
	var paper := CanvasLayer.new()
	paper.layer = 10
	add_child(paper)
	var shade := TextureRect.new()
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.set_color(0, Color(0.02, 0.03, 0.02, 0.80))
	ramp.gradient.set_color(1, Color(0.02, 0.03, 0.02, 0.0))
	ramp.fill_to = Vector2(0.62, 0.0)
	shade.texture = ramp
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(shade)
	_name = VBoxContainer.new()
	_name.position = Vector2(120, 130)
	_name.add_theme_constant_override(&"separation", -26)
	paper.add_child(_name)
	for line: String in ["The Last", "Mahua Tree"]:
		var l := Label.new()
		l.text = line
		_menu._dress(l, 128, Menu.CREAM)
		_name.add_child(l)
	_menu.align = HORIZONTAL_ALIGNMENT_LEFT
	_menu.position = Vector2(124, 500)
	_menu.closed.connect(func() -> void: _menu.open(_first))
	paper.add_child(_menu)
	_menu.open(_first)
	if not Journey.thanks.is_empty(): _menu.open(_goodbye)
	if Journey.demo:
		var l := Label.new()
		l.text = "Demo"
		_menu._dress(l, 40, Menu.LIT)
		_name.add_child(l)
	_dark.color = Color(0.02, 0.03, 0.02)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(_dark)
	create_tween().tween_property(_dark, ^"color:a", 0.0, 1.8)
	Sound.bed(&"theme", 0.9)                               # "By the Fire" (art/studio/theme.py): the only music outside the opening
	Sound.bed(&"forest", 0.22)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_dark.color.a = 0.0
			(glade as ForestWorld).screenshot(arg.get_slice("=", 1))


## The end of the demo: thanks, and what is still hidden in the forest.
func _goodbye() -> Array:
	var t: Dictionary = Journey.thanks
	return [["Thank you for walking with her."], ["The journey goes on."],
		["Flowers %d / %d    Songs %d / %d" % (t.flowers + t.songs)],
		["Back to the forest", func() -> void: Journey.thanks = {}; _menu.back()]]


func _first() -> Array:
	var page: Array = []
	if Journey.started(): page.append(["Continue", _leave.bind(func() -> void: Journey.go(Journey.current()))])
	page.append(["New journey", _menu.open.bind(_menu.sure.bind("This replaces the journey you have begun.", "Begin anew", _leave.bind(Journey.new_journey))) if Journey.started() else _leave.bind(Journey.new_journey)])
	if not Journey.demo: page.append(["Chapters", _menu.open.bind(_chapters)])
	page.append(["Settings", _menu.open.bind(_menu.settings)])
	page.append(["Leave", func() -> void: get_tree().quit()])
	return page


func _chapters() -> Array:
	var page: Array = [["Chapters, each from its beginning"], ["Watch the opening", _leave.bind(func() -> void: Journey.play_opening = true; Journey.go("chapter1", true))]]
	for c: Array in Journey.CHAPTERS: page.append([c[1], _leave.bind(Journey.go.bind(c[0], true))])
	page.append(["Back", _menu.back])
	return page


func _leave(then: Callable) -> void:
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Sound.silence()
	var t := create_tween()
	t.tween_property(_dark, ^"color:a", 1.0, 0.8)
	await t.finished
	then.call()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and _menu.depth() > 1:
		get_viewport().set_input_as_handled()
		_menu.back()
