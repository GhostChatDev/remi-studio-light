extends TestKit
## A body walks through every door into every room, and through no wall and no window; the doors open for it, and it is seen when it is inside.

const STEP: float = 4.0 / 60.0


func run() -> void:
	for file in ["cottage", "farm"]:
		await _one(file)


func _one(file: String) -> void:
	var plan := HomPlan.read(FileAccess.get_file_as_string("res://kit/home/plans/%s.txt" % file))
	var house := HomHouse.new(plan)
	root.add_child(house)
	house.position = Vector3(20, 0, 5)
	house.rotation.y = 0.6
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	ground.add_child(shape)
	root.add_child(ground)
	var body := CharacterBody3D.new()
	var capsule := CollisionShape3D.new()
	capsule.shape = CapsuleShape3D.new()
	(capsule.shape as CapsuleShape3D).radius = 0.3
	(capsule.shape as CapsuleShape3D).height = 1.6
	capsule.position.y = 0.82
	body.add_child(capsule)
	root.add_child(body)
	house.watch = body
	await frames(2)
	var rooms := {}
	for door in plan.doors():
		var way := plan.along(door)
		var side := Vector2(way.y, way.x) * 1.0 / plan.cell
		for turn: float in [1.0, -1.0]:
			body.global_position = house.to_global(plan.spot(Vector2(door) - side * turn))
			var goal := house.to_global(plan.spot(Vector2(door) + side * turn))
			await _go(body, goal, 60)
			var at := plan.room(Vector2(door) + side * turn)
			rooms[at] = true
			check(body.global_position.distance_to(goal) < 0.2, "%s: through the door at %s into room %d" % [file, door, at])
			check(house.holds(body.global_position) == (at > 0) and house.top.visible == (at == 0), "%s: the roof is %s" % [file, "off" if at > 0 else "on"])
			check(house.leaves.any(func(l: Dictionary) -> bool: return l.open > 0.9), "%s: a door stands open for him" % file)
	check(rooms.size() == plan.rooms() + 1, "%s: he was in every room" % file)
	var tried := 0
	for z in plan.size.y:
		for x in plan.size.x:
			var p := Vector2i(x, z)
			var way := plan.along(p)
			if not plan.at(p) in "#W" or way == Vector2i.ZERO or x % 2 and plan.at(p) == "#":
				continue
			var side := Vector2(way.y, way.x) / plan.cell * 0.8
			if plan.at(p + Vector2i(way.y, way.x)) != " " or plan.at(p - Vector2i(way.y, way.x)) != " " or [way, -way].any(func(d: Vector2i) -> bool: return plan.at(p + d) == "D"):
				continue
			body.global_position = house.to_global(plan.spot(Vector2(p) - side))
			var goal := house.to_global(plan.spot(Vector2(p) + side))
			await _go(body, goal, 30)
			tried += 1
			if body.global_position.distance_to(goal) < 0.7:
				check(false, "%s: he came through the %s at %s" % [file, plan.at(p), p])
	check(tried > 3, "%s: no wall and no window lets him through (%d tried)" % [file, tried])
	house.free()
	ground.free()
	body.free()


func _go(body: CharacterBody3D, goal: Vector3, steps: int) -> void:
	for i in steps:
		var way := goal - body.global_position
		way.y = 0.0
		body.velocity = way.limit_length(STEP) * 60.0 + Vector3(0, -1.0, 0)
		body.move_and_slide()
		await physics_frame
