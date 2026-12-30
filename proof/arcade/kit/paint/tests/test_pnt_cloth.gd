extends TestKit
## The coat is heavy cloth: it comes late, folds, wraps, opens in a fall like a bell and not like a board, settles, and never hangs under the floor.

const CAST: String = "res://kit/paint/cast/"

var fig: PntFigure


func run() -> void:
	fig = PntFigure.open(CAST + "kesra")
	_late()
	_in_order()
	_falls()
	_legs()
	_lies()
	_stays_down()
	_braid()
	_shaft_ribbon()
	_turns()
	_settles()


func _goes(m: PntMoves, s: PntSolve, clip: String, t: float) -> void:
	s.pose(m.step({"clip": clip, "phase": "loop", "t": t, "attack": "", "facing": 1, "state": "stand"}, {"facing": 1.0}))


func _coat(c: PntCloth) -> Array:
	return c.chains.filter(func(ch: PntCloth.Chain) -> bool: return ch.how == PntCloth.KINDS.coat)


## Degrees between straight down and the way of one part, or of the whole.
func _open(ch: PntCloth.Chain, i: int = -1) -> float:
	var d := ch.p[-1] - ch.p[0] if i < 0 else ch.p[i + 1] - ch.p[i]
	return rad_to_deg(d.angle_to(Vector3.DOWN))


func _mean_x(c: PntCloth) -> float:
	var sum := 0.0
	var all := _coat(c)
	for ch: PntCloth.Chain in all:
		sum += (ch.p[-1].x - ch.p[0].x) / all.size()
	return sum


func _late() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	for i in 90:
		_goes(m, s, "idle", 0.0)
		c.step(s, Vector2.ZERO, 1.0, Vector2.ZERO)
	var before := _mean_x(c)
	var x := 0.0
	for i in 10:
		x += 0.035
		_goes(m, s, "run", i * 0.03)
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
	check(_mean_x(c) < before - 0.05, "when she runs off the hem stays behind by %.2f body heights" % (before - _mean_x(c)))
	for i in 60:
		x += 0.035
		_goes(m, s, "run", fmod(0.3 + i * 0.03, 1.0))
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
	var stop := _mean_x(c)
	var swing := stop
	for i in 24:
		_goes(m, s, "idle", 0.0)
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
		swing = maxf(swing, _mean_x(c))
	check(swing > stop + 0.08, "and when she stops it swings on past her, %.2f body heights" % (swing - stop))


## After a stop: the coat is at its furthest first, then the end of the braid.
func _in_order() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	s.pose(m.get_pose("stand"))
	var braid: PntCloth.Chain = c.chains.filter(func(ch: PntCloth.Chain) -> bool: return ch.how == PntCloth.KINDS.hair)[0]
	for i in 80:
		c.step(s, Vector2(0.035 * i, 0), 1.0, Vector2.ZERO)
	var best := [-9.0, -9.0]
	var when := [0, 0]
	for i in 40:
		c.step(s, Vector2(0.035 * 79, 0), 1.0, Vector2.ZERO)
		for k: int in 2:
			var v := _mean_x(c) if k == 0 else braid.p[-1].x - braid.p[0].x
			if v > best[k] + 0.001:
				best[k] = v
				when[k] = i
	check(when[0] >= 3 and when[1] > when[0], "the coat is furthest %d steps after a stop, the braid after %d" % [when[0], when[1]])


func _falls() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	s.ground = false
	c.on_floor(false)
	var y := -9.0
	var v := 0.0
	for i in 40:
		v = minf(v + 0.0032, 0.07)
		y += v
		_goes(m, s, "fall", 0.5)
		c.step(s, Vector2(0, y), 1.0, Vector2.ZERO)
	var open: Array[float] = []
	var bent := 0.0
	for ch: PntCloth.Chain in _coat(c):
		open.append(_open(ch))
		bent = maxf(bent, _open(ch, ch.bones.size() - 1) - _open(ch, 0))
	check(open.min() > 10.0 and open.max() > 30.0 and open.max() < 80.0, "in a fall the coat opens %.0f to %.0f degrees" % [open.min(), open.max()])
	check(open.max() - open.min() > 8.0, "not everywhere the same, it is no board: %.0f degrees between its parts" % (open.max() - open.min()))
	check(bent > 12.0, "and it opens in a bow: the hem lies %.0f degrees flatter than the waist" % bent)


## It hangs near the legs, not through them.
func _legs() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	var x := 0.0
	var near := 9.0
	for i in 120:
		x += 0.035
		_goes(m, s, "run", fmod(i * 0.017, 1.0))
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
		if i < 30:
			continue
		for ch: PntCloth.Chain in _coat(c):
			for q in ch.p.slice(1):
				for k: int in [0, 3]:
					near = minf(near, _far(q, c._legs[k], c._legs[k + 1]))
	check(near > 0.055, "while she runs no part of the coat is in a thigh, the nearest is %.3f body heights from its middle" % near)


static func _far(q: Vector3, a: Vector3, b: Vector3) -> float:
	return q.distance_to(Geometry3D.get_closest_point_to_segment(q, a, b))


func _lies() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	var low := 9.0
	for i in 150:
		_goes(m, s, "ko", minf(i / 60.0, 1.0))
		c.step(s, Vector2.ZERO, 1.0, Vector2.ZERO)
		if i > 60:
			for ch in c.chains:
				if ch.how != PntCloth.KINDS.ribbon:
					for q in ch.p.slice(1):
						low = minf(low, q.y - PntSolve.floor_at(q.z))
	check(low >= 0.0, "when she lies nothing of it is under the floor: the lowest point is %.3f body heights over it" % low)


## The quietest moment of a game: she lies, and nothing of the coat gets up again by itself.
func _stays_down() -> void:
	for thrown: bool in [false, true]:
		var s := PntSolve.new(fig)
		var c := PntCloth.new(fig)
		var m := PntMoves.new(fig)
		for i in 40:
			_goes(m, s, "idle", 0.0)
			c.step(s, Vector2.ZERO, 1.0, Vector2(-0.0006, 0))
		var least := {}
		var rise := 0.0
		var x := 0.0
		var down := -1
		for i in 170:
			var air := thrown and i < 16
			x -= 0.03 if air else (0.012 if i < 24 else 0.0)
			s.ground = not air
			c.on_floor(not air)
			s.pose(m.step({"clip": "ko", "phase": "loop", "t": minf(i / 48.0, 1.0), "attack": "", "facing": 1, "state": "dead"}, {"facing": 1.0, "air": air}))
			c.step(s, Vector2(x, -0.25 * sin(PI * i / 16.0) if air else 0.0), 1.0, Vector2(-0.0006, 0))
			if down < 0 and not air and m.now[PntPose.REST] > 0.98:
				down = i
			if down < 0 or i < down + 12:
				continue
			for ch: PntCloth.Chain in _coat(c):
				for k in range(1, ch.p.size()):
					var key := [ch, k]
					least[key] = minf(least.get(key, 9.0), ch.p[k].y)
					rise = maxf(rise, ch.p[k].y - least[key])
		check(down > 0 and rise < 0.02, "%s: she lies from step %d on, and no part of the coat gets up again, %.3f body heights at most" % ["thrown" if thrown else "sunk down", down, rise])


## The braid flies round her, not over eyes and mouth. Counted as it is seen: in front of the face and nearer than a finger to eye or mouth.
func _braid() -> void:
	var a := [["reed_1", 2, 6, 8], ["reed_2", 3, 5, 8], ["reed_3", 4, 6, 9], ["ferry", 8, 4, 18]]
	var rows := {"row of four": a, "row and launcher": [a[0], a[1], ["rise", 6, 5, 12], ["wing_1", 4, 5, 6], ["wing_2", 3, 5, 6], ["wing_3", 4, 5, 9]], "low sweep": [a[0], ["undertow", 7, 7, 16]], "wheel": [a[0], a[1], ["wheel", 7, 24, 14]], "spin": []}
	for row: String in rows:
		var s := PntSolve.new(fig)
		var c := PntCloth.new(fig)
		var m := PntMoves.new(fig)
		var bad: Array[String] = []
		var n := 0
		var x := 0.0
		for i in 40:
			_goes(m, s, "idle", 0.0)
			c.step(s, Vector2.ZERO, 1.0, Vector2(-0.0006, 0))
		for blow: Array in rows[row]:
			for part in 3:
				for i: int in blow[part + 1]:
					n += 1
					x += 0.05 if part == 1 or part == 0 and i > blow[1] - 3 else 0.0      # a blow carries her ahead
					s.pose(m.step({"clip": "sword_1", "phase": ["startup", "active", "recovery"][part], "t": i / float(blow[part + 1]), "attack": blow[0], "facing": 1, "state": "attack"}, {"facing": 1.0, "steps": blow[part + 1]}))
					c.step(s, Vector2(x, 0), 1.0, Vector2(-0.0006, 0))
					c.lay(s)
					if _covered(s) < 0.035:
						bad.append("%s %d" % [blow[0], n])
		for i in range(1, 100) if row == "spin" else range(30):
			s.pose(m.step({"clip": "spin" if row == "spin" else "idle", "phase": "loop", "t": 0.0, "attack": "", "facing": 1, "state": "spin" if row == "spin" else "stand"}, {"facing": 1.0, "spin": i if row == "spin" else -1, "wind": 7}))
			c.step(s, Vector2(x, 0), 1.0, Vector2(-0.0006, 0))
			c.lay(s)
			if _covered(s) < 0.035:
				bad.append("after %d" % i)
		check(bad.is_empty(), "%s: the braid never lies over eye or mouth %s" % [row, bad])


## How near the braid comes to eye and mouth in the picture, where it is in front of them; 9: nowhere, or the face looks away.
func _covered(s: PntSolve, what: String = "braid") -> float:
	var out := 9.0
	var head: int = fig.id.head
	if (s.turn[head] * Vector3.BACK).z < -0.15:
		return out
	for mark: Array in [fig.marks.eye, fig.marks.mouth]:
		var e := s.carried("head", Vector3(mark[0], mark[1], mark[2]))
		for b in fig.names.size():
			if fig.names[b].begins_with(what):
				for k in 5:
					var q := s.spot[b] + s.turn[b] * ((fig.tip[b] - fig.at[b]) * k / 4.0)
					if what == "tie" and _by_the_shaft(s, q) < 0.030:      # it lies on the shaft, that hides no more than the shaft does
						continue
					if q.z > e.z:
						out = minf(out, PntSolve.seen(q).distance_to(PntSolve.seen(e)))
	return out


## The other way round: the picture is mirrored, the cloth goes on from where it hung.
func _turns() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	s.pose(m.get_pose("stand"))
	var x := 0.0
	for i in 60:
		x += 0.035
		c.step(s, Vector2(x, 0), 1.0, Vector2.ZERO)
	var was := _mean_x(c)
	c.step(s, Vector2(x, 0), -1.0, Vector2.ZERO)
	check(absf(_mean_x(c) - was) < 0.06, "in the step in which she turns round the hem goes %.3f body heights" % absf(_mean_x(c) - was))


func _settles() -> void:
	var s := PntSolve.new(fig)
	var c := PntCloth.new(fig)
	var m := PntMoves.new(fig)
	s.pose(m.get_pose("stand"))
	for i in 60:
		c.step(s, Vector2(0.035 * i, 0), 1.0, Vector2.ZERO)
	for i in 150:
		c.step(s, Vector2(0.035 * 59, 0), 1.0, Vector2.ZERO)
	var most := 0.0
	for i in 30:
		c.step(s, Vector2(0.035 * 59, 0), 1.0, Vector2.ZERO)
		for ch: PntCloth.Chain in _coat(c):
			for k in ch.p.size():
				most = maxf(most, ch.p[k].distance_to(ch.old[k]))
	check(most < 0.0025, "after two and a half seconds it hangs still: %.4f body heights a step at most" % most)


## The ribbon on the shaft is no blindfold: up the wall and then at rest the oar goes past her face.
func _shaft_ribbon() -> void:
	for wind: float in [-0.0006, -0.0002, 0.0004]:
		var s := PntSolve.new(fig)
		var c := PntCloth.new(fig)
		var m := PntMoves.new(fig)
		var bad: Array[String] = []
		for i in 120:
			var clip := "climb" if i < 40 else "idle"
			s.pose(m.step({"clip": clip, "phase": "loop", "t": clampf((i - 14) / 26.0, 0.0, 1.0), "attack": "", "facing": 1, "state": clip}, {"facing": 1.0}))
			c.step(s, Vector2.ZERO, 1.0, Vector2(wind, 0))
			c.lay(s)
			if _covered(s, "tie") < 0.028:
				bad.append(str(i))
		check(bad.is_empty(), "the ribbon of the oar never lies over her eyes, wind %.4f %s" % [wind, bad])


## How far this is from the middle of the shaft, as we see it.
func _by_the_shaft(s: PntSolve, q: Vector3) -> float:
	var b: int = fig.id.weapon
	var a := PntSolve.seen(s.spot[b])
	var way := (PntSolve.seen(s.spot[b] + s.turn[b] * Vector3.UP) - a).normalized()
	return absf((PntSolve.seen(q) - a).cross(way))
