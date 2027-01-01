class_name ShfLeaves
extends MultiMeshInstance3D
## The crown of a tree, or a bush, of single leaves in the wind.
##   add_child(ShfLeaves.crown(1.4, 700))              a round crown: metres from the middle to the edge, leaves
##   add_child(ShfLeaves.tree(3.4, Color("e88fb0")))    trunk and crown, this high, in this colour
## One crown is one draw call. Far trees: fewer and bigger leaves.

static func crown(radius: float, leaves: int, lit: Color = Color("80c740"), leaf: float = 0.3, seeded: int = 3) -> ShfLeaves:
	var all := places(leaves, seeded)
	var out := ShfLeaves.new()
	out.multimesh = MultiMesh.new()
	out.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	out.multimesh.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	out.multimesh.mesh = quad
	out.multimesh.instance_count = leaves
	for i in leaves:
		var at := all[i].origin
		out.multimesh.set_instance_transform(i, Transform3D(all[i].basis.scaled_local(Vector3.ONE * leaf), at * radius))
		out.multimesh.set_instance_custom_data(i, Color(at.x, at.y, at.z))
	out.material_override = preload("leaves.tres").duplicate()
	(out.material_override as ShaderMaterial).set_shader_parameter("radius", radius)
	(out.material_override as ShaderMaterial).set_shader_parameter("lit", lit)
	(out.material_override as ShaderMaterial).set_shader_parameter("shade", Color.from_hsv(wrapf(lit.h + 0.07, 0.0, 1.0), minf(lit.s * 1.15, 1.0), lit.v * 0.3))
	return out


## Where the leaves sit in a crown of 1 m, how they are turned and how big they are against each other. A crown is a few balls grown together.
static func places(leaves: int, seeded: int) -> Array[Transform3D]:
	var dice := RandomNumberGenerator.new()
	dice.seed = seeded
	var balls: Array[Vector4] = [Vector4(0, 0, 0, 0.72)]
	for i in 7:
		var way := Vector3(dice.randfn(), dice.randfn() * 0.55 + 0.1, dice.randfn()).normalized() * 0.58
		balls.append(Vector4(way.x, way.y, way.z, dice.randf_range(0.32, 0.46)))
	var out: Array[Transform3D] = []
	for i in leaves:
		var ball := balls[i % balls.size()]
		var way := Vector3(dice.randfn(), dice.randfn(), dice.randfn()).normalized()
		var at := Vector3(ball.x, ball.y, ball.z) + way * ball.w * pow(dice.randf(), 0.25)
		var face := (way + Vector3(dice.randfn(), dice.randfn(), dice.randfn()) * 0.35).normalized()
		var turn := Basis.looking_at(-face, Vector3.UP if absf(face.y) < 0.9 else Vector3.RIGHT) * Basis(Vector3.BACK, dice.randf() * TAU)
		out.append(Transform3D(turn.scaled_local(Vector3.ONE * dice.randf_range(0.7, 1.2)), at))
	return out


static func tree(height: float, lit: Color = Color("80c740"), bark: Color = Color("5b4034"), seeded: int = 3) -> Node3D:
	var out := Node3D.new()
	var trunk := MeshInstance3D.new()
	var wood := CylinderMesh.new()
	wood.height = height * 0.65
	wood.bottom_radius = height * 0.05
	wood.top_radius = height * 0.025
	wood.radial_segments = 8
	trunk.mesh = wood
	trunk.position.y = wood.height * 0.5
	trunk.material_override = StandardMaterial3D.new()
	(trunk.material_override as StandardMaterial3D).albedo_color = bark
	out.add_child(trunk)
	var top := crown(height * 0.36, 1300, lit, height * 0.068, seeded)
	top.position.y = height * 0.66
	out.add_child(top)
	return out
