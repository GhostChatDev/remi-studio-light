class_name PntBeats
extends RefCounted
## What plays on over a move, although the actor is already doing the next thing: the deep crouch of a landing, the brake at the end of a run.
## And the weight of the weapon: outside a blow it never turns faster than an arm could turn it. PntMoves asks it in every step.

const TURN: float = 8.0                    # degrees a step the weapon turns at most, outside blows
const TURN_ROLL: float = 12.0              # in a roll
const TURN_LAZY: float = 3.6               # when she brings it round again in a quiet moment
const LATE: int = 3                        # steps the arms come after the body
const LET_GO: int = 4                      # steps in which a beat ends when he runs on or strikes
const HAND_OFF: float = 0.12              # of the way from the shaft to its own place the far hand goes in one step
const LOW_WAY: Vector3 = Vector3(0.55, -0.42, 0.72)      # over this place the weapon goes from one side to the other: low, past the hips, on our side

var pose: PackedFloat32Array = []          # what the beat pulls towards
var power: float = 0.0
var times: Vector3i = Vector3i(3, 4, 13)   # steps down into it, held, up again
var t: int = -1                            # -1: none
var arm: Vector3 = Vector3.ZERO            # where the weapon points now
var speed: float = 0.0                     # degrees a step
var both: float = -1.0                     # how much the far hand holds the shaft now
var _over: bool = false                    # it goes over LOW_WAY
var _gone: int = 0


func begin(to: PackedFloat32Array, strong: float, long: Vector3i) -> void:
	pose = to
	power = strong
	times = long
	t = 0
	_gone = 0


func drop() -> void:
	t = -1


func plays() -> bool:
	return t >= 0


## How deep he is in it, `late` steps ago: quickly down, held, slowly up and a little over it.
func amount(late: int = 0) -> float:
	var s := t - late
	if t < 0 or s <= 0:
		return 0.0
	var out := 1.0
	if s < times.x:
		out = 1.0 - pow(1.0 - float(s) / times.x, 1.6)
	elif s > times.x + times.y:
		var x := float(s - times.x - times.y) / times.z
		if x >= 1.0:
			return 0.0
		var k := minf(x / 0.78, 1.0)
		out = 1.0 - k * k * (3.0 - 2.0 * k) - 0.07 * sin(PI * clampf((x - 0.62) / 0.38, 0.0, 1.0))
	return out * power * (1.0 - float(_gone) / LET_GO)


## Over the pose of this step. free: he already runs, so the beat lets go. legs: his feet are his own.
func lay(p: PackedFloat32Array, free: bool, legs: bool, running: bool) -> void:
	if t < 0:
		return
	if running:
		t += 1
		_gone += 1 if free else 0
	if _gone >= LET_GO or t > times.x + times.y + times.z + LATE:
		t = -1
		return
	var k := amount()
	var late := amount(LATE)
	for i in PntPose.size:
		if i in [PntPose.AIM, PntPose.DEEP, PntPose.FLAT, PntPose.ROUND, PntPose.TUMBLE, PntPose.LONG, PntPose.REST, PntPose.BOTH]:
			continue
		var foot := i >= PntPose.FOOT_R and i <= PntPose.FOOT_L + 4
		if foot and not legs:
			continue
		var arms := i >= PntPose.HAND_R and i < PntPose.FOOT_R
		p[i] = lerpf(p[i], pose[i], late if arms or i in [PntPose.NOD, PntPose.TILT] else k)
	p[PntPose.AIM] += late * (-22.0 if cos(deg_to_rad(p[PntPose.AIM])) > 0.0 else 22.0)      # its weight carries it on down


## The weapon, not faster than most degrees a step. turned: he looks the other way since this step.
func carry(p: PackedFloat32Array, most: float, turned: bool, running: bool) -> void:
	var goal := PntPose.way(p[PntPose.AIM] - p[PntPose.TUMBLE], p[PntPose.DEEP])
	if arm == Vector3.ZERO:
		arm = goal
	if turned:
		arm.x = -arm.x
	var off := rad_to_deg(arm.angle_to(goal))
	if turned:
		_over = off > 60.0
	elif off < 60.0:
		_over = false
	var to := LOW_WAY.normalized() if _over else goal
	var left := rad_to_deg(arm.angle_to(to))
	if _over and left < 14.0:
		_over = false
	if running:
		speed = minf(minf(speed + most * 0.3, most), left * 0.34 + 0.6 if not _over else most)
		var axis := arm.cross(to)
		if axis.length_squared() < 1e-5:
			axis = Vector3.BACK if left > 90.0 else Vector3.ZERO
		if left <= speed or axis == Vector3.ZERO:
			arm = to
		else:
			arm = arm.rotated(axis.normalized(), deg_to_rad(speed)).normalized()
	off = rad_to_deg(arm.angle_to(goal))
	if off > 0.05:
		var a := PntPose.aim_of(arm)
		p[PntPose.AIM] = a.x + p[PntPose.TUMBLE]
		p[PntPose.DEEP] = a.y
		p[PntPose.BOTH] *= 1.0 - smoothstep(26.0, 62.0, off)      # the far hand lets go until it is round
	if both < 0.0:
		both = p[PntPose.BOTH]
	if running:
		both = move_toward(both, p[PntPose.BOTH], HAND_OFF)
	p[PntPose.BOTH] = both


## A blow moves the weapon as it likes; from there it goes on.
func struck(p: PackedFloat32Array) -> void:
	arm = PntPose.way(p[PntPose.AIM] - p[PntPose.TUMBLE], p[PntPose.DEEP])
	speed = 4.0
	both = p[PntPose.BOTH]
	_over = false
