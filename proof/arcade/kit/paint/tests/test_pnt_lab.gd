extends TestKit
## The bench for own movements: what is pulled moves, what is saved can be read again, remarks stay.

const CAST: String = "res://kit/paint/cast/"
const HERE: String = "user://pnt_lab_kesra"


func run() -> void:
	_pen()
	_lab()
	_helps()


func _pen() -> void:
	var text := "// mine\npose ferry.hit\nlike ferry.hit\nlean 40      // far over\n\n// the end\npose ferry.end\nlean 10\n"
	var out := PntPen.change(text, "ferry.hit", {"lean": [48.5], "face": "shout", "hand_r": [0.2, -0.1, 0.125]})
	check("lean 48.5      // far over" in out and "// mine" in out and "// the end\npose ferry.end\nlean 10" in out, "one number is another, remarks and the next pose stay")
	check(out.find("hand_r 0.2 -0.1 0.125") > 0 and out.find("hand_r") < out.find("// the end"), "a new word stands in its own pose")
	var again := PntPen.change(out, "ferry.hit", {"lean": [48.5]})
	check(again == out, "the same again changes nothing")
	var other := PntPen.change("", "stand", {"nod": [-4.0]})
	check(other == "pose stand\nlike stand\nnod -4\n", "a pose of the kit gets a block of its own")


func _lab() -> void:
	DirAccess.make_dir_recursive_absolute(HERE)
	for f: String in ["figure.json", "paint.webp"]:
		DirAccess.copy_absolute(CAST + "kesra/" + f, HERE.path_join(f))
	var own := FileAccess.open(HERE.path_join("poses.txt"), FileAccess.WRITE)
	own.store_string("// my own\n")
	own.close()
	var lab: Control = (load("res://kit/paint/tools/pose_lab.tscn") as PackedScene).instantiate()
	lab.set("words", {})
	root.add_child(lab)
	lab.size = Vector2(1200, 700)
	check(lab.open(HERE, "ferry"), "the bench opens a figure from any folder")
	check(lab.keys == ["ferry.wind", "ferry.mid", "ferry.hit", "ferry.end"], "the poses of a blow in their order")
	check(lab.keys[lab.key()] == "ferry.hit" and lab._ghosts[0].visible and lab._ghosts[1].visible, "it stands at the contact, the one before and the one after are seen")
	check(lab.pose_at(lab.at[0]) == lab.moves.get_pose("ferry.wind"), "at its moment each pose is itself")
	var foot: Vector2 = lab.point("far foot")
	lab._remember("ferry.hit")
	lab.pull("far foot", Vector2(0.10, 0.05))
	var moved: Vector2 = (lab.point("far foot") - foot) / lab.tall
	check(absf(moved.x - 0.10) < 0.03 and absf(moved.y + 0.05) < 0.03, "a foot goes where it is pulled: %.2f, %.2f" % [moved.x, -moved.y])
	lab.take_back()
	check(lab.point("far foot").distance_to(foot) < 1.0 and lab.changed.is_empty(), "taken back")
	var tip: Vector2 = lab.point("weapon")
	lab.pull("weapon", Vector2(0.0, 0.15))
	check(lab.point("weapon").y < tip.y - 20.0, "the oar follows the hand that pulls at its end")
	lab.change("lean", 0, 41.0)
	lab.change_face("glad")
	check(lab.save() == "" and lab.changed.is_empty(), "saved")
	var said := FileAccess.get_file_as_string(HERE.path_join("poses.txt"))
	check("// my own" in said and "lean 41" in said and "face glad" in said, "it stands in poses.txt")
	PntMoves.forget()
	var m := PntMoves.new(PntFigure.open(HERE))
	check(m.problems.is_empty() and is_equal_approx(m.get_pose("ferry.hit")[PntPose.LEAN], 41.0) and m.book["ferry.hit"].face == "glad", "and is read again as it was made")
	lab.open(HERE, "win")
	lab.change("lean", 0, 3.0)
	lab.save()
	PntMoves.forget()
	m = PntMoves.new(PntFigure.open(HERE))
	var pose: String = lab.keys[lab.key()]
	check(m.book[pose].steps == PntMoves.new(PntFigure.open(CAST + "kesra")).book[pose].steps, "an act keeps how long it goes")
	lab.play(1.0)
	for i in 30:
		lab._physics_process(1.0 / 60.0)
	check(lab.step_ > 20.0 or lab._line.max_value < 30.0, "it plays")
	lab.free()
	PntMoves.forget()
	for f in DirAccess.get_files_at(HERE):
		DirAccess.remove_absolute(HERE.path_join(f))
	DirAccess.remove_absolute(HERE)


## What a beginner needs: it says how, names its points, stops where a leg stops, and asks before work is lost.
func _helps() -> void:
	var lab: Control = (load("res://kit/paint/tools/pose_lab.tscn") as PackedScene).instantiate()
	lab.set("words", {})
	root.add_child(lab)
	lab.size = Vector2(1200, 700)
	lab.open(CAST + "kesra", "ferry")
	check(lab._names.get_child(0).text == "gathering" and lab._names.get_child(2).text == "contact", "plain words on the buttons of the poses")
	check(lab._undo.disabled and lab._keep.disabled and not lab.asks(), "nothing changed: Save and Take back are gray, closing asks nothing")
	check(lab.near_to(lab.point("head") + Vector2(4, 0)) == "head" and lab.near_to(Vector2(3, 3)) == "", "the point under the mouse has a name")
	var pose: String = lab.keys[lab.key()]
	lab._remember(pose)
	for i in 60:
		lab.pull("far foot", Vector2(0.02, 0.0))
	var number: float = lab.moves.get_pose(pose)[PntPose.FOOT_L]
	var off: float = number - lab._now.solve.place("foot_l").x
	check(off < 0.14 and "not longer" in lab.told, "a leg pulled too far: the number stops with it (%.2f off) and says so" % off)
	check(not lab._undo.disabled and not lab._keep.disabled and lab.asks(), "changed: both work, and closing asks")
	lab.take_back()
	var head: Vector2 = lab.point("head")
	lab.pull("head", Vector2(0.05, -0.02))
	var went: Vector2 = (lab.point("head") - head) / lab.tall
	check(went.x > 0.030 and went.distance_to(Vector2(0.05, 0.02)) < 0.03, "the head goes where it is pulled: %.3f %.3f" % [went.x, -went.y])
	lab.free()
	PntMoves.forget()
