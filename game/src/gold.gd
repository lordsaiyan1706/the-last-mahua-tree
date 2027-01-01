# No class_name on purpose: see bloom.gd.
extends Node2D
## What her hands can use has a golden edge: something to touch, a stone to push, a vine or a bamboo to hold on to. Quiet from afar, clear when she can reach it,
## gone once it is done. A level names what can be touched NOW in _things() (chapter.gd). Gold says "this can be used", never what it is for, and nothing that is
## hidden has it. Nothing round Baghdev has it either. docs/HINTS.md

const FAR := 0.55                        # how strong it is from afar,
const HAND := 0.75                       # for what is pushed or held, once she is near it
const SEEN := Vector2(1250, 800)         # from her
var world: Node2D
var marks := {}                          # what: {art, node, on, at}
var _things := {}
var _hands: Array[Node2D] = []           # stones, vines, bamboos
var _edge := ShaderMaterial.new()
var _pool := GradientTexture2D.new()
var _time := 0.0
var _shows := 0.0                        # seconds in which everything near that can be used says so: she has just reached for nothing


func _ready() -> void:
	_edge.shader = load("res://shaders/gold_edge.gdshader")
	_pool.gradient = Gradient.new()
	_pool.gradient.set_color(0, Color.WHITE)
	_pool.gradient.set_color(1, Color(1, 1, 1, 0))
	_pool.gradient.add_point(0.42, Color(1, 1, 1, 0.34))
	_pool.fill = GradientTexture2D.FILL_RADIAL
	_pool.fill_from = Vector2(0.5, 0.5)
	_pool.fill_to = Vector2(1.0, 0.5)
	_find(world)


func point() -> void: _shows = 1.6


func _find(under: Node) -> void:
	for c in under.get_children():
		if c is PushStone or c is Rope or c is Bend: _hands.append(c)
		else: _find(c)


## Where the word about this thing belongs: over it.
func over(what: StringName) -> Vector2:
	if not marks.has(what) or marks[what].at == Vector2.INF: return Vector2.INF
	var at: Vector2 = marks[what].at
	var she: Vector2 = world.traveller.position
	return Vector2(at.x, clampf(at.y, she.y - 400.0, she.y - 212.0)) if absf(at.x - she.x) < 340.0 else at          # near her, and never over her face


func _process(delta: float) -> void:
	_time += delta
	_shows = maxf(0.0, _shows - delta)
	var she: Traveller = world.traveller
	var goal := {}
	if not world.busy and not she.held:
		var reach: StringName = world._touchable()
		_things = world._things()
		assert(reach in [&"", &"wall"] or _things.has(reach), "%s can be touched and has no golden edge" % reach)          # the wall is a secret (chapter1.gd)
		for k: StringName in _things:
			var q: Array = _things[k]
			var at := _middle(q)
			if absf(at.x - she.position.x) > SEEN.x or absf(at.y - she.position.y) > SEEN.y: continue
			goal[k] = 1.0 if reach == k and she.interacting <= 0.0 else (0.0 if reach == k else FAR)
			if not marks.has(k): _mark(k, q[0])
		for n in _hands:
			if not is_instance_valid(n) or not n.is_visible_in_tree() or n is PushStone and (n as PushStone).stuck or n.has_method(&"heart"): continue
			if absf(n.global_position.x - she.position.x) > 900.0 or absf(n.global_position.y - she.position.y) > 700.0: continue
			if she.pushing or she.rope == n or she.bend == n: continue
			var k := StringName("hand:" + str(n.get_instance_id()))
			goal[k] = lerpf(HAND, FAR * 0.7, smoothstep(150.0, 620.0, absf(n.global_position.x - she.position.x)))
			if she.gripped == n: goal.erase(k); continue
			if not marks.has(k): _mark(k, _picture(n))
	if _shows > 0.0: for k: StringName in goal: goal[k] = lerpf(goal[k], 1.0, smoothstep(0.0, 0.8, _shows))
	for k: StringName in marks.keys():
		var m: Dictionary = marks[k]
		if m.art != null and not is_instance_valid(m.art): m.node.queue_free(); marks.erase(k); continue
		m.on = move_toward(m.on, goal.get(k, 0.0), delta * (2.4 if goal.has(k) else 3.4))
		if m.on <= 0.0 and not goal.has(k): m.node.queue_free(); marks.erase(k); continue
		if goal.has(k) and _things.has(k): m.at = _over(_things[k])
		_follow(m)


func _picture(n: Node2D) -> CanvasItem:
	if n is PushStone: for c in n.get_children(): if c is Sprite2D and c.name in [&"Picture", &"Art"]: return c
	if n is PushStone: for c in n.get_children(): if c is Sprite2D: return c
	return n.get(&"_line")


func _mark(k: StringName, art: CanvasItem) -> void:
	var n: Node2D
	if art is Sprite2D:
		n = Sprite2D.new()
		n.material = _edge
	elif art is Line2D:
		n = Line2D.new()
		(n as Line2D).joint_mode = Line2D.LINE_JOINT_ROUND
		(n as Line2D).begin_cap_mode = Line2D.LINE_CAP_ROUND
		(n as Line2D).end_cap_mode = Line2D.LINE_CAP_ROUND
		n.show_behind_parent = true
		var of := art as Line2D
		if of.texture != null and not of.has_meta(&"core"):                # its shape is in its picture (a bamboo): the edge follows that, not the strip it is drawn on
			(n as Line2D).texture = of.texture
			(n as Line2D).texture_mode = of.texture_mode
			var flat := Shader.new()
			flat.code = "shader_type canvas_item;\nvarying vec4 ink;\nvoid vertex() { ink = COLOR; }\nvoid fragment() { COLOR = vec4(ink.rgb, ink.a * smoothstep(0.3, 0.8, texture(TEXTURE, UV).a)); }"
			var paint := ShaderMaterial.new()
			paint.shader = flat
			n.material = paint
	else:
		n = Sprite2D.new()
		(n as Sprite2D).texture = _pool
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		n.material = add
	marks[k] = {art = art, node = n, on = 0.0, at = Vector2.INF}
	if art is Line2D: art.add_child(n)
	else: add_child(n)


func _follow(m: Dictionary) -> void:
	var breath: float = m.on * (0.90 + 0.10 * sin(_time * 1.7))
	if m.art is Sprite2D:
		var a: Sprite2D = m.art
		var s: Sprite2D = m.node
		s.visible = a.is_visible_in_tree()
		s.texture = a.texture
		s.hframes = a.hframes
		s.vframes = a.vframes
		s.frame = a.frame
		s.centered = a.centered
		s.offset = a.offset
		s.flip_h = a.flip_h
		s.global_transform = a.global_transform
		var cell := Vector2(1.0 / a.hframes, 1.0 / a.vframes)
		var from := Vector2(a.frame_coords) * cell
		s.set_instance_shader_parameter(&"part", Vector4(from.x, from.y, from.x + cell.x, from.y + cell.y))
		s.set_instance_shader_parameter(&"px", 1.0 / maxf(0.05, absf(a.global_scale.y)))
		s.set_instance_shader_parameter(&"on", breath)
	elif m.art is Line2D:
		var l: Line2D = m.node
		l.points = (m.art as Line2D).points
		var a: Line2D = m.art
		l.width = (float(a.get_meta(&"core")) if a.has_meta(&"core") else a.width * (1.0 if a.texture == null or a.has_meta(&"core") else 1.12)) + 6.0          # a root is thinner than its picture: round it are rootlets and leaves
		l.width_curve = a.width_curve
		l.default_color = Color(1.0, 0.66, 0.22, breath * (0.55 if a.has_meta(&"core") else 0.85))
	else:
		var s: Sprite2D = m.node
		s.global_position = m.at + Vector2(0, 190)
		s.scale = Vector2(330.0, 88.0) / 64.0
		s.modulate = Color(1.0, 0.66, 0.24, breath * 0.55)


## [picture, or null; the place, if there is no picture]
func _middle(q: Array) -> Vector2: return (q[0] as Sprite2D).global_transform * (q[0] as Sprite2D).get_rect().get_center() if q[0] is Sprite2D else q[1]


func _over(q: Array) -> Vector2:
	if not q[0] is Sprite2D: return q[1] + Vector2(0, -190)
	var r: Rect2 = (q[0] as Sprite2D).global_transform * (q[0] as Sprite2D).get_rect()
	return Vector2(r.get_center().x, r.position.y)
