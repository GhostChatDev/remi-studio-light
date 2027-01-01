extends TestKit
## What must stay true of a hand of matter, as sums: the blade begins at the wrist, goes over the fist, is straight, never covers the face, and no matter is stronger or longer than another.

const TALL: float = 240.0


func run() -> void:
	_blade()
	_face()
	_border()
	_lag()
	_equal()
	_harm()


func _arm(a: float, far: float = 0.16) -> Dictionary:
	var way := Vector2.from_angle(a)
	return {"elbow": Vector2(40, -150), "wrist": Vector2(40, -150) + way * far * TALL, "fist": Vector2(40, -150) + way * (far + 0.055) * TALL}


func _blade() -> void:
	var crooked := 0.0
	var off := 0.0
	var long := {}
	for i in 24:
		var p := _arm(TAU * i / 24.0)
		var b := MtrRules.blade(p, TALL, 1.0)
		var line: PackedVector2Array = b.line
		off = maxf(off, line[0].distance_to(p.wrist))
		for q in line:
			crooked = maxf(crooked, q.distance_to(Geometry2D.get_closest_point_to_segment(q, line[0], line[-1])))
		crooked = maxf(crooked, (p.fist as Vector2).distance_to(Geometry2D.get_closest_point_to_segment(p.fist, line[0], line[-1])))
		long[snappedf(b.long / TALL, 0.001)] = true
	check(off == 0.0, "the blade begins at the wrist, whichever way the arm points")
	check(crooked < 0.05, "and is one straight line from there over the middle of the fist to its point: %.4f px off" % crooked)
	check(long.size() == 1 and long.keys()[0] > MtrRules.LONG and long.keys()[0] < MtrRules.LONG + 0.08, "as long in every direction: %s body heights from the wrist" % [long.keys()])
	var near := _arm(0.0)
	near["reach"] = Vector2(0.10 * TALL, 0)
	near["toward"] = 0.95
	check(not MtrRules.blade(near, TALL, 1.0).seen and MtrRules.lump(near) == 1.0, "an arm that points at us has no blade, but a lump that closes the fist")
	near["behind"] = true
	check(MtrRules.blade(near, TALL, 1.0).behind and MtrRules.lump(near) == 0.0, "behind the body it says so, and there is no lump")
	check(MtrRules.grown(0.3) == 0.0 and MtrRules.grown(1.0) == 1.0, "the blade grows when half of the arm has turned")


	for i in 24:
		var p := _arm(TAU * i / 24.0)
		p["floor"] = -70.0
		var b := MtrRules.blade(p, TALL, 1.0)
		check((b.line as PackedVector2Array)[-1].y < -70.0 or p.wrist.y > -73.0, "%d degrees: it ends above the ground" % roundi(360.0 * i / 24.0))
		check(b.way.is_equal_approx(MtrRules.blade(_arm(TAU * i / 24.0), TALL, 1.0).way), "and points where the arm points")
	var hand := Vector2(50, -120)
	var e := MtrRules.elbow(Vector2(0, -180), hand, 45.0, 42.0)
	near(e.distance_to(Vector2(0, -180)), 45.0, 0.01, "an elbow lies one bone from the shoulder")
	near(e.distance_to(hand), 42.0, 0.01, "and one from the hand")
	check(MtrRules.elbow(Vector2(0, -180), Vector2(300, -180), 45.0, 42.0).distance_to(Vector2(45, -180)) < 2.0, "a hand that is too far away stretches the arm")


func _face() -> void:
	var p := _arm(-0.9)
	p["face"] = (p.fist as Vector2) + Vector2.from_angle(-0.9) * 0.20 * TALL              # right in its way
	var on := 0
	for q: Vector2 in MtrRules.blade(p, TALL, 1.0).line:
		for k in 9:
			var at := q + Vector2.from_angle(-0.9 + PI * 0.5) * (k - 4) * 0.02 * TALL
			if at.distance_to(p.face) <= MtrRules.FACE * TALL:
				on += 1
				check(MtrRules.clear(at, p, TALL) == 0.0, "nothing of the blade is seen %.2f body heights from the middle of the face" % (at.distance_to(p.face) / TALL))
	check(on > 3, "the face was in its way at %d places" % on)
	check(MtrRules.clear(p.fist, p, TALL) == 1.0, "at the fist it is whole")
	var code := FileAccess.get_file_as_string("res://kit/matter/mtr_sheet.gdshader")
	check("vec2(%.3f, %.3f)" % [MtrRules.FACE, MtrRules.FACE + MtrRules.FACE_SOFT] in code, "the shader leaves the same place free")


func _border() -> void:
	var last := 99.0
	for i in 11:
		var b := MtrRules.border(i / 10.0)
		check(b < last, "share %.1f: the border stands at %.2f of the forearm" % [i / 10.0, b])
		last = b
	check(not MtrRules.turned(1.7, 1.0, 0.0), "with nothing turned all is skin")
	var all_ := true
	for i in 30:
		all_ = all_ and MtrRules.turned(0.2 + i * 0.05, 0.0 + (i % 3) * 0.5, 1.0)
	check(all_, "with all turned no place between elbow and finger tips is skin")
	var seen := {}
	for i in 11:
		seen[MtrRules.turned(1.0, i / 10.0, 0.5)] = true
	check(seen.size() == 2, "half way it is uneven: at the same place of the arm the high parts are matter and the low ones are not yet")


func _lag() -> void:
	var l := Vector2.ZERO
	for i in 6:
		l = MtrRules.lags(l, 0.12, false)
	check(l.x < -0.05 and absf(l.x) <= MtrRules.LAG_MOST, "a soft point stays behind a turning arm: %.2f radians" % l.x)
	check(MtrRules.lags(l, 0.12, true) == Vector2.ZERO, "but not in the hit")
	for i in 40:
		l = MtrRules.lags(l, 0.0, false)
	check(absf(l.x) < 0.01, "and comes to rest: %.4f" % l.x)
	check(MtrRules.lags(Vector2(0.2, 0.1), 3.0, false) == Vector2.ZERO, "one who turns round drags nothing after")
	for id in ["ice", "earth", "light"]:
		check(MtrMatter.FEEL[id].lag == 0.0, "%s never bends" % id)
	var b := MtrRules.blade(_arm(0.0), TALL, 1.0, 0.3)
	check(absf((b.line as PackedVector2Array)[1].y + 150.0) < 0.5 and absf((b.line as PackedVector2Array)[-1].y + 150.0) > 10.0, "a lag bends the point, never the root")


func _equal() -> void:
	var keys: Array = (MtrMatter.FEEL.ice as Dictionary).keys()
	for id in MtrMatter.ORDER:
		var row: Dictionary = MtrMatter.FEEL[id]
		check(row.keys() == keys, "%s says the same words as the others" % id)
		for word: String in ["harm", "times", "stop", "weight", "holds_him", "lasts"]:
			check(not (row.breaks as Dictionary).has(word), "%s: its breaking has no %s of its own" % [id, word])
		check(int(row.breaks.puff) >= 2 and int(row.breaks.puff) <= 5, "%s: the puff is gone after %d steps" % [id, row.breaks.puff])
	var ways := {}
	for id in MtrMatter.ORDER:
		var f: Dictionary = MtrMatter.FEEL[id].falls
		ways[[f.fall, f.drag, f.sway, f.spin]] = id
	check(ways.size() == 6, "six ways to fall")
	check(MtrMatter.FEEL.fire.falls.fall < 0.0 and MtrMatter.FEEL.light.falls.fall == 0.0 and MtrMatter.FEEL.earth.falls.fall > MtrMatter.FEEL.water.falls.fall, "embers rise, motes hang, a crumb falls faster than a drop")


func _harm() -> void:
	check(MtrRules.harm(10) == 20, "a blow with it: twice a plain one")
	check(MtrRules.harm(10, [2.0]) == 20, "on one who is frozen already, where a blow counts twice: still twice, not four times")
	check(MtrRules.harm(10, [3.0, 2.0]) == 30, "the largest counts alone")
	check(MtrRules.many(9, true) == 5 and MtrRules.many(9, false) == 9 and MtrRules.many(1, true) == 1, "with less motion half the pieces, never none")
