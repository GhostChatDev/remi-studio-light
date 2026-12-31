extends SceneTree
## Turns a 3D file (.glb, .gltf), a body with bones and moves or a still thing, into flat pictures for a 2D game. Needs a screen (xvfb-run is enough).
## sprites.mjs beside it runs this in a small project of its own that holds kit/sprite:   godot --rendering-driver opengl3 -s tools/pictures/sprites.gd -- <job.json>
## The job: {"file", "out" (whole path, no ending), "res" (the same place as the game says it), "preview", "look", "view", "height", "frames", "moves", "turn", "bright", "line"}
## Written: out.png, out.json (for SprSheet of kit/sprite) and out.tres (SpriteFrames, for an AnimatedSprite2D: needs no kit).

const VIEWS: Dictionary = {                        # name -> [turn, look down], degrees; turn 0: he looks right, 90: at us. What looks left is the mirror of right.
	"side": {"": [18.0, 5.0]},
	"front": {"": [90.0, 5.0]},
	"above": {"down": [90.0, 45.0], "right": [0.0, 45.0], "up": [-90.0, 45.0]},
	"eight": {"down": [90.0, 45.0], "down_right": [45.0, 45.0], "right": [0.0, 45.0], "up_right": [-45.0, 45.0], "up": [-90.0, 45.0]},
	"iso": {"down_right": [45.0, 30.0], "up_right": [-45.0, 30.0]},
}
const LOOPS: Array[String] = ["idle", "breath", "breathe", "stand", "walk", "run", "fly", "swim", "crawl", "climb", "sneak", "loop", "talk", "dance", "cheer", "live",
	"wind", "sway", "swing", "float", "hover", "burn", "walking", "running", "flying", "swimming", "talking", "dancing"]
const ONCE: Array[String] = ["up", "stop", "start", "begin", "end", "kick", "attack", "strike", "hit", "punch", "shoot", "land", "jump", "to"]     # with one of these in its name it does not go round
const TALL_M: float = 1.8                          # the body is made this high (a still thing: its longest side); SprBake counts in it
const STILL: String = "still"                      # the one move of a thing that has none
const MOST_PX: int = 4096                          # a side of a picture that every phone can still show
const PREVIEW_ROWS: int = 12
const MOST_WORK: float = 30.0e6                    # pictures times height times height: about 5 minutes on a slow machine
const DARK: float = 0.2                            # mean light of all pictures below which the answer says so
const PREVIEW_BACK := Color("5d7281")
const TOON := "shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D skin : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float shade = 0.7;      // 1.0: flat, the plain colours
uniform float bright = 1.0;
uniform bool holes = false;
void fragment() {
	vec4 c = texture(skin, UV) * tint;
	if (holes && c.a < 0.5) discard;
	c.rgb = pow(c.rgb * COLOR.rgb, vec3(1.0 / bright));      // COLOR: some bodies hold their colours in their points
	float lit = smoothstep(-0.03, 0.05, dot(normalize(NORMAL), normalize(vec3(-0.35, 0.7, 0.55))));
	vec3 dark = c.rgb * mix(vec3(shade * 0.86, shade * 0.9, shade * 1.12), vec3(1.0), 0.12);
	ALBEDO = shade >= 1.0 ? c.rgb : mix(dark, c.rgb, lit);
}"
const LINE := "shader_type spatial;
render_mode unshaded, cull_front, skip_vertex_transform;
uniform float wide = 0.012;
void vertex() {
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + normalize(MODELVIEW_NORMAL_MATRIX * NORMAL) * wide;
	VERTEX.z -= wide * 10.0;      // behind the skin: else it comes through where that is bumpy
}
void fragment() { ALBEDO = vec3(0.012, 0.01, 0.02); }"


## The 3D file as SprBake wants a body: pose(clip, phase, t).
class Figure extends Node3D:
	var player: AnimationPlayer                    # null: a thing that stands still

	func pose(clip: String, _phase: String, t: float) -> void:
		if player == null:
			return
		if player.current_animation != clip:
			player.play(clip)
		player.seek(t * player.get_animation(clip).length, true)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var wrong: String = await _make(JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])))
	if wrong != "":
		print("WRONG ", wrong)
	quit(0 if wrong == "" else 1)


func _make(job: Dictionary) -> String:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	if document.append_from_file(job.file, state) != OK:
		return "this 3D file can not be read"
	var body := Figure.new()
	var scene := document.generate_scene(state)
	body.add_child(scene)
	var players := scene.find_children("*", "AnimationPlayer", true, false)
	var all: Array = []
	if not players.is_empty():
		body.player = players[0]
		body.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		all = Array(body.player.get_animation_list()).filter(func(m: String) -> bool: return m != "RESET" and body.player.get_animation(m).length > 0.0)
	var still := all.is_empty()
	if still:
		body.player = null
		all = [STILL]
	var moves: Array = job.moves if not job.moves.is_empty() else all
	for move: String in moves:
		if not move in all:
			return "there is no move \"%s\" in it. There is: %s" % [move, ", ".join(all)]
	# He is turned to look along -Z, set on the ground and made TALL_M high, as he stands in his first move.
	root.add_child(body)
	body.pose("idle" if "idle" in all else moves[0], "loop", 0.0)
	await process_frame
	await process_frame
	var box := _box(scene)
	root.remove_child(body)
	var tall := maxf(box.size.y, maxf(box.size.x, box.size.z)) if still else box.size.y
	if tall < 0.0001:
		return "nothing can be seen in this 3D file"
	var size := TALL_M / tall
	var middle := box.get_center()
	scene.transform = Transform3D(Basis(Vector3.UP, PI + deg_to_rad(job.turn)).scaled(Vector3.ONE * size), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(-middle.x, -box.position.y, -middle.z)) * scene.transform
	var clips := {}
	var speeds := {}
	var names := {}                                    # the name of a clip -> its move
	for move: String in moves:
		for view: String in VIEWS[job.view]:
			var clip: String = move if view == "" else move + "_" + view
			if names.has(clip) and names[clip] != move:
				return "the moves \"%s\" and \"%s\" would both be called \"%s\" in this view. Make them in two calls with different names" % [names[clip], move, clip]
			names[clip] = move
	for move: String in moves:
		if still:
			clips[move] = {"loop": 1}
			speeds[move] = 1.0
			continue
		var n: int = job.frames
		var loops := body.player.get_animation(move).loop_mode != Animation.LOOP_NONE or _goes_round(move)
		clips[move] = {"loop": n} if loops else {"active": range(n).map(func(i: int) -> float: return float(i) / maxi(n - 1, 1))}
		speeds[move] = clampf(n / body.player.get_animation(move).length, 1.0, 60.0)
	var many: int = (1 if still else moves.size() * int(job.frames)) * VIEWS[job.view].size()
	if many * float(job.height) * job.height > MOST_WORK:
		return "that is too much at once: %d pictures of %d px. Take fewer moves (moves=), fewer frames or a smaller height, or make them in several calls with different names" % [many, job.height]
	var painted: bool = job.look == "painted"
	var j := SprBake.DEFAULTS.merged({"clips": clips, "height_px": int(job.height), "body_m": TALL_M, "views": VIEWS[job.view], "width": 1024,
		"steps": 4 if job.height >= 80 else 3, "speck": 20 if job.height >= 80 else SprInk.SPECK, "colours": 24 if job.height >= 80 else 16}, true)
	_dress(scene, painted, job.bright / 100.0, size, TALL_M / float(job.height) * job.line)
	var raws := await SprBake.shoot(self, body, body.pose, j)
	if raws.any(func(r: SprInk.Raw) -> bool: return r.size == Vector2i.ONE):
		return "in some pictures nobody can be seen"
	var plan := null if painted else SprInk.plan(raws, PackedColorArray(), j.colours, j.steps, j.cast, j.speck)
	var made := _paint(raws, j) if painted else SprBake.finish(raws, plan, j)
	var image: Image = made.image
	for width: int in [2048, MOST_PX]:                 # higher than a phone can show: the same pictures side by side in a wider one
		if not painted and image.get_height() > MOST_PX:
			j.width = width
			made = SprBake.finish(raws, plan, j)
			image = made.image
	if maxi(image.get_width(), image.get_height()) > MOST_PX:
		return "the sheet would be %d x %d px, more than a phone can show (%d). Take fewer moves or frames, or a smaller height" % [image.get_width(), image.get_height(), MOST_PX]
	if SprBake.save(made, job.out) != OK:
		return "%s can not be written" % job.out
	var feet := _frames(made.json.clips, names, speeds, job)
	var rows := _rows(made.json.clips, moves, VIEWS[job.view].keys())
	_preview(image, made.json.clips, rows).save_png(job.preview)
	print("SPRITES ", JSON.stringify({"pictures": raws.size(), "width": image.get_width(), "height": image.get_height(), "moves": made.json.clips.keys(), "shown": rows, "dark": _light(image) < DARK, "still": still, "feet": feet}))
	return ""


## Whole words of its name: "stand_up", "flying_kick" and "Run_Stop" are done once.
static func _goes_round(move: String) -> bool:
	var words := RegEx.create_from_string("[A-Z]?[a-z]+|[A-Z]+").search_all(move).map(func(m: RegExMatch) -> String: return m.get_string().to_lower())
	return words.any(func(w: String) -> bool: return w in LOOPS) and not words.any(func(w: String) -> bool: return w in ONCE)


## What the preview shows: one move from every side first, then the other moves, and never more than fit.
func _rows(clips: Dictionary, moves: Array, views: Array) -> Array:
	var first: String = "walk" if "walk" in moves else ("run" if "run" in moves else moves[0])
	var rows: Array = views.map(func(v: String) -> String: return first if v == "" else first + "_" + v)
	for clip: String in clips:
		if not clip in rows and rows.size() < PREVIEW_ROWS:
			rows.append(clip)
	return rows


## How light what is drawn is, 0 to 1.
func _light(image: Image) -> float:
	var sum := 0.0
	var n := 0
	for y in range(0, image.get_height(), 3):
		for x in range(0, image.get_width(), 3):
			var c := image.get_pixel(x, y)
			if c.a > 0.5:
				sum += c.get_luminance()
				n += 1
	return sum / maxi(n, 1)


## Everything that is drawn, as the bones hold it now.
func _box(scene: Node) -> AABB:
	var box := AABB()
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var skinned := m.skin != null and m.get_node_or_null(m.skeleton) is Skeleton3D
		var one := m.global_transform * (m.bake_mesh_from_current_skeleton_pose().get_aabb() if skinned else m.mesh.get_aabb())
		box = one if box.size == Vector3.ZERO else box.merge(one)
	return box


## The file's own colours without a lamp in them. Painted: in two tones, with a line around him about as thick as one and a half dots.
func _dress(scene: Node, painted: bool, bright: float, size: float, dot_m: float) -> void:
	var toon := Shader.new()
	toon.code = TOON
	var line := Shader.new()
	line.code = LINE
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var around := ShaderMaterial.new()
		around.shader = line
		around.set_shader_parameter("wide", dot_m * 1.5)
		for i in m.mesh.get_surface_count():
			var was := m.get_active_material(i) as BaseMaterial3D
			var now := ShaderMaterial.new()
			now.shader = toon
			now.set_shader_parameter("shade", 0.7 if painted else 1.0)
			now.set_shader_parameter("bright", bright)
			if was != null:
				now.set_shader_parameter("tint", was.albedo_color)
				now.set_shader_parameter("holes", was.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)
				if was.albedo_texture != null:
					now.set_shader_parameter("skin", was.albedo_texture)
			if painted and dot_m > 0.0:
				now.next_pass = around
			m.set_surface_override_material(i, now)


## Painted pictures are made small softly, with clean edges, and keep every colour.
func _paint(raws: Array[SprInk.Raw], j: Dictionary) -> Dictionary:
	var cells: Array[Image] = []
	var feet: Array[Vector2i] = []
	var area := 0
	for raw in raws:
		var big := Image.create_from_data(raw.size.x * raw.scale, raw.size.y * raw.scale, false, Image.FORMAT_RGBA8, raw.paint)
		big.fix_alpha_edges()
		big.resize(raw.size.x, raw.size.y, Image.INTERPOLATE_LANCZOS if raw.scale == 1 else Image.INTERPOLATE_TRILINEAR)
		var used := big.get_used_rect()
		cells.append(big.get_region(used))
		feet.append(raw.pivot - used.position)
		area += used.get_area()
	var packed := SprBake.pack(cells, 1024 if area < 700_000 else (2048 if area < 3_000_000 else MOST_PX))
	var clips := {}
	for i in raws.size():
		var r: Rect2i = packed.rects[i]
		((clips.get_or_add(raws[i].clip, {}) as Dictionary).get_or_add(raws[i].phase, []) as Array).append([r.position.x, r.position.y, r.size.x, r.size.y, feet[i].x, feet[i].y])
	var out := {"height_px": j.height_px, "frame": "x, y, w, h, feet x, feet y", "clips": clips}
	var when := SprBake.times(raws)
	if not when.is_empty():
		out.times = when
	return {"image": packed.image, "json": out}


## SpriteFrames, written as text: the picture lies in the game, not here. Every frame gets the same canvas with the feet in the middle of its width.
## Gives how far an AnimatedSprite2D is to be moved so that its position is the feet: offset.y.
func _frames(clips: Dictionary, names: Dictionary, speeds: Dictionary, job: Dictionary) -> float:
	var half := 0
	var above := 0
	var below := 0
	for clip: Dictionary in clips.values():
		for list: Array in clip.values():
			for f: Array in list:
				half = maxi(half, maxi(f[4], f[2] - f[4]))
				above = maxi(above, f[5])
				below = maxi(below, f[3] - f[5])
	above += (above + below) % 2                        # an even canvas: the feet lie on a whole px, else pixels get soft
	var parts: Array[String] = []
	var moves: Array[String] = []
	var n := 0
	for clip: String in clips:
		for phase: String in clips[clip]:
			var frames: Array[String] = []
			for f: Array in clips[clip][phase]:
				n += 1
				parts.append("[sub_resource type=\"AtlasTexture\" id=\"f%d\"]\natlas = ExtResource(\"1\")\nregion = Rect2(%d, %d, %d, %d)\nmargin = Rect2(%d, %d, %d, %d)\n" % [
					n, f[0], f[1], f[2], f[3], half - f[4], above - f[5], half * 2 - f[2], above + below - f[3]])
				frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"f%d\")\n}" % n)
			moves.append("{\n\"frames\": [%s],\n\"loop\": %s,\n\"name\": &\"%s\",\n\"speed\": %.2f\n}" % [", ".join(frames), phase == "loop", clip.c_escape(), speeds[names[clip]]])
	var text := "[gd_resource type=\"SpriteFrames\" format=3]\n\n[ext_resource type=\"Texture2D\" path=\"%s.png\" id=\"1\"]\n\n%s\n[resource]\nanimations = [%s]\nmetadata/feet = %.1f\nmetadata/painted = %s\n" % [job.res, "\n".join(parts), ", ".join(moves), (above + below) / 2.0 - above, job.look == "painted"]
	FileAccess.open(job.out + ".tres", FileAccess.WRITE).store_string(text)
	return (above + below) / 2.0 - above


## A row for each move, feet on one line, before a plain ground.
func _preview(image: Image, clips: Dictionary, rows: Array) -> Image:
	var cell := Vector2i.ONE
	var up := 0
	var down := 2
	var most := 1
	for clip: String in rows:
		var list: Array = clips[clip].values()[0]
		most = maxi(most, mini(list.size(), 8))
		for f: Array in list:
			cell = cell.max(Vector2i(maxi(f[4], f[2] - f[4]) * 2 + 4, 0))
			up = maxi(up, f[5])
			down = maxi(down, f[3] - f[5])
	cell.y = up + down + 4
	var out := Image.create_empty(cell.x * most, cell.y * rows.size(), false, Image.FORMAT_RGBA8)
	out.fill(PREVIEW_BACK)
	for y in rows.size():
		var list: Array = clips[rows[y]].values()[0]
		for x in mini(list.size(), 8):
			var f: Array = list[x * list.size() / mini(list.size(), 8)]
			out.blend_rect(image, Rect2i(f[0], f[1], f[2], f[3]), Vector2i(cell.x * x + cell.x / 2 - f[4], cell.y * y + up + 2 - f[5]))
	var grow := clampi(1400 / maxi(out.get_width(), out.get_height()), 1, 4)
	if grow > 1:
		out.resize(out.get_width() * grow, out.get_height() * grow, Image.INTERPOLATE_NEAREST)
	return out
