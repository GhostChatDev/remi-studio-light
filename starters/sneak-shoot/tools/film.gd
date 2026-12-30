extends SceneTree
## Pictures of the game for whoever can not play it: the test player plays, and now and then one is taken. Needs a screen (on a server: xvfb-run -a in front).
##   godot --fixed-fps 60 -s tools/film.gd            -> shots/0.png (the title), 1 ... 6 (every 8 seconds of a game)
##   godot --fixed-fps 60 --write-movie shots/film.avi -s tools/film.gd -- film 20 3      a film: 20 seconds of game 3
## Frames are drawn only for the pictures (render_loop_enabled): that needs --fixed-fps, or the time runs away.
func _initialize() -> void: _go.call_deferred()


func _go() -> void:
	DirAccess.make_dir_absolute("res://shots")
	FileAccess.open("res://shots/.gdignore", FileAccess.WRITE)
	var words := OS.get_cmdline_user_args()
	var game: GameMain = load("res://game/main.tscn").instantiate()
	game.no_stop = true
	root.add_child(game)
	if "film" in words:
		var seed_ := int(words[2]) if words.size() > 2 else 3
		game.bot = load("res://tests/bot.gd").new("good", seed_)
		game.start(seed_, int(words[3]) if words.size() > 3 else 0)
		for i in int(words[1]) * 60: await process_frame
		quit()
		return
	await _shot(0)
	game.bot = load("res://tests/bot.gd").new("good", 3)
	game.start(3)
	for n in range(1, 7):
		for i in 8 * 60: await physics_frame
		await _shot(n)
	quit()


func _shot(n: int) -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://shots/%d.png" % n)
	RenderingServer.render_loop_enabled = false
