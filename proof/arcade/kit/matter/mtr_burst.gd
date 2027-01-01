class_name MtrBurst
extends Node2D
## One breaking, from the touch until nothing is left of it. MtrBreak makes it and counts its steps; here is how it looks.
##   since  steps from the touch on, also those in which the world stands still        off  steps since it shattered, -1 before

const LARGE: Vector3 = Vector3(1.02, 0.56, 0.98)         # the crust: times the height of the foe; body heights at least, at most
const AT: Vector2 = Vector2(0.367, 0.527)  # where on the picture of the crust the blow landed, parts of it
const FAR: float = 0.14                    # parts of his breadth by which the crust lies over the side the blow comes out of
const LIFTS: float = -0.02                 # body heights it sits above his middle: a little below, so that his head looks out of it
const RUNS_OVER: float = 2.6               # steps until the crust has run from the point that was struck to its rim
const SWELLS: float = 0.07                 # parts by which it is too large for a moment when it is whole
const APART: float = 0.060                 # parts of their distance by which the pieces stand apart when the crack is through
const LEANS: float = 0.05                  # radians a piece leans then
const SHIVERS: float = 0.0045              # body heights a piece trembles to and fro while it cracks: it will not hold much longer
const AHEAD: int = 2                       # steps of their flight the pieces have behind them in the first picture of it: one sees a bang, not a start
const SPRAY: int = 12                      # small things that fly with the pieces
const DROPS: int = 11                      # heavy ones out of the crown of water
const LEAVES: int = 9                      # in the whirl of wind
const SPOT: float = 0.11                   # body heights a wet spot is wide
const LIES_DOWN: float = 0.35              # parts of the way a step until a long piece on the ground lies flat
const CROWNS: Array[int] = [0, 3, 7, 12, 22]             # steps in which the pictures of the crown change, and when the last one is gone
const WHIRL: int = 24                      # steps the whirl is seen
const WHIRL_TURNS: float = 4.8             # radians it turns in that time
const PUFF: float = 0.95                   # parts of the crust the torn puff is wide
const EDGE: float = 0.030                  # body heights the golden edge round a sliver of light is broad
const WHOLE: float = 300.0                 # units a picture of the crust is wide (mtr_make.py)


## Anything that flies.
class Piece:
	extends RefCounted
	enum {CRUST, SMALL, DROP, LEAF}
	var kind: int = CRUST
	var cut: Rect2                          # its picture on the sheet, px
	var size: float = 1.0                   # px of the world for one px of the sheet
	var half: float = 0.0                   # px: half its diagonal
	var axis: float = 0.0                   # radians its long way lies on its picture,
	var long_way: float = 0.0               # and as it lay on him: struck to the left all of it is the other way round
	var home: Vector2                       # its place in the crust, from the point that was struck
	var mid: Vector2                        # its place now
	var fly: Vector2                        # px a step
	var turn: float = 0.0
	var turns: float = 0.0                  # radians a step
	var over: float = 0.0                   # how far it has turned over, radians; seen as a piece that gets thin and broad again
	var overs: float = 0.0
	var ends: int = MtrRules.LASTS - 1      # the step in which it is gone
	var hops: int = 1                       # times it may spring up again
	var lies: bool = false
	var landed: int = 0                     # in this step
	var own: float = 0.0                    # 0 to 1, a dice of its own

	func _init(what: int, on_sheet: Rect2, where: Vector2, scale_: float, dice: float) -> void:
		kind = what
		cut = on_sheet
		home = where
		mid = where
		size = scale_
		half = on_sheet.size.length() * 0.5 * scale_
		own = dice


var matter: MtrMatter
var foe: Node2D
var at: Vector2                            # the point that was struck; all places of pieces count from here
var way: Vector2
var side: float = 1.0                      # 1 struck to the right
var lean: float = 0.0                      # radians: a slanting blow makes a slanting crust
var large: float = 240.0                   # px the crust is wide
var tall: float = 240.0
var ground: float = 0.0
var since: int = 0
var off: int = -1
var calm: bool = false
var glows: bool = true
var light: Color = Color.WHITE
var pieces: Array[Piece] = []
var spots: Array[Vector3] = []             # x, step it fell, px it is wide
var packet := MtrPacket.new()
var _row: Dictionary                       # MtrMatter.FEEL: breaks
var _small: Dictionary                     # and falls
var _sat: Vector2                          # where the foe was in the last step
var _dice := RandomNumberGenerator.new()


func _init(of: MtrMatter, whom: Node2D, touched: Vector2, blow: Vector2, how: Dictionary, nth: int) -> void:
	matter = of
	foe = whom
	way = blow.normalized()
	side = -1.0 if way.x < 0.0 else 1.0
	tall = how.tall
	ground = how.floor
	calm = ActJuice.calm
	light = matter.lit(how.room)
	_row = matter.feel.breaks
	_small = matter.feel.falls
	_dice.seed = 41 + nth * 7
	_sat = foe.position if foe != null else Vector2.ZERO
	lean = clampf(asin(clampf(way.y, -1.0, 1.0)), -0.5, 0.5) * 0.7
	var box: Rect2 = how.box
	large = clampf(box.size.y * LARGE.x, LARGE.y * tall, LARGE.z * tall) * float(_row.get("large", 1.0))
	var sits := box.get_center() + Vector2(side * FAR * box.size.x, -LIFTS * tall) - _turned((Vector2.ONE * 0.5 - AT) * large)      # here the point would have to be for a crust in the middle of him
	at = Vector2(lerpf(touched.x, sits.x, 0.90), lerpf(touched.y, sits.y, 0.70))
	var m := ShaderMaterial.new()
	m.shader = preload("mtr_sheet.gdshader")
	m.set_shader_parameter("own_light", matter.feel.own_light)
	m.set_shader_parameter("hard", float(how.hard))
	material = m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for p in matter.pieces:
		var one := Piece.new(Piece.CRUST, p.at, _turned(Vector2(p.home) * large), large / (WHOLE * matter.px), _dice.randf())
		one.axis = p.axis
		one.long_way = lean + one.axis if side > 0.0 else PI - lean - one.axis
		pieces.append(one)
	paints()


## A way on the painted crust, where every blow runs level to the right, as it is seen here.
func _turned(v: Vector2) -> Vector2:
	v = v.rotated(lean)
	return Vector2(v.x * side, v.y)


## One step. False: it is over.
func step(running: bool) -> bool:
	if off >= 0:
		if running:
			off += 1
			_flight()
	else:
		since += 1
		if is_instance_valid(foe):                                  # it is stuck to him
			at += foe.position - _sat
			_sat = foe.position
		if running and since >= MtrRules.HOLDS:
			_shatters()
	paints()
	return off < MtrRules.LASTS


# --- how it flies ------------------------------------------------------------------------------------------------------------------------------------

func _shatters() -> void:
	off = 0
	match str(_row.way):
		"splash": _out_of_the_crown()
		"whirl": _into_the_whirl()
		_: _to_pieces()
	for i in MtrRules.many(SPRAY, calm):
		var from := Vector2(_dice.randf_range(-0.2, 0.55), _dice.randf_range(-0.35, 0.35)) * large
		var p := _adds(Piece.SMALL, i, _turned(from), float(_small.large) * _dice.randf_range(0.7, 1.5))
		p.fly = way.rotated(_dice.randf_range(-1.4, 1.4)) * tall * _dice.randf_range(0.02, 0.07)
		p.turns = float(_small.spin) * _dice.randf_range(-2.0, 2.0)
		p.ends = _dice.randi_range(18, MtrRules.LASTS - 6)
	for i in AHEAD:
		_flight()


## wide: body heights.
func _adds(kind: int, nth: int, where: Vector2, wide: float) -> Piece:
	var cut := matter.part("bits", nth)
	var p := Piece.new(kind, cut, where, wide * tall / cut.size.x, _dice.randf())
	pieces.append(p)
	return p


func _between(v: Vector2) -> float:
	return _dice.randf_range(v.x, v.y)


func _to_pieces() -> void:
	pieces.sort_custom(func(a: Piece, b: Piece) -> bool: return a.half > b.half)
	var stay := MtrRules.many(pieces.size(), calm)
	var heavy := float(_row.fall) > 0.0
	for n in pieces.size():
		var p := pieces[n]
		var to := p.home.normalized().lerp(way, _row.along).rotated(_dice.randf_range(-_row.fan, _row.fan))
		if not heavy:                                                # light: all are quick, and none goes into the ground
			to = to.normalized()
			if to.y > 0.25:
				to = Vector2(to.x, to.y * -0.5).normalized()
		var bulk := minf(p.half / tall, 0.24)                        # body heights: a small one flies farther
		p.fly = to * tall * _between(_row.fast) * remap(bulk, 0.0, 0.24, 1.25, 0.75)
		p.fly.y -= float(_row.up) * tall
		p.turns = float(_row.spin) * _dice.randf_range(0.35, 1.0) * (-1.0 if p.fly.x < 0.0 else 1.0)
		p.overs = float(_row.tumble) * _dice.randf_range(0.4, 1.0)
		p.ends = roundi((MtrRules.LASTS - 1) * (_dice.randf_range(0.74, 1.0) if heavy else _dice.randf_range(0.50, 0.95)))
		if n >= stay:
			p.ends = 3


func _out_of_the_crown() -> void:
	var foot := _turned(Vector2(0.10, 0.05) * large)
	for i in MtrRules.many(DROPS, calm):
		var up := Vector2.UP.rotated(0.30 * side + _dice.randf_range(-_row.fan, _row.fan))
		_adds(Piece.DROP, i, foot + up * 0.10 * tall, _dice.randf_range(0.055, 0.105)).fly = up * tall * _between(_row.fast)


func _into_the_whirl() -> void:
	for i in MtrRules.many(LEAVES, calm):
		var p := _adds(Piece.LEAF, i, Vector2.ZERO, _dice.randf_range(0.085, 0.13))
		p.home = Vector2((i + _dice.randf()) / LEAVES * TAU, _dice.randf_range(0.34, 0.80) * tall)      # where on the circle it begins, and how far out it gets
		p.turns = float(_row.spin) * _dice.randf_range(0.5, 1.2)
		p.overs = float(_row.tumble) * _dice.randf_range(0.6, 1.2)


func _flight() -> void:
	for p in pieces:
		match p.kind:
			Piece.LEAF: _drifts(p)
			Piece.SMALL: _falls(p, float(_small.fall) * 2.0, 0.93)
			_: _falls(p, _row.fall, _row.drag)
	pieces = pieces.filter(func(p: Piece) -> bool: return p.ends > off)


func _falls(p: Piece, fall: float, drag: float) -> void:
	if p.lies:                                                       # the nearest way to lie along the ground: nothing long is left standing on its point
		var slant := wrapf(p.turn + p.long_way, -PI * 0.5, PI * 0.5)
		p.turn -= slant * LIES_DOWN
		return
	p.mid += p.fly
	p.turn += p.turns
	p.over += p.overs
	p.fly = Vector2(p.fly.x * drag, p.fly.y * drag + fall * tall)
	var lowest := ground - at.y - (p.half * 0.40 if p.kind == Piece.CRUST else 0.0)
	if p.fly.y > 0.0 and p.mid.y >= lowest:
		p.mid.y = lowest
		_lands(p)


func _lands(p: Piece) -> void:
	var hard := p.fly.y / tall                                       # body heights a step
	if p.kind == Piece.DROP:
		p.ends = 0
		spots.append(Vector3(p.mid.x, off, SPOT * tall * _dice.randf_range(0.7, 1.3)))
	elif p.kind == Piece.SMALL or is_zero_approx(_row.fall):
		p.fly.y *= -0.5
	elif hard > 0.010 and p.hops > 0 and float(_row.bounce) > 0.0:
		p.hops -= 1
		p.fly *= Vector2(0.6, -float(_row.bounce))
		p.turns *= 0.6
	else:
		p.lies = true
		p.landed = off
		p.fly = Vector2.ZERO


## A leaf: carried round and outwards while the whirl lasts, then it rocks in the air and comes down.
func _drifts(p: Piece) -> void:
	var spent := clampf((off - 4) / 20.0, 0.0, 1.0)
	spent = ease(spent, -2.0)
	p.home.x += lerpf(_row.fast.x, _row.fast.y, p.own) * lerpf(1.0, 0.08, spent) * side
	p.turn += p.turns * lerpf(1.0, 0.3, spent)
	p.over += p.overs * lerpf(1.0, 0.5, spent)
	var out := lerpf(p.home.y, 0.06 * tall, pow(0.87, off + 1))
	var sinks := maxf(off - 15.0, 0.0) * float(_row.fall) * tall * (0.7 + 0.5 * p.own)
	var rocks := sin(off * 0.16 + p.own * 9.0) * 0.035 * tall * spent
	p.mid = _core() + Vector2.from_angle(p.home.x) * Vector2(out, out * 0.72) + Vector2(rocks, sinks)
	p.mid.y = minf(p.mid.y, ground - at.y - 2.0)


## The middle of the crust; once it has broken it drifts on a little.
func _core() -> Vector2:
	return _turned((Vector2.ONE * 0.5 - AT) * large) + way * large * 0.012 * clampf(off, 0, 20)


# --- the picture -------------------------------------------------------------------------------------------------------------------------------------

func _draw() -> void:
	packet.show_on(self, matter.sheet)


func paints() -> void:
	packet.begin(matter.size)
	if off < 0:
		_crust()
	elif off < MtrRules.LASTS:
		_wreck()
	queue_redraw()


## A picture of the measure of the crust, so many times as large, about its own middle. flat: pressed from above.
func _lays_whole(r: Rect2, times: float, c: Color, turn: float = 0.0, flat: float = 1.0) -> void:
	var px := large * times
	var mirror := Transform2D(Vector2(side, 0.0), Vector2(0.0, flat), at + _turned((Vector2.ONE * 0.5 - AT) * large * minf(times, 1.1)))
	packet.lay(r, mirror * Transform2D(lean + turn, Vector2.ONE * px, 0.0, Vector2.ZERO), c)


## On him: it runs from the point that was struck to its rim, then the crack opens the same way.
func _crust() -> void:
	var crack := smoothstep(MtrRules.CRACKS.x, MtrRules.CRACKS.y, float(since))
	if glows and not calm and float(matter.feel.own_light) > 0.5:
		packet.put(matter.part("glow"), at + _turned(Vector2(0.1, 0.0) * large), large * 1.35, Color(light, 0.25 + 0.35 * crack))
	var swell := 1.0 + SWELLS * maxf(1.0 - absf(since - RUNS_OVER) / 1.5, 0.0)
	match str(_row.way):
		"splash":                                                    # the skin trembles, tighter and tighter
			var tight := 1.0 + 0.05 * crack + 0.0125 * (2.0 - crack) * sin(since * 2.2)
			_lays_whole(matter.part("grown"), lerpf(0.45, 1.0, minf((since + 1) / RUNS_OVER, 1.0)) * swell * tight, light, 0.0, 2.0 - tight)
		"whirl":                                                     # two torn rings draw in, one through the other
			var drawn := ease(minf(since / 9.0, 1.0), 0.7)
			_lays_whole(matter.part("grown"), 1.30 - 0.64 * drawn, light, since * 0.16)
			_lays_whole(matter.part("grown"), 1.05 - 0.61 * drawn, Color(light, 0.75), 2.4 + since * 0.20)
		_:
			if crack > 0.0 and matter.rects.has("bed"):
				_lays_whole(matter.part("bed"), swell, light)
			var shoots: bool = _row.get("shoots", false)               # its pieces come one after the other; else the whole grows, for its pieces show their broken edges
			var run := clampf((since + 1.4) / RUNS_OVER, 0.0, 1.0)
			for p in pieces if shoots or crack > 0.0 else []:
				var far := p.home.length() / (0.6 * large)             # 0 at the point, about 1 at the rim
				var there := clampf(since + 1.6 - RUNS_OVER * far, 0.0, 1.0)
				if there > 0.0:
					var open := clampf(1.7 * crack - 0.7 * far, 0.0, 1.0)
					var shakes := Vector2.from_angle(p.own * TAU) * sin(since * 2.3 + p.own * 9.0) * SHIVERS * tall * open * float(not calm)
					_lays(p, p.home * swell * there * (1.0 + APART * open) + shakes, there * swell * (1.0 - 0.02 * open), LEANS * (2.0 * p.own - 1.0) * open, 1.0, light)
			var whole := 1.0 - clampf(crack / 0.6, 0.0, 1.0)             # without a seam, until the crack opens
			if shoots:
				whole *= clampf(since - RUNS_OVER + 1.0, 0.0, 1.0)
			_lays_whole(matter.part("grown"), swell * (1.0 if shoots else run), Color(light, whole))


## One piece at a place, turned, and thin: pressed across its long way, as if it turned over.
func _lays(p: Piece, mid: Vector2, times: float, turn: float, thin: float, c: Color) -> void:
	var to := Transform2D(turn, at + mid)
	if p.kind == Piece.CRUST:                                        # it was painted for a level blow to the right
		to *= Transform2D(Vector2(side, 0.0), Vector2(0.0, 1.0), Vector2.ZERO) * Transform2D(lean, Vector2.ZERO)
	packet.lay(p.cut, to * _pressed(p.axis, thin) * Transform2D(0.0, p.cut.size * p.size * times, 0.0, Vector2.ZERO), c)


static func _pressed(along: float, thin: float) -> Transform2D:
	var long := Vector2.from_angle(along)
	var across := long.orthogonal()
	return Transform2D(long * long.x + across * across.x * thin, long * long.y + across * across.y * thin, Vector2.ZERO)


func _wreck() -> void:
	for s in spots:                                                  # they dry up
		var dry := inverse_lerp(s.y, MtrRules.LASTS - 1.0, float(off)) if s.y < MtrRules.LASTS - 1 else 1.0
		packet.put(matter.part("spot"), Vector2(at.x + s.x, ground), s.z * lerpf(0.55, 1.0, minf(dry * 5.0, 1.0)), Color(light, 0.9 * (1.0 - smoothstep(0.35, 1.0, dry))))
	var puffs := int(_row.puff) + 1
	if off < puffs and not calm:                                     # torn at once, behind the pieces
		var gone := float(off) / puffs
		packet.put(matter.part("puff"), at + _turned(Vector2(0.12 + 0.10 * gone, 0.0) * large), large * PUFF * lerpf(0.75, 1.20, sqrt(gone)), Color(light, 1.0 - gone * gone), _dice_of(0.9), Vector2(side, 1.0))
	match str(_row.way):
		"splash": _crown()
		"whirl": _whirl()
	var cools := 0.45 if float(matter.feel.own_light) > 0.5 else 0.0      # what burnt goes dark
	for p in pieces:
		var age := float(off) / p.ends
		var c := Color(light, 1.0 - smoothstep(0.78, 1.0, age))
		var left := lerpf(1.0, 1.0 - float(_row.shrinks), age) * (1.0 - 0.5 * smoothstep(0.80, 1.0, age))
		var face := lerpf(0.30, 1.0, absf(cos(p.over)))                # 1: its broad side looks at us
		match p.kind:
			Piece.DROP: _lays(p, p.mid, left, p.fly.angle(), 1.0, c)
			Piece.SMALL: _lays(p, p.mid, 1.0 - 0.5 * age, p.fly.angle() if is_zero_approx(_small.spin) else p.turn, 1.0, c)
			Piece.LEAF: _lays(p, p.mid, left, p.turn, face, c)
			_:
				if is_zero_approx(_row.fall):
					_sliver(p, age, c)
				else:
					var dark := 1.0 - 0.28 * (1.0 - face) - cools * age
					_lays(p, p.mid, left, p.turn, 0.62 if p.lies else face, Color(c.r * dark, c.g * dark, c.b * dark, c.a))


## A number of this breaking that stays the same in all its pictures.
func _dice_of(most: float) -> float:
	return fposmod(float(_dice.seed) * 0.618, 1.0) * most


## A sliver of light: drawn out along its way, thinner and thinner, a deep golden edge round it that is seen by day; each flashes once.
func _sliver(p: Piece, age: float, c: Color) -> void:
	var along := p.fly.angle()
	var long := lerpf(1.0, 1.45, minf(off / 5.0, 1.0)) * (1.0 - 0.5 * age)
	var thin := lerpf(0.85, 0.16, smoothstep(0.0, 9.0, float(off)))
	var home := Transform2D(Vector2(side, 0.0), Vector2(0.0, 1.0), Vector2.ZERO) * Transform2D(lean, p.cut.size * p.size, 0.0, Vector2.ZERO)
	var flash := absf(off - 4.0 - 12.0 * p.own) < 2.5
	var deep: Color = matter.tones[0]
	var edged := clampf(off / 6.0, 0.0, 1.0)
	var drawn := func(longer: float, broader: float) -> Transform2D:
		return Transform2D(along, Vector2(long * longer, thin + broader), 0.0, at + p.mid) * Transform2D(-along, Vector2.ZERO) * home
	packet.lay(p.cut, drawn.call(1.04, EDGE * tall / maxf(p.half, 1.0) * edged), Color(c.r * deep.r, c.g * deep.g, c.b * deep.b, c.a * edged * 0.8))
	packet.lay(p.cut, drawn.call(1.0, 0.0), Color(c, c.a * (1.0 if flash else 0.80)))


## The crown stands on the middle of him and leans the way of the blow; one picture comes up while the last goes.
func _crown() -> void:
	for i in 4:
		var comes := 1.0 if i == 0 else smoothstep(CROWNS[i] - 1.5, CROWNS[i], float(off))
		var goes := smoothstep(CROWNS[3] + 1.0, CROWNS[4], float(off)) if i == 3 else smoothstep(CROWNS[i + 1] - 0.5, CROWNS[i + 1] + 1.5, float(off))
		var much := comes * (1.0 - goes)
		if much > 0.0:
			var px := large * 1.12
			var foot := Vector2(0.45, 0.70)                             # where on its picture it stands
			var stands := at + _turned(Vector2(0.10, 0.10) * large) + Vector2(0.0, 0.0015 * large * off)
			packet.lay(matter.part("burst", i), Transform2D(Vector2(side, 0.0), Vector2(0.0, 1.0), stands) * Transform2D(0.10, Vector2.ZERO) * Transform2D(Vector2(px, 0.0), Vector2(0.0, px), (Vector2.ONE * 0.5 - foot) * px), Color(light, much))


func _whirl() -> void:
	var age := float(off) / WHIRL
	if age >= 1.0:
		return
	var turned := WHIRL_TURNS * age * (2.0 - age)
	var nth := age * 3.0                                              # four pictures, one goes over into the next
	for i in range(floori(nth), mini(floori(nth) + 2, 4)):
		var much := minf((1.0 - absf(nth - i)) * 1.6, 1.0) * (1.0 - smoothstep(0.55, 1.0, age))
		_lays_whole(matter.part("burst", i), lerpf(0.72, 1.34, sqrt(age)), Color(light, much), turned, 0.84)
