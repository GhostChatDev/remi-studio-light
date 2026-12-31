extends SceneTree
## A painted figure (kit paint) as a real 3D file with its bones, its face on its skin and some of its moves: .glb for Blender, Godot and others.
##   xvfb-run godot --rendering-driver opengl3 --fixed-fps 60 -s figure_glb.gd -- figure=res://art/kesra out=/folder/kesra.glb       (a screen is needed: the face is drawn by the graphics chip)
## Words: clips=idle,walk,run,talk    plays=win,staff (acts, once)    tall=1.0 (metres)

const EVERY: int = 2                        # a key for every second step: 30 a second
const CLOSES: int = 6
const CLIPS: Dictionary = {"idle": [0.0, 300], "walk": [0.012, 150], "run": [0.034, 120], "talk": [0.0, 150]}      # body heights a step, steps that are looked at


func _initialize() -> void:
	go.call_deferred()


func plain(paint: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = paint
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


const FACE_PX: int = 4096
## Her eyes, brows, nose and mouth are drawn by the shader in the last moment. Here the same words draw them onto the unfolded skin, and the skin becomes a picture of its own.
func with_face(b: PntBody, mi: MeshInstance3D, baked: Mesh) -> Array:
	var a: Array = baked.surface_get_arrays(0); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var box := Rect2(uv[0], Vector2.ZERO)
	for u in uv: box = box.expand(u)
	box = box.grow(box.size.x * 0.02)
	var code: String = b._paint_face.shader.code
	code = code.replace("render_mode unshaded, cull_back,", "render_mode unshaded, cull_disabled, depth_test_disabled,")
	code = code.replace("void vertex() {\n", "uniform vec4 uvbox;\nvoid vertex() {\n\tPOSITION = vec4(((UV - uvbox.xy) / uvbox.zw * 2.0 - 1.0) * vec2(1.0, UPSIDE), 0.5, 1.0);\n").replace("UPSIDE", "1.0")
	code = code.replace("\tALBEDO = c;\n", "\tvec3 f = clamp(drawn_face(p.rgb, 1.0, skin), 0.0, 1.0);\n\tALBEDO = f;\n")
	var sh := Shader.new(); sh.code = code
	var mat := ShaderMaterial.new(); mat.shader = sh
	for u: Dictionary in b._paint_face.shader.get_shader_uniform_list(): mat.set_shader_parameter(u.name, b._paint_face.get_shader_parameter(u.name))
	mat.set_shader_parameter("uvbox", Vector4(box.position.x, box.position.y, box.size.x, box.size.y)); mat.set_shader_parameter("small", 1.0); mat.set_shader_parameter("px", 0.0005)
	mat.set_shader_parameter("lid", Vector4(1.0, 1.0, 0.0, 0.0))
	var v := SubViewport.new(); v.size = Vector2i(FACE_PX, FACE_PX); v.own_world_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v)
	var k: Vector3 = b._paint_face.get_shader_parameter("skin")
	var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color(k.x, k.y, k.z).linear_to_srgb(); v.add_child(we)
	var cam := Camera3D.new(); v.add_child(cam); cam.position.z = 3; cam.current = true
	var m := MeshInstance3D.new(); m.mesh = baked.duplicate(); m.material_override = mat; m.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); v.add_child(m)
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image(); img.convert(Image.FORMAT_RGBA8); pass
	img.convert(Image.FORMAT_RGB8); img.generate_mipmaps(); v.queue_free()
	RenderingServer.render_loop_enabled = false
	for i in uv.size(): uv[i] = (uv[i] - box.position) / box.size
	return [uv, ImageTexture.create_from_image(img)]


func poses(b: PntBody, n: int) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for i in n:
		out.append(b._skeleton.get_bone_pose(i))
	return out


## Where a bone is, seen from the one it hangs on.
func own(all: Array, i: int, on: int) -> Transform3D:
	return all[i] if on < 0 else (all[on] as Transform3D).affine_inverse() * (all[i] as Transform3D)


func apart(a: Array[Transform3D], b: Array[Transform3D]) -> float:
	var sum := 0.0
	for i in a.size():
		sum += a[i].origin.distance_squared_to(b[i].origin)
	return sum


## Where a row of poses comes back to its beginning: [first, last]
func loop_of(row: Array, least: int) -> Array[int]:
	var best := INF
	var out: Array[int] = [0, row.size() - 1]
	for from: int in range(0, mini(12, row.size() / 4)):
		for to: int in range(from + least, row.size() - 1):
			var d := apart(row[from], row[to]) + apart(row[from + 1], row[to + 1])
			if d < best:
				best = d
				out = [from, to]
	return out


## Under the chin lies a flat plate that our painted light takes for a shadow. In true light it would be a bar before the throat: it stays out.
func without_chin_shade(a: Array, names: Array) -> PackedInt32Array:
	var at: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var tri: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var up: Array = range(at.size())
	var same := {}
	for i in at.size():
		up[i] = same.get_or_add((at[i] * 20000.0).round(), i)
	var first := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for i in range(0, tri.size(), 3):
		for k: int in [1, 2]:
			up[first.call(tri[i + k])] = first.call(tri[i])
	var parts := {}
	for i in at.size():
		var e: Array = parts.get_or_add(first.call(i), [0, AABB(at[i], Vector3.ZERO), true])
		e[0] += 1
		e[1] = (e[1] as AABB).expand(at[i])
		e[2] = e[2] and str(names[(a[Mesh.ARRAY_BONES] as PackedInt32Array)[i * 4]]) == "head"
	var out := PackedInt32Array()
	for i in range(0, tri.size(), 3):
		var e: Array = parts[first.call(tri[i])]
		var box: AABB = e[1]
		if not (e[2] and e[0] <= 60 and box.size.y < 0.015 and box.size.z > 0.05 and absf(box.get_center().x) < 0.01):
			out.append_array(tri.slice(i, i + 3))
	print("chin shade: %d triangles left out" % ((tri.size() - out.size()) / 3))
	return out


func go() -> void:
	var w := {"figure": "", "out": "", "clips": "idle,walk,run,talk", "plays": "", "tall": "1.0"}
	for a in OS.get_cmdline_user_args():
		w[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	var on := Node2D.new()
	root.add_child(on)
	var s := PntSkin.wear(on, w.figure, 300.0)
	var b := s.body
	var fig := s.fig
	s.mood = "calm"
	b.blinks = false
	b.drawn = 0.0 if fig.kind == "frog" else 1.0
	RenderingServer.render_loop_enabled = false       # nothing is drawn but the face (needs --fixed-fps 60): many times faster without a graphics card
	for i in 30:
		await physics_frame
	var bones: Array = JSON.parse_string(FileAccess.get_file_as_string(str(w.figure) + "/figure.json")).bones
	var n := fig.names.size()
	var parent: Array[int] = []
	for i in n:
		var row: Dictionary = bones[i] if i < bones.size() else {}
		parent.append(fig.names.find(row.get("parent", "")) if row.get("parent", "") != "" else -1)
	# --- the skeleton: a true tree, at rest as the figure was modelled
	var all := Node3D.new()
	all.name = str(w.figure).get_file()
	root.add_child(all)
	var sk := Skeleton3D.new()
	sk.name = "Skeleton"
	all.add_child(sk)
	sk.owner = all
	var skin := Skin.new()
	for i in n:
		sk.add_bone(str(fig.names[i]).replace(":", "_"))
	for i in n:
		if parent[i] >= 0:
			sk.set_bone_parent(i, parent[i])
		sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, fig.at[i] - (fig.at[parent[i]] if parent[i] >= 0 else Vector3.ZERO)))
		skin.add_bind(i, Transform3D(Basis.IDENTITY, -fig.at[i]))
	sk.reset_bone_poses()
	for m: ArrayMesh in [fig.face, fig.body]:
		if m == null:
			continue
		var a: Array = m.surface_get_arrays(0)
		var paint: Texture2D = fig.paint
		if m == fig.face and fig.kind == "person":
			var got: Array = await with_face(b, b._face, b._face.bake_mesh_from_current_skeleton_pose())
			a[Mesh.ARRAY_TEX_UV] = got[0]
			paint = got[1]
		if m == fig.body and fig.kind == "person":
			a[Mesh.ARRAY_INDEX] = without_chin_shade(a, fig.names)
		for k: int in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:       # marks for our own light: another program would take them for colours
			a[k] = null
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(0, plain(paint))
		var node := MeshInstance3D.new()
		node.name = "face" if m == fig.face else "body"
		node.mesh = out
		node.skin = skin
		sk.add_child(node)
		node.owner = all
		node.skeleton = NodePath("..")
	# --- the moves
	var lib := AnimationLibrary.new()
	var names: Array = Array(str(w.clips).split(",", false)) + Array(str(w.plays).split(",", false))
	for clip: String in names:
		var once: bool = not clip in CLIPS
		var how: Array = CLIPS.get(clip, [0.0, 120])
		s.clip = "idle"
		if once:
			for i in 20:
				await physics_frame
			s.play(clip)
		else:
			s.clip = clip
			s.talk(clip == "talk")
			for i in 150 if clip == "idle" else 40:
				on.position.x += how[0] * 300.0
				await physics_frame
		var row: Array = []
		for i in int(how[1]):
			on.position.x += how[0] * 300.0
			await physics_frame
			if i % EVERY == 0:
				row.append(poses(b, n))
			if once and i > 30 and s.moves.act == "":
				break
		s.talk(false)
		var span: Array[int] = [0, row.size() - 1]
		if not once:
			span = loop_of(row, 8 if clip in ["walk", "run"] else row.size() / 2)
		var anim := Animation.new()
		anim.length = (span[1] - span[0]) * EVERY / 60.0
		anim.loop_mode = Animation.LOOP_NONE if once else Animation.LOOP_LINEAR
		for i in n:
			var path := NodePath("Skeleton:" + sk.get_bone_name(i))
			var at_ := anim.add_track(Animation.TYPE_POSITION_3D)
			var turn := anim.add_track(Animation.TYPE_ROTATION_3D)
			var size := anim.add_track(Animation.TYPE_SCALE_3D)
			for t: int in [at_, turn, size]:
				anim.track_set_path(t, path)
			for k: int in range(span[0], span[1] + 1):
				var here := own(row[k], i, parent[i])
				if not once and k > span[1] - CLOSES:             # the last ones go over into the first: no jerk where it begins again
					here = here.interpolate_with(own(row[span[0]], i, parent[i]), smoothstep(0.0, 1.0, float(k - span[1] + CLOSES) / CLOSES))
				var time := (k - span[0]) * EVERY / 60.0
				anim.position_track_insert_key(at_, time, here.origin)
				anim.rotation_track_insert_key(turn, time, here.basis.orthonormalized().get_rotation_quaternion())
				anim.scale_track_insert_key(size, time, here.basis.get_scale())
		lib.add_animation(clip, anim)
		print(clip, ": %.2f s, ends %.4f from its beginning" % [anim.length, sqrt(apart(row[span[0]], row[span[1]]) / n)])
	var player := AnimationPlayer.new()
	player.name = "Moves"
	all.add_child(player)
	player.owner = all
	player.add_animation_library("", lib)
	sk.scale = Vector3.ONE * float(w.tall)
	var d := GLTFDocument.new()
	var st := GLTFState.new()
	var bad := d.append_from_scene(all, st)
	bad = d.write_to_filesystem(st, w.out) if bad == OK else bad
	print("%s: %d bones, %d moves, %s" % [w.out, n, names.size(), "written" if bad == OK else "NOT written: %d" % bad])
	quit(bad)
