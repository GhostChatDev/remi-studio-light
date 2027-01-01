extends Node3D
## A dungeon room from the shelf at work: dungeon, knight, rogue, skeletons, weapons, moves, fire, dissolve_3d. The knight's third blow fells the
## skeleton, it burns away and rises again. Picture: hall.png (tools/photo.gd). Every body has the same small script; only its moves differ.

const PIECES: String = "res://art/shelf/dungeon/%s.glb"
const BACK: Array[String] = ["wall_shelves", "wall", "wall_doorway", "wall_cracked", "wall_archedwindow_gated"]

var knight: ShfBody
var foe: ShfBody
var ash: ShaderMaterial = preload("res://art/shelf/dissolve_3d/dissolve_3d.tres").duplicate()
var blows: int = 0


func _ready() -> void:
	_room()
	_light()
	_people()


func put(piece: String, at: Vector3, turn: float = 0.0, size: float = 1.0) -> Node3D:
	var node: Node3D = (load(PIECES % piece) as PackedScene).instantiate()
	node.position = at
	node.rotation_degrees.y = turn
	node.scale = Vector3.ONE * size
	add_child(node)
	return node


func _room() -> void:
	for x in 5:
		for z in 3:
			put("floor_tile_big_grate" if x == 3 and z == 2 else "floor_tile_large", Vector3(x * 4 - 8, 0, z * 4 - 4))
		put(BACK[x], Vector3(x * 4 - 8, 0, -6.5))
	for z in 3:
		put("wall" if z != 1 else "wall_gated", Vector3(-10.5, 0, z * 4 - 4), 90)
		put("wall" if z != 1 else "wall_shelves", Vector3(10.5, 0, z * 4 - 4), -90)
	for at: Vector3 in [Vector3(-10, 0, -6), Vector3(10, 0, -6), Vector3(-2.2, 0, -5.6), Vector3(2.2, 0, -5.6)]:
		put("pillar", at)
	put("banner_shield_red", Vector3(-4.6, 0.3, -6.35))
	put("sword_shield", Vector3(4.4, 2.6, -5.8))
	put("table_long_decorated_A", Vector3(-7.6, 0, -1.2), 8)
	put("chair", Vector3(-5.9, 0, -0.6), 250)
	put("stool", Vector3(-6.0, 0, -2.4), 20)
	put("chest_gold", Vector3(8.2, 0, -4.4), -35)
	put("coin_stack_medium", Vector3(6.6, 0, -4.7), 10)
	put("coin", Vector3(6.9, 0.07, -3.5))
	put("barrel_large", Vector3(-8.8, 0, 3.2))
	put("barrel_small_stack", Vector3(-6.9, 0, 4.2), 30)
	put("crates_stacked", Vector3(8.6, 0, 0.6), 12)
	put("rubble_half", Vector3(9.2, 0, 3.6), 160, 0.5)
	put("candle_triple", Vector3(6.9, 0, 0.0))


func _light() -> void:
	var world := WorldEnvironment.new()
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("120f1e")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("5f6bb0")
	air.ambient_light_energy = 0.42
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = air
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("8fa8ff")
	moon.light_energy = 0.35
	moon.shadow_enabled = true
	moon.rotation_degrees = Vector3(-55, 30, 0)
	add_child(moon)
	for x: float in [-6.6, -1.0 - 0.9, 1.9, 6.6]:
		var z := -6.0 if absf(x) > 4.0 else -4.9
		put("torch_mounted", Vector3(x, 2.3, z))
		var fire: Node3D = preload("res://art/shelf/fire/fire.tscn").instantiate()
		fire.position = Vector3(x, 2.85, z + 0.42)
		fire.scale = Vector3.ONE * 0.42
		add_child(fire)
		var light: OmniLight3D = fire.get_node("Light")
		light.omni_range = 22.0
		light.light_energy = 1.25
	var eye := Camera3D.new()
	eye.fov = 38
	add_child(eye)
	eye.look_at_from_position(Vector3(1.2, 5.0, 12.6), Vector3(0, 1.45, -0.8))


func body(file: String, at: Vector3, turn: float, move: String, things: Array = []) -> ShfBody:
	var one := ShfBody.make(load("res://art/shelf/" + file))
	one.position = at
	one.rotation_degrees.y = turn
	add_child(one)
	one.hold(things)
	one.play(move, 0)
	return one


func _people() -> void:
	body("rogue/Rogue_Hooded.glb", Vector3(-4.0, 0, 2.6), -70, "2H_Ranged_Aiming", ["2H_Crossbow"])
	var guard := body("skeleton_minion/Skeleton_Minion.glb", Vector3(5.2, 0, -1.6), 120, "Idle_Combat")
	guard.give(preload("res://art/shelf/bone_weapons/Skeleton_Axe.glb"))
	guard.give(preload("res://art/shelf/bone_weapons/Skeleton_Shield_Small_A.glb"), "l")
	knight = body("knight/Knight.glb", Vector3(-1.1, 0, 1.4), -78, "Idle", ["1H_Sword", "Badge_Shield"])
	foe = body("skeleton_warrior/Skeleton_Warrior.glb", Vector3(1.5, 0, 1.0), 100, "Idle_Combat")
	foe.give(preload("res://art/shelf/bone_weapons/Skeleton_Blade.glb"))
	foe.give(preload("res://art/shelf/bone_weapons/Skeleton_Shield_Large_A.glb"), "l")
	ash.set_shader_parameter("picture", preload("res://art/shelf/skeleton_warrior/skeleton_texture.png"))
	knight.struck.connect(_struck)
	knight.done.connect(_next)
	_next("")


func _next(_move: String) -> void:
	knight.play(["1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Slice_Horizontal", "1H_Melee_Attack_Chop"][blows % 3] if foe.move != "Death_A" else "Cheer")


func _struck(_joint: String) -> void:
	blows += 1
	if blows % 3 > 0:
		foe.play("Block_Hit" if blows % 3 == 2 else "Hit_A", 3)
		await foe.done
		foe.play("Idle_Combat")
		return
	foe.play("Death_A", 3)
	await foe.done
	_burn(ash)
	await create_tween().tween_property(ash, "shader_parameter/amount", 1.0, 1.6).from(0.0).finished
	_burn(null)
	foe.play("Spawn_Ground_Skeletons" if ShfMoves.has("Spawn_Ground_Skeletons") else "Idle_Combat", 0)
	await foe.done
	foe.play("Idle_Combat")


func _burn(look: Material) -> void:
	for mesh: MeshInstance3D in foe.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = look
