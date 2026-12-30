class_name RigClips
extends RefCounted
## All motion clips. The key data stands in clips/*.gd; this file turns it into smooth curves and answers questions about it.
##
## A clip: {"kind": "loop"|"move"|"stun", "keys": [[when, changes, how], ...], "strike": joint, "stride": metres per loop, "air": true}
##   when     loop and stun: 0..1.  move: 0..1 startup, 1..2 active, 2..3 recovery
##   changes  the name of a pose in RigPoses.ALL, or a Dictionary that changes the key before it ("base": name starts afresh)
##   how      "" smooth, "hit" arrives at speed and stops dead, "hold" comes to rest here
## Keys of the changes (metres of the reference body, degrees x bow, y turn left, z lean left):
##   p r hips   s spine   c chest   h head against the world, hc head against the chest   F fists [left, right, fingers apart]
##   blade the way a held blade points, in the world, instead of hr
##   L R wrist against the line between the shoulders, chest frame   LW RW the same in the world   el er elbow direction   hl hr wrist angles
##   fl fr ball of the foot on the world floor   flh frh the same against the hips   tl tr foot turn   kl kr extra knee direction

const PHASES: Array[String] = ["startup", "active", "recovery"]
const CHANNEL: Dictionary[String, int] = {
	"p": RigPose.P, "r": RigPose.R, "s": RigPose.S, "c": RigPose.C, "hc": RigPose.H, "F": RigPose.G,
	"el": RigPose.LE, "er": RigPose.RE, "hl": RigPose.LR, "hr": RigPose.RR,
	"tl": RigPose.LT, "tr": RigPose.RT, "kl": RigPose.LK, "kr": RigPose.RK,
}
const HIT_SPEED: float = 1.7     ## how much faster than the mean a "hit" key is reached
const LEAD: float = 1.45         ## hips run ahead of the arms by this power in startup and recovery


class Clip:
	var id: String
	var kind: String
	var air: bool
	var strike: String
	var stride: float
	var times := PackedFloat32Array()
	var keys: Array[PackedVector3Array] = []
	var tan_in: Array[PackedVector3Array] = []
	var tan_out: Array[PackedVector3Array] = []


static var _data: Dictionary = {}
static var _ready_clips: Dictionary[String, Clip] = {}
static var _probe: RigPose


static func _raw() -> Dictionary:
	if _data.is_empty():
		for part: Dictionary in [RigClipsStand.ALL, RigClipsPunch.ALL, RigClipsKick.ALL, RigClipsMove.ALL, RigClipsArms.ALL, RigClipsHurt.ALL, RigClipsHold.ALL]:
			_data.merge(part)
	return _data


## Clips of a game's own, in the same form as clips/*.gd. A ready clip cannot be replaced, so no game changes the bodies of another.
static func add(clips: Dictionary) -> void:
	for id: String in clips:
		if not has(id):
			_data[id] = clips[id]


static func names() -> Array[String]:
	var out: Array[String] = []
	out.assign(_raw().keys())
	return out


static func has(clip: String) -> bool:
	return _raw().has(clip)


## "loop", "move" or "stun"
static func kind(clip: String) -> String:
	return find(clip).kind


## The phases a clip can be asked for.
static func phases(clip: String) -> Array[String]:
	var k: String = kind(clip)
	return PHASES if k == "move" else ([k] as Array[String])


## The joint that hits: "hand_l", "hand_r", "foot_l", "foot_r", "elbow_r", "knee_r", "shoulder_l", or "" if the clip is no blow.
static func striker(clip: String) -> String:
	return find(clip).strike


## Metres a body travels in one loop with feet that do not slide (0 = stands still, below 0 = backwards). Divide by it to drive t from the way.
static func stride(clip: String) -> float:
	return find(clip).stride


## How far in front of the body's middle the striking joint is at the first step of "active", metres. Bones of a look change it.
static func reach(clip: String, bones: RigBones = null) -> float:
	var at: Vector3 = strike_point(clip, bones)
	return -at.z


## The striking joint at the first step of "active": x to the right, y up, -z ahead, metres from the floor point.
static func strike_point(clip: String, bones: RigBones = null) -> Vector3:
	var c: Clip = find(clip)
	if c.strike == "":
		return Vector3.ZERO
	var pose: RigPose = _ref() if bones == null else RigPose.new(bones)
	var ch := PackedVector3Array()
	ch.resize(RigPose.COUNT)
	sample(clip, "active", 0.0, ch)
	pose.solve(ch)
	return pose.joint(c.strike)


## Makes every clip ready now, so that no first use costs time in a fight.
static func warm() -> void:
	for id: String in names():
		find(id)


static func find(clip: String) -> Clip:
	var c: Clip = _ready_clips.get(clip)
	if c == null:
		if not has(clip):
			push_error("RigClips: no clip named '%s'" % clip)
			clip = "idle"
		c = _compile(clip, _raw()[clip])
		_ready_clips[clip] = c
	return c


## Fills `out` (RigPose.COUNT channels) with the pose of a clip.
static func sample(clip: String, phase: String, t: float, out: PackedVector3Array) -> void:
	var c: Clip = find(clip)
	t = clampf(t, 0.0, 1.0)
	if c.kind != "move":
		_curve(c, t, 0, RigPose.COUNT, out)
	else:
		var n: int = maxi(PHASES.find(phase), 0)
		var ahead: float = t if n == 1 else 1.0 - pow(1.0 - t, LEAD)
		_curve(c, n + ahead, 0, RigPose.C, out)
		_curve(c, n + t, RigPose.C, RigPose.COUNT, out)
	if c.air:
		var hips: Basis = RigPose.angles(out[RigPose.R])
		var at: Vector3 = Vector3(0, RigBones.HIP_Y, 0) + out[RigPose.P]
		for i: int in [RigPose.LF, RigPose.RF]:
			out[i] = at + hips * out[i]
			out[i + 1] = RigPose.to_angles(hips * RigPose.angles(out[i + 1]))


static func _curve(c: Clip, u: float, first: int, last: int, out: PackedVector3Array) -> void:
	var times: PackedFloat32Array = c.times
	var i: int = clampi(times.bsearch(u, false) - 1, 0, times.size() - 2)
	var h: float = times[i + 1] - times[i]
	var x: float = clampf((u - times[i]) / h, 0.0, 1.0)
	var x2: float = x * x
	var x3: float = x2 * x
	var a: float = 2.0 * x3 - 3.0 * x2 + 1.0
	var b: float = (x3 - 2.0 * x2 + x) * h
	var d: float = 1.0 - a
	var e: float = (x3 - x2) * h
	var v0: PackedVector3Array = c.keys[i]
	var v1: PackedVector3Array = c.keys[i + 1]
	var m0: PackedVector3Array = c.tan_out[i]
	var m1: PackedVector3Array = c.tan_in[i + 1]
	for k in range(first, last):
		out[k] = v0[k] * a + m0[k] * b + v1[k] * d + m1[k] * e


static func _ref() -> RigPose:
	if _probe == null:
		_probe = RigPose.new(RigBones.make())
	return _probe


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


static func _compile(id: String, raw: Dictionary) -> Clip:
	var c := Clip.new()
	c.id = id
	c.kind = raw["kind"]
	c.air = raw.get("air", false)
	c.strike = raw.get("strike", "")
	c.stride = raw.get("stride", 0.0)
	var now: Dictionary = {}
	var hows: Array[String] = []
	for key: Array in raw["keys"]:
		var change: Variant = key[1]
		if change is String:
			now = (RigPoses.ALL[change] as Dictionary).duplicate()
		else:
			if (change as Dictionary).has("base"):
				now = (RigPoses.ALL[change["base"]] as Dictionary).duplicate()
			_change(now, change)
		c.times.append(key[0])
		c.keys.append(_channels(now, c.air))
		hows.append(key[2] if key.size() > 2 else "")
	if raw.get("halves", false):
		_second_half(c, hows)
	_tangents(c, hows)
	return c


## A new way to say the same thing (say "RW" after "R") replaces the old one.
static func _change(now: Dictionary, change: Dictionary) -> void:
	for k: String in change:
		if k == "base":
			continue
		for other: Array in [["hr", "blade"], ["L", "LW"], ["R", "RW"], ["h", "hc"], ["fl", "flh"], ["fr", "frh"]]:
			if k in other:
				now.erase(other[0])
				now.erase(other[1])
		now[k] = change[k]


## One pose as channels. World places of hands, head and feet are turned into the frame they are kept in.
static func _channels(now: Dictionary, air: bool) -> PackedVector3Array:
	var ch := PackedVector3Array()
	ch.resize(RigPose.COUNT)
	for k: String in now:
		if CHANNEL.has(k):
			ch[CHANNEL[k]] = _v(now[k])
	var pose: RigPose = _ref()
	pose.solve(ch)
	var chest: Basis = pose.turn[RigBones.CHEST]
	var back: Basis = chest.transposed()
	var line: Vector3 = pose.place[RigBones.CHEST] + chest * pose.bones.shoulder_line()
	for side: int in 2:
		var own: String = ["L", "R"][side]
		var to: int = RigPose.LH if side == 0 else RigPose.RH
		var sh := Vector3(RigBones.SHOULDER_X * (-1.0 if side == 0 else 1.0), 0, 0)
		var at: Vector3 = back * (_v(now[own + "W"]) - line) if now.has(own + "W") else _v(now[own])
		ch[to] = at - sh
	if now.has("h"):
		ch[RigPose.H] = RigPose.to_angles(back * RigPose.angles(_v(now["h"])))
	if now.has("blade"):
		ch[RigPose.RR] = _blade(pose, ch, _v(now["blade"]).normalized())
	var hips: Basis = pose.turn[0]
	for side: int in 2:
		var f: String = ["fl", "fr"][side]
		var i: int = RigPose.LF if side == 0 else RigPose.RF
		var in_hips: bool = now.has(f + "h")
		ch[i] = _v(now[f + "h"] if in_hips else now[f])
		if in_hips and not air:
			ch[i] = pose.hips_at + hips * ch[i]
			ch[i + 1] = RigPose.to_angles(hips * RigPose.angles(ch[i + 1]))
		elif air and not in_hips:
			ch[i] = hips.transposed() * (ch[i] - pose.hips_at)
			ch[i + 1] = RigPose.to_angles(hips.transposed() * RigPose.angles(ch[i + 1]))
	return ch


## Wrist angles that make the thumb side of the right fist, and so a blade, point along `way`.
static func _blade(pose: RigPose, ch: PackedVector3Array, way: Vector3) -> Vector3:
	ch[RigPose.RR] = Vector3.ZERO
	pose.solve(ch)
	var own: Vector3 = pose.turn[RigBones.FARM_R].transposed() * way
	var d: Vector3 = RigBones.arm_dir(1.0)
	var bend: float = asin(clampf(own.dot(d), -0.5, 0.94))
	var flat: Vector3 = own - d * own.dot(d)
	var twist: float = Vector3.FORWARD.signed_angle_to(flat, d) if flat.length() > 0.01 else 0.0
	return Vector3(0, rad_to_deg(bend), -rad_to_deg(twist))


## A walk is written for one step (times 0 up to 1); the other step is its mirror picture.
static func _second_half(c: Clip, hows: Array[String]) -> void:
	var n: int = c.times.size()
	for i in n:
		c.times[i] *= 0.5
	for i in n:
		var ch: PackedVector3Array = c.keys[i].duplicate()
		RigPose.mirror(ch)
		c.times.append(0.5 + c.times[i])
		c.keys.append(ch)
		hows.append(hows[i])
	c.times.append(1.0)
	c.keys.append(c.keys[0].duplicate())
	hows.append(hows[0])


static func _tangents(c: Clip, hows: Array[String]) -> void:
	var n: int = c.times.size()
	var loop: bool = c.kind == "loop"
	# angles go the short way from key to key, except a wanted full turn of the hips
	for i in range(1, n):
		for k: int in [RigPose.S, RigPose.C, RigPose.H, RigPose.LR, RigPose.RR, RigPose.LT, RigPose.RT]:
			c.keys[i][k] = near_turn(c.keys[i][k], c.keys[i - 1][k])
	for i in n:
		var ti := PackedVector3Array()
		var to := PackedVector3Array()
		ti.resize(RigPose.COUNT)
		to.resize(RigPose.COUNT)
		for k in RigPose.COUNT:
			var before := Vector3.ZERO
			var after := Vector3.ZERO
			if i > 0:
				before = (c.keys[i][k] - c.keys[i - 1][k]) / (c.times[i] - c.times[i - 1])
			elif loop:
				before = (c.keys[n - 1][k] - c.keys[n - 2][k]) / (c.times[n - 1] - c.times[n - 2])
			if i < n - 1:
				after = (c.keys[i + 1][k] - c.keys[i][k]) / (c.times[i + 1] - c.times[i])
			elif loop:
				after = (c.keys[1][k] - c.keys[0][k]) / (c.times[1] - c.times[0])
			var m := Vector3(_slope(before.x, after.x), _slope(before.y, after.y), _slope(before.z, after.z))
			ti[k] = m
			to[k] = m
			if hows[i] == "hit":
				ti[k] = before * HIT_SPEED
				to[k] = Vector3.ZERO
			elif hows[i] == "hold":
				ti[k] = Vector3.ZERO
				to[k] = Vector3.ZERO
		c.tan_in.append(ti)
		c.tan_out.append(to)


## Slope that never lets the curve swing past its keys (harmonic mean).
static func _slope(a: float, b: float) -> float:
	return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)


static func near_turn(v: Vector3, to: Vector3) -> Vector3:
	return v - ((v - to) / 360.0).round() * 360.0
