class_name GameHouse
extends StaticBody3D
## A house of the town, built from its line in game/town.json: base, plaster, beams, windows that shine at night, a roof in its colour, a door to its street.
## Everything is a box or a slope, so another kind of house is a few lines here.
## "plan": "res://homes/mill.txt" in its line makes it a house one walks into (kit/home): the plan stands with its front door where the door is.

const FREE: float = 0.28                 # metres of air to the rim of its squares
const STOREY: float = 2.7
const EAVES: float = 0.42

static var _paints: Dictionary = {}      # colour -> material, one for all houses

var about: Dictionary
var place: GameTown
var season: Dictionary
var inside: HomHouse = null              # when one can go in
var _tools: Dictionary = {}
var _fine: Dictionary = {}               # beams, windows, the door: too thin for a shadow of their own


func _init(h: Dictionary, p: GameTown, s: Dictionary) -> void:
	about = h
	place = p
	season = s


## c: a Color, or a word for what shines: "pane", "lamp", "fire".
static func paint(c: Variant) -> ShaderMaterial:
	if not _paints.has(c):
		var m := ShaderMaterial.new()
		m.shader = preload("res://game/house.gdshader")
		if c is String:
			m.set_shader_parameter("shines", 1.0)
			m.set_shader_parameter("pane", {"pane": Color("#7fa3bd"), "lamp": GameData.COLOURS.light, "fire": Color("#ff9a3c")}[c])
			_paints[c] = m
			return m
		m.set_shader_parameter("base", GameToon._plain(c))
		m.set_shader_parameter("shade", GameToon._plain(GameToon.darker(c) if c != GameData.SNOW else GameData.SNOW_SHADE))
		var line := ShaderMaterial.new()
		line.shader = preload("res://game/house_line.gdshader")
		m.next_pass = line
		_paints[c] = m
	return _paints[c]


## The hole in front of the hero follows him. metres: how wide; 0 none.
static func look_through(hero: Vector3, metres: float) -> void:
	for paint_: ShaderMaterial in _paints.values():
		for m: ShaderMaterial in [paint_, paint_.next_pass] if paint_.next_pass != null else [paint_]:
			m.set_shader_parameter("hero", hero)
			m.set_shader_parameter("open", metres)


static func glow(lamps: float) -> void:
	paint("pane").set_shader_parameter("pane", Color("#7fa3bd").lerp(GameData.COLOURS.light, clampf(lamps * 1.2, 0.0, 1.0)))


func _ready() -> void:
	if about.has("plan"):
		return _walked_into()
	var side: bool = about.face != "s"
	var broad: float = (about.d if side else about.w) * GameTown.T - FREE * 2.0
	var deep: float = (about.w if side else about.d) * GameTown.T - FREE * 2.0
	var high: float = STOREY * about.get("high", 1)
	var level := place.level(Vector2i(int(about.x), int(about.z))) * GameTown.STEP
	position = Vector3((about.x + about.w * 0.5) * GameTown.T, level, (about.z + about.d * 0.5) * GameTown.T)
	rotation.y = {"s": 0.0, "e": PI * 0.5, "w": -PI * 0.5}[about.face]
	var many := int(about.d if side else about.w)
	var door := (int(many / 2.0) + 0.5 - many * 0.5) * GameTown.T * (-1.0 if about.face == "e" else 1.0)
	_build(broad, deep, high, door)
	add_child(HomBrick.mesh(_tools, paint))
	if not _fine.is_empty():
		var fine := HomBrick.mesh(_fine, paint)
		fine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fine)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(broad, high + 1.5, deep)
	shape.shape = box
	shape.position.y = box.size.y * 0.5
	add_child(shape)


## Its front wall stands where that of any house here would, and its front door before the street.
func _walked_into() -> void:
	var plan := HomPlan.read(FileAccess.get_file_as_string(about.plan))
	var home := HomHouse.new(plan)
	home.paint = paint
	home.white = season.white > 0.0
	var out := Vector3(GameTown.FACE[about.face].x, 0, GameTown.FACE[about.face].y)
	var before := place.spot(GameTown.door(about)) - out * GameTown.T * 0.5
	home.rotation.y = {"s": 0.0, "e": PI * 0.5, "w": -PI * 0.5}[about.face]
	home.position = before - out * (FREE + (plan.size.y - 1) * plan.cell * 0.5) - Basis(Vector3.UP, home.rotation.y) * Vector3(front(plan), 0, 0)
	add_child(home)
	inside = home
	for at in home.lights:                                     # they burn when the lanterns outside do
		var lamp := OmniLight3D.new()
		lamp.light_color = GameData.COLOURS.light
		lamp.omni_range = 6.0
		lamp.position = at
		home.add_child(lamp)
		(get_parent() as GameLand).lamps.append(lamp)


## Metres from the middle of a plan to its front door: the one in the lowest wall.
static func front(plan: HomPlan) -> float:
	for p in plan.doors():
		if p.y == plan.size.y - 1:
			return plan.spot(Vector2(p)).x
	return 0.0


func _process(_delta: float) -> void:
	if inside != null:
		inside.watch = GameMain.hero


func _build(w: float, d: float, h: float, door: float) -> void:
	var c := func(colour: Color) -> Color: return GameLand.gray(colour)
	var wall: Color = c.call((season.wall as Color).lerp(GameData.ROOFS[about.roof], 0.08 + (hash(about.who) % 3) * 0.06))
	var beam: Color = c.call(GameData.COLOURS.timber)
	var roof: Color = c.call(GameData.ROOFS[about.roof])
	HomBrick.box(_tools, wall, Vector3(0, h * 0.5, 0), Vector3(w, h, d))
	var rise := minf(w, d) * 0.42 + 0.15
	var long_x := w >= d                                      # the ridge goes along the longer side
	HomBrick.gable(_tools, wall, Vector3(0, h, 0), w, d, rise, long_x)
	HomBrick.roof(_tools, roof, Vector3(0, h, 0), w, d, rise, long_x, 0.16, EAVES)
	if season.white == 0.0 and not GameData.GRAY:
		HomBrick.tiles(_fine, roof, Vector3(0, h, 0), w, d, rise, long_x, 0.16, EAVES)
	if season.white > 0.0 and not GameData.GRAY:
		HomBrick.roof(_tools, GameData.SNOW, Vector3(0, h + 0.17, 0), w, d, rise, long_x, 0.14, EAVES - 0.06)
	if GameData.GRAY:
		HomBrick.box(_fine, Color("#6d7280"), Vector3(door, 1.05, d * 0.5 + 0.03), Vector3(1.0, 2.1, 0.08))
		return
	HomBrick.box(_fine, GameData.COLOURS.stone, Vector3(0, 0.2, 0), Vector3(w + 0.14, 0.4, d + 0.14))
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			HomBrick.box(_fine, beam, Vector3(x * (w * 0.5 - 0.06), h * 0.5 + 0.2, z * (d * 0.5 - 0.06)), Vector3(0.2, h - 0.4, 0.2))
	for y in range(1, int(h / STOREY) + 1):
		var at := y * STOREY - 0.1
		HomBrick.box(_fine, beam, Vector3(0, at, 0), Vector3(w + 0.08, 0.2, d + 0.08))
	for y in int(h / STOREY):
		var n := maxi(int(w / 1.75), 1)
		for i in n:
			var x := (i + 0.5) / n * w - w * 0.5
			if y == 0 and absf(x - door) < 1.25:
				continue
			_window(Vector3(x, y * STOREY + 1.5, d * 0.5), 0.0, roof)
		for s: float in [-1.0, 1.0]:
			_window(Vector3(s * w * 0.5, y * STOREY + 1.5, 0), s * PI * 0.5, roof)
	var wood: Color = roof.darkened(0.25).lerp(GameData.COLOURS.wood, 0.35)
	HomBrick.box(_fine, beam, Vector3(door, 1.12, d * 0.5 + 0.03), Vector3(1.24, 2.24, 0.14))
	HomBrick.box(_fine, wood, Vector3(door, 1.05, d * 0.5 + 0.07), Vector3(0.98, 2.02, 0.12))
	HomBrick.box(_fine, wood.lightened(0.15), Vector3(door, 1.45, d * 0.5 + 0.12), Vector3(0.62, 0.75, 0.06))
	HomBrick.box(_fine, GameData.COLOURS.coin, Vector3(door + 0.34, 1.0, d * 0.5 + 0.16), Vector3(0.09, 0.09, 0.08))
	HomBrick.box(_fine, (GameData.COLOURS.stone as Color).lightened(0.15), Vector3(door, 0.08, d * 0.5 + 0.3), Vector3(1.4, 0.16, 0.5))
	HomBrick.box(_tools, roof, Vector3(door, 2.5, d * 0.5 + 0.34), Vector3(1.6, 0.12, 0.8), Basis(Vector3.RIGHT, 0.32))
	var chimney := Vector3(-w * 0.28 if door > -0.1 else w * 0.28, h + rise * 0.8, -d * 0.16)
	HomBrick.box(_tools, GameData.COLOURS.stone, chimney, Vector3(0.5, rise * 1.1 + 0.5, 0.5))
	HomBrick.box(_tools, (GameData.COLOURS.stone as Color).darkened(0.2), chimney + Vector3(0, rise * 0.55 + 0.3, 0), Vector3(0.62, 0.14, 0.62))
	if about == place.post():                                  # the post: a sign with a letter over the door
		HomBrick.box(_tools, GameData.PAINT.coat, Vector3(door, 3.05, d * 0.5 + 0.2), Vector3(1.5, 0.85, 0.12))
		HomBrick.box(_fine, GameData.COLOURS.letter, Vector3(door, 3.05, d * 0.5 + 0.28), Vector3(0.95, 0.56, 0.06))
		for s: float in [-1.0, 1.0]:
			HomBrick.box(_fine, GameData.COLOURS.hurt, Vector3(door + s * 0.22, 3.13, d * 0.5 + 0.31), Vector3(0.54, 0.06, 0.04), Basis(Vector3.BACK, s * 0.62))


func _window(at: Vector3, turn: float, shutter: Color) -> void:
	var b := Basis(Vector3.UP, turn)
	var put := func(colour: Variant, off: Vector3, big: Vector3) -> void: HomBrick.box(_fine, colour, at + b * off, big, b)
	put.call(GameData.COLOURS.timber, Vector3(0, 0, 0.02), Vector3(0.86, 1.02, 0.1))
	put.call("pane", Vector3(0, 0, 0.06), Vector3(0.68, 0.84, 0.08))
	put.call(GameData.COLOURS.timber, Vector3(0, 0, 0.1), Vector3(0.07, 0.84, 0.05))
	put.call(GameData.COLOURS.timber, Vector3(0, 0.08, 0.1), Vector3(0.68, 0.07, 0.05))
	for s: float in [-1.0, 1.0]:
		put.call(shutter.lightened(0.1), Vector3(s * 0.62, 0, 0.05), Vector3(0.32, 1.0, 0.08))
	if hash(at) % 3 != 0 and season.white == 0.0:
		put.call(GameData.COLOURS.wood, Vector3(0, -0.6, 0.18), Vector3(0.95, 0.18, 0.24))
		for i in 4:
			put.call([Color("#e8605a"), Color("#fff2a8"), Color("#f0a0c0")][(i + hash(at)) % 3], Vector3(-0.33 + i * 0.22, -0.46, 0.2), Vector3(0.14, 0.14, 0.14))
