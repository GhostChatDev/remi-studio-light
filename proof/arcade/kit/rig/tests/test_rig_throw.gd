extends TestKit
## Two bodies in a throw: they begin where the rules put them, never jump, the held one is near the hands, and it ends on the floor.


func run() -> void:
	for row: Array in [[true, 0], [true, 2], [false, 1], [false, 3]]:
		var name_now: String = "%s with %d half turns" % ["lift" if row[0] else "swing", row[1]]
		var floor_at: float = 0.76
		var first: Dictionary = RigThrow.at(0.0, floor_at, row[1], row[0])
		var last: Dictionary = RigThrow.at(1.0, floor_at, row[1], row[0])
		check(is_equal_approx(first.z, -0.62) and first.y == 0.0 and first.turn == 0.0, "%s begins at the grip" % name_now)
		check(is_equal_approx(last.z, -0.90) and last.y == 0.0 and is_equal_approx(last.turn, PI * row[1]) and last.clip == "knockdown" and is_equal_approx(last.t, 1.0), "%s ends lying at 0.9 m" % name_now)
		var most: float = 0.0
		var top: float = 0.0
		var old: Dictionary = first
		for i in range(1, 75):
			var now: Dictionary = RigThrow.at(i / 74.0, floor_at, row[1], row[0])
			var a := Vector3(0, old.y, old.z).rotated(Vector3.UP, old.turn)
			var b := Vector3(0, now.y, now.z).rotated(Vector3.UP, now.turn)
			most = maxf(most, a.distance_to(b))
			top = maxf(top, now.y)
			old = now
		check(most < 0.60, "%s: at most %.2f m in a step" % [name_now, most])
		check(top > (1.2 if row[0] else 0.3), "%s: it leaves the floor, %.2f m" % [name_now, top])
	# over the head means over the head: hands under the back of the held one
	var thrower := RigBody3.build(RigLooks.ALL["bruno_kaz"])
	var held := RigBody3.build(RigLooks.ALL["greta_stahl"])
	root.add_child(thrower)
	root.add_child(held)
	await frames(1)
	var way: Dictionary = RigThrow.at(0.76 * 0.60, 0.76, 0, true)
	thrower.snap(way.own, "stun", way.own_t)
	held.position = Vector3(0, way.y, way.z)
	held.rotation.y = PI
	held.snap(way.clip, way.phase, way.t)
	var hands: Vector3 = (thrower.joint("hand_l") + thrower.joint("hand_r")) * 0.5
	var hips: Vector3 = held.joint("hips")
	check(hips.y > thrower.joint("head").y and absf(hips.y - hands.y) < 0.35 and Vector2(hips.x - hands.x, hips.z - hands.z).length() < 0.45, "held over the head: hips %s, hands %s" % [hips, hands])
