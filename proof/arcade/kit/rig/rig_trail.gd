class_name RigTrail
extends MeshInstance3D
## A ribbon that follows a fist, a foot or a blade for some steps and fades. Add it next to the body, not under it.
##   var t := RigTrail.make(body, "foot_r"); world.add_child(t)      t.lit = body.phase == "active"      t.step() once per step, after pose()

const FINE: int = 3                  ## curve points per step

var body: RigBody3
var joint_name: String
var steps: int = 9                   ## how long the ribbon stays
var width: float = 0.13              ## metres, for a hand or foot; a blade uses its own length
var color := Color(0.7, 0.9, 1.0, 0.75)
var lit: bool = false                ## true = new pieces are drawn
var _outer := PackedVector3Array()
var _inner := PackedVector3Array()
var _on := PackedByteArray()
var _mesh := ImmediateMesh.new()


static func make(a_body: RigBody3, a_joint: String, a_color: Color = Color(0.7, 0.9, 1.0, 0.75), a_width: float = 0.13) -> RigTrail:
	var t := RigTrail.new()
	t.body = a_body
	t.joint_name = a_joint
	t.color = a_color
	t.width = a_width
	t.mesh = t._mesh
	t.top_level = true
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	t.material_override = m
	return t


## Where the ribbon starts on the limb: back along the forearm or shin, or the hand of a blade.
func _root(tip: Vector3) -> Vector3:
	if joint_name == "tip":
		return body.joint("hand_r").lerp(tip, 0.35)
	var from: Vector3 = body.joint("elbow" + joint_name.right(2)) if joint_name.begins_with("hand") else body.joint("knee" + joint_name.right(2))
	return tip + (from - tip).normalized() * width


## Remembers the joint and draws the ribbon again. Call once per step.
func step() -> void:
	var tip: Vector3 = body.joint(joint_name)
	_outer.insert(0, tip)
	_inner.insert(0, _root(tip))
	_on.insert(0, 1 if lit else 0)
	if _outer.size() > steps:
		_outer.resize(steps)
		_inner.resize(steps)
		_on.resize(steps)
	_draw()


func clear() -> void:
	_outer.clear()
	_inner.clear()
	_on.clear()
	_mesh.clear_surfaces()


## Number of lit pieces, for tests and effects.
func pieces() -> int:
	var n: int = 0
	for i in _outer.size() - 1:
		n += 1 if _on[i] == 1 and _on[i + 1] == 1 else 0
	return n


func _draw() -> void:
	_mesh.clear_surfaces()
	if pieces() == 0:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = _outer.size()
	for i in n - 1:
		if _on[i] == 0 or _on[i + 1] == 0:
			continue
		for f in FINE:
			var a: float = float(f) / FINE
			var b: float = float(f + 1) / FINE
			var o0: Vector3 = _curve(_outer, i, a)
			var o1: Vector3 = _curve(_outer, i, b)
			var i0: Vector3 = _curve(_inner, i, a)
			var i1: Vector3 = _curve(_inner, i, b)
			var c0: Color = _fade((i + a) / (n - 1))
			var c1: Color = _fade((i + b) / (n - 1))
			for v: Array in [[o0, c0], [i0, Color(c0, 0.0)], [o1, c1], [o1, c1], [i0, Color(c0, 0.0)], [i1, Color(c1, 0.0)]]:
				_mesh.surface_set_color(v[1])
				_mesh.surface_add_vertex(v[0])
	_mesh.surface_end()


func _fade(age: float) -> Color:
	return Color(color, color.a * (1.0 - age) * (1.0 - age))


static func _curve(p: PackedVector3Array, i: int, t: float) -> Vector3:
	return p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], t)
