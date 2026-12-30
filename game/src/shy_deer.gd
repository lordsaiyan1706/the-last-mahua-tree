# No class_name on purpose: see bloom.gd.
extends Sprite2D
## The deer that knows the hidden place. It comes when her scarf has woken, stands, looks at her, and goes back the way it came: left, through the leaves
## where the wood seems to end. Walk, and it goes a little way, stops and looks round. Run at it, and it is gone at once, but by the same way.

const GRAZE := [0, 1]
const ALERT := 3
const RUN := [4, 5, 6, 7, 8]
const STOPS := [1700.0, 1180.0, 560.0, -40.0, -760.0]          # where it waits for her
var world: Node2D
var gentle := true                       # she never ran at it
var _at := -1
var _speed := 0.0
var _phase := 0.0
var _height := 0.0
var _seen := 0.0                         # seconds she has been near while it stands


func come() -> void:
	texture = load("res://assets/environment/chapter1/deer.webp")
	hframes = 3
	vframes = 3
	centered = false
	offset = Vector2(-180, -272)
	flip_h = true
	offset.x = -(texture.get_width() / 3.0) + 180.0
	position = Vector2(1180.0, 1100.0)                       # on the fallen tree, not under it
	_height = _ground()
	position.y = _height
	modulate.a = 0.0
	create_tween().tween_property(self, ^"modulate:a", 1.0, 0.8)
	_at = 0


func _process(delta: float) -> void:
	if _at < 0 or world.director != null: return
	var she: Vector2 = world.traveller.position
	var goal: float = STOPS[_at]
	var way := signf(goal - position.x)
	var gap := she.x - position.x
	if _at == 0 and position.x < 1690.0: way = 1.0                      # it comes out to where she can see it
	_phase += delta
	if absf(goal - position.x) > 14.0:
		var haste := 660.0 if not gentle else (230.0 if _at == 0 else 300.0)
		_speed = move_toward(_speed, haste, 900.0 * delta)
		position.x += way * minf(_speed * delta, absf(goal - position.x))
		flip_h = way < 0.0
		offset.x = -(texture.get_width() / 3.0) + 180.0 if flip_h else -180.0
		frame = RUN[int(_phase * _speed / 76.0) % RUN.size()]
		_height = lerpf(_height, _ground(), 1.0 - exp(-13.0 * delta))
		position.y = _height
		_seen = 0.0
	else:
		_speed = 0.0
		flip_h = gap < 0.0                                          # it looks round at her
		offset.x = -(texture.get_width() / 3.0) + 180.0 if flip_h else -180.0
		if absf(gap) < 700.0: frame = ALERT; _seen += delta
		else: frame = GRAZE[int(_phase * 0.7) % 2]
		var fast: bool = absf(world.traveller.velocity.x) > 300.0
		if gap > -60.0 and gap < 420.0 and fast and gentle:
			gentle = false
			Sound.play_at(&"snort", position, 0.45, 1.0, 3)
			Sound.play_at(&"hooves", position, 0.6)
		if (gap < 420.0 and _seen > 0.9 or not gentle) and _at < STOPS.size() - 1: _at += 1
	if position.x < -700.0 or (gap > 2600.0): queue_free()


func _ground() -> float:
	var q := PhysicsRayQueryParameters2D.create(Vector2(position.x, position.y - 260.0), Vector2(position.x, position.y + 420.0))
	q.exclude = [world.traveller.get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return _height if hit.is_empty() else (hit.position as Vector2).y + 3.0
