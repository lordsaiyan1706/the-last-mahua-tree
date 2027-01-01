# No class_name on purpose: see bloom.gd.
extends Node2D
## A painted piece of her that bends (0.87): a net of points over its picture. Whoever owns it says where the points are; it only draws them.

var sheet: Texture2D
var cols := 1
var rows := 1
var rest := PackedVector2Array()         # where its points are in the drawing, as painted
var pts := PackedVector2Array()          # where they are now
var uvs := PackedVector2Array()
var tones := PackedColorArray()          # light and shade of its folds; empty: as painted
var turned := 0.0                        # how far the whole of it is turned, for the light on its edge
var _idx := PackedInt32Array()


## at: [rect in the picture, place in the drawing, px of the drawing for one of the picture]. lines: how the rows are spread, 0..1; empty: evenly.
func lay(texture: Texture2D, c: int, r: int, rect: Rect2, at: Vector2, k: float, lines := PackedFloat32Array()) -> void:
	sheet = texture
	cols = c
	rows = r
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	show_picture(rect, at, k, lines)
	_idx.clear()
	for j in r:
		for i in c:
			var a := j * (c + 1) + i
			_idx.append_array([a, a + 1, a + c + 2, a, a + c + 2, a + c + 1])


func show_picture(rect: Rect2, at: Vector2, k: float, lines := PackedFloat32Array()) -> void:
	var size := sheet.get_size()
	rest.clear()
	uvs.clear()
	for j in rows + 1:
		var v: float = lines[j] if not lines.is_empty() else float(j) / rows
		for i in cols + 1:
			var p := Vector2(float(i) / cols, v) * rect.size
			rest.append(at + p * k)
			uvs.append((rect.position + p) / size)
	pts = rest.duplicate()
	queue_redraw()


func _draw() -> void:
	if pts.size() < 3: return
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _idx, pts, tones if not tones.is_empty() else PackedColorArray([Color.WHITE]), uvs, PackedInt32Array(), PackedFloat32Array(), sheet.get_rid())
