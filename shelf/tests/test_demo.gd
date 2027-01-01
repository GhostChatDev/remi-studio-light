extends TestKit
## Every scene in demo/ runs for some seconds without an error, and in the hall the fight goes on: the skeleton falls, burns away and stands again.


func run() -> void:
	for file in DirAccess.get_files_at("res://demo"):
		if file.ends_with(".tscn"):
			var scene: Node = (load("res://demo/" + file) as PackedScene).instantiate()
			root.add_child(scene)
			if file == "hall.tscn":
				await _hall(scene)
			else:
				await frames(150)
			check(scene.get_child_count() > 3, "%s runs" % file)
			scene.free()


func _hall(hall: Node) -> void:
	var seen: Array[String] = []
	var ash := 0.0
	for i in 60 * 14:
		await frames(1)
		var move: String = hall.get("foe").move
		if seen.is_empty() or seen[-1] != move:
			seen.append(move)
		ash = maxf(ash, hall.get("ash").get_shader_parameter("amount"))
	check("Death_A" in seen and seen.count("Idle_Combat") > 3 and ash > 0.95, "the skeleton is hit, falls, burns (%.2f) and stands again: %s" % [ash, seen])
