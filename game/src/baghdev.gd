# No class_name on purpose: see bloom.gd.
extends Node2D
## Baghdev. Agreed with the project lead, 27 Dec 2026 (docs/characters/BAGHDEV.md, section 11):
## he is simply there; he is never fought, chased, touched or explained; he makes no sound; there is no gesture, offering or light about him.
## If she comes at him he is gone. If she is still, he stays, looks, turns, and walks, and she may follow at a distance.

const PACE := 128.0                      # world px a second
const FACES := {&"calm": 0, &"breath": 1, &"watchful": 2, &"gentle": 3, &"blink": 4, &"listening": 5, &"three_quarter": 6, &"front": 7}

var here := false                        # can be seen, and is in no hurry to change that
var walking := false
var pace := PACE
var facing := -1.0
var _walk: Texture2D
var _stand: Texture2D
var _book: Dictionary
var _now: Sprite2D
var _old: Sprite2D
var _what := ""
var _way := 0.0                          # how far he has walked, for his paws
var _t := 0.0
var _hold := 0.0                         # seconds the present look still lasts
var _turning := false


func _ready() -> void:
	_book = (load("res://assets/characters/baghdev/moves.json") as JSON).data
	_walk = load("res://assets/characters/baghdev/walk.webp")
	_stand = load("res://assets/characters/baghdev/stand.webp")
	_old = _sprite()
	_now = _sprite()
	modulate.a = 0.0
	_show("stand", 0, true)


func _sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.scale = Vector2.ONE / float(_book.sharp)
	s.self_modulate = Color(0.80, 0.87, 1.0)                # the night on him, as on everything
	add_child(s)
	return s


func _show(sheet: String, frame: int, at_once := false) -> void:
	var what := "%s%d%d" % [sheet, frame, int(facing)]
	if what == _what: return
	if not at_once:                                          # one drawing melts into the next, as in slow film
		_old.texture = _now.texture
		_old.hframes = _now.hframes
		_old.vframes = _now.vframes
		_old.frame = _now.frame
		_old.flip_h = _now.flip_h
		_old.offset = _now.offset
		_now.modulate.a = 0.0
	_what = what
	var b: Dictionary = _book[sheet]
	_now.texture = _walk if sheet == "walk" else _stand
	_now.frame = 0
	_now.hframes = int(b.cols)
	_now.vframes = int(b.rows)
	_now.frame = frame
	_now.flip_h = facing < 0.0
	_now.offset = Vector2(-float(_book.foot[0]) if facing > 0.0 else float(_book.foot[0]) - float(b.size[0]), -float(_book.foot[1]))
	if at_once: _now.modulate.a = 1.0; _old.texture = null


func look(face: StringName, seconds: float) -> void:
	_hold = seconds
	_show("stand", FACES[face])


## Turns round, in his own time.
func turn(to: float) -> void:
	if facing == to or _turning: return
	_turning = true
	for step: Array in [[&"three_quarter", facing], [&"front", facing], [&"three_quarter", to]]:
		facing = step[1]
		look(step[0], 0.6)
		await get_tree().create_timer(0.52, false, true).timeout
	facing = to
	look(&"calm", 0.7)
	await get_tree().create_timer(0.6, false, true).timeout
	_turning = false


func _process(delta: float) -> void:
	_t += delta
	modulate.a = move_toward(modulate.a, 1.0 if here else 0.0, delta * (0.9 if here else 2.4))
	if walking:
		_way += pace * delta
		position.x += pace * facing * delta
		var n := int(_book.frames)
		_show("walk", posmod(int(_way / float(_book.per_cycle) * n), n), true)
		return
	_now.modulate.a = move_toward(_now.modulate.a, 1.0, delta * (11.0 if _turning else 4.5))
	if _now.modulate.a >= 1.0: _old.texture = null
	_hold -= delta
	if _hold <= 0.0 and not _turning: look(&"breath" if fmod(_t, 4.6) < 2.3 else &"calm", 0.0)
