extends WldBench
## No line across the picture, in no size of the pictures. That needs a screen (or xvfb-run); without one only the rule itself is tried.

const AT: String = "res://kit/world/places/"
const PLACES: Array[String] = ["meadow", "village", "tower"]
const ROOMS: Array[String] = ["landing", "lantern_meadow/field", "lantern_meadow/willow_bank", "lantern_meadow/broken_lamp", "lantern_meadow/ditch"]
const HOMES: Array[String] = ["res://places/", "res://dm/places/"]       # where the places of our showcase game lie, once kit and places are in one project
const FOOT: float = 700.0            # px under the upper edge of the picture where the hero stands on a high ledge


const HILL: String = "wide: 5760\nstart: 300\nground: 0 0 %s, 5760 700"       # no flat deck in it: that is a line that is meant
var where: int = 0                   # y of the worst row


func run() -> void:
	await _lines()


## In the smaller mode a line across the whole picture came from half a px at the edge of a layer. A row that differs from both of its neighbours is such a line. (2 gray steps: without the mend it was 3 to 4.4.)
func _lines() -> void:
	var by_rule := _worst_row(_with_line())
	check(by_rule > 2.0, "the rule can be red: %.1f" % by_rule)
	if DisplayServer.get_name() == "headless":
		print("NOT CHECKED: lines across the picture need a screen: xvfb-run -a godot --rendering-driver opengl3 -s kit/world/tests/test_wld_lines.gd")
		return
	check(_worst_step(_with_step()) > 6.0, "the rule for an end can be red: %.1f" % _worst_step(_with_step()))
	var all: Array[String] = []
	for name_ in PLACES:
		all.append(AT + name_)
	var home := ""
	for h in HOMES:
		if FileAccess.file_exists(h + ROOMS[0] + "/level.txt"):
			home = h
	for name_ in ROOMS:
		if home != "":
			all.append(home + name_)
	if home == "":
		print("NOT CHECKED: %s: their pictures are not in this project" % ", ".join(ROOMS))
	for folder in all:
		await _from_above(folder)
		for smaller in [1, 2, 3]:
			var v := SubViewport.new()
			v.size = Vector2i(1920, 1080)
			v.render_target_update_mode = SubViewport.UPDATE_DISABLED
			root.add_child(v)
			var p := WldPlace.open(v, folder, {"smaller": smaller, "weather": "clear", "level": WldLevel.of_text(HILL % _painted(folder) + _layers(folder))})
			check(p.told.is_empty(), "%s: its ground is painted, nothing is wrong %s" % [folder.get_file(), p.told])
			p.corner = Vector2(1300, 0)
			await frames(2)
			v.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img := v.get_texture().get_image()
			var worst := _worst_row(img)
			check(worst <= 2.0, "%s, smaller %d: no line across the picture, worst row %d with %.1f gray steps" % [folder.get_file(), smaller, where, worst])
			v.free()


## A hero on the highest ledge of a room sees further down than from the ground: no layer may end there in a straight line. Looked at along the whole room.
func _from_above(folder: String) -> void:
	var real := WldLevel.open(folder + "/level.txt")
	var high := 0.0
	for l: Dictionary in real.ledges:
		high = maxf(high, real.base - minf(l.y, l.y2))
	var v := SubViewport.new()
	v.size = Vector2i(1920, 1080)
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(v)
	var p := WldPlace.open(v, folder, {"weather": "clear", "hour": 12.0, "level": WldLevel.of_text("wide: 5760\nstart: 300\nground: 0 0 %s, 5760 120" % _painted(folder) + _layers(folder))})
	var worst := 0.0
	var at := ""
	for hour: float in [12.0, 18.0]:
		p.hour = hour
		for x: float in [0.0, 1300.0, 2600.0, 3800.0]:
			p.corner = Vector2(x, minf(real.base - high - FOOT, 0.0))
			await frames(6)
			v.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img := v.get_texture().get_image()
			var step := _worst_step(img)
			if step > 6.0 and OS.get_environment("SHOW") != "":
				img.save_png(OS.get_environment("SHOW") + "/%s_%d_%d.png" % [folder.get_file(), hour, x])
			if step > worst:
				worst = step
				at = "at %d h, x %d, row %d" % [hour, x, where]
	check(worst <= 6.0, "%s, seen from its highest ledge (%d px): no layer ends in a straight line, worst step %.1f gray steps %s" % [folder.get_file(), high, worst, at])
	v.free()


func _with_step() -> Image:
	var img := Image.create_empty(1920, 256, false, Image.FORMAT_RGB8)
	img.fill(Color(0.6, 0.6, 0.6))
	img.fill_rect(Rect2i(0, 200, 460, 56), Color(0.5, 0.5, 0.52))
	return img


## The worst end of a layer: a row on which the light jumps the same way over 420 px, in every column of them. Painted things are never so straight. -> gray steps, the median of the columns' weakest third
func _worst_step(img: Image) -> float:
	var worst := 0.0
	var step := 12
	var span := 420 / step
	var wide := img.get_width() / step
	var last := PackedFloat32Array()
	for y in img.get_height():
		var row := PackedFloat32Array()
		row.resize(wide)
		for x in wide:
			row[x] = WldSee.bright(img.get_pixel(x * step, y)) * 255.0
		if y > 0:
			for side: float in [1.0, -1.0]:
				var run := 0
				var least := 255.0
				for x in wide:
					var d := (row[x] - last[x]) * side
					if d <= 1.0:
						run = 0
						least = 255.0
						continue
					run += 1
					least = minf(least, d)
					if run >= span and least > worst:
						worst = least
						where = y
		last = row
	return worst


## A kind of ground that this place has painted: the tower has no grass.
func _painted(folder: String) -> String:
	var pictures := folder if FileAccess.file_exists(folder + "/place.json") else folder.get_base_dir()      # a room uses those of its place
	return String((WldBook.open(pictures, 4).data.ground.strips as Array)[0])


## The layers that this room has chosen, as a line for a level.txt.
func _layers(folder: String) -> String:
	for line in FileAccess.get_file_as_string(folder + "/level.txt").split("\n"):
		if line.begins_with("layers:") or line.begins_with("along:"):
			return "\n" + line
	return ""


func _with_line() -> Image:
	var img := Image.create_empty(256, 256, false, Image.FORMAT_RGB8)
	for y in 256:
		img.fill_rect(Rect2i(0, y, 256, 1), Color.from_hsv(0, 0, 0.3 + y / 1000.0 - (0.03 if y == 90 else 0.0)))
	return img


## The worst row: how far its px lie on the mean from the rows above and below, both on the same side. Only a line has that; a painted edge has the light on one side and the dark on the other.
func _worst_row(img: Image) -> float:
	var worst := 0.0
	var step := 6
	var wide := img.get_width() / step
	var rows: Array[PackedFloat32Array] = []
	for y in img.get_height():
		var row := PackedFloat32Array()
		row.resize(wide)
		for x in wide:
			row[x] = WldSee.bright(img.get_pixel(x * step, y)) * 255.0
		rows.append(row)
	for y in range(1, rows.size() - 1):
		var sum := 0.0
		for x in wide:
			var a := rows[y][x] - rows[y - 1][x]
			var b := rows[y][x] - rows[y + 1][x]
			if a * b > 0.0:
				sum += minf(absf(a), absf(b)) * signf(a)
		if absf(sum) / wide > worst:
			worst = absf(sum) / wide
			where = y
	return worst
