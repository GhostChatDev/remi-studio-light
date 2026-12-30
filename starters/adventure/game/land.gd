class_name GameLand
extends Node3D
## Builds the land of GameData.ISLES and puts everything of GameData.THINGS on it. One mesh, one wall for all.

const T: float = GameData.TILE
const DEEP: float = -2.0

var spots: Dictionary = {}              # sign -> places, as Vector3 on the ground
var lowest: float = -1.2                # here is the water
var sea: MeshInstance3D = null


static func height(x: int, z: int) -> float:
	if z < 0 or z >= GameData.LAND.size() or x < 0 or x >= GameData.LAND[z].length() or not GameData.LAND[z][x].is_valid_int():
		return DEEP
	return GameData.LAND[z][x].to_int() * GameData.STEP


func _ready() -> void:
	_ground()
	_water()
	_grass()
	for z in GameData.THINGS.size():
		for x in GameData.THINGS[z].length():
			var sign: String = GameData.THINGS[z][x]
			if sign in ". ":
				continue
			var at := Vector3((x + 0.5) * T, height(x, z), (z + 0.5) * T)
			spots[sign] = spots.get(sign, []) + [at]
			if GameData.THING.has(sign):
				_thing(sign, at)


## Tops of grass with a small lip, walls of earth with stones in them. Each square of its own colour by a hair, so that the ground is not dead.
func _ground() -> void:
	var tool := {"grass": SurfaceTool.new(), "earth": SurfaceTool.new(), "stone": SurfaceTool.new(), "edge": SurfaceTool.new()}
	for t: SurfaceTool in tool.values():
		t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in GameData.LAND.size():
		for x in GameData.LAND[z].length():
			var h := height(x, z)
			if h == DEEP:
				continue
			var a := Vector3(x * T, h, z * T)
			_flat(tool.grass, a, a + Vector3(T, 0, 0), a + Vector3(T, 0, T), a + Vector3(0, 0, T))
			for side: Array in [[1, 0, Vector3(T, 0, T), Vector3(T, 0, 0)], [-1, 0, Vector3(0, 0, 0), Vector3(0, 0, T)], [0, 1, Vector3(0, 0, T), Vector3(T, 0, T)], [0, -1, Vector3(T, 0, 0), Vector3(0, 0, 0)]]:
				var low := height(x + side[0], z + side[1])
				if low >= h:
					continue
				var p: Vector3 = a + side[2]
				var q: Vector3 = a + side[3]
				var out := Vector3(side[0], 0, side[1])
				var down := Vector3(0, low - h, 0)
				_flat(tool.earth, p, q, q + down, p + down)
				var lip := Vector3(0, -0.22, 0)                       # the grass hangs over the edge
				_flat(tool.edge, p + out * 0.07, q + out * 0.07, q + out * 0.07 + lip, p + out * 0.07 + lip)
				_flat(tool.edge, p, q, q + out * 0.07, p + out * 0.07)
				var rnd := RandomNumberGenerator.new()
				rnd.seed = x * 91 + z * 57 + side[0] * 7 + side[1] * 13
				for i in rnd.randi_range(0, 2):
					var c: Vector3 = p.lerp(q, rnd.randf_range(0.2, 0.8)) + down * rnd.randf_range(0.4, 0.8) + out * 0.03
					var w := (q - p).normalized() * rnd.randf_range(0.14, 0.3)
					var u := Vector3(0, rnd.randf_range(0.08, 0.15), 0)
					_flat(tool.stone, c - w + u, c + w + u, c + w - u, c - w - u)
	var mesh := ArrayMesh.new()
	for what: String in tool:
		var before := mesh.get_surface_count()
		(tool[what] as SurfaceTool).commit(mesh)
		if mesh.get_surface_count() > before:
			mesh.surface_set_material(before, GameToon.of((GameData.COLOURS.grass as Color).darkened(0.1) if what == "edge" else GameData.COLOURS[what], "", false))
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	add_child(shown)
	var wall := StaticBody3D.new()
	for z in GameData.LAND.size():                     # boxes, rows of the same height as one: nobody slips through a box
		var x := 0
		while x < GameData.LAND[z].length():
			var h := height(x, z)
			var to := x + 1
			while to < GameData.LAND[z].length() and height(to, z) == h:
				to += 1
			if h != DEEP:
				var shape := CollisionShape3D.new()
				var box := BoxShape3D.new()
				box.size = Vector3((to - x) * T, h - DEEP + 2.0, T)
				shape.shape = box
				shape.position = Vector3((x + to) * 0.5 * T, (h + DEEP - 2.0) * 0.5, (z + 0.5) * T)
				wall.add_child(shape)
			x = to
	add_child(wall)


func _flat(t: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	t.set_normal((c - a).cross(b - a).normalized())
	for p: Vector3 in [a, b, c, a, c, d]:
		t.add_vertex(p)


## Tufts and flowers, all in two draws. They stand where nothing else stands.
func _grass() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	var tufts: Array[Transform3D] = []
	var flowers: Array[Transform3D] = []
	for z in GameData.LAND.size():
		for x in GameData.LAND[z].length():
			if height(x, z) == DEEP:
				continue
			for i in rnd.randi_range(0, 3):
				var at := Vector3((x + rnd.randf_range(0.1, 0.9)) * T, height(x, z), (z + rnd.randf_range(0.1, 0.9)) * T)
				if rnd.randf() < 0.22:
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
	for one: Array in [[blade, tufts, (GameData.COLOURS.grass as Color).darkened(0.16)], [head, flowers, Color("#fff2a8")]]:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = one[0]
		many.instance_count = one[1].size()
		for i in one[1].size():
			many.set_instance_transform(i, one[1][i])
		var shown := MultiMeshInstance3D.new()
		shown.multimesh = many
		shown.material_override = GameToon.of(one[2], "", false)
		shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shown)


func _water() -> void:
	sea = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	sea.mesh = plane
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/water.gdshader")
	m.set_shader_parameter("deep", GameData.SKIES[GameData.SKY].water)
	m.set_shader_parameter("foam", GameData.COLOURS.foam)
	sea.material_override = m
	sea.position = Vector3(GameData.LAND[0].length() * T * 0.5, lowest + 0.8, GameData.LAND.size() * T * 0.5)
	add_child(sea)


func _thing(sign: String, at: Vector3) -> void:
	var about: Array = GameData.THING[sign]
	var body := GameThing.new()
	body.position = at
	body.what = about[0]
	body.wide = about[1]
	body.high = about[2]
	body.rotation_degrees.y = about[3]
	add_child(body)
	var bright: float = GameData.SKIES[GameData.SKY].lamps
	if sign == "L" and bright > 0.0:
		var lamp := OmniLight3D.new()
		lamp.light_color = GameData.COLOURS.light
		lamp.light_energy = bright
		lamp.omni_range = 7.0
		lamp.position = at + Vector3(0.3, 1.5, 0.4)
		add_child(lamp)
