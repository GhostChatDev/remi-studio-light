extends TestKit
## Poses from text, and what the drawn poses of the kit must be: every blow has a wind-up, a contact and an end of its own, no joint opens, feet stand on the floor.

const LIST: Array[String] = ["reed_1", "reed_2", "reed_3", "ferry", "pole", "undertow", "wheel", "bell", "rise", "wing_1", "wing_2", "wing_3", "whirl", "lark", "anchor", "stone", "spin"]
const CAST: String = "res://kit/paint/cast/"


func run() -> void:
	_words()
	_mirror()
	_between()
	var fig := PntFigure.open(CAST + "kesra")
	check(fig.is_whole(), "the ferrywoman opens: %s" % [fig.problems])
	var m := PntMoves.new(fig)
	check(m.problems.is_empty(), "the poses of the kit are read without a complaint: %s" % [m.problems])
	for b in LIST:
		check(m.has(b + ".wind") and m.has(b + ".hit") and m.has(b + ".end"), "%s has wind-up, contact and end" % b)
	_shapes(fig, m)
	for who in ["kesra", "lancer", "hulk", "odo", "henna", "wick"]:
		var f := PntFigure.open(CAST + who)
		var told := PntCheck.poses(f, PntMoves.new(f).book) if f.is_whole() else f.problems
		check(told.is_empty(), "%s: every joint is closed and every foot stands in every pose %s" % [who, told.slice(0, 4)])


func _words() -> void:
	var told: Array[String] = []
	var b := PntPose.read("// a word\npose a\nhips 0 0.5 0.1\nlean 10\nface glad\n\npose b\nlike a\nlean +5\n", told)
	check(told.is_empty(), "a small text is read: %s" % [told])
	near(b.b.p[PntPose.LEAN], 15.0, 0.001, "+5 stands on what \"like\" gave")
	near(b.b.p[PntPose.HIPS + 2], 0.1, 0.001, "like takes the rest along")
	check(b.a.face == "glad", "the face of a pose")
	PntPose.read("pose a\nlaen 10\n", told)
	check(told.size() == 1 and "laen" in told[0], "a wrong word is named: %s" % [told])


## A pose that looks to the other side, mirrored twice, is the pose.
func _mirror() -> void:
	var p := PntPose.rest()
	p[PntPose.YAW] = 40.0
	p[PntPose.AIM] = 25.0
	p[PntPose.HAND_R] = 0.2
	var q := PntPose.mirrored(PntPose.mirrored(p))
	var off := 0.0
	for i in p.size():
		var d := absf(p[i] - q[i])
		off = maxf(off, minf(d, absf(d - 360.0)))
	near(off, 0.0, 0.001, "mirrored twice")


func _between() -> void:
	var a := PntPose.rest()
	var b := PntPose.rest()
	b[PntPose.LEAN] = 30.0
	near(PntPose.mix(a, b, 0.5)[PntPose.LEAN], (a[PntPose.LEAN] + 30.0) * 0.5, 0.001, "half way")
	near(PntPose.mix(a, b, 1.1)[PntPose.LEAN], a[PntPose.LEAN] + (30.0 - a[PntPose.LEAN]) * 1.1, 0.001, "over the goal")


## The outline of a contact is another one than that of its wind-up, and no two blows of the row share one.
func _shapes(fig: PntFigure, m: PntMoves) -> void:
	var told := PntCheck.blows(fig, m.book, LIST)
	check(told.is_empty(), "every blow can be seen coming: %s" % [told])
	var s := PntSolve.new(fig)
	for pair: Array in [["reed_1", "reed_2"], ["reed_2", "reed_3"], ["reed_3", "ferry"], ["wing_1", "wing_2"], ["wing_2", "wing_3"]]:
		var far := PntCheck._marks(s, fig, m.book[pair[0] + ".wind"].p, m.book[pair[1] + ".wind"].p)
		check(far > 0.08, "%s and %s start from other shapes (%.2f)" % [pair[0], pair[1], far])
	# the chest truly turns: in the row its angle to us changes by a third of a turn at least
	var turns: Array[float] = []
	for b in ["reed_1", "reed_2", "reed_3", "ferry"]:
		for part in [".wind", ".hit", ".end"]:
			var p: PackedFloat32Array = m.book[b + part].p
			turns.append(p[PntPose.YAW] + p[PntPose.TWIST])
	check(turns.max() - turns.min() > 90.0, "the chest turns by %d degrees in the row" % roundi(turns.max() - turns.min()))
