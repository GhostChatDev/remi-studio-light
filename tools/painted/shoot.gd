extends SceneTree
## Takes pictures of a 3D body from the side in every pose and writes them as a sheet that tools/comet.gd reads (.png and .json). In an adventure or town game, with a screen:
##   godot --fixed-fps 60 -s <studio>/tools/painted/shoot.gd -- body=res://art/frog.glb out=/tmp/frog_sheet tall=320
## Then in a side-action game: tools/studio.gd -- hero frog comet=/tmp/frog_sheet.json      The colours are chosen and the pixels made there, once for all pictures.

const FRAMES: Dictionary = {"idle": 12, "walk": 8, "run": 8, "jump": 12, "strike": 14, "dash": 12, "hurt": 10, "win": 12}


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var words := {"body": "res://art/hero.glb", "out": "user://sheet", "tall": "320"}
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)
	var tall := int(words.tall)
	var cell := Vector2i(tall * 2, int(tall * 1.75))
	var room := SubViewport.new()
	room.size = cell
	room.transparent_bg = true
	room.msaa_3d = Viewport.MSAA_4X
	room.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(room)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -30, 0)
	room.add_child(sun)
	var body := (load(words.body) as PackedScene).instantiate() as Node3D
	var high := 1.6
	var fit := (load("res://game/guest.gd") as Script).call("fit", body, high) as Node3D
	room.add_child(fit)
	(load("res://game/toon.gd") as Script).call("dress", fit, false)          # the line comes last, on the pixels
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = high * 1.75
	eye.position = Vector3(0, high * 0.79, 8)
	room.add_child(eye)
	fit.rotation.y = -0.5                                     # a little towards us: one sees the face
	var player: AnimationPlayer = fit.find_children("*", "AnimationPlayer", true, false)[0]
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var rows: Array[Dictionary] = []
	var pictures: Array[Array] = []
	for move: String in FRAMES:
		if not player.has_animation(move):
			continue
		var long := player.get_animation(move).length
		var n: int = FRAMES[move]
		var row: Array[Image] = []
		player.play(move)
		for i in n:
			player.seek(long * i / (n if move in ["idle", "walk", "run"] else n - 1) * 0.9999, true)
			for k in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var one := room.get_texture().get_image()
			one.convert(Image.FORMAT_RGBA8)
			row.append(one)
		rows.append({"view": null, "clip": move, "y": pictures.size() * cell.y, "frames": n, "fps": n / long})
		pictures.append(row)
	var sheet := Image.create(cell.x * 14, cell.y * pictures.size(), false, Image.FORMAT_RGBA8)
	for y in pictures.size():
		for x in pictures[y].size():
			sheet.blit_rect(pictures[y][x], Rect2i(Vector2i.ZERO, cell), Vector2i(x, y) * cell)
	sheet.save_png(words.out + ".png")
	var ground: float = cell.y * (0.5 + 0.79 / 1.75)
	FileAccess.open(words.out + ".json", FileAccess.WRITE).store_string(JSON.stringify({"kind": "pixel", "name": words.body.get_file().get_basename(), "cell": [cell.x, cell.y], "pivot": [cell.x / 2, roundi(ground)], "rows": rows}))
	print("SHEET %s.png: %d moves, %d x %d a picture" % [words.out, rows.size(), cell.x, cell.y])
	quit()
