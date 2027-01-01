# No class_name on purpose: see bloom.gd.
extends Node2D
## The Watcher (0.44): an old painting of the forest that got up. One head on a long neck, one body, four limbs, a tail; after the lead's picture of 30 Dec 2026.
## It winds through the mist behind the way and looks along it. What moves in its light is seen; what stands behind something is not. It lives only now.
##
## How it moves: the game says only where its eye is and where it looks. Everything else follows from that: the body comes after the head, the neck bends between
## them, the paws stay where they stand until the body has gone on, the tail trails. Its parts are painted straightened out (art/studio/watcher.py) and bent
## along living curves here, so the painted veins go round every bend with it.

const FOUND := 0.85                      # seconds in the light before it has her
const HERE := "res://assets/environment/watcher/"
const LOW := 66.0                        # its paws stand a little behind the edge of the way
var world: Node2D
var from := 0.0
var to := 0.0
var covers: Array[Vector2] = []          # x, half width of what she can stand behind
var alarm := 0.0                         # 0 nothing, 1 found
var awake := false
var beam_x := 0.0
var sleeper := false                     # at first it is only a faded picture among the ruins, its eye shut; it wakes when it is told to be awake
var woken := 1.0                         # 0 asleep .. 1 awake: the colour runs through it
var _head := Vector2.ZERO                # its eye
var _time := 0.0
var _beam: Polygon2D
var _pool: Sprite2D
var _shine: Sprite2D
signal caught
# where it comes back (0.33): it follows light
var post := NAN                          # it stands over this place and stares at it. NAN: it goes to and fro, as in the field
var lure := NAN                          # a light that burns now: it goes there and looks into it
var _heed := 0.0                         # it takes a moment to notice
var _stamp := -1.0                       # one arm comes down in front of everything: 0..1
var _stamp_at := Vector2.ZERO
var bank := NAN                          # far off: the height it walks at, where the land under her is a river bed
var stirs := 0.0                         # asleep, 0..1: how far it has opened its eye. The rest of it stays in the dark
var dark := 0.0                          # 0 now .. 1 in a memory
var _shade: Polygon2D
var _shadow: Sprite2D
var distant := false                     # only a glimpse: small, pale, far off between the trees, going its own way

# the body. X: forward along the body, from its middle; Y: down from the ground (so up is minus)
const SPINE := [Vector2(234, -428), Vector2(196, -338), Vector2(112, -282), Vector2(6, -266), Vector2(-108, -284), Vector2(-216, -314), Vector2(-304, -302)]
const TAIL := [Vector2(-262, -356), Vector2(-338, -388), Vector2(-352, -462), Vector2(-268, -505), Vector2(-146, -484), Vector2(-46, -470), Vector2(-6, -500), Vector2(-52, -548), Vector2(-138, -556), Vector2(-214, -590)]
const NECK_ENDS := 0.40                  # so much of the painted body is neck
## limb: where it leaves the body, where its wrist stands, the two bones, which way the joint bends (-1 back), how the hand lies
const LIMBS := {
	&"arm_far": {root = Vector2(246, -350), wrist = Vector2(340, -72), bones = Vector2(150, 152), bend = 1.0, turn = 0.62, pair = 0, hand = "hand_far"},
	&"arm_near": {root = Vector2(206, -300), wrist = Vector2(256, -66), bones = Vector2(122, 124), bend = 1.0, turn = 0.66, pair = 1, hand = "hand_near"},
	&"leg_far": {root = Vector2(-120, -214), wrist = Vector2(118, -52), bones = Vector2(146, 296), bend = -1.0, turn = 0.10, pair = 1, hand = "hand_far"},
	&"leg_near": {root = Vector2(-222, -232), wrist = Vector2(-22, -48), bones = Vector2(196, 284), bend = -1.0, turn = 0.06, pair = 0, hand = "hand_near"}}
var _at := NAN                           # the middle of its body
var _pace := 0.0
var _way := -1.0                         # which way its front looks: -1 left. It can look back over itself, as in the picture, so it seldom has to turn
var _way_now := -1.0
var _wrong := 0.0                        # seconds it has been going backwards
var _mind := 0.0                         # where it would like its head to be
var _was := NAN                          # where its head was a moment ago
var _face := -1.0                        # and which way its face looks
var _face_now := -1.0
var _tilt := 0.0
var _feet := {}                          # limb -> at, old, new (where on the ground), t (0..1 while it is in the air, 1 standing)
var _ribbons := {}
var _stuff: Array[ShaderMaterial] = []
var _hands := {}
var _skull: Node2D
var _ears: Array[Sprite2D] = []
var _ball: Sprite2D
var _pupil: Sprite2D
var _lid: Sprite2D
var _blink := 3.0
var _shut := 0.0
var _gloom: Sprite2D
var _dust: Sprite2D
var _book: Dictionary


## A painted strip that is bent along a curve.
class Ribbon extends Node2D:
	var skin: Texture2D
	var high := 100.0
	var half: Array = []
	var line := PackedVector2Array()         # from its beginning to its end, evenly
	var share := PackedFloat32Array()        # how far along the painting each point is
	var swell := 1.0
	var turn := 1.0                          # how far it has turned round: 1 or -1 as it is, 0 in the middle of turning, seen from the front
	var loose := 0.0                         # up to this share of it, it only twists (the neck); the rest swings round

	func _draw() -> void:
		var n := line.size()
		if n < 3: return
		var points := PackedVector2Array()
		var colours := PackedColorArray()
		var uvs := PackedVector2Array()
		var tris := PackedInt32Array()
		points.resize(n * 3)
		colours.resize(n * 3)
		uvs.resize(n * 3)
		for i in n:
			var before := line[maxi(0, i - 1)]
			var after := line[mini(n - 1, i + 1)]
			var along := (after - before).normalized()
			var out := Vector2(along.y, -along.x) * signf(turn)
			# how sharply it bends here: on the inner side of a bend there is less room, and the painting draws together instead of folding over
			var bend := 0.0
			if i > 0 and i < n - 1: bend = (line[i] - before).angle_to(after - line[i]) / maxf(1.0, before.distance_to(after) * 0.5) * signf(turn)
			var u := share[i]
			var k := u * (half.size() - 1)
			var wide: float = lerpf(half[int(k)], half[mini(half.size() - 1, int(k) + 1)], k - int(k)) * swell
			var room := 0.94 / maxf(1e-5, absf(bend))
			var tight := minf(1.0, room / maxf(1.0, wide))
			var slim := maxf(0.12, absf(turn))
			var thin := Vector2(slim, lerpf(slim, 1.0, smoothstep(0.0, loose + 0.3, u) if loose > 0.0 else 1.0))
			var light := out.normalized() * 0.5 + Vector2(0.5, 0.5)
			var c := Color(light.x, light.y, clampf(wide / swell / (high * 0.5), 0.0, 1.0), 1.0)
			for j in 3:
				var v := float(j - 1)
				var less := tight if v * bend < 0.0 else 1.0
				points[i * 3 + j] = line[i] + out * thin * v * high * 0.5 * swell * less
				colours[i * 3 + j] = c
				uvs[i * 3 + j] = Vector2(u, 0.5 + 0.5 * v)
			if i == n - 1: continue
			for j in 2:
				var a := i * 3 + j
				tris.append_array([a, a + 1, a + 3, a + 1, a + 4, a + 3])
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), tris, points, colours, uvs, PackedInt32Array(), PackedFloat32Array(), skin.get_rid())


func _ready() -> void:
	_book = JSON.parse_string(FileAccess.get_file_as_string(HERE + "pieces.json"))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_gloom = Sprite2D.new()
	_gloom.modulate = Color(0.02, 0.03, 0.05, 0.0)
	add_child(_gloom)
	_shade = Polygon2D.new()                                             # in a memory no light falls out of its eye, but darkness
	_shade.color = Color.WHITE
	_shade.material = _gaze()
	_shade.z_index = 1                                                   # over huts and pillars and her: where it looks must be plain to see
	add_child(_shade)
	_shadow = Sprite2D.new()
	_shadow.z_index = 1
	add_child(_shadow)
	_beam = Polygon2D.new()
	_beam.color = Color.WHITE
	_beam.material = _gaze()
	add_child(_beam)                                                     # its light falls behind its own body, not over it
	_veil = Polygon2D.new()                                              # and a thin veil of it over everything: where it looks must be plain to see
	_veil.material = _gaze()
	_veil.z_index = 1
	add_child(_veil)
	# back to front
	_strip("tail", "tail", 0.62, 0.38)
	_limb(&"arm_far", 0.30)
	_limb(&"leg_far", 0.55)
	_limb(&"arm_near", 0.30)
	_limb(&"leg_near", 0.55)
	_strip("body", "body", 0.03, 0.62)
	_skull = Node2D.new()
	add_child(_skull)
	for i in 2: _ears.append(_piece("ear_%d" % i, _skull, 0.0, _spot("ear_%d" % i, "root")))
	var bone: Array = _book.head.neck
	_piece("head", _skull, 0.0, Vector2(bone[0], bone[1]))
	for i in 2: _ears[i].position = _spot("head", "ears", i) - _spot("head", "neck")
	_ball = _piece("eye", _skull, -1.0, Vector2(24, 24))
	_ball.position = _spot("head", "eye") - _spot("head", "neck")
	_ball.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_pupil = _piece("pupil", _ball, -1.0, Vector2(20, 20))
	_lid = _piece("lid", _ball, 0.0, Vector2(26, 26))
	for s: Sprite2D in [_pupil, _lid]: s.scale = Vector2.ONE             # its parent is scaled already
	_shine = Sprite2D.new()
	_shine.material = add
	add_child(_shine)
	_pool = Sprite2D.new()
	_pool.material = add
	_pool.z_index = 1                                                    # seen in front of the huts too
	add_child(_pool)
	_dust = Sprite2D.new()                                               # the mist it stands in
	add_child(_dust)


func _spot(piece: String, what: String, i := -1) -> Vector2:
	var p: Array = _book[piece][what] if i < 0 else _book[piece][what][i]
	return Vector2(p[0], p[1])


func _skin(along: float, share: float, flat := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/watcher.gdshader")
	m.set_shader_parameter(&"along", along)
	m.set_shader_parameter(&"share", share)
	m.set_shader_parameter(&"flat_part", flat)
	_stuff.append(m)
	return m


func _strip(named: String, piece: String, along: float, share: float) -> void:
	var r := Ribbon.new()
	r.skin = load(HERE + piece + ".webp")
	r.high = _book[piece].high
	r.half = _book[piece].half
	r.material = _skin(along, share)
	_ribbons[named] = r
	add_child(r)


func _limb(named: StringName, along: float) -> void:
	_strip(named, named, along, 0.2)
	var h := _piece(LIMBS[named].hand, self, along + 0.2, Vector2(_book[LIMBS[named].hand].at[0], _book[LIMBS[named].hand].at[1]))
	_hands[named] = h
	_feet[named] = {at = NAN, old = 0.0, new = 0.0, t = 1.0}


## A piece that is not bent. along below 0: it is lit by nothing but itself.
func _piece(piece: String, on: Node, along: float, hold: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(HERE + piece + ".webp")
	s.centered = false
	s.scale = Vector2.ONE / float(_book.dots)
	s.offset = -hold * float(_book.dots)
	if along >= 0.0: s.material = _skin(along, 0.0, 1.0)
	on.add_child(s)
	return s


## Is this place out of its sight?
func hidden(x: float) -> bool:
	for c in covers: if absf(x - c.x) < c.y: return true
	return false


func head_x() -> float: return _head.x


func begin() -> void:
	awake = true
	alarm = 0.0


func reset() -> void:
	alarm = 0.0
	_time = 0.0
	_heed = 0.0
	if not is_nan(post): _head.x = post; beam_x = post


func _physics_process(delta: float) -> void:
	if world == null: return
	var she: Traveller = world.traveller
	var gone: Variant = world.get(&"past")
	dark = 0.0 if distant or gone == null else smoothstep(0.0, 1.0, float(gone))          # it is in what she remembers too, as a shadow, and it sees her there as well
	var there := 1.0
	if distant: there *= smoothstep(from - 700.0, from + 300.0, she.position.x) * (1.0 - smoothstep(to - 300.0, to + 700.0, she.position.x))
	visible = there > 0.02 and she.position.x > from - 1700.0 and she.position.x < to + 1500.0
	if not visible: return
	modulate.a = there
	_time += delta
	var sleeps: bool = sleeper and not awake and world.light_index < 6
	if not sleeps and woken == 0.0 and not awake: woken = 1.0
	if sleeps: woken = 0.0
	elif woken < 1.0:
		if woken == 0.0: Sound.play_at(&"joint", _head, 0.6, 0.6, 4, 2600.0)
		woken = minf(1.0, woken + delta / 3.4)
	# it keeps a little ahead of her, comes back over her, and passes on: a long slow tide
	var middle := clampf(she.position.x, from, to)
	var goal := middle + 200.0 + 760.0 * sin(_time * 0.36)
	if woken < 0.9: goal = from + 860.0                              # it gets up where it lay
	if sleeps: _time = 0.0
	if distant: goal = lerpf(to + 300.0, from - 300.0, fposmod(_time / 60.0, 1.0))        # it crosses once a minute, the other way
	position = Vector2.ZERO
	if distant:                                                    # a point between her and the hills: it moves with them as the camera goes
		scale = Vector2.ONE * 0.36
		position = Vector2(world.camera.position.x * 0.64, ((world.on_land(clampf(she.position.x, from, to)) if is_nan(bank) else bank) - 190.0) * 0.64)
	var fixed := not (is_nan(post) and is_nan(lure))
	var held := not is_nan(lure) and dark > 0.5                               # what draws it burns only now: until she comes back it stays where it is, and stares
	if not held: _heed = 0.0 if is_nan(lure) else _heed + delta
	if fixed:
		var where := _head.x if held and (_heed > 0.7 or is_nan(post)) else post if held else lure if _heed > 0.7 else (post if is_nan(lure) else _head.x)
		if is_nan(where): where = _head.x
		_head.x = move_toward(_head.x if _head.x != 0.0 else where, where, minf(360.0, 60.0 + absf(where - _head.x) * 1.6) * delta)
	else: _mind = lerpf(_mind if _mind != 0.0 else goal, goal, 1.0 - exp(-0.8 * delta))
	if fixed: _mind = _head.x
	else: _head.x = _mind if distant else maxf(_mind, from - 30.0)                          # its light goes out over the edge of the land; it does not
	var ground: float = world.on_land(clampf(_head.x, from, to)) if is_nan(bank) else bank
	var up := smoothstep(0.22, 0.95, woken)
	_head.y = ground - lerpf(196.0, 700.0, up) + 12.0 * sin(_time * 1.1)
	var looks := _mind + 300.0 * sin(_time * 0.61 + 1.0)
	if held: looks = beam_x if _heed > 0.7 or is_nan(post) else post
	elif fixed: looks = (lure if _heed > 0.7 else beam_x) if not is_nan(lure) else post + 46.0 * sin(_time * 0.7)
	beam_x = looks if beam_x == 0.0 or not fixed and absf(looks - beam_x) < 30.0 else move_toward(beam_x, looks, (520.0 if fixed else 900.0) * delta)
	_move(ground, delta)
	_show(ground, delta)
	if not awake or world.busy or woken < 0.9: return
	var in_light := absf(she.position.x - beam_x) < (235.0 if fixed else 190.0) and she.position.x > from and she.position.x < to
	var seen := in_light and not hidden(she.position.x)
	alarm = clampf(alarm + delta * (1.0 / (0.30 if fixed else FOUND) if seen else -0.7), 0.0, 1.0)
	if alarm >= 1.0:
		alarm = 0.0
		caught.emit()


# ------------------------------------------------------------------ how it moves

## The body comes after the head, heavily; the paws after the body.
func _move(ground: float, delta: float) -> void:
	# its face turns when what it looks at has gone well past its eye
	if woken < 0.85: _face = _way; beam_x = _head.x + _way * lerpf(60.0, 220.0, woken)
	elif absf(beam_x - _head.x) > 95.0: _face = signf(beam_x - _head.x)
	_face_now = move_toward(_face_now, _face, delta * 3.2)
	var want := _head.x - _way * lerpf(388.0, 88.0 + 104.0 * _face_now * _way, smoothstep(0.55, 1.0, woken))          # looking back it carries its head over its own body, as in the picture; looking on, before it
	var edge := -INF if distant else from + 290.0                         # and all four hands stay on the land
	want = maxf(want, edge)
	if is_nan(_at) or absf(want - _at) > 1500.0:                          # it was somewhere else a moment ago
		_at = want
		_pace = 0.0
		_wrong = 0.0
		for k: StringName in _feet: _feet[k].at = _stands(k); _feet[k].t = 1.0
	var goes := 0.0 if is_nan(_was) or delta <= 0.0 else clampf((_head.x - _was) / delta, -330.0, 330.0)          # the body goes as fast as the head does, or the neck would be left lying along its back
	_was = _head.x
	if want <= edge: goes = 0.0
	var pull := clampf((want - _at) * 1.9 + goes, -430.0, 430.0)
	if absf(want - _at) < 60.0 and absf(goes) < 40.0: pull *= absf(want - _at) / 60.0          # it does not follow every glance
	_pace = lerpf(_pace, pull, 1.0 - exp(-2.2 * delta))
	_at += _pace * delta
	_wrong = _wrong + delta if _pace * _way < -150.0 and _at > edge + 260.0 or _way > 0.0 and _at < edge + 90.0 else maxf(0.0, _wrong - delta * 2.0)
	if _wrong > 0.7 and _stamp < 0.0: _way = -_way; _wrong = 0.0
	_way_now = move_toward(_way_now, _way, delta * 2.4)
	# a paw goes when it has been left behind, and never both of a pair of diagonals
	var hurry := clampf(absf(_pace) / 360.0, 0.0, 1.0)
	for k: StringName in _feet:
		var f: Dictionary = _feet[k]
		if f.t < 1.0:
			f.t = minf(1.0, f.t + delta / lerpf(0.72, 0.34, hurry))
			f.at = lerpf(f.old, f.new, smoothstep(0.0, 1.0, f.t))
			if f.t >= 1.0: _down(f.at, ground)
			continue
		var home := _stands(k)
		if absf(home - f.at) < lerpf(62.0, 110.0, hurry): continue
		var others := false
		for o: StringName in _feet: if o != k and _feet[o].t < 0.62 and LIMBS[o].pair != LIMBS[k].pair: others = true
		if others: continue
		f.old = f.at
		f.new = home + clampf(_pace * 0.34, -150.0, 150.0)
		if not distant: f.new = maxf(f.new, from - 70.0)
		f.t = 0.0


func _stands(k: StringName) -> float: return _at + LIMBS[k].wrist.x * _way


func _down(x: float, ground: float) -> void:
	if distant: return Sound.play(&"far", 0.05 + 0.18 * exp(-absf(_at - world.traveller.position.x) / 900.0), 0.55, 2)
	Sound.play_at(&"land_moss", Vector2(x, ground - 40.0), 0.34, randf_range(0.62, 0.74), 3, 1500.0)
	Haptics.score.its_step(Vector2(x, ground))
	if randf() < 0.3: Sound.play_at(&"joint", Vector2(x, ground - 260.0), 0.30, randf_range(0.75, 0.9), 4, 1500.0)


## Smooth through all of p, as n even steps. cut: the index of a point that always lies at the share `at` of the painting. Returns points and shares.
static func _smooth(p: Array, n: int, cut := -1, at := 0.0) -> Array:
	var fine := PackedVector2Array()
	var knee := 0
	for i in p.size() - 1:
		if i == cut: knee = fine.size()
		for s in 16: fine.append((p[i] as Vector2).cubic_interpolate(p[i + 1], p[maxi(0, i - 1)], p[mini(p.size() - 1, i + 2)], s / 16.0))
	fine.append(p[-1])
	var far := PackedFloat32Array([0.0])
	for i in range(1, fine.size()): far.append(far[i - 1] + fine[i].distance_to(fine[i - 1]))
	var all := far[far.size() - 1]
	var bent := far[knee]
	var out := PackedVector2Array()
	var share := PackedFloat32Array()
	var j := 0
	for i in n + 1:
		var d := all * i / n
		while j < far.size() - 2 and far[j + 1] < d: j += 1
		out.append(fine[j].lerp(fine[j + 1], clampf((d - far[j]) / maxf(0.001, far[j + 1] - far[j]), 0.0, 1.0)))
		share.append(d / all if cut < 0 else (at * d / maxf(1.0, bent) if d < bent else lerpf(at, 1.0, (d - bent) / maxf(1.0, all - bent))))
	return [out, share]


# ------------------------------------------------------------------ how it is drawn

func _show(ground: float, delta: float) -> void:
	var here: Dictionary = world.mood(world.camera.position.x)
	var floor_y := ground - LOW
	var breath := sin(_time * 0.95)
	var lie := 1.0 - smoothstep(0.1, 0.9, woken)                          # asleep it lies low
	var sink := Vector2(0.0, 112.0 * lie + 4.0 * breath + 6.0 * absf(sin(_at * 0.017)) * clampf(absf(_pace) / 200.0, 0.0, 1.0))
	var w := signf(_way_now) * pow(absf(_way_now), 0.42) if absf(_way_now) > 0.001 else 0.05 * _way             # from -1 to 1 while it turns round
	var place := func(p: Vector2) -> Vector2: return Vector2(_at + p.x * w, floor_y + p.y)

	# the head: it bows towards what it looks at
	var gaze := Vector2(beam_x, ground) - _head
	var f := signf(_face_now) if _face_now != 0.0 else 1.0
	var bow := clampf(atan2(gaze.y, maxf(80.0, gaze.x * f)) * 0.36, -0.1, 0.52) * smoothstep(0.3, 1.0, woken) + 0.16 * lie
	_tilt = lerpf(_tilt, bow, 1.0 - exp(-3.0 * delta))
	var thin := maxf(0.10, absf(_face_now))
	var to_eye := (_spot("head", "eye") - _spot("head", "neck")).rotated(_tilt)
	var joint := _head - Vector2(to_eye.x * f * thin, to_eye.y)
	_skull.position = joint
	_skull.scale = Vector2(f * thin, 1.0)
	_skull.rotation = _tilt * f
	for i in 2: _ears[i].rotation = [-0.42, 0.16][i] + 0.05 * sin(_time * 1.3 + i) + (0.22 * pow(maxf(0.0, sin(_time * 0.83 + i * 2.1)), 24.0)) - 0.25 * alarm + 0.35 * lie

	# neck and body are one line
	var chest: Vector2 = place.call(SPINE[0] + sink * 0.7)
	var against := smoothstep(60.0, 260.0, (chest.x - joint.x) * _face_now)          # it looks back the way its neck comes from: then the neck swings out wide and comes to it from behind, like a heron's
	var low := smoothstep(-60.0, 190.0, joint.y - chest.y)                          # and when its head lies on its paws, the neck comes over from above
	var neck := joint + Vector2(20.0 * f, 6.0).rotated(_tilt * f)
	var behind := joint + Vector2(-112.0 * _face_now, 34.0).lerp(Vector2(-140.0 * _face_now, 58.0), against).lerp(Vector2(-62.0 * _face_now, -66.0), low).rotated(_tilt * f * 0.6)
	var slack := maxf(0.0, 330.0 - chest.distance_to(joint))
	var back := maxf(0.0, _face_now * -w)                                # looking back over itself: the neck first goes up, then over
	var mid := Vector2(lerpf(chest.x, behind.x, 0.5 - 0.24 * back), lerpf(chest.y, behind.y, 0.5 + 0.06 * back))
	mid += Vector2(-_face_now * (30.0 + 0.40 * slack) * (1.0 - against) * (1.0 - low), 0.10 * slack * (1.0 - low) + 7.0 * sin(_time * 0.8))
	mid += Vector2(w * 70.0, -84.0) * low + Vector2(-_face_now * 150.0, 86.0) * against
	var line: Array = [neck, behind, mid]
	for i in SPINE.size(): line.append(place.call(SPINE[i] + sink + Vector2(0.0, (5.0 if i > 0 else 2.0) * sin(_time * 0.95 - i * 0.7))))
	_lay("body", _smooth(line, 88, 3, NECK_ENDS), w, 1.0 + 0.016 * breath, NECK_ENDS)
	var tail: Array = []
	for i in TAIL.size():
		var k := float(i) / (TAIL.size() - 1)
		tail.append(place.call(TAIL[i] + sink * (1.0 - 0.5 * k) + Vector2(20.0 * k * sin(_time * 0.9 - i * 0.55), 30.0 * k * sin(_time * 1.1 - i * 0.62)) + Vector2(-0.10 * _pace * w * k, lie * 150.0 * k)))
	_lay("tail", _smooth(tail, 52), w, 1.0)

	for k: StringName in LIMBS:
		var l: Dictionary = LIMBS[k]
		var foot: Dictionary = _feet[k]
		var wrist := Vector2(foot.at, floor_y + l.wrist.y - 74.0 * sin(PI * foot.t) * float(foot.t < 1.0))
		var root: Vector2 = place.call(l.root + sink)
		var hang := 0.55 * sin(PI * foot.t) * float(foot.t < 1.0)          # a lifted hand hangs
		if k == &"arm_near" and _stamp >= 0.0:
			var v := smoothstep(0.0, 1.0, _stamp)
			wrist = wrist.lerp(_stamp_at + Vector2(-20.0 * _way, -70.0), v) + Vector2(0, -430.0 * sin(PI * pow(v, 0.62)))
			hang = 0.7 * sin(PI * v)
		var bones: Vector2 = l.bones * maxf(1.0, root.distance_to(wrist) / (l.bones.x + l.bones.y) * 1.02)
		var reach := wrist - root
		var d := maxf(20.0, reach.length())
		var a := (bones.x * bones.x - bones.y * bones.y + d * d) / (2.0 * d)
		var off := sqrt(maxf(0.0, bones.x * bones.x - a * a))
		var u := reach / d
		var elbow: Vector2 = root + u * a + Vector2(u.y, -u.x) * off * w * l.bend
		elbow.y = minf(elbow.y, floor_y - 34.0)                         # a heel rests on the ground, it does not go into it
		_lay(k, _smooth([root, root.lerp(elbow, 0.55) + Vector2(-w * 8.0, -4.0), elbow, elbow.lerp(wrist, 0.45) + Vector2(0.0, -3.0), wrist], 26), w, 1.0)
		var h: Sprite2D = _hands[k]
		h.position = wrist
		h.scale = Vector2(signf(w) * maxf(0.3, absf(w)), 1.0) / float(_book.dots) * 0.94
		h.rotation = (l.turn + hang) * signf(w)

	# the living eye
	_blink -= delta
	if _blink < 0.0: _blink = randf_range(2.6, 7.5)
	var lids := maxf(1.0 - maxf(stirs, smoothstep(0.35, 0.75, woken)), 1.0 - smoothstep(0.0, 0.16, absf(_blink - 0.16)))
	_shut = move_toward(_shut, maxf(lids, 0.16 - 0.16 * alarm), delta * (9.0 if stirs == 0.0 or woken > 0.5 else 2.0))
	_lid.position = Vector2(0, -23.0 * (1.0 - _shut) * 2.0) * float(_book.dots)
	var look := gaze.normalized()
	look = Vector2(look.x * f, look.y).rotated(-_tilt) if woken > 0.5 else Vector2(0.3, 0.6).lerp(Vector2(0.95, 0.12), smoothstep(0.75, 1.0, stirs))          # and then it looks at her
	_pupil.position = _pupil.position.lerp(look * 7.0 * float(_book.dots), 1.0 - exp(-7.0 * delta))
	_pupil.scale = Vector2.ONE * lerpf(1.0, 0.78, alarm)

	var lost := (0.97 - 0.08 * stirs) * (1.0 - smoothstep(0.0, 0.30, woken)) if sleeper and not distant else 0.0          # asleep it is one with the dark of the hall
	var far := 0.80 if distant else lost
	_ball.modulate = Color(Color.WHITE.lerp(Color(4.6, 3.3, 1.7), stirs * (1.0 - smoothstep(0.0, 0.7, woken))), 1.0)
	for m in _stuff:
		m.set_shader_parameter(&"awake", woken)
		m.set_shader_parameter(&"glow", clampf(alarm * 1.2 + (0.55 if _heed > 0.7 else 0.0), 0.0, 1.0))
		m.set_shader_parameter(&"beat", fposmod(_time / 5.2, 1.0))
		m.set_shader_parameter(&"haze", far)
		m.set_shader_parameter(&"dark", dark)
		m.set_shader_parameter(&"mist", (here.away as Color).lerp(here.near, 0.30) * (1.5 if distant else 1.0) if lost == 0.0 else (here.away as Color) * 0.50)
		m.set_shader_parameter(&"still", 1.0 if lost > 0.0 else 0.0)
		if distant:                                                  # before its own chapter it is a shape between the trees and nothing else: no eye, no light (0.78)
			m.set_shader_parameter(&"shape", 1.0)
			m.set_shader_parameter(&"mist", (here.away as Color).lerp(here.near, 0.16) * 0.56)
	if distant: for n: CanvasItem in [_ball, _pupil, _lid, _shine, _pool, _beam, _veil, _shade, _shadow, _gloom, _dust]: n.hide()
	else: _light(ground, here)


func _lay(named: String, made: Array, turn: float, swell: float, loose := 0.0) -> void:
	var r: Ribbon = _ribbons[named]
	r.line = made[0]
	r.share = made[1]
	r.turn = turn
	r.swell = swell
	r.loose = loose
	r.queue_redraw()


## What falls out of its eye, and the dark and the mist it stands in.
func _light(ground: float, here: Dictionary) -> void:
	_gloom.texture = world.dot
	_gloom.position = Vector2(_at, ground - 330.0)
	_gloom.scale = Vector2(26.0, 20.0)
	_gloom.modulate.a = 0.0 if distant else 0.46
	_dust.texture = world.dot
	_dust.position = Vector2(_at + 20.0, ground - 26.0)
	_dust.scale = Vector2(30.0, 3.4)
	_dust.modulate = Color((here.away as Color).lerp(here.near, 0.35), 0.0 if distant else 0.34)
	var open := smoothstep(0.7, 1.0, woken) * (1.0 - _shut * 0.8)
	_shine.texture = world.dot
	_shine.position = _head
	_shine.scale = Vector2.ONE * (2.6 + 1.6 * alarm)
	open = maxf(open, stirs * 3.6 * (1.0 - smoothstep(0.0, 1.0, woken)))
	_shine.modulate = Color(Color(1.0, 0.86, 0.55).lerp(Color(1.3, 0.55, 0.25), alarm), (0.30 + 0.16 * alarm) * open)
	open = smoothstep(0.7, 1.0, woken) * (1.0 - _shut * 0.8)
	_pool.texture = world.dot
	_pool.position = Vector2(beam_x, ground + 4.0)
	_pool.scale = Vector2(13.0, 1.5)
	var tint := Color(0.92, 0.88, 0.66).lerp(Color(1.3, 0.55, 0.30), alarm)
	_pool.modulate = Color(tint, (0.30 + 0.25 * alarm) * open * (1.0 - dark))
	_shadow.texture = world.dot
	_shadow.position = _pool.position
	_shadow.scale = Vector2(16.0, 3.6)
	var night := Color(0.045, 0.030, 0.13).lerp(Color(0.34, 0.03, 0.03), alarm)
	_shadow.modulate = Color(night, 0.96 * open * dark)
	var shown := open * (1.0 - dark)
	var foot := Vector2(beam_x, ground + 6.0)
	var sheet := PackedVector2Array([_head + Vector2(-14, 2), _head + Vector2(14, 2), foot + Vector2(270.0, 0), foot + Vector2(-270.0, 0)])
	_ray(_beam, sheet, foot, Color(tint, (0.36 + 0.20 * alarm) * shown), 0.0)
	_ray(_veil, sheet, foot, Color(tint, (0.24 + 0.16 * alarm) * shown), 0.0)
	_ray(_shade, sheet, foot, Color(night, 0.98 * open * dark), 1.0)


func _ray(on: Polygon2D, sheet: PackedVector2Array, foot: Vector2, colour: Color, takes: float) -> void:
	on.visible = colour.a > 0.005
	if not on.visible: return
	on.polygon = sheet
	var m := on.material as ShaderMaterial
	var here := on.get_global_transform()
	m.set_shader_parameter(&"eye", here * _head)
	m.set_shader_parameter(&"ends", here * foot)
	m.set_shader_parameter(&"wide", (235.0 if not (is_nan(post) and is_nan(lure)) else 190.0) * here.get_scale().x)
	m.set_shader_parameter(&"tint", colour)
	m.set_shader_parameter(&"night", takes)


func _gaze() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/gaze.gdshader")
	if _motes == null:
		_motes = NoiseTexture2D.new()
		_motes.width = 256
		_motes.height = 256
		_motes.seamless = true
		var n := FastNoiseLite.new()
		n.frequency = 0.012
		n.fractal_octaves = 3
		_motes.noise = n
	m.set_shader_parameter(&"cloud", _motes)
	return m


var _motes: NoiseTexture2D
var _veil: Polygon2D


## One arm goes up, high over everything, and comes down there.
func stamp(at: Vector2) -> void:
	_stamp_at = at
	z_index = 1
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _stamp = v, 0.0, 1.0, 1.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished


## And it takes it back.
func lift() -> void:
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _stamp = v, 1.0, 0.0, 1.6).set_trans(Tween.TRANS_SINE)
	await t.finished
	_stamp = -1.0
	z_index = 0
