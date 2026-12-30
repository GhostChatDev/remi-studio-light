extends TestKit
## PntSkin on a real hero of kit action, on a foe, the companion and a villager: every clip is there, feet stand, plates fly off and come back,
## faces, ash, weak machines, own drawings, picture memory and the time a step takes.

const CAST: String = "res://kit/paint/cast/"
const R := ActInput.RIGHT
const L := ActInput.LEFT
const A := ActInput.ATTACK
const J := ActInput.JUMP
const FLOOR: int = 1024
const MOST_MB: float = 60.0                # hero, companion and four kinds of foe together, paint and inner pictures
const STEP_MS: float = 1.6                 # one step of one painted person, on the machine of TestKit.slower()

var bits: int = 0
var hero: ActHero
var skin: PntSkin


## What a foe of a crowd fight tells its picture, without that kit.
class Guard extends ActBody:
	signal guard_broke(foe: Node)
	var data: Dictionary = {"armour": 3, "hp": 50, "brain": "walk"}
	var plates: float = 3.0
	var hp: float = 50.0
	var hero_px: float = 240.0
	var pattern: Dictionary = {"warn": 40, "active": 5, "recover": 40}
	var now: Dictionary = {"clip": "idle", "phase": "loop", "t": 0.0, "facing": 1, "state": "walk", "attack": ""}

	func _init() -> void:
		super()
		size = Vector2i(60, 245)
		on_floor = true

	func state() -> Dictionary:
		return now


class Moth extends Node2D:
	var hero: ActHero = null
	var painter: Callable = Callable()
	var flash: int = 0
	var vel: Vector2 = Vector2.ZERO


func run() -> void:
	for side: int in [1, -1]:
		await _plays(side)
	_nobody()
	_foe()
	_moth_and_people()
	_own_drawings()
	_memory()
	_time()


func _plays(side: int) -> void:
	var stage := Node2D.new()
	root.add_child(stage)
	var lines: Array = range(16).map(func(_i: int) -> String: return ".".repeat(200))
	stage.add_child(ActMap.make(lines + ["#".repeat(200)], 64))
	hero = ActHero.new()
	hero.set_feel(ActFeel.preset("painted"))
	hero.control = func() -> int: return bits
	stage.add_child(hero)
	hero.place(Vector2(6400, FLOOR))
	hero.facing = side
	skin = PntSkin.wear(hero, CAST + "kesra")
	var ahead := R if side > 0 else L
	var seen := {}
	var most := 0.0
	var stood := 0
	var last := {}
	var turned := true
	for t: Array in [[0, 20], [ahead, 50], [0, 24], [ahead | J, 20], [ahead, 60], [0, 30], [A, 3], [0, 13], [A, 3], [0, 13], [A, 3], [0, 60], [L if side > 0 else R, 30], [0, 20]]:
		bits = t[0]
		for i in int(t[1]):
			await physics_frame
			var state := hero.state()
			seen[state.clip] = true
			turned = turned and skin.body.facing == float(state.facing)
			for k: int in [PntPose.FOOT_R, PntPose.FOOT_L]:
				var p := skin.moves.now
				var full: bool = state.clip == "run" and absf(hero.vel.x) >= hero.feel.run_speed * 0.98 and skin.moves._off_left == 0
				if full and p[k + 1] <= 0.0:
					var x: float = hero.position.x + p[k] * skin.tall * state.facing
					if last.has(k):
						stood += 1
						most = maxf(most, absf(x - last[k]))
					last[k] = x
				else:
					last.erase(k)
	check(turned, "side %d: he looks where the actor looks in every step" % side)
	check(seen.keys().all(func(c: String) -> bool: return skin.has_clip(c)) and seen.has("run") and seen.has("jump"), "every clip he is asked for is there: %s" % [seen.keys()])
	check(stood > 10 and most < 1.6, "a standing foot stays while he runs: %.1f px of %.0f, in %d steps" % [most, skin.tall, stood])
	var at := skin.look_points()
	check(at.has_all(["feet", "hand", "tip", "head", "foot_l", "foot_r", "neck", "knee_l"]), "the viewer of motion gets its points")
	near(at.feet.y - at.head.y, skin.tall * 0.95, skin.tall * 0.14, "his head is a body height over his feet, px")
	stage.free()


func _nobody() -> void:
	var who := ActBody.new()
	root.add_child(who)
	Engine.print_error_messages = false        # it says so in one line, and that is wanted here
	var got := PntSkin.wear(who, "res://no/such/figure")
	Engine.print_error_messages = true
	check(got == null and who.skin == null, "no figure: null, and he keeps his picture")
	who.free()


func _foe() -> void:
	var g := Guard.new()
	root.add_child(g)
	var s := PntSkin.wear(g, CAST + "hulk")
	check(s.fig.plates.size() >= 5, "the heavy one wears %d plates" % s.fig.plates.size())
	# the warning is a pose of its own
	g.now.merge({"clip": "sword_1", "phase": "startup", "t": 0.0, "state": "warn"}, true)
	var before := s.body.solve.place("hand_r").y
	for i in 30:
		g.now.t = i / 40.0
		s.show_state(g.now)
	check(s.body.solve.place("hand_r").y > before + 0.15, "his warning lifts the maul: %.2f to %.2f" % [before, s.body.solve.place("hand_r").y])
	g.plates = 0.0
	g.guard_broke.emit(g)
	g.now.state = "dizzy"
	g.now.clip = "dizzy"
	var b: int = s.fig.id[s.fig.plates[0]]
	var there := s.body.solve.spot[b]
	for i in 70:
		s.show_state(g.now)
	check(s.body.plates_gone.size() == s.fig.plates.size() and s.body.solve.size[b] < 0.01 and there.distance_to(s.body.solve.spot[b]) > 0.2, "his guard breaks: the plates fly off and are gone")
	g.plates = 3.0
	g.now.state = "walk"
	g.now.clip = "idle"
	s.show_state(g.now)
	check(s.body.plates_gone.is_empty(), "the guard is whole again: they are back")
	g.now.flash = true
	s.show_state(g.now)
	var bright: Color = s.body._show.get_shader_parameter("flash")
	s.calm = true
	s.show_state(g.now)
	check(bright.a > 0.8 and s.body._show.get_shader_parameter("flash").a < 0.5, "a hit shines, in calm mode only a little")
	s.gone("ash")
	for i in 20:
		s.show_state(g.now)
	var part: float = s.body._show.get_shader_parameter("ash")
	check(part > 0.2 and part < 1.0, "he goes to ash: %.2f after 20 steps" % part)
	s.gone("")
	check(s.body._show.get_shader_parameter("ash") == 0.0, "and comes back")
	g.free()
	for k: String in ["nibbler", "flitter"]:
		var f := Guard.new()
		root.add_child(f)
		var w := PntSkin.wear(f, CAST + k, 130.0)
		var fine := true
		var all := Rect2(0, -0.5, 0, 0)
		for clip: String in ["idle", "walk_f", "sword_1", "hit_mid", "launched", "knockdown", "dizzy", "ko"]:
			for i in 12:
				f.now.merge({"clip": clip, "phase": "startup" if clip == "sword_1" else "loop", "t": i / 12.0}, true)
				w.show_state(f.now)
				for q in w.body.solve.spot:
					fine = fine and q.is_finite() and q.length() < 3.0
				for n in w.fig.names.size():
					var end := PntSolve.seen(w.body.solve.spot[n] + w.body.solve.turn[n] * ((w.fig.tip[n] - w.fig.at[n]) * w.body.solve.size[n]))
					all = all.expand(end)
		check(fine, "%s: every bone keeps its place in all it does" % k)
		check(w.body.room.encloses(all), "%s: wings and feet stay in its picture %s, they need %s" % [k, w.body.room, all])
		f.free()


	_edges()


const AIR: Array[String] = ["wing", "lark", "whirl", "anchor", "stone", "jump", "apex", "fall", "spring"]      # there is no floor under these that would hold the oar up

## Every pose of every person, with what he holds, fits into the picture that is made of him.
func _edges() -> void:
	for k: String in ["kesra", "lancer", "hulk", "odo"]:
		var one := PntFigure.open(CAST + k)
		var b := PntBody.new()
		b.dress(one, 100.0)
		var m := PntMoves.new(one)
		var need := Rect2(0, -0.5, 0, 0)
		for name_: String in m.book:
			if k != "kesra" and "." in name_ and not name_.begins_with("blow"):
				continue                        # a foe never strikes the blows of the hero
			var pose := m.get_pose(name_)
			if name_.ends_with(".hit"):
				pose[PntPose.LONG] += 0.10          # so far a blow stretches him
			b.solve.ground = not AIR.any(func(a: String) -> bool: return name_.begins_with(a))
			b.solve.pose(pose)
			for n in one.names.size():
				if one.loose.all(func(c: Dictionary) -> bool: return not one.names[n] in c.bones):
					need = need.expand(PntSolve.seen(b.solve.spot[n] + b.solve.turn[n] * ((one.tip[n] - one.at[n]) * b.solve.size[n])))
		check(b.room.encloses(need), "%s: nothing is cut off at the edge of the picture %s, he needs %s" % [k, b.room, need])
		b.free()


func _moth_and_people() -> void:
	var h := ActHero.new()
	h.set_feel(ActFeel.preset("painted"))
	root.add_child(h)
	var m := Moth.new()
	m.hero = h
	root.add_child(m)
	var s := PntSkin.wear(m, CAST + "mote")
	near(s.tall, h.feel.size.y * PntSkin.MOTH, 0.5, "the companion takes her size from the hero, px")
	check(m.painter.is_valid(), "she does not draw her old picture any more")
	var wing: int = s.fig.id.wing_l
	var a := s.body.solve.turn[wing]
	for i in 6:
		s._physics_process(0.0)
	check(not a.is_equal_approx(s.body.solve.turn[wing]), "her wings beat")
	m.free()
	h.free()
	var v := Node2D.new()
	root.add_child(v)
	var p := PntSkin.wear(v, CAST + "henna", 220.0)
	p.talk(true)
	var open: Array[float] = []
	for i in 60:
		p._physics_process(0.0)
		open.append(p.body._now_face.get("talk", 0.0))
	check(p.moves.clip == "talk" and open.max() - open.min() > 0.3, "a villager talks: her mouth goes from %.2f to %.2f" % [open.min(), open.max()])
	for mood: String in PntBody.FACES:
		p.mood = mood
		for i in 25:
			p._physics_process(0.0)
		for shape: String in PntBody.FACES[mood]:
			if shape != "talk" and absf(p.body._now_face[shape] - float(PntBody.FACES[mood][shape])) > 0.05:
				check(false, "the face %s does not get there" % mood)
	check(PntBody.FACES.size() >= 6, "%d faces" % PntBody.FACES.size())
	_faces_keep_their_light(p)
	p.mood = ""
	p.gone()
	var most := 0
	var fell: PntLeaves = null
	for i in 80:
		p._physics_process(0.0)
		for c in root.get_children():
			if c is PntLeaves:
				fell = c
				if i > 0:
					fell.step(Vector2(0.001, 0))
				most = maxi(most, fell.seen())
	check(fell != null and most > 20, "ash and leaves: %d in the air at once" % most)
	if fell != null:
		check(fell.position == v.position and fell.get_parent() == root, "they fall in the room where he stood, also when he is taken away")
	p.gone("")
	check(fell == null or not is_instance_valid(fell), "gone(\"\") brings him back, and no leaf is left")
	v.free()


## Once every mood turned the light on the cheek: a shape of the face moves points, it never bends the light.
func _faces_keep_their_light(p: PntSkin) -> void:
	var found := 0
	for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
		var mesh := m.mesh as ArrayMesh
		if mesh == null or mesh.get_blend_shape_count() == 0:
			continue
		found += 1
		check(mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED, "the shapes of the face are whole places, not differences")
		var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		for shape: Array in mesh.surface_get_blend_shape_arrays(0):
			var n: PackedVector3Array = shape[Mesh.ARRAY_NORMAL]
			var worst := 0.0
			for i in n.size():
				worst = maxf(worst, n[i].distance_to(base[i]))
			if worst > 0.02:
				check(false, "a shape of the face turns the light by %.2f" % worst)
	check(found > 0, "%d faces with shapes" % found)


func _own_drawings() -> void:
	var folder := "user://pnt/drawn/blows/reed_1"
	DirAccess.make_dir_recursive_absolute(folder)
	for i in 4:
		var img := Image.create(60, 100, false, Image.FORMAT_RGBA8)
		img.fill(Color.RED)
		img.save_png(folder.path_join("%02d.png" % (i + 1)))
	var f := FileAccess.open(folder.path_join("timing.txt"), FileAccess.WRITE)
	f.store_string("tall 100\nfeet 30 100\nstartup 1 2\nactive 3\nrecovery 4\n")
	f.close()
	var p := PntPictures.of("user://pnt/drawn", 240.0)
	check(p != null and p.problems.is_empty(), "a folder with drawings is read")
	var shown: Array = []
	for one: Array in [["startup", 0.0], ["startup", 0.6], ["active", 0.0], ["recovery", 0.9]]:
		p.show_blow("reed_1", {"phase": one[0], "t": one[1]}, 1.0)
		shown.append(p._now)
	check(shown[0] != shown[1] and shown[2] == p.blows.reed_1.active[0] and shown[3] == p.blows.reed_1.recovery[0], "each part of the blow shows its own drawings")
	check(not p.show_blow("ferry", {"phase": "active", "t": 0.0}, 1.0), "a blow without drawings: the live body")
	p.free()


## Paint once for each kind, an inner picture for each figure.
func _memory() -> void:
	var sum := 0
	var bodies: Array[PntBody] = []
	for one: Array in [["kesra", 240.0, true], ["mote", 72.0, true], ["nibbler", 130.0, false], ["lancer", 206.0, false], ["hulk", 245.0, false], ["flitter", 101.0, false]]:
		var fig := PntFigure.open(CAST + one[0])
		var b := PntBody.new()
		b.fine = one[2]
		root.add_child(b)
		b.dress(fig, one[1])
		bodies.append(b)
		sum += fig.bytes() + b.memory()
		print("memory of %s: paint %.1f MB, inner picture %.1f MB" % [one[0], fig.bytes() / 1048576.0, b.memory() / 1048576.0])
	check(sum / 1048576.0 <= MOST_MB, "hero, companion and four kinds of foe take %.1f MB of picture memory, %.0f is the most" % [sum / 1048576.0, MOST_MB])
	for b in bodies:
		b.free()
	PntSkin.weak(true)
	var b := PntBody.new()
	root.add_child(b)
	var small := PntFigure.open(CAST + "kesra")
	b.dress(small, 240.0)
	check((small.bytes() + b.memory()) / 1048576.0 < 8.0, "weak machines: the hero takes %.1f MB" % ((small.bytes() + b.memory()) / 1048576.0))
	b.free()
	PntSkin.weak(false)
	var files := 0
	for k in DirAccess.get_directories_at(CAST):
		for f in DirAccess.get_files_at(CAST + k):
			files += FileAccess.open(CAST.path_join(k).path_join(f), FileAccess.READ).get_length() if not f.ends_with(".import") else 0
	check(files < 5 * 1048576, "the cast has %.1f MB of files" % (files / 1048576.0))


func _time() -> void:
	var g := Guard.new()
	root.add_child(g)
	var s := PntSkin.wear(g, CAST + "kesra")
	var best := INF
	for turn in 5:
		var k := slower()
		var from := Time.get_ticks_usec()
		for i in 40:
			g.now.merge({"clip": "run", "phase": "loop", "t": i / 40.0}, true)
			s.show_state(g.now)
		best = minf(best, (Time.get_ticks_usec() - from) / 40000.0 / k)
	check(best < STEP_MS, "one step of one painted person takes %.2f ms, %.1f is the most" % [best, STEP_MS])
	var load_from := Time.get_ticks_msec()
	PntFigure.forget()
	PntFigure.open(CAST + "kesra")
	print("opening a figure takes %d ms" % (Time.get_ticks_msec() - load_from))
	g.free()
