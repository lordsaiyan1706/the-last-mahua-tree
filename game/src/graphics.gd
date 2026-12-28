extends Node
## Everything about the picture that a player can choose: quality, resolution, window, brightness, light and effects, frames.
## user://settings.cfg, section "graphics", keeps it. How the pixels reach the glass: screen.gd.

const SETTINGS := "user://settings.cfg"
# what can be chosen. lines: how many rows of pixels are drawn, 0 as many as the screen has
const CHOICES := {
	lines = [540, 720, 900, 1080, 1440, 2160, 0],
	window = ["window", "borderless", "full"],
	bright = [0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4],
	glow = [false, true],
	air = [0, 1, 2],
	specks = [0, 1, 2],
	shake = [0.0, 0.5, 1.0],
	vsync = [false, true],
	limit = [30, 60, 90, 120, 144, 0],
	counter = [false, true],
}
const QUALITY := {
	low = {lines = 720, glow = false, air = 0, specks = 1},
	medium = {lines = 1080, glow = false, air = 1, specks = 2},
	high = {lines = 0, glow = true, air = 2, specks = 2},
	best = {lines = 2160, glow = true, air = 2, specks = 2},
}
const NAMES := {low = "low, fastest", medium = "medium", high = "high", best = "best, for strong computers", own = "my own"}
const WINDOWS := [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(2560, 1440), Vector2i(3440, 1440), Vector2i(3840, 2160)]

var now := {}                            # the present choice of each
var size := Vector2i.ZERO                # of the window, when it is a window. Zero: not chosen
var _glass: Node
var _count: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	now = usual()
	var f := ConfigFile.new()
	if f.load(SETTINGS) == OK:
		if not f.has_section("graphics") and f.has_section("picture"):               # chosen before there were so many things to choose
			if f.has_section_key("picture", "light"): now.merge(QUALITY.medium if f.get_value("picture", "light") else QUALITY.high, true)
			if f.has_section_key("picture", "fullscreen"): now.window = "full" if f.get_value("picture", "fullscreen") else "window"
		for k: String in now: if f.has_section_key("graphics", k) and CHOICES[k].has(f.get_value("graphics", k)): now[k] = f.get_value("graphics", k)
		size = f.get_value("graphics", "size", Vector2i.ZERO)
	_glass = (load("res://src/screen.gd") as GDScript).new()
	add_child(_glass)
	_glass.apply(now.lines, now.bright)
	_frames()
	if OS.get_cmdline_user_args().is_empty(): _window.call_deferred()


## What suits this device before anyone has chosen.
func usual() -> Dictionary:
	var u: Dictionary = {window = "full" if OS.has_feature("windows") else "window", bright = 1.0, shake = 1.0, vsync = true, limit = 60 if Controls.touch else 0, counter = false}
	u.merge(QUALITY.medium if Controls.touch else QUALITY.high)
	return u


func quality() -> String:
	for q: String in QUALITY: if QUALITY[q].keys().all(func(k: String) -> bool: return now[k] == QUALITY[q][k]): return q
	return "own"


## Goes to the next choice (by 1) or the one before (by -1), round and round.
func turn(what: String, by := 1) -> void:
	if what == "quality":
		var all: Array = QUALITY.keys()
		var at := all.find(quality())
		now.merge(QUALITY[all[posmod(at + by, all.size()) if at >= 0 else (all.size() - 2 if by > 0 else 0)]], true)
	elif what == "size":
		var fit := sizes()
		if fit.is_empty(): return
		var at := fit.find(get_window().size)
		if at < 0:                                         # the window was drawn by hand: to the nearest one in that direction
			at = fit.size() - 1 if by < 0 else 0
			for i in fit.size(): if fit[i].x > get_window().size.x: at = i if by > 0 else maxi(0, i - 1); break
		else: at = posmod(at + by, fit.size())
		size = fit[at]
	else:
		var of: Array = CHOICES[what]
		now[what] = of[posmod(of.find(now[what]) + by, of.size())]
	_do(what)
	keep()


func reset() -> void:
	now = usual()
	size = Vector2i.ZERO
	for what: String in ["quality", "window", "limit"]: _do(what)
	keep()


func keep() -> void:
	var f := ConfigFile.new()
	f.load(SETTINGS)
	for k: String in now: f.set_value("graphics", k, now[k])
	f.set_value("graphics", "size", size)
	f.save(SETTINGS)


func _do(what: String) -> void:
	match what:
		"window", "size": _window()
		"vsync", "limit", "counter": _frames()
		"shake": pass
		_:
			_glass.apply(now.lines, now.bright)
			dress(get_tree().current_scene)


# ------------------------------------------------------------------ the place she is in

## Light and effects of a place. Each veil of mist or light covers the whole picture once more: that is what costs the most.
func dress(place: Node) -> void:
	if place == null: return
	if not place.has_node(^"Environment"):                  # the title screen has its glade inside
		for c in place.get_children(): if c.has_node(^"Environment"): dress(c)
		return
	(place.get_node(^"Environment") as WorldEnvironment).environment.glow_enabled = now.glow
	for layer: String in ["Distance", "Far", "Near"]:
		if not place.has_node(layer): continue
		for n in place.get_node(layer).get_children():
			if not n is ColorRect: continue
			var needed: bool = (layer == "Far" and n.name.begins_with("Mist")) or (layer == "Near" and n.name.begins_with("Rays"))
			n.visible = now.air == 2 or (needed and (now.air == 1 or layer == "Far"))
	for n: String in ["Pollen", "FallingLeaves"]:           # fireflies are not touched: in some places she needs them
		var p := place.get_node_or_null(n) as CPUParticles2D
		if p == null: continue
		if not p.has_meta(&"all"): p.set_meta(&"all", p.amount)
		var many := maxi(1, int(p.get_meta(&"all") * [0.0, 0.45, 1.0][now.specks]))
		if p.amount != many: p.amount = many
		p.visible = now.specks > 0


# ------------------------------------------------------------------ window and frames

## Is the picture mixed in linear light? Then shaders that think in screen colours have to turn theirs.
func linear() -> bool: return get_tree().root.use_hdr_2d and RenderingServer.get_current_rendering_method() != "gl_compatibility"


## Can the game do anything with its window? Not on a phone, and not inside Godot's own window.
func has_window() -> bool: return not (OS.has_feature("mobile") or DisplayServer.get_name() == "headless" or in_godot())
func in_godot() -> bool: return Engine.is_embedded_in_editor() or get_window().is_embedded()
func fullscreen() -> bool: return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]


func toggle_fullscreen() -> void:
	now.window = "window" if now.window != "window" else "full"
	_window()
	keep()


func _window() -> void:
	if not has_window(): return
	var w := get_window()
	if now.window != "window":
		w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN if now.window == "full" else Window.MODE_FULLSCREEN
		return
	w.mode = Window.MODE_WINDOWED
	w.borderless = false
	var want := size if size != Vector2i.ZERO else Vector2i(1920, 1080)
	var room := DisplayServer.screen_get_usable_rect(w.current_screen)
	var frame := DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()
	# larger than the screen has room for would hide its lower edge, and the words of help with it (a laptop, a dock, a title bar)
	w.size = fitted(want, room.size - frame)
	w.position = room.position + (room.size - w.size - frame) / 2 + Vector2i(frame.x / 2, frame.y)


static func fitted(want: Vector2i, room: Vector2i) -> Vector2i:
	var by := minf(1.0, minf(float(room.x) / want.x, float(room.y) / want.y))
	return Vector2i(Vector2(want) * by) if by < 1.0 and room.x > 200 and room.y > 200 else want


## The sizes a window can have on this screen.
func sizes() -> Array:
	var room := DisplayServer.screen_get_usable_rect(get_window().current_screen).size
	return WINDOWS.filter(func(s: Vector2i) -> bool: return s.x <= room.x and s.y <= room.y)


func _frames() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if now.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = now.limit
	if now.counter and _count == null:
		var paper := CanvasLayer.new()
		paper.layer = 120
		add_child(paper)
		_count = Label.new()
		_count.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		_count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_count.position += Vector2(-26, 14)
		_count.add_theme_font_size_override(&"font_size", 26)
		_count.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.8))
		_count.add_theme_constant_override(&"outline_size", 8)
		paper.add_child(_count)
	if _count != null: _count.visible = now.counter


func _process(_delta: float) -> void:
	if _count != null and _count.visible and Engine.get_process_frames() % 15 == 0: _count.text = "%d" % int(Engine.get_frames_per_second())


# ------------------------------------------------------------------ in words

func say(what: String) -> String:
	var v: Variant = now.get(what)
	match what:
		"quality": return NAMES[quality()]
		"lines":
			var s: Vector2i = get_window().size
			if v == 0: return "%d × %d, the %s" % [s.x, s.y, "window" if has_window() and not fullscreen() else "screen"]
			return "%d × %d" % [roundi(float(s.x) / maxi(1, s.y) * v / 2.0) * 2 if s.x > s.y else roundi(v * 16.0 / 9.0), v]
		"window": return {"window": "window", "borderless": "full, without edges", "full": "full screen"}[v]
		"size": return "%d × %d" % [get_window().size.x, get_window().size.y]
		"bright": return "%d %%" % roundi(v * 100.0)
		"air": return ["little", "some", "all"][v]
		"specks": return ["none", "some", "all"][v]
		"shake": return ["off", "half", "on"][int(v * 2.0)]
		"limit": return "none" if v == 0 else "%d a second" % v
	return "on" if v else "off"
