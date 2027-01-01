extends Node3D
## The same in 3D, and 160 people of fifty bones whose joints a script turns.

var heap: bool = true
var walkers: Array[CharacterBody3D] = []
var people: Array[Skeleton3D] = []


func _ready() -> void:
	if not heap:
		return
	var ground := StaticBody3D.new()
	var plane := CollisionShape3D.new()
	plane.shape = BoxShape3D.new()
	plane.shape.size = Vector3(60, 1, 60)
	ground.add_child(plane)
	add_child(ground)
	for i in 520:
		var body := RigidBody3D.new()
		body.position = Vector3((i % 8) * 0.95 - 4.0, 1.2 + (i / 64) * 1.1, (i / 8 % 8) * 0.95 - 4.0)
		body.rotation = Vector3(i * 0.3, i * 0.7, 0)
		var shape := CollisionShape3D.new()
		if i % 3 == 0:
			shape.shape = SphereShape3D.new()
		else:
			shape.shape = BoxShape3D.new()
			shape.shape.size = Vector3(0.8, 0.8, 0.8)
		body.add_child(shape)
		add_child(body)
	for i in 20:
		var walker := CharacterBody3D.new()
		walker.position = Vector3(i % 5 * 2.0 - 5.0, 8.0, i / 5 * 2.0 - 4.0)
		var shape := CollisionShape3D.new()
		shape.shape = CapsuleShape3D.new()
		walker.add_child(shape)
		add_child(walker)
		walkers.append(walker)


func _physics_process(delta: float) -> void:
	for i in walkers.size():
		var walker := walkers[i]
		walker.velocity.x = 2.0 if i % 2 == 0 else -2.0
		walker.velocity.y -= 9.8 * delta
		walker.move_and_slide()


func make_people() -> void:
	for i in 160:
		var body := Skeleton3D.new()
		for bone in 50:
			body.add_bone("b%d" % bone)
			if bone > 0:
				body.set_bone_parent(bone, bone - 1 if bone % 10 != 0 else 0)
			body.set_bone_rest(bone, Transform3D(Basis(), Vector3(0, 0.1, 0)))
		add_child(body)
		people.append(body)


func move_people(i: int) -> void:
	for body in people:
		for bone in 50:
			body.set_bone_pose_rotation(bone, Quaternion(Vector3.RIGHT, sin(i * 0.1 + bone)))
		body.force_update_all_bone_transforms()
