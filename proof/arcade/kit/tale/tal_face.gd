class_name TalFace
extends Control
## The portrait in a talk: painted pictures by mood if people.json has them ("faces"), else a drawn stand-in with hair, coat, brows, eyes and a mouth that moves.
##   var face := TalFace.of(book.people.dorrit, 200.0); face.mood = "worried"; face.talks = true

const LINE := Color("#2a1f24")
## mood -> [inner end of the brow up, outer end up, eye open, mouth: bend (1 smile), mouth: open, head down]
const MOODS: Dictionary = {"calm": [0.0, 0.0, 1.0, 0.25, 0.0, 0.0], "glad": [0.02, 0.05, 0.72, 1.0, 0.35, -0.01], "sad": [0.07, -0.04, 0.7, -0.7, 0.0, 0.04], "angry": [-0.07, 0.05, 0.8, -0.6, 0.15, 0.02],
	"worried": [0.08, -0.02, 1.0, -0.4, 0.12, 0.01], "surprised": [0.09, 0.09, 1.3, 0.0, 0.8, -0.02]}

var person: Dictionary = {}
var mood: String = "calm": set = _set_mood
var talks: bool = false
var flip: bool = false                   # looks to the left
var _t: int = 0
var _now: Array = MOODS.calm.duplicate()
var _picture: Texture2D = null


static func of(p: Dictionary, wide: float) -> TalFace:
	var f := TalFace.new()
	f.person = p
	f.custom_minimum_size = Vector2(wide, wide)
	f.mouse_filter = MOUSE_FILTER_IGNORE
	f.clip_contents = true
	f.mood = "calm"
	return f


func _set_mood(m: String) -> void:
	mood = m if MOODS.has(m) else "calm"
	var faces: Dictionary = person.get("faces", {})
	var path: String = str(faces.get(mood, faces.get("calm", "")))
	_picture = load(path) if path != "" and ResourceLoader.exists(path) else null
	queue_redraw()


## The mood at once, without the soft way there: for a list or a still picture.
func snap() -> TalFace:
	_now = MOODS[mood].duplicate()
	return self


func _process(_delta: float) -> void:
	_t += 1
	for i in _now.size():
		_now[i] = lerpf(_now[i], MOODS[mood][i], 0.2)
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var u := minf(size.x, size.y)
	if _picture != null:
		var s := _picture.get_size()
		var k := maxf(size.x / s.x, size.y / s.y)
		draw_set_transform(Vector2(size.x if flip else 0.0, 0.0), 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
		return draw_texture_rect(_picture, Rect2((size - s * k) * 0.5, s * k), false)
	var breath := 0.0 if ActJuice.calm else sin(_t / 40.0) * 0.006
	draw_set_transform(Vector2((size.x + u) * 0.5 if flip else (size.x - u) * 0.5, size.y - u + breath * u), 0.0, Vector2(-u if flip else u, u))
	match person.look.kind:
		"moth": _moth()
		"beast": _beast()
		_: _person()


func _c(word: String) -> Color:
	return Color.from_string(person.look[word], Color.GRAY)


func _person() -> void:
	var look: Dictionary = person.look
	var wide: float = clampf(look.wide, 0.8, 1.3)
	var skin := _c("skin")
	var hair := _c("hair")
	var y: float = 0.44 + _now[5] + (0.03 if look.old else 0.0)
	_back_hair(look.style, hair, y, wide)
	_oval(Vector2(0.5, 1.12), Vector2(0.4 * wide, 0.36), _c("coat"))
	_shape([Vector2(0.42, y + 0.2), Vector2(0.58, y + 0.2), Vector2(0.62, 0.86), Vector2(0.5, 0.92), Vector2(0.38, 0.86)], skin.darkened(0.16))
	_shape([Vector2(0.5, 0.96), Vector2(0.36, 0.78), Vector2(0.28, 0.86), Vector2(0.44, 1.04)], _c("coat").lightened(0.14))
	_shape([Vector2(0.5, 0.96), Vector2(0.64, 0.78), Vector2(0.72, 0.86), Vector2(0.56, 1.04)], _c("coat").lightened(0.14))
	_oval(Vector2(0.52, y), Vector2(0.2 * (0.7 + 0.3 * wide), 0.25), skin)
	_oval(Vector2(0.35, y + 0.03), Vector2(0.03, 0.05), skin.darkened(0.08))
	draw_circle(Vector2(0.4, y + 0.1), 0.045, Color(0.9, 0.35, 0.3, 0.14))
	draw_circle(Vector2(0.65, y + 0.1), 0.045, Color(0.9, 0.35, 0.3, 0.14))
	if look.beard:
		_shape([Vector2(0.34, y + 0.04), Vector2(0.39, y + 0.1), Vector2(0.54, y + 0.085), Vector2(0.68, y + 0.1), Vector2(0.72, y + 0.04), Vector2(0.68, y + 0.25), Vector2(0.53, y + 0.36), Vector2(0.38, y + 0.25)], hair)
	_features(y, hair, look.old)
	_front_hair(look.style, hair, y, wide)


func _features(y: float, hair: Color, old: bool) -> void:
	var blink: bool = _t % 230 > 224
	for side: float in [-1.0, 1.0]:
		var at := Vector2(0.545 + side * 0.092, y - 0.005)
		var open: float = 0.036 * _now[2] * (0.12 if blink else 1.0)
		draw_set_transform_matrix(_place(at, Vector2(0.034, open)))
		draw_circle(Vector2.ZERO, 1.0, Color("#fdf6ea"))
		draw_set_transform_matrix(_base())
		if not blink:
			draw_circle(at + Vector2(0.007, 0.004), minf(0.021, open), LINE)
			draw_circle(at + Vector2(0.014, -0.004), 0.006, Color.WHITE)
		draw_arc(at, 0.036, PI * 1.1, PI * 1.9, 8, LINE, 0.012)
		var inner := at + Vector2(-side * 0.042, -0.062 - _now[0])
		var outer := at + Vector2(side * 0.046, -0.066 - _now[1])
		draw_line(inner, outer, hair.darkened(0.25), 0.02)
		if old:
			draw_line(at + Vector2(-0.03, 0.05), at + Vector2(0.03, 0.055), Color(LINE, 0.3), 0.007)
	draw_polyline([Vector2(0.55, y + 0.01), Vector2(0.578, y + 0.072), Vector2(0.548, y + 0.078)], Color(LINE, 0.6), 0.011)
	var speaks: float = absf(sin(_t * 0.42)) * 0.6 if talks else 0.0
	_mouth(Vector2(0.545, y + 0.135), _now[3], maxf(_now[4], speaks))


func _mouth(at: Vector2, bend: float, open: float) -> void:
	var up: PackedVector2Array = []
	var low: PackedVector2Array = []
	for i in 9:
		var x := (i - 4) / 4.0
		var curve := (1.0 - x * x) * 0.026 * bend
		up.append(at + Vector2(x * 0.056, curve - open * 0.006 * (1.0 - x * x)))
		low.append(at + Vector2(x * 0.056, curve + open * 0.05 * (1.0 - x * x)))
	if open > 0.1:
		low.reverse()
		draw_colored_polygon(up + low.slice(1, 8), Color("#7a2f34"))
		low.reverse()
		draw_polyline(low, LINE, 0.009)
	draw_polyline(up, LINE, 0.012)


func _back_hair(style: String, c: Color, y: float, wide: float) -> void:
	match style:
		"long": _shape([Vector2(0.26, y - 0.04), Vector2(0.3, y - 0.22), Vector2(0.52, y - 0.32), Vector2(0.72, y - 0.2), Vector2(0.76, y + 0.02), Vector2(0.74, y + 0.4), Vector2(0.24, y + 0.44)], c.darkened(0.12))
		"bun":
			_oval(Vector2(0.4, y - 0.3), Vector2(0.11, 0.1), c)
			_oval(Vector2(0.49, y - 0.06), Vector2(0.23, 0.24), c.darkened(0.12))
		"hood": _oval(Vector2(0.5, y + 0.04), Vector2(0.32 * wide, 0.36), _c("coat").darkened(0.18))
		"curls":
			for i in 9:
				var a := PI * (0.9 + i * 0.15)
				_oval(Vector2(0.51, y - 0.02) + Vector2(cos(a) * 0.23, sin(a) * 0.26), Vector2(0.085, 0.085), c)
		"short", "cap": _oval(Vector2(0.48, y - 0.05), Vector2(0.225, 0.235), c.darkened(0.12))


func _front_hair(style: String, c: Color, y: float, wide: float) -> void:
	match style:
		"long", "short", "bun":
			_shape([Vector2(0.3, y + 0.06), Vector2(0.29, y - 0.14), Vector2(0.4, y - 0.27), Vector2(0.58, y - 0.29), Vector2(0.72, y - 0.19), Vector2(0.74, y - 0.03), Vector2(0.67, y - 0.12), Vector2(0.52, y - 0.16), Vector2(0.4, y - 0.1), Vector2(0.35, y + 0.06)], c)
		"curls":
			for x: float in [0.36, 0.47, 0.58, 0.68]:
				_oval(Vector2(x, y - 0.2 - 0.03 * sin(x * 20.0)), Vector2(0.075, 0.07), c)
		"cap":
			_shape([Vector2(0.28, y - 0.1), Vector2(0.32, y - 0.28), Vector2(0.52, y - 0.35), Vector2(0.72, y - 0.26), Vector2(0.75, y - 0.11)], _c("coat").darkened(0.1))
			_shape([Vector2(0.44, y - 0.13), Vector2(0.75, y - 0.13), Vector2(0.84, y - 0.07), Vector2(0.46, y - 0.08)], _c("coat").darkened(0.35))
		"hood":
			var p: Array = []
			for i in 13:
				var a := PI * (1.02 + i * 0.08)
				p.append(Vector2(0.51, y + 0.02) + Vector2(cos(a) * 0.29 * wide, sin(a) * 0.35))
			for i in 13:
				var a := PI * (1.98 - i * 0.08)
				p.append(Vector2(0.52, y + 0.02) + Vector2(cos(a) * 0.205, sin(a) * 0.24))
			_shape(p, _c("coat"))


func _moth() -> void:
	var light := _c("coat")
	for i in 5:
		draw_circle(Vector2(0.5, 0.56), 0.46 - i * 0.07, Color(light, 0.07 + i * 0.03))
	var flap := 0.8 + 0.2 * sin(_t * 0.5) if not ActJuice.calm else 0.9
	for side: float in [-1.0, 1.0]:
		_shape([Vector2(0.5 + side * 0.07, 0.6), Vector2(0.5 + side * 0.4 * flap, 0.28), Vector2(0.5 + side * 0.46 * flap, 0.5), Vector2(0.5 + side * 0.3 * flap, 0.7)], Color("#f6ead0"))
		_shape([Vector2(0.5 + side * 0.06, 0.68), Vector2(0.5 + side * 0.3 * flap, 0.72), Vector2(0.5 + side * 0.2 * flap, 0.92)], Color("#d9bd8c"))
		draw_polyline([Vector2(0.5 + side * 0.06, 0.36), Vector2(0.5 + side * 0.12, 0.2), Vector2(0.5 + side * 0.2, 0.17)], LINE, 0.018)
	_oval(Vector2(0.5, 0.78), Vector2(0.1, 0.16), light)
	_oval(Vector2(0.5, 0.5), Vector2(0.17, 0.16), Color("#7a5a4a"))
	for side: float in [-1.0, 1.0]:
		var at := Vector2(0.5 + side * 0.07, 0.49)
		draw_circle(at, 0.05, Color("#fdf6ea"))
		draw_circle(at, 0.032, LINE)
		draw_circle(at + Vector2(0.012, -0.012), 0.012, Color.WHITE)
		draw_line(at + Vector2(-side * 0.04, -0.07 - _now[0] * 0.8), at + Vector2(side * 0.04, -0.075 - _now[1] * 0.8), LINE, 0.016)
	_mouth(Vector2(0.5, 0.585), _now[3], maxf(_now[4], absf(sin(_t * 0.42)) * 0.6 if talks else 0.0))


func _beast() -> void:
	var c := _c("skin")
	_oval(Vector2(0.5, 1.02), Vector2(0.4, 0.34), c.darkened(0.15))
	for side: float in [-1.0, 1.0]:
		_shape([Vector2(0.5 + side * 0.12, 0.3), Vector2(0.5 + side * 0.28, 0.12), Vector2(0.5 + side * 0.27, 0.4)], c.darkened(0.1))
	_oval(Vector2(0.5, 0.5), Vector2(0.27, 0.25), c)
	_features(0.5, _c("hair"), false)


# --- lines and shapes in a square of 1 x 1 ---------------------------------------------------------------------------------------------------------

func _base() -> Transform2D:
	var u := minf(size.x, size.y)
	var breath := 0.0 if ActJuice.calm else sin(_t / 40.0) * 0.006
	return Transform2D(0.0, Vector2(-u if flip else u, u), 0.0, Vector2((size.x + u) * 0.5 if flip else (size.x - u) * 0.5, size.y - u + breath * u))


func _place(at: Vector2, half: Vector2) -> Transform2D:
	return _base() * Transform2D(0.0, half, 0.0, at)


func _oval(at: Vector2, half: Vector2, c: Color) -> void:
	draw_set_transform_matrix(_place(at, half + Vector2(0.011, 0.011)))
	draw_circle(Vector2.ZERO, 1.0, LINE)
	draw_set_transform_matrix(_place(at, half))
	draw_circle(Vector2.ZERO, 1.0, c)
	draw_set_transform_matrix(_base())


func _shape(points: Array, c: Color) -> void:
	draw_colored_polygon(points, c)
	draw_polyline(points + [points[0]], LINE, 0.011, true)
