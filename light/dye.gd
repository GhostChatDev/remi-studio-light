extends SceneTree
## Paints a newly added foe or hero in a main colour of one's choice. Needs no screen.
##   godot --headless -s light/dye.gd -- <game folder> <foe|hero> <name> <hue 0 to 1>
## The studio painted art/<name>.png as art/<what>.png with some colours turned: exactly those get the new hue, skin, gold, steel and lines stay.
## Says one line "COLOURS [...]": every colour of the picture, dark to light, for game/cast.json.


func _init() -> void:
	var words := OS.get_cmdline_user_args()
	var art := words[0].path_join("art")
	var first := Image.load_from_file(art.path_join(words[1] + ".png"))
	var own := Image.load_from_file(art.path_join(words[2] + ".png"))
	if first == null or own == null or first.get_size() != own.get_size():
		printerr("the two pictures can not be opened, or differ in size")
		quit(1)
		return
	first.convert(Image.FORMAT_RGBA8)
	own.convert(Image.FORMAT_RGBA8)
	var was := first.get_data()
	var data := own.get_data()
	var hue := float(words[3])
	var known := {}                                       # colour -> colour
	var palette := {}                                     # hex -> light
	for i in range(0, data.size(), 4):
		if data[i + 3] == 0:
			continue
		var turned := data[i] != was[i] or data[i + 1] != was[i + 1] or data[i + 2] != was[i + 2]
		var key := data.decode_u32(i) | (int(turned) << 32)
		var now: Variant = known.get(key)
		if now == null:
			var c := Color.from_rgba8(data[i], data[i + 1], data[i + 2], data[i + 3])
			if turned:
				c = Color.from_hsv(hue, c.s, c.v, c.a)
			c = Color.from_rgba8(c.r8, c.g8, c.b8, c.a8)
			now = c
			known[key] = c
			palette["#" + c.to_html(false)] = c.get_luminance()
		data[i] = now.r8
		data[i + 1] = now.g8
		data[i + 2] = now.b8
	if Image.create_from_data(own.get_width(), own.get_height(), false, Image.FORMAT_RGBA8, data).save_png(art.path_join(words[2] + ".png")) != OK:
		printerr("art/%s.png can not be written" % words[2])
		quit(1)
		return
	var colours := palette.keys()
	colours.sort_custom(func(a: String, b: String) -> bool: return palette[a] < palette[b])
	print("COLOURS " + JSON.stringify(colours))
	quit(0)
