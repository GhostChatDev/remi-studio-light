class_name WldMarks
extends Node2D
## What a foe says before it strikes, drawn by a quick pencil: a mark over its head, there within 4 steps, and where its blow or shot will come.
## Told by shape and movement, not by colour alone:
##   one upright stroke with a point under it, graphite        a blow that can be turned away or stepped out of
##   two thick crossed strokes with splinters, red chalk       a blow that goes through every guard ("pierces_guard" in its pattern)
## In the last steps before the blow the hand draws the mark a second time, thicker: now. Nothing blinks, with calm nothing moves either.
## Its health hangs over its head as one stroke of a brush, the guard as small strokes beside each other. WldSigns makes this node.

const DRAWN: int = 4                   # steps until a mark is whole
const PRESSED: int = 12                # steps before the blow in which it is drawn again, thicker
const DRIES: int = 9                   # steps it goes on being seen when the blow has begun
const BOILS: int = 7                   # steps after which the hand has drawn it anew
const TALL: Vector2 = Vector2(0.39, 0.38)                   # body heights of the hero (240 px): of an upright mark, of a crossed one
const LEAST: float = 58.0              # px of 1080 lines a mark is high at least, 39 on a small phone of 720 lines
const AIR: float = 20.0                # px of a hero of 240 between the stroke of health and a number
const ASIDE: float = 22.0             # and beside it
const CORE: Color = Color("ee6a28")    # the red heart of an upright mark: seen on pale mist too, where paper and graphite are both gray
const PAPER: Color = Color("f7ead0")
const LEAD: Color = Color("2d2a33")
const CHALK: Color = Color("c8371f")
const DARK: Color = Color("33141a")
const ALIVE: Color = Color("d8823a")
const WHOLE: Color = Color("aebccb")
const PLAIN: Array = [[Vector2(0.03, -1.0), Vector2(0.02, -0.62), Vector2(-0.03, -0.32)], [Vector2(-0.05, -0.08), Vector2(-0.02, -0.02)]]
const CROSSED: Array = [[Vector2(-0.32, -0.96), Vector2(0.02, -0.52), Vector2(0.33, -0.05)], [Vector2(0.34, -0.98), Vector2(0.0, -0.50), Vector2(-0.35, -0.03)]]
const SPLINTERS: Array = [[Vector2(-0.10, -1.02), Vector2(0.0, -1.22), Vector2(0.03, -1.26)], [Vector2(0.50, -0.56), Vector2(0.66, -0.54), Vector2(0.72, -0.55)], [Vector2(-0.52, -0.50), Vector2(-0.66, -0.52), Vector2(-0.72, -0.50)]]

static var _made: Dictionary = {}

var tall: float = 1.0                  # 1: a hero of 240 px
var lines: float = 1080.0              # of the picture
var health: bool = true
var lit: Callable = func(paint: Color, _at: Vector2) -> Color: return paint
var foes: Array = []                   # may be freed at any time
var steps: int = 0
var taken: Array[Rect2] = []           # where marks and health stand in this step
var _ink: WldInk = WldInk.new()
var _seen: Dictionary = {}             # foe -> [health as it is shown, steps since it changed]


func _init() -> void:
	z_as_relative = false
	z_index = 47
	material = WldInk.material()


# --- the rules --------------------------------------------------------------------------------------------------------------------------------

## What stands over a foe in this step: {} or {"crossed", "part" 0..1 of it is drawn, "press" 0..1, "left" 0..1 of its paint}.
static func over(foe: ActFoe) -> Dictionary:
	if foe.st == "warn":
		var long := int(foe.pattern.get("warn", 24))
		var press := clampf((foe.t - (long - PRESSED)) / 5.0, 0.0, 1.0) if long > PRESSED + DRAWN else 0.0
		return {"crossed": crossed(foe.pattern), "part": minf((foe.t + 1.0) / DRAWN, 1.0), "press": press, "left": 1.0}
	if foe.st == "attack" and foe.t < DRIES:
		return {"crossed": crossed(foe.pattern), "part": 1.0, "press": 1.0, "left": 1.0 - float(foe.t) / DRIES}
	return {}


static func crossed(pattern: Dictionary) -> bool:
	return pattern.get("pierces_guard", false) or pattern.get("unblockable", false)


## How high a mark is for a hero so many px tall, on a picture of so many lines.
static func high(hero_px: float, is_crossed: bool, of_lines: float = 1080.0) -> float:
	return maxf(hero_px * (TALL.y if is_crossed else TALL.x), LEAST * of_lines / 1080.0)


## Where its foot stands: over the head, and always inside the picture.
static func foot(foe: ActFoe, size: float, view: Rect2, over_health: float = 0.0) -> Vector2:
	var at := foe.drawn_at() - Vector2(0, foe.size.y * 1.10 + size * 0.26 + over_health)
	return at.clamp(view.position + Vector2(size * 0.5, size * 1.35), view.end - Vector2(size * 0.5, 10.0))


## {"line", "fill"} of a mark, 1 high, its foot at 0. own: which hand
static func shape(is_crossed: bool, part: float, press: float, own: int) -> Dictionary:
	var key := "%s %.2f %.1f %d" % [is_crossed, part, press, own]
	if _made.has(key):
		return _made[key]
	var out := {"rim": WldInk.shape(), "line": WldInk.shape(), "fill": WldInk.shape(), "core": WldInk.shape()}
	var dice := RandomNumberGenerator.new()
	dice.seed = own * 31 + 5
	var strokes: Array = CROSSED + (SPLINTERS if press > 0.0 else []) if is_crossed else PLAIN
	for i in strokes.size():
		var way := PackedVector2Array()
		for p: Vector2 in strokes[i]:
			way.append(p + Vector2(dice.randf_range(-0.016, 0.016), dice.randf_range(-0.014, 0.014)))
		var splinter := is_crossed and i >= 2
		var done := clampf(part * mini(strokes.size(), 2) - i, 0.0, 1.0) if not splinter else 1.0
		var half := (0.080 if is_crossed else 0.084) * (1.0 + 0.30 * snappedf(press, 0.1)) * (0.40 if splinter else 1.0)
		var way_press := Vector3(0.70, 1.0, 0.35) if is_crossed else Vector3(1.10, 0.95, 0.34)
		if not is_crossed and i == 1:
			half *= 1.1
			way_press = Vector3(1.0, 1.0, 1.0)
		if is_crossed:                                       # its dark rim lies on torn paper too, or the night would swallow it
			WldInk.stroke(out.rim, WldInk.WASH, way, half + 0.140, way_press.lerp(Vector3.ONE, 0.6), done, own + i * 3 + 40)
		else:                                                # a hair of graphite round the paper of an upright one, and its red heart
			WldInk.stroke(out.rim, WldInk.WASH, way, half + 0.168, way_press.lerp(Vector3.ONE, 0.35), done, own + i * 3)
			WldInk.stroke(out.core, WldInk.PENCIL, way, half * (0.32 if i == 0 else 0.62), way_press, done, own * 5 + i + 9)
		WldInk.stroke(out.line, WldInk.WASH, way, half + (0.070 if is_crossed else 0.114), way_press.lerp(Vector3.ONE, 0.35), done, own + i * 3)
		WldInk.stroke(out.fill, WldInk.PENCIL, way, half, way_press, done, own * 5 + i)
		if not splinter and way.size() > 2:                  # the hand goes along it a second and a third time, beside the first
			for side: float in [-0.055, 0.050]:
				var beside := PackedVector2Array()
				for q in way:
					beside.append(q + Vector2(side + dice.randf_range(-0.018, 0.018), dice.randf_range(-0.05, 0.04)))
				WldInk.stroke(out.fill, WldInk.PENCIL, beside, half * 0.30, Vector3(0.9, 1.0, 0.5), done, own * 3 + i + 21)
	_made[key] = out
	return out


# --- the picture ------------------------------------------------------------------------------------------------------------------------------

func step() -> void:
	steps += 1
	foes = foes.filter(func(f: Variant) -> bool: return is_instance_valid(f))
	for f: Variant in _seen.keys():
		if not is_instance_valid(f):
			_seen.erase(f)
	queue_redraw()


func _draw() -> void:
	taken.clear()
	var view := Rect2(ActWorld.view())
	for f: ActFoe in foes:
		if not is_instance_valid(f) or f.is_queued_for_deletion() or not f.is_visible_in_tree() and f.st != "warn":
			continue
		if f.st == "warn" or f.st == "attack":
			_announce(f, view)
		if health:
			_health(f)
	for f: ActFoe in foes:
		var o := over(f) if is_instance_valid(f) else {}
		if not o.is_empty():
			_mark(f, o, view)


func _mark(f: ActFoe, o: Dictionary, view: Rect2) -> void:
	var size := high(240.0 * tall, o.crossed, lines)
	var at := foot(f, size, view, _health_high(f))
	taken.append(Rect2(at - Vector2(size * 0.45, size), Vector2(size * 0.9, size)))
	var calm := ActJuice.calm
	var s := shape(o.crossed, o.part, o.press, 0 if calm else (steps / BOILS) % 3)
	var lean: float = 0.0 if calm else 0.07 * sin(f.t * 0.55) * o.press
	var place := Transform2D(lean, Vector2.ONE * size * (1.0 + 0.08 * o.press), 0.0, at)
	WldInk.stamp(self, s.rim, place, Color(lit.call(PAPER if o.crossed else LEAD, at), o.left))
	WldInk.stamp(self, s.line, place, Color(lit.call(DARK if o.crossed else PAPER, at), o.left))
	WldInk.stamp(self, s.fill, place, Color(lit.call(CHALK if o.crossed else LEAD, at), o.left))
	WldInk.stamp(self, s.core, place, Color(lit.call(CORE, at), o.left))


## Where the blow will come, for the patterns of ActPattern that show a place.
func _announce(f: ActFoe, view: Rect2) -> void:
	var p := f.pattern
	var warn := f.st == "warn"
	var k := clampf(float(f.t) / int(p.get("warn", 24)), 0.0, 1.0) if warn else 1.0
	var c: Color = lit.call(CHALK, f.middle())
	var u := 2.4 * tall
	match p.get("type", ""):
		"rain" when warn:
			for x: float in f.mem.get("spots", []):
				for i in 7:                                  # strokes that come down from above, one after the other
					var from := lerpf(view.position.y, view.position.y + view.size.y * 0.62, i / 7.0)
					if i / 7.0 <= k * 1.4:
						_dash(Vector2(x + (i % 2) * u, from), Vector2(x, from + view.size.y * 0.06), u, c, i)
		"beam":
			var r := Rect2(ActPattern.beam_box(f, p))
			var half := r.size.y * 0.5 * (k if warn else 1.0)
			for side: float in [-1.0, 1.0]:
				_dash(Vector2(r.position.x, r.get_center().y + side * half), Vector2(r.end.x, r.get_center().y + side * half), u * 0.8, c, 3)
			if not warn:                                     # the beam itself is light
				_ink.thing(WldInk.SPARK, r.get_center(), Vector2(r.size.x * 0.75 * f.facing, 0), Vector2(0, r.size.y * 0.5), WldBits.HOT[1], 2)
		"leap" when warn:
			var at: Vector2 = f.mem.get("goal", f.position)
			var wide: float = maxf(p.get("shock", 0), f.size.x * 0.6) * (0.4 + 0.6 * k)
			for i in 3:                                      # a scribble on the ground
				_dash(at + Vector2(-wide * (1.0 - i * 0.2), i * 5.0 * tall), at + Vector2(wide * (1.0 - i * 0.24), i * 5.0 * tall - 2.0), u, c, i + 4)
		"charge" when warn:
			for i in 3:
				if k * 3.4 > i:
					var x := f.position.x + f.facing * (f.size.x * 0.6 + (26.0 + i * 34.0) * tall)
					var y := f.position.y - f.size.y * 0.5
					_dash(Vector2(x, y - 34.0 * tall), Vector2(x + f.facing * 20.0 * tall, y), u, c, i)
					_dash(Vector2(x + f.facing * 20.0 * tall, y), Vector2(x, y + 34.0 * tall), u, c, i + 5)
		"wave" when warn:
			for i in 4:
				var side := -1.0 if i % 2 == 0 else 1.0
				var from := f.position + Vector2(side * f.size.x * 0.5, -6.0 * tall - i * 3.0 * tall)
				_dash(from, from + Vector2(side * 110.0 * k * tall, 0), u, c, i)
		"aimed", "fan", "ring", "spiral", "lob" when warn:
			_star(f.muzzle(), f.facing, k, c)
	_ink.flush(self)


## Strokes run together where the shot will come from, and its red seed grows. Each lies on torn paper, so that the star is read by day and by night.
func _star(at: Vector2, way_: float, k: float, c: Color) -> void:
	var paper: Color = lit.call(PAPER, at)
	var far := lerpf(66.0, 25.0, smoothstep(0.0, 1.0, k)) * tall
	var r := (6.0 + 9.0 * k) * tall
	for turn in 2:
		for i in 5:
			var way := Vector2.from_angle(TAU * i / 5.0 + 0.5)
			var half := way.orthogonal() * (11.0 if turn == 0 else 4.6) * tall
			var long := -way * (9.0 + 9.0 * k + (6.0 if turn == 0 else 0.0)) * tall
			_ink.thing(WldInk.LEAF if turn == 0 else WldInk.SPARK, at + way * far, long, half, paper if turn == 0 else c, i)
		if turn == 0:
			_ink.flush(self)
			WldInk.stamp(self, _patch(), Transform2D(0.0, Vector2.ONE * (r + 9.0 * tall), 0.0, at), paper)
	_ink.thing(WldInk.DROP, at, Vector2(way_ * r * 1.15, 0), Vector2(0, r), lit.call(DARK, at), 1)
	_ink.thing(WldInk.DROP, at, Vector2(way_ * r * 0.85, 0), Vector2(0, r * 0.72), c, 2)


## A round piece of torn paper, 1 from its middle to its edge.
static func _patch() -> Dictionary:
	if not _made.has("patch"):
		var s := WldInk.shape()
		WldInk.stroke(s, WldInk.WASH, PackedVector2Array([Vector2(-0.08, 0), Vector2(0, 0.02), Vector2(0.08, 0)]), 1.15, Vector3.ONE, 1.0, 7)
		_made["patch"] = s
	return _made["patch"]


func _dash(from: Vector2, to: Vector2, half: float, c: Color, own: int) -> void:
	var way := to - from
	_ink.thing(WldInk.SPARK, (from + to) * 0.5, way * 0.5, way.orthogonal().normalized() * half, c, own)


## px that health and guard take over a head, 0 while they are not shown.
func _health_high(f: ActFoe) -> float:
	return (30.0 if float(f.data.get("armour", 0.0)) > 0.0 else 10.0) * tall if health and shows_health(f) else 0.0


## Where the health of a foe stands or will stand after the first blow, with AIR over it: no number is written there.
func health_box(f: ActFoe) -> Rect2:
	var long := 96.0 * tall
	var high_ := (30.0 if float(f.data.get("armour", 0.0)) > 0.0 else 10.0) * tall
	return Rect2(f.drawn_at() - Vector2(long * 0.5 + ASIDE * tall, f.size.y * 1.10 + 10.0 * tall + high_ + AIR * tall), Vector2(long + 2.0 * ASIDE * tall, high_ + (8.0 + AIR) * tall))


## Every place over the heads that belongs to a mark or to health, asked before anything is drawn.
func places() -> Array[Rect2]:
	var all: Array[Rect2] = taken.duplicate()
	for f: Variant in foes:
		if health and is_instance_valid(f) and f.st != "dead" and f.data.get("brain", "") != "stand":
			all.append(health_box(f))
	return all


## It is only seen once the foe was struck.
static func shows_health(f: ActFoe) -> bool:
	return f.st != "dead" and f.data.get("brain", "") != "stand" and (f.hp < int(f.data.get("hp", 1)) or "plates" in f and float(f.get("plates")) < float(f.data.get("armour", 0.0)))


## One stroke of the brush, so long: 0 to 1.
static func bar(kind: int, part: float, half: float) -> Dictionary:
	part = snappedf(part, 0.04)
	var key := "bar %d %.2f %.3f" % [kind, part, half]
	if not _made.has(key):
		var s := WldInk.shape()
		WldInk.stroke(s, kind, PackedVector2Array([Vector2(0, 0.012), Vector2(part * 0.5, -0.014), Vector2(part, 0.004)]), half, Vector3(0.75, 1.0, 0.55), 1.0, 8)
		_made[key] = s
	return _made[key]


## One stroke of paint, as long as its health, on a thin dark one that is as long as all of it. A pale end shows for a moment what the last blow took.
func _health(f: ActFoe) -> void:
	if not shows_health(f):
		return
	var armour := float(f.data.get("armour", 0.0))
	var plates := float(f.get("plates")) if "plates" in f else 0.0
	var was: Array = _seen.get_or_add(f, [1.0])
	var now := clampf(f.hp / float(f.data.get("hp", 1)), 0.0, 1.0)
	was[0] = maxf(move_toward(was[0], now, 0.012), now)
	var long := 96.0 * tall
	var at := f.drawn_at() - Vector2(long * 0.5, f.size.y * 1.10 + 10.0 * tall)
	var place := Transform2D(-0.02, Vector2.ONE * long, 0.0, at)
	var line: Color = lit.call(LEAD, at)
	var high_ := _health_high(f)
	taken.append(Rect2(at - Vector2(0, high_), Vector2(long, high_ + 8.0 * tall)))
	WldInk.stamp(self, bar(WldInk.WASH, 1.0, 0.086), place, Color(line, 0.9))
	if float(was[0]) > now + 0.02:
		WldInk.stamp(self, bar(WldInk.BRUSH, was[0], 0.036), place, lit.call(PAPER, at))
	if now > 0.0:
		WldInk.stamp(self, bar(WldInk.BRUSH, maxf(now, 0.08), 0.052), place, lit.call(ALIVE, at))
	for i in int(armour):                                    # each blow that the guard still stands: a leaning dab of steel; gone: only a dot
		var x := at + Vector2((10.0 + i * 15.0) * tall, -20.0 * tall)
		if i < ceili(plates):
			_ink.thing(WldInk.LEAF, x + Vector2(1.0, 1.6) * tall, Vector2(5.4, -11.5) * tall, Vector2(6.4, 1.6) * tall, line, i)
			_ink.thing(WldInk.LEAF, x, Vector2(4.8, -10.0) * tall, Vector2(5.0, 1.2) * tall, lit.call(WHOLE, at), i + 3)
		else:
			_ink.thing(WldInk.LEAF, x + Vector2(0, 6.0) * tall, Vector2(3.4, -1.0) * tall, Vector2(0, 2.8) * tall, line, i)
	_ink.flush(self)


## The foe that a number without a name belongs to (sparks and the like tell nobody): the one nearest to it, or 0. So such blows are added up as well.
func whose(at: Vector2) -> int:
	var best := 0
	var far := INF
	for f in foes:
		if is_instance_valid(f):
			var d: float = at.distance_to(f.position - Vector2(0, f.size.y * 0.7))
			if d < minf(far, f.size.y * 1.3):
				far = d
				best = f.get_instance_id()
	return best
