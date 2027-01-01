# No class_name on purpose: see bloom.gd.
extends RefCounted
## The plants remember that she went through them (0.75). A row of small springs lies along the ground, 28 px apart, and goes with her:
## she pushes them as she runs, a landing runs outward through them, and when she has passed they swing back, over the middle, and come to rest.
## One small picture carries it to the shader, which all grass reads: red the quick ones (grass), green the slow ones (ferns, bushes), blue at which height.

const N := 96
const WIDE := 28.0
const QUICK := Vector2(78.0, 2.9)        # how stiff, how soon at rest
const SLOW := Vector2(21.0, 1.35)
var _lean := PackedFloat32Array()
var _speed := PackedFloat32Array()
var _high := PackedFloat32Array()
var _image := Image.create(N, 1, false, Image.FORMAT_RGBAH)
var _map: ImageTexture
var _awake := 0.0                        # seconds until there is nothing left to work out
var _ring := Vector3(0, 0, -1)           # a landing: x, strength, how far it has run (px)
var _ring_y := 0.0


func _init() -> void:
	_lean.resize(N * 2); _speed.resize(N * 2); _high.resize(N)
	_image.fill(Color(0, 0, -1e4))
	_map = ImageTexture.create_from_image(_image)
	RenderingServer.global_shader_parameter_set(&"stir_map", _map)
	RenderingServer.global_shader_parameter_set(&"stir_wide", N * WIDE)


func land(at: Vector2, hard: float) -> void:
	_ring = Vector3(at.x, hard, 0.0)
	_ring_y = at.y
	_awake = 5.0


## Something small touches the plant at this place: a butterfly settles, or is off.
func touch(at: Vector2, how: float) -> void:
	var i := posmod(int(floorf(at.x / WIDE)), N)
	_high[i] = at.y
	_speed[i * 2] += how * 5.0
	_speed[i * 2 + 1] += how * 3.0
	_awake = 5.0


func lean_at(x: float) -> float: return _lean[posmod(int(floorf(x / WIDE)), N) * 2]


func frame(delta: float, at: Vector2, velocity: Vector2, low: bool) -> void:
	var quick := clampf(absf(velocity.x) / 430.0, 0.0, 1.0)
	var here := floorf(at.x / WIDE)
	if low:
		_awake = maxf(_awake, 5.0 if quick > 0.02 else 0.1)
	if _awake <= 0.0: return
	_awake -= delta
	var steps := clampi(ceili(delta / 0.017), 1, 3)
	var d := minf(delta, 0.05) / steps
	var ran := _ring.z
	if _ring.z >= 0.0: _ring.z = _ring.z + 620.0 * delta if _ring.z < 620.0 else -1.0
	for j in range(-34, 35):                                        # 950 px to both sides. What is further off is forgotten
		var cell := here + j
		var i := posmod(int(cell), N)
		var x := (cell + 0.5) * WIDE
		var q := _lean[i * 2]; var s := _lean[i * 2 + 1]
		var vq := _speed[i * 2]; var vs := _speed[i * 2 + 1]
		if absi(j) > 31: q = 0.0; s = 0.0; vq = 0.0; vs = 0.0
		var push := 0.0
		var side := x - at.x
		if low and absf(side) < 78.0:                               # in front of her it bows the way she goes, and it parts before her
			push = (signf(side) * (0.55 - 0.25 * quick) + signf(velocity.x) * quick * 0.95) * (1.0 - absf(side) / 78.0)
			_high[i] = at.y
		if ran >= 0.0 and absf(side) < 640.0:
			var r := absf(x - _ring.x)
			if r >= ran - 14.0 and r < ran + 620.0 * delta + 14.0:
				var hit := _ring.y * 5.0 * exp(-ran / 170.0) * signf(x - _ring.x)
				vq += hit; vs += hit * 0.55
				_high[i] = _ring_y
		for k in steps:
			vq += ((push * 1.5 - q) * QUICK.x - vq * QUICK.y * (3.0 if push != 0.0 else 1.0)) * d
			q += vq * d
			vs += ((push * 1.2 - s) * SLOW.x - vs * SLOW.y * (2.0 if push != 0.0 else 1.0)) * d
			s += vs * d
		_lean[i * 2] = clampf(q, -1.8, 1.8); _lean[i * 2 + 1] = clampf(s, -1.8, 1.8)
		_speed[i * 2] = clampf(vq, -14.0, 14.0); _speed[i * 2 + 1] = clampf(vs, -8.0, 8.0)
		_image.set_pixel(i, 0, Color(_lean[i * 2], _lean[i * 2 + 1], _high[i]))
	_map.update(_image)
