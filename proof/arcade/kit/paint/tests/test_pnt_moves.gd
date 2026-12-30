extends TestKit
## The motion between the poses: the contact is there in the very step of the hit, nothing jumps, standing feet stay, walking feet roll with the ground,
## cloth stays finite and hangs down again.

const CAST: String = "res://kit/paint/cast/"

var fig: PntFigure


func run() -> void:
	fig = PntFigure.open(CAST + "kesra")
	_contact()
	_smooth()
	_overshoot()
	_run_feet()
	_locked()
	_push_off()
	_spin()
	_cloth()
	_smear()


func _state(clip: String, phase: String, t: float, attack: String = "") -> Dictionary:
	return {"clip": clip, "phase": phase, "t": t, "attack": attack, "facing": 1, "state": "attack" if attack != "" else "stand"}


## A whole blow, step by step -> the poses.
func _play(m: PntMoves, name: String, up: int = 8, on: int = 4, down: int = 18) -> Array:
	var out := []
	for i in 20:
		m.step(_state("idle", "loop", 0.0), {"facing": 1.0})
	for part: Array in [["startup", up], ["active", on], ["recovery", down]]:
		for i in part[1]:
			out.append(m.step(_state("sword_1", part[0], float(i) / part[1], name), {"facing": 1.0, "steps": part[1]}).duplicate())
	return out


static func _off(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var most := 0.0
	for i in a.size():
		if i != PntPose.LONG:
			most = maxf(most, absf(a[i] - b[i]) * (1.0 if absf(a[i]) > 2.0 or absf(b[i]) > 2.0 else 40.0))
	return most


func _contact() -> void:
	for n in ["reed_1", "reed_2", "reed_3", "ferry", "rise", "anchor", "undertow", "wheel"]:
		var m := PntMoves.new(fig)
		var got := _play(m, n)
		near(_off(got[8], m.get_pose(n + ".hit")), 0.0, 0.01, "%s: in the step of the hit he is in his contact pose" % n)


## Idle, run and what lies between: no bone of the body leaps from one step to the next.
func _smooth() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	var way := []
	for i in 20:
		way.append(_state("idle", "loop", i / 20.0))
	for i in 60:
		way.append(_state("run", "loop", fmod(i * 0.031, 1.0)))
	for i in 14:
		way.append(_state("jump", "loop", i / 14.0))
	for i in 20:
		way.append(_state("fall", "loop", i / 20.0))
	for i in 12:
		way.append(_state("land", "loop", i / 12.0))
	for i in 20:
		way.append(_state("idle", "loop", 0.0))
	var before := {}
	var worst := 0.0
	var where := ""
	for i in way.size():
		s.pose(m.step(way[i], {"facing": 1.0}))
		for b in ["hips", "head", "hand_r", "hand_l", "foot_r", "foot_l"]:
			var at := s.place(b)
			if before.has(b) and at.distance_to(before[b]) > worst:
				worst = at.distance_to(before[b])
				where = "%s in step %d, %s" % [b, i, way[i].clip]
			before[b] = at
	check(worst < 0.16, "nothing leaps: %.3f body heights in one step at most (%s)" % [worst, where])


## After the hit it goes over its end and comes back: anticipation, overshoot, settle.
func _overshoot() -> void:
	var m := PntMoves.new(fig)
	var got := _play(m, "reed_1", 9, 4, 24)
	# the way of the blade in space: it goes round on her side, aim alone does not say how far
	var hit := _way(m.get_pose("reed_1.hit"))
	var axis := hit.cross(_way(m.get_pose("reed_1.end"))).normalized()
	var whole := hit.signed_angle_to(_way(m.get_pose("reed_1.end")), axis)
	var most := 0.0
	for i in range(13, 37):
		most = maxf(most, wrapf(hit.signed_angle_to(_way(got[i]), axis), -1.0, TAU - 1.0) / whole)
	check(most > 1.03, "the blade goes over its end: %.2f of the way" % most)
	var w := m.get_pose("reed_1.wind")
	var least := INF
	for i in 8:
		least = minf(least, absf(got[i][PntPose.AIM] - w[PntPose.AIM]))
	check(least < 6.0, "it reaches its wind-up: %.1f degrees off" % least)


static func _way(p: PackedFloat32Array) -> Vector3:
	return PntPose.way(p[PntPose.AIM], p[PntPose.DEEP])


## A foot on the ground goes back exactly as fast as he runs.
func _run_feet() -> void:
	var m := PntMoves.new(fig)
	for clip: Array in [["run", PntMoves.STRIDE], ["walk", PntMoves.WALK_STRIDE]]:
		for i in 40:
			m.step(_state(clip[0], "loop", 0.0), {"facing": 1.0})
		var worst := 0.0
		var on := 0
		var air := 0
		var last := {}
		for i in 121:
			var ph := fmod(i / 60.0, 1.0)
			var p := m.step(_state(clip[0], "loop", ph), {"facing": 1.0})
			var stands := 0
			for k: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
				var x: float = p[k] + i / 60.0 * float(clip[1])
				if p[k + 1] == 0.0:
					stands += 1
					if last.has(k):
						worst = maxf(worst, absf(x - last[k]))
					last[k] = x
				else:
					last.erase(k)
			on += 1 if stands > 0 else 0
			air += 1 if stands == 0 else 0
		check(worst < 0.004, "%s: a standing foot slides %.4f body heights" % [clip[0], worst])
		check(on > 60 and (air > 5) == (clip[0] == "run"), "%s: on the ground in %d of 121 steps" % [clip[0], on])


## When a blow carries him ahead, a foot that stands stays, or it takes a step in the air.
func _locked() -> void:
	var f := PntFeet.new()
	var last: Array = [null, null]
	var worst := 0.0
	var steps := 0
	for i in 60:
		var p := PntMoves.new(fig).get_pose("reed_1.hit")
		var x := i * 0.012
		f.hold(p, Vector2(x, 0), 1.0, true, true)
		for k in 2:
			var j: int = PntPose.FOOT_R if k == 0 else PntPose.FOOT_L
			if p[j + 1] <= 0.001:
				if last[k] != null:
					worst = maxf(worst, absf(x + p[j] - last[k]))
				last[k] = x + p[j]
			else:
				last[k] = null
				steps += 1
	check(worst < 0.02, "a standing foot slides %.3f body heights at most" % worst)
	check(steps > 5, "it takes real steps after him: %d steps in the air" % steps)


## Out of the stand into the run, faster and faster: no foot on the floor goes along with the body, and no foot leaps.
func _push_off() -> void:
	for side: float in [1.0, -1.0]:
		var m := PntMoves.new(fig)
		var f := PntFeet.new()
		var x := 3.0
		for i in 20:
			f.hold(m.step(_state("idle", "loop", 0.0), {"facing": side}), Vector2(x, 0), side, true, true)
		var last := {}
		var worst := 0.0
		var leap := 0.0
		var pushed := 0
		for i in 45:
			var fast := minf(i * 0.0042, 0.034)
			x += fast * side
			var p := m.step(_state("run", "loop", fposmod(x * side / PntMoves.STRIDE, 1.0)), {"facing": side})
			f.start(p, Vector2(x, 0), side, true)
			for k: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
				var here := Vector2(x + p[k] * side, p[k + 1])
				if last.has(k):
					leap = maxf(leap, here.distance_to(last[k]))
					if here.y <= 0.001 and (last[k] as Vector2).y <= 0.001:
						worst = maxf(worst, absf(here.x - last[k].x))
						pushed += 1 if i < 12 else 0
				last[k] = here
		check(pushed > 5, "way %d: one foot pushes him off: %d steps on the floor" % [int(side), pushed])
		check(worst < 0.006, "way %d: at the start a foot on the floor slides %.3f body heights in one step" % [int(side), worst])
		check(leap < 0.22, "way %d: a foot leaps %.3f body heights in one step" % [int(side), leap])


## Wind-up, loop, end: what the drawn clips of the combo kit do not have.
func _spin() -> void:
	var m := PntMoves.new(fig)
	for i in 5:
		m.step(_state("idle", "loop", 0.0), {"facing": 1.0})
	var turn: Array[float] = []
	for i in 60:
		turn.append(m.step({"clip": "sword_1", "phase": "loop", "t": 0.0, "attack": "", "facing": 1, "state": "spin"}, {"facing": 1.0, "spin": i})[PntPose.ROUND])
	check(turn[4] == 0.0 and turn[59] < -3.0 * 360.0, "five steps down into it, then %.1f turns in a second" % (-turn[59] / 360.0))
	var a := m.step({"clip": "sword_final", "phase": "recovery", "t": 0.0, "attack": "", "facing": 1, "state": "stand"}, {"facing": 1.0, "over": true})
	check(m.blow == "spin" and absf(a[PntPose.AIM] - m.get_pose("spin.end")[PntPose.AIM]) < 40.0, "it has an end of its own")


func _cloth() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	var x := 0.0
	var finite := true
	for i in 200:
		x += 0.05 if i < 100 else 0.0
		s.pose(m.get_pose("stand"))
		c.step(s, Vector2(x if i != 150 else x + 40.0, 0), 1.0 if i % 40 < 20 or i > 120 else -1.0, Vector2(0.0, 0))
		for ch in c.chains:
			for q in ch.p:
				finite = finite and q.is_finite()
	check(finite, "cloth and hair stay finite when he turns, stops and is set elsewhere")
	for i in 240:
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
	var down := 0
	var coats := 0
	for ch in c.chains:
		if ch.how == PntCloth.KINDS.coat:
			coats += 1
			down += 1 if ch.p[-1].y < ch.p[0].y - 0.10 else 0
	check(coats >= 6 and down == coats, "%d of %d parts of the coat hang down again" % [down, coats])
	# a hit: another pose and the other way round, and the time stands still
	s.pose(m.get_pose("reed_1.wind"))
	c.lay(s)
	s.pose(m.get_pose("hurt"))
	c.lay(s)
	var torn := 0.0
	for ch in c.chains:
		var b := ch.bones[0]
		torn = maxf(torn, s.spot[b].distance_to(s.spot[ch.root] + s.turn[ch.root] * ((fig.at[b] - fig.at[ch.root]) * s.size[ch.root])))
	check(torn < 0.001, "in a frozen picture everything still hangs where it is sewn on (%.3f body heights off)" % torn)
	s.pose(m.get_pose("stand"))
	# wind
	var calm := _tail(c, "scarf")
	if calm == Vector3.ZERO:
		calm = _tail(c, "sash")
	for i in 90:
		c.step(s, Vector2(x, 0), 1.0, Vector2(-0.004, 0))
	var blown := _tail(c, "scarf") if _tail(c, "scarf") != Vector3.ZERO else _tail(c, "sash")
	check(blown.x < calm.x - 0.01, "the wind moves it by %.3f body heights" % (calm.x - blown.x))


func _tail(c: PntCloth, kind: String) -> Vector3:
	for ch in c.chains:
		if ch.how == PntCloth.KINDS[kind]:
			return ch.p[-1]
	return Vector3.ZERO


## The stroke stands for a few steps, then it is gone.
func _smear() -> void:
	var s := PntSmear.new()
	var way := []
	for i in 9:
		way.append([Vector2.from_angle(-i * 0.2) * 50, Vector2.from_angle(-i * 0.2) * 100, 0.0])
	s.stroke(way, 10.0, 0.0, 1, true)
	check(s.strokes.size() == 1, "a stroke is there")
	var left := 0
	while not s.strokes.is_empty() and left < 60:
		s.step()
		left += 1
	check(left >= 3 and left <= 8, "it is gone after %d steps" % left)
	s.free()
