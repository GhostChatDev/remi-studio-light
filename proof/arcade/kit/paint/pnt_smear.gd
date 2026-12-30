class_name PntSmear
extends Node2D
## The one or two drawn pictures between two poses of a blow: the end of the blade as a few strokes of a dry brush along its true way, and the blade
## itself once or twice more on that way. They stand for two steps, like drawings in twos, tear open and are gone after six, also when a hit stops the time.
## PntSkin feeds it; a tool or a game can too:  smear.stroke([PackedVector3Array of base and tip for each moment], ...)

const HOLD: int = 2                        # steps a drawing stands
const FADE: int = 4                        # steps until its paint is gone
const MOST: int = 3
const WIDTH: Array[float] = [0.55, 0.62, 0.80, 0.95]      # part of the blade that paints, for each weight

static var _paint: Texture2D = null

var strokes: Array[Dictionary] = []        # {poly, uv, copies, age, dark}
var behind: bool = false                   # this one lies under the figure
var colours: Array[Color] = [Color("#d8c9a0"), Color("#b98a55"), Color("#2f7f86")]
var spares: Vector3 = Vector3.ZERO         # a round place, x y and radius in px, where nearly no paint falls: her face
var light: Color = Color("#fff1dc")
var _nodes: Array[Node2D] = []


class One:
	extends Node2D
	var s: Dictionary = {}

	func _draw() -> void:
		if s.is_empty():
			return
		for i in (s.poly as Array).size():
			var c := Color(1, 1, 1, s.strong[i])
			if (s.poly[i] as PackedVector2Array).size() == 4:          # may be as thin as they like
				draw_primitive(s.poly[i], _thin(s, i, c), s.uv[i], PntSmear._paint)
			else:
				draw_polygon(s.poly[i], PackedColorArray([c]), s.uv[i], PntSmear._paint)

	## Over the place it spares the paint thins out softly.
	func _thin(it: Dictionary, i: int, c: Color) -> PackedColorArray:
		var out := PackedColorArray([c, c, c, c])
		var hole: Vector3 = it.get("spares", Vector3.ZERO)
		if hole.z > 0.0:
			for k in 4:
				out[k].a *= smoothstep(hole.z * 0.6, hole.z * 1.8, it.poly[i][k].distance_to(Vector2(hole.x, hole.y)))
		return out


func _init() -> void:
	if _paint == null:
		var file := (get_script() as Script).resource_path.get_base_dir() + "/strokes.png"
		_paint = load(file)
	for i in MOST:
		var n := One.new()
		var m := ShaderMaterial.new()
		m.shader = preload("pnt_smear.gdshader")
		n.material = m
		n.visible = false
		add_child(n)
		_nodes.append(n)


## The youngest one goes: it became another one, on the other side of her.
func take_back() -> void:
	if not strokes.is_empty() and strokes[0].age <= 1:
		strokes.pop_front()
		_show()


func forget() -> void:
	strokes.clear()
	_show()


## way: for each moment [inner end of the blade, its point] in px of this node, old to new. wide: half the width of the blade. dark: 0 to 1.
## copies: how often the blade itself is seen once more; 0: way is a band and has its two edges. goes_on: it takes the place of the last one. weight: 1 light (thin lines) to 4 (one broad stroke). floor_y: no paint below this line.
## part: which part of the whole brush stroke this is, 0 its old end, 1 the blade: for a band that goes on behind her.
func stroke(way: Array, wide: float, dark: float = 0.0, copies: int = 1, goes_on: bool = false, weight: int = 2, floor_y: float = INF, part: Vector2 = Vector2(0, 1)) -> void:
	if way.size() < 2:
		return
	var s := {"poly": [], "uv": [], "strong": [], "age": 0, "dark": dark, "weight": weight, "part": part, "spares": spares}
	var n := way.size()
	var far := 0.0
	var side := 0.0
	for i in n - 1:                             # how much the blade goes sideways: a thrust draws lines, no fan
		var along: Vector2 = (way[i + 1][1] - way[i + 1][0] as Vector2).normalized()
		far += (way[i + 1][1] - way[i][1] as Vector2).length()
		side += absf(along.cross(way[i + 1][1] - way[i][1]))
	var blade: float = maxf((way[n - 1][1] as Vector2).distance_to(way[n - 1][0]), wide * 2.0)
	var fine := _round(way)
	if copies == 0:                             # a band: way has its two edges
		_fan(s, fine, 0, fine.size() - 1, 1.0, floor_y)
	elif side > far * 0.40:
		_fans(s, fine, WIDTH[clampi(weight, 1, 4) - 1], floor_y)
	elif far > wide:
		var from: Vector2 = way[0][0]
		var to: Vector2 = way[n - 1][1]
		var d := (to - from).normalized()
		var o := d.orthogonal() * wide * 1.15
		_quad(s, [from - o * 0.7, to + d * wide - o * 0.4, to + d * wide + o * 0.4, from + o * 0.7], [Vector2(0, 0.35), Vector2(0.94, 0.35), Vector2(0.94, 0.98), Vector2(0, 0.98)], floor_y)
	for c in copies:                            # the blade itself, once or twice more on its way: a flat drawing (x above 1.5 tells the shader)
		var i := clampi(roundi((n - 1) * (0.66 - 0.30 * c)), 0, n - 1)
		var base: Vector2 = way[i][0]
		var tip: Vector2 = way[i][1]
		if base.distance_to(tip) < blade * 0.6 or tip.distance_to(way[n - 1][1]) < wide * 1.6 or maxf(base.y, tip.y) > floor_y - 1.0:      # it points at us, or lies under the true one
			continue
		var o := (tip - base).orthogonal().normalized() * wide * 0.9
		if o.dot(way[n - 1][1] - tip) < 0.0:       # o: the side that goes ahead, there it has the most paint
			o = -o
		s.poly.append(PackedVector2Array([base - o * 0.3, base.lerp(tip, 0.35) - o, base.lerp(tip, 0.8) - o * 0.8, tip, base.lerp(tip, 0.7) + o, base.lerp(tip, 0.3) + o * 0.8, base + o * 0.3]))
		s.uv.append(PackedVector2Array([Vector2(2, 0.5), Vector2(2.35, 1), Vector2(2.8, 1), Vector2(3, 0.8), Vector2(2.7, 0), Vector2(2.3, 0), Vector2(2, 0.4)]))
		s.strong.append(0.72 - 0.26 * c)
	if not strokes.is_empty() and strokes[0].age <= 1 and goes_on:
		strokes.pop_front()
	if s.poly.is_empty():
		_show()
		return
	strokes.push_front(s)
	if strokes.size() > MOST:
		strokes.pop_back()
	_show()


## The same way without corners: two more places between any two.
static func _round(way: Array) -> Array:
	var out := []
	var n := way.size()
	for i in n - 1:
		for k in 3:
			var one := []
			for e in 2:
				var a: Vector2 = way[maxi(i - 1, 0)][e]
				var d: Vector2 = way[mini(i + 2, n - 1)][e]
				one.append((way[i][e] as Vector2).cubic_interpolate(way[i + 1][e], a, d, k / 3.0))
			out.append(one)
	out.append([way[n - 1][0], way[n - 1][1]])
	return out


## The fan, new for each stretch in which the point goes one way round: where it turns back, a new one begins, so no paint is folded.
func _fans(s: Dictionary, way: Array, share: float, floor_y: float) -> void:
	var from := 0
	var n := way.size()
	var sign_ := 0.0
	for i in range(1, n):
		var turn: float = (way[i - 1][1] - way[i - 1][0] as Vector2).cross(way[i][1] - way[i][0])
		if sign_ != 0.0 and signf(turn) != sign_ and absf(turn) > 1.0:
			_fan(s, way, from, i - 1, share, floor_y)
			from = i - 1
		if absf(turn) > 1.0:
			sign_ = signf(turn)
	_fan(s, way, from, n - 1, share, floor_y)


func _fan(s: Dictionary, way: Array, from: int, to: int, share: float, floor_y: float) -> void:
	if to <= from:
		return
	for i in range(from, to):
		var a := lerpf(s.part.x, s.part.y, (i - from) / float(to - from))
		var b := lerpf(s.part.x, s.part.y, (i + 1 - from) / float(to - from))
		# four corners; the fan is narrow where it began
		var ia: Vector2 = (way[i][1] as Vector2).lerp(way[i][0], share * (0.25 + 0.75 * smoothstep(0.0, 0.7, a)))
		var ib: Vector2 = (way[i + 1][1] as Vector2).lerp(way[i + 1][0], share * (0.25 + 0.75 * smoothstep(0.0, 0.7, b)))
		var steps := 4                          # small pieces, or the paint shears
		for k in steps:
			var u := k / float(steps)
			var w := (k + 1) / float(steps)
			_quad(s, [ia.lerp(way[i][1], u), ib.lerp(way[i + 1][1], u), ib.lerp(way[i + 1][1], w), ia.lerp(way[i][1], w)], [Vector2(a, u), Vector2(b, u), Vector2(b, w), Vector2(a, w)], floor_y)


func _quad(s: Dictionary, at: Array, uv: Array, floor_y: float) -> void:
	var quad := PackedVector2Array(at)
	for i in 4:
		quad[i].y = minf(quad[i].y, floor_y)
	if absf(_area(quad)) < 0.4:
		return
	s.poly.append(quad)
	s.uv.append(PackedVector2Array(uv))
	s.strong.append(1.0)


static func _area(p: PackedVector2Array) -> float:
	var out := 0.0
	for i in p.size():
		out += p[i].cross(p[(i + 1) % p.size()])
	return out * 0.5


## One step of time.
func step() -> void:
	if strokes.is_empty():
		return
	for s in strokes:
		s.age += 1
	strokes = strokes.filter(func(s: Dictionary) -> bool: return s.age < HOLD + FADE)
	_show()


func _show() -> void:
	for i in MOST:
		var n: One = _nodes[i]
		n.visible = i < strokes.size()
		if not n.visible:
			continue
		var s := strokes[i]
		if n.s != s:
			n.s = s
			n.queue_redraw()
		var m := n.material as ShaderMaterial
		m.set_shader_parameter("old", clampf((s.age - HOLD + 1) / float(FADE + 1), 0.0, 1.0) if s.age >= HOLD else 0.0)
		m.set_shader_parameter("dark", s.dark)
		m.set_shader_parameter("weight", float(s.weight))
		m.set_shader_parameter("edge", colours[0])
		m.set_shader_parameter("blade", colours[1])
		m.set_shader_parameter("band", colours[2])
		m.set_shader_parameter("light", light)
