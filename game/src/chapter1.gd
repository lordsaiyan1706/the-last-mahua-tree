extends Chapter
## Chapter 1: The Fading Bloom. From golden woodland, through the high boughs, to a grove losing its colour,
## under the old roots, and up to the tree that has stopped flowering.
## Placement lives in the scene; this script only says what happens.

const GOLD := {near = Color("ffd27a"), away = Color("6b6230"), shade = Color(0.76, 0.76, 0.68), sun = Vector2(0.64, 0.30), zoom = 0.92, lift = 0.0}
const HIGH := {near = Color("ffdf94"), away = Color("6f7a3c"), shade = Color(0.80, 0.82, 0.72), sun = Vector2(0.60, 0.26), zoom = 0.80, lift = -60.0}
const PALE := {near = Color("cfc3a2"), away = Color("5d6660"), shade = Color(0.74, 0.76, 0.76), sun = Vector2(0.62, 0.28), zoom = 0.86, lift = 0.0}
const DREAD := {near = Color("b9a78c"), away = Color("3a4448"), shade = Color(0.76, 0.76, 0.78), sun = Vector2(0.80, 0.34), zoom = 0.80, lift = 20.0}
const OLD := {near = Color("ea8436"), away = Color("173a37"), shade = Color(0.68, 0.72, 0.70), sun = Vector2(0.52, 0.50), zoom = 0.78, lift = 0.0}
const WAY: Array = [[2900, GOLD], [3300, HIGH], [3800, HIGH], [4300, GOLD], [5300, HIGH], [6900, HIGH], [7900, PALE], [9250, PALE], [9700, DREAD], [14900, DREAD], [16000, OLD], [17500, OLD], [18200, PALE], [20300, PALE]]
const POOLS := [[520, 210, 1.0], [1450, 260, 1.0], [2660, 190, 0.9], [4300, 240, 1.0], [5240, 190, 1.0], [6060, 200, 0.8], [6900, 160, 0.6], [7560, 170, 0.6], [8330, 130, 0.4], [9500, 170, 0.5], [15560, 160, 0.4], [19620, 180, 0.6], [20600, 210, 0.6], [21640, 340, 0.8]]
const CHASE_FROM := 9600.0               # the Fade comes when she passes here
const CHASE_LIGHT := 3                   # the light before the chase, and
const SAFE_LIGHT := 4                    # the one that holds the Fade back

var bridge_grown := false
var fade: Fade
var awake := {&"First": false, &"Second": false}
var gate_open := false
var bloom_air := 0.0                     # the opening: the glade as it was before the fading
var director: Opening
var air := {}                            # the opening: the air of a place that is not on the map
var _seeds := {}
var _pattern: Dictionary
var _scarf: Dictionary


func _ready() -> void:
	key = "chapter1"
	version = 2
	middle = 11500.0
	width = 23200.0
	ceiling = -900.0
	floor_line = 1900.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	for at: Array in [[21000.0, 0.50, 120.0], [22300.0, 0.50, 120.0]]:
		var m := PALE.duplicate()
		m.x = at[0]
		m.zoom = at[1]
		m.lift = at[2]
		moods.append(m)
	read_land("res://assets/environment/chapter1/pieces.json")
	for p: Array in POOLS: pools.append({x = float(p[0]), y = 1228.0 if p[0] == 1450 else (558.0 if p[0] == 6060 else on_land(p[0])), half = float(p[1]), power = float(p[2]), warm = 0.0})
	for s: Node2D in $SeedLamps.get_children():
		var at := s.position + Vector2(2.0, 474.0) * s.scale
		_seeds[s.name] = add_lamp(at, on_land(at.x) if s.name != &"First" else 582.0, 0.0)
	_scarf = add_lamp($ScarfStone.position + Vector2(0, -90), $ScarfStone.position.y, 0.0)
	_pattern = add_lamp($Pattern.position + Vector2(0, -154), $Pattern.position.y, 0.0)
	fade = Fade.new()
	add_child(fade)
	fade.setup(self, load("res://assets/environment/cloud.tres"))
	fade.caught.connect(_fallen.bind(true))
	for n in $Deer.get_children() + $Birds.get_children() + $Springs.get_children() + get_tree().get_nodes_in_group(&"crumble"): n.set(&"traveller", traveller)
	MahuaTree.show_life($Path/Mahua, 0.0)
	begin("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	if Journey.play_opening or "--opening" in OS.get_cmdline_user_args():
		Journey.play_opening = false
		director = Opening.new()
		add_child(director)
		director.play(self)


func _argument(arg: String) -> void:
	match arg:
		"--scarf": _restore_scarf()
		"--chase": _restore_scarf(); _restore_bridge(); light_index = CHASE_LIGHT
		"--woken": _restore_scarf(); _restore_bridge(); awake[&"First"] = true; awake[&"Second"] = true; _restore_lamps(); _restore_gate()


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	every_frame(delta)
	_chase()
	if fade.running: bloom.drain(fade.x + 80.0, delta)
	_beds()
	finish_frame(delta)


func mood(x: float) -> Dictionary:
	if not air.is_empty(): return air
	if bloom_air <= 0.0: return super(x)
	var m := super(x).duplicate()
	for k: String in ["near", "away", "shade", "sun"]: m[k] = lerp(m[k], GOLD[k], bloom_air)
	return m


func _woke(light: int) -> void:
	if light == SAFE_LIGHT: fade.hold_back(); shake(9.0, 1.2)


func _lost() -> bool: return traveller.position.y > (1640.0 if traveller.position.x < 8600.0 else 1400.0)
func _calm_down() -> void: fade.reset()


## Three sleeping songs, each harder than the last. The seeds hang where her leaps really go (tests/chapter1.tscn -- --songs).
func _songs() -> Array: return [
	{key = "wind", at = Vector2(2620, 1234), seconds = 5.0, creature = "bird", seeds = [Vector2(2790, 1115), Vector2(2960, 890), Vector2(3120, 955), Vector2(3325, 712), Vector2(3510, 580), Vector2(3650, 500), Vector2(3840, 545), Vector2(3970, 600)]},
	{key = "boughs", at = Vector2(6085, 564), seconds = 4.8, creature = "butterfly", seeds = [Vector2(6310, 465), Vector2(6448, 272), Vector2(6541, 228), Vector2(6700, 385), Vector2(6560, 205), Vector2(6440, 145), Vector2(6290, 228)]},
	{key = "chasm", at = Vector2(17925, 780), seconds = 8.6, creature = "deer", seeds = [Vector2(18091, 480), Vector2(18190, 425), Vector2(18354, 622), Vector2(18593, 385), Vector2(18790, 537), Vector2(18627, 284), Vector2(18530, 325), Vector2(18790, 410), Vector2(19040, 540), Vector2(19222, 361), Vector2(19330, 265), Vector2(19470, 455)]}]


func _own_feeling() -> StringName:
	if fade.running: return &"afraid"
	return &"wonder" if focus != Vector2.INF or (traveller.position.x > 20800.0 and not finished) else &""
func _own_hint() -> StringName: return &"run" if fade.running and traveller.position.x < CHASE_FROM + 700.0 else &""


func _chase() -> void:
	if fade.running:
		look_ahead = 330.0
		shake(clampf(1.0 - (traveller.position.x - fade.x) / 900.0, 0.0, 1.0) * 5.0 + 1.0, 0.4)
	else:
		look_ahead = 130.0
		if light_index == CHASE_LIGHT and not busy and traveller.position.x > CHASE_FROM and traveller.position.x < 15000.0:
			fade.start()
			shake(14.0, 1.4)


## Which places sound like what.
func _beds() -> void:
	var x := traveller.position.x
	var pale := smoothstep(7100.0, 8300.0, x)
	var vault := smoothstep(15300.0, 16000.0, x) * (1.0 - smoothstep(17900.0, 18500.0, x))
	var hunted := 1.0 if fade.running else 0.0
	Sound.bed(&"forest", 0.75 * (1.0 - pale))
	Sound.bed(&"lonely", 0.65 * pale * (1.0 - vault) * (1.0 - hunted * 0.6))
	Sound.bed(&"deep", 0.75 * vault)
	Sound.bed(&"calm", 0.0 if fade.running or fade.power > 0.3 else (0.55 - 0.15 * pale))
	Sound.bed(&"chase", 0.95 * hunted)
	Sound.bed(&"fade", clampf(1.25 - (x - fade.x) / 1100.0, 0.25, 1.0) * fade.power)
	var air := 0.0
	for d: Node2D in $WarmAir.get_children(): air = maxf(air, 1.0 - traveller.position.distance_to(Vector2(d.position.x, traveller.position.y)) / 420.0)
	Sound.bed(&"breath", maxf(0.0, air) * (0.5 if traveller.drafts.is_empty() else 0.9))
	Sound.bed(&"rolling", 0.8 if ($Stone as PushStone).sliding else 0.0)


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	var p := traveller.position
	if not traveller.is_on_floor(): return &""
	if not traveller.scarf_awake and absf(p.x - $ScarfStone.position.x) < TOUCH and absf(p.y - $ScarfStone.position.y) < 60.0: return &"scarf"
	if not bridge_grown and absf(p.x - $Pattern.position.x) < TOUCH and absf(p.y - $Pattern.position.y) < 60.0: return &"pattern"
	for k: StringName in awake:
		var at: Vector2 = _seeds[k].at
		if not awake[k] and absf(p.x - at.x) < TOUCH and p.y > at.y and p.y - at.y < 200.0: return k
	if not finished and absf(p.x - 21620.0) < 150.0: return &"mahua"
	return &""


func _touch(what: StringName) -> void:
	match what:
		&"scarf": _wake_scarf()
		&"pattern": _wake_pattern()
		&"First": _wake_lamp(&"First")
		&"Second": _wake_lamp(&"Second")
		&"mahua": _the_mahua()


# ------------------------------------------------------------------ story moments

## The pattern on the stone runs into her scarf: from now on it can carry her.
func _wake_scarf() -> void:
	_moment(traveller.position + Vector2(30, -150), 1.25)
	Sound.play(&"wake", 0.75, 1.12)
	var glow := spot(Vector2.ZERO, Vector2(10, 10), Color(1.0, 0.62, 0.22, 0.75))
	glow.position = $ScarfStone.position + Vector2(0, -90)
	var t := create_tween()
	t.tween_property($ScarfStone/Awake, ^"modulate:a", 1.0, 0.8)
	t.parallel().tween_method(func(v: float) -> void: _scarf.power = v, 0.0, 0.8, 0.8)
	t.parallel().tween_property(glow, ^"scale", Vector2.ONE * 5.0, 0.8)
	t.tween_property(glow, ^"position", traveller.position + Vector2(-6, -140), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(glow, ^"scale", Vector2.ONE * 13.0, 0.35)
	t.tween_property(glow, ^"modulate:a", 0.0, 0.6)
	await t.finished
	glow.queue_free()
	_restore_scarf()
	page.wisdom(WISDOM[&"wind"])
	_moment_over()


func _restore_scarf() -> void:
	traveller.scarf_awake = true
	if not traveller.wisdom.has(&"wind"): traveller.wisdom.append(&"wind")
	$ScarfStone/Awake.modulate.a = 1.0
	_scarf.power = 0.8


func _wake_pattern() -> void:
	_restore_scarf()                     # in case she walked past the first stone: the way ahead needs it
	_moment(Vector2(8860, 580), 0.80)
	Sound.play(&"wake", 0.8)
	get_tree().create_timer(1.3, false, true).timeout.connect(func() -> void: Sound.play(&"grow", 0.9))
	var t := create_tween()
	t.tween_property($Pattern/Awake, ^"modulate:a", 1.0, 1.3)
	t.parallel().tween_method(func(v: float) -> void: _pattern.power = v, 0.0, 0.8, 1.3)
	t.tween_method(_bridge_length, 0.0, 1.0, 2.8).set_trans(Tween.TRANS_SINE)
	# far behind her, something answers
	t.tween_callback(func() -> void: Sound.play(&"roar", 0.4, 0.7); shake(7.0, 1.8))
	t.tween_interval(1.4)
	await t.finished
	_restore_bridge()
	_moment_over()


func _bridge_length(v: float) -> void: (($Path/Bridge as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", v)


func _restore_bridge() -> void:
	bridge_grown = true
	$Pattern/Awake.modulate.a = 1.0
	_pattern.power = 0.8
	_bridge_length(1.0)
	($BridgeBody/Shape as CollisionPolygon2D).set_deferred(&"disabled", false)


func _lamp_glow(v: float, k: StringName) -> void:
	for n: StringName in [k, StringName(k + "Echo")]:
		_seeds[n].power = v * (1.0 if n == k else 0.7)
		(($SeedLamps.get_node(NodePath(n)) as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"tint", Color(0.3, 0.34, 0.32).lerp(Color.WHITE, v))


func _wake_lamp(k: StringName) -> void:
	awake[k] = true
	Sound.play(&"lamp", 0.8, 0.94 if k == &"First" else 1.06)
	_moment(_seeds[k].at + Vector2(0, 90), 0.9)
	var t := create_tween()
	t.tween_method(_lamp_glow.bind(k), 0.0, 1.0, 1.1)
	await t.finished
	# then look at the gate, so she (and the player) learn what the lamps are for
	focus = Vector2(17780, 590)
	focus_zoom = 0.86
	await get_tree().create_timer(1.8, false, true).timeout
	if awake[&"First"] and awake[&"Second"]:
		var g := create_tween()
		Sound.play(&"grow", 0.9, 0.85)
		shake(5.0, 2.4)
		g.tween_property($Path/Gate, ^"position:y", $Path/Gate.position.y + 470.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await g.finished
		_restore_gate(false)
	_moment_over()


func _restore_lamps() -> void:
	for k: StringName in awake: if awake[k]: _lamp_glow(1.0, k)


func _restore_gate(move := true) -> void:
	if gate_open: return
	gate_open = true
	if move: $Path/Gate.position.y += 470.0
	($GateBody/Shape as CollisionShape2D).set_deferred(&"disabled", true)


## The tree remembers for a breath, then forgets again. No cause is given: that belongs to later chapters.
func _the_mahua() -> void:
	finished = true
	_moment(Vector2(21560, 330), 0.46)
	Sound.play(&"wake", 0.9, 0.84)
	var t := create_tween()
	t.tween_method(_tree_life, 0.0, 0.42, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.7)
	t.tween_callback(func() -> void: $Petal.emitting = true)
	t.tween_method(_tree_life, 0.42, 0.0, 3.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(1.6)
	await t.finished
	_the_end("The Fading Bloom", "End of Chapter One", "chapter2")


func _tree_life(v: float) -> void:
	# only the colour in the wood returns; leaves and flowers stay lost
	(($Path/Mahua/Wood as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"life", v * 1.9)


# ------------------------------------------------------------------ saving

func _state() -> Dictionary: return {scarf = traveller.scarf_awake, bridge = bridge_grown, first = awake[&"First"], second = awake[&"Second"]}


func _restore(from: Dictionary) -> void:
	if from.get("scarf", false): _restore_scarf()
	if from.get("bridge", false): _restore_bridge()
	awake[&"First"] = from.get("first", false)
	awake[&"Second"] = from.get("second", false)
	_restore_lamps()
	if awake[&"First"] and awake[&"Second"]: _restore_gate()
