class_name PntFrogCloth
extends PntCloth
## The two ends of his scarf: wool that has a weight, so it hangs when he stands, streams when he runs and falls over late. It lies on his back and stays out of his big head.

const HIS_SCARF: Dictionary = {"fall": 0.00155, "air": 0.075, "goes": 0.05, "stiff": 0.05, "soft": 0.010, "wind": 2.3, "open": [-1.0, -1.0], "legs": 0.0, "back": 0.125}
const HIS_HEAD: Vector3 = Vector3(0.0, 0.125, 0.0)         # its middle, from the bone of the head
const HIS_HEAD_FAR: float = 0.205
const HIS_FACE: float = 0.20                   # as wide as we see his face
const HIS_FLUNG: Vector3 = Vector3(0.0095, 0.0075, 0.0030)          # out, back, up: body heights a step, each step
const HIS_TOGETHER: float = 0.34                # how much a part of it takes over from the part before it, in a step
const HIS_BENDS: float = 40.0                  # degrees between two parts at most
const HIS_FLAT: Vector3 = Vector3(0.343, 0.0, 0.939)      # which way its broad side looks at rest (pnt_frog.scarf)
const HIS_SHOWS: float = 0.80                  # how much of its broad side is turned to who looks on: a scarf that is seen from its edge is only a line
const HIS_BEFORE: float = 0.03                 # body heights before the knot it may come
const HIS_DEAD: float = 0.92                   # so much of what a push would give it as speed is lost: wool lies where it touches, it does not leap off

const HIS_WHIPS: Vector2 = Vector2(25.0, 40.0)             # degrees a part of it turns in a step at most, and while he flies round his pencil
const HIS_TURNED: float = 2.3                  # radians it may be turned before it shows its other side
const HIS_WRUNG: float = 0.62                  # radians one part may be turned against the part before it: more, and it is pinched to a knot like a bow tie
const HIS_TWISTS: float = 22.0                 # degrees it turns round itself in a step at most

var _s: PntSolve = null
var _ways: Array = []                          # chain -> which way each of its parts lay in the step before
var _twist: Dictionary = {}                    # bone -> how far it was turned round itself, radians
var _twisted: int = -1


func _init(of: PntFigure) -> void:
	super(of)
	for c in chains:
		c.how = HIS_SCARF
		for i in c.stiff.size():
			c.stiff[i] = lerpf(HIS_SCARF.stiff, HIS_SCARF.soft, pow(i / maxf(c.stiff.size() - 1.0, 1.0), 0.6))
			c.open[i] = -1.0


func step(s: PntSolve, feet: Vector2, facing: float, wind: Vector2) -> void:
	_s = s
	if _feet != Vector2.INF:
		for c in chains:                          # thick wool: what one part does the next one does too, it can't crack like a whip
			var v := c.p[0] - c.old[0]
			for i in range(1, c.p.size()):
				v = (c.p[i] - c.old[i]).lerp(v, HIS_TOGETHER)
				c.old[i] = c.p[i] - v
	super(s, feet, facing, wind)
	_calm(s)
	_flung(s)


## No part of it turns by more than so much in a step: it does not whip round for a single picture.
func _calm(s: PntSolve) -> void:
	var h := _to_world(s.spot[fig.id.head] + s.turn[fig.id.head] * HIS_HEAD)
	var most := deg_to_rad(HIS_WHIPS.y if (s as PntFrogSolve).flings > 0.0 else HIS_WHIPS.x)
	for k in chains.size():
		var c: Chain = chains[k]
		var now_: Array[Vector3] = []
		var was: Array = _ways[k] if _ways.size() > k else []
		for i in range(1, c.p.size()):
			var way := (c.p[i] - c.p[i - 1]).normalized()
			if was.size() >= i and way != Vector3.ZERO:
				var by := (was[i - 1] as Vector3).angle_to(way)
				if by > most and by < PI - 0.01:
					way = (was[i - 1] as Vector3).slerp(way, most / by)
					var to := c.p[i - 1] + way * c.len[i - 1]
					var moved := to - c.p[i]
					for n in range(i, c.p.size()):       # the rest comes along
						c.p[n] += moved
						c.old[n] += moved
			if i > 1 and Vector2(c.p[i].x - h.x, c.p[i].y - h.y).length() < HIS_FACE * 0.85 and c.p[i].z > h.z - 0.02:       # nor over his eyes
				c.p[i].z = h.z - 0.04
				way = (c.p[i] - c.p[i - 1]).normalized()
			now_.append(way)
		if _ways.size() <= k:
			_ways.append(now_)
		else:
			_ways[k] = now_


## While he flies round his pencil his scarf is flung outwards and stays behind.
func _flung(s: PntSolve) -> void:
	var f := s as PntFrogSolve
	if f != null and f.gust != Vector3.ZERO:
		for c in chains:
			for i in range(1, c.p.size()):
				c.old[i] -= Vector3(f.gust.x * _facing, f.gust.y, f.gust.z) * minf(i / 3.0, 1.0)
	if f == null or f.plant == Vector3.INF or f.flings <= 0.0:
		return
	var out := _to_world(s.spot[0]) - _to_world(f.plant)
	out.y = 0.0
	if out.length() < 0.3:
		return
	out = out.normalized()
	var back := Vector3(out.z, 0, -out.x) * -_facing
	for c in chains:
		for i in range(1, c.p.size()):
			c.old[i] -= (out * HIS_FLUNG.x + back * HIS_FLUNG.y + Vector3.UP * HIS_FLUNG.z) * minf(i / 3.0, 1.0) * f.flings


func _keep(c: Chain, upright: bool, low: float) -> void:
	if _trunk.is_empty():
		_trunk = [_to_world(_s.spot[0]), _to_world(_s.place("neck")), _to_world(_s.place("upper_l")), _to_world(_s.place("upper_r"))]
	var h := _to_world(_s.spot[fig.id.head] + _s.turn[fig.id.head] * HIS_HEAD)
	var back: float = c.how.back if upright else float(c.how.back) * 0.8
	var chest := _s.turn[fig.id.chest].z
	var ahead := Vector3(chest.x * _facing, 0, chest.z)
	for i in range(1, c.p.size()):
		var q := c.p[i]
		var front := (q - c.p[0]).dot(ahead) - HIS_BEFORE        # it hangs at his back; when he stops it swings up to his shoulder, not over his face
		if front > 0.0:
			q -= ahead * front * 0.9
		var far := HIS_HEAD_FAR * minf(0.55 + 0.2 * i, 1.0)       # its first part comes out from under his chin
		var d := q - h
		if d.length() < far and d.length() > 0.001:
			q = h + d.normalized() * far
		var seen := Vector2(q.x - h.x, q.y - h.y)
		if i > 1 and seen.length() < HIS_FACE and q.z > h.z - 0.05:        # never between us and his face: it slips off to the side
			var aside := seen.normalized() if seen.length() > 0.02 else Vector2(-_facing, 0)
			q += Vector3(aside.x, aside.y, 0) * (HIS_FACE - seen.length()) * 0.7
			q.z = lerpf(q.z, h.z - 0.05, 0.3)
		q = _off_back(q, back * minf(0.7 + 0.15 * i, 1.0))
		var ground := low + PntSolve.floor_at(q.z)
		if _floor and q.y < ground:                             # it lies in the grass, it does not slide on it
			c.old[i].x = lerpf(c.old[i].x, c.p[i].x, 0.3)
			q.y = ground
		c.old[i] += (q - c.p[i]) * HIS_DEAD
		var way := (q - c.p[i - 1]).normalized()
		if way == Vector3.ZERO:
			way = Vector3.DOWN
		if i > 1:
			var before := (c.p[i - 1] - c.p[i - 2]).normalized()
			var bend := before.angle_to(way)
			if bend > deg_to_rad(HIS_BENDS) and bend < PI - 0.01:
				way = before.slerp(way, deg_to_rad(HIS_BENDS) / bend)
		var over := (c.p[i - 1] + way * c.len[i - 1] - c.p[0]).dot(ahead) - HIS_BEFORE
		if over > 0.0:                                          # the bend may not carry it over his face either: it falls beside him
			way -= ahead * minf(over / c.len[i - 1], 1.0)
			way = (way + Vector3.DOWN * 0.25).normalized()
		var to := c.p[i - 1] + way * c.len[i - 1]
		var last := Vector2(to.x - h.x, to.y - h.y)
		if i > 1 and last.length() < HIS_FACE * 0.85 and to.z > h.z - 0.02:          # whatever pushed it there: it goes behind his head, not over his eyes
			to.z = h.z - 0.04
		c.old[i] += (to - q) * 0.5
		c.p[i] = to


## The chain knows where the wool goes, not how it lies. Its broad side is turned towards us, more towards its end, and rocks as it flutters.
func lay(s: PntSolve) -> void:
	super(s)
	if _feet == Vector2.INF:
		return
	var goes := steps != _twisted
	_twisted = steps
	for c in chains:
		var n := c.bones.size()
		var before := 0.0                          # at the knot it is held
		for i in n:
			var b := c.bones[i]
			var way := (s.turn[b] * c.rest[i]).normalized()
			var out := s.turn[b] * (HIS_FLAT - c.rest[i] * HIS_FLAT.dot(c.rest[i])).normalized()
			var us := Vector3.BACK - way * way.z
			var last: float = _twist.get(b, INF)
			var to := last if last < INF else 0.0
			if us.length() >= 0.2:
				var by := atan2(out.cross(us.normalized()).dot(way), out.dot(us.normalized()))
				if absf(by) > PI * 0.5:                # it has two broad sides
					by -= signf(by) * PI
				if last < INF and absf(by - last) > PI * 0.5 and absf(by - signf(by) * PI) < HIS_TURNED:       # and does not change them for a single picture
					by -= signf(by) * PI
				to = by
			if last < INF and goes:
				to = clampf(to, last - deg_to_rad(HIS_TWISTS), last + deg_to_rad(HIS_TWISTS))
			_twist[b] = to
			var k := HIS_SHOWS * smoothstep(-0.25, 0.45, (i + 0.6) / n)
			var rock := 0.30 * sin(steps * 0.11 - i * 0.85 + c.shake) * (i / float(n)) * power
			before = clampf(to * k + rock, before - HIS_WRUNG, before + HIS_WRUNG)
			s.turn[b] = Basis(way, before) * s.turn[b]
