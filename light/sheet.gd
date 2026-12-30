extends SceneTree
## Several pictures on one sheet, or one picture made smaller. Needs no screen.
##   godot --headless -s light/sheet.gd -- <to.png> <most bytes> <picture> ...
## Of several: each has a cell; of a large sheet the top left corner is shown as it is.

const CELL := Vector2i(640, 360)


func _init() -> void:
	var words := OS.get_cmdline_user_args()
	var to := words[0]
	var most := int(words[1])
	var files := words.slice(2)
	var sheet: Image
	if files.size() == 1:
		sheet = _open(files[0])
	else:
		var across := mini(2, files.size())
		sheet = Image.create_empty(across * CELL.x, ceili(files.size() / float(across)) * CELL.y, false, Image.FORMAT_RGBA8)
		sheet.fill(Color("3a3f4a"))
		for i in files.size():
			var one := _open(files[i])
			var part := Rect2i(0, 0, mini(CELL.x - 4, one.get_width()), mini(CELL.y - 4, one.get_height()))
			sheet.blend_rect(one, part, Vector2i((i % across) * CELL.x + 2, (i / across) * CELL.y + 2))
	sheet.save_png(to)
	while FileAccess.get_file_as_bytes(to).size() >= most and sheet.get_width() > 200:
		sheet.resize(int(sheet.get_width() * 0.8), int(sheet.get_height() * 0.8), Image.INTERPOLATE_BILINEAR)
		sheet.save_png(to)
	quit(0)


func _open(path: String) -> Image:
	var image := Image.load_from_file(path)
	if image == null:
		printerr("can not open " + path)
		quit(1)
		return Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	image.convert(Image.FORMAT_RGBA8)
	return image
