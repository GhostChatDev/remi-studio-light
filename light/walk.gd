extends Node
## A painted place to walk in, made by the tool paint_place: run and jump with the arrow keys and space (a controller works too).
## Yours to change: copy these lines into your own scene, or make painted_walk.tscn the main scene.

const PLACE: String = "res://art/places/{{PLACE}}"
const FIGURES: String = "res://art/figures"


func _ready() -> void:
	ActInput.setup()
	var view := ActPixelView.new(Vector2i(1920, 1080))
	add_child(view)
	var place := WldPlace.open(view.world, PLACE)
	var hero := ActHero.new()
	hero.feel = ActFeel.preset("painted")
	view.world.add_child(hero)
	hero.place(place.ground.spawn("P"))
	var figure := _figure()
	if figure != "" and ResourceLoader.exists("res://kit/paint/pnt_skin.gd"):
		load("res://kit/paint/pnt_skin.gd").call("wear", hero, figure)      # paint_figure makes one of your own
	else:
		var box := Polygon2D.new()                                           # a gray box until a figure is painted
		box.color = Color("#d8d4cc")
		box.polygon = PackedVector2Array([Vector2(-40, -230), Vector2(40, -230), Vector2(40, 0), Vector2(-40, 0)])
		hero.add_child(box)
	var camera := ActCamera.new()
	view.world.add_child(camera)
	camera.follow(hero)
	for word in OS.get_cmdline_user_args():
		if word.begins_with("shots="):
			_pictures(word.trim_prefix("shots="), place, hero, camera)


## Three pictures along the way, for the tool paint_place, which looks at them.
func _pictures(folder: String, place: WldPlace, hero: ActHero, camera: ActCamera) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var n := 0
	for x: float in [600.0, 2700.0, 4900.0]:
		n += 1
		hero.place(Vector2(x, place.ground.stands(x, -100000)))
		camera.follow(hero)
		for i in 90:
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%d.png" % [folder, n])
	get_tree().quit()


## The first figure of yours, else one that the kit brings.
func _figure() -> String:
	for name_ in DirAccess.get_directories_at(FIGURES):
		if FileAccess.file_exists("%s/%s/figure.json" % [FIGURES, name_]):
			return "%s/%s" % [FIGURES, name_]
	return "res://kit/paint/cast/kesra" if DirAccess.dir_exists_absolute("res://kit/paint/cast/kesra") else ""
