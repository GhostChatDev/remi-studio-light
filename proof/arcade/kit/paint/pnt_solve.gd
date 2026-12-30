class_name PntSolve
extends RefCounted
## From a pose to the bones of a person: where each joint is and how it is turned. No screen is needed, so tests and hit boxes can ask it too.
##   var s := PntSolve.new(figure);  s.pose(numbers);  s.place("hand_r")          x ahead, y up, z near, length 1 = the body
## Hands and feet are given, elbows and knees follow, so a foot that is said to stand does stand.

const NEAR: float = 2.8                    # how far away the one who looks stands: what comes near gets larger, as drawn
const EYE: float = 0.55                    # and how high
const REACH: float = 0.995
## How thick he is round his joints, body heights: what may touch the floor when he rolls or lies.
const THICK: Dictionary = {"hips": 0.095, "chest": 0.105, "neck": 0.05, "head": 0.075, "upper_l": 0.05, "upper_r": 0.05, "lower_l": 0.036, "lower_r": 0.036, "hand_l": 0.026, "hand_r": 0.026,
	"thigh_l": 0.085, "thigh_r": 0.085, "shin_l": 0.050, "shin_r": 0.050, "foot_l": 0.036, "foot_r": 0.036, "toes_l": 0.016, "toes_r": 0.016}

var fig: PntFigure
var turn: Array[Basis] = []                # of every bone, in the space of the pose
var spot: PackedVector3Array = []          # its joint
var size: PackedFloat32Array = []          # how much larger it is drawn
var weapon_way: Vector3 = Vector3.UP
var ground: bool = true                    # there is a floor at height 0: a blade that would go into it sweeps along it, nearer to us
var _i: Dictionary = {}
var _len: Dictionary = {}
var _grip_rest: Dictionary = {}
var _curl: Dictionary = {}                 # the axis about which fingers close
var _ball: Dictionary = {}                 # from the ball of the foot to the ankle, at rest


func _init(of: PntFigure) -> void:
	fig = of
	_i = of.id
	turn.resize(of.names.size())
	turn.fill(Basis.IDENTITY)
	spot = of.at.duplicate()
	size.resize(of.names.size())
	size.fill(1.0)
	if of.kind != "person":
		return
	for s: String in ["l", "r"]:
		for pair: Array in [["upper_", "lower_"], ["lower_", "hand_"], ["thigh_", "shin_"], ["shin_", "foot_"]]:
			_len[pair[0] + s] = of.at[_i[pair[0] + s]].distance_to(of.at[_i[pair[1] + s]])
		_ball[s] = of.at[_i["foot_" + s]] - (of.at[_i["toes_" + s]] * Vector3(1, 0, 1))
		var k: Array = of.marks.knuckles[s]
		var fingers := (of.at[_i["fingers_" + s]] - of.at[_i["hand_" + s]]).normalized()
		_grip_rest[s] = _frame(Vector3(k[0], k[1], k[2]), fingers)
		var axis: Vector3 = _grip_rest[s].y          # closing brings the fingers to the body and down, never to the back of the hand
		var inward := Vector3(-0.7 if s == "l" else 0.7, -0.7, 0)
		_curl[s] = axis if axis.cross(fingers).dot(inward) > 0.0 else -axis


## Axes out of one way that counts and one that shows about where the second lies.
static func _frame(main: Vector3, about: Vector3) -> Basis:
	var y := main.normalized()
	var x := about - y * about.dot(y)
	x = x.normalized() if x.length_squared() > 1e-8 else y.cross(Vector3(0.31, 0.5, 0.8)).normalized()
	return Basis(x, y, x.cross(y))


## A turn from own axes (x left, y up, z ahead) to the picture, looking `deg` towards us.
static func heading(deg: float) -> Basis:
	var a := deg_to_rad(deg)
	var c := cos(a)
	var s := sin(a)
	return Basis(Vector3(s, 0, -c), Vector3.UP, Vector3(c, 0, s))


func place(bone: String) -> Vector3:
	return spot[_i[bone]]


## Any place of the figure at rest that hangs on a bone.
func carried(bone: String, rest: Vector3) -> Vector3:
	var b: int = _i[bone]
	return spot[b] + turn[b] * ((rest - fig.at[b]) * size[b])


## Where a place of the pose is in the picture: x ahead and y down, in body heights.
static func seen(p: Vector3) -> Vector2:
	var k := NEAR / (NEAR - minf(p.z, NEAR - 0.5))
	return Vector2(p.x * k, -(EYE + (p.y - EYE) * k))


## The floor is a line in the picture. What stands nearer to us than he does would be drawn below it, so it stays this much higher.
static func floor_at(z: float) -> float:
	return EYE * maxf(z, 0.0) / NEAR


func _lay(b: int, basis: Basis, place_: Vector3, large: float = 1.0) -> void:
	turn[b] = basis
	spot[b] = place_
	size[b] = large


## A child that stands still on its parent, or is turned to `basis`.
func _follow(b: int, basis: Variant = null) -> void:
	var p := fig.parent[b]
	spot[b] = spot[p] + turn[p] * ((fig.at[b] - fig.at[p]) * size[p])
	turn[b] = basis if basis != null else turn[p]
	size[b] = size[p]


func pose(p: PackedFloat32Array) -> void:
	var tumble := Basis(Vector3.BACK, deg_to_rad(-p[PntPose.TUMBLE])) * Basis(Vector3.UP, deg_to_rad(-p[PntPose.ROUND]))
	var hips_at := PntPose.vec(p, PntPose.HIPS)
	var hips := Basis(Vector3.BACK, deg_to_rad(-p[PntPose.LEAN])) * heading(p[PntPose.YAW]) * Basis(Vector3.RIGHT, deg_to_rad(p[PntPose.BOW])) * Basis(Vector3.BACK, deg_to_rad(-p[PntPose.SIDE]))
	var chest := Basis(Vector3.BACK, deg_to_rad(-p[PntPose.LEAN] - p[PntPose.BEND])) * heading(p[PntPose.YAW] + p[PntPose.TWIST]) * Basis(Vector3.RIGHT, deg_to_rad(p[PntPose.BOW] + p[PntPose.CRUNCH])) * Basis(Vector3.BACK, deg_to_rad(-p[PntPose.TIP]))
	hips = tumble * hips
	chest = tumble * chest
	if tumble != Basis.IDENTITY:               # it turns over round its middle
		var mid := Vector3(hips_at.x, hips_at.y + 0.06, hips_at.z)
		hips_at = mid + tumble * (hips_at - mid)
	_lay(_i.hips, hips, hips_at)
	var qh := hips.get_rotation_quaternion()
	var qc := chest.get_rotation_quaternion()
	var part := [0.25, 0.6, 1.0]
	for k in 3:
		_follow(_i[["spine", "belly", "chest"][k]], Basis(_way(qh, qc, part[k], p[PntPose.TWIST])))
	var head := tumble * heading(p[PntPose.LOOK]) * Basis(Vector3.RIGHT, deg_to_rad(p[PntPose.NOD])) * Basis(Vector3.BACK, deg_to_rad(-p[PntPose.TILT]))
	_follow(_i.neck, Basis(qc.slerp(head.get_rotation_quaternion(), 0.45)))
	_follow(_i.head, head)
	_follow(_i.eye_l)
	_follow(_i.eye_r)
	var middle := spot[_i.chest] + turn[_i.chest] * Vector3(0, 0.10, 0)
	_legs(p, tumble, hips_at)
	_arms(p, middle, tumble)
	if p[PntPose.REST] > 0.0:                  # he rolls or lies: up or down until he touches the floor
		var off := Vector3(0, -lowest() * minf(p[PntPose.REST], 1.0), 0)
		for b in _first_loose():
			spot[b] += off
	if _i.has("weapon"):
		_weapon(p, tumble)
	for b in fig.names.size():
		if b >= _first_loose() and fig.parent[b] >= 0:
			_follow(b)


func _first_loose() -> int:
	return _i.eye_r + 1


## Between two turns; more than half a circle of twist goes on round, not back.
static func _way(a: Quaternion, b: Quaternion, k: float, twist: float) -> Quaternion:
	if absf(twist) < 170.0:
		return a.slerp(b, k)
	return a.slerpni(b, k)


## Two bones to a goal: the middle joint bends towards `pole`. -> [middle joint, end, how much longer they had to be]
static func _two(from: Vector3, goal: Vector3, a: float, b: float, pole: Vector3) -> Array:
	var d := goal - from
	var far := d.length()
	var way := d / maxf(far, 1e-5)
	var most := (a + b) * REACH
	var least := absf(a - b) + 0.02
	var reach := clampf(far, least, most)
	var x := (reach * reach + a * a - b * b) / (2.0 * reach)
	var y := sqrt(maxf(a * a - x * x, 0.0))
	var out := pole - way * pole.dot(way)
	out = out.normalized() if out.length_squared() > 1e-8 else way.cross(Vector3(0.3, 0.2, 1)).normalized()
	return [from + way * x + out * y, from + way * reach, out]


func _limb(upper: String, lower: String, mid: Vector3, end: Vector3, bend: Vector3, rest_bend: Vector3) -> void:
	for pair: Array in [[upper, spot[_i[upper]], mid], [lower, mid, end]]:
		var b: int = _i[pair[0]]
		var rest: Vector3 = (fig.at[_i[lower]] - fig.at[b]) if b == _i[upper] else (_end_rest(lower) - fig.at[b])
		var now := _frame(pair[2] - pair[1], bend)
		turn[b] = now * _frame(rest, rest_bend).inverse()
		spot[b] = pair[1]


func _end_rest(lower: String) -> Vector3:
	return fig.at[_i[("hand_" if lower.begins_with("lower") else "foot_") + lower.right(1)]]


func _legs(p: PackedFloat32Array, tumble: Basis, hips_at: Vector3) -> void:
	for s: String in ["l", "r"]:
		var k: int = PntPose.FOOT_L if s == "l" else PntPose.FOOT_R
		var ball := PntPose.vec(p, k)
		var foot := heading(p[k + 4])
		if p[k + 3] < 0.0:                       # on the heel: the ball of the foot goes up, not the heel into the floor
			ball.y += sin(deg_to_rad(-p[k + 3])) * 0.13
		var heel := foot * Basis(Vector3.RIGHT, deg_to_rad(p[k + 3]))
		if tumble != Basis.IDENTITY:
			var mid := Vector3(hips_at.x, PntPose.vec(p, PntPose.HIPS).y + 0.06, hips_at.z)
			ball = mid + tumble * (ball - mid)
			foot = tumble * foot
			heel = tumble * heel
		var rest_ball: Vector3 = fig.at[_i["toes_" + s]] * Vector3(1, 0, 1)
		var ankle: Vector3 = ball + heel * _ball[s]
		_follow(_i["thigh_" + s])
		var pole := (foot.z + turn[_i.hips].z * 0.8).normalized() + Vector3(0, 0.15, 0)
		var got := _two(spot[_i["thigh_" + s]], ankle, _len["thigh_" + s], _len["shin_" + s], pole)
		_limb("thigh_" + s, "shin_" + s, got[0], got[1], got[2], Vector3(0, 0, 1))
		for b: String in ["thigh_" + s, "shin_" + s, "foot_" + s, "toes_" + s]:
			size[_i[b]] = 1.0
		var f: int = _i["foot_" + s]
		turn[f] = heel
		spot[f] = got[1]
		var t: int = _i["toes_" + s]
		spot[t] = spot[f] + turn[f] * (fig.at[t] - fig.at[f])
		var flat_toes: float = clampf(1.0 - ball.y / 0.05, 0.0, 1.0)
		turn[t] = Basis(heel.get_rotation_quaternion().slerp(foot.get_rotation_quaternion(), flat_toes if p[k + 3] > 0.0 else 0.0))
		if rest_ball == Vector3.ZERO:
			turn[t] = heel


func _arms(p: PackedFloat32Array, middle: Vector3, tumble: Basis) -> void:
	var has_weapon := _i.has("weapon")
	var way := Vector3.RIGHT.rotated(Vector3.UP, -deg_to_rad(p[PntPose.DEEP]))
	way = tumble * way.rotated(Vector3.BACK, deg_to_rad(p[PntPose.AIM]))
	weapon_way = way
	var long := 1.0 + p[PntPose.LONG]
	var goal_r := middle + tumble * PntPose.vec(p, PntPose.HAND_R)
	var goal_l := middle + tumble * PntPose.vec(p, PntPose.HAND_L)
	if has_weapon:
		goal_l = goal_l.lerp(goal_r + way * p[PntPose.GRIP], p[PntPose.BOTH])
	if ground and p[PntPose.REST] < 0.5:       # no hand goes into the floor
		goal_r.y = maxf(goal_r.y, 0.03)
		goal_l.y = maxf(goal_l.y, 0.03)
	for s: String in ["r", "l"]:
		var goal := goal_r if s == "r" else goal_l
		var clav: int = _i["clav_" + s]
		_follow(clav)
		# the shoulder goes along with a far reach
		var from := spot[clav] + turn[clav] * (fig.at[_i["upper_" + s]] - fig.at[clav])
		var pull := (goal - from).limit_length(0.25) * 0.14 + Vector3(0, maxf(goal.y - from.y, 0.0) * 0.10, 0)
		var old := (from - spot[clav]).normalized()
		turn[clav] = Basis(Quaternion(old, (from + pull - spot[clav]).normalized())) * turn[clav]
		_follow(_i["upper_" + s], Basis.IDENTITY)
		size[_i["upper_" + s]] = 1.0
		var pole: Vector3 = tumble * PntPose.vec(p, PntPose.ELBOW_R if s == "r" else PntPose.ELBOW_L)
		var k := long if s == "r" else 1.0 + (long - 1.0) * p[PntPose.BOTH]
		var got := _two(spot[_i["upper_" + s]], goal, _len["upper_" + s] * k, _len["lower_" + s] * k, pole)
		if s == "l" and has_weapon and p[PntPose.BOTH] > 0.01:       # the palm shall lie on the shaft, not the wrist
			turn[_i.lower_l] = _frame(got[1] - got[0], got[2]) * _frame(fig.at[_i.hand_l] - fig.at[_i.lower_l], _bend_of(s)).inverse()
			_hand(s, got[1], p, way, has_weapon)
			goal -= (_palm(s) - got[1]) * p[PntPose.BOTH]
			got = _two(spot[_i["upper_" + s]], goal, _len["upper_" + s] * k, _len["lower_" + s] * k, pole)
		_limb("upper_" + s, "lower_" + s, got[0], got[1], got[2], _bend_of(s))
		_hand(s, got[1], p, way, has_weapon)
		if s == "r":
			goal_r = got[1]
			if has_weapon:
				goal_l = goal_l.lerp(_palm("r") + way * p[PntPose.GRIP], p[PntPose.BOTH])


## The middle from which the hands are counted.
func hands_middle() -> Vector3:
	return spot[_i.chest] + turn[_i.chest] * Vector3(0, 0.10, 0)


## The lowest place of the body, without cloth and weapon.
func lowest(as_seen: bool = true) -> float:
	var least := INF
	for b: String in THICK:
		var i: int = _i[b]
		var c := spot[i]
		if b == "head":                         # its bone sits in the neck, the skull above it
			c += turn[i] * Vector3(0, 0.055, 0.01)
		least = minf(least, c.y - minf(float(THICK[b]), fig.at[i].y) - (floor_at(c.z) if as_seen else 0.0))
	return least


## The weapon lies in the near hand. Neither its point nor its butt goes into the floor: it lies down along it, and near the floor it lies flat.
func _weapon(p: PackedFloat32Array, tumble: Basis) -> void:
	var way := weapon_way
	var long := 1.0 + p[PntPose.LONG]
	var roll := Basis(way, deg_to_rad(p[PntPose.FLAT]))
	var from := _palm("r")
	if ground:
		var ends := fig.weapon_ends()
		if p[PntPose.DROP] > 0.0:
			from = from.lerp(Vector3(spot[0].x - 0.10, 0.03 + floor_at(0.30), 0.30), p[PntPose.DROP])
			way = way.lerp(Vector3(way.x, 0.0, way.z * 0.2).normalized(), p[PntPose.DROP]).normalized()
		var low := maxf(from.y, 0.03 + floor_at(from.z))
		for turn_ in 3:                          # where the ends come nearer the floor is higher
			var tip := maxf(ends.y * long, 0.01)
			var butt := maxf(-ends.x * long, 0.01)
			var least := maxf((0.025 + floor_at(from.z + way.z * tip) - low) / tip, -1.0)      # so steep the point may go down
			var most := minf((low - 0.025 - floor_at(from.z - way.z * butt)) / butt, 1.0)       # and so steep the butt
			var up := clampf(way.y, least, maxf(most, least))
			if absf(up - way.y) < 0.0001:
				break
			var flat := Vector3(way.x, 0, way.z + 0.25 * signf(way.z + 0.001) * float(absf(way.x) < 0.2))
			way = Vector3(0, up, 0) + flat.normalized() * sqrt(1.0 - up * up)
		weapon_way = way
		var lies := (1.0 - smoothstep(0.05, 0.16, from.y - floor_at(from.z))) * (1.0 - smoothstep(0.05, 0.3, absf(way.y)))
		roll = Basis(way, deg_to_rad(lerpf(p[PntPose.FLAT], 78.0, lies)))
	var broad := Vector3.BACK - way * way.z
	broad = broad.normalized() if broad.length_squared() > 0.02 else Vector3.UP
	var z := roll * broad
	_lay(_i.weapon, Basis(way.cross(z), way, z), from - way * p[PntPose.SLIDE], long)


## Where the elbow points at rest.
func _bend_of(s: String) -> Vector3:
	var up := fig.at[_i["lower_" + s]] - fig.at[_i["upper_" + s]]
	return up.normalized() - (fig.at[_i["hand_" + s]] - fig.at[_i["lower_" + s]]).normalized()


## The middle of the closed hand.
func _palm(s: String) -> Vector3:
	var h: int = _i["hand_" + s]
	var rest := (fig.at[_i["fingers_" + s]] - fig.at[h]) * 0.80 + _inner(s) * 0.016
	return spot[h] + turn[h] * rest * size[h]


## Out of the palm, at rest.
func _inner(s: String) -> Vector3:
	var g: Basis = _grip_rest[s]
	return (_curl[s] as Vector3).cross(g.x)


func _hand(s: String, at_: Vector3, p: PackedFloat32Array, way: Vector3, has_weapon: bool) -> void:
	var h: int = _i["hand_" + s]
	var fore: Vector3 = turn[_i["lower_" + s]] * (fig.at[h] - fig.at[_i["lower_" + s]]).normalized()
	var free: Basis = turn[_i["lower_" + s]]
	var holds := has_weapon and (s == "r" or p[PntPose.BOTH] > 0.5)
	var basis := free
	if holds:
		var side := way if s == "r" or p[PntPose.GRIP] < 0.0 else way
		var g: Basis = _frame(side, fore) * (_grip_rest[s] as Basis).inverse()
		basis = Basis(free.get_rotation_quaternion().slerp(g.get_rotation_quaternion(), 0.92))
	if s == "l" and p[PntPose.PRESS] > 0.0:           # flat on an edge or a wall: the fingers along it, the palm to it
		var out_of := PntPose.way(p[PntPose.PRESS + 1], 0.0)
		var along := Vector3(out_of.y, -out_of.x, 0)
		var f := _frame((fig.at[_i.fingers_l] - fig.at[h]).normalized(), _inner(s))
		basis = Basis(basis.get_rotation_quaternion().slerp((_frame(along, -out_of) * f.inverse()).get_rotation_quaternion(), minf(p[PntPose.PRESS], 1.0)))
	_lay(h, basis, at_, 1.0)
	var curl: float = p[PntPose.FIST_R if s == "r" else PntPose.FIST_L]
	var axis: Vector3 = _curl[s]
	_follow(_i["fingers_" + s], basis * Basis(axis, curl * 1.45))
	_follow(_i["tips_" + s], basis * Basis(axis, curl * 2.9))
	var th: int = _i["thumb_" + s]                # the thumb comes from the other side
	var out := (fig.tip[th] - fig.at[th]).normalized()
	_follow(th, basis * Basis(out.cross(_inner(s)).normalized(), curl * 0.75) * Basis(axis, curl * 0.35))
