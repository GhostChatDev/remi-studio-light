class_name TalIcon
extends Control
## The small picture of a thing: painted if items.json names one, else drawn from its shape and colour. Also the arrows of a comparison and the signs of the map.
##   TalIcon.of(book.items.bread, 48)           TalIcon.arrow(1, look, 20)       up and green is better, down and red is worse: shape, colour and number
##   TalIcon.sign(self, at, "job", 20.0)        draws the sign over a head and on the map

const LINE := Color("#17131c")

var item: Dictionary = {}
var way: int = 0
var colour: Color = Color.WHITE


static func of(it: Dictionary, wide: float) -> Control:
	var path: String = it.get("picture", "")
	if path != "" and ResourceLoader.exists(path):
		var t := TextureRect.new()
		t.texture = load(path)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return _sized(t, wide)
	var i := TalIcon.new()
	i.item = it
	return _sized(i, wide)


static func _sized(c: Control, wide: float) -> Control:
	c.custom_minimum_size = Vector2(wide, wide)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func arrow(which: int, look: TalLook, wide: float) -> Control:
	var i := TalIcon.new()
	i.way = which
	i.colour = look.good if which > 0 else look.bad if which < 0 else look.soft
	return _sized(i, wide)


func _draw() -> void:
	var u := minf(size.x, size.y)
	draw_set_transform((size - Vector2(u, u)) * 0.5, 0.0, Vector2(u, u))
	if item.is_empty():
		_arrow()
	else:
		shape(self, item.get("shape", ""), item.get("kind", ""), Color.from_string(item.get("colour", ""), Color.GRAY))


func _arrow() -> void:
	if way == 0:
		draw_rect(Rect2(0.2, 0.42, 0.6, 0.16), colour)
		return
	var tip := 0.12 if way > 0 else 0.88
	draw_colored_polygon([Vector2(0.5, tip), Vector2(0.92, 0.55), Vector2(0.08, 0.55)], colour)
	draw_rect(Rect2(0.36, 0.5 if way > 0 else 0.15, 0.28, 0.35), colour)


## In a square of 1 x 1.
static func shape(on: CanvasItem, which: String, kind: String, c: Color) -> void:
	var light := c.lightened(0.35)
	var deep := c.darkened(0.35)
	match which if which != "" else {"food": "bread", "gear": "ring", "key": "key", "material": "stone"}.get(kind, "paper"):
		"blade":
			_blob(on, [Vector2(0.16, 0.9), Vector2(0.1, 0.84), Vector2(0.5, 0.42), Vector2(0.62, 0.14), Vector2(0.86, 0.08), Vector2(0.9, 0.3), Vector2(0.6, 0.5)], c)
			on.draw_line(Vector2(0.56, 0.44), Vector2(0.84, 0.14), light, 0.05)
		"coat":
			_blob(on, [Vector2(0.36, 0.12), Vector2(0.64, 0.12), Vector2(0.94, 0.3), Vector2(0.84, 0.5), Vector2(0.72, 0.44), Vector2(0.78, 0.92), Vector2(0.22, 0.92), Vector2(0.28, 0.44), Vector2(0.16, 0.5), Vector2(0.06, 0.3)], c)
			on.draw_line(Vector2(0.5, 0.2), Vector2(0.5, 0.88), deep, 0.04)
			for y in 3:
				on.draw_arc(Vector2(0.38, 0.5 + y * 0.14), 0.07, 0, PI, 8, light, 0.025)
				on.draw_arc(Vector2(0.62, 0.5 + y * 0.14), 0.07, 0, PI, 8, light, 0.025)
		"ring":
			on.draw_arc(Vector2(0.5, 0.58), 0.27, 0, TAU, 28, LINE, 0.19)
			on.draw_arc(Vector2(0.5, 0.58), 0.27, 0, TAU, 28, c, 0.12)
			_ball(on, Vector2(0.5, 0.24), 0.13, light)
		"bread":
			_blob(on, [Vector2(0.08, 0.62), Vector2(0.16, 0.38), Vector2(0.4, 0.26), Vector2(0.68, 0.28), Vector2(0.9, 0.44), Vector2(0.92, 0.66), Vector2(0.8, 0.78), Vector2(0.18, 0.78)], c)
			for x: float in [0.32, 0.5, 0.68]:
				on.draw_line(Vector2(x - 0.05, 0.56), Vector2(x + 0.05, 0.36), light, 0.05)
		"cup":
			_blob(on, [Vector2(0.22, 0.24), Vector2(0.78, 0.24), Vector2(0.7, 0.84), Vector2(0.3, 0.84)], c)
			on.draw_rect(Rect2(0.28, 0.3, 0.44, 0.1), deep)
		"leaf":
			_blob(on, [Vector2(0.14, 0.86), Vector2(0.18, 0.44), Vector2(0.48, 0.16), Vector2(0.88, 0.1), Vector2(0.82, 0.52), Vector2(0.54, 0.8)], c)
			on.draw_line(Vector2(0.14, 0.88), Vector2(0.76, 0.24), light, 0.04)
		"scale":
			_blob(on, [Vector2(0.5, 0.08), Vector2(0.86, 0.3), Vector2(0.84, 0.62), Vector2(0.5, 0.92), Vector2(0.16, 0.62), Vector2(0.14, 0.3)], c)
			on.draw_arc(Vector2(0.5, 0.34), 0.26, 0.2, PI - 0.2, 12, light, 0.05)
			on.draw_arc(Vector2(0.5, 0.2), 0.26, 0.4, PI - 0.4, 12, deep, 0.04)
		"metal":
			_blob(on, [Vector2(0.26, 0.34), Vector2(0.76, 0.34), Vector2(0.92, 0.74), Vector2(0.08, 0.74)], c)
			on.draw_rect(Rect2(0.3, 0.38, 0.42, 0.08), light)
		"wood":
			_blob(on, [Vector2(0.08, 0.6), Vector2(0.78, 0.26), Vector2(0.92, 0.42), Vector2(0.2, 0.8)], c)
			_ball(on, Vector2(0.85, 0.34), 0.1, light)
		"cloth":
			_ball(on, Vector2(0.5, 0.52), 0.36, c)
			for i in 4:
				on.draw_arc(Vector2(0.5, 0.52), 0.08 + i * 0.075, i * 0.9, i * 0.9 + 4.2, 14, light if i % 2 == 0 else deep, 0.035)
		"key":
			on.draw_arc(Vector2(0.3, 0.32), 0.15, 0, TAU, 20, LINE, 0.16)
			on.draw_line(Vector2(0.4, 0.42), Vector2(0.84, 0.86), LINE, 0.16)
			on.draw_arc(Vector2(0.3, 0.32), 0.15, 0, TAU, 20, c, 0.09)
			on.draw_line(Vector2(0.4, 0.42), Vector2(0.84, 0.86), c, 0.09)
			on.draw_line(Vector2(0.7, 0.72), Vector2(0.84, 0.6), c, 0.08)
		"shell":
			_blob(on, [Vector2(0.5, 0.88), Vector2(0.1, 0.48), Vector2(0.22, 0.2), Vector2(0.5, 0.1), Vector2(0.78, 0.2), Vector2(0.9, 0.48)], c)
			for x: float in [0.24, 0.5, 0.76]:
				on.draw_line(Vector2(0.5, 0.84), Vector2(x, 0.24), light, 0.035)
		"paper":
			_blob(on, [Vector2(0.2, 0.1), Vector2(0.8, 0.1), Vector2(0.8, 0.9), Vector2(0.2, 0.9)], c)
			for y in 4:
				on.draw_line(Vector2(0.3, 0.28 + y * 0.15), Vector2(0.7 - (y % 2) * 0.12, 0.28 + y * 0.15), deep, 0.04)
		_:
			_blob(on, [Vector2(0.14, 0.7), Vector2(0.24, 0.34), Vector2(0.52, 0.18), Vector2(0.82, 0.36), Vector2(0.9, 0.68), Vector2(0.66, 0.86), Vector2(0.3, 0.86)], c)
			on.draw_line(Vector2(0.34, 0.38), Vector2(0.54, 0.28), light, 0.06)


static func _blob(on: CanvasItem, points: Array, c: Color) -> void:
	on.draw_colored_polygon(points, c)
	on.draw_polyline(points + [points[0]], LINE, 0.05, true)


static func _ball(on: CanvasItem, at: Vector2, r: float, c: Color) -> void:
	on.draw_circle(at, r + 0.03, LINE)
	on.draw_circle(at, r, c)


## job: a ! on gold; done: a tick on green; news: three dots; aim: a star; you: a drop. Each has a shape of its own. `r`: half its height.
static func sign(on: CanvasItem, at: Vector2, which: String, r: float) -> void:
	var c: Color = {"job": Color("#f3bf62"), "done": Color("#93dba6"), "aim": Color("#8fd0f5"), "you": Color("#ff8f6a")}.get(which, Color("#f7ecd6"))
	match which:
		"job":
			on.draw_circle(at, r, LINE)
			on.draw_circle(at, r * 0.86, c)
			on.draw_rect(Rect2(at + Vector2(-0.13, -0.56) * r, Vector2(0.26, 0.66) * r), LINE)
			on.draw_rect(Rect2(at + Vector2(-0.13, 0.26) * r, Vector2(0.26, 0.26) * r), LINE)
		"done":
			on.draw_circle(at, r, LINE)
			on.draw_circle(at, r * 0.86, c)
			on.draw_polyline([at + Vector2(-0.46, 0.02) * r, at + Vector2(-0.12, 0.38) * r, at + Vector2(0.48, -0.36) * r], LINE, r * 0.24)
		"aim":
			var star: PackedVector2Array = []
			var edge: PackedVector2Array = []
			for i in 10:
				var way_ := Vector2.UP.rotated(i * TAU / 10.0)
				star.append(at + way_ * r * (0.86 if i % 2 == 0 else 0.4))
				edge.append(at + way_ * r * (1.12 if i % 2 == 0 else 0.56))
			on.draw_colored_polygon(edge, LINE)
			on.draw_colored_polygon(star, c)
		"you":
			on.draw_colored_polygon([at + Vector2(0, 1.0) * r, at + Vector2(-0.72, -0.2) * r, at + Vector2(-0.4, -0.86) * r, at + Vector2(0.4, -0.86) * r, at + Vector2(0.72, -0.2) * r], LINE)
			on.draw_colored_polygon([at + Vector2(0, 0.76) * r, at + Vector2(-0.54, -0.16) * r, at + Vector2(-0.3, -0.7) * r, at + Vector2(0.3, -0.7) * r, at + Vector2(0.54, -0.16) * r], c)
		"news":
			on.draw_rect(Rect2(at + Vector2(-1.0, -0.6) * r, Vector2(2.0, 1.2) * r), LINE)
			on.draw_colored_polygon([at + Vector2(-0.4, 0.5) * r, at + Vector2(0.3, 0.5) * r, at + Vector2(-0.4, 1.1) * r], LINE)
			for x: float in [-0.52, 0.0, 0.52]:
				on.draw_circle(at + Vector2(x, 0) * r, r * 0.17, c)
