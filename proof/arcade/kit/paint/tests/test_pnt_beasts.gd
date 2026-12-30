extends TestKit
## What gives the small ones and the heavy one their weight: the hop that squeezes, the wing that strokes, the step that shakes dust loose; and her breath after a long row.

const CAST: String = "res://kit/paint/cast/"


class Foe:
	extends ActBody
	var plates: float = 0.0
	var hp: float = 100.0
	var data: Dictionary = {"hp": 100.0}
	var now: Dictionary = {"clip": "idle", "phase": "loop", "t": 0.0, "attack": "", "state": "stand", "facing": 1}

	func state() -> Dictionary:
		return now


func run() -> void:
	_hop()
	_strokes()
	_heavy()
	_breath()
	_things()


func _of(clip: String, t: float, phase: String = "loop") -> Dictionary:
	return {"clip": clip, "phase": phase, "t": t, "attack": "", "state": "stand", "facing": 1}


## How high it is compared with its rest, and how wide.
func _hop() -> void:
	var fig := PntFigure.open(CAST + "nibbler")
	var solve := PntSolve.new(fig)
	var b := PntBeast.new(fig, solve)
	var low := 9.0
	var high := 0.0
	var worst := 0.0
	for i in 176:
		b.step(_of("walk_f", fmod(i / 44.0, 1.0)), {"facing": 1.0}, true)
		var s: Vector3 = solve.turn[0].get_scale()
		if i > 44:
			low = minf(low, s.y)
			high = maxf(high, s.y)
			worst = maxf(worst, absf(s.x * s.x * s.y - 1.0))
	check(low < 0.86 and low > 0.6, "on the ground it is squeezed: %.2f" % low)
	check(high > 1.10 and high < 1.5, "and long in the air: %.2f" % high)
	check(worst < 0.08, "what it loses in height it gains in width: %.3f off" % worst)


## The tip of the wing goes far up and down, and it is not a swing like that of a clock: down is quicker.
func _strokes() -> void:
	var fig := PntFigure.open(CAST + "flitter")
	var solve := PntSolve.new(fig)
	var b := PntBeast.new(fig, solve)
	var tip := ""
	for n in fig.names:
		if String(n).begins_with("wing_l"):
			tip = n
	var ys: Array[float] = []
	for i in 240:
		b.step(_of("idle", fmod(i / 96.0, 1.0)), {"facing": 1.0}, true)
		var at: int = fig.id[tip]
		ys.append((solve.turn[at] * Vector3(1, 0, 0)).y)
	ys = ys.slice(40)
	var down := 0
	var up := 0
	for i in range(1, ys.size()):
		down += int(ys[i] < ys[i - 1])
		up += int(ys[i] > ys[i - 1])
	check(ys.max() - ys.min() > 0.7, "a whole stroke: %.2f" % (ys.max() - ys.min()))
	check(absi(down - up) > 12, "one way is quicker than the other: %d and %d steps" % [down, up])


func _heavy() -> void:
	var who := Foe.new()
	root.add_child(who)
	who.on_floor = true
	var s := PntSkin.wear(who, CAST + "hulk")
	s.play("")
	var feet := 0
	var last := s._foot
	for i in 176:
		who.now = _of("walk_f", fmod(i / 44.0, 1.0))
		s.show_state(who.now)
		feet += int(s._foot != last)
		last = s._foot
	check(feet >= 7 and feet <= 9, "four times two heavy steps: %d" % feet)
	who.now = _of("idle", 0.0)
	s.show_state(who.now)
	check(s._foot == -1, "he stands: nothing shakes")
	who.free()


func _breath() -> void:
	var who := Foe.new()
	root.add_child(who)
	who.on_floor = true
	var s := PntSkin.wear(who, CAST + "kesra")
	for row: Array in [[PntSkin.LONG_ROW - 4, ""], [PntSkin.LONG_ROW + 1, "breath"]]:
		for n: int in row[0]:
			s._told("hit", {"combo": n + 1})
		var did := ""
		for i in PntSkin.BREATHER + 30:
			who.now = _of("idle", fmod(i / 96.0, 1.0))
			s.show_state(who.now)
			if did == "":
				did = s.moves.act
		check(did == row[1], "%d blows without a pause: %s" % [row[0], did if did != "" else "nothing"])
		s.play("")
	who.free()


## The flask and what she picks up are in her hand only as long as the drawing says.
func _things() -> void:
	var who := Foe.new()
	root.add_child(who)
	who.on_floor = true
	var s := PntSkin.wear(who, CAST + "kesra")
	for act: String in ["pick", "drink"]:
		s.play(act)
		var with := 0
		for i in 240:
			who.now = _of("idle", fmod(i / 96.0, 1.0))
			s.show_state(who.now)
			with += int(s.body._held != null)
		check(with > 20 and with < 200, "%s: something in her hand for %d steps" % [act, with])
		check(s.body._held == null, "and then not any more")
	who.free()
