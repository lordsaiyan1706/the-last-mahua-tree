class_name ForestWorld
extends Node2D
## Everything a forest scene needs that is not specific to one place: layers, air, light pools, lamps, shadows,
## how light falls on the Traveller, and the camera. Scenes extend this and say what the air is like where.

signal shaken(amount: float, seconds: float)      # the ground trembles: haptics.gd feels it

## The air along the way, by x. near/away: colour toward and away from the sun. shade: light on her out of the sun.
## sun: where it stands on screen. zoom: how far the camera steps back (1 = close). lift: raises the view (px).
var moods: Array[Dictionary] = []
var middle := 3000.0                    # layers line up as placed when the camera is here
var width := 6144.0
var begins := 0.0                        # where the world begins, for what is counted along it (bloom.gd)
var west := 0.0                          # how far left the picture may go
var ceiling := -200.0                   # highest the camera's top edge may go
var floor_line := 1790.0                # lowest its bottom edge may go
var follow := 5.0
var look_ahead := 170.0
var player_zoom := 1.08
var sunlight := 1.0                     # 0..1, dims shafts of light on her

const SUNLIT := Color(1.20, 1.06, 0.80)

var pools: Array[Dictionary] = []       # x, y, half width, strength, warm (0 gold, 1 ember)
var lamps: Array[Dictionary] = []       # at, power (0..1)
var focus := Vector2.INF                # when set, the camera looks here instead
var focus_zoom := 1.0
var still := false
var _look_slow := 1.5                    # how quickly the camera goes to what it is shown
var _layers: Array[Node2D] = []
var _ahead := 0.0
var _fore := Vector2.ZERO               # how far the look leans to what she is coming to
var _fore_zoom := 1.0
var _coming := &""                      # gap, wall, foe
var _coming_for := 0.0
var _probe := 0
var _height := 0.0
var _shake := 0.0
var _shake_fade := 1.0
var _dip := Vector2.ZERO                 # spring: the picture sinks with a heavy landing
var _land: ImageTexture
var _own_air := -1.0
var _thump := Vector4(0, 0, 9, 0)
var _puffs: Array[CPUParticles2D] = []
var _was_wish := 0.0
var _climbed := 0.0
var _shadow: Sprite2D
var _feet: Array[Sprite2D] = []
var _dust: CPUParticles2D
var _add := CanvasItemMaterial.new()
var _ray := PhysicsRayQueryParameters2D.new()
const Place := preload("res://src/place.gd")
## The air of each level: towards the sun, away from it, how far it goes that way, and how bright both are. No red, no orange: that is hers.
const RECIPES := {
	&"chapter1": [Color("e0b866"), Color("1d3b34"), 0.35, 0.66, 0.50],       # gold, and green behind it
	&"lamps": [Color("7a5cae"), Color("1c1433"), 0.45, 0.80, 0.62],         # violet: waiting for a flame
	&"nest": [Color("7f8fc4"), Color("141c3c"), 0.35, 0.74, 0.66],          # blue night under the giant; above it the morning comes (nest.gd)
	&"deep": [Color("7c8fc8"), Color("0e1430"), 0.35, 0.74, 0.62],          # night, and under it earth that only her light shows (deep.gd)
	&"chapter2": [Color("8fd0b4"), Color("0d3038"), 0.62, 0.58, 0.55],       # river: cool and clear
	&"stairs": [Color("cfdc8e"), Color("1b3d28"), 0.60, 0.60, 0.52],         # wet moss after rain
	&"chapter3": [Color("b6e070"), Color("0b3322"), 0.55, 0.44, 0.46],       # light through bamboo
	&"ridge": [Color("f2c47a"), Color("43507e"), 0.25, 0.86, 0.80],          # the open sky
	&"chapter4": [Color("9a6fb0"), Color("221838"), 0.35, 0.76, 0.66],       # dusk going to night
	&"garden": [Color("5f86d8"), Color("0d1a3e"), 0.45, 0.76, 0.64],         # moon
	&"chapter5": [Color("c87f9c"), Color("3a1a40"), 0.66, 0.50, 0.52],       # old stone, plum and ash
	&"well": [Color("dcc99a"), Color("34331f"), 0.60, 0.56, 0.52],           # the year without rain: dust
	&"chapter6": [Color("7f9cc8"), Color("14203a"), 0.25, 0.80, 0.66]}
const Habits := preload("res://src/habits.gd")
const Flora := preload("res://src/flora.gd")
const Yield := preload("res://src/yield.gd")
var weighty := true                      # trees sway, boughs give, what hangs feels her pass (Chapter 1 since 0.82, everywhere since 0.84)
var carried: Node = (preload("res://src/carried.gd") as GDScript).new()          # leaves in a gust
var gives: Yield
const Life := preload("res://src/life.gd")
const Light := preload("res://src/light.gd")
var light := Light.new()                 # what shines falls on things
var habits: Habits = Habits.new()        # flowers that open, leaves that fall, dust of mushrooms, places to sit
var small: Life = Life.new()              # butterflies, moths, dragonflies, a kingfisher, drops of rain: what the level asks for
var hop := {sound = &"hop", loud = 0.45, of = 0}      # what a jump and the open scarf sound like; a chapter may have its own
var _sail_faced := 1.0
var _sail_turn := 0.0
var place: Place = Place.new()            # what this place does to the ear, the eye and the wind; empty lists change nothing

@onready var camera: Camera2D = $Camera
@onready var traveller: Traveller = $Traveller
@onready var dot: Texture2D = ($Pollen as CPUParticles2D).texture


var edge = preload("res://src/lens_leaves.gd").new()      # dark leaves at the edges of the picture


func open_world() -> void:
	_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ray.exclude = [traveller.get_rid()]
	for child in get_children():
		if child.has_meta(&"depth"): _layers.append(child)
	for p in pools: _light_pool(p)
	_make_shadows()
	if weighty and has_node(^"Path"): gives = Yield.new(self)
	traveller.puppet.ground_height = footing
	traveller.puppet.reset_cloth()
	traveller.puppet.footstep.connect(_step)
	traveller.jumped.connect(func() -> void: Sound.play(hop.sound, hop.loud, randf_range(0.95, 1.08), hop.of))
	traveller.dived.connect(func() -> void: Sound.play(&"glide_close", 0.34, 1.15, 2))
	traveller.swooped.connect(func(how: float) -> void:
		Sound.play(&"glide_open", 0.30 + 0.26 * how, lerpf(1.08, 0.86, how), 3)
		if how > 0.5: Sound.play(&"wing_pass", 0.16 * how, 1.25)
		if place.windy: place.gust(0.25 * how)
		if get("page") != null: get("page").call(&"met", &"swoop"))
	traveller.opened.connect(func() -> void: Sound.play(&"glide_open", 0.42, randf_range(0.95, 1.05), 3))
	traveller.landed.connect(_touchdown)
	traveller.splashed.connect(func(speed: float) -> void:
		var how := clampf(absf(speed) / 900.0, 0.15, 1.2)
		Sound.play(&"splash", clampf(how * 1.1, 0.2, 0.95), lerpf(1.08, 0.74, minf(how, 1.0)) * randf_range(0.96, 1.04))          # the greater, the deeper
		_spray(how)
		if how > 0.6: shake(3.0 * how, 0.22))
	traveller.surfaced.connect(func() -> void: Sound.play(&"surface", 0.6))
	traveller.kicked.connect(func() -> void: Sound.play(&"stroke", 0.6))
	place.world = self
	add_child(place)
	light.world = self
	add_child(light)
	if not still:
		edge.world = self
		add_child(edge)
	small.world = self
	add_child(small)
	move_child(small, traveller.get_index())
	small.people()
	habits.world = self
	add_child(habits)
	move_child(habits, traveller.get_index())
	habits.settle()
	if not still:
		carried.set(&"world", self)
		add_child(carried)
	Flora.teach(self, weighty)
	_map_the_land()
	settle_camera()


## How much nearer the picture comes on a screen longer than 16:9, as phones have. Nobody sees further to the sides than on a computer,
## where every place was composed: the long screen is filled by coming closer, not by showing what lies outside.
func closer() -> float:
	var view := get_viewport_rect().size
	var near := clampf(view.x / view.y / (16.0 / 9.0), 1.0, 1.4)
	var page := get_node_or_null(^"Page")
	return near * lerpf(1.0, 0.93, clampf((near - 1.0) / 0.2, 0.0, 1.0)) if page != null and page.get(&"_barred") else near          # the bars take a part of its height: a little further off, so that nobody's feet are cut (0.97)


## In play a phone comes nearer still: it is a small picture in the hand. A look at something particular keeps more of its height.
func _nearness() -> float:
	if still: return closer()
	return sqrt(closer()) if focus != Vector2.INF else closer() * (1.15 if Controls.touch else 1.0)


## How high the ground is along the whole way, as one line of a picture: the earth knows from it how deep it lies (shaders/depth.gdshader).
func _map_the_land() -> void:
	var lines: Array = get(&"land") if get(&"land") != null else []
	RenderingServer.global_shader_parameter_set(&"wall_on", 0.0 if lines.is_empty() else 1.0)
	if lines.is_empty(): return
	lines = lines.duplicate()
	lines.sort_custom(func(a: Array, b: Array) -> bool: return a[0][0] < b[0][0])
	var from := INF
	var to := -INF
	for l: Array in lines: from = minf(from, l[0][0]); to = maxf(to, l[-1][0])
	var n := 4096
	var image := Image.create(n, 1, false, Image.FORMAT_RF)
	var last := float(lines[0][0][1])
	var which := 0
	for i in n:
		var x := lerpf(from, to, (i + 0.5) / n)
		while which < lines.size() - 1 and x > lines[which][-1][0] and absf(x - lines[which][-1][0]) >= absf(lines[which + 1][0][0] - x): which += 1
		var l: Array = lines[which]
		var at := clampf(x, l[0][0], l[-1][0])
		for k in l.size() - 1:
			if l[k + 1][0] >= at: last = remap(at, l[k][0], l[k + 1][0], l[k][1], l[k + 1][1]) if l[k + 1][0] > l[k][0] else float(l[k + 1][1]); break
		image.set_pixel(i, 0, Color(last, 0, 0))
	_land = ImageTexture.create_from_image(image)
	RenderingServer.global_shader_parameter_set(&"land_map", _land)
	RenderingServer.global_shader_parameter_set(&"land_span", Vector2(from, to - from))


## The ground is struck: what grows there feels it (gentle.gd listens too).
func thump(at: Vector2, how: float) -> void:
	_thump = Vector4(at.x, at.y, 0.0, how)
	place.stir.land(at, how)


func settle_camera() -> void:
	_height = traveller.position.y
	camera.zoom = Vector2.ONE * player_zoom * _zoom_here() * _nearness()
	if not still: camera.position = _goal()
	update_air()


## Height of whatever is under a point near her feet, by asking the physics world.
## The same, for what is drawn: a bough that gives under her takes her feet and her shadow with it. The physics do not know of it.
func footing(x: float) -> float: return ground_height(x) + (gives.at(x) if gives != null else 0.0)


func ground_height(x: float) -> float:
	var y := traveller.position.y
	_ray.from = Vector2(x, y - 46.0)
	_ray.to = Vector2(x, y + 620.0)
	var hit := get_world_2d().direct_space_state.intersect_ray(_ray)
	var ground := y + 620.0 if hit.is_empty() else (hit.position as Vector2).y
	# standing on a rim or against a wall, the line beside her finds nothing: her own footing is the truth
	return y if ground > y + 60.0 and traveller.is_on_floor() and absf(x - traveller.position.x) < 70.0 else ground


func mood(x: float) -> Dictionary:
	if x <= moods[0].x: return moods[0]
	for i in moods.size() - 1:
		var a := moods[i]
		var b := moods[i + 1]
		if x > b.x: continue
		var t := smoothstep(0.0, 1.0, (x - a.x) / (b.x - a.x))
		var out := {}
		for k: String in a: out[k] = lerp(a[k], b[k], t)
		return out
	return moods[-1]


# ------------------------------------------------------------------ light

func spot(at: Vector2, size: Vector2, colour: Color, glow := true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = dot
	s.position = at
	s.scale = size / 32.0
	s.modulate = colour
	if glow: s.material = _add
	add_child(s)
	move_child(s, traveller.get_index())
	return s


func _light_pool(p: Dictionary) -> void:
	var c := Color("ffc868").lerp(Color("ff8a3c"), p.warm)
	c.a = 0.34 * p.power
	spot(Vector2(p.x, p.y + 16.0), Vector2(p.half * 1.5, 62.0), c).rotation = p.get("slope", 0.0)
	c.a = 0.10 * p.power
	spot(Vector2(p.x + 40.0, p.y - 150.0), Vector2(p.half * 0.9, 330.0), c)
	p.sprites = [get_child(traveller.get_index() - 1), get_child(traveller.get_index() - 2)]
	var beam := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/rays.gdshader")
	for v: Array in [[&"strength", 0.34 * p.power], [&"count", 1.7], [&"slant", 0.62], [&"seed", p.x * 0.01]]: m.set_shader_parameter(v[0], v[1])
	beam.material = m
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beam.size = Vector2(p.half * 3.4, 1250.0)
	beam.position = Vector2(p.x - p.half * 1.25, p.y - 1180.0)
	add_child(beam)
	move_child(beam, traveller.get_index())
	p.beam = m
	p.full = p.power


## The light of a pool goes, or comes back. to: 0..1 of what it was.
func dim_pool(p: Dictionary, to: float, seconds: float) -> void:
	var t := create_tween().set_parallel()
	t.tween_method(func(v: float) -> void:
		p.power = p.full * v
		(p.beam as ShaderMaterial).set_shader_parameter(&"strength", 0.34 * p.power), float(p.power) / maxf(0.01, p.full), to, seconds)
	for i in 2: t.tween_property(p.sprites[i], ^"modulate:a", [0.10, 0.34][i] * float(p.full) * to, seconds)


func add_lamp(at: Vector2, ground: float, power := 1.0, colour := Color(1.0, 0.50, 0.16)) -> Dictionary:
	var lamp := {at = at, power = power, sprites = [spot(at, Vector2(230, 230), Color(colour, 0.55)), spot(Vector2(at.x, ground + 12.0), Vector2(320, 50), Color(colour, 0.42))]}
	for s: Sprite2D in lamp.sprites: s.set_meta(&"full", s.modulate.a)
	lamps.append(lamp)
	return lamp


var _halo: Sprite2D                      # a breath of mist behind her, so that she always reads against the forest


func _make_shadows() -> void:
	_halo = spot(Vector2.ZERO, Vector2(330, 420), Color(1, 1, 1, 0.1))
	_shadow = spot(Vector2.ZERO, Vector2(74, 15), Color(0.03, 0.04, 0.02, 0.7), false)
	for i in 2: _feet.append(spot(Vector2.ZERO, Vector2(24, 7), Color(0.02, 0.02, 0.01, 0.8), false))
	_dust = CPUParticles2D.new()
	_dust.texture = ($FallingLeaves as CPUParticles2D).texture
	_dust.emitting = false
	_dust.one_shot = true
	_dust.explosiveness = 1.0
	_dust.amount = 4
	_dust.lifetime = 0.7
	_dust.direction = Vector2(0, -1)
	_dust.spread = 65.0
	_dust.gravity = Vector2(0, 260)
	_dust.initial_velocity_min = 40.0
	_dust.initial_velocity_max = 110.0
	_dust.angular_velocity_min = -300.0
	_dust.angular_velocity_max = 300.0
	_dust.scale_amount_min = 0.10
	_dust.scale_amount_max = 0.22
	_dust.color = Color(0.72, 0.56, 0.30)
	add_child(_dust)
	move_child(_dust, traveller.get_index() + 1)


## Her weight arrives: earth and leaves fly to both sides, grass bows away in a ring, wood gives, and the picture sinks a little.
func _touchdown(impact: float) -> void:
	var hard := clampf((impact - 250.0) / 900.0, 0.0, 1.0)
	if place.surfaces.is_empty():
		Sound.play(&"land", clampf(impact / 1100.0, 0.15, 0.85), lerpf(1.18, 0.86, hard))
		if hard > 0.55: Sound.play(&"step", 0.5, 0.6, 5)
	else: place.land(impact, hard)
	_dip.y += 70.0 + 400.0 * hard
	thump(traveller.position, 0.35 + 0.65 * hard)
	if hard > 0.62: shake(lerpf(1.6, 4.4, (hard - 0.62) / 0.38), 0.20)
	for way: float in [-1.0, 1.0]: _puff(traveller.position + Vector2(way * 12.0, -3.0), way, 0.35 + 0.80 * hard)
	if hard > 0.45: for way: float in [-1.0, 1.0]: _puff(traveller.position + Vector2(way * 46.0, -2.0), way, 0.30 + 0.45 * hard)          # and it rolls on outwards
	if hard > 0.35:
		_dust.color = place.dust()
		_dust.position = traveller.position
		_dust.restart()
	if gives != null: gives.land(impact); return
	# what she lands on gives and springs back
	for n in get_node(^"Path").get_children():
		if not (n is Sprite2D) or not (n.name.begins_with("Bough") or n.name.begins_with("FallenLog") or n.name.begins_with("Bridge")): continue
		var wide: float = (n as Sprite2D).texture.get_width() * absf(n.scale.x) * 0.5
		var mid: float = n.position.x + ((n as Sprite2D).offset.x + (n as Sprite2D).texture.get_width() * 0.5) * n.scale.x
		if absf(mid - traveller.position.x) > wide or absf(n.position.y - traveller.position.y) > 170.0: continue
		if not n.has_meta(&"rest"): n.set_meta(&"rest", n.position.y)
		var t := n.create_tween()
		t.tween_property(n, ^"position:y", float(n.get_meta(&"rest")) + 3.0 + 8.0 * hard, 0.07).set_ease(Tween.EASE_OUT)
		t.tween_property(n, ^"position:y", float(n.get_meta(&"rest")), 0.62).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## A low cloud of earth to one side.
func _puff(at: Vector2, way: float, strength: float) -> void:
	var p: CPUParticles2D = null
	for q in _puffs: if not q.emitting: p = q
	if p == null:
		p = CPUParticles2D.new()
		p.texture = dot
		p.one_shot = true
		p.explosiveness = 0.92
		p.emitting = false
		p.amount = 9
		p.lifetime = 0.55
		p.spread = 20.0
		p.gravity = Vector2(0, -50)
		p.damping_min = 260.0
		p.damping_max = 460.0
		p.scale_amount_min = 0.35
		p.scale_amount_max = 0.95
		var fade := Gradient.new()
		fade.set_color(0, Color(1, 1, 1, 0.55))
		fade.set_color(1, Color(1, 1, 1, 0.0))
		p.color_ramp = fade
		add_child(p)
		move_child(p, traveller.get_index() + 1)
		_puffs.append(p)
	p.position = at
	p.direction = Vector2(way, -0.34)
	p.initial_velocity_min = 90.0 * strength
	p.initial_velocity_max = 330.0 * strength
	p.color = Color(0.62, 0.44, 0.25).lerp(mood(at.x).near, 0.18)
	p.color.a = 0.5 * strength
	p.restart()


## Earth thrown back as she starts to run, and as she skids round.
func _kick_up(_delta: float) -> void:
	var wish := signf(traveller.velocity.x) if absf(traveller.velocity.x) > 90.0 else 0.0
	if traveller.is_on_floor() and not traveller.mounted and not traveller.swimming:
		var turned := Input.get_axis(&"move_left", &"move_right") * traveller.velocity.x < 0.0 and absf(traveller.velocity.x) > 240.0
		if (wish != 0.0 and _was_wish == 0.0 and absf(traveller.velocity.x) < 260.0) or (turned and randf() < 0.3): _puff(traveller.position + Vector2(0, -3), -wish if not turned else signf(traveller.velocity.x), 0.5)
	_was_wish = wish


func _step(foot: int, strength: float) -> void:
	if traveller.water != null and not traveller.swimming:                       # wading: every step moves water
		var at := Vector2((traveller.puppet.foot_world[foot] as Vector2).x, traveller.water.surface())
		traveller.water.press(at.x, 26.0, 90.0 + 150.0 * strength)
		if strength > 0.4: _drops(at, 5, Vector2(0.5 * traveller.facing, -1), 30.0, 90.0, 190.0 + 130.0 * strength)
	if place.surfaces.is_empty(): Sound.play(&"step", 0.10 + 0.26 * strength, randf_range(0.9, 1.12), 5)
	else: place.step(strength)
	if strength < 0.7: return
	_dust.color = place.dust()
	_dust.position = traveller.puppet.foot_world[foot]
	_dust.restart()


var _bubbles: CPUParticles2D
var _silt: CPUParticles2D


## Air leaving her mouth, and silt lifting where she passes close over the bed.
func _breath_bubbles() -> void:
	if _bubbles == null:
		if not traveller.swimming: return
		for i in 2:
			var p := CPUParticles2D.new()
			p.texture = dot
			p.local_coords = false
			p.amount = 16 if i == 0 else 22
			p.lifetime = 1.5 if i == 0 else 1.9
			p.randomness = 0.7
			p.spread = 30.0 if i == 0 else 70.0
			p.direction = Vector2(0, -1)
			p.gravity = Vector2(0, -170 if i == 0 else 14)
			p.initial_velocity_min = 16.0
			p.initial_velocity_max = 62.0
			p.scale_amount_min = 0.10 if i == 0 else 0.5
			p.scale_amount_max = 0.30 if i == 0 else 1.4
			p.color = Color(0.85, 1.0, 0.98, 0.75) if i == 0 else Color(0.55, 0.52, 0.38, 0.22)
			p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			p.emission_rect_extents = Vector2(5, 5) if i == 0 else Vector2(60, 8)
			p.emitting = false
			add_child(p)
			move_child(p, traveller.get_index() + 1)
			if i == 0: _bubbles = p
			else: _silt = p
	var turned := Vector2(18.0 * traveller.facing, -76.0).rotated(traveller.puppet.rotation)
	_bubbles.position = traveller.position + Vector2(0, -98) + turned
	_bubbles.emitting = traveller.head_under
	var ground := ground_height(traveller.position.x)
	_silt.position = Vector2(traveller.position.x, ground - 6.0)
	_silt.emitting = traveller.swimming and ground - traveller.position.y < 130.0 and traveller.velocity.length() > 120.0


var _drips: CPUParticles2D
var _wet := 0.0                         # seconds that water still runs off her

## Where she breaks the surface: a crown of water to both sides, then the hollow closes and throws one column up; what it threw up falls back in. And air goes down with her.
func _spray(strength: float) -> void:
	var w: Water = traveller.water
	if w == null: return
	var at := Vector2(traveller.position.x, w.surface())
	for side: float in [-1.0, 1.0]: _drops(at + Vector2(side * 20.0, 4.0), int(6 + 20 * strength), Vector2(side * 0.62, -1.0), 17.0, 210.0 + 190.0 * strength, 330.0 + 420.0 * strength)
	if strength > 0.45:
		_air_below(at, strength)
		await get_tree().create_timer(0.20 + 0.10 * strength, false).timeout
		if not is_instance_valid(w) or not is_inside_tree(): return
		_drops(Vector2(at.x, w.surface()), int(8 + 12 * strength), Vector2(0, -1), 7.0, 260.0, 380.0 + 420.0 * strength)
		w.press(at.x, 30.0, -330.0 * strength)
		for i in int(5 + 6 * strength):                       # and every drop that comes back is felt
			await get_tree().create_timer(0.055, false).timeout
			if not is_instance_valid(w) or not is_inside_tree(): return
			w.press(at.x + randf_range(-170.0, 170.0) * strength, 18.0, randf_range(50.0, 130.0))


func _drops(at: Vector2, many: int, way: Vector2, wide: float, slow: float, fast: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = maxi(3, many)
	p.lifetime = 2.0 * fast / 1750.0 + 0.05
	p.direction = way
	p.spread = wide
	p.gravity = Vector2(0, 1750)
	p.initial_velocity_min = slow
	p.initial_velocity_max = fast
	p.particle_flag_align_y = true                             # water flies in strings, not in balls
	p.split_scale = true
	p.scale_amount_min = 0.10
	p.scale_amount_max = 0.34
	p.scale_curve_x = _thin(0.42, 0.30)
	p.scale_curve_y = _thin(1.5, 0.7)
	p.color = Color(0.86, 1.0, 0.96, 0.85)
	p.position = at
	p.z_index = 1
	add_child(p)
	p.finished.connect(p.queue_free)
	p.emitting = true


static func _thin(a: float, b: float) -> Curve:
	var c := Curve.new()
	c.max_value = 2.0
	c.add_point(Vector2(0, a))
	c.add_point(Vector2(1, b))
	return c


func _air_below(at: Vector2, strength: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = dot
	p.one_shot = true
	p.explosiveness = 0.80
	p.amount = int(14 + 26 * strength)
	p.lifetime = 1.3
	p.randomness = 0.5
	p.direction = Vector2(0, 1)
	p.spread = 34.0
	p.gravity = Vector2(0, -520)
	p.damping_min = 120.0
	p.damping_max = 220.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 260.0 + 200.0 * strength
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.26
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(26, 4)
	p.color = Color(0.85, 1.0, 0.97, 0.55)
	p.position = at + Vector2(0, 22)
	add_child(p)
	move_child(p, traveller.get_index() + 1)
	p.finished.connect(p.queue_free)
	p.emitting = true


## Out of the water it runs off her for a while.
func _run_off(delta: float) -> void:
	_wet = 2.6 if traveller.swimming else maxf(0.0, _wet - delta)
	if _drips == null:
		if _wet <= 0.0: return
		_drips = CPUParticles2D.new()
		_drips.texture = dot
		_drips.amount = 14
		_drips.lifetime = 0.55
		_drips.local_coords = false
		_drips.direction = Vector2(0, 1)
		_drips.spread = 12.0
		_drips.gravity = Vector2(0, 1500)
		_drips.initial_velocity_min = 5.0
		_drips.initial_velocity_max = 40.0
		_drips.particle_flag_align_y = true
		_drips.split_scale = true
		_drips.scale_amount_min = 0.08
		_drips.scale_amount_max = 0.16
		_drips.scale_curve_x = _thin(0.5, 0.35)
		_drips.scale_curve_y = _thin(0.9, 1.4)
		_drips.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_drips.emission_rect_extents = Vector2(22, 14)
		_drips.color = Color(0.80, 0.97, 0.95, 0.75)
		add_child(_drips)
		move_child(_drips, traveller.get_index() + 1)
	_drips.position = traveller.between() + Vector2(-6.0 * traveller.facing, -62.0)
	_drips.emitting = _wet > 0.0 and not traveller.swimming


## 0..1: how much sun falls at a place.
func sun_at(x: float) -> float:
	var s := 0.0
	for p in pools: s = maxf(s, p.power * exp(-pow((x - p.x) / p.half, 2.0)))
	return s


func _light_the_traveller(here: Dictionary) -> void:
	var x := traveller.position.x
	var sun := sun_at(x) * sunlight
	var c: Color = (here.shade as Color).lerp(SUNLIT, sun)
	# she is what the eye looks for: however dark the place, her colours stay hers (0.70)
	var bright := maxf(c.r, maxf(c.g, c.b))
	if bright < 1.0: c = Color(c.r / bright, c.g / bright, c.b / bright).lerp(c, 0.35)
	var edge := (here.near as Color).lerp(Color("ffe6b4"), 0.42)
	edge.a = 0.92 + 0.08 * sun
	var way := Vector2(0.55, -0.83)
	for lamp in lamps:
		for s: Sprite2D in lamp.sprites: s.modulate.a = float(s.get_meta(&"full")) * lamp.power
		var d: Vector2 = lamp.at - (traveller.position + Vector2(0, -110))
		var near: float = exp(-d.length_squared() / (230.0 * 230.0)) * lamp.power
		c += (lamp.on_her if lamp.has("on_her") else Color(0.34, 0.20, 0.08)) * near
		edge.a = maxf(edge.a, near)
		way = way.lerp(d.normalized(), clampf(near * 1.4, 0.0, 1.0))
	c += light.on_her
	var pale := Color("f2e2bd").lerp(here.near, 0.30)         # a pale edge all round, as of old: it lifts her off the dark
	pale.a = 0.26
	var most := maxf(1.0, maxf(c.r, maxf(c.g, c.b)) / 1.18) / lerpf(1.06, 1.15, maxf(_own_air, 0.0))      # near a lamp she warms, and never burns out
	traveller.puppet.light(Color(c.r / most, c.g / most, c.b / most), edge, pale, way)
	_halo.position = traveller.between() + Vector2(0, -110)
	_halo.modulate = Color((here.near as Color).lerp(here.away, 0.35), 0.17).lerp(Color((here.near as Color).lerp(Color("f4e6c6"), 0.45), 0.20), maxf(_own_air, 0.0))
	# contact: one soft shadow for the body, a darker one under each foot
	var ground := footing(x)
	var up := clampf((ground - traveller.position.y) / 300.0, 0.0, 1.0)
	var rise := ground_height(x + 20.0) - ground_height(x - 20.0)
	var slope := atan2(rise, 40.0) if absf(rise) < 60.0 else 0.0
	x = traveller.between().x
	_shadow.position = Vector2(x - 12.0 - 26.0 * up, ground + 6.0)
	_shadow.rotation = slope
	_shadow.modulate.a = (0.62 + 0.26 * sun) * (1.0 - up) * (0.0 if traveller.climbing or traveller.swimming else 1.0)
	_shadow.scale = Vector2(74, 15) / 32.0 * (1.0 + up * 0.5)
	for i in 2:
		var f := traveller.puppet.foot_world[i]
		var g := footing(f.x)
		_feet[i].position = Vector2(f.x - 2.0, g + 4.0)
		_feet[i].rotation = slope
		_feet[i].modulate.a = (0.0 if traveller.swimming else 0.75) * exp(-maxf(0.0, g - f.y) / 9.0)


func _tone(m: Dictionary) -> Dictionary: return m


func update_air() -> void:
	var here := _tone(mood(camera.position.x))
	# each place has an air of its own, and all of it is darker than it was: mist glows where the sun is, and nowhere else (0.76)
	_own_air = move_toward(_own_air, 1.0 if get(&"silent") != true and get(&"director") == null and (get(&"air") == null or (get(&"air") as Dictionary).is_empty()) and not still else 0.0, get_process_delta_time() * 0.5) if _own_air >= 0.0 else 1.0
	var recipe: Array = RECIPES.get(StringName(str(get(&"key"))), [here.near, here.away, 0.0, 1.0, 1.0])
	var near_: Color = (here.near as Color).lerp(recipe[0], recipe[2] * _own_air).srgb_to_linear() * lerpf(1.0, recipe[3], _own_air)
	var away_: Color = (here.away as Color).lerp(recipe[1], recipe[2] * _own_air).srgb_to_linear() * lerpf(1.0, recipe[4], _own_air)
	RenderingServer.global_shader_parameter_set(&"haze_near_sun", near_)
	RenderingServer.global_shader_parameter_set(&"haze_away", away_)
	RenderingServer.global_shader_parameter_set(&"sun_on_screen", here.sun)
	RenderingServer.global_shader_parameter_set(&"walker", Vector3(traveller.position.x, traveller.position.y, clampf(absf(traveller.velocity.x) / 430.0, 0.0, 1.0)))
	for l in _layers:
		var depth: float = l.get_meta(&"depth")
		l.position = Vector2((camera.position.x - middle) * depth, (camera.position.y - 1080.0) * depth * 0.55)
	if light.is_inside_tree(): light.frame(get_process_delta_time(), here)
	_light_the_traveller(mood(traveller.position.x))


# ------------------------------------------------------------------ camera

func _zoom_here() -> float:
	return 1.0 if still else (focus_zoom if focus != Vector2.INF else float(mood(traveller.position.x).zoom) * place.zoom)


func move_camera(delta: float) -> void:
	place.frame(delta)
	var slow := focus != Vector2.INF
	_shake = move_toward(_shake, 0.0, _shake_fade * delta)
	var step := minf(delta, 0.05) * 0.5                       # a spring thrown by one long frame would throw the whole picture
	for i in 2:
		_dip.y += (-_dip.x * 210.0 - _dip.y * 19.0) * step
		_dip.x += _dip.y * step
	camera.offset = Vector2(sin(Time.get_ticks_msec() * 0.071), sin(Time.get_ticks_msec() * 0.093 + 1.0)) * _shake + Vector2(0.0, _dip.x)
	var she := traveller.between()
	if gives != null: gives.frame(delta)
	traveller.puppet.apart(she - traveller.position + Vector2(0.0, gives.under_her if gives != null else 0.0))
	_thump.z += delta
	RenderingServer.global_shader_parameter_set(&"thump", _thump)
	_run_off(delta)
	_kick_up(delta)
	# what her body sounds like from moment to moment
	# the air under her scarf (0.90): slow it is a breath, fast it is a wind; it leans with her when she turns, and lets her down softly
	var flies := traveller.gliding
	var quick := smoothstep(330.0, 720.0, traveller.velocity.length()) if flies else 0.0
	Sound.bed(&"glide_air", (0.34 - 0.16 * quick) * smoothstep(0.0, 0.30, _under_scarf) if flies else 0.0)
	Sound.bed(&"glide_fast", 0.40 * quick if flies else 0.0)
	_sail_turn -= delta
	if flies and traveller.facing != _sail_faced: if _sail_turn <= 0.0 and _under_scarf > 0.3: _sail_turn = 0.6; Sound.play(&"glide_turn", 0.30, randf_range(0.94, 1.06), 2)
	_sail_faced = traveller.facing
	if _under_scarf > 0.35 and not flies: Sound.play(&"glide_close", 0.30, randf_range(0.95, 1.05), 2)
	# under the open scarf the air itself begins to sound: only an open fifth, which goes with every piece (0.72)
	_under_scarf = _under_scarf + delta if traveller.gliding else 0.0
	Sound.bed(&"glide", 0.18 if _under_scarf > 0.55 and place.life > 0.35 and get("silent") != true else 0.0)
	if traveller.climbing:
		_climbed += absf(traveller.velocity.y) * delta
		if _climbed > 34.0: _climbed = 0.0; Sound.play(&"rustle", 0.5, randf_range(0.9, 1.1), 3)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * player_zoom * _zoom_here() * _nearness() * (_fore_zoom * _opens if focus == Vector2.INF else 1.0), 1.0 - exp(-(1.1 if slow else 1.6) * delta))
	if still: return
	# the picture goes before her: a heavy thing on a spring, so it neither starts nor turns with a jerk
	var goes := traveller.facing * look_ahead * lerpf(0.22, 1.0, smoothstep(60.0, 400.0, absf(traveller.velocity.x)))
	var fell := smoothstep(560.0, 1050.0, traveller.velocity.y) if not traveller.is_on_floor() else 0.0          # falling far: where to; thrown high: how far up
	var rose := smoothstep(760.0, 1500.0, -traveller.velocity.y) if not traveller.is_on_floor() else 0.0
	for i in 2:
		_ahead_pace += ((goes - _ahead) * 13.0 - _ahead_pace * 6.4) * step
		_ahead += _ahead_pace * step
		_over.y += ((fell * 150.0 - rose * 90.0 - _over.x) * 20.0 - _over.y * 9.0) * step
		_over.x += _over.y * step
	# standing a while, she and we look about: the picture opens slowly on where she is
	_stood = _stood + delta if absf(traveller.velocity.x) < 12.0 and traveller.is_on_floor() and not traveller.held and focus == Vector2.INF and not calm_eye else 0.0
	_opens = lerpf(_opens, 0.945 if _stood > 3.5 else 1.0, 1.0 - exp(-(0.35 if _stood > 3.5 else 1.5) * delta))
	# up and down only when she lands, climbs, or is about to leave the comfortable part of the frame
	var y := she.y
	Sound.under_water = traveller.head_under
	Sound.ear = camera.position
	Sound.ear_wide = get_viewport_rect().size.x * 0.5 / camera.zoom.x
	_breath_bubbles()
	if traveller.gliding or traveller.swimming: _height = lerpf(_height, y + 60.0, 1.0 - exp(-3.2 * delta))
	elif traveller.is_on_floor() or traveller.climbing: _height = lerpf(_height, y, 1.0 - exp(-4.0 * delta))
	else:
		if _height - y > 190.0: _height = lerpf(_height, y + 190.0, 1.0 - exp(-4.2 * delta))          # higher than one jump: the picture goes up with her
		_height = clampf(_height, y - 20.0, y + maxf(60.0, get_viewport_rect().size.y * 0.5 / camera.zoom.y + 170.0 / camera.zoom.x - 210.0))
	_look_forward(delta)
	camera.position = camera.position.lerp(_goal(), 1.0 - exp(-(_look_slow if slow else follow) * delta))


const COMING := {&"gap": [Vector2(74, 62), 0.955], &"wall": [Vector2(40, -58), 0.965], &"foe": [Vector2(92, 0), 0.955]}


## Before she reaches a gap, a wall or something that means her harm, the picture leans a little that way and opens a little. It says nothing; one only sees in time.
func _look_forward(delta: float) -> void:
	traveller.puppet.breeze = clampf(place.breeze, 0.0, 1.0)
	traveller.puppet.wind = (place.breeze + 0.34 * place.air.level * (1.0 - 0.9 * place.air.shelter)) * place.air.way if get(&"silent") != true and not traveller.swimming else 0.0          # no wind blows under water
	var way := traveller.facing
	var goes := absf(traveller.velocity.x) > 130.0 and signf(traveller.velocity.x) == way
	var sees := focus == Vector2.INF and not traveller.held and not traveller.mounted and not traveller.swimming and not traveller.climbing and not calm_eye
	_coming_for = maxf(0.0, _coming_for - delta)
	if sees and goes and traveller.is_on_floor():
		_probe = (_probe + 1) % 6                                    # one look a frame is enough
		var found := &""
		if _probe < 3:
			var x: float = traveller.position.x + way * (190.0 + 120.0 * _probe)
			if ground_height(x) > traveller.position.y + 190.0: found = &"gap"
		elif _probe == 3:
			_ray.from = traveller.position + Vector2(0, -70)
			_ray.to = _ray.from + Vector2(way * 430.0, 0)
			var hit := get_world_2d().direct_space_state.intersect_ray(_ray)
			if not hit.is_empty() and absf((hit.normal as Vector2).x) > 0.75: found = &"wall"
		elif _probe == 4:
			for f in get_tree().get_nodes_in_group(&"foe"):
				if f is Node2D and f.get("gone") != true and (f as Node2D).is_visible_in_tree():
					var d := ((f as Node2D).global_position - traveller.position) * Vector2(way, 1.0)
					if d.x > 120.0 and d.x < 820.0 and absf(d.y) < 320.0: found = &"foe"
		if found != &"" and (found == _coming or _coming_for <= 0.25 or found == &"foe"): _coming = found; _coming_for = 0.75
	var on := sees and _coming_for > 0.0
	var goal := Vector2.ZERO
	if on: goal = (COMING[_coming][0] as Vector2) * Vector2(way, 1.0)
	var calm := 1.0 - exp(-(1.7 if on else 1.1) * delta)
	_fore = _fore.lerp(goal, calm)
	_fore_zoom = lerpf(_fore_zoom, float(COMING[_coming][1]) if on else 1.0, calm)


var _under_scarf := 0.0                       # seconds under the open scarf
var _ahead_pace := 0.0
var _over := Vector2.ZERO               # down with a long fall, up with a great throw: px, and px a second
var _stood := 0.0
var _opens := 1.0
var calm_eye := false                    # where a chapter frames everything itself


func _goal() -> Vector2:
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var p := focus if focus != Vector2.INF else Vector2(traveller.between().x + _ahead, _height + _over.x - 190.0 / camera.zoom.x - 60.0 - float(mood(traveller.position.x).lift)) + place.look + _fore
	return Vector2(clampf(p.x, west + half.x, maxf(west + half.x, width - half.x)), clampf(p.y, half.y + ceiling, maxf(half.y + ceiling, floor_line - half.y)))


## Trembles the picture. amount: px.
func shake(amount: float, seconds: float) -> void:
	shaken.emit(amount, seconds)
	amount *= Graphics.now.shake
	_shake = maxf(_shake, amount)
	_shake_fade = amount / seconds


func screenshot(path: String) -> void:
	for i in 40: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("screenshot ", path, " ", error_string(Snapshot.save(get_viewport(), path)))
	get_tree().quit()
