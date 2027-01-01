class_name ShfMoves
extends RefCounted
## 95 moves of a real animator (KayKit, CC0) and what a game must know about them. No nodes, no screen: rules and tests can ask too.
## Everything is counted in steps, 60 a second. In a blow `from` is the first step in which the weapon is fast, `hit` the fastest one, `to` the last:
## set the box of the attack to these steps, or let ShfBody.pose() stretch the move to the steps your rules already have.
##   ShfMoves.names("Attack")                      the names with that word
##   ShfMoves.blow("1H_Melee_Attack_Chop")         {"joint": "tip_r", "from": 22, "hit": 25, "to": 28, "steps": 64}

const LIBRARY: AnimationLibrary = preload("moves.res")
const STEPS: float = 60.0            ## a second
const BLADE: float = 0.75            ## metres from the hand to the end of a blade, for speeds
const FAST: float = 0.5              ## share of the highest speed that still counts as the blow
const PHASES: Array[String] = ["startup", "active", "recovery"]

static var _rest: Dictionary = LIBRARY.get_meta("rest")      # bone -> [parent, rest]
static var _tracks: Dictionary = {}                          # move -> bone -> [track of the place, of the turn, of the size]
static var _blows: Dictionary = {}


static func names(word: String = "") -> Array[String]:
	var out: Array[String] = []
	for name in LIBRARY.get_animation_list():
		if word == "" or word.to_lower() in str(name).to_lower():
			out.append(str(name))
	return out


static func has(move: String) -> bool:
	return LIBRARY.has_animation(move)


static func loops(move: String) -> bool:
	return LIBRARY.get_animation(move).loop_mode != Animation.LOOP_NONE


static func steps(move: String) -> int:
	return maxi(roundi(LIBRARY.get_animation(move).length * STEPS), 1)


## The bones of the rig, parents first.
static func bones() -> Array:
	return _rest.keys()


static func rest_of(bone: String) -> Transform3D:
	return _rest[bone][1]


static func parent_of(bone: String) -> String:
	return _rest[bone][0]


## The bone against its parent at a moment of a move, in seconds.
static func local(move: String, bone: String, at: float) -> Transform3D:
	var anim := LIBRARY.get_animation(move)
	var own: Array = _find(move, anim).get(bone, [])
	var rest: Transform3D = _rest[bone][1]
	if own.is_empty():
		return rest
	var place := anim.position_track_interpolate(own[0], at) if own[0] >= 0 else rest.origin
	var turn := anim.rotation_track_interpolate(own[1], at) if own[1] >= 0 else rest.basis.get_rotation_quaternion()
	var size := anim.scale_track_interpolate(own[2], at) if own[2] >= 0 else Vector3.ONE
	return Transform3D(Basis(turn).scaled_local(size), place)


## The whole pose: bone -> transform from the floor point of the body. The rig looks along +Z; its hip joints are 0.52 m high, its head begins at 1.24 m.
static func pose(move: String, at: float) -> Dictionary:
	var out: Dictionary = {}
	for bone: String in _rest:
		var own := local(move, bone, at)
		out[bone] = out[_rest[bone][0]] * own if _rest[bone][0] != "" else own
	return out


static func _find(move: String, anim: Animation) -> Dictionary:
	if not _tracks.has(move):
		var out: Dictionary = {}
		for t in anim.get_track_count():
			var bone := str(anim.track_get_path(t).get_concatenated_subnames())
			if not out.has(bone):
				out[bone] = [-1, -1, -1]
			out[bone][[Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D].find(anim.track_get_type(t))] = t
		_tracks[move] = out
	return _tracks[move]


## Where a point of a body is in a pose: hand, end of a held blade, ball of the foot.
static func point(in_pose: Dictionary, joint: String) -> Vector3:
	var side := "." + joint.right(1)
	match joint.trim_suffix("_l").trim_suffix("_r"):
		"tip": return in_pose["handslot" + side] * Vector3(0, BLADE, 0)
		"hand": return in_pose["handslot" + side].origin
		"foot": return in_pose["toes" + side].origin
	return in_pose["head"].origin if joint == "head" else in_pose["hips"].origin


## The part that strikes, and in which move. "shot": something leaves the hand in that step. Moves that are not here hurt nobody.
const STRIKERS: Dictionary = {
	"1H_Melee_Attack_Chop": ["tip_r"], "1H_Melee_Attack_Jump_Chop": ["tip_r"], "1H_Melee_Attack_Slice_Diagonal": ["tip_r"], "1H_Melee_Attack_Slice_Horizontal": ["tip_r"], "1H_Melee_Attack_Stab": ["tip_r"],
	"2H_Melee_Attack_Chop": ["tip_r"], "2H_Melee_Attack_Slice": ["tip_r"], "2H_Melee_Attack_Spin": ["tip_r"], "2H_Melee_Attack_Stab": ["tip_r"],
	"Dualwield_Melee_Attack_Chop": ["tip_r", "tip_l"], "Dualwield_Melee_Attack_Slice": ["tip_r"], "Dualwield_Melee_Attack_Stab": ["tip_r"], "Block_Attack": ["hand_l"],
	"Unarmed_Melee_Attack_Kick": ["foot_r"], "Unarmed_Melee_Attack_Punch_A": ["hand_r"], "Unarmed_Melee_Attack_Punch_B": ["hand_r"], "Throw": ["hand_r"], "Spellcast_Shoot": ["hand_r"],
	"1H_Ranged_Shoot": ["shot"], "2H_Ranged_Shoot": ["shot"],
}
const SHOT: int = 3                  ## the step in which the bolt leaves: the hand is thrown back right after it
const LATE: int = 5                  ## what is fast before this step only comes from the stand


## Every blow of a move, in order: [{"joint", "from", "hit", "to", "speed" (metres a second)}]. `hit` is the contact: fast, and nearly as far ahead as it gets.
static func blows(move: String) -> Array[Dictionary]:
	if _blows.has(move):
		return _blows[move]
	var out: Array[Dictionary] = []
	for joint: String in STRIKERS.get(move, []):
		if joint == "shot":
			out.append({"joint": "hand_r", "from": SHOT, "hit": SHOT, "to": SHOT, "speed": 0.0})
			continue
		var at := PackedVector3Array()
		var speed := PackedFloat32Array()
		for i in steps(move) + 1:
			at.append(point(pose(move, i / STEPS), joint))
			speed.append(at[i].distance_to(at[i - 1]) * STEPS if i > 0 else 0.0)
		var most := 0.0
		for i in range(LATE, speed.size()):
			most = maxf(most, speed[i])
		var i := LATE if joint != "hand_r" or move != "Spellcast_Shoot" else 1
		while i < speed.size():
			if speed[i] < most * FAST:
				i += 1
				continue
			var one := {"joint": joint, "from": i, "hit": i, "to": i, "speed": 0.0}
			var ahead := -INF
			while i < speed.size() and speed[i] >= most * FAST:
				one.to = i
				one.speed = maxf(one.speed, speed[i])
				ahead = maxf(ahead, at[i].z)
				i += 1
			while at[one.hit].z < ahead * 0.9:
				one.hit += 1
			if one.speed >= most * 0.75 and ahead > 0.3 and at[one.hit].z >= at[one.from].z * 0.9 and (out.is_empty() or joint != "hand_l"):
				out.append(one)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hit < b.hit)
	_blows[move] = out
	return out


## The first blow of a move, or {} if it has none.
static func blow(move: String) -> Dictionary:
	return blows(move)[0] if not blows(move).is_empty() else {}


## Where in a move a phase is: "loop" and "stun" are all of it; a blow has startup up to the contact, active while the weapon is fast, recovery after it.
static func moment(move: String, phase: String, t: float) -> float:
	var all := float(steps(move))
	var cut: Array[float] = [0.0, all, all, all]
	var hit := blow(move)
	if phase in PHASES and not hit.is_empty():
		cut = [0.0, hit.hit, minf(maxf(hit.to, hit.hit + 2.0), all), all]
	elif phase in PHASES:                                  # no blow in it: thirds
		cut = [0.0, all / 3.0, all * 2.0 / 3.0, all]
	var i := maxi(PHASES.find(phase), 0)
	return lerpf(cut[i], cut[i + 1], clampf(t, 0.0, 1.0)) / STEPS


## Metres in one loop of a walk or a run, x to its left, y ahead, for a body as it came (longer legs go further): move `t` on by way / stride and no foot slides. Below 0: backwards.
static func stride(move: String) -> Vector2:
	if not loops(move) or not (move.begins_with("Walk") or move.begins_with("Run")):
		return Vector2.ZERO
	var low := INF
	for i in steps(move):
		low = minf(low, point(pose(move, i / STEPS), "foot_l").y)
	var sum := Vector2.ZERO
	var counted := 0
	var was := pose(move, 0.0)
	for i in range(1, steps(move) + 1):
		var now := pose(move, i / STEPS)
		for joint: String in ["foot_l", "foot_r"]:
			if point(was, joint).y < low + 0.03 and point(now, joint).y < low + 0.03:      # this foot stands
				var way := point(was, joint) - point(now, joint)
				sum += Vector2(way.x, way.z)
				counted += 1
		was = now
	return sum / maxf(counted, 1.0) * steps(move)
