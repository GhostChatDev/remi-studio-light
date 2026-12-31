class_name HomHouse
extends Node3D
## Builds the house of a HomPlan: walls, doors that open for whoever comes, windows, floor, roof, and what one bumps into. Its middle is the middle of the plan, on the ground.
##   var house := HomHouse.new(HomPlan.read(text))       add_child(house)       house.watch = hero
## watch: when he goes in, the roof and the upper half of the walls go away and he is seen from any side. paint: func(colour) -> Material, for the look of a game;
## a colour is a Color or a word: "pane" (glass), "lamp", "fire". white: snow on the roof. lights: where a lamp or a fire burns, for lights of your own. beams: dark timber at the corners and under the roof.

const CUT: float = 1.05                  # metres; what is above this goes away when he is inside
const DOOR: float = 2.15
const SILL: float = 0.95
const HEAD: float = 2.05
const EAVES: float = 0.42
const NEAR: float = 1.7                  # metres to a door that opens
const BEAM := Color("#5b3a2c")
const FLOOR := Color("#b98d5e")
const STONE := Color("#9aa0ab")
const WOOD := Color("#8a5a3a")

var plan: HomPlan
var watch: Node3D = null
var paint: Callable = plain
var beams: bool = true
var white: bool = false
var lights: Array[Vector3] = []
var top: Node3D = null                   # roof and upper walls
var leaves: Array[Dictionary] = []       # the doors: {"node", "at", "open"}
var _low: Dictionary = {}
var _high: Dictionary = {}
var _caps: Dictionary = {}               # what one sees of the walls where they are cut
var _fine: Dictionary = {}               # too thin for a shadow of its own: tiles, shutters, frames; the same twice, below and above the cut
var _fine_high: Dictionary = {}
var _posts: Dictionary = {}
var _cut: MeshInstance3D = null
var _wall := StaticBody3D.new()

static var _plain: Dictionary = {}


func _init(p: HomPlan) -> void:
	plan = p


## The look when a game gives none.
static func plain(colour: Variant) -> Material:
	if not _plain.has(colour):
		var m := StandardMaterial3D.new()
		m.albedo_color = colour if colour is Color else Color({"pane": "#9fc4d8", "lamp": "#ffe27a", "fire": "#ff9a3c"}[colour])
		m.roughness = 0.9
		_plain[colour] = m
	return _plain[colour]


func _ready() -> void:
	add_child(_wall)
	for p in plan.inside():
		var a := plan.spot(Vector2(p)) + Vector3(0, 0.02, 0)
		var c := plan.cell
		HomBrick.quad(_low, FLOOR if (p.x + p.y) % 2 else FLOOR.lightened(0.06), a, a + Vector3(c, 0, 0), a + Vector3(c, 0, c), a + Vector3(0, 0, c))
	for piece in plan.pieces():
		_piece(piece)
	_things()
	_roofs()
	add_child(HomBrick.mesh(_low, paint))
	top = HomBrick.mesh(_high, paint)
	add_child(top)
	for part: Array in [[_fine, self], [_fine_high, top]]:
		var thin := HomBrick.mesh(part[0], paint)
		thin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part[1].add_child(thin)
	_cut = HomBrick.mesh(_caps, paint)
	_cut.visible = false
	_cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_cut)


## A box that may reach over the line at which the house is cut open. fine: it throws no shadow.
func _split(colour: Variant, middle: Vector3, big: Vector3, fine: bool = false) -> void:
	var from := middle.y - big.y * 0.5
	var to := middle.y + big.y * 0.5
	var over := from < CUT and to > CUT
	for part: Array in [[_fine if fine else _low, from, minf(to, CUT), "top"], [_fine_high if fine else _high, maxf(from, CUT), to, "bottom"]]:
		if part[2] - part[1] > 0.001:
			HomBrick.box(part[0], colour, Vector3(middle.x, (part[1] + part[2]) * 0.5, middle.z), Vector3(big.x, part[2] - part[1], big.z), Basis.IDENTITY, part[3] if over else "")
	if over:
		HomBrick.box(_caps, colour, Vector3(middle.x, CUT, middle.z), Vector3(big.x, 0.01, big.z))


func _bump(middle: Vector3, big: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = big
	shape.shape = box
	shape.position = middle
	_wall.add_child(shape)


func _piece(piece: Dictionary) -> void:
	var way: Vector2i = piece.way
	var x := way.x == 1
	var half := plan.thick * 0.5
	var a := plan.spot(Vector2(piece.from, piece.line) if x else Vector2(piece.line, piece.from))
	var b := plan.spot(Vector2(piece.to, piece.line) if x else Vector2(piece.line, piece.to))
	var first := is_equal_approx(piece.from, roundf(piece.from))            # it ends on a corner: there it reaches to the outer edge
	var last := is_equal_approx(piece.to, roundf(piece.to))
	var dir := Vector3(way.x, 0, way.y)
	a -= dir * (half if first else 0.0)
	b += dir * (half if last else 0.0)
	var mid := (a + b) * 0.5
	var long := a.distance_to(b)
	var big := func(l: float, y: float, w: float) -> Vector3: return Vector3(l if x else w, y, w if x else l)
	var h := plan.high
	var out := _outside(piece)
	if out != Vector3.ZERO and piece.kind != "D":              # a foot of stone, seen from the street
		_split(STONE, mid + out * 0.05 + Vector3(0, 0.17, 0), big.call(long + 0.1, 0.34, plan.thick + 0.06), true)
	match piece.kind:
		"#":
			_split(plan.wall, mid + Vector3(0, h * 0.5, 0), big.call(long, h, plan.thick))
			_bump(mid + Vector3(0, h * 0.5, 0), big.call(long, h, plan.thick))
		"W":
			_split(plan.wall, mid + Vector3(0, SILL * 0.5, 0), big.call(long, SILL, plan.thick))
			_split(plan.wall, mid + Vector3(0, (h + HEAD) * 0.5, 0), big.call(long, h - HEAD, plan.thick))
			_split("pane", mid + Vector3(0, (SILL + HEAD) * 0.5, 0), big.call(long, HEAD - SILL, 0.05))
			for y: float in [SILL, HEAD]:
				_split(BEAM, mid + Vector3(0, y, 0), big.call(long + 0.1, 0.09, plan.thick + 0.1), true)
			for at: Vector3 in [a, mid, b]:
				_split(BEAM, at + Vector3(0, (SILL + HEAD) * 0.5, 0), big.call(0.08, HEAD - SILL, plan.thick * 0.6 if at == mid else plan.thick + 0.06), true)
			if out != Vector3.ZERO:                            # shutters and flowers, to the street
				for at: Vector3 in [a - dir * 0.24, b + dir * 0.24]:
					_split(plan.tiles.lightened(0.1), at + out * (half + 0.03) + Vector3(0, (SILL + HEAD) * 0.5, 0), big.call(0.36, HEAD - SILL + 0.06, 0.06), true)
				_split(WOOD, mid + out * (half + 0.16) + Vector3(0, SILL - 0.16, 0), big.call(long, 0.18, 0.24), true)
				for k in int(long / 0.2):
					_split([Color("#e8605a"), Color("#fff2a8"), Color("#f0a0c0")][k % 3], a + dir * (0.1 + k * 0.2) + out * (half + 0.17) + Vector3(0, SILL - 0.01, 0), Vector3(0.14, 0.15, 0.14), true)
			_bump(mid + Vector3(0, h * 0.5, 0), big.call(long, h, plan.thick))
		"D":
			_split(plan.wall, mid + Vector3(0, (h + DOOR) * 0.5, 0), big.call(long, h - DOOR, plan.thick))
			_split(BEAM, mid + Vector3(0, DOOR, 0), big.call(long + 0.1, 0.12, plan.thick + 0.1), true)
			if out != Vector3.ZERO:                            # a step, and a little roof against the rain
				HomBrick.box(_fine, STONE.lightened(0.15), mid + out * 0.3 + Vector3(0, 0.02, 0), big.call(long + 0.4, 0.05, 0.75))
				HomBrick.box(_high, plan.tiles, mid + out * (half + 0.36) + Vector3(0, DOOR + 0.24, 0), big.call(long + 0.6, 0.1, 0.85), Basis(dir, (0.3 if x else -0.3) * (out.z + out.x)))
			for at: Vector3 in [a, b]:
				_split(BEAM, at + Vector3(0, DOOR * 0.5, 0), big.call(0.09, DOOR, plan.thick + 0.08), true)
			_bump(mid + Vector3(0, (h + DOOR) * 0.5, 0), big.call(long, h - DOOR, plan.thick))
			var many := 2 if long > 1.5 else 1
			for i in many:
				_leaf(a if i == 0 else b, (dir if i == 0 else -dir), long / many, 1.0 if i == 0 else -1.0)
	if beams and piece.kind == "#" and h > 2.0:
		for end: Array in [[a, first, dir], [b, last, -dir]]:
			var post: Vector3 = end[0] + end[2] * half
			if end[1] and not _posts.has(post.snapped(Vector3.ONE * 0.05)):
				_posts[post.snapped(Vector3.ONE * 0.05)] = true
				_split(BEAM, post + Vector3(0, h * 0.5, 0), Vector3(plan.thick + 0.07, h, plan.thick + 0.07), true)
	if beams:
		HomBrick.box(_fine_high, BEAM, mid + Vector3(0, h - 0.07, 0), big.call(long + 0.03, 0.14, plan.thick + 0.06))


## The way to the street from a wall, ZERO for one between two rooms.
func _outside(piece: Dictionary) -> Vector3:
	var way: Vector2i = piece.way
	var middle: float = (piece.from + piece.to) * 0.5
	var at := Vector2(middle, piece.line) if way.x == 1 else Vector2(piece.line, middle)
	var side := Vector2(way.y, way.x) * 0.5
	var one := plan.room(at + side) == 0
	return Vector3(side.x, 0, side.y) * (2.0 if one else -2.0) if one != (plan.room(at - side) == 0) else Vector3.ZERO


## A leaf hangs at one end and swings away from whoever comes. It bumps into nobody.
func _leaf(at: Vector3, dir: Vector3, long: float, turn: float) -> void:
	var hinge := Node3D.new()
	hinge.position = at
	hinge.rotation.y = atan2(-dir.z, dir.x)
	add_child(hinge)
	var t := {}
	HomBrick.box(t, plan.tiles.darkened(0.25).lerp(WOOD, 0.4), Vector3(long * 0.5, DOOR * 0.5, 0), Vector3(long - 0.08, DOOR - 0.1, 0.07))
	HomBrick.box(t, plan.tiles.darkened(0.1).lerp(WOOD, 0.4), Vector3(long * 0.5, DOOR * 0.66, 0), Vector3(long * 0.6, DOOR * 0.36, 0.1))
	HomBrick.box(t, Color("#ffc83c"), Vector3(long * 0.86, DOOR * 0.46, 0), Vector3(0.07, 0.07, 0.2))
	hinge.add_child(HomBrick.mesh(t, paint))
	leaves.append({"node": hinge, "at": at + dir * long * 0.5, "side": Vector3(-dir.z, 0, dir.x), "shut": hinge.rotation.y, "open": 0.0, "to": 1.0, "turn": turn})


## Simple things, so that a room says what it is.
func _things() -> void:
	for z in plan.size.y:
		for x in plan.size.x:
			var p := Vector2i(x, z)
			var at := plan.spot(Vector2(p))
			match plan.at(p):
				"t":
					HomBrick.box(_low, WOOD, at + Vector3(0, 0.74, 0), Vector3(1.1, 0.08, 0.8))
					HomBrick.box(_fine, plan.tiles.lerp(Color("#fff8ea"), 0.35), at + Vector3(0, 0.025, 0), Vector3(2.0, 0.02, 1.7))
					HomBrick.box(_fine, plan.tiles.lerp(Color("#fff8ea"), 0.7), at + Vector3(0, 0.03, 0), Vector3(1.75, 0.02, 1.45))
					HomBrick.box(_fine, Color("#fff8ea"), at + Vector3(0.2, 0.8, -0.1), Vector3(0.3, 0.05, 0.3))
					for c: Vector2 in [Vector2(-0.45, -0.3), Vector2(0.45, -0.3), Vector2(-0.45, 0.3), Vector2(0.45, 0.3)]:
						HomBrick.box(_low, WOOD.darkened(0.2), at + Vector3(c.x, 0.36, c.y), Vector3(0.09, 0.72, 0.09))
					for s: float in [-1.0, 1.0]:               # two chairs
						var chair := at + Vector3(s * 0.78, 0, 0)
						HomBrick.box(_low, WOOD.lightened(0.08), chair + Vector3(0, 0.44, 0), Vector3(0.42, 0.07, 0.42))
						HomBrick.box(_low, WOOD.lightened(0.08), chair + Vector3(s * 0.19, 0.72, 0), Vector3(0.06, 0.5, 0.42))
						for c: Vector2 in [Vector2(-0.16, -0.16), Vector2(0.16, -0.16), Vector2(-0.16, 0.16), Vector2(0.16, 0.16)]:
							HomBrick.box(_low, WOOD.darkened(0.2), chair + Vector3(c.x, 0.21, c.y), Vector3(0.06, 0.42, 0.06))
					_bump(at + Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 0.8))
				"b":
					for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
						if plan.at(p + d) == "b":
							var mid := at + Vector3(d.x, 0, d.y) * plan.cell * 0.5
							var big := Vector3(1.9 if d.x else 0.95, 0.35, 0.95 if d.x else 1.9)
							HomBrick.box(_low, WOOD, mid + Vector3(0, 0.22, 0), big)
							HomBrick.box(_low, plan.tiles.lightened(0.15), mid + Vector3(d.x, 0, d.y) * -0.2 + Vector3(0, 0.44, 0), big * Vector3(0.78 if d.x else 0.96, 0.4, 0.96 if d.x else 0.78))
							HomBrick.box(_low, Color("#fff8ea"), mid + Vector3(d.x, 0, d.y) * 0.72 + Vector3(0, 0.46, 0), Vector3(0.4 if d.x else 0.7, 0.16, 0.7 if d.x else 0.4))
							_bump(mid + Vector3(0, 0.3, 0), Vector3(big.x, 0.6, big.z))
				"s":
					HomBrick.box(_low, WOOD, at + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.4))
					for i in 4:
						HomBrick.box(_low, [plan.tiles, Color("#4a78b8"), Color("#4f9070"), Color("#e0a83c")][i], at + Vector3(-0.3 + i * 0.2, 1.02, 0), Vector3(0.14, 0.05, 0.26))
					_bump(at + Vector3(0, 0.5, 0), Vector3(0.9, 1.0, 0.4))
				"f":
					_split(STONE, at + Vector3(0, plan.high * 0.5, 0), Vector3(0.9, plan.high, 0.6))
					if plan.roof != "none":
						HomBrick.box(_high, STONE, at + Vector3(0, plan.high + 1.1, 0), Vector3(0.6, 2.6, 0.6))
						HomBrick.box(_high, STONE.darkened(0.2), at + Vector3(0, plan.high + 2.4, 0), Vector3(0.74, 0.14, 0.74))
					lights.append(at + Vector3(0, 0.6, 0.7))
					HomBrick.box(_low, "fire", at + Vector3(0, 0.3, 0.2), Vector3(0.5, 0.4, 0.3))
					_bump(at + Vector3(0, plan.high * 0.5, 0), Vector3(0.9, plan.high, 0.6))
				"l":
					HomBrick.box(_low, BEAM, at + Vector3(0, 0.45, 0), Vector3(0.1, 0.9, 0.1))
					lights.append(at + Vector3(0, 1.4, 0))
					HomBrick.box(_low, "lamp", at + Vector3(0, 0.98, 0), Vector3(0.24, 0.22, 0.24))


func _roofs() -> void:
	if plan.roof == "none":
		return
	var out := plan.thick
	var main := Rect2()
	for wing in plan.wings():
		var r := Rect2(wing)
		if main.size == Vector2.ZERO:
			main = r
		elif plan.roof == "gable":                             # a wing ends under the ridge of the main roof, or it would look out behind
			for i in 2:
				if r.position[i] <= main.position[i] and r.end[i] > main.end[i]:
					r = r.grow_side(SIDE_LEFT if i == 0 else SIDE_TOP, r.position[i] - main.get_center()[i])
				elif r.end[i] >= main.end[i] and r.position[i] < main.position[i]:
					r = r.grow_side(SIDE_RIGHT if i == 0 else SIDE_BOTTOM, main.get_center()[i] - r.end[i])
		var w := r.size.x * plan.cell + out
		var d := r.size.y * plan.cell + out
		var at := plan.spot(r.get_center()) + Vector3(0, plan.high, 0)
		if plan.roof == "flat":
			HomBrick.box(_high, plan.tiles, at + Vector3(0, 0.08, 0), Vector3(w + 0.3, 0.16, d + 0.3))
			continue
		var rise := minf(w, d) * 0.42
		var long_x := w > d or is_equal_approx(w, d)
		HomBrick.gable(_high, plan.wall, at, w, d, rise, long_x)
		HomBrick.roof(_high, plan.tiles, at, w, d, rise, long_x, 0.15, EAVES)
		if white:
			HomBrick.roof(_high, Color("#f6faff"), at + Vector3(0, 0.16, 0), w, d, rise, long_x, 0.13, EAVES - 0.06)
			continue
		HomBrick.tiles(_fine_high, plan.tiles, at, w, d, rise, long_x, 0.15, EAVES)


## Is this place (in the world) under the roof?
func holds(place: Vector3) -> bool:
	var at := to_local(place) if is_inside_tree() else place - position
	return absf(at.y) < plan.high and plan.room(Vector2(at.x, at.z) / plan.cell + Vector2(plan.size - Vector2i.ONE) * 0.5) > 0


func _process(delta: float) -> void:
	if watch == null or not is_instance_valid(watch):
		return
	top.visible = not holds(watch.global_position)
	_cut.visible = not top.visible
	var at := to_local(watch.global_position)
	for leaf in leaves:
		var near: bool = Vector2(at.x - leaf.at.x, at.z - leaf.at.z).length() < NEAR and absf(at.y) < DOOR
		if near and leaf.open < 0.02:                          # to the side on which he does not stand
			leaf.to = signf((at - leaf.at).dot(leaf.side) + 0.001) * leaf.turn
		leaf.open = move_toward(leaf.open, 1.0 if near else 0.0, delta * 4.0)
		leaf.node.rotation.y = leaf.shut + smoothstep(0.0, 1.0, leaf.open) * leaf.to * 1.75
