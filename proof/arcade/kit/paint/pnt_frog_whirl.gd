class_name PntFrogWhirl
extends RefCounted
## The compass of Remi. He heaves the pencil from his shoulder over his head and its point into the ground before him, swings round it with both hands on the shaft and his legs
## flung out; when it is over he runs out his round, comes down where he took off, and only then pulls it out and onto his shoulder.

const ROUND_POLE: float = 0.585            # body heights from the pencil to his hips while he flies round it
const FLIES: float = 24.0                  # degrees a step
const RISES: float = 9.0                   # steps until he lies in the air
const BEHIND: float = -0.37                # there he stands, seen from the point of the pencil
const LANDS: Vector2 = Vector2(12.0, 22.0) # steps he needs to come down, at least and at most
const HOLDS: Array[Vector2] = [Vector2(0.80, 0.64), Vector2(1.04, 0.88)]            # his hands on the shaft over the ground: when he stands, and when he flies
const LOW: Vector2 = Vector2(0.60, 0.46)   # and when he comes down again: no higher than his arms reach
const LEAVES: int = 16                     # steps then, in which the pencil stays where it is until he stands
## wind-up: [part of it, where the pencil points, his near hand from the place of the point, how far up the shaft he holds it]
const HEAVES: Array = [
	[0.00, Vector3(-0.72, 0.60, -0.35), Vector3(-0.20, 0.42, 0.18), -0.50],
	[0.16, Vector3(-0.55, 0.80, 0.06), Vector3(-0.03, 0.45, 0.25), -0.52],
	[0.32, Vector3(0.04, 0.99, 0.12), Vector3(0.03, 0.45, 0.24), -0.52],
	[0.48, Vector3(0.64, 0.75, 0.16), Vector3(0.12, 0.47, 0.18), -0.52],
	[0.66, Vector3(0.92, 0.10, 0.28), Vector3(0.14, 0.54, 0.05), -0.52],
	[0.79, Vector3(0.80, -0.47, 0.32), Vector3(0.14, 0.67, -0.04), -0.32],
	[0.90, Vector3(0.41, -0.87, 0.16), Vector3(0.065, 0.78, 0.0), -0.02],
	[1.00, Vector3(0.0, -1.0, 0.0), Vector3(0.0, 0.80, 0.0), 0.15],
]

const GIDDY: float = 700.0                 # degrees round it after which his head goes on round for a while

var left: int = -1                         # steps he is on his way down, -1: he is not
var _long: float = 0.0
var _deg: float = 0.0
var _speed: float = 0.0
var _up: float = 1.0
var _end: float = 0.0
var _set_out: Vector3 = Vector3.ZERO
var _was_hand: Vector3 = Vector3.ZERO
var _was_slide: float = 0.0


func step(m: PntFrogMoves, spin: int, gathers: int) -> PackedFloat32Array:
	left = -1
	m.face = "effort"
	if spin < gathers:
		if spin <= 1 and m._in == 0:
			_set_out = m.way_.arm
			_was_hand = PntPose.vec(m._from, PntPose.HAND_R)
			_was_slide = m._from[PntPose.SLIDE]
		return _heaves(m, minf((spin + 0.6) / gathers, 1.0))
	var r := spin - gathers
	_up = PntMoves._ease(minf((r + 1) / RISES, 1.0))
	_speed = FLIES * minf(0.45 + r / 18.0, 1.0)
	_deg = FLIES * r * minf(0.45 + r / 18.0, 1.0)
	m.ring = _deg
	m.face = "glad" if r > 26 else "keen"
	m.smear = 1.5
	if m.solve != null:
		m.solve.plant = Vector3.ZERO
		m.solve.flings = 1.0
	return flight(m, _deg, _up, r)


## The wind-up: squat, then his hands go out before him, the point tips up behind his head, over and down before him in one bow, never across his face, and he jumps after it.
func _heaves(m: PntFrogMoves, u: float) -> PackedFloat32Array:
	var wind := m.get_pose("spin.wind")
	var stab := m.get_pose("spin.stab")
	var from := m._from.duplicate()
	PntPose.unwind(from, wind)
	var p := PntPose.mix(PntPose.mix(from, wind, smoothstep(0.0, 0.45, u)), stab, smoothstep(0.40, 1.0, u))
	var ways: Array = []
	var hands: Array = []
	var slides: Array = []
	for one: Array in HEAVES:
		ways.append([one[0], one[1]])
		hands.append([one[0], one[2]])
		slides.append([one[0], one[3]])
	ways[0][1] = _set_out
	slides[0][1] = _was_slide
	var way: Vector3 = PntFrogRun.line(ways, u, false).normalized()
	var a := PntPose.aim_of(way)
	p[PntPose.AIM] = a.x
	p[PntPose.DEEP] = a.y
	p[PntPose.PRESS] = 0.0
	p[PntPose.BOTH] = 1.0
	p[PntPose.LONG] = 0.0
	p[PntPose.GRIP] = lerpf(-0.13, 0.16, smoothstep(0.5, 1.0, u))
	p[PntPose.SLIDE] = PntFrogRun.line(slides, u, false)
	if m.solve != null:                          # from the point of the pencil, where that will be in the ground, not from his chest
		var there: Vector3 = PntFrogRun.line(hands, u, false) - m.solve.middle_at
		PntPose.put(p, PntPose.HAND_R, _was_hand.lerp(there, smoothstep(0.0, 0.3, u)))
	return p


## Let go: he goes on round to where he stood, slower and slower, and comes down.
func comes_down() -> void:
	left = 0
	var rest := fposmod(-_deg, 360.0)
	if rest < 0.5 * _speed * LANDS.x * 0.9:
		rest += 360.0
	_end = _deg + rest
	_long = clampf(2.0 * rest / maxf(_speed, 6.0), LANDS.x, LANDS.y)


func lands(m: PntFrogMoves, guard: PackedFloat32Array, running: bool) -> PackedFloat32Array:
	if running:
		left += 1
	m.face = "glad"
	var u := minf(left / _long, 1.0)
	if m.solve != null:
		m.solve.plant = Vector3.ZERO
		m.solve.flings = maxf(1.0 - 1.3 * u, 0.0)
	if u < 1.0:
		m.ring = _end - (_end - _deg) * pow(1.0 - u, 1.7)
		m.smear = 1.5 if u < 0.5 else 0.0
		var flies := flight(m, m.ring, _up * (1.0 - smoothstep(0.15, 0.95, u)), 0)
		if m.solve != null:
			m.solve.holds_at = m.solve.holds_at.lerp(LOW, smoothstep(0.35, 0.95, u))
		return flies
	var stands := flight(m, _end, 0.0, 0)
	if m.solve != null:
		m.solve.holds_at = LOW
	m.ring = -1.0
	var k := smoothstep(0.0, LEAVES, left - _long)
	var goal := guard.duplicate()
	for i: int in [PntPose.HIPS, PntPose.FOOT_R, PntPose.FOOT_L]:        # he stands behind the pencil now; he steps to his place when he has it back
		goal[i] += BEHIND * 1.15
	goal[PntPose.FOOT_L + 2] = -0.17                                   # and his knee looks away from the shaft
	goal[PntPose.FOOT_L + 4] = -35.0
	stands[PntPose.ROUND] = 0.0
	var p := PntPose.mix(stands, goal, k)
	var t := float(left - _long)
	if running and left == int(_long) + 1 and _end > GIDDY:
		m.giddy = m.HIS_GIDDY
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:                    # two steps on the spot until the ground stands still again
		var up := sin(PI * clampf((t - (0.0 if i == PntPose.FOOT_L else 7.0)) / 7.0, 0.0, 1.0))
		p[i] += 0.05 * up * (1.0 if i == PntPose.FOOT_L else -1.0)
		p[i + 1] = maxf(p[i + 1], 0.0) + 0.05 * up
	for i: int in [PntPose.AIM, PntPose.DEEP, PntPose.SLIDE, PntPose.BOTH, PntPose.PRESS]:
		p[i] = stands[i]
	if left >= _long + LEAVES:
		left = -1
	return p


## He on his way round the pencil: `deg` round it, up 0 to 1: how much he flies.
static func flight(m: PntFrogMoves, deg: float, up: float, r: int = 0) -> PackedFloat32Array:
	var p := PntPose.mix(m.get_pose("spin.stab"), m.get_pose("spin.hit"), up)
	var a := deg_to_rad(180.0 + deg)                 # he stood behind it, so that is where he takes off; and he turns his back to it while he is flung out
	if m.solve != null:                          # they climb up the shaft as he takes off, and slip down again
		m.solve.holds_at = HOLDS[0].lerp(HOLDS[1], up)
	var home := PntPose.vec(p, PntPose.HIPS)
	var far := lerpf(-BEHIND, ROUND_POLE, up)
	var at := Vector3(far * cos(a), home.y + 0.022 * sin(r * 0.42) * up, -far * sin(a))
	PntPose.put(p, PntPose.HIPS, at)
	for i: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
		PntPose.put(p, i, PntPose.vec(p, i) + at - home + Vector3(0, 0.03 * sin(r * 0.8 + i) * up, 0))
	p[PntPose.ROUND] = -deg - 180.0 * up
	p[PntPose.AIM] = -90.0 + p[PntPose.TUMBLE]
	p[PntPose.DEEP] = 0.0
	return p
