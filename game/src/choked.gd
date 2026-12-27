class_name Choked
extends Node2D
## The Choked Root, grown over the river's stone. It strikes up through the ground, shakes down thorns and calls ash moths.
## After every attack its heart lies open: only then can the staff reach it. Her Bloom opens it at any time.

const LIFE := 14
const LEFT := 10930.0
const RIGHT := 11350.0
var world: Chapter
var life := LIFE
var gone := false
var awake := false
var open := 0.0                          # seconds the heart stays open
var _body: Sprite2D
var _shut: Sprite2D
var _heart: Sprite2D
var _spears: Array[Dictionary] = []      # x, age, sprite
var _thorns: Array[Dictionary] = []
var _moths: Array[Foe] = []
var _time := 0.0
var _next := 1.4
var _turn := 0
var _white := 0.0


func _ready() -> void:
	add_to_group(&"foe")
	_body = _sprite("choked", Vector2(-380, -632))
	_heart = _sprite("heart_open", Vector2(-150, -330))
	_shut = _sprite("heart_shut", Vector2(-150, -330))
	scale = Vector2(0.72, 0.72)


func _sprite(piece: String, offset: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/foes/%s.webp" % piece)
	s.centered = false
	s.offset = offset
	add_child(s)
	return s


func heart() -> Vector2: return position + Vector2(-20, -148)


func reset() -> void:
	if gone: return
	life = LIFE
	awake = false
	open = 0.0
	_next = 1.4
	_turn = 0
	for l: Array in [_spears, _thorns]:
		for d: Dictionary in l: d.art.queue_free()
		l.clear()
	for m in _moths: m.queue_free()
	_moths.clear()


func _physics_process(delta: float) -> void:
	if gone or world == null: return
	_time += delta
	_white = maxf(0.0, _white - delta * 6.0)
	var she := world.traveller
	open = maxf(0.0, open - delta)
	var part := smoothstep(0.0, 0.35, open)
	_shut.scale = Vector2(1.0 + part * 0.8, 1.0)
	_shut.modulate.a = 1.0 - part * 0.85
	_heart.modulate = Color(1, 1, 1, 0.25 + 0.75 * part) * (1.0 + _white * 2.0 + 0.15 * sin(_time * 7.0))
	_body.scale = Vector2(1.0 + 0.012 * sin(_time * 1.6), 1.0 - 0.016 * sin(_time * 1.6) - 0.05 * part)
	_body.modulate = Color.WHITE * (1.0 + _white)
	if not awake:
		if she.position.x > 10960.0 and she.is_on_floor() and not world.busy:
			awake = true
			Sound.play(&"roar", 0.9, 0.8)
			world.shake(10.0, 1.2)
		return
	if world.busy: return
	_move_spears(delta, she)
	_move_thorns(delta, she)
	if absf(she.position.x - position.x) < 92.0 and she.position.y > position.y - 330.0 and open <= 0.0: she.hurt(position)
	_next -= delta
	if _next > 0.0: return
	var angry := life <= LIFE / 2
	match _turn % (3 if angry else 2):
		0:
			for i in (5 if angry else 3): _spear(i * (0.42 if angry else 0.56))
			_next = 4.9 if angry else 4.6
			_later(2.5 if angry else 2.2)
		1:
			var gap := randi() % 6
			for i in 7: if i != gap: _thorn(LEFT + 30.0 + i * 82.0, i * 0.07)
			_next = 4.7
			_later(1.9)
		2:
			for i in 2: _call_moth(Vector2(LEFT + 120.0 + i * 300.0, position.y - 420.0))
			_next = 3.2
			_later(0.9)
	_turn += 1


## Its heart opens after the attack is spent.
func _later(seconds: float) -> void:
	await get_tree().create_timer(seconds, false, true).timeout
	if awake and not gone: open = 2.5; Sound.play(&"creak", 0.8, 0.7)


func _spear(wait: float) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/foes/choked_arm.webp")
	s.centered = false
	s.offset = Vector2(-114, -540)
	s.flip_v = true
	s.scale = Vector2(0.62, 0.50)
	s.show_behind_parent = true
	world.add_child(s)
	world.move_child(s, world.traveller.get_index())
	s.hide()
	_spears.append({x = 0.0, age = -wait, art = s, hit = false})


func _move_spears(delta: float, she: Traveller) -> void:
	for d in _spears.duplicate():
		var was: float = d.age
		d.age += delta
		if d.age < 0.0: continue
		if was < 0.0: d.x = clampf(she.position.x + she.velocity.x * 0.16, LEFT, RIGHT); world.warn(Vector2(d.x, world.on_land(d.x)), 0.62); Sound.play(&"creak", 0.35, 1.3)
		var s: Sprite2D = d.art
		var up := smoothstep(0.62, 0.72, d.age) * (1.0 - smoothstep(1.02, 1.32, d.age))
		s.visible = up > 0.01
		s.position = Vector2(d.x, world.on_land(d.x) + 14.0 + 290.0 * (1.0 - up))
		if was < 0.62 and d.age >= 0.62: Sound.play(&"crack", 0.55, 0.8); world.shake(5.0, 0.3)
		if up > 0.5 and absf(she.position.x - d.x) < 46.0 and she.position.y > world.on_land(d.x) - 235.0: she.hurt(Vector2(d.x, she.position.y))
		if d.age > 1.4: s.queue_free(); _spears.erase(d)


func _thorn(x: float, wait: float) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/environment/foes/thorn.webp")
	s.scale = Vector2.ONE * 0.62
	s.position = Vector2(x, position.y - 1100.0)
	world.add_child(s)
	world.move_child(s, world.traveller.get_index() + 1)
	_thorns.append({x = x, age = -wait, art = s, speed = 0.0})


func _move_thorns(delta: float, she: Traveller) -> void:
	for d in _thorns.duplicate():
		var was: float = d.age
		d.age += delta
		var ground := world.on_land(d.x)
		if was <= 0.0 and d.age > 0.0: world.warn(Vector2(d.x, ground), 0.85)
		if d.age < 0.55: continue
		d.speed = minf(d.speed + 4200.0 * delta, 1700.0)
		d.art.position.y += d.speed * delta
		if absf(she.position.x - d.x) < 32.0 and d.art.position.y > she.position.y - 230.0 and d.art.position.y < she.position.y: she.hurt(Vector2(d.x, she.position.y))
		if d.art.position.y > ground - 40.0: Sound.play(&"knock", 0.3, randf_range(0.7, 1.0)); d.art.queue_free(); _thorns.erase(d)


func _call_moth(at: Vector2) -> void:
	var m := Foe.new()
	m.set_meta(&"kind", "moth")
	m.set_meta(&"reach", 90.0)
	m.position = at
	world.add_child(m)
	world.move_child(m, world.traveller.get_index())
	m.world = world
	_moths.append(m)


func take(from: Vector2, power: int, all_round := false) -> bool:
	if gone or not awake: return false
	if all_round and open <= 0.0: open = 2.0
	if open <= 0.0:
		Sound.play(&"knock", 0.7, 0.8)
		return false
	life -= power
	_white = 1.0
	world.shake(5.0, 0.25)
	Sound.play(&"hit", 0.9, 0.75)
	if life <= 0: gone = true; world.call(&"freed_the_stone")
	return true


## Colour comes back into the wood, and it lets go of the ground.
func let_go() -> void:
	for m in _moths: if is_instance_valid(m) and not m.gone: m.take(m.position + Vector2(10, 0), 9, true)
	for l: Array in [_spears, _thorns]:
		for d: Dictionary in l: d.art.queue_free()
		l.clear()
	var t := create_tween().set_parallel()
	t.tween_property(_body, ^"modulate", Color(2.6, 1.9, 1.0, 1.0), 1.1)
	t.tween_property(_shut, ^"modulate:a", 0.0, 0.5)
	t.chain().tween_property(self, ^"position:y", position.y + 460.0, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(self, ^"modulate:a", 0.0, 1.9)
	await t.finished
	hide()
