extends SceneTree
## Pictures of the game for whoever can not play it: the test player plays, and now and then one is taken. Needs a screen (on a server: xvfb-run -a in front).
##   godot --fixed-fps 60 -s tools/film.gd            -> shots/0.png ... shots/6.png
## Frames are drawn only for the pictures (render_loop_enabled): that needs --fixed-fps, or the time runs away.
func _initialize() -> void: _go.call_deferred()
func _shot(n: int) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://shots/%d.png" % n)
	RenderingServer.render_loop_enabled = false
func _go() -> void:
	DirAccess.make_dir_absolute("res://shots")
	FileAccess.open("res://shots/.gdignore", FileAccess.WRITE)
	var g: GameMain = load("res://game/main.tscn").instantiate(); g.no_stop = true; root.add_child(g)
	RenderingServer.render_loop_enabled = false
	for i in 40: await physics_frame
	await _shot(0)
	g.start(); var bot: RefCounted = load("res://tests/bot.gd").new(g); GameMain.hero.control = bot.think
	var n := 1; var want := ["cut_1", "cut_3", "jump"]
	var i := 0
	while g.mode == "play" and i < 3000 and n < 6:
		await physics_frame; i += 1
		if i == 50 or (not want.is_empty() and GameMain.hero.did.has(want[0]) and GameMain.hero._t > 0.10) or i == 600:
			if i != 50 and i != 600: want.pop_front()
			await _shot(n); n += 1
	for k in 60: await physics_frame
	await _shot(6); quit()
