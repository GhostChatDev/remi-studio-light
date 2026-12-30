class_name WldStrings
extends Node2D
## Strings from roof to roof with lampions, flags, bunches of flowers or washing. They hang by their own weight, swing in the wind, and when a stroke goes through them or somebody runs by.
## In level.txt:   string: 900 620 1700 560 lampions        from x and height to x and height, and what hangs on it: KINDS. sag=90 so many px it hangs through
## In place.txt:   hangs: yes        (the pictures of what hangs)
## place.strings.swing(rect, 1.0) pushes what hangs in a rectangle. place.strings.hit says how often something was struck.

signal struck(at: Vector2, what: String)

const POLE: float = 330.0            # px: so high a pole of a washing line may be, higher up it is tied to a house or a tree
const KINDS: Dictionary = {          # what hangs there by turns, px between two of them, how large, how heavy it swings
	"lampions": {"what": ["lampion_red", "lampion_gold", "lampion_long", "lampion_gold", "lampion_blue"], "gap": 118.0, "size": 0.92},
	"flags": {"what": ["flag_red", "flag_cream", "flag_gold", "flag_blue"], "gap": 47.0, "size": 0.74},
	"flowers": {"what": ["bunch", "bunch_small", "bunch_small"], "gap": 66.0, "size": 0.86},
	"feast": {"what": ["lampion_red", "bunch_small", "flag_gold", "lampion_gold", "bunch_small", "flag_red", "lampion_long", "bunch_small", "flag_blue"], "gap": 62.0, "size": 0.88},
	"washing": {"what": ["shirt", "socks", "sheet", "trousers", "scarf"], "gap": 122.0, "size": 1.0},
	"nets": {"what": ["net", "net", "lampion_long"], "gap": 116.0, "size": 1.05},
}
const PULL: float = 0.0052            # how fast it swings back, for each step
const LOSES: float = 0.982            # and what is left of a swing after a step
const MOST: float = 1.15              # the farthest it swings, from hanging straight down
const PAPER: float = 0.86         # how bright the paper of a lampion gets by night: it is the light in the picture, so its middle is far lighter than by day
const AIR: float = 0.78           # and the soft air round it, some 60 px of it to be seen
const SHINE: Dictionary = {"lampion_red": Vector2(31, 30), "lampion_gold": Vector2(34, 27), "lampion_long": Vector2(22, 38), "lampion_blue": Vector2(28, 28)}      # half as wide, half as high as the paper is

var _smokes: bool = false
var _far: bool = false
var strings: Array[Dictionary] = []   # {"points", "a", "b", "sag", "things": [{"u", "what", "angle", "speed", "size", "light", "at"}]}
var hit: int = 0
var paint: Texture2D
var _place: WldPlace
var _parts: Dictionary = {}
var _page: Vector2 = Vector2.ONE
var _glow: Node2D
var _rope: Node2D


static func make(place: WldPlace, far: bool = false) -> WldStrings:
	var s := WldStrings.new()
	s._far = far
	s._place = place
	s.z_as_relative = false
	s.z_index = WldPlace.Z["far things"] + 1 if far else WldPlace.Z.strings
	var d: Dictionary = place.book.data.get("hangs", {})
	s._parts = d.get("parts", {})
	var wanted: Array = place.level.strings.filter(func(one: Dictionary) -> bool: return one.get("far", false) == far)
	if not d.is_empty():
		s.paint = place.book.texture(String(d.file))
	elif not wanted.is_empty():
		place.book.problems.append("level.txt, line %d, hangs up a string, but the pictures for it are not painted. Write  hangs: yes  in place.txt and paint the place again" % int(wanted[0].line))
	if s.paint != null:
		s._page = Vector2(s.paint.get_size()) * place.book.smaller
		var m := place.material("wld_mesh")
		m.set_shader_parameter("light", place.book.light_of(String(d.file)))
		s.material = m
		if far:
			place._haze[m] = 0.30
		for one: Dictionary in wanted:
			s._hang(one)
	place.add_child(s)
	s._rope = Node2D.new()
	s._rope.show_behind_parent = true
	s._rope.draw.connect(s._draw_ropes)
	s.add_child(s._rope)
	s._glow = Node2D.new()
	s._glow.material = place.maker_glow
	s._glow.z_as_relative = false
	s._glow.z_index = s.z_index + 1
	if far:
		s._glow.modulate = Color(0.92, 0.92, 0.92)
	s._glow.draw.connect(s._draw_glow)
	s.add_child(s._glow)
	if far:
		return s
	place.ground.struck.connect(func(r: Rect2i) -> void: s.swing(Rect2(r), 1.0))
	return s


## A point of a string, u from 0 to 1.
static func hangs(a: Vector2, b: Vector2, sag: float, u: float) -> Vector2:
	return a.lerp(b, u) + Vector2(0, sag * 4.0 * u * (1.0 - u))


func _hang(one: Dictionary) -> void:
	var kind: Dictionary = KINDS[one.kind]
	var long_: float = one.a.distance_to(one.b)
	var s := {"a": one.a, "b": one.b, "sag": one.sag, "kind": one.kind, "things": [], "sway": 0.0}
	var many := maxi(int((long_ - 40.0) / kind.gap), 1)
	for i in many:
		var what: String = kind.what[(i + strings.size() * 2) % kind.what.size()]
		if not _parts.has(what):
			continue
		var u := (i + 0.5) / many
		var at := hangs(s.a, s.b, s.sag, u)
		var t := {"u": u, "what": what, "angle": 0.0, "speed": 0.0, "size": kind.size * (0.72 if _far else 1.0) * (0.92 + 0.16 * fposmod(sin(i * 7.7 + long_) * 43.0, 1.0)), "light": -1, "at": at}
		if SHINE.has(what):
			t.light = _place.lights.add(at + Vector2(0, 40), "lampion")
		s.things.append(t)
	strings.append(s)
	var burning: Array = s.things.filter(func(t: Dictionary) -> bool: return t.light >= 0)
	for k in range(1, burning.size(), 4):                          # a few of them light what stands below; more would be too many for the graphics card
		_place.add_lamp(burning[k].at + Vector2(0, 60), 380.0, burning[k].light, 0.55)


## What hangs in the rectangle is pushed. much: 1 a stroke, 0.2 somebody goes by. way: 0 away from the middle.
func swing(r: Rect2, much: float, way: float = 0.0) -> int:
	var many := 0
	for s in strings:
		for t: Dictionary in s.things:
			var body := Rect2(t.at - Vector2(34, 0) * t.size, Vector2(68, 92) * t.size)
			if not r.intersects(body):
				continue
			var to := way if way != 0.0 else (1.0 if body.get_center().x >= r.get_center().x else -1.0)
			t.speed = clampf(t.speed - to * 0.085 * much, -0.16, 0.16)
			many += 1
			if much > 0.6:
				hit += 1
				s.sway = minf(s.sway + 0.5, 1.5)
				struck.emit(t.at, t.what)
	return many


func step() -> void:
	if _place.lights.stirs or _smokes:
		_rope.queue_redraw()
	if strings.is_empty():
		return
	for a in ActWorld.actors if not _far else []:
		if absf(a.vel.x) + absf(a.vel.y) > 5.0:
			swing(Rect2(a.position - Vector2(a.size.x * 0.5, a.size.y), Vector2(a.size)), 0.16, signf(a.vel.x) if absf(a.vel.x) > 1.0 else 0.0)
	var blows := _place.blows()
	for s in strings:
		s.sway *= 0.97
		for t: Dictionary in s.things:
			var g := WldPlace.gust(t.at.x + t.u * 140.0, _place.clock)
			var light := 1.7 if t.what.begins_with("flag") else 1.0
			t.speed += -sin(t.angle) * PULL * (1.5 if light > 1.0 else 1.0) - blows * (0.20 + g) * 0.0021 * light
			t.speed *= LOSES
			t.angle = clampf(t.angle + t.speed, -MOST, MOST)
			var u: float = t.u
			t.at = hangs(s.a, s.b, s.sag, u) + Vector2(blows * 5.0 * g, blows * 4.0 * sin(_place.clock * 1.3 + u * 7.0) + s.sway * 7.0 * sin(_place.clock * 11.0 + u * 5.0)) * 4.0 * u * (1.0 - u)
			if t.light >= 0:
				_place.lights.list[t.light].at = t.at + Vector2(-sin(t.angle), cos(t.angle)) * 42.0 * t.size
	if _seen():
		queue_redraw()
		_glow.queue_redraw()
		_rope.queue_redraw()


func _seen() -> bool:
	return strings.any(func(s: Dictionary) -> bool: return s.b.x > _place.corner.x - 200 and s.a.x < _place.corner.x + WldPlace.VIEW.x + 200)


func _draw() -> void:
	if paint == null:
		return
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var index := PackedInt32Array()
	for s in strings:
		if s.b.x < _place.corner.x - 200 or s.a.x > _place.corner.x + WldPlace.VIEW.x + 200:
			continue
		for t: Dictionary in s.things:
			var b: Array = _parts[t.what]
			quad(v, uv, c, index, Transform2D(t.angle, Vector2(t.size, t.size), 0.0, t.at), Rect2(b[0], b[1], b[2], b[3]), Vector2(b[4], b[5]), _page, Color(0, 0, t.u, 1))
	if not index.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), index, v, c, uv, PackedInt32Array(), PackedFloat32Array(), paint.get_rid())


## A piece of a page, turned and set down: hold is the point of it that lies in the middle of the turn.
static func quad(v: PackedVector2Array, uv: PackedVector2Array, c: PackedColorArray, index: PackedInt32Array, how: Transform2D, box: Rect2, hold: Vector2, page: Vector2, colour: Color) -> void:
	var n := v.size()
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		v.append(how * (q * box.size - hold))
		uv.append((box.position + q * box.size) / page)
		c.append(colour)
	for k: int in [0, 1, 2, 0, 2, 3]:
		index.append(n + k)


func _draw_ropes() -> void:
	var dark := Color(_place.now.shade) * 0.34
	if _far:
		dark = dark.lerp(_place.mist_colour, 0.30)
	dark.a = 1.0
	for s in strings:
		if s.b.x < _place.corner.x - 200 or s.a.x > _place.corner.x + WldPlace.VIEW.x + 200:
			continue
		var line := PackedVector2Array([s.a])
		var was := [0.0, Vector2.ZERO]                          # between two things it bends as a rope does; what the wind does to them it does to the rope
		for t: Dictionary in s.things + [{"u": 1.0, "at": s.b}]:
			var off: Vector2 = t.at - hangs(s.a, s.b, s.sag, t.u)
			for k: float in [0.34, 0.67, 1.0]:
				line.append(hangs(s.a, s.b, s.sag, lerpf(was[0], t.u, k)) + was[1].lerp(off, k))
			was = [t.u, off]
		_rope.draw_polyline(line, dark, 2.0 if _far else 2.6, true)
		for at: Vector2 in [s.a, s.b] if not _far else []:        # a peg with a ring, and the rope tied round it
			var wood := Color(_place.now.shade) * Color(0.42, 0.34, 0.28)
			wood.a = 1.0
			var lit := Color(_place.now.key) * Color(0.55, 0.45, 0.35)
			lit.a = 1.0
			_rope.draw_line(at + Vector2(0, -11), at + Vector2(0, 9), wood, 9.0, true)
			_rope.draw_line(at + Vector2(-2, -10), at + Vector2(-2, 7), lit, 3.0, true)
			_rope.draw_arc(at + Vector2(0, 1), 5.5, 0.0, TAU, 14, dark, 2.6, true)
		if s.kind == "washing":                                  # a washing line that ends over a floor has a pole there
			for at: Vector2 in [s.a, s.b]:
				var foot := float(_place.ground.stands(at.x, at.y))
				if foot - at.y < POLE:
					_rope.draw_line(at - Vector2(0, 16), Vector2(at.x, foot + 4), Color(_place.now.shade) * Color(0.42, 0.34, 0.28), 11.0, true)
					_rope.draw_line(at - Vector2(2.5, 14), Vector2(at.x - 2.5, foot), Color(_place.now.key) * Color(0.62, 0.50, 0.38), 4.0, true)
	_draw_smoke()


## A lamp that went out just now leaves a thread of smoke, which the wind takes.
func _draw_smoke() -> void:
	_smokes = false
	for n in _place.lights.list.size():
		var much := _place.lights.puff(n)
		var at: Vector2 = _place.lights.list[n].at
		if much <= 0.0 or at.x < _place.corner.x - 100 or at.x > _place.corner.x + WldPlace.VIEW.x + 100:
			continue
		_smokes = true
		var age: float = _place.lights.list[n].age
		var line := PackedVector2Array()
		var tint := PackedColorArray()
		for k in 12:
			var u := k / 11.0
			line.append(at + Vector2(-_place.blows() * 60.0 * u * u + 9.0 * u * sin(u * 7.0 - age * 0.11 + n), -14.0 - u * (30.0 + age * 1.5)))
			tint.append(Color(0.80, 0.84, 0.92, 0.42 * much * sin(PI * minf(u + 0.12, 1.0))))
		_rope.draw_polyline_colors(line, tint, 4.0, true)


func _draw_glow() -> void:
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var index := PackedInt32Array()
	for s in strings:
		if s.b.x < _place.corner.x - 300 or s.a.x > _place.corner.x + WldPlace.VIEW.x + 300:
			continue
		for t: Dictionary in s.things:
			if t.light < 0:
				continue
			var half: Vector2 = SHINE[t.what]
			var how := Transform2D(t.angle, Vector2(t.size, t.size), 0.0, t.at)
			var mid := Vector2(0, 12.0 + half.y)
			_shine(v, uv, c, index, how, mid, half * 1.04, Color(t.u, PAPER, 0.15, WldLights.mark(t.light)))
			_shine(v, uv, c, index, how, mid, Vector2(150, 150), Color(t.u, AIR, 0.0, WldLights.mark(t.light)))
	if not index.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_glow.get_canvas_item(), index, v, c, uv)


static func _shine(v: PackedVector2Array, uv: PackedVector2Array, c: PackedColorArray, index: PackedInt32Array, how: Transform2D, mid: Vector2, half: Vector2, colour: Color) -> void:
	var n := v.size()
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		v.append(how * (mid + (q * 2.0 - Vector2.ONE) * half))
		uv.append(q)
		c.append(colour)
	for k: int in [0, 1, 2, 0, 2, 3]:
		index.append(n + k)
