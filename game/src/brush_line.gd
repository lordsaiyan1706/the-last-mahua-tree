# No class_name on purpose: see bloom.gd.
extends Node2D
## What she does in the air is painted there for a moment (0.76): a row of dots along a leap, a glide, a swing of her staff, put down one after the other as on
## her grandmother's wall, and gone again in a second. On the ground there is none, and near Baghdev and in scenes none at all. Ornament: it means nothing.

const COLOURS := [Color(1.0, 0.90, 0.68), Color(1.0, 0.90, 0.68), Color(0.96, 0.58, 0.20), Color(1.0, 0.90, 0.68), Color(0.56, 0.66, 0.24)]
const LASTS := 1.05
const MOST := 90
var world: Node2D
var _dots: Array[Dictionary] = []
var _last := Vector2.INF
var _last_tip := Vector2.INF
var _n := 0
var _shown := 0


func _process(delta: float) -> void:
	if world == null or not world.is_inside_tree(): return
	var t: Traveller = world.traveller
	var hushed: bool = world.get(&"silent") == true or world.get(&"director") != null or Graphics.now.specks == 0
	var flies: bool = not hushed and not t.is_on_floor() and not t.swimming and not t.climbing and t.velocity.length() > 190.0
	var at: Vector2 = t.between() + Vector2(-t.facing * 12.0, -62.0)
	if flies:
		if _last == Vector2.INF: _last = at
		if at.distance_to(_last) > 300.0: _last = at
		while at.distance_to(_last) > 19.0:
			_last = _last.move_toward(at, 19.0)
			_put(_last, 2.9, LASTS)
	else: _last = Vector2.INF
	var tip: Vector2 = t.puppet.staff_end() if not hushed and t.puppet._strike_time < 0.30 else Vector2.INF
	if tip != Vector2.INF:
		if _last_tip == Vector2.INF or tip.distance_to(_last_tip) > 260.0: _last_tip = tip
		while tip.distance_to(_last_tip) > 13.0:
			_last_tip = _last_tip.move_toward(tip, 13.0)
			_put(_last_tip, 3.7, 0.55)
	else: _last_tip = Vector2.INF
	for d in _dots: d.age += delta
	while not _dots.is_empty() and (_dots[0].age > _dots[0].life or _dots.size() > MOST): _dots.pop_front()
	if _dots.size() + _shown > 0: queue_redraw()
	_shown = _dots.size()


func _put(at: Vector2, size: float, life: float) -> void:
	_n += 1
	_dots.append({at = at + Vector2(sin(_n * 12.9) * 1.3, sin(_n * 7.7) * 1.3), size = size * (1.45 if _n % 4 == 0 else 0.9) * (0.9 + 0.2 * absf(sin(_n * 3.1))), life = life, age = 0.0, colour = COLOURS[_n % COLOURS.size()]})


func _draw() -> void:
	for d in _dots:
		var u: float = clampf(d.age / d.life, 0.0, 1.0)
		var a := smoothstep(0.0, 0.06, u) * (1.0 - u) * (1.0 - u * 0.4)
		draw_circle(d.at, d.size * 2.6, Color(d.colour, 0.11 * a), true, -1.0, true)
		draw_circle(d.at, d.size * (1.0 - 0.35 * u), Color(d.colour, 0.95 * a), true, -1.0, true)
