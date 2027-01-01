extends Node3D
## Three bodies of the shelf as they came, and in front of each the same body made one's own: other proportions, other colours in the palette
## picture, a comic line, another weapon, a light from behind. Nobody would take them for a free pack. Picture: own.png.

const SHELF: String = "res://art/shelf/"

var line: ShaderMaterial = preload("res://art/shelf/outline_3d/outline_3d.tres").duplicate()


func _ready() -> void:
	line.set_shader_parameter("color", Color("0d0a18"))
	line.set_shader_parameter("width", 2.2)
	_air()
	for i in 3:
		var file: String = ["knight/Knight.glb", "rogue/Rogue_Hooded.glb", "skeleton_warrior/Skeleton_Warrior.glb"][i]
		var plain := _body(file, Vector3(i * 3.6 - 4.7, 0, -1.6))
		plain.hold(["1H_Sword", "Round_Shield"] if i == 0 else [])
		plain.play("Idle", 0)

	var duke := _body("knight/Knight.glb", Vector3(-3.1, 0, 0.6))
	duke.shape({"head": 0.6, "legs": 2.1, "arms": 1.45, "torso": 1.25, "wide": 1.1, "hands": 0.8})
	duke.paint(ShfBody.recolored(load(SHELF + "knight/knight_texture.png"), {Vector2i(3, 0): Color("33304a"), Vector2i(7, 0): Color("d8a63c"), Vector2i(0, 1): Color("8a1f4a"),
		Vector2i(6, 0): Color("4a2a3a"), Vector2i(7, 1): Color("1e1b2e"), Vector2i(2, 1): Color("d8a63c")}))
	duke.hold([])
	duke.give(preload("res://art/shelf/weapons/sword_2handed.glb")).scale = Vector3.ONE * 0.9
	duke.play("2H_Melee_Idle", 0)
	_line(duke)

	var ranger := _body("rogue/Rogue_Hooded.glb", Vector3(0.45, 0, 0.6))
	ranger.shape({"head": 0.62, "legs": 2.25, "arms": 1.5, "torso": 1.2, "wide": 0.92, "hands": 0.7})
	ranger.paint(ShfBody.recolored(load(SHELF + "rogue/rogue_texture.png"), {Vector2i(1, 1): Color("e9e2d0"), Vector2i(0, 1): Color("2f6f8f"), Vector2i(3, 2): Color("27445c"),
		Vector2i(5, 2): Color("e9e2d0"), Vector2i(3, 0): Color("e0b84a"), Vector2i(1, 0): Color("30283a")}))
	ranger.hold(["2H_Crossbow"])
	ranger.play("2H_Ranged_Aiming", 0)
	_line(ranger)

	var jade := _body("skeleton_warrior/Skeleton_Warrior.glb", Vector3(3.75, 0, 0.6))
	jade.shape({"head": 0.8, "legs": 1.7, "arms": 1.9, "torso": 1.35, "wide": 1.35, "hands": 1.25})
	jade.paint(ShfBody.recolored(load(SHELF + "skeleton_warrior/skeleton_texture.png"), {Vector2i(1, 1): Color("58c9a4"), Vector2i(2, 2): Color("3a1f5c"), Vector2i(3, 0): Color("6b4a2a"),
		Vector2i(4, 0): Color("e0b84a"), Vector2i(7, 3): Color("ffe27a")}))
	jade.give(preload("res://art/shelf/bone_weapons/Skeleton_Axe.glb")).scale = Vector3.ONE * 1.35
	jade.play("Idle_Combat", 0)
	_line(jade)


func _body(file: String, at: Vector3) -> ShfBody:
	var body := ShfBody.make(load(SHELF + file))
	add_child(body)
	body.position = at
	body.rotation_degrees.y = 205
	return body


func _line(body: ShfBody) -> void:
	body.dress(func(own: Material, _part: String) -> void: own.next_pass = line)


func _air() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 40)
	floor_mesh.mesh = plane
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("57517a")
	skin.roughness = 1.0
	floor_mesh.material_override = skin
	add_child(floor_mesh)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("3d3a5c")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("8f8fc8")
	air.ambient_light_energy = 0.5
	air.fog_enabled = true
	air.fog_light_color = Color("3d3a5c")
	air.fog_density = 0.012
	var world := WorldEnvironment.new()
	world.environment = air
	add_child(world)
	for way: Array in [[Vector3(-38, 32, 0), "ffe6c0", 1.05, true], [Vector3(-25, 200, 0), "7fa8ff", 0.8, false]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = way[0]
		sun.light_color = Color(way[1] as String)
		sun.light_energy = way[2]
		sun.shadow_enabled = way[3]
		add_child(sun)
	var eye := Camera3D.new()
	eye.fov = 27
	add_child(eye)
	eye.look_at_from_position(Vector3(0.0, 2.0, 12.6), Vector3(0.0, 1.15, 0))
