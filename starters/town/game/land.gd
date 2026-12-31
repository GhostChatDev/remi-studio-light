class_name GameLand
extends Node3D
## Builds the town of GameTown: ground with stairs and bridges, streets, water, houses, trees, lanterns. In pieces of PIECE squares, so that each has its own few lamps.

const T: float = GameTown.T
const STEP: float = GameTown.STEP
const DEEP: float = -1.2                # the ground of the water
const WET: float = 0.35                 # its top
const PIECE: int = 9
const ROUND: int = 22                   # squares round the town that are only seen: the rim goes on
const STAIRS: int = 5
const FOUR_AND_HERE: Array[Vector2i] = [Vector2i.ZERO, Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var place: GameTown
var sea: MeshInstance3D = null
var lamps: Array[OmniLight3D] = []
var folk: Array[GameFolk] = []
var mark: Vector3
var _season: Dictionary
var _tools: Dictionary = {}             # colour -> SurfaceTool of the piece that is built now


## In gray boxes a colour keeps only how light it is.
static func gray(c: Color) -> Color:
	return Color.from_hsv(0.62, 0.07, 0.35 + 0.6 * c.get_luminance()) if GameData.GRAY else c


func _init(p: GameTown) -> void:
	place = p


func _ready() -> void:
	_season = GameData.SEASONS[place.data.get("season", "spring")]
	for x in range(-ROUND, place.size.x + ROUND, PIECE):
		for z in range(-ROUND, place.size.y + ROUND, PIECE):
			_piece(Rect2i(x, z, PIECE, PIECE))
	_walls()
	_water()
	for h: Dictionary in place.houses:
		add_child(GameHouse.new(h, place, _season))
	_things()
	if not GameData.GRAY:
		_green()


func _sign(p: Vector2i) -> String:
	return place.sign_at(p.clamp(Vector2i.ZERO, place.size - Vector2i.ONE))


## In metres; the water is DEEP.
func _high(p: Vector2i) -> float:
	var h := place.level(p.clamp(Vector2i.ZERO, place.size - Vector2i.ONE))
	return DEEP if h == GameTown.DEEP or _sign(p) == "=" else h * STEP


func _floor(p: Vector2i) -> String:
	return place.floor_[p.y][p.x] if Rect2i(Vector2i.ZERO, place.size).has_point(p) else "."


func _tool(colour: Color) -> SurfaceTool:
	if not _tools.has(colour):
		_tools[colour] = SurfaceTool.new()
		_tools[colour].begin(Mesh.PRIMITIVE_TRIANGLES)
	return _tools[colour]


func _flat(colour: Color, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var t := _tool(colour)
	t.set_normal((c - a).cross(b - a).normalized())
	for p: Vector3 in [a, b, c, a, c, d]:
		t.add_vertex(p)


## In the shade snow is blue, whatever the sun looks like.
func _cold(m: Material, colour: Color) -> Material:
	if _season.white > 0.0 and not GameData.GRAY and m is ShaderMaterial and colour.get_luminance() > 0.6:
		m.set_shader_parameter("shade", GameToon._plain(GameData.SNOW_SHADE.lerp(colour, 0.12)))
	return m


func _box(colour: Color, at: Vector3, big: Vector3) -> void:
	var s := big * 0.5
	var p := func(x: float, y: float, z: float) -> Vector3: return at + Vector3(x, y, z) * s
	_flat(colour, p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1))
	_flat(colour, p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, -1, 1), p.call(-1, -1, 1))
	_flat(colour, p.call(1, 1, 1), p.call(1, 1, -1), p.call(1, -1, -1), p.call(1, -1, 1))
	_flat(colour, p.call(-1, 1, -1), p.call(-1, 1, 1), p.call(-1, -1, 1), p.call(-1, -1, -1))
	_flat(colour, p.call(1, 1, -1), p.call(-1, 1, -1), p.call(-1, -1, -1), p.call(1, -1, -1))


func _piece(r: Rect2i) -> void:
	_tools = {}
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			var p := Vector2i(x, z)
			var s := _sign(p)
			var at := Vector3(x * T, 0, z * T)
			if s == "=":
				_bridge(p, at)
			if _high(p) == DEEP:
				continue
			var up := Vector3(0, _high(p), 0)
			var rnd := RandomNumberGenerator.new()
			rnd.seed = x * 91 + z * 57
			if GameTown.UP.has(s):
				_stairs(p, at)
			else:
				_flat(gray(_season.grass), at + up, at + up + Vector3(T, 0, 0), at + up + Vector3(T, 0, T), at + up + Vector3(0, 0, T))
				if _floor(p) != ".":
					_way(p, at + up, rnd)
			for d in GameTown.FOUR:
				_drop(p, d, rnd)
	if _tools.is_empty():
		return
	var mesh := ArrayMesh.new()
	for colour: Color in _tools:
		(_tools[colour] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _cold(GameToon.of(colour, "", false), colour))
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	add_child(shown)


## The wall below a square where the next one is lower: stone beside a street, earth elsewhere, with a lip of grass over it.
func _drop(p: Vector2i, d: Vector2i, rnd: RandomNumberGenerator) -> void:
	var high := _high(p)
	var low := _high(p + d)
	if low >= high and not GameTown.UP.has(_sign(p + d)):
		return
	if GameTown.UP.has(_sign(p)):
		return                                               # its own walls
	if low >= high:
		return
	var mid := Vector3((p.x + 0.5) * T, high, (p.y + 0.5) * T)
	var out := Vector3(d.x, 0, d.y)
	var side := Vector3(-d.y, 0, d.x)
	var a := mid + (out + side) * T * 0.5
	var b := mid + (out - side) * T * 0.5
	var down := Vector3(0, low - high, 0)
	var paved := _floor(p) != "." or _floor(p + d) != "."
	_flat(gray(GameData.COLOURS.stone if paved else GameData.COLOURS.earth), a, b, b + down, a + down)
	var lip: Color = gray((_season.grass as Color).darkened(0.12) if _floor(p) == "." else (GameData.COLOURS.stone as Color).lightened(0.25))
	_flat(lip, a + out * 0.07, b + out * 0.07, b + out * 0.07 + Vector3(0, -0.2, 0), a + out * 0.07 + Vector3(0, -0.2, 0))
	_flat(lip, a, b, b + out * 0.07, a + out * 0.07)
	if GameData.GRAY:
		return
	for i in rnd.randi_range(1, 3) if paved else rnd.randi_range(0, 2):      # stones in it
		var c := a.lerp(b, rnd.randf_range(0.18, 0.82)) + down * rnd.randf_range(0.4, 0.85) + out * 0.02
		var w := -side * rnd.randf_range(0.14, 0.3)
		var u := Vector3(0, rnd.randf_range(0.07, 0.13), 0)
		_flat((GameData.COLOURS.stone as Color).darkened(0.13) if paved else GameData.COLOURS.stone, c - w + u, c + w + u, c + w - u, c - w - u)


## A street: narrower than its square where nothing goes on, with some stones that are lighter or darker.
func _way(p: Vector2i, at: Vector3, rnd: RandomNumberGenerator) -> void:
	var plaza := _floor(p) == "#"
	var colour: Color = gray(GameData.COLOURS.stone.lerp(_season.way, 0.45) if plaza else _season.way)
	var goes := func(d: Vector2i) -> bool: return _floor(p + d) != "." or _sign(p + d) == "=" or place.houses.any(func(h: Dictionary) -> bool: return GameTown.door(h) == p and GameTown.FACE[h.face] == -d)
	var i := 0.24
	var up := Vector3(0, 0.015, 0)
	var x0 := 0.0 if goes.call(Vector2i(-1, 0)) else i
	var x1 := T if goes.call(Vector2i(1, 0)) else T - i
	var z0 := 0.0 if goes.call(Vector2i(0, -1)) else i
	var z1 := T if goes.call(Vector2i(0, 1)) else T - i
	_flat(colour, at + up + Vector3(x0, 0, i), at + up + Vector3(x1, 0, i), at + up + Vector3(x1, 0, T - i), at + up + Vector3(x0, 0, T - i))
	_flat(colour, at + up + Vector3(i, 0, z0), at + up + Vector3(T - i, 0, z0), at + up + Vector3(T - i, 0, z1), at + up + Vector3(i, 0, z1))
	for c: Array in [[-1, -1, 0.0, 0.0], [1, -1, T - i, 0.0], [-1, 1, 0.0, T - i], [1, 1, T - i, T - i]]:      # the corners, where it is broad
		if goes.call(Vector2i(c[0], 0)) and goes.call(Vector2i(0, c[1])) and goes.call(Vector2i(c[0], c[1])):
			var q := at + up + Vector3(c[2], 0, c[3])
			_flat(colour, q, q + Vector3(i, 0, 0), q + Vector3(i, 0, i), q + Vector3(0, 0, i))
	if GameData.GRAY:
		return
	for k in 7 if plaza else 4:
		var w := rnd.randf_range(0.10, 0.2)
		var q := at + up * 1.7 + Vector3(rnd.randf_range(0.45, T - 0.45), 0, rnd.randf_range(0.45, T - 0.45))
		var l := rnd.randf_range(0.07, 0.13)
		_flat(colour.darkened(0.08) if k % 2 else colour.lightened(0.18), q + Vector3(-w, 0, -l), q + Vector3(w, 0, -l * 1.1), q + Vector3(w * 0.9, 0, l), q + Vector3(-w * 1.1, 0, l))


func _stairs(p: Vector2i, at: Vector3) -> void:
	var d: Vector2i = GameTown.UP[_sign(p)]
	var low := _high(p)
	var mid := at + Vector3(T * 0.5, 0, T * 0.5)
	var stone: Color = gray((GameData.COLOURS.stone as Color).lightened(0.12))
	for i in STAIRS:
		var high := low + STEP * (i + 1.0) / STAIRS
		var along := (i + 0.5) / STAIRS - 0.5
		var big := Vector3(T / STAIRS if d.x != 0 else T - 0.1, high - low + 0.6, T / STAIRS if d.y != 0 else T - 0.1)
		_box(stone if i % 2 else stone.darkened(0.05), mid + Vector3(d.x * along * T, high - big.y * 0.5, d.y * along * T), big)
	for side: float in [-1.0, 1.0]:                          # a low wall at both sides where it stands open
		var next := p + Vector2i(d.y, d.x) * int(side)
		if _sign(next) != _sign(p):
			var off := Vector3(d.y, 0, d.x) * side * (T * 0.5 - 0.09)
			_box(gray((GameData.COLOURS.stone as Color).darkened(0.1)), mid + off + Vector3(0, low + STEP * 0.5, 0), Vector3(T if d.x != 0 else 0.18, STEP + 0.12, T if d.y != 0 else 0.18))


func _bridge(p: Vector2i, at: Vector3) -> void:
	var high := place.level(p) * STEP
	var along: bool = place._axis[p].x != 0
	var wood: Color = gray(GameData.COLOURS.wood)
	for i in 5:
		var o := (i + 0.5) * T / 5.0
		_box(wood.lightened(0.10 if i % 2 else 0.18), at + Vector3(o if along else T * 0.5, high - 0.08, T * 0.5 if along else o), Vector3(T / 5.0 - 0.05 if along else T - 0.1, 0.16, T - 0.1 if along else T / 5.0 - 0.05))
	for side: float in [0.08, T - 0.08]:
		var q := at + Vector3(T * 0.5 if along else side, 0, side if along else T * 0.5)
		if _sign(p + (Vector2i(0, -1 if side < 1.0 else 1) if along else Vector2i(-1 if side < 1.0 else 1, 0))) == "=":
			continue
		_box(wood, q + Vector3(0, high + 0.72, 0), Vector3(T if along else 0.12, 0.1, 0.12 if along else T))
		_box(wood.darkened(0.15), q + Vector3(0, high - 0.35, 0), Vector3(T if along else 0.16, 0.3, 0.16 if along else T))
		for e: float in [-0.7, 0.3]:
			_box(wood, q + Vector3(e if along else 0.0, high * 0.5 + 0.1, 0.0 if along else e), Vector3(0.14, high + 1.3, 0.14))


## What one stands on and bumps into: rows of the same height as one box, stairs as a slope, the rails of the bridges, and the rim of the town.
func _walls() -> void:
	var wall := StaticBody3D.new()
	var add := func(at: Vector3, big: Vector3) -> void:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = big
		shape.shape = box
		shape.position = at
		wall.add_child(shape)
	for z in place.size.y:
		var x := 0
		while x < place.size.x:
			var p := Vector2i(x, z)
			var s := _sign(p)
			var to := x + 1
			if s.is_valid_int():
				while to < place.size.x and _sign(Vector2i(to, z)) == s:
					to += 1
				var h := _high(p)
				add.call(Vector3((x + to) * 0.5 * T, (h + DEEP - 1.0) * 0.5, (z + 0.5) * T), Vector3((to - x) * T, h - DEEP + 1.0, T))
			elif GameTown.UP.has(s):
				var d: Vector2i = GameTown.UP[s]
				var points := PackedVector3Array()
				for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
					var up: float = (c.x if d.x > 0 else 1.0 - c.x) if d.x != 0 else (c.y if d.y > 0 else 1.0 - c.y)
					points.append(Vector3((x + c.x) * T, _high(p) + up * STEP, (z + c.y) * T))
					points.append(Vector3((x + c.x) * T, DEEP - 1.0, (z + c.y) * T))
				var slope := CollisionShape3D.new()
				var hull := ConvexPolygonShape3D.new()
				hull.points = points
				slope.shape = hull
				wall.add_child(slope)
			elif s == "=":
				var h := place.level(p) * STEP
				var along: bool = place._axis[p].x != 0
				add.call(Vector3((x + 0.5) * T, h - 0.2, (z + 0.5) * T), Vector3(T, 0.4, T))
				for side: float in [-1.0, 1.0]:
					if _sign(p + (Vector2i(0, int(side)) if along else Vector2i(int(side), 0))) != "=":
						add.call(Vector3((x + 0.5) * T + (0.0 if along else side * (T * 0.5 - 0.06)), h + 0.5, (z + 0.5) * T + (side * (T * 0.5 - 0.06) if along else 0.0)), Vector3(T if along else 0.12, 1.4, 0.12 if along else T))
			x = to
	var all := Vector3(place.size.x * T, 0, place.size.y * T)
	for e: Array in [[Vector3(all.x * 0.5, 4, 0.1), Vector3(all.x, 14, 0.4)], [Vector3(all.x * 0.5, 4, all.z - 0.1), Vector3(all.x, 14, 0.4)], [Vector3(0.1, 4, all.z * 0.5), Vector3(0.4, 14, all.z)], [Vector3(all.x - 0.1, 4, all.z * 0.5), Vector3(0.4, 14, all.z)]]:
		add.call(e[0], e[1])
	add_child(wall)


func _water() -> void:
	sea = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	sea.mesh = plane
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/water.gdshader")
	m.set_shader_parameter("foam", GameData.COLOURS.foam)
	sea.material_override = m if not GameData.GRAY else GameToon.of(Color("#7f97b5"), "", false)
	sea.position = Vector3(place.size.x * T * 0.5, WET, place.size.y * T * 0.5)
	add_child(sea)


func _things() -> void:
	var nobody := 0
	for z in place.size.y:
		for x in place.size.x:
			var p := Vector2i(x, z)
			var at := place.spot(p)
			match place.things[z][x]:
				"T": _thing("tree", at, 0.6, 3.0)
				"L": _lamp(p, at)
				"B": _thing("barrel", at, 0.8, 0.9)
				"Y": add_child(GameStuff.new("Y", Vector3(at.x, WET, at.z), _season))
				"b", "W", "S", "g": add_child(GameStuff.new(place.things[z][x], at, _season))
				"M":
					mark = at + Vector3(T * 0.5, 0, T * 0.5)
					add_child(GameStuff.new(place.data.get("mark", "tower"), mark, _season))
				"N":
					folk.append(GameFolk.new({}, at, nobody * 2 + 1))
					nobody += 1
				"o":
					var c := GameCoin.new()
					c.position = at + Vector3(0, 0.7, 0)
					add_child(c)
	for i in place.houses.size():
		var h: Dictionary = place.houses[i]
		if h.get("letter", false):
			var out := Vector3(GameTown.FACE[h.face].x, 0, GameTown.FACE[h.face].y)
			folk.append(GameFolk.new(h, place.spot(GameTown.door(h)) - out * 0.35 + Vector3(-out.z, 0, out.x) * 0.72, i))
	for f in folk:
		add_child(f)


func _thing(what: String, at: Vector3, wide: float, high: float) -> Node3D:
	if GameData.GRAY:
		var gray_box := GameStuff.new("", at, _season, Vector3(wide, high, wide))
		add_child(gray_box)
		return gray_box
	var body := GameThing.new()
	body.position = at
	body.what = what
	body.wide = wide
	body.high = high
	body.rotation.y = 0.0 if what == "lantern" else hash(Vector2i(at.x, at.z)) % 6
	add_child(body)
	if what == "tree":
		GameToon.dress(body, true, {"leaf": _season.leaf, "light leaf": _season.leaf_2})
		body.scale = Vector3.ONE * (0.92 + (hash(Vector2i(at.z, at.x)) % 5) * 0.07)
	return body


## It stands at the side of the square where the street is, and its arm hangs over it.
func _lamp(p: Vector2i, at: Vector3) -> void:
	var to := Vector2i(0, 1)
	for d in GameTown.FOUR:
		if _floor(p + d) != ".":
			to = d
	var out := Vector3(to.x, 0, to.y)
	var body := _thing("lantern", at + out * T * 0.3, 0.3, 1.8)
	body.rotation.y = atan2(-out.z, out.x)
	var lamp := OmniLight3D.new()
	lamp.light_color = GameData.COLOURS.light
	lamp.omni_range = 6.5
	lamp.position = at + out * T * 0.5 + Vector3(0, 1.7, 0)
	add_child(lamp)
	lamps.append(lamp)


## Tufts and flowers where nothing else is, and trees beyond the rim, all in few draws.
func _green() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	var tufts: Array[Transform3D] = []
	var flowers: Array[Transform3D] = []
	var trees: Array[Transform3D] = []
	var bushes: Array[Transform3D] = []
	var spots: Array[Transform3D] = []                       # where the grass is a little darker
	for z in range(-ROUND, place.size.y + ROUND):
		for x in range(-ROUND, place.size.x + ROUND):
			var p := Vector2i(x, z)
			if _high(p) == DEEP or _floor(p) != "." or GameTown.UP.has(_sign(p)):
				continue
			var inside := Rect2i(Vector2i.ZERO, place.size).has_point(p)
			if place.houses.any(func(one: Dictionary) -> bool: return Rect2i(one.x, one.z, one.w, one.d).has_point(p)):
				continue
			var h := _high(p)
			if not inside and rnd.randf() < 0.20 * clampf(1.4 - _outside(p) / 26.0, 0.0, 1.0):
				trees.append(Transform3D(Basis.from_euler(Vector3(0, rnd.randf() * TAU, 0)).scaled(Vector3.ONE * rnd.randf_range(0.9, 1.4)), Vector3((x + rnd.randf()) * T, h, (z + rnd.randf()) * T)))
			var clear := FOUR_AND_HERE.all(func(d: Vector2i) -> bool: return _high(p + d) == h and _floor(p + d) == "." and not GameTown.UP.has(_sign(p + d)))
			if clear and rnd.randf() < 0.45:
				spots.append(Transform3D(Basis.from_euler(Vector3(0, rnd.randf() * TAU, 0)).scaled(Vector3(rnd.randf_range(0.8, 1.5), 1.0, rnd.randf_range(0.5, 1.0))), Vector3((x + rnd.randf_range(0.3, 0.7)) * T, h + 0.008, (z + rnd.randf_range(0.3, 0.7)) * T)))
			if clear and (not inside or place.things[z][x] == ".") and rnd.randf() < 0.10:
				var by := Vector3((x + rnd.randf_range(0.25, 0.75)) * T, h, (z + rnd.randf_range(0.25, 0.75)) * T)
				for k in rnd.randi_range(2, 4):
					bushes.append(Transform3D(Basis.from_scale(Vector3(1, 0.8, 1) * rnd.randf_range(0.28, 0.5)), by + Vector3(rnd.randf_range(-0.5, 0.5), 0.16, rnd.randf_range(-0.35, 0.35))))
			for i in rnd.randi_range(0, 2):
				var at := Vector3((x + rnd.randf_range(0.1, 0.9)) * T, h, (z + rnd.randf_range(0.1, 0.9)) * T)
				if rnd.randf() < 0.25:
					flowers.append(Transform3D(Basis.from_scale(Vector3.ONE * rnd.randf_range(0.8, 1.3)), at + Vector3(0, 0.17, 0)))
				for k in rnd.randi_range(3, 5):
					tufts.append(Transform3D(Basis.from_euler(Vector3(rnd.randf_range(-0.45, 0.45), rnd.randf() * TAU, rnd.randf_range(-0.45, 0.45))).scaled(Vector3.ONE * rnd.randf_range(0.7, 1.2)), at + Vector3(rnd.randf_range(-0.1, 0.1), 0.10, rnd.randf_range(-0.1, 0.1))))
	var blade := CylinderMesh.new()
	blade.top_radius = 0.0
	blade.bottom_radius = 0.035
	blade.height = 0.26
	blade.radial_segments = 3
	blade.rings = 0
	blade.cap_top = false
	blade.cap_bottom = false
	var head := SphereMesh.new()
	head.radius = 0.055
	head.height = 0.08
	head.radial_segments = 6
	head.rings = 2
	var ball := SphereMesh.new()
	ball.radial_segments = 14
	ball.rings = 7
	ball.radius = 1.0
	ball.height = 2.0
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.002
	disc.radial_segments = 14
	disc.rings = 0
	var one := (load("res://art/tree.glb") as PackedScene).instantiate()
	GameToon.dress(one, true, {"leaf": _season.leaf, "light leaf": _season.leaf_2})
	var crown: MeshInstance3D = one.find_child("body", true, false)
	for many: Array in [[blade, tufts, GameToon.of((_season.grass as Color).darkened(0.16), "", false)], [head, flowers, GameToon.of(Color("#fff2a8"), "", false)], [ball, bushes, GameToon.of((_season.leaf as Color).lerp(_season.leaf_2, 0.25))], [disc, spots, _cold(GameToon.of((_season.grass as Color).darkened(0.07), "", false), _season.grass)], [crown.mesh, trees, crown.material_override]]:
		var set_ := MultiMesh.new()
		set_.transform_format = MultiMesh.TRANSFORM_3D
		set_.mesh = many[0]
		set_.instance_count = many[1].size()
		for i in many[1].size():
			set_.set_instance_transform(i, many[1][i])
		var shown := MultiMeshInstance3D.new()
		shown.multimesh = set_
		shown.material_override = many[2]
		shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shown)
	one.free()


func _outside(p: Vector2i) -> int:
	return maxi(maxi(-p.x, p.x - place.size.x), maxi(-p.y, p.y - place.size.y))


## sky: numbers of GameData.SKIES, or something between two of them.
func shine(sky: Dictionary) -> void:
	for lamp in lamps:
		lamp.light_energy = sky.lamps
		lamp.visible = sky.lamps > 0.05
	if sea.material_override is ShaderMaterial and not GameData.GRAY:
		sea.material_override.set_shader_parameter("deep", sky.water)
	GameHouse.glow(sky.lamps)
