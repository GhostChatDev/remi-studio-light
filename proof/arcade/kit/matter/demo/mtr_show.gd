class_name MtrShow
extends Node2D
## The hands of matter to look at and to play with: somebody stands ready, the arm turns, the blade grows, the blow lands, and the matter breaks. It goes round by itself.
## Keys 1 to 6: another matter. Space, a click or a touch: strike. N: night. C: less motion. A painted figure of the game (kit paint, art/figures) is taken when `figure` names one,
## else the flat neutral one of the kit, which is a sprite hero with a table of points: both ways of MtrHand.wear() are here to be copied.
## For a picture (tool element_hands): -- matter=ice out=picture.png        more: matter=all night=1 calm=1 black=1 (only outlines) figure=res://art/figures/hero film=folder (every step a picture) size=844,390

const SIZE: Vector2 = Vector2(1280, 720)
const TALL: float = 300.0                  # px the hero is tall
const FLOOR: float = 612.0                 # px: the line they stand on
const HERO: float = 470.0                  # px
const FOE: float = 0.90                    # body heights before the hero
const NIGHT: Color = Color(0.46, 0.52, 0.82)
const SHOVE: float = 0.014                 # body heights a step he is pushed when it breaks
## The blow: step, pose of demo/poses.txt. Between two the painted figure glides; the flat one shows the picture that is named in FLAT.
const KEYS: Array = [[0, "ready"], [24, "ready_b"], [46, "ready"], [57, "wind"], [63, "wind"], [66, "swing"], [68, "strike"], [80, "strike"], [90, "after"], [106, "ready"], [150, "ready_b"], [170, "ready"]]
const FLAT: Array = [[0, "ready"], [18, "ready>ready_b:1.0"], [36, "ready"], [49, "ready>wind:0.5"], [54, "wind"], [64, "wind>swing:0.6"], [66, "swing>strike:0.6"], [68, "strike"], [84, "after"], [99, "ready"], [140, "ready>ready_b:1.0"], [160, "ready"]]
const TURNS_AT: int = 8                    # step in which the arm begins to turn
const HITS_AT: int = 68
const BACK_AT: int = 146
const ROUND: int = 172
const MOMENTS: Array[int] = [2, 9, 13, 20, 34]      # steps after the touch the picture shows: it grew, it cracks, it breaks, it flies, it falls

var matter: String = "ice"
var figure: String = ""
var night: bool = false
var plays: bool = false                    # somebody pressed something: from then on it waits for him
var clock: int = 0
var since: int = -1                        # steps since the touch, also those the world stood still
var hand: MtrHand
var world := Node2D.new()
var hero: Node2D
var foe: Node2D
var _sprite: Sprite2D = null
var _frames: Dictionary = {}               # name of a picture -> its number
var _rows: Array = []
var _skin: Node2D = null
var _book: Dictionary = {}
var _words: Dictionary = {}
var _shove: float = 0.0
var _films: bool = false                   # pictures are taken: each takes the engine a few steps, so the steps of the show are counted here
var _stands: int = 0


func _running() -> bool:
	return _stands <= 0 if _films else ActStep.running()


## Somebody flat: a sheet baked by tools/bake.gd.
class Flat:
	extends Sprite2D
	var table: Dictionary = {}
	var tall: float = 300.0

	func wears(file: String, how_tall: float) -> void:
		table = JSON.parse_string(FileAccess.get_file_as_string(file + ".json"))
		texture = load(file + ".webp")
		centered = false
		hframes = int(table.cols)
		vframes = ceili((table.frames as Array).size() / float(table.cols))
		offset = -Vector2(table.foot[0], table.foot[1])
		tall = table.tall
		scale = Vector2.ONE * how_tall / tall
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func shows(which: String) -> void:
		for i in (table.frames as Array).size():
			if table.frames[i].name == which:
				frame = i

	## What MtrHand asks: the points of the picture that is seen now.
	func points() -> Dictionary:
		var out := {}
		for k: String in table.frames[frame]:
			var v: Variant = table.frames[frame][k]
			out[k] = Vector2(v[0], v[1]) if v is Array else v
		return out


class Partner:
	extends Flat
	func box() -> Rect2:                                  # what MtrBreak asks: how much room he takes
		return Rect2(position + Vector2(-0.24, -0.97) * tall * absf(scale.y), Vector2(0.48, 0.97) * tall * absf(scale.y))


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		_words[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	matter = _words.get("matter", matter)
	figure = _words.get("figure", figure)
	night = _words.has("night") or night
	ActJuice.calm = _words.has("calm")
	process_physics_priority = -50
	add_child(world)
	_place()
	foe = Partner.new()
	(foe as Partner).wears("res://kit/matter/demo/other", TALL * 1.02)
	foe.scale.x *= -1.0
	(foe as Flat).shows("ready")
	world.add_child(foe)
	_hero()
	hand = _wears("ice" if matter == "all" else matter)
	_dims()
	_begins()
	if _words.has("out"):
		_picture(_words.out)
	elif _words.has("film"):
		_film(_words.film)


## This is the whole work in a game: one line for the hand (and in _touch() one for the breaking).
func _wears(what: String) -> MtrHand:
	if _skin != null:
		return MtrHand.wear(_skin, what)
	return MtrHand.wear(_sprite, what, {"points": (_sprite as Flat).points, "tall": (_sprite as Flat).tall, "mask": load("res://kit/matter/demo/plain_arm.webp"), "floor": 0.0})


func _touch() -> void:
	since = 0
	hand.breaks_on(foe, {"stop": 0} if _films else {})
	_stands = MtrRules.BLOW.stop
	_shove = SHOVE * TALL
	if _words.has("black"):
		_blackens()


func _place() -> void:
	var back: Node2D
	if ResourceLoader.exists("res://kit/matter/demo/place.webp"):
		var s := Sprite2D.new()
		s.texture = load("res://kit/matter/demo/place.webp")
		s.centered = false
		s.scale = Vector2.ONE * SIZE.x / s.texture.get_width()
		back = s
	else:
		back = Polygon2D.new()
		(back as Polygon2D).polygon = PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0), SIZE, Vector2(0, SIZE.y)])
		(back as Polygon2D).color = Color("#a9b9b4")
	back.name = "place"
	world.add_child(back)


func _hero() -> void:
	hero = Node2D.new()
	hero.position = Vector2(HERO, FLOOR)
	hero.z_index = 3
	world.add_child(hero)
	if figure != "" and ResourceLoader.exists("res://kit/paint/pnt_skin.gd") and FileAccess.file_exists(figure + "/figure.json"):
		_skin = (load("res://kit/paint/pnt_skin.gd") as GDScript).call("wear", hero, figure, TALL)
		if _skin != null:
			_skin.set_physics_process(false)               # the poses come from here
			var told: Array[String] = []
			(load("res://kit/paint/pnt_pose.gd") as GDScript).call("read", FileAccess.get_file_as_string("res://kit/matter/demo/poses.txt"), told, _book)
			return
	_sprite = Flat.new()
	(_sprite as Flat).wears("res://kit/matter/demo/plain", TALL)
	hero.add_child(_sprite)


func _dims() -> void:
	var c := NIGHT if night else Color.WHITE
	(world.get_node("place") as CanvasItem).modulate = c
	foe.modulate = c
	if _skin != null:
		_skin.call("tone", c)
	else:
		_sprite.self_modulate = c                            # not modulate: the hand hangs on it and has its own light
	hand.lit(c)
	if _words.has("black"):
		_blackens()


## Only outlines: is each of the six known without its colour?
func _blackens() -> void:
	var ink := Color(0.05, 0.05, 0.05)
	(world.get_node("place") as CanvasItem).visible = false
	RenderingServer.set_default_clear_color(Color("#e9e6dc"))
	foe.modulate = Color(0.55, 0.55, 0.55)
	if _skin != null:
		_skin.call("tone", ink)
	else:
		_sprite.self_modulate = ink
	hand._room = ink
	hand.glows = false
	if MtrBreak.current != null:
		MtrBreak.current.glows = false
	for s in hand._shaders():
		s.set_shader_parameter("room", Vector3.ONE * 0.05)
	for n: CanvasItem in [hand, hand.back] + (MtrBreak.current.list if MtrBreak.current != null else []):
		(n.material as ShaderMaterial).set_shader_parameter("black", Vector3.ONE)


func _begins() -> void:
	clock = 0
	since = -1
	foe.position = Vector2(HERO + FOE * TALL, FLOOR)
	(foe as Flat).shows("ready")
	_shove = 0.0
	hand.set_share(0.0)
	_poses()


func _poses() -> void:
	if _skin == null:
		for k: Array in FLAT:
			if clock >= int(k[0]):
				(_sprite as Flat).shows(k[1])
		return
	var n := 0
	while n < KEYS.size() - 2 and clock >= int(KEYS[n + 1][0]):
		n += 1
	var t := smoothstep(0.0, 1.0, clampf(float(clock - int(KEYS[n][0])) / (int(KEYS[n + 1][0]) - int(KEYS[n][0])), 0.0, 1.0))
	var a: Dictionary = _book[KEYS[n][1]]
	var b: Dictionary = _book[KEYS[n + 1][1]]
	var body: Object = _skin.get("body")
	body.call("show_pose", (load("res://kit/paint/pnt_pose.gd") as GDScript).call("mix", a.p, b.p, t), b.face, 0.4)
	body.call("live", Vector2.ZERO, Vector2(-0.0006, 0))


func _physics_process(_delta: float) -> void:
	step()


func step() -> void:
	if since >= 0:
		since += 1
	if not _running():
		_stands -= 1
		return
	clock += 1
	if clock == TURNS_AT:
		hand.turns(1.0)
	if clock == HITS_AT - 2:
		hand.strikes(20)
	if clock == HITS_AT:
		_touch()
	if since >= 0:
		(foe as Flat).shows("hurt" if since < 34 else "ready")
		if since > 1:
			foe.position.x += _shove
			_shove *= 0.86
	if clock == BACK_AT:
		hand.turns(0.0)
	_poses()
	if clock >= ROUND and not plays:
		_begins()


func _unhandled_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if e is InputEventKey:
		var k := (e as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_6:
			hand.becomes(MtrMatter.ORDER[k - KEY_1])
		elif k == KEY_N:
			night = not night
			_dims()
		elif k == KEY_C:
			ActJuice.calm = not ActJuice.calm
		elif k != KEY_SPACE:
			return
		if k != KEY_SPACE:
			return
	elif not (e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventJoypadButton):
		return
	plays = true
	if clock < 30 or clock > 110:
		_begins()
		hand.set_share(1.0)
		clock = 42


# --- pictures ------------------------------------------------------------------------------------------------------------------------------------------

## What a window of `size` px shows of the world: `at` in its middle, so many px of the world across.
func _shot(at: Vector2, across: float, size: Vector2i) -> Image:
	var v := SubViewport.new()
	v.size = size
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	v.world_2d = get_viewport().world_2d                # the same world, seen by another window
	var k := size.x / across
	v.canvas_transform = Transform2D(Vector2(k, 0), Vector2(0, k), Vector2(size) * 0.5 - at * k)
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	var out := v.get_texture().get_image()
	RenderingServer.render_loop_enabled = false        # nothing here needs pictures in between (no GPU particles); steps are counted, so it wants --fixed-fps
	v.queue_free()
	out.convert(Image.FORMAT_RGB8)
	return out


## The hand large, and the breaking in five moments. Of all six: one row each.
func _picture(file: String) -> void:
	_camera_ready()
	var which: Array[String] = MtrMatter.ORDER.duplicate()
	if matter != "all":
		which = [matter]
	var one := which.size() == 1
	var big := Vector2i(1280, 470) if one else Vector2i(460, 210)
	var cell := Vector2i(256, 236) if one else Vector2i(232, 210)
	var out := Image.create_empty(big.x if one else big.x + cell.x * 5, (big.y + cell.y) if one else big.y * which.size(), false, Image.FORMAT_RGB8)
	for n in which.size():
		hand.becomes(which[n])
		_dims()
		_begins()
		var at := Vector2i(0, 0 if one else n * big.y)
		var moment := 0
		for i in 400:
			_steps_all()
			if clock == 44 and since < 0:
				foe.visible = false
				_holds_up()
				out.blit_rect(await _shot(hero.position + Vector2(0.50, -0.78) * TALL, (1.50 if one else 1.15) * TALL, big), Rect2i(Vector2i.ZERO, big), at)
				foe.visible = true
			if moment < 5 and since == MOMENTS[moment]:
				var where := (Vector2i(moment * cell.x, big.y)) if one else at + Vector2i(big.x + moment * cell.x, 0)
				var mid := hero.position + Vector2(0.80, -0.50) * TALL
				out.blit_rect(await _shot(mid, 1.28 * TALL, cell), Rect2i(Vector2i.ZERO, cell), where)
				moment += 1
			if moment == 5:
				break
		_clears()
	out.save_png(file)
	print("PICTURE ", file)
	RenderingServer.render_loop_enabled = true
	get_tree().quit()


## Nothing is left of an earlier breaking.
func _clears() -> void:
	if is_instance_valid(MtrBreak.current):
		for b in MtrBreak.current.list:
			b.queue_free()
		MtrBreak.current.list.clear()


## The hand held up, to be looked at.
func _holds_up() -> void:
	if _skin != null:
		(_skin.get("body") as Object).call("show_pose", _book["hold"].p, "calm", 1.0)
	else:
		(_sprite as Flat).shows("hold")
	hand.step(true)


func _steps_all() -> void:
	step()
	hand.step(_running())
	if MtrBreak.current != null:
		MtrBreak.current.set_physics_process(false)
		MtrBreak.current.step(_running())


func _camera_ready() -> void:
	_films = true
	set_physics_process(false)
	hand.set_physics_process(false)
	RenderingServer.render_loop_enabled = false


## Every step a picture, for a film: film=folder from=40 to=130 every=1 zoom=1.0
func _film(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var size := Vector2i(int(String(_words.get("size", "1280,720")).get_slice(",", 0)), int(String(_words.get("size", "1280,720")).get_slice(",", 1)))
	_camera_ready()
	await get_tree().physics_frame
	var every := int(_words.get("every", "1"))
	var n := 0
	var k := float(_words.get("zoom", "1.0"))
	for i in int(_words.get("to", "150")):
		_steps_all()
		if i >= int(_words.get("from", "0")) and i % every == 0:
			var mid := Vector2(640, 360) if k == 1.0 else hero.position + Vector2(0.62, -0.58) * TALL
			(await _shot(mid, SIZE.x / k, size)).save_png("%s/%03d.png" % [folder, n])
			n += 1
	print("FILM %d %s" % [n, folder])
	RenderingServer.render_loop_enabled = true
	get_tree().quit()
