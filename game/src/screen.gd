# No class_name on purpose: see bloom.gd.
extends Node
## How many pixels are drawn, and how they reach the glass. The game always believes that its picture is 1080 units high; here the renderer
## is told to draw it with fewer or more pixels, and one last step (shaders/screen.gdshader) lays it on the screen smoothly.
## Belongs to Journey, which knows the settings.

var lines := 0                           # height of the picture in pixels. 0: exactly the pixels of the window
var bright := 1.0
var _glass: RID                          # a viewport of the renderer's own, the only one that is shown
var _canvas: RID
var _sheet: RID
var _paint := ShaderMaterial.new()
var _drawn := Vector2i.ZERO
var _said := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	_paint.shader = load("res://shaders/screen.gdshader")
	get_tree().root.size_changed.connect(func() -> void: _said = "")


func plain() -> bool: return lines == 0 and is_equal_approx(bright, 1.0)
func picture() -> Vector2i: return _drawn if _drawn != Vector2i.ZERO else get_tree().root.size


func apply(new_lines: int, new_bright: float) -> void:
	lines = new_lines
	bright = new_bright
	_said = ""
	if is_inside_tree(): _lay()


func _process(_delta: float) -> void: _lay()


## Does something only when the window or a setting has changed.
func _lay() -> void:
	if DisplayServer.get_name() == "headless": return
	var root := get_tree().root
	var now := "%s %s %s" % [root.size, lines, bright]
	if now == _said: return
	_said = now
	var me := root.get_viewport_rid()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if lines == 0 else Window.CONTENT_SCALE_MODE_VIEWPORT
	if plain():
		if _glass.is_valid(): _away()
		_drawn = Vector2i.ZERO
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED                # makes the window take its own picture back
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		return
	if lines > 0:
		var seen := root.get_visible_rect().size
		var by := lines / seen.y
		_drawn = Vector2i((seen * by).round())
		RenderingServer.viewport_set_size(me, _drawn.x, _drawn.y)
		RenderingServer.viewport_set_global_canvas_transform(me, Transform2D().scaled(Vector2(_drawn) / seen))
	else:
		_drawn = Vector2i.ZERO
		RenderingServer.viewport_set_global_canvas_transform(me, Transform2D())
	if not _glass.is_valid():
		_glass = RenderingServer.viewport_create()
		_canvas = RenderingServer.canvas_create()
		_sheet = RenderingServer.canvas_item_create()
		RenderingServer.viewport_set_active(_glass, true)
		RenderingServer.viewport_attach_canvas(_glass, _canvas)
		RenderingServer.canvas_item_set_parent(_sheet, _canvas)
		RenderingServer.canvas_item_set_material(_sheet, _paint.get_rid())
		RenderingServer.canvas_item_set_default_texture_filter(_sheet, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR)
		RenderingServer.viewport_set_disable_3d(_glass, true)
		RenderingServer.viewport_set_parent_viewport(me, _glass)                    # ours is drawn first, then laid on the glass
	var size := root.size
	RenderingServer.viewport_set_size(_glass, size.x, size.y)
	RenderingServer.viewport_attach_to_screen(me, Rect2(), DisplayServer.INVALID_WINDOW_ID)
	RenderingServer.viewport_attach_to_screen(_glass, Rect2(Vector2.ZERO, size), DisplayServer.MAIN_WINDOW_ID)
	RenderingServer.canvas_item_clear(_sheet)
	RenderingServer.canvas_item_add_texture_rect(_sheet, Rect2(Vector2.ZERO, size), RenderingServer.viewport_get_texture(me))
	_paint.set_shader_parameter(&"bright", bright)
	_paint.set_shader_parameter(&"linear", root.use_hdr_2d and RenderingServer.get_current_rendering_method() != "gl_compatibility")
	_paint.set_shader_parameter(&"crisp", clampf(1.0 - float(lines) / size.y, 0.0, 0.5) * 1.2 if lines > 0 else 0.0)


func _away() -> void:
	var me := get_tree().root.get_viewport_rid() if is_inside_tree() else RID()
	if me.is_valid():
		RenderingServer.viewport_set_parent_viewport(me, RID())
		RenderingServer.viewport_set_global_canvas_transform(me, Transform2D())
	for r: RID in [_sheet, _canvas, _glass]: RenderingServer.free_rid(r)
	_glass = RID()


func _exit_tree() -> void: if _glass.is_valid(): _away()
