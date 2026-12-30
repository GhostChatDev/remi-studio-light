extends TestKit
## Third round: the spin on one foot, drawings between two poses, a body that takes a blow, and what they all do besides fighting.

const CAST: String = "res://kit/paint/cast/"

var fig: PntFigure


func run() -> void:
	fig = PntFigure.open(CAST + "kesra")
	_spin()
	_between()
	_acts()
	_again()
	_edge()
	_takes()
	_flash()
	_friends()
	_people()
	_afraid()
	_slow_machine()


## The great blow has drawings between its two poses: no hand and no foot goes farther in a step than an arm is long; without them it was three quarters of a body.
func _between() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	check(m.has("ferry.mid"), "the fourth blow of the row has a drawing between wind-up and contact")
	var mid := m.way("ferry", 0.5)
	var off := 0.0
	for i in mid.size():
		off = maxf(off, absf(mid[i] - m.get_pose("ferry.mid")[i]))
	check(off < 0.001, "and goes through it")
	for i in 20:
		m.step(_of("idle"), {"facing": 1.0})
	var last := {}
	var most := 0.0
	var ghosts := 0
	for i in 9:
		s.pose(m.step(_of("sword_final", "startup" if i < 8 else "active", i / 8.0 if i < 8 else 0.0, "ferry"), {"facing": 1.0, "steps": 8 if i < 8 else 4}))
		ghosts += int(m.leaves_ghost())
		for b: String in ["head", "hand_r", "toes_l", "toes_r"]:
			if last.has(b) and i > 4:
				most = maxf(most, last[b].distance_to(s.place(b)))
			last[b] = s.place(b)
	check(most < 0.43, "head, hand and feet go %.2f body heights in a step at most" % most)
	check(ghosts >= 2, "and the drawing before stays a moment: %d times" % ghosts)


func _acts() -> void:
	var m := PntMoves.new(fig)
	for one in ["sit", "pick", "drink", "win", "stretch", "mote", "oar", "breath"]:
		check(m.play(one), "she knows how to %s" % one)
		var leap := 0.0
		var last: PackedFloat32Array = []
		for i in 260:
			var p := m.step(_of("idle"), {"facing": 1.0}).duplicate()
			if not last.is_empty():
				for k: int in [PntPose.HIPS + 1, PntPose.HAND_R, PntPose.HAND_L, PntPose.FOOT_R, PntPose.FOOT_L]:
					leap = maxf(leap, absf(p[k] - last[k]))
			last = p
		check(leap < 0.08, "%s: nothing jumps, %.3f body heights a step at most" % [one, leap])
		check((m.act == one) == (one in ["sit", "win"]), "%s %s" % [one, "stays" if one in ["sit", "win"] else "ends by itself"])
		m.step(_of("sword_1", "startup", 0.0, "reed_1"), {"facing": 1.0})
		check(m.act == "", "a blow ends it")
		for i in 60:
			m.step(_of("idle"), {"facing": 1.0})
	check(not m.play("fly"), "what he does not know he does not do")
	var began := -1
	var quiet := PntMoves.new(fig)
	for i in 700:
		quiet.step(_of("idle"), {"facing": 1.0})
		if quiet.act != "" and began < 0:
			began = i
	check(began >= 590 and began <= 640, "after ten quiet seconds she finds something to do: step %d" % began)


## The second jump goes once round and ends as the fall goes on.
func _again() -> void:
	var m := PntMoves.new(fig)
	for i in 12:
		m.step(_of("jump", "active", i / 20.0), {"facing": 1.0})
	m.jump_again()
	var least := 0.0
	var last := m.now.duplicate()
	var leap := 0.0
	for i in 50:
		var p := m.step(_of("jump" if i < 14 else "fall", "active", 0.5), {"facing": 1.0}).duplicate()
		least = minf(least, p[PntPose.ROUND])
		leap = maxf(leap, maxf(absf(p[PntPose.HAND_L + 1] - last[PntPose.HAND_L + 1]), absf(p[PntPose.FOOT_R + 1] - last[PntPose.FOOT_R + 1])))
		last = p
	check(least < -350.0 and m.twirl < 0, "once round: %.0f degrees" % least)
	check(leap < 0.10, "without a jump in the picture: %.3f" % leap)


## The hand is on the edge while she hangs and while she goes over it.
func _edge() -> void:
	var m := PntMoves.new(fig)
	var s := PntSolve.new(fig)
	s.ground = false
	var off := 0.0
	for t: float in [0.0, 0.1, 0.25, 0.4]:
		for i in 14:
			s.pose(m.step(_of("climb", "loop", t), {"facing": 1.0}))
		off = maxf(off, absf(s.place("hand_l").y - (1.0 - t * 2.0)))
	check(off < 0.13, "her hand stays within %.2f body heights of the edge" % off)


## A blow bends the body away from where it came from, more the heavier it is, the head comes later, and it swings back.
func _takes() -> void:
	var bent := {}
	for weight: int in [1, 4]:
		var t := PntTake.new()
		t.hit(-1.0, 0.8, 0.0, weight)
		var p := PntPose.rest()
		var was := p[PntPose.BEND]
		t.lay(p, false)
		bent[weight] = p[PntPose.BEND] - was
		var chest := 0
		var head := 0
		var over := false
		var chest_most := 0.0
		var head_most := 0.0
		for i in 60:
			t.step()
			if t.fold < chest_most:
				chest_most = t.fold
				chest = i
			if t.head < head_most:
				head_most = t.head
				head = i
			over = over or t.fold > 0.02
		check(head > chest and over, "weight %d: the chest is furthest in step %d, the head in step %d, then it swings over" % [weight, chest, head])
		check(t.rests(), "and is still after a second")
	check(bent[1] < -3.0 and bent[4] < bent[1] * 1.8, "from ahead he is thrown back, %.0f degrees by a light one, %.0f by a finisher" % [-bent[1], -bent[4]])
	var low := PntTake.new()
	low.hit(-1.0, 0.3, 0.0, 3)
	var q := PntPose.rest()
	low.lay(q, false)
	check(q[PntPose.BEND] > PntPose.rest()[PntPose.BEND] + 8.0 and q[PntPose.HIPS] < -0.02, "hit low he folds over it")
	var m := PntMoves.new(fig)
	m.hurt_way = 1.0
	check(m._hurt() == "hurt_back", "from behind he is thrown ahead")


class Foe extends ActBody:
	signal guard_broke(foe: Node)
	var data: Dictionary = {"armour": 0, "hp": 50, "brain": "walk"}
	var plates: float = 0.0
	var hp: float = 50.0
	var hero_px: float = 240.0
	var pattern: Dictionary = {}
	var now: Dictionary = {"clip": "idle", "phase": "loop", "t": 0.0, "facing": 1, "state": "move", "attack": "", "flash": false}

	func _init() -> void:
		super()
		size = Vector2i(60, 245)
		on_floor = true

	func state() -> Dictionary:
		return now


func _bright(s: PntSkin) -> float:
	return (s.body._show.get_shader_parameter("flash") as Color).a


## However often he is hit, he is bright for three steps at most and then rests.
func _flash() -> void:
	var f := Foe.new()
	root.add_child(f)
	var s := PntSkin.wear(f, CAST + "lancer")
	var row := 0
	var longest := 0
	var bright := 0
	for i in 120:
		f.now.flash = i % 6 < 4                    # hit ten times a second
		s.show_state(f.now)
		row = row + 1 if _bright(s) > 0.0 else 0
		longest = maxi(longest, row)
		bright += int(_bright(s) > 0.0)
	check(longest <= 3 and bright < 40, "hit without end he is bright %d steps in a row at most, %d of 120" % [longest, bright])
	# somebody gives his picture a white material: it is his own again before it is seen
	var white := ShaderMaterial.new()
	s.body.paper.material = white
	s._process(0.0)
	check(s.body.paper.material == s.body._show, "no flat white over the paint")
	f.free()


## A friend falls: the others doubt. Little health: he stands low. Broken guard: he staggers.
func _friends() -> void:
	var a := Foe.new()
	var b := Foe.new()
	root.add_child(a)
	root.add_child(b)
	b.position = Vector2(300, 0)
	var sa := PntSkin.wear(a, CAST + "lancer")
	var sb := PntSkin.wear(b, CAST + "hulk")
	check(sa.moves.act == "enter", "he comes in as he is")
	for i in 200:
		sa.show_state(a.now)
		sb.show_state(b.now)
	var high := sa.body.solve.place("head").y
	b.now.merge({"clip": "ko", "state": "dead", "t": 0.1}, true)
	sb.show_state(b.now)
	check(sa.moves.act == "doubt", "a friend fell: he doubts")
	a.hp = 10.0
	for i in 200:
		sa.show_state(a.now)
	check(sa.body.solve.place("head").y < high - 0.05 and sa.moves.weary == 1.0, "his last stand is lower: %.2f instead of %.2f" % [sa.body.solve.place("head").y, high])
	a.now.merge({"clip": "dizzy", "state": "dizzy"}, true)
	for i in 6:
		sa.show_state(a.now)
	check(sa.body.solve.place("head").x < -0.12, "the guard is gone: thrown back")
	a.free()
	b.free()


## Pictures that come too slowly: everybody gets smaller ones, without being asked, all six in 30 MB. By hand it goes both ways.
func _slow_machine() -> void:
	var all: Array[PntSkin] = []
	for one: Array in [["kesra", 240.0], ["mote", 72.0], ["nibbler", 130.0], ["lancer", 206.0], ["hulk", 245.0], ["flitter", 101.0]]:
		var n := Node2D.new()
		root.add_child(n)
		all.append(PntSkin.wear(n, CAST + one[0], one[1]))
	var large := all[0].body.view.size
	for i in 1000:
		PntSkin.pace(1.0 / 60.0)
	PntSkin.pace(4.0)
	for i in 40:
		PntSkin.pace(0.05)
	for i in 400:
		PntSkin.pace(1.0 / 55.0)
	check(not PntBody.weak, "a good machine, a pause and two slow seconds: nothing is switched")
	for i in 400:
		PntSkin.pace(0.05)
	check(PntBody.weak, "slow for long: smaller pictures by itself")
	for i in 12:
		all[0]._process(1.0 / 60.0)
		PntSkin._all[0]._process(1.0 / 60.0)
	var sum := 0
	for s in all:
		sum += s.fig.bytes() + s.body.memory()
	check(all[0].body.view.size.x < large.x * 0.5 and sum < 30 * 1048576, "all six take %.1f MB" % (sum / 1048576.0))
	check(is_equal_approx(all[0].body.paper.scale.y * all[0].body.view.size.y, all[0].body.room.size.y * 240.0) or absf(all[0].body.paper.scale.y * all[0].body.view.size.y - all[0].body.room.size.y * 240.0) < 4.0, "and are seen as large as before")
	PntSkin.weak(false)
	for i in 12:
		PntSkin._all[0]._process(1.0 / 60.0)
	check(all[0].body.view.size == large and not PntSkin.by_itself, "by hand: large again")
	for i in 900:
		PntSkin.pace(0.05)
	check(not PntBody.weak, "and it stays as it was said")
	for s in all:
		s._who.free()


func _people() -> void:
	for who: String in ["odo", "henna", "wick"]:
		var n := Node2D.new()
		root.add_child(n)
		var s := PntSkin.wear(n, CAST + who)
		for one in ["wave", "point", "laugh", "basket"]:
			check(s.play(one), "%s: %s" % [who, one])
		check(s.body._held != null, "the basket is there")
		s.play("")
		check(s.body._held == null, "and gone")
		n.free()
	var child := PntMoves.new(PntFigure.open(CAST + "wick"))
	var plain := PntMoves.new(PntFigure.open(CAST + "odo"))
	check(child.stride() < plain.stride() - 0.3, "Wick runs with shorter steps")


## Someone without a weapon while others fight: hands before the chest, half a step back, and down when a blow lands near. When it is over he stands as before.
func _afraid() -> void:
	var n := Node2D.new()
	root.add_child(n)
	var s := PntSkin.wear(n, CAST + "henna", 220.0)
	var step := func(many: int) -> void:
		for i in many:
			s._physics_process(1.0 / 60.0)
	step.call(30)
	var calm := s.body.solve.place("head")
	check(s.moves.act == "" and s.fears, "nobody is near: she stands")
	var f := ActBody.new()
	f.size = Vector2i(60, 150)
	root.add_child(f)
	f.position = Vector2(300, 0)
	var box := ActBox.make(f, ActBox.FOE, Callable())
	f.add_child(box)
	step.call(40)
	var hands := s.body.solve.place("hand_r")
	check(s.moves.act == "afraid" and hands.y > 0.60 and hands.x > s.body.solve.place("hips").x + 0.08, "a foe comes near: her hands are before her chest, %.2f high" % hands.y)
	check(s.body.solve.place("hips").x < -0.02 and s.facing == 1.0, "half a step back, her head to it")
	var up := s.body.solve.place("head").y
	PntSkin.lands(n.position + Vector2(250, -100))
	var low := up
	for i in 16:
		s._physics_process(1.0 / 60.0)
		low = minf(low, s.body.solve.place("head").y)
	check(low < up - 0.08, "a blow lands near: she ducks %.2f body heights" % (up - low))
	f.position = Vector2(-300, 0)
	step.call(40)
	check(s.facing == -1.0 and s.moves.act == "afraid", "it is behind her: she turns to it")
	f.position = Vector2(4000, 0)
	step.call(200)
	check(s.moves.act == "" and s.facing == 1.0 and s.body.solve.place("head").distance_to(calm) < 0.05, "it is gone: she stands as before")
	f.position = Vector2(300, 0)
	s.fears = false
	step.call(40)
	check(s.moves.act == "", "fears = false: a brave one")
	f.free()
	n.free()


func _of(clip: String, phase: String = "loop", t: float = 0.0, attack: String = "") -> Dictionary:
	return {"clip": clip, "phase": phase, "t": t, "attack": attack, "facing": 1, "state": "attack" if attack != "" else "stand"}


## With a wind-up of 7 steps the blade is there in step 8; the foot she turns on stays; and letting go is no jump.
func _spin() -> void:
	var m := PntMoves.new(fig)
	for i in 30:
		m.step(_of("idle"), {"facing": 1.0})
	var p: PackedFloat32Array
	for i in range(1, 60):
		p = m.step(_of("spin", "active"), {"facing": 1.0, "spin": i, "wind": 7}).duplicate()
		if i == 7:
			check(p[PntPose.ROUND] < 0.0, "in the last step of the wind-up she already turns")
		elif i == 8:
			var hit := m.get_pose("spin.hit")
			check(absf(p[PntPose.HAND_R] - hit[PntPose.HAND_R]) < 0.01 and m.smear > 0.0, "in the step of the first hit the arms are out")
	var s := PntSolve.new(fig)
	var ball := Vector2.INF
	var slid := 0.0
	for i in range(60, 90):
		s.pose(m.step(_of("spin", "active"), {"facing": 1.0, "spin": i, "wind": 7}))
		var here := s.place("toes_r")
		if ball != Vector2.INF:
			slid = maxf(slid, ball.distance_to(Vector2(here.x, here.z)))
		ball = Vector2(here.x, here.z)
	check(slid < 0.012, "the foot she turns on goes %.3f body heights a step" % slid)
	var before := m.now.duplicate()
	var last: float = before[PntPose.ROUND]
	var most := 0.0
	var back := 0.0
	for i in 18:
		p = m.step(_of("sword_final", "recovery", i / 18.0), {"facing": 1.0, "over": true}).duplicate()
		if i == 0:
			last = fposmod(last, 360.0)
		back = maxf(back, p[PntPose.ROUND] - last)
		most = maxf(most, last - p[PntPose.ROUND])
		last = p[PntPose.ROUND]
	check(back < 0.5 and most < 48.0, "let go she runs out the same way round, %.0f degrees a step at most" % most)
	check(absf(last) < 0.5, "and looks ahead again at the end")
