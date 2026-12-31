extends TestKit
## Signs and sketches become plans: rooms, doors, what is wrong with them, and a drawing that wobbles.


func run() -> void:
	for file in ["cottage", "farm"]:
		var plan := HomPlan.read(FileAccess.get_file_as_string("res://kit/home/plans/%s.txt" % file))
		check(plan.problems().is_empty(), "%s: a house without a fault %s" % [file, plan.problems()])
		check(plan.rooms() == {"cottage": 2, "farm": 3}[file], "%s: %d rooms" % [file, plan.rooms()])
		check(HomPlan.read(plan.text()).rows == plan.rows, "%s: written and read again it is the same" % file)
		var covered := {}
		for r in plan.wings():
			for p in plan.inside():
				if r.has_point(p):
					covered[p] = true
		check(covered.size() == plan.inside().size(), "%s: the roof covers every room" % file)
	_faults()
	_sketch()
	_drawings()


func _says(rows: String, word: String, what: String) -> void:
	var said := " / ".join(HomPlan.read(rows).problems())
	check(word in said, "%s: %s" % [what, said])


func _faults() -> void:
	_says("#####\n#   \n##D##", "gap", "a house with an open side")
	_says("#####\n#   #\n#####", "no door", "a room without a door")
	_says("#######\n#  #  #\n#D#####", "no door", "one of two rooms without a door")
	_says("cell 0.5\n#####\n#   #\n##D##", "wide", "a door for cats")
	_says("roof straw\n#####\n#   #\n##D##", "straw", "a roof that is not known")
	_says("#####\n# ? #\n##D##", "?", "a sign that means nothing")
	_says("D####\n#   #\n##D##", "corner", "a door in a corner")


## A drawing made here: lines of a shaky hand, a shadow over the paper, dirt, letters.
func _sketch() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 4
	var img := Image.create(700, 520, false, Image.FORMAT_RGB8)
	for x in 700:
		for y in 520:
			var paper := 0.95 - 0.35 * x / 700.0 + rnd.randf_range(-0.02, 0.02)
			img.set_pixel(x, y, Color(paper, paper * 0.98, paper * 0.92))
	var line := func(a: Vector2, b: Vector2, c: Color) -> void:
		var wave := rnd.randf() * 6.0
		for i in int(a.distance_to(b)):
			var at := a.lerp(b, i / a.distance_to(b)) + Vector2(sin(i * 0.03 + wave), cos(i * 0.025 + wave)) * 3.0
			for dx in range(-3, 4):
				for dy in range(-3, 4):
					img.set_pixelv(Vector2i(at) + Vector2i(dx, dy), c)
	var ink := Color(0.16, 0.15, 0.2)
	var px := func(x: float, z: float) -> Vector2: return Vector2(60 + x * 58, 50 + z * 58 + x * 1.2)       # 58 px a metre, and it leans
	for w: Array in [[0, 0, 4, 0], [5, 0, 10, 0], [0, 0, 0, 7], [10, 0, 10, 7], [0, 7, 2, 7], [3, 7, 10, 7], [6, 0, 6, 3], [6, 4.2, 6, 7]]:
		line.call(px.call(w[0], w[1]), px.call(w[2], w[3]), ink)
	line.call(px.call(4, 0), px.call(5, 0), Color(0.2, 0.35, 0.85))        # a window
	line.call(px.call(2, 7), px.call(3, 7), Color(0.85, 0.2, 0.15))        # a door
	for i in 6:                                                             # dirt and letters
		line.call(Vector2(200 + i * 9, 250), Vector2(204 + i * 9, 262), ink)
	var sketch := HomSketch.new()
	var said := sketch.read(img, 10.0)
	print(said)
	var plan := HomPlan.read(said)
	check(plan.problems().is_empty(), "the sketch is a house %s" % [plan.problems()])
	check(plan.rooms() == 2, "with 2 rooms (%d)" % plan.rooms())
	near((plan.size.x - 1) * plan.cell, 10.0, 0.01, "as wide as said")
	near((plan.size.y - 1) * plan.cell, 7.0, 0.5, "and as deep as drawn")
	check("W" in plan.rows[0], "the window is in the upper wall")
	check("D" in plan.rows[-1], "the red door in the lower one")
	check(plan.doors().any(func(p: Vector2i) -> bool: return plan.along(p) == Vector2i(0, 1)), "the gap between the rooms is a door: %s" % [sketch.told])
	var nothing := Image.create(100, 100, false, Image.FORMAT_RGB8)
	nothing.fill(Color.WHITE)
	check(HomSketch.new().read(nothing, 10.0) == "", "white paper is no house")
	check(HomSketch.new().read(Image.create(1, 4000, false, Image.FORMAT_RGB8), 10.0) == "", "nor is a picture one dot wide")
	for slip: String in ["thick 1e9", "cell 1000000", "high 300", "thick nan", "cell inf"]:
		var plain := HomPlan.new()
		var slipped := HomPlan.read(slip + "\n#W###\n#   #\n##D##")
		check(slipped.told.size() == 1 and [slipped.cell, slipped.high, slipped.thick] == [plain.cell, plain.high, plain.thick], "%s is told and not built" % slip)


## Three more ways to draw: an architect's (thick walls, thin windows, a door as a gap with its arc, words, numbers), a pencil on paper that lies askew,
## and a picture of 25 x 19 px.
func _drawings() -> void:
	for one: Array in [["architect", 9.0, 3, 3], ["pencil", 8.0, 2, 2], ["pixels", 10.0, 2, 2]]:
		var sketch := HomSketch.new()
		var plan := HomPlan.read(sketch.read(Image.load_from_file("res://kit/home/tests/drawings/%s.png" % one[0]), one[1]))
		check(plan.problems().is_empty(), "%s: a house without a fault %s" % [one[0], plan.problems()])
		check(plan.rooms() == one[2], "%s: %d rooms (%d)" % [one[0], one[2], plan.rooms()])
		var doors := plan.pieces().filter(func(p: Dictionary) -> bool: return p.kind == "D").size()
		check(doors == one[3], "%s: %d doors (%d)" % [one[0], one[3], doors])
		check("".join(plan.rows).contains("W"), "%s: it has windows" % one[0])
