class_name Rope
extends Node2D
## A hanging root of the banyan to swing on: a pendulum with her weight at its end. The node is where it hangs from. metadata/length: px.
## angle: 0 straight down, more to the right. turn: how fast it changes, per second. Gravity is that of her jumps, so letting go changes nothing but what holds her. (0.68)

const GRAVITY := 2.0 * 250.0 / (0.42 * 0.42)      # as in traveller.gd: jump_height, time_to_top
const BODY := 82.0                       # px from her hands down to the middle of her weight
const PUMP := 2.0                        # what she can do herself, leaning into it: a third of what gravity does
const HIGH := 1.08                       # radians: near this she cannot add any more
const HOLD := 0.92                       # she slides down to here, of its length
var traveller: Traveller
var length := 430.0
var angle := 0.0
var turn := 0.0
var grip := 400.0                        # px: where her hands are
var pull := 1.0                          # how heavily it is drawn: 1 hanging still, almost 3 at the bottom of a great swing, less at the top
var _give := Vector2.ZERO                # it gives a little under her: px, px/s
var _held := false
var _line := Line2D.new()
var _time := randf() * 6.0
var _whoosh := 0.0
var _creak := 0.0
var _after := 0.0                        # its free end comes later than the rest


func _ready() -> void:
	length = get_meta(&"length", 430.0)
	grip = length * HOLD
	_line.width = 50.0                       # its fibres are 9 px of that; the rest is room for rootlets and leaves
	_line.set_meta(&"core", 9.0)
	_line.joint_mode = Line2D.LINE_JOINT_ROUND
	_line.texture = load("res://assets/environment/banyan/root_%d.webp" % (absi(int(global_position.x)) / 10 % 3))
	_line.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	add_child(_line)
	var tuft := Sprite2D.new()
	tuft.name = "Tuft"
	tuft.texture = load("res://assets/environment/chapter3/tip.webp")
	tuft.scale = Vector2.ONE * 0.24
	add_child(tuft)


func down() -> Vector2: return Vector2(sin(angle), cos(angle))
func along() -> Vector2: return Vector2(cos(angle), -sin(angle))
func reach() -> float: return grip + BODY
func at(px: float) -> Vector2: return global_position + down() * (px + _give.x)
func hands() -> Vector2: return at(grip)
## How fast the middle of her moves, and which way: always along the arc.
func speed() -> Vector2: return along() * turn * reach()


## She has it. What she brought along the arc stays with her; what she brought along the root pulls it taut.
func start(v: Vector2, where: Vector2) -> void:
	_held = true
	grip = clampf((where - global_position).dot(down()), length * 0.56, length * 0.95)
	turn = clampf(v.dot(along()) / reach(), -3.4, 3.4)
	_give.y = clampf(v.dot(down()) * 0.22, -60.0, 190.0)
	_creak = 0.0
	Sound.play(&"rustle_1", 0.6)


func leave() -> void:
	_held = false
	_give.y = -110.0
	Sound.play(&"rustle_2", 0.6, 1.2)


## One step of the pendulum. wish: which way she leans.
func drive(delta: float, wish: float) -> void:
	grip = move_toward(grip, length * HOLD, 95.0 * delta)                     # her own weight draws her down to where it is thick
	var steps := 2
	var h := delta / steps
	for i in steps:
		var g := GRAVITY / reach()
		# how high this swing will go, from all it has now: speed and height together
		var top := acos(clampf(1.0 - (0.5 * turn * turn / g + 1.0 - cos(angle)), -1.0, 1.0))
		var help := PUMP * cos(angle) * (1.0 if wish * turn >= 0.0 or absf(turn) < 0.2 else 0.86)          # only in time with the swing does it add up
		if wish * turn > 0.0: help *= 1.0 - smoothstep(HIGH - 0.30, HIGH, top)
		var push := -g * sin(angle) + wish * help
		push -= turn * (0.06 + 0.035 * absf(turn))                            # the air
		push -= signf(angle) * maxf(0.0, absf(angle) - 1.22) * 60.0           # nearly level the root goes slack
		turn += push * h
		angle += turn * h
	pull = maxf(0.0, cos(angle) + turn * turn * reach() / GRAVITY)
	_whoosh -= delta
	_creak -= delta
	if absf(turn) > 1.7 and absf(angle) < 0.2 and _whoosh <= 0.0: _whoosh = 0.5; Sound.play(&"openair", 0.16 + 0.10 * absf(turn), 0.8)
	if pull > 1.7 and absf(angle) < 0.3 and _creak <= 0.0: _creak = 0.9; Sound.play(&"creak", 0.10 + 0.10 * pull, randf_range(0.72, 0.84))


## Something stands in the way: she is where she is, and it throws her back a little.
func meet(where: Vector2) -> void:
	var d := where - global_position
	angle = atan2(d.x, d.y)
	turn *= -0.28


func _physics_process(delta: float) -> void:
	_time += delta
	if not _held:
		pull = lerpf(pull, 0.25, 1.0 - exp(-5.0 * delta))
		turn += (-GRAVITY / (length * 0.66) * sin(angle) + 0.28 * sin(_time * 0.9)) * delta          # without her it is light, and quicker
		turn *= exp(-0.75 * delta)
		angle += turn * delta
		if traveller != null and traveller.rope == null and traveller.bend == null and traveller._regrab <= 0.0 and not traveller.is_on_floor() and not traveller.held and not traveller.mounted:
			var h := traveller.position + Vector2(traveller.facing * 20.0, -140.0)
			var far := (h - global_position).dot(down())
			var off := absf((h - global_position).dot(along()))
			if far > length * 0.55 and far < length * 1.2 and off < 62.0: traveller.take_rope(self)
	_give.y += ((6.0 * (pull - 0.25) if _held else 0.0) - _give.x) * 260.0 * delta - _give.y * 13.0 * delta
	_give.x += _give.y * delta
	_after = lerpf(_after, turn, 1.0 - exp(-7.0 * delta))
	if not _held: show_it()                  # with her on it, it is drawn when she has moved: her hands are never beside it


## Taut down to her hands; below them its end hangs free and comes after. Without her it bows as a whole.
func show_it() -> void:
	var points := PackedVector2Array()
	var slack := 1.0 - clampf(pull / 1.6, 0.0, 1.0)
	for i in 17:
		var u := i / 16.0
		var far := (length + _give.x) * u
		var p := down() * far
		p += along() * sin(u * PI) * (-_after * (3.0 + 8.0 * slack) + (1.0 + 4.0 * slack) * sin(_time * 1.3 + u * 3.0))
		if _held:
			var hand := grip / length
			if u < hand: p = p.lerp(down() * far, smoothstep(0.0, hand, u))                   # where she holds it, it is where her hands are
			else: p = down() * far - along() * _after * 14.0 * pow((u - hand) / maxf(0.02, 1.0 - hand), 1.4)
		points.append(p)
	_line.points = points
	var t := get_node(^"Tuft") as Sprite2D
	t.position = points[-1]
	t.rotation = -angle + clampf(_after * 0.16, -0.5, 0.5)
