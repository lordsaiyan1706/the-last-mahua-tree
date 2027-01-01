class_name Drifter
extends StaticBody2D
## Something afloat that carries her: a turtle swimming to and fro, or a log on the river.
## metadata/half: half the width she can stand on. metadata/reach, pace: a turtle's journey, and seconds for a round trip. metadata/calm: no rocking. metadata/rise: a lift's travel up and down.

var traveller: Traveller
var velocity := Vector2.ZERO
var top := 0.0                           # where the water puts it; it rocks around this
var driven := false                      # moved by the chapter, not by itself
var _home := Vector2.ZERO
var _time := 0.0
var _dip := Vector2.ZERO
var _was_on := false
var _under := 0.0                        # a shy turtle: how far it has sunk
var _tired := 0.0


func _ready() -> void:
	add_to_group(&"drifter")
	_home = position
	top = position.y


## The water it lies on, if it does.
func _afloat() -> Water:
	if has_meta(&"rise"): return null
	for w: Water in get_tree().get_nodes_in_group(&"water"):
		if position.x > w.global_position.x and position.x < w.global_position.x + w.size.x and absf(top - w.surface()) < 90.0: return w
	return null


func carries(who: Traveller) -> bool:
	return who.is_on_floor() and absf(who.position.x - position.x) < float(get_meta(&"half")) + 16.0 and absf(who.position.y - position.y) < 26.0


## A shy turtle bears her for a moment, trembles, and goes under; then it comes up again. metadata/dive: seconds it bears her.
func _breathe(delta: float, on: bool) -> void:
	var patience: float = get_meta(&"dive")
	if _tired <= 0.0:
		if on or _dip.y > 40.0: _tired = 0.001
		return
	_tired += delta
	var art := $Picture as Sprite2D
	art.position.x = sin(_time * 55.0) * 2.4 if _tired > patience * 0.45 and _tired < patience else 0.0
	if _tired > patience * 0.45 and _tired < patience and traveller != null and randf() < delta * 7.0:
		var w: Node = get_tree().current_scene.get(&"small")
		if w != null: w.ring(global_position + Vector2(randf_range(-120, 120), 26.0))
	if _tired > patience and _tired - delta <= patience: Sound.play(&"bubble", 0.6, 0.8)
	_under = 150.0 * smoothstep(patience, patience + 0.55, _tired) * (1.0 - smoothstep(patience + 2.0, patience + 2.9, _tired))
	if _tired > patience + 2.9: _tired = 0.0


func home() -> void:
	_under = 0.0
	_tired = 0.0
	position = _home
	top = _home.y
	velocity = Vector2.ZERO
	rotation = 0.0
	show()
	($Shape as CollisionPolygon2D).set_deferred(&"disabled", false)


func _physics_process(delta: float) -> void:
	_time += delta
	var on := traveller != null and carries(traveller)
	var w := _afloat()
	if on and not _was_on:
		_dip.y += 90.0
		if w != null: w.press(position.x, float(get_meta(&"half")) * 0.55, 210.0)          # her weight comes down on it, and it on the water
	elif w != null and absf(_dip.y) > 6.0: w.press(position.x, float(get_meta(&"half")) * 0.6, _dip.y * 5.0 * delta)
	_was_on = on
	_dip.y += ((9.0 if on else 0.0) - _dip.x) * 60.0 * delta - _dip.y * 5.0 * delta
	_dip.x += _dip.y * delta
	if has_meta(&"rise"):                    # a lift: up and down, taking her along
		var was := top
		top = _home.y + sin(_time * TAU / float(get_meta(&"pace")) + _home.x) * float(get_meta(&"rise"))
		if on and top < was: traveller.position.y += top - was
	elif not driven:
		var pace: float = get_meta(&"pace")
		var reach: float = get_meta(&"reach")
		var a := _time * TAU / pace + _home.x * 0.01
		velocity.x = cos(a) * reach * TAU / pace
		position.x = _home.x + sin(a) * reach
		var art := $Picture as Sprite2D
		if absf(velocity.x) > 12.0: art.scale.x = absf(art.scale.x) * signf(velocity.x)
		art.frame = [0, 1, 2, 1][int(_time * 3.2) % 4]
	else: position.x += velocity.x * delta
	if has_meta(&"dive"): _breathe(delta, on)
	if has_meta(&"calm"): position.y = top; return          # so still that a stone can be slid onto it
	position.y = top + _under + _dip.x + (sin(_time * 1.7 + _home.x) * 3.0 if w == null else -0.5 * w.height(position.x))          # it lies on the waves
