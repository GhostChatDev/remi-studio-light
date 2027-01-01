extends Node3D
## A camp at night with fire, liquid, dissolve_3d, lights and leaves of the shelf: potions whose drink swings, the rogue who sits, and a skeleton that
## burns away when it comes too near. Picture: camp.png.

const SHELF: String = "res://art/shelf/"
const DRINKS: Array = [["d81e3a", 0.65], ["2a8cff", 0.85], ["57d163", 0.45], ["b04cff", 0.7]]

var flame: Node3D
var hand: ShfLiquid
var ash: ShaderMaterial = preload("res://art/shelf/dissolve_3d/dissolve_3d.tres").duplicate()
var ghost: ShfBody
var time: float = 0.0


func _ready() -> void:
	_air()
	_place()
	var rogue := _body("rogue/Rogue_Hooded.glb", Vector3(-1.75, 0, 0.1), -80, "Sit_Floor_Idle")
	rogue.hold([])
	var minion := _body("skeleton_minion/Skeleton_Minion.glb", Vector3(0.35, 0, -1.9), 195, "Sit_Floor_Idle")
	minion.hold([])
	ghost = _body("skeleton_warrior/Skeleton_Warrior.glb", Vector3(3.3, 0, -0.9), 140, "Walking_D_Skeletons")
	ghost.give(preload("res://art/shelf/bone_weapons/Skeleton_Blade.glb"))
	ash.set_shader_parameter("picture", preload("res://art/shelf/skeleton_warrior/skeleton_texture.png"))
	for mesh: MeshInstance3D in ghost.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = ash


func _process(delta: float) -> void:
	time += delta
	(flame.get_node("Light") as OmniLight3D).light_energy = 2.4 + sin(time * 11.0) * 0.22 + sin(time * 17.3) * 0.18
	ash.set_shader_parameter("amount", clampf(0.4 + sin(time * 0.8 - 1.1) * 0.65, 0.0, 1.0))
	hand.position.x = 1.62 + sin(time * 3.0) * 0.12
	hand.rotation.z = sin(time * 3.0) * -0.25


func _body(file: String, at: Vector3, turn: float, move: String) -> ShfBody:
	var body := ShfBody.make(load(SHELF + file))
	add_child(body)
	body.position = at
	body.rotation_degrees.y = turn
	body.play(move, 0)
	return body


func _put(piece: String, at: Vector3, turn: float = 0.0, size: float = 1.0) -> void:
	var node: Node3D = (load(SHELF + "dungeon/%s.glb" % piece) as PackedScene).instantiate()
	node.position = at
	node.rotation_degrees.y = turn
	node.scale = Vector3.ONE * size
	add_child(node)


func _place() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 30)
	floor_mesh.mesh = plane
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("5d5a50")
	skin.roughness = 1.0
	floor_mesh.material_override = skin
	add_child(floor_mesh)
	flame = preload("res://art/shelf/fire/fire.tscn").instantiate()
	flame.position = Vector3(-0.35, 0.12, -0.2)
	add_child(flame)
	for i in 7:
		_put("rubble_half", flame.position + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 7) * 0.62 - Vector3(0, 0.12, 0), i * 77.0, 0.09)
	_put("box_large", Vector3(1.6, 0, 0.5), 10, 0.55)
	_put("barrel_large", Vector3(-3.5, 0, -1.6), 0, 0.8)
	_put("crates_stacked", Vector3(-4.3, 0, -3.0), 30)
	_put("chest_gold", Vector3(-2.7, 0, -2.6), 35, 0.8)
	_put("wall_broken", Vector3(3.6, 0, -4.2), -12)
	_put("pillar", Vector3(-0.8, 0, -5.2), 20)
	for i in DRINKS.size():
		var potion := ShfLiquid.bottle(Color(DRINKS[i][0] as String), DRINKS[i][1])
		potion.scale = Vector3.ONE * (1.9 if i == 3 else 1.5)
		potion.position = Vector3(1.3 + i * 0.32, 0.83, 0.62 + 0.12 * (i % 2)) if i < 3 else Vector3(1.62, 1.6, 0.6)
		add_child(potion)
		hand = potion
	for tree: Array in [[Vector3(-6.5, 0, -6), 5.0, 3], [Vector3(6.3, 0, -6.5), 5.6, 8], [Vector3(1.5, 0, -9), 6.0, 12]]:
		var one := ShfLeaves.tree(tree[1], Color("4f9a58"), Color("4b3a34"), tree[2])
		one.position = tree[0]
		add_child(one)


func _air() -> void:
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("10142b")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("4c62b8")
	air.ambient_light_energy = 0.45
	air.fog_enabled = true
	air.fog_light_color = Color("1b2450")
	air.fog_density = 0.03
	var world := WorldEnvironment.new()
	world.environment = air
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-50, 140, 0)
	moon.light_color = Color("7f9cff")
	moon.light_energy = 0.45
	moon.shadow_enabled = true
	add_child(moon)
	for i in 14:
		var fly := Sprite3D.new()
		fly.texture = preload("res://art/shelf/lights/glow.png")
		fly.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		fly.modulate = Color("d8ff8a") if i % 3 else Color("ffd27a")
		fly.pixel_size = 0.0011
		fly.position = Vector3(fposmod(i * 2.39, 9.0) - 4.5, 0.5 + fposmod(i * 0.77, 2.6), -1.0 - fposmod(i * 1.31, 4.0))
		add_child(fly)
	var eye := Camera3D.new()
	eye.fov = 36
	add_child(eye)
	eye.look_at_from_position(Vector3(0.6, 2.2, 7.4), Vector3(0.1, 1.05, -0.4))
