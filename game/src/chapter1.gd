extends ForestWorld
## Chapter 1: The Fading Bloom. From golden woodland, through the high boughs, to a grove losing its colour,
## under the old roots, and up to the tree that has stopped flowering.
## Placement lives in the scene; this script only says what happens.

const GOLD := {near = Color("ffd27a"), away = Color("6b6230"), shade = Color(0.76, 0.76, 0.68), sun = Vector2(0.64, 0.30), zoom = 0.92, lift = 0.0}
const HIGH := {near = Color("ffdf94"), away = Color("6f7a3c"), shade = Color(0.80, 0.82, 0.72), sun = Vector2(0.60, 0.26), zoom = 0.80, lift = -60.0}
const PALE := {near = Color("cfc3a2"), away = Color("5d6660"), shade = Color(0.74, 0.76, 0.76), sun = Vector2(0.62, 0.28), zoom = 0.86, lift = 0.0}
const OLD := {near = Color("ea8436"), away = Color("173a37"), shade = Color(0.68, 0.72, 0.70), sun = Vector2(0.52, 0.50), zoom = 0.78, lift = 0.0}
const WAY: Array = [[4300, GOLD], [5300, HIGH], [6900, HIGH], [7900, PALE], [9250, PALE], [10000, OLD], [11500, OLD], [12200, PALE], [14300, PALE]]
const POOLS := [[520, 210, 1.0], [1450, 260, 1.0], [2660, 190, 0.9], [3560, 150, 0.7], [4300, 240, 1.0], [5240, 190, 1.0], [6060, 200, 0.8], [6900, 160, 0.6], [7560, 170, 0.6], [8330, 130, 0.4], [9560, 160, 0.4], [13620, 180, 0.6], [14600, 210, 0.6], [15640, 340, 0.8]]
const LOST := 1640.0                     # below this she has fallen
const SAVE := "user://journey.cfg"
const TOUCH := 125.0

@onready var page: Page = $Page
var light_index := -1                    # the last crook she woke; -1 is the beginning
var gathered := {}                       # names of flowers and feathers she has taken
var bridge_grown := false
var awake := {&"First": false, &"Second": false}
var gate_open := false
var finished := false
var busy := false                        # a story moment or a fall is playing
var _start: Vector2
var _saves := false
var _crooks: Array[Dictionary] = []
var _seeds := {}
var _pattern: Dictionary
var _title_up := true
var _petals := 0.0


func _ready() -> void:
	middle = 8500.0
	width = 16560.0
	ceiling = -900.0
	floor_line = 1900.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	for at: Array in [[15000.0, 0.50, 120.0], [16300.0, 0.50, 120.0]]:
		var m := PALE.duplicate()
		m.x = at[0]
		m.zoom = at[1]
		m.lift = at[2]
		moods.append(m)
	_start = traveller.position
	var land: Array = (load("res://assets/environment/chapter1/pieces.json") as JSON).data.land
	for p: Array in POOLS: pools.append({x = float(p[0]), y = 1228.0 if p[0] == 1450 else (558.0 if p[0] == 6060 else _on_land(land, p[0])), half = float(p[1]), power = float(p[2]), warm = 0.0})
	open_world()
	for c: Node2D in $Lights.get_children():
		var lamp := add_lamp(c.position + Vector2(39 * 0.8, -168 * 0.8), c.position.y, 0.0)
		_crooks.append({node = c, lamp = lamp})
	for s: Node2D in $SeedLamps.get_children():
		var at := s.position + Vector2(2.0, 474.0) * s.scale
		_seeds[s.name] = add_lamp(at, _on_land(land, at.x) if s.name != &"First" else 582.0, 0.0)
	_pattern = add_lamp($Pattern.position + Vector2(0, -154), $Pattern.position.y, 0.0)
	for v: Area2D in $Vines.get_children():
		v.body_entered.connect(func(b: Node2D) -> void: if b == traveller: traveller.climbable = v)
		v.body_exited.connect(func(b: Node2D) -> void: if b == traveller and traveller.climbable == v: traveller.climbable = null)
	for n in $Deer.get_children() + $Birds.get_children(): n.set(&"traveller", traveller)
	traveller.reached.connect(_touched)
	page.begin_again.connect(_begin_again)
	page.return_to_light.connect(_fallen)
	MahuaTree.show_life($Path/Mahua, 0.0)
	_saves = get_tree().current_scene == self and OS.get_cmdline_user_args().is_empty()
	if _saves: _load()
	_arguments()
	settle_camera()
	_follow_air()
	if light_index < 0 and OS.get_cmdline_user_args().is_empty(): page.title("The Last Mahua Tree", "Chapter One:  The Fading Bloom")
	else: _title_up = false
	page.fade(0.0, 1.6)


func _on_land(land: Array, x: float) -> float:
	for line: Array in land:
		if x < line[0][0] or x > line[-1][0]: continue
		for i in line.size() - 1:
			if line[i + 1][0] >= x: return remap(x, line[i][0], line[i + 1][0], line[i][1], line[i + 1][1]) if line[i + 1][0] > line[i][0] else line[i][1]
	return 1000.0


## For stills and tests: --x= --y= --camera=x,y --zoom= --woken --shot=file
func _arguments() -> void:
	for arg in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--x": traveller.place(Vector2(value.to_float(), _on_land((load("res://assets/environment/chapter1/pieces.json") as JSON).data.land, value.to_float()) - 2.0))
			"--y": traveller.place(Vector2(traveller.position.x, value.to_float()))
			"--zoom": player_zoom = value.to_float()
			"--camera": camera.position = Vector2(value.get_slice(",", 0).to_float(), value.get_slice(",", 1).to_float()); still = true
			"--woken": _restore_bridge(); awake[&"First"] = true; awake[&"Second"] = true; _restore_lamps(); _restore_gate()
			"--demo":
				var demo: Node = (load("res://src/demo.gd") as GDScript).new()
				demo.set(&"plan", demo.get(&"CHAPTER")[StringName(value)])
				add_child(demo)
			"--shot": page.dark.color.a = 0.0; screenshot(value)


func _process(delta: float) -> void:
	player_zoom = clampf(player_zoom + Input.get_axis(&"zoom_out", &"zoom_in") * delta, 0.8, 2.0)
	if _title_up and traveller.position.x > _start.x + 170.0:
		_title_up = false
		page.clear_title()
	_gather(delta)
	_hints()
	for i in _crooks.size():
		var c := _crooks[i]
		if not busy and i > light_index and traveller.is_on_floor() and absf(traveller.position.x - c.node.position.x) < 80.0 and absf(traveller.position.y - c.node.position.y) < 80.0:
			light_index = i
			_save()
		var goal := 1.0 if i <= light_index else 0.0
		c.lamp.power = move_toward(c.lamp.power, goal * (0.94 + 0.06 * sin(Time.get_ticks_msec() * 0.003 + i)), delta * 1.4)
		(c.node.get_node(^"Awake") as Sprite2D).modulate.a = c.lamp.power
	if traveller.position.y > LOST and not busy: _fallen()
	move_camera(delta)
	_follow_air()
	update_air()


func _follow_air() -> void:
	$Pollen.position = camera.position
	$FallingLeaves.position = camera.position + Vector2(200, -420)


# ------------------------------------------------------------------ gathering and hints

func _gather(delta: float) -> void:
	var heart := traveller.position + Vector2(0, -105)
	for kind: Node in [$Flowers, $Feathers]:
		for f: Sprite2D in kind.get_children():
			var key := kind.name + "/" + f.name
			if gathered.has(key): continue
			if not f.has_meta(&"home"): f.set_meta(&"home", f.position.y)
			f.position.y = float(f.get_meta(&"home")) + 7.0 * sin(Time.get_ticks_msec() * 0.0021 + f.position.x)
			f.rotation = 0.08 * sin(Time.get_ticks_msec() * 0.0013 + f.position.x)
			var middle_of := f.position + Vector2(0, 37)
			if absf(middle_of.x - heart.x) > 62.0 or absf(middle_of.y - heart.y) > 125.0: continue
			gathered[key] = true
			var t := f.create_tween().set_parallel()
			t.tween_property(f, ^"position", heart + Vector2(-20, -40), 0.35).set_ease(Tween.EASE_IN)
			t.tween_property(f, ^"scale", f.scale * 0.35, 0.35)
			t.chain().tween_property(f, ^"modulate:a", 0.0, 0.12)
			page.gathered(count("Flowers"), $Flowers.get_child_count(), count("Feathers"), $Feathers.get_child_count())


func count(kind: String) -> int:
	return gathered.keys().filter(func(k: String) -> bool: return k.begins_with(kind)).size()


func _hints() -> void:
	page.hint = &""
	if busy: return
	if _touchable() != &"":
		if traveller.interacting <= 0.0: page.hint = &"touch"
		return
	for h: Marker2D in $Hints.get_children():
		if absf(h.position.x - traveller.position.x) < float(h.get_meta(&"reach")) and absf(h.position.y - traveller.position.y) < 170.0 and not traveller.climbing: page.hint = h.get_meta(&"text")


## What her hand would find here.
func _touchable() -> StringName:
	var p := traveller.position
	if not traveller.is_on_floor(): return &""
	if not bridge_grown and absf(p.x - $Pattern.position.x) < TOUCH and absf(p.y - $Pattern.position.y) < 60.0: return &"pattern"
	for k: StringName in awake:
		var at: Vector2 = _seeds[k].at
		if not awake[k] and absf(p.x - at.x) < TOUCH and p.y > at.y and p.y - at.y < 200.0: return k
	if not finished and absf(p.x - 15620.0) < 150.0: return &"mahua"
	return &""


func _touched() -> void:
	if busy: return
	match _touchable():
		&"pattern": _wake_pattern()
		&"First": _wake_lamp(&"First")
		&"Second": _wake_lamp(&"Second")
		&"mahua": _the_mahua()


# ------------------------------------------------------------------ story moments

func _moment(look: Vector2, zoom: float) -> void:
	busy = true
	traveller.held = true
	focus = look
	focus_zoom = zoom


func _moment_over() -> void:
	focus = Vector2.INF
	traveller.held = false
	busy = false
	_save()


func _wake_pattern() -> void:
	_moment(Vector2(8780, 640), 0.80)
	var t := create_tween()
	t.tween_property($Pattern/Awake, ^"modulate:a", 1.0, 1.3)
	t.parallel().tween_method(func(v: float) -> void: _pattern.power = v, 0.0, 0.8, 1.3)
	t.tween_method(_bridge_length, 0.0, 1.0, 2.8).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.5)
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
	_moment(_seeds[k].at + Vector2(0, 90), 0.9)
	var t := create_tween()
	t.tween_method(_lamp_glow.bind(k), 0.0, 1.0, 1.1)
	await t.finished
	# then look at the gate, so she (and the player) learn what the lamps are for
	focus = Vector2(11780, 590)
	focus_zoom = 0.86
	await get_tree().create_timer(1.8, false, true).timeout
	if awake[&"First"] and awake[&"Second"]:
		var g := create_tween()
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
	_moment(Vector2(15560, 330), 0.46)
	var t := create_tween()
	t.tween_method(_tree_life, 0.0, 0.42, 3.0).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.7)
	t.tween_callback(func() -> void: $Petal.emitting = true)
	t.tween_method(_tree_life, 0.42, 0.0, 3.6).set_trans(Tween.TRANS_SINE)
	t.tween_interval(1.6)
	await t.finished
	page.title("The Fading Bloom", "End of Chapter One")
	await get_tree().create_timer(4.0, false, true).timeout
	page.clear_title()
	_moment_over()


func _tree_life(v: float) -> void:
	# only the colour in the wood returns; leaves and flowers stay lost
	(($Path/Mahua/Wood as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"life", v * 1.9)


# ------------------------------------------------------------------ falling, saving

func _fallen() -> void:
	if busy: return
	busy = true
	traveller.held = true
	await page.fade(1.0, 0.28)
	traveller.place(_start if light_index < 0 else (_crooks[light_index].node as Node2D).position + Vector2(-10, -8))
	settle_camera()
	await get_tree().create_timer(0.15, false, true).timeout
	traveller.held = false
	busy = false
	page.fade(0.0, 0.45)


func _save() -> void:
	if not _saves: return
	var f := ConfigFile.new()
	for k: Array in [["light", light_index], ["gathered", gathered.keys()], ["bridge", bridge_grown], ["first", awake[&"First"]], ["second", awake[&"Second"]], ["finished", finished]]: f.set_value("chapter1", k[0], k[1])
	f.save(SAVE)


func _load() -> void:
	var f := ConfigFile.new()
	if f.load(SAVE) != OK: return
	var read := func(k: String, otherwise: Variant) -> Variant: return f.get_value("chapter1", k, otherwise)
	light_index = clampi(read.call("light", -1), -1, _crooks.size() - 1)
	for k: String in read.call("gathered", []):
		var n := get_node_or_null(NodePath(k)) as Sprite2D
		if n != null: gathered[k] = true; n.hide()
	if read.call("bridge", false): _restore_bridge()
	awake[&"First"] = read.call("first", false)
	awake[&"Second"] = read.call("second", false)
	_restore_lamps()
	if awake[&"First"] and awake[&"Second"]: _restore_gate()
	finished = read.call("finished", false)
	if light_index >= 0: traveller.place((_crooks[light_index].node as Node2D).position + Vector2(-10, -8))


func _begin_again() -> void:
	if _saves: DirAccess.remove_absolute(SAVE)
	get_tree().reload_current_scene()
