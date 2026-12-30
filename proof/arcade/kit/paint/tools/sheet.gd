extends SceneTree
## A sheet to look at: painted figures side by side, large, with names.
##   godot --rendering-driver opengl3 -s res://kit/paint/tools/sheet.gd -- figure=res://art/kesra out=sheet.png          every pose it knows
##   ... figure=res://art/kesra,res://art/odo only=stand                      the cast in one row: every figure in every pose asked for
## Words: only=reed_1,ferry.hit (beginnings of names)   px=300 (how tall a hero of 240 is here)   cols=6   back=#54707a   mood=glad   yaw=30 (all turned)
##        floor=1 (a line for the floor)   name=0 (no names)   wait=50 (steps until the cloth hangs)   wide=1.9 high=1.55 at=0.42 foot=0.16 (the cell, in figures)
##        true=1 (each as tall as it is beside the others)   poses=res://...txt (more poses)
## Moth, nibbler and flitter have no poses, for them it is what they do: only=idle,walk_f,blow.startup:0.7,blow.active:0.5,hit_mid

const TALL: Dictionary = {"moth": 0.24, "nibbler": 0.56, "flitter": 0.44}       # beside a hero of 1

var words: Dictionary = {}
var view: SubViewport


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	_run.call_deferred()


## [folder, name of the pose, the pose or null, face]
func _cells() -> Array:
	var out := []
	var begin: Array = Array(String(words.get("only", "")).split(",", false))
	for folder: String in String(words.get("figure", "res://art/kesra")).split(",", false):
		var fig := PntFigure.open(folder)
		if not fig.is_whole():
			print("told: ", fig.problems[0])
			return []
		if fig.kind != "person":
			for n: String in (begin if not begin.is_empty() else ["idle", "walk_f", "blow.startup:0.7", "blow.active:0.5", "hit_mid"]):
				out.append([folder, "idle" if n == "stand" else n, null, ""])
			continue
		var m := PntMoves.new(fig)
		if words.has("poses"):
			PntPose.read(FileAccess.get_file_as_string(words.poses), m.problems, m.book)
		for t: String in m.problems:
			print("told: ", t)
		for n: String in m.book:
			if begin.is_empty() or begin.any(func(b: String) -> bool: return n == b or n.begins_with(b + ".") or b.ends_with("*") and n.begins_with(b.trim_suffix("*"))):
				out.append([folder, n, m.book[n].p, m.book[n].face])
	return out


func _run() -> void:
	var cells := _cells()
	if cells.is_empty():
		print("nothing to show")
		quit(1)
		return
	var px := float(words.get("px", "300"))
	var cols := mini(int(words.get("cols", "6")), cells.size())
	var cell := Vector2(px * float(words.get("wide", "1.9")), px * float(words.get("high", "1.55")))
	view = SubViewport.new()
	view.size = Vector2i(cell * Vector2(cols, ceili(cells.size() / float(cols))))
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	_box(Rect2(Vector2.ZERO, view.size), Color(words.get("back", "#5f7d80")))
	for i in cells.size():
		_one(cells[i], Vector2(i % cols, i / cols) * cell, cell, px)
	for k in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var out: String = words.get("out", "res://sheet.png")
	view.get_texture().get_image().save_png(out)
	print("sheet: %s, %d pictures" % [out, cells.size()])
	quit()


func _box(r: Rect2, c: Color) -> void:
	var b := ColorRect.new()
	b.color = c
	b.position = r.position
	b.size = r.size
	view.add_child(b)


func _one(what: Array, corner: Vector2, cell: Vector2, px: float) -> void:
	var fig := PntFigure.open(what[0])
	var b := PntBody.new()
	b.blinks = false
	b.position = corner + Vector2(float(words.get("at", "0.42")) * cell.x, cell.y - px * float(words.get("foot", "0.16")))
	if words.has("floor"):
		_box(Rect2(corner.x, b.position.y, cell.x, 2), Color(0, 0, 0, 0.25))
	view.add_child(b)
	var tall := px
	if words.has("true"):
		tall *= fig.tall if fig.kind == "person" else float(TALL.get(fig.kind, 1.0))
		if fig.kind in ["moth", "flitter"]:
			b.position.y -= px * 0.55
	b.dress(fig, tall)
	var p: PackedFloat32Array = what[2].duplicate() if what[2] != null else PntPose.rest()
	if words.has("yaw") and what[2] != null:
		p[PntPose.ROUND] = float(words.yaw)
	if what[2] == null:
		var beast := PntBeast.new(fig, b.solve)
		var clip: String = what[1]
		var state := {"clip": clip.get_slice(".", 0), "phase": clip.get_slice(":", 0).get_slice(".", 1) if "." in clip else "loop", "t": 0.0}
		for k in 40:
			state.t = minf(k / 30.0, float(clip.get_slice(":", 1)) if ":" in clip else 0.5)
			beast.step(state, {"facing": 1.0}, true)
	var face: String = words.get("mood", what[3])
	b.show_pose(p, face, 1.0)
	for k in int(words.get("wait", "50")):
		b.live(b.position, Vector2(-0.0006, 0))
	b.show_pose(p, face, 1.0)
	if words.get("name", "1") == "1":
		var l := Label.new()
		l.text = "%s  %s" % [fig.name, what[1]]
		l.position = corner + Vector2(8, 4)
		l.add_theme_font_size_override("font_size", int(px * 0.06))
		view.add_child(l)
