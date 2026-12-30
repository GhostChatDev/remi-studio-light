class_name WldOld
extends RefCounted
## Takes the drawn signs of the older kits off the picture, so that the painted ones do not stand beside them. Nothing in those kits is changed and none has
## to be there. Where a kit has a switch, it is used; where it has none, what it has laid ready for its picture is taken before it is drawn, and painted.
##   switches:   ActJuice.numbers, ActJuice.painter, ActShots.painter, FxFeel.off(layer), PntSkin.bars
##   taken:      ActJuice.sparks, texts and veil; the ring of CmbShow's quake and its glint; the pops of CmbSparks; PntLeaves; the white of a hit on a painted figure; the drops and blades of WldLife
##   covered:    what a foe with a skin draws itself, "!" and the red marks of ActPattern: self_modulate, which its skin does not feel
## All of it is given back when the signs go (give_back).

const FEEL: String = "res://kit/feel/fx_feel.gd"
const LAYERS: Array[String] = ["star", "spark", "debris", "white", "dust", "light"]
const FLASH: float = 0.29              # of light at most in the flash of a painted figure, only on the side of the light
const FLASHES: int = 3                 # steps it lasts
const GRAY: Color = Color(1, 1, 1, 0)

var off: Array[String] = []            # layers of kit feel that these signs have switched off
var _numbers: bool = true
var _juice: ActJuice = null
var _before: Callable = Callable()     # who painted the sparks of the juice before
var _mine: Callable
var _shots: ActShots = null
var _covered: Array = []
var _lit: Dictionary = {}              # who -> [steps of his flash, how strong his skin wanted it]
var _barred: Array = []


## Is this node of that class, or of one that is made from it? By name, because the kit of the class may not be there.
static func is_a(n: Object, name_: String) -> bool:
	var s: Script = n.get_script() if n != null else null
	while s != null:
		if s.get_global_name() == name_:
			return true
		s = s.get_base_script()
	return false


func begin() -> void:
	if ResourceLoader.exists(FEEL):
		var feel: GDScript = load(FEEL)
		for layer in LAYERS:
			if not feel.call("is_off", layer):
				feel.call("off", layer)
				off.append(layer)


## The juice says to `heard` what it would paint: func(what: String, at: Vector2, weight: int, dir: Vector2). Kit feel hears it too, as before.
func hear(heard: Callable) -> void:
	var j := ActJuice.current
	if j != _juice:
		_juice = j
		_numbers = j.numbers if j != null else true
		_before = Callable()
	if j == null:
		return
	j.numbers = false
	if _mine.is_valid() and j.painter == _mine:
		return
	_before = j.painter
	var before := _before
	_mine = func(what: String, at: Vector2, weight: int, dir: Vector2) -> void:
		if before.is_valid():
			before.call(what, at, weight, dir)
		heard.call(what, at, weight, dir)
	j.painter = _mine


func shots(painter: Callable) -> void:
	var s := ActShots.current
	if s == null or s == _shots or s.painter.is_valid():
		return
	_shots = s
	s.painter = painter
	s.material = WldInk.material()


## A foe in a skin draws nothing itself but the old warnings; a skin that hangs a bar of health over him has a word for that.
func dress(foe: ActFoe, health: bool) -> void:
	if foe.skin == null or foe.self_modulate == GRAY:
		return
	foe.self_modulate = GRAY
	_covered.append(foe)
	if health and "bars" in foe.skin and foe.skin.get("bars"):
		foe.skin.set("bars", false)
		(foe.skin as CanvasItem).queue_redraw()
		_barred.append(foe.skin)


## The flash of a painted figure (kit paint) covers all of him with flat white. It becomes a breath of warm light on the side the light comes from (`way`),
## for 3 steps: his dark line and his shadow side stay, he is still seen under it.
func soften(who: ActBody, light: Color, way: Vector2) -> void:
	var body: Variant = who.skin.get("body") if who.skin != null else null
	var m: Variant = body.get("_show") if body is Object else null
	if not m is ShaderMaterial:
		return
	var c: Variant = m.get_shader_parameter("flash")
	var id := who.get_instance_id()
	if not c is Color or c.a <= 0.0:
		_lit.erase(id)
		return
	var was: Array = _lit.get(id, [0, 0.0])                    # steps, and how strong his skin wanted it in the last one: stronger again is a new blow
	var step := 1 if c.a > was[1] + 0.02 else int(was[0]) + 1
	_lit[id] = [step, c.a]
	m.set_shader_parameter("flash", Color(light, FLASH * minf(c.a * 1.4, 1.0) if step <= FLASHES else 0.0))
	m.set_shader_parameter("flash_way", Vector2(way.x * who.facing, way.y))


## Can the painted warning stand over it? A gray foe without a skin still draws its own.
static func covers(foe: ActFoe) -> bool:
	return foe.self_modulate == GRAY


## What the juice has laid ready: {"texts", "bursts": [[at, how many, colour]], "veil"}
func from_juice() -> Dictionary:
	var out := {"texts": [], "bursts": [], "veil": 0.0}
	var j := ActJuice.current
	if j == null:
		return out
	out.veil = j.veil
	j.veil = 0.0
	out.texts = j.texts.duplicate()
	j.texts.clear()
	for s: Dictionary in j.sparks:
		if out.bursts.is_empty() or out.bursts[-1][2] != s.colour or (out.bursts[-1][0] as Vector2).distance_to(s.at) > 60.0:
			out.bursts.append([s.at, 0, s.colour])
		out.bursts[-1][1] += 1
	j.sparks.clear()
	return out


func give_back() -> void:
	if not off.is_empty() and ResourceLoader.exists(FEEL):
		for layer in off:
			(load(FEEL) as GDScript).call("on", layer)
	off.clear()
	if is_instance_valid(_juice):
		_juice.numbers = _numbers
		if _juice.painter == _mine:
			_juice.painter = _before
	if is_instance_valid(_shots):
		_shots.painter = Callable()
		_shots.material = null
	for f: Variant in _covered:
		if is_instance_valid(f):
			f.self_modulate = Color.WHITE
	for s: Variant in _barred:
		if is_instance_valid(s):
			s.set("bars", true)
	_covered.clear()
	_barred.clear()
