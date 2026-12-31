class_name HomBrick
extends RefCounted
## What houses are made of: boxes, gables and roofs, gathered by colour and then made one mesh. A colour is a Color or a word ("pane"), whatever paint() knows.
##   var t := {};  HomBrick.box(t, Color.RED, Vector3.ZERO, Vector3.ONE);  add_child(HomBrick.mesh(t, paint))


## Corners in the order of the clock, seen from the side that is looked at.
static func quad(t: Dictionary, colour: Variant, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	if not t.has(colour):
		t[colour] = SurfaceTool.new()
		t[colour].begin(Mesh.PRIMITIVE_TRIANGLES)
	t[colour].set_normal((c - a).cross(b - a).normalized())
	for p: Vector3 in [a, b, c, a, c, d]:
		t[colour].add_vertex(p)


## without: sides that nobody sees, "top" or "bottom".
static func box(t: Dictionary, colour: Variant, at: Vector3, big: Vector3, turn: Basis = Basis.IDENTITY, without: String = "") -> void:
	var p: Array[Vector3] = []
	for i in 8:
		p.append(at + turn * (Vector3(1 if i & 1 else -1, 1 if i & 2 else -1, 1 if i & 4 else -1) * big * 0.5))
	for q: Array in [[2, 3, 7, 6], [6, 7, 5, 4], [7, 3, 1, 5], [2, 6, 4, 0], [3, 2, 0, 1], [4, 5, 1, 0]]:
		if q[0] == 2 and q[1] == 3 and without == "top" or q[0] == 4 and without == "bottom":
			continue
		quad(t, colour, p[q[0]], p[q[1]], p[q[2]], p[q[3]])


## The two walls under a roof that end in a point. long_x: the ridge goes along x.
static func gable(t: Dictionary, colour: Variant, at: Vector3, w: float, d: float, rise: float, long_x: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var a := at + (Vector3(s * w * 0.5, 0, s * d * 0.5) if long_x else Vector3(-s * w * 0.5, 0, s * d * 0.5))
		var b := at + (Vector3(s * w * 0.5, 0, -s * d * 0.5) if long_x else Vector3(s * w * 0.5, 0, s * d * 0.5))
		var top := at + (Vector3(s * w * 0.5, rise, 0) if long_x else Vector3(0, rise, s * d * 0.5))
		quad(t, colour, top, b, a, a)


static func roof(t: Dictionary, colour: Variant, at: Vector3, w: float, d: float, rise: float, long_x: bool, thick: float, eaves: float) -> void:
	var half := (d if long_x else w) * 0.5
	var long := (w if long_x else d) + eaves * 2.0
	var slope := atan2(rise, half)
	var wide := half / cos(slope) + eaves
	for s: float in [-1.0, 1.0]:
		var off := (half + eaves * cos(slope)) * 0.5
		var y := rise * 0.5 - eaves * sin(slope) * 0.5 + thick * 0.5 / cos(slope)
		if long_x:
			box(t, colour, at + Vector3(0, y, s * off), Vector3(long, thick, wide + thick * 0.4), Basis(Vector3.RIGHT, s * slope))
		else:
			box(t, colour, at + Vector3(s * off, y, 0), Vector3(wide + thick * 0.4, thick, long), Basis(Vector3.BACK, -s * slope))


## Rows of tiles on such a roof: the lower edge of each row, a few tiles of another tone, and the ridge. The same numbers as for roof().
static func tiles(t: Dictionary, colour: Color, at: Vector3, w: float, d: float, rise: float, long_x: bool, thick: float, eaves: float) -> void:
	var half := (d if long_x else w) * 0.5
	var long := (w if long_x else d) + eaves * 2.0
	var slope := atan2(rise, half)
	var wide := half / cos(slope) + eaves
	var rows := maxi(roundi(wide / 0.62), 2)
	var along := Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = roundi(w * 100 + d * 7)
	for s: float in [-1.0, 1.0]:
		var out := Vector3(0, 0, s) if long_x else Vector3(s, 0, 0)
		var down := out * cos(slope) - Vector3(0, sin(slope), 0)
		var up := out * sin(slope) + Vector3(0, cos(slope), 0)
		var ridge := at + Vector3(0, rise + thick / cos(slope), 0)
		var turn := Basis(along, up, along.cross(up))
		for i in range(1, rows):
			box(t, colour.darkened(0.16), ridge + down * wide * i / rows + up * 0.012, Vector3(long, 0.025, 0.05), turn)
		for i in int(long * wide * 0.5):
			var row := rnd.randi_range(0, rows - 1)
			var spot := along * (rnd.randf_range(-0.46, 0.46) * long)
			box(t, colour.lightened(0.10) if i % 2 else colour.darkened(0.10), ridge + spot + down * wide * (row + 0.52) / rows + up * 0.008, Vector3(0.34, 0.02, wide / rows * 0.8), turn)
	box(t, colour.darkened(0.2), at + Vector3(0, rise + thick * 1.25, 0), along * (long + 0.06) + (Vector3.ONE - along) * 0.2)


## paint: func(colour) -> Material
static func mesh(t: Dictionary, paint: Callable) -> MeshInstance3D:
	var all := ArrayMesh.new()
	for colour: Variant in t:
		(t[colour] as SurfaceTool).commit(all)
		all.surface_set_material(all.get_surface_count() - 1, paint.call(colour))
	var out := MeshInstance3D.new()
	out.mesh = all
	return out
