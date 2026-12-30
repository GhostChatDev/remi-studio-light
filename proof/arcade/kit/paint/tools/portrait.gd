extends SceneTree
## The same head large, once for each mood: portraits for the talk box of kit tale, or for a menu.
##   godot --rendering-driver opengl3 -s res://kit/paint/tools/portrait.gd -- figure=res://art/kesra
##   writes res://art/kesra/faces/calm.webp, glad, sad, angry, worried, surprised and prints the words for people.json
## Words: out=folder   px=384   moods=calm,glad   yaw=-34 (0: straight at us, -90: from the side)   back=#24303a (else see-through)   sheet=faces.png (all in one picture)
##        drawn=1.0 (how much eyes, brows and mouth are drawn over the paint, 0 to 1)

const MOODS: String = "calm,glad,sad,angry,worried,surprised"
const PART: float = 0.32                   # of a body height, that is seen

var words: Dictionary = {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	_run.call_deferred()


func _run() -> void:
	var folder: String = words.get("figure", "res://art/kesra")
	var fig := PntFigure.open(folder)
	if not fig.is_whole() or fig.kind != "person":
		print("told: ", "only people have faces" if fig.is_whole() else fig.problems[0])
		quit(1)
		return
	var px := int(words.get("px", "384"))
	var out: String = words.get("out", folder.path_join("faces"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var moods: PackedStringArray = String(words.get("moods", MOODS)).split(",", false)
	var views: Array[SubViewport] = []
	for m in moods:
		views.append(_one(fig, m, px))
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var faces := {}
	var all := Image.create(px * mini(3, moods.size()), px * ceili(moods.size() / 3.0), false, Image.FORMAT_RGBA8)
	for i in moods.size():
		var img := views[i].get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		var file := out.path_join(moods[i] + ".webp")
		img.save_webp(file, true, 0.86)
		faces[moods[i]] = file
		all.blit_rect(img, Rect2i(0, 0, px, px), Vector2i(i % 3, i / 3) * px)
	if moods.size() >= MOODS.count(",") + 1:         # only a whole set counts as new
		var note := FileAccess.open(out.path_join(PntCheck.NOTE), FileAccess.WRITE)
		note.store_string(PntCheck.made_of(folder))
		note.close()
	if words.has("sheet"):
		all.save_png(words.sheet)
	print("\"faces\": ", JSON.stringify(faces))
	quit()


func _one(fig: PntFigure, mood: String, px: int) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(px, px)
	view.transparent_bg = not words.has("back")
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	if words.has("back"):
		var b := ColorRect.new()
		b.color = Color(words.back)
		b.size = view.size
		view.add_child(b)
	var body := PntBody.new()
	var top := float(fig.marks.get("crown", 1.0))
	var part := float(words.get("part", str(PART)))
	body.cut = Rect2(-part * 0.62, -(top + 0.05), part * 1.24, part + 0.12)
	body.blinks = false
	body.drawn = float(words.get("drawn", "1.0"))
	view.add_child(body)
	var tall := px / part
	body.position = Vector2(px * 0.5, (top + 0.035) * tall)
	body.dress(fig, tall)
	var p := PntMoves.new(fig).get_pose("stand")
	var turned := float(words.get("yaw", "-34"))
	var set_to := {"yaw": 90.0 + turned - 14.0, "look": 90.0 + turned, "nod": {"sad": -9.0, "angry": -4.0, "surprised": 5.0, "glad": 4.0, "hurt": 13.0, "effort": 7.0}.get(mood, 0.0), "tilt": {"sad": -5.0, "worried": 4.0, "glad": -4.0, "hurt": 11.0}.get(mood, 0.0), "lean": 0.0, "bend": 0.0, "twist": 0.0, "bow": 0.0}
	for w: String in set_to:
		p[PntPose.at[w]] = set_to[w]
	body.gaze = {"sad": Vector2(0.0, -0.5), "worried": Vector2(0.5, 0.2)}.get(mood, Vector2.ZERO)
	body.show_pose(p, mood, 1.0)
	for i in 60:
		body.live(body.position, Vector2(-0.0004, 0))
	body.show_pose(p, mood, 1.0)
	return view
