class_name MtrPacket
extends RefCounted
## Many painted pictures of one sheet, handed to the graphics card as ONE list of triangles.

var points := PackedVector2Array()
var uvs := PackedVector2Array()
var colours := PackedColorArray()
var index := PackedInt32Array()
var size: Vector2 = Vector2.ONE


func begin(sheet_size: Vector2) -> void:
	size = sheet_size
	points.clear()
	uvs.clear()
	colours.clear()
	index.clear()


## One picture: `to` turns a square from -0.5 to 0.5 into the place where it is seen.
func lay(r: Rect2, to: Transform2D, colour: Color) -> void:
	if colour.a <= 0.003 or points.size() > 8000:
		return
	var n := points.size()
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		points.append(to * (c - Vector2(0.5, 0.5)))
		uvs.append((r.position + r.size * c) / size)
		colours.append(colour)
	index.append_array([n, n + 1, n + 2, n, n + 2, n + 3])


## Upright, `wide` px wide at `at`.
func put(r: Rect2, at: Vector2, wide: float, colour: Color, turn: float = 0.0, thin: Vector2 = Vector2.ONE) -> void:
	var s := Vector2(wide, wide * r.size.y / r.size.x) * thin
	lay(r, Transform2D(turn, at) * Transform2D(Vector2(s.x, 0), Vector2(0, s.y), Vector2.ZERO), colour)


## A picture laid along a line of joints. from, to: the part of it that is used; half: px to each side; down: 1 when its lower edge is the one to the right of the way, -1 turned over;
## tones: how it is coloured at a place of it (0 to 1).
func along(r: Rect2, line: PackedVector2Array, from: float, to: float, half: float, down: float, tones: Callable) -> void:
	var first := points.size()
	var parts := line.size() - 1
	var way := line[0].direction_to(line[1])
	for i in parts + 1:
		if i < parts:                                              # a joint looks half way between its two parts
			way = (way + line[i].direction_to(line[i + 1])).normalized()
		else:
			way = line[i - 1].direction_to(line[i])
		var below := Vector2(-way.y, way.x) * half * down
		var u := lerpf(from, to, i / float(parts))
		var c: Color = tones.call(u)
		points.append_array([line[i] - below, line[i] + below])
		uvs.append_array([(r.position + r.size * Vector2(u, 0.0)) / size, (r.position + r.size * Vector2(u, 1.0)) / size])
		colours.append_array([c, c])
	for i in range(first, first + parts * 2, 2):
		index.append_array([i, i + 2, i + 3, i, i + 3, i + 1])


func count() -> int:
	return index.size() / 3


func show_on(item: CanvasItem, sheet: Texture2D) -> void:
	if not index.is_empty() and sheet != null:
		RenderingServer.canvas_item_add_triangle_array(item.get_canvas_item(), index, points, colours, uvs, PackedInt32Array(), PackedFloat32Array(), sheet.get_rid())
