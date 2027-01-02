extends Chapter
## A chapter in which she can remember: for a few breaths the place is what it was. Things in the node Times are only there then, or
## only now (then.gd). Used by Chapters 5 and 6.

const THEN := {near = Color("ffd77c"), away = Color("6d6a30"), shade = Color(1.0, 0.92, 0.78)}
const BREATH := 6.5                      # seconds she can remember
const REST := 2.4                        # seconds until she can do it again in full
var past := 0.0                          # 0 now, 1 then
var remembering := false
var held_breath := 1.0
var _ring := 0.0
var _remembered := false
var _kept := 0.0                         # how far the colours have come back for good
var _kept_from := 0.0
var _motes: Array[Sprite2D] = []
var _slow := 0.0
var _time := 0.0
var _was_pressed := false
var holds_on := false                    # a memory that stays, whatever else goes on (the top of the tower)


## After begin().
func start_remembering() -> void:
	for t in $Times.get_children(): t.set(&"world", self)
	for i in 6: _motes.append(spot(Vector2.ZERO, Vector2(17, 17), Color(1.5, 1.1, 0.55, 0.0)))
	bloom.hand = true
	bloom._shown = 1.0


## How long a memory lasts, in seconds. Assist: half as long again.
func breath_time() -> float: return BREATH * (1.5 if Journey.easy else 1.0)
func done(_what: StringName) -> bool: return true          ## has this been done yet? For things that wait for something
func forget() -> void:
	holds_on = false
	remembering = false
	past = 0.0
	held_breath = 1.0


func mood(x: float) -> Dictionary:
	var m := super(x)
	if director != null: return m
	var p := smoothstep(0.0, 1.0, maxf(past, _kept))
	if p <= 0.0: return m
	m = m.duplicate()
	for k: String in ["near", "away", "shade"]: m[k] = lerp(m[k], THEN[k], p * 0.88)
	return m


# ------------------------------------------------------------------ remembering

func _remember(delta: float) -> void:
	var pressed := Input.is_action_pressed(&"bloom")
	var now := pressed and not _was_pressed
	_was_pressed = pressed
	if holds_on: held_breath = 1.0
	if now and not busy and traveller.wisdom.has(&"memory"):
		if remembering: _let_go()
		elif held_breath > 0.16: _go_back()
	if busy and remembering and not finished and not holds_on: remembering = false
	if remembering:
		held_breath -= delta / breath_time()
		if held_breath <= 0.0 and not _inside(false): held_breath = 0.0; _let_go()
	else: held_breath = minf(1.0, held_breath + delta / REST)
	past = move_toward(past, 1.0 if remembering else 0.0, delta * 3.6)
	_slow = maxf(0.0, _slow - delta)
	Engine.time_scale = lerpf(TEMPO, 0.40, smoothstep(0.0, 0.10, _slow))


func _go_back() -> void:
	if _inside(true): Sound.play(&"knock", 0.4); return          # something stood here then
	remembering = true
	_ring = 60.0
	Sound.play(&"remember_in", 0.8, 1.0, 0, 2)
	_dust_of_time(-1.0)
	if not _remembered:
		_remembered = true
		place.glance(Vector2.INF, 0.86, 5.0)                       # the first time, the picture opens on what was here
	if not traveller.is_on_floor(): _slow = 0.22
	shake(3.0, 0.3)


func _let_go() -> void:
	if _inside(false): return
	remembering = false
	Sound.play(&"remember_out", 0.8)
	_dust_of_time(1.0)
	if not traveller.is_on_floor(): _slow = 0.22


## Dust of the place, all over the picture: it rises when she goes back, as if the years were lifted, and falls when she returns.
func _dust_of_time(way: float) -> void:
	if Graphics.now.specks == 0: return
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var p := CPUParticles2D.new()
	p.texture = dot
	p.one_shot = true
	p.explosiveness = 0.75
	p.amount = 90 if Graphics.now.specks == 2 else 36
	p.lifetime = 1.9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(half.x, 60.0)
	p.position = Vector2(camera.position.x, traveller.position.y - (20.0 if way < 0.0 else 330.0))
	p.direction = Vector2(0, way)
	p.spread = 14.0
	p.gravity = Vector2(0, way * 60.0)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 260.0
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.17
	p.color = Color(1.3, 1.0, 0.60, 0.75) if way < 0.0 else Color(0.62, 0.66, 0.62, 0.55)
	p.color_ramp = ($Pollen as CPUParticles2D).color_ramp
	add_child(p)
	move_child(p, traveller.get_index())
	p.finished.connect(p.queue_free)
	p.emitting = true


## Would she be caught inside something, once it is there again?
func _inside(then: bool) -> bool:
	for t in $Times.get_children(): if bool(t.get_meta(&"then")) == then and not (t.has_meta(&"after") and not done(StringName(t.get_meta(&"after")))) and t.call(&"holds", traveller.position - Vector2(0, 6)): return true
	return false


## Colour runs outward from her, and drains when she lets go.
func _colour(delta: float) -> void:
	_ring = _ring + 2700.0 * delta if remembering else maxf(0.0, _ring - 5200.0 * delta)
	var x := bloom._from
	for c in bloom.life.size():
		var goal := 1.0 if remembering and absf(x - traveller.position.x) < _ring else 0.0
		if absf(x - traveller.position.x) < 260.0: goal = 1.0              # as everywhere: colour wakes where she walks
		if _kept > 0.0 and absf(x - _kept_from) < _kept * 26000.0: goal = 1.0
		bloom.life[c] = move_toward(bloom.life[c], goal, delta * (4.5 if goal > 0.0 else 2.4))
		x += bloom._cell


## Her breath, as six small lights that go out one after another.
func _motes_round_her(delta: float) -> void:
	for i in 6:
		var s := _motes[i]
		var t := _time * 1.1 + i * TAU / 6.0
		s.position = s.position.lerp(traveller.position + Vector2(cos(t) * 78.0, -112.0 + sin(t) * 30.0 + 8.0 * sin(_time * 2.0 + i)), 1.0 - exp(-9.0 * delta))
		var on := (remembering or held_breath < 0.99) and held_breath * 6.0 > float(i) + 0.05 and traveller.wisdom.has(&"memory") and not busy
		s.modulate.a = move_toward(s.modulate.a, 0.85 if on else 0.0, delta * 3.0)
