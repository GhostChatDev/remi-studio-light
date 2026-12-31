extends SceneTree
## Pictures of the town for whoever can not play it: the test walker brings the letters, and now and then one is taken. Needs a screen (on a server: xvfb-run -a in front).
##   godot --fixed-fps 60 -s tools/film.gd            -> shots/0.png ... shots/7.png          -- gray   the same in gray boxes          -- evening   at that time of day
## Frames are drawn only for the pictures (render_loop_enabled): that needs --fixed-fps, or the time runs away.


func _initialize() -> void:
	_go.call_deferred()


func _shot(n: int) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://shots/%d.png" % n)
	RenderingServer.render_loop_enabled = false


func _go() -> void:
	DirAccess.make_dir_absolute("res://shots")
	FileAccess.open("res://shots/.gdignore", FileAccess.WRITE)
	var words := OS.get_cmdline_user_args()
	GameData.GRAY = "gray" in words
	var g: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(g)
	for sky: String in GameData.SKIES:
		if sky in words:
			g.place.data.sky = sky
			g._light(0.0)
	RenderingServer.render_loop_enabled = false
	for i in 40:
		await physics_frame
	await _shot(0)
	g.start()
	var bot: RefCounted = load("res://tests/bot.gd").new(g)
	GameMain.hero.control = bot.think
	var every := int(float(g.place.data.get("tour", 60.0)) * 60 / 6.5)
	var i := 0
	var n := 1
	while g.mode == "play" and n < 7:
		await physics_frame
		i += 1
		if i % every == every / 3:
			await _shot(n)
			n += 1
	while g.mode == "play" and i < 60 * 240:
		await physics_frame
		i += 1
	for k in 60:
		await physics_frame
	await _shot(7)
	quit()
