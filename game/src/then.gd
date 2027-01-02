# No class_name on purpose: see bloom.gd.
extends StaticBody2D
## Something that is only there now, or was only there then. metadata/then: true if it belongs to the past.
## The part that is not there shows as a breath of itself, so that she can see what remembering would do.

var world: Node2D                        # has past: 0 now, 1 then
var _was := -1
var _art: Array[CanvasItem] = []


func _ready() -> void:
	for c in get_children(): if c is CanvasItem and not c is CollisionShape2D and not c is CollisionPolygon2D: _art.append(c)


## metadata/after: only once something has been done. metadata/until: only as long as it has not.
func _not_here() -> bool:
	if world == null: return false
	return has_meta(&"after") and not world.call(&"done", StringName(get_meta(&"after"))) or has_meta(&"until") and world.call(&"done", StringName(get_meta(&"until")))


## 0..1: how much of it is here.
func here() -> float:
	if _not_here(): return 0.0
	var p: float = world.get(&"past") if world != null else 0.0
	return p if get_meta(&"then", false) else 1.0 - p


func _physics_process(_delta: float) -> void:
	var solid := here() > 0.5
	if int(solid) != _was:
		_was = int(solid)
		for c in get_children(): if c is CollisionShape2D or c is CollisionPolygon2D: c.set_deferred(&"disabled", not solid)


func _process(_delta: float) -> void:
	var h := smoothstep(0.15, 0.85, here())
	var ghost := 0.10 + 0.035 * sin(Time.get_ticks_msec() * 0.0013 + position.x)
	if _not_here(): ghost = 0.0
	for a in _art: a.modulate.a = lerpf(ghost if get_meta(&"then", false) else ghost * 0.4, 1.0, h)


## Would she be inside it if it were solid?
func holds(at: Vector2) -> bool:
	if _not_here(): return false
	if collision_layer == 2: return false                      # only stones mind it
	for c in get_children():
		if c is CollisionShape2D and c.shape is RectangleShape2D and not c.one_way_collision:          # what she can jump up through cannot hold her
			var r := Rect2(global_position + c.position - c.shape.size * 0.5, c.shape.size).grow_individual(20, 0, 20, 0)
			if r.has_point(at) or r.has_point(at - Vector2(0, 90)) or r.has_point(at - Vector2(0, 185)): return true
	return false
