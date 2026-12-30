extends TestKit
## The body as the games use it: looks, triangles, materials, blending without a jump, joints, trails, time.

const TRIANGLES := Vector2i(5000, 14000)
const STEP_LIMIT: float = 0.34       ## metres a joint may move in one step while two clips blend, at 60 steps a second
const HIT_LIMIT: float = 0.60        ## the same into a hit, which is meant to snap
const TIME_LIMIT_MS: float = 1.0     ## for one body and step; a slow shared machine still has to keep it


func run() -> void:
	RigClips.warm()
	_looks()
	await _blend()
	_joints()
	_mirror()
	await _tails()
	_trail()
	_hands()
	_time()


func _looks() -> void:
	check(RigLooks.ALL.size() >= 8, "%d looks" % RigLooks.ALL.size())
	var shapes: Dictionary = {}
	for id: String in RigLooks.names():
		var look: Dictionary = RigLooks.ALL[id]
		var from: int = Time.get_ticks_usec()
		var b: RigBody3 = RigBody3.build(look)
		var ms: float = (Time.get_ticks_usec() - from) / 1000.0
		root.add_child(b)
		var a: Array = b.skin.mesh.surface_get_arrays(0)
		var tris: int = (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		check(tris >= TRIANGLES.x and tris <= TRIANGLES.y and b.skin.mesh.get_surface_count() == 1, "%s: %d triangles, one material, %d bones, built in %.0f ms" % [id, tris, b.skeleton.get_bone_count(), ms])
		check(ms < 600.0, "%s is built in time" % id)
		var box: AABB = b.skin.mesh.get_aabb()
		check(box.position.y > -0.02 and box.end.y > 1.55 and box.end.y < 2.35, "%s stands on the floor and is %.2f m high with hair or hat" % [id, box.end.y])
		var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var bad: int = 0
		for i in range(0, weights.size(), 4):
			if absf(weights[i] + weights[i + 1] + weights[i + 2] + weights[i + 3] - 1.0) > 0.01:
				bad += 1
		check(bad == 0, "%s: the weights of every point make 1 (%d wrong)" % [id, bad])
		shapes[id] = _outline(a[Mesh.ARRAY_VERTEX])
		b.free()
	var closest: Array = [999.0, ""]
	for a: String in shapes:
		for b: String in shapes:
			if a < b:
				var d: float = 0.0
				for i in (shapes[a] as PackedFloat32Array).size():
					d += absf(shapes[a][i] - shapes[b][i])
				if d < closest[0]:
					closest = [d, a + " and " + b]
	check(closest[0] > 0.6, "as black shapes the closest pair still differs by %.2f m over 40 lines (%s)" % [closest[0], closest[1]])
	var ren: Dictionary = RigLooks.ALL["ren_hale"]
	check(not ren.has("hat") and ren.get("shoes", "") != "bare" and (ren["legs_color"] as Color).get_luminance() < 0.35, "the main fighter is his own man: no brow band, dark trousers, boots")
	var other: Dictionary = RigLooks.recolored("ren_hale")
	check(other["top_color"] != RigLooks.ALL["ren_hale"]["top_color"] and other["height"] == RigLooks.ALL["ren_hale"]["height"], "a second colour keeps the body")


## Width from the front and from the side in 20 slices up to 2.2 m.
func _outline(v: PackedVector3Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(40)
	for p: Vector3 in v:
		var i: int = clampi(int(p.y / 0.11), 0, 19)
		out[i] = maxf(out[i], absf(p.x))
		out[20 + i] = maxf(out[20 + i], absf(p.z))
	return out


## Every change a fight or a jump makes: the first shown step is near the last one, and the end is exact.
func _blend() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["ren_hale"])
	root.add_child(b)
	await process_frame
	var most: Array = [0.0, ""]
	var snap: Array = [0.0, ""]
	var off: float = 0.0
	var clips: Array[String] = ["guard_idle", "crouch", "run", "jab_r", "mid_kick", "sweep", "hit_high", "hit_mid", "launched", "lie", "fall", "roll", "block_high", "sword_1"]
	for a: String in clips:
		for c: String in clips:
			if a == c:
				continue
			var pa: String = RigClips.phases(a)[0]
			var pc: String = RigClips.phases(c)[0]
			b.snap(a, pa, 0.5)
			var old: Dictionary = _places(b)
			for i in 16:
				b.pose(c, pc, 0.02 * i)
				var now: Dictionary = _places(b)
				for j: String in now:
					var d: float = now[j].distance_to(old[j])
					if pc == "stun" and d > snap[0]:
						snap = [d, "%s to %s, %s, step %d" % [a, c, j, i]]
					elif pc != "stun" and d > most[0]:
						most = [d, "%s to %s, %s, step %d" % [a, c, j, i]]
				old = now
			b.snap(c, pc, 0.30)
			for j: String in old:
				off = maxf(off, (_places(b)[j] as Vector3).distance_to(old[j]))
	check(most[0] < STEP_LIMIT, "blending moves no joint more than %.3f m in one step (%s)" % [most[0], most[1]])
	check(snap[0] < HIT_LIMIT, "into a hit no joint moves more than %.3f m in one step (%s)" % [snap[0], snap[1]])
	check(off < 0.001, "after 16 steps the blend is over (%.4f m off)" % off)
	b.snap("jab_r", "startup", 0.9)
	b.pose("jab_r", "active", 0.0)
	var hand: Vector3 = b.joint("hand_r")
	b.snap("jab_r", "active", 0.0)
	check(hand.distance_to(b.joint("hand_r")) < 0.0001, "the fist is fully out on the first active step")
	b.free()


func _places(b: RigBody3) -> Dictionary:
	var out: Dictionary = {}
	for j: String in ["hand_l", "hand_r", "foot_l", "foot_r", "head", "hips", "knee_l", "knee_r"]:
		out[j] = b.joint(j)
	return out


func _joints() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["ren_hale"])
	root.add_child(b)
	b.snap("jab_r", "active", 0.0)
	var here: Vector3 = b.joint("hand_r")
	near(-here.z, RigClips.reach("jab_r", b.bones), 0.001, "joint() and reach() agree")
	b.position = Vector3(3, 1, 0)
	b.rotation.y = PI
	var there: Vector3 = b.joint("hand_r")
	check(there.distance_to(Vector3(3, 1, 0) + Vector3(-here.x, here.y, -here.z)) < 0.001, "joint() is a place in the world")
	b.position = Vector3.ZERO
	b.rotation.y = 0.0
	# the skeleton shows the same place as the solver
	var bone: Vector3 = (b.skeleton.global_transform * b.skeleton.get_bone_global_pose(RigBones.HAND_R)).origin
	check(bone.distance_to(b.solved().place[RigBones.HAND_R]) < 0.001, "the skeleton stands as solved")
	b.hold("sword")
	b.snap("sword_1", "active", 0.0)
	check(b.joint("tip").distance_to(b.joint("hand_r")) > 0.7 and b.joint("tip").z < b.joint("hand_r").z - 0.6, "a held blade points ahead when it hits")
	b.free()


func _mirror() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["ren_hale"])
	root.add_child(b)
	b.snap("mid_kick", "active", 0.0)
	var r: Vector3 = b.joint("foot_r")
	b.mirrored = true
	b.snap("mid_kick", "active", 0.0)
	var l: Vector3 = b.joint("foot_l")
	check(l.distance_to(Vector3(-r.x, r.y, r.z)) < 0.001, "the mirrored stance kicks with the other foot, as in a mirror")
	b.free()


## Coat tails hang, follow late and never fall through the floor or fly away.
func _tails() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["isolde_vane"])
	root.add_child(b)
	await process_frame
	var bone: int = b.skeleton.find_bone("coat1_1")
	check(bone >= RigBones.COUNT, "the coat has bones of its own")
	for i in 40:
		b.pose("idle", "loop", 0.0)
	var still: Vector3 = b.skeleton.get_bone_global_pose(bone).origin
	var late: float = 0.0
	for i in 20:
		b.position.z -= 0.09
		b.pose("run", "loop", fmod(i / 28.0, 1.0))
		late = maxf(late, b.skeleton.get_bone_global_pose(bone).origin.z - still.z)
	check(late > 0.08, "running forward the coat tails stay %.2f m behind" % late)
	for i in 120:
		b.pose("idle", "loop", 0.0)
	check(b.skeleton.get_bone_global_pose(bone).origin.distance_to(still) < 0.03, "they come to rest again")
	b.free()


func _trail() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["mara_sol"])
	root.add_child(b)
	var t: RigTrail = RigTrail.make(b, "foot_r")
	root.add_child(t)
	for i in 8:
		b.pose("high_kick", "startup", 0.6 + i * 0.05)
		t.lit = i >= 4
		t.step()
	check(t.pieces() == 3 and t.mesh.get_surface_count() == 1, "a trail draws only while it is lit (%d pieces)" % t.pieces())
	for i in t.steps:
		t.lit = false
		t.step()
	check(t.pieces() == 0 and t.mesh.get_surface_count() == 0, "and is gone %d steps later" % t.steps)
	t.free()
	b.free()


## Both hands go to places in the world while the legs walk on.
func _hands() -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL["pip_arlo"])
	root.add_child(b)
	b.position = Vector3(3, 1, -2)
	b.rotation.y = 0.8
	var left: Vector3 = b.global_transform * Vector3(-0.2, 1.0, -0.42)
	var right: Vector3 = b.global_transform * Vector3(0.2, 1.0, -0.42)
	var worst: float = 0.0
	for i in 30:
		b.hands(left, right, 1.0)
		b.pose("walk", "loop", i / 30.0)
		worst = maxf(worst, maxf(b.joint("hand_l").distance_to(left), b.joint("hand_r").distance_to(right)))
	check(worst < 0.05, "both hands stay on what they hold while the body walks (%.3f m off at most)" % worst)
	b.hands(left, right, 0.0)
	for i in 30:
		b.pose("walk", "loop", i / 30.0)
	check(b.joint("hand_l").distance_to(left) > 0.1, "and let go again")
	b.free()


func _time() -> void:
	for id: String in ["ren_hale", "isolde_vane"]:
		var b: RigBody3 = RigBody3.build(RigLooks.ALL[id])
		root.add_child(b)
		var clips: Array[String] = ["guard_idle", "mid_kick", "launched", "jab_l"]
		var best: float = 999.0
		for round_i in 8:                                  # the quietest of 8 rounds: other work on the machine is not ours
			var from: int = Time.get_ticks_usec()
			for i in 200:
				var c: String = clips[(i / 25) % 4]
				b.pose(c, RigClips.phases(c)[0], (i % 25) / 25.0)
			best = minf(best, (Time.get_ticks_usec() - from) / 200.0 / 1000.0)
		check(best < TIME_LIMIT_MS, "%s: one pose costs %.3f ms with blending and loose cloth" % [id, best])
		b.free()
