extends TestKit
## What touches does touch: hands and feet on the edge she climbs over, hand and sole on the wall, the blade before her when it hits, no shaft through her, no floor under a blow in the air.

const CAST: String = "res://kit/paint/cast/"
const WIDE: float = 0.4333                 # of her height: how broad the hero of kit combo is
const STEPS: int = 26                      # to climb up

var fig: PntFigure


func run() -> void:
	fig = PntFigure.open(CAST + "kesra")
	_edge()
	_wall()
	_wheel()
	_shaft()
	_air()


func _of(clip: String, phase: String = "loop", t: float = 0.0, attack: String = "") -> Dictionary:
	return {"clip": clip, "phase": phase, "t": t, "attack": attack, "facing": 1, "state": "attack" if attack != "" else "stand"}


## The actor goes up one body height in the first half and his own breadth ahead in the second (ActHeroMove). The edge is at (0, 0) of this world.
static func _feet(t: float) -> Vector2:
	return Vector2(-WIDE * 0.5 + WIDE * maxf(t * 2.0 - 1.0, 0.0), -1.0 + minf(t * 2.0, 1.0))


func _edge() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	s.ground = false
	for i in 30:
		s.pose(m.step(_of("climb"), {"facing": 1.0, "edge": -_feet(0.0)}))
	var last := {}
	var off := 0.0
	var where := 0.0
	var lowest := 9.0
	var on_top := {}
	var from := s.place("hips").y - 1.0
	for i in STEPS + 1:
		var t := i / float(STEPS)
		var at := _feet(t)
		s.pose(m.step(_of("climb", "loop", t), {"facing": 1.0, "edge": -at}))
		lowest = minf(lowest, s.place("hips").y + at.y)
		var best := 9.0
		for b: String in ["fingers_l", "toes_l", "toes_r"]:
			var q := s.place(b) + Vector3(at.x, at.y, 0)
			var low := 0.012 if b == "fingers_l" else fig.at[fig.id[b]].y      # half as thick as it is
			var far := absf(q.y - low) if q.x > -0.05 else minf(absf(q.x + low), 9.0)      # from the top, or from the face of the wall
			if last.has(b) and (last[b] as Vector3).distance_to(q) < 0.012:
				best = minf(best, far)
				if q.x > 0.0 and far < 0.02:
					on_top[b] = true
			last[b] = q
		if t >= 0.05 and t <= 0.9 and best > off:
			off = best
			where = t
	check(off < 0.02, "a hand or a foot is on the edge and stays there all the way: at worst %.3f body heights off (t %.2f)" % [off, where])
	check(lowest < from - 0.03, "she gathers herself first: the hips sink %.2f body heights" % (from - lowest))
	check(on_top.has("toes_l") and on_top.has("toes_r"), "first the far foot, then the near one stands on it %s" % [on_top.keys()])


## She brakes with the palm and the whole sole.
func _wall() -> void:
	for half: float in [WIDE * 0.5, 0.17]:
		var m := PntMoves.new(fig)
		var s := PntSolve.new(fig)
		s.ground = false
		var hand := 0.0
		var sole := 0.0
		for i in 60:
			s.pose(m.step(_of("wall_slide"), {"facing": 1.0, "wall": half}))
			if i > 12:
				hand = maxf(hand, absf(s._palm("l").x - half))
				sole = maxf(sole, maxf(absf(s.place("toes_r").x + fig.at[fig.id.toes_r].y - half), absf(s.place("foot_r").x + fig.at[fig.id.foot_r].y - half)))
		check(hand < 0.03 and sole < 0.02, "wall %.2f ahead: the palm is %.3f and the sole %.3f body heights away from it" % [half, hand, sole])


## Four hits, one in every fourth step: at each of them the blade is before her, as high as her chest, and between two of them it goes over her head.
func _wheel() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	for i in 6:
		m.step(_of("sword_3", "startup", i / 6.0, "wheel"), {"facing": 1.0, "steps": 6, "hits": 4})
	var high := [0, 0, 0]
	var low := 0.0
	for i in 16:
		s.pose(m.step(_of("sword_3", "active", i / 15.0, "wheel"), {"facing": 1.0, "steps": 16, "hits": 4}))
		var w: int = fig.id.weapon
		var tip := s.spot[w] + s.turn[w] * Vector3(0, float(fig.marks.blade.to) * s.size[w], 0)
		if i % 4 == 0:
			check(tip.x > 0.85 and tip.y > 0.45 and tip.y < 1.05 and m.smear > 0.0, "hit %d: the point is %.2f ahead of her and %.2f high" % [i / 4 + 1, tip.x, tip.y])
		elif i < 12 and tip.y > 1.25:
			high[i / 4] += 1
		if i < 12:
			low = maxf(low, s.place("hips").y)
	check(high.min() > 0, "between two hits it goes over her head: %s" % [high])
	check(low < 0.44, "her knees are bent: the hips are %.2f high at most" % low)


## In no contact picture the end of the shaft comes out of her back or lies in her chest.
func _shaft() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	var worst := 0.0
	for i in range(1, 90):
		s.pose(m.step(_of("spin", "active"), {"facing": 1.0, "spin": i, "wind": 7}))
		if i > 9:
			worst = maxf(worst, PntCheck.through(fig, s))
	check(worst < 0.01, "in the spin the end of the shaft stays before her: %.2f body heights in her at most" % worst)


## Hit in the air: the feet hang behind, no floor is there. And when the floor comes she catches herself on one foot.
func _air() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	s.ground = false
	for i in 10:
		m.step(_of("jump", "active", i / 10.0), {"facing": 1.0, "air": true})
	for i in 14:
		s.pose(m.step(_of("hurt", "stun", i / 24.0), {"facing": 1.0, "air": true}))
	check(minf(s.place("toes_r").x, s.place("toes_l").x) > 0.05 and s.place("toes_r").y > 0.08, "the feet hang behind the push, %.2f and %.2f ahead, %.2f high" % [s.place("toes_r").x, s.place("toes_l").x, s.place("toes_r").y])
	s.ground = true
	var low := 9.0
	var wide := 0.0
	for i in range(14, 40):
		s.pose(m.step(_of("hurt", "stun", i / 24.0) if i < 24 else _of("idle"), {"facing": 1.0, "air": false}))
		low = minf(low, s.place("hips").y)
		wide = maxf(wide, s.place("toes_l").x - s.place("toes_r").x)
	check(low < 0.43 and wide > 0.34, "she catches herself: the hips %.2f high, the feet %.2f apart" % [low, wide])
