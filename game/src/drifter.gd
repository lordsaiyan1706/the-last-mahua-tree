class_name Drifter
extends StaticBody2D
## Something afloat that carries her: a turtle swimming to and fro, or a log on the river.
## metadata/half: half the width she can stand on. metadata/reach, pace: a turtle's journey, and seconds for a round trip. metadata/rise: a lift's travel up and down.

var traveller: Traveller
var velocity := Vector2.ZERO
var top := 0.0                           # where the water puts it; it rocks around this
var driven := false                      # moved by the chapter, not by itself
var _home := Vector2.ZERO
var _time := 0.0
var _dip := Vector2.ZERO
var _was_on := false


func _ready() -> void:
	add_to_group(&"drifter")
	_home = position
	top = position.y


func carries(who: Traveller) -> bool:
	return who.is_on_floor() and absf(who.position.x - position.x) < float(get_meta(&"half")) + 16.0 and absf(who.position.y - position.y) < 26.0


func home() -> void:
	position = _home
	top = _home.y
	velocity = Vector2.ZERO
	rotation = 0.0
	show()
	($Shape as CollisionPolygon2D).set_deferred(&"disabled", false)


func _physics_process(delta: float) -> void:
	_time += delta
	var on := traveller != null and carries(traveller)
	if on and not _was_on: _dip.y += 90.0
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
	position.y = top + _dip.x + sin(_time * 1.7 + _home.x) * 3.0
