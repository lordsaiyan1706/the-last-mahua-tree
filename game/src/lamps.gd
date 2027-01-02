extends Chapter
## The Lamp Road, between Chapters 1 and 2. The tree woke for a breath and slept again: perhaps it is only the dark. So she takes the old lamp and rolls it
## along the road that once was lit every evening. Roots rise in its light; thorns close in it. Half-way the road breaks and the lamp falls into the gorge; she goes after it,
## and a root as old as the wood carries them both out of it (0.93). At the end every lamp burns, and it was not the dark.

const START := {near = Color("cc7a50"), away = Color("1e2340"), shade = Color(0.78, 0.76, 0.92), sun = Vector2(0.18, 0.62), zoom = 0.88, lift = 0.0}
const ROAD := {near = Color("966078"), away = Color("161d3a"), shade = Color(0.74, 0.76, 0.96), sun = Vector2(0.30, 0.50), zoom = 0.82, lift = 0.0}
const PIT := {near = Color("706a9a"), away = Color("131a34"), shade = Color(0.72, 0.76, 0.98), sun = Vector2(0.55, 0.20), zoom = 0.72, lift = -40.0}
const STREAM := {near = Color("6f80ae"), away = Color("121b36"), shade = Color(0.76, 0.82, 1.02), sun = Vector2(0.62, 0.20), zoom = 0.70, lift = -90.0}
const HILL := {near = Color("968ebc"), away = Color("1a2146"), shade = Color(0.80, 0.82, 1.02), sun = Vector2(0.74, 0.24), zoom = 0.76, lift = 70.0}
const WAY: Array = [[700, START], [2300, ROAD], [5400, ROAD], [6200, PIT], [7000, PIT], [7900, STREAM], [9800, STREAM], [10700, ROAD], [11700, ROAD], [12500, HILL]]
const REACH := 440.0
const BANKS := Vector2(7512, 10288)      # the stream, and
const SURFACE := 600.0
const LANDING := 10112.0                 # where the stream sets the lamp down, on the last root
const DRIFT := 185.0
const PATIENCE := 20.0
const GORGE := Vector2(6000, 6948)       # the gorge, and
const FLOOR := 2300.0
const THORN := 760.0                     # the thorns across it
const ABOVE := 180.0                     # the road on both sides
const RESTS := 260.0                     # where the lamp comes to lie at the bottom, from its western wall
const AT_BOTTOM := 4                     # the light down there


@onready var lamp: PushStone = $Lamp
var burning: Array[bool] = [false, false, false, false, false]      # the great posts
var taught := false                      # she has opened it once
var _posts: Array[Dictionary] = []
var _road: Array[Dictionary] = []
var _great: Dictionary
var _jar: Sprite2D                       # the lamp's own light on things
var _jar_low: Sprite2D
var _home := Vector2.ZERO                # where the lamp comes back to
var afloat := false
var _alone := 0.0
var _night: ShaderMaterial
var _all := 0.0                          # the end: every lamp burns
var _waited := 0.0
var _brook: Dictionary = {}
var gorge := 0                           # 0 the road is whole, 1 the lamp has fallen, 2 the great root stands between the banks
var _rolls := 0.0                        # which way it rolls off what it has fallen on
var _under := INF                        # where the back of the great root was
var found := false                       # it has been lit again down there
@onready var great: Node2D = $Path/Lifts/Great


func _ready() -> void:
	key = "lamps"
	middle = 7000.0
	width = 14200.0
	ceiling = -1500.0
	floor_line = 1500.0
	for w: Array in WAY:
		var m: Dictionary = (w[1] as Dictionary).duplicate()
		m.x = float(w[0])
		moods.append(m)
	read_land("res://assets/environment/lamps/pieces.json")
	_night = ($Dark/Night as ColorRect).material
	(($Air/Stars as ColorRect).material as ShaderMaterial).set_shader_parameter(&"power", 0.5)
	($Stream as Water).cut([[BANKS.x - 21.0, 760.0], [BANKS.x + 30.0, 760.0], [9000.0, 764.0], [BANKS.y + 23.0, 760.0]], [], 590.0)          # from bank to bank, whatever pieces the land is painted in (0.94)
	$Stream.remove_from_group(&"water")                    # too swift to swim in: it takes her to the last light
	for g in $Growth.get_children() + $Path/Lifts.get_children(): g.world = self
	_jar = spot(Vector2.ZERO, Vector2(520, 520), Color(1.0, 0.60, 0.22, 0.0))
	_jar_low = spot(Vector2.ZERO, Vector2(420, 60), Color(1.0, 0.56, 0.20, 0.0))
	for p: Node2D in $Posts.get_children(): _posts.append({node = p, lamp = add_lamp(p.position + Vector2(0, -352), p.position.y, 0.0)})
	for p: Node2D in $Road.get_children(): _road.append({node = p, lamp = add_lamp(p.position + Vector2(0, -200), p.position.y, 0.0)})
	_great = add_lamp($Great.position + Vector2(0, -230), $Great.position.y, 0.0)
	_home = lamp.position
	traveller.scarf_awake = true
	traveller.wisdom = [&"wind"]
	_set_the_place()
	begin("The Lamp Road", "So that no one had to come home in the dark")
	_settle()


## What this place sounds like, feels like underfoot, and how the picture is composed along it (place.gd).
func _set_the_place() -> void:
	place.spare = true
	place.windy = true
	place.wild = true
	scene_air = &"air_night"
	small.moths = 5
	small.lights = func() -> Array:
		var out: Array = [lamp.heart()] if lamp.open else []
		for i in _posts.size(): if burning[i]: out.append(_posts[i].lamp.at)
		return out
	place.surfaces = [[-900, 14600, &"moss"]]
	place.zones = [{from = -2000.0, to = 16000.0, ease = 800.0, beds = {&"air_night": 0.55, &"night_insects": 0.55}, details = [place.OWL, place.TWIG, place.TWIG]}]
	place.frames = [
		{from = 5650.0, to = 7000.0, ease = 500.0, zoom = 0.93, look = Vector2(30, 90)},
		{from = 7550.0, to = 10250.0, ease = 800.0, zoom = 0.94, look = Vector2(90, 0)}]             # the stream, with the lamp ahead of her on it
	place.arrivals = [{at = 5500.0, zoom = 0.88, seconds = 5.0}, {at = 7320.0, zoom = 0.86, seconds = 5.0, look = Vector2(8900, 560)}]


func _argument(arg: String) -> void:
	match arg.get_slice("=", 0):
		"--lamp": lamp.put(Vector2(arg.get_slice("=", 1).to_float(), on_land(arg.get_slice("=", 1).to_float()))); lamp.open = true; taught = true
		"--shut": lamp.open = false
		"--burning": for i in arg.get_slice("=", 1).to_int(): burning[i] = true
		"--all": _all = 1.0
		"--gorge": gorge = arg.get_slice("=", 1).to_int(); _home = Vector2(GORGE.x + RESTS, FLOOR) if gorge == 1 else Vector2(great.position.x, ABOVE); lamp.put(_home)


func _state() -> Dictionary: return {burning = burning, taught = taught, open = lamp.open, home = _home, gorge = gorge, found = found}
func _restore(from: Dictionary) -> void:
	for i in burning.size(): burning[i] = (from.get("burning", burning) as Array)[i]
	taught = from.get("taught", false)
	lamp.open = from.get("open", false)
	_home = from.get("home", _home)
	gorge = from.get("gorge", 0)
	found = from.get("found", false)
	if not from.has("gorge") and light_index >= AT_BOTTOM: light_index += 1; gorge = 2          # a save from before there was a gorge: she is past it
	if not from.has("gorge") and light_index == AT_BOTTOM - 1: _home = Vector2(5570, on_land(5570))
	lamp.put(_home)


func _back_at() -> Vector2: return Vector2(great.position.x - 120.0, ABOVE - 8.0) if gorge == 2 and light_index == AT_BOTTOM else super()


func _settle() -> void:
	if gorge == 2:
		great.rest = (great._home.y - ABOVE) / great._high
		great.set_now(great.rest)
		for p in _road: if p.node.position.x < GORGE.x: p["on"] = true
		if light_index == AT_BOTTOM: traveller.place(_back_at())
	lamp.glow = 1.0 if lamp.open else 0.0
	for i in _posts.size(): if burning[i]: _posts[i].lamp.power = 0.9
	for g in $Growth.get_children(): g.set_now(1.0 if may_grow(g) and (g.has_meta(&"late") or light_at(g.middle(), g._reach) and not g.kind in ["briar", "bar"]) else 0.0)


func _cinematic() -> Node: return Story.new()


# ------------------------------------------------------------------ light, and what it does

## Every feather makes the lamp shine a little further.
func _reach() -> float: return 1.0 + 0.08 * count("Feathers")


func light_at(at: Vector2, reach: float, further := true) -> bool:
	if lamp.open and lamp.heart().distance_to(at) < reach * (_reach() if further else 1.0): return true
	for i in _posts.size(): if burning[i] and _posts[i].lamp.at.distance_to(at) < reach: return true
	return false


## Does the open lamp lie on its back? To wake it, the lamp has to be far enough on that she stands on it too; then anywhere on it will do, also against the wall.
func lamp_on(lift: Node2D) -> bool:
	var x := lamp.position.x - lift.position.x
	return lamp.open and not afloat and absf(lamp.position.y - lift.top) < 34.0 and x < 190.0 and x > (-72.0 if lift.up <= 0.0 else -190.0)


## The last lengths over the gorge lie against the great root, and stay, also in the dark. The thorns over it open when it goes back down. The bridge that breaks is gone for good.
func may_grow(g: Node2D) -> bool:
	if g.has_meta(&"late"): return gorge == 2
	if g.kind == "bar": return great.pace > -20.0
	return gorge == 0 or not g.name.begins_with("Breaks")


func thorns_shut() -> bool: return $Growth.get_children().any(func(g: Node2D) -> bool: return g.kind == "bar" and g.up > 0.05)
func in_the_gorge(at: Vector2) -> bool: return at.x > GORGE.x - 30.0 and at.x < GORGE.y + 30.0 and at.y > ABOVE + 60.0


## Once it is on its way up it takes her all the way, and it does not go down with her.
func she_on(lift: Node2D) -> bool: return lift.up > 0.0 and lift.carries(traveller)


func in_the_way(briar: Node2D) -> bool:
	if briar.kind == "bar": return in_the_gorge(traveller.position) and absf(traveller.position.y - 90.0 - briar.position.y) < 190.0 or in_the_gorge(lamp.position) and absf(lamp.position.y - briar.position.y) < 200.0
	return (absf(traveller.position.x - briar.position.x) < 82.0 and absf(traveller.position.y - briar.position.y) < 520.0) or (absf(lamp.position.x - briar.position.x) < 108.0 and absf(lamp.position.y - briar.position.y) < 520.0)


func _physics_process(delta: float) -> void:
	if director != null or finished: return
	# into the stream: it floats away, and its light goes with it
	var in_it: bool = lamp.position.x > BANKS.x + 40.0 and lamp.position.x < BANKS.y - 20.0 and lamp.position.y > SURFACE - 8.0
	if in_it and not afloat and (lamp.position.x < LANDING - 12.0 or lamp.position.y > SURFACE + 30.0):          # also under the last root: whatever falls in floats
		afloat = true
		_alone = 0.0
		lamp.set_physics_process(false)
		Sound.play(&"splash", 0.6, 0.8)
		($Stream as Water).splash(lamp.position.x, 1.0)
	if afloat:
		var slow := 0.5 if lamp.position.x > 8960.0 and lamp.position.x < 9130.0 else 1.0          # an eddy, half-way
		lamp.position.x = move_toward(lamp.position.x, LANDING, DRIFT * slow * delta)
		lamp.position.y = SURFACE + 3.0 + 4.0 * sin(Time.get_ticks_msec() * 0.003)
		if lamp.position.x == LANDING and ($Path/Lifts/LiftD as Node2D).up <= 0.0:                        # if the root is up it waits in the water until it has come down
			afloat = false
			lamp.position.y = 603.0
			lamp.set_physics_process(true)
		elif traveller.position.x < BANKS.x + 40.0 and lamp.position.x > 8400.0 and traveller.is_on_floor():
			_alone += delta
			if _alone > 1.5: _bring_back()
	floor_line = FLOOR + 330.0 if in_the_gorge(traveller.position) or gorge == 1 and in_the_gorge(focus) else 1500.0
	if gorge == 0 and not busy and lamp.position.x > GORGE.x + 78.0 and lamp.position.x < GORGE.y: _the_road_breaks(); return
	if gorge == 1 and not busy: _in_the_gorge()
	if lamp.position.y > 1200.0 and gorge != 1 or gorge == 2 and in_the_gorge(lamp.position) and lamp.position.y > ABOVE + 260.0: _bring_back()
	# always room to get behind it: from the left wall of a place it rolls on by itself
	for corner: Vector2 in [Vector2(250, 900), Vector2(6210, FLOOR)]:
		if lamp.position.x < corner.x and lamp.position.x > corner.x - 200.0 and absf(lamp.position.y - corner.y) < 20.0 and not afloat: lamp.position.x += 150.0 * delta * smoothstep(0.0, 40.0, corner.x - lamp.position.x + 6.0)
	# lying right at the top of a vine it would bar her way up: it rolls aside for her, on over the ledge, or back along the root it lies on
	if traveller.climbing and not afloat and traveller.position.y > lamp.position.y + 20.0:
		for l: Node2D in $Path/Lifts.get_children():
			var x := lamp.position.x - (l.position.x + 186.0)
			if absf(traveller.position.x - l.position.x - 186.0) > 120.0 or lamp.position.y > l._home.y - l._high + 30.0: continue
			if x > -30.0 and x < 170.0: lamp.position.x += 130.0 * delta * smoothstep(0.0, 30.0, 176.0 - x)
			elif x <= -30.0 and x > -205.0: lamp.position.x -= 130.0 * delta * smoothstep(0.0, 30.0, 211.0 + x)
	for i in _posts.size():
		if burning[i] or not lamp.open or afloat or absf(lamp.position.x - _posts[i].node.position.x) > 150.0 or absf(lamp.position.y - _posts[i].node.position.y) > 60.0: continue
		burning[i] = true
		_waited = 0.0
		Sound.play(&"post_light", 0.8)
		Sound.answer(0.35)
		_joy = 2.4
		let_go(_posts[i].lamp.at, 1)
		_save()


func _bring_back() -> void:
	let_go(lamp.position + Vector2(0, -60), 0)
	afloat = false
	lamp.set_physics_process(true)
	lamp.put(_home)
	Sound.play(&"lamp", 0.4)
	let_go(lamp.position + Vector2(0, -60), 0)


# ------------------------------------------------------------------ the gorge

## Roots reach out over it as they did before, and this time they do not hold. Knock by knock the lamp goes down, and far below its light goes out.
func _the_road_breaks() -> void:
	gorge = 1
	_waited = 0.0
	busy = true
	traveller.held = true
	lamp.set_physics_process(false)
	Sound.play(&"root_down", 0.9, 0.8)
	Sound.play(&"lamp_falls", 0.95)
	shake(3.0, 0.4)
	create_tween().tween_property(traveller, ^"position:x", minf(traveller.position.x, GORGE.x - 34.0), 0.3)
	page.bars(true)
	focus_zoom = 0.86
	_look_slow = 2.6
	var at := lamp.position
	for hop: Array in [[Vector2(6690, 556), 0.75], [Vector2(6140, 936), 0.75], [Vector2(6680, 1326), 0.90], [Vector2(6440, 1696), 0.75], [Vector2(GORGE.x + 200.0, FLOOR), 0.85], [Vector2(GORGE.x + RESTS, FLOOR), 1.35]]:
		var to: Vector2 = hop[0]
		var long: float = hop[1]
		var g := 2300.0 if to.y > at.y + 1.0 else 0.0
		var up := (to.y - at.y) / long - 0.5 * g * long
		var t := 0.0
		while t < long:
			await get_tree().process_frame
			if not is_inside_tree(): return
			t = minf(long, t + get_process_delta_time())
			var x := t / long if g > 0.0 else 1.0 - pow(1.0 - t / long, 2.0)
			lamp.position = Vector2(lerpf(at.x, to.x, x), at.y + up * t + 0.5 * g * t * t)
			focus = Vector2(6474, lamp.position.y - 40.0)
		at = to
		if g > 0.0: shake(1.6, 0.2)
	lamp.open = false                                  # the lid falls shut
	lamp.put(at)
	lamp.set_physics_process(true)
	_home = at
	_save()
	await wait(1.5)
	_look_slow = 1.0
	focus = traveller.position + Vector2(200, 160)
	focus_zoom = 0.74
	await wait(2.2)
	page.bars(false)
	_look_slow = 1.5
	_moment_over()


func _in_the_gorge() -> void:
	# nothing in the walls keeps it: from a stone or a root where she could not get at it, it rolls on and falls
	if in_the_gorge(lamp.position) and lamp.is_on_floor() and lamp.position.y < FLOOR - 30.0 and not great.bears() and not ($Path/Lifts/LiftC as Node2D).carries(lamp):
		if _rolls == 0.0: _rolls = signf(6290.0 - lamp.position.x)
		lamp.position.x += _rolls * 150.0 * get_physics_process_delta_time()
	elif lamp.velocity.y > 200.0 or lamp.position.y > FLOOR - 30.0: _rolls = 0.0
	if not found and lamp.open and in_the_gorge(traveller.position): _found_again()
	if great.up >= 1.0 and great.carries(traveller): _above_the_wood()


## The light burns again down there, and shows what has been standing in the dark beside her all the time.
func _found_again() -> void:
	found = true
	_moment(Vector2(6474, 1880), 0.62)
	await wait(0.7)
	Sound.answer(0.5)
	Sound.play(&"root_wakes", 0.4)
	shake(1.5, 1.2)
	_joy = 2.5
	await wait(2.6)
	_moment_over()


func it_wakes() -> void:
	Sound.play(&"root_wakes", 0.8)
	Sound.score(&"gorge_rise", 0.62, 1.2)
	shake(4.0, 0.9)
	bloom.flow = maxf(bloom.flow, 0.7)
	_waited = 0.0


## It has carried them over the crowns. Behind her the old road takes the fire, lamp by lamp, back to where she began; before her it is dark, and there stands the tree.
func _above_the_wood() -> void:
	gorge = 2
	busy = true
	traveller.held = true
	page.bars(true)
	_home = Vector2(great.position.x, ABOVE)
	_save()
	lamp.open = true
	_look_slow = 0.9
	focus = Vector2(6200, -330)
	focus_zoom = 0.56
	_joy = 6.0
	await wait(1.6)
	traveller.facing = -1.0
	_look_slow = 0.7
	focus = Vector2(5000, 20)
	focus_zoom = 0.50
	await wait(1.1)
	var back := range(_road.size()).filter(func(i: int) -> bool: return _road[i].node.position.x < GORGE.x)
	back.reverse()
	for i: int in back:
		_road[i]["on"] = true
		Sound.play(&"post_light", 0.4, randf_range(1.0, 1.2))
		focus.x = minf(focus.x, maxf(3300.0, _road[i].node.position.x + 300.0))
		await wait(0.55)
	bloom.flow = 1.0
	await wait(2.2)
	traveller.facing = 1.0
	_look_slow = 0.9
	focus = Vector2(7300, -200)
	await wait(2.6)
	great.rest = (great._home.y - ABOVE) / great._high          # and it bends down to the road, and stays
	Sound.play(&"root_up", 0.6, 0.8, 2)
	_look_slow = 1.2
	focus = Vector2(6560, 20)
	focus_zoom = 0.78
	await until_rest()
	page.bars(false)
	_look_slow = 1.5
	_waited = 0.0
	_moment_over()


func until_rest() -> void:
	while absf(great.top - ABOVE) > 3.0: await get_tree().physics_frame
	great.up = great.rest


func _draw_night() -> void:
	var view := get_viewport_rect().size / camera.zoom
	var corner := camera.get_screen_center_position() - view * 0.5
	var out := PackedVector4Array()
	var give := func(at: Vector2, reach: float, strong: float) -> void:
		var p := (at - corner) / view
		var r := reach / view.y
		if strong > 0.02 and out.size() < 16 and p.x > -r and p.x < 1.0 + r and p.y > -r and p.y < 1.0 + r: out.append(Vector4(p.x, p.y, r, strong))
	give.call(traveller.position + Vector2(0, -100), 300.0, 0.50)
	give.call(lamp.heart(), 620.0 * _reach(), 0.95 * lamp.glow)
	give.call(lamp.heart(), 170.0, 0.55 * (1.0 - lamp.glow))
	for p in _posts: give.call(p.lamp.at, 560.0, 0.92 * p.lamp.power)
	if _all > 0.0: give.call(_great.at, 1500.0, 0.95 * _great.power)
	for p in _road: give.call(p.lamp.at, 360.0, 0.80 * p.lamp.power)
	for i in light_index + 1: give.call(_crooks[i].node.position + Vector2(20, -110), 330.0, 0.70)
	var n := out.size()
	while out.size() < 16: out.append(Vector4.ZERO)
	_night.set_shader_parameter(&"lights", out)
	_night.set_shader_parameter(&"count", n)
	_night.set_shader_parameter(&"power", 0.84 * lerpf(0.45, 1.0, smoothstep(200.0, 1500.0, camera.position.x)))


func _shine(delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var flicker := 1.0 + 0.05 * sin(t * 7.1) + 0.035 * sin(t * 12.7)
	_jar.position = lamp.heart()
	_jar.modulate.a = 0.44 * lamp.glow * flicker
	_jar_low.position = lamp.position + Vector2(0, 8)
	_jar_low.modulate.a = 0.40 * lamp.glow * flicker * (0.0 if afloat else 1.0)
	for i in _posts.size(): _light_post(_posts[i], burning[i] or _all > 0.0 or bool(_posts[i].get("on", false)), delta, t + i)
	var m := 0
	for p in _road:
		_light_post(p, bool(p.get("on", false)), delta, t + m * 1.7)
		m += 1
	_great.power = move_toward(_great.power, 1.0 if _all > 0.0 else 0.0, delta * 0.8)
	($Great/Awake as Sprite2D).modulate.a = _great.power
	for l: Node2D in $Path/Lifts.get_children(): ($Caps.get_node(NodePath(l.name)) as Node2D).position = Vector2(l.position.x + (l.get_node(^"Picture") as Node2D).position.x, l.top)


func _light_post(p: Dictionary, on: bool, delta: float, t: float) -> void:
	p.lamp.power = move_toward(p.lamp.power, (0.92 + 0.06 * sin(t * 6.3) + 0.03 * sin(t * 13.1)) if on else 0.0, delta * 1.6)
	(p.node.get_node(^"Awake") as Sprite2D).modulate.a = minf(1.0, p.lamp.power * 1.1)


# ------------------------------------------------------------------ every frame

func _picture(delta: float) -> void: _shine(delta); _draw_night()


func _process(delta: float) -> void:
	if director != null: return director.frame(delta)
	if _under != great.top and _under != INF: page.riding = great.top - _under
	_under = great.top
	_shine(delta)
	every_frame(delta)
	Sound.night = 1.0
	if _brook.is_empty(): _brook = Sound.thing(&"air_bank", Vector2.ZERO, 0.0, 1500.0)
	place.along(_brook, BANKS.x, BANKS.y, SURFACE, 0.85)
	if not busy and not get_tree().paused: _waited += delta
	finish_frame(delta)
	_draw_night()
	$Fireflies.position = camera.position + Vector2(0, 160)


## Roots under her feet are wood.
func _step(foot: int, strength: float) -> void:
	for g in $Growth.get_children() + $Path/Lifts.get_children():
		if not g.kind in ["briar", "bar"] and absf(traveller.position.x - g.position.x) < 190.0 and absf(traveller.position.y - (g.top if g.moves() else g.position.y)) < 14.0: return Sound.play(&"wood", 0.28 + 0.3 * strength, randf_range(0.92, 1.1), 5, 0)
	super(foot, strength)


# ------------------------------------------------------------------ touching

func _touchable() -> StringName:
	if not traveller.is_on_floor() or finished or afloat: return &""
	if lamp.open and near($Great.position, 260.0, 80.0) and absf(lamp.position.x - $Great.position.x) < 330.0: return &"great"
	if absf(lamp.position.x - traveller.position.x) < 135.0 and absf(lamp.position.y - traveller.position.y) < 70.0: return &"lamp"
	return &""


## What can be touched now has a golden edge (gold.gd). The same conditions as in _touchable(); tests/gold.gd compares them.
func _things() -> Dictionary:
	if finished or afloat: return {}
	var out := {&"lamp": [$Lamp/Art/Open if lamp.open else $Lamp/Art/Shut]}
	if lamp.open and absf(lamp.position.x - $Great.position.x) < 330.0: out[&"great"] = [$Great/Asleep]
	return out


func _touch(what: StringName) -> void:
	match what:
		&"great": _the_end_of_the_road()
		&"lamp": _lid()


func _lid() -> void:
	lamp.open = not lamp.open
	_waited = 0.0
	Sound.play(&"lid_open" if lamp.open else &"lid_close", 0.9)
	if not lamp.open: return
	let_go(lamp.heart(), 0)
	if taught: return
	taught = true
	_moment(lamp.position + Vector2(140, -170), 1.05)
	Sound.answer(0.4)
	_joy = 3.0
	await wait(1.8)
	_moment_over()


## The last bowl takes the fire, and it runs back along the whole road, lamp by lamp. The tree stands in all that light. It was not the dark.
func _the_end_of_the_road() -> void:
	finished = true
	busy = true
	traveller.held = true
	page.bars(true)
	_look_slow = 1.1
	focus = $Great.position + Vector2(60, -260)
	focus_zoom = 0.86
	Sound.play(&"lid_open", 0.8)
	Sound.play(&"story_l_end", 0.62)
	await wait(1.3)
	_all = 1.0
	Sound.play(&"post_light", 1.0, 0.8)
	shake(3.0, 0.6)
	let_go(_great.at, 3)
	bloom.flow = 1.0
	await wait(1.6)
	_look_slow = 1.6
	focus_zoom = 0.60
	var back := range(_road.size())
	back.reverse()
	for i: int in back:
		var old: bool = _road[i].get("on", false)          # what burns since the gorge: the look only runs along it
		_road[i]["on"] = true
		var x: float = _road[i].node.position.x
		focus = Vector2(x - 260.0, lerpf(on_land(x), 500.0, 0.3) - 230.0)
		if not old: Sound.play(&"post_light", 0.4, randf_range(1.05, 1.25))
		await wait(0.36 if old else 0.62)
	_say("l_5", "That night, every lamp on the road was burning.", 4.6)
	focus = Vector2(900, 560)
	focus_zoom = 0.62
	await wait(5.4)
	await page.fade(1.0, 0.8)
	_look_slow = 60.0                                  # a cut
	focus = Vector2(13120, -330)
	focus_zoom = 0.66
	traveller.place(Vector2(12930, on_land(12930.0) - 2.0))
	traveller.facing = 1.0
	await wait(0.6)
	_look_slow = 0.4
	page.fade(0.0, 1.4)
	await wait(0.5)
	var t := create_tween()                            # its light climbs the trunk, and gets no answer
	t.tween_method(func(v: float) -> void: ($Path/Mahua/Wood.material as ShaderMaterial).set_shader_parameter(&"life", v), 0.0, 0.34, 2.6).set_trans(Tween.TRANS_SINE)
	t.tween_method(func(v: float) -> void: ($Path/Mahua/Wood.material as ShaderMaterial).set_shader_parameter(&"life", v), 0.34, 0.0, 2.6).set_trans(Tween.TRANS_SINE)
	focus = Vector2(13160, -390)
	focus_zoom = 0.72
	await wait(4.6)
	_say("l_6", "But it was not the dark.", 3.0)
	await wait(4.4)
	Sound.music_away(3.0)
	page.bars(false)
	_look_slow = 1.5
	_the_end("The Lamp Road", "Not everything that sleeps is waiting for the light", "chapter2")


func _say(voice: String, words: String, seconds: float) -> void:
	page.say(words, seconds)
	Sound.make_way(0.7)
	get_tree().create_timer(0.45, false, true).timeout.connect(func() -> void: Sound.speak(StringName("voice_" + voice)))


# ------------------------------------------------------------------ falling

func _lost() -> bool:
	var p := traveller.position
	if p.x > BANKS.x and p.x < BANKS.y: return p.y > SURFACE + 60.0
	if p.x > GORGE.x - 30.0 and p.x < GORGE.y + 30.0: return p.y > (FLOOR + 400.0 if gorge == 1 else 800.0)
	return p.y > (1250.0 if p.x < 7000.0 else 950.0)


func _calm_down() -> void:
	afloat = false
	lamp.set_physics_process(true)
	if gorge == 1: great.set_now(0.0); lamp.open = lamp.open and found; if not in_the_gorge(lamp.position) or lamp.position.y < FLOOR - 40.0: lamp.put(_home)
	elif absf(lamp.position.x - _home.x) > 60.0 and on_land(lamp.position.x) == 1000.0 or lamp.position.x > BANKS.x: lamp.put(_home)      # over a gap or in the stream: back to the bank with her. On firm ground it stays


func _woke(_l: int) -> void:
	_waited = 0.0
	if _l == AT_BOTTOM: return                         # the lamp lies where it fell
	var at: Vector2 = _crooks[_l].node.position
	if absf(lamp.position.x - at.x) < 560.0 and absf(lamp.position.y - at.y) < 90.0: _home = Vector2(lamp.position.x if on_land(lamp.position.x) != 1000.0 and absf(lamp.position.x - at.x) > 70.0 else at.x + 130.0, 0.0); _home.y = on_land(_home.x)


# ------------------------------------------------------------------ help

func _own_feeling() -> StringName: return &"wonder" if focus != Vector2.INF else &""


func _hints() -> void:
	if traveller.pushing: page.hint = &"" if _own_hint() == &"" else _own_hint()          # with her hands on it she knows it can be touched
	else: super()


func _own_hint() -> StringName:
	if not taught and absf(traveller.position.x - lamp.position.x) < 700.0 and absf(traveller.position.x - lamp.position.x) > 140.0: return &"old_lamp"
	if _waited < (3.0 if great.held else 6.0 if Journey.early_help else PATIENCE): return &""
	var x := traveller.position.x
	if x > 700.0 and x < 1500.0 and traveller.position.y > 700.0: return &"on_the_root"
	if x > 1700.0 and x < 3700.0: return &"with_the_light"
	if x > 3700.0 and x < 4900.0: return &"shut_lid"
	if x > 4900.0 and x < 5310.0: return &"on_the_root"
	if x > 5900.0 and x < 6960.0:
		if gorge != 1 or traveller.position.y < FLOOR - 1900.0: return &""
		if great.held: return &"shut_lid"
		return &"on_the_root" if lamp.open and great.up <= 0.0 else &""
	if x > 7140.0 and x < BANKS.y: return &"let_it_float"
	if x > 10600.0 and x < 11750.0: return &"hurry"
	return &""
