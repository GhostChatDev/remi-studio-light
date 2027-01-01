extends SceneTree
## A photograph of a scene after some steps:
##   xvfb-run -a godot --rendering-driver opengl3 --audio-driver Dummy --resolution 960x540 --fixed-fps 60 --path shelf -s tools/photo.gd -- demo/hall.tscn out.png [steps]
## 3D is drawn only in the last three steps: that is much faster without a graphics card. In a 2D scene everything is drawn.


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var words := OS.get_cmdline_user_args()
	if words.size() < 2:
		print("-- <scene> <picture.png> [steps]")
		quit(2)
		return
	change_scene_to_file("res://" + words[0])
	await process_frame
	await process_frame
	root.disable_3d = current_scene is Node3D
	for i in int(words[2]) if words.size() > 2 else 60:
		await process_frame
	root.disable_3d = false
	for i in 3:
		await process_frame
	root.get_texture().get_image().save_png(words[1])
	print("wrote " + words[1])
	quit()
