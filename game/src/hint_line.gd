# No class_name on purpose: see bloom.gd.
extends Control
## What to press, in bold: the keys as golden caps, the words beside them, on a soft dark ground. Everything in the game that names a button is written by this.
## In the text a key stands in square brackets: "Hold [Space] in the air". Five spaces or more part two hints. The cap goes down now and then, as a finger would press it.

const CREAM := Color(1.0, 0.94, 0.80)
const GOLD := Color(1.0, 0.73, 0.30)
const LIP := Color(0.60, 0.34, 0.10)
const INK := Color(0.10, 0.055, 0.02)
const GROUND := Color(0.045, 0.032, 0.020, 0.36)

var size_of := 40 if Controls.touch else 32                # (58 and 46 until 0.66: they stood in the way)
var widest := 1500.0                     # px: a longer text goes on two lines
var keys: PackedStringArray = []         # what it names now; touch.gd lights those buttons
var text := "":
	set(v):
		if v == text: return
		text = v
		_read()
var _lines: Array = []                   # each [[text, is a key, x, width], ...]
var _wide: PackedFloat32Array = []
var _bold := FontVariation.new()
var _ground := StyleBoxFlat.new()
var _cap := StyleBoxFlat.new()
var _time := 0.0
var _hold := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bold.base_font = load("res://assets/fonts/Alegreya.ttf")
	_bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
	_ground.bg_color = GROUND
	_ground.set_corner_radius_all(18)
	_ground.shadow_color = Color(GROUND, 0.16)
	_ground.shadow_size = 14
	_cap.bg_color = GOLD
	_cap.border_color = LIP
	_cap.set_corner_radius_all(8)


## The same words without the marks, for a page that only lists them.
static func plain(words: String) -> String: return words.replace("[", "").replace("]", "")


func _read() -> void:
	keys.clear()
	_hold = text.contains("old [")
	var bits: Array = []
	var rest := text
	while rest != "":
		var a := rest.find("[")
		var b := rest.find("]", a)
		if a < 0 or b < 0: a = rest.length()
		var gap := false
		for w: String in rest.left(a).replace("     ", " \t ").split(" ", false):
			if w == "\t": gap = true; continue
			if w == "": continue
			bits.append([w.strip_edges(), false, gap, rest.left(a).ends_with(" ")])
			gap = false
		if a >= rest.length(): break
		var key := rest.substr(a + 1, b - a - 1)
		keys.append(key)
		bits.append([key, true, gap, false])
		rest = rest.substr(b + 1)
	# as few lines as will do, about equally long
	var space := size_of * 0.27
	var all := 0.0
	for q: Array in bits:
		q.append(_bold.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of).x + (size_of * 0.72 if q[1] else 0.0))
		all += q[4] + space
	var limit := all / ceilf(all / widest) + size_of * 2.0 if all > widest else INF
	_lines = [[]]
	_wide = [0.0]
	for q: Array in bits:
		var line: Array = _lines[-1]
		var before := 0.0 if line.is_empty() else (size_of * 1.5 if q[2] else (space * 1.35 if q[1] or line[-1][1] else space))
		if q[0] in [",", ".", ":", "?", "!"] or q[0].left(1) in [",", ".", ":"]: before = 3.0
		elif not line.is_empty() and _wide[-1] + before + q[4] > limit:
			_lines.append([]); _wide.append(0.0); line = _lines[-1]; before = 0.0
		line.append([q[0], q[1], _wide[-1] + before, q[4]])
		_wide[-1] += before + q[4]
	var most := 0.0
	for w in _wide: most = maxf(most, w)
	custom_minimum_size = Vector2(most + size_of * 1.4, size_of * 1.50 * _lines.size() + size_of * 0.44)
	size = custom_minimum_size
	queue_redraw()


func _process(delta: float) -> void:
	if modulate.a < 0.01: _time = 0.0; return
	_time += delta
	if not keys.is_empty(): queue_redraw()


## 0 up, 1 pressed: a short press, or a long one where the button is to be held.
func _down() -> float:
	var t := fposmod(_time, 2.6)
	var long_ := 1.25 if _hold else 0.16
	return smoothstep(0.9, 0.98, t) * (1.0 - smoothstep(0.98 + long_, 1.10 + long_, t))


func _draw() -> void:
	if text == "": return
	draw_style_box(_ground, Rect2(Vector2.ZERO, size))
	var down := _down()
	for i in _lines.size():
		var x := (size.x - _wide[i]) * 0.5
		var base := size_of * (1.24 + 1.50 * i)
		for q: Array in _lines[i]:
			var at := Vector2(x + q[2], base)
			if not q[1]:
				draw_string_outline(_bold, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of, 5, Color(0, 0, 0, 0.62))
				draw_string(_bold, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of, CREAM)
				continue
			var lip := size_of * 0.13 * (1.0 - 0.8 * down)
			var sunk := size_of * 0.10 * down
			_cap.border_width_bottom = int(roundf(lip))
			_cap.bg_color = GOLD.lerp(Color(1.0, 0.86, 0.55), down)
			draw_style_box(_cap, Rect2(at.x, base - size_of * 0.98 + sunk, q[3], size_of * 1.34 - sunk))
			draw_string(_bold, at + Vector2(size_of * 0.36, sunk - 1.0), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of, INK)
