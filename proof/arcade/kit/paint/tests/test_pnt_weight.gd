extends TestKit
## Weight: a body that lies on the floor lies on it, a landing goes deep, the long oar never whirls about by itself, no two contacts of a row are one drawing,
## the stroke of a blow is one piece of paint over the floor, plates burst, and a face can be read when he is small.

const CAST: String = "res://kit/paint/cast/"
const LIST: String = "res://kit/combo/data/hero.json"
const GROUND: Dictionary = {"hit": "reed_1", "hit, hit": "reed_2", "hit, hit, hit": "reed_3", "hit, hit, hit, hit": "ferry", "hit, hit, forward hit": "pole", "hit, hit, forward hit, hit": "wheel", "hit, hit, down hit": "undertow", "hit, hit, wait hit": "wheel", "hit, hit, wait hit, hit": "ferry", "hit, hit, hit, wait hit": "bell", "up hit": "rise", "down hit": "undertow"}
const IN_AIR: Dictionary = {"hit": "wing_1", "hit, hit": "wing_2", "hit, hit, hit": "wing_1", "hit, hit, hit, hit": "wing_3", "hit, hit, hit, hit, hit": "anchor", "hit, hit, wait hit": "whirl", "hit, hit, wait hit, hit": "anchor", "up hit": "lark", "down hit": "stone"}

var fig: PntFigure


func run() -> void:
	fig = PntFigure.open(CAST + "kesra")
	_roll()
	_landing()
	_oar()
	_contacts()
	_stroke()
	_down()
	_burst()
	_bite()
	_face()
	_hands()
	_told()


func _state(clip: String, t: float = 0.0, side: float = 1.0) -> Dictionary:
	return {"clip": clip, "phase": "loop", "t": t, "attack": "", "facing": side, "state": "stand"}


## In every step of a roll the lowest part of her is on the floor, and neither end of the oar is in it. With the oar before her and behind her.
func _roll() -> void:
	for first: String in ["idle", "run"]:
		var m := PntMoves.new(fig)
		var s := PntSolve.new(fig)
		s.ground = true
		for i in 30:
			s.pose(m.step(_state(first, fmod(i * 0.031, 1.0)), {"facing": 1.0}))
		var off := 0.0
		var end := INF
		var aims := 0.0
		var last := Vector3.ZERO
		for i in 24:
			s.pose(m.step(_state("roll", i / 24.0), {"facing": 1.0}))
			if i >= 4 and i <= 20:
				off = maxf(off, absf(s.lowest()))
			end = minf(end, PntCheck.against_floor(fig, s).y)
			if last != Vector3.ZERO:
				aims = maxf(aims, rad_to_deg(last.angle_to(s.weapon_way)))
			last = s.weapon_way
		check(off < 0.012, "roll out of %s: her lowest point is %.4f body heights off the floor at most" % [first, off])
		check(end > -0.012, "roll out of %s: the oar stays over the floor, %.4f at least" % [first, end])
		check(aims < 32.0, "roll out of %s: the oar does not whirl round with her, %.0f degrees in a step at most" % [first, aims])


func _hips(m: PntMoves, s: PntSolve, clip: String, t: float) -> float:
	s.pose(m.step(_state(clip, t), {"facing": 1.0}))
	return s.place("hips").y


func _landing() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	s.ground = true
	for i in 30:
		_hips(m, s, "fall", minf(i / 20.0, 1.0))
	var way: Array[float] = []
	for i in 34:                                  # the action kit is back at idle after 6 steps, the weight is not
		way.append(_hips(m, s, "land" if i < 6 else "idle", i / 6.0 if i < 6 else 0.0))
	check(way.slice(0, 3).min() < 0.38, "within three steps of touching the ground her hips are at %.3f body heights" % way.slice(0, 3).min())
	var deep := way.filter(func(h: float) -> bool: return h < 0.40).size()
	check(deep >= 5 and deep <= 14, "she stays down for %d steps" % deep)
	check(way[12] < way[24] and way[30] > 0.46, "then she rises slowly: %.2f, %.2f, %.2f" % [way[8], way[14], way[30]])
	# who runs on does not wait for it
	m = PntMoves.new(fig)
	for i in 30:
		_hips(m, s, "fall", minf(i / 20.0, 1.0))
	for i in 3:
		_hips(m, s, "land", i / 6.0)
	for i in 6:
		_hips(m, s, "run", i * 0.031)
	check(not m.beats.plays(), "when she runs the crouch is over at once")
	m.step({"clip": "sword_1", "phase": "startup", "t": 0.0, "attack": "reed_1", "facing": 1, "state": "attack"}, {"facing": 1.0, "steps": 4})
	check(not m.beats.plays(), "and when she strikes")


## Outside a blow the blade turns no more than 8 degrees in a step, and after a run it stays behind her for a while.
func _oar() -> void:
	var m := PntMoves.new(fig)
	var way := []
	for part: Array in [["idle", 20, 1.0], ["run", 50, 1.0], ["idle", 60, 1.0], ["jump", 14, 1.0], ["apex", 6, 1.0], ["fall", 16, 1.0], ["land", 6, 1.0], ["idle", 60, 1.0], ["run", 40, 1.0], ["run", 40, -1.0], ["idle", 60, -1.0], ["idle", 60, 1.0], ["walk", 40, 1.0]]:
		for i in part[1]:
			way.append(_state(part[0], fmod(i * 0.031, 1.0) if part[0] in ["run", "walk"] else i / float(part[1]), part[2]))
	var last := Vector3.ZERO
	var most := 0.0
	var where := ""
	var after := []
	for i in way.size():
		var p := m.step(way[i], {"facing": way[i].facing})
		var a := PntPose.way(p[PntPose.AIM], p[PntPose.DEEP])
		a.x *= way[i].facing                      # as it is in the room
		if last != Vector3.ZERO and rad_to_deg(last.angle_to(a)) > most:
			most = rad_to_deg(last.angle_to(a))
			where = "step %d, %s" % [i, way[i].clip]
		last = a
		if i == 80:
			after.append(p[PntPose.AIM])
			check(a.x < 0.0, "ten steps after a run the blade is still behind her")
	check(most <= 8.5, "the oar turns %.1f degrees in one step at most (%s)" % [most, where])


func _contacts() -> void:
	var rows := PntCheck.rows_of({"ground": GROUND, "air": IN_AIR})
	if FileAccess.file_exists(LIST):                # kit combo is there: no blow may be missing here
		var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LIST))
		check(list.ground == GROUND and list.air == IN_AIR, "the rows written here are the ones of kit combo")
	check(rows.size() > 8 and rows.any(func(r: Array) -> bool: return r == ["reed_1", "reed_2", "reed_3", "ferry"]), "the rows of the combo kit are read: %d" % rows.size())
	var m := PntMoves.new(fig)
	var told := PntCheck.contacts(fig, m.book, rows)
	check(told.is_empty(), "no two contacts of a row are one drawing in black %s" % [told])
	var book := m.book.duplicate(true)
	book["reed_2.hit"] = book["reed_1.hit"]
	told = PntCheck.contacts(fig, book, [["reed_1", "reed_2"]])
	check(told.size() == 1 and "reed_1 and reed_2" in told[0] and "100 %" in told[0], "two that are the same are told: %s" % [told])


## The stroke: over the floor, one piece without folds, two steps full, gone after six, also while the blow freezes the world.
func _stroke() -> void:
	var s := PntSmear.new()
	var way := []
	for i in 11:
		var a := deg_to_rad(80.0 - i * 16.0)      # it would go far under the floor
		way.append([Vector2(cos(a), -sin(a)) * 60.0 + Vector2(0, -50), Vector2(cos(a), -sin(a)) * 190.0 + Vector2(0, -50)])
	s.stroke(way, 14.0, 0.0, 2, false, 3, -1.0)
	var low := -INF
	var folded := 0
	for one: Dictionary in s.strokes:
		for poly: PackedVector2Array in one.poly:
			for q in poly:
				low = maxf(low, q.y)
			folded += 1 if Geometry2D.triangulate_polygon(poly).is_empty() and PntSmear._area(poly) > 1.0 else 0
	check(low <= 0.0, "no paint under the floor: %.1f px" % low)
	check(folded == 0, "no piece of it is folded over itself: %d" % folded)
	var there := 0
	while not s.strokes.is_empty() and there < 30:
		s.step()
		there += 1
	check(there >= 4 and there <= 7, "it dries in %d steps" % there)
	s.free()
	var h := ActHero.new()
	h.set_feel(ActFeel.preset("painted"))
	root.add_child(h)
	var skin := PntSkin.wear(h, CAST + "kesra")
	skin.over.stroke([[Vector2(0, -50), Vector2(100, -50)], [Vector2(0, -60), Vector2(100, -100)], [Vector2(0, -70), Vector2(80, -140)]], 14.0)
	ActStep.freeze(12)
	for i in 9:
		skin.show_state(h.state())
	check(skin.over.strokes.is_empty(), "it dries also in frozen time")
	h.free()


## Defeated: she lies on the floor, not in it, and the oar beside her.
func _down() -> void:
	for thrown: bool in [false, true]:
		var m := PntMoves.new(fig)
		var s := PntSolve.new(fig)
		for i in 10:
			s.pose(m.step(_state("idle"), {"facing": 1.0}))
		for i in 70:
			var air := thrown and i < 20
			s.ground = not air
			s.pose(m.step(_state("ko", minf(i / 40.0, 1.0)), {"facing": 1.0, "air": air}))
		check(absf(s.lowest()) < 0.012 and s.place("head").y < 0.25, "she lies on the floor: %.3f body heights from it, her head at %.2f" % [s.lowest(), s.place("head").y])
		var w: int = fig.id.weapon
		var ends := fig.weapon_ends()
		var a := s.spot[w] + s.turn[w] * Vector3(0, ends.x, 0)
		var b := s.spot[w] + s.turn[w] * Vector3(0, ends.y, 0)
		check(minf(a.y, b.y) > -0.012 and maxf(a.y, b.y) < 0.14, "the oar lies there too: its ends are at %.2f and %.2f" % [a.y, b.y])


## A guard breaks: every plate has its own way, all are clear of him after six steps, on the floor in half a second, and never in it.
func _burst() -> void:
	var one := PntFigure.open(CAST + "hulk")
	var b := PntBody.new()
	root.add_child(b)
	b.dress(one, 240.0)
	var p := PntMoves.new(one).get_pose("stand")
	b.show_pose(p, "calm", 1.0)
	var from := {}
	for n: String in one.plates:
		from[n] = b.solve.place(n)
	b.plates_off()
	var clear := INF
	var deepest := INF
	var ways: Array[float] = []
	var ahead := 0
	var up := 0
	for i in 60:
		b.live(Vector2.ZERO, Vector2.ZERO)
		b.show_pose(p, "calm", 1.0)
		for n: String in one.plates:
			var there := b.solve.place(n)
			if i == 5:
				var d: Vector3 = there - from[n]
				clear = minf(clear, d.length())
				ways.append(rad_to_deg(atan2(d.y, d.x)))
				ahead += 1 if d.x > 0.15 else 0
			if i == 38:
				up += 1 if there.y > 0.25 else 0
			for q: Vector3 in b._corners(n):
				deepest = minf(deepest, there.y + (b.solve.turn[one.id[n]] * q).y)
	ways.sort()
	var near_ := INF
	for i in ways.size() - 1:
		near_ = minf(near_, ways[i + 1] - ways[i])
	check(clear > 0.25, "after six steps every plate is %.2f body heights from where it was" % clear)
	check(near_ > 4.0 and ways[-1] - ways[0] > 90.0, "each has its own way: %s degrees" % [ways.map(func(x: float) -> int: return int(x))])
	check(ahead <= one.plates.size() / 3, "most fly away from the blow: %d of %d come back at who struck" % [ahead, one.plates.size()])
	check(up == 0 and deepest > -0.012, "after 38 steps they are down, and never in the floor (%.3f)" % deepest)
	b.free()


## The nibbler: small and wide in its warning, long in its leap, and the mouth shuts from one step to the next.
func _bite() -> void:
	var n := PntFigure.open(CAST + "nibbler")
	var s := PntSolve.new(n)
	var b := PntBeast.new(n, s)
	var st := {"clip": "sword_1", "phase": "startup", "t": 0.0}
	for i in 30:
		st.t = i / 40.0
		b.step(st, {"facing": 1.0}, true)
	var small: float = b._k.squash[0]
	st.phase = "active"
	var jaw: Array[float] = []
	var long := 0.0
	for i in 10:
		st.t = i / 10.0
		b.step(st, {"facing": 1.0}, true)
		jaw.append(b._k.jaw[0])
		long = maxf(long, b._k.squash[0])
	check(small < 0.74 and long > 1.25, "it draws together to %.2f and leaps out to %.2f of its height" % [small, long])
	var shut := 0.0
	for i in 9:
		shut = maxf(shut, jaw[i] - jaw[i + 1])
	check(jaw[2] > 55.0 and shut > 50.0, "its mouth is %.0f degrees open and shuts %.0f degrees in one step" % [jaw[2], shut])


## Small, a face is drawn with few clear lines; large it is painted. Hurt: one eye shut.
func _face() -> void:
	var b := PntBody.new()
	root.add_child(b)
	b.dress(fig, 240.0)
	check(b._paint_face.get_shader_parameter("small") == 1.0 and b._show.get_shader_parameter("clear") == 1.0, "at 240 px her eyes and mouth are drawn over the paint, and the brush leaves them alone")
	b.blinks = false
	b.show_pose(PntPose.rest(), "hurt", 1.0)
	var lid: Vector4 = b._paint_face.get_shader_parameter("lid")
	check(lid.x < 0.05 and lid.y > 0.3, "hurt: one eye is shut, the other looks: %.2f, %.2f" % [lid.x, lid.y])
	var kinds := {}
	for mood: String in ["calm", "effort", "hurt", "glad", "worried", "talking"]:
		b.show_pose(PntPose.rest(), mood, 1.0)
		kinds[str(b._paint_face.get_shader_parameter("mouth"), b._paint_face.get_shader_parameter("brow"), b._paint_face.get_shader_parameter("lid"))] = mood
	check(kinds.size() == 6, "six moods are six faces")
	b.free()
	b = PntBody.new()
	root.add_child(b)
	b.dress(fig, 480.0)
	check(b._paint_face.get_shader_parameter("small") == 0.0, "at 480 px it is the painted face")
	b.free()


## The hand near us is before the cloth, not in it, whether somebody stands or talks.
func _hands() -> void:
	for who: String in ["kesra", "odo", "henna", "wick"]:
		var f := PntFigure.open(CAST + who)
		var s := PntSolve.new(f)
		var m := PntMoves.new(f)
		var c := PntCloth.new(f)
		var worst := 0.0
		var where := ""
		for name_: String in ["stand", "stand_b", "carry", "talk_a", "talk_b", "habit"]:
			if not m.has(name_) or who == "kesra" and name_.begins_with("talk"):
				continue
			s.pose(m.get_pose(name_))
			for i in 60:
				c.step(s, Vector2.ZERO, 1.0, Vector2.ZERO)
			c.lay(s)
			var palm := s._palm("r")
			var pts := f.stamp()
			for i in pts[0].size():
				var b: int = pts[1][i]
				if not f.names[b].begins_with("coat") and not f.names[b].begins_with("skirt"):
					continue
				var q: Vector3 = s.spot[b] + s.turn[b] * ((pts[0][i] - f.at[b]) * s.size[b])
				if Vector2(q.x - palm.x, q.y - palm.y).length() < 0.02 and q.z - palm.z > worst:
					worst = q.z - palm.z
					where = name_
		check(worst < 0.012, "%s: no cloth lies over the hand, %.3f body heights at most %s" % [who, worst, where])


## What the tool says.
func _told() -> void:
	var dark := Image.create(320, 180, false, Image.FORMAT_RGBA8)
	dark.fill(Color("#0a0a0c"))
	check(PntCheck.before(fig, dark).is_empty(), "before a dark room she is seen")
	dark.fill(Color.from_hsv(0.0, 0.0, 0.32))     # a wall as bright as her coat
	var same := PntCheck.before(fig, dark)
	check(same.size() == 3 and "weak outline" in same[0], "before a wall as bright as her coat she is told: %s" % [same.slice(0, 1)])
	dark.fill(Color("#0a0a0c"))
	var grey := PntFigure.open(CAST + "lancer")
	check(PntCheck.before(grey, dark).is_empty(), "the lancer too")
	var out := []
	for script: String in [FileAccess.get_file_as_string("res://kit/paint/tools/check.gd")]:
		out.append("can't be" in script and "bad += 1" in script)
	check(out[0], "a list that can't be opened is told and counted")
	var s := PntSolve.new(fig)
	s.pose(PntMoves.new(fig).get_pose("stand"))
	for b: String in ["foot_r", "toes_r"]:
		s.spot[fig.id[b]].y -= 0.05
	check(PntCheck.against_floor(fig, s).x < -0.012, "a foot that is in the floor is found: %.3f" % PntCheck.against_floor(fig, s).x)
