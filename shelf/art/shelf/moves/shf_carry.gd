class_name ShfCarry
extends RefCounted
## Gives the moves of ShfMoves to the bodies of the kit `rig` (RigBody3): our own people, moved by a real animator. Another skeleton: ShfFit.
##   RigClips.add(ShfCarry.rig_clips(["1H_Melee_Attack_Chop", "Running_A"]))     from now on every RigBody3 knows them by these names:
##   body.pose("1H_Melee_Attack_Chop", "startup", 0.5)                           blending, coat tails, hold(), hold_own(), SprBake: all as before
## Hands and feet go where the animator put them, measured in the arms and legs of the new body. Not carried: fingers (always fists) and faces.
## The moves with "2H" want a long grip: the right hand holds its end, the left one lies 0.15 m further up. ShfCarry.grip(sword_2handed.glb) fits.

const RIG: String = "res://kit/rig/"
const TURN := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))      ## the moves look along +Z, bodies of the studio along -Z
const KEYS_A_SECOND: float = 30.0
const HIPS: float = 0.519            ## of the rig of the moves, metres: height of the hip joints
const BALL := Vector3(0.171, 0.026, 0.096)      ## its left ball of the foot at rest
const ARM: float = 0.502             ## its arm from the shoulder to the wrist
const FIST: float = 0.085            ## of a body of the kit `rig`: from the wrist to the middle of the fist
const GRIP: float = 0.15             ## between two fists on one handle
const THIN: float = 0.58             ## a hip that lies on the floor is this much nearer to it
const HURT: Array[String] = ["Hit_A", "Hit_B", "Block_Hit", "Death_A", "Death_B", "Death_C_Skeletons"]


## Clips for RigClips.add(). Blows are "move" (startup, active, recovery; the contact is the first active step), falls and hits "stun", what goes round "loop",
## everything else "move" in thirds. About 5 ms for each second of motion: do it while loading.
static func rig_clips(moves: Array) -> Dictionary:
	var solver: Object = load(RIG + "rig_pose.gd").new(load(RIG + "rig_bones.gd").make())
	var out: Dictionary = {}
	for move: String in moves:
		if not ShfMoves.has(move):
			push_error("there is no move '%s'" % move)
			continue
		var kind := "loop" if ShfMoves.loops(move) else ("stun" if move in HURT else "move")
		var parts: Array = ShfMoves.PHASES if kind == "move" else [kind]
		var keys: Array = []
		for part in parts.size():
			var from := ShfMoves.moment(move, parts[part], 0.0)
			var to := ShfMoves.moment(move, parts[part], 1.0)
			var n := maxi(ceili((to - from) * KEYS_A_SECOND), 1)
			for i in n + 1:
				if i == 0 and part > 0:
					continue
				var t := float(i) / n
				var late := t if kind != "move" or part == 1 else 1.0 - pow(1.0 - t, 1.0 / 1.45)      # RigClips lets the hips run ahead by this much; the animator did that already
				keys.append([part + t, _key(ShfMoves.pose(move, lerpf(from, to, t)), ShfMoves.pose(move, lerpf(from, to, late)), solver, move.begins_with("2H_Melee"))])
		out[move] = {"kind": kind, "keys": keys, "strike": (ShfMoves.blow(move).get("joint", "") as String).replace("tip", "hand"), "stride": _stride(move) * _leg_scale()}
	return out


## A weapon of the shelf for RigBody3.hold_own(thing, tip): its blade is turned from +Y to -Z. `size`: these weapons are made for big fists.
static func grip(scene: PackedScene, size: float = 0.72) -> Node3D:
	var out := Node3D.new()
	var thing: Node3D = scene.instantiate()
	thing.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)).scaled(Vector3.ONE * size), Vector3.ZERO)
	out.add_child(thing)
	return out


static func _stride(move: String) -> float:
	var way := ShfMoves.stride(move)
	return way.y if absf(way.y) >= absf(way.x) else way.length()


static func _leg_scale() -> float:
	return 0.93 / HIPS                                   # hip joints of the reference body of the kit `rig`


## How a bone is turned against its rest, seen from the front of the studio's bodies.
static func _way(pose: Dictionary, bone: String) -> Basis:
	return TURN * (pose[bone].basis as Basis).orthonormalized() * _rest_turn(bone).transposed() * TURN


static var _rests: Dictionary = {}


static func _rest_turn(bone: String) -> Basis:
	if not _rests.has(bone):
		var up := ShfMoves.parent_of(bone)
		_rests[bone] = (_rest_turn(up) if up != "" else Basis.IDENTITY) * ShfMoves.rest_of(bone).basis.orthonormalized()
	return _rests[bone]


static func _angles(b: Basis) -> Vector3:
	var e := b.get_euler()
	return Vector3(-rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))


## One pose in the words of RigClips. `lead` is the pose that the hips take.
static func _key(pose: Dictionary, lead: Dictionary, solver: Object, both: bool) -> Dictionary:
	var k := _leg_scale()
	var hips := _way(lead, "hips")
	var middle: Vector3 = (lead["upperleg.l"].origin + lead["upperleg.r"].origin) * 0.5
	var spine := _angles(hips.transposed() * _way(lead, "spine"))
	# His bodies are twice as thick: one of ours that sits or lies goes down to the floor, and its back lies flat.
	var low := 1.0 - smoothstep(0.24, 0.42, middle.y)
	var back: Vector3 = (TURN * (lead["head"].origin - middle)).normalized()
	if low > 0.0 and absf(back.y) < 0.5:
		hips = Basis(back.cross(Vector3.UP).normalized(), -asin(back.y) * low) * hips
	var key := {
		"p": TURN * middle * Vector3(k, k * (1.0 - THIN * low), k) - hips * Vector3(0, -0.03, 0) - Vector3(0, 0.96, 0),
		"r": _angles(hips), "s": spine,
		"c": _angles(_way(pose, "spine").transposed() * _way(pose, "chest")), "hc": _angles(_way(pose, "chest").transposed() * _way(pose, "head")), "F": Vector3(0.95, 0.95, 0),
	}
	hips = _way(pose, "hips")
	var chest := _way(pose, "chest")
	for side: String in ["l", "r"]:
		var sign := -1.0 if side == "l" else 1.0
		# The foot: on the floor where it stands, but under a narrower hip.
		var foot := _way(pose, "foot." + side)
		var heading := Basis(Vector3.UP, atan2(-foot.x.z, foot.x.x))
		var ball: Vector3 = TURN * ((pose["toes." + side].origin - Vector3(0, BALL.y, 0)) * k)
		key["f" + side] = ball + heading * Vector3(sign * (0.092 - BALL.x * k), 0, BALL.z * k - 0.125)
		key["t" + side] = _angles(foot)
		var knee := _bow(pose["upperleg." + side].origin, pose["lowerleg." + side].origin, pose["foot." + side].origin)
		key["k" + side] = hips.transposed() * (TURN * knee * 3.0 - foot * Vector3(0, 0, -0.8)) - Vector3(0, 0.35, -1.0)
		# The hand: as far from its own shoulder, seen from the chest, in shares of the arm.
		var shoulder: Vector3 = pose["upperarm." + side].origin
		var reach: Vector3 = chest.transposed() * TURN * (pose["wrist." + side].origin - shoulder) * (0.54 / ARM)
		key[side.to_upper()] = reach + Vector3(sign * 0.185, 0, 0)
		key["e" + side] = chest.transposed() * TURN * _bow(shoulder, pose["lowerarm." + side].origin, pose["wrist." + side].origin)
	if both:
		_both_hands(key, pose, chest)
	_wrists(key, pose, solver)
	return _lists(key)


static func _lists(key: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id: String in key:
		out[id] = [key[id].x, key[id].y, key[id].z]
	return out


## Which way a knee or an elbow points.
static func _bow(from: Vector3, bend: Vector3, to: Vector3) -> Vector3:
	var line := (to - from).normalized()
	var out := (bend - from) - line * (bend - from).dot(line)
	return out.normalized() if out.length() > 0.004 else Vector3.ZERO


## Two hands on one grip: the left fist is laid on the handle, GRIP further up than the right one. The animator's fists are twice as big and far apart.
static func _both_hands(key: Dictionary, pose: Dictionary, chest: Basis) -> void:
	var blade: Vector3 = (pose["handslot.r"].basis as Basis).y.normalized()
	var gap: Vector3 = pose["handslot.l"].origin - pose["handslot.r"].origin
	var near := 1.0 - smoothstep(0.34, 0.6, (gap - blade * gap.dot(blade)).length())      # he lets go in the middle of a spin
	var fists := (_way(pose, "handslot.r") * Vector3.RIGHT - _way(pose, "handslot.l") * Vector3.LEFT) * FIST
	var goal: Vector3 = key.R + chest.transposed() * (fists + TURN * blade * GRIP)
	key.L = (key.L as Vector3).lerp(goal, near)


## The turn of the wrists, last: it depends on where the forearm of the new body lies.
static func _wrists(key: Dictionary, pose: Dictionary, solver: Object) -> void:
	var clips: GDScript = load(RIG + "rig_clips.gd")
	key.merge({"hl": Vector3.ZERO, "hr": Vector3.ZERO}, true)
	solver.solve(clips._channels(_lists(key), false))
	for side: String in ["l", "r"]:
		var sign := -1.0 if side == "l" else 1.0
		var down := deg_to_rad(50.0)
		var d := Vector3(sign * sin(down), -cos(down), 0)                       # an arm at rest, RigBones.arm_dir()
		var flat := Basis(Quaternion(d, Vector3(sign, 0, 0)))                    # and lifted to the side, as the moves have it at rest
		var fore: Basis = solver.turn[7 if side == "l" else 14]                 # farm_l, farm_r of RigBones
		var axes := Basis(d, Vector3.BACK, d.cross(Vector3.BACK))
		var e := (axes.transposed() * fore.transposed() * _way(pose, "handslot." + side) * flat * axes).get_euler(EULER_ORDER_XYZ)
		key["h" + side] = Vector3(-sign * rad_to_deg(e.y), rad_to_deg(e.z), -sign * rad_to_deg(e.x))
