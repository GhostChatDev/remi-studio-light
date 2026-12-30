class_name RigPlaces
extends RefCounted
## Where in a clip a few pictures must be taken so that they show its poses: the wind-up at its widest, the contact, the way out.
## Pictures at even places miss them: with two in a startup, one is the stance before it and one already the blow.
##   RigPlaces.of("sword_1", "startup", 2)  ->  [0.55, 0.82]
## Keys of the clip come first. Is there room for more, the longest way between two of them gets one in its middle.

const HOLD: float = 0.35             ## metres that all points together move: less is the same picture twice
const HEAD: int = 4
const LATE: float = 0.88             ## later in a startup the blow is already seen
## Chosen by eye, the best first: this blade goes round the body. Seen from the side its keys hide it (0.55) or lay it into the foe (0.82).
const BY_EYE: Dictionary = {"sword_2": {"startup": [0.42, 0.30, 0.62]}}


## n places 0..1 in a phase, in order.
static func of(clip: String, phase: String, n: int) -> PackedFloat32Array:
	var c := RigClips.find(clip)
	if c.kind == "loop" or n < 1:
		return PackedFloat32Array(range(n).map(func(i: int) -> float: return float(i) / n))
	var seen: Array = BY_EYE.get(clip, {}).get(phase, [])
	if n <= seen.size():
		seen = seen.slice(0, n)
		seen.sort()
		return PackedFloat32Array(seen)
	var from := 0.0 if c.kind == "stun" else float(maxi(RigClips.PHASES.find(phase), 0))
	# From the pose before the phase to the pose at its end; what lies between are the pictures.
	var at: Array[float] = [from]
	var keep: Array[float] = []                     # these are never left out
	for u in c.times:
		if u > from + 0.001 and u < from + 0.999:
			at.append(u)
	at.append(from + 1.0)
	var before := _before(c, from)
	if from == 1.0 and phase == "active":            # the contact, or the first moment of a jump
		keep.append(from)
		if c.strike == "":
			keep.append(from + 1.0)
	elif c.kind == "stun" and (c.air or _points(c, 1.0)[HEAD].y < 1.0):
		keep.append(1.0)                              # he does not come back to his feet: where he ends is a picture
	var shown: Array[float] = []
	for u in at:
		var last: float = shown[-1] if not shown.is_empty() else before
		var inner := u > from + 0.001 and u < from + 0.999
		if u in keep or (inner or (u == from and from == 2.0)) and _way(c, last, u) >= HOLD:
			shown.append(u)
	if keep.size() > 1 or c.kind == "stun":           # nothing just before the end that looks like it
		while shown.size() > 1 and shown[-1] in keep and not shown[-2] in keep and _way(c, shown[-2], shown[-1]) < HOLD:
			shown.remove_at(shown.size() - 2)
	while shown.size() > n:
		shown.remove_at(_least(c, shown, keep, before, from, phase))
	while shown.size() < n:
		shown.append(_middle(c, shown, from, phase))
		shown.sort()
	return PackedFloat32Array(shown.map(func(u: float) -> float: return snappedf(u - from, 0.0001)))


## The last pose of the phase before that is not only held.
static func _before(c: RigClips.Clip, from: float) -> float:
	var out := 0.0
	for u in c.times:
		if u < from - 0.001:
			out = u
	return out


## The picture that is missed least: in a startup the one nearest to the blow, else the one most like a neighbour.
static func _least(c: RigClips.Clip, shown: Array[float], keep: Array[float], before: float, from: float, phase: String) -> int:
	var best := -1
	var least := INF
	for i in shown.size():
		if shown[i] in keep and keep.size() < shown.size():
			continue
		var way := _way(c, shown[i], 1.0) if phase == "startup" else minf(_way(c, shown[i - 1] if i > 0 else before, shown[i]), _way(c, shown[i], shown[i + 1] if i < shown.size() - 1 else from + 1.0))
		if way < least:
			least = way
			best = i
	return best if best >= 0 else shown.size() - 1


## The middle of the longest way that no picture shows yet.
static func _middle(c: RigClips.Clip, shown: Array[float], from: float, phase: String) -> float:
	var ends: Array[float] = shown.duplicate()
	if not from in ends:
		ends.push_front(from)
	if not from + 1.0 in ends:
		ends.append(from + 1.0)
	var out := from + 0.5
	var most := -INF
	for i in ends.size() - 1:
		var u := (ends[i] + ends[i + 1]) * 0.5
		var way := _way(c, ends[i], ends[i + 1])
		if phase == "startup" and (u - from > LATE or _way(c, u, 1.0) < HOLD):
			way -= 1000.0                             # only if there is no other
		if way > most:
			most = way
			out = u
	return out


## How far hands, feet, head and the tip of a held blade are from one moment of a clip to the other, metres in sum.
static func _way(c: RigClips.Clip, u: float, v: float) -> float:
	var a := _points(c, u)
	var b := _points(c, v)
	var sum := 0.0
	for i in a.size():
		sum += a[i].distance_to(b[i])
	return sum


static var _pose: RigPose


static func _points(c: RigClips.Clip, u: float) -> PackedVector3Array:
	if _pose == null:
		_pose = RigPose.new(RigBones.make())
	var ch := PackedVector3Array()
	ch.resize(RigPose.COUNT)
	var n := clampi(int(u), 0, 2) if c.kind == "move" else 0
	RigClips.sample(c.id, RigClips.PHASES[n] if c.kind == "move" else c.kind, u - n, ch)
	_pose.solve(ch)
	var out := PackedVector3Array()
	for j: String in ["hand_l", "hand_r", "foot_l", "foot_r", "head"]:
		out.append(_pose.joint(j))
	out.append(out[1] + _pose.turn[RigBones.HAND_R] * Vector3.FORWARD * 0.6)
	return out
