class_name WldInk
extends RefCounted
## Collects painted strokes and small painted things and gives them to a canvas, all with one material (wld_signs.gdshader).
##   var ink := WldInk.new()
##   ink.thing(WldInk.LEAF, at, along, across, colour)          a small thing: half its length and half its width as vectors
##   ink.flush(self)                                            in _draw(): one call for all of them, however many
##   WldInk.stamp(self, shape, Transform2D(...), colour)        strokes made once (WldInk.stroke, WldHand.write), drawn at any place and size
## colour.a is how much paint is left, 1 to 0: it dries, it does not fade. For what has to be read to its end there is WldInk.veiled(colour, much).

enum { BRUSH, PENCIL, PUFF, LEAF, DROP, PAPER, GLOW, SPARK, WASH }

const KIND: float = 64.0
const SEEDS: int = 61
const LONGEST: float = 60.0            # widths of a stroke that u can count
const MOST: int = 400                  # things in one flush

static var _index: PackedInt32Array = []
static var _material: ShaderMaterial = null

var points: PackedVector2Array = []
var uvs: PackedVector2Array = []
var colours: PackedColorArray = []


## The one material of all signs. Its words `dark` and `way` follow the light of the place.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://kit/world/wld_signs.gdshader")
	return _material


static func at_uv(kind: int, u: float, v: float, of_seed: int) -> Vector2:
	return Vector2(kind * KIND + clampf(u, 0.0, LONGEST), (of_seed % SEEDS) * 4.0 + 2.0 + v)


## A colour whose paint does not dry grain by grain: all of it gets thinner together. much: 1 all of it, 0 gone.
static func veiled(colour: Color, much: float) -> Color:
	return Color(colour, 1.0 + much if much > 0.004 else 0.0)


## A small thing. `along`: from its middle to its head; `across`: from its middle to its side.
func thing(kind: int, at: Vector2, along: Vector2, across: Vector2, colour: Color, of_seed: int = 0) -> void:
	if points.size() >= MOST * 4 or colour.a <= 0.0:
		return
	points.append(at - along - across)
	points.append(at + along - across)
	points.append(at + along + across)
	points.append(at - along + across)
	var low := kind * KIND
	var y := (of_seed % SEEDS) * 4.0 + 2.0
	uvs.append(Vector2(low, y - 1.0))
	uvs.append(Vector2(low + 1.0, y - 1.0))
	uvs.append(Vector2(low + 1.0, y + 1.0))
	uvs.append(Vector2(low, y + 1.0))
	for i in 4:
		colours.append(colour)


func count() -> int:
	return points.size() / 4


func flush(on: CanvasItem) -> void:
	if points.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), index_for(count()), points, colours, uvs)
	points = PackedVector2Array()
	uvs = PackedVector2Array()
	colours = PackedColorArray()


static func index_for(n: int) -> PackedInt32Array:
	if _index.size() < n * 6:
		for i in range(_index.size() / 6, maxi(n, 64)):
			for k: int in [0, 1, 2, 0, 2, 3]:
				_index.append(i * 4 + k)
	return _index.slice(0, n * 6)


# --- strokes --------------------------------------------------------------------------------------------------------------------------------

## A shape made of strokes: {"points", "uvs", "index"}. Empty ones are filled by stroke().
static func shape() -> Dictionary:
	return {"points": PackedVector2Array(), "uvs": PackedVector2Array(), "index": PackedInt32Array()}


## Lays one stroke into a shape. way: some points, the hand goes softly through them. wide: half its breadth. press: breadth at the start, in the
## middle and at the end, 1 is all of it. part: how much of it is drawn already, 0 to 1. Both ends are round.
static func stroke(into: Dictionary, kind: int, way: PackedVector2Array, wide: float, press: Vector3 = Vector3(0.8, 1.0, 0.6), part: float = 1.0, of_seed: int = 0) -> void:
	if part <= 0.0 or way.size() < 2:
		return
	var line := smooth(way)
	var long := 0.0
	var at_: PackedFloat32Array = [0.0]
	for i in range(1, line.size()):
		long += line[i].distance_to(line[i - 1])
		at_.append(long)
	if long <= 0.0:
		return
	var points_: PackedVector2Array = into.points
	var uvs_: PackedVector2Array = into.uvs
	var index_: PackedInt32Array = into.index
	var first := points_.size()
	var end := long * minf(part, 1.0)
	var rows := 0
	var lay := func(p: Vector2, side: Vector2, half: float, u: float) -> void:
		points_.append(p - side * half)
		points_.append(p + side * half)
		uvs_.append(at_uv(kind, u, -1.0, of_seed))
		uvs_.append(at_uv(kind, u, 1.0, of_seed))
	var u0 := 1.0
	for i in line.size():
		if i > 0 and at_[i - 1] >= end - 0.0001:
			break
		var p := line[i]
		var far := at_[i]
		if far > end:
			p = line[i - 1].lerp(p, (end - at_[i - 1]) / maxf(far - at_[i - 1], 0.0001))
			far = end
		var dir := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := dir.orthogonal()
		var t := far / long
		var half := wide * (lerpf(press.x, press.y, smoothstep(0.0, 0.45, t)) if t < 0.45 else lerpf(press.y, press.z, smoothstep(0.45, 1.0, t)))
		var u := u0 + far / (wide * 2.0)
		if i == 0:
			for k: Vector2 in [Vector2(-0.96, 0.28), Vector2(-0.70, 0.71), Vector2(-0.30, 0.95)]:
				lay.call(p + dir * half * k.x, side, half * k.y, u + k.x * 0.5)
				rows += 1
		lay.call(p, side, half, u)
		rows += 1
		if far >= end - 0.0001 or i == line.size() - 1:
			for k: Vector2 in [Vector2(0.30, 0.95), Vector2(0.70, 0.71), Vector2(0.96, 0.28)]:
				lay.call(p + dir * half * k.x, side, half * k.y, u + k.x * 0.5)
				rows += 1
			break
	for i in rows - 1:
		var a := first + i * 2
		for k: int in [0, 1, 3, 0, 3, 2]:
			index_.append(a + k)
	into.points = points_
	into.uvs = uvs_
	into.index = index_


## A soft line through some points, in short pieces.
static func smooth(way: PackedVector2Array) -> PackedVector2Array:
	if way.size() == 2:
		return PackedVector2Array([way[0], way[0].lerp(way[1], 0.25), way[0].lerp(way[1], 0.5), way[0].lerp(way[1], 0.75), way[1]])
	var out := PackedVector2Array()
	for i in way.size() - 1:
		var before := way[i - 1] if i > 0 else way[0] * 2.0 - way[1]
		var after := way[i + 2] if i + 2 < way.size() else way[-1] * 2.0 - way[-2]
		for k in 5:
			out.append(way[i].cubic_interpolate(way[i + 1], before, after, k / 5.0))
	out.append(way[-1])
	return out


static func stamp(on: CanvasItem, made: Dictionary, place: Transform2D, colour: Color) -> void:
	if made.points.is_empty() or colour.a <= 0.0:
		return
	on.draw_set_transform_matrix(place)
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), made.index, made.points, PackedColorArray([colour]), made.uvs)
	on.draw_set_transform_matrix(Transform2D.IDENTITY)
