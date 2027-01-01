class_name MtrHand
extends Node2D
## A hand and forearm that TURN INTO ice, water, fire, earth, wind or light, and a blade of it that grows out of the fist in one piece with the arm. One line for any hero:
##   var hand := MtrHand.wear(hero, "ice")                          a hero in a painted figure (kit paint) or in a baked sheet (kit sprite: side-action, castle, duel): MtrArm finds his arm
##   var hand := MtrHand.wear(sprite, "fire", {"points": where, "tall": 220.0})       any other sprite or cut-out. where: a Callable or a Dictionary with elbow, wrist and fist,
##                                                                  px in the coordinates of `sprite`; what else it may say stands on top of mtr_rules.gd
##   hand.turns(1.0)     hand.turns(0.0)                            the matter creeps up the arm, or back (share 0 to 1, in TURNS steps for all of it)
##   hand.becomes("fire")     hand.strikes()     hand.breaks_on(foe)     another matter; the blow: the point stands stiff; the matter breaks on him (MtrBreak)
##   hand.blade = 0.0                                               the arm alone, 1.0: with its blade
##   hand.tip()                                                     where its point is in the world, for the light a blade leaves
##   hand.lit(Color("#6f7fb0"))                                    the light of the place. One who wears a painted figure takes it from there
## More words for wear():
##   stays 50        the blade is there only in a blow and so many steps after it, else the arm alone. For a hero who tells "wind" and "swing" (ActBody.moved)
##   breaks 3        it breaks by itself on whoever he hits with a blow of this weight or more (ActWeight, 1 to 4); he tells "hit"
##   with func(move: String) -> bool: ...        which of his blows are struck with this hand: a kick is not. Without it: all
##   floor           y of the ground in the coordinates of what it is painted on, or a Callable: no blade goes into it. By itself: his feet while he stands, for figures and sheets; INF: none
##   long            body heights of the blade; thick Vector3: half the breadth of the arm at elbow, wrist and fist, px; side "r" (the near arm) or "l"; share: how much is turned at the beginning, 0
##   mask            the picture of the hero again, white where that arm is; parts [sprites]: forearm and hand are pieces of their own; draws true: there is no picture, the hand paints the arm too
##   grid            for a pixel hero (1 in a small picture that is blown up as a whole): hard px and few tones. By itself 1 for a baked sheet
## The picture of the hero keeps its own material: the arm lies over it as a second picture. Everything of it stands still while ActStep holds the world.
## The blade is read from the points at the moment it is painted, so it never floats.

const TURNS: int = 18                      # steps the border needs from the fingers to the elbow
const STIFF: int = 9                       # steps after a blow in which no point lags
const MELTS: float = 2.0                   # one picture of the blade is whole after half of its time (1 / this), and goes in the second half of it
const DRAWN: int = 3                       # steps the blade needs to shoot out of the fist, for a hero who has it only in a blow
const GLOW: float = 0.85                   # body heights the light round a shining fist is wide
const GLOW_SEEN: float = 0.85
const GLOW_DAY: float = 0.28               # so much of it is left in full daylight
const GLOW_ON: float = 0.34                # and so much lies over the fist itself,
const GLOW_ALONG: Array[float] = [0.1, 0.4, 0.7]         # and in the dark over these places of the forearm, 0 elbow, 1 fist: in the picture of a painted figure it can not shine by itself
const GLOW_ARM: float = 0.24               # body heights each of them is wide
const LIGHTER: float = 1.0                 # times as light as painted, at the most: what is light already would change its hue
const MOST_FALLS: int = 9
const SPROUTS: Array[Vector2] = [Vector2(0.20, -1), Vector2(0.40, 1), Vector2(0.56, -1), Vector2(0.80, 1), Vector2(0.92, -1)]      # what stands out of the arm: how far along it (0 elbow, 1 wrist), above or below
const SPROUT: float = 0.115                # body heights one is long
const SPROUT_OFF: float = 0.012            # body heights its root lies off the middle of the arm
const FLICKERS: int = 6                    # steps a tongue of fire keeps its shape
const SHEET_LONG: float = 1.9              # forearms one sheet of the arm is long
const THICK: Vector3 = Vector3(0.034, 0.026, 0.040)      # body heights: half the breadth at elbow, wrist and fist
const SAME: Array[StringName] = [&"texture", &"region_enabled", &"region_rect", &"hframes", &"vframes", &"frame", &"sprite_frames", &"animation", &"centered", &"offset", &"flip_h", &"flip_v"]      # what a copy of his picture has to know

var who: Node2D                            # what it is painted on
var hero: Node2D                           # whose hand it is
var side: String = "r"
var tall: float = 240.0
var long: float = MtrRules.LONG
var matter: MtrMatter
var share: float = 0.0                     # how much of the arm is matter now
var blade: float = 1.0                     # 0: the arm alone, 1: with its blade
var glows: bool = true                     # the soft light round a fist of fire or light
var clock: int = 0                         # steps it lived; a hit stop holds it
var last: Dictionary = {}                  # the points of the picture that is seen now
var shape: Dictionary = {}                 # and the blade in it (MtrRules.blade)
var falls: Array[Dictionary] = []
var back := Node2D.new()
var packet := MtrPacket.new()
var _behind := MtrPacket.new()
var _to: float = 0.0
var _kind: String = ""                     # what he wears: MtrArm.who_wears
var _body: Object = null                   # PntBody, when it is one of kit paint
var _points: Variant = null
var _arm: ShaderMaterial = null            # of the painted figure
var _flats: Array[ShaderMaterial] = []     # of sprites
var _parts: Array = []                     # what each of them is laid on
var _copies: Array[Node2D] = []            # the second picture over each part, null where the part itself had to take the material
var _words: Array = []                     # and the words of SAME it knows
var _how: Dictionary = {}
var _hangs: Vector2 = Vector2.ZERO         # MtrRules.lags
var _way: Vector2 = Vector2.ZERO
var _down: float = 1.0
var _stiff: int = 0
var _left: int = 0                         # steps the blade is still there (stays)
var _stood: float = INF                    # y in the world where he stood last
var _ran: float = 0.0
var _room: Color = Color.WHITE
var _dice := RandomNumberGenerator.new()


static func wear(on: Node2D, what: String = "ice", how: Dictionary = {}) -> MtrHand:
	var wears := {"kind": "", "node": on} if how.has("points") else MtrArm.who_wears(on)
	var at: Node2D = wears.node
	if wears.kind == "sheet" and MtrArm.of_sheet(at).is_empty():
		wears.kind = ""
	if wears.kind == "" and not how.has("points"):
		push_error("MtrHand: %s wears no painted figure and no sheet whose points know hand, neck and hip. Tell where elbow, wrist and fist are: {\"points\": ...}" % (on.name if on.name != &"" else StringName(on.get_class())))
		return null
	var h := MtrHand.new()
	h._kind = wears.kind
	h.name = "matter_hand"
	h.hero = on
	h.who = at
	h._how = how.duplicate()
	h._points = how.get("points")
	h.side = how.get("side", "r")
	h.long = how.get("long", MtrRules.LONG)
	h.set_share(how.get("share", 0.0), false)
	h.blade = 0.0 if how.has("stays") else 1.0
	var usual: Variant = at.get("tall")
	if h._kind == "sheet":
		usual = MtrArm.sheet_tall(at)
		h._how.merge({"grid": 1.0, "parts": [at.get("body"), at.get("over")]})
	h.tall = how.get("tall", usual if usual != null else 240.0)
	h._dice.seed = 7
	h._takes_place()
	match h._kind:
		"figure":
			h._body = at.get("body")
			h._dresses_figure()
		_ when how.get("draws", false):
			h._draws_arm()
		_:
			h._dresses_sprites(h._how.get("parts", [on]))
	if on.has_signal("moved"):
		on.connect("moved", h._hears)
	if h.becomes(what):
		return h
	h.queue_free()
	return null


## Two nodes that paint: this one before him, `back` behind him.
func _takes_place() -> void:
	process_physics_priority = 95             # after the heroes, or it would paint the arm of the step before
	back.name = "matter_behind"
	back.show_behind_parent = true
	who.add_child(back)
	who.move_child(back, 0)
	who.add_child(self)
	back.draw.connect(func() -> void: _behind.show_on(back, matter.sheet if matter != null else null))
	var pixels := float(_how.get("grid", 0.0)) > 0.0
	for painter: Node2D in [self, back]:
		var sheet_ := ShaderMaterial.new()
		sheet_.shader = preload("mtr_sheet.gdshader")
		sheet_.set_shader_parameter("hard", 1.0 if pixels else 0.0)
		painter.material = sheet_
		painter.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS       # it is shown much smaller than it was painted; for a pixel hero too: the shader makes the px hard afterwards


## What he tells of himself (ActBody.moved).
func _hears(word: String, how: Dictionary) -> void:
	if not word in ["wind", "swing", "hit"]:
		return
	var with: Variant = _how.get("with")
	if with is Callable and not (with as Callable).call(str(how.get("move", ""))):
		return
	if word != "wind":
		strikes()
	_left = int(_how.get("stays", 0))
	if word == "hit" and _how.has("breaks") and int(how.get("weight", 1)) >= int(_how.breaks) and how.get("result", "hit") == "hit" and how.get("other") is Node2D:
		var told := {}
		for k: String in ["at", "push"]:
			if how.get(k) is Vector2:
				told[k] = how[k]
		breaks_on(how.other, told)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(back) and not back.is_queued_for_deletion():
		back.queue_free()


## Another matter, at once. False: there is none of this name.
func becomes(what: String) -> bool:
	var m := MtrMatter.open(what)
	if m == null:
		return false
	matter = m
	falls.clear()
	for s in _shaders():
		s.set_shader_parameter("skin", m.skin)
		s.set_shader_parameter("form", m.feel.form)
		s.set_shader_parameter("gloss", m.feel.gloss)
		s.set_shader_parameter("edge", m.feel.edge)
		s.set_shader_parameter("rim", _vec(m.tones[int(m.feel.rim[0])]))
		s.set_shader_parameter("rim_much", float(m.feel.rim[1]))
		s.set_shader_parameter("pale", _vec(m.tones[4]))
		s.set_shader_parameter("moving", 1.0 if float(m.feel.runs) > 0.0 else 0.0)
		s.set_shader_parameter("grows", m.feel.grows)
		s.set_shader_parameter("jag", MtrRules.JAG)
	for n: Node2D in [self, back]:
		(n.material as ShaderMaterial).set_shader_parameter("own_light", m.feel.own_light)
	lit(_room)
	_reads()
	return true


## So much of the arm shall be matter: the border creeps there.
func turns(to: float) -> void:
	_to = clampf(to, 0.0, 1.0)


## There at once.
func set_share(to: float, reads: bool = true) -> void:
	_to = clampf(to, 0.0, 1.0)
	share = _to
	if reads:
		_reads()


## A blow: its point stands stiff for a few steps, hard as the rest.
func strikes(steps: int = STIFF) -> void:
	_stiff = maxi(_stiff, steps)


## The point of the blade (or the fist, when there is none) in the world.
func tip() -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	_reads()
	return to_global((shape.line as PackedVector2Array)[-1] if shape.seen else last.fist as Vector2)


## What it is made of grows over him and breaks. how: see MtrBreak.strike(), but `at` and `floor` are places of the world here; push: the way of the blow, else that of the blade. It stops the world for MtrRules.BLOW.stop
## steps; for a hero who tells of his blows himself ("moved") it does not, for his own blow has done that, and two stops would be one too many. `stop` says otherwise.
func breaks_on(foe: Node2D, how: Dictionary = {}) -> MtrBreak:
	strikes()
	_reads()
	var home := (foe.get_parent() as Node2D).get_global_transform().affine_inverse() if foe.get_parent() is Node2D else Transform2D.IDENTITY
	var told := {"tall": tall * get_global_transform().get_scale().y, "room": _room, "hard": float(_how.get("grid", 0.0)) > 0.0, "stop": 0 if hero.has_signal("moved") else MtrRules.BLOW.stop}
	told.merge(how, true)
	var at: Vector2 = home * (how.get("at", to_global(last.fist)) as Vector2)
	var ground := float(how.get("floor", _stood))
	if is_finite(ground):                                         # a foe who is hit in the air: the pieces fall past his feet, down to where the hero stands
		told["floor"] = (home * Vector2(global_position.x, ground)).y
		if not how.has("floor"):
			told.floor = maxf(told.floor, (how.get("box", MtrBreak.box_of(foe, told.tall)) as Rect2).end.y)
	var push: Vector2 = told.get("push", Vector2.ZERO)               # a blow may go another way than the blade points: a cut from above, a throw
	return MtrBreak.strike(foe, at, home.basis_xform(push if push != Vector2.ZERO else global_transform.basis_xform(shape.way)), matter.name, told)


## The light of the place, white: as painted.
func lit(room: Color) -> void:
	_room = room
	if matter == null:
		return
	var c := matter.lit(room)
	if _body != null:                          # his picture is toned as a whole later on: it is made so much lighter before, as far as a picture can be light, and never in another hue
		c = Color(c.r / maxf(room.r, 0.3), c.g / maxf(room.g, 0.3), c.b / maxf(room.b, 0.3))
		c *= minf(1.0, LIGHTER / maxf(c.r, maxf(c.g, c.b)))
	for s in _shaders():
		s.set_shader_parameter("room", _vec(c))


func _shaders() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = _flats.duplicate()
	if _arm != null:
		out.append(_arm)
	return out


static func _vec(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


# --- what it is painted on -----------------------------------------------------------------------------------------------------------------------

## The arms of a painted figure once more, as a mesh of their own that hangs on the same bones.
func _dresses_figure() -> void:
	_arm = ShaderMaterial.new()
	_arm.shader = load("res://kit/matter/mtr_arm.gdshader")      # not before somebody needs it: a 2D game has no use for a shader with depth
	_arm.set_shader_parameter("which", Vector2(1, 0) if side == "r" else Vector2(0, 1))
	var fig: Object = _body.get("fig")
	var bones: Node = _body.get("_skeleton")
	for part in bones.get_children():
		if part.get("mesh") == fig.get("body"):
			var arm := part.duplicate(0)
			arm.name = "matter_arm_" + side
			arm.set("mesh", MtrArm.mesh_of(fig))
			arm.set("material_override", _arm)
			bones.add_child(arm)
			arm.set("skeleton", NodePath(".."))
			return


func _flat_material(over: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("mtr_flat.gdshader")
	m.set_shader_parameter("grid", float(_how.get("grid", 0.0)))
	m.set_shader_parameter("alone", 1.0 if over else 0.0)
	if _how.get("mask") != null:
		m.set_shader_parameter("mask", _how.mask)
		m.set_shader_parameter("masked", 1.0)
	_flats.append(m)
	return m


## Over each picture of him lies the same picture once more, of which only the arm is seen. So his own material stays what it is, whoever sets it, now or later: the light of a room, a white flash.
func _dresses_sprites(parts: Array) -> void:
	for p: CanvasItem in parts:
		if p == null:
			continue
		_parts.append(p)
		_words.append(SAME.filter(func(word: StringName) -> bool: return word in p))
		if p is Sprite2D or p is AnimatedSprite2D:
			var copy: Node2D = Sprite2D.new() if p is Sprite2D else AnimatedSprite2D.new()
			copy.name = "matter_arm"
			copy.material = _flat_material(true)
			p.add_child(copy)
			p.move_child(copy, back.get_index() + 1 if p == who else 0)
			_copies.append(copy)
		else:
			p.material = _flat_material(false)
			_copies.append(null)


## Nobody has painted an arm: a plain round one is laid where the points are, under what stands out of it.
func _draws_arm() -> void:
	var p := Node2D.new()
	p.name = "matter_arm"
	p.material = _flat_material(false)
	(p.material as ShaderMaterial).set_shader_parameter("drawn", 1.0)
	p.draw.connect(func() -> void:
		if last.is_empty() or share <= 0.0:
			return
		var r := Rect2(last.elbow, Vector2.ZERO).expand(last.wrist).expand(last.fist).grow(0.09 * tall)
		p.draw_rect(r, Color.WHITE))
	who.add_child(p)
	who.move_child(p, get_index())
	_parts.append(p)
	_copies.append(null)


# --- where the arm is ------------------------------------------------------------------------------------------------------------------------------

## The points now, px in the coordinates of this node.
func points() -> Dictionary:
	var p: Dictionary
	match _kind:
		"figure":
			p = MtrArm.of_figure(_body, side, tall)
		"sheet":
			p = MtrArm.of_sheet(who)
			if p.is_empty():                                          # this one clip says nothing: as it was
				p = last.duplicate() if not last.is_empty() else {"fist": Vector2(0.0, -0.5 * tall)}
		_:
			p = ((_points as Callable).call() if _points is Callable else _points as Dictionary).duplicate()
	for k: String in ["wrist", "elbow"]:
		if not p.has(k):
			p[k] = p.get("fist", Vector2.ZERO)
	var ground := _ground()
	if is_finite(ground):
		p["floor"] = ground
	elif _kind != "":                                                # who tells his points himself may tell this one with them
		p.erase("floor")
	return p


## y of the ground under him in the coordinates of this node, INF: none that is known, or he is in the air.
func _ground() -> float:
	if _how.has("floor"):
		return float((_how.floor as Callable).call() if _how.floor is Callable else _how.floor)
	if _kind == "":
		return INF
	var stands: Variant = hero.get("on_floor") if hero.get("on_floor") != null else (hero.call("is_on_floor") if hero.has_method("is_on_floor") else true)
	return 0.0 if stands else INF


func _reads() -> void:
	last = points()
	_shapes()


func _shapes() -> void:
	shape = MtrRules.blade(last, tall, MtrRules.grown(share) * blade, _hangs.x * float(matter.feel.lag) * (1.0 if _stiff <= 0 else 0.0), long)
	if absf((shape.way as Vector2).x) > 0.12:                    # its lit side stays above; at the steepest place it does not flip to and fro
		_down = signf((shape.way as Vector2).x)


# --- a step ----------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	step(ActStep.running())


## One step of time. running false: the world stands still, and so does all of this.
func step(running: bool) -> void:
	if matter == null or who == null:
		return
	if _body != null:
		var tone: Variant = (_body.get("_show") as ShaderMaterial).get_shader_parameter("tone")
		if tone is Color and tone != _room:
			lit(tone)
	if running:
		clock += 1
		_stiff = maxi(_stiff - 1, 0)
		share = move_toward(share, _to, 1.0 / TURNS)
		_ran = fposmod(_ran + float(matter.feel.runs) / SHEET_LONG, 64.0)
		if _how.has("stays"):
			blade = move_toward(blade, 1.0 if _left > 0 else 0.0, 1.0 / DRAWN)
			_left = maxi(_left - 1, 0)
	_reads()
	if last.has("floor") and is_inside_tree():
		_stood = to_global(Vector2(0.0, last.floor)).y
	if running:
		var now: Vector2 = shape.way
		if float(matter.feel.lag) > 0.0:
			_hangs = MtrRules.lags(_hangs, 0.0 if _way == Vector2.ZERO else _way.angle_to(now), _stiff > 0)
			_shapes()
		_way = now
		_lets_fall()
	_paints()


## A few small things come off the arm, each its own way.
func _lets_fall() -> void:
	var f: Dictionary = matter.feel.falls
	for g in falls:
		g.age += 1
		g.v = (g.v as Vector2) * float(f.drag) + Vector2(0, float(f.fall) * tall)
		g.at += g.v
		g.turn += float(g.spin)
	falls = falls.filter(func(g: Dictionary) -> bool: return g.age < g.lasts)
	var calm := ActJuice.calm
	if share < 0.5 or falls.size() >= MOST_FALLS or clock % (int(f.every) * (2 if calm else 1)) != 0:
		return
	var line: PackedVector2Array = shape.line
	var u := _dice.randf()
	var from: Vector2 = (last.elbow as Vector2).lerp(last.fist, _dice.randf_range(0.4, 1.0)) if u < 0.5 or not shape.seen else line[_dice.randi_range(2, line.size() - 1)]
	var a := _dice.randf_range(-PI, PI)
	falls.append({"at": from + Vector2(0, tall * 0.012), "v": Vector2.from_angle(a) * float(f.fast) * tall, "age": 0, "lasts": roundi(float(f.lasts) * _dice.randf_range(0.75, 1.0)), "turn": a, "spin": float(f.spin) * _dice.randf_range(-1.0, 1.0),
		"large": float(f.large) * _dice.randf_range(0.7, 1.15), "n": _dice.randi() % int(f.get("kinds", 4)), "own": _dice.randf() * TAU, "behind": last.get("behind", false)})


# --- the picture -----------------------------------------------------------------------------------------------------------------------------------

func _paints() -> void:
	for s in _shaders():
		s.set_shader_parameter("share", share)
		s.set_shader_parameter("border", MtrRules.border(share))
		s.set_shader_parameter("runs", _ran)
	if _arm != null:
		_arm.set_shader_parameter("facing", _body.get("facing"))
	for i in _parts.size():
		_lays_on(i)
	(material as ShaderMaterial).set_shader_parameter("face", Vector3(last.face.x, last.face.y, tall) if last.has("face") else Vector3(-99999, -99999, 1))
	packet.begin(matter.size)
	_behind.begin(matter.size)
	if share > 0.0:
		_collects()
	queue_redraw()
	back.queue_redraw()


## The arm on one of his pictures: the copy shows what the picture shows now, and the shader is told where the arm is on it.
func _lays_on(i: int) -> void:
	var p: CanvasItem = _parts[i]
	var copy := _copies[i]
	if copy != null:
		for word: StringName in _words[i]:
			var now: Variant = p.get(word)
			if copy.get(word) != now:
				copy.set(word, now)
		copy.self_modulate.a = p.self_modulate.a
	var to := p.get_global_transform().affine_inverse() * get_global_transform()
	for k: String in ["elbow", "wrist", "fist"]:
		_flats[i].set_shader_parameter(k, to * (last[k] as Vector2))
	_flats[i].set_shader_parameter("thick", (_how.get("thick", THICK * tall) as Vector3) * to.get_scale().x)
	if _how.get("draws", false):
		p.queue_redraw()


func _collects() -> void:
	var on := _behind if shape.behind else packet
	var c := matter.lit(_room)
	var g := MtrRules.grown(share) * blade
	var shines := glows and float(matter.feel.own_light) > 0.5
	var dusk := 1.0
	if shines:
		dusk = lerpf(1.0, GLOW_DAY, smoothstep(0.35, 1.0, _room.get_luminance()))
		var beat := 1.0 + 0.05 * sin(clock * 0.31) + 0.03 * sin(clock * 0.83)
		_behind.put(matter.part("glow"), last.fist, GLOW * tall * beat * (0.6 + 0.4 * g), Color(c, GLOW_SEEN * share * dusk))
	_sprouts(on, c)
	if shape.seen:
		var half := MtrRules.TALL_UNITS * 0.5 * long * tall / (MtrRules.POINT - MtrRules.FIST) * lerpf(0.45, 1.0, g) * lerpf(0.55, 1.0, shape.cut)
		var time := clock / float(matter.feel.holds)
		var into := fposmod(time, 1.0)
		for later: int in [0, 1]:                                  # four pictures run round: while one goes the next has come, nothing jumps
			var much := clampf((into if later else 1.0 - into) * MELTS, 0.0, 1.0)
			if much > 0.0:
				on.along(matter.part("blade", floori(time) + later), shape.line, MtrRules.ROOT / MtrRules.UNITS, MtrRules.POINT / MtrRules.UNITS, half, _down,
					func(u: float) -> Color: return Color(c, much * smoothstep(0.0, MtrRules.MELTS, u * MtrRules.UNITS - MtrRules.ROOT + 5.0)))
	var closes := MtrRules.lump(last) * smoothstep(0.3, 0.8, share)
	if closes > 0.0:
		packet.put(matter.part("lump"), last.fist, MtrRules.LUMP_LARGE * tall * (0.6 + 0.4 * closes) * (1.0 + 0.02 * sin(clock * 0.2)), Color(c, closes))
	if shines:
		packet.put(matter.part("glow"), last.fist, GLOW * 0.5 * tall, Color(c, GLOW_ON * share * dusk))
		for u in GLOW_ALONG if dusk > 0.6 else []:
			if u > MtrRules.border(share):
				packet.put(matter.part("glow"), (last.elbow as Vector2).lerp(last.fist, u), GLOW_ARM * tall, Color(c, share * dusk))
	var f: Dictionary = matter.feel.falls
	for one in falls:
		var u := float(one.age) / float(one.lasts)
		var at: Vector2 = one.at + Vector2(sin(one.age * 0.13 + one.own) * float(f.sway) * tall, 0.0)
		var turn: float = (one.v as Vector2).angle() if float(f.spin) == 0.0 else one.turn
		var flat := 1.0 if matter.like != "wind" else 0.35 + 0.65 * absf(sin(one.age * 0.11 + one.own))      # a leaf turns over
		(_behind if one.behind else packet).put(matter.part("bits", one.n), at, float(one.large) * tall * 1.6 * (1.0 - 0.45 * u), Color(c, smoothstep(0.0, 0.1, u) * (1.0 - smoothstep(0.7, 1.0, u))), turn, Vector2(1, flat))


## Thorns, tongues, lumps, curls: the arm has the outline of its matter too. Each comes out when the border has passed its root.
func _sprouts(on: MtrPacket, c: Color) -> void:
	if not matter.rects.has("sprout"):
		return
	var fore: Vector2 = last.wrist - last.elbow
	if fore.length() < 0.05 * tall:                                 # it points at us
		return
	var way := fore.normalized()
	var trails: bool = matter.like == "fire"                        # flames lick back, all else looks ahead
	for i in SPROUTS.size():
		var s := SPROUTS[i]
		var out := smoothstep(0.0, 0.30, s.x - MtrRules.border(share))
		if out <= 0.0:
			continue
		var n := (clock / FLICKERS + i * 2) if trails else i
		var up := s.y * _down                                       # -1: the upper side
		var across := way.orthogonal() * -1.0 * up
		var large := SPROUT * tall * (0.85 + 0.3 * fposmod(i * 0.618, 1.0)) * out
		if trails:
			large *= 1.0 + 0.10 * sin(clock * 0.5 + i * 2.0)
		var x := way * (-1.0 if trails else 1.0) * large
		var y := across * -large * 0.64
		var root := (last.elbow as Vector2) + fore * s.x + across * SPROUT_OFF * tall
		on.lay(matter.part("sprout", n), Transform2D(x, y, root + x * 0.36 - y * 0.19), c)


func _draw() -> void:
	packet.show_on(self, matter.sheet if matter != null else null)
