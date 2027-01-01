extends TestKit
## What the scripts beside the shaders make: a drink that swings and comes to rest, a field that knows its walkers, a crown.


func run() -> void:
	await _drink()
	_field()
	_crown()


func _drink() -> void:
	var potion := ShfLiquid.bottle(Color.RED, 0.6)
	root.add_child(potion)
	await frames(5)
	check(potion.tilt.length() < 0.001, "a bottle that stands has a level drink")
	var most := 0.0
	for i in 20:
		potion.position.x += 0.05
		await frames(1)
		most = minf(most, potion.tilt.x)
	check(most < -0.1, "pushed to +x the drink climbs on the other side (%.2f)" % most)
	await frames(30)
	var swings := 0
	var before := potion.tilt.x
	for i in 120:
		await frames(1)
		swings += int(signf(potion.tilt.x) != signf(before))
		before = potion.tilt.x
	check(swings >= 3 and absf(potion.tilt.x) < 0.06, "then it swings %d times and comes to rest (%.3f)" % [swings, potion.tilt.x])
	potion.position.x += 50.0
	await frames(3)
	check(potion.tilt.length() < 0.2, "a bottle that is put elsewhere does not spill")
	var box := potion.inside.mesh.get_aabb()
	near(box.position.y + box.end.y, 0.0, 0.001, "level 0 is the middle of the mesh, its lower and upper end")
	for part: MeshInstance3D in potion.find_children("*", "MeshInstance3D", true, false):
		var places := {}
		var corners: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for corner in corners:
			places[corner.snappedf(0.0001)] = true
		check(places.size() == corners.size(), "all round it is one skin without a seam: %d corners at %d places" % [corners.size(), places.size()])
	potion.free()


func _field() -> void:
	var hill := func(at: Vector2) -> float: return NAN if at.x < 2.0 else at.y
	var grass := ShfGrass.field(Rect2(0, 0, 4, 4), 800, hill)
	var places := ShfGrass.places(Rect2(0, 0, 4, 4), 800, hill, 0.45, 7)
	var n := grass.multimesh.instance_count
	check(n == places.size() and n > 300 and n < 500, "no blade grows where the height is NAN (%d of 800)" % n)
	var right := true
	for place in places:
		var at := place.origin
		right = right and at.x >= 2.0 and absf(at.y - at.z) < 0.001
	check(right, "and the others stand on the ground")
	var hero := Node3D.new()
	root.add_child(hero)
	root.add_child(grass)
	hero.position = Vector3(3, 1, 1)
	grass.walkers = [hero] as Array[Node3D]
	grass._process(0.0)
	var told: PackedVector4Array = (grass.material_override as ShaderMaterial).get_shader_parameter("walkers")
	check(told[0] == Vector4(3, 1, 1, grass.reach) and told[1].w == 0.0, "the shader hears where the walker is")
	hero.free()
	grass._process(0.0)
	told = (grass.material_override as ShaderMaterial).get_shader_parameter("walkers")
	check(told[0].w == 0.0, "and forgets one that is gone")
	grass.free()


func _crown() -> void:
	var crown := ShfLeaves.crown(1.5, 400)
	var most := 0.0
	for place in ShfLeaves.places(400, 3):
		most = maxf(most, place.origin.length())
	check(crown.multimesh.instance_count == 400 and most > 0.7 and most < 1.1, "400 leaves, the last at %.2f of the radius" % most)
	check(ShfLeaves.places(9, 3) == ShfLeaves.places(9, 3) and ShfLeaves.places(9, 3) != ShfLeaves.places(9, 4), "a seed is a tree, another seed another one")
	crown.free()
	var tree := ShfLeaves.tree(3.0)
	check(tree.get_child_count() == 2, "a tree has a trunk and a crown")
	tree.free()
