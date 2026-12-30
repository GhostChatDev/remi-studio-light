class_name WldShores
extends RefCounted
## What a place shows between its decks and its water, and the soft darkness or mist that a level asks for behind the play:
##   the houses upside down in the water behind a deck, with rows of ripples that get smaller with the distance
##   under each light a warm streak in the water, which goes out with the light
##   shade: 2930 420 0.2 in level.txt
## WldPlace builds it once; nothing here moves by itself, the shaders do that.

const LONGEST: float = 250.0          # px a streak reaches down
const MIRROR: float = 0.30            # how strong a house is seen in the water
const LONG_DECK: float = 500.0        # px: only under a deck so long there is open water worth it
const SHADES: String = """shader_type canvas_item;
#include "res://kit/world/wld_light.gdshaderinc"
uniform float night = 0.0;
varying vec4 own;
void vertex() { own = COLOR; }
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	COLOR = vec4(own.r > 0.5 ? haze_colour * 1.12 : shade * 0.30, own.a * (own.r > 0.5 ? 1.0 : mix(0.3, 1.0, night)) * (1.0 - smoothstep(0.10, 1.0, r)));   // a darker place is for the lamps: by day little of it
}
"""


## -> the lengths of deck that stand over open water: [{"from", "to", "board", "water": y}]
static func spans(ground: WldGround) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for b: Dictionary in ground.boards:
		if b.wears != "wood":
			continue
		for w: Dictionary in ground.level.waters:
			var from := maxf(b.from, w.from)
			var to := minf(b.to, w.to)
			if to - from < LONG_DECK:
				continue
			var mid: float = b.line[int((from + to) * 0.5) - b.from]
			if mid + WldMaker.DECK < w.y - 20.0 and mid > w.y - 260.0:
				out.append({"from": from, "to": to, "board": b, "water": w.y})
	return out


static func build(place: WldPlace, rng: RandomNumberGenerator) -> void:
	_shades(place)
	for s in spans(place.ground):
		_ripples(place, s)
		_mirrors(place, s)
	_streaks(place, rng)


static func _shades(place: WldPlace) -> void:
	if place.level.shades.is_empty():
		return
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADES
	place.flock.append(m)
	var q := _Quads.new()
	for s: Dictionary in place.level.shades:
		var y := float(place.ground.stands(s.x, -WldGround.NOTHING))
		y = y if y < WldGround.NOTHING else float(place.level.base)
		q.add(Rect2(s.x - s.half, y - 480.0, s.half * 2.0, 640.0), Rect2(0, 0, 1, 1), [Color(float(s.much < 0.0), 0, 0, absf(s.much))])
	q.put(place, m, null, WldPlace.Z.veil - 1)


static func _under(s: Dictionary, x: float) -> float:
	return float(s.board.line[clampi(int(x) - s.board.from, 0, s.board.line.size() - 1)]) + WldMaker.DECK - 6.0


static func _ripples(place: WldPlace, s: Dictionary) -> void:
	var m := place.material("wld_shore")
	var q := _Quads.new()
	var x: float = s.from
	while x < s.to:
		var to := minf(x + 64.0, s.to)
		var ends := smoothstep(0.0, 90.0, minf(x - s.from, s.to - x))
		var ends_2 := smoothstep(0.0, 90.0, minf(to - s.from, s.to - to))
		q.four([Vector2(x, _under(s, x)), Vector2(to, _under(s, to)), Vector2(to, s.water + 40.0), Vector2(x, s.water + 40.0)], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO],
			[Color(0, 0, 0, ends), Color(0, 0, 0, ends_2), Color(0, 1, 0, ends_2), Color(0, 1, 0, ends)])
		x = to
	q.put(place, m, null, WldPlace.Z["far things"] - 1)
	place.shores.append(m)


## The feet of the houses that stand on the deck, turned over: what the water behind it would show.
static func _mirrors(place: WldPlace, s: Dictionary) -> void:
	var known := {}
	for p: Dictionary in place.book.list("props"):
		known[p.id] = p
	var by_file := {}
	var times := {}
	for t: Dictionary in place.level.things:
		if not known.has(t.id):
			continue
		var p := WldBook.version(known, t.id, int(times.get(t.id, 0)))
		times[t.id] = int(times.get(t.id, 0)) + 1
		if t.lane != "back" or t.x < s.from + 40.0 or t.x > s.to - 40.0 or p.foot[1] < 180.0 or p.get("kind", "") in ["boat", "reeds"]:
			continue
		if not by_file.has(p.file):
			by_file[p.file] = _Quads.new()
		var foot := WldMaker.foot(t, place.ground, place.book.list("props"), place.side)
		var way: float = (-1.0 if t.flip else 1.0) * place.side
		var top := _under(s, t.x)
		var deep: float = s.water + 40.0 - top
		var box: Rect2 = Rect2(p.box[0], p.box[1], p.box[2], p.box[3])
		var paint: Texture2D = place.book.texture(p.file)
		if paint == null or foot.y > s.water:
			continue
		var page := Vector2(paint.get_size()) * place.book.smaller
		var a: float = foot.x - p.foot[0] * t.size * way
		var b: float = a + box.size.x * t.size * way
		var low: float = (box.position.y + p.foot[1]) / page.y
		var high: float = (box.position.y + p.foot[1] - deep / t.size) / page.y
		var u0 := box.position.x / page.x
		var u1 := box.end.x / page.x
		by_file[p.file].four([Vector2(a, top), Vector2(b, top), Vector2(b, top + deep), Vector2(a, top + deep)], [Vector2(u0, low), Vector2(u1, low), Vector2(u1, high), Vector2(u0, high)],
			[Color(1, 0, 0, MIRROR), Color(1, 0, 0, MIRROR), Color(1, 1, 0, MIRROR), Color(1, 1, 0, MIRROR)])
	for file: String in by_file:
		var m := place.material("wld_shore")
		m.set_shader_parameter("mirrors", 1.0)
		m.set_shader_parameter("light", place.book.light_of(file))
		by_file[file].put(place, m, place.book.texture(file), WldPlace.Z["far things"] - 2)


## kind of light -> (half as wide, how long, how strong)
const FORMS: Dictionary = {"lamp": Vector3(15, 250, 1.0), "window": Vector3(17, 190, 0.70), "fire": Vector3(26, 250, 0.95), "lampion": Vector3(11, 180, 0.75), "ember": Vector3(9, 120, 0.5)}


static func _streaks(place: WldPlace, rng: RandomNumberGenerator) -> void:
	var near := _Quads.new()
	var behind := _Quads.new()
	var decks := spans(place.ground)
	for n in place.lights.list.size():
		var l: Dictionary = place.lights.list[n]
		var form: Vector3 = FORMS.get(l.kind, Vector3.ZERO)
		var y := place.ground.water(l.at.x)
		if form.x == 0.0 or y >= WldGround.NOTHING or l.at.y > y or y - l.at.y > 860.0 or float(place.ground.top(l.at.x)) < y + 60.0:
			continue
		var far_up := clampf(1.15 - (y - l.at.y) / 1100.0, 0.3, 1.0)                 # what hangs high lies fainter in the water
		var c := Color(rng.randf(), form.z * far_up, form.x / 100.0, WldLights.mark(n))
		near.add(Rect2(l.at.x - form.x * 2.0, y + 3.0, form.x * 4.0, minf(form.y * rng.randf_range(0.8, 1.0), LONGEST)), Rect2(0, 0, 1, 1), [c])
		for s in decks:
			if l.at.x > s.from and l.at.x < s.to and l.at.y < _under(s, l.at.x):
				var top := _under(s, l.at.x) + 8.0
				behind.add(Rect2(l.at.x - form.x * 1.4, top, form.x * 2.8, (s.water - top) * 1.9), Rect2(0, 0, 1, 1), [Color(c.r, c.g * 0.7, c.b * 0.7, c.a)])
				break
	for one: Array in [[near, WldPlace.Z.pool + 1], [behind, WldPlace.Z["far things"] - 1]]:
		if not (one[0] as _Quads).index.is_empty():
			var m := place.material("wld_streak")
			m.set_shader_parameter("lights", place.lights.texture)
			(one[0] as _Quads).put(place, m, null, one[1])


class _Quads:
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	var c := PackedColorArray()
	var index := PackedInt32Array()

	func add(r: Rect2, u: Rect2, colours: Array) -> void:
		var e := r.end
		var f := u.end
		var all: Array = colours if colours.size() == 4 else [colours[0], colours[0], colours[0], colours[0]]
		four([r.position, Vector2(e.x, r.position.y), e, Vector2(r.position.x, e.y)], [u.position, Vector2(f.x, u.position.y), f, Vector2(u.position.x, f.y)], all)

	func four(points: Array, uvs: Array, colours: Array) -> void:
		var n := v.size()
		for k in 4:
			v.append(points[k])
			uv.append(uvs[k])
			c.append(colours[k])
		for k: int in [0, 1, 2, 0, 2, 3]:
			index.append(n + k)

	func put(place: WldPlace, m: ShaderMaterial, texture: Texture2D, z: int) -> void:
		if not index.is_empty():
			place.add_child(WldMaker.mesh(v, uv, c, index, m, texture, z))
