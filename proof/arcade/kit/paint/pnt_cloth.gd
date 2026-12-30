class_name PntCloth
extends RefCounted
## Everything on a figure that hangs: coat, sash, scarf, braid, locks, ribbons. Each chain of bones falls, lags behind, feels the air and stays off the legs.
##   cloth.step(solve, feet, facing, wind)         once in every step in which the time runs
##   cloth.lay(solve)                              turns the bones; also in a frozen picture
## The points live in the world and keep their own swing, so a run, a turn, a blow or a stop pulls them along by itself, and they come late.
## A coat is a sheet: neighbours of a ring are sewn to each other. Pulled apart they draw folds, pushed together every second one goes out: a fold.
## What is nearer to its end is softer, so it never moves as a board.

## fall: body heights a step and step. air: how much of its speed the air takes in a step. goes: how much of the body's own speed it takes along by itself.
## stiff: how much it goes back to its cut at the waist, soft: the same at its end. wind: how much it feels. open: how far up its first and its last part may
## swing while he stands (1: straight down, 0: level, -1: straight up). legs: it lies round thighs and shins at this distance. back: off the back.
const KINDS: Dictionary = {
	"coat": {"fall": 0.0018, "air": 0.052, "goes": 0.10, "stiff": 0.34, "soft": 0.035, "wind": 0.8, "open": [0.74, 0.34], "legs": 0.084, "back": 0.0},
	"cape": {"fall": 0.0015, "air": 0.045, "goes": 0.12, "stiff": 0.26, "soft": 0.070, "wind": 0.8, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.0},
	"sash": {"fall": 0.0015, "air": 0.034, "goes": 0.05, "stiff": 0.05, "soft": 0.012, "wind": 1.2, "open": [0.45, -0.15], "legs": 0.092, "back": 0.0},
	"scarf": {"fall": 0.0010, "air": 0.050, "goes": 0.05, "stiff": 0.06, "soft": 0.010, "wind": 1.6, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.09},
	"ribbon": {"fall": 0.0008, "air": 0.055, "goes": 0.03, "stiff": 0.02, "soft": 0.006, "wind": 1.5, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.0},
	"hair": {"fall": 0.0015, "air": 0.022, "goes": 0.05, "stiff": 0.10, "soft": 0.010, "wind": 0.6, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.092},
	"tail": {"fall": 0.0004, "air": 0.10, "goes": 0.10, "stiff": 0.20, "soft": 0.10, "wind": 0.4, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.0},
	"wing": {"fall": 0.0002, "air": 0.15, "goes": 0.10, "stiff": 0.35, "soft": 0.20, "wind": 0.3, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.0},
}
const MOST: float = 0.13                   # a point never moves further in a step
const SEWN: float = 1.05                   # of their distance in the cut two neighbours come apart at most
const FOLDS: float = 0.86                  # and so near they come before the cloth goes out between them
const FLAPS: float = 0.075                 # what moves quickly through the air flutters, more at its end
const LIES: float = 0.5                    # so much of its cut is left when he lies or rolls: it falls flat over him
const ROUNDS: int = 3                      # how often in a step all that holds it together is asked
const SHIN: float = 0.74                   # a shin is thinner than a thigh
const HEM: float = 0.012                   # body heights the end stays over the floor
const SKULL: Vector4 = Vector4(0.0, 0.051, -0.012, 0.085)      # the head as a ball: its middle from the joint of the neck (left, up, ahead), and how thick it is with its hair
const EARS: float = 0.010                  # hair that hangs never comes further ahead than this, as long as it is as high as the face
const FACE_HIGH: Vector2 = Vector2(-0.13, 0.16)      # so high the face is, from the middle of the ball
const EYES: float = 0.095                  # so far from the middle of the face, as we see it, a ribbon stays
const WHIPS: float = 0.085                 # in place of MOST for hair when the head turns fast
const FAST: Vector2 = Vector2(0.05, 0.22)  # radians a step the head turns: from the first on hair is slower, at the second it is as slow as WHIPS
const TURNS_OFF: float = 0.034             # body heights
const DOWN: float = 0.30                   # body heights the hips are over the floor when he lies
const OVER_HIM: float = 0.085              # so far over thigh and shin a coat may lie on him then
const SINKS: float = 0.01                  # and so much a step what is higher comes down
const STILL: float = 0.002                 # body heights a step: less, and he does not move


class Chain:
	var bones: PackedInt32Array = []
	var root: int = 0
	var how: Dictionary = {}
	var p: PackedVector3Array = []         # in the world, in body heights, x never mirrored
	var old: PackedVector3Array = []
	var len: PackedFloat32Array = []
	var rest: PackedVector3Array = []      # the way of each bone in its cut
	var stiff: PackedFloat32Array = []
	var open: PackedFloat32Array = []
	var shake: float = 0.0
	var short: bool = false
	var shaft: Vector3 = Vector3.UP        # of a ribbon: the way of what it is tied to
	var ring: String = ""
	var angle: float = 0.0
	var out: float = 0.0                   # +1, -1: which way it goes when the cloth is pushed together
	var partner: int = -1                  # the chain on the other side of him


class Seam:                                # two neighbours of a ring
	var a: Chain
	var b: Chain
	var far: PackedFloat32Array = []


var fig: PntFigure
var chains: Array[Chain] = []
var seams: Array[Seam] = []
var steps: int = 0
var power: float = 1.0                     # calm mode takes it down
var _feet: Vector2 = Vector2.INF
var _facing: float = 1.0
var _floor: bool = true                    # there is ground under him
var _legs: PackedVector3Array = []         # hip, knee, ankle of each leg, in the world
var _bone: PackedVector3Array = []         # of each thigh and shin: where it begins, its way
var _long: PackedFloat32Array = []    # its length squared
var _trunk: PackedVector3Array = []        # hips and neck, and both shoulders
var _hip: Vector3 = Vector3.ZERO
var _head: Basis = Basis.IDENTITY          # left, up, ahead of the head in the world, and the middle of it
var _skull: Vector3 = Vector3.ZERO
var _spins: float = 0.0                    # radians the head turned in this step
var _lies: bool = false                    # he is down on the floor
var _still: bool = false                   # and does not move
var _before: PackedVector3Array = []


func _init(of: PntFigure) -> void:
	fig = of
	for d: Dictionary in of.loose:
		var c := Chain.new()
		for b: String in d.bones:
			c.bones.append(of.id[b])
		c.root = of.parent[c.bones[0]]
		c.how = KINDS.get(d.kind, KINDS.ribbon)
		c.short = d.get("short", false)
		c.shake = chains.size() * 1.7
		var n := c.bones.size()
		for i in n:
			var b := c.bones[i]
			c.len.append(of.at[b].distance_to(of.tip[b]))
			c.rest.append((of.tip[b] - of.at[b]).normalized())
			var k := i / maxf(n - 1.0, 1.0)
			c.stiff.append(lerpf(c.how.stiff, c.how.soft, pow(k, 0.6)) * (2.2 if c.short else 1.0))
			c.open.append(lerpf(c.how.open[0], c.how.open[1], k))
		if d.has("angle"):
			c.angle = d.angle
			c.ring = d.get("ring", String(d.bones[0]).rstrip("0123456789").rstrip("_").rstrip("0123456789"))
		c.p.resize(n + 1)
		c.old.resize(n + 1)
		chains.append(c)
	_sew()


## Which chains of a ring are neighbours. A coat is open before him and may be cut at the back.
func _sew() -> void:
	for i in chains.size():
		var c := chains[i]
		if c.ring == "":
			continue
		c.out = 1.0 if i % 2 == 0 else -0.55
		for j in chains.size():
			if j != i and chains[j].ring == c.ring and absf(360.0 - c.angle - chains[j].angle) < 2.0:
				c.partner = j
		if i + 1 >= chains.size() or chains[i + 1].ring != c.ring:
			continue
		var n := chains[i + 1]
		var cut := c.angle < 180.0 and n.angle > 180.0 and n.angle - c.angle < 0.62 * _usual_gap(c.ring)
		if cut or fig.at[c.bones[0]].distance_to(fig.at[n.bones[0]]) > 0.16:
			continue
		var s := Seam.new()
		s.a = c
		s.b = n
		for k in mini(c.bones.size(), n.bones.size()):
			s.far.append(fig.tip[c.bones[k]].distance_to(fig.tip[n.bones[k]]))
		seams.append(s)


func _usual_gap(ring: String) -> float:
	var all: Array[float] = []
	for i in chains.size() - 1:
		if chains[i].ring == ring and chains[i + 1].ring == ring:
			all.append(chains[i + 1].angle - chains[i].angle)
	return all.max() if not all.is_empty() else 0.0


func forget() -> void:
	_feet = Vector2.INF


func on_floor(yes: bool) -> void:
	_floor = yes


func _to_world(v: Vector3) -> Vector3:
	return Vector3(_feet.x + v.x * _facing, v.y - _feet.y, v.z)


func _to_pose(v: Vector3) -> Vector3:
	return Vector3((v.x - _feet.x) * _facing, v.y + _feet.y, v.z)


## feet: where he stands, in body heights of the world (px / tall).
func step(s: PntSolve, feet: Vector2, facing: float, wind: Vector2) -> void:
	steps += 1
	var fresh := _feet == Vector2.INF or feet.distance_to(_feet) > 1.5
	var went := Vector2.ZERO if fresh else feet - _feet
	if facing != _facing and not fresh:
		_other_side()
	_feet = feet
	_facing = facing
	_legs.clear()
	_trunk.clear()
	if s.fig.kind == "person":
		for side: String in ["l", "r"]:
			for b: String in ["thigh_", "shin_", "foot_"]:
				_legs.append(_to_world(s.place(b + side)))
		_trunk = [_to_world(s.spot[0]), _to_world(s.place("neck")), _to_world(s.place("upper_l")), _to_world(s.place("upper_r"))]
		_see_head(s, fresh)
	_hip = _to_world(s.spot[0])
	_bone.clear()
	_long.clear()
	for i: int in [0, 1, 3, 4] if not _legs.is_empty() else []:
		var ab := _legs[i + 1] - _legs[i]
		_bone.append(_legs[i])
		_bone.append(ab)
		_long.append(maxf(ab.length_squared(), 1e-6))
	var upright := s.turn[0].y.y > 0.55
	var low := -feet.y + HEM
	_lies = _floor and not upright and s.spot[0].y < DOWN and not _legs.is_empty()
	_still = _lies and _rests()
	for c in chains:
		_swing(c, s, fresh, went, wind, upright)
	for turn_ in ROUNDS:
		for m in seams:
			_hold_together(m)
		for c in chains:
			_keep(c, upright, low)
	if _lies:
		for c in chains:
			_lie_down(c)


## Where the head is, and how fast it turns.
func _see_head(s: PntSolve, fresh: bool) -> void:
	var t: Basis = s.turn[fig.id.head]
	var now := Basis(Vector3(t.x.x * _facing, t.x.y, t.x.z), Vector3(t.y.x * _facing, t.y.y, t.y.z), Vector3(t.z.x * _facing, t.z.y, t.z.z))
	_spins = 0.0 if fresh else now.z.angle_to(_head.z)
	_head = now
	_skull = _to_world(s.place("head")) + now.x * SKULL.x + now.y * SKULL.y + now.z * SKULL.z


## True: neither hips nor legs move in this step.
func _rests() -> bool:
	var now := _legs.duplicate()
	now.append(_to_world(Vector3.ZERO))
	var still := _before.size() == now.size()
	for i in now.size() if still else 0:
		still = still and now[i].distance_to(_before[i]) < STILL
	_before = now
	return still


## A coat on somebody who lies: it falls flat over him. Higher than his legs it sinks, and nothing lifts it any more.
func _lie_down(c: Chain) -> void:
	if float(c.how.legs) <= 0.0:
		return
	for i in range(1, c.p.size()):
		var q := c.p[i]
		var was := c.old[i]
		var top := _over_legs(q) + OVER_HIM
		q.y -= clampf(q.y - top, 0.0, SINKS)
		if _still:                                       # from now on it only settles
			q.y = minf(q.y, was.y)
			was = was.lerp(q, 0.30)
		else:
			was.y -= c.p[i].y - q.y
		c.p[i] = q
		c.old[i] = was


## How high the leg is that is nearest to this place.
func _over_legs(q: Vector3) -> float:
	var best := INF
	var high := q.y
	for k in 4:
		var a := _bone[k * 2]
		var ab := _bone[k * 2 + 1]
		var on := a + ab * clampf((q - a).dot(ab) / _long[k], 0.0, 1.0)
		var d := on.distance_squared_to(q)
		if d < best:
			best = d
			high = on.y
	return high


## He turned round: his picture is mirrored, so what hung on his left hangs on his right now, and goes on swinging where it was.
func _other_side() -> void:
	for i in chains.size():
		var c := chains[i]
		if c.partner > i and chains[c.partner].p.size() == c.p.size():
			var o := chains[c.partner]
			var p := c.p
			var old := c.old
			c.p = o.p
			c.old = o.old
			o.p = p
			o.old = old


func _swing(c: Chain, s: PntSolve, fresh: bool, went: Vector2, wind: Vector2, upright: bool) -> void:
	var how := c.how
	var rb: Basis = s.turn[c.root]
	var start := _to_world(s.spot[c.root] + rb * ((fig.at[c.bones[0]] - fig.at[c.root]) * s.size[c.root]))
	var n := c.p.size()
	if fresh:
		var q := start
		for i in n:
			c.p[i] = q
			c.old[i] = q
			if i < c.bones.size():
				var r := rb * c.rest[i]
				q += Vector3(r.x * _facing, r.y, r.z) * c.len[i]
	var p := c.p
	var old := c.old
	old[0] = p[0]
	p[0] = start
	var last := start
	c.shaft = Vector3(rb.y.x * _facing, rb.y.y, rb.y.z).normalized()
	var shake := c.shake
	var loose := upright or float(how.legs) <= 0.0
	var along := Vector3(went.x, -went.y, 0)
	var goes: float = how.goes
	var air: float = how.air
	var fall: float = how.fall
	var takes: float = how.wind * power
	var turned := Quaternion.IDENTITY
	var most := lerpf(MOST, WHIPS, smoothstep(FAST.x, FAST.y, _spins)) if c.how == KINDS.hair else MOST
	for i in range(1, n):
		var at := p[i]
		var part := float(i) / n
		var own := at - old[i]
		var gust := sin(steps * 0.041 + at.x * 2.1 + shake) * 0.6 + sin(steps * 0.093 + shake * 2.3 + i) * 0.4
		var blows := Vector3(wind.x * (0.75 + 0.5 * gust), -wind.y + 0.12 * absf(wind.x) * gust, 0.35 * wind.x * sin(steps * 0.067 + shake)) * takes * part
		# the air holds it back, more the faster it flies; a little of the body's own speed goes into it by the seam
		var speed := own.length()
		var flaps := sin(steps * 0.40 - i * 1.3 + shake * 0.8) * speed * part * FLAPS * power
		own -= own * minf(air * (0.5 + speed * 14.0), 0.6)
		own += Vector3(0.0, flaps, flaps * 0.5)
		own += (along - own) * goes * (1.0 - part * 0.7)
		old[i] = at
		at += (own + blows - Vector3(0, fall, 0)).limit_length(most)
		# its cut pulls it back: each part to where it would go on from the part above it
		var r := rb * c.rest[i - 1]
		var home := turned * Vector3(r.x * _facing, r.y, r.z)
		var stiff := c.stiff[i - 1] if loose else c.stiff[i - 1] * LIES
		at = at.lerp(last + home * c.len[i - 1], stiff)
		p[i] = at
		var now := (at - last).normalized()
		last = at
		if home.dot(now) > -0.98 and now != Vector3.ZERO:
			turned = Quaternion(home, now) * turned
	c.p = p
	c.old = old


## Neighbours: not further apart than they are sewn; nearer than a part of it the cloth goes out or in between them.
func _hold_together(m: Seam) -> void:
	var p := m.a.p
	var q := m.b.p
	var a_out := m.a.out
	var b_out := m.b.out
	var i := 0
	for far in m.far:
		i += 1
		var pi := p[i]
		var qi := q[i]
		var d := qi - pi
		var l := d.length()
		if l > far * SEWN and l > 0.0:
			var by := d * (0.42 * (l - far * SEWN) / l)
			p[i] = pi + by
			q[i] = qi - by
		elif l < far * FOLDS:
			var by := 0.45 * (far * FOLDS - l) * (0.15 if _lies else 1.0)      # when he lies 'out from him' would be up into the air
			var o := pi - Vector3(_hip.x, pi.y, _hip.z)
			o = o.normalized() * by if o.length_squared() > 1e-6 else Vector3.ZERO
			var side := d * (0.5 * by / maxf(l, 0.004))
			p[i] = pi + (o * a_out - side)
			q[i] = qi + (o * b_out + side)
	m.a.p = p
	m.b.p = q


## As long as it was cut, off the legs and the back, not over its most, over the floor.
func _keep(c: Chain, upright: bool, low: float) -> void:
	var how := c.how
	var off: float = how.legs
	var back: float = how.back
	if not upright:
		off *= 0.9
	elif off > 0.0:                                # while he turns fast the cloth flies wider, or the knee shines through between two chains
		off += TURNS_OFF * smoothstep(FAST.x, FAST.y, _spins)
	var capped: bool = upright and off > 0.0 and c.open[0] > -1.0
	var legs := off > 0.0 and not _legs.is_empty()
	var trunk := not legs and back > 0.0 and not _trunk.is_empty()
	var eyes := upright and not legs and not trunk and not _trunk.is_empty() and how == KINDS.ribbon and _head.z.z > -0.15
	var p := c.p
	var from := p[0]
	var tied := false                              # its knot is before the face: then it lies along the shaft
	var shaft := c.shaft
	if eyes:
		var d := from - (_skull + _head.z * 0.05)
		tied = d.z > 0.0 and Vector2(d.x, d.y).length() < EYES
		if shaft.dot(d) < 0.0:
			shaft = -shaft
	for i in range(1, p.size()):
		var q := p[i]
		if legs:
			q = _off_legs(q, off)
			if i > 1:                              # the knee must not come through between two points either
				var mid := (q + from) * 0.5
				var push := _off_legs(mid, off) - mid
				if push != Vector3.ZERO:
					q += push
					from += push * 0.8
					p[i - 1] = from
		elif trunk:
			q = _off_head(_off_back(q, back))
		elif eyes:
			q = from + shaft * c.len[i - 1] if tied else _off_eyes(q)
		var d := (q - from).normalized()
		if d == Vector3.ZERO:
			d = Vector3.DOWN
		if capped and d.y > -c.open[i - 1]:        # it swings out in a bow, the waist does not fly up
			var most := c.open[i - 1]
			var flat := Vector3(d.x, 0, d.z)
			var goal := flat.normalized() * sqrt(1.0 - most * most) - Vector3(0, most, 0)
			d = d.lerp(goal, 0.6).normalized()
		q = from + d * c.len[i - 1]
		if _floor:
			q.y = maxf(q.y, low + PntSolve.floor_at(q.z))
		p[i] = q
		from = q
	c.p = p


## Out of thigh and shin, away from the middle of the body.
func _off_legs(q: Vector3, off: float) -> Vector3:
	for k in 4:
		var to := q - _bone[k * 2]
		var ab := _bone[k * 2 + 1]
		var u := clampf(to.dot(ab) / _long[k], 0.0, 1.0)
		var d := to - ab * u
		var l := d.length_squared()
		if l >= off * off:                       # most are far enough
			continue
		var r := off * (lerpf(1.0, SHIN, u) if k % 2 == 0 else SHIN)
		if l < r * r:
			l = sqrt(l)
			var out := d / l if l > 0.004 else (q - _hip).normalized()
			q += out * (r - l)
	return q


## Off back and neck, and off the shoulders: a braid lies on them, it does not go through.
func _off_back(q: Vector3, off: float) -> Vector3:
	for k in 2:
		var a := _trunk[k * 2]
		var ab := _trunk[k * 2 + 1] - a
		var u := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var d := q - a - ab * u
		var r := off * (1.0 - 0.35 * smoothstep(0.85, 1.0, u)) if k == 0 else off * 0.72
		var l := d.length()
		if l < r and l > 0.001:
			q += d / l * (r - l)
	return q


## Off the head, and behind the ears: a braid never lies over the face.
func _off_head(q: Vector3) -> Vector3:
	var d := q - _skull
	if d.length_squared() > 0.09:
		return q
	var up := d.dot(_head.y)
	var ahead := d.dot(_head.z)
	if ahead > EARS and up > FACE_HIGH.x and up < FACE_HIGH.y:
		q -= _head.z * (ahead - EARS)
		d = q - _skull
	var l := d.length()
	if l < SKULL.w and l > 0.001:
		q += d / l * (SKULL.w - l)
	return q


## A ribbon on the shaft goes round the face, it is no blindfold: out of the way as we see it, to the side on which it hangs.
func _off_eyes(q: Vector3) -> Vector3:
	var d := q - (_skull + _head.z * 0.05)
	var far := Vector2(d.x, d.y).length()
	if d.z < 0.0 or far >= EYES or far < 0.001:
		return q
	return q + Vector3(d.x, d.y, 0.0) / far * (EYES - far)


## Turns the bones along the chains. In a frozen picture the body can change its pose while no step goes by (a hit): then each chain goes along with where it hangs.
func lay(s: PntSolve) -> void:
	if _feet == Vector2.INF:
		return
	for c in chains:
		var rb: Basis = s.turn[c.root]
		var p := c.p
		var along := s.spot[c.root] + rb * ((fig.at[c.bones[0]] - fig.at[c.root]) * s.size[c.root]) - _to_pose(p[0])
		var a := _to_pose(p[0]) + along
		for i in c.bones.size():
			var b := c.bones[i]
			var e := _to_pose(p[i + 1]) + along
			var rest := rb * c.rest[i]
			var now := (e - a).normalized()
			if rest.dot(now) < -0.995:
				rest = rest.rotated(Vector3.BACK, 0.12)
			rb = Basis(Quaternion(rest.normalized(), now)) * rb
			s.turn[b] = rb
			s.spot[b] = a
			s.size[b] = 1.0
			a = e
