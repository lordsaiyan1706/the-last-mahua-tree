# No class_name on purpose: see bloom.gd.
extends RefCounted
## What every plant is made of: how heavy, how stiff, where it is held (0.75). A level's plants learn it once, when it opens, by what they are called.
## From then on the graphics card does all of it: each is a weight on a spring, or a pendulum (shaders/depth.gdshader).
##   own    how fast it swings by itself (radians a second), how soon it comes to rest (0..1), how far a full gust bends its free end (px), how much of it does not move
##   more   how late it notices, how much later its free end does (seconds), how its leaves tremble (px), and where in its swing it is
##   form   how unlike its blades are, how it twists, how round it is (bark), and whether it hangs

## Names begin with: swing, rest, bend, held, late, tip, tremble, unlike
const KINDS := {
	"tuft": [7.2, 0.24, 24.0, 0.04, 0.00, 0.05, 2.0, 0.55],
	"ground": [4.6, 0.16, 9.0, 0.05, 0.05, 0.08, 0.0, 0.0],             # ground_flower: a stalk with a head on it
	"field": [5.6, 0.22, 20.0, 0.10, 0.00, 0.06, 2.0, 0.50],
	"reed": [4.3, 0.15, 40.0, 0.05, 0.06, 0.12, 1.5, 0.50],
	"fern": [3.7, 0.19, 21.0, 0.08, 0.12, 0.16, 2.4, 0.25],
	"leafy": [3.4, 0.24, 6.0, 0.15, 0.12, 0.14, 0.8, 0.10],
	"bush": [2.9, 0.22, 13.0, 0.15, 0.22, 0.16, 3.4, 0.25],
	"sapling": [2.7, 0.15, 25.0, 0.05, 0.16, 0.20, 3.4, 0.15],
	"seedling": [3.4, 0.18, 8.0, 0.05, 0.12, 0.14, 1.2, 0.10],
	"mushrooms": [6.0, 0.30, 1.6, 0.30, 0.10, 0.05, 0.0, 0.0],
	"clump": [1.5, 0.11, 30.0, 0.05, 0.28, 0.30, 2.6, 0.30],          # bamboo: the culm is a fishing rod
	"canes": [1.5, 0.11, 24.0, 0.0, 0.28, 0.30, 2.0, 0.20],
	"canopy": [1.5, 0.26, 10.0, -1.2, 0.42, 0.20, 5.2, 0.30],         # below 0: even where it is held it gives a little
	"crown": [2.0, 0.20, 14.0, -0.3, 0.34, 0.20, 5.0, 0.35],
	"tree": [1.15, 0.24, 11.0, 0.42, 0.50, 0.25, 4.0, 0.20],          # the trunk does not move. Its crown does, late
	"bent": [1.3, 0.22, 7.0, 0.35, 0.40, 0.25, 2.4, 0.20],
	"mahua_": [1.05, 0.24, 10.0, 0.20, 0.50, 0.25, 4.2, 0.15],        # crown, leaves and flowers are one tree: they must go together
	"bough": [1.7, 0.18, 12.0, 0.0, 0.34, 0.20, 3.4, 0.20],
	"twigs": [2.2, 0.16, 15.0, 0.0, 0.26, 0.20, 2.0, 0.20],
	"dry": [4.2, 0.18, 18.0, 0.05, 0.06, 0.12, 2.0, 0.45],
	"lens": [3.0, 0.20, 22.0, 0.0, 0.14, 0.16, 2.0, 0.30],
	"slope": [2.0, 0.30, 4.0, 0.55, 0.30, 0.10, 1.6, 0.30],
	"knoll": [2.0, 0.30, 5.0, 0.55, 0.20, 0.10, 2.0, 0.30],
	"lantern": [2.6, 0.12, 3.0, 0.20, 0.10, 0.10, 0.0, 0.0]}
## What hangs: a pendulum, and its length says how fast. bend as a part of its length, rest, tip, tremble, twist, held
const HANGS := {
	"hang": [0.085, 0.065, 0.26, 1.6, 0.0, 0.0],
	"strands": [0.055, 0.055, 0.30, 1.2, 0.0, 0.0],
	"roots": [0.035, 0.050, 0.34, 0.8, 0.0, 0.0],
	"vine": [0.020, 0.090, 0.30, 1.6, 0.06, 0.0],                     # she climbs it: it may not leave her hands
	"seed_lamp": [0.045, 0.060, 0.14, 0.0, 0.10, 0.0],
	"platform": [0.060, 0.080, 0.16, 1.0, 0.0, 0.44],                 # only the moss under it
	"fallen_log": [0.055, 0.080, 0.16, 1.0, 0.0, 0.50]}
## Bark is round: how much
const ROUND := {"trunk": 1.0, "pillar": 0.35, "inner": 0.0}


static func _kind(of: Dictionary, n: String) -> Variant:
	if n.begins_with("ground") and not n.begins_with("ground_flower"): return null          # the earth itself
	for k: String in of: if n.begins_with(k): return of[k]
	return null


## Everything under this node that wears the paint of the forest.
## How much further each goes where a level has the weight of 0.82 (world.gd: weighty). A vine she climbs must stay in her hands.
const WEIGHTY := {"tuft": 1.75, "ground": 1.8, "field": 1.6, "reed": 1.45, "fern": 2.2, "leafy": 2.6, "bush": 2.5, "sapling": 1.8, "seedling": 1.8, "clump": 1.5, "canes": 1.4, "tree": 2.0, "bent": 1.8, "dry": 1.5, "lens": 1.3, "mushrooms": 1.8, "canopy": 3.0, "crown": 2.6, "mahua_": 2.8, "bough": 1.9, "twigs": 1.8,
	"hang": 1.6, "strands": 1.7, "roots": 1.7, "platform": 1.7, "fallen_log": 1.5}
const TRUNK := Vector4(1.35, 0.25, 58.0, 0.02)          # a trunk sways from its roots, slowly, and with its crown (canopy: the same lateness)
const OLD_TRUNK := 1.9                                   # wider than this by its scale it is a giant: it gives less


static func teach(node: Node, weighty := false) -> int:
	var count := 0
	for s: Node in node.find_children("*", "Sprite2D", true, false): count += int(_teach(s as Sprite2D, weighty and not (node.has_method(&"untouched") and node.call(&"untouched", s.global_position.x))))
	return count


static func _teach(s: Sprite2D, weighty := false) -> bool:
	var m := s.material as ShaderMaterial
	if m == null or m.shader == null or s.texture == null or not m.shader.resource_path.ends_with("depth.gdshader"): return false
	var n := s.texture.resource_path.get_file()
	var big := absf(s.scale.x)
	var flip := -1.0 if (s.scale.x < 0.0) != s.flip_h else 1.0
	var upside := s.scale.y < 0.0 or s.flip_v or absf(s.rotation) > 2.0
	var off := fposmod(s.position.x * 0.0137 + s.position.y * 0.0071 + s.get_index() * 0.83, TAU)
	if n.begins_with("mahua_"): off = 1.0
	var far := 0.16 if n.contains("_far") or n.contains("_mid") else 0.0                     # the forest behind is larger than it looks
	var plain: bool = Graphics.now.air == 0                                                     # the lowest quality: it bends, and that is all
	var heavy: float = 1.0 if n.begins_with("ground_") and not n.begins_with("ground_flower") else (2.0 if n.begins_with("trunk") else (3.0 if n.begins_with("platform") or n.begins_with("fallen_log") or n.begins_with("limb") else (4.0 if ["bank", "root_arch", "stump", "bent", "tree", "bough", "perch", "hollow", "inner", "snag", "knot", "wellroot", "mouth", "pipe"].any(func(k: String) -> bool: return n.begins_with(k)) else (5.0 if n.begins_with("canopy") or n.begins_with("crown") or n.begins_with("bush") else 0.0))))
	if heavy > 0.0: s.set_instance_shader_parameter(&"mass", heavy)
	var h: Variant = _kind(HANGS, n)
	var round_: Variant = _kind(ROUND, n)
	var more_: float = (_kind(WEIGHTY, n) if _kind(WEIGHTY, n) != null else 1.0) if weighty else 1.0
	if h != null and not upside:
		var long := maxf(60.0, s.texture.get_height() * absf(s.scale.y) * (1.0 - h[5]))
		var swing := clampf(sqrt(1500.0 / (long * 0.8)), 1.1, 4.5)
		s.set_instance_shader_parameter(&"own", Vector4(swing, h[1], h[0] * long / big * flip * more_, h[5]))
		s.set_instance_shader_parameter(&"more", Vector4(0.10, h[2], h[3] / big, off))
		s.set_instance_shader_parameter(&"form", Vector4(0.30, h[4], 0.0, 2.0 if weighty and far == 0.0 and not n.begins_with("vine") else 1.0))
		return true
	var k: Variant = _kind(KINDS, n)
	if k != null:
		var hangs := float(m.get_shader_parameter(&"anchor") if m.get_shader_parameter(&"anchor") != null else 1.0) < 0.5
		s.set_instance_shader_parameter(&"own", Vector4(k[0], k[1], k[2] / big * flip * more_, k[3]))
		s.set_instance_shader_parameter(&"more", Vector4(k[4] + far, k[5], 0.0 if plain else k[6] / big, off))
		s.set_instance_shader_parameter(&"form", Vector4(0.0 if far > 0.0 or plain else k[7], 0.0, 0.0, 1.0 if hangs else 0.0))
		return true
	if round_ != null and round_ > 0.0:
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS          # its softened copies are what makes it round
		var sways := weighty and not plain and n.begins_with("trunk")
		s.set_instance_shader_parameter(&"own", Vector4(TRUNK.x, TRUNK.y, TRUNK.z * clampf(OLD_TRUNK / maxf(big, 0.4), 0.7, 1.3) / big * flip, TRUNK.w) if sways else Vector4(0.0, 1.0, 0.0, 0.0))
		s.set_instance_shader_parameter(&"more", Vector4(0.44 + far, 0.22, 0.0, off) if sways else Vector4(0.0, 0.0, 0.0, off))
		s.set_instance_shader_parameter(&"form", Vector4(0.0, 0.0, round_ * flip, 0.0))
		return true
	return false
