class_name PntFrogWay
extends RefCounted
## The way of his long pencil from one hold to another. Outside of a blow it never turns faster than MOST, and it never takes the short way across his face: it goes along a chain of
## places round him: from the ground before him up beside his face, then its point tips back over him on our side and comes down onto his shoulder: never through his neck.
##   way.lead(p, solve, exact, running)          p: the pose, changed here. exact: a blow or a roll moves the pencil itself, this only looks on
##   way.goes()  he is on such a way;  way.share()  0 to 1: how much of him the way moves now
##   way.turned()  he looks the other way since this step

const MOST: float = 25.0                   # degrees a step
const HANDS: float = 0.085                 # body heights a step his hands go at most
const JUMPS: Vector2 = Vector2(16.0, 0.10)       # degrees and body heights: a goal that is further off than this is a new one, and he sets out for it
const SOFT: int = 4                        # steps in which he comes into the way, and out of it
const NEAR: float = 46.0                   # degrees: so near a goal needs no way round, if his face is not between
## [where it points, where his near hand is from the middle of his chest, how he stands: yaw, twist, lean, and his head: where it looks, how far down]
## Before him and on his shoulder are on two sides of his face, and the shaft passes no eye and no mouth: his hands lead it on an arc round his head. He looks to the foe and bows under it.
const PLACES: Array = [
	[Vector3(-0.72, 0.60, -0.35), Vector3(0.15, -0.10, 0.19), Vector3(64, 8, 6), Vector2(40, 0)],        # on his shoulder
	[Vector3(-0.62, 0.78, -0.12), Vector3(0.00, 0.10, 0.28), Vector3(64, 8, 10), Vector2(18, 6)],        # beside his ear, on our side of him, behind his eye
	[Vector3(-0.25, 0.96, 0.05), Vector3(-0.09, 0.34, 0.26), Vector3(60, 4, 14), Vector2(10, 9)],
	[Vector3(0.25, 0.96, 0.06), Vector3(0.05, 0.50, 0.15), Vector3(54, 0, 14), Vector2(8, 11)],          # over his head
	[Vector3(0.68, 0.73, 0.05), Vector3(0.27, 0.48, 0.13), Vector3(48, -2, 10), Vector2(10, 9)],
	[Vector3(0.74, 0.67, 0.04), Vector3(0.38, 0.27, 0.14), Vector3(42, -4, 5), Vector2(16, 4)],
	[Vector3(0.78, 0.62, 0.03), Vector3(0.36, 0.03, 0.14), Vector3(36, -6, 4), Vector2(28, 0)],          # its point up before him
	[Vector3(0.97, 0.22, 0.02), Vector3(0.31, -0.02, 0.13), Vector3(28, -8, 10), Vector2(36, 0)],        # level before him
	[Vector3(0.96, -0.26, 0.02), Vector3(0.29, -0.08, 0.12), Vector3(24, -10, 15), Vector2(36, 0)],      # its point on the floor before him
	[Vector3(0.40, -0.05, -0.90), Vector3(0.22, -0.16, -0.08), Vector3(4, -30, 16), Vector2(36, 0)],     # low, away from us
	[Vector3(-0.86, -0.12, -0.50), Vector3(0.07, -0.20, -0.20), Vector3(-8, -36, 18), Vector2(40, 0)],   # low behind him
]
const OVER: Vector2 = Vector2(1.9, 3.1)    # between these places it is over his head
const BACK: Vector3 = Vector3(-0.98, -0.02, 0.17)
const HIGH: float = 0.34
const OUT_OF_GROUND: Vector2 = Vector2(6.0, 6.8)
const LAYS: float = 2.4                    # so much slower it comes down onto his shoulder: it goes round the back of his head there
const TWO: Vector2 = Vector2(0.6, 8.4)     # between these places both hands hold it

var arm: Vector3 = Vector3.ZERO            # where it points
var near_home: float = 0.0                 # 0 to 1: it is about to lie down on his shoulder
var hand: Vector3 = Vector3.ZERO
var slide: float = -0.5
var place: float = 0.0                     # where in the chain he is now
var _goal: Vector3 = Vector3.ZERO
var _goal_hand: Vector3 = Vector3.ZERO
var _t: float = -1.0                       # step of the way, below 0: none
var _long: float = 0.0
var _turns: bool = false                   # he runs: it has to be round quickly
var _from: float = 0.0                     # the place in the chain where he sets out, and the one he goes to
var _to: float = 0.0
var _direct: bool = false
var _round_back: bool = false
var _flipped: bool = false
var _off: float = 0.0                      # steps he needs to come into the chain at all
var _lies: bool = false                    # he wants it on his shoulder
var _was: Vector3 = Vector3.ZERO           # what he had when he set out
var _was_hand: Vector3 = Vector3.ZERO
var _was_far: Vector3 = Vector3.ZERO       # his far hand from the near one then
var _behind: bool = true                   # out of the ground the end of the pencil goes behind his head
var _was_slide: float = 0.0
var _was_both: float = 1.0

static var _chain: Array = []              # [[place, points at, hand], ...] close together
static var _time: PackedFloat32Array = []  # steps from the first place to each


static func _lay() -> void:
	for i in (PLACES.size() - 1) * 8 + 1:
		var s := i / 8.0
		_chain.append([s, point(s), hold(s)])
		var by := 0.0
		if i > 0:
			by = maxf(rad_to_deg((_chain[i][1] as Vector3).angle_to(_chain[i - 1][1])) / MOST, (_chain[i][2] as Vector3).distance_to(_chain[i - 1][2]) / HANDS)
		_time.append(by * (LAYS if s <= 0.7 else 1.0) + (_time[-1] if i > 0 else 0.0))


static func _row(s: float, what: int) -> Vector3:
	var n := PLACES.size()
	var i := clampi(floori(s), 0, n - 2)
	return (PLACES[i][what] as Vector3).cubic_interpolate(PLACES[i + 1][what], PLACES[maxi(i - 1, 0)][what], PLACES[mini(i + 2, n - 1)][what], clampf(s - i, 0.0, 1.0))


static func point(s: float) -> Vector3:
	return _row(s, 0).normalized()


static func hold(s: float) -> Vector3:
	return _row(s, 1)


static func stands(s: float) -> Vector3:
	return _row(s, 2)


## Where he looks and how far down.
static func looks(s: float) -> Vector2:
	var i := clampi(floori(s), 0, PLACES.size() - 2)
	return (PLACES[i][3] as Vector2).lerp(PLACES[i + 1][3], smoothstep(0.0, 1.0, s - i))


## The place in the chain that is most like this one. far: how unlike it still is.
static func _nearest(way: Vector3, at: Vector3) -> Vector2:
	if _chain.is_empty():
		_lay()
	var best := INF
	var out := 0.0
	for one: Array in _chain:
		var d: float = way.distance_to(one[1]) + 0.35 * at.distance_to(one[2])
		if d < best:
			best = d
			out = one[0]
	return Vector2(out, best)


static func _when(s: float) -> float:
	var k := clampf(s * 8.0, 0.0, _time.size() - 1.0)
	var i := mini(floori(k), _time.size() - 2)
	return lerpf(_time[i], _time[i + 1], k - i)


static func _where(t: float) -> float:
	var i := 0
	while i < _time.size() - 2 and t > _time[i + 1]:
		i += 1
	return (i + clampf((t - _time[i]) / maxf(_time[i + 1] - _time[i], 0.001), 0.0, 1.0)) / 8.0


func goes() -> bool:
	return _t >= 0.0


func share() -> float:
	if _t < 0.0 or _direct:
		return 0.0
	return smoothstep(0.0, SOFT, _t) * (1.0 - smoothstep(_long - SOFT, _long, _t))


func turned() -> void:
	for v: String in ["arm", "hand", "_goal", "_goal_hand", "_was", "_was_hand"]:
		var a: Vector3 = get(v)
		set(v, Vector3(-a.x, a.y, a.z))
	_t = -1.0
	_flipped = true


func drop() -> void:
	_t = -1.0


func lead(p: PackedFloat32Array, solve: PntFrogSolve, exact: bool, running: bool) -> void:
	near_home = 0.0
	var goal := PntPose.way(p[PntPose.AIM], p[PntPose.DEEP])
	var press := clampf(p[PntPose.PRESS], 0.0, 1.0)
	var at := PntPose.vec(p, PntPose.HAND_R)
	if press > 0.0 and solve != null:
		var lies := solve.rests(p)
		goal = lies if press > 0.99 or goal.dot(lies) < -0.95 else goal.slerp(lies, press)
	if exact or arm == Vector3.ZERO:
		if running or arm == Vector3.ZERO:
			_t = -1.0
			arm = goal
			hand = at
			slide = p[PntPose.SLIDE]
			_was_both = p[PntPose.BOTH]
			_goal = goal
			_goal_hand = at
		return
	if running:
		var off := rad_to_deg(goal.angle_to(_goal))
		var far := at.distance_to(_goal_hand)
		var other := _lies != (press > 0.5)
		var apart := solve._palm("l") - solve._palm("r") if solve != null else Vector3(-0.02, -0.14, 0)
		_lies = press > 0.5
		if _t < 0.0 and (rad_to_deg(goal.angle_to(arm)) > JUMPS.x or at.distance_to(hand) > JUMPS.y) or _t >= 0.0 and (other or not _lies and (off > 30.0 or far > 0.18)):
			_sets_out(goal, at, apart, solve)
		elif _flipped and _t < 0.0:               # it lay on the shoulder that is now the wrong one
			_lies = press > 0.5
			_sets_out(PntPose.way(180.0 - PntPose.aim_of(goal).x, PntPose.aim_of(goal).y) if _lies and goal.x > 0.0 else goal, at, apart, solve)
		_flipped = false
		_goal = goal
		_goal_hand = at
		if _t >= 0.0:
			_t += 1.0
			if _t >= _long:
				_t = -1.0
	if _t < 0.0:
		arm = goal
		hand = at
		slide = p[PntPose.SLIDE]
		_was_both = p[PntPose.BOTH]
		if press > 0.0 and press <= 0.99:         # half on his shoulder: this way, and not one that is worked out a second time
			var half := PntPose.aim_of(arm)
			p[PntPose.AIM] = half.x
			p[PntPose.DEEP] = half.y
			p[PntPose.PRESS] = 0.0
		return
	var into := smoothstep(0.0, minf(maxf(SOFT, _off * 2.2), _long), _t) if _turns else smoothstep(0.0, minf(maxf(maxf(SOFT, _off * 2.2), _was_hand.distance_to(hold(_from)) / (HANDS * 0.62)), _long * 0.8), _t)
	var home := smoothstep(maxf(_long - SOFT, 0.0), _long, _t)
	var way := goal
	var q := at
	var on := p[PntPose.SLIDE]
	var both := 0.0
	if _round_back:
		var b := smoothstep(0.0, 1.0, clampf(_t / _long, 0.0, 1.0))
		way = _between(_was, BACK, b * 2.0) if b < 0.5 else _between(BACK, goal, b * 2.0 - 1.0)
		q = _was_hand.lerp(at, b) + Vector3(-0.02, -0.03, 0.10) * sin(PI * b)
		on = lerpf(_was_slide, on, b)
	elif _direct:
		way = _between(_was, goal, home)
		q = _was_hand.lerp(at, home)
		on = lerpf(_was_slide, on, home)
	else:
		var u := clampf((_t - _off * 1.2) / maxf(_long - _off * 1.2, 1.0), 0.0, 1.0)
		u = u * (1.0 + 0.5 * u * (1.0 - u) * (1.0 - 2.0 * u))         # a little softer at both ends
		var s := _where(lerpf(_when(_from), _when(_to), u))
		if _lies:
			home = 1.0 - smoothstep(0.0, 0.8, s) if u < 1.0 else 1.0
		place = s
		both = smoothstep(TWO.x - 0.6, TWO.x + 0.4, s) * (1.0 - smoothstep(TWO.y - 0.2, TWO.y + 0.6, s))
		way = _between(_between(_was, point(s), into), goal, home)
		q = _was_hand.lerp(hold(s), into).lerp(at, home)
		on = lerpf(lerpf(_was_slide, -0.52, into), on, home)
	if _lies and not _direct and _off <= 1.5 and _was.x > 0.2 and _was.y < 0.75:      # up from low before him: clear of the knee that comes up under it
		q += Vector3(0.03, 0.05, 0.05) * sin(PI * minf(_t / 8.0, 1.0))
	if _lies:
		near_home = smoothstep(_long - 13.0, _long - 5.0, _t)
	if _off > 1.5 and _was.y < -0.6:          # out of the ground: the end of the pencil passes his face on our side
		var by := smoothstep(0.0, 3.0, _t) * (1.0 - smoothstep(7.0, 11.5, _t))
		if _behind:                                # round the far side of his head
			q += Vector3(0.05, 0.0, -0.07) * by
			way = (way + Vector3(0, 0, 0.45) * by).normalized()
		else:                                      # it stands too near: he leans back from it
			q += Vector3(0.07, -0.02, 0.07) * by
			p[PntPose.LEAN] -= 16.0 * by
			p[PntPose.NOD] -= 8.0 * by
		var takes := smoothstep(1.0, 8.0, _t)          # his far hand was the lower one: it lets go, and takes hold again over the other one
		both *= smoothstep(0.75, 1.0, takes)
		_was_both *= float(_t < 1.0)
		PntPose.put(p, PntPose.HAND_L, q + _was_far.lerp(Vector3(-0.05, 0.12, 0.03), takes) + Vector3(-0.07 * sin(PI * takes), 0, 0.0))
		p[PntPose.BOTH] *= smoothstep(0.75, 1.0, takes)
	arm = way
	hand = q
	slide = on
	PntPose.put(p, PntPose.HAND_R, hand)
	p[PntPose.SLIDE] = slide
	p[PntPose.PRESS] = 0.0
	var a := PntPose.aim_of(arm)
	p[PntPose.AIM] = a.x
	p[PntPose.DEEP] = a.y
	p[PntPose.BOTH] = maxf(lerpf(_was_both, p[PntPose.BOTH], smoothstep(0.0, _long, _t)), both * smoothstep(0.0, 2.0, _t))


func _sets_out(goal: Vector3, at: Vector3, far: Vector3, solve: PntFrogSolve) -> void:
	var a := _nearest(arm, hand)
	var b := _nearest(goal, at)
	_was = arm
	_was_far = far
	_behind = solve == null or (solve.middle_at + hand - solve.place("head")).x > 0.30
	_was_hand = hand
	_was_slide = slide
	_from = clampf(a.x, OUT_OF_GROUND.x, OUT_OF_GROUND.y) if arm.y < -0.6 else a.x            # out of the ground it comes up before him
	if arm.y >= -0.6 and hand.y > HIGH:        # his hands are over his head: from there it comes down behind his ear, not across his face
		_from = clampf(a.x, OVER.x + 0.2, OVER.y + 0.9)
	_to = 0.0 if _lies else b.x             # as he is bent now his shoulder may be anywhere; it is the end of the way all the same
	var gap := rad_to_deg(arm.angle_to(goal))
	if _lies and arm.x < -0.4 and arm.y < 0.3 and gap < 75.0 and not _flipped:      # it points behind him already: up onto his shoulder there, not once round him
		_from = minf(_from, 1.0)
	# over a goal that is near he needs no way round, unless his face lies between: that is between the places beside it and on his shoulder
	var face := minf(_from, _to) < OVER.x and maxf(_from, _to) > OVER.y
	_off = 0.0
	_direct = gap < NEAR and not face or absf(_from - _to) < 0.6
	_t = 0.0
	_round_back = _lies and solve != null and not solve.ground and arm.y < -0.45 and arm.x < 0.6        # in the air it hangs down: its point goes up behind his back
	if _round_back:
		_direct = true
		_long = maxf((rad_to_deg(arm.angle_to(BACK)) + rad_to_deg(BACK.angle_to(goal))) / (MOST * 0.62), 8.0)
	elif _direct:
		_long = maxf(maxf(gap / (MOST * 0.6), at.distance_to(hand) / (HANDS * 0.6)), 7.0)
	else:
		_off = rad_to_deg(arm.angle_to(point(_from))) / MOST
		_long = absf(_when(_to) - _when(_from)) * (1.0 if _flipped or _turns else 1.4) + 5.0 + _off * 1.2


static func _between(a: Vector3, b: Vector3, k: float) -> Vector3:
	if k <= 0.0 or a.dot(b) < -0.995:
		return a if k < 0.5 else b
	return b if k >= 1.0 else a.slerp(b, k).normalized()
