# No class_name on purpose: see bloom.gd.
extends Node2D
## A woven screen on the ridge. Laid flat it lets the wind go on along the ground; hung aslant it sends it up. There is no third way, and no other wind.
## metadata/up: how it stands at first. metadata/fed: the name of the screen that must stand aslant before any wind reaches this one ("" always).
## metadata/lane: Rect2 of the wind along, metadata/push. metadata/column: Rect2 of the wind up.

const ALONG := 1.45                     # the mat under the bar, lifted flat
const ASLANT := 0.62

var world: Node2D
var up := false
var wind := 0.0                          # does any reach it? 0..1
var lane := Area2D.new()
var column := Area2D.new()
var _turn := 0.0
var _speed := 0.0
var _threads: Array[CanvasItem] = []
var _bits: Array[CPUParticles2D] = []


func _ready() -> void:
	up = get_meta(&"up", false)
	_turn = ASLANT if up else ALONG
	for q: Array in [[lane, &"lane"], [column, &"column"]]:
		var a: Area2D = q[0]
		a.set_script(load("res://src/wind_lane.gd"))
		var r: Rect2 = get_meta(q[1])
		a.set(&"from", r.position)
		a.set(&"to", r.end)
		a.monitoring = false
		add_child(a)
	lane.set(&"way", float(get_meta(&"push", 430.0)))


## What can be seen of it: threads of air, and dry grass flying along.
func dress(threads_along: ColorRect, threads_up: ColorRect) -> void:
	_threads = [threads_along, threads_up]
	for i in 2:
		var r: Rect2 = get_meta([&"lane", &"column"][i])
		var p := CPUParticles2D.new()
		p.texture = load("res://assets/environment/golden/leaf.webp") if ResourceLoader.exists("res://assets/environment/golden/leaf.webp") else null
		p.amount = clampi(int(r.size.x * r.size.y / 30000.0), 14, 44)
		p.lifetime = (r.size.x / 900.0) if i == 0 else (r.size.y / 520.0)
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(30, r.size.y * 0.42) if i == 0 else Vector2(r.size.x * 0.40, 30)
		p.position = Vector2(r.position.x + 40.0, r.get_center().y) if i == 0 else Vector2(r.get_center().x, r.end.y - 40.0)
		p.direction = Vector2(1, -0.04) if i == 0 else Vector2(0.05, -1)
		p.spread = 5.0
		p.gravity = Vector2.ZERO
		p.initial_velocity_min = 700.0 if i == 0 else 380.0
		p.initial_velocity_max = 1000.0 if i == 0 else 560.0
		p.angular_velocity_min = -260.0
		p.angular_velocity_max = 260.0
		p.angle_max = 360.0
		p.scale_amount_min = 0.12
		p.scale_amount_max = 0.30
		p.tangential_accel_min = -60.0
		p.tangential_accel_max = 60.0
		p.color = Color(1.0, 0.86, 0.50, 0.9)
		p.emitting = false
		world.add_child(p)
		world.move_child(p, world.traveller.get_index())
		_bits.append(p)


func turn() -> void:
	up = not up
	Sound.play(&"screen", 0.9, randf_range(0.95, 1.05))
	Sound.play(&"gust", 0.55, 1.1 if up else 0.9)


func set_now(v: bool) -> void:
	up = v
	_turn = ASLANT if up else ALONG


func along() -> float: return wind if not up else 0.0
func aloft() -> float: return wind if up else 0.0


func _physics_process(delta: float) -> void:
	var goal := ASLANT if up else ALONG
	_speed += ((goal - _turn) * 90.0 - _speed * 9.0) * delta
	_turn += _speed * delta
	($Mat as Node2D).rotation = _turn + 0.025 * sin(Time.get_ticks_msec() * 0.011 + position.x) * wind
	if world == null: return
	var fed: String = get_meta(&"fed", "")
	var reach := 1.0 if fed == "" else (world.screen(fed).aloft() as float)
	wind = move_toward(wind, reach, delta * 1.6)
	for i in 2:
		var a: Area2D = [lane, column][i]
		var p := move_toward(a.get(&"power"), wind if up == (i == 1) else 0.0, delta * 1.5)
		a.set(&"power", p)
		var inside: bool = p > 0.45 and a.call(&"holds", world.traveller.position + Vector2(0, -90))
		var list: Array[Area2D] = world.traveller.gusts if i == 0 else world.traveller.drafts
		if inside and not list.has(a): list.append(a)
		elif not inside: list.erase(a)
		if i < _threads.size(): _threads[i].modulate.a = p
		if i < _bits.size(): _bits[i].emitting = p > 0.4
