class_name PntFrogHold
extends RefCounted
## What his pencil may not go through: his head with its eyes, his trunk and his thighs. The solver asks it to keep the shaft out, the tests ask it in every step.
##   PntFrogHold.pokes(solve)          {"head": 0.012, ...}   how deep the shaft is in him, body heights; empty: nowhere

const R: float = 0.036                     # half the thickness of the pencil (pnt_frog.R)
const STEP: float = 0.045                  # body heights from one place of the shaft that is looked at to the next
const HAND: float = 0.030                  # half the thickness of his palm
const DULL: float = 0.10                   # the last bit before the point is thin
## bone -> balls that are not quite round: [middle, how far they go], as he is modelled (pnt_frog.py), at rest
const BALLS: Dictionary = {
	"head": [[Vector3(0, 0.765, 0.010), Vector3(0.222, 0.130, 0.180)], [Vector3(0, 0.712, 0.018), Vector3(0.252, 0.093, 0.196)], [Vector3(0, 0.742, 0.130), Vector3(0.150, 0.078, 0.088)],
		[Vector3(0.130, 0.882, 0.030), Vector3(0.090, 0.090, 0.104)], [Vector3(-0.130, 0.882, 0.030), Vector3(0.090, 0.090, 0.104)]],
	"chest": [[Vector3(0, 0.525, 0.0), Vector3(0.096, 0.080, 0.080)]],
	"belly": [[Vector3(0, 0.415, 0.016), Vector3(0.126, 0.118, 0.115)]],
	"hips": [[Vector3(0, 0.350, -0.006), Vector3(0.115, 0.078, 0.100)]],
}
const RODS: Dictionary = {"thigh_l": ["shin_l", 0.072, 0.045], "thigh_r": ["shin_r", 0.072, 0.045], "shin_l": ["foot_l", 0.045, 0.026], "shin_r": ["foot_r", 0.045, 0.026]}      # to which joint, how thick at both ends


## The worst place of the shaft against one bone: [how deep, which way out]. 0 or less: it does not touch.
static func against(s: PntSolve, bone: String, at: Vector3, way: Vector3, from: float, to: float) -> Array:
	var b: int = s.fig.id[bone]
	var out := [-INF, Vector3.UP]
	if BALLS.has(bone):
		out = in_balls(bone, s.fig.at[b], s.spot[b], s.turn[b], at + way * from, at + way * to)
	elif RODS.has(bone):
		var a := s.spot[b]
		var e: Vector3 = s.spot[s.fig.id[RODS[bone][0]]]
		var two := Geometry3D.get_closest_points_between_segments(a, e, at + way * from, at + way * to)
		var u := (two[0] - a).length() / maxf((e - a).length(), 0.001)
		var d := two[1] - two[0]
		out = [R + lerpf(RODS[bone][1], RODS[bone][2], u) - d.length(), d.normalized() if d.length() > 0.001 else Vector3.BACK]
	return out


## A rod from a to b, r thick, against the balls of one bone: [how deep, which way out, which part of the rod]. rest: where the bone is at rest.
static func in_balls(bone: String, rest: Vector3, spot: Vector3, turn: Basis, a: Vector3, b: Vector3, r: float = R) -> Array:
	var out := [-INF, Vector3.UP, 0.0]
	var home := turn.inverse()
	var n := maxi(ceili(a.distance_to(b) / STEP), 1)
	var la := home * (a - spot)
	var lb := home * (b - spot)
	for ball: Array in BALLS[bone]:
		var mid: Vector3 = ball[0] - rest
		var far: Vector3 = ball[1]
		var most := maxf(far.x, maxf(far.y, far.z)) + r
		for i in n + 1:
			var l := la.lerp(lb, i / float(n)) - mid
			if l.length_squared() > most * most:
				continue
			var u := l / far
			var k := u.length()
			var g := u / far
			var deep := r - k * (k - 1.0) / maxf(g.length(), 0.001)
			if deep > out[0]:
				out = [deep, (turn * g.normalized()).normalized() if g.length() > 0.01 else Vector3.BACK, i / float(n)]
	return out


## What between() needs of one step: where his head, his chest, the shaft and both hands are.
static func now(s: PntFrogSolve) -> Dictionary:
	var w: int = s.fig.id.weapon
	var out := {"a": s.spot[w] + s.weapon_way * (s.fig.weapon_ends().x * s.size[w]), "b": s.spot[w] + s.weapon_way * (s.fig.weapon_ends().y * s.size[w] - DULL), "l": s._palm("l"), "r": s._palm("r")}
	for bone: String in ["head", "chest"]:
		var b: int = s.fig.id[bone]
		out[bone] = [s.spot[b], s.turn[b], s.fig.at[b]]
	return out


## He looks the other way since then: the same picture, counted from his new front.
static func mirrored(one: Dictionary) -> Dictionary:
	var out := {}
	var m := Vector3(-1, 1, 1)
	for k: String in one:
		if one[k] is Vector3:
			out[k] = one[k] * m
		elif one[k] is bool:
			out[k] = one[k]
		else:
			var t: Basis = one[k][1]
			out[k] = [one[k][0] * m, Basis(t.x * Vector3(1, -1, -1), t.y * m, t.z * m), one[k][2]]
	return out


## From one step to the next the shaft and his hands go straight, and on that way they are not in his head or chest either. Looked at in n places between.
## {"shaft head": [how deep, at which part of the way, which way out, which part of the shaft], "l head": ..., "r chest": ...}, only what is deeper than `much`.
static func between(was: Dictionary, is_: Dictionary, much: float = 0.0, n: int = 8, bones: Array = ["head", "chest"], what: Array = ["shaft", "l", "r"]) -> Dictionary:
	var out := {}
	for bone: String in bones:
		var a: Array = was[bone]
		var b: Array = is_[bone]
		var qa := (a[1] as Basis).orthonormalized().get_rotation_quaternion()
		var qb := (b[1] as Basis).orthonormalized().get_rotation_quaternion()
		var sa := (a[1] as Basis).get_scale()
		var sb := (b[1] as Basis).get_scale()
		for i in range(1, n + 2):
			var u := i / (n + 1.0)
			var turn := Basis(qa.slerp(qb, u)) * Basis.from_scale(sa.lerp(sb, u))
			var spot := (a[0] as Vector3).lerp(b[0], u)
			for thing: String in what:
				var one: Array
				if thing == "shaft":
					# it turns round, it does not get shorter
					var way := (was.b - was.a as Vector3).normalized().slerp((is_.b - is_.a as Vector3).normalized(), u) if (was.b - was.a as Vector3).normalized().dot((is_.b - is_.a as Vector3).normalized()) > -0.99 else (is_.b - is_.a as Vector3).normalized()
					var grip: float = clampf((was.r - was.a as Vector3).length() / (was.b - was.a as Vector3).length(), 0.0, 1.0)
					var grip_: float = clampf((is_.r - is_.a as Vector3).length() / (is_.b - is_.a as Vector3).length(), 0.0, 1.0)
					var long := lerpf((was.b - was.a as Vector3).length(), (is_.b - is_.a as Vector3).length(), u)
					var hand := (was.a as Vector3).lerp(was.b, grip).lerp((is_.a as Vector3).lerp(is_.b, grip_), u)
					var butt := hand - way * long * lerpf(grip, grip_, u)
					one = in_balls(bone, a[2], spot, turn, butt, butt + way * long)
				else:
					var at := (was[thing] as Vector3).lerp(is_[thing], u)
					one = in_balls(bone, a[2], spot, turn, at, at, HAND)
				var name := thing + " " + bone
				if one[0] > much and one[0] > (out[name][0] if out.has(name) else 0.0):
					out[name] = [snappedf(one[0], 0.001), u, one[1], one[2]]
	return out


## Where the shaft goes through him now. The hands and the shoulder it lies on don't count: there he holds it.
static func pokes(s: PntFrogSolve, much: float = 0.0) -> Dictionary:
	var w: int = s.fig.id.weapon
	var ends := s.fig.weapon_ends() * s.size[w]
	var way := s.weapon_way
	var out := {}
	for bone: String in BALLS.keys() + RODS.keys():
		var one := against(s, bone, s.spot[w], way, ends.x, ends.y - DULL)
		if one[0] > much:
			out[bone] = snappedf(one[0], 0.001)
	return out


## What of his face nothing may hide: the dark of both eyes and three places along his mouth. [name, at rest, which way it looks, how large], all of his head.
const FACE: Array = [["eye_l", Vector3(0.146, 0.893, 0.120), Vector3(0.22, 0.0, 0.97), 0.056], ["eye_r", Vector3(-0.146, 0.893, 0.120), Vector3(-0.22, 0.0, 0.97), 0.056],
	["mouth", Vector3(0.0, 0.692, 0.212), Vector3(0.0, 0.0, 1.0), 0.022], ["mouth_l", Vector3(0.088, 0.712, 0.192), Vector3(0.40, 0.0, 0.92), 0.022], ["mouth_r", Vector3(-0.088, 0.712, 0.192), Vector3(-0.40, 0.0, 0.92), 0.022]]
const LOOKS: float = 0.20                      # so far it has to look at us to be seen


## His face in the picture: [[name, middle, how large, how near], ...], only what looks at us. In the picture x is ahead and y is up, body heights.
static func face(s: PntSolve) -> Array:
	var b: int = s.fig.id.head
	var turn := s.turn[b].orthonormalized()
	var out := []
	for one: Array in FACE:
		if (turn * (one[2] as Vector3)).z < LOOKS:
			continue
		var at := s.spot[b] + s.turn[b] * ((one[1] as Vector3) - s.fig.at[b])
		out.append([one[0], PntSolve.seen(at) * Vector2(1, -1), float(one[3]), at.z])
	return out


## What of his face the pencil hides in this picture: {"eye_r": how much of it is hidden, body heights}. Empty: his face is free.
static func covers(s: PntFrogSolve, much: float = 0.0) -> Dictionary:
	var w: int = s.fig.id.weapon
	var ends := s.fig.weapon_ends() * s.size[w]
	return hides(face(s), s.spot[w] + s.weapon_way * ends.x, s.spot[w] + s.weapon_way * ends.y, much)


static func hides(face_: Array, a: Vector3, b: Vector3, much: float = 0.0) -> Dictionary:
	var out := {}
	var pa := PntSolve.seen(a) * Vector2(1, -1)
	var pb := PntSolve.seen(b) * Vector2(1, -1)
	var long := pa.distance_to(pb)
	for one: Array in face_:
		var near := Geometry2D.get_closest_point_to_segment(one[1], pa, pb)
		var u := near.distance_to(pa) / maxf(long, 0.001)
		if lerpf(a.z, b.z, u) + R < one[3]:              # behind it
			continue
		var deep: float = R + float(one[2]) - near.distance_to(one[1])
		if deep > much:
			out[one[0]] = snappedf(deep, 0.001)
	return out
