# No class_name on purpose: see bloom.gd.
extends RefCounted
## Something that hangs from her and comes after her: the braid, the scarf, the ends of her belt. A chain of points in the world, each with the weight, the drag and the body of its stuff (0.87).

var n := 8                               # points
var link := 10.0                         # px between them
var weight := 900.0                      # px/s2
var drag := Vector2(3.0, 5.0)            # how much the air holds it: at its root, at its end
var body := 0.05                         # how much it keeps straight: hair a good deal, cloth hardly
var lead := 0.18                         # how firmly it leaves its root in the direction it grows
var pts := PackedVector2Array()
var _old := PackedVector2Array()
var _rest := 0.0


func reset(at: Vector2, way: Vector2) -> void:
	pts.resize(n)
	_old.resize(n)
	for i in n: pts[i] = at + way * link * i; _old[i] = pts[i]


## root: where it is fastened. way: where it grows from there. air(u): what the air does at u 0..1 of its length, px/s.
func step(delta: float, root: Vector2, way: Vector2, air: Callable, jolt := Vector2.ZERO) -> void:
	if pts.size() != n or pts[0].distance_to(root) > 220.0: reset(root, way)
	var steps := clampi(roundi(delta * 120.0), 1, 4)
	var h := delta / steps
	var from := pts[0]
	var airs := PackedVector2Array()
	for i in n: airs.append(air.call(float(i) / (n - 1)))
	for k in steps:
		var a := from.lerp(root, float(k + 1) / steps)
		for i in range(1, n):
			var u := float(i) / (n - 1)
			var p := pts[i]
			var v := (p - _old[i]) / h
			v += (Vector2(0.0, weight) + (airs[i] - v) * lerpf(drag.x, drag.y, u) + jolt * u) * h
			_old[i] = p
			pts[i] = p + v * h
		pts[0] = a
		_old[0] = a
		for r in 4:
			pts[1] = pts[1].lerp(a + way * link, lead)
			for i in n - 1:
				var d := pts[i + 1] - pts[i]
				var fix := d * (1.0 - link / maxf(0.001, d.length()))
				if i == 0: pts[1] -= fix
				else: pts[i] += fix * 0.5; pts[i + 1] -= fix * 0.5
		for i in range(1, n - 1): pts[i] = pts[i].lerp((pts[i - 1] + pts[i + 1]) * 0.5, body)


## Something is in its way: it is put aside there, and does not spring back.
func shove(i: int, x: float) -> void:
	pts[i].x += x
	_old[i].x += x


## The line through its points, count + 1 of them, smooth.
func curve(count: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in count + 1:
		var x := float(j) / count * (n - 1)
		var i := mini(int(x), n - 2)
		out.append(pts[i].cubic_interpolate(pts[i + 1], pts[maxi(0, i - 1)], pts[mini(n - 1, i + 2)], x - i))
	return out
