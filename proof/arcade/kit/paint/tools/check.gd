extends SceneTree
## What is wrong with a figure, in plain words, without a screen. Ends with 1 when something is.
##   godot --headless -s res://kit/paint/tools/check.gd -- figure=res://art/kesra,res://art/odo list=res://kit/combo/data/hero.json back=res://art/yard.png
## Words: list=res://kit/combo/data/hero.json (every blow of this list must have its poses, and no two contacts of a row may be one drawing)
##        back=#3a4a50 (the colour behind them), or back=res://...png (a picture of the room: do they stand out from it?)

func _initialize() -> void:
	var words := {}
	for a in OS.get_cmdline_user_args():
		words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	var blows: Array = []
	var rows: Array = []
	var bad := 0
	if words.has("list"):
		var text := FileAccess.get_file_as_string(words.list) if FileAccess.file_exists(words.list) else ""
		var reader := JSON.new()
		var j: Variant = reader.data if text != "" and reader.parse(text) == OK else null
		if j is Dictionary and j.has("moves"):
			blows = (j.moves as Dictionary).keys()
			rows = PntCheck.rows_of(j)
			if j.has("spin"):
				blows.append("spin")
		else:
			bad += 1
			print("the list %s can't be %s, so no blow was looked at. Write the whole path, as in  list=res://kit/combo/data/hero.json" % [words.list, "read: it has no \"moves\"" if text != "" else "opened: there is no such file"])
	var back: String = words.get("back", "#00000000")
	var picture: Image = null
	if not back.begins_with("#") and not Color.html_is_valid(back):
		picture = _picture(back)
		if picture == null:
			bad += 1
			print("the picture %s can't be opened, so nobody was held before it. Write the whole path, as in  back=res://art/yard.png" % back)
	if String(words.get("figure", "")) == "":
		bad += 1
		print("no figure was named. Write  figure=res://art/kesra")
	var memory := 0
	for folder: String in String(words.get("figure", "")).split(",", false):
		var fig := PntFigure.open(folder)
		var strikes: bool = fig.marks.get("holds", "") == "oar"
		var with := {"blows": blows if strikes else [], "rows": rows if strikes else [], "back": Color(back) if picture == null and Color.html_is_valid(back) else Color(0, 0, 0, 0)}
		if picture != null:
			with.picture = picture
		var told := PntCheck.figure(fig, with)
		for t in told:
			print("%s: %s" % [folder.get_file(), t])
		bad += told.size()
		memory += fig.bytes()
		if told.is_empty():
			print("%s: nothing is wrong" % folder.get_file())
	print("%d things to mend, %.1f MB of paint in memory" % [bad, memory / 1048576.0])
	quit(1 if bad > 0 else 0)


static func _picture(path: String) -> Image:
	var img: Image = null
	if FileAccess.file_exists(path):              # as it lies there: a new picture needs no import first
		img = Image.load_from_file(path)
	if img != null and img.is_compressed():
		img.decompress()
	return img
