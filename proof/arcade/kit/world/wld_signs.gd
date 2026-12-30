class_name WldSigns
extends Node2D
## Painted signs over a fight, in one line, before or after the fight is made:
##   var signs := WldSigns.over(place)                              a WldPlace; or any node of the world: WldSigns.over(view.world, {"light": func(at) -> Dictionary})
## They take the place of the drawn signs of kit action, combo and feel (WldOld): the mark before a blow (WldMarks), damage in our own lettering
## (WldNumbers), the counter on paper (WldTally), sparks, dust, grass, splashes, ink, leaves (WldBits), the companion's sparks (WldEmbers). They hear everybody who comes later too, and change no rule.
## They are painted without light and lit by the place, so they are dim by night; only sparks are light. ActJuice.calm: nothing springs, trembles or flickers.
## Options: "numbers", "counter", "health" (all true), "tall": px of the hero (he is asked), "counter_at": corner of the paper in a picture of 1080 lines, "light": Callable
## A game may ask for signs of its own:  signs.bits.splash(at, 0.8)   signs.bits.ink(at, push)   signs.numbers.say("+20", at, 2, Vector2.ZERO, "gift")

const BODY: float = 240.0
const RUNS: float = 0.024              # body heights a step: from here on steps raise dust
const READS: float = 0.80             # of its own light that paper, lettering and a warning keep by night, 86 % of what they have at noon: they have to be read, and more would shine
const OWN: float = 0.40               # part of its own colour that it keeps in coloured light
const OWN_BY_NIGHT: float = 0.96      # and where there is little light: paper stays warm paper
const NOON: Color = Color(1.05, 1.0, 0.90)      # the yellow of the light by day, that a sign keeps by night
const QUAKE: int = 13                  # steps a wave runs out over the ground
const COLD: Color = Color("93a8bd")
const FLASH: Color = Color(0.98, 0.90, 0.74)
const GLINT: Color = Color("fff2cf")

var place: WldPlace = null
var tall: float = 1.0
var bits: WldBits
var marks: WldMarks
var numbers: WldNumbers
var embers: WldEmbers
var tally: WldTally = null
var old: WldOld = WldOld.new()
var options: Dictionary = {}
var _world: Node
var _hud: CanvasLayer = null
var _took: Dictionary = {}             # foe -> damage that was_hit has just told
var _guarded: int = -1                 # frame in which a blow was stopped by a guard
var _said: Array = []                  # numbers of the last steps, so none is said twice
var _dusty: Array = []                 # [frame, x]
var _quakes: Array[Dictionary] = []
var _shows: Array[Node] = []           # nodes of kit combo whose drawings are taken
var _leaves: Array[Node] = []
var _ink: WldInk = WldInk.new()
var _dim: Color = Color.WHITE
var _moon: float = 0.0                 # 0 by day and near a lamp, 1 under the moon alone
var _last_hit: Vector2 = Vector2.INF


static func over(who: Node, words: Dictionary = {}) -> WldSigns:
	var s := WldSigns.new()
	s.name = "signs"
	s.options = words
	s.place = who as WldPlace
	s._world = who.get_parent() if s.place != null else who
	s._world.add_child(s, false, Node.INTERNAL_MODE_BACK)     # not counted among the others: a foe of kit combo sways by its place in the row
	return s


func _init() -> void:
	process_physics_priority = 102                       # after all kits have laid their pictures ready, and after the place
	z_as_relative = false
	bits = WldBits.new()
	marks = WldMarks.new()
	numbers = WldNumbers.new()
	embers = WldEmbers.new()
	for n: Node2D in [embers, bits, marks, numbers]:
		add_child(n)


func _enter_tree() -> void:
	marks.health = options.get("health", true)
	for n: Node2D in [bits, marks, numbers]:
		n.set("lit", lit)
	marks.lit = warn
	numbers.lit = read
	bits.wind = func(x: float) -> float: return place.blow_at(x).x * 0.5 if place != null else 0.0
	bits.floor_at = _floor
	if options.get("counter", true):
		tally = WldTally.new()
		tally.lit = func(paint: Color) -> Color: return read(paint, _here())
		var view := ActPixelView.of(self)
		tally.fits(Vector2(view.size) if view != null else get_viewport_rect().size, options.get("counter_at"))
		if view != null:
			view.hud.add_child(tally)
		else:
			_hud = CanvasLayer.new()
			_hud.layer = 10
			add_child(_hud)
			_hud.add_child(tally)
	old.begin()
	get_tree().node_added.connect(_meet)
	for a in ActWorld.actors:
		_meet(a)
	for n in _world.get_children():
		_meet(n)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_meet)
	old.give_back()
	embers.give_back()
	if is_instance_valid(tally):
		tally.queue_free()


func _here() -> Vector2:
	return ActWorld.hero.middle() if is_instance_valid(ActWorld.hero) else (Vector2(ActWorld.view().get_center()))


func _floor(at: Vector2) -> float:
	if place != null:
		var y := place.ground.stands(at.x, at.y)
		return y if y < WldGround.NOTHING and place.ground.water(at.x) >= y else INF
	return INF


# --- light ------------------------------------------------------------------------------------------------------------------------------------

## A paint in the light of that spot. By night it is dim: a sign is a painted thing, it does not shine.
func lit(paint: Color, at: Vector2) -> Color:
	var l := light_at(at)
	var k: Color = l.key.lerp(l.shade, 0.16)
	return Color(minf(paint.r * k.r * _dim.r, 1.0), minf(paint.g * k.g * _dim.g, 1.0), minf(paint.b * k.b * _dim.b, 1.0), paint.a)


## The same for what has to be read: by night it keeps READS of its light and nearly all of its own colour, never lighter than by day.
func read(paint: Color, at: Vector2) -> Color:
	var c := lit(paint, at)
	var own := c.get_luminance() / maxf(paint.get_luminance(), 0.01)     # as light as before, but a part of its own colour
	var part := lerpf(OWN, OWN_BY_NIGHT, clampf((0.82 - own) * 6.0, 0.0, 1.0))      # the less light there is, the more it is seen by its own colour
	var sun := Color.WHITE.lerp(NOON, clampf((part - OWN) / (OWN_BY_NIGHT - OWN), 0.0, 1.0))
	c = Color(lerpf(c.r, paint.r * own * sun.r, part), lerpf(c.g, paint.g * own * sun.g, part), lerpf(c.b, paint.b * own * sun.b, part), c.a)
	if paint.v < 0.45:                                       # graphite and dark rims stay dark: what is light is read before them
		return c
	var up := minf(READS * paint.get_luminance() / maxf(c.get_luminance(), 0.01), paint.v / maxf(maxf(c.r, c.g), maxf(c.b, 0.01)))
	return Color(c.r * up, c.g * up, c.b * up, c.a) if up > 1.0 else c


## And for a warning: the same rule, a name of its own, so that a game can give it another light.
func warn(paint: Color, at: Vector2) -> Color:
	return read(paint, at)


func light_at(at: Vector2) -> Dictionary:
	if place != null:
		return place.light_at(at)
	var own: Variant = options.get("light")
	return (own as Callable).call(at) if own is Callable else {"key": Color(1.0, 0.98, 0.94), "shade": Color(0.62, 0.60, 0.78), "way": Vector2(-0.7, -0.6)}


## The strength of sun and moon, which light_at() leaves to whoever paints.
func _follow_light() -> void:
	if place != null:
		var power := clampf(float(place.now.get("key_power", 1.0)), 0.0, 1.0)
		var lamp := 0.0
		for a: Vector3 in place.lamps:
			lamp = maxf(lamp, (1.0 - clampf(_here().distance_to(Vector2(a.x, a.y)) / a.z, 0.0, 1.0)) * float(place.now.lamps))
		_moon = clampf(float(place.now.get("moon", 0.0)) * (1.0 - lamp), 0.0, 1.0)
		_dim = Color.WHITE * (power * (1.0 - 0.10 * _moon))
		_dim.r *= 1.0 - 0.10 * _moon
	var l := light_at(_here())
	var m := WldInk.material()
	m.set_shader_parameter("dark", Vector3(l.shade.r / maxf(l.key.r, 0.05), l.shade.g / maxf(l.key.g, 0.05), l.shade.b / maxf(l.key.b, 0.05)).min(Vector3.ONE))
	m.set_shader_parameter("way", l.way)


# --- who is there -----------------------------------------------------------------------------------------------------------------------------

func _meet(n: Node) -> void:
	if n is ActBody and not n.is_connected("moved", _heard.bind(n)):
		n.connect("moved", _heard.bind(n))
		if n is ActFoe:
			marks.foes.append(n)
			n.connect("was_hit", func(damage: int, result: String) -> void:
				_took[n.get_instance_id()] = damage
				_guarded = Engine.get_physics_frames() if result == "block" else -1)
		elif n is ActHero:
			n.connect("was_hurt", func(damage: int) -> void: _say("-" + str(damage), n.position - Vector2(0, n.size.y * 0.95), 2 if damage < 12 else 3, Vector2.ZERO, "own"))
	elif n.has_signal("grew") and n.has_signal("ended") and tally != null and tally.counter == null:
		tally.follow(n)
	elif WldOld.is_a(n, "CmbShow") or WldOld.is_a(n, "CmbSparks"):
		_shows.append(n)
		if n is Node2D and "kinds" in n:
			embers.take(n)
	elif WldOld.is_a(n, "PntLeaves"):
		_leaves.append(n)


func _say(text: String, at: Vector2, weight: int, push: Vector2, kind: String, who: int = 0, small: bool = false) -> void:
	_said.append([Engine.get_physics_frames(), text])
	if options.get("numbers", true):
		numbers.say(text, at, weight, push, kind, who, small)


## What the actors tell (chapter 36, section 9).
func _heard(what: String, how: Dictionary, who: ActBody) -> void:
	var ground: String = how.get("ground", "stone")
	var feet := who.position
	var way := float(who.facing)
	if place != null and place.ground.water(feet.x) < feet.y:
		ground = "none"                                      # WldLife throws the water when somebody walks in it
	match what:
		"hurt" when who is ActFoe:
			var id := who.get_instance_id()
			var hit: Variant = who.get("last_hit")
			var small: bool = hit is Dictionary and hit.get("quiet", false)
			if int(_took.get(id, 0)) > 0:
				_say(str(_took[id]), how.at, how.get("weight", 1), how.push, "health", id, small)
			_took.erase(id)
			bits.chips(how.at, how.push, how.get("weight", 1), String((who as ActFoe).data.get("material", "cloth")))
		"die" when who is ActFoe:
			if who.skin == null:                             # a painted figure says itself when it goes to leaves (PntLeaves)
				bits.leaves(feet, who.size.y, 24)
		"step":
			if absf(who.vel.x) > RUNS * who.size.y:
				_dust(feet - Vector2(way * 14.0 * tall, 0), Vector2(-way * 1.5, -0.4), 0.14, ground)
		"start": _dust(feet - Vector2(way * 18.0 * tall, 0), Vector2(-way * 2.4, -0.4), 0.3, ground)
		"turn": _dust(feet, Vector2(way * -2.6, -0.4), 0.35, ground)
		"skid": _dust(feet + Vector2(signf(who.vel.x) * 26.0 * tall, 0), Vector2(signf(who.vel.x) * 3.0, -0.8), 0.45, ground)
		"dash": _dust(feet - Vector2(way * 24.0 * tall, 0), Vector2(-way * 3.2, -0.5), 0.55, ground)
		"jump":
			if how.get("kind", "ground") == "ground":
				_dust(feet, Vector2(-way * 0.8, -0.5), 0.3, ground)
		"land", "bounce":
			var much := 0.18 + 0.2 * float(how.get("weight", 2))
			for side: float in [-1.0, 1.0]:
				_dust(feet + Vector2(side * 16.0 * tall, 0), Vector2(side * (1.6 + 3.4 * much), -0.5), much, ground)


func _dust(at: Vector2, way: Vector2, much: float, ground: String) -> void:
	var now := Engine.get_physics_frames()
	_dusty = _dusty.filter(func(d: Array) -> bool: return now - int(d[0]) < 5)
	if ground == "none" or _dusty.any(func(d: Array) -> bool: return absf(float(d[1]) - at.x) < 14.0 * tall):
		return
	_dusty.append([now, at.x])
	bits.puff(at, way, much, ground)


## The juice says where a blow has landed: blades, shots, guards, and those against the hero.
func _juice_says(what: String, at: Vector2, weight: int, push: Vector2) -> void:
	if what == "dust":
		var h := ActWorld.hero
		if not is_instance_valid(h) or at.distance_to(h.position) > h.size.y * 0.75:      # his own is told by his steps
			_dust(at, Vector2(push.x * 1.6, -0.4), 0.3, place.ground.wears(at.x) if place != null else "earth")
	elif _guarded == Engine.get_physics_frames():
		_guarded = -1                                        # the next one in the same step has perhaps no guard
		guard(at, push)
	else:
		_last_hit = at
		bits.strike(at, push, weight)


## A blow that a guard has stopped: a bent stroke of cold paint before it, a second one behind, and a few cold flecks. No number.
func guard(at: Vector2, push: Vector2) -> void:
	var way := signf(push.x) if push.x != 0.0 else 1.0
	bits.bow(at, way, lit(COLD, at), lit(WldMarks.LEAD, at))
	bits.chips(at, Vector2(way, -0.4), 2, "metal")


# --- each step --------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	var hero := ActWorld.hero
	if is_instance_valid(hero):
		tall = float(options.get("tall", hero.feel.size.y if hero is ActHero else hero.size.y)) / BODY
	for n: Node2D in [embers, bits, marks, numbers]:
		n.set("tall", tall)
	if Engine.get_physics_frames() % 6 == 0 or _dim == Color.WHITE:
		_follow_light()
	old.hear(_juice_says)
	old.shots(_shot)
	for f: Variant in marks.foes:
		if is_instance_valid(f):
			old.dress(f, marks.health)
	for a in ActWorld.actors:
		old.soften(a, FLASH * clampf(1.0 - 0.45 * _moon, 0.0, 1.0), light_at(a.position).way)
	numbers.view = Rect2(ActWorld.view())
	marks.lines = minf(numbers.view.size.y, 1080.0)
	numbers.lines = marks.lines
	numbers.taken = marks.places()
	numbers.figures.clear()
	for a in ActWorld.actors:
		numbers.figures[a.get_instance_id()] = Rect2(a.drawn_at() - Vector2(a.size.x * 0.5, a.size.y), a.size)
	if is_instance_valid(hero):                              # and none stands on the hero
		numbers.taken.append(Rect2(hero.drawn_at() - Vector2(hero.size.x * 0.6, hero.size.y * 1.1), Vector2(hero.size) * Vector2(1.2, 1.1)))
	_take()
	if ActStep.running():
		_run_quakes()
	bits.step()
	embers.step()
	marks.step()
	numbers.step()
	if tally != null:
		tally.step()


## What other kits have laid ready to be drawn comes here and is painted.
func _take() -> void:
	var now := Engine.get_physics_frames()
	var got := old.from_juice()
	_said = _said.filter(func(s: Array) -> bool: return now - int(s[0]) < 4)
	for t: Dictionary in got.texts:
		if _said.any(func(s: Array) -> bool: return s[1] == t.text):
			continue                                         # the foe has said it already
		if WldHand.unknown(t.text) == "":
			var gift: bool = String(t.text).begins_with("+")
			numbers.say(t.text, t.at, 2, Vector2.ZERO, "gift" if gift else "health", 0 if gift or not String(t.text).is_valid_int() else marks.whose(t.at))
	for b: Array in got.bursts:
		bits.chips(b[0], Vector2.UP, 3 if int(b[1]) > 8 else 1, "metal" if Color(b[2]).s < 0.2 and Color(b[2]).v > 0.8 else "wood")
	if got.veil > 0.3 and _last_hit != Vector2.INF:          # a parry, a new part of a boss: no white picture, a great light where it happened
		bits.strike(_last_hit, Vector2.UP, 4)
		_last_hit = Vector2.INF
	for n in _shows:
		if is_instance_valid(n):
			_take_show(n)
	_shows = _shows.filter(func(n: Variant) -> bool: return is_instance_valid(n))
	for n: Variant in _leaves:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			n.visible = false
			bits.leaves(n.position, float(n.get("tall")), 24)
	_leaves.clear()
	if place != null:
		_take_life(place.life)


func _take_show(n: Node) -> void:
	if WldOld.is_a(n, "CmbSparks"):
		for p: Dictionary in n.get("pops"):
			bits.burst(p.at, p.far, p.colour)
		(n.get("pops") as Array).clear()
		return
	var quakes: Array = n.get("_quakes")
	for q: Dictionary in quakes:
		_quakes.append({"at": q.at, "far": float(q.far), "t": 0})
	quakes.clear()
	if int(n.get("_glint")) > 0:
		n.set("_glint", 0)
		glint()


## A pause would now bring another blow: a small cross of light at the point of the weapon.
func glint() -> void:
	var h := ActWorld.hero
	if not is_instance_valid(h):
		return
	var at: Vector2 = h.look_points().get("tip", h.look_points().get("hand", h.middle()))
	for i in 4:
		var b := bits._new(WldInk.SPARK, at + Vector2.from_angle(PI * 0.5 * i + 0.2) * 15.0 * tall, GLINT, 13, bits.over)
		b.turn = PI * 0.5 * i + 0.2 + PI
		b.long = (18.0 if i % 2 == 0 else 13.0) * tall
		b.wide = 3.6 * tall


## A wave of dust and grass that runs out over the ground to both sides, once somebody came down hard.
func _run_quakes() -> void:
	for q in _quakes:
		q.t += 1
		if q.t % 2 == 0 or q.t == 1:
			var far: float = q.far * sqrt(float(q.t) / QUAKE)
			for side: float in [-1.0, 1.0]:
				var x: float = q.at.x + side * far
				var y: float = place.ground.stands(x, q.at.y - 0.5 * BODY * tall) if place != null else q.at.y
				if absf(y - q.at.y) < BODY * tall * 0.6:
					bits.puff(Vector2(x, y), Vector2(side * 2.2, -1.2), 0.75 * (1.0 - 0.5 * q.t / QUAKE), place.ground.wears(x) if place != null else "earth")
	_quakes = _quakes.filter(func(q: Dictionary) -> bool: return q.t < QUAKE)


func _take_life(life: WldLife) -> void:
	for b: Array in life._bits:
		if b[4] == 0.0:
			var d := bits._new(WldInk.DROP, b[0], lit(WldBits.WATER, b[0]), 60, bits.under)
			d.v = b[1]
			d.along = true
			d.long = 7.5
			d.wide = 4.2
			d.fall = 0.42
			d.drag = 0.99
			d.keeps = 0.9
			d.ground = b[0].y + 6.0
		elif bits.count() < WldBits.MOST - 40:
			bits.blades(b[0], Vector2(b[1].x, 0), 1)
	life._bits.clear()


## A shot: mine is a long dab of light; a foe's is a dark thorn, edged with red chalk, that drags two hairs behind it.
func _shot(on: ActShots, s: Dictionary) -> void:
	var way: Vector2 = (s.v as Vector2).normalized()
	var r := maxf(float(s.size) * 0.5, 6.0 * tall)
	if s.team == ActBox.HERO:
		_ink.thing(WldInk.SPARK, s.at - way * r, way * r * 2.6, way.orthogonal() * r * 0.8, WldBits.HOT[0], 3)
	else:
		for side: float in [-1.0, 1.0]:
			_ink.thing(WldInk.SPARK, s.at - way * r * 3.4 + way.orthogonal() * side * r * 0.40, way * r * 2.2, way.orthogonal() * r * 0.16, lit(WldMarks.PAPER, s.at), 4 + int(side))
		_ink.thing(WldInk.LEAF, s.at, way * r * 2.5, way.orthogonal() * r * 0.98, lit(WldMarks.CHALK.lightened(0.10), s.at), 6)
		_ink.thing(WldInk.LEAF, s.at - way * r * 0.1, way * r * 1.95, way.orthogonal() * r * 0.56, lit(WldMarks.DARK, s.at), 9)
	_ink.flush(on)
