extends TestKit
## Clothes and plates against the body under them: in the poses a fight shows most, no skin or trouser may come out through its cover.

const POSES: Array[Array] = [["idle", "loop", 0.0], ["guard_idle", "loop", 0.2], ["walk_f", "loop", 0.25], ["crouch", "loop", 0.0], ["jab_r", "active", 0.0], ["hit_high", "stun", 0.2], ["block_high", "loop", 0.0]]
## [cover, what lies under it]
const PAIRS: Array[Array] = [["coat", ["torso", "leg"]], ["cape", ["torso", "arm"]], ["plates", ["arm", "leg"]], ["breast", ["torso"]], ["hair", ["skull"]], ["belt", ["torso", "coat"]]]
const DEEP: float = 0.045            ## metres under the body's surface where its cover is looked for
const MOST_CM2: float = 4.0          ## of a body may stand out through one cover in one pose
const CELL: float = 0.05

var place := PackedVector3Array()
var mesh: RigMesh
var bones: RigBones
var hips := Transform3D.IDENTITY     ## of the pose, from the floor point
var grid: Dictionary[Vector3i, PackedInt32Array] = {}


func run() -> void:
	for id: String in RigLooks.names():
		_look(id)


func _look(id: String) -> void:
	var b: RigBody3 = RigBody3.build(RigLooks.ALL[id])
	root.add_child(b)
	bones = b.bones
	mesh = RigSkin.build(b.look, b.bones)
	var worst: Dictionary = {}
	var low: float = 9.0
	for p: Array in POSES:
		b.snap(p[0], p[1], p[2])
		for i in 30:                                       # loose cloth comes to rest
			b.pose(p[0], p[1], p[2])
		_bend(b)
		for r: Vector2i in mesh.marks.get("coat", []):
			for i in range(r.x, r.y):
				low = minf(low, place[mesh.index[i]].y)
		for pair: Array in PAIRS:
			if not mesh.marks.has(pair[0]) or (pair[0] == "hair" and p[0] != "idle"):
				continue
			var out: Array = _pokes(pair[0], pair[1])
			if not worst.has(pair[0]) or out[0] > worst[pair[0]][0]:
				worst[pair[0]] = [out[0], p[0], out[1]]
	for cover: String in worst:
		check(worst[cover][0] < MOST_CM2, "%s: at most %.1f cm2 of the body stand out through the %s (%s, near %v)" % [id, worst[cover][0], cover, worst[cover][1], worst[cover][2]])
	if mesh.marks.has("coat"):
		check(low > -0.02, "%s: the coat stays above the floor, also in the crouch (lowest %.3f m)" % [id, low])
	b.free()


## The skin in its pose, worked out like the graphics card does.
func _bend(b: RigBody3) -> void:
	var bone: Array[Transform3D] = []
	for i in b.skeleton.get_bone_count():
		bone.append(b.skeleton.get_bone_global_pose(i) * b.skeleton.get_bone_global_rest(i).affine_inverse())
	hips = b.skeleton.get_bone_global_pose(RigBones.HIPS)
	place.resize(mesh.verts.size())
	for i in place.size():
		var p := Vector3.ZERO
		for n in 4:
			var w: float = mesh.weights[i * 4 + n]
			if w > 0.0:
				p += bone[mesh.bones[i * 4 + n]] * mesh.verts[i] * w
		place[i] = p


## Square centimetres of the parts whose cover lies behind the surface instead of before it, and the middle of the worst place.
func _pokes(cover: String, under: Array) -> Array:
	grid.clear()
	var rim: Dictionary = _rim(cover)
	for r: Vector2i in mesh.marks[cover]:
		for i in range(r.x, r.y, 3):
			if rim.has(i):
				continue
			var box := AABB(place[mesh.index[i]], Vector3.ZERO).expand(place[mesh.index[i + 1]]).expand(place[mesh.index[i + 2]])
			var from := Vector3i((box.position / CELL).floor())
			var to := Vector3i((box.end / CELL).floor())
			for x in range(from.x, to.x + 1):
				for y in range(from.y, to.y + 1):
					for z in range(from.z, to.z + 1):
						var c := Vector3i(x, y, z)
						if not grid.has(c):
							grid[c] = PackedInt32Array()
						grid[c].append(i)
	var area: float = 0.0
	var worst: float = 0.0
	var where := Vector3.ZERO
	for part: String in under:
		for r: Vector2i in mesh.marks.get(part, []):
			for i in range(r.x, r.y, 3):
				var p0: Vector3 = place[mesh.index[i]]
				var p1: Vector3 = place[mesh.index[i + 1]]
				var p2: Vector3 = place[mesh.index[i + 2]]
				var across: Vector3 = (p2 - p0).cross(p1 - p0)
				var size: float = across.length() / 2.0
				if size < 0.000001:
					continue
				var mid: Vector3 = (p0 + p1 + p2) / 3.0
				var n: Vector3 = across.normalized()
				if _free(cover, i, mid, n):
					continue
				var own: int = _bone(i) if cover == "plates" else -1
				if _hits(mid, -n, DEEP, own) and not _hits(mid, n, 0.12, own):
					area += size
					if size > worst:
						worst = size
						where = mid
	return [area * 10000.0, where]


## Triangles at the open border of a cover, by their first index. There the body rightly comes out, so they prove nothing.
func _rim(cover: String) -> Dictionary:
	var used: Dictionary = {}
	for r: Vector2i in mesh.marks[cover]:
		for i in range(r.x, r.y, 3):
			for n in 3:
				var a := Vector3i((mesh.verts[mesh.index[i + n]] * 10000.0).round())
				var b := Vector3i((mesh.verts[mesh.index[i + (n + 1) % 3]] * 10000.0).round())
				var key: Array = [a, b] if a < b else [b, a]
				if not used.has(key):
					used[key] = []
				used[key].append(i)
	var out: Dictionary = {}
	for key: Array in used:
		if used[key].size() == 1:
			out[used[key][0]] = true
	return out


## What may rightly come out: legs through the open front of a coat, an arm beyond the hem of a cape and its lower side, the flat step where two garments meet.
func _free(cover: String, i: int, mid: Vector3, n: Vector3) -> bool:
	if cover == "coat":
		return n.dot(hips.basis.z) < 0.1 or (hips.affine_inverse() * mid).z < 0.03
	if cover == "cape":
		if n.y < 0.2 and mesh.bones[mesh.index[i] * 4] in [RigBones.UARM_L, RigBones.UARM_R]:
			return true
		var p: Vector3 = mesh.verts[mesh.index[i]]
		for a: int in [RigBones.UARM_L, RigBones.UARM_R]:
			var way: Vector3 = p - bones.rest[a]
			if signf(way.x) == signf(bones.rest[a].x) and way.dot(RigBones.arm_dir(signf(p.x))) > 0.19 * bones.arm:
				return true
	if cover == "belt":
		var a: float = mesh.verts[mesh.index[i]].y
		return absf(mesh.verts[mesh.index[i + 1]].y - a) < 0.0005 and absf(mesh.verts[mesh.index[i + 2]].y - a) < 0.0005
	return false


## The bone that moves a triangle most.
func _bone(i: int) -> int:
	var v: int = mesh.index[i] * 4
	var best: int = 0
	for k in 4:
		if mesh.weights[v + k] > mesh.weights[v + best]:
			best = k
	return mesh.bones[v + best]


## Is there cover along the way? `own` looks only at the cover on that bone: a folded elbow may touch the plate of the other half.
func _hits(from: Vector3, way: Vector3, long: float, own: int = -1) -> bool:
	var seen: Dictionary[int, bool] = {}
	var steps: int = ceili(long / (CELL * 0.5))
	for s in steps + 1:
		var c := Vector3i(((from + way * long * s / steps) / CELL).floor())
		if not grid.has(c):
			continue
		for i: int in grid[c]:
			if seen.has(i) or (own >= 0 and _bone(i) != own):
				continue
			seen[i] = true
			var at: Variant = Geometry3D.segment_intersects_triangle(from, from + way * long, place[mesh.index[i]], place[mesh.index[i + 1]], place[mesh.index[i + 2]])
			if at != null:
				return true
	return false
