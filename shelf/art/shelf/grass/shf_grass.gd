class_name ShfGrass
extends MultiMeshInstance3D
## A field of grass in the wind that bends where somebody walks.
##   var grass := ShfGrass.field(Rect2(-8, -8, 16, 16), 9000)      a piece of the ground, x and z, and how many blades
##   add_child(grass)
##   grass.walkers = [hero]                                        up to four Node3D
## On hills: ShfGrass.field(rect, 9000, func(at: Vector2) -> float: return height_there), NAN where nothing grows. One field is one draw call; phones: about 5000 blades in sight.

var walkers: Array[Node3D] = []
var reach: float = 0.75              ## metres that a walker treads down


static func field(ground: Rect2, blades: int, height: Callable = Callable(), tall: float = 0.45, seeded: int = 7) -> ShfGrass:
	var all := places(ground, blades, height, tall, seeded)
	var out := ShfGrass.new()
	out.multimesh = MultiMesh.new()
	out.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	out.multimesh.mesh = _blade()
	out.multimesh.instance_count = all.size()
	for i in all.size():
		out.multimesh.set_instance_transform(i, all[i])
	out.material_override = preload("grass.tres").duplicate()
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out


## Where the blades stand, how high they are and how they are turned.
static func places(ground: Rect2, blades: int, height: Callable, tall: float, seeded: int) -> Array[Transform3D]:
	var dice := RandomNumberGenerator.new()
	dice.seed = seeded
	var out: Array[Transform3D] = []
	for i in blades:
		var at := Vector2(dice.randf_range(ground.position.x, ground.end.x), dice.randf_range(ground.position.y, ground.end.y))
		var y: float = height.call(at) if height.is_valid() else 0.0
		if is_nan(y):
			continue
		var size := tall * dice.randf_range(0.6, 1.25)
		out.append(Transform3D(Basis(Vector3.UP, dice.randf() * TAU).scaled_local(Vector3(tall * dice.randf_range(0.8, 1.3), size, tall)), Vector3(at.x, y, at.y)))
	return out


## Seven corners, 1 m high: broad below, bent a little, with a tip.
static func _blade() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for row: Vector3 in [Vector3(0.075, 0.0, 0.0), Vector3(0.065, 0.4, 0.03), Vector3(0.042, 0.75, 0.1), Vector3(0.0, 1.0, 0.2)]:
		for side: float in ([-1.0, 1.0] if row.x > 0.0 else [0.0]):
			tool.set_normal(Vector3.BACK)
			tool.set_uv(Vector2(side * 0.5 + 0.5, 1.0 - row.y))
			tool.add_vertex(Vector3(row.x * side, row.y, row.z))
	return tool.commit()


func _process(_delta: float) -> void:
	var there := PackedVector4Array()
	for i in 4:
		var here := i < walkers.size() and is_instance_valid(walkers[i])
		var at := walkers[i].global_position if here else Vector3.ZERO
		there.append(Vector4(at.x, at.y, at.z, reach if here else 0.0))
	(material_override as ShaderMaterial).set_shader_parameter("walkers", there)
