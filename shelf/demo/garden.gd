extends Node3D
## A day outside with grass (it bends under the knight), leaves, water_3d, flag, outline_3d around the knight and a force_field around the rogue that
## is hit now and then. Picture: garden.png.

const SHELF: String = "res://art/shelf/"

var knight: ShfBody
var field: MeshInstance3D
var way: float = 0.0


func _ready() -> void:
	_light()
	_land()
	knight = _body("knight/Knight.glb", ["1H_Sword", "Round_Shield"])
	var line: Material = load(SHELF + "outline_3d/outline_3d.tres")
	knight.dress(func(own: Material, _part: String) -> void: own.next_pass = line)
	knight.play("Walking_A", 0)
	var grass := ShfGrass.field(Rect2(-11, -9, 22, 13), 20000, func(at: Vector2) -> float: return height(at) if at.y < shore(at.x) - 0.7 else NAN, 0.36)
	grass.walkers = [knight] as Array[Node3D]
	add_child(grass)
	_field()


## Where the land ends, and how high it is: hills behind, a beach that goes down into the lake.
func shore(x: float) -> float:
	return 1.7 + sin(x * 0.45 + 0.6) * 0.8


func height(at: Vector2) -> float:
	var hill := maxf(-2.5 - at.y, 0.0)
	return hill * hill * 0.008 * (1.4 + sin(at.x * 0.31) + 0.5 * sin(at.x * 0.13 + 2.0)) - minf(maxf(at.y - shore(at.x) + 0.4, 0.0) * 0.3, 2.4)


func _process(delta: float) -> void:
	way += delta * 0.4
	var next := Vector2(cos(3.6 - way) * 2.2 - 1.9, sin(3.6 - way) * 1.1 - 0.4)
	var there := Vector3(next.x, height(next), next.y)
	if there.distance_to(knight.position) < 1.0:
		knight.rotation.y = atan2(knight.position.x - there.x, knight.position.z - there.z)
	knight.position = there
	var last: Vector4 = (field.material_override as ShaderMaterial).get_shader_parameter("hit")
	last.w += delta
	if last.w > 2.0:
		var from := Vector3(randf_range(-1, 1), randf_range(0, 1), 1).normalized() * 1.45
		last = Vector4(from.x, from.y, from.z, 0.0)
	(field.material_override as ShaderMaterial).set_shader_parameter("hit", last)


func _body(file: String, things: Array) -> ShfBody:
	var body := ShfBody.make(load(SHELF + file))
	body.hold(things)
	add_child(body)
	return body


func _field() -> void:
	var rogue := _body("rogue/Rogue_Hooded.glb", ["Knife", "Knife_Offhand"])
	rogue.position = Vector3(2.7, 0, -0.1)
	rogue.rotation_degrees.y = 200
	rogue.play("Idle_Combat", 0)
	field = _mesh(SphereMesh.new(), load(SHELF + "force_field/force_field.tres").duplicate(), Vector3(2.7, 0.9, -0.1))
	(field.mesh as SphereMesh).radius = 1.45
	(field.mesh as SphereMesh).height = 2.9
	(field.material_override as ShaderMaterial).set_shader_parameter("hit", Vector4(-0.6, 0.6, 1.15, 0.05))


func _mesh(mesh: Mesh, look: Material, at: Vector3) -> MeshInstance3D:
	var out := MeshInstance3D.new()
	out.mesh = mesh
	out.material_override = look
	out.position = at
	add_child(out)
	return out


func _box(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = color
	skin.roughness = 1.0
	var box := BoxMesh.new()
	box.size = size
	return _mesh(box, skin, at)


func _land() -> void:
	var land := SurfaceTool.new()
	land.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in 60:
		for x in 80:
			for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var at := Vector2(x - 40, z * 0.6 - 25) + corner * Vector2(1, 0.6)
				land.set_color(Color("42662c").lerp(Color("d2b27a"), smoothstep(-0.6, -0.1, at.y - shore(at.x))))
				land.add_vertex(Vector3(at.x, height(at), at.y))
	land.index()
	land.generate_normals()
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = true
	skin.vertex_color_is_srgb = true
	skin.roughness = 1.0
	_mesh(land.commit(), skin, Vector3.ZERO)
	var plane := PlaneMesh.new()
	plane.size = Vector2(70, 24)
	plane.subdivide_width = 160
	plane.subdivide_depth = 60
	_mesh(plane, load(SHELF + "water_3d/water_3d.tres"), Vector3(0, -0.42, 13))
	for tree: Array in [[Vector3(-6.4, 0, -3.5), 4.4, "80c740"], [Vector3(6.2, 0, -3.8), 4.8, "80c740"], [Vector3(-2.2, 0, -6.4), 3.6, "f0a0bc"], [Vector3(2.4, 0, -8.5), 5.2, "a8c83c"], [Vector3(-10.5, 0, -7), 5.0, "5fae4a"], [Vector3(10.5, 0, -7.5), 5.2, "e8a23c"]]:
		var one := ShfLeaves.tree(tree[1], Color(tree[2] as String), Color("5b4034"), int(tree[1] * 10))
		one.position = tree[0] + Vector3.UP * height(Vector2(tree[0].x, tree[0].z))
		add_child(one)
	var stone: Node3D = load(SHELF + "dungeon/pillar.glb").instantiate()
	stone.position = Vector3(0.6, 0, -3.4)
	stone.scale = Vector3(0.8, 0.5, 0.8)
	add_child(stone)
	_box(Vector3(0.09, 3.4, 0.09), Vector3(0.6, 3.2, -3.4), Color("5a4030"))
	var cloth := QuadMesh.new()
	cloth.size = Vector2(2.4, 1.5)
	cloth.subdivide_width = 24
	cloth.subdivide_depth = 12
	_mesh(cloth, load(SHELF + "flag/flag.tres"), Vector3(1.7, 4.1, -2.9)).rotation_degrees.y = -25


func _light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -40, 0)
	sun.light_color = Color("fff0d0")
	sun.light_energy = 0.72
	sun.shadow_enabled = true
	add_child(sun)
	var air := Environment.new()
	air.background_mode = Environment.BG_SKY
	air.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("3f7fc4")
	sky.sky_horizon_color = Color("cfe4ea")
	sky.ground_horizon_color = Color("cfe4ea")
	sky.ground_bottom_color = Color("7f9bb0")
	air.sky.sky_material = sky
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("a8c4e8")
	air.ambient_light_energy = 0.38
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world := WorldEnvironment.new()
	world.environment = air
	add_child(world)
	var eye := Camera3D.new()
	eye.fov = 38
	add_child(eye)
	eye.look_at_from_position(Vector3(0.6, 4.2, 12.0), Vector3(0.1, 0.95, 0))
