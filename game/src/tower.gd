# No class_name on purpose: see bloom.gd.
extends Node
## The tower in Chapter 5 (0.95). She climbs it through both times, and from its top the whole place is alive below her.
## 1 steps that stood only then   2 half the way then, half of it now   3 a hoist that goes up then, and hangs now where she let it go   4 the top

const WEST := 4060.0
const EAST := 4860.0
const TOP := -1640.0
const LOW := -861.0                      # the hoist at rest,
const HIGH := -1258.0                    # and as high as it goes
const PULL := 215.0
const LOOK := Vector2(4470, -1850)

var world: Node2D
var seen := false                        # she has seen all of it
var _up := 0.0                           # 0..1 how far the view is there: only from above
var _life := 0.0                         # how many of the people are there
var _shows := false
var _rope: Dictionary
var _slow := 0.0
var _stuck := 0.0
var _storey := 0
var _above := 0.0                        # seconds she has looked at what is left
@onready var _view: Node2D = world.get_node(^"View")
@onready var _people: Node2D = world.get_node(^"View/People")
@onready var hoist: StaticBody2D = world.get_node(^"Tower/Hoist")


func _ready() -> void:
	for n: Node in world.get_node(^"Tower").find_children("*", "Node2D", true, false): if n.has_meta(&"then"): n.set(&"world", world)
	_rope = Sound.thing(&"hoist_rope", Vector2(4250, LOW), 0.0, 1100.0)
	var k := 0
	for p: Sprite2D in _people.get_children():
		p.set_meta(&"home", p.position)
		p.set_meta(&"turn", k * 0.618)
		k += 1
	for at: Vector2 in [Vector2(520, 760), Vector2(1010, 640), Vector2(1985, 690), Vector2(2210, 830), Vector2(330, 880)]: _smoke(at)


func inside(at: Vector2) -> bool: return at.x > WEST and at.x < EAST and at.y > TOP - 60.0
func on_top() -> bool: return world.traveller.position.x > WEST - 60.0 and world.traveller.position.x < EAST + 60.0 and world.traveller.position.y < TOP + 30.0
func woke_at() -> Vector2: return Vector2(4300, TOP - 6.0)
func place_hoist(y: float) -> void: hoist.position.y = clampf(y, HIGH, LOW)


func _smoke(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/environment/cloud.tres") if false else world.dot
	p.position = at
	p.amount = 14
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.direction = Vector2(0.25, -1)
	p.spread = 7.0
	p.gravity = Vector2(3, -2)
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 22.0
	p.scale_amount_min = 0.30
	p.scale_amount_max = 0.85
	p.color = Color(1.0, 0.94, 0.82, 0.16)
	p.color_ramp = (world.get_node(^"Pollen") as CPUParticles2D).color_ramp
	_people.add_child(p)


func _physics_process(delta: float) -> void:
	if world.director != null: return
	# the hoist: then somebody pulls it up as soon as she stands on it, and lets it down again when she does not. Now it hangs where it was
	var she: Traveller = world.traveller
	var on: bool = absf(she.position.x - hoist.position.x) < 124.0 and absf(she.position.y - hoist.position.y) < 14.0 and she.velocity.y > -40.0
	var goal := 0.0
	if world.past > 0.5: goal = -PULL if on else PULL * 0.8
	if hoist.position.y <= HIGH and goal < 0.0 or hoist.position.y >= LOW and goal > 0.0: goal = 0.0
	_slow = move_toward(_slow, goal, delta * 520.0)
	var y := clampf(hoist.position.y + _slow * delta, HIGH, LOW)
	var dy := y - hoist.position.y
	hoist.position.y = y
	if on and dy != 0.0: she.position.y += dy
	_rope.at = hoist.position
	_rope.loud = move_toward(_rope.loud, 0.55 * clampf(absf(_slow) / PULL, 0.0, 1.0), delta * 2.5)
	# first she sees what is left of it. Then it is for her to remember; only if she waits long, or is about to leave, it comes by itself
	if seen or not on_top() or world.busy or not she.is_on_floor(): return
	_above += delta
	if world.past > 0.9 or _above > 9.0 or she.position.x > 4740.0: _all_of_it()


func _process(delta: float) -> void:
	if world.director != null: return
	var she: Vector2 = world.traveller.position
	var near: bool = she.x > WEST - 200.0 and she.x < 6000.0
	world.ceiling = -3300.0 if near and she.y < 200.0 else -1500.0
	_up = move_toward(_up, 1.0 - smoothstep(-1480.0, -1180.0, she.y) if near else 0.0, delta * 1.6)
	_view.visible = _up > 0.002
	_view.modulate.a = _up
	var then: float = smoothstep(0.0, 1.0, world.past)
	(hoist.get_node(^"Then") as Sprite2D).modulate.a = then
	(hoist.get_node(^"Now") as Sprite2D).modulate.a = 1.0 - then
	_find(delta)
	if not _view.visible: return
	(_view.get_node(^"Then") as Sprite2D).modulate = Color(1.16, 1.07, 0.96, then)
	_life = move_toward(_life, then, delta * (0.5 if then > 0.5 and _shows else 2.5))
	_people.modulate.a = 1.0 if _life > 0.0 else 0.0
	_people.visible = _life > 0.0
	var t := Time.get_ticks_msec() * 0.001
	for p: Node in _people.get_children():
		if not p is Sprite2D:
			(p as CPUParticles2D).modulate.a = _life
			continue
		var s := p as Sprite2D
		var late: float = s.get_meta(&"turn") - floorf(s.get_meta(&"turn"))
		s.modulate.a = smoothstep(late * 0.7, late * 0.7 + 0.3, _life)
		var pace: float = s.get_meta(&"pace")
		if s.hframes > 1: s.frame = int(t * (1.1 + absf(pace) * 0.16) + late * 7.0) % s.hframes
		if pace != 0.0:                                        # to and fro on its own way
			var way := 130.0 + 60.0 * late
			var q := fposmod(t * absf(pace) + late * 400.0, way * 2.0)
			s.position.x = s.get_meta(&"home").x + (q if q < way else way * 2.0 - q) * signf(pace)
			s.flip_h = (q >= way) != (pace < 0.0)


## How far the picture opens up there.
func opens() -> float: return lerpf(1.0, 0.72, _up) if world.focus == Vector2.INF else 1.0


# ------------------------------------------------------------------ the top

## Below her lies what is left. Then it is there again, all of it, and nobody down there knows. Her breath is long enough this once.
func _all_of_it() -> void:
	seen = true
	_shows = true
	world.holds_on = true
	if not world.remembering:                              # nothing may refuse it here
		world._go_back()
		world.remembering = true
	world._moment(LOOK, 0.66)
	world.page.bars(true)
	world._look_slow = 0.8
	world.traveller.velocity.x = 0.0
	world.place.hush(0.4, 1.0)
	Sound.play(&"tower_then", 0.80)                       # as the music of a scene: the score of a level is silent in a memory
	world._joy = 9.0
	await world.wait(2.6)
	world.focus_zoom = 0.54
	world.focus = LOOK + Vector2(40, 30)
	world._look_slow = 0.28
	await world.wait(7.0)
	world.focus = LOOK + Vector2(220, 60)
	world.focus_zoom = 0.62
	await world.wait(6.4)
	# and it is gone again, while she still looks
	world.holds_on = false
	world.remembering = false
	world.held_breath = 1.0
	Sound.play(&"remember_out", 0.8)
	world._dust_of_time(1.0)
	Sound.music_away(3.5)
	await world.wait(3.4)
	_shows = false
	world.place.hush(1.0, 4.0)
	world.page.bars(false)
	world._look_slow = 1.4
	world._save()
	world._moment_over()


# ------------------------------------------------------------------ help: only for who has been on one storey for a while

func _find(delta: float) -> void:
	var she: Vector2 = world.traveller.position
	var at := 0
	if inside(she): at = 1 if she.y > 10.0 else (2 if she.y > -870.0 else 3)
	if at != _storey: _storey = at; _stuck = 0.0
	elif not world.busy: _stuck += delta


func hint() -> StringName:
	if not seen and _above > 2.2 and on_top(): return &"remember"
	if _storey == 0 or _stuck < (7.0 if Journey.early_help else 16.0): return &""
	return [&"", &"steps_then", &"half_then", &"hoist"][_storey]
