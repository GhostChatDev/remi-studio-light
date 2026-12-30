class_name ArtLook
extends Node2D
## The same game in another craft, chosen by one word, also while it is played:
##   ArtLook.put(view.world, "ink")            ink paper lantern block water gouache chalk; "" or "usual": the usual look again, to the pixel
##   ArtLook.wear(view.world)                  the word that stands in place.txt (art: ink), else in the project setting remi/art, else the usual look
##   ArtLook.names()                           all there are: arts/*.txt of this kit and res://arts/*.txt of the game; a game's own goes first
##   ArtLook.now(view.world)                   the ArtLook that is on, or null:  .word  .book (ArtBook)  .colour("letters")
## world: the node that place and people are in. Who comes later is painted too. No rule of the game changes, and nothing in kit world or kit paint.
## An own art: copy arts/ink.txt to res://arts/mine.txt, change a colour, put(world, "mine").

signal changed(word: String)

const SETTING: String = "remi/art"
const OWN: String = "res://arts"
const STEP: float = 1.0 / 60.0
const TIDY: int = 300                         # steps between two looks for materials that nobody wears any more
const USUAL: Array[String] = ["", "usual"]
const HOUR: Array[String] = ["rim", "glow", "sky", "low", "key"]
const SIGNS: String = "res://kit/world/wld_signs.gd"
const RENAMED: Dictionary = {"blow": "blow_colour", "foe": "foe_rim", "glow": "shine"}      # words that are the name of a function in a craft

var word: String = ""
var book: ArtBook
var place: WldPlace = null
var bits: ArtBits = null
var told: Array[String] = []
var _world: Node
var _craft: String = ""
var _was: Dictionary = {}                     # material -> its usual shader
var _bare: Array[Node] = []                     # what is drawn without a material, and has one of ours while an art is on
var _soft: ArtSoft = null
var _rows: Array = []                         # the usual table of the day
var _veil: float = 1.0
var _from: float = -1.0                       # the side the light comes from
var _sheets: ArtSheets = null
var _signs: Node = null                       # painted warnings and numbers that this art has laid over the fight, because the game had none
var _hour: Dictionary = {}                    # the colours of HOUR that the materials have been told
var _beat: float = 0.0
var _t: int = 0
var _skins: Array[Node] = []
var _phase: Dictionary = {}                   # skin -> what he does, so that a contact is never held back


# --- from outside -------------------------------------------------------------------------------------------------------------------------

static func put(world: Node, word_: String) -> ArtLook:
	var look := now(world)
	if word_ in USUAL:
		if look != null:
			look._off()
			look.free()
		return null
	var path := file_of(word_)
	if path == "":
		push_warning("ArtLook: there is no art \"%s\". There is: %s" % [word_, ", ".join(names())])
		return look
	if look == null:
		look = ArtLook.new()
		look.name = "art"
		look._world = world
		world.add_child(look, false, Node.INTERNAL_MODE_BACK)
	look._on(word_, path)
	return look


static func wear(world: Node) -> ArtLook:
	var place_ := place_in(world)
	var wanted := said_in(place_.book.folder) if place_ != null else ""
	if wanted == "":
		wanted = String(ProjectSettings.get_setting(SETTING, ""))
	return put(world, wanted)


## The word behind "art:" in the text of a place, "" when there is none.
static func said_in(folder: String) -> String:
	for raw in FileAccess.get_file_as_string(folder.path_join("place.txt")).split("\n"):
		var line := raw.get_slice("#", 0).strip_edges()
		if line.begins_with("art:"):
			return line.trim_prefix("art:").strip_edges()
	return ""


static func now(world: Node) -> ArtLook:
	for n in world.get_children(true):
		if n is ArtLook and not n.is_queued_for_deletion():
			return n
	return null


static func names() -> Array[String]:
	var out: Array[String] = []
	for folder: String in [OWN, _home() + "/arts"]:
		if DirAccess.dir_exists_absolute(folder):
			for file in DirAccess.get_files_at(folder):
				if file.get_extension() == "txt" and not file.get_basename() in out:
					out.append(file.get_basename())
	return out


static func file_of(word_: String) -> String:
	for path: String in [word_, "%s/%s.txt" % [OWN, word_], "%s/arts/%s.txt" % [_home(), word_]]:
		if path.ends_with(".txt") and FileAccess.file_exists(path):
			return path
	return ""


static func _home() -> String:
	return "res://kit/art"


static func place_in(world: Node) -> WldPlace:
	for n in world.get_children():
		if n is WldPlace:
			return n
	return null


## A colour of this art by its word: "letters", "letters_edge", "blow", "heart", "dust", "paper" ... (ArtBook.COLOURS). For menus and signs of a game.
func colour(which: String) -> Color:
	return book.colours.get(which, Color.WHITE)


func number(which: String) -> float:
	return book.numbers.get(which, 0.0)


## Bytes on the graphics card that the art needs more than the usual look: soft copies, grain. (The copy of the picture for the last pass is one more: 8 MB in full HD, shared with the water of a place.)
func bytes() -> int:
	var out := _soft.bytes if _soft != null else 0
	for g: String in ["grain_a", "grain_b"]:
		var size := _grain(g).get_size()
		out += int(size.x * size.y * 4.0 * 4.0 / 3.0)              # with its smaller copies
	return out


# --- on and off ---------------------------------------------------------------------------------------------------------------------------

func _init() -> void:
	process_physics_priority = 103                # after the place has told its materials the hour
	z_as_relative = false
	z_index = ArtSheets.Z


func _enter_tree() -> void:
	get_tree().node_added.connect(_meet)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_meet)


func _on(word_: String, path: String) -> void:
	if word != "":
		_off()
	word = word_
	book = ArtBook.open(path)
	_craft = book.craft_file()
	told = book.told.duplicate()
	place = place_in(_world)
	if place != null:
		_soft = ArtSoft.of(place.book)
		_rows = place.hours.rows
		_veil = place.veil
		_from = place.lit_from
		place.hours.rows = book.day(_rows)
		place.veil = _veil * number("veil")
	_give_signs()
	_paint_all(_world)
	_sheets = ArtSheets.new()
	add_child(_sheets)
	var words := {}
	_words_into(words)
	_sheets.lay(_craft, words)
	bits = ArtBits.new()
	bits.look = self
	add_child(bits)
	if place != null:
		place.hour = place.hour
	for sentence in told:
		push_warning("%s: %s" % [path.get_file(), sentence])
	_follow()
	changed.emit(word)


func _off() -> void:
	for m: ShaderMaterial in _was:
		m.shader = _was[m]
		for one in _own_words(m):
			m.set_shader_parameter(one, null)
	_was.clear()
	for n in _bare:
		if is_instance_valid(n):
			ClassDB.class_set_property(n, "material", null)
	_bare.clear()
	_hour.clear()
	for s in _skins:
		if is_instance_valid(s):
			_view(s).render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_skins.clear()
	_phase.clear()
	for n: Variant in [bits, _signs, _sheets]:
		if is_instance_valid(n):
			n.free()
	if place != null and is_instance_valid(place):
		place.hours.rows = _rows
		place.veil = _veil
		place.hour = place.hour
	word = ""


static func _own_words(m: ShaderMaterial) -> Array:
	return m.get_meta("art_words", [])


func _meet(n: Node) -> void:
	if word != "" and _world.is_ancestor_of(n):
		_paint_one(n)


func _paint_all(n: Node) -> void:
	_paint_one(n)
	for c in n.get_children(true):
		_paint_all(c)


func _paint_one(n: Node) -> void:
	if n == self or is_ancestor_of(n):
		return
	if ArtBrush.bare(n):
		_bare.append(n)
		var m := ShaderMaterial.new()
		m.shader = load(_home() + "/art_small.gdshader")
		ClassDB.class_set_property(n, "material", m)
	if n is CanvasItem:                           # (a place has a function called material, so the engine is asked, not the script)
		_take(ClassDB.class_get_property(n, "material"), n.get("texture") if n is MeshInstance2D else null, n)
	elif n is GeometryInstance3D:
		var m := (n as GeometryInstance3D).material_override
		while m != null:
			_take(m, null, n)
			m = m.next_pass
	if n.has_method("show_state") and n.get("body") is PntBody and not n in _skins:
		_skins.append(n)


## A material gets the shader of this art and the words of its text.
func _take(m: Material, texture: Texture2D, who: Node) -> void:
	if not m is ShaderMaterial or _was.has(m):
		return
	var usual := (m as ShaderMaterial).shader
	if ArtBrush.kind_of(usual) == "":
		return
	var own := ArtBrush.made(_craft, usual)
	if own == null:
		for t in ArtBrush.told:
			if not t in told:
				told.append(t)
		return
	_was[m] = usual
	var to := {}
	_words_into(to)
	if _soft != null and usual.resource_path.get_file().begins_with("wld_"):
		var c := _soft.copies(texture if texture != null else m.get_shader_parameter("paint"))
		if not c.is_empty():
			to["art_soft"] = c.soft
			to["art_soft_light"] = c.light
			to["art_kinds"] = c.kinds
			to["art_has_soft"] = 1.0
	if who is CanvasItem and ArtBrush.kind_of(usual).begins_with("wld_"):
		to["art_front"] = 1.0 if who.z_index > ArtSheets.PAGE else 0.0            # what stands before the people ends where the margin begins
	if ArtBrush.kind_of(usual) == "wld_water" and place != null and m.get_shader_parameter("cuts") is PackedVector2Array:
		to["art_inset"] = ArtBrush.insets(place.ground, m.get_shader_parameter("cuts"))
	if ArtBrush.kind_of(usual).begins_with("pnt_"):
		to["art_foe"] = 1.0 if _is_foe(who) else 0.0
		var body := _body_of(who)
		if body != null:
			to["art_scale"] = 1.0 / maxf(body.paper.scale.y, 0.01)
		to["art_fall_of"] = number("shadow")
	m.shader = own
	for one: String in to:
		m.set_shader_parameter(one, to[one])
	m.set_meta("art_words", to.keys() + ["art_beat", "art_from"] + HOUR.map(func(w: String) -> String: return "art_%s_now" % w))


func _words_into(to: Dictionary) -> void:
	for one: String in book.colours:
		var c: Color = book.colours[one]
		to["art_" + String(RENAMED.get(one, one))] = Vector3(c.r, c.g, c.b)
	for one: String in book.numbers:
		to["art_" + String(RENAMED.get(one, one))] = book.numbers[one]
	to["art_from"] = _from
	to["art_beat"] = _beat
	for w: String in _hour:
		to["art_%s_now" % w] = Vector3(_hour[w].r, _hour[w].g, _hour[w].b)
	to["art_grain_a"] = _grain("grain_a")
	to["art_grain_b"] = _grain("grain_b")


## A copy of the studio as one file has no grain_a.png and grain_b.png: one command makes them anew.
static func _grain(which: String) -> Texture2D:
	var path := _home() + "/%s.png" % which
	if ResourceLoader.exists(path):
		return load(path)
	push_error("ArtLook: %s is missing. In the studio: python3 tools/pictures/art_grain.py proof/arcade/kit/art, then import" % path)
	return PlaceholderTexture2D.new()


static func _is_foe(n: Node) -> bool:
	while n != null:
		if n is ActBody:
			return not n is ActHero
		n = n.get_parent()
	return false


static func _body_of(n: Node) -> PntBody:
	while n != null and not n is PntBody:
		n = n.get_parent()
	return n as PntBody


## The drawn "!" and the square numbers of the older kits would stand in every craft like a foreign body: WldSigns of kit world paints them, and the craft paints those.
## A game that has signs of its own keeps them.
func _give_signs() -> void:
	if signs_in(_world) == null and ResourceLoader.exists(SIGNS):
		_signs = (load(SIGNS) as GDScript).call("over", place if place != null else _world, {"counter": false})


static func signs_in(world: Node) -> Node:
	for n in world.get_children(true):
		if n.get_script() != null and (n.get_script() as Script).get_global_name() == &"WldSigns" and not n.is_queued_for_deletion():
			return n
	return null


# --- every step ---------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if word == "":
		return
	_t += 1
	if _t % TIDY == 0:
		_forget_the_gone()
	_follow()
	_in_drawings()


## Materials of people who are gone are held by nobody but this list.
func _forget_the_gone() -> void:
	for m: ShaderMaterial in _was.keys():
		if m.get_reference_count() <= 2:              # the list, and the name in this loop
			_was.erase(m)


func _follow() -> void:
	var c := ActWorld.camera
	var corner: Vector2 = c.position if c != null and is_instance_valid(c) else (place.corner if place != null else Vector2.ZERO)
	var calm: bool = ActJuice.calm or place != null and place.calm
	var boil := 0.0 if calm else number("boil")
	var beat := floorf(_t * STEP * boil) if boil > 0.0 else 0.0
	_sheets.follow(corner, beat, place)
	var turned := place != null and place.lit_from != _from
	if turned:
		_from = place.lit_from
	var fresh := {}
	if place != null:
		for w in HOUR:
			var v: Color = place.now[w]
			if _hour.get(w) != v:
				_hour[w] = v
				fresh["art_%s_now" % w] = Vector3(v.r, v.g, v.b)
	if turned:
		fresh["art_from"] = _from
	if beat != _beat:
		_beat = beat
		fresh["art_beat"] = beat
	if not fresh.is_empty():
		for m: ShaderMaterial in _was:
			for one: String in fresh:
				m.set_shader_parameter(one, fresh[one])
	var fps := number("place_drawings")
	if fps > 0.0 and place != null:
		var held := floorf(place.clock * fps) / fps
		for m in place.flock:
			if not ArtBrush.kind_of(_was.get(m)) in ["", "wld_air"]:
				m.set_shader_parameter("clock", held)
	if ActJuice.current != null:
		for t in ActJuice.current.texts:
			t.colour = Color(colour("letters"), t.colour.a)


## People are drawn so many times a second. They still go where the rules say in every step, and a new phase of a blow is always drawn at once.
func _in_drawings() -> void:
	var fps := number("drawings")
	_skins = _skins.filter(func(s: Variant) -> bool: return is_instance_valid(s))
	if fps <= 0.0:
		return
	var every := maxi(roundi(60.0 / fps), 1)
	for i in _skins.size():
		var s := _skins[i]
		var state: Dictionary = s.get("_state")
		var phase := "%s %s %s" % [state.get("attack", ""), state.get("phase", ""), state.get("facing", 1)]
		var fresh: bool = _phase.get(s, "") != phase
		_phase[s] = phase
		_view(s).render_target_update_mode = SubViewport.UPDATE_ONCE if fresh or (_t + i) % every == 0 else SubViewport.UPDATE_DISABLED


static func _view(skin: Node) -> SubViewport:
	return (skin.get("body") as PntBody).view
