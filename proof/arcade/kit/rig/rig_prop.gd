class_name RigProp
extends MeshInstance3D
## Things for the right hand, made by code: a sword and a blaster. `tip` is the far end, for trails and shots.

var tip := Vector3.ZERO


## The thing's -Z runs out of the fist on the thumb side; +Y is the back of the hand's far edge.
static func make(kind: String, color: Color, scale_by: float) -> RigProp:
	var p := RigProp.new()
	var m := RigMesh.new()
	if kind == "sword":
		var steel: Color = color
		m.box(Vector3(0, 0, 0.02), Vector3(0.012, 0.017, 0.115), Color(0.16, 0.12, 0.14), 0)
		m.box(Vector3(0, 0, 0.142), Vector3(0.016, 0.021, 0.014), Color(0.75, 0.60, 0.28), 0)
		m.box(Vector3(0, 0, -0.105), Vector3(0.020, 0.062, 0.012), Color(0.75, 0.60, 0.28), 0)
		var rings: Array[RigMesh.Ring] = []
		for r: Array in [[-0.115, 0.026], [-0.30, 0.025], [-0.55, 0.024], [-0.78, 0.022], [-0.88, 0.016], [-0.96, 0.002]]:
			var x: float = r[0]
			var ring: RigMesh.Ring = RigMesh.ring(Vector3(0, 0.03 * pow(absf(x), 2.0), x), 0.005, r[1], r[1], steel, 1.4)
			ring.side = Vector3.RIGHT
			ring.front = Vector3.UP
			rings.append(ring)
		m.tube(rings, 8, true, true)
		p.tip = Vector3(0, 0.03, -0.96)
	else:
		m.box(Vector3(0, -0.005, 0.0), Vector3(0.016, 0.022, 0.05), Color(0.12, 0.13, 0.15), 0)
		m.box(Vector3(0, 0.055, -0.06), Vector3(0.022, 0.032, 0.16), color.darkened(0.35), 0, Basis.IDENTITY, 0.8)
		m.box(Vector3(0, 0.060, -0.23), Vector3(0.012, 0.014, 0.06), Color(0.12, 0.13, 0.15), 0)
		m.box(Vector3(0, 0.092, -0.05), Vector3(0.007, 0.010, 0.05), Color(0.25, 0.85, 1.0), 0, Basis.IDENTITY, 1.0, 1.0)
		p.tip = Vector3(0, 0.06, -0.30)
	m.bones.clear()
	m.weights.clear()
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = m.verts
	a[Mesh.ARRAY_NORMAL] = m.normals()
	a[Mesh.ARRAY_COLOR] = m.colors
	a[Mesh.ARRAY_TEX_UV] = m.uv
	a[Mesh.ARRAY_INDEX] = m.index
	var mesh_out := ArrayMesh.new()
	mesh_out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	p.mesh = mesh_out
	var mat := ShaderMaterial.new()
	mat.shader = RigBody3.SHADER
	mat.set_shader_parameter("shine", 1.0)
	p.material_override = mat
	p.transform = grip(kind, scale_by)
	return p


## How a thing lies in the fist: through the hollow of the hand, thumb side first (sword), or along the fingers (blaster).
static func grip(kind: String, scale_by: float) -> Transform3D:
	var d: Vector3 = RigBones.arm_dir(1.0)
	var palm := Vector3(-cos(deg_to_rad(RigBones.ARM_REST_DEG)), -sin(deg_to_rad(RigBones.ARM_REST_DEG)), 0)
	var at: Vector3 = (d * 0.088 + palm * 0.030) * scale_by
	if kind == "sword":
		return Transform3D(Basis(palm, d, Vector3.BACK).orthonormalized(), at)
	return Transform3D(Basis(-palm, Vector3.FORWARD, -d).orthonormalized(), at)
