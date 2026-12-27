class_name MahuaTree
## The great tree's state. Colour returns first, then leaves, then flowers.

static func show_life(tree: Node, life: float) -> void:
	_show(tree, ^"Wood", &"life", smoothstep(0.0, 0.5, life))
	_show(tree, ^"Crown", &"opacity", smoothstep(0.25, 0.7, life))
	_show(tree, ^"Leaves", &"opacity", smoothstep(0.3, 0.75, life))
	_show(tree, ^"Flowers", &"opacity", smoothstep(0.65, 1.0, life))
	for part: NodePath in [^"Crown", ^"Leaves", ^"Flowers"]: _show(tree, part, &"depthless", 0.40 + 0.45 * smoothstep(0.4, 1.0, life))      # in bloom it is the one bright thing in the forest
	_show(tree, ^"DryLeaves", &"opacity", 1.0 - smoothstep(0.2, 0.55, life))


static func _show(tree: Node, part: NodePath, key: StringName, value: float) -> void:
	((tree.get_node(part) as Sprite2D).material as ShaderMaterial).set_shader_parameter(key, value)
