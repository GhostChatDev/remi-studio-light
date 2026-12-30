class_name PntTouch
extends RefCounted
## Moves in which a hand or a foot holds on to the world: over an edge, down a wall. The limbs stay where they touch, the body goes round them.
## PntMoves asks it; the shape of the body is in the poses hang, gather, pull, knee, over and wall_slide of poses/oar.txt.
##   touch.climb(moves, t, edge)       t 0: she hangs; edge: where the corner is from her feet, ahead and up, body heights
##   touch.wall(moves, half)           half: how far ahead the wall is

const DRAWN: Vector2 = Vector2(0.217, 1.0)        # in the poses the edge is here from her feet
const HANG_HAND: Vector2 = Vector2(-0.018, 0.012)       # the root of the fingers while they hook over the edge, from the corner
const FLAT_HAND: Vector2 = Vector2(0.020, 0.030)  # and while the palm presses on it
const PALM: float = 0.0636                        # from there to the wrist
const FAR_FOOT: Vector2 = Vector2(0.205, 0.0)     # where the far foot comes to stand
const NEAR_FOOT: Vector2 = Vector2(0.105, 0.0)
const SOLE: float = 0.004                         # a sole on the wall is so far from it
## parts of the climb, 0 to 1
const GATHERS: float = 0.13
const PULLS: float = 0.47
const KNEE: float = 0.63
const OVER: float = 0.83
const LETS_GO: float = 0.66                       # the hand

var _s: PntSolve = null


func _bones(fig: PntFigure) -> PntSolve:
	if _s == null:
		_s = PntSolve.new(fig)
		_s.ground = false
	return _s


static func _ease(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Through points [when, place], in a bow; before the first and after the last it stays.
static func _along(points: Array, t: float) -> Vector2:
	var n := points.size()
	if t <= points[0][0]:
		return points[0][1]
	for i in n - 1:
		if t <= points[i + 1][0]:
			return (points[i][1] as Vector2).cubic_interpolate(points[i + 1][1], points[maxi(i - 1, 0)][1], points[mini(i + 2, n - 1)][1], _ease((t - points[i][0]) / (points[i + 1][0] - points[i][0])))
	return points[n - 1][1]


## The far hand to a place of the pose, reckoned from the true chest.
func _hand_to(p: PackedFloat32Array, fig: PntFigure, at: Vector3, part: float) -> void:
	var s := _bones(fig)
	s.pose(p)
	var to := at - s.hands_middle()
	for i in 3:
		p[PntPose.HAND_L + i] = lerpf(p[PntPose.HAND_L + i], to[i], part)


func climb(m: PntMoves, t: float, edge: Vector2) -> PackedFloat32Array:
	var last := m.get_pose("stand")
	last[PntPose.HIPS] += DRAWN.x * 2.0
	last[PntPose.HIPS + 1] += DRAWN.y - 0.035
	last[PntPose.BEND] += 9.0
	var carry := m.get_pose("carry")                   # the oar stays behind her until she stands
	for i: int in [PntPose.AIM, PntPose.DEEP, PntPose.BOTH, PntPose.HAND_R, PntPose.HAND_R + 1, PntPose.HAND_R + 2, PntPose.ELBOW_R, PntPose.ELBOW_R + 1, PntPose.ELBOW_R + 2, PntPose.HAND_L, PntPose.HAND_L + 1, PntPose.HAND_L + 2, PntPose.ELBOW_L, PntPose.ELBOW_L + 1, PntPose.ELBOW_L + 2, PntPose.FIST_L]:
		last[i] = carry[i]
	var keys := [m.get_pose("hang"), m.get_pose("gather"), m.get_pose("pull"), m.get_pose("knee"), m.get_pose("over"), last]
	var at := [0.0, GATHERS, PULLS, KNEE, OVER, 1.0]
	var i := 0
	while i < 4 and t > at[i + 1]:
		i += 1
	var u := clampf((t - at[i]) / (at[i + 1] - at[i]), 0.0, 1.0)
	var p := PntPose.glide(keys[maxi(i - 1, 0)], keys[i], keys[i + 1], keys[mini(i + 2, 5)], u if i > 0 else _ease(u))
	var off := edge - DRAWN
	p[PntPose.HIPS] += off.x
	p[PntPose.HIPS + 1] += off.y
	# the near foot walks up the wall, then swings over the edge from below; the far one goes over it with the knee high and stays
	var r := _along([[GATHERS, Vector2(-0.030, -0.86)], [0.31, Vector2(-0.030, -0.86)], [0.41, Vector2(-0.030, -0.46)], [0.57, Vector2(-0.034, -0.44)], [0.66, Vector2(-0.16, -0.20)], [0.76, Vector2(-0.07, 0.10)], [0.87, NEAR_FOOT]], t)
	var l := _along([[GATHERS, Vector2(-0.060, -0.72)], [0.25, Vector2(-0.050, -0.60)], [0.37, Vector2(-0.075, -0.22)], [0.46, Vector2(-0.02, 0.10)], [0.55, FAR_FOOT]], t)
	var hangs := 1.0 - _ease(t / GATHERS)
	var shake := sin(m.life * 0.05) * (0.3 if m.calm else 1.0)
	for one: Array in [[PntPose.FOOT_R, r, 0.55, 0.87], [PntPose.FOOT_L, l, 0.33, 0.55]]:
		var k: int = one[0]
		p[k] = lerpf(one[1].x + edge.x, p[k] + (0.014 * shake if k == PntPose.FOOT_R else 0.0), hangs)
		p[k + 1] = lerpf(one[1].y + edge.y, p[k + 1] + (0.0 if k == PntPose.FOOT_R else 0.010 * shake), hangs)
		var wall := 54.0                                  # the toes on the wall, the heel down behind
		p[k + 3] = lerpf(lerpf(wall, 0.0, _ease((t - float(one[2])) / (float(one[3]) - float(one[2])))) + 40.0 * sin(PI * clampf((t - float(one[2])) / (float(one[3]) - float(one[2])), 0.0, 1.0)) * 0.6, p[k + 3], hangs)
	# the hand: hooked over the edge, then flat on it, then gone
	var press := _ease((t - 0.13) / 0.24)
	var stays := 1.0 - _ease((t - LETS_GO) / 0.16)
	var turned := lerpf(180.0, 90.0, press)               # the palm first to the wall, the fingers up, then to the ground
	var along := Vector2(sin(deg_to_rad(turned)), -cos(deg_to_rad(turned)))
	var wrist := HANG_HAND.lerp(FLAT_HAND, press) - along * PALM + edge
	p[PntPose.PRESS] = stays
	p[PntPose.PRESS + 1] = turned
	p[PntPose.FIST_L] = lerpf(p[PntPose.FIST_L], 0.02, press * stays)
	_hand_to(p, m.fig, Vector3(wrist.x, wrist.y, lerpf(-0.045, -0.055, press)), stays)
	return p


func wall(m: PntMoves, half: float) -> PackedFloat32Array:
	var p := m.get_pose("wall_slide")
	var still := 0.3 if m.calm else 1.0
	var shake := 0.008 * sin(m.life * 0.9) * still
	p[PntPose.FOOT_R] = half - m.fig.at[m.fig.id.toes_r].y - SOLE
	p[PntPose.FOOT_R + 1] += shake - 0.13                 # the solver lifts the ball of a foot on its heel by so much
	p[PntPose.PRESS] = 1.0
	p[PntPose.PRESS + 1] = 180.0
	_hand_to(p, m.fig, Vector3(half - 0.012, p[PntPose.HAND_L + 1] + 0.77 + shake * 0.7, p[PntPose.HAND_L + 2]), 1.0)
	return p


## He holds on to his weapon: it stands upright on the floor before him, as far as it is long enough.
func crutch(m: PntMoves, p: PackedFloat32Array) -> PackedFloat32Array:
	var part := smoothstep(0.0, 1.0, clampf((m._in - PntMoves.STAGGERS + 8) / 12.0, 0.0, 1.0))
	var q := p.duplicate()
	q[PntPose.HAND_R] = 0.24
	q[PntPose.HAND_R + 1] = -0.02
	q[PntPose.HAND_R + 2] = 0.13
	q[PntPose.AIM] = 82.0
	q[PntPose.DEEP] = 6.0
	q[PntPose.BOTH] = 1.0
	q[PntPose.GRIP] = 0.12
	PntPose.unwind(p, q)
	q = PntPose.mix(p, q, part)
	var s := _bones(m.fig)
	s.pose(q)
	q[PntPose.SLIDE] = clampf(s._palm("r").y - 0.03 + m.fig.weapon_ends().x, -0.30, 0.30) * part
	return q
