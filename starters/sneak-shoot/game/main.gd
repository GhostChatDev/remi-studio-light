class_name GameMain
extends Node3D
## The picture, the sound and the hands. The game itself is `r` (rules.gd): each step this reads it and what it `told`, and gives it four things: way, aim, fire, sneak.
## Left thumb walks, right thumb aims and fires (pull it far). Keys: WASD, mouse, Shift sneak, G flask, R load, Esc pause. A controller: two sticks, RT fire, LB sneak, RB flask, X load, Start.
const COLD := Color("58f0e0")
const HOT := Color("ff8a3c")
const CREAM := Color("fff0d0")
const CONES := {"calm": Color(0.75, 1.0, 1.0, 0.30), "looks": Color(1.0, 0.92, 0.35, 0.27), "sure": Color(1.0, 0.16, 0.12, 0.26)}
var r: GameRules
var mode := "title"                      # title, play, pause; r.over says how it ended
var no_stop := false                     # tests and films: goes on without a window in front
var bot: RefCounted = null               # something with play(rules) instead of hands: tests/bot.gd
var clay: Shader = preload("res://game/clay.gdshader")
var font: Font = preload("res://art/Nunito-Black.ttf")
var face: Texture2D = load("res://art/face.png") if ResourceLoader.exists("res://art/face.png") else null
var cam := Camera3D.new()
var look := Vector3.ZERO
var hud := Control.new()
var ranger: GamePerson
var crew: Dictionary = {}                # foe id -> GamePerson
var cones: Dictionary = {}               # foe id -> [MeshInstance3D, rays]
var fallen: Array[GamePerson] = []
var bits: Array[Dictionary] = []
var pool: Dictionary = {}
var bolts: Array[MeshInstance3D] = []
var things: Dictionary = {}              # barrels and boxes by place
var core: Node3D
var flame: Node3D
var laser: MeshInstance3D
var mark: MeshInstance3D
var flask: MeshInstance3D
var world: Node3D
var mats: Dictionary = {}
var meshes: Dictionary = {}
var tick := 0
var shake := 0.0
var red := 0.0
var shown_hp := 100.0
var over_for := 0
var left := {"id": -1, "from": Vector2.ZERO, "at": Vector2.ZERO}
var right := {"id": -1, "from": Vector2.ZERO, "at": Vector2.ZERO}
var sneaking := false
var mouse := false
var held := false
var sounds: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var said := ["", 0]


func _ready() -> void:
	meshes = {"ball": SphereMesh.new(), "box": BoxMesh.new(), "ring": TorusMesh.new(), "quad": QuadMesh.new()}
	meshes.ball.radial_segments = 10
	meshes.ball.rings = 5
	meshes.ring.inner_radius = 0.93
	meshes.ring.outer_radius = 1.0
	meshes.ring.rings = 40
	meshes.ring.ring_segments = 4
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-47, 38, 0)
	sun.light_color = Color("ffe2bd")
	sun.light_energy = 0.98
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 42.0
	sun.shadow_blur = 1.4
	add_child(sun)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("5a2c2c")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("9a90c0")
	e.environment.ambient_light_energy = 0.22
	e.environment.glow_enabled = true
	e.environment.glow_intensity = 0.55
	e.environment.glow_bloom = 0.0
	e.environment.glow_hdr_threshold = 0.95
	add_child(e)
	cam.fov = GameData.CAMERA.wide
	add_child(cam)
	var c := CanvasLayer.new()
	add_child(c)
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	get_window().size_changed.connect(_turned)
	_turned()
	c.add_child(hud)
	for n: String in ["shot", "foe", "boom", "hit", "load", "flash", "med", "core", "win", "lost", "huh", "sure", "step", "strike"]:
		if ResourceLoader.exists("res://sound/%s.wav" % n):
			sounds[n] = load("res://sound/%s.wav" % n)
	for i in 10:
		players.append(AudioStreamPlayer.new())
		add_child(players[-1])
	start(1)
	mode = "title"


## A new game. skip: seconds that the bot plays before the picture begins (films).
func start(seed_: int, skip := 0) -> void:
	mode = "play"
	if world != null:
		world.queue_free()
	world = Node3D.new()
	add_child(world)
	r = GameRules.new(seed_)
	crew.clear()
	cones.clear()
	fallen.clear()
	bits.clear()
	bolts.clear()
	things.clear()
	pool.clear()
	over_for = 0
	red = 0.0
	sneaking = false
	shown_hp = 100.0
	said = [GameData.WORDS.goal, tick]
	_land()
	ranger = GamePerson.make("ranger", clay)
	world.add_child(ranger)
	laser = _flat(Color(0.4, 1.0, 0.92, 0.5))
	mark = _own("ring", _lit(COLD, 0.9), Vector3(0.22, 0.22, 0.22))
	flask = _own("ball", _lit(COLD, 1.0), Vector3(0.24, 0.24, 0.24))
	for i in skip * 60 if bot != null else 0:
		bot.play(r)
		r.step()
	look = Vector3(r.at.x, 0, r.at.y)
	if r.core:
		core.visible = false
		say(GameData.WORDS.back)


# --- the land

func clay_mat() -> ShaderMaterial:
	if not mats.has("clay"):
		mats.clay = ShaderMaterial.new()
		mats.clay.shader = clay
		mats.clay.set_shader_parameter("edge_strong", 0.35)
	return mats.clay


func thing(what: String, at: Vector2, turn := 0.0, big := 1.0) -> Node3D:
	var n: Node3D = (load("res://art/%s.glb" % what) as PackedScene).instantiate()
	for c: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		c.material_override = clay_mat()
	n.position = Vector3(at.x, 0, at.y)
	n.rotation.y = turn
	n.scale = Vector3.ONE * big
	world.add_child(n)
	return n


func _mesh(what: String) -> Mesh:
	var n: Node3D = (load("res://art/%s.glb" % what) as PackedScene).instantiate()
	var m: Mesh = (n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	n.free()
	return m


func _dice(x: int, y: int, salt: int) -> float:
	return float(absi(hash(Vector3i(x, y, salt))) % 10007) / 10007.0


func _land() -> void:
	var w := r.MAP[0].length()
	var h := r.MAP.size()
	var img := Image.create(w * 2, h * 2, false, Image.FORMAT_RGB8)
	var path := {}
	for a: Array in [[r.START, Vector2(15, 26)], [Vector2(15, 26), Vector2(8, 20)], [Vector2(8, 20), Vector2(13, 12)], [Vector2(13, 12), Vector2(16, 8)], [Vector2(15, 26), Vector2(23, 20)], [Vector2(23, 20), Vector2(18, 13)]]:
		for c: Vector2i in r.grid.get_id_path(Vector2i(a[0].floor()), Vector2i(a[1].floor()), true):
			path[c] = true
	for y in h * 2:
		for x in w * 2:
			var c := Vector2i(x / 2, y / 2)
			img.set_pixel(x, y, Color(0.0 if r.high(c) else 0.55 if r.low(c) else 1.0, 1.0 if path.has(c) else 0.0, 0))
	img.resize(w, h, Image.INTERPOLATE_BILINEAR)
	img.resize(w * 6, h * 6, Image.INTERPOLATE_CUBIC)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(w + 30, h + 30)
	floor_.position = Vector3(w / 2.0, 0, h / 2.0)
	var fm := ShaderMaterial.new()
	fm.shader = load("res://game/ground.gdshader")
	fm.set_shader_parameter("near", ImageTexture.create_from_image(img))
	fm.set_shader_parameter("size", Vector2(w, h))
	floor_.material_override = fm
	world.add_child(floor_)
	var rocks := {}
	for y in range(-5, h + 5):
		for x in range(-6, w + 6):
			var c := Vector2i(x, y)
			if r.what(c) != "#":
				continue
			var near := 9
			for dx in range(-2, 3):
				for dy in range(-2, 3):
					if r.what(c + Vector2i(dx, dy)) != "#":
						near = mini(near, maxi(absi(dx), absi(dy)))
			var above := r.what(c + Vector2i(0, -1)) != "#" or r.what(c + Vector2i(0, -2)) != "#"      # free sand behind it: it stays low, so that nobody hides behind it by chance
			var size := 0.66 + 0.16 * _dice(x, y, 1)
			var tall := (0.45 if above else 0.95) + 0.25 * _dice(x, y, 2)
			if near > 1:
				if (x + y * 2) % 3 != 0:
					continue
				size = 1.25 + 0.4 * _dice(x, y, 1)
				tall = (0.55 if above else 1.15) + 0.5 * _dice(x, y, 2)
			var kind := "rock%d" % (1 + int(_dice(x, y, 3) * 2.99))
			var band := "%s:%d" % [kind, y / 9]
			(rocks.get_or_add(band, []) as Array).append(Transform3D(Basis(Vector3.UP, _dice(x, y, 4) * TAU).scaled(Vector3(size, tall, size)), Vector3(x + 0.5 + _dice(x, y, 5) * 0.2 - 0.1, -0.05, y + 0.5)))
	var pebbles: Array = []
	for y in h:
		for x in w:
			var c := Vector2i(x, y)
			match r.what(c):
				"o":
					var turn := (_dice(x, y, 6) - 0.5) * 0.12
					thing("crate", Vector2(x + 0.5, y + 0.5), turn + PI / 2.0 * int(_dice(x, y, 7) * 4), 1.06)
				"s":
					thing("sacks", Vector2(x + 0.5, y + 0.5), (_dice(x, y, 6) - 0.5) * 0.3 + (PI / 2.0 if r.what(c + Vector2i(0, 1)) == "s" or r.what(c + Vector2i(0, -1)) == "s" else 0.0), 1.15)
				"B":
					things[c] = thing("barrel", Vector2(x + 0.5, y + 0.5), _dice(x, y, 6) * TAU, 1.05)
				".":
					var edge := false
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						edge = edge or r.what(c + d) == "#"
					if _dice(x, y, 8) < (0.65 if edge else 0.12):
						for i in 2:
							var s := 0.25 + 0.55 * _dice(x, y, 9 + i)
							pebbles.append(Transform3D(Basis(Vector3.UP, _dice(x, y, 12 + i) * TAU).scaled(Vector3.ONE * s), Vector3(x + _dice(x, y, 14 + i), -0.02, y + _dice(x, y, 16 + i))))
	rocks["stone:0"] = pebbles
	for band: String in rocks:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mesh(band.get_slice(":", 0))
		mm.instance_count = rocks[band].size()
		for i in rocks[band].size():
			mm.set_instance_transform(i, rocks[band][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = clay_mat()
		world.add_child(mi)
	thing("house", GameData.HOUSE)
	thing("tank", GameData.TANK)
	thing("pump", r.CORE + Vector2(0, -1.1))
	core = thing("core", r.CORE + Vector2(0, 0.1), 0.0, 1.15)
	thing("ship", GameData.SHIP)
	flame = thing("fire", GameData.FIRE)
	for p: Array in GameData.PROPS:
		thing(p[0], Vector2(p[1], p[2]), p[3], 0.95)
	var lamps: Array = [[up(GameData.FIRE, 0.8), 4.5, 0.6, Color("ffb45c")], [up(r.CORE + Vector2(0, 0.4), 0.9), 4.0, 0.9, COLD]]
	for p: Array in GameData.PROPS.filter(func(q: Array) -> bool: return q[0] == "lamp").slice(0, 2):      # the first two lamps shine; more lights cost phones much
		lamps.append([up(Vector2(p[1], p[2]) + Vector2(0.55, 0).rotated(-p[3]), 1.9), 4.0, 0.45, Color("ffb45c")])
	for l: Array in lamps:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.omni_range = l[1]
		o.light_energy = l[2]
		o.light_color = l[3]
		world.add_child(o)
	for m: Vector2 in r.meds:
		things[m] = thing("med", m, 0.4, 1.35)


# --- small things that fly

func _lit(c: Color, much := 1.0) -> StandardMaterial3D:
	var key := c.to_html() + str(much)
	if not mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(c.r * much, c.g * much, c.b * much, c.a)
		if c.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mats[key] = m
	return mats[key]


func _own(mesh: String, mat: Material, size: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = meshes[mesh]
	m.material_override = mat
	m.scale = size
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(m)
	return m


func _flat(c: Color) -> MeshInstance3D:
	return _own("box", _lit(c), Vector3.ONE)


## A bit of light, dust or iron: from size a to size b in `life` frames.
func bit(mesh: String, c: Color, at: Vector3, speed: Vector3, life: int, a: float, b: float, down := 0.0, much := 1.0) -> Dictionary:
	if bits.size() > 160:
		return {}
	var free: Array = pool.get_or_add(mesh, [])
	var m: MeshInstance3D = free.pop_back() if not free.is_empty() else _own(mesh, null, Vector3.ONE)
	m.material_override = _lit(c, much)
	m.visible = true
	m.rotation = Vector3.ZERO if mesh == "ring" else Vector3(randf(), randf(), randf()) * TAU
	m.position = at
	m.scale = Vector3.ONE * a
	var d := {"m": m, "mesh": mesh, "v": speed, "t": 0, "life": life, "a": a, "b": b, "down": down}
	bits.append(d)
	return d


func up(at: Vector2, high := 1.0) -> Vector3:
	return Vector3(at.x, high, at.y)


func dust(at: Vector2, many: int, big := 0.30, way := Vector2.ZERO) -> void:
	for i in many:
		var a := randf() * TAU
		bit("ball", Color("d89a6c") if i % 2 == 0 else Color("b87850"), up(at + Vector2.from_angle(a) * 0.15, 0.12), Vector3(cos(a) * 0.02 + way.x * 0.03, 0.012 + randf() * 0.012, sin(a) * 0.02 + way.y * 0.03), 18 + randi() % 14, big * randf_range(0.5, 1.0), 0.0)


func sparks(at: Vector3, way: Vector2, c: Color, many: int) -> void:
	for i in many:
		var d := way.rotated(randf_range(-0.9, 0.9)) * randf_range(0.04, 0.13)
		bit("box", c if i % 3 else CREAM, at, Vector3(d.x, randf_range(0.02, 0.10), d.y), 12 + randi() % 10, randf_range(0.06, 0.12), 0.02, 0.007, 1.3)


func play(what: String, loud := 0.0, high := 1.0) -> void:
	if not sounds.has(what):
		return
	for p in players:
		if not p.playing:
			p.stream = sounds[what]
			p.volume_db = loud
			p.pitch_scale = high * randf_range(0.95, 1.06)
			p.play()
			return


func say(what: String) -> void:
	said = [what, tick]


func _tell() -> void:
	for e in r.told:
		var at: Vector2 = e.at
		match e.what:
			"shot":
				ranger.kick = 1.0
				var m := up(at, 1.12)
				bit("ball", Color("e8fffc"), m, Vector3.ZERO, 3, 0.42, 0.10, 0.0, 1.6)
				bit("ball", COLD, m, Vector3.ZERO, 5, 0.62, 0.05, 0.0, 1.2)
				sparks(m, e.way, COLD, 4)
				bit("box", Color("f0b848"), up(r.at, 1.1), Vector3(-e.way.y * 0.05, 0.07, e.way.x * 0.05), 30, 0.09, 0.07, 0.007)
				play("shot", -4.0)
			"foe_shot":
				var m := up(at, 1.05)
				bit("ball", Color("fff0c0"), m, Vector3.ZERO, 3, 0.40 if not e.big else 0.7, 0.1, 0.0, 1.6)
				bit("ball", HOT, m, Vector3.ZERO, 6, 0.55 if not e.big else 1.1, 0.05, 0.0, 1.2)
				if e.big:
					dust(at, 6, 0.5, e.way)
				for id: int in crew:
					if crew[id].position.distance_to(up(at, 0)) < 1.3:
						crew[id].kick = 1.0
				play("foe", -8.0, 0.7 if e.big else 1.0)
			"wall":
				sparks(up(at, 1.0), -e.way.normalized(), Color("ffd070"), 5)
				bit("ball", Color("d89a6c"), up(at, 1.0), Vector3(0, 0.01, 0), 14, 0.30, 0.0)
			"hit":
				var id: int = e.foe.id
				if crew.has(id):
					var p: GamePerson = crew[id]
					p.white = 1.0
					p.pop = 1.0
					var l: Vector2 = (e.way as Vector2).rotated(p.rotation.y)
					p.lean = Vector2(l.x, l.y) * 0.35
				sparks(up(at, 1.1), e.way, Color("ffe08c") if e.foe.kind == "boiler" else Color("ff7a50"), 7)
				bit("ball", CREAM, up(at, 1.1) - Vector3(e.way.x, 0, e.way.y) * 0.3, Vector3.ZERO, 4, 0.5, 0.15, 0.0, 1.5)
				play("hit", -6.0)
			"dead":
				if crew.has(e.foe.id):
					var p: GamePerson = crew[e.foe.id]
					p.die(e.way)
					fallen.append(p)
					crew.erase(e.foe.id)
					dust(at, 10, 0.45, e.way)
					if e.foe.kind == "boiler":
						_boom(at, 0.7)
				if cones.has(e.foe.id):
					cones[e.foe.id][0].queue_free()
					cones.erase(e.foe.id)
			"strike":
				ranger.blow = 1.0
				play("strike", -2.0)
			"boom":
				_boom(at, 1.0)
				var c := Vector2i(at.floor())
				if things.has(c):
					things[c].queue_free()
					things.erase(c)
			"flash":
				bit("ball", Color("f0ffff"), up(at, 0.5), Vector3.ZERO, 4, 0.8, 1.7)
				bit("ball", Color(0.55, 1.0, 0.95, 0.30), up(at, 0.3), Vector3.ZERO, 12, 1.5, r.HERO.bright * 1.8)
				bit("ring", COLD, up(at, 0.1), Vector3.ZERO, 22, 0.6, r.HERO.bright, 0.0, 1.3)
				for i in 12:
					sparks(up(at, 0.5), Vector2.from_angle(i / 12.0 * TAU), COLD, 1)
				play("flash", -3.0)
			"noise":
				if e.far > 5.0:
					bit("ring", Color(1, 0.9, 0.7, 0.22), up(at, 0.08), Vector3.ZERO, 20, 1.0, e.far)
			"step":
				dust(at, 2, 0.24)
				play("step", -20.0)
			"hurt":
				red = 1.0
				ranger.white = 1.0
				ranger.pop = 1.0
				var d: Vector2 = (at - e.from).normalized()
				ranger.lean = d.rotated(ranger.rotation.y) * 0.3
				sparks(up(at, 1.1), d, Color("ff5a3c"), 6)
				play("hit", -2.0, 0.7)
			"down":
				ranger.die(-r.aim)
				play("lost", -4.0)
			"huh":
				play("huh", -10.0)
			"sure":
				play("sure", -8.0)
			"wind":
				pass
			"shock":
				for id: int in crew:
					if crew[id].position.distance_to(up(at, 0)) < 1.2:
						crew[id].blow = 1.0
				bit("ball", Color("58d0ff"), up(at, 0.8), Vector3.ZERO, 6, 0.7, 0.1, 0.0, 1.5)
				sparks(up(at, 0.8), Vector2.from_angle(randf() * TAU), Color("58d0ff"), 6)
				play("strike", -6.0, 1.4)
			"reload":
				play("load", -8.0)
			"loaded":
				play("load", -6.0, 1.3)
			"med":
				if things.has(at):
					things[at].queue_free()
					things.erase(at)
				for i in 8:
					bit("ball", Color("8cf0a0"), up(at + Vector2(randf() - 0.5, randf() - 0.5), 0.4), Vector3(0, 0.03, 0), 30, 0.14, 0.0)
				play("med", -4.0)
			"core":
				core.visible = false
				bit("ring", COLD, up(at, 0.2), Vector3.ZERO, 30, 0.3, 4.0, 0.0, 1.4)
				say(GameData.WORDS.back)
				play("core", -3.0)
			"won":
				play("win", -3.0)


func _boom(at: Vector2, big: float) -> void:
	bit("ball", Color("ffe9a0"), up(at, 0.7), Vector3.ZERO, 4, 1.0 * big, 2.3 * big)
	for i in 11:
		var a := Vector2.from_angle(randf() * TAU) * randf_range(0.02, 0.09) * big
		bit("ball", [HOT, Color("ffc850"), Color("e05028")][i % 3], up(at, 0.6), Vector3(a.x, randf_range(0.01, 0.06), a.y), 18 + randi() % 12, 1.5 * big * randf_range(0.6, 1.0), 0.1, 0.0, 1.3)
	for i in 9:
		var a := Vector2.from_angle(randf() * TAU) * randf_range(0.02, 0.06) * big
		bit("ball", Color("5a4048"), up(at, 0.9), Vector3(a.x, randf_range(0.025, 0.05), a.y), 40 + randi() % 24, 1.2 * big * randf_range(0.6, 1.0), 0.0)
	for i in 8:
		sparks(up(at, 0.6), Vector2.from_angle(i / 8.0 * TAU) * 1.6, HOT, 1)
	bit("ring", Color("ffe0a0"), up(at, 0.1), Vector3.ZERO, 16, 0.5, 3.4 * big, 0.0, 1.2)
	for i in 7:                                                          # soot: a torn patch, not a disc
		var a := Vector2.from_angle(i * 0.9 + randf()) * randf_range(0.0, 0.75) * big
		var burnt := _own("ball", _lit(Color(0.20, 0.09, 0.10, 0.20)), Vector3(randf_range(0.7, 1.8), 0.02, randf_range(0.7, 1.6)) * big)
		burnt.position = up(at + a, 0.012 + i * 0.002)
	shake = maxf(shake, 0.22 * big)
	play("boom", 0.0)


# --- hands

## A phone held upright: everything drawn over the game is larger, or no thumb finds it.
func _turned() -> void:
	var window := get_window()
	var wants := Vector2i(540, 960) if window.size.y > window.size.x else Vector2i(960, 540)
	if window.content_scale_size != wants:
		window.content_scale_size = wants


func _buttons() -> Dictionary:
	var s := hud.size
	return {"sneak": [s + Vector2(-52, -196), 27.0], "flask": [s + Vector2(-190, -44), 27.0], "load": [s + Vector2(-214, -104), 22.0], "pause": [Vector2(s.x - 122, 27), 14.0]}


func _press(what: String) -> void:
	match what:
		"sneak":
			sneaking = not sneaking
		"flask":
			r.throw_(r.at + r.aim * 5.0)
		"load":
			r.load_()
		"pause":
			mode = "pause" if mode == "play" and r.over == "" else mode


## Whatever says "go on": a tap, a click, Enter. True when that was all it said.
func _go_on() -> bool:
	if mode == "play" and r.over == "":
		return false
	if mode == "pause":
		mode = "play"
	elif mode == "title" or over_for > 70:
		start(randi() % 999)
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:                          # Back on Android: first a pause, then out
		if mode == "play" and r.over == "":
			_press("pause")
		else:
			get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and not no_stop and r != null:
		_press("pause")


func _input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION:                       # a mouse that is really a finger
		return
	if e is InputEventScreenTouch:
		mouse = false
		if e.pressed:
			if _go_on():
				return
			for n: String in _buttons():
				if e.position.distance_to(_buttons()[n][0]) < _buttons()[n][1] + 6.0:
					_press(n)
					return
			var s := left if e.position.x < hud.size.x * 0.45 else right
			if s.id < 0:
				s.id = e.index
				s.from = e.position
				s.at = e.position
		else:
			for s in [left, right]:
				if s.id == e.index:
					s.id = -1
	elif e is InputEventScreenDrag:
		for s in [left, right]:
			if s.id == e.index:
				s.at = e.position
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		mouse = true
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _go_on():
			held = true                                                  # this click began the game, it is no shot
		elif e is InputEventMouseButton and not e.pressed:
			held = false
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index in [JOY_BUTTON_A, JOY_BUTTON_START] and _go_on():
			return
		_press({JOY_BUTTON_LEFT_SHOULDER: "sneak", JOY_BUTTON_RIGHT_SHOULDER: "flask", JOY_BUTTON_X: "load", JOY_BUTTON_START: "pause"}.get(e.button_index, ""))
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_SHIFT, KEY_C:
				_press("sneak")
			KEY_G, KEY_SPACE:
				if mouse:
					r.throw_(_under_mouse())
				else:
					_press("flask")
			KEY_R:
				_press("load")
			KEY_ENTER:
				_go_on()
			KEY_ESCAPE, KEY_P:
				if mode != "pause":
					_press("pause")
				else:
					_go_on()


func _under_mouse() -> Vector2:
	var m := get_viewport().get_mouse_position()
	var from := cam.project_ray_origin(m)
	var dir := cam.project_ray_normal(m)
	var p := from - dir * ((from.y - 0.9) / dir.y)
	return Vector2(p.x, p.z)


func _hands() -> void:
	if bot != null:
		bot.play(r)
		sneaking = r.sneak
		return
	var way := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	way = way if way != Vector2.ZERO else Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	way = stick if stick.length() > 0.25 else way
	var points := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if left.id >= 0:
		way = ((left.at - left.from) / 46.0).limit_length(1.0)
		way = way if way.length() > 0.2 else Vector2.ZERO
	r.way = way
	r.sneak = sneaking
	r.fire = false
	if right.id >= 0:
		var a: Vector2 = (right.at - right.from) / 46.0
		if a.length() > 0.25:
			r.aim = _helped(a.normalized())
			r.fire = a.length() > 0.75
	elif points.length() > 0.35:
		r.aim = _helped(points.normalized())
		r.fire = Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.4
	elif mouse and left.id < 0:
		r.aim = (_under_mouse() - r.at).normalized()
		r.fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not held
	elif way != Vector2.ZERO:
		r.aim = r.aim.slerp(way.normalized(), 0.2).normalized() if absf(r.aim.angle_to(way)) < 3.0 else way.normalized()


## A thumb is not a mouse: within AIM_HELP degrees the aim leans to the outlaw.
func _helped(a: Vector2) -> Vector2:
	var best := deg_to_rad(GameData.AIM_HELP)
	var out := a
	for f in r.foes:
		var to: Vector2 = f.at - r.at
		if to.length() < r.HERO.far and absf(a.angle_to(to)) < best and r.line(r.at, f.at).free:
			best = absf(a.angle_to(to))
			out = to.normalized()
	return out


# --- each step

func _physics_process(_d: float) -> void:
	if mode == "pause":
		hud.queue_redraw()
		return
	tick += 1
	if mode == "title":
		pass
	elif r.over == "":
		_hands()
		r.step()
		_tell()
	else:
		over_for += 1
	ranger.show_(r.at, r.aim, r.went if r.over == "" else Vector2.ZERO, r.sneak, false)
	for f in r.foes:
		if not crew.has(f.id):
			var p := GamePerson.make(f.kind, clay)
			world.add_child(p)
			crew[f.id] = p
			p.rotation.y = atan2(-f.face.x, -f.face.y)
		var p: GamePerson = crew[f.id]
		p.ready_ = move_toward(p.ready_, 1.0 if f.act == "wind" else 0.0, 0.10 if f.act == "wind" else 0.3)
		p.show_(f.at, f.face, f.went, false, f.stun > 0.0)
	for p in fallen.duplicate():
		p.show_(Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, false, false)
		if p.fall > 4.5:
			p.queue_free()
			fallen.erase(p)
	_cones()
	_flies()
	flame.scale = Vector3(1.0 + sin(tick * 0.4) * 0.03, 1.0 + sin(tick * 0.31) * 0.08, 1.0)
	core.rotation.y = tick * 0.02
	core.position.y = 0.25 + sin(tick * 0.05) * 0.06
	if tick % 26 == 0:                                                   # sand in the wind
		bit("ball", Color(0.95, 0.75, 0.55, 0.30), look + Vector3(randf_range(-11, 7), randf_range(0.2, 1.4), randf_range(-7, 7)), Vector3(0.045, 0.002, 0.008), 130, 0.05, 0.03)
	var ahead := r.aim * (GameData.CAMERA.ahead if r.over == "" else 0.0)
	look = look.lerp(Vector3(r.at.x + ahead.x, 0, r.at.y + ahead.y - 0.6), 0.06)
	look.x = clampf(look.x, GameData.CAMERA.left, GameData.CAMERA.right)
	look.z = clampf(look.z, GameData.CAMERA.top, GameData.CAMERA.bottom)
	shake *= 0.86
	cam.look_at_from_position(look + Vector3(0, GameData.CAMERA.high, GameData.CAMERA.back), look)
	cam.position += Vector3(sin(tick * 2.3), cos(tick * 2.9), 0) * shake
	red = maxf(red - 0.04, 0.0)
	shown_hp = move_toward(shown_hp, r.hp, 0.6)
	hud.queue_redraw()


func _cones() -> void:
	var n := 0
	for f in r.foes:
		n += 1
		if (n + tick) % 4 != 0 and cones.has(f.id):
			continue
		if f.at.distance_to(r.at) > 17.0 or f.stun > 0.0 or f.mind == "sure":
			if cones.has(f.id):
				cones[f.id][0].visible = false
			continue
		if not cones.has(f.id):
			var m := MeshInstance3D.new()
			m.mesh = ImmediateMesh.new()
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.vertex_color_use_as_albedo = true
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.material_override = mat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			world.add_child(m)
			cones[f.id] = [m]
		var node: MeshInstance3D = cones[f.id][0]
		node.visible = true
		var k: Dictionary = r.KINDS[f.kind]
		var c: Color = CONES[f.mind]
		var far: float = k.sees
		var mesh: ImmediateMesh = node.mesh
		mesh.clear_surfaces()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var last := Vector3.ZERO
		var old := Color.WHITE
		var mid := up(f.at, 0.06)
		for i in 13:
			var a := deg_to_rad(k.cone * (i / 12.0 - 0.5))
			var end: Vector2 = r.line(f.at, f.at + f.face.rotated(a) * far).at
			var p := up(end, 0.06)
			var edge := Color(c.r, c.g, c.b, c.a * (1.0 - 0.72 * f.at.distance_to(end) / far))
			if i > 0:
				var rim := Color(c.r, c.g, c.b, minf(c.a * 2.4, 0.9))              # a clear line where his sight ends
				var in_a := last.move_toward(mid, 0.07)
				var in_b := p.move_toward(mid, 0.07)
				mesh.surface_set_color(rim)
				for v: Vector3 in [last, p, in_a, in_a, p, in_b]:
					mesh.surface_add_vertex(v + Vector3(0, 0.01, 0))
				mesh.surface_set_color(c)
				mesh.surface_add_vertex(mid)
				mesh.surface_set_color(old)
				mesh.surface_add_vertex(last)
				mesh.surface_set_color(edge)
				mesh.surface_add_vertex(p)
			last = p
			old = edge
		mesh.surface_end()


func _flies() -> void:
	for b in bits:
		b.t += 1
		b.v.y -= b.down
		var m: MeshInstance3D = b.m
		m.position += b.v
		if m.position.y < 0.05 and b.down > 0.0:
			m.position.y = 0.05
			b.v = Vector3(b.v.x * 0.5, absf(b.v.y) * 0.4, b.v.z * 0.5)
		var u: float = float(b.t) / b.life
		var s: float = lerpf(b.a, b.b, 1.0 - (1.0 - u) * (1.0 - u) if b.b > b.a else u * u)
		m.scale = Vector3(s, 0.05 if b.mesh == "ring" else s, s) if s > 0.001 else Vector3.ONE * 0.001
		if b.t >= b.life:
			m.visible = false
			pool[b.mesh].append(m)
	bits = bits.filter(func(b: Dictionary) -> bool: return b.t < b.life)
	while bolts.size() < r.bolts.size():
		bolts.append(_own("box", null, Vector3.ONE))
	for i in bolts.size():
		bolts[i].visible = i < r.bolts.size()
		if i < r.bolts.size():
			var b := r.bolts[i]
			bolts[i].material_override = _lit(Color("c8fffa") if b.mine else Color("ff9c50"), 1.5)
			bolts[i].position = up(b.at, 1.05)
			bolts[i].rotation = Vector3(0, atan2(-b.way.x, -b.way.y), 0)
			bolts[i].scale = Vector3(0.09, 0.09, 0.85) if b.mine else Vector3(0.15, 0.15, 0.42)
	flask.visible = not r.flying.is_empty()
	if flask.visible:
		var t := r.flying[0]
		flask.position = up(t.from.lerp(t.to, t.u), 1.2 * (1.0 - t.u) + sin(t.u * PI) * 1.8 + 0.1)
	var end: Dictionary = r.line(r.at, r.at + r.aim * r.HERO.far, not r.sneak)
	var far := r.at.distance_to(end.at)
	mark.visible = false
	for f in r.foes:
		var to: Vector2 = f.at - r.at
		var along := to.dot(r.aim)
		if along > 0.0 and along < far and absf(to.cross(r.aim)) < r.KINDS[f.kind].wide + 0.1:
			far = along
			mark.visible = true
			mark.position = up(f.at, 0.08)
			mark.scale = Vector3(1, 0.3, 1) * (r.KINDS[f.kind].wide + 0.35 + sin(tick * 0.2) * 0.05)
	laser.visible = r.over == "" and r.reload <= 0.0
	laser.position = up(r.at + r.aim * (far + 0.9) / 2.0, 1.05)
	laser.rotation.y = atan2(-r.aim.x, -r.aim.y)
	laser.scale = Vector3(0.025, 0.01, maxf(far - 0.9, 0.05))


# --- what one reads

func text(at: Vector2, what: String, size: int, c: Color, how := HORIZONTAL_ALIGNMENT_LEFT, wide := 400.0) -> void:
	while size > 8 and font.get_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > wide:
		size -= 1                              # a long name gets smaller letters
	var p := at - Vector2(wide / 2.0 if how == HORIZONTAL_ALIGNMENT_CENTER else wide if how == HORIZONTAL_ALIGNMENT_RIGHT else 0.0, 0)
	hud.draw_string_outline(font, p, what, how, wide, size, maxi(size / 3, 5), Color(0.10, 0.05, 0.09, c.a))
	hud.draw_string(font, p, what, how, wide, size, c)


func plate(q: Rect2, c := Color(0.13, 0.08, 0.13, 0.82), rim := Color("c98a4a")) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = rim
	s.set_border_width_all(2)
	s.set_corner_radius_all(9)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 4
	hud.draw_style_box(s, q)


func star(at: Vector2, big: float, c: Color) -> void:
	var p := PackedVector2Array()
	for i in 10:
		p.append(at + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * big * (1.0 if i % 2 == 0 else 0.45))
	hud.draw_colored_polygon(p, c)


func _draw_hud() -> void:
	var s := hud.size
	if red > 0.0:
		for i in 5:
			hud.draw_rect(Rect2(i * 9, i * 9, s.x - i * 18, s.y - i * 18), Color(1, 0.15, 0.1, red * 0.32 * (1.0 - i / 5.0)), false, 10.0)
	for f in r.foes:                                                     # ? and ! over their heads
		if f.at.distance_to(r.at) > 16.0:
			continue
		var p := cam.unproject_position(up(f.at, 2.5 if f.kind != "nipper" else 1.7))
		if f.stun > 0.0:
			for i in 3:
				star(p + Vector2(cos(tick * 0.12 + i * TAU / 3.0) * 15, sin(tick * 0.12 + i * TAU / 3.0) * 5 + 6), 6, Color("ffe08c"))
		elif f.act == "wind":
			var u: float = 1.0 - f.t / r.KINDS[f.kind].wind
			hud.draw_arc(p, 11.0, -PI / 2.0, -PI / 2.0 + TAU * u, 20, Color("ff4030"), 4.0)
			text(p + Vector2(0, 7), "!", 20, Color("ff6048"), HORIZONTAL_ALIGNMENT_CENTER)
		elif f.mind == "sure" and f.lost < 1.0:
			text(p + Vector2(0, 7), "!", 20, Color("ff6048"), HORIZONTAL_ALIGNMENT_CENTER)
		elif f.mind != "sure" and (f.sure > 0.05 or f.mind == "looks"):
			hud.draw_arc(p, 11.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(f.sure, 0.0, 1.0), 20, Color("ffc83c"), 4.0)
			text(p + Vector2(0, 7), "?", 19, Color("ffd860"), HORIZONTAL_ALIGNMENT_CENTER)
		var k: Dictionary = r.KINDS[f.kind]
		if f.hp < k.hp:
			hud.draw_rect(Rect2(p + Vector2(-17, 14), Vector2(34, 5)), Color(0.1, 0.05, 0.09, 0.9))
			hud.draw_rect(Rect2(p + Vector2(-16, 15), Vector2(32.0 * maxf(f.hp, 0) / k.hp, 3)), Color("ff7a50"))
	plate(Rect2(66, 16, 190, 24))                                        # he himself
	hud.draw_rect(Rect2(74, 22, 176.0 * maxf(shown_hp, 0) / 100.0, 12), Color("fff0d0"))
	hud.draw_rect(Rect2(74, 22, 176.0 * maxf(r.hp, 0) / 100.0, 12), Color("e0523c") if r.hp < 35 else Color("3cb8a0"))
	hud.draw_rect(Rect2(74, 22, 176.0 * maxf(r.hp, 0) / 100.0, 4), Color(1, 1, 1, 0.28))
	for i in r.HERO.shots:
		var q := Rect2(78 + i * 13, 46, 9, 16)
		var full: bool = i < r.shots if r.reload <= 0.0 else i < int((1.0 - r.reload / r.HERO.reload) * r.HERO.shots)
		hud.draw_rect(q.grow(2), Color(0.10, 0.05, 0.09, 0.85))
		hud.draw_rect(q, COLD if full and r.reload <= 0.0 else Color("e0a040") if full else Color("4a3844"))
		if full:
			hud.draw_rect(Rect2(q.position, Vector2(3, 16)), Color(1, 1, 1, 0.4))
	for i in r.HERO.flasks:
		var p := Vector2(174 + i * 18, 54)
		hud.draw_circle(p, 8.5, Color(0.10, 0.05, 0.09, 0.85))
		hud.draw_circle(p, 6.0, Color("8cf8ff") if i < r.flasks else Color("4a3844"))
	hud.draw_circle(Vector2(42, 42), 33, Color(0.10, 0.05, 0.09))
	hud.draw_circle(Vector2(42, 42), 31, Color("c98a4a"))
	hud.draw_circle(Vector2(42, 42), 28, Color("2c5a64") if not r.sneak else Color("4a3a6c"))
	if face != null:
		hud.draw_texture_rect(face, Rect2(6, 2, 72, 72), false)
	var goal := r.CORE if not r.core else r.HOME                          # where to
	var g := cam.unproject_position(up(goal, 1.8))
	var in_ := Rect2(Vector2(70, 90), s - Vector2(140, 160))
	if r.over == "":
		if in_.has_point(g) and not cam.is_position_behind(up(goal)):
			var y := sin(tick * 0.12) * 4.0
			hud.draw_colored_polygon(PackedVector2Array([g + Vector2(-13, -26 + y), g + Vector2(13, -26 + y), g + Vector2(0, -8 + y)]), Color(0.1, 0.05, 0.09))
			hud.draw_colored_polygon(PackedVector2Array([g + Vector2(-9, -24 + y), g + Vector2(9, -24 + y), g + Vector2(0, -12 + y)]), Color("ffd060"))
		else:
			var mid := s / 2.0
			var to := (g - mid).normalized()
			var p := mid + to * minf(absf((s.x / 2.0 - 60) / maxf(absf(to.x), 0.001)), absf((s.y / 2.0 - 78) / maxf(absf(to.y), 0.001)))
			hud.draw_circle(p, 17, Color(0.1, 0.05, 0.09, 0.85))
			hud.draw_colored_polygon(PackedVector2Array([p + to * 12, p + to.orthogonal() * 8 - to * 7, p - to.orthogonal() * 8 - to * 7]), Color("ffd060"))
	plate(Rect2(s.x - 100, 14, 84, 26))
	text(Vector2(s.x - 58, 33), "%d:%02d" % [int(r.time) / 60, int(r.time) % 60], 17, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 84)
	var age: int = tick - said[1]
	if age < 260 and mode == "play":
		var a := clampf(minf(age / 14.0, (260 - age) / 24.0), 0.0, 1.0)
		plate(Rect2(s.x / 2 - 190, 16, 380, 30), Color(0.13, 0.08, 0.13, 0.82 * a), Color(0.79, 0.54, 0.29, a))
		text(Vector2(s.x / 2, 37), said[0], 16, Color(1, 0.94, 0.82, a), HORIZONTAL_ALIGNMENT_CENTER, 380)
	if mode != "play":
		_draw_card(s)
	elif r.over == "":
		_draw_hands(s)
	else:
		_draw_end(s)


## The title and the pause: the same card, with what the hands do.
func _draw_card(s: Vector2) -> void:
	hud.draw_rect(Rect2(Vector2.ZERO, s), Color(0.08, 0.03, 0.07, 0.35))
	var q := Rect2(s / 2.0 - Vector2(235, 122), Vector2(470, 244))
	plate(q, Color(0.15, 0.09, 0.15, 0.93))
	var mid := q.position + Vector2(235, 0)
	var w := GameData.WORDS
	text(mid + Vector2(0, 50), w.pause if mode == "pause" else str(ProjectSettings.get_setting("application/config/name")), 34, Color("ffd166"), HORIZONTAL_ALIGNMENT_CENTER, 440)
	var how: Array = w.thumbs if DisplayServer.is_touchscreen_available() and not mouse else w.keys
	for i in how.size():
		text(mid + Vector2(0, 88 + i * 27), how[i], 16, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 440)
	text(mid + Vector2(0, 218), w.go_on if mode == "pause" else w.begin, 18, Color(0.55, 0.95, 0.9, 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.004)), HORIZONTAL_ALIGNMENT_CENTER, 440)


func _draw_hands(s: Vector2) -> void:
	var pause: Array = _buttons().pause
	hud.draw_circle(pause[0], pause[1], Color(0.13, 0.08, 0.13, 0.7))
	for x: float in [-6.0, 2.0]:
		hud.draw_rect(Rect2(pause[0] + Vector2(x, -6), Vector2(4, 12)), CREAM)
	if mouse and bot == null:                                            # who has a mouse needs no sticks
		return
	for one: Array in [[left, Vector2(104, s.y - 96), Color("fff0d0")], [right, Vector2(s.x - 104, s.y - 96), COLD]]:
		var k: Dictionary = one[0]
		var on: bool = k.id >= 0
		var mid: Vector2 = k.from if on else one[1]
		var c: Color = one[2]
		hud.draw_circle(mid, 48, Color(0.1, 0.05, 0.09, 0.22))
		hud.draw_arc(mid, 48, 0, TAU, 44, Color(c.r, c.g, c.b, 0.55 if on else 0.28), 2.5)
		var tip: Vector2 = mid + ((k.at - k.from).limit_length(46.0) if on else Vector2.ZERO)
		if bot != null:
			tip = mid + (r.way if one[0] == left else r.aim * (0.95 if r.fire else 0.5)) * 40.0
		hud.draw_circle(tip, 21, Color(c.r, c.g, c.b, 0.65 if on or bot != null else 0.35))
	for n: String in ["sneak", "flask", "load"]:
		var b: Array = _buttons()[n]
		var hot: bool = n == "sneak" and r.sneak
		hud.draw_circle(b[0], b[1], Color("c98a4a") if hot else Color(0.13, 0.08, 0.13, 0.7))
		hud.draw_arc(b[0], b[1], 0, TAU, 36, Color("c98a4a"), 2.0)
		text(b[0] + Vector2(0, 4), GameData.WORDS[n], 12, CREAM, HORIZONTAL_ALIGNMENT_CENTER, 60)


func _draw_end(s: Vector2) -> void:
	var u := clampf((over_for - 40) / 24.0, 0.0, 1.0)
	if u <= 0.0:
		return
	var q := Rect2(s / 2.0 - Vector2(190, 120), Vector2(380, 236))
	hud.draw_rect(Rect2(Vector2.ZERO, s), Color(0.08, 0.03, 0.07, 0.5 * u))
	plate(q, Color(0.15, 0.09, 0.15, 0.95 * u), Color(0.79, 0.54, 0.29, u))
	var mid := q.position + Vector2(190, 0)
	text(mid + Vector2(0, 42), GameData.WORDS[r.over], 26, Color(1, 0.82, 0.4, u), HORIZONTAL_ALIGNMENT_CENTER, 380)
	var names: Array = GameData.WORDS.stars
	for i in 3:
		var on: bool = r.stars()[i] and over_for > 70 + i * 22
		var pop := clampf((over_for - 70 - i * 22) / 8.0, 0.0, 1.0)
		star(q.position + Vector2(62, 84 + i * 34), 15.0 * (1.0 + 0.5 * sin(pop * PI)), Color("ffd060") if on else Color("4a3844"))
		text(q.position + Vector2(92, 91 + i * 34), names[i], 17, Color(1, 0.94, 0.82, u) if on else Color(0.65, 0.55, 0.6, u))
	text(mid + Vector2(0, 216), GameData.WORDS.again, 15, Color(0.55, 0.95, 0.9, u), HORIZONTAL_ALIGNMENT_CENTER, 380)
