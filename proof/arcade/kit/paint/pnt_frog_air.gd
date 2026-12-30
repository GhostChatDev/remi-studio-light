class_name PntFrogAir
extends RefCounted
## What Remi does in the air with his whole body: the pond leap (folds up, kicks the air away), the pencil wheel and its small sister the round stroke, and the whirligig, his pencil
## as a rotor over his head with him hanging below it. PntFrogMoves asks step(); how far each of them is says the hero (state().clip, state().step).
##   clips of the hero: "gather" (nobody knows yet which of the two it will be), "pencil_wheel", "whirligig";  a blow "round_stroke" of his list

const MINE: Array[String] = ["gather", "pencil_wheel", "whirligig", "round"]
const GATHERS: int = 9                     # steps in which wheel and whirligig look the same
const POND: Array = [[0.0, "pond.fold"], [5.0, "pond.fold"], [7.0, "pond.kick"], [13.0, "pond.kick2"], [21.0, "apex"]]      # step of the second jump, pose
const KICKS: int = 6                       # the step at which his toes push the air away
## Where the pencil points as he pulls it before him: its point falls behind his back and the eraser comes up before him, so it never passes his face. After that it is a spoke of
## the wheel, in his own frame.
const PULLS: Array = [[0.0, Vector3(-0.72, 0.60, -0.35)], [0.35, Vector3(-0.98, 0.02, 0.20)], [0.70, Vector3(-0.60, -0.77, 0.22)], [1.0, Vector3(-0.12, -0.99, 0.06)]]
const SPOKE: Vector3 = Vector3(-0.12, -0.99, 0.06)
const EVEN: float = 0.45                   # how much of the turning is even; the rest is quickest in the middle
const HUB: Vector3 = Vector3(0.02, 1.27, 0.05)      # the middle of the rotor, from his feet
const BEFORE: Vector3 = Vector3(0.34, 1.20, 0.12)      # there it is when it has gone up before him
const BESIDE: float = 0.27                  # so far he hangs beside it while it stands upright
const LIES: Vector2 = Vector2(5.0, 11.0)   # steps in which it lies down over his head
const STARTS: float = 8.0                 # steps until it turns with full speed
const TURNS: float = 48.0                  # degrees a step: once round in 7.5 steps
const HANGS: float = 0.93                  # body heights from the rotor to his hips
const BELL: Vector2 = Vector2(0.055, 0.90)       # how he swings below it: the pull, and what is left of his swing
const WOBBLES: int = 30                    # steps before the end in which it gets heavy

var pond: int = -1                         # step of the second jump
var turned: float = 0.0                    # degrees the rotor has turned
var speed: float = 0.0
var swing: Vector2 = Vector2.ZERO          # degrees he hangs aside, and how quickly that goes
var _was: float = 0.0
var _set_out: Vector3 = Vector3.ZERO
var _hand: Vector3 = Vector3.ZERO
var _slide: float = 0.0
var _from_hub: Vector3 = Vector3.ZERO


func leaps() -> void:
	pond = 0


## The picture of the pond leap over his usual flight.
func pond_leap(m: PntFrogMoves, flight: PackedFloat32Array) -> PackedFloat32Array:
	var i := 0
	while i < POND.size() - 2 and pond >= float(POND[i + 1][0]):
		i += 1
	var u := PntMoves._ease(clampf((pond - float(POND[i][0])) / (float(POND[i + 1][0]) - float(POND[i][0])), 0.0, 1.0))
	var b := flight if POND[i + 1][1] == "apex" else m.get_pose(POND[i + 1][1])
	m.face = "surprised" if pond < KICKS else "glad"
	return PntPose.mix(m.get_pose(POND[i][1]), b, u)


func begin(m: PntFrogMoves) -> void:
	_set_out = m.way_.arm if m.way_.arm != Vector3.ZERO else PULLS[0][1]
	_hand = PntPose.vec(m._from, PntPose.HAND_R)
	_slide = m._from[PntPose.SLIDE]
	turned = 0.0
	speed = 0.0
	swing = Vector2.ZERO


## how: {"step": steps since the press, "long": steps of the whole, "left": steps the rotor still has, "goes": -1 to 1 where he steers}
func step(m: PntFrogMoves, name: String, how: Dictionary, running: bool) -> PackedFloat32Array:
	var k := float(how.get("step", 0))
	var g := float(how.get("gathers", GATHERS))
	if name == "round":
		return _rolls(m, k, float(how.get("long", 16)), 3.0, 1.0)
	if name == "gather" or name == "whirligig" and k < 0.0:
		return _pulls(m, k / g)
	if name == "pencil_wheel":
		return _rolls(m, k, float(how.get("long", 26)), 4.0, 2.0)
	return _hangs(m, k, float(how.get("left", 99)), float(how.get("goes", 0.0)), running)


## Knees to his ears, the pencil before his belly.
func _pulls(m: PntFrogMoves, u: float) -> PackedFloat32Array:
	u = clampf(u, 0.0, 1.0)
	m.face = "keen"
	var ball := m.get_pose("ball")
	var from := m._from.duplicate()
	PntPose.unwind(from, ball)
	var p := PntPose.mix(from, ball, PntMoves._ease(minf(u * 1.25, 1.0)))
	var rows := PULLS.duplicate(true)
	rows[0][1] = _set_out
	_points(p, PntFrogRun.line(rows, u, false))
	PntPose.put(p, PntPose.HAND_R, _hand.lerp(PntPose.vec(ball, PntPose.HAND_R), PntMoves._ease(u)))
	p[PntPose.SLIDE] = lerpf(_slide, ball[PntPose.SLIDE], PntMoves._ease(u))
	p[PntPose.BOTH] = 1.0
	return p


static func _points(p: PackedFloat32Array, way: Vector3) -> void:
	var a := PntPose.aim_of(way.normalized())
	p[PntPose.AIM] = a.x
	p[PntPose.DEEP] = a.y
	p[PntPose.PRESS] = 0.0


## So much of all his turns is done at this part of the time: quickest in the middle.
static func done(u: float) -> float:
	return lerpf(u * u * (3.0 - 2.0 * u), u, EVEN)


## Head over heels: pencil, body and scarf are one wheel. At its end he opens like a flower.
func _rolls(m: PntFrogMoves, k: float, long: float, gathers: float, turns: float) -> PackedFloat32Array:
	var p := _pulls(m, k / gathers)
	var u := clampf((k - gathers * 0.5) / (long - gathers * 0.5), 0.0, 1.0)
	if u > 0.80:
		var opens := PntMoves._ease((u - 0.80) / 0.20)
		var bloom := m.get_pose("bloom")
		var way := PntPose.way(p[PntPose.AIM], p[PntPose.DEEP])
		p = PntPose.mix(p, bloom, opens)
		_points(p, way.slerp(PntPose.way(bloom[PntPose.AIM], bloom[PntPose.DEEP]), opens))
	p[PntPose.TUMBLE] = 360.0 * turns * done(u) if u < 1.0 else 0.0
	m.face = "keen" if u < 0.12 else ("shout" if u < 0.72 else "glad")
	m.smear = clampf(u * 2.0, 0.05, 1.99) if u < 1.0 else 0.0
	return p


## He hangs below his pencil. It goes up over his head while it begins to turn; his body swings after it like a bell.
func _hangs(m: PntFrogMoves, k: float, left: float, goes: float, running: bool) -> PackedFloat32Array:
	var up := PntMoves._ease(minf((k + 1.0) / 8.0, 1.0))
	var tired := 1.0 - clampf(left / WOBBLES, 0.0, 1.0)
	if running:
		speed = TURNS * smoothstep(LIES.y - 2.0, LIES.y + STARTS, k) * (1.0 - 0.30 * tired)
		turned += speed
		var pull := goes * 34.0 - swing.x
		swing.y = (swing.y + pull * BELL.x) * BELL.y
		swing.x = clampf(swing.x + swing.y, -46.0, 46.0)
	var p := PntPose.mix(m.get_pose("ball"), m.get_pose("hang_on"), up)
	var level_ := 1.0
	var over_ := HUB.x
	if m.solve != null:
		var t := deg_to_rad(turned)
		var bob := tired * 0.20 * sin(m.life * 0.9)
		# first all of it goes up before him, upright, a good way from his head; then it lies down flat with its point ahead, and only so it comes over him
		var level := smoothstep(LIES.x, LIES.y, k)
		var flat := Vector3(cos(t), 0.06 * sin(t * 0.5) + bob, -sin(t)).normalized()
		m.solve.spins = SPOKE.normalized().slerp(flat, level) if level < 1.0 else flat
		if m.solve.hub == Vector3.INF:
			_from_hub = m.solve.held
		var high := _from_hub.lerp(BEFORE, PntMoves._ease(clampf((k + 1.0) / LIES.x, 0.0, 1.0)))
		m.solve.hub = high.lerp(HUB + Vector3(0, tired * 0.012 * sin(m.life * 1.3), 0), smoothstep(LIES.x + 1.5, LIES.y + 1.0, k))
		level_ = level
		over_ = m.solve.hub.x
	var a := deg_to_rad(swing.x)
	p[PntPose.LEAN] += swing.x * up
	p[PntPose.HIPS] = lerpf(p[PntPose.HIPS], over_ - BESIDE * (1.0 - level_) - sin(a) * HANGS, up)
	p[PntPose.HIPS + 1] = lerpf(p[PntPose.HIPS + 1], HUB.y - cos(a) * HANGS, up)
	var legs := clampf(swing.x + swing.y * 5.0, -60.0, 60.0)             # they come later still
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
		var kick := 0.030 * sin(m.life * 0.30 + (0.0 if i == PntPose.FOOT_R else 2.2))
		p[i] += p[PntPose.HIPS] - sin(deg_to_rad(legs)) * 0.30 * up + kick * up
		p[i + 1] = lerpf(p[i + 1], p[PntPose.HIPS + 1] - 0.36 * cos(deg_to_rad(legs)) + (0.05 if i == PntPose.FOOT_L else 0.0) + kick, up)
		p[i + 3] += legs * 0.6 * up
	p[PntPose.YAW] += 5.0 * sin(turned * 0.0175) * up          # a little against it
	p[PntPose.TILT] += 4.0 * sin(m.life * 0.11)
	m.face = "surprised" if k < 16.0 else ("worried" if tired > 0.0 else "glad")
	m.smear = 1.5 if k > LIES.y else 0.0
	return p
