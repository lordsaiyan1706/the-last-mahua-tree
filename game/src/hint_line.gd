# No class_name on purpose: see bloom.gd.
extends Control
## What to press, small and plain (0.83): the words on the picture itself, each key in a thin golden ring. Everything in the game that names a button is written by this.
## In the text a key stands in square brackets: "Hold [Space] in the air". Five spaces or more part two hints. (Until 0.82: bold, golden caps that went down, a dark ground.)

const CREAM := Color(1.0, 0.94, 0.80)
const GOLD := Color(1.0, 0.73, 0.30)

var size_of := 32 if Controls.touch else 26                # (58 and 46 until 0.66, 40 and 32 until 0.82: they stood in the way)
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
var _cap := StyleBoxFlat.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bold.base_font = load("res://assets/fonts/Alegreya.ttf")
	_bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 500}
	_cap.bg_color = Color(0.05, 0.035, 0.02, 0.34)
	_cap.border_color = Color(GOLD, 0.85)
	_cap.set_border_width_all(2)
	_cap.set_corner_radius_all(7)


## The same words without the marks, for a page that only lists them.
static func plain(words: String) -> String: return words.replace("[", "").replace("]", "")


func _read() -> void:
	keys.clear()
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


func _draw() -> void:
	for i in _lines.size():
		var x := (size.x - _wide[i]) * 0.5
		var base := size_of * (1.24 + 1.50 * i)
		for q: Array in _lines[i]:
			var at := Vector2(x + q[2] + (size_of * 0.36 if q[1] else 0.0), base)
			if q[1]: draw_style_box(_cap, Rect2(at.x - size_of * 0.36, base - size_of * 0.96, q[3], size_of * 1.28))
			for dark: Array in [[20, 0.10], [12, 0.16], [6, 0.26], [3, 0.5]]: draw_string_outline(_bold, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of, dark[0], Color(0.02, 0.015, 0.01, dark[1]))          # a breath of dusk round the letters, so that they can be read on light too
			draw_string(_bold, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size_of, GOLD if q[1] else CREAM)
