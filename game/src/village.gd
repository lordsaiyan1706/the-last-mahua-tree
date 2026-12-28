class_name Village
extends Node2D
## The painted village of the opening: people at their work, then the same lane when the Mahua has stopped.
## metadata on each figure: beat (frames per second) and pace (px per second along the lane).

var middle := 3500.0
var girl: TravellerPuppet
var _girl_speed := 0.0
var _girl_goal := 0.0
var _girl_way := 1.0
var _girl_reach := false
var _figures: Array[Sprite2D] = []
var _lamps: Array[Sprite2D] = []
var _time := 0.0


func _ready() -> void:
	for group: Node in [$Before, $After]:
		for f in group.get_children(): if f.has_meta(&"beat"): _figures.append(f)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for l: Sprite2D in $Lamps.get_children():
		var g := Sprite2D.new()
		g.texture = ($Motes as CPUParticles2D).texture
		g.material = add
		g.modulate = Color(1.0, 0.62, 0.26, 0.0)
		g.scale = Vector2(4.6, 3.8)
		g.position = Vector2(18, -28)
		l.add_child(g)
		l.modulate = Color(0.25, 0.2, 0.2)
		_lamps.append(l)
	_lamps.sort_custom(func(a: Sprite2D, b: Sprite2D) -> bool: return a.position.x > b.position.x)
	girl = TravellerPuppet.new()
	girl.position = Vector2(5120, 1012)
	girl.ground_height = func(_x: float) -> float: return global_position.y + 1012.0
	add_child(girl)
	move_child(girl, $Lamps.get_index())
	girl.light(Color(1.05, 0.98, 0.86), Color(1.0, 0.86, 0.56, 0.9), Color(0.6, 0.5, 0.4, 0.6), Vector2(0.5, -0.85))
	wave(1e6)
	night(0.0)


func wave(x: float) -> void: RenderingServer.global_shader_parameter_set(&"village_wave", global_position.x + x)
func night(v: float) -> void: RenderingServer.global_shader_parameter_set(&"village_night", v)


## The Mahua has stopped: other people, or the same ones changed.
func afterwards() -> void:
	$Before.hide()
	$After.show()
	$Fall.emitting = false
	$Fall.hide()


func nobody_waits() -> void: for f in $After.get_children(): if f.name.begins_with("Waiting"): f.hide()


func lamps(lit: bool) -> void: for l in _lamps: _lamp(l, 1.0 if lit else 0.0, 1.2)


## Puts out the lamps one after another, from the forest side. Leaves the last one.
func dim(seconds: float) -> void:
	for i in _lamps.size() - 1:
		_lamp(_lamps[i], 0.0, 0.5)
		Sound.play(&"rustle_2", 0.2, 0.6)
		await get_tree().create_timer(seconds / _lamps.size(), false, true).timeout


func _lamp(l: Sprite2D, power: float, seconds: float) -> void:
	var t := l.create_tween().set_parallel()
	t.tween_property(l, ^"modulate", Color(0.25, 0.2, 0.2).lerp(Color(1.5, 1.2, 0.9), power), seconds)
	t.tween_property(l.get_child(0), ^"modulate:a", 0.42 * power, seconds)


func walk(speed: float, way := 1.0) -> void:
	_girl_goal = speed
	_girl_way = way
	_girl_reach = false


func reach() -> void: _girl_reach = true


func wall(piece: NodePath, grown: float) -> void: (($Mural.get_node(piece) as Sprite2D).material as ShaderMaterial).set_shader_parameter(&"grown", grown)


func _physics_process(delta: float) -> void:
	_girl_speed = move_toward(_girl_speed, _girl_goal, 260.0 * delta)
	girl.position.x += _girl_speed * _girl_way * delta
	girl.advance(delta, Vector2(_girl_speed * _girl_way, 0.0), true, _girl_way, _girl_way if _girl_goal > 0.0 else 0.0, &"interact" if _girl_reach else &"")


func _process(delta: float) -> void:
	_time += delta
	for f in _figures:
		if not f.get_parent().visible: continue
		f.frame = int(_time * float(f.get_meta(&"beat")) + f.position.x * 0.013) % f.hframes
		f.position.x += float(f.get_meta(&"pace", 0.0)) * delta
	for i in _lamps.size(): var g := _lamps[i].get_child(0) as Sprite2D; g.scale = Vector2(4.6, 3.8) * (1.0 + 0.05 * sin(_time * 7.0 + i * 2.1) + 0.03 * sin(_time * 13.0 + i))


## Moves the planes for a camera at this place in the village's own coordinates.
func look(at: Vector2) -> void:
	for l in get_children(): if l.has_meta(&"depth"): (l as Node2D).position = Vector2((at.x - middle) * float(l.get_meta(&"depth")), (at.y - 1080.0) * float(l.get_meta(&"depth")) * 0.55)
