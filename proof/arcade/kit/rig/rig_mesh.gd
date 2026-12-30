class_name RigMesh
extends RefCounted
## Builds one skinned mesh out of rings: every body part and garment is a tube of rings with a colour and bone weights.
## Colour alpha = shine (0 cloth .. 1 metal). UV.x = own light, UV.y = shade (1 open, 0 deep fold). UV2 = place on the cloth, for the weave.

class Ring:
	var at := Vector3.ZERO
	var side := Vector3.RIGHT        ## direction of angle 0
	var front := Vector3.FORWARD     ## direction of angle 90 degrees
	var w: float = 0.05              ## half width along side
	var f: float = 0.05              ## half depth to the front
	var b: float = 0.05              ## half depth to the back
	var box: float = 2.0             ## 2 = ellipse, 4 and more = rounded box
	var color := Color.WHITE
	var shade: float = 1.0
	var bones := PackedInt32Array([0, 0, 0, 0])
	var weights := PackedFloat32Array([1, 0, 0, 0])


var verts := PackedVector3Array()
var colors := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var bones := PackedInt32Array()
var weights := PackedFloat32Array()
var index := PackedInt32Array()
var hard_from := PackedInt32Array()     ## ranges [first, end) of vertices that keep sharp edges between parts
var marks: Dictionary = {}               ## name of a part -> places [first, end) in `index`, to ask later which triangle is what


## Gives everything added since index place `from` a name.
func mark(part: String, from: int) -> void:
	if index.size() > from:
		if not marks.has(part):
			marks[part] = []
		marks[part].append(Vector2i(from, index.size()))


static func ring(at: Vector3, w: float, f: float, b: float, color: Color, box: float = 2.0) -> Ring:
	var r := Ring.new()
	r.at = at
	r.w = w
	r.f = f
	r.b = b
	r.color = color
	r.box = box
	return r


## Weights between the bones of a chain: `s` is the way along the chain, `joints[i]` where bone i+1 begins, `soft` half the length of the bend.
static func along(s: float, chain: Array, joints: Array, soft: Array) -> Array:
	for i in joints.size():
		var j: float = joints[i]
		var e: float = soft[i]
		if s < j - e:
			return [PackedInt32Array([chain[i], 0, 0, 0]), PackedFloat32Array([1, 0, 0, 0])]
		if s < j + e:
			var k: float = smoothstep(j - e, j + e, s)
			return [PackedInt32Array([chain[i], chain[i + 1], 0, 0]), PackedFloat32Array([1.0 - k, k, 0, 0])]
	return [PackedInt32Array([chain[chain.size() - 1], 0, 0, 0]), PackedFloat32Array([1, 0, 0, 0])]


func vertex(p: Vector3, color: Color, b: PackedInt32Array, w: PackedFloat32Array, glow: float = 0.0, shade: float = 1.0, cloth := Vector2.ZERO) -> int:
	verts.append(p)
	colors.append(color)
	uv.append(Vector2(glow, shade))
	uv2.append(cloth)
	bones.append_array(b)
	weights.append_array(w)
	return verts.size() - 1


func tri(a: int, b: int, c: int) -> void:
	index.append(a)
	index.append(b)
	index.append(c)


## A tube through the rings. `push` (angle, ring number, place) -> metres outwards; `paint` (angle, ring number, place, colour) -> colour;
## `weigh` (place, ring) -> [bones, weights]. `closed` false leaves the seam open (coats). Gives back the first vertex.
func tube(rings: Array[Ring], sides: int, cap_first: bool, cap_last: bool, push := Callable(), paint := Callable(), weigh := Callable(), turns := PackedFloat32Array()) -> int:
	var first: int = verts.size()
	var has_push: bool = push.is_valid()
	var has_paint: bool = paint.is_valid()
	var has_weigh: bool = weigh.is_valid()
	var ca := PackedFloat32Array()
	var sa := PackedFloat32Array()
	for i in sides:
		var a: float = turns[i] if turns.size() == sides else TAU * i / sides
		ca.append(cos(a))
		sa.append(sin(a))
	var way: float = 0.0
	for n in rings.size():
		var r: Ring = rings[n]
		if n > 0:
			way += r.at.distance_to(rings[n - 1].at)
		for i in sides:
			var c: float = ca[i]
			var s: float = sa[i]
			var k: float = 1.0
			if r.box != 2.0:
				k = pow(pow(absf(c), r.box) + pow(absf(s), r.box), -1.0 / r.box)
			var d: Vector3 = r.side * (r.w * c * k) + r.front * ((r.f if s > 0.0 else r.b) * s * k)
			var p: Vector3 = r.at + d
			if has_push:
				p += (r.side * c + r.front * s) * float(push.call(atan2(s, c), n, p))
			var col: Color = paint.call(atan2(s, c), n, p, r.color) if has_paint else r.color
			var cloth := Vector2(float(i) / sides, way)
			if has_weigh:
				var bw: Array = weigh.call(p, r)
				vertex(p, col, bw[0], bw[1], 0.0, r.shade, cloth)
			else:
				vertex(p, col, r.bones, r.weights, 0.0, r.shade, cloth)
	# the front of a face must look outwards, whichever way the rings run
	var updown: float = 0.0
	for n in rings.size() - 1:
		updown += (rings[n + 1].at - rings[n].at).dot(rings[n].side.cross(rings[n].front))
	var rev: bool = updown < 0.0
	for n in rings.size() - 1:
		for i in sides:
			var a0: int = first + n * sides + i
			var a1: int = first + n * sides + (i + 1) % sides
			if rev:
				tri(a0, a1, a0 + sides)
				tri(a1, a1 + sides, a0 + sides)
			else:
				tri(a0, a0 + sides, a1)
				tri(a1, a0 + sides, a1 + sides)
	if cap_first:
		_cap(first, sides, rings[0], not rev)
	if cap_last:
		_cap(first + (rings.size() - 1) * sides, sides, rings[rings.size() - 1], rev)
	return first


func _cap(at: int, sides: int, r: Ring, forward: bool) -> void:
	var mid := Vector3.ZERO
	for i in sides:
		mid += verts[at + i]
	var c: int = vertex(mid / sides, colors[at], bones.slice(at * 4, at * 4 + 4), weights.slice(at * 4, at * 4 + 4), 0.0, r.shade)
	for i in sides:
		var j: int = (i + 1) % sides
		if forward:
			tri(at + i, at + j, c)
		else:
			tri(at + j, at + i, c)


## A ball or egg on one bone.
func ball(at: Vector3, size: Vector3, color: Color, bone: int, sides: int = 8, rows: int = 5, glow: float = 0.0, tilt := Basis.IDENTITY) -> void:
	var b := PackedInt32Array([bone, 0, 0, 0])
	var w := PackedFloat32Array([1, 0, 0, 0])
	var first: int = verts.size()
	for n in rows + 1:
		var v: float = PI * n / rows
		for i in sides:
			var a: float = TAU * i / sides
			vertex(at + tilt * (Vector3(cos(a) * sin(v), -cos(v), -sin(a) * sin(v)) * size), color, b, w, glow)
	for n in rows:
		for i in sides:
			var a0: int = first + n * sides + i
			var a1: int = first + n * sides + (i + 1) % sides
			if n > 0:
				tri(a0, a0 + sides, a1)
			if n < rows - 1:
				tri(a1, a0 + sides, a1 + sides)


## A box with sharp edges on one bone. `tip` makes the far end (its -Z end) smaller or larger.
func box(at: Vector3, half: Vector3, color: Color, bone: int, turn := Basis.IDENTITY, tip: float = 1.0, glow: float = 0.0) -> void:
	var b := PackedInt32Array([bone, 0, 0, 0])
	var w := PackedFloat32Array([1, 0, 0, 0])
	var from: int = verts.size()
	for axis in 3:
		for s: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = s
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = s
			var v := Vector3.ZERO
			v[(axis + 2) % 3] = 1.0
			var q: int = verts.size()
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var p: Vector3 = n + u * corner.x + v * corner.y
				var k: float = tip if p.z < 0.0 else 1.0
				vertex(at + turn * (Vector3(p.x * k, p.y * k, p.z) * half), color, b, w, glow)
			tri(q, q + 2, q + 1)
			tri(q, q + 3, q + 2)
	hard_from.append(from)
	hard_from.append(verts.size())


## A lock of hair, a horn, a finger of cloth: a thin tube that bends from `at` along `dir` and falls by `sag`.
func lock(at: Vector3, dir: Vector3, length: float, width: float, color: Color, b: PackedInt32Array, w: PackedFloat32Array, sag: float = 0.0, flat: float = 0.6, rows: int = 4, sides: int = 5) -> void:
	var rings: Array[Ring] = []
	var p: Vector3 = at
	var d: Vector3 = dir.normalized()
	for n in rows:
		var x: float = float(n) / (rows - 1)
		var thick: float = width * (sin(PI * (0.28 + 0.72 * x)) * 0.95 + 0.05)
		var up: Vector3 = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.BACK).normalized()
		var r: Ring = ring(p, thick, thick * flat, thick * flat, color.darkened(0.12 * (1.0 - x)))
		r.side = up
		r.front = up.cross(d)
		r.bones = b
		r.weights = w
		rings.append(r)
		p += d * (length / (rows - 1))
		d = (d + Vector3.DOWN * sag / rows).normalized()
	tube(rings, sides, false, false)


func triangles() -> int:
	return index.size() / 3


## Smooth normals, also over seams where two tubes share a place; boxes keep their edges.
func normals() -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(verts.size())
	for i in range(0, index.size(), 3):
		var a: int = index[i]
		var b: int = index[i + 1]
		var c: int = index[i + 2]
		var n: Vector3 = (verts[c] - verts[a]).cross(verts[b] - verts[a])
		out[a] += n
		out[b] += n
		out[c] += n
	var hard: int = 0
	var seen: Dictionary[Vector3i, int] = {}
	var twins: Array[Vector2i] = []
	for i in verts.size():
		while hard < hard_from.size() and i >= hard_from[hard + 1]:
			hard += 2
		if hard < hard_from.size() and i >= hard_from[hard]:
			continue
		var k := Vector3i((verts[i] * 20000.0).round())
		var other: int = seen.get(k, -1)
		if other < 0:
			seen[k] = i
		else:
			out[other] += out[i]
			twins.append(Vector2i(i, other))
	for t: Vector2i in twins:
		out[t.x] = out[t.y]
	for i in out.size():
		out[i] = out[i].normalized()
	return out


func commit() -> ArrayMesh:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_NORMAL] = normals()
	a[Mesh.ARRAY_COLOR] = colors
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv2
	a[Mesh.ARRAY_BONES] = bones
	a[Mesh.ARRAY_WEIGHTS] = weights
	a[Mesh.ARRAY_INDEX] = index
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
