class_name RigBones
extends RefCounted
## The bones of one person: names, parents and rest places in metres, worked out from the body numbers of a look.
## Rest pose: standing, faces -Z, arms 50 degrees away from the sides. Every bone rests without rotation, so a pose is only rotations.

const NAMES: Array[String] = [
	"hips", "spine", "chest", "neck", "head",
	"clav_l", "uarm_l", "farm_l", "hand_l", "fing_l", "tips_l", "thumb_l",
	"clav_r", "uarm_r", "farm_r", "hand_r", "fing_r", "tips_r", "thumb_r",
	"thigh_l", "shin_l", "foot_l", "toes_l",
	"thigh_r", "shin_r", "foot_r", "toes_r",
]
const PARENTS: Array[int] = [-1, 0, 1, 2, 3, 2, 5, 6, 7, 8, 9, 8, 2, 12, 13, 14, 15, 16, 15, 0, 19, 20, 21, 0, 23, 24, 25]
enum { HIPS, SPINE, CHEST, NECK, HEAD,
	CLAV_L, UARM_L, FARM_L, HAND_L, FING_L, TIPS_L, THUMB_L,
	CLAV_R, UARM_R, FARM_R, HAND_R, FING_R, TIPS_R, THUMB_R,
	THIGH_L, SHIN_L, FOOT_L, TOES_L, THIGH_R, SHIN_R, FOOT_R, TOES_R, COUNT }

## The body the clips are written for, in metres.
const REF_HEIGHT: float = 1.78
const HIP_Y: float = 0.96
const THIGH: float = 0.43
const SHIN: float = 0.415
const ANKLE_Y: float = 0.085
const UPPER_ARM: float = 0.285
const FORE_ARM: float = 0.255
const SHOULDER_X: float = 0.185
const ARM_REST_DEG: float = 50.0
const BALL := Vector3(0, -0.085, -0.125)   ## from the ankle to the floor under the ball of the foot
const HEEL := Vector3(0, -0.085, 0.06)
const TOE := Vector3(0, -0.085, -0.20)
const FIST: float = 0.085                  ## from the wrist to the middle of the fist

var size: float = 1.0        ## height against the reference body
var leg: float = 1.0         ## leg length against the reference body
var arm: float = 1.0
var foot: float = 1.0
var hand: float = 1.0
var torso: float = 1.0
var wide: float = 1.0        ## shoulder width
var hip_y: float = HIP_Y
var offset := PackedVector3Array()   ## from the parent bone, at rest
var rest := PackedVector3Array()     ## place at rest, from the floor between the feet


static func arm_dir(side: float) -> Vector3:
	var a: float = deg_to_rad(ARM_REST_DEG)
	return Vector3(side * sin(a), -cos(a), 0.0)


## look keys used: height, legs, arms, shoulders, hands, feet, hips (all but height are 1.0 = the usual share)
static func make(look: Dictionary = {}) -> RigBones:
	var b := RigBones.new()
	b.size = float(look.get("height", REF_HEIGHT)) / REF_HEIGHT
	var share: float = look.get("legs", 1.0)
	b.leg = b.size * share
	b.torso = b.size * (1.0 - (share - 1.0) * 1.15)   # longer legs make a shorter torso, the height stays
	b.arm = b.size * float(look.get("arms", 1.0))
	b.wide = b.size * float(look.get("shoulders", 1.0))
	b.hand = b.size * float(look.get("hands", 1.0))
	b.foot = b.leg
	b.hip_y = HIP_Y * b.leg
	var t: float = b.torso
	var hip_x: float = 0.092 * b.size * float(look.get("hips", 1.0))
	b.offset.resize(COUNT)
	b.offset[HIPS] = Vector3(0, b.hip_y, 0)
	b.offset[SPINE] = Vector3(0, 0.10, 0) * t
	b.offset[CHEST] = Vector3(0, 0.15, 0) * t
	b.offset[NECK] = Vector3(0, 0.25, 0.012) * t
	b.offset[HEAD] = Vector3(0, 0.10 * t * float(look.get("neck", 1.0)), -0.012 * t)
	for side: float in [-1.0, 1.0]:
		var a: int = CLAV_L if side < 0.0 else CLAV_R
		var d: Vector3 = arm_dir(side)
		var clav := Vector3(side * 0.03 * t, 0.19 * t, 0.0)
		b.offset[a] = clav
		b.offset[a + 1] = Vector3(side * SHOULDER_X * b.wide, 0.195 * t, 0.012 * t) - clav
		b.offset[a + 2] = d * UPPER_ARM * b.arm
		b.offset[a + 3] = d * FORE_ARM * b.arm
		b.offset[a + 4] = d * 0.09 * b.hand
		b.offset[a + 5] = d * 0.042 * b.hand
		b.offset[a + 6] = (d * 0.025 + Vector3(0, 0, -0.028)) * b.hand
		var l: int = THIGH_L if side < 0.0 else THIGH_R
		b.offset[l] = Vector3(side * hip_x, -0.03 * b.leg, 0)
		b.offset[l + 1] = Vector3(0, -THIGH, 0) * b.leg
		b.offset[l + 2] = Vector3(0, -SHIN, 0) * b.leg
		b.offset[l + 3] = Vector3(0, -0.055, -0.125) * b.foot
	b.rest.resize(COUNT)
	for i in COUNT:
		b.rest[i] = b.offset[i] if PARENTS[i] < 0 else b.rest[PARENTS[i]] + b.offset[i]
	return b


## The middle between the shoulders, seen from the chest bone.
func shoulder_line() -> Vector3:
	return Vector3(0, 0.195 * torso, 0.012 * torso)
