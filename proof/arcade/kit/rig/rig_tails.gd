class_name RigTails
extends RefCounted
## Loose parts that follow late: coat tails, belt ends, scarf, long hair. Each is a chain of extra bones after the body bones.
## A chain is pulled down by its weight, dragged by the movement of the body, kept in shape by its stiffness and pushed out of the legs.

const PULL: float = 0.0042           ## weight, metres per step and step
const DRAG: float = 0.90             ## share of the speed that stays after a step

class Chain:
	var name: String
	var parent: int
	var points := PackedVector3Array()   ## rest places from the floor point, one more than bones
	var stiff: float = 0.1
	var clear: float = 0.035             ## metres its end keeps from the floor
	var thigh: float = 0.105             ## metres it keeps from the middle of a thigh and of a shin
	var shin: float = 0.085
	var first: int = 0                   ## index of its first bone
	var tips := PackedVector3Array()     ## world place of each bone's end, now and one step before
	var old := PackedVector3Array()


## The chains a look asks for.
static func plan(look: Dictionary, b: RigBones) -> Array[Chain]:
	var out: Array[Chain] = []
	var k: float = b.size
	var hip: Vector3 = b.rest[0]
	var wide: float = float(look.get("hips", 1.0)) * k * (1.0 + 0.3 * float(look.get("belly", 0.0)))
	var tails: float = look.get("coat", 0.0)
	if tails > 0.0:
		for i in 4:
			var a: float = [-2.05, -0.55, 0.55, 2.05][i]     # around the back, 0 = straight behind
			var from: Vector3 = hip + Vector3(sin(a) * 0.170 * wide, 0.03 * k, cos(a) * 0.135 * k)
			var out_way := Vector3(sin(a) * 0.16, -1.0, cos(a) * 0.16)
			_add(out, "coat%d" % i, 0, from, out_way, tails * b.leg, 2, 0.10)
	if look.get("belt_ends", 0.0) > 0.0:
		for side: float in [-1.0, 1.0]:
			var from: Vector3 = hip + Vector3((0.035 + side * 0.022) * k, 0.035 * k, -(0.125 + 0.115 * float(look.get("belly", 0.0))) * k * float(look.get("belt_out", 1.0)))
			_add(out, "belt%d" % int(side), 0, from, Vector3(side * 0.18, -1.0, -0.12), float(look["belt_ends"]) * k, 2, 0.05)
	var hair: float = look.get("hair_long", 0.0)
	if hair > 0.0:
		var h: float = k * float(look.get("head", 1.0))
		var from: Vector3 = b.rest[RigBones.HEAD] + Vector3(0, 0.190, 0.085) * h
		_add(out, "hair", RigBones.HEAD, from, Vector3(0, -0.75, 0.55), hair * k, 3, 0.05)
	var scarf: float = look.get("scarf", 0.0)
	if scarf > 0.0:
		for side: float in [-1.0, 1.0]:
			var from: Vector3 = b.rest[RigBones.NECK] + Vector3(side * 0.035, -0.015, 0.085) * k
			_add(out, "scarf%d" % int(side), RigBones.CHEST, from, Vector3(side * 0.12, -0.8, 0.6), scarf * k, 3, 0.02)
	var at: int = RigBones.COUNT
	for c: Chain in out:
		if c.name.begins_with("coat"):                        # the hem is wider than its chains
			c.clear = 0.10
			if tails > 0.4:                                   # a long sheet must go around a bent knee
				c.thigh = 0.125
				c.shin = 0.180
		c.first = at
		at += c.points.size() - 1
	return out


static func _add(out: Array[Chain], id: String, parent: int, from: Vector3, way: Vector3, long: float, n: int, stiff: float) -> void:
	var c := Chain.new()
	c.name = id
	c.parent = parent
	c.stiff = stiff
	for i in n + 1:
		c.points.append(from + way.normalized() * long * i / n)
	c.tips.resize(n)
	c.old.resize(n)
	out.append(c)


## Puts a chain at rest behind the body, after a cut or at the start.
static func rest(c: Chain, pose: RigPose, world: Transform3D) -> void:
	var t: Basis = pose.turn[c.parent]
	for i in c.tips.size():
		c.tips[i] = world * (pose.place[c.parent] + t * (c.points[i + 1] - pose.bones.rest[c.parent]))
		c.old[i] = c.tips[i]


## One step of a chain; writes the bones into the skeleton.
static func step(c: Chain, pose: RigPose, world: Transform3D, skeleton: Skeleton3D) -> void:
	var parent: Basis = world.basis * pose.turn[c.parent]
	var a: Vector3 = world * (pose.place[c.parent] + pose.turn[c.parent] * (c.points[0] - pose.bones.rest[c.parent]))
	var floor_y: float = world.origin.y + c.clear
	var on_legs: bool = c.parent == RigBones.HIPS
	for i in c.tips.size():
		var rest_way: Vector3 = c.points[i + 1] - c.points[i]
		var long: float = rest_way.length()
		var tip: Vector3 = c.tips[i]
		var next: Vector3 = tip + ((tip - c.old[i]) * DRAG).limit_length(0.25) + Vector3(0, -PULL, 0)
		next = next.lerp(a + parent * rest_way, c.stiff)
		if on_legs:
			for l: int in [RigBones.THIGH_L, RigBones.THIGH_R]:
				next = _out_of(next, world * pose.place[l], world * pose.place[l + 1], c.thigh * pose.bones.size)
				if i > 0:
					next = _out_of(next, world * pose.place[l + 1], world * pose.place[l + 2], c.shin * pose.bones.size)
		next = a + (next - a).normalized() * long
		if next.y < floor_y:
			next = _along_floor(a, next, long, floor_y)
		c.old[i] = tip
		c.tips[i] = next
		var turn := Quaternion((parent * rest_way).normalized(), (next - a).normalized())
		var own: Basis = Basis(turn) * parent
		skeleton.set_bone_pose_rotation(c.first + i, (parent.transposed() * own).get_rotation_quaternion())
		parent = own
		a = next


## A piece that would stick into the floor lies on it instead, at its full length.
static func _along_floor(a: Vector3, next: Vector3, long: float, floor_y: float) -> Vector3:
	var down: float = clampf(a.y - floor_y, -long, long)
	var flat := Vector3(next.x - a.x, 0, next.z - a.z)
	flat = flat.normalized() if flat.length() > 0.001 else Vector3.BACK
	return a + flat * sqrt(long * long - down * down) - Vector3(0, down, 0)


static func _out_of(p: Vector3, a: Vector3, b: Vector3, r: float) -> Vector3:
	var ab: Vector3 = b - a
	var q: Vector3 = a + ab * clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var d: Vector3 = p - q
	var l: float = d.length()
	return p if l >= r or l < 0.0001 else q + d * (r / l)
