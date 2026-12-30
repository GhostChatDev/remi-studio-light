extends TestKit
## The motion clips by numbers: all there, feet on the floor, joints like a human's, no jumps, blows that reach.

const LOOPS: Array[String] = ["idle", "guard_idle", "walk_f", "walk_b", "run", "crouch", "block_high", "block_low", "fall", "wall_slide", "climb", "win", "lie", "dizzy", "talk", "aim_f", "aim_up", "aim_down", "crouch_aim"]
const MOVES: Array[String] = ["jab_l", "jab_r", "hook", "body_blow", "uppercut", "crouch_punch", "crouch_upper", "crouch_kick", "overhead", "elbow", "backfist", "palm", "low_kick", "front_kick", "mid_kick", "high_kick", "spin_kick", "sweep", "knee", "axe_kick", "flying_kick", "air_punch", "air_kick", "throw", "projectile", "super_pose", "shoulder", "slide", "dash", "backdash", "side_step_l", "side_step_r", "roll", "jump", "land", "get_up", "sword_1", "sword_2", "sword_3", "sword_air", "sword_up", "shoot", "shoot_up", "throw_item", "use"]
const STUNS: Array[String] = ["hit_high", "hit_mid", "hit_low", "hit_crouch", "hit_air", "launched", "knockdown", "wall_splat", "thrown", "ko"]
const FINE: int = 40                 ## places looked at in each phase
const FLOOR_SLACK: float = 0.03      ## metres a foot may be under the floor
## Room the body needs above the floor around a joint, metres
const FLESH: Dictionary[String, float] = {"head": 0.09, "chest": 0.08, "hips": 0.09, "hand_l": 0.01, "hand_r": 0.01, "elbow_l": 0.02, "elbow_r": 0.02, "knee_l": 0.03, "knee_r": 0.03}
## Smallest reach at the first active step, metres in front of the body
const REACH: Dictionary[String, float] = {"jab_l": 0.85, "jab_r": 0.95, "hook": 0.6, "body_blow": 0.85, "uppercut": 0.45, "overhead": 0.85, "elbow": 0.55, "backfist": 0.75, "palm": 0.9, "shoulder": 0.55,
	"low_kick": 0.85, "front_kick": 1.0, "mid_kick": 0.95, "high_kick": 0.75, "spin_kick": 0.9, "sweep": 0.9, "crouch_punch": 0.85, "crouch_upper": 0.45, "crouch_kick": 0.9, "knee": 0.6, "axe_kick": 0.95, "flying_kick": 1.0, "air_punch": 0.75, "air_kick": 0.8, "throw": 0.75, "projectile": 0.75, "slide": 0.8}

var pose: RigPose
var ch := PackedVector3Array()


func at(clip: String, phase: String, t: float) -> void:
	RigClips.sample(clip, phase, t, ch)
	pose.solve(ch)


func run() -> void:
	_own()
	ch.resize(RigPose.COUNT)
	pose = RigPose.new(RigBones.make())
	_all_there()
	for look: Dictionary in [{}, RigLooks.ALL["bruno_kaz"], RigLooks.ALL["pip_arlo"], RigLooks.ALL["isolde_vane"]]:
		pose = RigPose.new(RigBones.make(look))
		_floor_and_joints(look.get("name", "reference body"))
	pose = RigPose.new(RigBones.make())
	_smooth()
	_blows()
	_low()
	_walks()
	_joined()


func _all_there() -> void:
	var missing: Array[String] = []
	for group: Array in [[LOOPS, "loop"], [MOVES, "move"], [STUNS, "stun"]]:
		for id: String in group[0]:
			if not RigClips.has(id) or RigClips.kind(id) != group[1]:
				missing.append(id)
	check(missing.is_empty(), "every clip of the contract is there with its phases, missing: %s" % [missing])
	check(RigClips.phases("jab_l") == ["startup", "active", "recovery"] and RigClips.phases("idle") == ["loop"] and RigClips.phases("ko") == ["stun"], "a clip tells its phases")
	check(not RigClips.has("no_such_clip"), "an unknown clip is not there")


func _floor_and_joints(who: String) -> void:
	var foot: Array = [9.0, ""]
	var flesh: Array = [9.0, ""]
	var elbow := Vector2(999, 0)
	var knee := Vector2(999, 0)
	var head: float = 0.0
	for id: String in RigClips.names():
		for phase: String in RigClips.phases(id):
			for i in FINE + 1:
				at(id, phase, float(i) / FINE)
				var where: String = "%s %s %.2f" % [id, phase, float(i) / FINE]
				for f: int in [RigBones.FOOT_L, RigBones.FOOT_R]:
					if pose.sole(f) < foot[0]:
						foot = [pose.sole(f), where]
				for j: String in FLESH:
					var y: float = pose.joint(j).y - FLESH[j] * pose.bones.size
					if y < flesh[0]:
						flesh = [y, where + " " + j]
				for a: int in [RigBones.UARM_L, RigBones.UARM_R]:
					elbow = Vector2(minf(elbow.x, pose.fold(a)), maxf(elbow.y, pose.fold(a)))
				for a: int in [RigBones.THIGH_L, RigBones.THIGH_R]:
					knee = Vector2(minf(knee.x, pose.fold(a)), maxf(knee.y, pose.fold(a)))
				head = maxf(head, rad_to_deg(pose.turn[RigBones.HEAD].get_rotation_quaternion().angle_to(pose.turn[RigBones.CHEST].get_rotation_quaternion())))
	check(foot[0] > -FLOOR_SLACK, "%s: no foot more than 3 cm under the floor (lowest %.3f m in %s)" % [who, foot[0], foot[1]])
	check(flesh[0] > -0.05, "%s: head, trunk, hands and knees stay above the floor (lowest %.3f m in %s)" % [who, flesh[0], flesh[1]])
	check(elbow.x >= 30.0 and elbow.y <= 179.0, "%s: elbows between %.0f and %.0f degrees" % [who, elbow.x, elbow.y])
	check(knee.x >= 30.0 and knee.y <= 179.0, "%s: knees between %.0f and %.0f degrees" % [who, knee.x, knee.y])
	check(head < 100.0, "%s: the head turns at most %.0f degrees against the chest" % [who, head])


## In 1/40 of a phase no joint jumps; knees and elbows never flip to the other side.
func _smooth() -> void:
	var most: Array = [0.0, ""]
	var flip: Array = [0.0, ""]
	for id: String in RigClips.names():
		for phase: String in RigClips.phases(id):
			var old := PackedVector3Array()
			for i in FINE + 1:
				at(id, phase, float(i) / FINE)
				if i > 0:
					for b in RigBones.COUNT:
						var d: float = pose.place[b].distance_to(old[b])
						if d > most[0]:
							most = [d, "%s %s %.2f %s" % [id, phase, float(i) / FINE, RigBones.NAMES[b]]]
				old = pose.place.duplicate()
				for side: String in ["l", "r"]:
					var up: Vector3 = pose.joint("knee_" + side) - pose.place[RigBones.THIGH_L if side == "l" else RigBones.THIGH_R]
					var down: Vector3 = pose.place[RigBones.FOOT_L if side == "l" else RigBones.FOOT_R] - pose.joint("knee_" + side)
					# seen along the hinge of the knee, the shin may only fold backwards
					var hinge: Vector3 = pose.turn[RigBones.THIGH_L if side == "l" else RigBones.THIGH_R] * Vector3.RIGHT
					var back: float = up.cross(down).dot(hinge)
					if back > flip[0]:
						flip = [back, "%s %s" % [id, phase]]
	check(most[0] < 0.22, "the fastest joint moves %.3f m in 1/%d of a phase (%s)" % [most[0], FINE, most[1]])
	check(flip[0] < 0.0005, "no knee bends forwards %s" % flip[1])


func _blows() -> void:
	for id: String in REACH:
		var r: float = RigClips.reach(id)
		check(r >= REACH[id] and r < 1.5, "%s reaches %.2f m with %s at height %.2f" % [id, r, RigClips.striker(id), RigClips.strike_point(id).y])
	var late: Array[String] = []
	var bent: Array[String] = []
	for id: String in REACH:
		var limb: String = RigClips.striker(id)
		at(id, "startup", 0.45)
		var before: float = -pose.joint(limb).z
		at(id, "active", 0.0)
		if -pose.joint(limb).z < before + 0.15:
			late.append(id)
	for pair: Array in [["jab_l", RigBones.UARM_L, 150.0], ["jab_r", RigBones.UARM_R, 150.0], ["palm", RigBones.UARM_R, 140.0], ["crouch_punch", RigBones.UARM_L, 150.0], ["crouch_kick", RigBones.THIGH_R, 145.0], ["front_kick", RigBones.THIGH_R, 150.0], ["mid_kick", RigBones.THIGH_R, 150.0], ["high_kick", RigBones.THIGH_R, 150.0], ["spin_kick", RigBones.THIGH_R, 150.0], ["flying_kick", RigBones.THIGH_R, 145.0]]:
		at(pair[0], "active", 0.0)
		if pose.fold(pair[1]) < pair[2]:
			bent.append("%s %.0f" % [pair[0], pose.fold(pair[1])])
	check(late.is_empty(), "the limb travels at least 15 cm from the middle of startup to active, not so: %s" % [late])
	check(bent.is_empty(), "straight blows are straight at the first active step, not so: %s" % [bent])
	check(RigClips.reach("jab_r", RigBones.make(RigLooks.ALL["bruno_kaz"])) > RigClips.reach("jab_r", RigBones.make(RigLooks.ALL["pip_arlo"])) + 0.1, "a tall body reaches further than a small one")
	at("spin_kick", "startup", 0.0)
	var from: Vector3 = pose.place[RigBones.HEAD]
	at("spin_kick", "recovery", 1.0)
	check(from.distance_to(pose.place[RigBones.HEAD]) < 0.01, "the spin kick ends where it began")


## Moves out of the crouch stay under a standing blow: the head never comes near its height in the stance.
func _low() -> void:
	at("guard_idle", "loop", 0.0)
	var tall: float = pose.joint("head").y
	at("crouch", "loop", 0.0)
	var low: float = pose.joint("head").y
	for pair: Array in [["crouch_punch", 0.10], ["crouch_kick", 0.10], ["hit_crouch", 0.10], ["sweep", 0.10], ["crouch_upper", 0.30]]:
		var most: float = 0.0
		for phase: String in RigClips.phases(pair[0]):
			for i in FINE + 1:
				at(pair[0], phase, float(i) / FINE)
				most = maxf(most, pose.joint("head").y)
		check(most < low + pair[1] and most < tall - 0.10, "%s keeps the head at %.2f m or lower (crouch %.2f, stance %.2f)" % [pair[0], most, low, tall])
	check(RigClips.strike_point("crouch_upper").y > RigClips.strike_point("crouch_punch").y + 0.3, "the low uppercut rises above the low punch")


## Feet on the floor go back as fast as the body goes ahead: no sliding.
func _walks() -> void:
	for id: String in ["walk", "walk_f", "walk_b", "run"]:
		var way: float = RigClips.stride(id)
		var worst: float = 0.0
		var planted: int = 0
		var last: Array = [Vector3.ZERO, Vector3.ZERO]
		for i in FINE * 2 + 1:
			at(id, "loop", float(i) / (FINE * 2))
			for side: int in 2:
				var p: Vector3 = ch[RigPose.LF if side == 0 else RigPose.RF]
				if i > 0 and p.y < 0.001 and last[side].y < 0.001:
					planted += 1
					worst = maxf(worst, absf((p.z - last[side].z) - way / (FINE * 2)))
				last[side] = p
		check(planted > FINE / 2 and worst < (0.017 if id == "run" else 0.009), "%s: a planted foot slides at most %.1f mm per 1/%d loop over %.2f m" % [id, worst * 1000.0, FINE * 2, way])


## Where one clip should hand over to another without a visible step.
func _joined() -> void:
	for pair: Array in [["jab_l", "recovery", 1.0, "guard_idle", "loop", 0.0], ["knockdown", "stun", 1.0, "lie", "loop", 0.0], ["thrown", "stun", 1.0, "lie", "loop", 0.0], ["ko", "stun", 1.0, "lie", "loop", 0.0],
			["lie", "loop", 0.0, "get_up", "startup", 0.0], ["jump", "recovery", 1.0, "fall", "loop", 0.0], ["mid_kick", "startup", 1.0, "mid_kick", "active", 0.0], ["mid_kick", "active", 1.0, "mid_kick", "recovery", 0.0],
			["run", "loop", 1.0, "run", "loop", 0.0], ["walk", "loop", 1.0, "walk", "loop", 0.0], ["climb", "loop", 1.0, "climb", "loop", 0.0], ["roll", "recovery", 1.0, "guard_idle", "loop", 0.0], ["hit_mid", "stun", 1.0, "guard_idle", "loop", 0.0], ["hit_crouch", "stun", 1.0, "crouch", "loop", 0.0],
			["crouch", "loop", 0.0, "crouch_punch", "startup", 0.0], ["crouch_punch", "recovery", 1.0, "crouch", "loop", 0.0], ["crouch_kick", "recovery", 1.0, "crouch", "loop", 0.0], ["crouch_upper", "recovery", 1.0, "crouch", "loop", 0.0]]:
		at(pair[0], pair[1], pair[2])
		var a: PackedVector3Array = pose.place.duplicate()
		at(pair[3], pair[4], pair[5])
		var most: float = 0.0
		for b in RigBones.COUNT:
			most = maxf(most, a[b].distance_to(pose.place[b]))
		check(most < 0.012, "%s %s joins %s %s (%.1f mm)" % [pair[0], pair[1], pair[3], pair[4], most * 1000.0])


## A game may bring a clip and a way of standing of its own.
func _own() -> void:
	var copy: Dictionary = (RigClips._raw()["guard_idle"] as Dictionary).duplicate(true)
	RigClips.add({"my_own_idle": copy, "guard_idle": {}})
	check(RigClips.names().has("my_own_idle") and not (RigClips._raw()["guard_idle"] as Dictionary).is_empty(), "a new clip comes in, an old one is not overwritten")
	RigClips._raw().erase("my_own_idle")
	var body := RigBody3.build(RigLooks.ALL.values()[0])
	body.snap("guard_idle", "loop", 0.0)
	var before := body.joint("head")
	body.style = func(_clip: String, _phase: String, _t: float, pose: PackedVector3Array) -> void:
		for i in pose.size():
			pose[i] += Vector3(0.2, 0, 0)
	body.snap("guard_idle", "loop", 0.0)
	check(body.joint("head").distance_to(before) > 0.02, "`style` changes the pose a clip asks for")
	body.free()
