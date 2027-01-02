# No class_name on purpose: see bloom.gd.
extends StaticBody2D
## What the light calls up on The Lamp Road. metadata/kind:
##   lift   a root with a flat back. When the open lamp lies on it, it rises and takes along whatever stands there. metadata/high: how far
##   bough  a root to stand on, there only in the light (also the lengths of a root bridge)
##   great  the sleeping root in the gorge: a lift as high as the wood. It carries the lamp and her, waits for her, and goes back down for her
##   bar    thorns from the walls of the gorge, lying
##   briar  thorns that close in the light and sleep in the dark
## metadata/late: only when the great root stands between the banks
## metadata/reach: how near the light must be. metadata/hold: seconds it stays when the light has gone; it trembles before it lets go.

var world: Node2D
var kind := ""
var up := 0.0                            # 0 asleep, 1 grown
var top := 0.0                           # a lift: the height of its back
var velocity := Vector2.ZERO
var lit := false
var _home := Vector2.ZERO
var _left := 0.0                         # seconds it will still hold
var _hold := 1.0
var _reach := 440.0
var _high := 0.0
var _time := 0.0
var rest := -1.0                         # the great root: where it stays when its work is done
var _gold := 0.0                         # its veins, when it is awake
var pace := 0.0                          # and how fast it goes
var held := false                        # the thorns over it are shut
var _bears := false                      # the lamp lay on it a moment ago
@onready var _shape: CollisionPolygon2D = $Shape


func _ready() -> void:
	kind = get_meta(&"kind")
	_hold = get_meta(&"hold", 1.0)
	_reach = get_meta(&"reach", 440.0)
	_high = get_meta(&"high", 0.0)
	_home = position
	top = position.y
	_time = position.x
	if not moves(): _shape.set_deferred(&"disabled", true)


func moves() -> bool: return kind == "lift" or kind == "great"
func middle() -> Vector2:
	if kind == "bar": return Vector2(6474.0, _home.y)
	return Vector2(_home.x, top) if moves() else _home + Vector2(0, -150.0 if kind == "briar" else 0.0)
func carries(who: Node2D) -> bool:
	if absf(who.position.x - position.x) < (222.0 if kind == "great" else 200.0) and absf(who.position.y - top) < 26.0: return true
	var lamp: Node2D = world.lamp                                         # or standing on the lamp that lies on it
	return who != lamp and absf(who.position.x - lamp.position.x) < 84.0 and absf(who.position.y - (lamp.position.y - 108.0)) < 22.0 and carries(lamp)


func set_now(v: float) -> void:
	up = v
	_left = _hold if v > 0.5 else 0.0
	if moves(): top = _home.y - _high * up; position.y = top
	pace = 0.0
	_show()


func _physics_process(delta: float) -> void:
	if world == null or world.director != null: return
	_time += delta
	if kind == "great": return _great(delta)
	var before := lit
	lit = (world.may_grow(self) and (has_meta(&"late") or world.light_at(middle(), _reach, kind == "bough"))) if kind != "lift" else (world.lamp_on(self) or world.she_on(self))
	if lit: _left = _hold
	else: _left = maxf(0.0, _left - delta)
	var goal := 1.0 if _left > 0.0 else 0.0
	if kind in ["briar", "bar"] and goal > up and world.in_the_way(self): goal = up                # it never closes on her, nor on the lamp
	var was := up
	match kind:
		"lift": up = move_toward(up, goal, delta * (215.0 if goal > up else 80.0) / _high)
		"bough": up = move_toward(up, goal, delta * (3.4 if goal > up else 2.4))
		"briar", "bar": up = move_toward(up, goal, delta * (2.6 if goal > up else 2.2))
	if lit and not before and was < 0.05: _sound(true)
	elif goal < was and was >= 1.0: _sound(false)
	if kind == "lift": _carry(_home.y - _high * smoothstep(0.0, 1.0, up) if up < 1.0 else _home.y - _high)
	_show()


## Its back is now at y, and whoever stands there comes along.
func _carry(y: float) -> void:
	var dy := y - top
	if dy != 0.0:
		for who: Node2D in [world.traveller, world.lamp].filter(carries):
			if who is Traveller: who.position.y += dy
			else: who.position.y = y - 0.5; (who as PushStone).velocity.y = 0.0
	top = y
	position.y = y
	# whoever lands on the lamp cannot press it through the root it lies on
	var lamp: Node2D = world.lamp
	var over: bool = absf(lamp.position.x - position.x) < 186.0 and not world.afloat
	if _bears and over and lamp.position.y > y + 3.0 and lamp.position.y < y + 180.0: lamp.position.y = y - 0.5; (lamp as PushStone).velocity.y = 0.0
	_bears = over and absf(lamp.position.y - y) < 26.0
	# and who stands on it is taken along with it, or the two would wedge and the lamp would be pushed down a little in every frame
	var she: Traveller = world.traveller
	var on: float = lamp.position.y - 110.0
	if _bears and dy < 0.0 and absf(she.position.x - lamp.position.x) < 84.0 and she.position.y > on and she.position.y < on + 46.0: she.position.y = on; she.velocity.y = minf(she.velocity.y, 0.0)


## Does the lamp lie on its back, lit or not?
func bears() -> bool: return absf(world.lamp.position.x - position.x) < 196.0 and absf(world.lamp.position.y - top) < 40.0


## It wakes when the open lamp lies on it and she stands there too. On its way it does not mind the dark. If she steps off it waits; if she has gone down it comes for her.
func _great(delta: float) -> void:
	var she: Traveller = world.traveller
	var aboard := carries(she)
	var goal := 0.0
	held = false
	if rest >= 0.0: goal = clampf((top - (_home.y - _high * rest)) * 1.2, -230.0, 230.0)
	elif up <= 0.0: goal = 20.0 if world.lamp_on(self) and aboard and absf(she.position.x - position.x) < 165.0 and absf(world.lamp.position.x - position.x) < 150.0 else 0.0
	elif not bears() or she.position.y > top + 420.0: goal = -330.0
	elif aboard:
		goal = 262.0
		held = top - 300.0 < world.THORN and top > world.THORN and world.thorns_shut()
		if held: goal = 0.0
		goal = minf(goal, 40.0 + (top - _home.y + _high) * 1.1)
	if goal > 0.0 and up <= 0.0: _sound(true); world.it_wakes()
	pace = move_toward(pace, goal, delta * (900.0 if held or goal < pace else 240.0))
	var was := up
	up = clampf(up + pace * delta / _high, 0.0, 1.0)
	if up == was: pace = 0.0 if up in [0.0, 1.0] and goal == 0.0 else pace
	_carry(_home.y - _high * up)
	_gold = move_toward(_gold, 0.0 if up <= 0.0 else (0.16 if rest >= 0.0 else (0.42 if world.lamp.open else 0.14)), delta * 0.7)
	for v: String in ["Veins", "Veins0", "Veins1"]: (get_node(v) as Sprite2D).modulate.a = _gold * (0.88 + 0.12 * sin(_time * 1.9))
	($Picture as Sprite2D).position.x = sin(_time * 40.0) * (1.8 if held else 0.0)
	_show()


func _sound(rising: bool) -> void:
	var near := clampf(1.0 - _home.distance_to(world.traveller.position) / 1500.0, 0.0, 1.0)
	if near <= 0.02: return
	if kind in ["briar", "bar"]: Sound.play(&"briar", (0.55 if rising else 0.3) * near, randf_range(0.94, 1.06) if rising else 0.8)
	elif rising: Sound.play(&"root_up", (0.75 if moves() else 0.42) * near, randf_range(0.92, 1.12), 2)
	else: Sound.play(&"root_down", 0.5 * near, randf_range(0.9, 1.1))


func _show() -> void:
	var tremble := sin(_time * 46.0) * 2.2 if up >= 1.0 and _left < minf(1.1, _hold * 0.6) and not lit else 0.0
	if kind == "great": return
	var art := $Picture as Sprite2D
	if kind == "lift":
		art.position.x = tremble
		return
	var solid := up > 0.55
	if _shape.disabled == solid: _shape.set_deferred(&"disabled", not solid)
	var e := 1.0 - pow(1.0 - up, 3.0)
	art.modulate.a = smoothstep(0.0, 0.35, up)
	if kind == "bough":
		var way: float = get_meta(&"way", 0.0)
		art.scale.x = signf(art.scale.x) * absf(float(get_meta(&"size", 1.0))) * lerpf(0.25, 1.0, e) if way != 0.0 else art.scale.x
		art.position = Vector2(tremble, (1.0 - e) * 60.0)
	else: art.scale.y = float(get_meta(&"size", 1.0)) * lerpf(0.12, 1.0, e)
	var asleep := get_node_or_null(^"Asleep") as Sprite2D
	if asleep != null: asleep.modulate.a = (1.0 - e) * (0.34 if kind == "bough" else 1.0)
