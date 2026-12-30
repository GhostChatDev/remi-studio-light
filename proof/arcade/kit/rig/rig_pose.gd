class_name RigPose
extends RefCounted
## Turns one pose (18 small vectors, "channels") into rotations of all bones: spine from angles, arms and legs with two-bone IK.
## Works without nodes, so rules, tests and pictures can all ask where a fist is.
## Angles in a pose are degrees: x = bow forward, y = turn to the body's own left, z = lean to its own left.

enum { P, R, S, C, H,        ## hips place, hips turn, spine, chest, head (against the chest)
	LH, LE, LR, RH, RE, RR,  ## hand from its own shoulder (chest frame), elbow direction, wrist (bend, side, twist)
	LF, LT, LK, RF, RT, RK,  ## ball of the foot from the floor middle, foot turn, extra knee direction (hips frame)
	G, COUNT }               ## fists: left 0..1, right 0..1, fingers apart 0..1

const ARM_MAX: float = 0.985         ## share of the full length: a limb is never locked dead straight
const LEG_MAX: float = 0.992
const FOLD_DEG: float = 32.0         ## smallest angle between the two halves of a limb
const HEAD_YAW: float = 78.0
const HEAD_PITCH: float = 55.0
const B := preload("res://kit/rig/rig_bones.gd")

var bones: RigBones
var local: Array[Quaternion] = []    ## rotation of each bone against its parent
var place := PackedVector3Array()    ## place of each bone, from the floor point of the body
var turn: Array[Basis] = []          ## rotation of each bone, from the body
var hips_at := Vector3.ZERO
var over: float = 0.0                ## how far a hand or foot missed its goal in this pose, metres
var _rest_arm: Array[Basis] = []     ## frames that undo the rest direction of an arm
var _rest_leg: Basis


func _init(b: RigBones) -> void:
	bones = b
	local.resize(B.COUNT)
	turn.resize(B.COUNT)
	place.resize(B.COUNT)
	for side: float in [-1.0, 1.0]:
		var d: Vector3 = B.arm_dir(side)
		_rest_arm.append(_frame(d, d.cross(Vector3.BACK)).transposed())
	_rest_leg = _frame(Vector3.DOWN, Vector3.RIGHT).transposed()
	for i in B.COUNT:
		local[i] = Quaternion.IDENTITY
		turn[i] = Basis.IDENTITY


static func angles(v: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(-v.x), deg_to_rad(v.y), deg_to_rad(v.z)))


static func to_angles(b: Basis) -> Vector3:
	var e: Vector3 = b.get_euler()
	return Vector3(-rad_to_deg(e.x), rad_to_deg(e.y), rad_to_deg(e.z))


static func _frame(along: Vector3, hinge: Vector3) -> Basis:
	return Basis(along, hinge, along.cross(hinge))


## Swaps left and right of a pose, for a fighter who stands the other way round.
static func mirror(ch: PackedVector3Array) -> void:
	for i: int in [P, LE, RE, LH, RH, LF, RF, LK, RK]:
		ch[i].x = -ch[i].x
	for i: int in [R, S, C, H, LT, RT]:
		ch[i] = Vector3(ch[i].x, -ch[i].y, -ch[i].z)
	for i: int in [LH, LE, LR, LF, LT, LK]:
		var j: int = i + 3
		var keep: Vector3 = ch[i]
		ch[i] = ch[j]
		ch[j] = keep
	ch[G] = Vector3(ch[G].y, ch[G].x, ch[G].z)


func solve(ch: PackedVector3Array) -> void:
	over = 0.0
	var hips: Basis = angles(ch[R])
	hips_at = bones.offset[0] + ch[P] * bones.leg
	place[0] = hips_at
	turn[0] = hips
	local[0] = hips.get_rotation_quaternion()
	var b: Basis = _bend(B.SPINE, hips, angles(ch[S]))
	var chest: Basis = _bend(B.CHEST, b, angles(ch[C]))
	var h: Vector3 = ch[H]
	h = Vector3(clampf(h.x, -HEAD_PITCH, HEAD_PITCH), clampf(h.y, -HEAD_YAW, HEAD_YAW), clampf(h.z, -35.0, 35.0))
	b = _bend(B.NECK, chest, angles(h * 0.45))
	_bend(B.HEAD, b, angles(h * 0.55))
	_arm(0, B.CLAV_L, -1.0, chest, ch[LH], ch[LE], ch[LR], ch[G].x, ch[G].z)
	_arm(1, B.CLAV_R, 1.0, chest, ch[RH], ch[RE], ch[RR], ch[G].y, ch[G].z)
	_leg(B.THIGH_L, hips, ch[LF], ch[LT], ch[LK])
	_leg(B.THIGH_R, hips, ch[RF], ch[RT], ch[RK])


## Sets a bone by its rotation against the parent; gives back its rotation from the body.
func _bend(i: int, parent: Basis, own: Basis) -> Basis:
	var p: int = B.PARENTS[i]
	place[i] = place[p] + parent * bones.offset[i]
	local[i] = own.get_rotation_quaternion()
	turn[i] = parent * own
	return turn[i]


func _arm(side_i: int, a: int, side: float, chest: Basis, hand: Vector3, pole: Vector3, wrist: Vector3, fist: float, apart: float) -> void:
	var goal: Vector3 = place[B.CHEST] + chest * (Vector3(side * B.SHOULDER_X * bones.wide, 0, 0) + bones.shoulder_line() + hand * bones.arm)
	# the shoulder blade goes along: up with a high hand, forward with a far hand
	var lift: float = clampf(hand.y * 1.7 + 0.12, 0.0, 0.75) * 0.75
	var out: float = clampf(-hand.z * 0.95 - 0.1, -0.25, 0.42)
	var clav: Basis = _bend(a, chest, Basis.from_euler(Vector3(0, side * out, side * lift)))
	var from: Vector3 = place[a] + clav * bones.offset[a + 1]
	var l1: float = B.UPPER_ARM * bones.arm
	var l2: float = B.FORE_ARM * bones.arm
	var hinge: Vector3 = _reach(from, goal, chest * pole, l1, l2, ARM_MAX)
	var rest: Basis = _rest_arm[side_i]
	var upper: Basis = _frame(_u, hinge) * rest
	var fore: Basis = _frame(_v, hinge) * rest
	var d: Vector3 = B.arm_dir(side)
	var twist: float = deg_to_rad(-side * wrist.z)
	place[a + 1] = from
	turn[a + 1] = upper
	local[a + 1] = (clav.transposed() * upper).get_rotation_quaternion()
	place[a + 2] = from + _u * l1
	var fore_t: Basis = fore * Basis(d, twist * 0.55)
	turn[a + 2] = fore_t
	local[a + 2] = (upper.transposed() * fore_t).get_rotation_quaternion()
	var across: Vector3 = d.cross(Vector3.BACK)
	var own := Basis(d, twist * 0.45) * Basis(Vector3.BACK, deg_to_rad(-side * wrist.x)) * Basis(across, deg_to_rad(wrist.y))
	var hb: Basis = _bend(a + 3, fore_t, own)
	var curl: float = -side * fist
	var fb: Basis = _bend(a + 4, hb, Basis(Vector3.BACK, curl * 1.5 - side * 0.12))
	_bend(a + 5, fb, Basis(Vector3.BACK, curl * 1.75 - side * 0.15))
	_bend(a + 6, hb, Basis(d, -side * (fist * 0.95 - apart * 0.5)) * Basis(across, fist * 0.35 - 0.1))


var _u := Vector3.DOWN    ## direction of the upper half after _reach
var _v := Vector3.DOWN    ## direction of the lower half


## Two-bone IK: fills _u and _v, gives back the hinge direction. `pole` is where the elbow or knee should point.
func _reach(from: Vector3, goal: Vector3, pole: Vector3, l1: float, l2: float, most: float) -> Vector3:
	var way: Vector3 = goal - from
	var full: float = way.length()
	var least: float = sqrt(l1 * l1 + l2 * l2 - 2.0 * l1 * l2 * cos(deg_to_rad(FOLD_DEG)))
	var d: float = clampf(full, least, (l1 + l2) * most)
	over = maxf(over, full - d)
	var dir: Vector3 = way / full if full > 0.001 else Vector3.DOWN
	var perp: Vector3 = pole - dir * pole.dot(dir)
	if perp.length_squared() < 0.0004:
		perp = Vector3.UP - dir * dir.y + Vector3(0.001, 0, 0)
	perp = perp.normalized()
	var c: float = clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	_u = dir * c + perp * sqrt(1.0 - c * c)
	_v = ((dir * d - _u * l1) / l2).normalized()
	return dir.cross(perp)


func _leg(l: int, hips: Basis, ball: Vector3, foot_turn: Vector3, knee: Vector3) -> void:
	var from: Vector3 = place[0] + hips * bones.offset[l]
	var foot: Basis = angles(foot_turn)
	var goal: Vector3 = ball * bones.leg - foot * (B.BALL * bones.foot)
	# neither heel nor toes go under the floor
	var toe_up: float = clampf(foot_turn.x, 0.0, 60.0) * (1.0 - smoothstep(0.03, 0.12, ball.y))
	var toes: Vector3 = foot * (Vector3(0, -0.055, -0.125) + Basis(Vector3.RIGHT, deg_to_rad(toe_up)) * Vector3(0, -0.03, -0.075))
	var low: float = goal.y + minf(minf((foot * B.HEEL).y, (foot * B.BALL).y), toes.y) * bones.foot
	if low < 0.0:
		goal.y -= low
	var pole: Vector3 = hips * (Vector3(0, 0.35, -1.0) + knee) + foot * Vector3(0, 0, -0.8)
	var l1: float = B.THIGH * bones.leg
	var l2: float = B.SHIN * bones.leg
	var hinge: Vector3 = _reach(from, goal, pole, l1, l2, LEG_MAX)
	var thigh: Basis = _frame(_u, hinge) * _rest_leg
	var shin: Basis = _frame(_v, hinge) * _rest_leg
	place[l] = from
	turn[l] = thigh
	local[l] = (hips.transposed() * thigh).get_rotation_quaternion()
	place[l + 1] = from + _u * l1
	turn[l + 1] = shin
	local[l + 1] = (thigh.transposed() * shin).get_rotation_quaternion()
	place[l + 2] = place[l + 1] + _v * l2
	turn[l + 2] = foot
	local[l + 2] = (shin.transposed() * foot).get_rotation_quaternion()
	_bend(l + 3, foot, Basis(Vector3.RIGHT, deg_to_rad(toe_up)))


## Place of a named joint, from the floor point of the body, metres. "knee_l", "elbow_r" and so on work too.
func joint(id: String) -> Vector3:
	match id:
		"hand_l": return place[B.HAND_L] + turn[B.HAND_L] * (B.arm_dir(-1.0) * B.FIST * bones.hand)
		"hand_r": return place[B.HAND_R] + turn[B.HAND_R] * (B.arm_dir(1.0) * B.FIST * bones.hand)
		"foot_l": return place[B.TOES_L]
		"foot_r": return place[B.TOES_R]
		"head": return place[B.HEAD] + turn[B.HEAD] * Vector3(0, 0.10, -0.01) * bones.size
		"chest": return place[B.CHEST] + turn[B.CHEST] * Vector3(0, 0.10, 0) * bones.size
		"hips": return place[0]
		"elbow_l": return place[B.FARM_L]
		"elbow_r": return place[B.FARM_R]
		"knee_l": return place[B.SHIN_L]
		"knee_r": return place[B.SHIN_R]
		"shoulder_l": return place[B.UARM_L]
		"shoulder_r": return place[B.UARM_R]
	var i: int = B.NAMES.find(id)
	return place[i] if i >= 0 else place[0]


## Angle inside an elbow or knee: 180 is straight.
func fold(upper: int) -> float:
	return rad_to_deg((place[upper] - place[upper + 1]).angle_to(place[upper + 2] - place[upper + 1]))


## The lowest point of a foot (heel, ball, toes), metres from the floor.
func sole(foot_bone: int) -> float:
	var at: Vector3 = place[foot_bone]
	var t: Basis = turn[foot_bone]
	var f: float = bones.foot
	var toes: Vector3 = place[foot_bone + 1] + turn[foot_bone + 1] * (B.TOE - B.BALL + Vector3(0, -0.03, 0)) * f
	return minf(minf((at + t * B.HEEL * f).y, (at + t * B.BALL * f).y), toes.y)
