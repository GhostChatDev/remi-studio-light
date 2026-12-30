class_name PntTake
extends RefCounted
## A body that truly takes a blow: it bends round the place where it was hit, away from the blow, more the heavier it was; the head follows late, and all of it
## swings back over its middle once. It lies over whatever he does, so a blow in the air, on a guard or in a run is felt too.
##   take.hit(way, high, up, weight)        in the step of the blow: way -1 pushed back, 1 pushed ahead (it came from behind); high 0 feet to 1 crown; up 0 to 1
##   take.lay(p, running)                   in every step, over the pose; beasts read `fold`, `head` and `sink`

const HARD: Array[float] = [0.3, 0.55, 0.8, 1.1, 1.4]      # for each weight, 0 is a guard that held
const SPRING: float = 0.11                 # of the way back it is pulled in a step
const KEEP: float = 0.76                   # and so much of its speed it keeps
const HEAD_SPRING: float = 0.16
const HEAD_KEEP: float = 0.72
const FOLD: float = 30.0                   # degrees the chest goes at weight 3 or so
const SHIFT: float = 0.055                 # body heights the hips go

var fold: float = 0.0                      # how far he is bent now, -1.4 to 1.4: with the push
var sink: float = 0.0                      # body heights the hips go down (a blow from above) or up
var head: float = 0.0                      # where the head is on its way after the chest
var high: float = 0.7
var _speed: float = 0.0
var _sink_speed: float = 0.0
var _head_speed: float = 0.0


func hit(way: float, high_: float, up: float, weight: int) -> void:
	var k := HARD[clampi(weight, 0, 4)]
	high = clampf(high_, 0.0, 1.0)
	way = signf(way) if absf(way) > 0.05 else -1.0
	fold = lerpf(fold, way * k, 0.65)         # most of it is there at once: this is the picture that stands while the hit holds the time
	_speed = way * k * 0.20
	sink = lerpf(sink, 0.05 * k * up, 0.65)
	_sink_speed = 0.012 * k * up
	_head_speed -= way * k * 0.10              # the head stays where it was for a moment


func rests() -> bool:
	return absf(fold) < 0.004 and absf(_speed) < 0.002 and absf(head) < 0.004 and absf(sink) < 0.001


func step() -> void:
	_speed = (_speed - fold * SPRING) * KEEP
	fold += _speed
	_sink_speed = (_sink_speed - sink * 0.16) * 0.70
	sink += _sink_speed
	_head_speed = (_head_speed + (fold - head) * HEAD_SPRING) * HEAD_KEEP
	head += _head_speed
	if rests():
		fold = 0.0
		head = 0.0
		sink = 0.0


func lay(p: PackedFloat32Array, running: bool) -> void:
	if fold == 0.0 and head == 0.0 and sink == 0.0:
		return
	if running:
		step()
	var top := smoothstep(0.52, 0.78, high)    # 1: chest or head, 0: belly and lower
	p[PntPose.HIPS] += SHIFT * fold * lerpf(1.5, 0.55, top)
	p[PntPose.HIPS + 1] = maxf(p[PntPose.HIPS + 1] + sink - 0.022 * absf(fold) * (1.0 - top), 0.12)
	# hit high the chest goes with the blow, hit low it folds over it, against the blow
	p[PntPose.LEAN] += FOLD * 0.25 * fold * top
	p[PntPose.BEND] += FOLD * fold * lerpf(-0.95, 0.75, top)
	p[PntPose.CRUNCH] += 12.0 * absf(fold) * (1.0 - top)
	p[PntPose.TWIST] += 13.0 * fold * top
	p[PntPose.TIP] += 5.0 * fold
	var late := head - fold                    # how far the head is behind the chest
	p[PntPose.NOD] += 34.0 * head * lerpf(-0.7, 1.0, top) + 26.0 * late * top
	p[PntPose.TILT] += 14.0 * head
	for k: int in [PntPose.HAND_R, PntPose.HAND_L]:     # hands are late too
		p[k] -= 0.05 * fold
