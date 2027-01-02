# No class_name on purpose: see bloom.gd.
extends Node
## What a place does to the ear, the eye and the wind. A chapter fills in the lists; everything else happens by itself, by where she stands.
## All of it leaves her free to walk: nothing here ever takes the controls.
##
##   surfaces   [[from, to, &"moss"], ...]          what the open ground is made of (first that fits; bodies called Bough, Log, Bridge are wood)
##   zones      [{from, to, ease, beds = {air_dawn = 0.6}, room = Vector2(wet, size), details = [{sound, of, every = Vector2(min, max), loud}]}, ...]
##              also: when = a Callable that says how much of it there is now, 0..1; room may be a Callable too
##   frames     [{from, to, ease, zoom, look = Vector2}, ...]      how the picture is composed there: zoom multiplies, look moves it (px)
##   spare      true: few sounds, one at a time, and rests between them. Everything that would only decorate keeps silent
##   arrivals   [{at, zoom, seconds}, ...]                        the picture opens for a moment when she first comes there

const STEPS := {&"moss": [6, 0.95], &"leaf": [6, 0.75], &"stone": [6, 0.95], &"wood": [5, 0.80], &"grass": [5, 0.65], &"earth": [5, 0.36], &"water": [6, 0.80], &"light": [6, 0.30]}      # how many takes, how loud
const FILE := {&"earth": &"step", &"water": &"wade", &"light": &"moss"}
const WOOD: Array[String] = ["Bough", "Log", "Bridge", "Lift", "Span", "Deck", "Perch", "Limb", "Cart", "Tree", "Passage", "Balance"]
const STONE: Array[String] = ["Stone", "Rock", "Slab", "Cube", "Rubble", "Broken"]
# single sounds that any place can use
const BIRDS := {sound = &"song", of = 3, every = Vector2(9, 22), loud = 0.30, up = -330.0, living = true}
const TWIG := {sound = &"twig", of = 3, every = Vector2(14, 30), loud = 0.24, up = 120.0}
const DRIP := {sound = &"drip", of = 5, every = Vector2(3.4, 11.0), loud = 0.42, up = -60.0}
const CLACK := {sound = &"clack", of = 4, every = Vector2(9, 24), loud = 0.34, up = -160.0}
const OWL := {sound = &"owl", of = 2, every = Vector2(26, 55), loud = 0.26, up = -380.0, reach = 1900.0}
const CREAK := {sound = &"joint", of = 4, every = Vector2(16, 38), loud = 0.20, up = -260.0, reach = 1900.0}
const LANDS := {&"moss": &"land_moss", &"leaf": &"land_moss", &"grass": &"land_moss", &"earth": &"land_moss", &"stone": &"land_stone", &"wood": &"land_wood", &"water": &"land_moss", &"light": &"land_moss"}
const DUST := {&"moss": Color(0.50, 0.60, 0.26), &"leaf": Color(0.80, 0.54, 0.26), &"stone": Color(0.74, 0.70, 0.62), &"wood": Color(0.60, 0.44, 0.28)}

var world: Node2D
var surfaces: Array = []
var zones: Array[Dictionary] = []
var frames: Array[Dictionary] = []
var arrivals: Array[Dictionary] = []
var spare := false
var rest := 0.0                          # 0 the place sounds, 1 it holds its breath: it does so by itself now and then, and when she stands still
var _tide := 34.0                        # seconds until the next rest; below 0 it is resting
var _stood := 0.0                        # seconds she has stood still
var _last_word := -100000
var windy := false                       # does the wind come and go here?
var wild := false                        # do the animals have voices here?
var life := 1.0                          # how much of the living sound is left: the first silence takes it away
var life_wish := 1.0
var life_speed := 0.3
var thin := 1.0                          # how much of the air of the place is left (a chapter may take it away slowly)
var winds_here: Array[Callable] = []     # winds that stay where they are, if the level has any without a node: -> Vector4(x, y, half width, strength and way)
var breeze := 0.0                        # the gust that is passing over her now, 0..1

var lean := Vector2.ZERO                 # what a chapter adds to the look, this frame only (zoom and look are made anew every frame)
var tight := 1.0                         # and to the zoom
var zoom := 1.0                          # what the frames ask of the camera now
var look := Vector2.ZERO
var _seen := {}
var _glance := {}                        # a look at something, without leaving her: look, zoom, age, seconds
var air := preload("res://src/air_of.gd").new()          # the wind (0.75)
var stir := preload("res://src/stir.gd").new()          # and what she herself does to the grass
var sheltered := 0.0                         # how much of a room this is: no wind in a cave
var _next_gust := 6.0
var _next_detail := 2.0
var _used: Array[StringName] = []


# ------------------------------------------------------------------ under her feet

func surface() -> StringName:
	var she: Traveller = world.traveller
	if she.water != null and she.position.y > she.water.surface() + 5.0: return &"water"
	var q := PhysicsRayQueryParameters2D.create(she.position + Vector2(0, -30), she.position + Vector2(0, 60))
	q.exclude = [she.get_rid()]
	var hit := world.get_world_2d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		var body: Node = hit.collider
		if body.has_meta(&"surface"): return StringName(body.get_meta(&"surface"))
		var name_of := String(body.name)
		if body is CollisionObject2D:
			var owner_id := (body as CollisionObject2D).shape_find_owner(hit.shape)
			name_of += " " + String(((body as CollisionObject2D).shape_owner_get_owner(owner_id) as Node).name) + " " + String(body.get_parent().name)
		for n in WOOD: if name_of.contains(n): return &"wood"
		for n in STONE: if name_of.contains(n): return &"stone"
	for s: Array in surfaces: if she.position.x >= s[0] and she.position.x < s[1]: return s[2]
	return &"earth"


func step(strength: float) -> void:
	var s := surface()
	Sound.play(FILE.get(s, s), (0.30 + 0.62 * strength) * float(STEPS[s][1]) * (0.55 if spare else 1.0), randf_range(0.93, 1.08), STEPS[s][0], 0)


func land(impact: float, hard: float) -> void:
	var s := surface()
	Sound.play(LANDS[s], clampf(impact / 1000.0, 0.14, 0.8), lerpf(1.14, 0.90, hard) * randf_range(0.96, 1.04), 3)
	if s == &"water": Sound.play(&"splash", 0.12 + 0.3 * hard, 1.15)
	if s == &"leaf": Sound.play(&"leaf", 0.3 + 0.5 * hard, 0.85, 6)


func dust() -> Color: return DUST.get(surface(), Color(0.72, 0.56, 0.30))


# ------------------------------------------------------------------ the picture

## The picture leans towards something and opens or closes a little, and comes back by itself. She stays in it and stays free.
func glance(at: Vector2, how_wide: float, seconds: float) -> void:
	_glance = {at = at, zoom = how_wide, seconds = seconds, age = 0.0}


static func within(z: Dictionary, x: float) -> float:
	var e: float = maxf(1.0, z.get("ease", 400.0))
	return smoothstep(z.from - e * 0.5, z.from + e * 0.5, x) * (1.0 - smoothstep(z.to - e * 0.5, z.to + e * 0.5, x))


func _frame(delta: float) -> void:
	var x: float = world.traveller.position.x
	var z := 1.0
	var l := Vector2.ZERO
	for f in frames:
		var w := within(f, x)
		z *= lerpf(1.0, f.get("zoom", 1.0), w)
		l += (f.get("look", Vector2.ZERO) as Vector2) * w
	for a in arrivals:
		if _seen.has(a.at) or x < a.at or x > a.at + 500.0 or world.busy: continue
		_seen[a.at] = true
		glance(a.get("look", Vector2.INF), a.zoom, a.seconds)
	if not _glance.is_empty():
		_glance.age += delta
		var t: float = _glance.age / _glance.seconds
		var w := smoothstep(0.0, 0.28, t) * (1.0 - smoothstep(0.66, 1.0, t))
		z *= lerpf(1.0, _glance.zoom, w)
		if _glance.at != Vector2.INF:
			var to: Vector2 = (_glance.at as Vector2) - (world.traveller.position as Vector2)
			l += Vector2(clampf(to.x * 0.4, -230.0, 230.0), clampf(to.y * 0.35, -120.0, 120.0)) * w
		if t >= 1.0: _glance = {}
	if spare: z *= lerpf(1.0, 0.90, smoothstep(5.0, 15.0, _stood))          # she stands: the forest grows round her, slowly
	zoom = z * tight
	look = l + lean
	lean = Vector2.ZERO
	tight = 1.0


# ------------------------------------------------------------------ wind, and what is heard

## A gust begins outside the picture and passes over everything, one plant after the other: grass, ferns, crowns, leaves in the air, and the ear.
func gust(force := 1.0) -> void:
	if world.get(&"silent") == true: return                         # near him the air stands
	air.gust(force, world.camera.position.x, randf() < 0.78 if force < 0.9 else true)


## Has the newest gust just reached this place? For the ear: 0.33 s before it is there.
## What the weather is like here, and how long it stays so: calm, breeze, strong. It changes by itself, slowly.
const SKIES := {&"chapter1": [0.35, 0.50, 0.15], &"lamps": [0.55, 0.40, 0.05], &"nest": [0.30, 0.50, 0.20], &"deep": [0.60, 0.35, 0.05], &"chapter2": [0.35, 0.50, 0.15], &"stairs": [0.50, 0.42, 0.08], &"chapter3": [0.25, 0.50, 0.25], &"ridge": [0.05, 0.35, 0.60],
	&"chapter4": [0.55, 0.40, 0.05], &"garden": [0.55, 0.40, 0.05], &"chapter5": [0.40, 0.50, 0.10], &"well": [0.30, 0.45, 0.25], &"chapter6": [0.40, 0.45, 0.15]}
var _sky := 24.0
func _weather(delta: float) -> void:
	_sky -= delta
	if _sky > 0.0: return
	_sky = randf_range(26.0, 52.0)
	if world.has_method(&"untouched") and world.call(&"untouched", world.traveller.position.x): return air.becomes(&"breeze")
	var s: Array = SKIES.get(StringName(str(world.get(&"key"))), [0.4, 0.5, 0.1])
	var r := randf()
	air.becomes(&"calm" if r < s[0] else (&"breeze" if r < s[0] + s[1] else &"strong"))


func gust_near(x: float) -> bool: return air.since(x) > -0.33 and air.since(x) < 1.0
func gust_force() -> float: return air.newest().force
func gust_way() -> float: return air.newest().way


func _wind(delta: float) -> void:
	var her: Vector2 = world.traveller.position
	var hushed: bool = world.get(&"silent") == true
	if windy:
		_next_gust -= delta
		_weather(delta)
		if _next_gust <= 0.0 and rest < 0.1 and not hushed: _next_gust = air.next_gust(); gust(air.gust_of())
	air.shelter = move_toward(air.shelter, clampf(sheltered * 3.0, 0.0, 1.0), delta * 0.8)
	var winds := []
	for w: Node in get_tree().get_nodes_in_group(&"wind_of_its_own"): if w.is_inside_tree(): winds.append(w.draft())
	for w: Callable in winds_here: winds.append(w.call())
	air.frame(delta, world.camera.position, (1.0 if windy and not hushed else 0.45) * (1.0 - 0.55 * rest), winds)
	breeze = air.at(her.x)
	var blown: float = breeze * air.way
	stir.frame(delta, her, world.traveller.velocity, world.traveller.is_on_floor() and not world.traveller.swimming)
	var leaves: CPUParticles2D = world.get_node(^"FallingLeaves")
	leaves.gravity = Vector2(420.0 * blown + 26.0 * air.level * air.way, 16.0 - 10.0 * breeze)
	(world.get_node(^"Pollen") as CPUParticles2D).gravity = Vector2(150.0 * blown + 10.0 * air.level * air.way, -3.0)


func _hear(delta: float) -> void:
	life = move_toward(life, life_wish, delta * life_speed)
	if spare: _breathe(delta)
	if zones.is_empty(): return
	var x: float = world.traveller.position.x
	var beds := {}
	var walls := Vector2(0.0, 0.5)
	var most := 0.0
	var here := {}
	for z in zones:
		var w := within(z, x) * (clampf((z.when as Callable).call(), 0.0, 1.0) if z.has("when") else 1.0)
		for b: StringName in z.beds: beds[b] = maxf(beds.get(b, 0.0), float(z.beds[b]) * sqrt(w))          # equal power where two places meet
		var r: Vector2 = z.room.call() if z.get("room") is Callable else z.get("room", Vector2(0.0, 0.5))
		if r.x * w > walls.x: walls = Vector2(r.x * w, r.y)
		if w > most: most = w; here = z
	for b in _used: if not beds.has(b): Sound.bed(b, 0.0)
	_used.clear()
	for b: StringName in beds:
		_used.append(b)
		Sound.bed(b, beds[b] * life * thin * (0.45 if world.traveller.head_under else 1.0) * lerpf(1.0, 0.22, rest) * (1.0 + 0.8 * breeze))
	Sound.room(walls.x, walls.y)
	sheltered = walls.x
	_next_detail -= delta
	if world.traveller.head_under or world.traveller.mounted: return
	if _next_detail > 0.0 or here.is_empty() or most < 0.6 or life < 0.7 or rest > 0.05: return
	var things: Array = here.get("details", [])
	if world.get(&"_living") != null: things = things.filter(func(d: Dictionary) -> bool: return d.sound not in [&"song", &"owl"])          # there are real ones now
	if things.is_empty(): return
	var t: Dictionary = things.pick_random()
	if t.get("living", false) and randf() > Sound.alive + 0.12: return            # grey is wind, colour is birds
	if t.sound == &"ting" and not Sound.music_on: return                          # who wants no music gets no notes either
	if spare and not may_speak(5.0): return
	_next_detail = randf_range(t.every.x, t.every.y)                       # never closer than a breath: nothing here may fall into the rhythm of the brush
	var away := Vector2([-1.0, 1.0].pick_random() * randf_range(0.35, 1.25) * Sound.ear_wide, t.get("up", -200.0) * randf_range(0.4, 1.2))
	Sound.play_at(t.sound, Sound.ear + away, t.get("loud", 0.4) * randf_range(0.7, 1.0), randf_range(0.95, 1.05), t.get("of", 0), t.get("reach", 1500.0))


## Sound, then rest. The rests are not marked by anything: there is simply nothing for a while.
func _breathe(delta: float) -> void:
	var she: Traveller = world.traveller
	_stood = minf(15.0, _stood + delta) if she.is_on_floor() and absf(she.velocity.x) < 8.0 and not world.busy and life_wish >= 1.0 else maxf(0.0, _stood - delta * 6.0)
	_tide -= delta
	if _tide < -13.0: _tide = randf_range(30.0, 52.0)
	var wish := 1.0 if _tide < 0.0 else 0.75 * smoothstep(5.0, 12.0, _stood)
	rest = move_toward(rest, wish, delta * (0.28 if wish > rest else 0.24))


## It does not hold its breath now, nor for a while: something new begins.
func wake() -> void:
	rest = 0.0
	_stood = 0.0
	_tide = maxf(_tide, 38.0)


## May something speak now? Only one at a time, and never right after another.
func may_speak(gap: float) -> bool:
	var now := Time.get_ticks_msec()
	if now - _last_word < gap * 1000.0 or rest > 0.05: return false
	_last_word = now
	return true


## The living sound goes (0) or comes back (1), over so many seconds.
func hush(to: float, seconds: float) -> void:
	life_wish = to
	life_speed = 1.0 / maxf(0.1, seconds)


func frame(delta: float) -> void:
	Sound.spare = spare
	Sound.hurry = 3.2 if life_wish < 0.2 else 0.0
	_frame(delta)
	_wind(delta)
	_hear(delta)


func _exit_tree() -> void:
	Sound.spare = false
	Sound.hurry = 0.0
	for b in _used: Sound.bed(b, 0.0)                              # what belonged to this place goes with it
	Sound.room(0.0)
	air.still()


## Quiet for so long, and then the place again. For after something that matters.
func breathe_out(seconds: float, down := 1.5, back := 7.0) -> void:
	hush(0.0, down)
	await world.get_tree().create_timer(down + seconds, false, true).timeout
	if life_wish == 0.0: hush(1.0, back)


## Water along a stretch sounds from its nearest point.
func along(it: Dictionary, from: float, to: float, y: float, loud: float) -> void:
	it.at = Vector2(clampf(world.traveller.position.x, from, to), y)
	it.loud = loud * life * lerpf(1.0, 0.4, rest)
