extends SceneTree
## Pictures of the game for whoever can not play it: a test player goes through it, and now and then one is taken. Needs a screen (on a server: xvfb-run -a in front)
##   godot --fixed-fps 60 -s tools/film.gd            -> shots/0.png ... shots/7.png
## Frames are drawn only for the pictures (render_loop_enabled): that needs --fixed-fps, or the time runs away.

const EVERY: int = 70                      # steps between two pictures
const MOST: int = 8                       # pictures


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
	var main: GameMain = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await _shot(0)
	main._begin()
	var bot := WalkBot.new()
	main.control = func() -> int:
		bot.room = main.room
		return bot.think()
	for n in range(1, MOST):
		for i in EVERY:
			await physics_frame
		await _shot(n)
	quit()
