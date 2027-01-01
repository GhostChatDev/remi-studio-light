extends Node3D
## The bodies of the kit `rig`, our own people, with the moves of the shelf. It needs a game that has both (the kit is not in this folder):
##   studio.gd new <starter with the kit rig>, then studio.gd add moves, studio.gd add weapons, and copy this script. Picture: people.png.
## Each: look, move, phase, moment, what is in the hand, place, turn.

const CAST: Array = [
	["bruno_kaz", "2H_Melee_Attack_Spinning", "active", 0.35, "sword_2handed", Vector3(-4.1, 0, 0.0), -70],
	["isolde_vane", "1H_Melee_Attack_Slice_Diagonal", "active", 0.4, "own", Vector3(-2.2, 0, 0.0), -50],
	["ren_hale", "Running_A", "loop", 0.3, "", Vector3(-0.7, 0, 0.5), -95],
	["greta_stahl", "Unarmed_Melee_Attack_Kick", "active", 0.3, "", Vector3(1.0, 0, 0.0), -80],
	["tobias_reed", "2H_Melee_Attack_Chop", "active", 0.15, "axe_2handed", Vector3(2.5, 0, 0.3), -75],
	["ren_hale", "Jump_Full_Long", "active", 0.3, "", Vector3(4.3, 0, 0.0), -60],
]


func _ready() -> void:
	RigClips.add(ShfCarry.rig_clips(CAST.map(func(one: Array) -> String: return one[1])))
	for one: Array in CAST:
		var body := RigBody3.build(RigLooks.ALL[one[0]])
		add_child(body)
		body.position = one[5]
		body.rotation_degrees.y = one[6]
		if one[4] == "own":
			body.hold("sword")
		elif one[4] != "":
			body.hold_own(ShfCarry.grip(load("res://art/shelf/weapons/%s.glb" % one[4])), Vector3(0, 0, -1.0))
		body.snap(one[1], one[2], one[3])
	_air()


func _air() -> void:
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 40)
	floor_mesh.mesh = plane
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("4f5f72")
	skin.roughness = 1.0
	floor_mesh.material_override = skin
	add_child(floor_mesh)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("34455c")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("8fa6d8")
	world.environment.ambient_light_energy = 0.55
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_color = Color("fff0d8")
	sun.shadow_enabled = true
	add_child(sun)
	var eye := Camera3D.new()
	eye.fov = 25
	add_child(eye)
	eye.look_at_from_position(Vector3(0.1, 1.9, 13.0), Vector3(0.1, 0.85, 0))
