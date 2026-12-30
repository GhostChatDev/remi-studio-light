class_name PntFrogRun
extends RefCounted
## How Remi runs: not a man's jog but a gallop of frog's bounds. He squats on his spread toes, both legs push one after the other until each is one long line behind him, he
## flies, folds them under him and comes down on his toes again, under his hips and not before them.
## Everything goes by the way he has really gone, not by time: a foot that carries lies still in the world at any speed.
##   var p := run.step(p, went, running)       p: the pose "run"; went: body heights he went ahead in this step
##   run.begin(from)  out of standing;  run.lands()  out of the air;  run.turns(from)  he looks the other way since this step: he hops round and shows us his front
##   run.slows(went)  he loses his speed: then  run.brakes(from)  and  p := run.stop(...)  while  run.brake >= 0
##   run.landed = "l" or "r" in the step in which that foot slaps down, for a puff;  run.skids: it slides on on its heel

## One round of the gait, 0 to 1: [when, how much] in rows that close to a ring. long: body heights in one round.
const GALLOP: Dictionary = {
	"long": 1.36,
	"l": [0.0, 0.42, 0.10], "r": [0.13, 0.56, 0.12],            # comes down, lets go, and how far before his hips it comes down
	"high": [[0.0, 0.345], [0.10, 0.293], [0.24, 0.276], [0.40, 0.330], [0.55, 0.400], [0.72, 0.430], [0.88, 0.402]],
	"ahead": [[0.0, -0.02], [0.24, 0.0], [0.50, 0.045], [0.75, 0.02]],
	"lean": [[0.0, 20.0], [0.22, 27.0], [0.50, 35.0], [0.68, 34.0], [0.88, 24.0]],
	"bend": [[0.0, 8.0], [0.20, 20.0], [0.45, 4.0], [0.62, -12.0], [0.85, 2.0]],
	"nod": [[0.0, -8.0], [0.22, -14.0], [0.45, -26.0], [0.65, -22.0], [0.85, -10.0]],
	"yaw": [[0.0, 34.0], [0.28, 24.0], [0.55, 20.0], [0.80, 32.0]],
	"twist": [[0.0, 2.0], [0.28, 12.0], [0.56, 16.0], [0.80, 2.0]],
	"side": [[0.0, 5.0], [0.13, -3.0], [0.35, -4.0], [0.70, 2.0]],
	"stretch": [[0.0, 0.97], [0.18, 0.90], [0.40, 1.02], [0.58, 1.12], [0.76, 1.08], [0.92, 1.0]],
	"arm": [[0.0, Vector3(0.24, 0.02, -0.24)], [0.18, Vector3(0.0, -0.16, -0.28)], [0.36, Vector3(-0.26, -0.06, -0.22)], [0.52, Vector3(-0.12, 0.06, -0.30)], [0.68, Vector3(0.24, 0.12, -0.24)], [0.84, Vector3(0.36, 0.10, -0.20)]],
	"open": [[0.0, 1.0], [0.25, 1.0], [0.50, 0.3], [0.65, 0.15], [0.85, 0.8]],
	# a foot in the air, by its own share of the way from letting go to coming down: ahead, up, heel
	"fly": [[0.16, Vector3(-0.52, 0.10, 112.0)], [0.34, Vector3(-0.46, 0.21, 118.0)], [0.54, Vector3(-0.20, 0.25, 92.0)], [0.74, Vector3(0.08, 0.21, 48.0)], [0.90, Vector3(0.15, 0.10, 14.0)]],
}
## Tried beside it and not taken: he jumps with both feet at once, longer and higher. A frog, but it looks like a sack race, and the big pencil only goes up and down.
const BOUNDS: Dictionary = {
	"long": 1.66,
	"l": [0.0, 0.36, 0.10], "r": [0.03, 0.38, 0.11],
	"high": [[0.0, 0.33], [0.12, 0.25], [0.30, 0.33], [0.46, 0.44], [0.66, 0.47], [0.86, 0.41]],
	"fly": [[0.16, Vector3(-0.50, 0.10, 112.0)], [0.34, Vector3(-0.44, 0.21, 118.0)], [0.54, Vector3(-0.16, 0.27, 92.0)], [0.74, Vector3(0.12, 0.23, 48.0)], [0.90, Vector3(0.18, 0.10, 14.0)]],
}
## The other one: three quick steps and then a hop. Busy and funny, but at his speed the feet blur, and the long line of his legs is never seen.
const PATTER: Dictionary = {
	"long": 1.70,
	"l": [0.0, 0.17, 0.12, 0.33, 0.56, 0.12], "r": [0.17, 0.34, 0.12],
	"high": [[0.0, 0.36], [0.09, 0.33], [0.20, 0.36], [0.28, 0.33], [0.37, 0.345], [0.44, 0.30], [0.56, 0.38], [0.72, 0.44], [0.90, 0.40]],
	"fly": [[0.16, Vector3(-0.40, 0.10, 100.0)], [0.34, Vector3(-0.34, 0.19, 104.0)], [0.54, Vector3(-0.14, 0.22, 84.0)], [0.74, Vector3(0.10, 0.18, 44.0)], [0.90, Vector3(0.16, 0.09, 14.0)]],
}
const LET_GO: float = 82.0                 # degrees the heel is up when the toes let go
const ROLLS: float = 0.42                  # the part of its time on the ground after which the heel comes up
const SINKS: Vector3 = Vector3(0.12, 0.32, 0.52)       # body heights gone: he is down in the squat, he shoots out, his toes let go
const DOWN: float = 0.215                  # his hips in that squat
const STAYS: float = -0.13                 # so far his body stays behind while he sinks
const JOINS: float = 0.22                  # body heights in which a foot goes over into the round of the gait
const BRAKE: int = 41                      # steps of the brake
const HEELS: Vector2i = Vector2i(3, 5)     # steps until the heel of the far foot digs in, and that of the near one
const SLOWS: float = 15.0                  # steps in which he comes to rest, on his heels, also when the one who is drawn here stands at once
const RUNS_ON: float = 0.24                # body heights he is drawn before his place then, at most
const PULLED: Vector2 = Vector2(12.0, 22.0)       # the pencil runs on along his shoulder and pulls him after it
const COMES_HOME: Vector4 = Vector4(20.0, 28.0, 27.0, 35.0)        # the little step home of the far foot, from and to, and that of the near one
const TURN: int = 13                       # steps of a turn, until the pencil is on his other shoulder
const HOPS: int = 7                        # so many of them are the little hop round, then he shoots off
const ABOUT: float = 0.245                 # his hips when he comes down from it

static var gait: Dictionary = GALLOP

var landed: String = ""
var gone: float = 0.0                      # body heights since he began
var at: float = 0.0                        # where in the round he is
var brake: int = -1                        # step of the brake, -1: none
var skids: bool = false                    # his heels slide on
var turn: int = -1                         # step of the turn, -1: none
var room: float = 1.0                      # body heights of free floor before him: so far he may be drawn before his place
var _speed: float = 0.0                    # body heights in the step before
var _been: float = 0.0                     # he himself, body heights since the brake or the turn began, and how far he is drawn before that
var _over: float = 0.0
var _on: float = 0.0
var _put: Dictionary = {}                  # where each foot is put down, counted from where he was then: that place does not move
var _from: PackedFloat32Array = []
var _starts: bool = false
var _was: float = 0.0
var age: int = 0                           # steps since then
var _feet: Dictionary = {}                 # where each foot stood when he began, from his hips; it stays there in the world


static func _row(word: String) -> Array:
	return gait.get(word, GALLOP[word])


## Rows of [when, what] as one soft line. ring: after the last comes the first again.
static func line(rows: Array, t: float, ring: bool = true) -> Variant:
	var n := rows.size()
	var i := -1
	while i < n - 1 and t >= float(rows[i + 1][0]):
		i += 1
	if not ring:
		if i < 0:
			return rows[0][1]
		if i >= n - 1:
			return rows[n - 1][1]
	var k := []
	for d: int in [-1, 0, 1, 2]:
		var j := i + d
		if ring:
			k.append([float(rows[posmod(j, n)][0]) + floorf(float(j) / n), rows[posmod(j, n)][1]])
		else:
			k.append([float(rows[clampi(j, 0, n - 1)][0]) + (-0.001 if j < 0 else (0.001 if j > n - 1 else 0.0)), rows[clampi(j, 0, n - 1)][1]])
	var long: float = k[2][0] - k[1][0]
	var u := (t - float(k[1][0])) / long
	var a: Variant = (k[2][1] - k[0][1]) * (long / maxf(k[2][0] - k[0][0], 0.001))         # how steep the line is at both ends
	var b: Variant = (k[3][1] - k[1][1]) * (long / maxf(k[3][0] - k[1][0], 0.001))
	var uu := u * u
	var uuu := uu * u
	return k[1][1] * (2.0 * uuu - 3.0 * uu + 1.0) + a * (uuu - 2.0 * uu + u) + k[2][1] * (3.0 * uu - 2.0 * uuu) + b * (uuu - uu)


func begin(from: PackedFloat32Array) -> void:
	_from = from
	_starts = true
	age = 0
	brake = -1
	turn = -1
	gone = 0.0
	_feet = {"l": PntPose.vec(from, PntPose.FOOT_L), "r": PntPose.vec(from, PntPose.FOOT_R)}


## Out of the air: the round begins where a foot comes down.
func lands() -> void:
	_starts = false
	brake = -1
	turn = -1
	at = 0.0
	_was = 0.98


## The far foot comes down before him, the near one behind him, not too far apart.
func turns(from: PackedFloat32Array) -> void:
	begin(from)
	turn = 0
	_been = 0.0
	_put = {"l": Vector3(clampf(_feet.l.x, 0.10, 0.22), 0.0, -0.09), "r": Vector3(clampf(_feet.r.x, -0.22, -0.08), 0.0, 0.10)}


## True: he lets go of his speed, by himself, not at a wall.
func slows(went: float) -> bool:
	var was := _speed
	_speed = went
	return was > 0.045 and went < was - 0.006 and went > was * 0.35 and not _starts and turn < 0 and brake < 0


func brakes(from: PackedFloat32Array, speed: float = 0.0) -> void:
	_from = from
	_starts = false
	turn = -1
	brake = 0
	_been = 0.0
	_over = 0.0
	_on = maxf(speed, 0.0)
	_feet = {"l": PntPose.vec(from, PntPose.FOOT_L), "r": PntPose.vec(from, PntPose.FOOT_R)}
	_put = {}


## He came out of standing just now and not out of the air.
func fresh() -> bool:
	return _starts


## True while a foot carries. A foot may come down more than once in a round: then its row holds three numbers for each time.
func carries(side: String) -> bool:
	if _starts and gone < SINKS.z:
		return gone < SINKS.z - (0.20 if side == "r" else 0.0)
	var g: Array = gait[side]
	for i in range(0, g.size(), 3):
		if fposmod(at - float(g[i]), 1.0) < float(g[i + 1]) - float(g[i]):
			return true
	return false


func _foot(side: String, ph: float) -> Vector3:
	var g: Array = gait[side]
	var k := 0                                 # the last time it came down
	for i in range(0, g.size(), 3):
		if fposmod(ph - float(g[i]), 1.0) < fposmod(ph - float(g[k]), 1.0):
			k = i
	var next := (k + 3) % g.size()
	var stay: float = g[k + 1] - g[k]
	var u := fposmod(ph - float(g[k]), 1.0)
	var long: float = gait.long
	var front: float = g[k + 2]
	if u < stay:
		var v := u / stay
		return Vector3(front - long * u, 0.0, lerpf(-4.0, 0.0, minf(v / 0.12, 1.0)) + LET_GO * pow(maxf(v - ROLLS, 0.0) / (1.0 - ROLLS), 1.5))
	var away := (fposmod(float(g[next]) - float(g[k]), 1.0) if next != k else 1.0) - stay
	var last := front - long * stay
	var ends: float = g[next + 2]
	var rows: Array = [[-0.10, Vector3(last + 0.10 * away * long, 0.0, LET_GO * 0.7)], [0.0, Vector3(last, 0.0, LET_GO)]]
	for one: Array in gait.fly if gait.has("fly") else GALLOP.fly:
		rows.append([one[0], (one[1] as Vector3) * Vector3(1.0, minf(away / 0.45, 1.0), 1.0)])
	rows += [[1.0, Vector3(ends, 0.0, -4.0)], [1.10, Vector3(ends - 0.10 * away * long, 0.0, 0.0)]]
	var out: Vector3 = line(rows, (u - stay) / away, false)
	out.y = maxf(out.y, 0.0)
	return out


func step(p: PackedFloat32Array, went: float, running: bool) -> PackedFloat32Array:
	landed = ""
	skids = false
	if turn >= 0 and turn < HOPS:
		return about(p, went, running)
	if running:
		gone += went
		age += 1
		if _starts and gone < SINKS.z:
			at = 0.56
		else:
			at = fposmod(0.56 + (gone - SINKS.z) / float(gait.long), 1.0) if _starts else fposmod(at + went / float(gait.long), 1.0)
			for side: String in ["l", "r"]:
				for i in range(0, (gait[side] as Array).size(), 3):
					var when: float = gait[side][i]
					if fposmod(at - when, 1.0) < 0.3 and fposmod(_was - when, 1.0) > 0.7:
						landed = side
			if _starts and gone > SINKS.z + JOINS + 0.3:
				_starts = false
		_was = at
		if turn >= 0:
			turn = turn + 1 if turn < TURN else -1
	for word: Array in [["high", PntPose.HIPS + 1], ["ahead", PntPose.HIPS], ["lean", PntPose.LEAN], ["bend", PntPose.BEND], ["nod", PntPose.NOD], ["yaw", PntPose.YAW], ["twist", PntPose.TWIST],
			["side", PntPose.SIDE], ["open", PntPose.OPEN]]:
		p[word[1]] = line(_row(word[0]), at)
	PntPose.put(p, PntPose.HAND_L, line(_row("arm"), at))
	for one: Array in [["r", PntPose.FOOT_R, 0.095, 22.0], ["l", PntPose.FOOT_L, -0.085, 2.0]]:
		var f := _foot(one[0], at)
		var i: int = one[1]
		PntPose.put(p, i, Vector3(f.x, f.y, one[2]))
		p[i + 3] = f.z
		p[i + 4] = one[3]
	if _starts:
		_begins(p)
	return p


## Out of the squat: his feet stay where they stood while he sinks and his body stays behind; then he shoots out until his toes let go one after the other.
func _begins(p: PackedFloat32Array) -> void:
	var d := gone
	var down := smoothstep(0.0, SINKS.x, d) * (1.0 - smoothstep(SINKS.x * 1.2, SINKS.z, d))
	var on := smoothstep(0.0, SINKS.x, d)
	if d < SINKS.z:
		for i in PntPose.size:
			if i < PntPose.FOOT_R or i > PntPose.FOOT_L + 4:
				if not i in [PntPose.PRESS, PntPose.AIM, PntPose.DEEP]:
					p[i] = lerpf(_from[i], p[i], on)
		var out := smoothstep(SINKS.x, SINKS.z, d)
		p[PntPose.HIPS + 1] = lerpf(lerpf(_from[PntPose.HIPS + 1], DOWN, on), 0.405, pow(out, 1.6))
		p[PntPose.HIPS] += STAYS * on * (1.0 - out * out)
		p[PntPose.LEAN] += 10.0 * down
		p[PntPose.BEND] += 14.0 * down
	for one: Array in [["r", PntPose.FOOT_R, SINKS.z - 0.20], ["l", PntPose.FOOT_L, SINKS.z]]:
		var i: int = one[1]
		var stood: Vector3 = _feet[one[0]]
		var x := stood.x - d
		var go: float = one[2]
		if d < go:
			PntPose.put(p, i, Vector3(x, stood.y * maxf(1.0 - age / 4.0, 0.0), stood.z))
			p[i + 3] = 88.0 * smoothstep(-0.02, -0.42, x)
			p[i + 4] = lerpf(_from[i + 4], p[i + 4], on)
		else:
			var u := smoothstep(0.0, JOINS, d - go)
			var way := Vector3(stood.x - go - 0.10 * smoothstep(0.0, 0.1, d - go), 0.10 * smoothstep(0.0, 0.12, d - go), stood.z)
			PntPose.put(p, i, way.lerp(PntPose.vec(p, i), u))
			p[i + 3] = lerpf(96.0, p[i + 3], u)


## He looks the other way: a little hop round. Legs that were stretched behind him are now ahead of him, so he draws them in, sinks, shows us his whole face and comes down
## with his feet ready for the push. Then the run begins again as out of standing.
func about(p: PackedFloat32Array, went: float, running: bool) -> PackedFloat32Array:
	if running:
		_been += went
		turn += 1
		if turn == HOPS - 1:
			landed = "r"
	var t := float(turn)
	var k := smoothstep(0.0, HOPS, t)
	for i in PntPose.size:
		if i < PntPose.FOOT_R:
			p[i] = lerpf(_from[i], p[i], k)
	var up: float = _from[PntPose.HIPS + 1]
	p[PntPose.HIPS + 1] = lerpf(up, ABOUT, smoothstep(0.0, HOPS + 1.0, t)) + (0.03 * sin(PI * k) if up < 0.35 else 0.0)
	p[PntPose.LEAN] = lerpf(_from[PntPose.LEAN], 8.0, k)
	p[PntPose.BEND] = lerpf(_from[PntPose.BEND], 10.0, k)
	p[PntPose.YAW] = lerpf(_from[PntPose.YAW], 46.0, smoothstep(-1.0, HOPS, t))
	p[PntPose.TWIST] = lerpf(_from[PntPose.TWIST], 0.0, k)
	p[PntPose.LOOK] = lerpf(_from[PntPose.LOOK], 44.0, smoothstep(-1.0, HOPS - 1.0, t))
	PntPose.put(p, PntPose.HAND_L, PntPose.vec(_from, PntPose.HAND_L).lerp(Vector3(0.10, 0.06, -0.30), k))
	for one: Array in [["r", PntPose.FOOT_R, 60.0, 0.0], ["l", PntPose.FOOT_L, 14.0, 1.0]]:
		var i: int = one[1]
		var u := smoothstep(0.0, 1.0, clampf((t - one[3] * 0.6) / (HOPS - 1.4), 0.0, 1.0))
		var here: Vector3 = (_feet[one[0]] as Vector3).lerp(_put[one[0]], u) - Vector3(_been, 0, 0)
		here.y = lerpf(_feet[one[0]].y, 0.0, pow(u, 0.8)) + 0.075 * sin(PI * u)
		PntPose.put(p, i, here)
		p[i + 3] = lerpf(_from[i + 3], 0.0, u) + 30.0 * sin(PI * u)
		p[i + 4] = lerpf(_from[i + 4], one[2], u)
	p[PntPose.OPEN] = 0.4 + 0.6 * k
	if turn >= HOPS:
		var left := turn
		begin(p)
		turn = left
	return p


## He stops. What is drawn does not stand at once when he does: his heels dig in before him and slide, the pencil runs on along his shoulder and pulls him half a step after it,
## he catches himself and steps home, one foot after the other. A foot that is down stays where it is.
## calm_: how he stands afterwards, with the pencil on his shoulder. went: body heights he himself went in this step.
func stop(calm_: PackedFloat32Array, heels: PackedFloat32Array, pulled: PackedFloat32Array, went: float, running: bool) -> PackedFloat32Array:
	landed = ""
	skids = false
	if running:
		brake += 1
		_been += went
		var far := _on + RUNS_ON * room           # what he still goes in the picture, all in all: as quick as he was at first, then slower and slower
		if _on > 0.0 and brake <= SLOWS:
			_over = clampf(far * (1.0 - pow(1.0 - minf(brake / SLOWS, 1.0), minf(_on * SLOWS / far, 4.0))) - _been, 0.0, RUNS_ON)
		if brake == HEELS.x:
			landed = "l"
		elif brake == HEELS.y:
			landed = "r"
		skids = brake > HEELS.x and brake <= SLOWS - 2.0
	if brake >= BRAKE:
		brake = -1
		return calm_
	var t := float(brake)
	var deep := heels.duplicate()
	deep[PntPose.HIPS + 1] -= 0.045
	deep[PntPose.LEAN] -= 7.0
	var home := smoothstep(PULLED.y, BRAKE - 3.0, t)
	var p := PntPose.mix(PntPose.mix(_from, heels, smoothstep(0.0, HEELS.y, t)), deep, smoothstep(HEELS.x, 9.0, t))
	p = PntPose.mix(PntPose.mix(p, pulled, smoothstep(PULLED.x, PULLED.y, t)), calm_, home)
	p[PntPose.HIPS + 1] -= 0.018 * sin(PI * smoothstep(PULLED.y, PULLED.y + 9.0, t))
	var ahead := _over * (1.0 - home)              # he himself is behind what is drawn, until he stepped home
	p[PntPose.HIPS] += ahead
	for one: Array in [["l", PntPose.FOOT_L, HEELS.x, COMES_HOME.x, COMES_HOME.y], ["r", PntPose.FOOT_R, HEELS.y, COMES_HOME.z, COMES_HOME.w]]:
		var i: int = one[1]
		var down: int = one[2]
		var there := PntPose.vec(heels, i) + Vector3(_over, 0, 0)
		var at_: Vector3
		if t < down:                                 # both feet come forward in the air
			var u := t / down
			var from: Vector3 = _feet[one[0]]
			at_ = from.lerp(there, smoothstep(0.0, 1.0, u))
			at_.y = maxf(lerpf(from.y, 0.0, u * u), 0.05 * sin(PI * pow(u, 0.6)))        # they never drag
			p[i + 3] = lerpf(_from[i + 3], heels[i + 3], u)
		else:
			if t <= SLOWS or not _put.has(one[0]):       # on his heel he slides on, slower and slower; from there on the foot lies still
				_put[one[0]] = there + Vector3(_been, 0, 0)
			var rests := PntPose.vec(calm_, i) + Vector3(_been, 0, 0)
			var u := smoothstep(one[3], one[4], t)
			at_ = (_put[one[0]] as Vector3).lerp(rests, u) - Vector3(_been, 0, 0)
			at_.y = 0.055 * sin(PI * u)
			var flat := lerpf(heels[i + 3], 0.0, smoothstep(PULLED.x - 1.0, PULLED.x + 4.0, t))        # his toes come down
			var tips: float = (pulled[i + 3] as float) * smoothstep(PULLED.x + 2.0, PULLED.y, t)
			p[i + 3] = lerpf(flat + tips, calm_[i + 3], smoothstep(one[3] + 1.0, one[4], t)) + 26.0 * sin(PI * u)
		PntPose.put(p, i, at_)
	return p
