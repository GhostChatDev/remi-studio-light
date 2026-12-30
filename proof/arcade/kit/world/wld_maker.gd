class_name WldMaker
extends RefCounted
## Puts the pieces of a place down: the edge that wears itself along the ground line and around its corners, the earth under it, decks on posts, things, tufts, lamps, smoke.

const UNDER_DECK: float = 60.0          # px that a bank goes on under a deck
const STEP: float = 32.0            # px between two cuts of the edge
const LOWEST: float = 8.0          # px over the line: up to there the edge is always whole
const MELT: float = 90.0            # px in which one kind of ground becomes the other
const AROUND: float = 190.0         # px the turf goes down at an open end or a wall
const DECK: float = 47.0            # px under the line that belong to a deck of wood; its posts begin there
const SLAB: float = 90.0            # px thick a ledge of stone is: one row of blocks
const CUT: float = 0.18             # how dark the lower rim of a slab gets; up to there it is cut straight, more (1.0) is ragged turf
const POSTS: float = 256.0          # px between two posts
const BACK: float = 22.0            # px the earth and the edge stay behind a painted end, which lies over them
const GRID: int = 32                # px between two values of the evened line
const EVEN_AT: float = 150.0        # px under the line from where on the earth goes by the evened line

var place: WldPlace
var book: WldBook
var ground: WldGround
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var glow: ShaderMaterial
var smoke: ShaderMaterial
var tufts: ShaderMaterial = null
var tufts_front: ShaderMaterial = null
var pools: Array[ShaderMaterial] = []
var _v: PackedVector2Array
var _uv: PackedVector2Array
var _c: PackedColorArray
var _i: PackedInt32Array
var _parts: Dictionary = {}         # the painted ends: name -> [x, y, wide, high] on their page
var _page: Vector2 = Vector2.ONE
var _out: float = 48.0              # px a cap hangs out over the end
var _even: PackedFloat32Array
var _glows: Array = []              # [Rect2, kind, power]
var _smokes: Array[Vector2] = []


func _init(place_: WldPlace, of_seed: int) -> void:
	place = place_
	book = place_.book
	ground = place_.ground
	rng.seed = of_seed


static func mesh(v: PackedVector2Array, uv: PackedVector2Array, c: PackedColorArray, index: PackedInt32Array, m: Material, texture: Texture2D, z: int) -> MeshInstance2D:
	var n := MeshInstance2D.new()
	if not v.is_empty():
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_INDEX] = index
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
		n.mesh = am
	n.material = m
	n.texture = texture
	n.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	n.z_as_relative = false
	n.z_index = z
	return n


func build() -> void:
	glow = place.material("wld_glow", false)
	place.flock.append(glow)
	smoke = place.material("wld_smoke")
	smoke.set_shader_parameter("bands", place._bands())
	_things()
	_lamps()
	if book.data.has("ground"):
		_ground(book.data.ground)
	if book.data.has("grass"):
		_grass(book.data.grass)
	for w: Dictionary in ground.level.waters:
		pools.append(place.pool(w))
	_smoke_and_splashes()


func _begin() -> void:
	_v = PackedVector2Array()
	_uv = PackedVector2Array()
	_c = PackedColorArray()
	_i = PackedInt32Array()


func _put(m: ShaderMaterial, texture: Texture2D, z: int) -> void:
	if not _v.is_empty():
		place.add_child(mesh(_v, _uv, _c, _i, m, texture, z))


func _quad(r: Rect2, uv: Rect2, c: Color) -> void:
	var n := _v.size()
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		_v.append(r.position + q * r.size)
		_uv.append(uv.position + q * uv.size)
		_c.append(c)
	for k: int in [0, 1, 2, 0, 2, 3]:
		_i.append(n + k)


# --- ground -------------------------------------------------------------------------------------------------------------------------------

func _ground(d: Dictionary) -> void:
	var strips: Array = d.get("strips", [])
	var paint := book.texture(String(d.get("file", "ground.webp")))
	var inner := book.texture(String(d.get("fill", "earth.webp")))
	if paint == null or inner == null or strips.is_empty():
		return
	var size := {"cuts": d.get("cuts", []), "cap_cuts": d.get("cap_cuts", []), "wide": book.num(d, "wide", 2048), "high": book.num(d, "high", 288), "line": book.num(d, "line", 100), "strips": strips, "deep": book.num(d, "deep", 0.0)}
	_parts = d.get("ends", {}).get("parts", {})                 # what is painted for the ends; own pictures have none, there the turf turns and goes down
	_out = book.num(d.get("ends", {}), "out", 48.0)
	var ends_paint := book.texture(String(d.ends.file)) if not _parts.is_empty() else null
	if ends_paint == null:
		_parts = {}
	_even_out()
	var earth := place.material("wld_earth")
	earth.set_shader_parameter("paint", inner)
	earth.set_shader_parameter("light", book.light_of(String(d.get("fill", "earth.webp"))))
	earth.set_shader_parameter("side", place.side)
	earth.set_shader_parameter("by_depth", 1.0 if size.deep > 0.0 else 0.0)
	_begin()
	for p: Dictionary in ground.pieces:
		_earth(p, size)
	_put(earth, null, WldPlace.Z.ground)
	var m := _edge_material(String(d.get("file", "ground.webp")))
	var ends: ShaderMaterial = null
	if not _parts.is_empty():
		_page = Vector2(ends_paint.get_size()) * book.smaller
		ends = _edge_material(String(d.ends.file))
		_begin()
		_finds()
		for p: Dictionary in ground.pieces:
			_faces(p)
		_put(ends, ends_paint, WldPlace.Z.ground)
	_begin()
	for p: Dictionary in ground.pieces:
		for r: Dictionary in runs(p):
			if p.wears[r.from] != "wood":
				_edge(p.points.slice(r.from, r.to + 1), _row(size, p.wears[r.from]), size, r.a, r.b)
	_put(m, paint, WldPlace.Z.ground)
	_begin()
	for p: Dictionary in ground.pieces:
		for r: Dictionary in runs(p):
			for right: bool in [false, true]:
				if (r.b if right else r.a) in ["open", "top"] and p.wears[r.from] != "wood":
					_cap(p.wears[r.from], p.points[r.to if right else r.from], right, p.points[r.to].x - p.points[r.from].x, size, func(x: float) -> float: return ground.top(x))
	_put(ends, ends_paint, WldPlace.Z.ground)
	_begin()
	var seen: Array = ground.boards.filter(func(b: Dictionary) -> bool: return b.wears != "unseen")
	for b: Dictionary in seen:
		_posts(b, size)
	_put(m, paint, WldPlace.Z.things)
	_begin()
	for b: Dictionary in seen:
		_deck(b, size)
	_put(m, paint, WldPlace.Z.ground)
	_begin()
	for b: Dictionary in seen:
		for right: bool in [false, true]:
			_cap(b.wears, b.points[-1 if right else 0], right, b.to - b.from, size, func(x: float) -> float: return b.line[clampi(roundi(x) - b.from, 0, b.line.size() - 1)], 0.0 if b.wears == "wood" else SLAB)
	_put(ends, ends_paint, WldPlace.Z.ground)


func _edge_material(file: String) -> ShaderMaterial:
	var m := place.material("wld_edge")
	m.set_shader_parameter("light", book.light_of(file))
	return m


## A ground cut into runs that wear one thing and have no wall in them. a and b say how a run ends:
## "" at the end of the place, "open", "top" of a wall, "foot" of a wall, "deck" of wood that begins there, "melt" into the next kind.
static func runs(p: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var last: int = p.points.size() - 1
	var steep := func(k: int) -> bool: return WldGround.sheer(p.points[k], p.points[k + 1])
	var i := 0
	while i < last:
		if steep.call(i):
			i += 1
			continue
		var j := i
		while j < last and p.wears[j] == p.wears[i] and not steep.call(j):
			j += 1
		var r := {"from": i, "to": j, "a": "", "b": ""}
		if i == 0:
			r.a = "open" if p.points[0].x > 2.0 else ""
		elif steep.call(i - 1):
			r.a = "top" if p.points[i - 1].y > p.points[i].y else "foot"
		else:
			r.a = "deck" if p.wears[i - 1] == "wood" else "melt"
		if j == last:
			r.b = "open" if p.points[last].x < p.get("wide", 1e9) - 2.0 else ""
		elif steep.call(j):
			r.b = "top" if p.points[j + 1].y > p.points[j].y else "foot"
		else:
			r.b = "deck" if p.wears[j] == "wood" else ""             # the next one melts in from its side
		out.append(r)
		i = j
	return out


func _row(size: Dictionary, wears: String) -> int:
	var at: int = size.strips.find(wears)
	if at < 0:
		var said := "level.txt asks for ground \"%s\", but place.txt paints only: %s. Paint the place again, then it is added" % [wears, ", ".join(size.strips)]
		if not said in book.problems:
			book.problems.append(said)
		at = 0
	return at


## The line without its steps, one value in GRID px: the earth is as dark on this side of a step as on the other.
func _even_out() -> void:
	_even = PackedFloat32Array()
	for i in ground.level.wide / GRID + 2:
		var sum := 0.0
		var much := 0.0
		for k in range(-16, 17):
			var y := ground.top(i * GRID + k * 18)
			if y < WldGround.NOTHING:
				var w := exp(-k * k / 90.0)
				sum += y * w
				much += w
		_even.append(sum / much if much > 0.0 else float(ground.level.base))


## Columns from the line down to the lower edge.
func _earth(p: Dictionary, size: Dictionary) -> void:
	var bottom := ground.level.deep + WldPlace.EDGE
	var painted := not _parts.is_empty()
	var ends: Array[float] = []                             # where it ends open, or a deck begins: a fill without painted faces is ragged there
	var last: int = p.points.size() - 1
	for i in last:
		var a: Vector2 = p.points[i]
		var b: Vector2 = p.points[i + 1]
		if p.wears[i] == "wood" or b.x - a.x < 0.5:
			continue
		if i == 0 and a.x > 2.0:
			a.x += BACK if painted else 0.0
			ends.append(a.x)
		elif i > 0 and p.wears[i - 1] == "wood":              # the bank goes on a little under a deck, there water or a ragged edge ends it
			ends.append(a.x - UNDER_DECK)
			_columns(a + Vector2(-UNDER_DECK + (BACK if painted else 0.0), 16), a + Vector2(0, 16), bottom, ends, size)
		elif i > 0 and painted and WldGround.sheer(p.points[i - 1], a) and p.points[i - 1].y > a.y:
			a.x += BACK
		elif i > 0 and painted and WldGround.sheer(p.points[i - 1], a):          # at the foot of a wall it goes on behind the wall
			a.x -= BACK
		if i == last - 1 and b.x < ground.level.wide - 2:
			b.x -= BACK if painted else 0.0
			ends.append(b.x)
		elif i < last - 1 and p.wears[i + 1] == "wood":
			ends.append(b.x + UNDER_DECK)
			_columns(b + Vector2(0, 16), b + Vector2(UNDER_DECK - (BACK if painted else 0.0), 16), bottom, ends, size)
		elif i < last - 1 and painted and WldGround.sheer(b, p.points[i + 2]) and p.points[i + 2].y > b.y:
			b.x -= BACK
		elif i < last - 1 and painted and WldGround.sheer(b, p.points[i + 2]):
			b.x += BACK
		_columns(a, b, bottom, ends, size)


func _columns(a: Vector2, b: Vector2, bottom: float, ends: Array[float], size: Dictionary) -> void:
	var parts := ceili((b.x - a.x) / 32.0)
	for k in parts:
		var from := _v.size()
		for u: Vector2 in [a.lerp(b, float(k) / parts), a.lerp(b, float(k + 1) / parts)]:
			var end := 1.0
			for x in ends:
				end = minf(end, absf(u.x - x) / 200.0)
			var even := lerpf(_even[int(u.x) / GRID], _even[int(u.x) / GRID + 1], fmod(u.x, GRID) / GRID)
			for q: float in [0.0, EVEN_AT, maxf(bottom - u.y, EVEN_AT + 1.0)]:
				var deep := q + (u.y - even) * minf(q / EVEN_AT, 1.0)
				_v.append(u + Vector2(0, q + (12.0 if q == 0.0 else 0.0)))
				_uv.append(Vector2(u.x / float(size.wide) * place.side, maxf(deep, 0.0) / maxf(size.deep, 1.0)))
				_c.append(Color(clampf(deep / 1000.0, 0.0, 1.0), clampf(end + 0.04 if end < 1.0 else 1.0, 0.0, 1.0), 0, 1))
		for q in 2:
			for w: int in [0, 3, 4, 0, 4, 1]:
				_i.append(from + q + w)


## The painted edge: a band along the line. On a slope it stands upright. Where nothing is painted for the ends, it turns at an open end and goes down with it.
func _edge(points: PackedVector2Array, row: int, size: Dictionary, end_a: String, end_b: String) -> void:
	var path: Array = []                                   # [at, the way that is "up" there, cover]
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var way := (b - a).normalized()
		var up := Vector2(way.y * 0.35, -1.0).normalized()
		var parts := maxi(ceili(a.distance_to(b) / STEP), 1)
		for k in parts + 1:
			path.append([a.lerp(b, float(k) / parts), up, 1.0])
	var first: Vector2 = points[0]
	var last: Vector2 = points[-1]
	for right: bool in [false, true]:
		var how := end_b if right else end_a
		var at := last if right else first
		var s := 1.0 if right else -1.0
		var more := []                                       # what comes behind the end, from it outward
		match how:
			"open", "top":
				if _parts.is_empty():
					for k in range(1, 7):
						var t := k / 6.0
						more.append([at + Vector2(-s * 5.0 * t, AROUND * t * t), Vector2(s, -0.15 - 0.8 * (1.0 - t) * (1.0 - t)).normalized(), 1.0 - t])
				else:                                        # it ends under the cap
					var rest := path.filter(func(q: Array) -> bool: return (at.x - q[0].x) * s > BACK + 12.0)
					if not rest.is_empty():
						path = rest
			"foot":                                          # its last blades grow up against the wall
				more.append([at + Vector2(s * 30, 0), Vector2.UP, 0.0])
			"deck":                                          # under a deck it just fades
				more.append([at + Vector2(s * 34, 22), Vector2.UP, 0.0])
			"melt":                                          # it begins under the end of the one before
				more.append([at + Vector2(s * MELT * 0.5, _off(at.x + s * MELT * 0.5, s) - at.y), Vector2.UP, 0.0])
		if right:
			path.append_array(more)
		else:
			more.reverse()
			path = more + path
	var long_ := 0.0
	var start: float = rng.randf() if points[0].x > 1.0 else 0.0
	var rows: float = size.strips.size()
	var over: float = size.line
	var under: float = size.high - size.line
	var from := _v.size()
	for k in path.size():
		var at: Vector2 = path[k][0]
		var up: Vector2 = path[k][1]
		if k > 0:
			long_ += at.distance_to(path[k - 1][0])
		var u: float = (start + long_ / size.wide) * place.side
		var bend: Vector2 = up if k == 0 or k == path.size() - 1 else (up + path[k - 1][1] + path[k + 1][1]).normalized()
		var blades := 1.0                                    # they get thin where the next kind melts in, else they would stop at a ruler
		if end_b == "" and last.x < ground.level.wide - 2:
			blades = smoothstep(4.0, MELT * 1.1, last.x - at.x)
		for q in 4:
			var h: float = [over, LOWEST, 0.0, -under][q]
			if h < 0.0 and absf(bend.x) > 0.5:
				h *= 0.72
			_v.append(at + bend * h)
			_uv.append(Vector2(u, (row + [0.6 * book.smaller / size.high, (over - LOWEST) / size.high, over / size.high, 1.0 - 0.6 * book.smaller / size.high][q]) / rows))
			_c.append(Color([1.0, 0.5 + 0.5 * LOWEST / over, 0.5, 0.0][q], 0, 0, path[k][2] * (blades if q < 2 else 1.0)))
		if k > 0:
			for q in 3:
				var n := from + (k - 1) * 4 + q
				for w: int in [n, n + 4, n + 5, n, n + 5, n + 1]:
					_i.append(w)


func _off(x: float, s: float) -> float:
	var y := ground.top(x)
	return float(y) if y < WldGround.NOTHING else float(ground.top(x - s * MELT))


## A piece of the page of ends. mirror: the light comes from the right, so left and right change places and the picture is turned round.
func _part(name_: String, right: bool) -> Array:
	var b: Variant = _parts.get("%s_%s" % [name_, "right" if right == (place.side > 0.0) else "left"])
	return b if b is Array else []


## How a ground or a deck ends in the open: turf that bends over, broken planks, a chipped block. ledge: px thick, its underside is ragged.
func _cap(wears: String, at: Vector2, right: bool, long_: float, size: Dictionary, line: Callable, ledge: float = 0.0) -> void:
	var b := _part("cap_" + wears, right)
	if b.is_empty():
		return
	var s := 1.0 if right else -1.0
	var wide := minf(b[2], _out + long_ * 0.5)
	var pull := 1.0                                           # a short deck: its two caps meet, and at a joint of the planks in both
	if wears == "wood" and not size.cap_cuts.is_empty() and long_ * 0.5 < b[2] - _out:
		var joint: float = size.cap_cuts[1]
		for c: float in size.cap_cuts:
			joint = c if absf(c - long_ * 0.5) < absf(joint - long_ * 0.5) else joint
		pull = joint / (long_ * 0.5)
	var cols := 5
	var still := wears == "wood"                              # planks don't bend in the wind
	var rows: Array = [[-size.line, 0.5 if still else 1.0, 0.0], [0.0, 0.5, 0.0], [size.high - size.line, 0.0, 0.0]]
	if ledge > 0.0:
		rows = [[-size.line, 1.0, 0.0], [0.0, 0.5, 0.0], [ledge * 0.4, 0.5 - ledge * 0.4 / 376.0, 0.0], [ledge, 0.5 - ledge / 376.0, CUT if wears == "stone" else 1.0]]
	var from := _v.size()
	for c in cols + 1:
		var x := wide * c / cols                              # from the outer side inward
		var y: float = line.call(at.x + s * minf(_out - x, 0.0))
		var own := x if x < _out else _out + (x - _out) * pull
		var u: float = b[0] + (b[2] - own if right == (place.side > 0.0) else own)
		for r: Array in rows:
			_v.append(Vector2(at.x + s * (_out - x), (y if y < WldGround.NOTHING else at.y) + r[0]))
			_uv.append(Vector2(clampf(u, b[0] + 0.5, b[0] + b[2] - 0.5), clampf(b[1] + size.line + r[0], b[1] + 0.5, b[1] + b[3] - 0.5)) / _page)
			_c.append(Color(r[1], r[2], 0, 1))
		if c > 0:
			for r in rows.size() - 1:
				var n := from + (c - 1) * rows.size() + r
				for w: int in [n, n + rows.size(), n + rows.size() + 1, n, n + rows.size() + 1, n + 1]:
					_i.append(w)


## The walls of a ground: at its open ends, at its steps and under the ends of its decks a painted face goes down.
func _faces(p: Dictionary) -> void:
	var bottom := ground.level.deep + WldPlace.EDGE
	var last: int = p.points.size() - 1
	var under := func(wears: String) -> float: return {"stone": 22.0, "path": 30.0}.get(wears, 52.0)
	for i in last:
		var a: Vector2 = p.points[i]
		var b: Vector2 = p.points[i + 1]
		if WldGround.sheer(a, b):
			var right := b.y > a.y                             # it goes down to the right: the wall looks to the right
			var top_: Vector2 = a if right else b
			var foot: Vector2 = b if right else a
			var wears: String = p.wears[maxi(i - 1, 0)] if right else p.wears[mini(i + 1, last - 1)]
			var y: float = under.call(wears)
			var way := (foot - top_) / maxf(foot.y - top_.y, 1.0)
			_face(top_ + way * minf(y, foot.y - top_.y), foot + Vector2(0, 90), right, wears)
			continue
		if p.wears[i] == "wood":
			continue
		if i == 0 and a.x > 2.0:
			_face(a + Vector2(0, under.call(p.wears[i])), Vector2(a.x, bottom), false, p.wears[i])
		elif i > 0 and p.wears[i - 1] == "wood":
			_face(a + Vector2(-UNDER_DECK, 24), Vector2(a.x - UNDER_DECK, bottom), false, p.wears[i])
		if i == last - 1 and b.x < ground.level.wide - 2:
			_face(b + Vector2(0, under.call(p.wears[i])), Vector2(b.x, bottom), true, p.wears[i])
		elif i < last - 1 and p.wears[i + 1] == "wood":
			_face(b + Vector2(UNDER_DECK, 24), Vector2(b.x + UNDER_DECK, bottom), true, p.wears[i])


func _face(a: Vector2, b: Vector2, right: bool, wears: String) -> void:
	var box := _part("face_stone" if wears == "stone" else "face_earth", right)
	if box.is_empty() or b.y - a.y < 4.0:
		return
	var y := a.y
	var turn := false
	while y < b.y:
		var h := minf(box[3] - 2.0, b.y - y)
		var from := _v.size()
		for r in 2:
			var here := lerpf(a.x, b.x, clampf((y + r * h - a.y) / (b.y - a.y), 0.0, 1.0))
			for c in 2:
				var x: float = c * box[2]                       # from the outer side inward
				_v.append(Vector2(here + (_out - x) * (1.0 if right else -1.0), y + r * h))
				_uv.append(Vector2(box[0] + (box[2] - x if right == (place.side > 0.0) else x), box[1] + 1.0 + (box[3] - 2.0 - r * h if turn else r * h)) / _page)
				_c.append(Color(0, 0, clampf((y + r * h - a.y) / 420.0, 0.0, 1.0), 1))
		for w: int in [0, 1, 3, 0, 3, 2]:
			_i.append(from + w)
		y += h
		turn = not turn


## Now and then the earth holds something: an old post, a wall, a stone in roots. Never the same one twice in a row.
func _finds() -> void:
	var many := 0
	while _parts.has("find_%d" % many):
		many += 1
	if many == 0:
		return
	var bag: Array = []
	var x := rng.randf_range(500, 900)
	while x < ground.level.wide - 200:
		if bag.is_empty():                                    # out of a bag: nothing comes twice before all have been there
			bag = shuffled(many, rng)
		var b: Array = _parts["find_%d" % bag[-1]]
		var y := ground.top(x)
		var free := y < WldGround.NOTHING and absi(ground.top(x - 190) - y) < 120 and absi(ground.top(x + 190) - y) < 120
		if not free or y > ground.level.deep - 90 or ground.water(x) < y:
			x += 90.0
			continue
		var flip := rng.randf() < 0.5
		var r := Rect2(b[0], b[1], b[2], b[3])
		_quad(Rect2(x - r.size.x * 0.5, y + 46.0, r.size.x, r.size.y), Rect2(Vector2(r.end.x if flip else r.position.x, r.position.y) / _page, Vector2(-r.size.x if flip else r.size.x, r.size.y) / _page), Color(0, 0, 0, 0.85))
		bag.pop_back()
		x += rng.randf_range(1050, 1400)


static func shuffled(many: int, by: RandomNumberGenerator) -> Array:
	var out: Array = range(many)
	for i in range(many - 1, 0, -1):
		var k := by.randi_range(0, i)
		var was: int = out[i]
		out[i] = out[k]
		out[k] = was
	return out


## Where the bank really ends that begins at x: under a deck it goes on a little. way: 1, the water is at the right.
static func bank_end(g: WldGround, x: float, way: float) -> float:
	for b: Dictionary in g.boards:
		if absf((b.from if way > 0.0 else b.to) - x) < 12.0 and absf(b.line[0 if way > 0.0 else -1] - minf(g.top(x - way * 4.0), WldGround.NOTHING)) < 40.0:
			return x + way * UNDER_DECK
	return x


## A deck of planks with posts down to the ground, or a ledge of another kind.
func _deck(b: Dictionary, size: Dictionary) -> void:
	var row := _row(size, b.wears)
	var rows: float = size.strips.size()
	var wood: bool = b.wears == "wood"
	var under: float = DECK if wood else SLAB
	var points: PackedVector2Array = b.points
	var from := _v.size()
	var lies := Vector2(b.from, place.side)                       # px of the strip at the left end of the deck, px of the strip for one px of the deck
	if wood and not size.cuts.is_empty():
		lies = fit(size.cuts, size.wide, b.to - b.from, float(size.cap_cuts[-1]), place.side)
	var path := PackedVector2Array()
	for i in points.size() - 1:
		var parts := maxi(ceili(points[i].distance_to(points[i + 1]) / STEP), 1)
		for k in parts + (1 if i == points.size() - 2 else 0):
			path.append(points[i].lerp(points[i + 1], float(k) / parts))
	if not _part("cap_" + b.wears, true).is_empty():              # its ends lie under the caps
		path = PackedVector2Array(Array(path).filter(func(q: Vector2) -> bool: return q.x > path[0].x + BACK and q.x < path[-1].x - BACK))
	var cuts: Array = [[-size.line, 0.5 if wood else 1.0, 0.0], [0.0, 0.5, 0.0], [under * 0.4, 0.5 - under * 0.4 / 376.0, 0.0], [under, 0.5 - under / 376.0, 0.0 if wood else CUT if b.wears == "stone" else 1.0]]
	for k in path.size():
		for c: Array in cuts:
			_v.append(path[k] + Vector2(0, c[0]))
			_uv.append(Vector2((lies.x + (path[k].x - points[0].x) * lies.y) / size.wide, (row + maxf(0.6 * book.smaller, size.line + c[0]) / size.high) / rows))
			_c.append(Color(c[1], c[2], 0, 1))
		if k > 0:
			for q in cuts.size() - 1:
				var n := from + (k - 1) * cuts.size() + q
				for w: int in [n, n + cuts.size(), n + cuts.size() + 1, n, n + cuts.size() + 1, n + 1]:
					_i.append(w)


## How the strip of planks has to lie so that one joint falls on the inner end of the left cap and one on that of the right cap. cuts: px of the joints in a strip that is `wide` long and goes round. -> (px of the strip at the left end of the deck, px of the strip for one px of the deck)
static func fit(cuts: Array, wide: float, long_: float, cap: float, side_: float = 1.0) -> Vector2:
	var free := long_ - 2.0 * cap
	if free < 30.0:                                               # hardly anything between the caps
		return Vector2(0, side_)
	var round_ := floorf(free / wide) * wide
	var best := Vector3(0, 1, INF)                                # its first joint, how much it is drawn out, how bad that is
	for a: float in cuts:
		for c: float in cuts:
			var got := round_ + fposmod(c - a, wide)
			for much: float in [got, got + wide]:
				if absf(much / free - 1.0) < best.z:
					best = Vector3(a if side_ > 0.0 else c, much / free, absf(much / free - 1.0))
	return Vector2(best.x - side_ * cap * best.y, side_ * best.y)


## They stand behind the edge of the ground, so the turf hides their feet.
func _posts(b: Dictionary, size: Dictionary) -> void:
	if b.wears != "wood":
		_pillars(b)
		return
	var row := _row(size, b.wears)
	var rows: float = size.strips.size()
	var long_ := float(b.to - b.from)
	var many := maxi(2, roundi(long_ / POSTS) + 1)
	for k in many:                                          # posts: the one in the picture, drawn out downward
		var x: float = lerpf(b.from + 22.0, b.to - 22.0, float(k) / (many - 1))
		var y0: float = b.line[int(x) - b.from] + DECK - 4.0
		var y1 := float(ground.level.deep) + 60.0
		var floor_ := ground.top(x)
		if floor_ < WldGround.NOTHING:
			y1 = floor_ + 14.0
		var v0: float = size.line + 74.0
		var v1: float = size.high - 14.0
		var y := y0
		var turn := false
		_quad(Rect2(x - 17, y0 - 8, 34, 34), Rect2((0.5 / 8.0) * place.side - 17.0 / size.wide, (row + (size.line + 48.0) / size.high) / rows, 34.0 / size.wide, 34.0 / size.high / rows), Color(0, 0, 0, 1))
		y += 24.0
		while y < y1:
			var h: float = minf(v1 - v0, y1 - y)
			var top: float = (row + (v1 if turn else v0) / size.high) / rows
			_quad(Rect2(x - 17, y, 34, h), Rect2((0.5 / 8.0) * place.side - 17.0 / size.wide, top, 34.0 / size.wide, (-h if turn else h) / size.high / rows), Color(0, 0, 0, 1))
			turn = not turn
			y += h


## A ledge of stone rests on two old pillars, if place.txt paints a thing that is called "pillar".
func _pillars(b: Dictionary) -> void:
	for p: Dictionary in book.list("props"):
		if p.id != "pillar":
			continue
		var m := place.material("wld_mesh")
		var paint := book.texture(p.file)
		if paint == null:
			return
		var sheet := Vector2(paint.get_size()) * book.smaller
		var box := Rect2(p.box[0], p.box[1], p.box[2], p.box[3])
		m.set_shader_parameter("light", book.light_of(p.file))
		m.set_shader_parameter("dim", 0.92)
		var old := [_v, _uv, _c, _i]
		_begin()
		for x: float in [b.from + 58.0, b.to - 58.0]:
			var y: float = b.line[int(x) - b.from] + 40.0
			var foot := ground.top(x)
			var high := (float(foot) + 16.0 if foot < WldGround.NOTHING else ground.level.deep + 60.0) - y
			var part := minf(high, box.size.y - 8.0)
			_quad(Rect2(x - box.size.x * 0.5, y, box.size.x, high), Rect2((box.position + Vector2(0, 8)) / sheet, Vector2(box.size.x, part) / sheet), Color(0, 0, rng.randf(), 1))
		_put(m, paint, WldPlace.Z.things)
		_v = old[0]
		_uv = old[1]
		_c = old[2]
		_i = old[3]
		return


# --- things -------------------------------------------------------------------------------------------------------------------------------

func _things() -> void:
	var known := {}
	for p: Dictionary in book.list("props"):
		known[p.id] = p
	var kinds := {}
	var times := {}
	var last := {}
	var runs_ := {}
	var run := 0
	for t: Dictionary in ground.level.things:
		if not known.has(t.id):
			book.problems.append("level.txt, line %d: place.txt paints no thing \"%s\".%s It paints: %s" % [t.line, t.id, WldLevel._near(t.id, Array(known.keys(), TYPE_STRING, "", null)), ", ".join(known.keys())])
			continue
		var p: Dictionary = WldBook.version(known, t.id, int(times.get(t.id, 0)))
		times[t.id] = int(times.get(t.id, 0)) + 1
		var at := foot_of(t)
		if at.y >= WldGround.NOTHING:
			book.problems.append("level.txt, line %d: the thing \"%s\" stands over a gap at %d. Give it a height, for example up=-40" % [t.line, t.id, int(t.x)])
			continue
		if last.get(t.lane, "") != p.file:                    # what is written later in level.txt stands before what is written earlier, whatever page it is painted on
			last[t.lane] = p.file
			run += 1
			runs_[t.lane] = run
		var key: String = "%s|%s|%d" % [p.file, t.lane, t.line if t.lane == "front" else int(runs_[t.lane])]      # each before the play is alone: it fades when somebody stands behind it
		if not kinds.has(key):
			kinds[key] = []
		kinds[key].append([t, p, at])
	for key: String in kinds:
		var file := key.get_slice("|", 0)
		var lane := key.get_slice("|", 1)
		var paint := book.texture(file)
		if paint == null:
			continue
		var m := place.material("wld_mesh")
		m.set_shader_parameter("light", book.light_of(file))
		m.set_shader_parameter("dim", {"front": 0.60, "far": 0.96}.get(lane, 1.0))
		m.set_shader_parameter("behind", 1.0 if lane == "back" else 0.0)
		place._haze[m] = {"far": 0.17, "back": 0.045}.get(lane, 0.0)
		_begin()
		var born := place.get_child_count()
		for one: Array in kinds[key]:
			_thing(one[0], one[1], one[2], Vector2(paint.get_size()) * book.smaller)
		_put(m, paint, {"front": WldPlace.Z["front things"], "far": WldPlace.Z["far things"]}.get(lane, WldPlace.Z.things))
		if lane == "front" and place.get_child_count() > born:
			var one: Array = kinds[key][0]
			var k: float = one[0].size
			var foot: Vector2 = Vector2(one[1].foot[0], one[1].foot[1]) * k
			var wide: float = one[1].box[2] * k
			var left: float = one[2].x - (foot.x if (one[0].flip == (place.side < 0.0)) else wide - foot.x)
			place.fronts.append({"id": one[0].id, "x": int(one[0].x), "box": Rect2(left, one[2].y - foot.y, wide, foot.y), "m": m, "node": place.get_child(-1), "now": 1.0})


## Where the foot of a thing of the level stands.
func foot_of(t: Dictionary) -> Vector2:
	return foot(t, ground, book.list("props"), place.side)


static func foot(t: Dictionary, ground: WldGround, props: Array, side: float) -> Vector2:
	var y: float = ground.stands(t.x, -WldGround.NOTHING) if t.up == 0.0 else ground.level.base - t.up
	if t.up == 0.0 and ground.top(t.x) < WldGround.NOTHING:
		y = ground.top(t.x)
	return Vector2(t.x, y + t.down + _sink(t, y, ground, props, side) + (24.0 if t.lane == "front" else (5.0 if t.up == 0.0 else 0.0)))


## On a slope one end of a rock would hang in the air: it is set so deep that all of its underside is in the ground.
static func _sink(t: Dictionary, y: float, ground: WldGround, props: Array, side: float) -> float:
	var deep := 0.0
	if t.up != 0.0:
		return deep
	for p: Dictionary in props:
		if p.id == t.id:
			for c: Array in p.get("low", []):
				var there := ground.top(t.x + c[0] * t.size * (-1.0 if t.flip else 1.0) * side)
				if there < WldGround.NOTHING:
					deep = maxf(deep, there - y - c[1] * t.size - 5.0)
	return minf(deep, 90.0)


func _thing(t: Dictionary, p: Dictionary, at: Vector2, sheet: Vector2) -> void:
	var box := Rect2(p.box[0], p.box[1], p.box[2], p.box[3])
	var k: float = t.size
	var flip: float = (-1.0 if t.flip else 1.0) * place.side
	var foot := Vector2(p.foot[0], p.foot[1])
	var beat := rng.randf()
	var sway: float = p.get("sway", 0.0)
	var cols := 4 if sway > 0.0 else 1
	var rows := 8 if sway > 0.0 else 1
	var from := _v.size()
	for r in rows + 1:
		for c in cols + 1:
			var q := Vector2(float(c) / cols, float(r) / rows) * box.size
			_v.append(at + (q - foot) * k * Vector2(flip, 1))
			_uv.append((box.position + q) / sheet)
			_c.append(Color(sway * pow(clampf((foot.y - q.y) / foot.y, 0.0, 1.0), 1.6), 0.0, beat, 1.0))
	for r in rows:
		for c in cols:
			var n := from + r * (cols + 1) + c
			for w: int in [n, n + 1, n + cols + 2, n, n + cols + 2, n + cols + 1]:
				_i.append(w)
	var on := func(x: float, y: float) -> Vector2: return at + (Vector2(x, y) - foot) * k * Vector2(flip, 1)
	var nobody := ground.level.is_dark(at.x)
	for g: Array in p.get("glows", []) if not nobody else []:
		var c: Vector2 = on.call(g[0] + g[2] * 0.5, g[1] + g[3] * 0.5)
		var word := String(g[-1]) if g[-1] is String else ""
		var form: float = {"arch": 0.35, "round": 0.22, "fire": 0.62}.get(word, 0.5)
		if word == "ember":                                                      # a flame in a tilted glass; the soft light round it comes with its lamp
			_glows.append([Rect2(c - Vector2(g[2], g[3]) * k * 0.5, Vector2(g[2], g[3]) * k), 0.68 if flip > 0.0 else 0.72, 0.95, place.lights.add(c, "ember")])
			continue
		var n := place.lights.add(c, "fire" if form > 0.6 else "window")
		_glows.append([Rect2(c - Vector2(g[2], g[3]) * k * 0.56, Vector2(g[2], g[3]) * k * 1.12), form, 0.62 if form != 0.62 else 0.95, n])
		var round_ := minf(maxf(g[3], g[2]) * k * 2.2, 260.0)
		_glows.append([Rect2(c - Vector2.ONE * round_, Vector2.ONE * round_ * 2.0), 0.0 if form < 0.6 else 0.08, 0.42 if form < 0.6 else 0.80, n])
		if form > 0.6:                                                           # the vault round the fire is warm too, or it would be a black hole with a spark in it
			_glows.append([Rect2(c - Vector2(g[2] * 1.15, g[3] * 1.05) * k, Vector2(g[2] * 2.3, g[3] * 1.75) * k), 0.35, 0.30, n])
	for l: Array in p.get("lamps", []) if not nobody else []:
		var c: Vector2 = on.call(l[0], l[1])
		var strong := float(l[2]) if l.size() > 2 else 1.0
		var n := place.lights.add(c, String(l[3]) if l.size() > 3 else "lamp")
		place.add_lamp(c, 460.0 * k * lerpf(1.0, strong, 0.5), n, minf(strong, 1.5))
		_lamp_glow(c, strong, n, l.size() > 3 and String(l[3]) == "ember")
	for s: Array in p.get("smoke", []):
		_smokes.append(on.call(s[0], s[1]))


func _lamps() -> void:
	for l: Vector2 in ground.level.lamps:
		var n := place.lights.add(l)
		place.add_lamp(l, 460.0, n)
		_lamp_glow(l, 1.0, n)
	_smokes.append_array(ground.level.smokes)


## open: its flame is painted by itself, only the air round it shines, gone after some 150 px.
func _lamp_glow(c: Vector2, strong: float, n: int, open: bool = false) -> void:
	var half := 300.0 * lerpf(0.4, 1.0, minf(strong, 1.0)) * maxf(1.0, strong * 0.85)
	if open:
		_glows.append([Rect2(c - Vector2.ONE * 210.0, Vector2.ONE * 420.0), 0.0, 0.62, n])
		return
	_glows.append([Rect2(c - Vector2(13, 17) * lerpf(0.8, 1.0, minf(strong, 1.0)), Vector2(26, 34) * lerpf(0.8, 1.0, minf(strong, 1.0))), 0.15, 0.95, n])       # the glass itself
	_glows.append([Rect2(c - Vector2.ONE * half, Vector2.ONE * half * 2.0), 0.0, 0.9 / maxf(1.0, strong * 0.85), n])


## All that shines, as one mesh. The place calls it when every light has its number.
func shine() -> void:
	_begin()
	for g: Array in _glows:
		_quad(g[0], Rect2(0, 0, 1, 1), Color(rng.randf(), g[2], g[1], WldLights.mark(g[3])))
	_put(glow, null, WldPlace.Z.glow)
	place._fixed.append(place._cover(WldPlace.Z.shafts, glow))
	(place._fixed[-1] as Polygon2D).vertex_colors = PackedColorArray([Color(0, 0, 1), Color(0, 0, 1), Color(0, 0, 1), Color(0, 0, 1)])


func _smoke_and_splashes() -> void:
	var one := Rect2(0, 0, 1, 1)
	_begin()
	for s in _smokes:
		for k in 9:
			_v_quad(s, Color(rng.randf(), k / 9.0, 0.0, 0.85), one)
	for x in range(0, ground.level.wide, 420):
		_v_quad(Vector2(x + rng.randf_range(-90, 90), ground.level.base - 74 + rng.randf_range(-30, 40)), Color(rng.randf(), rng.randf(), 1.0, rng.randf_range(0.5, 1.0)), one)
	_put(smoke, null, WldPlace.Z.smoke)
	_begin()
	for x in range(0, ground.level.wide, 13):
		var at := x + rng.randf_range(-6, 6)
		var y := float(ground.stands(at, -WldGround.NOTHING))
		if y < ground.water(at) and y < WldGround.NOTHING:
			_v_quad(Vector2(at, y + rng.randf_range(-3, 12)), Color(rng.randf(), rng.randf(), 0.5, 1.0), one)
	_put(smoke, null, WldPlace.Z["front grass"])


## A quad without a size: the shader gives it one.
func _v_quad(at: Vector2, c: Color, uv: Rect2) -> void:
	_quad(Rect2(at, Vector2.ZERO), uv, c)


# --- tufts --------------------------------------------------------------------------------------------------------------------------------

func _grass(d: Dictionary) -> void:
	var paint := book.texture(String(d.get("file", "grass.webp")))
	if paint == null:
		return
	var size := book.pair(d, "size", Vector2(150, 150))
	var count := int(book.num(d, "count", 8))
	var foot := book.num(d, "foot", 138)
	for front in 2:
		var m := place.material("wld_grass")
		m.set_shader_parameter("light", book.light_of(String(d.get("file", "grass.webp"))))
		m.set_shader_parameter("life_px", float(ground.level.wide))
		m.set_shader_parameter("dim", 0.86 if front == 1 else 1.0)
		_begin()
		for p: Dictionary in ground.pieces:
			for i in p.points.size() - 1:
				if p.wears[i] in ["grass", "lush", "dry", "blue"]:
					_row_of_tufts(p.points[i], p.points[i + 1], front == 1, size, count, foot)
		_put(m, paint, WldPlace.Z["front grass"] if front == 1 else WldPlace.Z.grass)
		if front == 1:
			tufts_front = m
		else:
			tufts = m


func _row_of_tufts(a: Vector2, b: Vector2, front: bool, size: Vector2, count: int, foot: float) -> void:
	if absf(b.y - a.y) > absf(b.x - a.x) * WldGround.LEAN:
		return
	var x := a.x + rng.randf_range(4, 30)
	while x < b.x - 8.0:
		var thick := 0.5 + 0.5 * sin(x * 0.0061 + 1.0) * sin(x * 0.0147 + 2.2)          # meadows, and bare places between them
		var k := (rng.randf_range(0.55, 0.95) if front else rng.randf_range(0.7, 1.25)) * (0.55 + 0.65 * thick)
		if rng.randf() < (0.35 if front else 0.55) + 0.45 * thick:
			var which := rng.randi_range(0, count - 1)
			var at := Vector2(x, lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)) + (rng.randf_range(13, 26) if front else rng.randf_range(2, 9)))
			var beat := rng.randf()
			var high := foot * k
			var n := _v.size()
			for r in 4:
				var up := 1.0 - r / 3.0
				for c in 2:
					_v.append(at + Vector2((c - 0.5) * size.x * k, -up * high))
					_uv.append(Vector2((which + (c if beat < 0.5 else 1 - c) * 0.98 + 0.01) / count, foot * (1.0 - up) / size.y))
					_c.append(Color(up, beat, c, high / 200.0))
			for r in 3:
				for w: int in [0, 1, 3, 0, 3, 2]:
					_i.append(n + r * 2 + w)
		x += rng.randf_range(16, 46) * (1.7 if front else 1.0)
