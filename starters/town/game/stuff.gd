class_name GameStuff
extends StaticBody3D
## What stands in the town and is no model of art/: the well, a stall, a bench, and the landmark that is seen from everywhere. Built of boxes like the houses.

var _t: Dictionary = {}
var _wings: Node3D = null


func _init(what: String, at: Vector3, season: Dictionary, big: Vector3 = Vector3.ONE) -> void:
	position = at
	var g := func(c: Color) -> Color: return GameLand.gray(c)
	var stone: Color = g.call(GameData.COLOURS.stone)
	var wood: Color = g.call(GameData.COLOURS.wood)
	var red: Color = g.call(GameData.ROOFS.red)
	var body := big
	match what:
		"W":
			_ring(stone, 0.0, 0.75, 0.95, 0.9)
			_ring(g.call(Color("#3f7fb0")), 0.0, 0.7, 0.72, 0.72)
			for s: float in [-1.0, 1.0]:
				HomBrick.box(_t, wood, Vector3(s * 0.8, 1.2, 0), Vector3(0.14, 1.9, 0.14))
			HomBrick.roof(_t, red, Vector3(0, 2.1, 0), 1.9, 1.3, 0.5, true, 0.1, 0.15)
			body = Vector3(1.6, 1.0, 1.6)
		"S":
			HomBrick.box(_t, wood, Vector3(0, 0.45, 0.1), Vector3(1.7, 0.9, 0.8))
			for i in 5:
				HomBrick.box(_t, [red, g.call(GameData.COLOURS.paper)][i % 2], Vector3(-0.72 + i * 0.36, 2.0, 0.15), Vector3(0.36, 0.08, 1.5), Basis(Vector3.RIGHT, 0.3))
				HomBrick.box(_t, g.call([Color("#e8605a"), Color("#f0b23c"), Color("#7fb04c")][i % 3]), Vector3(-0.62 + i * 0.31, 0.98, 0.15), Vector3(0.26, 0.2, 0.5))
			for x: float in [-0.8, 0.8]:
				for z: float in [-0.45, 0.75]:
					HomBrick.box(_t, wood, Vector3(x, 1.0, z), Vector3(0.09, 2.0, 0.09))
			body = Vector3(1.7, 1.2, 1.1)
		"b":
			HomBrick.box(_t, wood, Vector3(0, 0.45, 0), Vector3(1.5, 0.1, 0.45))
			HomBrick.box(_t, wood, Vector3(0, 0.85, -0.22), Vector3(1.5, 0.3, 0.08))
			for x: float in [-0.6, 0.6]:
				HomBrick.box(_t, wood.darkened(0.2), Vector3(x, 0.4, -0.05), Vector3(0.1, 0.8, 0.4))
			body = Vector3(1.5, 0.9, 0.5)
		"tower", "mill", "beacon":
			body = _tall(what, season)
		"g":
			HomBrick.box(_t, g.call(GameData.COLOURS.earth).darkened(0.25), Vector3(0, 0.04, 0), Vector3(1.6, 0.1, 1.5))
			for row in 3:
				for i in 5:
					var leaf: Color = g.call([season.leaf, season.leaf_2][(row + i) % 2])
					if season.white == 0.0:
						HomBrick.box(_t, leaf, Vector3(-0.6 + i * 0.3, 0.17, -0.48 + row * 0.48), Vector3(0.18, 0.18, 0.18), Basis(Vector3.UP, i * 0.7 + row))
						if (hash(at) + row) % 3 != 0:
							HomBrick.box(_t, g.call([Color("#e8703c"), Color("#d8485a"), Color("#f0c23c")][(hash(at) + row) % 3]), Vector3(-0.6 + i * 0.3, 0.29, -0.48 + row * 0.48), Vector3(0.1, 0.1, 0.1))
			for s: float in [-1.0, 1.0]:                        # a low fence
				for y: float in [0.28, 0.5]:
					HomBrick.box(_t, wood.lightened(0.2), Vector3(0, y, s * 0.86), Vector3(1.8, 0.07, 0.05))
					HomBrick.box(_t, wood.lightened(0.2), Vector3(s * 0.88, y, 0), Vector3(0.05, 0.07, 1.74))
				for i in 4:
					HomBrick.box(_t, wood.lightened(0.1), Vector3(-0.88 + i * 0.587, 0.32, s * 0.86), Vector3(0.09, 0.64, 0.09))
			body = Vector3(1.8, 0.7, 1.75)
		"Y":
			for s: float in [-1.0, 1.0]:
				HomBrick.box(_t, wood.lightened(0.1), Vector3(0, 0.12, s * 0.42), Vector3(1.9, 0.5, 0.1), Basis(Vector3.RIGHT, s * 0.25))
				HomBrick.box(_t, g.call([GameData.ROOFS.red, GameData.ROOFS.blue, GameData.ROOFS.yellow][hash(at) % 3]), Vector3(0, 0.36, s * 0.49), Vector3(1.95, 0.12, 0.14), Basis(Vector3.RIGHT, s * 0.25))
				HomBrick.box(_t, wood, Vector3(s * 1.05, 0.2, 0), Vector3(0.5, 0.56, 0.5), Basis(Vector3.UP, PI * 0.25))
			HomBrick.box(_t, wood.darkened(0.2), Vector3(0, 0.0, 0), Vector3(1.9, 0.1, 0.8))
			HomBrick.box(_t, wood.lightened(0.2), Vector3(0.1, 0.3, 0), Vector3(0.3, 0.07, 0.9))
			body = Vector3(2.0, 0.6, 1.0)
			rotation.y = (hash(at) % 7 - 3) * 0.12
		"oak":
			body = Vector3(1.4, 5.0, 1.4)
		_:
			HomBrick.box(_t, g.call(Color.WHITE), Vector3(0, big.y * 0.5, 0), big)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = body
	shape.shape = box
	shape.position.y = body.y * 0.5
	add_child(shape)
	if not _t.is_empty():
		add_child(HomBrick.mesh(_t, GameHouse.paint))
	if what == "oak":
		var tree := (load("res://art/tree.glb") as PackedScene).instantiate()
		add_child(tree)
		tree.scale = Vector3.ONE * 3.1
		GameToon.dress(tree, true, {"leaf": season.leaf, "light leaf": season.leaf_2} if not GameData.GRAY else {"leaf": GameData.COLOURS.gray, "light leaf": GameData.COLOURS.gray, "bark": GameData.COLOURS.gray})


## A round wall of twelve sides, from y up so high; wide: at its foot, top: above.
func _ring(colour: Color, y: float, high: float, wide: float, top: float) -> void:
	for i in 12:
		var a := Vector3(cos(i * TAU / 12), 0, sin(i * TAU / 12))
		var b := Vector3(cos((i + 1) * TAU / 12), 0, sin((i + 1) * TAU / 12))
		var up := Vector3(0, y + high, 0)
		HomBrick.quad(_t, colour, b * top + up, a * top + up, a * wide + Vector3(0, y, 0), b * wide + Vector3(0, y, 0))
		HomBrick.quad(_t, colour, up, up, a * top + up, b * top + up)


func _tall(what: String, season: Dictionary) -> Vector3:
	var g := func(c: Color) -> Color: return GameLand.gray(c)
	var light: Color = g.call((season.wall as Color).lightened(0.15))
	var stone: Color = g.call(GameData.COLOURS.stone)
	var red: Color = g.call(GameData.ROOFS.red)
	var high := 7.0
	_ring(stone, 0.0, 0.8, 1.85, 1.8)
	if what == "beacon":
		for i in 5:
			_ring(red if i % 2 else light, 0.8 + i * 1.3, 1.3, 1.6 - i * 0.12, 1.48 - i * 0.12)
	else:
		_ring(light if what == "mill" else stone.lightened(0.18), 0.8, high - 0.8, 1.6, 1.25 if what == "mill" else 1.5)
	_ring(stone, 7.0 if what != "beacon" else 7.3, 0.3, 1.75, 1.75)
	if what == "beacon":
		_ring_pane(7.6, 1.1, 0.85)
		_ring(red, 8.7, 1.0, 1.25, 0.05)
	else:
		_ring(g.call(GameData.ROOFS.blue) if what == "tower" else red, 7.3, 2.2, 2.0, 0.05)
	for y: float in [3.1, 4.7]:
		var out := (1.6 - (y - 0.8) / 1.3 * 0.12 if what == "beacon" else 1.6 - (y - 0.8) * (0.056 if what == "mill" else 0.016)) * 0.966
		HomBrick.box(_t, g.call(GameData.COLOURS.timber), Vector3(0, y, out), Vector3(0.6, 0.86, 0.12))
		HomBrick.box(_t, "pane", Vector3(0, y, out + 0.05), Vector3(0.42, 0.68, 0.1))
	HomBrick.box(_t, g.call(GameData.COLOURS.timber), Vector3(0, 1.0, 1.72), Vector3(1.0, 2.0, 0.3))
	if what == "tower":                                      # a clock with golden hands
		HomBrick.box(_t, g.call(GameData.COLOURS.paper), Vector3(0, 6.1, 1.52), Vector3(1.3, 1.3, 0.16))
		HomBrick.box(_t, g.call(GameData.COLOURS.ink), Vector3(0, 6.3, 1.63), Vector3(0.1, 0.5, 0.06))
		HomBrick.box(_t, g.call(GameData.COLOURS.ink), Vector3(0.17, 6.1, 1.63), Vector3(0.4, 0.1, 0.06))
	if what == "mill":
		_wings = Node3D.new()
		_wings.position = Vector3(0, 5.8, 1.75)
		var t := {}
		for i in 4:
			var turn := Basis(Vector3.BACK, i * PI * 0.5 + 0.4)
			HomBrick.box(t, g.call(GameData.COLOURS.wood), turn * Vector3(0, 1.7, 0), Vector3(0.14, 3.4, 0.12), turn)
			HomBrick.box(t, g.call(GameData.COLOURS.paper), turn * Vector3(0.36, 2.0, 0), Vector3(0.62, 2.5, 0.05), turn)
		_wings.add_child(HomBrick.mesh(t, GameHouse.paint))
		add_child(_wings)
	return Vector3(3.2, high, 3.2)


func _ring_pane(y: float, high: float, wide: float) -> void:
	for i in 12:
		var a := Vector3(cos(i * TAU / 12), 0, sin(i * TAU / 12)) * wide
		var b := Vector3(cos((i + 1) * TAU / 12), 0, sin((i + 1) * TAU / 12)) * wide
		HomBrick.quad(_t, "pane", b + Vector3(0, y + high, 0), a + Vector3(0, y + high, 0), a + Vector3(0, y, 0), b + Vector3(0, y, 0))


func _process(delta: float) -> void:
	if _wings != null:
		_wings.rotation.z -= delta * 0.5
