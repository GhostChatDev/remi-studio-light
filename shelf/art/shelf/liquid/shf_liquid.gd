class_name ShfLiquid
extends Node3D
## A bottle with a liquid that lags behind, swings and comes to rest when the bottle is moved, turned or shaken.
##   var potion := ShfLiquid.bottle(Color("d81e3a"), 0.6)      0.6 full, about 0.3 m high, its foot at 0
##   add_child(potion)                                         now move it, turn it, throw it
## A bottle of your own: give its inner mesh liquid.tres and hand it over: ShfLiquid.new().fill(mesh_instance)

const SHAPE: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.06, 0.002), Vector2(0.095, 0.03), Vector2(0.105, 0.075), Vector2(0.09, 0.12), Vector2(0.05, 0.155), Vector2(0.032, 0.18), Vector2(0.032, 0.235), Vector2(0.044, 0.245), Vector2(0.044, 0.262), Vector2(0.03, 0.262)]
const SPRING: float = 70.0           ## how fast it swings
const CALM: float = 2.6              ## how soon it rests

var inside: MeshInstance3D
var tilt: Vector2 = Vector2.ZERO
var _speed: Vector2 = Vector2.ZERO
var _was: Vector3 = Vector3.INF
var _went: Vector3 = Vector3.ZERO


static func bottle(color: Color, full: float = 0.6, shape: Array[Vector2] = SHAPE) -> ShfLiquid:
	var out := ShfLiquid.new()
	var wet: Array[Vector2] = []
	for p in shape:
		if p.y < shape[-1].y * 0.92:
			wet.append(Vector2(maxf(p.x - 0.006, 0.0), p.y + 0.005))
	wet.append(Vector2(0.0, wet[-1].y))
	var middle := (wet[0].y + wet[-1].y) * 0.5
	var half := wet[-1].y - middle
	for i in wet.size():
		wet[i].y -= middle
	var drink := MeshInstance3D.new()
	drink.mesh = lathe(wet)
	drink.position.y = middle
	var look: ShaderMaterial = preload("liquid.tres").duplicate()
	look.set_shader_parameter("color", color)
	look.set_shader_parameter("surface", color.lightened(0.45))
	look.set_shader_parameter("level", lerpf(-half, half * 0.75, full))
	drink.material_override = look
	out.add_child(drink)
	out.fill(drink)
	var glass := MeshInstance3D.new()
	glass.mesh = lathe(shape)
	glass.material_override = preload("glass.tres")
	out.add_child(glass)
	var cork := MeshInstance3D.new()
	cork.mesh = lathe([Vector2(0.0, 0.225), Vector2(0.028, 0.225), Vector2(0.032, 0.285), Vector2(0.0, 0.288)])
	cork.material_override = StandardMaterial3D.new()
	(cork.material_override as StandardMaterial3D).albedo_color = Color("a9713f")
	out.add_child(cork)
	return out


## The mesh whose material has the shader liquid.gdshader.
func fill(mesh: MeshInstance3D) -> ShfLiquid:
	inside = mesh
	return self


func _physics_process(delta: float) -> void:
	var here := inside.global_transform * Vector3.ZERO
	if _was == Vector3.INF or here.distance_to(_was) > 2.0:      # new, or put to another place
		_was = here
		_went = Vector3.ZERO
	var goes := (here - _was) / delta
	push(goes - _went)
	_was = here
	_went = goes
	_speed += (-tilt * SPRING - _speed * CALM) * delta
	tilt = (tilt + _speed * delta).limit_length(0.9)
	(inside.material_override as ShaderMaterial).set_shader_parameter("tilt", tilt)


## A jolt, in metres a second: the liquid climbs up on the side from which the bottle leaves.
func push(change: Vector3) -> void:
	_speed -= Vector2(change.x, change.z) * 1.6


## A body turned on the potter's wheel from a line of points (distance from the middle, height), bottom first.
static func lathe(points: Array[Vector2], sides: int = 20) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	for i in points.size() - 1:
		for s in sides:
			var at: Array[Vector3] = []
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var p := points[i + corner.y]
				var turn := TAU * ((s + corner.x) % sides) / sides      # the last corner IS the first one: else a seam shows in the light
				at.append(Vector3(sin(turn) * p.x, p.y, cos(turn) * p.x) + Vector3.ZERO)      # + 0 makes 0 of -0, which index() would keep apart
			for k: int in [0, 2, 1, 0, 3, 2]:
				tool.add_vertex(at[k])
	tool.index()
	tool.generate_normals()
	return tool.commit()
