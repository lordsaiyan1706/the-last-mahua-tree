# No class_name on purpose: see bloom.gd.
extends Sprite2D
## The deer that knows the hidden place. It comes when her scarf has woken, stands, looks at her, and goes back the way it came: left, through the leaves
## where the wood seems to end. They open for it, and for whoever it lets come with it.
## Go slowly near it, and it goes a little way, stops and looks round. Run at it, and it is gone, faster than she can follow, and the leaves shut behind it.
## When she has been calm for a while, and leaves it room, it looks out again. Nothing is ever lost for good.

const GRAZE := [0, 1]
const ALERT := 3
const WARY := 24                                    # tail up: it is about to go
const RUN := 4                                      # twelve pictures: one stride of the gallop
const TROT := 16                                    # eight: one stride of the trot
const STRIDE := 440.0                               # px of land under one gallop stride: with this its hooves stand still on the ground
const PACE := 184.0                                 # and under one stride of the trot
const STOPS := [1700.0, 1180.0, 560.0]              # where it waits for her, on this side of the leaves
const DEN := -340.0                                 # behind the leaves
const BRINK := -720.0                               # the edge of the hollow
const LEAP := [-800.0, -2360.0, 420.0]              # over the hollow in one bound: from, to, how high
const HOME := -2790.0                               # with the others, before the old house
const NEAR := 330.0                                 # nearer than this nobody may run
const COMES := 480.0                                # so near, and calm: it goes on ahead
const FAST := 300.0

var world: Node2D
var gentle := true                                  # it is not afraid now
var scares := 0
var hint := &""                                     # what a player should know now
var state := &"wait"                                # go, wait, bolt, away, leap, home
var wary := 0.0                                     # 0 at ease, 1 about to go: the music hears it first, its tail shows it
var near := 0.0                                     # how close she is to it, 0..1
var _goal := 1700.0
var _speed := 0.0
var _phase := 0.0
var _height := 0.0
var _strode := 0.0                                  # px since the last hoof
var _brushed := 0.0                                 # seconds until its flank touches leaves again
var _call_in := 1.1                                 # seconds until it calls, while it stands
var _seen := 0.0                                    # seconds she has been near while it stands
var _coming: Tween
var _calm := 0.0                                    # seconds she has been calm, since it fled


func _dress() -> void:
	texture = load("res://assets/environment/chapter1/deer.webp")
	hframes = 5
	vframes = 5
	centered = false
	_face(false)


## The first time: it stands on the fallen tree, and comes out to where she can see it.
func come() -> void:
	_dress()
	position = Vector2(1180.0, 1100.0)                       # on the fallen tree, not under it
	_height = _ground()
	position.y = _height
	modulate.a = 0.0
	create_tween().tween_property(self, ^"modulate:a", 1.0, 0.8)
	_go(STOPS[0])


## Later: it is somewhere behind the leaves, and looks out when it dares.
func hide_away() -> void:
	_dress()
	_vanish()
	_calm = 4.0


func _process(delta: float) -> void:
	if world.director != null: return
	var she: Vector2 = world.traveller.position
	var pace: float = absf(world.traveller.velocity.x)
	var gap := she.x - position.x
	_phase += delta
	hint = &""
	_listen(delta, absf(gap), pace)
	match state:
		&"go":
			_run_to(_goal, 300.0 if _goal < position.x else 230.0, delta)
			if position.x < 40.0: world.open_the_leaves()
			elif absf(gap) < NEAR and pace > FAST: _bolt()
			if absf(_goal - position.x) < 6.0: state = &"home" if _goal == HOME else &"wait"; _seen = 0.0; _speed = 0.0
		&"wait":
			_face(gap < 0.0)                                                # it looks round at her
			_ask(delta, absf(gap))
			frame = WARY if wary > 0.35 else (ALERT if absf(gap) < 760.0 else GRAZE[int(_phase * 0.7) % 2])
			_seen = _seen + delta if absf(gap) < COMES else 0.0
			if position.x < 0.0:                                            # she is behind the leaves with it. It is not afraid of her any more
				if she.x < BRINK + 235.0: _goal = LEAP[0]; state = &"edge"          # she has come up beside it, and sees the far bank
			elif absf(gap) < NEAR and pace > FAST: _bolt()
			elif _seen > 0.7: _go(_next())
			elif wary > 0.35 or scares > 0 and absf(gap) < 1100.0: hint = &"shy"
		&"edge":
			_run_to(_goal, 860.0, delta, true)
			if absf(_goal - position.x) < 6.0: _leap()
		&"bolt":
			_run_to(DEN, 980.0, delta, true)
			if position.x < DEN + 6.0: _vanish()
		&"away":
			_calm = _calm + delta if pace < FAST else maxf(0.0, _calm - delta * 2.0)
			if she.x > 640.0 and she.x < 2600.0 and _calm > 7.0: _look_out(she.x)
			elif _calm > 5.0 and she.x <= 640.0:
				if scares > 0: hint = &"room"                                    # who never saw it would not know what is meant
				_call_in -= delta
				if _call_in < 0.0: _call_in = 9.0; Sound.play_at(&"deer_call", Vector2(-200, 1150), 0.5, 1.0, 4, 2400.0)          # it is still there
		&"out":
			if absf(gap) < NEAR and pace > FAST: _coming.kill(); _bolt()
		&"home":
			_face(gap < 0.0 and absf(gap) < 700.0)
			frame = ALERT if absf(gap) < 420.0 else GRAZE[int(_phase * 0.6) % 2]
	if absf(gap) > 2600.0 and state in [&"wait", &"home"]: queue_free()


func _face(left: bool) -> void:
	flip_h = left
	offset = Vector2(-179.0 if left else -180.0, -272.0)


func _go(to: float) -> void:
	_goal = to
	state = &"go"


## The next place on its way home. Behind the leaves: the edge of the hollow.
func _next() -> float:
	for s: float in STOPS: if s < position.x - 60.0: return s
	return BRINK


func _bolt() -> void:
	state = &"bolt"
	gentle = false
	wary = 1.0
	scares += 1
	Sound.play_at(&"snort", position, 0.45, 1.0, 3)
	Sound.play_at(&"hooves", position, 0.6)


func _vanish() -> void:
	state = &"away"
	visible = false
	position = Vector2(DEN, 1360.0)
	_height = position.y
	_speed = 0.0
	_calm = 0.0
	_call_in = 1.5


## It comes out of the leaves again, no nearer to her than it likes.
func _look_out(she_x: float) -> void:
	visible = true
	gentle = true
	wary = 0.0
	modulate.a = 0.0
	create_tween().tween_property(self, ^"modulate:a", 1.0, 0.5)
	position = Vector2(-120.0, 1330.0)
	_height = _ground()
	Sound.play_at(&"deer_leaves", position, 0.7, 1.0, 3, 1900.0)
	_come_out(clampf(she_x - 620.0, 180.0, 1180.0))


func _come_out(to: float) -> void:
	state = &"out"
	_face(false)
	var from := position.x
	var t := create_tween()
	_coming = t
	t.tween_method(func(x: float) -> void:
		_stride(x - position.x, TROT, 8, PACE)
		position.x = x
		_height = lerpf(_height, _ground(), 0.2)
		position.y = _height, from, to, (to - from) / 230.0)
	t.tween_callback(func() -> void: state = &"wait"; _seen = 0.0)


func _run_to(to: float, fastest: float, delta: float, gallop := false) -> void:
	var left := absf(to - position.x)
	var wish := fastest if gallop else minf(fastest, 60.0 + left * 2.4)          # it slows before it stands
	_speed = move_toward(_speed, wish, (2600.0 if gallop else 700.0) * delta)
	var moved := minf(_speed * delta, left)
	_face(to < position.x)
	position.x += signf(to - position.x) * moved
	if gallop: _stride(moved, RUN, 12, STRIDE)
	else: _stride(moved, TROT, 8, PACE)
	_height = lerpf(_height, _ground(), 1.0 - exp(-13.0 * delta))
	position.y = _height


## The picture follows the land, not the clock: however fast it goes, no hoof slides.
var _cycle := 0.0
func _stride(moved: float, first: int, many: int, length: float) -> void:
	_cycle = fposmod(_cycle + absf(moved) / length, 1.0)
	frame = first + int(_cycle * many) % many
	_step(absf(moved))


## One bound over the whole hollow. She will have to find her own way.
func _leap() -> void:
	state = &"leap"
	_face(true)
	Sound.play_at(&"hooves", position, 0.4)
	var a := position
	var b := Vector2(LEAP[1], world.on_land(LEAP[1]) + 3.0)
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		position = Vector2(lerpf(a.x, b.x, q), lerpf(a.y, b.y, q) - LEAP[2] * 4.0 * q * (1.0 - q))
		frame = RUN + (3 if q < 0.07 else (4 if q < 0.60 else (5 if q < 0.90 else 6)))          # push, stretched, reaching, down
		rotation = 0.30 * (1.0 - 2.0 * q), 0.0, 1.0, 1.55)
	t.tween_callback(func() -> void:
		rotation = 0.0
		_height = position.y
		_cycle = 0.55
		_speed = 420.0
		Sound.play_at(&"hooves", position, 0.35)
		_go(HOME))


## Small hooves in the leaves, one by one, and its flank against the bushes. All of it from where it is.
func _step(moved: float) -> void:
	_strode += moved
	if _strode > (78.0 if gentle else 112.0):
		_strode = 0.0
		Sound.play_at(&"deer_step", position, randf_range(0.42, 0.62) * (1.0 if gentle else 1.5), randf_range(0.92, 1.10), 5, 1500.0)
	_brushed -= get_process_delta_time()
	var in_leaves := position.x < 160.0 and position.x > -420.0          # through the curtain: that is heard
	if _brushed > 0.0: return
	_brushed = randf_range(0.5, 0.9) if in_leaves else randf_range(1.5, 2.6)
	Sound.play_at(&"deer_leaves", position, 0.85 if in_leaves else 0.34, randf_range(0.90, 1.12), 3, 1700.0)


## Now and then, while it waits, a small soft call. Sooner when she stays behind. Never when it is afraid.
func _ask(delta: float, gap: float) -> void:
	_call_in -= delta * (1.6 if gap > 520.0 else 1.0)
	if _call_in > 0.0 or gap > 1500.0: return
	_call_in = randf_range(6.0, 11.0)
	Sound.play_at(&"deer_call", position + Vector2(0, -190), 0.62, randf_range(0.94, 1.06), 4, 2000.0)


## The music that is only there while she is near it: it grows as she comes, sinks when she moves too fast, and is gone when it takes fright.
func _listen(delta: float, gap: float, pace: float) -> void:
	near = 1.0 - smoothstep(330.0, 1050.0, gap)
	var haste := smoothstep(170.0, 400.0, pace) * (1.0 - smoothstep(420.0, 760.0, gap)) if position.x > 40.0 else 0.0
	wary = 1.0 if not gentle else move_toward(wary, haste, delta * (2.6 if haste > wary else 0.7))
	Sound.bed(&"deer_near", 0.0 if not gentle or not visible else (0.6 if state == &"home" else 0.75) * near * (1.0 - 0.88 * wary))


func _exit_tree() -> void: Sound.bed(&"deer_near", 0.0)


func _ground() -> float:
	var q := PhysicsRayQueryParameters2D.create(Vector2(position.x, position.y - 260.0), Vector2(position.x, position.y + 420.0))
	q.exclude = [world.traveller.get_rid(), (world.get_node(^"LeafWall") as StaticBody2D).get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return _height if hit.is_empty() else (hit.position as Vector2).y + 3.0
