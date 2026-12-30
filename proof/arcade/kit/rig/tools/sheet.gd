extends SceneTree
## Contact sheets, to look at every clip and every look. Needs a screen:
##   xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy -s kit/rig/tools/sheet.gd -- <folder> [clips|looks|heads] [clip names or look id=...]
## clips: one row per clip and side; columns run through the phases. The bright column is the first active step.
## Every sheet is drawn at its own size, whatever the window is.

const ROW_CLIPS: int = 4

var folder: String = "user://"
var paper: SubViewport
var look: String = "ren_hale"
var world: Node3D
var cam: Camera3D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var what: String = "clips"
	var wanted: Array[String] = []
	for i in args.size():
		if i == 0:
			folder = args[0]
		elif args[i].begins_with("look="):
			look = args[i].substr(5)
		elif args[i] in ["clips", "looks", "heads", "shapes"]:
			what = args[i]
		else:
			wanted.append(args[i])
	_stage()
	if what == "clips":
		var ids: Array[String] = wanted if not wanted.is_empty() else RigClips.names()
		for i in range(0, ids.size(), ROW_CLIPS):
			await _clips(ids.slice(i, i + ROW_CLIPS), "%s/clips_%02d.png" % [folder, i / ROW_CLIPS])
	else:
		await _looks(what, wanted)
	quit(0)


func _stage() -> void:
	paper = SubViewport.new()
	paper.size = Vector2i(1900, 1900)
	paper.own_world_3d = true
	paper.msaa_3d = Viewport.MSAA_4X
	paper.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(paper)
	world = Node3D.new()
	paper.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.36, 0.40, 0.47)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.60, 0.75)
	env.environment.ambient_light_energy = 0.45
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 34, 0)
	sun.light_energy = 1.35
	world.add_child(sun)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(cam)
	cam.far = 60
	cam.current = true


func _shot(path: String) -> void:
	(await _picture()).save_png(path)
	print("saved ", path)


func _picture() -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	return paper.get_texture().get_image()


func _label(text: String, at: Vector3, size: float = 0.0016) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.pixel_size = size
	l.font_size = 64
	l.no_depth_test = true
	l.outline_size = 12
	world.add_child(l)
	l.position = at
	return l


## Every row: a clip from the side (as in a fight, facing right) and below it from the front corner.
func _clips(ids: Array, path: String) -> void:
	var made: Array[Node] = []
	var step_x: float = 2.05
	var step_y: float = 2.35
	var cols: int = 9
	cam.size = step_y * ids.size() * 2.0
	cam.position = Vector3(step_x * (cols - 1) / 2.0, -step_y * (ids.size() * 2 - 1) / 2.0 + 1.05, 20)
	for r in ids.size():
		var id: String = ids[r]
		var k: String = RigClips.kind(id)
		for c in cols:
			var phase: String = k
			var t: float = float(c) / (cols - 1)
			if k == "move":
				var table: Array = [["startup", 0.0], ["startup", 0.4], ["startup", 0.7], ["startup", 0.85], ["active", 0.0], ["active", 0.5], ["active", 1.0], ["recovery", 0.5], ["recovery", 0.75]]
				phase = table[c][0]
				t = table[c][1]
			for view in 2:
				var b: RigBody3 = RigBody3.build(RigLooks.ALL[look])
				world.add_child(b)
				made.append(b)
				var y: float = -step_y * (r * 2 + view)
				b.position = Vector3(c * step_x, y, 0)
				b.rotation_degrees.y = -90.0 if view == 0 else 150.0
				if id.begins_with("sword"):
					b.hold("sword")
				elif id.contains("aim") or id.begins_with("shoot"):
					b.hold("blaster")
				b.snap(id, phase, t)
				var line := MeshInstance3D.new()
				var q := BoxMesh.new()
				q.size = Vector3(1.9, 0.02, 0.02) if view == 0 else Vector3(1.9, 0.02, 1.9)
				line.mesh = q
				var m := StandardMaterial3D.new()
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.albedo_color = Color(0.9, 0.75, 0.3) if phase == "active" and t == 0.0 else Color(0.25, 0.28, 0.33)
				line.mesh.material = m
				world.add_child(line)
				line.position = Vector3(c * step_x, y - 0.012, 0)
				made.append(line)
				if view == 0:
					made.append(_label("%s %s %.2f" % [id, phase if k == "move" else "", t], Vector3(c * step_x, y + 2.12, 3), 0.0022))
	await _shot(path)
	for n: Node in made:
		n.queue_free()


## Everybody in rows, so that all fit: "looks" in the stance from the front and at rest from behind, "shapes" in black.
func _looks(what: String, wanted: Array[String]) -> void:
	var ids: Array[String] = wanted if not wanted.is_empty() else RigLooks.names()
	if what == "heads":
		await _heads(ids)
		return
	var views: int = 2 if what == "looks" else 1
	var in_row: int = mini(ids.size(), 5)
	var lines: int = ceili(float(ids.size()) / in_row) * views
	var step := Vector2(1.45, 2.45)
	for i in ids.size():
		for view in views:
			var b: RigBody3 = RigBody3.build(RigLooks.ALL[ids[i]])
			world.add_child(b)
			b.position = Vector3(i % in_row * step.x, -(i / in_row * views + view) * step.y, 0)
			b.rotation_degrees.y = [150.0, -35.0][view]
			b.snap("guard_idle" if view == 0 and what == "looks" else "idle", "loop", 0.0)
			if what == "shapes":
				b.material.set_shader_parameter("tint", Color.BLACK)
				b.material.set_shader_parameter("rim", 0.0)
				b.material.set_shader_parameter("shine", 0.0)
			if view == 0:
				_label(ids[i], b.position + Vector3(0, 2.22, 3), 0.0016)
	paper.size = Vector2i(in_row * 380, int(lines * 380 * step.y / step.x))
	cam.size = lines * step.y
	cam.position = Vector3((in_row - 1) * step.x / 2.0, 1.12 - (lines - 1) * step.y / 2.0, 20)
	await _shot("%s/%s.png" % [folder, what])


## Faces from three sides, two people in a row. One picture for each, put together, so that no body covers the next head.
func _heads(ids: Array[String]) -> void:
	paper.size = Vector2i(900, 380)
	var all := Image.create_empty(900 * mini(ids.size(), 2), 380 * ceili(ids.size() / 2.0), false, Image.FORMAT_RGBA8)
	cam.size = 0.50
	cam.position = Vector3(0.40, 0, 20)
	for i in ids.size():
		var made: Array[Node] = [_label(ids[i], Vector3(0.40, 0.23, 5), 0.0004)]
		for view in 3:
			var b: RigBody3 = RigBody3.build(RigLooks.ALL[ids[i]])
			world.add_child(b)
			b.snap("idle", "loop", 0.0)
			b.position = Vector3(view * 0.40, -b.joint("head").y, -2.0 * view)
			b.rotation_degrees.y = [180.0, 135.0, 90.0][view]
			made.append(b)
		var one: Image = await _picture()
		one.convert(Image.FORMAT_RGBA8)
		all.blit_rect(one, Rect2i(0, 0, 900, 380), Vector2i(i % 2 * 900, i / 2 * 380))
		for n: Node in made:
			n.free()
	all.save_png("%s/heads.png" % folder)
	print("saved %s/heads.png" % folder)
