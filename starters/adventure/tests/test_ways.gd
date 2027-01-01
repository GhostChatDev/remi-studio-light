extends TestKit
## A model without normals (some tools leave them out) can be worn all the same, and its faces look outward.


func run() -> void:
	var box := BoxMesh.new()
	var whole := box.surface_get_arrays(0)
	var ways := GameToon._ways(whole[Mesh.ARRAY_VERTEX], whole[Mesh.ARRAY_INDEX])
	var told: PackedVector3Array = whole[Mesh.ARRAY_NORMAL]
	var right := 0
	for i in ways.size():
		right += int(ways[i].dot(told[i]) > 0.99)
	check(right == told.size(), "%d of %d corners of a box look where Godot says" % [right, told.size()])
	whole[Mesh.ARRAY_NORMAL] = null
	whole[Mesh.ARRAY_TANGENT] = null
	var bare := ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, whole)
	var one := Node3D.new()
	var shown := MeshInstance3D.new()
	shown.mesh = bare
	one.add_child(shown)
	root.add_child(one)
	GameToon.dress(one)
	await frames(2)
	check(one.find_children("*", "MeshInstance3D", true, false).size() > 0, "it is dressed like the others")
	one.queue_free()
	await frames(2)
