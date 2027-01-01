extends SceneTree
## Turns a painted figure (kit paint, which must be in the project) into a flat sheet for a sprite hero, with what a hand of matter must know of it: where elbow, wrist and fist are in
## every picture, and a second sheet that is white where the near arm is. The two neutral people of the demo were made so. Needs a screen.
##   godot --rendering-driver opengl3 -s res://kit/matter/tools/bake.gd -- figure=res://art/figures/plain out=res://art/plain tall=300
## Words: poses (a file of poses, kit/matter/demo/poses.txt), only=ready,wind>swing:0.5,strike (names; a>b:0.5 is half way from a to b), cell=1.30,1.16 (body heights), at=0.42 (where he stands in it), cols=5

const FINER: int = 2                       # drawn so many times larger and made smaller, so that its edges are soft
const ONLY: String = "ready,ready>ready_b:1.0,ready>wind:0.5,wind,wind>swing:0.6,swing>strike:0.6,strike,after,hold,toward"

var words: Dictionary = {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	_run.call_deferred()


func _run() -> void:
	if not ResourceLoader.exists("res://kit/paint/pnt_body.gd"):
		print("this needs the kit paint in the project")
		quit(1)
		return
	var pose: GDScript = load("res://kit/paint/pnt_pose.gd")
	var fig: Object = (load("res://kit/paint/pnt_figure.gd") as GDScript).call("open", words.get("figure", "res://art/figures/hero"))
	if not fig.call("is_whole"):
		print(fig.get("problems")[0])
		quit(1)
		return
	var tall := float(words.get("tall", "300"))
	var cell := Vector2(float(String(words.get("cell", "1.30,1.16")).get_slice(",", 0)), float(String(words.get("cell", "1.30,1.16")).get_slice(",", 1))) * tall
	cell = cell.round()
	var foot := Vector2(cell.x * float(words.get("at", "0.42")), cell.y - 0.06 * tall).round()
	var book := {}
	var told: Array[String] = []
	pose.call("read", FileAccess.get_file_as_string(words.get("poses", "res://kit/matter/demo/poses.txt")), told, book)
	for t in told:
		print("told: ", t)
	var names := String(words.get("only", ONLY)).split(",")
	var cols := int(words.get("cols", "5"))
	var size := Vector2i(Vector2(mini(cols, names.size()), ceili(names.size() / float(cols))) * cell)
	var sheet := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var mask := Image.create_empty(size.x / 2, size.y / 2, false, Image.FORMAT_L8)
	var view := SubViewport.new()
	view.transparent_bg = true
	view.size = Vector2i(cell) * FINER
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var body: Node2D = (load("res://kit/paint/pnt_body.gd") as GDScript).new()
	body.set("sharp", 1.0)
	body.set("blinks", false)
	body.call("dress", fig, tall * FINER)
	body.position = foot * FINER
	view.add_child(body)
	var arm := MeshInstance3D.new()
	var skeleton: Node = body.get("_skeleton")
	for m: Node in skeleton.get_children():
		if m is MeshInstance3D and (m as MeshInstance3D).mesh == fig.get("body"):
			arm.skin = (m as MeshInstance3D).skin
	arm.mesh = MtrArm.mesh_of(fig)
	arm.material_override = _mask_material()
	arm.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	skeleton.add_child(arm)
	arm.skeleton = NodePath("..")
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	var frames: Array = []
	for i in names.size():
		var a := names[i].get_slice(">", 0)
		var p: PackedFloat32Array = book[a].p
		var face: String = book[a].face
		if ">" in names[i]:
			var b := names[i].get_slice(">", 1).get_slice(":", 0)
			p = pose.call("mix", p, book[b].p, float(names[i].get_slice(":", 1)))
		body.call("show_pose", p, face if face != "" else "calm", 1.0)
		for k in 12:
			body.get("cloth").call("step", body.get("solve"), Vector2.ZERO, 1.0, Vector2.ZERO)
		body.call("redraw", 1.0)
		var at := Vector2i(Vector2(i % cols, i / cols) * cell)
		arm.visible = false
		await _seen(3)
		var seen := view.get_texture().get_image()
		seen.convert(Image.FORMAT_RGBA8)
		seen.resize(int(cell.x), int(cell.y), Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(seen, Rect2i(Vector2i.ZERO, Vector2i(cell)), at)
		arm.visible = true
		var kept := {}
		for m: Node in skeleton.get_children():
			if m is MeshInstance3D and m != arm:
				kept[m] = (m as MeshInstance3D).material_override
				(m as MeshInstance3D).material_override = black
		var paper: CanvasItem = body.get("paper")
		var was := paper.material
		paper.material = null
		await _seen(3)
		var white := view.get_texture().get_image()
		white.resize(int(cell.x / 2), int(cell.y / 2), Image.INTERPOLATE_BILINEAR)
		white.convert(Image.FORMAT_L8)
		mask.blit_rect(white, Rect2i(Vector2i.ZERO, white.get_size()), at / 2)
		paper.material = was
		for m: MeshInstance3D in kept:
			m.material_override = kept[m]
		var got: Dictionary = MtrArm.of_figure(body, "r", tall)
		var row := {"name": names[i]}
		for k: String in got:
			row[k] = [snappedf(got[k].x, 0.1), snappedf(got[k].y, 0.1)] if got[k] is Vector2 else (got[k] if got[k] is bool else snappedf(got[k], 0.001))
		frames.append(row)
	var out := String(words.get("out", "res://baked"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	sheet.save_webp(out + ".webp", true, 0.90)
	mask.save_webp(out + "_arm.webp", true, 0.90)
	FileAccess.open(out + ".json", FileAccess.WRITE).store_string(JSON.stringify({"cell": [cell.x, cell.y], "foot": [foot.x, foot.y], "cols": cols, "tall": tall, "frames": frames}) + "\n")
	print("BAKED %d pictures, %s px, %s.webp" % [names.size(), size, out])
	quit()


func _seen(n: int) -> void:
	for i in n:
		await process_frame
	await RenderingServer.frame_post_draw


func _mask_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;\nrender_mode unshaded;\nvarying float far;\nvarying float u;\nvoid vertex() { far = CUSTOM0.w; u = CUSTOM0.x; VERTEX += NORMAL * 0.006; }\nvoid fragment() { if (far > 0.5 || u < -0.35) { discard; } ALBEDO = vec3(1.0); }\n"
	return m

