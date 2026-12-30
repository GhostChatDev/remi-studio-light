class_name CmbLab
extends Node
## The lab for combos: try every move against a dummy, a guard or a crowd, slowly or step by step, see boxes and steps, turn the numbers, film a move.
##   godot res://kit/combo/lab.tscn                                         the list of the kit
##   godot res://kit/combo/lab.tscn -- list=res://game/hero.json            your own; SAVE writes it back (a list of the kit goes to user://hero.json)
## The game's keys work too: X blade, Z jump, V sparks, F spin, C roll, G other sparks.

const TALL: float = 240.0
const SPEEDS: Dictionary = {"1/1": 1, "1/2": 2, "1/4": 4, "1/10": 10, "STOP": 0}
const FOES: Array[String] = ["dummy", "in the air", "guard", "wall", "crowd"]
const FILM_MOST: int = 90              # steps of a film
const SPIN: String = "spin"            # in the list of moves, though it is none of a row
const CELL := Vector2i(300, 240)       # px of a picture of the strip

var list: CmbList
var view: ActPixelView
var s: CmbScene
var hold := CmbHold.new()
var hands: CmbHands
var panel: CmbLabPanel
var boxes: CmbLabBoxes
var foe_kind: String = "dummy"
var move: String = "reed_1"
var line: Array[Dictionary] = []       # what the hero and the first foe did in each step, for the bar
var said: String = ""
var _film: Array[Image] = []
var _film_line: Array[Dictionary] = []
var _filming: bool = false
var _shot_due: bool = false


func _ready() -> void:
	ActInput.setup()
	var words := {}
	for word in OS.get_cmdline_user_args():
		words[word.get_slice("=", 0)] = word.substr(word.find("=") + 1)
	list = CmbList.open(words.get("list", CmbList.DEFAULT))
	if list.broken != "":
		push_warning("CmbLab: " + list.broken)
	var wrong := list.problems()
	said = wrong[0] if not wrong.is_empty() else ""
	view = ActPixelView.new(Vector2i(1920, 1080))
	add_child(view)
	hold.world = view.world
	add_child(hold)
	boxes = CmbLabBoxes.new()
	panel = CmbLabPanel.new()
	panel.lab = self
	add_child(panel)
	build()
	hold.ran.connect(func() -> void: _shot_due = true)


func _exit_tree() -> void:
	CmbHero.easy = false
	ActStep.reset()


## A fresh hall with the foes that are chosen now.
func build() -> void:
	ActStep.reset()
	for c in view.world.get_children():
		if c != boxes:
			c.free()
	var map := CmbScene.yard(44, 16, 64, 5)
	map.colours = {"wall": Color("#2b3040"), "edge": Color("#6f7fa3"), "deep": Color("#1c202c"), "wood": Color("#b27a45"), "spike": Color("#d5dbe8"), "weak": Color("#6b5a6e")}
	s = CmbScene.make(view.world, map, {"list": list, "tall": TALL})
	hands = CmbHands.new(s.hero)
	s.hero.control = func() -> int: return hands.bits() if hands.busy() else ActInput.read()
	s.hero.died.connect(build, CONNECT_DEFERRED)
	if boxes.get_parent() == null:
		view.world.add_child(boxes)
	boxes.s = s
	view.world.add_child(_paper(s.hero.position.y))
	view.world.move_child(boxes, -1)
	line = []
	_foes()


## A dark wall with a line for every body height, so a throw can be read off.
func _paper(floor_y: float) -> Node2D:
	var back := Node2D.new()
	back.z_index = -20
	back.draw.connect(func() -> void:
		back.draw_rect(Rect2(-2000, floor_y - 6 * TALL, 8000, 6 * TALL), Color("#1d2230"))
		for i in 6:
			back.draw_rect(Rect2(-2000, floor_y - i * TALL, 8000, 2), Color(1, 1, 1, 0.09))
		for i in 34:
			back.draw_rect(Rect2(i * TALL, floor_y - 6 * TALL, 2, 6 * TALL), Color(1, 1, 1, 0.04)))
	return back


func _foes() -> void:
	var x := s.hero.position.x
	var y := s.hero.position.y
	match foe_kind:
		"dummy": s.foe("dummy", Vector2(x + 0.8 * TALL, y))
		"in the air":
			var f := s.foe("dummy", Vector2(x + 0.8 * TALL, y - 1.2 * TALL))
			f.data.flies = true
		"guard": s.foe("plated", Vector2(x + 0.9 * TALL, y), {"stands": true, "rest": 99999, "armour": 6.0})
		"wall":
			var wall := ActSolid.make(Rect2i(int(x + 2.6 * TALL), int(y - 4 * TALL), 64, int(4 * TALL)))
			s.world.add_child(wall)
			s.foe("dummy", Vector2(x + 0.8 * TALL, y))
		"crowd":
			var all := CmbFoe.kinds(list.foes_file()).keys().filter(func(n: String) -> bool: return n != "dummy")
			s.crowd.call_wave([0, 0, 1, 0, 2, 3].map(func(i: int) -> String: return all[i % all.size()]), s.world, TALL, [Vector2(x - 3.0 * TALL, y), Vector2(x + 3.0 * TALL, y)])


## Presses the row that leads to this move, with fresh foes.
func try_move(id: String) -> void:
	move = id
	if id == SPIN:
		return _try_spin()
	for r in list.rows():
		if r.move == id:
			var chosen := foe_kind
			if r.book == "air" and not list.moves[id].has("dive") and foe_kind == "dummy":
				foe_kind = "in the air"        # or it would meet nobody
			build()
			foe_kind = chosen
			said = "%s: %s" % [id, r.path if r.book == "ground" else "in the air, " + r.path]
			return hands.press([[0, 4]] + CmbHands.row(list, r.book, r.path))
	said = "%s: no row leads to it" % id


## The spin among foes that carry marks already.
func _try_spin() -> void:
	build()
	if foe_kind == "dummy":
		for far: float in [-2.2, -1.5, 1.6, 2.3]:
			s.foe("dummy", s.hero.position + Vector2(far * TALL, 0))
	for f in CmbFoe.all:
		for i in 3:
			f.mark(s.hero.spark_kind, 600, 5)
	said = "spin: held until the meter is empty; V throws more sparks into it"
	hands.press([[0, 4], [ActInput.SPECIAL, 200]])


## Where the numbers of a move, of a kind of spark or of a part of the list stand.
func numbers_of(id: String) -> Dictionary:
	return list.moves[id] if list.moves.has(id) else list.data.sparks.kinds[id] if list.data.sparks.kinds.has(id) else list.data.get(id, {})


## The words that may stand there (CmbWords).
func table_of(id: String) -> Dictionary:
	return CmbWords.MOVES if list.moves.has(id) else CmbWords.KIND if list.data.sparks.kinds.has(id) else CmbWords.parts().get(id, {})


## A number was turned: the next blow has it already.
func changed(of: String, word: String, value: float) -> void:
	var kept: Variant = int(value) if is_equal_approx(value, roundf(value)) else value
	numbers_of(of)[word] = kept
	if list.moves.has(of):
		s.hero.feel.attacks[of] = CmbAttack.build(of, list.moves[of], TALL)
	else:
		list.tune(s.hero.feel, TALL)
	var wrong := list.problems()
	said = wrong[0] if not wrong.is_empty() else "%s, %s: %s" % [of, word, kept]


func save() -> String:
	var file := list.path if not list.path.begins_with("res://kit/") and OS.has_feature("editor") else "user://" + list.path.get_file()
	said = "saved: " + ProjectSettings.globalize_path(file) if list.save(file) else "could not write " + file
	return file


# --- steps -----------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if not _shot_due or not is_instance_valid(s.hero):
		return
	_shot_due = false
	var h := s.hero
	var foe: CmbFoe = null
	for f in CmbFoe.all:
		if foe == null or absf(f.position.x - h.position.x) < absf(foe.position.x - h.position.x):
			foe = f
	line.append({"hero": h.state().phase if h.st in ["attack", "spin"] else "loop" if h.st != "hurt" else "hurt", "st": h.st, "t": h.t, "move": h.attack.name if h.attack != null else h.st,
		"foe": "" if foe == null else foe.st, "ran": ActStep.running(), "opens": h.st == "attack" and h.attack.allows("next", h.t + 1, h.connected)})
	if line.size() > 400:
		line.pop_front()


## Startup, active and recovery of the blow that was last in the bar, counted from what ran, and by how many steps she is free before the foe.
func last_blow() -> Dictionary:
	var out := {"move": "", "startup": 0, "active": 0, "recovery": 0, "frozen": 0}
	var later := 9999
	for i in range(line.size() - 1, -1, -1):
		var l := line[i]
		if out.move == "" and l.st == "attack":
			out.move = l.move
		if out.move == "":
			continue
		if l.st != "attack" or l.move != out.move or l.t > later:
			break
		later = l.t
		if not l.ran:
			out.frozen += 1
		elif out.has(l.hero):
			out[l.hero] += 1
	return out


# --- films -----------------------------------------------------------------------------------------------------------------------------------------

## Films the chosen move, a picture for each step (the world waits for the camera), and writes them as one strip.
func film() -> void:
	if _filming:
		return
	if DisplayServer.get_name() == "headless":
		said = "there is no picture to film: the lab runs without a screen"
		return
	_filming = true
	_film = []
	_film_line = []
	var before := hold.every
	hold.every = 0
	try_move(move)
	said = "filming %s ..." % move
	for i in FILM_MOST:
		if not is_inside_tree():
			return
		hold.once()
		await get_tree().physics_frame
		await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		if not is_inside_tree() or not is_instance_valid(s.hero):
			break
		_take_picture()
		if not hands.busy() and s.hero.st in ["stand", "dead"] and _film.size() > 12:
			break
	hold.every = before
	_filming = false
	strip()


func _take_picture() -> void:
	var all := view.small.get_texture().get_image()
	if all == null or line.is_empty():
		return
	var on: Vector2 = view.small.canvas_transform * s.hero.position
	var part := Vector2i(Vector2(CELL) * 3.0)
	var from := Vector2i(on) - Vector2i(part.x * 2 / 5, part.y * 4 / 5)
	var cut := Image.create_empty(part.x, part.y, false, Image.FORMAT_RGBA8)
	all.convert(Image.FORMAT_RGBA8)
	cut.blit_rect(all, Rect2i(from, part), Vector2i.ZERO)
	cut.resize(CELL.x, CELL.y, Image.INTERPOLATE_BILINEAR)
	_film.append(cut)
	_film_line.append(line[-1])


## Six pictures side by side, with a stripe for the part of the blow: orange startup, red active, blue recovery, white while a hit holds the time.
func strip() -> String:
	var rows := ceili(_film.size() / 6.0)
	var sheet := Image.create_empty(CELL.x * 6, (CELL.y + 10) * maxi(rows, 1), false, Image.FORMAT_RGBA8)
	for i in _film.size():
		var at := Vector2i(i % 6 * CELL.x, i / 6 * (CELL.y + 10))
		sheet.fill_rect(Rect2i(at, Vector2i(CELL.x - 2, 8)), CmbLabPanel.colour_of(_film_line[i]))
		sheet.blit_rect(_film[i], Rect2i(Vector2i.ZERO, CELL - Vector2i(2, 0)), at + Vector2i(0, 10))
	var name_ := "combo_%s.png" % move
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(sheet.save_png_to_buffer(), name_, "image/png")
		said = "film: %s, %d steps" % [name_, _film.size()]
		return name_
	sheet.save_png("user://" + name_)
	said = "film: " + ProjectSettings.globalize_path("user://" + name_)
	return "user://" + name_
